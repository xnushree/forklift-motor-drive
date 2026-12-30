% Builds dc_drive.slx from code. Run from the matlab/ folder.
run('params.m');
m = 'dc_drive';
if bdIsLoaded(m), close_system(m, 0); end
new_system(m); open_system(m);
set_param(m, 'SolverType','Fixed-step', 'Solver','ode4', ...
    'FixedStep','dt', 'StopTime','Tsim', 'ReturnWorkspaceOutputs','on');

add = @(lib,name,pos,varargin) add_block(lib, [m '/' name], 'Position', pos, varargin{:});
F = 'simulink/User-Defined Functions/MATLAB Function';

add('simulink/Sources/Clock', 'Clock', [20 40 50 70]);
add(F, 'Profile', [90 25 190 85]);
add(F, 'Controller', [270 80 380 200]);
add(F, 'Load', [90 290 190 370]);
add('simulink/Math Operations/Sum', 'SumV', [470 115 495 165], 'Inputs','+--');
add('simulink/Math Operations/Gain', 'invL', [520 125 560 155], 'Gain','1/L');
add('simulink/Continuous/Integrator', 'Current', [580 125 615 155]);
add('simulink/Math Operations/Gain', 'Kt', [650 125 690 155], 'Gain','K');
add('simulink/Math Operations/Sum', 'SumT', [720 125 745 185], 'Inputs','+--');
add('simulink/Math Operations/Product', 'DivJ', [780 135 815 185], 'Inputs','*/');
add('simulink/Continuous/Integrator', 'Speed', [850 145 885 175]);
add('simulink/Continuous/Integrator', 'Angle', [930 215 965 245]);
add('simulink/Math Operations/Gain', 'R_drop', [580 60 620 90], 'Gain','R');
add('simulink/Math Operations/Gain', 'BackEMF', [850 60 890 90], 'Gain','K');
add('simulink/Math Operations/Gain', 'Damping', [780 250 820 280], 'Gain','B');
add('simulink/Discrete/Zero-Order Hold', 'ZOH_th', [190 135 220 155], 'SampleTime','Ts_i');
add('simulink/Discrete/Zero-Order Hold', 'ZOH_i', [190 170 220 190], 'SampleTime','Ts_i');

% MATLAB Function code
prof = sprintf(['function ref = fcn(t)\n' ...
  'ref = min(100*t, 200);\n']);
load_fn = sprintf(['function [TL,J] = fcn(t,J0,Jp,TL0,TLp,pallet)\n' ...
  'on = double(t >= 3);\n' ...
  'J = J0 + on*Jp*pallet;\n' ...
  'TL = TL0 + on*TLp*pallet*min(max((t-3)/0.1,0),1);\n']);
ctrl = strjoin({
 'function v = fcn(ref, theta, i_meas, Ts, CPR, Vmax, Imax)'
 'persistent tick prev wf iref sI sD sPrev cI first'
 'if isempty(tick)'
 '  tick=0; prev=0; wf=0; iref=0; sI=0; sD=0; sPrev=0; cI=0; first=1;'
 'end'
 'if tick == 0'
 '  h = 10*Ts;  count = floor(theta/(2*pi)*CPR);'
 '  w = (count-prev)*(2*pi/CPR)/h;  prev = count;'
 '  wf = wf + h/(0.005+h)*(w-wf);'
 '  if first, sPrev = wf; first = 0; end'
 '  sD = sD + h/(0.01+h)*(-(wf-sPrev)/h - sD);  sPrev = wf;'
 '  e = ref - wf;  u = 10*e + sI + 0.02*sD;  iref = min(max(u,-Imax),Imax);'
 '  if iref==u || (u>iref && e<0) || (u<iref && e>0), sI = sI + 75*h*e; end'
 'end'
 'tick = mod(tick+1,10);'
 'e = iref - i_meas;  u = 0.63*e + cI;  v = min(max(u,-Vmax),Vmax);'
 'if v==u || (u>v && e<0) || (u<v && e>0), cI = cI + 100*Ts*e; end'
 }, newline);

rt = sfroot;
names = {'Profile','Load','Controller'}; code = {prof, load_fn, ctrl};
params = {{}, {'J0','Jp','TL0','TLp','pallet'}, {'Ts','CPR','Vmax','Imax'}};
for k = 1:3
    ch = rt.find('-isa','Stateflow.EMChart','Path',[m '/' names{k}]);
    ch.Script = code{k};
    for p = params{k}
        d = ch.find('-isa','Stateflow.Data','Name',p{1}); d.Scope = 'Parameter';
    end
    if k == 3, ch.ChartUpdate = 'DISCRETE'; ch.SampleTime = 'Ts_i'; end
end

wire = @(a,b) add_line(m, a, b, 'autorouting','on');
wire('Clock/1','Profile/1');    wire('Clock/1','Load/1');
wire('Profile/1','Controller/1');
wire('Angle/1','ZOH_th/1');     wire('ZOH_th/1','Controller/2');
wire('Current/1','ZOH_i/1');    wire('ZOH_i/1','Controller/3');
wire('Controller/1','SumV/1');  wire('R_drop/1','SumV/2');  wire('BackEMF/1','SumV/3');
wire('SumV/1','invL/1');        wire('invL/1','Current/1');
wire('Current/1','R_drop/1');   wire('Current/1','Kt/1');
wire('Kt/1','SumT/1');          wire('Load/1','SumT/2');    wire('Damping/1','SumT/3');
wire('SumT/1','DivJ/1');        wire('Load/2','DivJ/2');    wire('DivJ/1','Speed/1');
wire('Speed/1','BackEMF/1');    wire('Speed/1','Damping/1'); wire('Speed/1','Angle/1');

logs = {'ref','Profile/1'; 'w','Speed/1'; 'i','Current/1'; 'v','Controller/1'};
for k = 1:size(logs,1)
    n = ['log_' logs{k,1}];
    add('simulink/Sinks/To Workspace', n, [1050 40+60*k 1110 70+60*k], ...
        'VariableName', logs{k,1}, 'SaveFormat','Timeseries');
    wire(logs{k,2}, [n '/1']);
end
Simulink.BlockDiagram.arrangeSystem(m);
save_system(m);
