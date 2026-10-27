% Builds interp2x_tb.slx (new model, in this folder): Model Composer 2x interpolator, 8 complex samples per 19.2 MHz
% word in, 8 per 38.4 MHz cycle out. Hub system clock 26.04 ns (38.4 MHz); inputs at period 2 (19.2 MHz).
%   in (8 lanes, period 2) -> Vector Up Sample (copy) -> halves {0..3},{4..7} -> Vector Mux (counter) ->
%   Vector FIR (SSR 4, interpolation 2, 251 coef. 18 bit, round half up to 18 bits) -> Vector Convert (Fix16_15, sat)
%   -> out (8 lanes, period 1). I and Q in two identical paths.
here = fileparts(mfilename('fullpath'));
mc_env;
V = load(fullfile(here, 'mc_test_vectors.mat'));
h_interp = V.h / 2^V.CF;                                     % exact in 18 bits with 16 fractional bits
assignin('base', 'h_interp', h_interp);

mdl = 'interp2x_tb';
if bdIsLoaded(mdl), close_system(mdl, 0); end
if isfile(fullfile(here, [mdl '.slx'])), delete(fullfile(here, [mdl '.slx'])); end
new_system(mdl); load_system('hdlSSR'); load_system('hdlBasic'); load_system('vmcUtilities');
Ts = 1/38.4e6;
set_param(mdl, 'Solver', 'FixedStepDiscrete', 'FixedStep', 'auto', 'StopTime', num2str(400*2*Ts, 17));

% Hub: copied from the OTFS model copy (device XCZU48DR already set), then retargeted to this model
src = 'OTFS_4_Pilot_interp2x';
load_system(fullfile('C:\OTFS_Repo\Models', [src '.slx']));
hub = [mdl '/Vitis Model Composer Hub'];
add_block([src '/Vitis Model Composer Hub'], hub, 'Position', [20 20 120 80]);
close_system(src, 0);

% stimulus: 8 lanes per 19.2 MHz word, Q1.15 values
nW = 400; w0 = 2209; t = (0:nW-1).' * 2*Ts;      % w0: first word of data frame 1 (the pilot frame before it is almost all zeros)
WI = real(V.W_in(w0:w0+nW-1, :)) / 32768; WQ = imag(V.W_in(w0:w0+nW-1, :)) / 32768;
assignin('base', 'stimI', [t WI]); assignin('base', 'stimQ', [t WQ]);
add_block('simulink/Sources/From Workspace', [mdl '/stimI'], 'VariableName', 'stimI', 'SampleTime', num2str(2*Ts, 17), 'Position', [20 140 120 170]);
add_block('simulink/Sources/From Workspace', [mdl '/stimQ'], 'VariableName', 'stimQ', 'SampleTime', num2str(2*Ts, 17), 'Position', [20 240 120 270]);

% DUT subsystem
dut = [mdl '/Interp2x'];
add_block('simulink/Ports & Subsystems/Subsystem', dut, 'Position', [200 120 400 300]);
delete_line(dut, 'In1/1', 'Out1/1'); delete_block([dut '/In1']); delete_block([dut '/Out1']);
add_block('hdlBasic/Counter', [dut '/sel'], 'cnt_type', 'Free running', 'n_bits', '1', 'arith_type', 'Unsigned', ...
    'explicit_period', 'Explicit', 'period', num2str(Ts, 17), 'Position', [300 400 350 440]);
