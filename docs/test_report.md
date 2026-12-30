# Test plan and results (C software-in-the-loop and Simulink)
Unit tests: proportional action, limits, anti-windup, no derivative kick, reset.

| Pallet | Load torque | Dip | Recovery | Result |
|---|---|---|---|---|
| 0.50 | 12.5 Nm | 1.65 % | inside band | PASS |
| 1.00 | 20 Nm | 3.09 % | 0.278 s | PASS |
| 1.25 | 23.75 Nm | 3.76 % | 0.327 s | PASS |
| 1.50 | 27.5 Nm | 4.39 % | 1.521 s | FAIL (R3) |

The 1.25x case passes, but its peak current is 199.9 A against the 200 A command limit,
so it has almost no current margin. It should not be treated as a comfortable operating point.

At 1.5x, load plus friction (about 29.5 Nm) is close to the 30 Nm available at 200 A,
so little torque is left to re-accelerate. This is a sizing limit more than a tuning one.

Simulink results agree with the C software-in-the-loop results:
pallet 0.5, 1.0 and 1.25 pass; 1.5 fails R3 (recovery 1.522 s).
