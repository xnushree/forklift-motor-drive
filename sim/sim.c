/* Software-in-the-loop: the C controller drives a DC-motor model.
 * Usage: sim [pallet_scale] [trace.csv]   (scale 1.0 = nominal pallet) */
#include <math.h>
#include <stdio.h>
#include <stdlib.h>
#include "control.h"

#define R  0.08
#define L  0.0005
#define K  0.15     /* torque constant = back-EMF constant */
#define B  0.01
#define DT 1.0e-5

int main(int argc, char **argv)
{
    double scale = argc > 1 ? atof(argv[1]) : 1.0;
    FILE *f = argc > 2 ? fopen(argv[2], "w") : NULL;
    if (argc > 2 && !f) { perror(argv[2]); return 2; }
    if (f) fprintf(f, "t,ref,speed,current,voltage,load\n");

    Drive d; drive_init(&d);
    double i = 0, w = 0, th = 0, v = 0;
    double peak_start = 0, min_pick = 1e9, last_out = 3.0, imax = 0, vmax = 0;
    double ss_sum = 0; long ss_n = 0;

    for (long n = 0; n < 600000; n++) {          /* 6 s */
        double t = n * DT;
        double ref = t < 2.0 ? 100.0 * t : 200.0;            /* S1 ramp */
        int loaded = t >= 3.0;                               /* S2 pickup */
        double J  = 0.05 + (loaded ? 0.07 * scale : 0.0);
        double ramp = loaded ? fmin((t - 3.0) / 0.1, 1.0) : 0.0;
        double TL = 5.0 + 15.0 * scale * ramp;

        if (n % 10 == 0) {
            long count = (long)floor(th / 6.283185307 * COUNTS_PER_REV);
            v = drive_step(&d, (float)ref, count, (float)i);
        }
        double di = (v - R * i - K * w) / L;
        double dw = (K * i - B * w - TL) / J;
        i += DT * di; th += DT * w; w += DT * dw;

        if (t < 3.0 && w > peak_start) peak_start = w;
        if (t >= 3.0) {
            if (w < min_pick) min_pick = w;
            if (fabs(w - ref) > 4.0) last_out = t;
        }
        if (t >= 5.0) { ss_sum += w; ss_n++; }
        if (fabs(i) > imax) imax = fabs(i);
        if (fabs(v) > vmax) vmax = fabs(v);
        if (f && n % 200 == 0)
            fprintf(f, "%.4f,%.2f,%.3f,%.3f,%.3f,%.2f\n", t, ref, w, i, v, TL);
    }
    if (f) fclose(f);

    double over = fmax(0, (peak_start - 200.0) / 2.0);
    double dip  = (200.0 - min_pick) / 2.0;
    double rec  = last_out - 3.0;
    double sse  = fabs(ss_sum / ss_n - 200.0) / 2.0;
    int ok = over <= 5 && dip <= 10 && rec <= 0.5 && sse <= 0.5
             && imax <= 210 && vmax <= 48.001;
    printf("scale=%.2f overshoot=%.2f%% dip=%.2f%% recovery=%.3fs sse=%.3f%% "
           "imax=%.1fA vmax=%.1fV %s\n",
           scale, over, dip, rec, sse, imax, vmax, ok ? "PASS" : "FAIL");
    return ok ? 0 : 1;
}
