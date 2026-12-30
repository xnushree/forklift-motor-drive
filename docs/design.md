# Design
Motor: R = 0.08 ohm, L = 0.5 mH, K = 0.15, B = 0.01, J = 0.05 (+0.07 with pallet) kg m^2.
These are illustrative values, not from a real forklift.

Cascade: speed PID (1 kHz) gives a current reference; current PI (10 kHz) gives voltage.
- Current loop, 200 Hz bandwidth: Kp = L*wc = 0.63, Ki = R*wc = 100.
- Speed loop, about 30 rad/s: Kp = J*ws/K = 10, Ki = Kp*ws/4 = 75, Kd = 0.02.
- Derivative on measurement with filter; conditional-integration anti-windup.
- Speed from a 4096 count/rev encoder, 5 ms low-pass filter.
