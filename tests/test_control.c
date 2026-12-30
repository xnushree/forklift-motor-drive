#include <assert.h>
#include <math.h>
#include <stdio.h>
#include "control.h"

int main(void)
{
    Pid p;
    pid_init(&p, 2.0f, 0.0f, 0.0f, 0.001f, 0.01f, -10.0f, 10.0f);
    assert(fabsf(pid_step(&p, 1.0f, 0.0f) - 2.0f) < 1e-6f);   /* proportional */
    assert(pid_step(&p, 100.0f, 0.0f) == 10.0f);              /* upper limit */
    assert(pid_step(&p, -100.0f, 0.0f) == -10.0f);            /* lower limit */

    pid_init(&p, 1.0f, 100.0f, 0.0f, 0.001f, 0.01f, -10.0f, 10.0f);
    for (int k = 0; k < 1000; k++) pid_step(&p, 100.0f, 0.0f);
    assert(p.integ <= 10.0f);                                 /* anti-windup */
    assert(pid_step(&p, -1.0f, 0.0f) < 10.0f);                /* leaves limit */

    pid_init(&p, 0.0f, 0.0f, 1.0f, 0.001f, 0.01f, -10.0f, 10.0f);
    pid_step(&p, 0.0f, 0.0f);
    assert(pid_step(&p, 5.0f, 0.0f) == 0.0f);                 /* no kick */

    pid_reset(&p);
    assert(p.integ == 0.0f && p.first == 1);
    puts("unit tests: PASS");
    return 0;
}
