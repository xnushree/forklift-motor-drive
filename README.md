# Keeping a forklift at speed when it picks up a pallet

![A forklift speeds up, picks up a pallet and recovers its speed](results/forklift.gif)

## The problem
When a moving electric forklift takes on a pallet, the motor suddenly has a heavier load to drive.
Without correction, the truck would slow down. This project simulates that moment and uses a
controller to bring the speed back quickly, without asking the motor for too much current.

## What happens in the animation
1. **Speeding up (0 to 2 s):** the target speed rises steadily to 200 rad/s.
2. **Cruising (2 to 3 s):** the motor holds that speed with a light load.
3. **Pallet pickup (3 s):** load torque rises from 5 to 20 Nm and the inertia increases too.
4. **Recovery:** speed dips by about 3 %, the controller raises the current, and speed returns.

The forklift is an illustration. The simulation itself models a DC motor and its load, and the
numbers in the animation come from that run.

## How it works
Two control loops work one inside the other.

- **Speed loop (PID, 1,000 times a second):** compares target and measured speed, then decides how
  much current is needed. Speed is measured with a simulated encoder.
- **Current loop (PI, 10,000 times a second):** adjusts the motor voltage to deliver that current.
  It runs faster so that the speed loop can rely on it.

Both loops respect the limits of the drive (200 A current command, 48 V), and have anti-windup so
they do not keep building up correction while stuck at a limit.

The controller is written in C and tested against a motor model on a computer
(software-in-the-loop). A MATLAB version of the same logic runs in Simulink.

## Results
| Pallet load | Speed dip | Time to get back within 2 % | Result |
|---|---|---|---|
| Half | 1.65 % | never left the band | Pass |
| Nominal | 3.09 % | 0.278 s | Pass |
| 1.25x | 3.76 % | 0.327 s | Pass |
| 1.5x (overload) | 4.39 % | 1.521 s | Fail (limit is 0.5 s) |

The overload fails because the motor is nearly at its current limit, leaving little spare torque to
speed up again. Better tuning alone would not be expected to fix this.

![Speed, current and load torque for the nominal pallet](results/nominal.png)

## Simulink model
![Simulink block diagram](results/simulink_model.png)

## Run it yourself
C tests (needs GCC and Make):

    make test

Simulink (needs MATLAB and Simulink):

    cd matlab
    run_tests

## Project layout
| Folder | Contents |
|---|---|
| `src/`, `include/` | Controller |
| `sim/` | Motor model and plotting scripts |
| `tests/` | Unit tests |
| `matlab/` | Simulink model and scripts |
| `docs/` | Requirements, design and test report |

## Limitations
This is a simulation with illustrative motor values and no hardware. It does not model PWM
switching or sensor noise in the current reading. There is no brake or hill-hold logic, so the
motor rolls back briefly at startup. The pickup at full speed is a deliberate sudden-load test; 
a real forklift normally lifts a pallet while stopped or creeping. The Simulink controller is 
hand-written MATLAB code that mirrors the C, and no code is generated from the model.

## Author
Anushree Verma
