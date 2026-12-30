% Builds the model, runs the pallet cases and checks the requirements.
build_model;
for pallet = [0.5 1.0 1.25 1.5]
    out = sim(m);
    t = out.w.Time; w = squeeze(out.w.Data);
    i = squeeze(out.i.Data); v = squeeze(out.v.Data);
    over = max(0, max(w(t<3))-200)/2;
    dip  = (200 - min(w(t>=3)))/2;
    last = find(t>=3 & abs(w-200)>4, 1, 'last');
    if isempty(last), rec = 0; else, rec = t(last)-3; end
    sse  = abs(mean(w(t>=5))-200)/2;
    ok = over<=5 && dip<=10 && rec<=0.5 && sse<=0.5 && max(abs(i))<=210 && max(abs(v))<=48.001;
    fprintf('pallet=%.2f overshoot=%.2f%% dip=%.2f%% recovery=%.3fs sse=%.3f%% ok=%d\n', ...
            pallet, over, dip, rec, sse, ok);
    if pallet == 1.0
        figure; subplot(2,1,1); plot(out.ref.Time, squeeze(out.ref.Data), '--', t, w); ylabel('rad/s');
        subplot(2,1,2); plot(out.i.Time, i); ylabel('A'); xlabel('s');
    end
end
