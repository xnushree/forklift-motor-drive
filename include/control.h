/* Cascaded DC-motor drive control: speed PID (1 kHz) -> current PI (10 kHz). */
#ifndef CONTROL_H
#define CONTROL_H

typedef struct {
    float kp, ki, kd;
    float ts;              /* sample time [s] */
    float tau_d;           /* derivative filter time constant [s] */
    float out_min, out_max;
    float integ, d_state, prev_meas;
    int   first;
} Pid;

void  pid_init(Pid *p, float kp, float ki, float kd, float ts,
               float tau_d, float out_min, float out_max);
void  pid_reset(Pid *p);
float pid_step(Pid *p, float ref, float meas);

typedef struct {
    Pid   speed, current;
    float speed_filt, i_ref;
    long  prev_count;
    int   tick;
} Drive;

#define TS_CURRENT      1.0e-4f
#define SPEED_DIVIDER   10
#define COUNTS_PER_REV  4096
#define V_BUS           48.0f
#define I_MAX           200.0f

void  drive_init(Drive *d);
/* Call every TS_CURRENT. Returns the armature voltage command [V]. */
float drive_step(Drive *d, float speed_ref, long encoder_count, float i_meas);

#endif
