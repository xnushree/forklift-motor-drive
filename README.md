# Forklift traction drive: cascaded DC-motor speed control
Speed PID + current PI in C, tested software-in-the-loop against a pallet pickup
(load torque and inertia step), with a script that builds the Simulink model.

![Nominal pallet pickup](results/nominal.png)

## 3D animation
[Watch the pallet pickup in 3D](https://xnushree.github.io/forklift-motor-drive/docs/animation.html)

Speed, current and load come from the nominal-load C simulation. The forklift is an illustration.

## Run
    make test              # unit tests and load cases (gcc)
    make plot              # also redraws the plot (needs matplotlib)
In MATLAB/Simulink: `cd matlab; run_tests`

## Layout
`include/`, `src/` controller; `sim/` motor model; `tests/`; `matlab/`; `docs/`

## Limitations
Averaged voltage source (no PWM or switching), ideal current sensor, illustrative motor data,
no hardware. 

## Simulink model
![Model](results/simulink_model.png)
![Simulink results](results/simulink_nominal.png)
