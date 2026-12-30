#include "control.h"

static float clampf(float x, float lo, float hi)
{
    return x < lo ? lo : (x > hi ? hi : x);
}

void pid_init(Pid *p, float kp, float ki, float kd, float ts,
              float tau_d, float out_min, float out_max)
{
    p->kp = kp; p->ki = ki; p->kd = kd; p->ts = ts; p->tau_d = tau_d;
    p->out_min = out_min; p->out_max = out_max;
    pid_reset(p);
}

void pid_reset(Pid *p)
{
    p->integ = 0.0f; p->d_state = 0.0f; p->prev_meas = 0.0f; p->first = 1;
}

float pid_step(Pid *p, float ref, float meas)
{
    float err = ref - meas;
    if (p->first) { p->prev_meas = meas; p->first = 0; }

    /* Derivative on measurement (no kick on reference steps), low-pass filtered. */
    float raw_d = -(meas - p->prev_meas) / p->ts;
    p->d_state += p->ts / (p->tau_d + p->ts) * (raw_d - p->d_state);
    p->prev_meas = meas;

    float unsat = p->kp * err + p->integ + p->kd * p->d_state;
    float out = clampf(unsat, p->out_min, p->out_max);

    /* Anti-windup: integrate only if not pushing further into saturation. */
    if (out == unsat || (unsat > out && err < 0.0f) || (unsat < out && err > 0.0f))
        p->integ += p->ki * p->ts * err;

    return out;
}

void drive_init(Drive *d)
{
    pid_init(&d->speed, 10.0f, 75.0f, 0.02f,
             TS_CURRENT * SPEED_DIVIDER, 0.01f, -I_MAX, I_MAX);
    pid_init(&d->current, 0.63f, 100.0f, 0.0f, TS_CURRENT, 0.0f, -V_BUS, V_BUS);
    d->speed_filt = 0.0f; d->i_ref = 0.0f; d->prev_count = 0; d->tick = 0;
}

float drive_step(Drive *d, float speed_ref, long encoder_count, float i_meas)
{
    if (d->tick == 0) {
        const float ts = TS_CURRENT * SPEED_DIVIDER;
        float speed = (float)(encoder_count - d->prev_count)
                      * (6.2831853f / COUNTS_PER_REV) / ts;
        d->prev_count = encoder_count;
        d->speed_filt += ts / (0.005f + ts) * (speed - d->speed_filt);
        d->i_ref = pid_step(&d->speed, speed_ref, d->speed_filt);
    }
    d->tick = (d->tick + 1) % SPEED_DIVIDER;
    return pid_step(&d->current, d->i_ref, i_meas);
}
