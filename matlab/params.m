% Plant, controller and scenario parameters (mirror sim/sim.c and src/control.c)
R = 0.08; L = 0.5e-3; K = 0.15; B = 0.01;
J0 = 0.05; Jp = 0.07; TL0 = 5; TLp = 15;
pallet = 1.0;                      % 1.0 = nominal pallet
Ts_i = 1e-4; V_bus = 48; I_max = 200;
Ts = Ts_i; Vmax = V_bus; Imax = I_max;   % names used by the Controller block
CPR = 4096; Tsim = 6; dt = 1e-5;