pe = get_param('hdlBasic/Gateway In', 'DialogParameters'); sGwIn = pe.arith_type.Enum{startsWith(pe.arith_type.Enum, 'Signed')};
pe = get_param('hdlBasic/Convert', 'DialogParameters'); sCvt = pe.arith_type.Enum{startsWith(pe.arith_type.Enum, 'Signed')};
y0 = 40;
for c = {'I', 'Q'}
    p = c{1};
    add_block('simulink/Ports & Subsystems/In1', [dut '/in_' p], 'Position', [20 y0 50 y0+14]);
    % input: 8 scalar Gateway In (the vector gateway/convert blocks pass an invalid 'Signed' text to their inner
    % blocks, which then work as Unsigned), recombined into a vector
    add_block('simulink/Signal Routing/Demux', [dut '/idmx_' p], 'Outputs', '8', 'Position', [70 y0-40 75 y0+70]);
    add_block('simulink/Signal Routing/Mux', [dut '/gwin_' p], 'Inputs', '8', 'Position', [170 y0-40 175 y0+70]);
    for k = 1:8
        add_block('hdlBasic/Gateway In', sprintf('%s/gi_%s%d', dut, p, k-1), 'arith_type', sGwIn, 'n_bits', '16', 'bin_pt', '15', ...
            'quantization', 'Truncate', 'overflow', 'Saturate', 'period', num2str(2*Ts, 17), 'Position', [100 y0-40+14*k 140 y0-30+14*k]);
        add_line(dut, sprintf('idmx_%s/%d', p, k), sprintf('gi_%s%d/1', p, k-1));
        add_line(dut, sprintf('gi_%s%d/1', p, k-1), sprintf('gwin_%s/%d', p, k));
    end
    add_block('hdlSSR/Vector Up Sample', [dut '/up_' p], 'sg_ssr', '8', 'sample_ratio', '2', 'copy_samples', 'on', ...
        'sg_latency', '0', 'Position', [200 y0-5 260 y0+25]);
    add_block('simulink/Signal Routing/Demux', [dut '/dmx_' p], 'Outputs', '8', 'Position', [300 y0-40 305 y0+70]);
    add_block('simulink/Signal Routing/Mux', [dut '/lo_' p], 'Inputs', '4', 'Position', [350 y0-40 355 y0+10]);
    add_block('simulink/Signal Routing/Mux', [dut '/hi_' p], 'Inputs', '4', 'Position', [350 y0+20 355 y0+70]);
    add_block('hdlSSR/Vector Mux', [dut '/mux_' p], 'sg_ssr', '4', 'inputs', '2', 'sg_latency', '1', 'Position', [400 y0-30 450 y0+60]);
    add_block('hdlSSR/Vector FIR', [dut '/fir_' p], 'sg_ssr', '4', 'filter_type', 'Interpolation', 'interpolation_rate', '2', ...
        'coefficientvector', 'h_interp', 'coefficient_sign', 'Signed', 'quantization', 'Quantize_Only', ...
        'coefficient_width', '18', 'bestprecision', 'off', 'coefficient_fractional_bits', '16', ...
        'coefficient_structure', 'Inferred', 'output_rounding_mode', 'Non_Symmetric_Rounding_Up', 'output_width', '18', ...
        'Position', [500 y0-20 600 y0+50]);
    % output: 8 scalar Convert (Fix16_15, saturate) + 8 Gateway Out, recombined into a vector
    add_block('simulink/Signal Routing/Demux', [dut '/cvt_' p], 'Outputs', '8', 'Position', [620 y0-40 625 y0+70]);
    add_block('simulink/Signal Routing/Mux', [dut '/gwout_' p], 'Inputs', '8', 'Position', [790 y0-40 795 y0+70]);
    for k = 1:8
        add_block('hdlBasic/Convert', sprintf('%s/cv_%s%d', dut, p, k-1), 'arith_type', sCvt, 'n_bits', '16', 'bin_pt', '15', ...
            'quantization', 'Truncate', 'overflow', 'Saturate', 'latency', '1', 'Position', [650 y0-40+14*k 690 y0-30+14*k]);
        add_block('hdlBasic/Gateway Out', sprintf('%s/go_%s%d', dut, p, k-1), 'Position', [720 y0-40+14*k 760 y0-30+14*k]);
        add_line(dut, sprintf('cvt_%s/%d', p, k), sprintf('cv_%s%d/1', p, k-1));
        add_line(dut, sprintf('cv_%s%d/1', p, k-1), sprintf('go_%s%d/1', p, k-1));
        add_line(dut, sprintf('go_%s%d/1', p, k-1), sprintf('gwout_%s/%d', p, k));
    end
    add_block('simulink/Ports & Subsystems/Out1', [dut '/out_' p], 'Position', [840 y0 870 y0+14]);
    add_line(dut, ['in_' p '/1'], ['idmx_' p '/1']);
    add_line(dut, ['gwin_' p '/1'], ['up_' p '/1']);
    add_line(dut, ['up_' p '/1'], ['dmx_' p '/1']);
    for k = 1:4
        add_line(dut, sprintf('dmx_%s/%d', p, k), sprintf('lo_%s/%d', p, k));
        add_line(dut, sprintf('dmx_%s/%d', p, k+4), sprintf('hi_%s/%d', p, k));
    end
    add_line(dut, 'sel/1', ['mux_' p '/1']);
    add_line(dut, ['lo_' p '/1'], ['mux_' p '/2']);
    add_line(dut, ['hi_' p '/1'], ['mux_' p '/3']);
    % Vector FIR ports: in 1 = tvalid, in 2 = tdata; out 1 = tready, out 2 = tvalid, out 3 = tdata
    add_block('hdlBasic/Constant', [dut '/vld_' p], 'const', '1', 'arith_type', 'Boolean', 'explicit_period', 'on', ...
        'period', num2str(Ts, 17), 'Position', [440 y0+70 480 y0+90]);
    add_line(dut, ['vld_' p '/1'], ['fir_' p '/1']);
    add_line(dut, ['mux_' p '/1'], ['fir_' p '/2']);
    add_line(dut, ['fir_' p '/3'], ['cvt_' p '/1']);
    add_block('simulink/Sinks/Terminator', [dut '/trdy_' p], 'Position', [640 y0+60 660 y0+75]);
    add_line(dut, ['fir_' p '/1'], ['trdy_' p '/1']);
    add_block('hdlBasic/Gateway Out', [dut '/gwv_' p], 'Position', [640 y0+90 690 y0+110]);
    add_line(dut, ['fir_' p '/2'], ['gwv_' p '/1']);
    add_block('simulink/Ports & Subsystems/Out1', [dut '/vout_' p], 'Position', [740 y0+95 770 y0+109]);
    add_line(dut, ['gwv_' p '/1'], ['vout_' p '/1']);
    add_line(dut, ['gwout_' p '/1'], ['out_' p '/1']);
    y0 = y0 + 200;
end
% diagnostic output: what the I input gateways deliver (to check that negative values get in)
add_block('hdlSSR/Vector Real Gateway Out', [dut '/dbg_gwout'], 'sg_ssr', '8', 'Position', [240 120 300 150]);
add_line(dut, 'gwin_I/1', 'dbg_gwout/1');
add_block('simulink/Ports & Subsystems/Out1', [dut '/dbg_in_I'], 'Position', [340 128 370 142]);
add_line(dut, 'dbg_gwout/1', 'dbg_in_I/1');
add_line(mdl, 'stimI/1', 'Interp2x/1'); add_line(mdl, 'stimQ/1', 'Interp2x/2');
add_block('simulink/Sinks/To Workspace', [mdl '/outI'], 'VariableName', 'outI', 'SaveFormat', 'Array', 'SampleTime', num2str(Ts, 17), 'Position', [480 140 560 170]);
add_block('simulink/Sinks/To Workspace', [mdl '/outQ'], 'VariableName', 'outQ', 'SaveFormat', 'Array', 'SampleTime', num2str(Ts, 17), 'Position', [480 240 560 270]);
add_line(mdl, 'Interp2x/1', 'outI/1'); add_line(mdl, 'Interp2x/3', 'outQ/1');   % outports: out_I, vout_I, out_Q, vout_Q
add_block('simulink/Sinks/To Workspace', [mdl '/validI'], 'VariableName', 'validI', 'SaveFormat', 'Array', 'SampleTime', num2str(Ts, 17), 'Position', [480 320 560 350]);
add_line(mdl, 'Interp2x/2', 'validI/1');
add_block('simulink/Sinks/Terminator', [mdl '/term'], 'Position', [480 380 500 400]);
add_line(mdl, 'Interp2x/4', 'term/1');
add_block('simulink/Sinks/To Workspace', [mdl '/dbgI'], 'VariableName', 'dbgI', 'SaveFormat', 'Array', 'SampleTime', num2str(2*Ts, 17), 'Position', [480 420 560 450]);
add_line(mdl, 'Interp2x/5', 'dbgI/1');

% Hub settings for this model: system clock 38.4 MHz, the Interp2x subsystem as the IP to generate
ud = get_param(hub, 'UserData');
ud.saved.shared.simulink_period = '2.6041666666666667e-08';
ud.saved.compilation.target1.subsystem     = 'interp2x_tb/Interp2x';
ud.saved.compilation.target1.sysclk_period = '26.041666666666668';
ud.saved.compilation.target1.directory     = './netlist_interp2x';
ud.saved.compilation.target1.clock_wrapper = 'Expose Clock Ports';
set_param(hub, 'UserData', ud);
try
    set_param(hub, 'SubsystemName', 'Interp2x', 'BlockHierPath', dut, 'TargetDirectory', './netlist_interp2x', ...
        'IpName', 'interp2x', 'sysclk_period', '26.041666666666668', 'simulink_period', '2.6041666666666667e-08', ...
        'clock_wrapper', 'Expose Clock Ports');
catch e
    fprintf('Hub dialog settings: %s\n', e.message);
end
save_system(mdl, fullfile(here, [mdl '.slx']));
fprintf('saved %s\n', fullfile(here, [mdl '.slx']));

% check that every inner block kept the Signed type
b = find_system(dut, 'LookUnderMasks', 'all', 'FollowLinks', 'on', 'RegExp', 'on', 'Name', '^(gi_|cv_)');
for k = 1:numel(b), v = get_param(b{k}, 'arith_type'); if ~startsWith(v, 'Signed  '), fprintf('TYPE PROBLEM %s [%s]\n', b{k}, v); end, end
fprintf('checked %d scalar gateways/converters\n', numel(b));
% compile check (sample times and dimensions)
try
    set_param(mdl, 'SimulationCommand', 'update');
    fprintf('update diagram: OK\n');
    ph = get_param([dut '/fir_I'], 'PortHandles');
    fprintf('FIR out dims: %s, sample time: %s\n', mat2str(get_param(ph.Outport, 'CompiledPortDimensions')), ...
        mat2str(get_param(ph.Outport, 'CompiledSampleTime')));
    ph = get_param([dut '/mux_I'], 'PortHandles');
    fprintf('Mux out dims: %s, sample time: %s\n', mat2str(get_param(ph.Outport, 'CompiledPortDimensions')), ...
        mat2str(get_param(ph.Outport, 'CompiledSampleTime')));
catch e
    fprintf('update diagram failed: %s\n', e.message);
end
