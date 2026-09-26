
str_tsim = num2str(T_sim);
str_tfpga = num2str(T_fpga);

% LFSR block
caminho_sub = [novo_modelo, '/LFSR_Tx'];
add_block('built-in/SubSystem', caminho_sub, 'Position', [-985, 234, -905, 346]);

% --- Instanciar reset_h ---
blk = [caminho_sub, '/reset_h'];
add_block('built-in/Inport', blk, 'Position', [-15, 23, 15, 37]);

% --- Instanciar m_ready ---
blk = [caminho_sub, '/m_ready'];
add_block('built-in/Inport', blk, 'Position', [-20, 173, 10, 187]);

% --- Instanciar seed_in ---
blk = [caminho_sub, '/seed_in'];
add_block('built-in/Inport', blk, 'Position', [-15, -87, 15, -73]);

% --- Instanciar load_in ---
blk = [caminho_sub, '/load_in'];
add_block('built-in/Inport', blk, 'Position', [-15, -27, 15, -13]);

% --- Instanciar Constant ---
blk = [caminho_sub, '/Constant'];
add_block('hdlBasic/Constant', blk, 'Position', [160, 132, 190, 158]);
try set_param(blk, 'const', '4095'); catch; end
try set_param(blk, 'gui_display_data_type', 'Fixed-point'); catch; end
try set_param(blk, 'arith_type', 'Unsigned'); catch; end
try set_param(blk, 'bin_pt', '0'); catch; end
try set_param(blk, 'n_bits', '13'); catch; end
try set_param(blk, 'explicit_period', 'on'); catch; end
try set_param(blk, 'period', 'T_sim'); catch; end

% --- Instanciar Counter ---
blk = [caminho_sub, '/Counter'];
add_block('hdlBasic/Counter', blk, 'Position', [145, 70, 205, 105]);
try set_param(blk, 'cnt_type', 'Count limited'); catch; end
try set_param(blk, 'cnt_to', '4095'); catch; end
try set_param(blk, 'operation', 'Up'); catch; end
try set_param(blk, 'start_count', '0'); catch; end
try set_param(blk, 'cnt_by_val', '1'); catch; end
try set_param(blk, 'arith_type', 'Unsigned'); catch; end
try set_param(blk, 'bin_pt', '0'); catch; end
try set_param(blk, 'n_bits', '13'); catch; end
try set_param(blk, 'load_pin', 'off'); catch; end
try set_param(blk, 'rst', 'on'); catch; end
try set_param(blk, 'en', 'on'); catch; end
try set_param(blk, 'explicit_period', 'Explicit'); catch; end
try set_param(blk, 'period', 'T_sim'); catch; end
try set_param(blk, 'use_behavioral_HDL', 'off'); catch; end
try set_param(blk, 'implementation', 'Fabric'); catch; end
try set_param(blk, 'block_width', '531'); catch; end
try set_param(blk, 'block_height', '1023'); catch; end

% --- Instanciar LFSR ---
blk = [caminho_sub, '/LFSR'];
add_block('hdlBasic/LFSR', blk, 'Position', [420, -109, 485, 129]);
try set_param(blk, 'lfsr_type', 'Galois'); catch; end
try set_param(blk, 'gate_type', 'XNOR'); catch; end
try set_param(blk, 'n_bits', '16'); catch; end
try set_param(blk, 'maxpolynomial', 'on'); catch; end
try set_param(blk, 'polynomial', '''6805'''); catch; end
try set_param(blk, 'rst_value', '''ACE1'''); catch; end
try set_param(blk, 'rst', 'on'); catch; end
try set_param(blk, 'en', 'on'); catch; end
try set_param(blk, 'reloadable_seed', 'on'); catch; end
try set_param(blk, 'input_type', 'on'); catch; end
try set_param(blk, 'output_type', 'on'); catch; end
try set_param(blk, 'arith_type', 'Unsigned'); catch; end
try set_param(blk, 'bin_pt', '0'); catch; end
try set_param(blk, 'explicit_period', 'on'); catch; end
try set_param(blk, 'period', 'T_sim'); catch; end
set_param(blk, 'gate_type', 'XNOR');

% --- Instanciar Logical ---
blk = [caminho_sub, '/Logical'];
add_block('hdlBasic/Logical', blk, 'Position', [330, 22, 380, 53]);
try set_param(blk, 'logical_function', 'OR'); catch; end
try set_param(blk, 'inputs', '2'); catch; end
try set_param(blk, 'en', 'off'); catch; end
try set_param(blk, 'latency', '0'); catch; end
try set_param(blk, 'precision', 'Full'); catch; end
try set_param(blk, 'align_bp', 'on'); catch; end

% --- Instanciar Relational ---
blk = [caminho_sub, '/Relational'];
add_block('hdlBasic/Relational', blk, 'Position', [235, 82, 280, 118]);
try set_param(blk, 'mode', 'a=b'); catch; end
try set_param(blk, 'op_type', 'Bool'); catch; end
try set_param(blk, 'en', 'off'); catch; end
try set_param(blk, 'latency', '0'); catch; end

% --- Instanciar counter_lfsr ---
blk = [caminho_sub, '/counter_lfsr'];
add_block('hdlBasic/Gateway Out', blk, 'Position', [240, 202, 275, 218]);
try set_param(blk, 'inherit_from_input', 'on'); catch; end
try set_param(blk, 'bool_to_boolean', 'off'); catch; end
try set_param(blk, 'hdl_port', 'off'); catch; end
try set_param(blk, 'rows', '1'); catch; end
try set_param(blk, 'columns', '1'); catch; end
try set_param(blk, 'UseAsDAC', 'off'); catch; end
try set_param(blk, 'DACChannel', '''1'''); catch; end
try set_param(blk, 'interface', 'None'); catch; end
try set_param(blk, 'automatic_assignment', 'on'); catch; end
try set_param(blk, 'address_offset', 'hex2dec(''00'')'); catch; end
try set_param(blk, 'intf_name', ''''''); catch; end
try set_param(blk, 'intf_description', ''''''); catch; end
try set_param(blk, 'timing_constraint', 'None'); catch; end
try set_param(blk, 'locs_specified', 'off'); catch; end
try set_param(blk, 'LOCs', '{}'); catch; end
try set_param(blk, 'io_standard', '{}'); catch; end
try set_param(blk, 'sginterface', ''); catch; end
try set_param(blk, 'block_config', 'sysgen:gateway_out_config'); catch; end
try set_param(blk, 'block_width_w', '590'); catch; end
try set_param(blk, 'block_height_w', '620'); catch; end
try set_param(blk, 'block_width', '620'); catch; end
try set_param(blk, 'block_height', '750'); catch; end

% --- Instanciar end_lfsr_seq ---
blk = [caminho_sub, '/end_lfsr_seq'];
add_block('hdlBasic/Gateway Out', blk, 'Position', [310, 137, 345, 153]);
try set_param(blk, 'inherit_from_input', 'on'); catch; end
try set_param(blk, 'bool_to_boolean', 'off'); catch; end
try set_param(blk, 'hdl_port', 'off'); catch; end
try set_param(blk, 'rows', '1'); catch; end
try set_param(blk, 'columns', '1'); catch; end
try set_param(blk, 'UseAsDAC', 'off'); catch; end
try set_param(blk, 'DACChannel', '''1'''); catch; end
try set_param(blk, 'interface', 'None'); catch; end
try set_param(blk, 'automatic_assignment', 'on'); catch; end
try set_param(blk, 'address_offset', 'hex2dec(''00'')'); catch; end
try set_param(blk, 'intf_name', ''''''); catch; end
try set_param(blk, 'intf_description', ''''''); catch; end
try set_param(blk, 'timing_constraint', 'None'); catch; end
try set_param(blk, 'locs_specified', 'off'); catch; end
try set_param(blk, 'LOCs', '{}'); catch; end
try set_param(blk, 'io_standard', '{}'); catch; end
try set_param(blk, 'sginterface', ''); catch; end
try set_param(blk, 'maskContainerNames', 'group4'); catch; end
try set_param(blk, 'block_config', 'sysgen:gateway_out_config'); catch; end
try set_param(blk, 'block_width_w', '590'); catch; end
try set_param(blk, 'block_height_w', '620'); catch; end
try set_param(blk, 'block_width', '620'); catch; end
try set_param(blk, 'block_height', '750'); catch; end

% --- Instanciar load ---
blk = [caminho_sub, '/load'];
add_block('hdlBasic/Gateway In', blk, 'Position', [85, -30, 110, -10]);
try set_param(blk, 'gui_display_data_type', 'Boolean'); catch; end
try set_param(blk, 'arith_type', 'Boolean'); catch; end
try set_param(blk, 'n_bits', '16'); catch; end
try set_param(blk, 'bin_pt', '14'); catch; end
try set_param(blk, 'preci_type', 'Single'); catch; end
try set_param(blk, 'exp_width', '8'); catch; end
try set_param(blk, 'frac_width', '24'); catch; end
try set_param(blk, 'rows', '1'); catch; end
try set_param(blk, 'columns', '1'); catch; end
try set_param(blk, 'quantization', 'Round  (unbiased: +/- Inf)'); catch; end
try set_param(blk, 'overflow', 'Saturate'); catch; end
try set_param(blk, 'period', 'T_sim'); catch; end
try set_param(blk, 'UseAsADC', 'off'); catch; end
try set_param(blk, 'ADCChannel', '''1'''); catch; end
try set_param(blk, 'interface', 'None'); catch; end
try set_param(blk, 'automatic_assignment', 'on'); catch; end
try set_param(blk, 'address_offset', 'hex2dec(''00'')'); catch; end
try set_param(blk, 'intf_name', ''''''); catch; end
try set_param(blk, 'intf_description', ''''''); catch; end
try set_param(blk, 'default_value', '0'); catch; end
try set_param(blk, 'timing_constraint', 'None'); catch; end
try set_param(blk, 'locs_specified', 'off'); catch; end
try set_param(blk, 'LOCs', '{}'); catch; end
try set_param(blk, 'io_standard', '{}'); catch; end
try set_param(blk, 'inherit_from_input', 'off'); catch; end
try set_param(blk, 'hdl_port', 'on'); catch; end
try set_param(blk, 'sginterface', ''); catch; end
try set_param(blk, 'param_sync_needed', ''); catch; end
try set_param(blk, 'maskContainerNames', 'group4'); catch; end
try set_param(blk, 'block_config', 'sysgen:gateway_in_config'); catch; end
try set_param(blk, 'block_width_w', '590'); catch; end
try set_param(blk, 'block_height_w', '620'); catch; end
try set_param(blk, 'block_width', '640'); catch; end
try set_param(blk, 'block_height', '850'); catch; end

% --- Instanciar m_tdata ---
blk = [caminho_sub, '/m_tdata'];
add_block('hdlBasic/Gateway Out', blk, 'Position', [540, 2, 575, 18]);
try set_param(blk, 'inherit_from_input', 'on'); catch; end
try set_param(blk, 'bool_to_boolean', 'off'); catch; end
try set_param(blk, 'hdl_port', 'on'); catch; end
try set_param(blk, 'rows', '1'); catch; end
try set_param(blk, 'columns', '1'); catch; end
try set_param(blk, 'UseAsDAC', 'off'); catch; end
try set_param(blk, 'DACChannel', '''1'''); catch; end
try set_param(blk, 'interface', 'None'); catch; end
try set_param(blk, 'automatic_assignment', 'on'); catch; end
try set_param(blk, 'address_offset', 'hex2dec(''00'')'); catch; end
try set_param(blk, 'intf_name', ''''''); catch; end
try set_param(blk, 'intf_description', ''''''); catch; end
try set_param(blk, 'timing_constraint', 'None'); catch; end
try set_param(blk, 'locs_specified', 'off'); catch; end
try set_param(blk, 'LOCs', '{}'); catch; end
try set_param(blk, 'io_standard', '{}'); catch; end
try set_param(blk, 'sginterface', ''); catch; end
try set_param(blk, 'maskContainerNames', 'group4'); catch; end
try set_param(blk, 'block_config', 'sysgen:gateway_out_config'); catch; end
try set_param(blk, 'block_width_w', '590'); catch; end
try set_param(blk, 'block_height_w', '620'); catch; end
try set_param(blk, 'block_width', '620'); catch; end
try set_param(blk, 'block_height', '750'); catch; end

% --- Instanciar m_tready ---
blk = [caminho_sub, '/m_tready'];
add_block('hdlBasic/Gateway In', blk, 'Position', [75, 170, 100, 190]);
try set_param(blk, 'gui_display_data_type', 'Boolean'); catch; end
try set_param(blk, 'arith_type', 'Boolean'); catch; end
try set_param(blk, 'rows', '1'); catch; end
try set_param(blk, 'columns', '1'); catch; end
try set_param(blk, 'period', 'T_sim'); catch; end
try set_param(blk, 'UseAsADC', 'off'); catch; end
try set_param(blk, 'ADCChannel', '''1'''); catch; end
try set_param(blk, 'interface', 'None'); catch; end
try set_param(blk, 'automatic_assignment', 'on'); catch; end
try set_param(blk, 'address_offset', 'hex2dec(''00'')'); catch; end
try set_param(blk, 'intf_name', ''''''); catch; end
try set_param(blk, 'intf_description', ''''''); catch; end
try set_param(blk, 'default_value', '0'); catch; end
try set_param(blk, 'timing_constraint', 'None'); catch; end
try set_param(blk, 'locs_specified', 'off'); catch; end
try set_param(blk, 'LOCs', '{}'); catch; end
try set_param(blk, 'io_standard', '{}'); catch; end
try set_param(blk, 'inherit_from_input', 'off'); catch; end
try set_param(blk, 'hdl_port', 'on'); catch; end
try set_param(blk, 'sginterface', ''); catch; end
try set_param(blk, 'maskContainerNames', 'group4'); catch; end
try set_param(blk, 'block_config', 'sysgen:gateway_in_config'); catch; end
try set_param(blk, 'block_width_w', '590'); catch; end
try set_param(blk, 'block_height_w', '620'); catch; end
try set_param(blk, 'block_width', '640'); catch; end
try set_param(blk, 'block_height', '850'); catch; end

% --- Instanciar m_tvalid ---
blk = [caminho_sub, '/m_tvalid'];
add_block('hdlBasic/Gateway Out', blk, 'Position', [540, 172, 575, 188]);
try set_param(blk, 'inherit_from_input', 'on'); catch; end
try set_param(blk, 'bool_to_boolean', 'off'); catch; end
try set_param(blk, 'hdl_port', 'on'); catch; end
try set_param(blk, 'rows', '1'); catch; end
try set_param(blk, 'columns', '1'); catch; end
try set_param(blk, 'UseAsDAC', 'off'); catch; end
try set_param(blk, 'DACChannel', '''1'''); catch; end
try set_param(blk, 'interface', 'None'); catch; end
try set_param(blk, 'automatic_assignment', 'on'); catch; end
try set_param(blk, 'address_offset', 'hex2dec(''00'')'); catch; end
try set_param(blk, 'intf_name', ''''''); catch; end
try set_param(blk, 'intf_description', ''''''); catch; end
try set_param(blk, 'timing_constraint', 'None'); catch; end
try set_param(blk, 'locs_specified', 'off'); catch; end
try set_param(blk, 'LOCs', '{}'); catch; end
try set_param(blk, 'io_standard', '{}'); catch; end
try set_param(blk, 'sginterface', ''); catch; end
try set_param(blk, 'maskContainerNames', 'group4'); catch; end
try set_param(blk, 'block_config', 'sysgen:gateway_out_config'); catch; end
try set_param(blk, 'block_width_w', '590'); catch; end
try set_param(blk, 'block_height_w', '620'); catch; end
try set_param(blk, 'block_width', '620'); catch; end
try set_param(blk, 'block_height', '750'); catch; end

% --- Instanciar reset ---
blk = [caminho_sub, '/reset'];
add_block('hdlBasic/Gateway In', blk, 'Position', [85, 20, 110, 40]);
try set_param(blk, 'gui_display_data_type', 'Boolean'); catch; end
try set_param(blk, 'arith_type', 'Boolean'); catch; end
try set_param(blk, 'rows', '1'); catch; end
try set_param(blk, 'columns', '1'); catch; end
try set_param(blk, 'period', 'T_sim'); catch; end
try set_param(blk, 'UseAsADC', 'off'); catch; end
try set_param(blk, 'ADCChannel', '''1'''); catch; end
try set_param(blk, 'interface', 'None'); catch; end
try set_param(blk, 'automatic_assignment', 'on'); catch; end
try set_param(blk, 'address_offset', 'hex2dec(''00'')'); catch; end
try set_param(blk, 'intf_name', ''''''); catch; end
try set_param(blk, 'intf_description', ''''''); catch; end
try set_param(blk, 'default_value', '0'); catch; end
try set_param(blk, 'timing_constraint', 'None'); catch; end
try set_param(blk, 'locs_specified', 'off'); catch; end
try set_param(blk, 'LOCs', '{}'); catch; end
try set_param(blk, 'io_standard', '{}'); catch; end
try set_param(blk, 'inherit_from_input', 'off'); catch; end
try set_param(blk, 'hdl_port', 'on'); catch; end
try set_param(blk, 'sginterface', ''); catch; end
try set_param(blk, 'maskContainerNames', 'group4'); catch; end
try set_param(blk, 'block_config', 'sysgen:gateway_in_config'); catch; end
try set_param(blk, 'block_width_w', '590'); catch; end
try set_param(blk, 'block_height_w', '620'); catch; end
try set_param(blk, 'block_width', '640'); catch; end
try set_param(blk, 'block_height', '850'); catch; end

% --- Instanciar seed ---
blk = [caminho_sub, '/seed'];
add_block('hdlBasic/Gateway In', blk, 'Position', [85, -90, 110, -70]);
try set_param(blk, 'gui_display_data_type', 'Fixed-point'); catch; end
try set_param(blk, 'arith_type', 'Unsigned'); catch; end
try set_param(blk, 'bin_pt', '0'); catch; end
try set_param(blk, 'n_bits', '16'); catch; end
try set_param(blk, 'rows', '1'); catch; end
try set_param(blk, 'columns', '1'); catch; end
try set_param(blk, 'quantization', 'Round  (unbiased: +/- Inf)'); catch; end
try set_param(blk, 'overflow', 'Saturate'); catch; end
try set_param(blk, 'period', 'T_sim'); catch; end
try set_param(blk, 'UseAsADC', 'off'); catch; end
try set_param(blk, 'ADCChannel', '''1'''); catch; end
try set_param(blk, 'interface', 'None'); catch; end
try set_param(blk, 'automatic_assignment', 'on'); catch; end
try set_param(blk, 'address_offset', 'hex2dec(''00'')'); catch; end
try set_param(blk, 'intf_name', ''''''); catch; end
try set_param(blk, 'intf_description', ''''''); catch; end
try set_param(blk, 'default_value', '0'); catch; end
try set_param(blk, 'timing_constraint', 'None'); catch; end
try set_param(blk, 'locs_specified', 'off'); catch; end
try set_param(blk, 'LOCs', '{}'); catch; end
try set_param(blk, 'io_standard', '{}'); catch; end
try set_param(blk, 'inherit_from_input', 'off'); catch; end
try set_param(blk, 'hdl_port', 'on'); catch; end
try set_param(blk, 'sginterface', ''); catch; end
try set_param(blk, 'maskContainerNames', 'group4'); catch; end
try set_param(blk, 'block_config', 'sysgen:gateway_in_config'); catch; end
try set_param(blk, 'block_width_w', '590'); catch; end
try set_param(blk, 'block_height_w', '620'); catch; end
try set_param(blk, 'block_width', '640'); catch; end
try set_param(blk, 'block_height', '850'); catch; end

% --- Instanciar m_data ---
blk = [caminho_sub, '/m_data'];
add_block('built-in/Outport', blk, 'Position', [660, 3, 690, 17]);

% --- Instanciar m_valid ---
blk = [caminho_sub, '/m_valid'];
add_block('built-in/Outport', blk, 'Position', [660, 173, 690, 187]);

% Lines

add_line(caminho_sub, 'Relational/1', 'Logical/2', 'autorouting', 'on');
add_line(caminho_sub, 'Relational/1', 'end_lfsr_seq/1', 'autorouting', 'on');

add_line(caminho_sub, 'Logical/1', 'LFSR/3', 'autorouting', 'on');

add_line(caminho_sub, 'reset/1', 'Logical/1', 'autorouting', 'on');
add_line(caminho_sub, 'reset/1', 'Counter/1', 'autorouting', 'on');

add_line(caminho_sub, 'Constant/1', 'Relational/2', 'autorouting', 'on');

add_line(caminho_sub, 'Counter/1', 'Relational/1', 'autorouting', 'on');
add_line(caminho_sub, 'Counter/1', 'counter_lfsr/1', 'autorouting', 'on');

add_line(caminho_sub, 'm_tvalid/1', 'm_valid/1', 'autorouting', 'on');

add_line(caminho_sub, 'seed_in/1', 'seed/1', 'autorouting', 'on');
add_line(caminho_sub, 'load_in/1', 'load/1', 'autorouting', 'on');
add_line(caminho_sub, 'm_tdata/1', 'm_data/1', 'autorouting', 'on');
add_line(caminho_sub, 'm_ready/1', 'm_tready/1', 'autorouting', 'on');

add_line(caminho_sub, 'm_tready/1', 'Counter/2', 'autorouting', 'on');
add_line(caminho_sub, 'm_tready/1', 'LFSR/4', 'autorouting', 'on');
add_line(caminho_sub, 'm_tready/1', 'm_tvalid/1', 'autorouting', 'on');

add_line(caminho_sub, 'reset_h/1', 'reset/1', 'autorouting', 'on');
add_line(caminho_sub, 'LFSR/1', 'm_tdata/1', 'autorouting', 'on');
add_line(caminho_sub, 'load/1', 'LFSR/2', 'autorouting', 'on');
add_line(caminho_sub, 'seed/1', 'LFSR/1', 'autorouting', 'on');

pause(2);

% QAM Mapper
caminho_sub = [novo_modelo, '/QAM_Mapper'];
add_block('built-in/SubSystem', caminho_sub, 'Position', [-820, 233, -745, 347]);

blk = [caminho_sub, '/data_in'];
add_block('built-in/Inport', blk, 'Position', [20, 48, 50, 62]);
set_param(blk, 'Port', '1');

% --- Instanciar s_valid ---
blk = [caminho_sub, '/s_valid'];
add_block('built-in/Inport', blk, 'Position', [20, 98, 50, 112]);
set_param(blk, 'Port', '2');

% --- Instanciar Concat ---
blk = [caminho_sub, '/Concat'];
add_block('hdlBasic/Concat', blk, 'Position', [440, 45, 470, 570]);
try set_param(blk, 'num_inputs', '8'); catch; end

% --- Instanciar Delay ---
blk = [caminho_sub, '/Delay'];
add_block('hdlBasic/Delay', blk, 'Position', [149, 150, 171, 180]);
set_param(blk, 'Orientation', 'down');
try set_param(blk, 'rst', 'off'); catch; end
try set_param(blk, 'en', 'off'); catch; end
try set_param(blk, 'latency', '1'); catch; end
try set_param(blk, 'reg_retiming', 'off'); catch; end

% --- Instanciar ROM ---
blk = [caminho_sub, '/ROM'];
add_block('hdlBasic/ROM', blk, 'Position', [300, 46, 370, 79]);
try set_param(blk, 'depth', '4'); catch; end
try set_param(blk, 'initVector', 'qam4_lut'); catch; end
try set_param(blk, 'distributed_mem', 'Distributed memory'); catch; end
try set_param(blk, 'rst', 'on'); catch; end
try set_param(blk, 'init_reg', '0'); catch; end
try set_param(blk, 'en', 'on'); catch; end
try set_param(blk, 'latency', '1'); catch; end
try set_param(blk, 'gui_display_data_type', 'Fixed-point'); catch; end
try set_param(blk, 'arith_type', 'Unsigned'); catch; end
try set_param(blk, 'bin_pt', '0'); catch; end
try set_param(blk, 'n_bits', '32'); catch; end
try set_param(blk, 'optimize', 'Area'); catch; end
try set_param(blk, 'use_rpm', 'on'); catch; end
try set_param(blk, 'simulation_type', 'fast_sim'); catch; end


% --- Instanciar ROM1 ---
blk = [caminho_sub, '/ROM1'];
add_block('hdlBasic/ROM', blk, 'Position', [300, 116, 370, 149]);
try set_param(blk, 'depth', '4'); catch; end
try set_param(blk, 'initVector', 'qam4_lut'); catch; end
try set_param(blk, 'distributed_mem', 'Distributed memory'); catch; end
try set_param(blk, 'rst', 'on'); catch; end
try set_param(blk, 'init_reg', '0'); catch; end
try set_param(blk, 'en', 'on'); catch; end
try set_param(blk, 'latency', '1'); catch; end
try set_param(blk, 'gui_display_data_type', 'Fixed-point'); catch; end
try set_param(blk, 'arith_type', 'Unsigned'); catch; end
try set_param(blk, 'bin_pt', '0'); catch; end
try set_param(blk, 'n_bits', '32'); catch; end
try set_param(blk, 'optimize', 'Area'); catch; end
try set_param(blk, 'use_rpm', 'on'); catch; end
try set_param(blk, 'simulation_type', 'fast_sim'); catch; end


% --- Instanciar ROM2 ---
blk = [caminho_sub, '/ROM2'];
add_block('hdlBasic/ROM', blk, 'Position', [300, 186, 370, 219]);
try set_param(blk, 'depth', '4'); catch; end
try set_param(blk, 'initVector', 'qam4_lut'); catch; end
try set_param(blk, 'distributed_mem', 'Distributed memory'); catch; end
try set_param(blk, 'rst', 'on'); catch; end
try set_param(blk, 'init_reg', '0'); catch; end
try set_param(blk, 'en', 'on'); catch; end
try set_param(blk, 'latency', '1'); catch; end
try set_param(blk, 'gui_display_data_type', 'Fixed-point'); catch; end
try set_param(blk, 'arith_type', 'Unsigned'); catch; end
try set_param(blk, 'bin_pt', '0'); catch; end
try set_param(blk, 'n_bits', '32'); catch; end
try set_param(blk, 'optimize', 'Area'); catch; end
try set_param(blk, 'use_rpm', 'on'); catch; end
try set_param(blk, 'simulation_type', 'fast_sim'); catch; end


% --- Instanciar ROM3 ---
blk = [caminho_sub, '/ROM3'];
add_block('hdlBasic/ROM', blk, 'Position', [300, 256, 370, 289]);
try set_param(blk, 'depth', '4'); catch; end
try set_param(blk, 'initVector', 'qam4_lut'); catch; end
try set_param(blk, 'distributed_mem', 'Distributed memory'); catch; end
try set_param(blk, 'rst', 'on'); catch; end
try set_param(blk, 'init_reg', '0'); catch; end
try set_param(blk, 'en', 'on'); catch; end
try set_param(blk, 'latency', '1'); catch; end
try set_param(blk, 'gui_display_data_type', 'Fixed-point'); catch; end
try set_param(blk, 'arith_type', 'Unsigned'); catch; end
try set_param(blk, 'bin_pt', '0'); catch; end
try set_param(blk, 'n_bits', '32'); catch; end
try set_param(blk, 'optimize', 'Area'); catch; end
try set_param(blk, 'use_rpm', 'on'); catch; end
try set_param(blk, 'simulation_type', 'fast_sim'); catch; end


% --- Instanciar ROM4 ---
blk = [caminho_sub, '/ROM4'];
add_block('hdlBasic/ROM', blk, 'Position', [300, 326, 370, 359]);
try set_param(blk, 'depth', '4'); catch; end
try set_param(blk, 'initVector', 'qam4_lut'); catch; end
try set_param(blk, 'distributed_mem', 'Distributed memory'); catch; end
try set_param(blk, 'rst', 'on'); catch; end
try set_param(blk, 'init_reg', '0'); catch; end
try set_param(blk, 'en', 'on'); catch; end
try set_param(blk, 'latency', '1'); catch; end
try set_param(blk, 'gui_display_data_type', 'Fixed-point'); catch; end
try set_param(blk, 'arith_type', 'Unsigned'); catch; end
try set_param(blk, 'bin_pt', '0'); catch; end
try set_param(blk, 'n_bits', '32'); catch; end
try set_param(blk, 'optimize', 'Area'); catch; end
try set_param(blk, 'use_rpm', 'on'); catch; end
try set_param(blk, 'simulation_type', 'fast_sim'); catch; end


% --- Instanciar ROM5 ---
blk = [caminho_sub, '/ROM5'];
add_block('hdlBasic/ROM', blk, 'Position', [300, 396, 370, 429]);
try set_param(blk, 'depth', '4'); catch; end
try set_param(blk, 'initVector', 'qam4_lut'); catch; end
try set_param(blk, 'distributed_mem', 'Distributed memory'); catch; end
try set_param(blk, 'rst', 'on'); catch; end
try set_param(blk, 'init_reg', '0'); catch; end
try set_param(blk, 'en', 'on'); catch; end
try set_param(blk, 'latency', '1'); catch; end
try set_param(blk, 'gui_display_data_type', 'Fixed-point'); catch; end
try set_param(blk, 'arith_type', 'Unsigned'); catch; end
try set_param(blk, 'bin_pt', '0'); catch; end
try set_param(blk, 'n_bits', '32'); catch; end
try set_param(blk, 'optimize', 'Area'); catch; end
try set_param(blk, 'use_rpm', 'on'); catch; end
try set_param(blk, 'simulation_type', 'fast_sim'); catch; end


% --- Instanciar ROM6 ---
blk = [caminho_sub, '/ROM6'];
add_block('hdlBasic/ROM', blk, 'Position', [300, 466, 370, 499]);
try set_param(blk, 'depth', '4'); catch; end
try set_param(blk, 'initVector', 'qam4_lut'); catch; end
try set_param(blk, 'distributed_mem', 'Distributed memory'); catch; end
try set_param(blk, 'rst', 'on'); catch; end
try set_param(blk, 'init_reg', '0'); catch; end
try set_param(blk, 'en', 'on'); catch; end
try set_param(blk, 'latency', '1'); catch; end
try set_param(blk, 'gui_display_data_type', 'Fixed-point'); catch; end
try set_param(blk, 'arith_type', 'Unsigned'); catch; end
try set_param(blk, 'bin_pt', '0'); catch; end
try set_param(blk, 'n_bits', '32'); catch; end
try set_param(blk, 'optimize', 'Area'); catch; end
try set_param(blk, 'use_rpm', 'on'); catch; end
try set_param(blk, 'simulation_type', 'fast_sim'); catch; end


% --- Instanciar ROM7 ---
blk = [caminho_sub, '/ROM7'];
add_block('hdlBasic/ROM', blk, 'Position', [300, 536, 370, 569]);
try set_param(blk, 'depth', '4'); catch; end
try set_param(blk, 'initVector', 'qam4_lut'); catch; end
try set_param(blk, 'distributed_mem', 'Distributed memory'); catch; end
try set_param(blk, 'rst', 'on'); catch; end
try set_param(blk, 'init_reg', '0'); catch; end
try set_param(blk, 'en', 'on'); catch; end
try set_param(blk, 'latency', '1'); catch; end
try set_param(blk, 'gui_display_data_type', 'Fixed-point'); catch; end
try set_param(blk, 'arith_type', 'Unsigned'); catch; end
try set_param(blk, 'bin_pt', '0'); catch; end
try set_param(blk, 'n_bits', '32'); catch; end
try set_param(blk, 'optimize', 'Area'); catch; end
try set_param(blk, 'use_rpm', 'on'); catch; end
try set_param(blk, 'simulation_type', 'fast_sim'); catch; end


% --- Instanciar Reinterpret1 ---
blk = [caminho_sub, '/Reinterpret1'];
add_block('hdlBasic/Reinterpret', blk, 'Position', [475, -51, 530, -19]);
try set_param(blk, 'force_arith_type', 'on'); catch; end
try set_param(blk, 'arith_type', 'Signed  (2''s comp)'); catch; end
try set_param(blk, 'force_bin_pt', 'on'); catch; end
try set_param(blk, 'bin_pt', '15'); catch; end

% --- Instanciar Slice ---
blk = [caminho_sub, '/Slice'];
add_block('hdlBasic/Slice', blk, 'Position', [220, 40, 250, 70]);
try set_param(blk, 'nbits', '2'); catch; end
try set_param(blk, 'boolean_output', 'off'); catch; end
try set_param(blk, 'mode', 'Lower Bit Location + Width'); catch; end
try set_param(blk, 'bit1', '0'); catch; end
try set_param(blk, 'base1', 'MSB of Input'); catch; end
try set_param(blk, 'bit0', '0'); catch; end
try set_param(blk, 'base0', 'LSB of Input'); catch; end

% --- Instanciar Slice1 ---
blk = [caminho_sub, '/Slice1'];
add_block('hdlBasic/Slice', blk, 'Position', [220, 110, 250, 140]);
try set_param(blk, 'nbits', '2'); catch; end
try set_param(blk, 'boolean_output', 'off'); catch; end
try set_param(blk, 'mode', 'Lower Bit Location + Width'); catch; end
try set_param(blk, 'bit1', '0'); catch; end
try set_param(blk, 'base1', 'MSB of Input'); catch; end
try set_param(blk, 'bit0', '2'); catch; end
try set_param(blk, 'base0', 'LSB of Input'); catch; end

% --- Instanciar Slice2 ---
blk = [caminho_sub, '/Slice2'];
add_block('hdlBasic/Slice', blk, 'Position', [220, 180, 250, 210]);
try set_param(blk, 'nbits', '2'); catch; end
try set_param(blk, 'boolean_output', 'off'); catch; end
try set_param(blk, 'mode', 'Lower Bit Location + Width'); catch; end
try set_param(blk, 'bit1', '0'); catch; end
try set_param(blk, 'base1', 'MSB of Input'); catch; end
try set_param(blk, 'bit0', '4'); catch; end
try set_param(blk, 'base0', 'LSB of Input'); catch; end

% --- Instanciar Slice3 ---
blk = [caminho_sub, '/Slice3'];
add_block('hdlBasic/Slice', blk, 'Position', [220, 250, 250, 280]);
try set_param(blk, 'nbits', '2'); catch; end
try set_param(blk, 'boolean_output', 'off'); catch; end
try set_param(blk, 'mode', 'Lower Bit Location + Width'); catch; end
try set_param(blk, 'bit1', '0'); catch; end
try set_param(blk, 'base1', 'MSB of Input'); catch; end
try set_param(blk, 'bit0', '6'); catch; end
try set_param(blk, 'base0', 'LSB of Input'); catch; end

% --- Instanciar Slice4 ---
blk = [caminho_sub, '/Slice4'];
add_block('hdlBasic/Slice', blk, 'Position', [220, 320, 250, 350]);
try set_param(blk, 'nbits', '2'); catch; end
try set_param(blk, 'boolean_output', 'off'); catch; end
try set_param(blk, 'mode', 'Lower Bit Location + Width'); catch; end
try set_param(blk, 'bit1', '0'); catch; end
try set_param(blk, 'base1', 'MSB of Input'); catch; end
try set_param(blk, 'bit0', '8'); catch; end
try set_param(blk, 'base0', 'LSB of Input'); catch; end

% --- Instanciar Slice5 ---
blk = [caminho_sub, '/Slice5'];
add_block('hdlBasic/Slice', blk, 'Position', [220, 390, 250, 420]);
try set_param(blk, 'nbits', '2'); catch; end
try set_param(blk, 'boolean_output', 'off'); catch; end
try set_param(blk, 'mode', 'Lower Bit Location + Width'); catch; end
try set_param(blk, 'bit1', '0'); catch; end
try set_param(blk, 'base1', 'MSB of Input'); catch; end
try set_param(blk, 'bit0', '10'); catch; end
try set_param(blk, 'base0', 'LSB of Input'); catch; end

% --- Instanciar Slice6 ---
blk = [caminho_sub, '/Slice6'];
add_block('hdlBasic/Slice', blk, 'Position', [220, 460, 250, 490]);
try set_param(blk, 'nbits', '2'); catch; end
try set_param(blk, 'boolean_output', 'off'); catch; end
try set_param(blk, 'mode', 'Lower Bit Location + Width'); catch; end
try set_param(blk, 'bit1', '0'); catch; end
try set_param(blk, 'base1', 'MSB of Input'); catch; end
try set_param(blk, 'bit0', '12'); catch; end
try set_param(blk, 'base0', 'LSB of Input'); catch; end

% --- Instanciar Slice7 ---
blk = [caminho_sub, '/Slice7'];
add_block('hdlBasic/Slice', blk, 'Position', [220, 530, 250, 560]);
try set_param(blk, 'nbits', '2'); catch; end
try set_param(blk, 'boolean_output', 'off'); catch; end
try set_param(blk, 'mode', 'Lower Bit Location + Width'); catch; end
try set_param(blk, 'bit1', '0'); catch; end
try set_param(blk, 'base1', 'MSB of Input'); catch; end
try set_param(blk, 'bit0', '14'); catch; end
try set_param(blk, 'base0', 'LSB of Input'); catch; end

% --- Instanciar Slice_Real1 ---
blk = [caminho_sub, '/Slice_Real1'];
add_block('hdlBasic/Slice', blk, 'Position', [420, -50, 460, -20]);
try set_param(blk, 'nbits', '16'); catch; end
try set_param(blk, 'boolean_output', 'off'); catch; end
try set_param(blk, 'mode', 'Lower Bit Location + Width'); catch; end
try set_param(blk, 'bit1', '0'); catch; end
try set_param(blk, 'base1', 'MSB of Input'); catch; end
try set_param(blk, 'bit0', '0'); catch; end
try set_param(blk, 'base0', 'LSB of Input'); catch; end

% --- Instanciar m_tdata ---
blk = [caminho_sub, '/m_tdata'];
add_block('hdlBasic/Gateway Out', blk, 'Position', [545, 300, 580, 320]);
try set_param(blk, 'inherit_from_input', 'off'); catch; end
try set_param(blk, 'bool_to_boolean', 'off'); catch; end
try set_param(blk, 'hdl_port', 'on'); catch; end
try set_param(blk, 'rows', '1'); catch; end
try set_param(blk, 'columns', '1'); catch; end
try set_param(blk, 'UseAsDAC', 'off'); catch; end
try set_param(blk, 'DACChannel', '''1'''); catch; end
try set_param(blk, 'interface', 'None'); catch; end
try set_param(blk, 'automatic_assignment', 'on'); catch; end
try set_param(blk, 'address_offset', 'hex2dec(''00'')'); catch; end
try set_param(blk, 'intf_name', ''''''); catch; end
try set_param(blk, 'intf_description', ''''''); catch; end
try set_param(blk, 'timing_constraint', 'None'); catch; end
try set_param(blk, 'locs_specified', 'off'); catch; end
try set_param(blk, 'LOCs', '{}'); catch; end
try set_param(blk, 'io_standard', '{}'); catch; end
try set_param(blk, 'sginterface', ''); catch; end
try set_param(blk, 'block_config', 'sysgen:gateway_out_config'); catch; end
try set_param(blk, 'block_width_w', '590'); catch; end
try set_param(blk, 'block_height_w', '620'); catch; end
try set_param(blk, 'block_width', '620'); catch; end
try set_param(blk, 'block_height', '750'); catch; end

% --- Instanciar m_tdata_0 ---
blk = [caminho_sub, '/m_tdata_0'];
add_block('hdlBasic/Gateway Out', blk, 'Position', [530, 15, 565, 35]);
try set_param(blk, 'inherit_from_input', 'off'); catch; end
try set_param(blk, 'bool_to_boolean', 'off'); catch; end
try set_param(blk, 'hdl_port', 'on'); catch; end
try set_param(blk, 'rows', '1'); catch; end
try set_param(blk, 'columns', '1'); catch; end
try set_param(blk, 'UseAsDAC', 'off'); catch; end
try set_param(blk, 'DACChannel', '''1'''); catch; end
try set_param(blk, 'interface', 'None'); catch; end
try set_param(blk, 'automatic_assignment', 'on'); catch; end
try set_param(blk, 'address_offset', 'hex2dec(''00'')'); catch; end
try set_param(blk, 'intf_name', ''''''); catch; end
try set_param(blk, 'intf_description', ''''''); catch; end
try set_param(blk, 'timing_constraint', 'None'); catch; end
try set_param(blk, 'locs_specified', 'off'); catch; end
try set_param(blk, 'LOCs', '{}'); catch; end
try set_param(blk, 'io_standard', '{}'); catch; end
try set_param(blk, 'sginterface', ''); catch; end
try set_param(blk, 'block_config', 'sysgen:gateway_out_config'); catch; end
try set_param(blk, 'block_width_w', '590'); catch; end
try set_param(blk, 'block_height_w', '620'); catch; end
try set_param(blk, 'block_width', '620'); catch; end
try set_param(blk, 'block_height', '750'); catch; end

% --- Instanciar m_tdata_0_re ---
blk = [caminho_sub, '/m_tdata_0_re'];
add_block('hdlBasic/Gateway Out', blk, 'Position', [560, -45, 590, -25]);
try set_param(blk, 'inherit_from_input', 'off'); catch; end
try set_param(blk, 'bool_to_boolean', 'off'); catch; end
try set_param(blk, 'hdl_port', 'off'); catch; end
try set_param(blk, 'rows', '1'); catch; end
try set_param(blk, 'columns', '1'); catch; end
try set_param(blk, 'UseAsDAC', 'off'); catch; end
try set_param(blk, 'DACChannel', '''1'''); catch; end
try set_param(blk, 'interface', 'None'); catch; end
try set_param(blk, 'automatic_assignment', 'on'); catch; end
try set_param(blk, 'address_offset', 'hex2dec(''00'')'); catch; end
try set_param(blk, 'intf_name', ''''''); catch; end
try set_param(blk, 'intf_description', ''''''); catch; end
try set_param(blk, 'timing_constraint', 'None'); catch; end
try set_param(blk, 'locs_specified', 'off'); catch; end
try set_param(blk, 'LOCs', '{}'); catch; end
try set_param(blk, 'io_standard', '{}'); catch; end
try set_param(blk, 'sginterface', ''); catch; end
try set_param(blk, 'block_config', 'sysgen:gateway_out_config'); catch; end
try set_param(blk, 'block_width_w', '590'); catch; end
try set_param(blk, 'block_height_w', '620'); catch; end
try set_param(blk, 'block_width', '620'); catch; end
try set_param(blk, 'block_height', '750'); catch; end

% --- Instanciar m_tvalid ---
blk = [caminho_sub, '/m_tvalid'];
add_block('hdlBasic/Gateway Out', blk, 'Position', [142, 225, 178, 260]);
set_param(blk, 'Orientation', 'down');
try set_param(blk, 'inherit_from_input', 'off'); catch; end
try set_param(blk, 'bool_to_boolean', 'off'); catch; end
try set_param(blk, 'hdl_port', 'on'); catch; end
try set_param(blk, 'rows', '1'); catch; end
try set_param(blk, 'columns', '1'); catch; end
try set_param(blk, 'UseAsDAC', 'off'); catch; end
try set_param(blk, 'DACChannel', '''1'''); catch; end
try set_param(blk, 'interface', 'None'); catch; end
try set_param(blk, 'automatic_assignment', 'on'); catch; end
try set_param(blk, 'address_offset', 'hex2dec(''00'')'); catch; end
try set_param(blk, 'intf_name', ''''''); catch; end
try set_param(blk, 'intf_description', ''''''); catch; end
try set_param(blk, 'timing_constraint', 'None'); catch; end
try set_param(blk, 'locs_specified', 'off'); catch; end
try set_param(blk, 'LOCs', '{}'); catch; end
try set_param(blk, 'io_standard', '{}'); catch; end
try set_param(blk, 'maskContainerNames', 'group4'); catch; end
try set_param(blk, 'block_config', 'sysgen:gateway_out_config'); catch; end
try set_param(blk, 'block_width_w', '590'); catch; end
try set_param(blk, 'block_height_w', '620'); catch; end
try set_param(blk, 'block_width', '620'); catch; end
try set_param(blk, 'block_height', '750'); catch; end

% --- Instanciar s_tdata ---
blk = [caminho_sub, '/s_tdata'];
add_block('hdlBasic/Gateway In', blk, 'Position', [125, 45, 145, 65]);
try set_param(blk, 'gui_display_data_type', 'Fixed-point'); catch; end
try set_param(blk, 'arith_type', 'Unsigned'); catch; end
try set_param(blk, 'n_bits', '16'); catch; end
try set_param(blk, 'bin_pt', '0'); catch; end
try set_param(blk, 'preci_type', 'Single'); catch; end
try set_param(blk, 'exp_width', '8'); catch; end
try set_param(blk, 'frac_width', '24'); catch; end
try set_param(blk, 'rows', '1'); catch; end
try set_param(blk, 'columns', '1'); catch; end
try set_param(blk, 'quantization', 'Round  (unbiased: +/- Inf)'); catch; end
try set_param(blk, 'overflow', 'Saturate'); catch; end
try set_param(blk, 'period', 'T_sim'); catch; end
try set_param(blk, 'UseAsADC', 'off'); catch; end
try set_param(blk, 'ADCChannel', '''1'''); catch; end
try set_param(blk, 'interface', 'None'); catch; end
try set_param(blk, 'automatic_assignment', 'on'); catch; end
try set_param(blk, 'address_offset', 'hex2dec(''00'')'); catch; end
try set_param(blk, 'intf_name', ''''''); catch; end
try set_param(blk, 'intf_description', ''''''); catch; end
try set_param(blk, 'default_value', '0'); catch; end
try set_param(blk, 'timing_constraint', 'None'); catch; end
try set_param(blk, 'locs_specified', 'off'); catch; end
try set_param(blk, 'LOCs', '{}'); catch; end
try set_param(blk, 'io_standard', '{}'); catch; end
try set_param(blk, 'inherit_from_input', 'off'); catch; end
try set_param(blk, 'hdl_port', 'on'); catch; end
try set_param(blk, 'sginterface', ''); catch; end
try set_param(blk, 'maskContainerNames', 'group4'); catch; end
try set_param(blk, 'block_config', 'sysgen:gateway_in_config'); catch; end
try set_param(blk, 'block_width_w', '590'); catch; end
try set_param(blk, 'block_height_w', '620'); catch; end
try set_param(blk, 'block_width', '640'); catch; end
try set_param(blk, 'block_height', '850'); catch; end

% --- Instanciar s_tvalid ---
blk = [caminho_sub, '/s_tvalid'];
add_block('hdlBasic/Gateway In', blk, 'Position', [125, 95, 145, 115]);
try set_param(blk, 'gui_display_data_type', 'Boolean'); catch; end
try set_param(blk, 'arith_type', 'Boolean'); catch; end
try set_param(blk, 'n_bits', '16'); catch; end
try set_param(blk, 'bin_pt', '14'); catch; end
try set_param(blk, 'preci_type', 'Single'); catch; end
try set_param(blk, 'exp_width', '8'); catch; end
try set_param(blk, 'frac_width', '24'); catch; end
try set_param(blk, 'rows', '1'); catch; end
try set_param(blk, 'columns', '1'); catch; end
try set_param(blk, 'quantization', 'Round  (unbiased: +/- Inf)'); catch; end
try set_param(blk, 'overflow', 'Saturate'); catch; end
try set_param(blk, 'period', 'T_sim'); catch; end
try set_param(blk, 'UseAsADC', 'off'); catch; end
try set_param(blk, 'ADCChannel', '''1'''); catch; end
try set_param(blk, 'interface', 'None'); catch; end
try set_param(blk, 'automatic_assignment', 'on'); catch; end
try set_param(blk, 'address_offset', 'hex2dec(''00'')'); catch; end
try set_param(blk, 'intf_name', ''''''); catch; end
try set_param(blk, 'intf_description', ''''''); catch; end
try set_param(blk, 'default_value', '0'); catch; end
try set_param(blk, 'timing_constraint', 'None'); catch; end
try set_param(blk, 'locs_specified', 'off'); catch; end
try set_param(blk, 'LOCs', '{}'); catch; end
try set_param(blk, 'io_standard', '{}'); catch; end
try set_param(blk, 'inherit_from_input', 'off'); catch; end
try set_param(blk, 'hdl_port', 'on'); catch; end
try set_param(blk, 'sginterface', ''); catch; end
try set_param(blk, 'maskContainerNames', 'group4'); catch; end
try set_param(blk, 'block_config', 'sysgen:gateway_in_config'); catch; end
try set_param(blk, 'block_width_w', '590'); catch; end
try set_param(blk, 'block_height_w', '620'); catch; end
try set_param(blk, 'block_width', '640'); catch; end
try set_param(blk, 'block_height', '850'); catch; end

% --- Instanciar data_out ---
blk = [caminho_sub, '/data_out'];
add_block('built-in/Outport', blk, 'Position', [615, 303, 645, 317]);
set_param(blk, 'Port', '1');

% --- Instanciar data_out_re_0 ---
blk = [caminho_sub, '/data_out_re_0'];
add_block('built-in/Outport', blk, 'Position', [620, 18, 650, 32]);
set_param(blk, 'Port', '2');

% --- Instanciar m_valid ---
blk = [caminho_sub, '/m_valid'];
add_block('built-in/Outport', blk, 'Position', [153, 300, 167, 330]);
set_param(blk, 'Orientation', 'down');

% Lines
add_line(caminho_sub, 'Slice_Real1/1', 'Reinterpret1/1', 'autorouting', 'on');
add_line(caminho_sub, 'Reinterpret1/1', 'm_tdata_0_re/1', 'autorouting', 'on');
add_line(caminho_sub, 'Slice/1', 'ROM/1', 'autorouting', 'on');
add_line(caminho_sub, 'Slice/1', 'm_tdata_0/1', 'autorouting', 'on');
add_line(caminho_sub, 'm_tvalid/1', 'm_valid/1', 'autorouting', 'on');
add_line(caminho_sub, 'Delay/1', 'm_tvalid/1', 'autorouting', 'on');
add_line(caminho_sub, 'm_tdata/1', 'data_out/1', 'autorouting', 'on');
add_line(caminho_sub, 'm_tdata_0/1', 'data_out_re_0/1', 'autorouting', 'on');
add_line(caminho_sub, 's_tdata/1', 'Slice/1', 'autorouting', 'on');
add_line(caminho_sub, 's_tdata/1', 'Slice1/1', 'autorouting', 'on');
add_line(caminho_sub, 's_tdata/1', 'Slice2/1', 'autorouting', 'on');
add_line(caminho_sub, 's_tdata/1', 'Slice3/1', 'autorouting', 'on');
add_line(caminho_sub, 's_tdata/1', 'Slice4/1', 'autorouting', 'on');
add_line(caminho_sub, 's_tdata/1', 'Slice5/1', 'autorouting', 'on');
add_line(caminho_sub, 's_tdata/1', 'Slice6/1', 'autorouting', 'on');
add_line(caminho_sub, 's_tdata/1', 'Slice7/1', 'autorouting', 'on');
add_line(caminho_sub, 's_tvalid/1', 'Delay/1', 'autorouting', 'on');
add_line(caminho_sub, 's_tvalid/1', 'ROM1/2', 'autorouting', 'on');
add_line(caminho_sub, 's_tvalid/1', 'ROM2/2', 'autorouting', 'on');
add_line(caminho_sub, 's_tvalid/1', 'ROM3/2', 'autorouting', 'on');
add_line(caminho_sub, 's_tvalid/1', 'ROM4/2', 'autorouting', 'on');
add_line(caminho_sub, 's_tvalid/1', 'ROM5/2', 'autorouting', 'on');
add_line(caminho_sub, 's_tvalid/1', 'ROM6/2', 'autorouting', 'on');
add_line(caminho_sub, 's_tvalid/1', 'ROM7/2', 'autorouting', 'on');
add_line(caminho_sub, 's_tvalid/1', 'ROM/2', 'autorouting', 'on');
add_line(caminho_sub, 'ROM3/1', 'Concat/5', 'autorouting', 'on');
add_line(caminho_sub, 'Slice1/1', 'ROM1/1', 'autorouting', 'on');
add_line(caminho_sub, 'Slice6/1', 'ROM6/1', 'autorouting', 'on');
add_line(caminho_sub, 'Slice4/1', 'ROM4/1', 'autorouting', 'on');
add_line(caminho_sub, 'Concat/1', 'm_tdata/1', 'autorouting', 'on');
add_line(caminho_sub, 'Slice2/1', 'ROM2/1', 'autorouting', 'on');
add_line(caminho_sub, 'ROM4/1', 'Concat/4', 'autorouting', 'on');
add_line(caminho_sub, 'ROM/1', 'Concat/8', 'autorouting', 'on');
add_line(caminho_sub, 'ROM/1', 'Slice_Real1/1', 'autorouting', 'on');
add_line(caminho_sub, 'ROM7/1', 'Concat/1', 'autorouting', 'on');
add_line(caminho_sub, 'Slice3/1', 'ROM3/1', 'autorouting', 'on');
add_line(caminho_sub, 'ROM2/1', 'Concat/6', 'autorouting', 'on');
add_line(caminho_sub, 'Slice7/1', 'ROM7/1', 'autorouting', 'on');
add_line(caminho_sub, 's_valid/1', 's_tvalid/1', 'autorouting', 'on');
add_line(caminho_sub, 'ROM1/1', 'Concat/7', 'autorouting', 'on');
add_line(caminho_sub, 'ROM5/1', 'Concat/3', 'autorouting', 'on');
add_line(caminho_sub, 'Slice5/1', 'ROM5/1', 'autorouting', 'on');
add_line(caminho_sub, 'ROM6/1', 'Concat/2', 'autorouting', 'on');
add_line(caminho_sub, 'data_in/1', 's_tdata/1', 'autorouting', 'on');

pause(2);

% OTFS_Tx Subsystem
caminho_sub = [novo_modelo, '/OTFS_Tx'];
add_block('built-in/SubSystem', caminho_sub, 'Position', [-595, 101, -460, 315]);

% Instanciar reset_high ---
blk = [caminho_sub, '/reset_high'];
add_block('built-in/Inport', blk, 'Position', [-1625, 413, -1595, 427]);
set_param(blk, 'Port', '1');

% Instanciar m_ready ---
blk = [caminho_sub, '/m_ready'];
add_block('built-in/Inport', blk, 'Position', [1165, 623, 1195, 637]);
set_param(blk, 'Orientation', 'left');
set_param(blk, 'Port', '2');

% Instanciar data_in ---
blk = [caminho_sub, '/data_in'];
add_block('built-in/Inport', blk, 'Position', [-1625, 343, -1595, 357]);
set_param(blk, 'Port', '3');

% Instanciar data_valid ---
blk = [caminho_sub, '/data_valid'];
add_block('built-in/Inport', blk, 'Position', [-1620, 273, -1590, 287]);
set_param(blk, 'Port', '4');

% Instanciar gain ---
blk = [caminho_sub, '/gain'];
add_block('built-in/Inport', blk, 'Position', [1165, 443, 1195, 457]);
set_param(blk, 'Orientation', 'left');
set_param(blk, 'Port', '5');

% Instanciar BufCtrlDD ---
blk = [caminho_sub, '/BufCtrlDD'];
add_block('built-in/SubSystem', blk, 'Position', [-1015, 42, -860, 158]);
set_param(blk, 'BackgroundColor', 'green');

% Instanciar BufCtrlDT ---
blk = [caminho_sub, '/BufCtrlDT'];
add_block('built-in/SubSystem', blk, 'Position', [90, -48, 230, 55]);
set_param(blk, 'BackgroundColor', 'orange');

% Instanciar DAC_out ---
blk = [caminho_sub, '/DAC_out'];
add_block('built-in/SubSystem', blk, 'Position', [900, -4, 1025, 720]);
set_param(blk, 'BackgroundColor', 'red');

% Instanciar DD_rd ---
blk = [caminho_sub, '/DD_rd'];
add_block('built-in/SubSystem', blk, 'Position', [-555, 82, -390, 586]);
set_param(blk, 'BackgroundColor', 'green');

% Instanciar DD_wr ---
blk = [caminho_sub, '/DD_wr'];
add_block('built-in/SubSystem', blk, 'Position', [-1175, 197, -1055, 539]);
set_param(blk, 'BackgroundColor', 'green');

% Instanciar DT_rd ---
blk = [caminho_sub, '/DT_rd'];
add_block('built-in/SubSystem', blk, 'Position', [530, -67, 665, 731]);
set_param(blk, 'BackgroundColor', 'orange');

% Instanciar DT_wr ---
blk = [caminho_sub, '/DT_wr'];
add_block('built-in/SubSystem', blk, 'Position', [-100, 82, 30, 684]);
set_param(blk, 'BackgroundColor', 'orange');

% Instanciar IFFT_proc ---
blk = [caminho_sub, '/IFFT_proc'];
add_block('built-in/SubSystem', blk, 'Position', [-305, 75, -185, 642]);
set_param(blk, 'BackgroundColor', 'cyan');

% Instanciar Logical ---
blk = [caminho_sub, '/Logical'];
add_block('hdlBasic/Logical', blk, 'Position', [-1510, 6, -1475, 39]);
set_param(blk, 'Orientation', 'left');
try set_param(blk, 'logical_function', 'AND'); catch; end
try set_param(blk, 'inputs', '2'); catch; end
try set_param(blk, 'en', 'off'); catch; end
try set_param(blk, 'latency', '0'); catch; end
try set_param(blk, 'precision', 'Full'); catch; end
try set_param(blk, 'arith_type', 'Unsigned'); catch; end
try set_param(blk, 'bin_pt', '0'); catch; end
try set_param(blk, 'n_bits', '16'); catch; end
try set_param(blk, 'align_bp', 'on'); catch; end
try set_param(blk, 'overflow', '[]'); catch; end
try set_param(blk, 'quantization', '[]'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Logical_config'); catch; end

% Instanciar Mem_DD ---
blk = [caminho_sub, '/Mem_DD'];
add_block('built-in/SubSystem', blk, 'Position', [-800, 184, -665, 588]);
set_param(blk, 'BackgroundColor', 'green');

% Instanciar Mem_DT ---
blk = [caminho_sub, '/Mem_DT'];
add_block('built-in/SubSystem', blk, 'Position', [290, 26, 440, 692]);
set_param(blk, 'BackgroundColor', 'orange');

% Instanciar Pilot_Data_Ctrl ---
blk = [caminho_sub, '/Pilot_Data_Ctrl'];
add_block('built-in/SubSystem', blk, 'Position', [-1370, -14, -1245, 44]);
set_param(blk, 'BackgroundColor', 'magenta');

% Instanciar Pilot_Insertion ---
blk = [caminho_sub, '/Pilot_Insertion'];
add_block('built-in/SubSystem', blk, 'Position', [-1370, 106, -1245, 454]);
set_param(blk, 'BackgroundColor', 'magenta');

% Instanciar ZP_ctrl ---
blk = [caminho_sub, '/ZP_ctrl'];
add_block('built-in/SubSystem', blk, 'Position', [735, -124, 830, -6]);
set_param(blk, 'BackgroundColor', 'gray');
set_param(blk, 'Orientation', 'left');

% Instanciar data_tvalid ---
blk = [caminho_sub, '/data_tvalid'];
add_block('hdlBasic/Gateway In', blk, 'Position', [-1530, 270, -1490, 290]);
try set_param(blk, 'gui_display_data_type', 'Boolean'); catch; end
try set_param(blk, 'arith_type', 'Boolean'); catch; end
try set_param(blk, 'bin_pt', '15'); catch; end
try set_param(blk, 'n_bits', '16'); catch; end
try set_param(blk, 'rows', '1'); catch; end
try set_param(blk, 'columns', '1'); catch; end
try set_param(blk, 'quantization', 'Round  (unbiased: +/- Inf)'); catch; end
try set_param(blk, 'overflow', 'Saturate'); catch; end
try set_param(blk, 'period', 'T_sim'); catch; end
try set_param(blk, 'UseAsADC', 'off'); catch; end
try set_param(blk, 'ADCChannel', '''1'''); catch; end
try set_param(blk, 'interface', 'None'); catch; end
try set_param(blk, 'automatic_assignment', 'on'); catch; end
try set_param(blk, 'address_offset', 'hex2dec(''00'')'); catch; end
try set_param(blk, 'intf_name', ''''''); catch; end
try set_param(blk, 'intf_description', ''''''); catch; end
try set_param(blk, 'default_value', '0'); catch; end
try set_param(blk, 'timing_constraint', 'None'); catch; end
try set_param(blk, 'locs_specified', 'off'); catch; end
try set_param(blk, 'LOCs', '{}'); catch; end
try set_param(blk, 'io_standard', '{}'); catch; end
try set_param(blk, 'inherit_from_input', 'off'); catch; end
try set_param(blk, 'hdl_port', 'on'); catch; end
try set_param(blk, 'sginterface', ''); catch; end
try set_param(blk, 'maskContainerNames', 'group4'); catch; end
try set_param(blk, 'block_config', 'sysgen:gateway_in_config'); catch; end
try set_param(blk, 'block_width_w', '590'); catch; end
try set_param(blk, 'block_height_w', '620'); catch; end
try set_param(blk, 'block_width', '640'); catch; end
try set_param(blk, 'block_height', '850'); catch; end

% Instanciar digital_gain ---
blk = [caminho_sub, '/digital_gain'];
add_block('hdlBasic/Gateway In', blk, 'Position', [1095, 440, 1135, 460]);
set_param(blk, 'Orientation', 'left');
try set_param(blk, 'gui_display_data_type', 'Fixed-point'); catch; end
try set_param(blk, 'arith_type', 'Unsigned'); catch; end
try set_param(blk, 'bin_pt', '15'); catch; end
try set_param(blk, 'n_bits', '16'); catch; end
try set_param(blk, 'rows', '1'); catch; end
try set_param(blk, 'columns', '1'); catch; end
try set_param(blk, 'quantization', 'Round  (unbiased: +/- Inf)'); catch; end
try set_param(blk, 'overflow', 'Saturate'); catch; end
try set_param(blk, 'period', 'T_sim'); catch; end
try set_param(blk, 'UseAsADC', 'off'); catch; end
try set_param(blk, 'ADCChannel', '''1'''); catch; end
try set_param(blk, 'interface', 'AXI4-Lite'); catch; end
try set_param(blk, 'automatic_assignment', 'on'); catch; end
try set_param(blk, 'address_offset', 'hex2dec(''00'')'); catch; end
try set_param(blk, 'intf_name', ''''''); catch; end
try set_param(blk, 'intf_description', ''''''); catch; end
try set_param(blk, 'default_value', '1'); catch; end
try set_param(blk, 'timing_constraint', 'None'); catch; end
try set_param(blk, 'locs_specified', 'off'); catch; end
try set_param(blk, 'LOCs', '{}'); catch; end
try set_param(blk, 'io_standard', '{}'); catch; end
try set_param(blk, 'inherit_from_input', 'off'); catch; end
try set_param(blk, 'hdl_port', 'on'); catch; end
try set_param(blk, 'sginterface', ''); catch; end
try set_param(blk, 'maskContainerNames', 'group4'); catch; end
try set_param(blk, 'block_config', 'sysgen:gateway_in_config'); catch; end
try set_param(blk, 'block_width_w', '590'); catch; end
try set_param(blk, 'block_height_w', '620'); catch; end
try set_param(blk, 'block_width', '640'); catch; end
try set_param(blk, 'block_height', '850'); catch; end

% Instanciar m_tdata ---
blk = [caminho_sub, '/m_tdata'];
add_block('hdlBasic/Gateway Out', blk, 'Position', [1095, 260, 1135, 280]);
try set_param(blk, 'inherit_from_input', 'on'); catch; end
try set_param(blk, 'bool_to_boolean', 'off'); catch; end
try set_param(blk, 'hdl_port', 'on'); catch; end
try set_param(blk, 'rows', '1'); catch; end
try set_param(blk, 'columns', '1'); catch; end
try set_param(blk, 'UseAsDAC', 'off'); catch; end
try set_param(blk, 'DACChannel', '''1'''); catch; end
try set_param(blk, 'interface', 'None'); catch; end
try set_param(blk, 'automatic_assignment', 'on'); catch; end
try set_param(blk, 'address_offset', 'hex2dec(''00'')'); catch; end
try set_param(blk, 'intf_name', ''''''); catch; end
try set_param(blk, 'intf_description', ''''''); catch; end
try set_param(blk, 'timing_constraint', 'None'); catch; end
try set_param(blk, 'locs_specified', 'off'); catch; end
try set_param(blk, 'LOCs', '{}'); catch; end
try set_param(blk, 'io_standard', '{}'); catch; end
try set_param(blk, 'sginterface', ''); catch; end
try set_param(blk, 'maskContainerNames', 'group4'); catch; end
try set_param(blk, 'block_config', 'sysgen:gateway_out_config'); catch; end
try set_param(blk, 'block_width_w', '590'); catch; end
try set_param(blk, 'block_height_w', '620'); catch; end
try set_param(blk, 'block_width', '620'); catch; end
try set_param(blk, 'block_height', '750'); catch; end

% Instanciar m_tready ---
blk = [caminho_sub, '/m_tready'];
add_block('hdlBasic/Gateway In', blk, 'Position', [1095, 620, 1135, 640]);
set_param(blk, 'Orientation', 'left');
try set_param(blk, 'gui_display_data_type', 'Boolean'); catch; end
try set_param(blk, 'arith_type', 'Boolean'); catch; end
try set_param(blk, 'bin_pt', '15'); catch; end
try set_param(blk, 'n_bits', '16'); catch; end
try set_param(blk, 'rows', '1'); catch; end
try set_param(blk, 'columns', '1'); catch; end
try set_param(blk, 'quantization', 'Round  (unbiased: +/- Inf)'); catch; end
try set_param(blk, 'overflow', 'Saturate'); catch; end
try set_param(blk, 'period', 'T_sim'); catch; end
try set_param(blk, 'UseAsADC', 'off'); catch; end
try set_param(blk, 'ADCChannel', '''1'''); catch; end
try set_param(blk, 'interface', 'None'); catch; end
try set_param(blk, 'automatic_assignment', 'on'); catch; end
try set_param(blk, 'address_offset', 'hex2dec(''00'')'); catch; end
try set_param(blk, 'intf_name', ''''''); catch; end
try set_param(blk, 'intf_description', ''''''); catch; end
try set_param(blk, 'default_value', '0'); catch; end
try set_param(blk, 'timing_constraint', 'None'); catch; end
try set_param(blk, 'locs_specified', 'off'); catch; end
try set_param(blk, 'LOCs', '{}'); catch; end
try set_param(blk, 'io_standard', '{}'); catch; end
try set_param(blk, 'inherit_from_input', 'off'); catch; end
try set_param(blk, 'hdl_port', 'on'); catch; end
try set_param(blk, 'sginterface', ''); catch; end
try set_param(blk, 'maskContainerNames', 'group4'); catch; end
try set_param(blk, 'block_config', 'sysgen:gateway_in_config'); catch; end
try set_param(blk, 'block_width_w', '590'); catch; end
try set_param(blk, 'block_height_w', '620'); catch; end
try set_param(blk, 'block_width', '640'); catch; end
try set_param(blk, 'block_height', '850'); catch; end

% Instanciar m_tvalid ---
blk = [caminho_sub, '/m_tvalid'];
add_block('hdlBasic/Gateway Out', blk, 'Position', [1095, 80, 1135, 100]);
try set_param(blk, 'inherit_from_input', 'on'); catch; end
try set_param(blk, 'bool_to_boolean', 'off'); catch; end
try set_param(blk, 'hdl_port', 'on'); catch; end
try set_param(blk, 'rows', '1'); catch; end
try set_param(blk, 'columns', '1'); catch; end
try set_param(blk, 'UseAsDAC', 'off'); catch; end
try set_param(blk, 'DACChannel', '''1'''); catch; end
try set_param(blk, 'interface', 'None'); catch; end
try set_param(blk, 'automatic_assignment', 'on'); catch; end
try set_param(blk, 'address_offset', 'hex2dec(''00'')'); catch; end
try set_param(blk, 'intf_name', ''''''); catch; end
try set_param(blk, 'intf_description', ''''''); catch; end
try set_param(blk, 'timing_constraint', 'None'); catch; end
try set_param(blk, 'locs_specified', 'off'); catch; end
try set_param(blk, 'LOCs', '{}'); catch; end
try set_param(blk, 'io_standard', '{}'); catch; end
try set_param(blk, 'sginterface', ''); catch; end
try set_param(blk, 'maskContainerNames', 'group4'); catch; end
try set_param(blk, 'block_config', 'sysgen:gateway_out_config'); catch; end
try set_param(blk, 'block_width_w', '590'); catch; end
try set_param(blk, 'block_height_w', '620'); catch; end
try set_param(blk, 'block_width', '620'); catch; end
try set_param(blk, 'block_height', '750'); catch; end

% Instanciar reset ---
blk = [caminho_sub, '/reset'];
add_block('hdlBasic/Gateway In', blk, 'Position', [-1535, 410, -1495, 430]);
try set_param(blk, 'gui_display_data_type', 'Boolean'); catch; end
try set_param(blk, 'arith_type', 'Boolean'); catch; end
try set_param(blk, 'bin_pt', '15'); catch; end
try set_param(blk, 'n_bits', '16'); catch; end
try set_param(blk, 'rows', '1'); catch; end
try set_param(blk, 'columns', '1'); catch; end
try set_param(blk, 'quantization', 'Round  (unbiased: +/- Inf)'); catch; end
try set_param(blk, 'overflow', 'Saturate'); catch; end
try set_param(blk, 'period', 'T_sim'); catch; end
try set_param(blk, 'UseAsADC', 'off'); catch; end
try set_param(blk, 'ADCChannel', '''1'''); catch; end
try set_param(blk, 'interface', 'None'); catch; end
try set_param(blk, 'automatic_assignment', 'on'); catch; end
try set_param(blk, 'address_offset', 'hex2dec(''00'')'); catch; end
try set_param(blk, 'intf_name', ''''''); catch; end
try set_param(blk, 'intf_description', ''''''); catch; end
try set_param(blk, 'default_value', '0'); catch; end
try set_param(blk, 'timing_constraint', 'None'); catch; end
try set_param(blk, 'locs_specified', 'off'); catch; end
try set_param(blk, 'LOCs', '{}'); catch; end
try set_param(blk, 'io_standard', '{}'); catch; end
try set_param(blk, 'inherit_from_input', 'off'); catch; end
try set_param(blk, 'hdl_port', 'on'); catch; end
try set_param(blk, 'sginterface', ''); catch; end
try set_param(blk, 'maskContainerNames', 'group4'); catch; end
try set_param(blk, 'block_config', 'sysgen:gateway_in_config'); catch; end
try set_param(blk, 'block_width_w', '590'); catch; end
try set_param(blk, 'block_height_w', '620'); catch; end
try set_param(blk, 'block_width', '640'); catch; end
try set_param(blk, 'block_height', '850'); catch; end

% Instanciar s_Ready ---
blk = [caminho_sub, '/s_Ready'];
add_block('hdlBasic/Gateway Out', blk, 'Position', [-1505, -80, -1485, -40]);
try set_param(blk, 'inherit_from_input', 'off'); catch; end
try set_param(blk, 'bool_to_boolean', 'off'); catch; end
try set_param(blk, 'hdl_port', 'off'); catch; end
try set_param(blk, 'rows', '1'); catch; end
try set_param(blk, 'columns', '1'); catch; end
try set_param(blk, 'UseAsDAC', 'off'); catch; end
try set_param(blk, 'DACChannel', '''1'''); catch; end
try set_param(blk, 'interface', 'None'); catch; end
try set_param(blk, 'automatic_assignment', 'on'); catch; end
try set_param(blk, 'address_offset', 'hex2dec(''00'')'); catch; end
try set_param(blk, 'intf_name', ''''''); catch; end
try set_param(blk, 'intf_description', ''''''); catch; end
try set_param(blk, 'timing_constraint', 'None'); catch; end
try set_param(blk, 'locs_specified', 'off'); catch; end
try set_param(blk, 'LOCs', '{}'); catch; end
try set_param(blk, 'io_standard', '{}'); catch; end
try set_param(blk, 'sginterface', ''); catch; end
try set_param(blk, 'maskContainerNames', 'group4'); catch; end
try set_param(blk, 'block_config', 'sysgen:gateway_out_config'); catch; end
try set_param(blk, 'block_width_w', '590'); catch; end
try set_param(blk, 'block_height_w', '620'); catch; end
try set_param(blk, 'block_width', '620'); catch; end
try set_param(blk, 'block_height', '750'); catch; end

% Instanciar s_tdata ---
blk = [caminho_sub, '/s_tdata'];
add_block('hdlBasic/Gateway In', blk, 'Position', [-1535, 340, -1495, 360]);
try set_param(blk, 'gui_display_data_type', 'Fixed-point'); catch; end
try set_param(blk, 'arith_type', 'Unsigned'); catch; end
try set_param(blk, 'bin_pt', '0'); catch; end
try set_param(blk, 'n_bits', '256'); catch; end
try set_param(blk, 'rows', '1'); catch; end
try set_param(blk, 'columns', '1'); catch; end
try set_param(blk, 'quantization', 'Round  (unbiased: +/- Inf)'); catch; end
try set_param(blk, 'overflow', 'Saturate'); catch; end
try set_param(blk, 'period', 'T_sim'); catch; end
try set_param(blk, 'UseAsADC', 'off'); catch; end
try set_param(blk, 'ADCChannel', '''1'''); catch; end
try set_param(blk, 'interface', 'None'); catch; end
try set_param(blk, 'automatic_assignment', 'on'); catch; end
try set_param(blk, 'address_offset', 'hex2dec(''00'')'); catch; end
try set_param(blk, 'intf_name', ''''''); catch; end
try set_param(blk, 'intf_description', ''''''); catch; end
try set_param(blk, 'default_value', '0'); catch; end
try set_param(blk, 'timing_constraint', 'None'); catch; end
try set_param(blk, 'locs_specified', 'off'); catch; end
try set_param(blk, 'LOCs', '{}'); catch; end
try set_param(blk, 'io_standard', '{}'); catch; end
try set_param(blk, 'inherit_from_input', 'off'); catch; end
try set_param(blk, 'hdl_port', 'on'); catch; end
try set_param(blk, 'sginterface', ''); catch; end
try set_param(blk, 'maskContainerNames', 'group4'); catch; end
try set_param(blk, 'block_config', 'sysgen:gateway_in_config'); catch; end
try set_param(blk, 'block_width_w', '590'); catch; end
try set_param(blk, 'block_height_w', '620'); catch; end
try set_param(blk, 'block_width', '640'); catch; end
try set_param(blk, 'block_height', '850'); catch; end

% Instanciar s_tready ---
blk = [caminho_sub, '/s_tready'];
add_block('hdlBasic/Gateway Out', blk, 'Position', [-1605, 14, -1565, 36]);
set_param(blk, 'Orientation', 'left');
try set_param(blk, 'inherit_from_input', 'on'); catch; end
try set_param(blk, 'bool_to_boolean', 'off'); catch; end
try set_param(blk, 'hdl_port', 'on'); catch; end
try set_param(blk, 'rows', '1'); catch; end
try set_param(blk, 'columns', '1'); catch; end
try set_param(blk, 'UseAsDAC', 'off'); catch; end
try set_param(blk, 'DACChannel', '''1'''); catch; end
try set_param(blk, 'interface', 'None'); catch; end
try set_param(blk, 'automatic_assignment', 'on'); catch; end
try set_param(blk, 'address_offset', 'hex2dec(''00'')'); catch; end
try set_param(blk, 'intf_name', ''''''); catch; end
try set_param(blk, 'intf_description', ''''''); catch; end
try set_param(blk, 'timing_constraint', 'None'); catch; end
try set_param(blk, 'locs_specified', 'off'); catch; end
try set_param(blk, 'LOCs', '{}'); catch; end
try set_param(blk, 'io_standard', '{}'); catch; end
try set_param(blk, 'sginterface', ''); catch; end
try set_param(blk, 'maskContainerNames', 'group4'); catch; end
try set_param(blk, 'block_config', 'sysgen:gateway_out_config'); catch; end
try set_param(blk, 'block_width_w', '590'); catch; end
try set_param(blk, 'block_height_w', '620'); catch; end
try set_param(blk, 'block_width', '620'); catch; end
try set_param(blk, 'block_height', '750'); catch; end

% Instanciar data_out ---
blk = [caminho_sub, '/data_out'];
add_block('built-in/Outport', blk, 'Position', [1165, 263, 1195, 277]);
set_param(blk, 'Port', '1');

% Instanciar m_valid ---
blk = [caminho_sub, '/m_valid'];
add_block('built-in/Outport', blk, 'Position', [1165, 83, 1195, 97]);
set_param(blk, 'Port', '2');

% Instanciar s_ready ---
blk = [caminho_sub, '/s_ready'];
add_block('built-in/Outport', blk, 'Position', [-1690, 18, -1660, 32]);
set_param(blk, 'Orientation', 'left');
set_param(blk, 'Port', '3');

pause(2);

% Pilot Insertion
caminho_sub = [novo_modelo, '/OTFS_Tx/Pilot_Insertion'];
% add_block('built-in/SubSystem', caminho_sub, 'Position', [-1385, 68, -1260, 362]);

% --- Instanciar data_wr ---
blk = [caminho_sub, '/data_wr'];
add_block('built-in/Inport', blk, 'Position', [-30, 483, 0, 497]);
set_param(blk, 'Port', '1');

% --- Instanciar data_valid ---
blk = [caminho_sub, '/data_valid'];
add_block('built-in/Inport', blk, 'Position', [430, 398, 460, 412]);
set_param(blk, 'Port', '2');

% --- Instanciar s_data ---
blk = [caminho_sub, '/s_data'];
add_block('built-in/Inport', blk, 'Position', [920, 553, 950, 567]);
set_param(blk, 'Port', '3');

% --- Instanciar reset ---
blk = [caminho_sub, '/reset'];
add_block('built-in/Inport', blk, 'Position', [205, 530, 235, 540]);
set_param(blk, 'Port', '4');

% --- Instanciar m_ready ---
blk = [caminho_sub, '/m_ready'];
add_block('built-in/Inport', blk, 'Position', [850, 323, 880, 337]);
set_param(blk, 'Orientation', 'left');
set_param(blk, 'Port', '5');

% --- Instanciar Concat ---
blk = [caminho_sub, '/Concat'];
add_block('hdlBasic/Concat', blk, 'Position', [890, 962, 950, 1268]);
try set_param(blk, 'num_inputs', '8'); catch; end

limite_max = evalin('base', 'M*N/8');
bits_necessarios = max(1, ceil(log2(limite_max)));
str_bits = num2str(bits_necessarios);

% --- Instanciar Constant2 ---
blk = [caminho_sub, '/Constant2'];
add_block('hdlBasic/Constant', blk, 'Position', [335, 627, 370, 653]);
try set_param(blk, 'const', 'M*N/8-1'); catch; end
try set_param(blk, 'gui_display_data_type', 'Fixed-point'); catch; end
try set_param(blk, 'arith_type', 'Unsigned'); catch; end
try set_param(blk, 'bin_pt', '0'); catch; end
try set_param(blk, 'n_bits', str_bits); catch; end
try set_param(blk, 'explicit_period', 'on'); catch; end
try set_param(blk, 'period', 'T_sim'); catch; end

% --- Instanciar Counter ---
blk = [caminho_sub, '/Counter'];
add_block('hdlBasic/Counter', blk, 'Position', [265, 514, 330, 601]);
try set_param(blk, 'cnt_type', 'Count limited'); catch; end
try set_param(blk, 'cnt_to', 'M*N/8-1'); catch; end
try set_param(blk, 'operation', 'Up'); catch; end
try set_param(blk, 'start_count', '0'); catch; end
try set_param(blk, 'cnt_by_val', '1'); catch; end
try set_param(blk, 'arith_type', 'Unsigned'); catch; end
try set_param(blk, 'bin_pt', '0'); catch; end
try set_param(blk, 'n_bits', str_bits); catch; end
try set_param(blk, 'load_pin', 'off'); catch; end
try set_param(blk, 'rst', 'on'); catch; end
try set_param(blk, 'en', 'on'); catch; end
try set_param(blk, 'explicit_period', 'Explicit'); catch; end
try set_param(blk, 'period', 'T_sim'); catch; end
try set_param(blk, 'use_behavioral_HDL', 'off'); catch; end
try set_param(blk, 'implementation', 'Fabric'); catch; end
try set_param(blk, 'use_rpm', ''); catch; end
try set_param(blk, 'xlcconfig', ''); catch; end
try set_param(blk, 'block_width', '531'); catch; end
try set_param(blk, 'block_height', '1023'); catch; end

% --- Instanciar Delay ---
blk = [caminho_sub, '/Delay'];
add_block('hdlBasic/Delay', blk, 'Position', [610, 624, 650, 656]);
try set_param(blk, 'rst', 'off'); catch; end
try set_param(blk, 'en', 'off'); catch; end
try set_param(blk, 'latency', '1'); catch; end
try set_param(blk, 'reg_retiming', 'off'); catch; end

% --- Instanciar Delay1 ---
blk = [caminho_sub, '/Delay1'];
add_block('hdlBasic/Delay', blk, 'Position', [930, 476, 970, 504]);
try set_param(blk, 'rst', 'off'); catch; end
try set_param(blk, 'en', 'off'); catch; end
try set_param(blk, 'latency', '1'); catch; end
try set_param(blk, 'reg_retiming', 'off'); catch; end

% --- Instanciar Logical2 ---
blk = [caminho_sub, '/Logical2'];
add_block('hdlBasic/Logical', blk, 'Position', [725, 400, 765, 420]);
try set_param(blk, 'logical_function', 'OR'); catch; end
try set_param(blk, 'inputs', '2'); catch; end
try set_param(blk, 'en', 'off'); catch; end
try set_param(blk, 'latency', '0'); catch; end
try set_param(blk, 'precision', 'Full'); catch; end
try set_param(blk, 'arith_type', 'Unsigned'); catch; end
try set_param(blk, 'bin_pt', '0'); catch; end
try set_param(blk, 'n_bits', '16'); catch; end
try set_param(blk, 'align_bp', 'on'); catch; end

% --- Instanciar Logical5 ---
blk = [caminho_sub, '/Logical5'];
add_block('hdlBasic/Logical', blk, 'Position', [135, 570, 175, 590]);
try set_param(blk, 'logical_function', 'AND'); catch; end
try set_param(blk, 'inputs', '2'); catch; end
try set_param(blk, 'en', 'off'); catch; end
try set_param(blk, 'latency', '0'); catch; end
try set_param(blk, 'precision', 'Full'); catch; end
try set_param(blk, 'arith_type', 'Unsigned'); catch; end
try set_param(blk, 'bin_pt', '0'); catch; end
try set_param(blk, 'n_bits', '16'); catch; end
try set_param(blk, 'align_bp', 'on'); catch; end

% --- Instanciar Mux ---
blk = [caminho_sub, '/Mux'];
add_block('hdlBasic/Mux', blk, 'Position', [1030, 473, 1080, 577]);
try set_param(blk, 'inputs', '2'); catch; end
try set_param(blk, 'en', 'off'); catch; end
try set_param(blk, 'latency', '0'); catch; end
try set_param(blk, 'precision', 'Full'); catch; end
try set_param(blk, 'arith_type', 'Unsigned'); catch; end
try set_param(blk, 'bin_pt', '14'); catch; end
try set_param(blk, 'n_bits', '16'); catch; end

% --- Instanciar Pilot1 ---
blk = [caminho_sub, '/Pilot1'];
add_block('hdlBasic/Relational', blk, 'Position', [377, 675, 413, 715]);
set_param(blk, 'Orientation', 'down');
try set_param(blk, 'mode', 'a=b'); catch; end
try set_param(blk, 'op_type', 'Bool'); catch; end
try set_param(blk, 'en', 'off'); catch; end
try set_param(blk, 'latency', '0'); catch; end

% --- Instanciar ROM ---
blk = [caminho_sub, '/ROM'];
add_block('hdlBasic/ROM', blk, 'Position', [595, 498, 665, 602]);
try set_param(blk, 'depth', 'M*N/8'); catch; end
try set_param(blk, 'initVector', 'rom_0'); catch; end
try set_param(blk, 'distributed_mem', 'Block RAM'); catch; end
try set_param(blk, 'rst', 'off'); catch; end
try set_param(blk, 'init_reg', '0'); catch; end
try set_param(blk, 'en', 'on'); catch; end
try set_param(blk, 'latency', '1'); catch; end
try set_param(blk, 'gui_display_data_type', 'Fixed-point'); catch; end
try set_param(blk, 'arith_type', 'Unsigned'); catch; end
try set_param(blk, 'bin_pt', '0'); catch; end
try set_param(blk, 'n_bits', '32'); catch; end
try set_param(blk, 'optimize', 'Area'); catch; end
try set_param(blk, 'use_rpm', 'on'); catch; end
try set_param(blk, 'simulation_type', 'fast_sim'); catch; end

% --- Instanciar ROM1 ---
blk = [caminho_sub, '/ROM1'];
add_block('hdlBasic/ROM', blk, 'Position', [595, 693, 665, 797]);
try set_param(blk, 'depth', 'M*N/8'); catch; end
try set_param(blk, 'initVector', 'rom_1'); catch; end
try set_param(blk, 'distributed_mem', 'Block RAM'); catch; end
try set_param(blk, 'rst', 'off'); catch; end
try set_param(blk, 'init_reg', '0'); catch; end
try set_param(blk, 'en', 'on'); catch; end
try set_param(blk, 'latency', '1'); catch; end
try set_param(blk, 'gui_display_data_type', 'Fixed-point'); catch; end
try set_param(blk, 'arith_type', 'Unsigned'); catch; end
try set_param(blk, 'bin_pt', '0'); catch; end
try set_param(blk, 'n_bits', '32'); catch; end
try set_param(blk, 'optimize', 'Area'); catch; end
try set_param(blk, 'use_rpm', 'on'); catch; end
try set_param(blk, 'simulation_type', 'fast_sim'); catch; end

% --- Instanciar ROM2 ---
blk = [caminho_sub, '/ROM2'];
add_block('hdlBasic/ROM', blk, 'Position', [595, 848, 665, 952]);
try set_param(blk, 'depth', 'M*N/8'); catch; end
try set_param(blk, 'initVector', 'rom_2'); catch; end
try set_param(blk, 'distributed_mem', 'Block RAM'); catch; end
try set_param(blk, 'rst', 'off'); catch; end
try set_param(blk, 'init_reg', '0'); catch; end
try set_param(blk, 'en', 'on'); catch; end
try set_param(blk, 'latency', '1'); catch; end
try set_param(blk, 'gui_display_data_type', 'Fixed-point'); catch; end
try set_param(blk, 'arith_type', 'Unsigned'); catch; end
try set_param(blk, 'bin_pt', '0'); catch; end
try set_param(blk, 'n_bits', '32'); catch; end
try set_param(blk, 'optimize', 'Area'); catch; end
try set_param(blk, 'use_rpm', 'on'); catch; end
try set_param(blk, 'simulation_type', 'fast_sim'); catch; end


% --- Instanciar ROM3 ---
blk = [caminho_sub, '/ROM3'];
add_block('hdlBasic/ROM', blk, 'Position', [595, 1003, 665, 1107]);
try set_param(blk, 'depth', 'M*N/8'); catch; end
try set_param(blk, 'initVector', 'rom_3'); catch; end
try set_param(blk, 'distributed_mem', 'Block RAM'); catch; end
try set_param(blk, 'rst', 'off'); catch; end
try set_param(blk, 'init_reg', '0'); catch; end
try set_param(blk, 'en', 'on'); catch; end
try set_param(blk, 'latency', '1'); catch; end
try set_param(blk, 'gui_display_data_type', 'Fixed-point'); catch; end
try set_param(blk, 'arith_type', 'Unsigned'); catch; end
try set_param(blk, 'bin_pt', '0'); catch; end
try set_param(blk, 'n_bits', '32'); catch; end
try set_param(blk, 'optimize', 'Area'); catch; end
try set_param(blk, 'use_rpm', 'on'); catch; end
try set_param(blk, 'simulation_type', 'fast_sim'); catch; end


% --- Instanciar ROM4 ---
blk = [caminho_sub, '/ROM4'];
add_block('hdlBasic/ROM', blk, 'Position', [595, 1148, 665, 1252]);
try set_param(blk, 'depth', 'M*N/8'); catch; end
try set_param(blk, 'initVector', 'rom_4'); catch; end
try set_param(blk, 'distributed_mem', 'Block RAM'); catch; end
try set_param(blk, 'rst', 'off'); catch; end
try set_param(blk, 'init_reg', '0'); catch; end
try set_param(blk, 'en', 'on'); catch; end
try set_param(blk, 'latency', '1'); catch; end
try set_param(blk, 'gui_display_data_type', 'Fixed-point'); catch; end
try set_param(blk, 'arith_type', 'Unsigned'); catch; end
try set_param(blk, 'bin_pt', '0'); catch; end
try set_param(blk, 'n_bits', '32'); catch; end
try set_param(blk, 'optimize', 'Area'); catch; end
try set_param(blk, 'use_rpm', 'on'); catch; end
try set_param(blk, 'simulation_type', 'fast_sim'); catch; end

% --- Instanciar ROM5 ---
blk = [caminho_sub, '/ROM5'];
add_block('hdlBasic/ROM', blk, 'Position', [595, 1293, 665, 1397]);
try set_param(blk, 'depth', 'M*N/8'); catch; end
try set_param(blk, 'initVector', 'rom_5'); catch; end
try set_param(blk, 'distributed_mem', 'Block RAM'); catch; end
try set_param(blk, 'rst', 'off'); catch; end
try set_param(blk, 'init_reg', '0'); catch; end
try set_param(blk, 'en', 'on'); catch; end
try set_param(blk, 'latency', '1'); catch; end
try set_param(blk, 'gui_display_data_type', 'Fixed-point'); catch; end
try set_param(blk, 'arith_type', 'Unsigned'); catch; end
try set_param(blk, 'bin_pt', '0'); catch; end
try set_param(blk, 'n_bits', '32'); catch; end
try set_param(blk, 'optimize', 'Area'); catch; end
try set_param(blk, 'use_rpm', 'on'); catch; end
try set_param(blk, 'simulation_type', 'fast_sim'); catch; end


% --- Instanciar ROM6 ---
blk = [caminho_sub, '/ROM6'];
add_block('hdlBasic/ROM', blk, 'Position', [595, 1438, 665, 1542]);
try set_param(blk, 'depth', 'M*N/8'); catch; end
try set_param(blk, 'initVector', 'rom_6'); catch; end
try set_param(blk, 'distributed_mem', 'Block RAM'); catch; end
try set_param(blk, 'rst', 'off'); catch; end
try set_param(blk, 'init_reg', '0'); catch; end
try set_param(blk, 'en', 'on'); catch; end
try set_param(blk, 'latency', '1'); catch; end
try set_param(blk, 'gui_display_data_type', 'Fixed-point'); catch; end
try set_param(blk, 'arith_type', 'Unsigned'); catch; end
try set_param(blk, 'bin_pt', '0'); catch; end
try set_param(blk, 'n_bits', '32'); catch; end
try set_param(blk, 'optimize', 'Area'); catch; end
try set_param(blk, 'use_rpm', 'on'); catch; end
try set_param(blk, 'simulation_type', 'fast_sim'); catch; end


% --- Instanciar ROM7 ---
blk = [caminho_sub, '/ROM7'];
add_block('hdlBasic/ROM', blk, 'Position', [595, 1603, 665, 1707]);
try set_param(blk, 'depth', 'M*N/8'); catch; end
try set_param(blk, 'initVector', 'rom_7'); catch; end
try set_param(blk, 'distributed_mem', 'Block RAM'); catch; end
try set_param(blk, 'rst', 'off'); catch; end
try set_param(blk, 'init_reg', '0'); catch; end
try set_param(blk, 'en', 'on'); catch; end
try set_param(blk, 'latency', '1'); catch; end
try set_param(blk, 'gui_display_data_type', 'Fixed-point'); catch; end
try set_param(blk, 'arith_type', 'Unsigned'); catch; end
try set_param(blk, 'bin_pt', '0'); catch; end
try set_param(blk, 'n_bits', '32'); catch; end
try set_param(blk, 'optimize', 'Area'); catch; end
try set_param(blk, 'use_rpm', 'on'); catch; end
try set_param(blk, 'simulation_type', 'fast_sim'); catch; end


% --- Instanciar Slice ---
blk = [caminho_sub, '/Slice'];
add_block('hdlBasic/Slice', blk, 'Position', [375, 512, 430, 538]);
try set_param(blk, 'nbits', str_bits); catch; end
try set_param(blk, 'boolean_output', 'off'); catch; end
try set_param(blk, 'mode', 'Lower Bit Location + Width'); catch; end
try set_param(blk, 'bit1', '0'); catch; end
try set_param(blk, 'base1', 'MSB of Input'); catch; end
try set_param(blk, 'bit0', '0'); catch; end
try set_param(blk, 'base0', 'LSB of Input'); catch; end

% --- Instanciar addr_rom ---
blk = [caminho_sub, '/addr_rom'];
add_block('hdlBasic/Gateway Out', blk, 'Position', [730, 645, 765, 665]);
try set_param(blk, 'inherit_from_input', 'off'); catch; end
try set_param(blk, 'bool_to_boolean', 'off'); catch; end
try set_param(blk, 'hdl_port', 'off'); catch; end
try set_param(blk, 'rows', '1'); catch; end
try set_param(blk, 'columns', '1'); catch; end
try set_param(blk, 'UseAsDAC', 'off'); catch; end
try set_param(blk, 'DACChannel', '''1'''); catch; end
try set_param(blk, 'interface', 'None'); catch; end
try set_param(blk, 'automatic_assignment', 'on'); catch; end
try set_param(blk, 'address_offset', 'hex2dec(''00'')'); catch; end
try set_param(blk, 'intf_name', ''''''); catch; end
try set_param(blk, 'intf_description', ''''''); catch; end
try set_param(blk, 'timing_constraint', 'None'); catch; end
try set_param(blk, 'locs_specified', 'off'); catch; end
try set_param(blk, 'LOCs', '{}'); catch; end
try set_param(blk, 'io_standard', '{}'); catch; end
try set_param(blk, 'sginterface', ''); catch; end
try set_param(blk, 'block_config', 'sysgen:gateway_out_config'); catch; end
try set_param(blk, 'block_width_w', '590'); catch; end
try set_param(blk, 'block_height_w', '620'); catch; end
try set_param(blk, 'block_width', '620'); catch; end
try set_param(blk, 'block_height', '750'); catch; end

% --- Instanciar counter ---
blk = [caminho_sub, '/counter'];
add_block('hdlBasic/Gateway Out', blk, 'Position', [445, 550, 480, 570]);
try set_param(blk, 'inherit_from_input', 'off'); catch; end
try set_param(blk, 'bool_to_boolean', 'off'); catch; end
try set_param(blk, 'hdl_port', 'off'); catch; end
try set_param(blk, 'rows', '1'); catch; end
try set_param(blk, 'columns', '1'); catch; end
try set_param(blk, 'UseAsDAC', 'off'); catch; end
try set_param(blk, 'DACChannel', '''1'''); catch; end
try set_param(blk, 'interface', 'None'); catch; end
try set_param(blk, 'automatic_assignment', 'on'); catch; end
try set_param(blk, 'address_offset', 'hex2dec(''00'')'); catch; end
try set_param(blk, 'intf_name', ''''''); catch; end
try set_param(blk, 'intf_description', ''''''); catch; end
try set_param(blk, 'timing_constraint', 'None'); catch; end
try set_param(blk, 'locs_specified', 'off'); catch; end
try set_param(blk, 'LOCs', '{}'); catch; end
try set_param(blk, 'io_standard', '{}'); catch; end
try set_param(blk, 'sginterface', ''); catch; end
try set_param(blk, 'block_config', 'sysgen:gateway_out_config'); catch; end
try set_param(blk, 'block_width_w', '590'); catch; end
try set_param(blk, 'block_height_w', '620'); catch; end
try set_param(blk, 'block_width', '620'); catch; end
try set_param(blk, 'block_height', '750'); catch; end

% --- Instanciar data_tvalid ---
blk = [caminho_sub, '/data_tvalid'];
add_block('hdlBasic/Gateway Out', blk, 'Position', [510, 420, 545, 440]);
try set_param(blk, 'inherit_from_input', 'off'); catch; end
try set_param(blk, 'bool_to_boolean', 'off'); catch; end
try set_param(blk, 'hdl_port', 'off'); catch; end
try set_param(blk, 'rows', '1'); catch; end
try set_param(blk, 'columns', '1'); catch; end
try set_param(blk, 'UseAsDAC', 'off'); catch; end
try set_param(blk, 'DACChannel', '''1'''); catch; end
try set_param(blk, 'interface', 'None'); catch; end
try set_param(blk, 'automatic_assignment', 'on'); catch; end
try set_param(blk, 'address_offset', 'hex2dec(''00'')'); catch; end
try set_param(blk, 'intf_name', ''''''); catch; end
try set_param(blk, 'intf_description', ''''''); catch; end
try set_param(blk, 'timing_constraint', 'None'); catch; end
try set_param(blk, 'locs_specified', 'off'); catch; end
try set_param(blk, 'LOCs', '{}'); catch; end
try set_param(blk, 'io_standard', '{}'); catch; end
try set_param(blk, 'sginterface', ''); catch; end
try set_param(blk, 'block_config', 'sysgen:gateway_out_config'); catch; end
try set_param(blk, 'block_width_w', '590'); catch; end
try set_param(blk, 'block_height_w', '620'); catch; end
try set_param(blk, 'block_width', '620'); catch; end
try set_param(blk, 'block_height', '750'); catch; end

% --- Instanciar en_rom ---
blk = [caminho_sub, '/en_rom'];
add_block('hdlBasic/Gateway Out', blk, 'Position', [730, 695, 765, 715]);
try set_param(blk, 'inherit_from_input', 'off'); catch; end
try set_param(blk, 'bool_to_boolean', 'off'); catch; end
try set_param(blk, 'hdl_port', 'off'); catch; end
try set_param(blk, 'rows', '1'); catch; end
try set_param(blk, 'columns', '1'); catch; end
try set_param(blk, 'UseAsDAC', 'off'); catch; end
try set_param(blk, 'DACChannel', '''1'''); catch; end
try set_param(blk, 'interface', 'None'); catch; end
try set_param(blk, 'automatic_assignment', 'on'); catch; end
try set_param(blk, 'address_offset', 'hex2dec(''00'')'); catch; end
try set_param(blk, 'intf_name', ''''''); catch; end
try set_param(blk, 'intf_description', ''''''); catch; end
try set_param(blk, 'timing_constraint', 'None'); catch; end
try set_param(blk, 'locs_specified', 'off'); catch; end
try set_param(blk, 'LOCs', '{}'); catch; end
try set_param(blk, 'io_standard', '{}'); catch; end
try set_param(blk, 'sginterface', ''); catch; end
try set_param(blk, 'block_config', 'sysgen:gateway_out_config'); catch; end
try set_param(blk, 'block_width_w', '590'); catch; end
try set_param(blk, 'block_height_w', '620'); catch; end
try set_param(blk, 'block_width', '620'); catch; end
try set_param(blk, 'block_height', '750'); catch; end

% --- Instanciar pilot_wr ---
blk = [caminho_sub, '/pilot_wr'];
add_block('hdlBasic/Logical', blk, 'Position', [50, 575, 90, 595]);
try set_param(blk, 'logical_function', 'NAND'); catch; end
try set_param(blk, 'inputs', '2'); catch; end
try set_param(blk, 'en', 'off'); catch; end
try set_param(blk, 'latency', '0'); catch; end
try set_param(blk, 'precision', 'Full'); catch; end
try set_param(blk, 'arith_type', 'Unsigned'); catch; end
try set_param(blk, 'bin_pt', '0'); catch; end
try set_param(blk, 'n_bits', '16'); catch; end
try set_param(blk, 'align_bp', 'on'); catch; end
try set_param(blk, 'block_config', 'sysgen:Logical_config'); catch; end

% --- Instanciar s_Ready ---
blk = [caminho_sub, '/s_Ready'];
add_block('hdlBasic/Gateway Out', blk, 'Position', [510, 345, 545, 365]);
try set_param(blk, 'inherit_from_input', 'off'); catch; end
try set_param(blk, 'bool_to_boolean', 'off'); catch; end
try set_param(blk, 'hdl_port', 'off'); catch; end
try set_param(blk, 'rows', '1'); catch; end
try set_param(blk, 'columns', '1'); catch; end
try set_param(blk, 'UseAsDAC', 'off'); catch; end
try set_param(blk, 'DACChannel', '''1'''); catch; end
try set_param(blk, 'interface', 'None'); catch; end
try set_param(blk, 'automatic_assignment', 'on'); catch; end
try set_param(blk, 'address_offset', 'hex2dec(''00'')'); catch; end
try set_param(blk, 'intf_name', ''''''); catch; end
try set_param(blk, 'intf_description', ''''''); catch; end
try set_param(blk, 'timing_constraint', 'None'); catch; end
try set_param(blk, 'locs_specified', 'off'); catch; end
try set_param(blk, 'LOCs', '{}'); catch; end
try set_param(blk, 'io_standard', '{}'); catch; end
try set_param(blk, 'sginterface', ''); catch; end
try set_param(blk, 'block_config', 'sysgen:gateway_out_config'); catch; end
try set_param(blk, 'block_width_w', '590'); catch; end
try set_param(blk, 'block_height_w', '620'); catch; end
try set_param(blk, 'block_width', '620'); catch; end
try set_param(blk, 'block_height', '750'); catch; end

% --- Instanciar sel_mux ---
blk = [caminho_sub, '/sel_mux'];
add_block('hdlBasic/Gateway Out', blk, 'Position', [1030, 440, 1080, 460]);
try set_param(blk, 'inherit_from_input', 'off'); catch; end
try set_param(blk, 'bool_to_boolean', 'off'); catch; end
try set_param(blk, 'hdl_port', 'off'); catch; end
try set_param(blk, 'rows', '1'); catch; end
try set_param(blk, 'columns', '1'); catch; end
try set_param(blk, 'UseAsDAC', 'off'); catch; end
try set_param(blk, 'DACChannel', '''1'''); catch; end
try set_param(blk, 'interface', 'None'); catch; end
try set_param(blk, 'automatic_assignment', 'on'); catch; end
try set_param(blk, 'address_offset', 'hex2dec(''00'')'); catch; end
try set_param(blk, 'intf_name', ''''''); catch; end
try set_param(blk, 'intf_description', ''''''); catch; end
try set_param(blk, 'timing_constraint', 'None'); catch; end
try set_param(blk, 'locs_specified', 'off'); catch; end
try set_param(blk, 'LOCs', '{}'); catch; end
try set_param(blk, 'io_standard', '{}'); catch; end
try set_param(blk, 'sginterface', ''); catch; end
try set_param(blk, 'block_config', 'sysgen:gateway_out_config'); catch; end
try set_param(blk, 'block_width_w', '590'); catch; end
try set_param(blk, 'block_height_w', '620'); catch; end
try set_param(blk, 'block_width', '620'); catch; end
try set_param(blk, 'block_height', '750'); catch; end

% --- Instanciar valid_all ---
blk = [caminho_sub, '/valid_all'];
add_block('hdlBasic/Gateway Out', blk, 'Position', [845, 450, 880, 470]);
try set_param(blk, 'inherit_from_input', 'on'); catch; end
try set_param(blk, 'bool_to_boolean', 'off'); catch; end
try set_param(blk, 'hdl_port', 'off'); catch; end
try set_param(blk, 'rows', '1'); catch; end
try set_param(blk, 'columns', '1'); catch; end
try set_param(blk, 'UseAsDAC', 'off'); catch; end
try set_param(blk, 'DACChannel', '''1'''); catch; end
try set_param(blk, 'interface', 'None'); catch; end
try set_param(blk, 'automatic_assignment', 'on'); catch; end
try set_param(blk, 'address_offset', 'hex2dec(''00'')'); catch; end
try set_param(blk, 'intf_name', ''''''); catch; end
try set_param(blk, 'intf_description', ''''''); catch; end
try set_param(blk, 'timing_constraint', 'None'); catch; end
try set_param(blk, 'locs_specified', 'off'); catch; end
try set_param(blk, 'LOCs', '{}'); catch; end
try set_param(blk, 'io_standard', '{}'); catch; end
try set_param(blk, 'sginterface', ''); catch; end
try set_param(blk, 'block_config', 'sysgen:gateway_out_config'); catch; end
try set_param(blk, 'block_width_w', '590'); catch; end
try set_param(blk, 'block_height_w', '620'); catch; end
try set_param(blk, 'block_width', '620'); catch; end
try set_param(blk, 'block_height', '750'); catch; end

% --- Instanciar valid_pilot ---
blk = [caminho_sub, '/valid_pilot'];
add_block('hdlBasic/Gateway Out', blk, 'Position', [730, 480, 765, 500]);
try set_param(blk, 'inherit_from_input', 'off'); catch; end
try set_param(blk, 'bool_to_boolean', 'off'); catch; end
try set_param(blk, 'hdl_port', 'off'); catch; end
try set_param(blk, 'rows', '1'); catch; end
try set_param(blk, 'columns', '1'); catch; end
try set_param(blk, 'UseAsDAC', 'off'); catch; end
try set_param(blk, 'DACChannel', '''1'''); catch; end
try set_param(blk, 'interface', 'None'); catch; end
try set_param(blk, 'automatic_assignment', 'on'); catch; end
try set_param(blk, 'address_offset', 'hex2dec(''00'')'); catch; end
try set_param(blk, 'intf_name', ''''''); catch; end
try set_param(blk, 'intf_description', ''''''); catch; end
try set_param(blk, 'timing_constraint', 'None'); catch; end
try set_param(blk, 'locs_specified', 'off'); catch; end
try set_param(blk, 'LOCs', '{}'); catch; end
try set_param(blk, 'io_standard', '{}'); catch; end
try set_param(blk, 'sginterface', ''); catch; end
try set_param(blk, 'block_config', 'sysgen:gateway_out_config'); catch; end
try set_param(blk, 'block_width_w', '590'); catch; end
try set_param(blk, 'block_height_w', '620'); catch; end
try set_param(blk, 'block_width', '620'); catch; end
try set_param(blk, 'block_height', '750'); catch; end

% --- Instanciar pilot_end ---
blk = [caminho_sub, '/pilot_end'];
add_block('built-in/Outport', blk, 'Position', [295, 728, 325, 742]);
set_param(blk, 'Orientation', 'left');
set_param(blk, 'Port', '1');

% --- Instanciar m_valid ---
blk = [caminho_sub, '/m_valid'];
add_block('built-in/Outport', blk, 'Position', [850, 403, 880, 417]);
set_param(blk, 'Port', '2');

% --- Instanciar m_data ---
blk = [caminho_sub, '/m_data'];
add_block('built-in/Outport', blk, 'Position', [1150, 518, 1180, 532]);
set_param(blk, 'Port', '3');

% --- Instanciar s_ready ---
blk = [caminho_sub, '/s_ready'];
add_block('built-in/Outport', blk, 'Position', [430, 323, 460, 337]);
set_param(blk, 'Orientation', 'left');
set_param(blk, 'Port', '4');

% lines
add_line(caminho_sub, 'Delay1/1', 'Mux/1', 'autorouting', 'on');
add_line(caminho_sub, 'Delay1/1', 'sel_mux/1', 'autorouting', 'on');
add_line(caminho_sub, 'pilot_wr/1', 'Logical5/2', 'autorouting', 'on');
add_line(caminho_sub, 'data_wr/1', 'Delay1/1', 'autorouting', 'on');
add_line(caminho_sub, 'data_wr/1', 'pilot_wr/1', 'autorouting', 'on');
add_line(caminho_sub, 'data_wr/1', 'pilot_wr/2', 'autorouting', 'on');
add_line(caminho_sub, 'Concat/1', 'Mux/2', 'autorouting', 'on');
add_line(caminho_sub, 's_data/1', 'Mux/3', 'autorouting', 'on');
add_line(caminho_sub, 'Constant2/1', 'Pilot1/1', 'autorouting', 'on');
add_line(caminho_sub, 'Pilot1/1', 'pilot_end/1', 'autorouting', 'on');
add_line(caminho_sub, 'Delay/1', 'valid_pilot/1', 'autorouting', 'on');
add_line(caminho_sub, 'Delay/1', 'Logical2/2', 'autorouting', 'on');
add_line(caminho_sub, 'ROM/1', 'Concat/8', 'autorouting', 'on');
add_line(caminho_sub, 'ROM1/1', 'Concat/7', 'autorouting', 'on');
add_line(caminho_sub, 'ROM2/1', 'Concat/6', 'autorouting', 'on');
add_line(caminho_sub, 'ROM3/1', 'Concat/5', 'autorouting', 'on');
add_line(caminho_sub, 'ROM4/1', 'Concat/4', 'autorouting', 'on');
add_line(caminho_sub, 'ROM5/1', 'Concat/3', 'autorouting', 'on');
add_line(caminho_sub, 'ROM6/1', 'Concat/2', 'autorouting', 'on');
add_line(caminho_sub, 'ROM7/1', 'Concat/1', 'autorouting', 'on');
add_line(caminho_sub, 'Logical5/1', 'ROM/2', 'autorouting', 'on');
add_line(caminho_sub, 'Logical5/1', 'Delay/1', 'autorouting', 'on');
add_line(caminho_sub, 'Logical5/1', 'ROM1/2', 'autorouting', 'on');
add_line(caminho_sub, 'Logical5/1', 'ROM3/2', 'autorouting', 'on');
add_line(caminho_sub, 'Logical5/1', 'ROM4/2', 'autorouting', 'on');
add_line(caminho_sub, 'Logical5/1', 'ROM5/2', 'autorouting', 'on');
add_line(caminho_sub, 'Logical5/1', 'ROM6/2', 'autorouting', 'on');
add_line(caminho_sub, 'Logical5/1', 'ROM7/2', 'autorouting', 'on');
add_line(caminho_sub, 'Logical5/1', 'ROM2/2', 'autorouting', 'on');
add_line(caminho_sub, 'Logical5/1', 'en_rom/1', 'autorouting', 'on');
add_line(caminho_sub, 'Logical5/1', 'Counter/2', 'autorouting', 'on');
add_line(caminho_sub, 'reset/1', 'Counter/1', 'autorouting', 'on');
add_line(caminho_sub, 'Logical2/1', 'valid_all/1', 'autorouting', 'on');
add_line(caminho_sub, 'Logical2/1', 'm_valid/1', 'autorouting', 'on');
add_line(caminho_sub, 'm_ready/1', 's_ready/1', 'autorouting', 'on');
add_line(caminho_sub, 'm_ready/1', 's_Ready/1', 'autorouting', 'on');
add_line(caminho_sub, 'm_ready/1', 'Logical5/1', 'autorouting', 'on');
add_line(caminho_sub, 'Slice/1', 'ROM1/1', 'autorouting', 'on');
add_line(caminho_sub, 'Slice/1', 'ROM2/1', 'autorouting', 'on');
add_line(caminho_sub, 'Slice/1', 'ROM3/1', 'autorouting', 'on');
add_line(caminho_sub, 'Slice/1', 'ROM4/1', 'autorouting', 'on');
add_line(caminho_sub, 'Slice/1', 'ROM5/1', 'autorouting', 'on');
add_line(caminho_sub, 'Slice/1', 'ROM6/1', 'autorouting', 'on');
add_line(caminho_sub, 'Slice/1', 'ROM7/1', 'autorouting', 'on');
add_line(caminho_sub, 'Slice/1', 'addr_rom/1', 'autorouting', 'on');
add_line(caminho_sub, 'Slice/1', 'ROM/1', 'autorouting', 'on');
add_line(caminho_sub, 'data_valid/1', 'data_tvalid/1', 'autorouting', 'on');
add_line(caminho_sub, 'data_valid/1', 'Logical2/1', 'autorouting', 'on');
add_line(caminho_sub, 'Counter/1', 'Slice/1', 'autorouting', 'on');
add_line(caminho_sub, 'Counter/1', 'Pilot1/2', 'autorouting', 'on');
add_line(caminho_sub, 'Counter/1', 'counter/1', 'autorouting', 'on');
add_line(caminho_sub, 'Mux/1', 'm_data/1', 'autorouting', 'on');

% Add Colour
set_param(caminho_sub, 'BackgroundColor', 'magenta');

pause(2);
% Pilot DATA CONTROL

caminho_sub = [novo_modelo, '/OTFS_Tx/Pilot_Data_Ctrl'];
set_param(caminho_sub, 'BackgroundColor', 'magenta');

% --- Instanciar data_valid ---
blk = [caminho_sub, '/data_valid'];
add_block('built-in/Inport', blk, 'Position', [920, 193, 950, 207]);
set_param(blk, 'Orientation', 'left');
set_param(blk, 'Port', '1');

% --- Instanciar reset ---
blk = [caminho_sub, '/reset'];
add_block('built-in/Inport', blk, 'Position', [920, 98, 950, 112]);
set_param(blk, 'Orientation', 'left');
set_param(blk, 'Port', '2');

% --- Instanciar pilot_end ---
blk = [caminho_sub, '/pilot_end'];
add_block('built-in/Inport', blk, 'Position', [745, 118, 775, 132]);
set_param(blk, 'Orientation', 'left');
set_param(blk, 'Port', '3');

% --- Instanciar Constant ---
blk = [caminho_sub, '/Constant'];
add_block('hdlBasic/Constant', blk, 'Position', [775, 229, 810, 251]);
set_param(blk, 'Orientation', 'left');
try set_param(blk, 'const', 'M*N/8-2'); catch; end
try set_param(blk, 'gui_display_data_type', 'Fixed-point'); catch; end
try set_param(blk, 'arith_type', 'Unsigned'); catch; end
try set_param(blk, 'bin_pt', '0'); catch; end
try set_param(blk, 'n_bits', str_bits); catch; end
try set_param(blk, 'explicit_period', 'on'); catch; end
try set_param(blk, 'period', 'T_sim'); catch; end

% --- Instanciar Logical ---
blk = [caminho_sub, '/Logical'];
add_block('hdlBasic/Logical', blk, 'Position', [790, 60, 820, 95]);
set_param(blk, 'Orientation', 'left');
try set_param(blk, 'logical_function', 'OR'); catch; end
try set_param(blk, 'inputs', '2'); catch; end
try set_param(blk, 'en', 'off'); catch; end
try set_param(blk, 'latency', '0'); catch; end
try set_param(blk, 'precision', 'Full'); catch; end
try set_param(blk, 'align_bp', 'on'); catch; end

% --- Instanciar Relational ---
blk = [caminho_sub, '/Relational'];
add_block('hdlBasic/Relational', blk, 'Position', [680, 187, 735, 223]);
set_param(blk, 'Orientation', 'left');
try set_param(blk, 'mode', 'a=b'); catch; end
try set_param(blk, 'op_type', 'Bool'); catch; end
try set_param(blk, 'en', 'off'); catch; end
try set_param(blk, 'latency', '0'); catch; end


% --- Instanciar Slice3 ---
blk = [caminho_sub, '/Slice3'];
add_block('hdlBasic/Slice', blk, 'Position', [535, 107, 575, 133]);
set_param(blk, 'Orientation', 'left');
try set_param(blk, 'nbits', '1'); catch; end
try set_param(blk, 'boolean_output', 'on'); catch; end
try set_param(blk, 'mode', 'Lower Bit Location + Width'); catch; end
try set_param(blk, 'bit1', '0'); catch; end
try set_param(blk, 'base1', 'MSB of Input'); catch; end
try set_param(blk, 'bit0', '0'); catch; end
try set_param(blk, 'base0', 'LSB of Input'); catch; end

% --- Instanciar d_valid ---
blk = [caminho_sub, '/d_valid'];
add_block('hdlBasic/Gateway Out', blk, 'Position', [995, 230, 1030, 250]);
try set_param(blk, 'inherit_from_input', 'off'); catch; end
try set_param(blk, 'bool_to_boolean', 'off'); catch; end
try set_param(blk, 'hdl_port', 'off'); catch; end
try set_param(blk, 'rows', '1'); catch; end
try set_param(blk, 'columns', '1'); catch; end
try set_param(blk, 'UseAsDAC', 'off'); catch; end
try set_param(blk, 'DACChannel', '''1'''); catch; end
try set_param(blk, 'interface', 'None'); catch; end
try set_param(blk, 'automatic_assignment', 'on'); catch; end
try set_param(blk, 'address_offset', 'hex2dec(''00'')'); catch; end
try set_param(blk, 'intf_name', ''''''); catch; end
try set_param(blk, 'intf_description', ''''''); catch; end
try set_param(blk, 'timing_constraint', 'None'); catch; end
try set_param(blk, 'locs_specified', 'off'); catch; end
try set_param(blk, 'LOCs', '{}'); catch; end
try set_param(blk, 'io_standard', '{}'); catch; end
try set_param(blk, 'sginterface', ''); catch; end
try set_param(blk, 'maskContainerNames', 'group4'); catch; end
try set_param(blk, 'block_config', 'sysgen:gateway_out_config'); catch; end
try set_param(blk, 'block_width_w', '590'); catch; end
try set_param(blk, 'block_height_w', '620'); catch; end
try set_param(blk, 'block_width', '620'); catch; end
try set_param(blk, 'block_height', '750'); catch; end

% --- Instanciar data ---
blk = [caminho_sub, '/data'];
add_block('hdlBasic/Counter', blk, 'Position', [775, 175, 835, 210]);
set_param(blk, 'Orientation', 'left');
try set_param(blk, 'cnt_type', 'Count limited'); catch; end
try set_param(blk, 'cnt_to', 'M*N/8-1'); catch; end
try set_param(blk, 'operation', 'Up'); catch; end
try set_param(blk, 'start_count', '0'); catch; end
try set_param(blk, 'cnt_by_val', '1'); catch; end
try set_param(blk, 'arith_type', 'Unsigned'); catch; end
try set_param(blk, 'bin_pt', '0'); catch; end
try set_param(blk, 'n_bits', str_bits); catch; end
try set_param(blk, 'load_pin', 'off'); catch; end
try set_param(blk, 'rst', 'on'); catch; end
try set_param(blk, 'en', 'on'); catch; end
try set_param(blk, 'explicit_period', 'Explicit'); catch; end
try set_param(blk, 'period', 'T_sim'); catch; end
try set_param(blk, 'use_behavioral_HDL', 'off'); catch; end
try set_param(blk, 'implementation', 'Fabric'); catch; end
try set_param(blk, 'use_rpm', ''); catch; end
try set_param(blk, 'xlcconfig', ''); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Counter_config'); catch; end
try set_param(blk, 'block_width', '531'); catch; end
try set_param(blk, 'block_height', '1023'); catch; end

% --- Instanciar data_valid_counter ---
blk = [caminho_sub, '/data_valid_counter'];
add_block('hdlBasic/Gateway Out', blk, 'Position', [995, 145, 1030, 165]);
try set_param(blk, 'inherit_from_input', 'off'); catch; end
try set_param(blk, 'bool_to_boolean', 'off'); catch; end
try set_param(blk, 'hdl_port', 'off'); catch; end
try set_param(blk, 'rows', '1'); catch; end
try set_param(blk, 'columns', '1'); catch; end
try set_param(blk, 'UseAsDAC', 'off'); catch; end
try set_param(blk, 'DACChannel', '''1'''); catch; end
try set_param(blk, 'interface', 'None'); catch; end
try set_param(blk, 'automatic_assignment', 'on'); catch; end
try set_param(blk, 'address_offset', 'hex2dec(''00'')'); catch; end
try set_param(blk, 'intf_name', ''''''); catch; end
try set_param(blk, 'intf_description', ''''''); catch; end
try set_param(blk, 'timing_constraint', 'None'); catch; end
try set_param(blk, 'locs_specified', 'off'); catch; end
try set_param(blk, 'LOCs', '{}'); catch; end
try set_param(blk, 'io_standard', '{}'); catch; end
try set_param(blk, 'sginterface', ''); catch; end
try set_param(blk, 'maskContainerNames', 'group4'); catch; end
try set_param(blk, 'block_config', 'sysgen:gateway_out_config'); catch; end
try set_param(blk, 'block_width_w', '590'); catch; end
try set_param(blk, 'block_height_w', '620'); catch; end
try set_param(blk, 'block_width', '620'); catch; end
try set_param(blk, 'block_height', '750'); catch; end

% --- Instanciar data_write ---
blk = [caminho_sub, '/data_write'];
add_block('hdlBasic/Gateway Out', blk, 'Position', [445, 172, 485, 188]);
set_param(blk, 'Orientation', 'left');
try set_param(blk, 'inherit_from_input', 'off'); catch; end
try set_param(blk, 'bool_to_boolean', 'off'); catch; end
try set_param(blk, 'hdl_port', 'off'); catch; end
try set_param(blk, 'rows', '1'); catch; end
try set_param(blk, 'columns', '1'); catch; end
try set_param(blk, 'UseAsDAC', 'off'); catch; end
try set_param(blk, 'DACChannel', '''1'''); catch; end
try set_param(blk, 'interface', 'None'); catch; end
try set_param(blk, 'automatic_assignment', 'on'); catch; end
try set_param(blk, 'address_offset', 'hex2dec(''00'')'); catch; end
try set_param(blk, 'intf_name', ''''''); catch; end
try set_param(blk, 'intf_description', ''''''); catch; end
try set_param(blk, 'timing_constraint', 'None'); catch; end
try set_param(blk, 'locs_specified', 'off'); catch; end
try set_param(blk, 'LOCs', '{}'); catch; end
try set_param(blk, 'io_standard', '{}'); catch; end
try set_param(blk, 'sginterface', ''); catch; end
try set_param(blk, 'maskContainerNames', 'group4'); catch; end
try set_param(blk, 'block_config', 'sysgen:gateway_out_config'); catch; end
try set_param(blk, 'block_width_w', '590'); catch; end
try set_param(blk, 'block_height_w', '620'); catch; end
try set_param(blk, 'block_width', '620'); catch; end
try set_param(blk, 'block_height', '750'); catch; end

% --- Instanciar en_pilot_Sel ---
blk = [caminho_sub, '/en_pilot_Sel'];
add_block('hdlBasic/Gateway Out', blk, 'Position', [820, -50, 855, -30]);
try set_param(blk, 'inherit_from_input', 'off'); catch; end
try set_param(blk, 'bool_to_boolean', 'off'); catch; end
try set_param(blk, 'hdl_port', 'off'); catch; end
try set_param(blk, 'rows', '1'); catch; end
try set_param(blk, 'columns', '1'); catch; end
try set_param(blk, 'UseAsDAC', 'off'); catch; end
try set_param(blk, 'DACChannel', '''1'''); catch; end
try set_param(blk, 'interface', 'None'); catch; end
try set_param(blk, 'automatic_assignment', 'on'); catch; end
try set_param(blk, 'address_offset', 'hex2dec(''00'')'); catch; end
try set_param(blk, 'intf_name', ''''''); catch; end
try set_param(blk, 'intf_description', ''''''); catch; end
try set_param(blk, 'timing_constraint', 'None'); catch; end
try set_param(blk, 'locs_specified', 'off'); catch; end
try set_param(blk, 'LOCs', '{}'); catch; end
try set_param(blk, 'io_standard', '{}'); catch; end
try set_param(blk, 'sginterface', ''); catch; end
try set_param(blk, 'maskContainerNames', 'group4'); catch; end
try set_param(blk, 'block_config', 'sysgen:gateway_out_config'); catch; end
try set_param(blk, 'block_width_w', '590'); catch; end
try set_param(blk, 'block_height_w', '620'); catch; end
try set_param(blk, 'block_width', '620'); catch; end
try set_param(blk, 'block_height', '750'); catch; end

% --- Instanciar pilot_sel ---
blk = [caminho_sub, '/pilot_sel'];
add_block('hdlBasic/Counter', blk, 'Position', [630, 101, 695, 134]);
set_param(blk, 'Orientation', 'left');
try set_param(blk, 'cnt_type', 'Count limited'); catch; end
try set_param(blk, 'cnt_to', '1'); catch; end
try set_param(blk, 'operation', 'Up'); catch; end
try set_param(blk, 'start_count', '0'); catch; end
try set_param(blk, 'cnt_by_val', '1'); catch; end
try set_param(blk, 'arith_type', 'Unsigned'); catch; end
try set_param(blk, 'n_bits', '2'); catch; end
try set_param(blk, 'bin_pt', '0'); catch; end
try set_param(blk, 'load_pin', 'off'); catch; end
try set_param(blk, 'rst', 'on'); catch; end
try set_param(blk, 'en', 'on'); catch; end
try set_param(blk, 'explicit_period', 'Explicit'); catch; end
try set_param(blk, 'period', 'T_sim'); catch; end
try set_param(blk, 'use_behavioral_HDL', 'off'); catch; end
try set_param(blk, 'implementation', 'Fabric'); catch; end
try set_param(blk, 'use_rpm', ''); catch; end
try set_param(blk, 'xlcconfig', ''); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Counter_config'); catch; end
try set_param(blk, 'block_width', '531'); catch; end
try set_param(blk, 'block_height', '1023'); catch; end

% --- Instanciar reset_pilotsel ---
blk = [caminho_sub, '/reset_pilotsel'];
add_block('hdlBasic/Gateway Out', blk, 'Position', [820, 0, 855, 20]);
try set_param(blk, 'inherit_from_input', 'off'); catch; end
try set_param(blk, 'bool_to_boolean', 'off'); catch; end
try set_param(blk, 'hdl_port', 'off'); catch; end
try set_param(blk, 'rows', '1'); catch; end
try set_param(blk, 'columns', '1'); catch; end
try set_param(blk, 'UseAsDAC', 'off'); catch; end
try set_param(blk, 'DACChannel', '''1'''); catch; end
try set_param(blk, 'interface', 'None'); catch; end
try set_param(blk, 'automatic_assignment', 'on'); catch; end
try set_param(blk, 'address_offset', 'hex2dec(''00'')'); catch; end
try set_param(blk, 'intf_name', ''''''); catch; end
try set_param(blk, 'intf_description', ''''''); catch; end
try set_param(blk, 'timing_constraint', 'None'); catch; end
try set_param(blk, 'locs_specified', 'off'); catch; end
try set_param(blk, 'LOCs', '{}'); catch; end
try set_param(blk, 'io_standard', '{}'); catch; end
try set_param(blk, 'sginterface', ''); catch; end
try set_param(blk, 'maskContainerNames', 'group4'); catch; end
try set_param(blk, 'block_config', 'sysgen:gateway_out_config'); catch; end
try set_param(blk, 'block_width_w', '590'); catch; end
try set_param(blk, 'block_height_w', '620'); catch; end
try set_param(blk, 'block_width', '620'); catch; end
try set_param(blk, 'block_height', '750'); catch; end

% --- Instanciar data_wr ---
blk = [caminho_sub, '/data_wr'];
add_block('built-in/Outport', blk, 'Position', [450, 113, 480, 127]);
set_param(blk, 'Orientation', 'left');
set_param(blk, 'Port', '1');

% lines
add_line(caminho_sub, 'data_valid/1', 'data/2', 'autorouting', 'on');
add_line(caminho_sub, 'data_valid/1', 'd_valid/1', 'autorouting', 'on');
add_line(caminho_sub, 'pilot_end/1', 'pilot_sel/2', 'autorouting', 'on');
add_line(caminho_sub, 'pilot_end/1', 'en_pilot_Sel/1', 'autorouting', 'on');
add_line(caminho_sub, 'Logical/1', 'reset_pilotsel/1', 'autorouting', 'on');
add_line(caminho_sub, 'Logical/1', 'pilot_sel/1', 'autorouting', 'on');
add_line(caminho_sub, 'reset/1', 'Logical/1', 'autorouting', 'on');
add_line(caminho_sub, 'reset/1', 'data/1', 'autorouting', 'on');
add_line(caminho_sub, 'data/1', 'Relational/1', 'autorouting', 'on');
add_line(caminho_sub, 'data/1', 'data_valid_counter/1', 'autorouting', 'on');
add_line(caminho_sub, 'Slice3/1', 'data_write/1', 'autorouting', 'on');
add_line(caminho_sub, 'Slice3/1', 'data_wr/1', 'autorouting', 'on');
add_line(caminho_sub, 'Relational/1', 'Logical/2', 'autorouting', 'on');
add_line(caminho_sub, 'Constant/1', 'Relational/2', 'autorouting', 'on');
add_line(caminho_sub, 'pilot_sel/1', 'Slice3/1', 'autorouting', 'on');

pause(2);

% DD Wr
caminho_sub = [novo_modelo, '/OTFS_Tx/DD_wr'];

% --- Instanciar s_valid ---
blk = [caminho_sub, '/s_valid'];
add_block('built-in/Inport', blk, 'Position', [2890, 3663, 2920, 3677]);
set_param(blk, 'Port', '1');

% --- Instanciar data ---
blk = [caminho_sub, '/data'];
add_block('built-in/Inport', blk, 'Position', [2985, 3693, 3015, 3707]);
set_param(blk, 'Port', '2');

% --- Instanciar reset ---
blk = [caminho_sub, '/reset'];
add_block('built-in/Inport', blk, 'Position', [2740, 3233, 2770, 3247]);
set_param(blk, 'Port', '3');

% --- Instanciar can_write ---
blk = [caminho_sub, '/can_write'];
add_block('built-in/Inport', blk, 'Position', [2740, 3373, 2770, 3387]);
set_param(blk, 'Port', '4');


% --- Instanciar AXI FIFO ---
blk = [caminho_sub, '/AXI FIFO'];
add_block('hdlBasic/AXI FIFO', blk, 'Position', [3130, 3592, 3235, 3718]);
try set_param(blk, 'input_depth_axis', '16'); catch; end
try set_param(blk, 'actual_fifo_depth_label', '18'); catch; end
try set_param(blk, 'enable_tdata', 'on'); catch; end
try set_param(blk, 'enable_tdest', 'off'); catch; end
try set_param(blk, 'enable_tstrb', 'off'); catch; end
try set_param(blk, 'enable_tready', 'on'); catch; end
try set_param(blk, 'enable_tid', 'off'); catch; end
try set_param(blk, 'enable_tuser', 'off'); catch; end
try set_param(blk, 'enable_tkeep', 'off'); catch; end
try set_param(blk, 'enable_tlast', 'off'); catch; end
try set_param(blk, 'has_aresetn', 'on'); catch; end
try set_param(blk, 'enable_data_counts_axis', 'on'); catch; end
try set_param(blk, 'fifo_implementation_type_axis', 'Common Clock Block RAM'); catch; end
try set_param(blk, 'trim_axipin_name', 'on'); catch; end
try set_param(blk, 'xlcconfig', ''); catch; end
try set_param(blk, 'programmable_full_type_axis', 'Full'); catch; end
try set_param(blk, 'full_threshold_assert_value_axis', '0'); catch; end
try set_param(blk, 'programmable_empty_type_axis', 'Empty'); catch; end
try set_param(blk, 'empty_threshold_assert_value_axis', '1022'); catch; end
try set_param(blk, 'underflow_flag_axi', '0'); catch; end
try set_param(blk, 'underflow_sense_axi', 'Active High'); catch; end
try set_param(blk, 'overflow_flag_axi', '0'); catch; end
try set_param(blk, 'overflow_sense_axi', 'Active High'); catch; end
try set_param(blk, 'simulation_type', 'fast_sim'); catch; end

% --- Instanciar Addr_Write_BRAM2_1 ---
blk = [caminho_sub, '/Addr_Write_BRAM2_1'];
add_block('hdlBasic/Counter', blk, 'Position', [3230, 3303, 3275, 3352]);
try set_param(blk, 'cnt_type', 'Count limited'); catch; end
try set_param(blk, 'cnt_to', 'M*N/8-1'); catch; end
try set_param(blk, 'operation', 'Up'); catch; end
try set_param(blk, 'start_count', '0'); catch; end
try set_param(blk, 'cnt_by_val', '1'); catch; end
try set_param(blk, 'arith_type', 'Unsigned'); catch; end
try set_param(blk, 'bin_pt', '0'); catch; end
try set_param(blk, 'n_bits', str_bits); catch; end
try set_param(blk, 'load_pin', 'off'); catch; end
try set_param(blk, 'rst', 'on'); catch; end
try set_param(blk, 'en', 'on'); catch; end
try set_param(blk, 'explicit_period', 'Explicit'); catch; end
try set_param(blk, 'period', 'T_sim'); catch; end
try set_param(blk, 'use_behavioral_HDL', 'off'); catch; end
try set_param(blk, 'implementation', 'Fabric'); catch; end
try set_param(blk, 'use_rpm', ''); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Counter_config'); catch; end
try set_param(blk, 'block_width', '531'); catch; end
try set_param(blk, 'block_height', '1023'); catch; end

% --- Instanciar Constant ---
blk = [caminho_sub, '/Constant'];
add_block('hdlBasic/Constant', blk, 'Position', [3155, 3744, 3185, 3766]);
try set_param(blk, 'const', '10'); catch; end
try set_param(blk, 'gui_display_data_type', 'Fixed-point'); catch; end
try set_param(blk, 'arith_type', 'Unsigned'); catch; end
try set_param(blk, 'bin_pt', '0'); catch; end
try set_param(blk, 'n_bits', '5'); catch; end
try set_param(blk, 'explicit_period', 'on'); catch; end
try set_param(blk, 'period', 'T_sim'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Constant_config'); catch; end

% --- Instanciar Constant8 ---
blk = [caminho_sub, '/Constant8'];
add_block('hdlBasic/Constant', blk, 'Position', [3340, 3174, 3375, 3196]);
set_param(blk, 'Orientation', 'left');
try set_param(blk, 'const', 'M*N/8-1'); catch; end
try set_param(blk, 'gui_display_data_type', 'Fixed-point'); catch; end
try set_param(blk, 'arith_type', 'Unsigned'); catch; end
try set_param(blk, 'bin_pt', '0'); catch; end
try set_param(blk, 'n_bits', str_bits); catch; end
try set_param(blk, 'explicit_period', 'on'); catch; end
try set_param(blk, 'period', 'T_sim'); catch; end
try set_param(blk, 'XmcBlockStatus', '1'); catch; end
try set_param(blk, 'param_sync_needed', ''); catch; end
try set_param(blk, 'SD', '{''const''=>''DoubleArray'',''gui_display_data_type''=>''Int'',''arith_type''=>''Int'',''n_bits''=>''Int'',''bin_pt''=>''Int'',''preci_type''=>''Int'',''exp_width''=>''Int'',''frac_width''=>''Int'',''explicit_period''=>''Int'',''period''=>''Double'',''xinports''=>''DoubleVector'',''xoutports''=>''DoubleVector'',''block_type''=>''String''}'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Constant_config'); catch; end

% --- Instanciar Gateway Out ---
blk = [caminho_sub, '/Gateway Out'];
add_block('hdlBasic/Gateway Out', blk, 'Position', [3430, 3245, 3450, 3275]);
set_param(blk, 'Orientation', 'up');
try set_param(blk, 'inherit_from_input', 'off'); catch; end
try set_param(blk, 'bool_to_boolean', 'off'); catch; end
try set_param(blk, 'hdl_port', 'off'); catch; end
try set_param(blk, 'rows', '1'); catch; end
try set_param(blk, 'columns', '1'); catch; end
try set_param(blk, 'UseAsDAC', 'off'); catch; end
try set_param(blk, 'DACChannel', '''1'''); catch; end
try set_param(blk, 'interface', 'None'); catch; end
try set_param(blk, 'automatic_assignment', 'on'); catch; end
try set_param(blk, 'address_offset', 'hex2dec(''00'')'); catch; end
try set_param(blk, 'intf_name', ''''''); catch; end
try set_param(blk, 'intf_description', ''''''); catch; end
try set_param(blk, 'timing_constraint', 'None'); catch; end
try set_param(blk, 'locs_specified', 'off'); catch; end
try set_param(blk, 'LOCs', '{}'); catch; end
try set_param(blk, 'io_standard', '{}'); catch; end
try set_param(blk, 'sginterface', ''); catch; end
try set_param(blk, 'maskContainerNames', 'group4'); catch; end
try set_param(blk, 'block_config', 'sysgen:gateway_out_config'); catch; end
try set_param(blk, 'block_width_w', '590'); catch; end
try set_param(blk, 'block_height_w', '620'); catch; end
try set_param(blk, 'block_width', '620'); catch; end
try set_param(blk, 'block_height', '750'); catch; end

% --- Instanciar Gateway Out3 ---
blk = [caminho_sub, '/Gateway Out3'];
add_block('hdlBasic/Gateway Out', blk, 'Position', [3525, 3435, 3545, 3465]);
set_param(blk, 'Orientation', 'down');
try set_param(blk, 'inherit_from_input', 'on'); catch; end
try set_param(blk, 'bool_to_boolean', 'off'); catch; end
try set_param(blk, 'hdl_port', 'off'); catch; end
try set_param(blk, 'rows', '1'); catch; end
try set_param(blk, 'columns', '1'); catch; end
try set_param(blk, 'UseAsDAC', 'off'); catch; end
try set_param(blk, 'DACChannel', '''1'''); catch; end
try set_param(blk, 'interface', 'None'); catch; end
try set_param(blk, 'automatic_assignment', 'on'); catch; end
try set_param(blk, 'address_offset', 'hex2dec(''00'')'); catch; end
try set_param(blk, 'intf_name', ''''''); catch; end
try set_param(blk, 'intf_description', ''''''); catch; end
try set_param(blk, 'timing_constraint', 'None'); catch; end
try set_param(blk, 'locs_specified', 'off'); catch; end
try set_param(blk, 'LOCs', '{}'); catch; end
try set_param(blk, 'io_standard', '{}'); catch; end
try set_param(blk, 'sginterface', ''); catch; end
try set_param(blk, 'maskContainerNames', 'group4'); catch; end
try set_param(blk, 'block_config', 'sysgen:gateway_out_config'); catch; end
try set_param(blk, 'block_width_w', '590'); catch; end
try set_param(blk, 'block_height_w', '620'); catch; end
try set_param(blk, 'block_width', '620'); catch; end
try set_param(blk, 'block_height', '750'); catch; end

% --- Instanciar Gateway Out5 ---
blk = [caminho_sub, '/Gateway Out5'];
add_block('hdlBasic/Gateway Out', blk, 'Position', [3085, 3955, 3115, 3975]);
try set_param(blk, 'inherit_from_input', 'off'); catch; end
try set_param(blk, 'bool_to_boolean', 'off'); catch; end
try set_param(blk, 'hdl_port', 'off'); catch; end
try set_param(blk, 'rows', '1'); catch; end
try set_param(blk, 'columns', '1'); catch; end
try set_param(blk, 'UseAsDAC', 'off'); catch; end
try set_param(blk, 'DACChannel', '''1'''); catch; end
try set_param(blk, 'interface', 'None'); catch; end
try set_param(blk, 'automatic_assignment', 'on'); catch; end
try set_param(blk, 'address_offset', 'hex2dec(''00'')'); catch; end
try set_param(blk, 'intf_name', ''''''); catch; end
try set_param(blk, 'intf_description', ''''''); catch; end
try set_param(blk, 'timing_constraint', 'None'); catch; end
try set_param(blk, 'locs_specified', 'off'); catch; end
try set_param(blk, 'LOCs', '{}'); catch; end
try set_param(blk, 'io_standard', '{}'); catch; end
try set_param(blk, 'sginterface', ''); catch; end
try set_param(blk, 'maskContainerNames', 'group4'); catch; end
try set_param(blk, 'block_config', 'sysgen:gateway_out_config'); catch; end
try set_param(blk, 'block_width_w', '590'); catch; end
try set_param(blk, 'block_height_w', '620'); catch; end
try set_param(blk, 'block_width', '620'); catch; end
try set_param(blk, 'block_height', '750'); catch; end

% --- Instanciar Logical ---
blk = [caminho_sub, '/Logical'];
add_block('hdlBasic/Logical', blk, 'Position', [3045, 3600, 3080, 3620]);
try set_param(blk, 'logical_function', 'NAND'); catch; end
try set_param(blk, 'inputs', '2'); catch; end
try set_param(blk, 'en', 'off'); catch; end
try set_param(blk, 'latency', '0'); catch; end
try set_param(blk, 'precision', 'Full'); catch; end
try set_param(blk, 'align_bp', 'on'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Logical_config'); catch; end

% --- Instanciar Logical9 ---
blk = [caminho_sub, '/Logical9'];
add_block('hdlBasic/Logical', blk, 'Position', [3370, 3737, 3400, 3773]);
try set_param(blk, 'logical_function', 'AND'); catch; end
try set_param(blk, 'inputs', '2'); catch; end
try set_param(blk, 'en', 'off'); catch; end
try set_param(blk, 'latency', '0'); catch; end
try set_param(blk, 'precision', 'Full'); catch; end
try set_param(blk, 'align_bp', 'on'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Logical_config'); catch; end

% --- Instanciar Real-Imag to Complex ---
blk = [caminho_sub, '/Real-Imag to Complex'];
add_block('built-in/RealImagToComplex', blk, 'Position', [3145, 3918, 3175, 3947]);

% --- Instanciar Reinterpret1 ---
blk = [caminho_sub, '/Reinterpret1'];
add_block('hdlBasic/Reinterpret', blk, 'Position', [3710, 3599, 3765, 3631]);
try set_param(blk, 'force_arith_type', 'on'); catch; end
try set_param(blk, 'arith_type', 'Signed  (2''s comp)'); catch; end
try set_param(blk, 'force_bin_pt', 'on'); catch; end
try set_param(blk, 'bin_pt', '15'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Reinterpret_config'); catch; end

% --- Instanciar Reinterpret2 ---
blk = [caminho_sub, '/Reinterpret2'];
add_block('hdlBasic/Reinterpret', blk, 'Position', [3000, 3894, 3055, 3926]);
try set_param(blk, 'force_arith_type', 'on'); catch; end
try set_param(blk, 'arith_type', 'Signed  (2''s comp)'); catch; end
try set_param(blk, 'force_bin_pt', 'on'); catch; end
try set_param(blk, 'bin_pt', '15'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Reinterpret_config'); catch; end

% --- Instanciar Reinterpret3 ---
blk = [caminho_sub, '/Reinterpret3'];
add_block('hdlBasic/Reinterpret', blk, 'Position', [3000, 3949, 3055, 3981]);
try set_param(blk, 'force_arith_type', 'on'); catch; end
try set_param(blk, 'arith_type', 'Signed  (2''s comp)'); catch; end
try set_param(blk, 'force_bin_pt', 'on'); catch; end
try set_param(blk, 'bin_pt', '15'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Reinterpret_config'); catch; end

% --- Instanciar Relational ---
blk = [caminho_sub, '/Relational'];
add_block('hdlBasic/Relational', blk, 'Position', [3225, 3179, 3275, 3206]);
set_param(blk, 'Orientation', 'left');
try set_param(blk, 'mode', 'a=b'); catch; end
try set_param(blk, 'op_type', 'Bool'); catch; end
try set_param(blk, 'en', 'off'); catch; end
try set_param(blk, 'latency', '0'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Relational_config'); catch; end

% --- Instanciar Relational1 ---
blk = [caminho_sub, '/Relational1'];
add_block('hdlBasic/Relational', blk, 'Position', [3260, 3727, 3305, 3763]);
try set_param(blk, 'mode', 'a<b'); catch; end
try set_param(blk, 'op_type', 'Bool'); catch; end
try set_param(blk, 'en', 'off'); catch; end
try set_param(blk, 'latency', '0'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Relational_config'); catch; end

% --- Instanciar Slice ---
blk = [caminho_sub, '/Slice'];
add_block('hdlBasic/Slice', blk, 'Position', [3500, 3692, 3535, 3708]);
try set_param(blk, 'nbits', '32'); catch; end
try set_param(blk, 'boolean_output', 'off'); catch; end
try set_param(blk, 'mode', 'Lower Bit Location + Width'); catch; end
try set_param(blk, 'bit1', '0'); catch; end
try set_param(blk, 'base1', 'MSB of Input'); catch; end
try set_param(blk, 'bit0', '0'); catch; end
try set_param(blk, 'base0', 'LSB of Input'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Slice_config'); catch; end

% --- Instanciar Slice1 ---
blk = [caminho_sub, '/Slice1'];
add_block('hdlBasic/Slice', blk, 'Position', [3500, 3747, 3535, 3763]);
try set_param(blk, 'nbits', '32'); catch; end
try set_param(blk, 'boolean_output', 'off'); catch; end
try set_param(blk, 'mode', 'Lower Bit Location + Width'); catch; end
try set_param(blk, 'bit1', '0'); catch; end
try set_param(blk, 'base1', 'MSB of Input'); catch; end
try set_param(blk, 'bit0', '32'); catch; end
try set_param(blk, 'base0', 'LSB of Input'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Slice_config'); catch; end

% --- Instanciar Slice2 ---
blk = [caminho_sub, '/Slice2'];
add_block('hdlBasic/Slice', blk, 'Position', [3500, 3802, 3535, 3818]);
try set_param(blk, 'nbits', '32'); catch; end
try set_param(blk, 'boolean_output', 'off'); catch; end
try set_param(blk, 'mode', 'Lower Bit Location + Width'); catch; end
try set_param(blk, 'bit1', '0'); catch; end
try set_param(blk, 'base1', 'MSB of Input'); catch; end
try set_param(blk, 'bit0', '64'); catch; end
try set_param(blk, 'base0', 'LSB of Input'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Slice_config'); catch; end

% --- Instanciar Slice3 ---
blk = [caminho_sub, '/Slice3'];
add_block('hdlBasic/Slice', blk, 'Position', [3500, 3857, 3535, 3873]);
try set_param(blk, 'nbits', '32'); catch; end
try set_param(blk, 'boolean_output', 'off'); catch; end
try set_param(blk, 'mode', 'Lower Bit Location + Width'); catch; end
try set_param(blk, 'bit1', '0'); catch; end
try set_param(blk, 'base1', 'MSB of Input'); catch; end
try set_param(blk, 'bit0', '96'); catch; end
try set_param(blk, 'base0', 'LSB of Input'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Slice_config'); catch; end

% --- Instanciar Slice4 ---
blk = [caminho_sub, '/Slice4'];
add_block('hdlBasic/Slice', blk, 'Position', [3500, 3912, 3535, 3928]);
try set_param(blk, 'nbits', '32'); catch; end
try set_param(blk, 'boolean_output', 'off'); catch; end
try set_param(blk, 'mode', 'Lower Bit Location + Width'); catch; end
try set_param(blk, 'bit1', '0'); catch; end
try set_param(blk, 'base1', 'MSB of Input'); catch; end
try set_param(blk, 'bit0', '128'); catch; end
try set_param(blk, 'base0', 'LSB of Input'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Slice_config'); catch; end

% --- Instanciar Slice5 ---
blk = [caminho_sub, '/Slice5'];
add_block('hdlBasic/Slice', blk, 'Position', [3500, 3967, 3535, 3983]);
try set_param(blk, 'nbits', '32'); catch; end
try set_param(blk, 'boolean_output', 'off'); catch; end
try set_param(blk, 'mode', 'Lower Bit Location + Width'); catch; end
try set_param(blk, 'bit1', '0'); catch; end
try set_param(blk, 'base1', 'MSB of Input'); catch; end
try set_param(blk, 'bit0', '160'); catch; end
try set_param(blk, 'base0', 'LSB of Input'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Slice_config'); catch; end

% --- Instanciar Slice6 ---
blk = [caminho_sub, '/Slice6'];
add_block('hdlBasic/Slice', blk, 'Position', [3500, 4022, 3535, 4038]);
try set_param(blk, 'nbits', '32'); catch; end
try set_param(blk, 'boolean_output', 'off'); catch; end
try set_param(blk, 'mode', 'Lower Bit Location + Width'); catch; end
try set_param(blk, 'bit1', '0'); catch; end
try set_param(blk, 'base1', 'MSB of Input'); catch; end
try set_param(blk, 'bit0', '192'); catch; end
try set_param(blk, 'base0', 'LSB of Input'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Slice_config'); catch; end

% --- Instanciar Slice7 ---
blk = [caminho_sub, '/Slice7'];
add_block('hdlBasic/Slice', blk, 'Position', [3500, 4077, 3535, 4093]);
try set_param(blk, 'nbits', '32'); catch; end
try set_param(blk, 'boolean_output', 'off'); catch; end
try set_param(blk, 'mode', 'Lower Bit Location + Width'); catch; end
try set_param(blk, 'bit1', '0'); catch; end
try set_param(blk, 'base1', 'MSB of Input'); catch; end
try set_param(blk, 'bit0', '224'); catch; end
try set_param(blk, 'base0', 'LSB of Input'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Slice_config'); catch; end

% --- Instanciar Slice8 ---
blk = [caminho_sub, '/Slice8'];
add_block('hdlBasic/Slice', blk, 'Position', [2825, 3920, 2885, 3950]);
try set_param(blk, 'nbits', '32'); catch; end
try set_param(blk, 'boolean_output', 'off'); catch; end
try set_param(blk, 'mode', 'Lower Bit Location + Width'); catch; end
try set_param(blk, 'bit1', '0'); catch; end
try set_param(blk, 'base1', 'MSB of Input'); catch; end
try set_param(blk, 'bit0', '0'); catch; end
try set_param(blk, 'base0', 'LSB of Input'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Slice_config'); catch; end

% --- Instanciar Slice_Imag ---
blk = [caminho_sub, '/Slice_Imag'];
add_block('hdlBasic/Slice', blk, 'Position', [2945, 3950, 2985, 3980]);
try set_param(blk, 'nbits', '16'); catch; end
try set_param(blk, 'boolean_output', 'off'); catch; end
try set_param(blk, 'mode', 'Upper Bit Location + Width'); catch; end
try set_param(blk, 'bit1', '0'); catch; end
try set_param(blk, 'base1', 'MSB of Input'); catch; end
try set_param(blk, 'bit0', '0'); catch; end
try set_param(blk, 'base0', 'LSB of Input'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Slice_config'); catch; end

% --- Instanciar Slice_Real ---
blk = [caminho_sub, '/Slice_Real'];
add_block('hdlBasic/Slice', blk, 'Position', [2945, 3895, 2985, 3925]);
try set_param(blk, 'nbits', '16'); catch; end
try set_param(blk, 'boolean_output', 'off'); catch; end
try set_param(blk, 'mode', 'Lower Bit Location + Width'); catch; end
try set_param(blk, 'bit1', '0'); catch; end
try set_param(blk, 'base1', 'MSB of Input'); catch; end
try set_param(blk, 'bit0', '0'); catch; end
try set_param(blk, 'base0', 'LSB of Input'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Slice_config'); catch; end

% --- Instanciar Slice_Real1 ---
blk = [caminho_sub, '/Slice_Real1'];
add_block('hdlBasic/Slice', blk, 'Position', [3610, 3600, 3650, 3630]);
try set_param(blk, 'nbits', '16'); catch; end
try set_param(blk, 'boolean_output', 'off'); catch; end
try set_param(blk, 'mode', 'Lower Bit Location + Width'); catch; end
try set_param(blk, 'bit1', '0'); catch; end
try set_param(blk, 'base1', 'MSB of Input'); catch; end
try set_param(blk, 'bit0', '0'); catch; end
try set_param(blk, 'base0', 'LSB of Input'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Slice_config'); catch; end

% --- Instanciar VALID_CAN_WRITE ---
blk = [caminho_sub, '/VALID_CAN_WRITE'];
add_block('hdlBasic/Logical', blk, 'Position', [2920, 3362, 2960, 3433]);
try set_param(blk, 'logical_function', 'AND'); catch; end
try set_param(blk, 'inputs', '2'); catch; end
try set_param(blk, 'en', 'off'); catch; end
try set_param(blk, 'latency', '0'); catch; end
try set_param(blk, 'precision', 'Full'); catch; end
try set_param(blk, 'align_bp', 'on'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Logical_config'); catch; end

% --- Instanciar WR_END ---
blk = [caminho_sub, '/WR_END'];
add_block('hdlBasic/Logical', blk, 'Position', [3148, 3215, 3177, 3230]);
set_param(blk, 'Orientation', 'down');
try set_param(blk, 'logical_function', 'AND'); catch; end
try set_param(blk, 'inputs', '2'); catch; end
try set_param(blk, 'en', 'off'); catch; end
try set_param(blk, 'latency', '0'); catch; end
try set_param(blk, 'precision', 'Full'); catch; end
try set_param(blk, 'align_bp', 'on'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Logical_config'); catch; end

% --- Instanciar WR_END_rst ---
blk = [caminho_sub, '/WR_END_rst'];
add_block('hdlBasic/Logical', blk, 'Position', [3143, 3260, 3172, 3275]);
set_param(blk, 'Orientation', 'down');
try set_param(blk, 'logical_function', 'OR'); catch; end
try set_param(blk, 'inputs', '2'); catch; end
try set_param(blk, 'en', 'off'); catch; end
try set_param(blk, 'latency', '0'); catch; end
try set_param(blk, 'precision', 'Full'); catch; end
try set_param(blk, 'align_bp', 'on'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Logical_config'); catch; end

% --- Instanciar addr_dt ---
blk = [caminho_sub, '/addr_dt'];
add_block('hdlBasic/Gateway Out', blk, 'Position', [3310, 3435, 3330, 3465]);
set_param(blk, 'Orientation', 'down');
try set_param(blk, 'inherit_from_input', 'on'); catch; end
try set_param(blk, 'bool_to_boolean', 'off'); catch; end
try set_param(blk, 'hdl_port', 'off'); catch; end
try set_param(blk, 'rows', '1'); catch; end
try set_param(blk, 'columns', '1'); catch; end
try set_param(blk, 'UseAsDAC', 'off'); catch; end
try set_param(blk, 'DACChannel', '''1'''); catch; end
try set_param(blk, 'interface', 'None'); catch; end
try set_param(blk, 'automatic_assignment', 'on'); catch; end
try set_param(blk, 'address_offset', 'hex2dec(''00'')'); catch; end
try set_param(blk, 'intf_name', ''''''); catch; end
try set_param(blk, 'intf_description', ''''''); catch; end
try set_param(blk, 'timing_constraint', 'None'); catch; end
try set_param(blk, 'locs_specified', 'off'); catch; end
try set_param(blk, 'LOCs', '{}'); catch; end
try set_param(blk, 'io_standard', '{}'); catch; end
try set_param(blk, 'sginterface', ''); catch; end
try set_param(blk, 'maskContainerNames', 'group4'); catch; end
try set_param(blk, 'block_config', 'sysgen:gateway_out_config'); catch; end
try set_param(blk, 'block_width_w', '590'); catch; end
try set_param(blk, 'block_height_w', '620'); catch; end
try set_param(blk, 'block_width', '620'); catch; end
try set_param(blk, 'block_height', '750'); catch; end

% --- Instanciar can_write_DD ---
blk = [caminho_sub, '/can_write_DD'];
add_block('hdlBasic/Gateway Out', blk, 'Position', [2855, 3315, 2875, 3345]);
set_param(blk, 'Orientation', 'up');
try set_param(blk, 'inherit_from_input', 'on'); catch; end
try set_param(blk, 'bool_to_boolean', 'off'); catch; end
try set_param(blk, 'hdl_port', 'off'); catch; end
try set_param(blk, 'rows', '1'); catch; end
try set_param(blk, 'columns', '1'); catch; end
try set_param(blk, 'UseAsDAC', 'off'); catch; end
try set_param(blk, 'DACChannel', '''1'''); catch; end
try set_param(blk, 'interface', 'None'); catch; end
try set_param(blk, 'automatic_assignment', 'on'); catch; end
try set_param(blk, 'address_offset', 'hex2dec(''00'')'); catch; end
try set_param(blk, 'intf_name', ''''''); catch; end
try set_param(blk, 'intf_description', ''''''); catch; end
try set_param(blk, 'timing_constraint', 'None'); catch; end
try set_param(blk, 'locs_specified', 'off'); catch; end
try set_param(blk, 'LOCs', '{}'); catch; end
try set_param(blk, 'io_standard', '{}'); catch; end
try set_param(blk, 'sginterface', ''); catch; end
try set_param(blk, 'maskContainerNames', 'group4'); catch; end
try set_param(blk, 'block_config', 'sysgen:gateway_out_config'); catch; end
try set_param(blk, 'block_width_w', '590'); catch; end
try set_param(blk, 'block_height_w', '620'); catch; end
try set_param(blk, 'block_width', '620'); catch; end
try set_param(blk, 'block_height', '750'); catch; end

% --- Instanciar datacount ---
blk = [caminho_sub, '/datacount'];
add_block('hdlBasic/Gateway Out', blk, 'Position', [3290, 3690, 3320, 3710]);
try set_param(blk, 'inherit_from_input', 'off'); catch; end
try set_param(blk, 'bool_to_boolean', 'off'); catch; end
try set_param(blk, 'hdl_port', 'off'); catch; end
try set_param(blk, 'rows', '1'); catch; end
try set_param(blk, 'columns', '1'); catch; end
try set_param(blk, 'UseAsDAC', 'off'); catch; end
try set_param(blk, 'DACChannel', '''1'''); catch; end
try set_param(blk, 'interface', 'None'); catch; end
try set_param(blk, 'automatic_assignment', 'on'); catch; end
try set_param(blk, 'address_offset', 'hex2dec(''00'')'); catch; end
try set_param(blk, 'intf_name', ''''''); catch; end
try set_param(blk, 'intf_description', ''''''); catch; end
try set_param(blk, 'timing_constraint', 'None'); catch; end
try set_param(blk, 'locs_specified', 'off'); catch; end
try set_param(blk, 'LOCs', '{}'); catch; end
try set_param(blk, 'io_standard', '{}'); catch; end
try set_param(blk, 'sginterface', ''); catch; end
try set_param(blk, 'maskContainerNames', 'group4'); catch; end
try set_param(blk, 'block_config', 'sysgen:gateway_out_config'); catch; end
try set_param(blk, 'block_width_w', '590'); catch; end
try set_param(blk, 'block_height_w', '620'); catch; end
try set_param(blk, 'block_width', '620'); catch; end
try set_param(blk, 'block_height', '750'); catch; end

% --- Instanciar globalwr_en ---
blk = [caminho_sub, '/globalwr_en'];
add_block('hdlBasic/Gateway Out', blk, 'Position', [3055, 3435, 3075, 3465]);
set_param(blk, 'Orientation', 'down');
try set_param(blk, 'inherit_from_input', 'off'); catch; end
try set_param(blk, 'bool_to_boolean', 'off'); catch; end
try set_param(blk, 'hdl_port', 'off'); catch; end
try set_param(blk, 'rows', '1'); catch; end
try set_param(blk, 'columns', '1'); catch; end
try set_param(blk, 'UseAsDAC', 'off'); catch; end
try set_param(blk, 'DACChannel', '''1'''); catch; end
try set_param(blk, 'interface', 'None'); catch; end
try set_param(blk, 'automatic_assignment', 'on'); catch; end
try set_param(blk, 'address_offset', 'hex2dec(''00'')'); catch; end
try set_param(blk, 'intf_name', ''''''); catch; end
try set_param(blk, 'intf_description', ''''''); catch; end
try set_param(blk, 'timing_constraint', 'None'); catch; end
try set_param(blk, 'locs_specified', 'off'); catch; end
try set_param(blk, 'LOCs', '{}'); catch; end
try set_param(blk, 'io_standard', '{}'); catch; end
try set_param(blk, 'sginterface', ''); catch; end
try set_param(blk, 'maskContainerNames', 'group4'); catch; end
try set_param(blk, 'block_config', 'sysgen:gateway_out_config'); catch; end
try set_param(blk, 'block_width_w', '590'); catch; end
try set_param(blk, 'block_height_w', '620'); catch; end
try set_param(blk, 'block_width', '620'); catch; end
try set_param(blk, 'block_height', '750'); catch; end

% --- Instanciar mem_re_out ---
blk = [caminho_sub, '/mem_re_out'];
add_block('hdlBasic/Gateway Out', blk, 'Position', [3085, 3900, 3115, 3920]);
try set_param(blk, 'inherit_from_input', 'off'); catch; end
try set_param(blk, 'bool_to_boolean', 'off'); catch; end
try set_param(blk, 'hdl_port', 'off'); catch; end
try set_param(blk, 'rows', '1'); catch; end
try set_param(blk, 'columns', '1'); catch; end
try set_param(blk, 'UseAsDAC', 'off'); catch; end
try set_param(blk, 'DACChannel', '''1'''); catch; end
try set_param(blk, 'interface', 'None'); catch; end
try set_param(blk, 'automatic_assignment', 'on'); catch; end
try set_param(blk, 'address_offset', 'hex2dec(''00'')'); catch; end
try set_param(blk, 'intf_name', ''''''); catch; end
try set_param(blk, 'intf_description', ''''''); catch; end
try set_param(blk, 'timing_constraint', 'None'); catch; end
try set_param(blk, 'locs_specified', 'off'); catch; end
try set_param(blk, 'LOCs', '{}'); catch; end
try set_param(blk, 'io_standard', '{}'); catch; end
try set_param(blk, 'sginterface', ''); catch; end
try set_param(blk, 'maskContainerNames', 'group4'); catch; end
try set_param(blk, 'block_config', 'sysgen:gateway_out_config'); catch; end
try set_param(blk, 'block_width_w', '590'); catch; end
try set_param(blk, 'block_height_w', '620'); catch; end
try set_param(blk, 'block_width', '620'); catch; end
try set_param(blk, 'block_height', '750'); catch; end

% --- Instanciar mem_re_out1 ---
blk = [caminho_sub, '/mem_re_out1'];
add_block('hdlBasic/Gateway Out', blk, 'Position', [3825, 3605, 3855, 3625]);
try set_param(blk, 'inherit_from_input', 'off'); catch; end
try set_param(blk, 'bool_to_boolean', 'off'); catch; end
try set_param(blk, 'hdl_port', 'off'); catch; end
try set_param(blk, 'rows', '1'); catch; end
try set_param(blk, 'columns', '1'); catch; end
try set_param(blk, 'UseAsDAC', 'off'); catch; end
try set_param(blk, 'DACChannel', '''1'''); catch; end
try set_param(blk, 'interface', 'None'); catch; end
try set_param(blk, 'automatic_assignment', 'on'); catch; end
try set_param(blk, 'address_offset', 'hex2dec(''00'')'); catch; end
try set_param(blk, 'intf_name', ''''''); catch; end
try set_param(blk, 'intf_description', ''''''); catch; end
try set_param(blk, 'timing_constraint', 'None'); catch; end
try set_param(blk, 'locs_specified', 'off'); catch; end
try set_param(blk, 'LOCs', '{}'); catch; end
try set_param(blk, 'io_standard', '{}'); catch; end
try set_param(blk, 'sginterface', ''); catch; end
try set_param(blk, 'maskContainerNames', 'group4'); catch; end
try set_param(blk, 'block_config', 'sysgen:gateway_out_config'); catch; end
try set_param(blk, 'block_width_w', '590'); catch; end
try set_param(blk, 'block_height_w', '620'); catch; end
try set_param(blk, 'block_width', '620'); catch; end
try set_param(blk, 'block_height', '750'); catch; end

% --- Instanciar s_Ready_out_fifo ---
blk = [caminho_sub, '/s_Ready_out_fifo'];
add_block('hdlBasic/Gateway Out', blk, 'Position', [3405, 3870, 3435, 3890]);
try set_param(blk, 'inherit_from_input', 'off'); catch; end
try set_param(blk, 'bool_to_boolean', 'off'); catch; end
try set_param(blk, 'hdl_port', 'off'); catch; end
try set_param(blk, 'rows', '1'); catch; end
try set_param(blk, 'columns', '1'); catch; end
try set_param(blk, 'UseAsDAC', 'off'); catch; end
try set_param(blk, 'DACChannel', '''1'''); catch; end
try set_param(blk, 'interface', 'None'); catch; end
try set_param(blk, 'automatic_assignment', 'on'); catch; end
try set_param(blk, 'address_offset', 'hex2dec(''00'')'); catch; end
try set_param(blk, 'intf_name', ''''''); catch; end
try set_param(blk, 'intf_description', ''''''); catch; end
try set_param(blk, 'timing_constraint', 'None'); catch; end
try set_param(blk, 'locs_specified', 'off'); catch; end
try set_param(blk, 'LOCs', '{}'); catch; end
try set_param(blk, 'io_standard', '{}'); catch; end
try set_param(blk, 'sginterface', ''); catch; end
try set_param(blk, 'maskContainerNames', 'group4'); catch; end
try set_param(blk, 'block_config', 'sysgen:gateway_out_config'); catch; end
try set_param(blk, 'block_width_w', '590'); catch; end
try set_param(blk, 'block_height_w', '620'); catch; end
try set_param(blk, 'block_width', '620'); catch; end
try set_param(blk, 'block_height', '750'); catch; end

% --- Instanciar s_valid_wrctrl ---
blk = [caminho_sub, '/s_valid_wrctrl'];
add_block('hdlBasic/Gateway Out', blk, 'Position', [2890, 3725, 2920, 3745]);
set_param(blk, 'Orientation', 'left');
try set_param(blk, 'inherit_from_input', 'off'); catch; end
try set_param(blk, 'bool_to_boolean', 'off'); catch; end
try set_param(blk, 'hdl_port', 'off'); catch; end
try set_param(blk, 'rows', '1'); catch; end
try set_param(blk, 'columns', '1'); catch; end
try set_param(blk, 'UseAsDAC', 'off'); catch; end
try set_param(blk, 'DACChannel', '''1'''); catch; end
try set_param(blk, 'interface', 'None'); catch; end
try set_param(blk, 'automatic_assignment', 'on'); catch; end
try set_param(blk, 'address_offset', 'hex2dec(''00'')'); catch; end
try set_param(blk, 'intf_name', ''''''); catch; end
try set_param(blk, 'intf_description', ''''''); catch; end
try set_param(blk, 'timing_constraint', 'None'); catch; end
try set_param(blk, 'locs_specified', 'off'); catch; end
try set_param(blk, 'LOCs', '{}'); catch; end
try set_param(blk, 'io_standard', '{}'); catch; end
try set_param(blk, 'sginterface', ''); catch; end
try set_param(blk, 'maskContainerNames', 'group4'); catch; end
try set_param(blk, 'block_config', 'sysgen:gateway_out_config'); catch; end
try set_param(blk, 'block_width_w', '590'); catch; end
try set_param(blk, 'block_height_w', '620'); catch; end
try set_param(blk, 'block_width', '620'); catch; end
try set_param(blk, 'block_height', '750'); catch; end

% --- Instanciar treadyfifo ---
blk = [caminho_sub, '/treadyfifo'];
add_block('hdlBasic/Gateway Out', blk, 'Position', [3390, 3660, 3420, 3680]);
try set_param(blk, 'inherit_from_input', 'off'); catch; end
try set_param(blk, 'bool_to_boolean', 'off'); catch; end
try set_param(blk, 'hdl_port', 'off'); catch; end
try set_param(blk, 'rows', '1'); catch; end
try set_param(blk, 'columns', '1'); catch; end
try set_param(blk, 'UseAsDAC', 'off'); catch; end
try set_param(blk, 'DACChannel', '''1'''); catch; end
try set_param(blk, 'interface', 'None'); catch; end
try set_param(blk, 'automatic_assignment', 'on'); catch; end
try set_param(blk, 'address_offset', 'hex2dec(''00'')'); catch; end
try set_param(blk, 'intf_name', ''''''); catch; end
try set_param(blk, 'intf_description', ''''''); catch; end
try set_param(blk, 'timing_constraint', 'None'); catch; end
try set_param(blk, 'locs_specified', 'off'); catch; end
try set_param(blk, 'LOCs', '{}'); catch; end
try set_param(blk, 'io_standard', '{}'); catch; end
try set_param(blk, 'sginterface', ''); catch; end
try set_param(blk, 'maskContainerNames', 'group4'); catch; end
try set_param(blk, 'block_config', 'sysgen:gateway_out_config'); catch; end
try set_param(blk, 'block_width_w', '590'); catch; end
try set_param(blk, 'block_height_w', '620'); catch; end
try set_param(blk, 'block_width', '620'); catch; end
try set_param(blk, 'block_height', '750'); catch; end

% --- Instanciar tvalidfifodd ---
blk = [caminho_sub, '/tvalidfifodd'];
add_block('hdlBasic/Gateway Out', blk, 'Position', [3390, 3600, 3420, 3620]);
try set_param(blk, 'inherit_from_input', 'off'); catch; end
try set_param(blk, 'bool_to_boolean', 'off'); catch; end
try set_param(blk, 'hdl_port', 'off'); catch; end
try set_param(blk, 'rows', '1'); catch; end
try set_param(blk, 'columns', '1'); catch; end
try set_param(blk, 'UseAsDAC', 'off'); catch; end
try set_param(blk, 'DACChannel', '''1'''); catch; end
try set_param(blk, 'interface', 'None'); catch; end
try set_param(blk, 'automatic_assignment', 'on'); catch; end
try set_param(blk, 'address_offset', 'hex2dec(''00'')'); catch; end
try set_param(blk, 'intf_name', ''''''); catch; end
try set_param(blk, 'intf_description', ''''''); catch; end
try set_param(blk, 'timing_constraint', 'None'); catch; end
try set_param(blk, 'locs_specified', 'off'); catch; end
try set_param(blk, 'LOCs', '{}'); catch; end
try set_param(blk, 'io_standard', '{}'); catch; end
try set_param(blk, 'sginterface', ''); catch; end
try set_param(blk, 'maskContainerNames', 'group4'); catch; end
try set_param(blk, 'block_config', 'sysgen:gateway_out_config'); catch; end
try set_param(blk, 'block_width_w', '590'); catch; end
try set_param(blk, 'block_height_w', '620'); catch; end
try set_param(blk, 'block_width', '620'); catch; end
try set_param(blk, 'block_height', '750'); catch; end

% --- Instanciar wr_frame_done ---
blk = [caminho_sub, '/wr_frame_done'];
add_block('built-in/Outport', blk, 'Position', [3560, 3283, 3590, 3297]);
set_param(blk, 'Port', '1');

% --- Instanciar addr_wr ---
blk = [caminho_sub, '/addr_wr'];
add_block('built-in/Outport', blk, 'Position', [3560, 3323, 3590, 3337]);
set_param(blk, 'Port', '2');

% --- Instanciar global_wr_en ---
blk = [caminho_sub, '/global_wr_en'];
add_block('built-in/Outport', blk, 'Position', [3560, 3393, 3590, 3407]);
set_param(blk, 'Port', '3');

% --- Instanciar data_out0 ---
blk = [caminho_sub, '/data_out0'];
add_block('built-in/Outport', blk, 'Position', [3700, 3693, 3730, 3707]);
set_param(blk, 'Port', '4');

% --- Instanciar data_out1 ---
blk = [caminho_sub, '/data_out1'];
add_block('built-in/Outport', blk, 'Position', [3700, 3748, 3730, 3762]);
set_param(blk, 'Port', '5');

% --- Instanciar data_out2 ---
blk = [caminho_sub, '/data_out2'];
add_block('built-in/Outport', blk, 'Position', [3700, 3803, 3730, 3817]);
set_param(blk, 'Port', '6');

% --- Instanciar data_out3 ---
blk = [caminho_sub, '/data_out3'];
add_block('built-in/Outport', blk, 'Position', [3700, 3858, 3730, 3872]);
set_param(blk, 'Port', '7');

% --- Instanciar data_out4 ---
blk = [caminho_sub, '/data_out4'];
add_block('built-in/Outport', blk, 'Position', [3700, 3913, 3730, 3927]);
set_param(blk, 'Port', '8');

% --- Instanciar data_out5 ---
blk = [caminho_sub, '/data_out5'];
add_block('built-in/Outport', blk, 'Position', [3700, 3968, 3730, 3982]);
set_param(blk, 'Port', '9');

% --- Instanciar data_out6 ---
blk = [caminho_sub, '/data_out6'];
add_block('built-in/Outport', blk, 'Position', [3700, 4023, 3730, 4037]);
set_param(blk, 'Port', '10');

% --- Instanciar data_out7 ---
blk = [caminho_sub, '/data_out7'];
add_block('built-in/Outport', blk, 'Position', [3700, 4078, 3730, 4092]);
set_param(blk, 'Port', '11');

% --- Instanciar s_ready ---
blk = [caminho_sub, '/s_ready'];
add_block('built-in/Outport', blk, 'Position', [3405, 3818, 3435, 3832]);
set_param(blk, 'Port', '12');

% Lines
add_line(caminho_sub, 's_valid/1', 's_valid_wrctrl/1', 'autorouting', 'on');
add_line(caminho_sub, 's_valid/1', 'AXI FIFO/3', 'autorouting', 'on');
add_line(caminho_sub, 'AXI FIFO/4', 'datacount/1', 'autorouting', 'on');
add_line(caminho_sub, 'AXI FIFO/4', 'Relational1/1', 'autorouting', 'on');
add_line(caminho_sub, 'Logical9/1', 's_ready/1', 'autorouting', 'on');
add_line(caminho_sub, 'Logical9/1', 's_Ready_out_fifo/1', 'autorouting', 'on');
add_line(caminho_sub, 'AXI FIFO/2', 'Slice/1', 'autorouting', 'on');
add_line(caminho_sub, 'AXI FIFO/2', 'Slice1/1', 'autorouting', 'on');
add_line(caminho_sub, 'AXI FIFO/2', 'Slice2/1', 'autorouting', 'on');
add_line(caminho_sub, 'AXI FIFO/2', 'Slice3/1', 'autorouting', 'on');
add_line(caminho_sub, 'AXI FIFO/2', 'Slice4/1', 'autorouting', 'on');
add_line(caminho_sub, 'AXI FIFO/2', 'Slice5/1', 'autorouting', 'on');
add_line(caminho_sub, 'AXI FIFO/2', 'Slice6/1', 'autorouting', 'on');
add_line(caminho_sub, 'AXI FIFO/2', 'Slice7/1', 'autorouting', 'on');
add_line(caminho_sub, 'Relational1/1', 'Logical9/1', 'autorouting', 'on');
add_line(caminho_sub, 'Constant/1', 'Relational1/2', 'autorouting', 'on');
add_line(caminho_sub, 'Slice/1', 'data_out0/1', 'autorouting', 'on');
add_line(caminho_sub, 'Slice/1', 'Slice_Real1/1', 'autorouting', 'on');
add_line(caminho_sub, 'Slice_Real1/1', 'Reinterpret1/1', 'autorouting', 'on');
add_line(caminho_sub, 'Reinterpret1/1', 'mem_re_out1/1', 'autorouting', 'on');
add_line(caminho_sub, 'Slice8/1', 'Slice_Real/1', 'autorouting', 'on');
add_line(caminho_sub, 'Slice8/1', 'Slice_Imag/1', 'autorouting', 'on');
add_line(caminho_sub, 'Reinterpret2/1', 'mem_re_out/1', 'autorouting', 'on');
add_line(caminho_sub, 'Reinterpret3/1', 'Gateway Out5/1', 'autorouting', 'on');
add_line(caminho_sub, 'Slice_Real/1', 'Reinterpret2/1', 'autorouting', 'on');
add_line(caminho_sub, 'Gateway Out5/1', 'Real-Imag to Complex/2', 'autorouting', 'on');
add_line(caminho_sub, 'Slice_Imag/1', 'Reinterpret3/1', 'autorouting', 'on');
add_line(caminho_sub, 'mem_re_out/1', 'Real-Imag to Complex/1', 'autorouting', 'on');
add_line(caminho_sub, 'AXI FIFO/3', 'treadyfifo/1', 'autorouting', 'on');
add_line(caminho_sub, 'AXI FIFO/3', 'Logical9/2', 'autorouting', 'on');
add_line(caminho_sub, 'AXI FIFO/1', 'tvalidfifodd/1', 'autorouting', 'on');
add_line(caminho_sub, 'AXI FIFO/1', 'VALID_CAN_WRITE/2', 'autorouting', 'on');
add_line(caminho_sub, 'Logical/1', 'AXI FIFO/1', 'autorouting', 'on');
add_line(caminho_sub, 'Slice7/1', 'data_out7/1', 'autorouting', 'on');
add_line(caminho_sub, 'Slice6/1', 'data_out6/1', 'autorouting', 'on');
add_line(caminho_sub, 'Slice5/1', 'data_out5/1', 'autorouting', 'on');
add_line(caminho_sub, 'Slice4/1', 'data_out4/1', 'autorouting', 'on');
add_line(caminho_sub, 'Slice3/1', 'data_out3/1', 'autorouting', 'on');
add_line(caminho_sub, 'Slice2/1', 'data_out2/1', 'autorouting', 'on');
add_line(caminho_sub, 'Slice1/1', 'data_out1/1', 'autorouting', 'on');
add_line(caminho_sub, 'data/1', 'AXI FIFO/4', 'autorouting', 'on');
add_line(caminho_sub, 'data/1', 'Slice8/1', 'autorouting', 'on');
add_line(caminho_sub, 'WR_END_rst/1', 'wr_frame_done/1', 'autorouting', 'on');
add_line(caminho_sub, 'WR_END_rst/1', 'Addr_Write_BRAM2_1/1', 'autorouting', 'on');
add_line(caminho_sub, 'Constant8/1', 'Relational/1', 'autorouting', 'on');
add_line(caminho_sub, 'VALID_CAN_WRITE/1', 'Addr_Write_BRAM2_1/2', 'autorouting', 'on');
add_line(caminho_sub, 'VALID_CAN_WRITE/1', 'WR_END/1', 'autorouting', 'on');
add_line(caminho_sub, 'VALID_CAN_WRITE/1', 'global_wr_en/1', 'autorouting', 'on');
add_line(caminho_sub, 'VALID_CAN_WRITE/1', 'globalwr_en/1', 'autorouting', 'on');
add_line(caminho_sub, 'reset/1', 'WR_END_rst/1', 'autorouting', 'on');
add_line(caminho_sub, 'reset/1', 'Logical/1', 'autorouting', 'on');
add_line(caminho_sub, 'reset/1', 'Logical/2', 'autorouting', 'on');
add_line(caminho_sub, 'WR_END/1', 'WR_END_rst/2', 'autorouting', 'on');
add_line(caminho_sub, 'Addr_Write_BRAM2_1/1', 'addr_dt/1', 'autorouting', 'on');
add_line(caminho_sub, 'Addr_Write_BRAM2_1/1', 'Relational/2', 'autorouting', 'on');
add_line(caminho_sub, 'Addr_Write_BRAM2_1/1', 'Gateway Out/1', 'autorouting', 'on');
add_line(caminho_sub, 'Addr_Write_BRAM2_1/1', 'addr_wr/1', 'autorouting', 'on');
add_line(caminho_sub, 'Addr_Write_BRAM2_1/1', 'Gateway Out3/1', 'autorouting', 'on');
add_line(caminho_sub, 'Relational/1', 'WR_END/2', 'autorouting', 'on');
add_line(caminho_sub, 'can_write/1', 'VALID_CAN_WRITE/1', 'autorouting', 'on');
add_line(caminho_sub, 'can_write/1', 'can_write_DD/1', 'autorouting', 'on');
add_line(caminho_sub, 'can_write/1', 'AXI FIFO/2', 'autorouting', 'on');

pause(2);

% BufCtrlDD

caminho_sub = [novo_modelo, '/OTFS_Tx/BufCtrlDD'];

% --- Instanciar wr_frame_done ---
blk = [caminho_sub, '/wr_frame_done'];
add_block('built-in/Inport', blk, 'Position', [745, 103, 775, 117]);
set_param(blk, 'Orientation', 'left');
set_param(blk, 'Port', '1');

% --- Instanciar reset ---
blk = [caminho_sub, '/reset'];
add_block('built-in/Inport', blk, 'Position', [845, 133, 875, 147]);
set_param(blk, 'Orientation', 'left');
set_param(blk, 'Port', '2');

% --- Instanciar rd_frame_done ---
blk = [caminho_sub, '/rd_frame_done'];
add_block('built-in/Inport', blk, 'Position', [745, 168, 775, 182]);
set_param(blk, 'Orientation', 'left');
set_param(blk, 'Port', '3');

% --- Instanciar AddSub ---
blk = [caminho_sub, '/AddSub'];
add_block('hdlBasic/AddSub', blk, 'Position', [510, 226, 555, 264]);
set_param(blk, 'Orientation', 'left');
try set_param(blk, 'mode', 'Addition'); catch; end
try set_param(blk, 'use_carryin', 'off'); catch; end
try set_param(blk, 'use_carryout', 'off'); catch; end
try set_param(blk, 'en', 'off'); catch; end
try set_param(blk, 'latency', '0'); catch; end
try set_param(blk, 'precision', 'User Defined'); catch; end
try set_param(blk, 'arith_type', 'Signed  (2''s comp)'); catch; end
try set_param(blk, 'bin_pt', '0'); catch; end
try set_param(blk, 'n_bits', '3'); catch; end
try set_param(blk, 'quantization', 'Truncate'); catch; end
try set_param(blk, 'overflow', 'Saturate'); catch; end
try set_param(blk, 'use_behavioral_HDL', 'off'); catch; end
try set_param(blk, 'hw_selection', 'Fabric'); catch; end
try set_param(blk, 'pipelined', 'off'); catch; end
try set_param(blk, 'use_rpm', ''); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Addsub_config'); catch; end

% --- Instanciar AddSub1 ---
blk = [caminho_sub, '/AddSub1'];
add_block('hdlBasic/AddSub', blk, 'Position', [395, 225, 445, 300]);
set_param(blk, 'Orientation', 'left');
try set_param(blk, 'mode', 'Subtraction'); catch; end
try set_param(blk, 'use_carryin', 'off'); catch; end
try set_param(blk, 'use_carryout', 'off'); catch; end
try set_param(blk, 'en', 'off'); catch; end
try set_param(blk, 'latency', '0'); catch; end
try set_param(blk, 'precision', 'User Defined'); catch; end
try set_param(blk, 'arith_type', 'Unsigned'); catch; end
try set_param(blk, 'bin_pt', '0'); catch; end
try set_param(blk, 'n_bits', '2'); catch; end
try set_param(blk, 'quantization', 'Truncate'); catch; end
try set_param(blk, 'overflow', 'Saturate'); catch; end
try set_param(blk, 'use_behavioral_HDL', 'off'); catch; end
try set_param(blk, 'hw_selection', 'Fabric'); catch; end
try set_param(blk, 'pipelined', 'off'); catch; end
try set_param(blk, 'use_rpm', ''); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Addsub_config'); catch; end

% --- Instanciar Constant ---
blk = [caminho_sub, '/Constant'];
add_block('hdlBasic/Constant', blk, 'Position', [290, 349, 325, 371]);
try set_param(blk, 'const', '0'); catch; end
try set_param(blk, 'gui_display_data_type', 'Fixed-point'); catch; end
try set_param(blk, 'arith_type', 'Unsigned'); catch; end
try set_param(blk, 'n_bits', '2'); catch; end
try set_param(blk, 'bin_pt', '0'); catch; end
try set_param(blk, 'explicit_period', 'on'); catch; end
try set_param(blk, 'period', 'T_sim'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Constant_config'); catch; end

% --- Instanciar Constant1 ---
blk = [caminho_sub, '/Constant1'];
add_block('hdlBasic/Constant', blk, 'Position', [290, 434, 325, 456]);
try set_param(blk, 'const', '2'); catch; end
try set_param(blk, 'gui_display_data_type', 'Fixed-point'); catch; end
try set_param(blk, 'arith_type', 'Unsigned'); catch; end
try set_param(blk, 'bin_pt', '0'); catch; end
try set_param(blk, 'n_bits', '2'); catch; end
try set_param(blk, 'explicit_period', 'on'); catch; end
try set_param(blk, 'period', 'T_sim'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Constant_config'); catch; end

% --- Instanciar Convert ---
blk = [caminho_sub, '/Convert'];
add_block('hdlBasic/Convert', blk, 'Position', [620, 267, 655, 293]);
set_param(blk, 'Orientation', 'left');
try set_param(blk, 'gui_display_data_type', 'Fixed-point'); catch; end
try set_param(blk, 'arith_type', 'Unsigned'); catch; end
try set_param(blk, 'bin_pt', '0'); catch; end
try set_param(blk, 'n_bits', '2'); catch; end
try set_param(blk, 'quantization', 'Truncate'); catch; end
try set_param(blk, 'overflow', 'Saturate'); catch; end
try set_param(blk, 'en', 'off'); catch; end
try set_param(blk, 'latency', '0'); catch; end
try set_param(blk, 'pipeline', 'off'); catch; end
try set_param(blk, 'maskContainerNames', 'group2'); catch; end
try set_param(blk, 'block_config', 'sysgen:Convert_config'); catch; end
try set_param(blk, 'block_width', '595'); catch; end
try set_param(blk, 'block_height', '885'); catch; end

% --- Instanciar Convert1 ---
blk = [caminho_sub, '/Convert1'];
add_block('hdlBasic/Convert', blk, 'Position', [620, 222, 655, 248]);
set_param(blk, 'Orientation', 'left');
try set_param(blk, 'gui_display_data_type', 'Fixed-point'); catch; end
try set_param(blk, 'arith_type', 'Unsigned'); catch; end
try set_param(blk, 'bin_pt', '0'); catch; end
try set_param(blk, 'n_bits', '2'); catch; end
try set_param(blk, 'quantization', 'Truncate'); catch; end
try set_param(blk, 'overflow', 'Saturate'); catch; end
try set_param(blk, 'en', 'off'); catch; end
try set_param(blk, 'latency', '0'); catch; end
try set_param(blk, 'pipeline', 'off'); catch; end
try set_param(blk, 'maskContainerNames', 'group2'); catch; end
try set_param(blk, 'block_config', 'sysgen:Convert_config'); catch; end
try set_param(blk, 'block_width', '595'); catch; end
try set_param(blk, 'block_height', '885'); catch; end

% --- Instanciar Gateway Out3 ---
blk = [caminho_sub, '/Gateway Out3'];
add_block('hdlBasic/Gateway Out', blk, 'Position', [300, -115, 320, -75]);
set_param(blk, 'Orientation', 'up');
try set_param(blk, 'inherit_from_input', 'off'); catch; end
try set_param(blk, 'bool_to_boolean', 'off'); catch; end
try set_param(blk, 'hdl_port', 'off'); catch; end
try set_param(blk, 'rows', '1'); catch; end
try set_param(blk, 'columns', '1'); catch; end
try set_param(blk, 'UseAsDAC', 'off'); catch; end
try set_param(blk, 'DACChannel', '''1'''); catch; end
try set_param(blk, 'interface', 'None'); catch; end
try set_param(blk, 'automatic_assignment', 'on'); catch; end
try set_param(blk, 'address_offset', 'hex2dec(''00'')'); catch; end
try set_param(blk, 'intf_name', ''''''); catch; end
try set_param(blk, 'intf_description', ''''''); catch; end
try set_param(blk, 'timing_constraint', 'None'); catch; end
try set_param(blk, 'locs_specified', 'off'); catch; end
try set_param(blk, 'LOCs', '{}'); catch; end
try set_param(blk, 'io_standard', '{}'); catch; end
try set_param(blk, 'sginterface', ''); catch; end
try set_param(blk, 'maskContainerNames', 'group4'); catch; end
try set_param(blk, 'block_config', 'sysgen:gateway_out_config'); catch; end
try set_param(blk, 'block_width_w', '590'); catch; end
try set_param(blk, 'block_height_w', '620'); catch; end
try set_param(blk, 'block_width', '620'); catch; end
try set_param(blk, 'block_height', '750'); catch; end

% --- Instanciar Gateway Out5 ---
blk = [caminho_sub, '/Gateway Out5'];
add_block('hdlBasic/Gateway Out', blk, 'Position', [350, -115, 370, -75]);
set_param(blk, 'Orientation', 'up');
try set_param(blk, 'inherit_from_input', 'off'); catch; end
try set_param(blk, 'bool_to_boolean', 'off'); catch; end
try set_param(blk, 'hdl_port', 'off'); catch; end
try set_param(blk, 'rows', '1'); catch; end
try set_param(blk, 'columns', '1'); catch; end
try set_param(blk, 'UseAsDAC', 'off'); catch; end
try set_param(blk, 'DACChannel', '''1'''); catch; end
try set_param(blk, 'interface', 'None'); catch; end
try set_param(blk, 'automatic_assignment', 'on'); catch; end
try set_param(blk, 'address_offset', 'hex2dec(''00'')'); catch; end
try set_param(blk, 'intf_name', ''''''); catch; end
try set_param(blk, 'intf_description', ''''''); catch; end
try set_param(blk, 'timing_constraint', 'None'); catch; end
try set_param(blk, 'locs_specified', 'off'); catch; end
try set_param(blk, 'LOCs', '{}'); catch; end
try set_param(blk, 'io_standard', '{}'); catch; end
try set_param(blk, 'sginterface', ''); catch; end
try set_param(blk, 'maskContainerNames', 'group4'); catch; end
try set_param(blk, 'block_config', 'sysgen:gateway_out_config'); catch; end
try set_param(blk, 'block_width_w', '590'); catch; end
try set_param(blk, 'block_height_w', '620'); catch; end
try set_param(blk, 'block_width', '620'); catch; end
try set_param(blk, 'block_height', '750'); catch; end

% --- Instanciar Relational ---
blk = [caminho_sub, '/Relational'];
add_block('hdlBasic/Relational', blk, 'Position', [360, 317, 415, 373]);
try set_param(blk, 'mode', 'a>b'); catch; end
try set_param(blk, 'op_type', 'Bool'); catch; end
try set_param(blk, 'en', 'off'); catch; end
try set_param(blk, 'latency', '0'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Relational_config'); catch; end

% --- Instanciar Relational1 ---
blk = [caminho_sub, '/Relational1'];
add_block('hdlBasic/Relational', blk, 'Position', [360, 402, 415, 458]);
try set_param(blk, 'mode', 'a<b'); catch; end
try set_param(blk, 'op_type', 'Bool'); catch; end
try set_param(blk, 'en', 'off'); catch; end
try set_param(blk, 'latency', '0'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Relational_config'); catch; end

% --- Instanciar Slice2 ---
blk = [caminho_sub, '/Slice2'];
add_block('hdlBasic/Slice', blk, 'Position', [450, 162, 490, 188]);
set_param(blk, 'Orientation', 'left');
try set_param(blk, 'nbits', '1'); catch; end
try set_param(blk, 'boolean_output', 'on'); catch; end
try set_param(blk, 'mode', 'Lower Bit Location + Width'); catch; end
try set_param(blk, 'bit1', '0'); catch; end
try set_param(blk, 'base1', 'MSB of Input'); catch; end
try set_param(blk, 'bit0', '0'); catch; end
try set_param(blk, 'base0', 'LSB of Input'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Slice_config'); catch; end

% --- Instanciar Slice3 ---
blk = [caminho_sub, '/Slice3'];
add_block('hdlBasic/Slice', blk, 'Position', [450, 97, 490, 123]);
set_param(blk, 'Orientation', 'left');
try set_param(blk, 'nbits', '1'); catch; end
try set_param(blk, 'boolean_output', 'on'); catch; end
try set_param(blk, 'mode', 'Lower Bit Location + Width'); catch; end
try set_param(blk, 'bit1', '0'); catch; end
try set_param(blk, 'base1', 'MSB of Input'); catch; end
try set_param(blk, 'bit0', '0'); catch; end
try set_param(blk, 'base0', 'LSB of Input'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Slice_config'); catch; end

% --- Instanciar db_bank_rd Out4 ---
blk = [caminho_sub, '/db_bank_rd Out4'];
add_block('hdlBasic/Gateway Out', blk, 'Position', [540, -115, 560, -75]);
set_param(blk, 'Orientation', 'up');
try set_param(blk, 'inherit_from_input', 'off'); catch; end
try set_param(blk, 'bool_to_boolean', 'off'); catch; end
try set_param(blk, 'hdl_port', 'off'); catch; end
try set_param(blk, 'rows', '1'); catch; end
try set_param(blk, 'columns', '1'); catch; end
try set_param(blk, 'UseAsDAC', 'off'); catch; end
try set_param(blk, 'DACChannel', '''1'''); catch; end
try set_param(blk, 'interface', 'None'); catch; end
try set_param(blk, 'automatic_assignment', 'on'); catch; end
try set_param(blk, 'address_offset', 'hex2dec(''00'')'); catch; end
try set_param(blk, 'intf_name', ''''''); catch; end
try set_param(blk, 'intf_description', ''''''); catch; end
try set_param(blk, 'timing_constraint', 'None'); catch; end
try set_param(blk, 'locs_specified', 'off'); catch; end
try set_param(blk, 'LOCs', '{}'); catch; end
try set_param(blk, 'io_standard', '{}'); catch; end
try set_param(blk, 'sginterface', ''); catch; end
try set_param(blk, 'maskContainerNames', 'group4'); catch; end
try set_param(blk, 'block_config', 'sysgen:gateway_out_config'); catch; end
try set_param(blk, 'block_width_w', '590'); catch; end
try set_param(blk, 'block_height_w', '620'); catch; end
try set_param(blk, 'block_width', '620'); catch; end
try set_param(blk, 'block_height', '750'); catch; end

% --- Instanciar db_bank_wr ---
blk = [caminho_sub, '/db_bank_wr'];
add_block('hdlBasic/Gateway Out', blk, 'Position', [490, 15, 510, 55]);
set_param(blk, 'Orientation', 'up');
try set_param(blk, 'inherit_from_input', 'off'); catch; end
try set_param(blk, 'bool_to_boolean', 'off'); catch; end
try set_param(blk, 'hdl_port', 'off'); catch; end
try set_param(blk, 'rows', '1'); catch; end
try set_param(blk, 'columns', '1'); catch; end
try set_param(blk, 'UseAsDAC', 'off'); catch; end
try set_param(blk, 'DACChannel', '''1'''); catch; end
try set_param(blk, 'interface', 'None'); catch; end
try set_param(blk, 'automatic_assignment', 'on'); catch; end
try set_param(blk, 'address_offset', 'hex2dec(''00'')'); catch; end
try set_param(blk, 'intf_name', ''''''); catch; end
try set_param(blk, 'intf_description', ''''''); catch; end
try set_param(blk, 'timing_constraint', 'None'); catch; end
try set_param(blk, 'locs_specified', 'off'); catch; end
try set_param(blk, 'LOCs', '{}'); catch; end
try set_param(blk, 'io_standard', '{}'); catch; end
try set_param(blk, 'sginterface', ''); catch; end
try set_param(blk, 'maskContainerNames', 'group4'); catch; end
try set_param(blk, 'block_config', 'sysgen:gateway_out_config'); catch; end
try set_param(blk, 'block_width_w', '590'); catch; end
try set_param(blk, 'block_height_w', '620'); catch; end
try set_param(blk, 'block_width', '620'); catch; end
try set_param(blk, 'block_height', '750'); catch; end

% --- Instanciar db_frames_in_buf ---
blk = [caminho_sub, '/db_frames_in_buf'];
add_block('hdlBasic/Gateway Out', blk, 'Position', [130, 255, 170, 275]);
set_param(blk, 'Orientation', 'left');
try set_param(blk, 'inherit_from_input', 'off'); catch; end
try set_param(blk, 'bool_to_boolean', 'off'); catch; end
try set_param(blk, 'hdl_port', 'off'); catch; end
try set_param(blk, 'rows', '1'); catch; end
try set_param(blk, 'columns', '1'); catch; end
try set_param(blk, 'UseAsDAC', 'off'); catch; end
try set_param(blk, 'DACChannel', '''1'''); catch; end
try set_param(blk, 'interface', 'None'); catch; end
try set_param(blk, 'automatic_assignment', 'on'); catch; end
try set_param(blk, 'address_offset', 'hex2dec(''00'')'); catch; end
try set_param(blk, 'intf_name', ''''''); catch; end
try set_param(blk, 'intf_description', ''''''); catch; end
try set_param(blk, 'timing_constraint', 'None'); catch; end
try set_param(blk, 'locs_specified', 'off'); catch; end
try set_param(blk, 'LOCs', '{}'); catch; end
try set_param(blk, 'io_standard', '{}'); catch; end
try set_param(blk, 'sginterface', ''); catch; end
try set_param(blk, 'maskContainerNames', 'group4'); catch; end
try set_param(blk, 'block_config', 'sysgen:gateway_out_config'); catch; end
try set_param(blk, 'block_width_w', '590'); catch; end
try set_param(blk, 'block_height_w', '620'); catch; end
try set_param(blk, 'block_width', '620'); catch; end
try set_param(blk, 'block_height', '750'); catch; end

% --- Instanciar db_rd_done ---
blk = [caminho_sub, '/db_rd_done'];
add_block('hdlBasic/Gateway Out', blk, 'Position', [705, -35, 725, 5]);
set_param(blk, 'Orientation', 'up');
try set_param(blk, 'inherit_from_input', 'off'); catch; end
try set_param(blk, 'bool_to_boolean', 'off'); catch; end
try set_param(blk, 'hdl_port', 'off'); catch; end
try set_param(blk, 'rows', '1'); catch; end
try set_param(blk, 'columns', '1'); catch; end
try set_param(blk, 'UseAsDAC', 'off'); catch; end
try set_param(blk, 'DACChannel', '''1'''); catch; end
try set_param(blk, 'interface', 'None'); catch; end
try set_param(blk, 'automatic_assignment', 'on'); catch; end
try set_param(blk, 'address_offset', 'hex2dec(''00'')'); catch; end
try set_param(blk, 'intf_name', ''''''); catch; end
try set_param(blk, 'intf_description', ''''''); catch; end
try set_param(blk, 'timing_constraint', 'None'); catch; end
try set_param(blk, 'locs_specified', 'off'); catch; end
try set_param(blk, 'LOCs', '{}'); catch; end
try set_param(blk, 'io_standard', '{}'); catch; end
try set_param(blk, 'sginterface', ''); catch; end
try set_param(blk, 'maskContainerNames', 'group4'); catch; end
try set_param(blk, 'block_config', 'sysgen:gateway_out_config'); catch; end
try set_param(blk, 'block_width_w', '590'); catch; end
try set_param(blk, 'block_height_w', '620'); catch; end
try set_param(blk, 'block_width', '620'); catch; end
try set_param(blk, 'block_height', '750'); catch; end

% --- Instanciar db_wr_done ---
blk = [caminho_sub, '/db_wr_done'];
add_block('hdlBasic/Gateway Out', blk, 'Position', [675, -35, 695, 5]);
set_param(blk, 'Orientation', 'up');
try set_param(blk, 'inherit_from_input', 'off'); catch; end
try set_param(blk, 'bool_to_boolean', 'off'); catch; end
try set_param(blk, 'hdl_port', 'off'); catch; end
try set_param(blk, 'rows', '1'); catch; end
try set_param(blk, 'columns', '1'); catch; end
try set_param(blk, 'UseAsDAC', 'off'); catch; end
try set_param(blk, 'DACChannel', '''1'''); catch; end
try set_param(blk, 'interface', 'None'); catch; end
try set_param(blk, 'automatic_assignment', 'on'); catch; end
try set_param(blk, 'address_offset', 'hex2dec(''00'')'); catch; end
try set_param(blk, 'intf_name', ''''''); catch; end
try set_param(blk, 'intf_description', ''''''); catch; end
try set_param(blk, 'timing_constraint', 'None'); catch; end
try set_param(blk, 'locs_specified', 'off'); catch; end
try set_param(blk, 'LOCs', '{}'); catch; end
try set_param(blk, 'io_standard', '{}'); catch; end
try set_param(blk, 'sginterface', ''); catch; end
try set_param(blk, 'maskContainerNames', 'group4'); catch; end
try set_param(blk, 'block_config', 'sysgen:gateway_out_config'); catch; end
try set_param(blk, 'block_width_w', '590'); catch; end
try set_param(blk, 'block_height_w', '620'); catch; end
try set_param(blk, 'block_width', '620'); catch; end
try set_param(blk, 'block_height', '750'); catch; end

% --- Instanciar frames_in_buffer ---
blk = [caminho_sub, '/frames_in_buffer'];
add_block('hdlBasic/Register', blk, 'Position', [285, 247, 330, 283]);
set_param(blk, 'Orientation', 'left');
try set_param(blk, 'init', '0'); catch; end
try set_param(blk, 'rst', 'on'); catch; end
try set_param(blk, 'en', 'off'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Register_config'); catch; end

% --- Instanciar rd_bank ---
blk = [caminho_sub, '/rd_bank'];
add_block('hdlBasic/Counter', blk, 'Position', [580, 161, 645, 194]);
set_param(blk, 'Orientation', 'left');
try set_param(blk, 'cnt_type', 'Count limited'); catch; end
try set_param(blk, 'cnt_to', '1'); catch; end
try set_param(blk, 'operation', 'Up'); catch; end
try set_param(blk, 'start_count', '0'); catch; end
try set_param(blk, 'cnt_by_val', '1'); catch; end
try set_param(blk, 'arith_type', 'Unsigned'); catch; end
try set_param(blk, 'bin_pt', '0'); catch; end
try set_param(blk, 'n_bits', '2'); catch; end
try set_param(blk, 'load_pin', 'off'); catch; end
try set_param(blk, 'rst', 'on'); catch; end
try set_param(blk, 'en', 'on'); catch; end
try set_param(blk, 'explicit_period', 'Explicit'); catch; end
try set_param(blk, 'period', 'T_sim'); catch; end
try set_param(blk, 'use_behavioral_HDL', 'off'); catch; end
try set_param(blk, 'implementation', 'Fabric'); catch; end
try set_param(blk, 'use_rpm', ''); catch; end
try set_param(blk, 'xlcconfig', ''); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Counter_config'); catch; end
try set_param(blk, 'block_width', '531'); catch; end
try set_param(blk, 'block_height', '1023'); catch; end

% --- Instanciar wr_bank_sel ---
blk = [caminho_sub, '/wr_bank_sel'];
add_block('hdlBasic/Counter', blk, 'Position', [580, 96, 645, 129]);
set_param(blk, 'Orientation', 'left');
try set_param(blk, 'cnt_type', 'Count limited'); catch; end
try set_param(blk, 'cnt_to', '1'); catch; end
try set_param(blk, 'operation', 'Up'); catch; end
try set_param(blk, 'start_count', '0'); catch; end
try set_param(blk, 'cnt_by_val', '1'); catch; end
try set_param(blk, 'arith_type', 'Unsigned'); catch; end
try set_param(blk, 'bin_pt', '0'); catch; end
try set_param(blk, 'n_bits', '2'); catch; end
try set_param(blk, 'load_pin', 'off'); catch; end
try set_param(blk, 'rst', 'on'); catch; end
try set_param(blk, 'en', 'on'); catch; end
try set_param(blk, 'explicit_period', 'Explicit'); catch; end
try set_param(blk, 'period', 'T_sim'); catch; end
try set_param(blk, 'use_behavioral_HDL', 'off'); catch; end
try set_param(blk, 'implementation', 'Fabric'); catch; end
try set_param(blk, 'use_rpm', ''); catch; end
try set_param(blk, 'xlcconfig', ''); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Counter_config'); catch; end
try set_param(blk, 'block_width', '531'); catch; end
try set_param(blk, 'block_height', '1023'); catch; end

% --- Instanciar can_read ---
blk = [caminho_sub, '/can_read'];
add_block('built-in/Outport', blk, 'Position', [580, 338, 610, 352]);
set_param(blk, 'Port', '1');

% --- Instanciar bank_to_write ---
blk = [caminho_sub, '/bank_to_write'];
add_block('built-in/Outport', blk, 'Position', [265, 103, 295, 117]);
set_param(blk, 'Orientation', 'left');
set_param(blk, 'Port', '2');

% --- Instanciar bank_to_read ---
blk = [caminho_sub, '/bank_to_read'];
add_block('built-in/Outport', blk, 'Position', [265, 168, 295, 182]);
set_param(blk, 'Orientation', 'left');
set_param(blk, 'Port', '3');

% --- Instanciar can_write ---
blk = [caminho_sub, '/can_write'];
add_block('built-in/Outport', blk, 'Position', [580, 423, 610, 437]);
set_param(blk, 'Port', '4');

% lines
add_line(caminho_sub, 'reset/1', 'wr_bank_sel/1', 'autorouting', 'on');
add_line(caminho_sub, 'reset/1', 'frames_in_buffer/2', 'autorouting', 'on');
add_line(caminho_sub, 'reset/1', 'rd_bank/1', 'autorouting', 'on');
add_line(caminho_sub, 'Convert1/1', 'AddSub/1', 'autorouting', 'on');
add_line(caminho_sub, 'Convert/1', 'AddSub1/2', 'autorouting', 'on');
add_line(caminho_sub, 'AddSub/1', 'AddSub1/1', 'autorouting', 'on');
add_line(caminho_sub, 'AddSub1/1', 'Gateway Out5/1', 'autorouting', 'on');
add_line(caminho_sub, 'AddSub1/1', 'frames_in_buffer/1', 'autorouting', 'on');
add_line(caminho_sub, 'Slice3/1', 'Gateway Out3/1', 'autorouting', 'on');
add_line(caminho_sub, 'Slice3/1', 'bank_to_write/1', 'autorouting', 'on');
add_line(caminho_sub, 'Slice2/1', 'bank_to_read/1', 'autorouting', 'on');
add_line(caminho_sub, 'Relational1/1', 'can_write/1', 'autorouting', 'on');
add_line(caminho_sub, 'Relational/1', 'can_read/1', 'autorouting', 'on');
add_line(caminho_sub, 'wr_bank_sel/1', 'Slice3/1', 'autorouting', 'on');
add_line(caminho_sub, 'wr_bank_sel/1', 'db_bank_wr/1', 'autorouting', 'on');
add_line(caminho_sub, 'rd_bank/1', 'Slice2/1', 'autorouting', 'on');
add_line(caminho_sub, 'rd_bank/1', 'db_bank_rd Out4/1', 'autorouting', 'on');
add_line(caminho_sub, 'Constant/1', 'Relational/2', 'autorouting', 'on');
add_line(caminho_sub, 'Constant1/1', 'Relational1/2', 'autorouting', 'on');
add_line(caminho_sub, 'wr_frame_done/1', 'db_wr_done/1', 'autorouting', 'on');
add_line(caminho_sub, 'wr_frame_done/1', 'Convert1/1', 'autorouting', 'on');
add_line(caminho_sub, 'wr_frame_done/1', 'wr_bank_sel/2', 'autorouting', 'on');
add_line(caminho_sub, 'frames_in_buffer/1', 'AddSub/2', 'autorouting', 'on');
add_line(caminho_sub, 'frames_in_buffer/1', 'Relational/1', 'autorouting', 'on');
add_line(caminho_sub, 'frames_in_buffer/1', 'Relational1/1', 'autorouting', 'on');
add_line(caminho_sub, 'frames_in_buffer/1', 'db_frames_in_buf/1', 'autorouting', 'on');
add_line(caminho_sub, 'rd_frame_done/1', 'db_rd_done/1', 'autorouting', 'on');
add_line(caminho_sub, 'rd_frame_done/1', 'Convert/1', 'autorouting', 'on');
add_line(caminho_sub, 'rd_frame_done/1', 'rd_bank/2', 'autorouting', 'on');

set_param(caminho_sub, 'BackgroundColor', 'green');

pause(2);

% Mem DD

caminho_sub = [novo_modelo, '/OTFS_Tx/Mem_DD'];
set_param(caminho_sub, 'BackgroundColor', 'green');

% --- Instanciar bank_wr_sel ---
blk = [caminho_sub, '/bank_wr_sel'];
add_block('built-in/Inport', blk, 'Position', [560, -17, 590, -3]);
set_param(blk, 'Port', '1');
% 
% --- Instanciar bank_rd_sel ---
blk = [caminho_sub, '/bank_rd_sel'];
add_block('built-in/Inport', blk, 'Position', [705, 238, 735, 252]);
set_param(blk, 'Port', '2');

% --- Instanciar addra ---
blk = [caminho_sub, '/addra'];
add_block('built-in/Inport', blk, 'Position', [650, 63, 680, 77]);
set_param(blk, 'Port', '3');

% --- Instanciar global_wr_en ---
blk = [caminho_sub, '/global_wr_en'];
add_block('built-in/Inport', blk, 'Position', [560, -62, 590, -48]);
set_param(blk, 'Port', '4');

% --- Instanciar data_in0 ---
blk = [caminho_sub, '/data_in0'];
add_block('built-in/Inport', blk, 'Position', [705, 83, 735, 97]);
set_param(blk, 'Port', '5');

% --- Instanciar data_in1 ---
blk = [caminho_sub, '/data_in1'];
add_block('built-in/Inport', blk, 'Position', [935, 283, 965, 297]);
set_param(blk, 'Port', '6');

% --- Instanciar data_in2 ---
blk = [caminho_sub, '/data_in2'];
add_block('built-in/Inport', blk, 'Position', [900, 443, 930, 457]);
set_param(blk, 'Port', '7');

% --- Instanciar data_in3 ---
blk = [caminho_sub, '/data_in3'];
add_block('built-in/Inport', blk, 'Position', [900, 633, 930, 647]);
set_param(blk, 'Port', '8');

% --- Instanciar data_in4 ---
blk = [caminho_sub, '/data_in4'];
add_block('built-in/Inport', blk, 'Position', [900, 823, 930, 837]);
set_param(blk, 'Port', '9');

% --- Instanciar data_in5 ---
blk = [caminho_sub, '/data_in5'];
add_block('built-in/Inport', blk, 'Position', [900, 1083, 930, 1097]);
set_param(blk, 'Port', '10');

% --- Instanciar data_in6 ---
blk = [caminho_sub, '/data_in6'];
add_block('built-in/Inport', blk, 'Position', [900, 1228, 930, 1242]);
set_param(blk, 'Port', '11');

% --- Instanciar data_in7 ---
blk = [caminho_sub, '/data_in7'];
add_block('built-in/Inport', blk, 'Position', [900, 1428, 930, 1442]);
set_param(blk, 'Port', '12');

% --- Instanciar global_rd_en ---
blk = [caminho_sub, '/global_rd_en'];
add_block('built-in/Inport', blk, 'Position', [705, 203, 735, 217]);
set_param(blk, 'Port', '13');

% --- Instanciar web_in ---
blk = [caminho_sub, '/web_in'];
add_block('built-in/Inport', blk, 'Position', [900, 163, 930, 177]);
set_param(blk, 'Port', '14');

% --- Instanciar addr_rd ---
blk = [caminho_sub, '/addr_rd'];
add_block('built-in/Inport', blk, 'Position', [820, 123, 850, 137]);
set_param(blk, 'Port', '15');

% --- Instanciar dinb ---
blk = [caminho_sub, '/dinb'];
add_block('built-in/Inport', blk, 'Position', [860, 143, 890, 157]);
set_param(blk, 'Port', '16');

% --- Instanciar reset ---
blk = [caminho_sub, '/reset'];
add_block('built-in/Inport', blk, 'Position', [485, -107, 515, -93]);
set_param(blk, 'Port', '17');

% --- Instanciar BRAM2_1 ---
blk = [caminho_sub, '/BRAM2_1'];
add_block('hdlBasic/Dual Port RAM', blk, 'Position', [1140, 54, 1290, 226]);
try set_param(blk, 'depth', 'M*N/8'); catch; end
try set_param(blk, 'initVector', '0'); catch; end
try set_param(blk, 'distributed_mem', 'Block RAM'); catch; end
try set_param(blk, 'init_a', '0'); catch; end
try set_param(blk, 'init_b', '0'); catch; end
try set_param(blk, 'rst_a', 'on'); catch; end
try set_param(blk, 'rst_b', 'on'); catch; end
try set_param(blk, 'en_a', 'off'); catch; end
try set_param(blk, 'en_b', 'on'); catch; end
try set_param(blk, 'latency', '1'); catch; end
try set_param(blk, 'write_mode_A', 'Read After Write'); catch; end
try set_param(blk, 'write_mode_B', 'Read After Write'); catch; end
try set_param(blk, 'explicit_period', '[]'); catch; end
try set_param(blk, 'period', '[]'); catch; end
try set_param(blk, 'simulation_type', 'fast_sim'); catch; end
try set_param(blk, 'XmcBlockStatus', '1'); catch; end
try set_param(blk, 'SD', '{''depth''=>''Int'',''initVector''=>''DoubleVector'',''distributed_mem''=>''Int'',''init_a''=>''Double'',''init_b''=>''Double'',''rst_a''=>''Int'',''rst_b''=>''Int'',''en_a''=>''Int'',''en_b''=>''Int'',''latency''=>''Int'',''write_mode_A''=>''Int'',''write_mode_B''=>''Int'',''optimize''=>''Int'',''init''=>''DoubleVector'',''write_mode_a''=>''Int'',''write_mode_b''=>''Int'',''dblOvrd''=>''Int'',''sim_engine''=>''Int'',''simulation_type''=>''String'',''xinports''=>''DoubleVector'',''xoutports''=>''DoubleVector'',''block_type''=>''String''}'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Dpram_config'); catch; end
try set_param(blk, 'optimize', 'Area'); catch; end

% --- Instanciar BRAM2_2 ---
blk = [caminho_sub, '/BRAM2_2'];
add_block('hdlBasic/Dual Port RAM', blk, 'Position', [1140, 254, 1290, 406]);
try set_param(blk, 'depth', 'M*N/8'); catch; end
try set_param(blk, 'initVector', '0'); catch; end
try set_param(blk, 'distributed_mem', 'Block RAM'); catch; end
try set_param(blk, 'init_a', '0'); catch; end
try set_param(blk, 'init_b', '0'); catch; end
try set_param(blk, 'rst_a', 'on'); catch; end
try set_param(blk, 'rst_b', 'on'); catch; end
try set_param(blk, 'en_a', 'off'); catch; end
try set_param(blk, 'en_b', 'on'); catch; end
try set_param(blk, 'latency', '1'); catch; end
try set_param(blk, 'write_mode_A', 'Read After Write'); catch; end
try set_param(blk, 'write_mode_B', 'Read After Write'); catch; end
try set_param(blk, 'explicit_period', '[]'); catch; end
try set_param(blk, 'period', '[]'); catch; end
try set_param(blk, 'simulation_type', 'fast_sim'); catch; end
try set_param(blk, 'XmcBlockStatus', '1'); catch; end
try set_param(blk, 'SD', '{''depth''=>''Int'',''initVector''=>''DoubleVector'',''distributed_mem''=>''Int'',''init_a''=>''Double'',''init_b''=>''Double'',''rst_a''=>''Int'',''rst_b''=>''Int'',''en_a''=>''Int'',''en_b''=>''Int'',''latency''=>''Int'',''write_mode_A''=>''Int'',''write_mode_B''=>''Int'',''optimize''=>''Int'',''init''=>''DoubleVector'',''write_mode_a''=>''Int'',''write_mode_b''=>''Int'',''dblOvrd''=>''Int'',''sim_engine''=>''Int'',''simulation_type''=>''String'',''xinports''=>''DoubleVector'',''xoutports''=>''DoubleVector'',''block_type''=>''String''}'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Dpram_config'); catch; end
try set_param(blk, 'optimize', 'Area'); catch; end

% --- Instanciar BRAM2_2_Buffering ---
blk = [caminho_sub, '/BRAM2_2_Buffering'];
add_block('hdlBasic/Dual Port RAM', blk, 'Position', [1880, 44, 2030, 196]);
try set_param(blk, 'depth', 'M*N/8'); catch; end
try set_param(blk, 'initVector', '0'); catch; end
try set_param(blk, 'distributed_mem', 'Block RAM'); catch; end
try set_param(blk, 'init_a', '0'); catch; end
try set_param(blk, 'init_b', '0'); catch; end
try set_param(blk, 'rst_a', 'on'); catch; end
try set_param(blk, 'rst_b', 'on'); catch; end
try set_param(blk, 'en_a', 'off'); catch; end
try set_param(blk, 'en_b', 'on'); catch; end
try set_param(blk, 'latency', '1'); catch; end
try set_param(blk, 'write_mode_A', 'Read After Write'); catch; end
try set_param(blk, 'write_mode_B', 'Read After Write'); catch; end
try set_param(blk, 'explicit_period', '[]'); catch; end
try set_param(blk, 'period', '[]'); catch; end
try set_param(blk, 'simulation_type', 'fast_sim'); catch; end
try set_param(blk, 'XmcBlockStatus', '1'); catch; end
try set_param(blk, 'SD', '{''depth''=>''Int'',''initVector''=>''DoubleVector'',''distributed_mem''=>''Int'',''init_a''=>''Double'',''init_b''=>''Double'',''rst_a''=>''Int'',''rst_b''=>''Int'',''en_a''=>''Int'',''en_b''=>''Int'',''latency''=>''Int'',''write_mode_A''=>''Int'',''write_mode_B''=>''Int'',''optimize''=>''Int'',''init''=>''DoubleVector'',''write_mode_a''=>''Int'',''write_mode_b''=>''Int'',''dblOvrd''=>''Int'',''sim_engine''=>''Int'',''simulation_type''=>''String'',''xinports''=>''DoubleVector'',''xoutports''=>''DoubleVector'',''block_type''=>''String''}'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Dpram_config'); catch; end
try set_param(blk, 'optimize', 'Area'); catch; end

% --- Instanciar BRAM2_2_Buffering1 ---
blk = [caminho_sub, '/BRAM2_2_Buffering1'];
add_block('hdlBasic/Dual Port RAM', blk, 'Position', [1880, 249, 2030, 401]);
try set_param(blk, 'depth', 'M*N/8'); catch; end
try set_param(blk, 'initVector', '0'); catch; end
try set_param(blk, 'distributed_mem', 'Block RAM'); catch; end
try set_param(blk, 'init_a', '0'); catch; end
try set_param(blk, 'init_b', '0'); catch; end
try set_param(blk, 'rst_a', 'on'); catch; end
try set_param(blk, 'rst_b', 'on'); catch; end
try set_param(blk, 'en_a', 'off'); catch; end
try set_param(blk, 'en_b', 'on'); catch; end
try set_param(blk, 'latency', '1'); catch; end
try set_param(blk, 'write_mode_A', 'Read After Write'); catch; end
try set_param(blk, 'write_mode_B', 'Read After Write'); catch; end
try set_param(blk, 'explicit_period', '[]'); catch; end
try set_param(blk, 'period', '[]'); catch; end
try set_param(blk, 'simulation_type', 'fast_sim'); catch; end
try set_param(blk, 'XmcBlockStatus', '1'); catch; end
try set_param(blk, 'SD', '{''depth''=>''Int'',''initVector''=>''DoubleVector'',''distributed_mem''=>''Int'',''init_a''=>''Double'',''init_b''=>''Double'',''rst_a''=>''Int'',''rst_b''=>''Int'',''en_a''=>''Int'',''en_b''=>''Int'',''latency''=>''Int'',''write_mode_A''=>''Int'',''write_mode_B''=>''Int'',''optimize''=>''Int'',''init''=>''DoubleVector'',''write_mode_a''=>''Int'',''write_mode_b''=>''Int'',''dblOvrd''=>''Int'',''sim_engine''=>''Int'',''simulation_type''=>''String'',''xinports''=>''DoubleVector'',''xoutports''=>''DoubleVector'',''block_type''=>''String''}'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Dpram_config'); catch; end
try set_param(blk, 'optimize', 'Area'); catch; end

% --- Instanciar BRAM2_2_Buffering2 ---
blk = [caminho_sub, '/BRAM2_2_Buffering2'];
add_block('hdlBasic/Dual Port RAM', blk, 'Position', [1880, 454, 2030, 606]);
try set_param(blk, 'depth', 'M*N/8'); catch; end
try set_param(blk, 'initVector', '0'); catch; end
try set_param(blk, 'distributed_mem', 'Block RAM'); catch; end
try set_param(blk, 'init_a', '0'); catch; end
try set_param(blk, 'init_b', '0'); catch; end
try set_param(blk, 'rst_a', 'on'); catch; end
try set_param(blk, 'rst_b', 'on'); catch; end
try set_param(blk, 'en_a', 'off'); catch; end
try set_param(blk, 'en_b', 'on'); catch; end
try set_param(blk, 'latency', '1'); catch; end
try set_param(blk, 'write_mode_A', 'Read After Write'); catch; end
try set_param(blk, 'write_mode_B', 'Read After Write'); catch; end
try set_param(blk, 'explicit_period', '[]'); catch; end
try set_param(blk, 'period', '[]'); catch; end
try set_param(blk, 'simulation_type', 'fast_sim'); catch; end
try set_param(blk, 'XmcBlockStatus', '1'); catch; end
try set_param(blk, 'SD', '{''depth''=>''Int'',''initVector''=>''DoubleVector'',''distributed_mem''=>''Int'',''init_a''=>''Double'',''init_b''=>''Double'',''rst_a''=>''Int'',''rst_b''=>''Int'',''en_a''=>''Int'',''en_b''=>''Int'',''latency''=>''Int'',''write_mode_A''=>''Int'',''write_mode_B''=>''Int'',''optimize''=>''Int'',''init''=>''DoubleVector'',''write_mode_a''=>''Int'',''write_mode_b''=>''Int'',''dblOvrd''=>''Int'',''sim_engine''=>''Int'',''simulation_type''=>''String'',''xinports''=>''DoubleVector'',''xoutports''=>''DoubleVector'',''block_type''=>''String''}'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Dpram_config'); catch; end
try set_param(blk, 'optimize', 'Area'); catch; end

% --- Instanciar BRAM2_2_Buffering3 ---
blk = [caminho_sub, '/BRAM2_2_Buffering3'];
add_block('hdlBasic/Dual Port RAM', blk, 'Position', [1880, 659, 2030, 811]);
try set_param(blk, 'depth', 'M*N/8'); catch; end
try set_param(blk, 'initVector', '0'); catch; end
try set_param(blk, 'distributed_mem', 'Block RAM'); catch; end
try set_param(blk, 'init_a', '0'); catch; end
try set_param(blk, 'init_b', '0'); catch; end
try set_param(blk, 'rst_a', 'on'); catch; end
try set_param(blk, 'rst_b', 'on'); catch; end
try set_param(blk, 'en_a', 'off'); catch; end
try set_param(blk, 'en_b', 'on'); catch; end
try set_param(blk, 'latency', '1'); catch; end
try set_param(blk, 'write_mode_A', 'Read After Write'); catch; end
try set_param(blk, 'write_mode_B', 'Read After Write'); catch; end
try set_param(blk, 'explicit_period', '[]'); catch; end
try set_param(blk, 'period', '[]'); catch; end
try set_param(blk, 'simulation_type', 'fast_sim'); catch; end
try set_param(blk, 'XmcBlockStatus', '1'); catch; end
try set_param(blk, 'SD', '{''depth''=>''Int'',''initVector''=>''DoubleVector'',''distributed_mem''=>''Int'',''init_a''=>''Double'',''init_b''=>''Double'',''rst_a''=>''Int'',''rst_b''=>''Int'',''en_a''=>''Int'',''en_b''=>''Int'',''latency''=>''Int'',''write_mode_A''=>''Int'',''write_mode_B''=>''Int'',''optimize''=>''Int'',''init''=>''DoubleVector'',''write_mode_a''=>''Int'',''write_mode_b''=>''Int'',''dblOvrd''=>''Int'',''sim_engine''=>''Int'',''simulation_type''=>''String'',''xinports''=>''DoubleVector'',''xoutports''=>''DoubleVector'',''block_type''=>''String''}'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Dpram_config'); catch; end
try set_param(blk, 'optimize', 'Area'); catch; end

% --- Instanciar BRAM2_2_Buffering4 ---
blk = [caminho_sub, '/BRAM2_2_Buffering4'];
add_block('hdlBasic/Dual Port RAM', blk, 'Position', [1880, 864, 2030, 1016]);
try set_param(blk, 'depth', 'M*N/8'); catch; end
try set_param(blk, 'initVector', '0'); catch; end
try set_param(blk, 'distributed_mem', 'Block RAM'); catch; end
try set_param(blk, 'init_a', '0'); catch; end
try set_param(blk, 'init_b', '0'); catch; end
try set_param(blk, 'rst_a', 'on'); catch; end
try set_param(blk, 'rst_b', 'on'); catch; end
try set_param(blk, 'en_a', 'off'); catch; end
try set_param(blk, 'en_b', 'on'); catch; end
try set_param(blk, 'latency', '1'); catch; end
try set_param(blk, 'write_mode_A', 'Read After Write'); catch; end
try set_param(blk, 'write_mode_B', 'Read After Write'); catch; end
try set_param(blk, 'explicit_period', '[]'); catch; end
try set_param(blk, 'period', '[]'); catch; end
try set_param(blk, 'simulation_type', 'fast_sim'); catch; end
try set_param(blk, 'XmcBlockStatus', '1'); catch; end
try set_param(blk, 'SD', '{''depth''=>''Int'',''initVector''=>''DoubleVector'',''distributed_mem''=>''Int'',''init_a''=>''Double'',''init_b''=>''Double'',''rst_a''=>''Int'',''rst_b''=>''Int'',''en_a''=>''Int'',''en_b''=>''Int'',''latency''=>''Int'',''write_mode_A''=>''Int'',''write_mode_B''=>''Int'',''optimize''=>''Int'',''init''=>''DoubleVector'',''write_mode_a''=>''Int'',''write_mode_b''=>''Int'',''dblOvrd''=>''Int'',''sim_engine''=>''Int'',''simulation_type''=>''String'',''xinports''=>''DoubleVector'',''xoutports''=>''DoubleVector'',''block_type''=>''String''}'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Dpram_config'); catch; end
try set_param(blk, 'optimize', 'Area'); catch; end

% --- Instanciar BRAM2_2_Buffering5 ---
blk = [caminho_sub, '/BRAM2_2_Buffering5'];
add_block('hdlBasic/Dual Port RAM', blk, 'Position', [1880, 1069, 2030, 1221]);
try set_param(blk, 'depth', 'M*N/8'); catch; end
try set_param(blk, 'initVector', '0'); catch; end
try set_param(blk, 'distributed_mem', 'Block RAM'); catch; end
try set_param(blk, 'init_a', '0'); catch; end
try set_param(blk, 'init_b', '0'); catch; end
try set_param(blk, 'rst_a', 'on'); catch; end
try set_param(blk, 'rst_b', 'on'); catch; end
try set_param(blk, 'en_a', 'off'); catch; end
try set_param(blk, 'en_b', 'on'); catch; end
try set_param(blk, 'latency', '1'); catch; end
try set_param(blk, 'write_mode_A', 'Read After Write'); catch; end
try set_param(blk, 'write_mode_B', 'Read After Write'); catch; end
try set_param(blk, 'explicit_period', '[]'); catch; end
try set_param(blk, 'period', '[]'); catch; end
try set_param(blk, 'simulation_type', 'fast_sim'); catch; end
try set_param(blk, 'XmcBlockStatus', '1'); catch; end
try set_param(blk, 'SD', '{''depth''=>''Int'',''initVector''=>''DoubleVector'',''distributed_mem''=>''Int'',''init_a''=>''Double'',''init_b''=>''Double'',''rst_a''=>''Int'',''rst_b''=>''Int'',''en_a''=>''Int'',''en_b''=>''Int'',''latency''=>''Int'',''write_mode_A''=>''Int'',''write_mode_B''=>''Int'',''optimize''=>''Int'',''init''=>''DoubleVector'',''write_mode_a''=>''Int'',''write_mode_b''=>''Int'',''dblOvrd''=>''Int'',''sim_engine''=>''Int'',''simulation_type''=>''String'',''xinports''=>''DoubleVector'',''xoutports''=>''DoubleVector'',''block_type''=>''String''}'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Dpram_config'); catch; end
try set_param(blk, 'optimize', 'Area'); catch; end

% --- Instanciar BRAM2_2_Buffering6 ---
blk = [caminho_sub, '/BRAM2_2_Buffering6'];
add_block('hdlBasic/Dual Port RAM', blk, 'Position', [1880, 1274, 2030, 1426]);
try set_param(blk, 'depth', 'M*N/8'); catch; end
try set_param(blk, 'initVector', '0'); catch; end
try set_param(blk, 'distributed_mem', 'Block RAM'); catch; end
try set_param(blk, 'init_a', '0'); catch; end
try set_param(blk, 'init_b', '0'); catch; end
try set_param(blk, 'rst_a', 'on'); catch; end
try set_param(blk, 'rst_b', 'on'); catch; end
try set_param(blk, 'en_a', 'off'); catch; end
try set_param(blk, 'en_b', 'on'); catch; end
try set_param(blk, 'latency', '1'); catch; end
try set_param(blk, 'write_mode_A', 'Read After Write'); catch; end
try set_param(blk, 'write_mode_B', 'Read After Write'); catch; end
try set_param(blk, 'explicit_period', '[]'); catch; end
try set_param(blk, 'period', '[]'); catch; end
try set_param(blk, 'simulation_type', 'fast_sim'); catch; end
try set_param(blk, 'XmcBlockStatus', '1'); catch; end
try set_param(blk, 'SD', '{''depth''=>''Int'',''initVector''=>''DoubleVector'',''distributed_mem''=>''Int'',''init_a''=>''Double'',''init_b''=>''Double'',''rst_a''=>''Int'',''rst_b''=>''Int'',''en_a''=>''Int'',''en_b''=>''Int'',''latency''=>''Int'',''write_mode_A''=>''Int'',''write_mode_B''=>''Int'',''optimize''=>''Int'',''init''=>''DoubleVector'',''write_mode_a''=>''Int'',''write_mode_b''=>''Int'',''dblOvrd''=>''Int'',''sim_engine''=>''Int'',''simulation_type''=>''String'',''xinports''=>''DoubleVector'',''xoutports''=>''DoubleVector'',''block_type''=>''String''}'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Dpram_config'); catch; end
try set_param(blk, 'optimize', 'Area'); catch; end

% --- Instanciar BRAM2_2_Buffering7 ---
blk = [caminho_sub, '/BRAM2_2_Buffering7'];
add_block('hdlBasic/Dual Port RAM', blk, 'Position', [1880, 1479, 2030, 1631]);
try set_param(blk, 'depth', 'M*N/8'); catch; end
try set_param(blk, 'initVector', '0'); catch; end
try set_param(blk, 'distributed_mem', 'Block RAM'); catch; end
try set_param(blk, 'init_a', '0'); catch; end
try set_param(blk, 'init_b', '0'); catch; end
try set_param(blk, 'rst_a', 'on'); catch; end
try set_param(blk, 'rst_b', 'on'); catch; end
try set_param(blk, 'en_a', 'off'); catch; end
try set_param(blk, 'en_b', 'on'); catch; end
try set_param(blk, 'latency', '1'); catch; end
try set_param(blk, 'write_mode_A', 'Read After Write'); catch; end
try set_param(blk, 'write_mode_B', 'Read After Write'); catch; end
try set_param(blk, 'explicit_period', '[]'); catch; end
try set_param(blk, 'period', '[]'); catch; end
try set_param(blk, 'simulation_type', 'fast_sim'); catch; end
try set_param(blk, 'XmcBlockStatus', '1'); catch; end
try set_param(blk, 'SD', '{''depth''=>''Int'',''initVector''=>''DoubleVector'',''distributed_mem''=>''Int'',''init_a''=>''Double'',''init_b''=>''Double'',''rst_a''=>''Int'',''rst_b''=>''Int'',''en_a''=>''Int'',''en_b''=>''Int'',''latency''=>''Int'',''write_mode_A''=>''Int'',''write_mode_B''=>''Int'',''optimize''=>''Int'',''init''=>''DoubleVector'',''write_mode_a''=>''Int'',''write_mode_b''=>''Int'',''dblOvrd''=>''Int'',''sim_engine''=>''Int'',''simulation_type''=>''String'',''xinports''=>''DoubleVector'',''xoutports''=>''DoubleVector'',''block_type''=>''String''}'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Dpram_config'); catch; end
try set_param(blk, 'optimize', 'Area'); catch; end

% --- Instanciar BRAM2_3 ---
blk = [caminho_sub, '/BRAM2_3'];
add_block('hdlBasic/Dual Port RAM', blk, 'Position', [1140, 454, 1290, 606]);
try set_param(blk, 'depth', 'M*N/8'); catch; end
try set_param(blk, 'initVector', '0'); catch; end
try set_param(blk, 'distributed_mem', 'Block RAM'); catch; end
try set_param(blk, 'init_a', '0'); catch; end
try set_param(blk, 'init_b', '0'); catch; end
try set_param(blk, 'rst_a', 'on'); catch; end
try set_param(blk, 'rst_b', 'on'); catch; end
try set_param(blk, 'en_a', 'off'); catch; end
try set_param(blk, 'en_b', 'on'); catch; end
try set_param(blk, 'latency', '1'); catch; end
try set_param(blk, 'write_mode_A', 'Read After Write'); catch; end
try set_param(blk, 'write_mode_B', 'Read After Write'); catch; end
try set_param(blk, 'explicit_period', '[]'); catch; end
try set_param(blk, 'period', '[]'); catch; end
try set_param(blk, 'simulation_type', 'fast_sim'); catch; end
try set_param(blk, 'XmcBlockStatus', '1'); catch; end
try set_param(blk, 'SD', '{''depth''=>''Int'',''initVector''=>''DoubleVector'',''distributed_mem''=>''Int'',''init_a''=>''Double'',''init_b''=>''Double'',''rst_a''=>''Int'',''rst_b''=>''Int'',''en_a''=>''Int'',''en_b''=>''Int'',''latency''=>''Int'',''write_mode_A''=>''Int'',''write_mode_B''=>''Int'',''optimize''=>''Int'',''init''=>''DoubleVector'',''write_mode_a''=>''Int'',''write_mode_b''=>''Int'',''dblOvrd''=>''Int'',''sim_engine''=>''Int'',''simulation_type''=>''String'',''xinports''=>''DoubleVector'',''xoutports''=>''DoubleVector'',''block_type''=>''String''}'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Dpram_config'); catch; end
try set_param(blk, 'optimize', 'Area'); catch; end

% --- Instanciar BRAM2_4 ---
blk = [caminho_sub, '/BRAM2_4'];
add_block('hdlBasic/Dual Port RAM', blk, 'Position', [1140, 654, 1290, 806]);
try set_param(blk, 'depth', 'M*N/8'); catch; end
try set_param(blk, 'initVector', '0'); catch; end
try set_param(blk, 'distributed_mem', 'Block RAM'); catch; end
try set_param(blk, 'init_a', '0'); catch; end
try set_param(blk, 'init_b', '0'); catch; end
try set_param(blk, 'rst_a', 'on'); catch; end
try set_param(blk, 'rst_b', 'on'); catch; end
try set_param(blk, 'en_a', 'off'); catch; end
try set_param(blk, 'en_b', 'on'); catch; end
try set_param(blk, 'latency', '1'); catch; end
try set_param(blk, 'write_mode_A', 'Read After Write'); catch; end
try set_param(blk, 'write_mode_B', 'Read After Write'); catch; end
try set_param(blk, 'explicit_period', '[]'); catch; end
try set_param(blk, 'period', '[]'); catch; end
try set_param(blk, 'simulation_type', 'fast_sim'); catch; end
try set_param(blk, 'XmcBlockStatus', '1'); catch; end
try set_param(blk, 'SD', '{''depth''=>''Int'',''initVector''=>''DoubleVector'',''distributed_mem''=>''Int'',''init_a''=>''Double'',''init_b''=>''Double'',''rst_a''=>''Int'',''rst_b''=>''Int'',''en_a''=>''Int'',''en_b''=>''Int'',''latency''=>''Int'',''write_mode_A''=>''Int'',''write_mode_B''=>''Int'',''optimize''=>''Int'',''init''=>''DoubleVector'',''write_mode_a''=>''Int'',''write_mode_b''=>''Int'',''dblOvrd''=>''Int'',''sim_engine''=>''Int'',''simulation_type''=>''String'',''xinports''=>''DoubleVector'',''xoutports''=>''DoubleVector'',''block_type''=>''String''}'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Dpram_config'); catch; end
try set_param(blk, 'optimize', 'Area'); catch; end

% --- Instanciar BRAM2_5 ---
blk = [caminho_sub, '/BRAM2_5'];
add_block('hdlBasic/Dual Port RAM', blk, 'Position', [1140, 854, 1290, 1006]);
try set_param(blk, 'depth', 'M*N/8'); catch; end
try set_param(blk, 'initVector', '0'); catch; end
try set_param(blk, 'distributed_mem', 'Block RAM'); catch; end
try set_param(blk, 'init_a', '0'); catch; end
try set_param(blk, 'init_b', '0'); catch; end
try set_param(blk, 'rst_a', 'on'); catch; end
try set_param(blk, 'rst_b', 'on'); catch; end
try set_param(blk, 'en_a', 'off'); catch; end
try set_param(blk, 'en_b', 'on'); catch; end
try set_param(blk, 'latency', '1'); catch; end
try set_param(blk, 'write_mode_A', 'Read After Write'); catch; end
try set_param(blk, 'write_mode_B', 'Read After Write'); catch; end
try set_param(blk, 'explicit_period', '[]'); catch; end
try set_param(blk, 'period', '[]'); catch; end
try set_param(blk, 'simulation_type', 'fast_sim'); catch; end
try set_param(blk, 'XmcBlockStatus', '1'); catch; end
try set_param(blk, 'SD', '{''depth''=>''Int'',''initVector''=>''DoubleVector'',''distributed_mem''=>''Int'',''init_a''=>''Double'',''init_b''=>''Double'',''rst_a''=>''Int'',''rst_b''=>''Int'',''en_a''=>''Int'',''en_b''=>''Int'',''latency''=>''Int'',''write_mode_A''=>''Int'',''write_mode_B''=>''Int'',''optimize''=>''Int'',''init''=>''DoubleVector'',''write_mode_a''=>''Int'',''write_mode_b''=>''Int'',''dblOvrd''=>''Int'',''sim_engine''=>''Int'',''simulation_type''=>''String'',''xinports''=>''DoubleVector'',''xoutports''=>''DoubleVector'',''block_type''=>''String''}'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Dpram_config'); catch; end
try set_param(blk, 'optimize', 'Area'); catch; end

% --- Instanciar BRAM2_6 ---
blk = [caminho_sub, '/BRAM2_6'];
add_block('hdlBasic/Dual Port RAM', blk, 'Position', [1140, 1054, 1290, 1206]);
try set_param(blk, 'depth', 'M*N/8'); catch; end
try set_param(blk, 'initVector', '0'); catch; end
try set_param(blk, 'distributed_mem', 'Block RAM'); catch; end
try set_param(blk, 'init_a', '0'); catch; end
try set_param(blk, 'init_b', '0'); catch; end
try set_param(blk, 'rst_a', 'on'); catch; end
try set_param(blk, 'rst_b', 'on'); catch; end
try set_param(blk, 'en_a', 'off'); catch; end
try set_param(blk, 'en_b', 'on'); catch; end
try set_param(blk, 'latency', '1'); catch; end
try set_param(blk, 'write_mode_A', 'Read After Write'); catch; end
try set_param(blk, 'write_mode_B', 'Read After Write'); catch; end
try set_param(blk, 'explicit_period', '[]'); catch; end
try set_param(blk, 'period', '[]'); catch; end
try set_param(blk, 'simulation_type', 'fast_sim'); catch; end
try set_param(blk, 'XmcBlockStatus', '1'); catch; end
try set_param(blk, 'SD', '{''depth''=>''Int'',''initVector''=>''DoubleVector'',''distributed_mem''=>''Int'',''init_a''=>''Double'',''init_b''=>''Double'',''rst_a''=>''Int'',''rst_b''=>''Int'',''en_a''=>''Int'',''en_b''=>''Int'',''latency''=>''Int'',''write_mode_A''=>''Int'',''write_mode_B''=>''Int'',''optimize''=>''Int'',''init''=>''DoubleVector'',''write_mode_a''=>''Int'',''write_mode_b''=>''Int'',''dblOvrd''=>''Int'',''sim_engine''=>''Int'',''simulation_type''=>''String'',''xinports''=>''DoubleVector'',''xoutports''=>''DoubleVector'',''block_type''=>''String''}'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Dpram_config'); catch; end
try set_param(blk, 'optimize', 'Area'); catch; end

% --- Instanciar BRAM2_7 ---
blk = [caminho_sub, '/BRAM2_7'];
add_block('hdlBasic/Dual Port RAM', blk, 'Position', [1140, 1254, 1290, 1406]);
try set_param(blk, 'depth', 'M*N/8'); catch; end
try set_param(blk, 'initVector', '0'); catch; end
try set_param(blk, 'distributed_mem', 'Block RAM'); catch; end
try set_param(blk, 'init_a', '0'); catch; end
try set_param(blk, 'init_b', '0'); catch; end
try set_param(blk, 'rst_a', 'on'); catch; end
try set_param(blk, 'rst_b', 'on'); catch; end
try set_param(blk, 'en_a', 'off'); catch; end
try set_param(blk, 'en_b', 'on'); catch; end
try set_param(blk, 'latency', '1'); catch; end
try set_param(blk, 'write_mode_A', 'Read After Write'); catch; end
try set_param(blk, 'write_mode_B', 'Read After Write'); catch; end
try set_param(blk, 'explicit_period', '[]'); catch; end
try set_param(blk, 'period', '[]'); catch; end
try set_param(blk, 'simulation_type', 'fast_sim'); catch; end
try set_param(blk, 'XmcBlockStatus', '1'); catch; end
try set_param(blk, 'SD', '{''depth''=>''Int'',''initVector''=>''DoubleVector'',''distributed_mem''=>''Int'',''init_a''=>''Double'',''init_b''=>''Double'',''rst_a''=>''Int'',''rst_b''=>''Int'',''en_a''=>''Int'',''en_b''=>''Int'',''latency''=>''Int'',''write_mode_A''=>''Int'',''write_mode_B''=>''Int'',''optimize''=>''Int'',''init''=>''DoubleVector'',''write_mode_a''=>''Int'',''write_mode_b''=>''Int'',''dblOvrd''=>''Int'',''sim_engine''=>''Int'',''simulation_type''=>''String'',''xinports''=>''DoubleVector'',''xoutports''=>''DoubleVector'',''block_type''=>''String''}'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Dpram_config'); catch; end
try set_param(blk, 'optimize', 'Area'); catch; end

% --- Instanciar BRAM2_8 ---
blk = [caminho_sub, '/BRAM2_8'];
add_block('hdlBasic/Dual Port RAM', blk, 'Position', [1140, 1454, 1290, 1606]);
try set_param(blk, 'depth', 'M*N/8'); catch; end
try set_param(blk, 'initVector', '0'); catch; end
try set_param(blk, 'distributed_mem', 'Block RAM'); catch; end
try set_param(blk, 'init_a', '0'); catch; end
try set_param(blk, 'init_b', '0'); catch; end
try set_param(blk, 'rst_a', 'on'); catch; end
try set_param(blk, 'rst_b', 'on'); catch; end
try set_param(blk, 'en_a', 'off'); catch; end
try set_param(blk, 'en_b', 'on'); catch; end
try set_param(blk, 'latency', '1'); catch; end
try set_param(blk, 'write_mode_A', 'Read After Write'); catch; end
try set_param(blk, 'write_mode_B', 'Read After Write'); catch; end
try set_param(blk, 'explicit_period', '[]'); catch; end
try set_param(blk, 'period', '[]'); catch; end
try set_param(blk, 'simulation_type', 'fast_sim'); catch; end
try set_param(blk, 'XmcBlockStatus', '1'); catch; end
try set_param(blk, 'SD', '{''depth''=>''Int'',''initVector''=>''DoubleVector'',''distributed_mem''=>''Int'',''init_a''=>''Double'',''init_b''=>''Double'',''rst_a''=>''Int'',''rst_b''=>''Int'',''en_a''=>''Int'',''en_b''=>''Int'',''latency''=>''Int'',''write_mode_A''=>''Int'',''write_mode_B''=>''Int'',''optimize''=>''Int'',''init''=>''DoubleVector'',''write_mode_a''=>''Int'',''write_mode_b''=>''Int'',''dblOvrd''=>''Int'',''sim_engine''=>''Int'',''simulation_type''=>''String'',''xinports''=>''DoubleVector'',''xoutports''=>''DoubleVector'',''block_type''=>''String''}'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Dpram_config'); catch; end
try set_param(blk, 'optimize', 'Area'); catch; end

% --- Instanciar Delay1 ---
blk = [caminho_sub, '/Delay1'];
add_block('hdlBasic/Delay', blk, 'Position', [1880, -73, 1915, -47]);
try set_param(blk, 'rst', 'off'); catch; end
try set_param(blk, 'en', 'off'); catch; end
try set_param(blk, 'latency', '1'); catch; end
try set_param(blk, 'reg_retiming', 'off'); catch; end
try set_param(blk, 'XmcBlockStatus', '1'); catch; end
try set_param(blk, 'SD', '{''rst''=>''Int'',''en''=>''Int'',''latency''=>''Int'',''reg_retiming''=>''Int'',''xinports''=>''DoubleVector'',''xoutports''=>''DoubleVector'',''block_type''=>''String''}'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Delay_config'); catch; end

% --- Instanciar Gateway Out ---
blk = [caminho_sub, '/Gateway Out'];
add_block('hdlBasic/Gateway Out', blk, 'Position', [1945, -70, 2005, -50]);
try set_param(blk, 'inherit_from_input', 'off'); catch; end
try set_param(blk, 'bool_to_boolean', 'off'); catch; end
try set_param(blk, 'hdl_port', 'off'); catch; end
try set_param(blk, 'rows', '1'); catch; end
try set_param(blk, 'columns', '1'); catch; end
try set_param(blk, 'UseAsDAC', 'off'); catch; end
try set_param(blk, 'DACChannel', '''1'''); catch; end
try set_param(blk, 'interface', 'None'); catch; end
try set_param(blk, 'automatic_assignment', 'on'); catch; end
try set_param(blk, 'address_offset', 'hex2dec(''00'')'); catch; end
try set_param(blk, 'intf_name', ''''''); catch; end
try set_param(blk, 'intf_description', ''''''); catch; end
try set_param(blk, 'timing_constraint', 'None'); catch; end
try set_param(blk, 'locs_specified', 'off'); catch; end
try set_param(blk, 'LOCs', '{}'); catch; end
try set_param(blk, 'io_standard', '{}'); catch; end
try set_param(blk, 'sginterface', ''); catch; end
try set_param(blk, 'XmcBlockStatus', '1'); catch; end
try set_param(blk, 'SD', '{''inherit_from_input''=>''Int'',''bool_to_boolean''=>''Int'',''hdl_port''=>''Int'',''rows''=>''Int'',''columns''=>''Int'',''UseAsDAC''=>''Int'',''DACChannel''=>''String'',''interface''=>''Int'',''automatic_assignment''=>''Int'',''address_offset''=>''Int'',''intf_name''=>''String'',''intf_description''=>''String'',''timing_constraint''=>''Int'',''locs_specified''=>''Int'',''LOCs''=>''StringVector'',''io_standard''=>''StringVector'',''sginterface''=>''String'',''xinports''=>''DoubleVector'',''xoutports''=>''DoubleVector'',''block_type''=>''String''}'); catch; end
try set_param(blk, 'maskContainerNames', 'group4'); catch; end
try set_param(blk, 'block_config', 'sysgen:gateway_out_config'); catch; end
try set_param(blk, 'block_width_w', '590'); catch; end
try set_param(blk, 'block_height_w', '620'); catch; end
try set_param(blk, 'block_width', '620'); catch; end
try set_param(blk, 'block_height', '750'); catch; end

% --- Instanciar Gateway Out1 ---
blk = [caminho_sub, '/Gateway Out1'];
add_block('hdlBasic/Gateway Out', blk, 'Position', [2220, 100, 2250, 120]);
try set_param(blk, 'inherit_from_input', 'off'); catch; end
try set_param(blk, 'bool_to_boolean', 'off'); catch; end
try set_param(blk, 'hdl_port', 'off'); catch; end
try set_param(blk, 'rows', '1'); catch; end
try set_param(blk, 'columns', '1'); catch; end
try set_param(blk, 'UseAsDAC', 'off'); catch; end
try set_param(blk, 'DACChannel', '''1'''); catch; end
try set_param(blk, 'interface', 'None'); catch; end
try set_param(blk, 'automatic_assignment', 'on'); catch; end
try set_param(blk, 'address_offset', 'hex2dec(''00'')'); catch; end
try set_param(blk, 'intf_name', ''''''); catch; end
try set_param(blk, 'intf_description', ''''''); catch; end
try set_param(blk, 'timing_constraint', 'None'); catch; end
try set_param(blk, 'locs_specified', 'off'); catch; end
try set_param(blk, 'LOCs', '{}'); catch; end
try set_param(blk, 'io_standard', '{}'); catch; end
try set_param(blk, 'sginterface', ''); catch; end
try set_param(blk, 'XmcBlockStatus', '1'); catch; end
try set_param(blk, 'SD', '{''inherit_from_input''=>''Int'',''bool_to_boolean''=>''Int'',''hdl_port''=>''Int'',''rows''=>''Int'',''columns''=>''Int'',''UseAsDAC''=>''Int'',''DACChannel''=>''String'',''interface''=>''Int'',''automatic_assignment''=>''Int'',''address_offset''=>''Int'',''intf_name''=>''String'',''intf_description''=>''String'',''timing_constraint''=>''Int'',''locs_specified''=>''Int'',''LOCs''=>''StringVector'',''io_standard''=>''StringVector'',''sginterface''=>''String'',''xinports''=>''DoubleVector'',''xoutports''=>''DoubleVector'',''block_type''=>''String''}'); catch; end
try set_param(blk, 'maskContainerNames', 'group4'); catch; end
try set_param(blk, 'block_config', 'sysgen:gateway_out_config'); catch; end
try set_param(blk, 'block_width_w', '590'); catch; end
try set_param(blk, 'block_height_w', '620'); catch; end
try set_param(blk, 'block_width', '620'); catch; end
try set_param(blk, 'block_height', '750'); catch; end

% --- Instanciar Gateway Out10 ---
blk = [caminho_sub, '/Gateway Out10'];
add_block('hdlBasic/Gateway Out', blk, 'Position', [3110, 540, 3140, 560]);
try set_param(blk, 'inherit_from_input', 'off'); catch; end
try set_param(blk, 'bool_to_boolean', 'off'); catch; end
try set_param(blk, 'hdl_port', 'off'); catch; end
try set_param(blk, 'rows', '1'); catch; end
try set_param(blk, 'columns', '1'); catch; end
try set_param(blk, 'UseAsDAC', 'off'); catch; end
try set_param(blk, 'DACChannel', '''1'''); catch; end
try set_param(blk, 'interface', 'None'); catch; end
try set_param(blk, 'automatic_assignment', 'on'); catch; end
try set_param(blk, 'address_offset', 'hex2dec(''00'')'); catch; end
try set_param(blk, 'intf_name', ''''''); catch; end
try set_param(blk, 'intf_description', ''''''); catch; end
try set_param(blk, 'timing_constraint', 'None'); catch; end
try set_param(blk, 'locs_specified', 'off'); catch; end
try set_param(blk, 'LOCs', '{}'); catch; end
try set_param(blk, 'io_standard', '{}'); catch; end
try set_param(blk, 'sginterface', ''); catch; end
try set_param(blk, 'XmcBlockStatus', '1'); catch; end
try set_param(blk, 'SD', '{''inherit_from_input''=>''Int'',''bool_to_boolean''=>''Int'',''hdl_port''=>''Int'',''rows''=>''Int'',''columns''=>''Int'',''UseAsDAC''=>''Int'',''DACChannel''=>''String'',''interface''=>''Int'',''automatic_assignment''=>''Int'',''address_offset''=>''Int'',''intf_name''=>''String'',''intf_description''=>''String'',''timing_constraint''=>''Int'',''locs_specified''=>''Int'',''LOCs''=>''StringVector'',''io_standard''=>''StringVector'',''sginterface''=>''String'',''xinports''=>''DoubleVector'',''xoutports''=>''DoubleVector'',''block_type''=>''String''}'); catch; end
try set_param(blk, 'maskContainerNames', 'group4'); catch; end
try set_param(blk, 'block_config', 'sysgen:gateway_out_config'); catch; end
try set_param(blk, 'block_width_w', '590'); catch; end
try set_param(blk, 'block_height_w', '620'); catch; end
try set_param(blk, 'block_width', '620'); catch; end
try set_param(blk, 'block_height', '750'); catch; end

% --- Instanciar Gateway Out5 ---
blk = [caminho_sub, '/Gateway Out5'];
add_block('hdlBasic/Gateway Out', blk, 'Position', [1480, 110, 1510, 130]);
try set_param(blk, 'inherit_from_input', 'off'); catch; end
try set_param(blk, 'bool_to_boolean', 'off'); catch; end
try set_param(blk, 'hdl_port', 'off'); catch; end
try set_param(blk, 'rows', '1'); catch; end
try set_param(blk, 'columns', '1'); catch; end
try set_param(blk, 'UseAsDAC', 'off'); catch; end
try set_param(blk, 'DACChannel', '''1'''); catch; end
try set_param(blk, 'interface', 'None'); catch; end
try set_param(blk, 'automatic_assignment', 'on'); catch; end
try set_param(blk, 'address_offset', 'hex2dec(''00'')'); catch; end
try set_param(blk, 'intf_name', ''''''); catch; end
try set_param(blk, 'intf_description', ''''''); catch; end
try set_param(blk, 'timing_constraint', 'None'); catch; end
try set_param(blk, 'locs_specified', 'off'); catch; end
try set_param(blk, 'LOCs', '{}'); catch; end
try set_param(blk, 'io_standard', '{}'); catch; end
try set_param(blk, 'sginterface', ''); catch; end
try set_param(blk, 'XmcBlockStatus', '1'); catch; end
try set_param(blk, 'SD', '{''inherit_from_input''=>''Int'',''bool_to_boolean''=>''Int'',''hdl_port''=>''Int'',''rows''=>''Int'',''columns''=>''Int'',''UseAsDAC''=>''Int'',''DACChannel''=>''String'',''interface''=>''Int'',''automatic_assignment''=>''Int'',''address_offset''=>''Int'',''intf_name''=>''String'',''intf_description''=>''String'',''timing_constraint''=>''Int'',''locs_specified''=>''Int'',''LOCs''=>''StringVector'',''io_standard''=>''StringVector'',''sginterface''=>''String'',''xinports''=>''DoubleVector'',''xoutports''=>''DoubleVector'',''block_type''=>''String''}'); catch; end
try set_param(blk, 'maskContainerNames', 'group4'); catch; end
try set_param(blk, 'block_config', 'sysgen:gateway_out_config'); catch; end
try set_param(blk, 'block_width_w', '590'); catch; end
try set_param(blk, 'block_height_w', '620'); catch; end
try set_param(blk, 'block_width', '620'); catch; end
try set_param(blk, 'block_height', '750'); catch; end

% --- Instanciar Gateway Out8 ---
blk = [caminho_sub, '/Gateway Out8'];
add_block('hdlBasic/Gateway Out', blk, 'Position', [740, 345, 760, 380]);
set_param(blk, 'Orientation', 'down');
try set_param(blk, 'inherit_from_input', 'off'); catch; end
try set_param(blk, 'bool_to_boolean', 'off'); catch; end
try set_param(blk, 'hdl_port', 'off'); catch; end
try set_param(blk, 'rows', '1'); catch; end
try set_param(blk, 'columns', '1'); catch; end
try set_param(blk, 'UseAsDAC', 'off'); catch; end
try set_param(blk, 'DACChannel', '''1'''); catch; end
try set_param(blk, 'interface', 'None'); catch; end
try set_param(blk, 'automatic_assignment', 'on'); catch; end
try set_param(blk, 'address_offset', 'hex2dec(''00'')'); catch; end
try set_param(blk, 'intf_name', ''''''); catch; end
try set_param(blk, 'intf_description', ''''''); catch; end
try set_param(blk, 'timing_constraint', 'None'); catch; end
try set_param(blk, 'locs_specified', 'off'); catch; end
try set_param(blk, 'LOCs', '{}'); catch; end
try set_param(blk, 'io_standard', '{}'); catch; end
try set_param(blk, 'sginterface', ''); catch; end
try set_param(blk, 'XmcBlockStatus', '1'); catch; end
try set_param(blk, 'SD', '{''inherit_from_input''=>''Int'',''bool_to_boolean''=>''Int'',''hdl_port''=>''Int'',''rows''=>''Int'',''columns''=>''Int'',''UseAsDAC''=>''Int'',''DACChannel''=>''String'',''interface''=>''Int'',''automatic_assignment''=>''Int'',''address_offset''=>''Int'',''intf_name''=>''String'',''intf_description''=>''String'',''timing_constraint''=>''Int'',''locs_specified''=>''Int'',''LOCs''=>''StringVector'',''io_standard''=>''StringVector'',''sginterface''=>''String'',''xinports''=>''DoubleVector'',''xoutports''=>''DoubleVector'',''block_type''=>''String''}'); catch; end
try set_param(blk, 'maskContainerNames', 'group4'); catch; end
try set_param(blk, 'block_config', 'sysgen:gateway_out_config'); catch; end
try set_param(blk, 'block_width_w', '590'); catch; end
try set_param(blk, 'block_height_w', '620'); catch; end
try set_param(blk, 'block_width', '620'); catch; end
try set_param(blk, 'block_height', '750'); catch; end

% --- Instanciar Logical ---
blk = [caminho_sub, '/Logical'];
add_block('hdlBasic/Logical', blk, 'Position', [740, -38, 780, -7]);
try set_param(blk, 'logical_function', 'AND'); catch; end
try set_param(blk, 'inputs', '2'); catch; end
try set_param(blk, 'en', 'off'); catch; end
try set_param(blk, 'latency', '0'); catch; end
try set_param(blk, 'precision', 'Full'); catch; end
try set_param(blk, 'arith_type', 'Unsigned'); catch; end
try set_param(blk, 'n_bits', '16'); catch; end
try set_param(blk, 'bin_pt', '0'); catch; end
try set_param(blk, 'align_bp', 'on'); catch; end
try set_param(blk, 'overflow', '[]'); catch; end
try set_param(blk, 'quantization', '[]'); catch; end
try set_param(blk, 'XmcBlockStatus', '1'); catch; end
try set_param(blk, 'SD', '{''logical_function''=>''Int'',''inputs''=>''Int'',''en''=>''Int'',''latency''=>''Int'',''precision''=>''Int'',''arith_type''=>''Int'',''n_bits''=>''Int'',''bin_pt''=>''Int'',''sysgen_root''=>''String'',''sim_engine''=>''Int'',''xinports''=>''DoubleVector'',''xoutports''=>''DoubleVector'',''block_type''=>''String''}'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Logical_config'); catch; end

% --- Instanciar Logical1 ---
blk = [caminho_sub, '/Logical1'];
add_block('hdlBasic/Logical', blk, 'Position', [1665, -63, 1705, -32]);
try set_param(blk, 'logical_function', 'AND'); catch; end
try set_param(blk, 'inputs', '2'); catch; end
try set_param(blk, 'en', 'off'); catch; end
try set_param(blk, 'latency', '0'); catch; end
try set_param(blk, 'precision', 'Full'); catch; end
try set_param(blk, 'arith_type', 'Unsigned'); catch; end
try set_param(blk, 'n_bits', '16'); catch; end
try set_param(blk, 'bin_pt', '0'); catch; end
try set_param(blk, 'align_bp', 'on'); catch; end
try set_param(blk, 'overflow', '[]'); catch; end
try set_param(blk, 'quantization', '[]'); catch; end
try set_param(blk, 'XmcBlockStatus', '1'); catch; end
try set_param(blk, 'SD', '{''logical_function''=>''Int'',''inputs''=>''Int'',''en''=>''Int'',''latency''=>''Int'',''precision''=>''Int'',''arith_type''=>''Int'',''n_bits''=>''Int'',''bin_pt''=>''Int'',''sysgen_root''=>''String'',''sim_engine''=>''Int'',''xinports''=>''DoubleVector'',''xoutports''=>''DoubleVector'',''block_type''=>''String''}'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Logical_config'); catch; end

% --- Instanciar Logical2 ---
blk = [caminho_sub, '/Logical2'];
add_block('hdlBasic/Logical', blk, 'Position', [645, -33, 685, -2]);
try set_param(blk, 'logical_function', 'NAND'); catch; end
try set_param(blk, 'inputs', '2'); catch; end
try set_param(blk, 'en', 'off'); catch; end
try set_param(blk, 'latency', '0'); catch; end
try set_param(blk, 'precision', 'Full'); catch; end
try set_param(blk, 'arith_type', 'Unsigned'); catch; end
try set_param(blk, 'n_bits', '1'); catch; end
try set_param(blk, 'bin_pt', '0'); catch; end
try set_param(blk, 'align_bp', 'on'); catch; end
try set_param(blk, 'overflow', '[]'); catch; end
try set_param(blk, 'quantization', '[]'); catch; end
try set_param(blk, 'XmcBlockStatus', '1'); catch; end
try set_param(blk, 'SD', '{''logical_function''=>''Int'',''inputs''=>''Int'',''en''=>''Int'',''latency''=>''Int'',''precision''=>''Int'',''arith_type''=>''Int'',''n_bits''=>''Int'',''bin_pt''=>''Int'',''sysgen_root''=>''String'',''sim_engine''=>''Int'',''xinports''=>''DoubleVector'',''xoutports''=>''DoubleVector'',''block_type''=>''String''}'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Logical_config'); catch; end

% --- Instanciar Logical3 ---
blk = [caminho_sub, '/Logical3'];
add_block('hdlBasic/Logical', blk, 'Position', [880, 202, 920, 233]);
try set_param(blk, 'logical_function', 'AND'); catch; end
try set_param(blk, 'inputs', '2'); catch; end
try set_param(blk, 'en', 'off'); catch; end
try set_param(blk, 'latency', '0'); catch; end
try set_param(blk, 'precision', 'Full'); catch; end
try set_param(blk, 'arith_type', 'Unsigned'); catch; end
try set_param(blk, 'n_bits', '16'); catch; end
try set_param(blk, 'bin_pt', '0'); catch; end
try set_param(blk, 'align_bp', 'on'); catch; end
try set_param(blk, 'overflow', '[]'); catch; end
try set_param(blk, 'quantization', '[]'); catch; end
try set_param(blk, 'XmcBlockStatus', '1'); catch; end
try set_param(blk, 'SD', '{''logical_function''=>''Int'',''inputs''=>''Int'',''en''=>''Int'',''latency''=>''Int'',''precision''=>''Int'',''arith_type''=>''Int'',''n_bits''=>''Int'',''bin_pt''=>''Int'',''sysgen_root''=>''String'',''sim_engine''=>''Int'',''xinports''=>''DoubleVector'',''xoutports''=>''DoubleVector'',''block_type''=>''String''}'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Logical_config'); catch; end

% --- Instanciar Logical4 ---
blk = [caminho_sub, '/Logical4'];
add_block('hdlBasic/Logical', blk, 'Position', [1565, 197, 1605, 228]);
try set_param(blk, 'logical_function', 'AND'); catch; end
try set_param(blk, 'inputs', '2'); catch; end
try set_param(blk, 'en', 'off'); catch; end
try set_param(blk, 'latency', '0'); catch; end
try set_param(blk, 'precision', 'Full'); catch; end
try set_param(blk, 'arith_type', 'Unsigned'); catch; end
try set_param(blk, 'n_bits', '16'); catch; end
try set_param(blk, 'bin_pt', '0'); catch; end
try set_param(blk, 'align_bp', 'on'); catch; end
try set_param(blk, 'overflow', '[]'); catch; end
try set_param(blk, 'quantization', '[]'); catch; end
try set_param(blk, 'XmcBlockStatus', '1'); catch; end
try set_param(blk, 'SD', '{''logical_function''=>''Int'',''inputs''=>''Int'',''en''=>''Int'',''latency''=>''Int'',''precision''=>''Int'',''arith_type''=>''Int'',''n_bits''=>''Int'',''bin_pt''=>''Int'',''sysgen_root''=>''String'',''sim_engine''=>''Int'',''xinports''=>''DoubleVector'',''xoutports''=>''DoubleVector'',''block_type''=>''String''}'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Logical_config'); catch; end

% --- Instanciar Logical6 ---
blk = [caminho_sub, '/Logical6'];
add_block('hdlBasic/Logical', blk, 'Position', [790, 222, 830, 253]);
try set_param(blk, 'logical_function', 'NAND'); catch; end
try set_param(blk, 'inputs', '2'); catch; end
try set_param(blk, 'en', 'off'); catch; end
try set_param(blk, 'latency', '0'); catch; end
try set_param(blk, 'precision', 'Full'); catch; end
try set_param(blk, 'arith_type', 'Unsigned'); catch; end
try set_param(blk, 'n_bits', '1'); catch; end
try set_param(blk, 'bin_pt', '0'); catch; end
try set_param(blk, 'align_bp', 'on'); catch; end
try set_param(blk, 'overflow', '[]'); catch; end
try set_param(blk, 'quantization', '[]'); catch; end
try set_param(blk, 'XmcBlockStatus', '1'); catch; end
try set_param(blk, 'SD', '{''logical_function''=>''Int'',''inputs''=>''Int'',''en''=>''Int'',''latency''=>''Int'',''precision''=>''Int'',''arith_type''=>''Int'',''n_bits''=>''Int'',''bin_pt''=>''Int'',''sysgen_root''=>''String'',''sim_engine''=>''Int'',''xinports''=>''DoubleVector'',''xoutports''=>''DoubleVector'',''block_type''=>''String''}'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Logical_config'); catch; end

% --- Instanciar Real-Imag to Complex ---
blk = [caminho_sub, '/Real-Imag to Complex'];
add_block('built-in/RealImagToComplex', blk, 'Position', [1540, 73, 1570, 102]);

% --- Instanciar Real-Imag to Complex1 ---
blk = [caminho_sub, '/Real-Imag to Complex1'];
add_block('built-in/RealImagToComplex', blk, 'Position', [2280, 63, 2310, 92]);

% --- Instanciar Real-Imag to Complex2 ---
blk = [caminho_sub, '/Real-Imag to Complex2'];
add_block('built-in/RealImagToComplex', blk, 'Position', [3170, 503, 3200, 532]);

% --- Instanciar Reinterpret1 ---
blk = [caminho_sub, '/Reinterpret1'];
add_block('hdlBasic/Reinterpret', blk, 'Position', [2135, 39, 2190, 71]);
try set_param(blk, 'force_arith_type', 'on'); catch; end
try set_param(blk, 'arith_type', 'Signed  (2''s comp)'); catch; end
try set_param(blk, 'force_bin_pt', 'on'); catch; end
try set_param(blk, 'bin_pt', '15'); catch; end
try set_param(blk, 'XmcBlockStatus', '1'); catch; end
try set_param(blk, 'SD', '{''force_arith_type''=>''Bool'',''arith_type''=>''Int'',''force_bin_pt''=>''Bool'',''bin_pt''=>''Int'',''xinports''=>''DoubleVector'',''xoutports''=>''DoubleVector'',''block_type''=>''String''}'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Reinterpret_config'); catch; end

% --- Instanciar Reinterpret2 ---
blk = [caminho_sub, '/Reinterpret2'];
add_block('hdlBasic/Reinterpret', blk, 'Position', [1395, 49, 1450, 81]);
try set_param(blk, 'force_arith_type', 'on'); catch; end
try set_param(blk, 'arith_type', 'Signed  (2''s comp)'); catch; end
try set_param(blk, 'force_bin_pt', 'on'); catch; end
try set_param(blk, 'bin_pt', '15'); catch; end
try set_param(blk, 'XmcBlockStatus', '1'); catch; end
try set_param(blk, 'SD', '{''force_arith_type''=>''Bool'',''arith_type''=>''Int'',''force_bin_pt''=>''Bool'',''bin_pt''=>''Int'',''xinports''=>''DoubleVector'',''xoutports''=>''DoubleVector'',''block_type''=>''String''}'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Reinterpret_config'); catch; end

% --- Instanciar Reinterpret3 ---
blk = [caminho_sub, '/Reinterpret3'];
add_block('hdlBasic/Reinterpret', blk, 'Position', [1395, 104, 1450, 136]);
try set_param(blk, 'force_arith_type', 'on'); catch; end
try set_param(blk, 'arith_type', 'Signed  (2''s comp)'); catch; end
try set_param(blk, 'force_bin_pt', 'on'); catch; end
try set_param(blk, 'bin_pt', '15'); catch; end
try set_param(blk, 'XmcBlockStatus', '1'); catch; end
try set_param(blk, 'SD', '{''force_arith_type''=>''Bool'',''arith_type''=>''Int'',''force_bin_pt''=>''Bool'',''bin_pt''=>''Int'',''xinports''=>''DoubleVector'',''xoutports''=>''DoubleVector'',''block_type''=>''String''}'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Reinterpret_config'); catch; end

% --- Instanciar Reinterpret4 ---
blk = [caminho_sub, '/Reinterpret4'];
add_block('hdlBasic/Reinterpret', blk, 'Position', [2135, 94, 2190, 126]);
try set_param(blk, 'force_arith_type', 'on'); catch; end
try set_param(blk, 'arith_type', 'Signed  (2''s comp)'); catch; end
try set_param(blk, 'force_bin_pt', 'on'); catch; end
try set_param(blk, 'bin_pt', '15'); catch; end
try set_param(blk, 'XmcBlockStatus', '1'); catch; end
try set_param(blk, 'SD', '{''force_arith_type''=>''Bool'',''arith_type''=>''Int'',''force_bin_pt''=>''Bool'',''bin_pt''=>''Int'',''xinports''=>''DoubleVector'',''xoutports''=>''DoubleVector'',''block_type''=>''String''}'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Reinterpret_config'); catch; end

% --- Instanciar Reinterpret5 ---
blk = [caminho_sub, '/Reinterpret5'];
add_block('hdlBasic/Reinterpret', blk, 'Position', [3025, 479, 3080, 511]);
try set_param(blk, 'force_arith_type', 'on'); catch; end
try set_param(blk, 'arith_type', 'Signed  (2''s comp)'); catch; end
try set_param(blk, 'force_bin_pt', 'on'); catch; end
try set_param(blk, 'bin_pt', '15'); catch; end
try set_param(blk, 'XmcBlockStatus', '1'); catch; end
try set_param(blk, 'SD', '{''force_arith_type''=>''Bool'',''arith_type''=>''Int'',''force_bin_pt''=>''Bool'',''bin_pt''=>''Int'',''xinports''=>''DoubleVector'',''xoutports''=>''DoubleVector'',''block_type''=>''String''}'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Reinterpret_config'); catch; end

% --- Instanciar Reinterpret6 ---
blk = [caminho_sub, '/Reinterpret6'];
add_block('hdlBasic/Reinterpret', blk, 'Position', [3025, 534, 3080, 566]);
try set_param(blk, 'force_arith_type', 'on'); catch; end
try set_param(blk, 'arith_type', 'Signed  (2''s comp)'); catch; end
try set_param(blk, 'force_bin_pt', 'on'); catch; end
try set_param(blk, 'bin_pt', '15'); catch; end
try set_param(blk, 'XmcBlockStatus', '1'); catch; end
try set_param(blk, 'SD', '{''force_arith_type''=>''Bool'',''arith_type''=>''Int'',''force_bin_pt''=>''Bool'',''bin_pt''=>''Int'',''xinports''=>''DoubleVector'',''xoutports''=>''DoubleVector'',''block_type''=>''String''}'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Reinterpret_config'); catch; end

% --- Instanciar Slice_Imag ---
blk = [caminho_sub, '/Slice_Imag'];
add_block('hdlBasic/Slice', blk, 'Position', [1340, 105, 1380, 135]);
try set_param(blk, 'nbits', '16'); catch; end
try set_param(blk, 'boolean_output', 'off'); catch; end
try set_param(blk, 'mode', 'Upper Bit Location + Width'); catch; end
try set_param(blk, 'bit1', '0'); catch; end
try set_param(blk, 'base1', 'MSB of Input'); catch; end
try set_param(blk, 'bit0', '0'); catch; end
try set_param(blk, 'base0', 'LSB of Input'); catch; end
try set_param(blk, 'XmcBlockStatus', '1'); catch; end
try set_param(blk, 'SD', '{''nbits''=>''Int'',''boolean_output''=>''Int'',''mode''=>''Int'',''bit1''=>''Int'',''base1''=>''Int'',''bit0''=>''Int'',''base0''=>''Int'',''sysgen_root''=>''String'',''sim_engine''=>''Int'',''xinports''=>''DoubleVector'',''xoutports''=>''DoubleVector'',''block_type''=>''String''}'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Slice_config'); catch; end

% --- Instanciar Slice_Imag1 ---
blk = [caminho_sub, '/Slice_Imag1'];
add_block('hdlBasic/Slice', blk, 'Position', [2080, 95, 2120, 125]);
try set_param(blk, 'nbits', '16'); catch; end
try set_param(blk, 'boolean_output', 'off'); catch; end
try set_param(blk, 'mode', 'Upper Bit Location + Width'); catch; end
try set_param(blk, 'bit1', '0'); catch; end
try set_param(blk, 'base1', 'MSB of Input'); catch; end
try set_param(blk, 'bit0', '0'); catch; end
try set_param(blk, 'base0', 'LSB of Input'); catch; end
try set_param(blk, 'XmcBlockStatus', '1'); catch; end
try set_param(blk, 'SD', '{''nbits''=>''Int'',''boolean_output''=>''Int'',''mode''=>''Int'',''bit1''=>''Int'',''base1''=>''Int'',''bit0''=>''Int'',''base0''=>''Int'',''sysgen_root''=>''String'',''sim_engine''=>''Int'',''xinports''=>''DoubleVector'',''xoutports''=>''DoubleVector'',''block_type''=>''String''}'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Slice_config'); catch; end

% --- Instanciar Slice_Imag2 ---
blk = [caminho_sub, '/Slice_Imag2'];
add_block('hdlBasic/Slice', blk, 'Position', [2970, 535, 3010, 565]);
try set_param(blk, 'nbits', '16'); catch; end
try set_param(blk, 'boolean_output', 'off'); catch; end
try set_param(blk, 'mode', 'Upper Bit Location + Width'); catch; end
try set_param(blk, 'bit1', '0'); catch; end
try set_param(blk, 'base1', 'MSB of Input'); catch; end
try set_param(blk, 'bit0', '0'); catch; end
try set_param(blk, 'base0', 'LSB of Input'); catch; end
try set_param(blk, 'XmcBlockStatus', '1'); catch; end
try set_param(blk, 'SD', '{''nbits''=>''Int'',''boolean_output''=>''Int'',''mode''=>''Int'',''bit1''=>''Int'',''base1''=>''Int'',''bit0''=>''Int'',''base0''=>''Int'',''sysgen_root''=>''String'',''sim_engine''=>''Int'',''xinports''=>''DoubleVector'',''xoutports''=>''DoubleVector'',''block_type''=>''String''}'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Slice_config'); catch; end

% --- Instanciar Slice_Real ---
blk = [caminho_sub, '/Slice_Real'];
add_block('hdlBasic/Slice', blk, 'Position', [1340, 50, 1380, 80]);
try set_param(blk, 'nbits', '16'); catch; end
try set_param(blk, 'boolean_output', 'off'); catch; end
try set_param(blk, 'mode', 'Lower Bit Location + Width'); catch; end
try set_param(blk, 'bit1', '0'); catch; end
try set_param(blk, 'base1', 'MSB of Input'); catch; end
try set_param(blk, 'bit0', '0'); catch; end
try set_param(blk, 'base0', 'LSB of Input'); catch; end
try set_param(blk, 'XmcBlockStatus', '1'); catch; end
try set_param(blk, 'SD', '{''nbits''=>''Int'',''boolean_output''=>''Int'',''mode''=>''Int'',''bit1''=>''Int'',''base1''=>''Int'',''bit0''=>''Int'',''base0''=>''Int'',''sysgen_root''=>''String'',''sim_engine''=>''Int'',''xinports''=>''DoubleVector'',''xoutports''=>''DoubleVector'',''block_type''=>''String''}'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Slice_config'); catch; end

% --- Instanciar Slice_Real1 ---
blk = [caminho_sub, '/Slice_Real1'];
add_block('hdlBasic/Slice', blk, 'Position', [2080, 40, 2120, 70]);
try set_param(blk, 'nbits', '16'); catch; end
try set_param(blk, 'boolean_output', 'off'); catch; end
try set_param(blk, 'mode', 'Lower Bit Location + Width'); catch; end
try set_param(blk, 'bit1', '0'); catch; end
try set_param(blk, 'base1', 'MSB of Input'); catch; end
try set_param(blk, 'bit0', '0'); catch; end
try set_param(blk, 'base0', 'LSB of Input'); catch; end
try set_param(blk, 'XmcBlockStatus', '1'); catch; end
try set_param(blk, 'SD', '{''nbits''=>''Int'',''boolean_output''=>''Int'',''mode''=>''Int'',''bit1''=>''Int'',''base1''=>''Int'',''bit0''=>''Int'',''base0''=>''Int'',''sysgen_root''=>''String'',''sim_engine''=>''Int'',''xinports''=>''DoubleVector'',''xoutports''=>''DoubleVector'',''block_type''=>''String''}'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Slice_config'); catch; end

% --- Instanciar Slice_Real2 ---
blk = [caminho_sub, '/Slice_Real2'];
add_block('hdlBasic/Slice', blk, 'Position', [2970, 480, 3010, 510]);
try set_param(blk, 'nbits', '16'); catch; end
try set_param(blk, 'boolean_output', 'off'); catch; end
try set_param(blk, 'mode', 'Lower Bit Location + Width'); catch; end
try set_param(blk, 'bit1', '0'); catch; end
try set_param(blk, 'base1', 'MSB of Input'); catch; end
try set_param(blk, 'bit0', '0'); catch; end
try set_param(blk, 'base0', 'LSB of Input'); catch; end
try set_param(blk, 'XmcBlockStatus', '1'); catch; end
try set_param(blk, 'SD', '{''nbits''=>''Int'',''boolean_output''=>''Int'',''mode''=>''Int'',''bit1''=>''Int'',''base1''=>''Int'',''bit0''=>''Int'',''base0''=>''Int'',''sysgen_root''=>''String'',''sim_engine''=>''Int'',''xinports''=>''DoubleVector'',''xoutports''=>''DoubleVector'',''block_type''=>''String''}'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Slice_config'); catch; end

% --- Instanciar buf_rd_out ---
blk = [caminho_sub, '/buf_rd_out'];
add_block('built-in/SubSystem', blk, 'Position', [2660, -19, 2815, 509]);

pause(2);

% BANK READ OUT

caminho_sub = [novo_modelo, '/OTFS_Tx/Mem_DD/buf_rd_out'];
 
% --- Instanciar bank_rd_sel ---
blk = [caminho_sub, '/bank_rd_sel'];
add_block('built-in/Inport', blk, 'Position', [-85, 38, -55, 52]);
set_param(blk, 'Port', '1');

% --- Instanciar data_in0 ---
blk = [caminho_sub, '/data_in0'];
add_block('built-in/Inport', blk, 'Position', [180, 1243, 210, 1257]);
set_param(blk, 'Port', '2');

% --- Instanciar data_in1 ---
blk = [caminho_sub, '/data_in1'];
add_block('built-in/Inport', blk, 'Position', [180, 1088, 210, 1102]);
set_param(blk, 'Port', '3');

% --- Instanciar data_in2 ---
blk = [caminho_sub, '/data_in2'];
add_block('built-in/Inport', blk, 'Position', [180, 933, 210, 947]);
set_param(blk, 'Port', '4');

% --- Instanciar data_in3 ---
blk = [caminho_sub, '/data_in3'];
add_block('built-in/Inport', blk, 'Position', [180, 778, 210, 792]);
set_param(blk, 'Port', '5');

% --- Instanciar data_in4 ---
blk = [caminho_sub, '/data_in4'];
add_block('built-in/Inport', blk, 'Position', [180, 623, 210, 637]);
set_param(blk, 'Port', '6');

% --- Instanciar data_in5 ---
blk = [caminho_sub, '/data_in5'];
add_block('built-in/Inport', blk, 'Position', [180, 468, 210, 482]);
set_param(blk, 'Port', '7');

% --- Instanciar data_in6 ---
blk = [caminho_sub, '/data_in6'];
add_block('built-in/Inport', blk, 'Position', [180, 313, 210, 327]);
set_param(blk, 'Port', '8');

% --- Instanciar data_in7 ---
blk = [caminho_sub, '/data_in7'];
add_block('built-in/Inport', blk, 'Position', [180, 158, 210, 172]);
set_param(blk, 'Port', '9');

% --- Instanciar data_in0_buf ---
blk = [caminho_sub, '/data_in0_buf'];
add_block('built-in/Inport', blk, 'Position', [180, 1208, 210, 1222]);
set_param(blk, 'Port', '10');

% --- Instanciar data_in1_buf ---
blk = [caminho_sub, '/data_in1_buf'];
add_block('built-in/Inport', blk, 'Position', [180, 1053, 210, 1067]);
set_param(blk, 'Port', '11');

% --- Instanciar data_in2_buf ---
blk = [caminho_sub, '/data_in2_buf'];
add_block('built-in/Inport', blk, 'Position', [180, 898, 210, 912]);
set_param(blk, 'Port', '12');

% --- Instanciar data_in3_buf ---
blk = [caminho_sub, '/data_in3_buf'];
add_block('built-in/Inport', blk, 'Position', [180, 743, 210, 757]);
set_param(blk, 'Port', '13');

% --- Instanciar data_in4_buf ---
blk = [caminho_sub, '/data_in4_buf'];
add_block('built-in/Inport', blk, 'Position', [180, 588, 210, 602]);
set_param(blk, 'Port', '14');

% --- Instanciar data_in5_buf ---
blk = [caminho_sub, '/data_in5_buf'];
add_block('built-in/Inport', blk, 'Position', [180, 433, 210, 447]);
set_param(blk, 'Port', '15');

% --- Instanciar data_in6_buf ---
blk = [caminho_sub, '/data_in6_buf'];
add_block('built-in/Inport', blk, 'Position', [180, 278, 210, 292]);
set_param(blk, 'Port', '16');

% --- Instanciar data_in7_buf ---
blk = [caminho_sub, '/data_in7_buf'];
add_block('built-in/Inport', blk, 'Position', [180, 123, 210, 137]);
set_param(blk, 'Port', '17');

% --- Instanciar Delay ---
blk = [caminho_sub, '/Delay'];
add_block('hdlBasic/Delay', blk, 'Position', [-15, 34, 15, 56]);
try set_param(blk, 'rst', 'off'); catch; end
try set_param(blk, 'en', 'off'); catch; end
try set_param(blk, 'latency', '1'); catch; end
try set_param(blk, 'reg_retiming', 'off'); catch; end
try set_param(blk, 'XmcBlockStatus', '1'); catch; end
try set_param(blk, 'SD', '{''rst''=>''Int'',''en''=>''Int'',''latency''=>''Int'',''reg_retiming''=>''Int'',''xinports''=>''DoubleVector'',''xoutports''=>''DoubleVector'',''block_type''=>''String''}'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Delay_config'); catch; end

% --- Instanciar Gateway Out10 ---
blk = [caminho_sub, '/Gateway Out10'];
add_block('hdlBasic/Gateway Out', blk, 'Position', [445, 1350, 465, 1380]);
set_param(blk, 'Orientation', 'down');
try set_param(blk, 'inherit_from_input', 'on'); catch; end
try set_param(blk, 'bool_to_boolean', 'off'); catch; end
try set_param(blk, 'hdl_port', 'off'); catch; end
try set_param(blk, 'rows', '1'); catch; end
try set_param(blk, 'columns', '1'); catch; end
try set_param(blk, 'UseAsDAC', 'off'); catch; end
try set_param(blk, 'DACChannel', '''1'''); catch; end
try set_param(blk, 'interface', 'None'); catch; end
try set_param(blk, 'automatic_assignment', 'on'); catch; end
try set_param(blk, 'address_offset', 'hex2dec(''00'')'); catch; end
try set_param(blk, 'intf_name', ''''''); catch; end
try set_param(blk, 'intf_description', ''''''); catch; end
try set_param(blk, 'timing_constraint', 'None'); catch; end
try set_param(blk, 'locs_specified', 'off'); catch; end
try set_param(blk, 'LOCs', '{}'); catch; end
try set_param(blk, 'io_standard', '{}'); catch; end
try set_param(blk, 'sginterface', ''); catch; end
try set_param(blk, 'XmcBlockStatus', '1'); catch; end
try set_param(blk, 'SD', '{''inherit_from_input''=>''Int'',''bool_to_boolean''=>''Int'',''hdl_port''=>''Int'',''rows''=>''Int'',''columns''=>''Int'',''UseAsDAC''=>''Int'',''DACChannel''=>''String'',''interface''=>''Int'',''automatic_assignment''=>''Int'',''address_offset''=>''Int'',''intf_name''=>''String'',''intf_description''=>''String'',''timing_constraint''=>''Int'',''locs_specified''=>''Int'',''LOCs''=>''StringVector'',''io_standard''=>''StringVector'',''sginterface''=>''String'',''xinports''=>''DoubleVector'',''xoutports''=>''DoubleVector'',''block_type''=>''String''}'); catch; end
try set_param(blk, 'maskContainerNames', 'group4'); catch; end
try set_param(blk, 'block_config', 'sysgen:gateway_out_config'); catch; end
try set_param(blk, 'block_width_w', '590'); catch; end
try set_param(blk, 'block_height_w', '620'); catch; end
try set_param(blk, 'block_width', '620'); catch; end
try set_param(blk, 'block_height', '750'); catch; end

% --- Instanciar Gateway Out11 ---
blk = [caminho_sub, '/Gateway Out11'];
add_block('hdlBasic/Gateway Out', blk, 'Position', [585, 1520, 615, 1540]);
try set_param(blk, 'inherit_from_input', 'off'); catch; end
try set_param(blk, 'bool_to_boolean', 'off'); catch; end
try set_param(blk, 'hdl_port', 'off'); catch; end
try set_param(blk, 'rows', '1'); catch; end
try set_param(blk, 'columns', '1'); catch; end
try set_param(blk, 'UseAsDAC', 'off'); catch; end
try set_param(blk, 'DACChannel', '''1'''); catch; end
try set_param(blk, 'interface', 'None'); catch; end
try set_param(blk, 'automatic_assignment', 'on'); catch; end
try set_param(blk, 'address_offset', 'hex2dec(''00'')'); catch; end
try set_param(blk, 'intf_name', ''''''); catch; end
try set_param(blk, 'intf_description', ''''''); catch; end
try set_param(blk, 'timing_constraint', 'None'); catch; end
try set_param(blk, 'locs_specified', 'off'); catch; end
try set_param(blk, 'LOCs', '{}'); catch; end
try set_param(blk, 'io_standard', '{}'); catch; end
try set_param(blk, 'sginterface', ''); catch; end
try set_param(blk, 'XmcBlockStatus', '1'); catch; end
try set_param(blk, 'SD', '{''inherit_from_input''=>''Int'',''bool_to_boolean''=>''Int'',''hdl_port''=>''Int'',''rows''=>''Int'',''columns''=>''Int'',''UseAsDAC''=>''Int'',''DACChannel''=>''String'',''interface''=>''Int'',''automatic_assignment''=>''Int'',''address_offset''=>''Int'',''intf_name''=>''String'',''intf_description''=>''String'',''timing_constraint''=>''Int'',''locs_specified''=>''Int'',''LOCs''=>''StringVector'',''io_standard''=>''StringVector'',''sginterface''=>''String'',''xinports''=>''DoubleVector'',''xoutports''=>''DoubleVector'',''block_type''=>''String''}'); catch; end
try set_param(blk, 'maskContainerNames', 'group4'); catch; end
try set_param(blk, 'block_config', 'sysgen:gateway_out_config'); catch; end
try set_param(blk, 'block_width_w', '590'); catch; end
try set_param(blk, 'block_height_w', '620'); catch; end
try set_param(blk, 'block_width', '620'); catch; end
try set_param(blk, 'block_height', '750'); catch; end

% --- Instanciar Gateway Out12 ---
blk = [caminho_sub, '/Gateway Out12'];
add_block('hdlBasic/Gateway Out', blk, 'Position', [585, 1465, 615, 1485]);
try set_param(blk, 'inherit_from_input', 'off'); catch; end
try set_param(blk, 'bool_to_boolean', 'off'); catch; end
try set_param(blk, 'hdl_port', 'off'); catch; end
try set_param(blk, 'rows', '1'); catch; end
try set_param(blk, 'columns', '1'); catch; end
try set_param(blk, 'UseAsDAC', 'off'); catch; end
try set_param(blk, 'DACChannel', '''1'''); catch; end
try set_param(blk, 'interface', 'None'); catch; end
try set_param(blk, 'automatic_assignment', 'on'); catch; end
try set_param(blk, 'address_offset', 'hex2dec(''00'')'); catch; end
try set_param(blk, 'intf_name', ''''''); catch; end
try set_param(blk, 'intf_description', ''''''); catch; end
try set_param(blk, 'timing_constraint', 'None'); catch; end
try set_param(blk, 'locs_specified', 'off'); catch; end
try set_param(blk, 'LOCs', '{}'); catch; end
try set_param(blk, 'io_standard', '{}'); catch; end
try set_param(blk, 'sginterface', ''); catch; end
try set_param(blk, 'XmcBlockStatus', '1'); catch; end
try set_param(blk, 'SD', '{''inherit_from_input''=>''Int'',''bool_to_boolean''=>''Int'',''hdl_port''=>''Int'',''rows''=>''Int'',''columns''=>''Int'',''UseAsDAC''=>''Int'',''DACChannel''=>''String'',''interface''=>''Int'',''automatic_assignment''=>''Int'',''address_offset''=>''Int'',''intf_name''=>''String'',''intf_description''=>''String'',''timing_constraint''=>''Int'',''locs_specified''=>''Int'',''LOCs''=>''StringVector'',''io_standard''=>''StringVector'',''sginterface''=>''String'',''xinports''=>''DoubleVector'',''xoutports''=>''DoubleVector'',''block_type''=>''String''}'); catch; end
try set_param(blk, 'maskContainerNames', 'group4'); catch; end
try set_param(blk, 'block_config', 'sysgen:gateway_out_config'); catch; end
try set_param(blk, 'block_width_w', '590'); catch; end
try set_param(blk, 'block_height_w', '620'); catch; end
try set_param(blk, 'block_width', '620'); catch; end
try set_param(blk, 'block_height', '750'); catch; end

% --- Instanciar Gateway Out8 ---
blk = [caminho_sub, '/Gateway Out8'];
add_block('hdlBasic/Gateway Out', blk, 'Position', [500, 1350, 520, 1380]);
set_param(blk, 'Orientation', 'down');
try set_param(blk, 'inherit_from_input', 'on'); catch; end
try set_param(blk, 'bool_to_boolean', 'off'); catch; end
try set_param(blk, 'hdl_port', 'off'); catch; end
try set_param(blk, 'rows', '1'); catch; end
try set_param(blk, 'columns', '1'); catch; end
try set_param(blk, 'UseAsDAC', 'off'); catch; end
try set_param(blk, 'DACChannel', '''1'''); catch; end
try set_param(blk, 'interface', 'None'); catch; end
try set_param(blk, 'automatic_assignment', 'on'); catch; end
try set_param(blk, 'address_offset', 'hex2dec(''00'')'); catch; end
try set_param(blk, 'intf_name', ''''''); catch; end
try set_param(blk, 'intf_description', ''''''); catch; end
try set_param(blk, 'timing_constraint', 'None'); catch; end
try set_param(blk, 'locs_specified', 'off'); catch; end
try set_param(blk, 'LOCs', '{}'); catch; end
try set_param(blk, 'io_standard', '{}'); catch; end
try set_param(blk, 'sginterface', ''); catch; end
try set_param(blk, 'XmcBlockStatus', '1'); catch; end
try set_param(blk, 'SD', '{''inherit_from_input''=>''Int'',''bool_to_boolean''=>''Int'',''hdl_port''=>''Int'',''rows''=>''Int'',''columns''=>''Int'',''UseAsDAC''=>''Int'',''DACChannel''=>''String'',''interface''=>''Int'',''automatic_assignment''=>''Int'',''address_offset''=>''Int'',''intf_name''=>''String'',''intf_description''=>''String'',''timing_constraint''=>''Int'',''locs_specified''=>''Int'',''LOCs''=>''StringVector'',''io_standard''=>''StringVector'',''sginterface''=>''String'',''xinports''=>''DoubleVector'',''xoutports''=>''DoubleVector'',''block_type''=>''String''}'); catch; end
try set_param(blk, 'maskContainerNames', 'group4'); catch; end
try set_param(blk, 'block_config', 'sysgen:gateway_out_config'); catch; end
try set_param(blk, 'block_width_w', '590'); catch; end
try set_param(blk, 'block_height_w', '620'); catch; end
try set_param(blk, 'block_width', '620'); catch; end
try set_param(blk, 'block_height', '750'); catch; end

% --- Instanciar Logical5 ---
blk = [caminho_sub, '/Logical5'];
add_block('hdlBasic/Logical', blk, 'Position', [80, 22, 135, 53]);
try set_param(blk, 'logical_function', 'NAND'); catch; end
try set_param(blk, 'inputs', '2'); catch; end
try set_param(blk, 'en', 'off'); catch; end
try set_param(blk, 'latency', '0'); catch; end
try set_param(blk, 'precision', 'Full'); catch; end
try set_param(blk, 'arith_type', 'Unsigned'); catch; end
try set_param(blk, 'n_bits', '16'); catch; end
try set_param(blk, 'bin_pt', '0'); catch; end
try set_param(blk, 'align_bp', 'on'); catch; end
try set_param(blk, 'overflow', '[]'); catch; end
try set_param(blk, 'quantization', '[]'); catch; end
try set_param(blk, 'XmcBlockStatus', '1'); catch; end
try set_param(blk, 'SD', '{''logical_function''=>''Int'',''inputs''=>''Int'',''en''=>''Int'',''latency''=>''Int'',''precision''=>''Int'',''arith_type''=>''Int'',''n_bits''=>''Int'',''bin_pt''=>''Int'',''sysgen_root''=>''String'',''sim_engine''=>''Int'',''xinports''=>''DoubleVector'',''xoutports''=>''DoubleVector'',''block_type''=>''String''}'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Logical_config'); catch; end

% --- Instanciar Mux ---
blk = [caminho_sub, '/Mux'];
add_block('hdlBasic/Mux', blk, 'Position', [330, 1165, 385, 1265]);
try set_param(blk, 'inputs', '2'); catch; end
try set_param(blk, 'en', 'off'); catch; end
try set_param(blk, 'latency', '0'); catch; end
try set_param(blk, 'precision', 'Full'); catch; end
try set_param(blk, 'arith_type', 'Unsigned'); catch; end
try set_param(blk, 'n_bits', '16'); catch; end
try set_param(blk, 'bin_pt', '14'); catch; end
try set_param(blk, 'quantization', 'Truncate'); catch; end
try set_param(blk, 'overflow', 'Wrap'); catch; end
try set_param(blk, 'XmcBlockStatus', '1'); catch; end
try set_param(blk, 'SD', '{''inputs''=>''Int'',''en''=>''Int'',''latency''=>''Int'',''precision''=>''Int'',''arith_type''=>''Int'',''n_bits''=>''Int'',''bin_pt''=>''Int'',''quantization''=>''Int'',''overflow''=>''Int'',''period''=>''Double'',''sysgen_root''=>''String'',''sim_engine''=>''Int'',''xinports''=>''DoubleVector'',''xoutports''=>''DoubleVector'',''block_type''=>''String''}'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Mux_config'); catch; end

% --- Instanciar Mux1 ---
blk = [caminho_sub, '/Mux1'];
add_block('hdlBasic/Mux', blk, 'Position', [330, 1010, 385, 1110]);
try set_param(blk, 'inputs', '2'); catch; end
try set_param(blk, 'en', 'off'); catch; end
try set_param(blk, 'latency', '0'); catch; end
try set_param(blk, 'precision', 'Full'); catch; end
try set_param(blk, 'arith_type', 'Unsigned'); catch; end
try set_param(blk, 'n_bits', '16'); catch; end
try set_param(blk, 'bin_pt', '14'); catch; end
try set_param(blk, 'quantization', 'Truncate'); catch; end
try set_param(blk, 'overflow', 'Wrap'); catch; end
try set_param(blk, 'XmcBlockStatus', '1'); catch; end
try set_param(blk, 'SD', '{''inputs''=>''Int'',''en''=>''Int'',''latency''=>''Int'',''precision''=>''Int'',''arith_type''=>''Int'',''n_bits''=>''Int'',''bin_pt''=>''Int'',''quantization''=>''Int'',''overflow''=>''Int'',''period''=>''Double'',''sysgen_root''=>''String'',''sim_engine''=>''Int'',''xinports''=>''DoubleVector'',''xoutports''=>''DoubleVector'',''block_type''=>''String''}'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Mux_config'); catch; end

% --- Instanciar Mux2 ---
blk = [caminho_sub, '/Mux2'];
add_block('hdlBasic/Mux', blk, 'Position', [320, 855, 375, 955]);
try set_param(blk, 'inputs', '2'); catch; end
try set_param(blk, 'en', 'off'); catch; end
try set_param(blk, 'latency', '0'); catch; end
try set_param(blk, 'precision', 'Full'); catch; end
try set_param(blk, 'arith_type', 'Unsigned'); catch; end
try set_param(blk, 'n_bits', '16'); catch; end
try set_param(blk, 'bin_pt', '14'); catch; end
try set_param(blk, 'quantization', 'Truncate'); catch; end
try set_param(blk, 'overflow', 'Wrap'); catch; end
try set_param(blk, 'XmcBlockStatus', '1'); catch; end
try set_param(blk, 'SD', '{''inputs''=>''Int'',''en''=>''Int'',''latency''=>''Int'',''precision''=>''Int'',''arith_type''=>''Int'',''n_bits''=>''Int'',''bin_pt''=>''Int'',''quantization''=>''Int'',''overflow''=>''Int'',''period''=>''Double'',''sysgen_root''=>''String'',''sim_engine''=>''Int'',''xinports''=>''DoubleVector'',''xoutports''=>''DoubleVector'',''block_type''=>''String''}'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Mux_config'); catch; end

% --- Instanciar Mux3 ---
blk = [caminho_sub, '/Mux3'];
add_block('hdlBasic/Mux', blk, 'Position', [320, 700, 375, 800]);
try set_param(blk, 'inputs', '2'); catch; end
try set_param(blk, 'en', 'off'); catch; end
try set_param(blk, 'latency', '0'); catch; end
try set_param(blk, 'precision', 'Full'); catch; end
try set_param(blk, 'arith_type', 'Unsigned'); catch; end
try set_param(blk, 'n_bits', '16'); catch; end
try set_param(blk, 'bin_pt', '14'); catch; end
try set_param(blk, 'quantization', 'Truncate'); catch; end
try set_param(blk, 'overflow', 'Wrap'); catch; end
try set_param(blk, 'XmcBlockStatus', '1'); catch; end
try set_param(blk, 'SD', '{''inputs''=>''Int'',''en''=>''Int'',''latency''=>''Int'',''precision''=>''Int'',''arith_type''=>''Int'',''n_bits''=>''Int'',''bin_pt''=>''Int'',''quantization''=>''Int'',''overflow''=>''Int'',''period''=>''Double'',''sysgen_root''=>''String'',''sim_engine''=>''Int'',''xinports''=>''DoubleVector'',''xoutports''=>''DoubleVector'',''block_type''=>''String''}'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Mux_config'); catch; end

% --- Instanciar Mux4 ---
blk = [caminho_sub, '/Mux4'];
add_block('hdlBasic/Mux', blk, 'Position', [320, 545, 375, 645]);
try set_param(blk, 'inputs', '2'); catch; end
try set_param(blk, 'en', 'off'); catch; end
try set_param(blk, 'latency', '0'); catch; end
try set_param(blk, 'precision', 'Full'); catch; end
try set_param(blk, 'arith_type', 'Unsigned'); catch; end
try set_param(blk, 'n_bits', '16'); catch; end
try set_param(blk, 'bin_pt', '14'); catch; end
try set_param(blk, 'quantization', 'Truncate'); catch; end
try set_param(blk, 'overflow', 'Wrap'); catch; end
try set_param(blk, 'XmcBlockStatus', '1'); catch; end
try set_param(blk, 'SD', '{''inputs''=>''Int'',''en''=>''Int'',''latency''=>''Int'',''precision''=>''Int'',''arith_type''=>''Int'',''n_bits''=>''Int'',''bin_pt''=>''Int'',''quantization''=>''Int'',''overflow''=>''Int'',''period''=>''Double'',''sysgen_root''=>''String'',''sim_engine''=>''Int'',''xinports''=>''DoubleVector'',''xoutports''=>''DoubleVector'',''block_type''=>''String''}'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Mux_config'); catch; end

% --- Instanciar Mux5 ---
blk = [caminho_sub, '/Mux5'];
add_block('hdlBasic/Mux', blk, 'Position', [320, 390, 375, 490]);
try set_param(blk, 'inputs', '2'); catch; end
try set_param(blk, 'en', 'off'); catch; end
try set_param(blk, 'latency', '0'); catch; end
try set_param(blk, 'precision', 'Full'); catch; end
try set_param(blk, 'arith_type', 'Unsigned'); catch; end
try set_param(blk, 'n_bits', '16'); catch; end
try set_param(blk, 'bin_pt', '14'); catch; end
try set_param(blk, 'quantization', 'Truncate'); catch; end
try set_param(blk, 'overflow', 'Wrap'); catch; end
try set_param(blk, 'XmcBlockStatus', '1'); catch; end
try set_param(blk, 'SD', '{''inputs''=>''Int'',''en''=>''Int'',''latency''=>''Int'',''precision''=>''Int'',''arith_type''=>''Int'',''n_bits''=>''Int'',''bin_pt''=>''Int'',''quantization''=>''Int'',''overflow''=>''Int'',''period''=>''Double'',''sysgen_root''=>''String'',''sim_engine''=>''Int'',''xinports''=>''DoubleVector'',''xoutports''=>''DoubleVector'',''block_type''=>''String''}'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Mux_config'); catch; end

% --- Instanciar Mux6 ---
blk = [caminho_sub, '/Mux6'];
add_block('hdlBasic/Mux', blk, 'Position', [320, 235, 375, 335]);
try set_param(blk, 'inputs', '2'); catch; end
try set_param(blk, 'en', 'off'); catch; end
try set_param(blk, 'latency', '0'); catch; end
try set_param(blk, 'precision', 'Full'); catch; end
try set_param(blk, 'arith_type', 'Unsigned'); catch; end
try set_param(blk, 'n_bits', '16'); catch; end
try set_param(blk, 'bin_pt', '14'); catch; end
try set_param(blk, 'quantization', 'Truncate'); catch; end
try set_param(blk, 'overflow', 'Wrap'); catch; end
try set_param(blk, 'XmcBlockStatus', '1'); catch; end
try set_param(blk, 'SD', '{''inputs''=>''Int'',''en''=>''Int'',''latency''=>''Int'',''precision''=>''Int'',''arith_type''=>''Int'',''n_bits''=>''Int'',''bin_pt''=>''Int'',''quantization''=>''Int'',''overflow''=>''Int'',''period''=>''Double'',''sysgen_root''=>''String'',''sim_engine''=>''Int'',''xinports''=>''DoubleVector'',''xoutports''=>''DoubleVector'',''block_type''=>''String''}'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Mux_config'); catch; end

% --- Instanciar Mux7 ---
blk = [caminho_sub, '/Mux7'];
add_block('hdlBasic/Mux', blk, 'Position', [320, 80, 375, 180]);
try set_param(blk, 'inputs', '2'); catch; end
try set_param(blk, 'en', 'off'); catch; end
try set_param(blk, 'latency', '0'); catch; end
try set_param(blk, 'precision', 'Full'); catch; end
try set_param(blk, 'arith_type', 'Unsigned'); catch; end
try set_param(blk, 'n_bits', '16'); catch; end
try set_param(blk, 'bin_pt', '14'); catch; end
try set_param(blk, 'quantization', 'Truncate'); catch; end
try set_param(blk, 'overflow', 'Wrap'); catch; end
try set_param(blk, 'XmcBlockStatus', '1'); catch; end
try set_param(blk, 'SD', '{''inputs''=>''Int'',''en''=>''Int'',''latency''=>''Int'',''precision''=>''Int'',''arith_type''=>''Int'',''n_bits''=>''Int'',''bin_pt''=>''Int'',''quantization''=>''Int'',''overflow''=>''Int'',''period''=>''Double'',''sysgen_root''=>''String'',''sim_engine''=>''Int'',''xinports''=>''DoubleVector'',''xoutports''=>''DoubleVector'',''block_type''=>''String''}'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Mux_config'); catch; end

% --- Instanciar Real-Imag to Complex2 ---
blk = [caminho_sub, '/Real-Imag to Complex2'];
add_block('built-in/RealImagToComplex', blk, 'Position', [645, 1483, 675, 1512]);

% --- Instanciar Reinterpret5 ---
blk = [caminho_sub, '/Reinterpret5'];
add_block('hdlBasic/Reinterpret', blk, 'Position', [500, 1459, 555, 1491]);
try set_param(blk, 'force_arith_type', 'on'); catch; end
try set_param(blk, 'arith_type', 'Signed  (2''s comp)'); catch; end
try set_param(blk, 'force_bin_pt', 'on'); catch; end
try set_param(blk, 'bin_pt', '15'); catch; end
try set_param(blk, 'XmcBlockStatus', '1'); catch; end
try set_param(blk, 'SD', '{''force_arith_type''=>''Bool'',''arith_type''=>''Int'',''force_bin_pt''=>''Bool'',''bin_pt''=>''Int'',''xinports''=>''DoubleVector'',''xoutports''=>''DoubleVector'',''block_type''=>''String''}'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Reinterpret_config'); catch; end

% --- Instanciar Reinterpret6 ---
blk = [caminho_sub, '/Reinterpret6'];
add_block('hdlBasic/Reinterpret', blk, 'Position', [500, 1514, 555, 1546]);
try set_param(blk, 'force_arith_type', 'on'); catch; end
try set_param(blk, 'arith_type', 'Signed  (2''s comp)'); catch; end
try set_param(blk, 'force_bin_pt', 'on'); catch; end
try set_param(blk, 'bin_pt', '15'); catch; end
try set_param(blk, 'XmcBlockStatus', '1'); catch; end
try set_param(blk, 'SD', '{''force_arith_type''=>''Bool'',''arith_type''=>''Int'',''force_bin_pt''=>''Bool'',''bin_pt''=>''Int'',''xinports''=>''DoubleVector'',''xoutports''=>''DoubleVector'',''block_type''=>''String''}'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Reinterpret_config'); catch; end

% --- Instanciar Slice_Imag2 ---
blk = [caminho_sub, '/Slice_Imag2'];
add_block('hdlBasic/Slice', blk, 'Position', [445, 1515, 485, 1545]);
try set_param(blk, 'nbits', '16'); catch; end
try set_param(blk, 'boolean_output', 'off'); catch; end
try set_param(blk, 'mode', 'Upper Bit Location + Width'); catch; end
try set_param(blk, 'bit1', '0'); catch; end
try set_param(blk, 'base1', 'MSB of Input'); catch; end
try set_param(blk, 'bit0', '0'); catch; end
try set_param(blk, 'base0', 'LSB of Input'); catch; end
try set_param(blk, 'XmcBlockStatus', '1'); catch; end
try set_param(blk, 'SD', '{''nbits''=>''Int'',''boolean_output''=>''Int'',''mode''=>''Int'',''bit1''=>''Int'',''base1''=>''Int'',''bit0''=>''Int'',''base0''=>''Int'',''sysgen_root''=>''String'',''sim_engine''=>''Int'',''xinports''=>''DoubleVector'',''xoutports''=>''DoubleVector'',''block_type''=>''String''}'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Slice_config'); catch; end

% --- Instanciar Slice_Real2 ---
blk = [caminho_sub, '/Slice_Real2'];
add_block('hdlBasic/Slice', blk, 'Position', [445, 1460, 485, 1490]);
try set_param(blk, 'nbits', '16'); catch; end
try set_param(blk, 'boolean_output', 'off'); catch; end
try set_param(blk, 'mode', 'Lower Bit Location + Width'); catch; end
try set_param(blk, 'bit1', '0'); catch; end
try set_param(blk, 'base1', 'MSB of Input'); catch; end
try set_param(blk, 'bit0', '0'); catch; end
try set_param(blk, 'base0', 'LSB of Input'); catch; end
try set_param(blk, 'XmcBlockStatus', '1'); catch; end
try set_param(blk, 'SD', '{''nbits''=>''Int'',''boolean_output''=>''Int'',''mode''=>''Int'',''bit1''=>''Int'',''base1''=>''Int'',''bit0''=>''Int'',''base0''=>''Int'',''sysgen_root''=>''String'',''sim_engine''=>''Int'',''xinports''=>''DoubleVector'',''xoutports''=>''DoubleVector'',''block_type''=>''String''}'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Slice_config'); catch; end


% --- Instanciar buf_sel_mux ---
blk = [caminho_sub, '/buf_sel_mux'];
add_block('hdlBasic/Gateway Out', blk, 'Position', [320, 30, 350, 50]);
try set_param(blk, 'inherit_from_input', 'off'); catch; end
try set_param(blk, 'bool_to_boolean', 'off'); catch; end
try set_param(blk, 'hdl_port', 'off'); catch; end
try set_param(blk, 'rows', '1'); catch; end
try set_param(blk, 'columns', '1'); catch; end
try set_param(blk, 'UseAsDAC', 'off'); catch; end
try set_param(blk, 'DACChannel', '''1'''); catch; end
try set_param(blk, 'interface', 'None'); catch; end
try set_param(blk, 'automatic_assignment', 'on'); catch; end
try set_param(blk, 'address_offset', 'hex2dec(''00'')'); catch; end
try set_param(blk, 'intf_name', ''''''); catch; end
try set_param(blk, 'intf_description', ''''''); catch; end
try set_param(blk, 'timing_constraint', 'None'); catch; end
try set_param(blk, 'locs_specified', 'off'); catch; end
try set_param(blk, 'LOCs', '{}'); catch; end
try set_param(blk, 'io_standard', '{}'); catch; end
try set_param(blk, 'sginterface', ''); catch; end
try set_param(blk, 'XmcBlockStatus', '1'); catch; end
try set_param(blk, 'SD', '{''inherit_from_input''=>''Int'',''bool_to_boolean''=>''Int'',''hdl_port''=>''Int'',''rows''=>''Int'',''columns''=>''Int'',''UseAsDAC''=>''Int'',''DACChannel''=>''String'',''interface''=>''Int'',''automatic_assignment''=>''Int'',''address_offset''=>''Int'',''intf_name''=>''String'',''intf_description''=>''String'',''timing_constraint''=>''Int'',''locs_specified''=>''Int'',''LOCs''=>''StringVector'',''io_standard''=>''StringVector'',''sginterface''=>''String'',''xinports''=>''DoubleVector'',''xoutports''=>''DoubleVector'',''block_type''=>''String''}'); catch; end
try set_param(blk, 'maskContainerNames', 'group4'); catch; end
try set_param(blk, 'block_config', 'sysgen:gateway_out_config'); catch; end
try set_param(blk, 'block_width_w', '590'); catch; end
try set_param(blk, 'block_height_w', '620'); catch; end
try set_param(blk, 'block_width', '620'); catch; end
try set_param(blk, 'block_height', '750'); catch; end

% --- Instanciar data_out7 ---
blk = [caminho_sub, '/data_out7'];
add_block('built-in/Outport', blk, 'Position', [510, 123, 540, 137]);
set_param(blk, 'Port', '1');

% --- Instanciar data_out6 ---
blk = [caminho_sub, '/data_out6'];
add_block('built-in/Outport', blk, 'Position', [510, 278, 540, 292]);
set_param(blk, 'Port', '2');

% --- Instanciar data_out5 ---
blk = [caminho_sub, '/data_out5'];
add_block('built-in/Outport', blk, 'Position', [510, 433, 540, 447]);
set_param(blk, 'Port', '3');

% --- Instanciar data_out4 ---
blk = [caminho_sub, '/data_out4'];
add_block('built-in/Outport', blk, 'Position', [510, 588, 540, 602]);
set_param(blk, 'Port', '4');

% --- Instanciar data_out3 ---
blk = [caminho_sub, '/data_out3'];
add_block('built-in/Outport', blk, 'Position', [510, 743, 540, 757]);
set_param(blk, 'Port', '5');

% --- Instanciar data_out2 ---
blk = [caminho_sub, '/data_out2'];
add_block('built-in/Outport', blk, 'Position', [510, 898, 540, 912]);
set_param(blk, 'Port', '6');

% --- Instanciar data_out1 ---
blk = [caminho_sub, '/data_out1'];
add_block('built-in/Outport', blk, 'Position', [510, 1053, 540, 1067]);
set_param(blk, 'Port', '7');

% --- Instanciar data_out0 ---
blk = [caminho_sub, '/data_out0'];
add_block('built-in/Outport', blk, 'Position', [515, 1208, 545, 1222]);
set_param(blk, 'Port', '8');

 % lines
add_line(caminho_sub, 'Reinterpret6/1', 'Gateway Out11/1', 'autorouting', 'on');
add_line(caminho_sub, 'Mux1/1', 'Gateway Out10/1', 'autorouting', 'on');
add_line(caminho_sub, 'Mux1/1', 'data_out1/1', 'autorouting', 'on');
add_line(caminho_sub, 'data_in3_buf/1', 'Mux3/2', 'autorouting', 'on');
add_line(caminho_sub, 'data_in2_buf/1', 'Mux2/2', 'autorouting', 'on');
add_line(caminho_sub, 'data_in3/1', 'Mux3/3', 'autorouting', 'on');
add_line(caminho_sub, 'data_in6/1', 'Mux6/3', 'autorouting', 'on');
add_line(caminho_sub, 'data_in7_buf/1', 'Mux7/2', 'autorouting', 'on');
add_line(caminho_sub, 'data_in0_buf/1', 'Mux/2', 'autorouting', 'on');
add_line(caminho_sub, 'Delay/1', 'Logical5/1', 'autorouting', 'on');
add_line(caminho_sub, 'Delay/1', 'Logical5/2', 'autorouting', 'on');
add_line(caminho_sub, 'Mux5/1', 'data_out5/1', 'autorouting', 'on');
add_line(caminho_sub, 'data_in6_buf/1', 'Mux6/2', 'autorouting', 'on');
add_line(caminho_sub, 'data_in1_buf/1', 'Mux1/2', 'autorouting', 'on');
add_line(caminho_sub, 'Slice_Real2/1', 'Reinterpret5/1', 'autorouting', 'on');
add_line(caminho_sub, 'data_in1/1', 'Mux1/3', 'autorouting', 'on');
add_line(caminho_sub, 'Mux3/1', 'data_out3/1', 'autorouting', 'on');
add_line(caminho_sub, 'Gateway Out11/1', 'Real-Imag to Complex2/2', 'autorouting', 'on');
add_line(caminho_sub, 'data_in5/1', 'Mux5/3', 'autorouting', 'on');
add_line(caminho_sub, 'Reinterpret5/1', 'Gateway Out12/1', 'autorouting', 'on');
add_line(caminho_sub, 'Mux4/1', 'data_out4/1', 'autorouting', 'on');
add_line(caminho_sub, 'Mux/1', 'Slice_Real2/1', 'autorouting', 'on');
add_line(caminho_sub, 'Mux/1', 'Slice_Imag2/1', 'autorouting', 'on');
add_line(caminho_sub, 'Mux/1', 'Gateway Out8/1', 'autorouting', 'on');
add_line(caminho_sub, 'Mux/1', 'data_out0/1', 'autorouting', 'on');
add_line(caminho_sub, 'Mux2/1', 'data_out2/1', 'autorouting', 'on');
add_line(caminho_sub, 'Slice_Imag2/1', 'Reinterpret6/1', 'autorouting', 'on');
add_line(caminho_sub, 'Mux7/1', 'data_out7/1', 'autorouting', 'on');
add_line(caminho_sub, 'data_in7/1', 'Mux7/3', 'autorouting', 'on');
add_line(caminho_sub, 'data_in4/1', 'Mux4/3', 'autorouting', 'on');
add_line(caminho_sub, 'data_in2/1', 'Mux2/3', 'autorouting', 'on');
add_line(caminho_sub, 'bank_rd_sel/1', 'Delay/1', 'autorouting', 'on');
add_line(caminho_sub, 'data_in0/1', 'Mux/3', 'autorouting', 'on');
add_line(caminho_sub, 'Mux6/1', 'data_out6/1', 'autorouting', 'on');
add_line(caminho_sub, 'data_in5_buf/1', 'Mux5/2', 'autorouting', 'on');
add_line(caminho_sub, 'Logical5/1', 'Mux7/1', 'autorouting', 'on');
add_line(caminho_sub, 'Logical5/1', 'Mux6/1', 'autorouting', 'on');
add_line(caminho_sub, 'Logical5/1', 'Mux5/1', 'autorouting', 'on');
add_line(caminho_sub, 'Logical5/1', 'Mux4/1', 'autorouting', 'on');
add_line(caminho_sub, 'Logical5/1', 'Mux3/1', 'autorouting', 'on');
add_line(caminho_sub, 'Logical5/1', 'Mux2/1', 'autorouting', 'on');
add_line(caminho_sub, 'Logical5/1', 'Mux1/1', 'autorouting', 'on');
add_line(caminho_sub, 'Logical5/1', 'Mux/1', 'autorouting', 'on');
add_line(caminho_sub, 'Logical5/1', 'buf_sel_mux/1', 'autorouting', 'on');
add_line(caminho_sub, 'data_in4_buf/1', 'Mux4/2', 'autorouting', 'on');
add_line(caminho_sub, 'Gateway Out12/1', 'Real-Imag to Complex2/1', 'autorouting', 'on');

pause(2);

% Mem DD
caminho_sub = [novo_modelo, '/OTFS_Tx/Mem_DD'];

% --- Instanciar mem0_re_out ---
blk = [caminho_sub, '/mem0_re_out'];
add_block('hdlBasic/Gateway Out', blk, 'Position', [3110, 485, 3140, 505]);
try set_param(blk, 'inherit_from_input', 'off'); catch; end
try set_param(blk, 'bool_to_boolean', 'off'); catch; end
try set_param(blk, 'hdl_port', 'off'); catch; end
try set_param(blk, 'rows', '1'); catch; end
try set_param(blk, 'columns', '1'); catch; end
try set_param(blk, 'UseAsDAC', 'off'); catch; end
try set_param(blk, 'DACChannel', '''1'''); catch; end
try set_param(blk, 'interface', 'None'); catch; end
try set_param(blk, 'automatic_assignment', 'on'); catch; end
try set_param(blk, 'address_offset', 'hex2dec(''00'')'); catch; end
try set_param(blk, 'intf_name', ''''''); catch; end
try set_param(blk, 'intf_description', ''''''); catch; end
try set_param(blk, 'timing_constraint', 'None'); catch; end
try set_param(blk, 'locs_specified', 'off'); catch; end
try set_param(blk, 'LOCs', '{}'); catch; end
try set_param(blk, 'io_standard', '{}'); catch; end
try set_param(blk, 'sginterface', ''); catch; end
try set_param(blk, 'XmcBlockStatus', '1'); catch; end
try set_param(blk, 'SD', '{''inherit_from_input''=>''Int'',''bool_to_boolean''=>''Int'',''hdl_port''=>''Int'',''rows''=>''Int'',''columns''=>''Int'',''UseAsDAC''=>''Int'',''DACChannel''=>''String'',''interface''=>''Int'',''automatic_assignment''=>''Int'',''address_offset''=>''Int'',''intf_name''=>''String'',''intf_description''=>''String'',''timing_constraint''=>''Int'',''locs_specified''=>''Int'',''LOCs''=>''StringVector'',''io_standard''=>''StringVector'',''sginterface''=>''String'',''xinports''=>''DoubleVector'',''xoutports''=>''DoubleVector'',''block_type''=>''String''}'); catch; end
try set_param(blk, 'maskContainerNames', 'group4'); catch; end
try set_param(blk, 'block_config', 'sysgen:gateway_out_config'); catch; end
try set_param(blk, 'block_width_w', '590'); catch; end
try set_param(blk, 'block_height_w', '620'); catch; end
try set_param(blk, 'block_width', '620'); catch; end
try set_param(blk, 'block_height', '750'); catch; end

% --- Instanciar mem2_rd_en ---
blk = [caminho_sub, '/mem2_rd_en'];
add_block('hdlBasic/Gateway Out', blk, 'Position', [1765, 390, 1785, 425]);
set_param(blk, 'Orientation', 'down');
try set_param(blk, 'inherit_from_input', 'off'); catch; end
try set_param(blk, 'bool_to_boolean', 'off'); catch; end
try set_param(blk, 'hdl_port', 'off'); catch; end
try set_param(blk, 'rows', '1'); catch; end
try set_param(blk, 'columns', '1'); catch; end
try set_param(blk, 'UseAsDAC', 'off'); catch; end
try set_param(blk, 'DACChannel', '''1'''); catch; end
try set_param(blk, 'interface', 'None'); catch; end
try set_param(blk, 'automatic_assignment', 'on'); catch; end
try set_param(blk, 'address_offset', 'hex2dec(''00'')'); catch; end
try set_param(blk, 'intf_name', ''''''); catch; end
try set_param(blk, 'intf_description', ''''''); catch; end
try set_param(blk, 'timing_constraint', 'None'); catch; end
try set_param(blk, 'locs_specified', 'off'); catch; end
try set_param(blk, 'LOCs', '{}'); catch; end
try set_param(blk, 'io_standard', '{}'); catch; end
try set_param(blk, 'sginterface', ''); catch; end
try set_param(blk, 'XmcBlockStatus', '1'); catch; end
try set_param(blk, 'SD', '{''inherit_from_input''=>''Int'',''bool_to_boolean''=>''Int'',''hdl_port''=>''Int'',''rows''=>''Int'',''columns''=>''Int'',''UseAsDAC''=>''Int'',''DACChannel''=>''String'',''interface''=>''Int'',''automatic_assignment''=>''Int'',''address_offset''=>''Int'',''intf_name''=>''String'',''intf_description''=>''String'',''timing_constraint''=>''Int'',''locs_specified''=>''Int'',''LOCs''=>''StringVector'',''io_standard''=>''StringVector'',''sginterface''=>''String'',''xinports''=>''DoubleVector'',''xoutports''=>''DoubleVector'',''block_type''=>''String''}'); catch; end
try set_param(blk, 'maskContainerNames', 'group4'); catch; end
try set_param(blk, 'block_config', 'sysgen:gateway_out_config'); catch; end
try set_param(blk, 'block_width_w', '590'); catch; end
try set_param(blk, 'block_height_w', '620'); catch; end
try set_param(blk, 'block_width', '620'); catch; end
try set_param(blk, 'block_height', '750'); catch; end

% --- Instanciar mem2_re_out ---
blk = [caminho_sub, '/mem2_re_out'];
add_block('hdlBasic/Gateway Out', blk, 'Position', [2220, 45, 2250, 65]);
try set_param(blk, 'inherit_from_input', 'off'); catch; end
try set_param(blk, 'bool_to_boolean', 'off'); catch; end
try set_param(blk, 'hdl_port', 'off'); catch; end
try set_param(blk, 'rows', '1'); catch; end
try set_param(blk, 'columns', '1'); catch; end
try set_param(blk, 'UseAsDAC', 'off'); catch; end
try set_param(blk, 'DACChannel', '''1'''); catch; end
try set_param(blk, 'interface', 'None'); catch; end
try set_param(blk, 'automatic_assignment', 'on'); catch; end
try set_param(blk, 'address_offset', 'hex2dec(''00'')'); catch; end
try set_param(blk, 'intf_name', ''''''); catch; end
try set_param(blk, 'intf_description', ''''''); catch; end
try set_param(blk, 'timing_constraint', 'None'); catch; end
try set_param(blk, 'locs_specified', 'off'); catch; end
try set_param(blk, 'LOCs', '{}'); catch; end
try set_param(blk, 'io_standard', '{}'); catch; end
try set_param(blk, 'sginterface', ''); catch; end
try set_param(blk, 'XmcBlockStatus', '1'); catch; end
try set_param(blk, 'SD', '{''inherit_from_input''=>''Int'',''bool_to_boolean''=>''Int'',''hdl_port''=>''Int'',''rows''=>''Int'',''columns''=>''Int'',''UseAsDAC''=>''Int'',''DACChannel''=>''String'',''interface''=>''Int'',''automatic_assignment''=>''Int'',''address_offset''=>''Int'',''intf_name''=>''String'',''intf_description''=>''String'',''timing_constraint''=>''Int'',''locs_specified''=>''Int'',''LOCs''=>''StringVector'',''io_standard''=>''StringVector'',''sginterface''=>''String'',''xinports''=>''DoubleVector'',''xoutports''=>''DoubleVector'',''block_type''=>''String''}'); catch; end
try set_param(blk, 'maskContainerNames', 'group4'); catch; end
try set_param(blk, 'block_config', 'sysgen:gateway_out_config'); catch; end
try set_param(blk, 'block_width_w', '590'); catch; end
try set_param(blk, 'block_height_w', '620'); catch; end
try set_param(blk, 'block_width', '620'); catch; end
try set_param(blk, 'block_height', '750'); catch; end

% --- Instanciar mem2_wr_en ---
blk = [caminho_sub, '/mem2_wr_en'];
add_block('hdlBasic/Gateway Out', blk, 'Position', [1815, -265, 1835, -205]);
set_param(blk, 'Orientation', 'up');
try set_param(blk, 'inherit_from_input', 'off'); catch; end
try set_param(blk, 'bool_to_boolean', 'off'); catch; end
try set_param(blk, 'hdl_port', 'off'); catch; end
try set_param(blk, 'rows', '1'); catch; end
try set_param(blk, 'columns', '1'); catch; end
try set_param(blk, 'UseAsDAC', 'off'); catch; end
try set_param(blk, 'DACChannel', '''1'''); catch; end
try set_param(blk, 'interface', 'None'); catch; end
try set_param(blk, 'automatic_assignment', 'on'); catch; end
try set_param(blk, 'address_offset', 'hex2dec(''00'')'); catch; end
try set_param(blk, 'intf_name', ''''''); catch; end
try set_param(blk, 'intf_description', ''''''); catch; end
try set_param(blk, 'timing_constraint', 'None'); catch; end
try set_param(blk, 'locs_specified', 'off'); catch; end
try set_param(blk, 'LOCs', '{}'); catch; end
try set_param(blk, 'io_standard', '{}'); catch; end
try set_param(blk, 'sginterface', ''); catch; end
try set_param(blk, 'XmcBlockStatus', '1'); catch; end
try set_param(blk, 'SD', '{''inherit_from_input''=>''Int'',''bool_to_boolean''=>''Int'',''hdl_port''=>''Int'',''rows''=>''Int'',''columns''=>''Int'',''UseAsDAC''=>''Int'',''DACChannel''=>''String'',''interface''=>''Int'',''automatic_assignment''=>''Int'',''address_offset''=>''Int'',''intf_name''=>''String'',''intf_description''=>''String'',''timing_constraint''=>''Int'',''locs_specified''=>''Int'',''LOCs''=>''StringVector'',''io_standard''=>''StringVector'',''sginterface''=>''String'',''xinports''=>''DoubleVector'',''xoutports''=>''DoubleVector'',''block_type''=>''String''}'); catch; end
try set_param(blk, 'maskContainerNames', 'group4'); catch; end
try set_param(blk, 'block_config', 'sysgen:gateway_out_config'); catch; end
try set_param(blk, 'block_width_w', '590'); catch; end
try set_param(blk, 'block_height_w', '620'); catch; end
try set_param(blk, 'block_width', '620'); catch; end
try set_param(blk, 'block_height', '750'); catch; end

% --- Instanciar mem_re_out ---
blk = [caminho_sub, '/mem_re_out'];
add_block('hdlBasic/Gateway Out', blk, 'Position', [1480, 55, 1510, 75]);
try set_param(blk, 'inherit_from_input', 'off'); catch; end
try set_param(blk, 'bool_to_boolean', 'off'); catch; end
try set_param(blk, 'hdl_port', 'off'); catch; end
try set_param(blk, 'rows', '1'); catch; end
try set_param(blk, 'columns', '1'); catch; end
try set_param(blk, 'UseAsDAC', 'off'); catch; end
try set_param(blk, 'DACChannel', '''1'''); catch; end
try set_param(blk, 'interface', 'None'); catch; end
try set_param(blk, 'automatic_assignment', 'on'); catch; end
try set_param(blk, 'address_offset', 'hex2dec(''00'')'); catch; end
try set_param(blk, 'intf_name', ''''''); catch; end
try set_param(blk, 'intf_description', ''''''); catch; end
try set_param(blk, 'timing_constraint', 'None'); catch; end
try set_param(blk, 'locs_specified', 'off'); catch; end
try set_param(blk, 'LOCs', '{}'); catch; end
try set_param(blk, 'io_standard', '{}'); catch; end
try set_param(blk, 'sginterface', ''); catch; end
try set_param(blk, 'XmcBlockStatus', '1'); catch; end
try set_param(blk, 'SD', '{''inherit_from_input''=>''Int'',''bool_to_boolean''=>''Int'',''hdl_port''=>''Int'',''rows''=>''Int'',''columns''=>''Int'',''UseAsDAC''=>''Int'',''DACChannel''=>''String'',''interface''=>''Int'',''automatic_assignment''=>''Int'',''address_offset''=>''Int'',''intf_name''=>''String'',''intf_description''=>''String'',''timing_constraint''=>''Int'',''locs_specified''=>''Int'',''LOCs''=>''StringVector'',''io_standard''=>''StringVector'',''sginterface''=>''String'',''xinports''=>''DoubleVector'',''xoutports''=>''DoubleVector'',''block_type''=>''String''}'); catch; end
try set_param(blk, 'maskContainerNames', 'group4'); catch; end
try set_param(blk, 'block_config', 'sysgen:gateway_out_config'); catch; end
try set_param(blk, 'block_width_w', '590'); catch; end
try set_param(blk, 'block_height_w', '620'); catch; end
try set_param(blk, 'block_width', '620'); catch; end
try set_param(blk, 'block_height', '750'); catch; end

% --- Instanciar memdt_rd_en ---
blk = [caminho_sub, '/memdt_rd_en'];
add_block('hdlBasic/Gateway Out', blk, 'Position', [982, 335, 1008, 370]);
set_param(blk, 'Orientation', 'down');
try set_param(blk, 'inherit_from_input', 'off'); catch; end
try set_param(blk, 'bool_to_boolean', 'off'); catch; end
try set_param(blk, 'hdl_port', 'off'); catch; end
try set_param(blk, 'rows', '1'); catch; end
try set_param(blk, 'columns', '1'); catch; end
try set_param(blk, 'UseAsDAC', 'off'); catch; end
try set_param(blk, 'DACChannel', '''1'''); catch; end
try set_param(blk, 'interface', 'None'); catch; end
try set_param(blk, 'automatic_assignment', 'on'); catch; end
try set_param(blk, 'address_offset', 'hex2dec(''00'')'); catch; end
try set_param(blk, 'intf_name', ''''''); catch; end
try set_param(blk, 'intf_description', ''''''); catch; end
try set_param(blk, 'timing_constraint', 'None'); catch; end
try set_param(blk, 'locs_specified', 'off'); catch; end
try set_param(blk, 'LOCs', '{}'); catch; end
try set_param(blk, 'io_standard', '{}'); catch; end
try set_param(blk, 'sginterface', ''); catch; end
try set_param(blk, 'XmcBlockStatus', '1'); catch; end
try set_param(blk, 'SD', '{''inherit_from_input''=>''Int'',''bool_to_boolean''=>''Int'',''hdl_port''=>''Int'',''rows''=>''Int'',''columns''=>''Int'',''UseAsDAC''=>''Int'',''DACChannel''=>''String'',''interface''=>''Int'',''automatic_assignment''=>''Int'',''address_offset''=>''Int'',''intf_name''=>''String'',''intf_description''=>''String'',''timing_constraint''=>''Int'',''locs_specified''=>''Int'',''LOCs''=>''StringVector'',''io_standard''=>''StringVector'',''sginterface''=>''String'',''xinports''=>''DoubleVector'',''xoutports''=>''DoubleVector'',''block_type''=>''String''}'); catch; end
try set_param(blk, 'maskContainerNames', 'group4'); catch; end
try set_param(blk, 'block_config', 'sysgen:gateway_out_config'); catch; end
try set_param(blk, 'block_width_w', '590'); catch; end
try set_param(blk, 'block_height_w', '620'); catch; end
try set_param(blk, 'block_width', '620'); catch; end
try set_param(blk, 'block_height', '750'); catch; end

% --- Instanciar memdt_wr_en ---
blk = [caminho_sub, '/memdt_wr_en'];
add_block('hdlBasic/Gateway Out', blk, 'Position', [560, 225, 580, 265]);
set_param(blk, 'Orientation', 'down');
try set_param(blk, 'inherit_from_input', 'off'); catch; end
try set_param(blk, 'bool_to_boolean', 'off'); catch; end
try set_param(blk, 'hdl_port', 'off'); catch; end
try set_param(blk, 'rows', '1'); catch; end
try set_param(blk, 'columns', '1'); catch; end
try set_param(blk, 'UseAsDAC', 'off'); catch; end
try set_param(blk, 'DACChannel', '''1'''); catch; end
try set_param(blk, 'interface', 'None'); catch; end
try set_param(blk, 'automatic_assignment', 'on'); catch; end
try set_param(blk, 'address_offset', 'hex2dec(''00'')'); catch; end
try set_param(blk, 'intf_name', ''''''); catch; end
try set_param(blk, 'intf_description', ''''''); catch; end
try set_param(blk, 'timing_constraint', 'None'); catch; end
try set_param(blk, 'locs_specified', 'off'); catch; end
try set_param(blk, 'LOCs', '{}'); catch; end
try set_param(blk, 'io_standard', '{}'); catch; end
try set_param(blk, 'sginterface', ''); catch; end
try set_param(blk, 'XmcBlockStatus', '1'); catch; end
try set_param(blk, 'SD', '{''inherit_from_input''=>''Int'',''bool_to_boolean''=>''Int'',''hdl_port''=>''Int'',''rows''=>''Int'',''columns''=>''Int'',''UseAsDAC''=>''Int'',''DACChannel''=>''String'',''interface''=>''Int'',''automatic_assignment''=>''Int'',''address_offset''=>''Int'',''intf_name''=>''String'',''intf_description''=>''String'',''timing_constraint''=>''Int'',''locs_specified''=>''Int'',''LOCs''=>''StringVector'',''io_standard''=>''StringVector'',''sginterface''=>''String'',''xinports''=>''DoubleVector'',''xoutports''=>''DoubleVector'',''block_type''=>''String''}'); catch; end
try set_param(blk, 'maskContainerNames', 'group4'); catch; end
try set_param(blk, 'block_config', 'sysgen:gateway_out_config'); catch; end
try set_param(blk, 'block_width_w', '590'); catch; end
try set_param(blk, 'block_height_w', '620'); catch; end
try set_param(blk, 'block_width', '620'); catch; end
try set_param(blk, 'block_height', '750'); catch; end

% --- Instanciar data_out7 ---
blk = [caminho_sub, '/data_out7'];
add_block('built-in/Outport', blk, 'Position', [2870, 13, 2900, 27]);
set_param(blk, 'Port', '1');

% --- Instanciar data_out6 ---
blk = [caminho_sub, '/data_out6'];
add_block('built-in/Outport', blk, 'Position', [2870, 78, 2900, 92]);
set_param(blk, 'Port', '2');

% --- Instanciar data_out5 ---
blk = [caminho_sub, '/data_out5'];
add_block('built-in/Outport', blk, 'Position', [2870, 143, 2900, 157]);
set_param(blk, 'Port', '3');

% --- Instanciar data_out4 ---
blk = [caminho_sub, '/data_out4'];
add_block('built-in/Outport', blk, 'Position', [2870, 208, 2900, 222]);
set_param(blk, 'Port', '4');

% --- Instanciar data_out3 ---
blk = [caminho_sub, '/data_out3'];
add_block('built-in/Outport', blk, 'Position', [2870, 273, 2900, 287]);
set_param(blk, 'Port', '5');

% --- Instanciar data_out2 ---
blk = [caminho_sub, '/data_out2'];
add_block('built-in/Outport', blk, 'Position', [2870, 338, 2900, 352]);
set_param(blk, 'Port', '6');

% --- Instanciar data_out1 ---
blk = [caminho_sub, '/data_out1'];
add_block('built-in/Outport', blk, 'Position', [2870, 403, 2900, 417]);
set_param(blk, 'Port', '7');

% --- Instanciar data_out0 ---
blk = [caminho_sub, '/data_out0'];
add_block('built-in/Outport', blk, 'Position', [2870, 468, 2900, 482]);
set_param(blk, 'Port', '8');

% lines
add_line(caminho_sub, 'Delay1/1', 'Gateway Out/1', 'autorouting', 'on');
add_line(caminho_sub, 'mem2_re_out/1', 'Real-Imag to Complex1/1', 'autorouting', 'on');
add_line(caminho_sub, 'addr_rd/1', 'BRAM2_1/4', 'autorouting', 'on');
add_line(caminho_sub, 'addr_rd/1', 'BRAM2_2/4', 'autorouting', 'on');
add_line(caminho_sub, 'addr_rd/1', 'BRAM2_3/4', 'autorouting', 'on');
add_line(caminho_sub, 'addr_rd/1', 'BRAM2_4/4', 'autorouting', 'on');
add_line(caminho_sub, 'addr_rd/1', 'BRAM2_5/4', 'autorouting', 'on');
add_line(caminho_sub, 'addr_rd/1', 'BRAM2_6/4', 'autorouting', 'on');
add_line(caminho_sub, 'addr_rd/1', 'BRAM2_7/4', 'autorouting', 'on');
add_line(caminho_sub, 'addr_rd/1', 'BRAM2_8/4', 'autorouting', 'on');
add_line(caminho_sub, 'addr_rd/1', 'BRAM2_2_Buffering/4', 'autorouting', 'on');
add_line(caminho_sub, 'addr_rd/1', 'BRAM2_2_Buffering1/4', 'autorouting', 'on');
add_line(caminho_sub, 'addr_rd/1', 'BRAM2_2_Buffering2/4', 'autorouting', 'on');
add_line(caminho_sub, 'addr_rd/1', 'BRAM2_2_Buffering3/4', 'autorouting', 'on');
add_line(caminho_sub, 'addr_rd/1', 'BRAM2_2_Buffering4/4', 'autorouting', 'on');
add_line(caminho_sub, 'addr_rd/1', 'BRAM2_2_Buffering5/4', 'autorouting', 'on');
add_line(caminho_sub, 'addr_rd/1', 'BRAM2_2_Buffering6/4', 'autorouting', 'on');
add_line(caminho_sub, 'addr_rd/1', 'BRAM2_2_Buffering7/4', 'autorouting', 'on');
add_line(caminho_sub, 'reset/1', 'BRAM2_2_Buffering/8', 'autorouting', 'on');
add_line(caminho_sub, 'reset/1', 'BRAM2_2_Buffering1/7', 'autorouting', 'on');
add_line(caminho_sub, 'reset/1', 'BRAM2_2_Buffering1/8', 'autorouting', 'on');
add_line(caminho_sub, 'reset/1', 'BRAM2_2_Buffering2/7', 'autorouting', 'on');
add_line(caminho_sub, 'reset/1', 'BRAM2_2_Buffering2/8', 'autorouting', 'on');
add_line(caminho_sub, 'reset/1', 'BRAM2_2_Buffering3/7', 'autorouting', 'on');
add_line(caminho_sub, 'reset/1', 'BRAM2_2_Buffering3/8', 'autorouting', 'on');
add_line(caminho_sub, 'reset/1', 'BRAM2_2_Buffering4/7', 'autorouting', 'on');
add_line(caminho_sub, 'reset/1', 'BRAM2_2_Buffering4/8', 'autorouting', 'on');
add_line(caminho_sub, 'reset/1', 'BRAM2_2_Buffering5/7', 'autorouting', 'on');
add_line(caminho_sub, 'reset/1', 'BRAM2_2_Buffering5/8', 'autorouting', 'on');
add_line(caminho_sub, 'reset/1', 'BRAM2_2_Buffering6/7', 'autorouting', 'on');
add_line(caminho_sub, 'reset/1', 'BRAM2_2_Buffering6/8', 'autorouting', 'on');
add_line(caminho_sub, 'reset/1', 'BRAM2_2_Buffering7/7', 'autorouting', 'on');
add_line(caminho_sub, 'reset/1', 'BRAM2_2_Buffering7/8', 'autorouting', 'on');
add_line(caminho_sub, 'reset/1', 'BRAM2_2_Buffering/7', 'autorouting', 'on');
add_line(caminho_sub, 'reset/1', 'BRAM2_2/8', 'autorouting', 'on');
add_line(caminho_sub, 'reset/1', 'BRAM2_3/7', 'autorouting', 'on');
add_line(caminho_sub, 'reset/1', 'BRAM2_4/8', 'autorouting', 'on');
add_line(caminho_sub, 'reset/1', 'BRAM2_5/7', 'autorouting', 'on');
add_line(caminho_sub, 'reset/1', 'BRAM2_5/8', 'autorouting', 'on');
add_line(caminho_sub, 'reset/1', 'BRAM2_6/8', 'autorouting', 'on');
add_line(caminho_sub, 'reset/1', 'BRAM2_7/7', 'autorouting', 'on');
add_line(caminho_sub, 'reset/1', 'BRAM2_7/8', 'autorouting', 'on');
add_line(caminho_sub, 'reset/1', 'BRAM2_8/7', 'autorouting', 'on');
add_line(caminho_sub, 'reset/1', 'BRAM2_8/8', 'autorouting', 'on');
add_line(caminho_sub, 'reset/1', 'BRAM2_6/7', 'autorouting', 'on');
add_line(caminho_sub, 'reset/1', 'BRAM2_4/7', 'autorouting', 'on');
add_line(caminho_sub, 'reset/1', 'BRAM2_3/8', 'autorouting', 'on');
add_line(caminho_sub, 'reset/1', 'BRAM2_2/7', 'autorouting', 'on');
add_line(caminho_sub, 'reset/1', 'BRAM2_1/8', 'autorouting', 'on');
add_line(caminho_sub, 'reset/1', 'BRAM2_1/7', 'autorouting', 'on');
add_line(caminho_sub, 'Logical3/1', 'memdt_rd_en/1', 'autorouting', 'on');
add_line(caminho_sub, 'Logical3/1', 'BRAM2_3/9', 'autorouting', 'on');
add_line(caminho_sub, 'Logical3/1', 'BRAM2_6/9', 'autorouting', 'on');
add_line(caminho_sub, 'Logical3/1', 'BRAM2_7/9', 'autorouting', 'on');
add_line(caminho_sub, 'Logical3/1', 'BRAM2_8/9', 'autorouting', 'on');
add_line(caminho_sub, 'Logical3/1', 'BRAM2_5/9', 'autorouting', 'on');
add_line(caminho_sub, 'Logical3/1', 'BRAM2_4/9', 'autorouting', 'on');
add_line(caminho_sub, 'Logical3/1', 'BRAM2_2/9', 'autorouting', 'on');
add_line(caminho_sub, 'Logical3/1', 'BRAM2_1/9', 'autorouting', 'on');
add_line(caminho_sub, 'Slice_Real2/1', 'Reinterpret5/1', 'autorouting', 'on');
add_line(caminho_sub, 'Gateway Out10/1', 'Real-Imag to Complex2/2', 'autorouting', 'on');
add_line(caminho_sub, 'Reinterpret5/1', 'mem0_re_out/1', 'autorouting', 'on');
add_line(caminho_sub, 'Reinterpret6/1', 'Gateway Out10/1', 'autorouting', 'on');
add_line(caminho_sub, 'mem0_re_out/1', 'Real-Imag to Complex2/1', 'autorouting', 'on');
add_line(caminho_sub, 'Slice_Imag2/1', 'Reinterpret6/1', 'autorouting', 'on');
add_line(caminho_sub, 'buf_rd_out/8', 'data_out0/1', 'autorouting', 'on');
add_line(caminho_sub, 'buf_rd_out/8', 'Slice_Real2/1', 'autorouting', 'on');
add_line(caminho_sub, 'buf_rd_out/8', 'Slice_Imag2/1', 'autorouting', 'on');
add_line(caminho_sub, 'bank_rd_sel/1', 'Logical6/2', 'autorouting', 'on');
add_line(caminho_sub, 'bank_rd_sel/1', 'buf_rd_out/1', 'autorouting', 'on');
add_line(caminho_sub, 'bank_rd_sel/1', 'Logical4/2', 'autorouting', 'on');
add_line(caminho_sub, 'bank_rd_sel/1', 'Logical6/1', 'autorouting', 'on');
add_line(caminho_sub, 'bank_rd_sel/1', 'Gateway Out8/1', 'autorouting', 'on');
add_line(caminho_sub, 'BRAM2_7/2', 'buf_rd_out/8', 'autorouting', 'on');
add_line(caminho_sub, 'BRAM2_2_Buffering7/2', 'buf_rd_out/17', 'autorouting', 'on');
add_line(caminho_sub, 'BRAM2_2_Buffering5/2', 'buf_rd_out/15', 'autorouting', 'on');
add_line(caminho_sub, 'BRAM2_6/2', 'buf_rd_out/7', 'autorouting', 'on');
add_line(caminho_sub, 'BRAM2_2_Buffering4/2', 'buf_rd_out/14', 'autorouting', 'on');
add_line(caminho_sub, 'BRAM2_5/2', 'buf_rd_out/6', 'autorouting', 'on');
add_line(caminho_sub, 'BRAM2_4/2', 'buf_rd_out/5', 'autorouting', 'on');
add_line(caminho_sub, 'BRAM2_2_Buffering2/2', 'buf_rd_out/12', 'autorouting', 'on');
add_line(caminho_sub, 'BRAM2_2_Buffering1/2', 'buf_rd_out/11', 'autorouting', 'on');
add_line(caminho_sub, 'buf_rd_out/7', 'data_out1/1', 'autorouting', 'on');
add_line(caminho_sub, 'buf_rd_out/6', 'data_out2/1', 'autorouting', 'on');
add_line(caminho_sub, 'buf_rd_out/5', 'data_out3/1', 'autorouting', 'on');
add_line(caminho_sub, 'buf_rd_out/4', 'data_out4/1', 'autorouting', 'on');
add_line(caminho_sub, 'buf_rd_out/3', 'data_out5/1', 'autorouting', 'on');
add_line(caminho_sub, 'buf_rd_out/2', 'data_out6/1', 'autorouting', 'on');
add_line(caminho_sub, 'buf_rd_out/1', 'data_out7/1', 'autorouting', 'on');
add_line(caminho_sub, 'bank_wr_sel/1', 'Logical2/1', 'autorouting', 'on');
add_line(caminho_sub, 'bank_wr_sel/1', 'Logical1/2', 'autorouting', 'on');
add_line(caminho_sub, 'bank_wr_sel/1', 'Logical2/2', 'autorouting', 'on');
add_line(caminho_sub, 'Logical2/1', 'Logical/2', 'autorouting', 'on');
add_line(caminho_sub, 'global_wr_en/1', 'Logical/1', 'autorouting', 'on');
add_line(caminho_sub, 'global_wr_en/1', 'Logical1/1', 'autorouting', 'on');
add_line(caminho_sub, 'Logical6/1', 'Logical3/2', 'autorouting', 'on');
add_line(caminho_sub, 'Logical4/1', 'mem2_rd_en/1', 'autorouting', 'on');
add_line(caminho_sub, 'Logical4/1', 'BRAM2_2_Buffering6/9', 'autorouting', 'on');
add_line(caminho_sub, 'Logical4/1', 'BRAM2_2_Buffering7/9', 'autorouting', 'on');
add_line(caminho_sub, 'Logical4/1', 'BRAM2_2_Buffering5/9', 'autorouting', 'on');
add_line(caminho_sub, 'Logical4/1', 'BRAM2_2_Buffering4/9', 'autorouting', 'on');
add_line(caminho_sub, 'Logical4/1', 'BRAM2_2_Buffering3/9', 'autorouting', 'on');
add_line(caminho_sub, 'Logical4/1', 'BRAM2_2_Buffering2/9', 'autorouting', 'on');
add_line(caminho_sub, 'Logical4/1', 'BRAM2_2_Buffering1/9', 'autorouting', 'on');
add_line(caminho_sub, 'Logical4/1', 'BRAM2_2_Buffering/9', 'autorouting', 'on');
add_line(caminho_sub, 'Logical4/1', 'Delay1/1', 'autorouting', 'on');
add_line(caminho_sub, 'global_rd_en/1', 'Logical3/1', 'autorouting', 'on');
add_line(caminho_sub, 'global_rd_en/1', 'Logical4/1', 'autorouting', 'on');
add_line(caminho_sub, 'Logical1/1', 'mem2_wr_en/1', 'autorouting', 'on');
add_line(caminho_sub, 'Logical1/1', 'BRAM2_2_Buffering/3', 'autorouting', 'on');
add_line(caminho_sub, 'Logical1/1', 'BRAM2_2_Buffering1/3', 'autorouting', 'on');
add_line(caminho_sub, 'Logical1/1', 'BRAM2_2_Buffering2/3', 'autorouting', 'on');
add_line(caminho_sub, 'Logical1/1', 'BRAM2_2_Buffering3/3', 'autorouting', 'on');
add_line(caminho_sub, 'Logical1/1', 'BRAM2_2_Buffering4/3', 'autorouting', 'on');
add_line(caminho_sub, 'Logical1/1', 'BRAM2_2_Buffering5/3', 'autorouting', 'on');
add_line(caminho_sub, 'Logical1/1', 'BRAM2_2_Buffering6/3', 'autorouting', 'on');
add_line(caminho_sub, 'Logical1/1', 'BRAM2_2_Buffering7/3', 'autorouting', 'on');
add_line(caminho_sub, 'Logical/1', 'BRAM2_2/3', 'autorouting', 'on');
add_line(caminho_sub, 'Logical/1', 'BRAM2_3/3', 'autorouting', 'on');
add_line(caminho_sub, 'Logical/1', 'BRAM2_4/3', 'autorouting', 'on');
add_line(caminho_sub, 'Logical/1', 'BRAM2_5/3', 'autorouting', 'on');
add_line(caminho_sub, 'Logical/1', 'BRAM2_6/3', 'autorouting', 'on');
add_line(caminho_sub, 'Logical/1', 'BRAM2_7/3', 'autorouting', 'on');
add_line(caminho_sub, 'Logical/1', 'BRAM2_8/3', 'autorouting', 'on');
add_line(caminho_sub, 'Logical/1', 'BRAM2_1/3', 'autorouting', 'on');
add_line(caminho_sub, 'Logical/1', 'memdt_wr_en/1', 'autorouting', 'on');
add_line(caminho_sub, 'Reinterpret4/1', 'Gateway Out1/1', 'autorouting', 'on');
add_line(caminho_sub, 'Slice_Imag1/1', 'Reinterpret4/1', 'autorouting', 'on');
add_line(caminho_sub, 'BRAM2_2_Buffering6/2', 'buf_rd_out/16', 'autorouting', 'on');
add_line(caminho_sub, 'BRAM2_3/2', 'buf_rd_out/4', 'autorouting', 'on');
add_line(caminho_sub, 'Slice_Real/1', 'Reinterpret2/1', 'autorouting', 'on');
add_line(caminho_sub, 'data_in0/1', 'BRAM2_1/2', 'autorouting', 'on');
add_line(caminho_sub, 'data_in0/1', 'BRAM2_2_Buffering/2', 'autorouting', 'on');
add_line(caminho_sub, 'Slice_Imag/1', 'Reinterpret3/1', 'autorouting', 'on');
add_line(caminho_sub, 'Reinterpret3/1', 'Gateway Out5/1', 'autorouting', 'on');
add_line(caminho_sub, 'mem_re_out/1', 'Real-Imag to Complex/1', 'autorouting', 'on');
add_line(caminho_sub, 'Reinterpret2/1', 'mem_re_out/1', 'autorouting', 'on');
add_line(caminho_sub, 'data_in3/1', 'BRAM2_2_Buffering3/2', 'autorouting', 'on');
add_line(caminho_sub, 'data_in3/1', 'BRAM2_4/2', 'autorouting', 'on');
add_line(caminho_sub, 'Reinterpret1/1', 'mem2_re_out/1', 'autorouting', 'on');
add_line(caminho_sub, 'dinb/1', 'BRAM2_1/5', 'autorouting', 'on');
add_line(caminho_sub, 'dinb/1', 'BRAM2_2_Buffering1/5', 'autorouting', 'on');
add_line(caminho_sub, 'dinb/1', 'BRAM2_2_Buffering2/5', 'autorouting', 'on');
add_line(caminho_sub, 'dinb/1', 'BRAM2_2_Buffering3/5', 'autorouting', 'on');
add_line(caminho_sub, 'dinb/1', 'BRAM2_2_Buffering4/5', 'autorouting', 'on');
add_line(caminho_sub, 'dinb/1', 'BRAM2_2_Buffering5/5', 'autorouting', 'on');
add_line(caminho_sub, 'dinb/1', 'BRAM2_2_Buffering6/5', 'autorouting', 'on');
add_line(caminho_sub, 'dinb/1', 'BRAM2_2_Buffering7/5', 'autorouting', 'on');
add_line(caminho_sub, 'dinb/1', 'BRAM2_2_Buffering/5', 'autorouting', 'on');
add_line(caminho_sub, 'dinb/1', 'BRAM2_2/5', 'autorouting', 'on');
add_line(caminho_sub, 'dinb/1', 'BRAM2_3/5', 'autorouting', 'on');
add_line(caminho_sub, 'dinb/1', 'BRAM2_4/5', 'autorouting', 'on');
add_line(caminho_sub, 'dinb/1', 'BRAM2_5/5', 'autorouting', 'on');
add_line(caminho_sub, 'dinb/1', 'BRAM2_6/5', 'autorouting', 'on');
add_line(caminho_sub, 'dinb/1', 'BRAM2_7/5', 'autorouting', 'on');
add_line(caminho_sub, 'dinb/1', 'BRAM2_8/5', 'autorouting', 'on');
add_line(caminho_sub, 'BRAM2_2/2', 'buf_rd_out/3', 'autorouting', 'on');
add_line(caminho_sub, 'Gateway Out1/1', 'Real-Imag to Complex1/2', 'autorouting', 'on');
add_line(caminho_sub, 'BRAM2_2_Buffering/2', 'buf_rd_out/10', 'autorouting', 'on');
add_line(caminho_sub, 'BRAM2_2_Buffering/2', 'Slice_Imag1/1', 'autorouting', 'on');
add_line(caminho_sub, 'BRAM2_2_Buffering/2', 'Slice_Real1/1', 'autorouting', 'on');
add_line(caminho_sub, 'addra/1', 'BRAM2_1/1', 'autorouting', 'on');
add_line(caminho_sub, 'addra/1', 'BRAM2_2/1', 'autorouting', 'on');
add_line(caminho_sub, 'addra/1', 'BRAM2_3/1', 'autorouting', 'on');
add_line(caminho_sub, 'addra/1', 'BRAM2_4/1', 'autorouting', 'on');
add_line(caminho_sub, 'addra/1', 'BRAM2_5/1', 'autorouting', 'on');
add_line(caminho_sub, 'addra/1', 'BRAM2_6/1', 'autorouting', 'on');
add_line(caminho_sub, 'addra/1', 'BRAM2_7/1', 'autorouting', 'on');
add_line(caminho_sub, 'addra/1', 'BRAM2_8/1', 'autorouting', 'on');
add_line(caminho_sub, 'addra/1', 'BRAM2_2_Buffering/1', 'autorouting', 'on');
add_line(caminho_sub, 'addra/1', 'BRAM2_2_Buffering1/1', 'autorouting', 'on');
add_line(caminho_sub, 'addra/1', 'BRAM2_2_Buffering2/1', 'autorouting', 'on');
add_line(caminho_sub, 'addra/1', 'BRAM2_2_Buffering3/1', 'autorouting', 'on');
add_line(caminho_sub, 'addra/1', 'BRAM2_2_Buffering4/1', 'autorouting', 'on');
add_line(caminho_sub, 'addra/1', 'BRAM2_2_Buffering5/1', 'autorouting', 'on');
add_line(caminho_sub, 'addra/1', 'BRAM2_2_Buffering6/1', 'autorouting', 'on');
add_line(caminho_sub, 'addra/1', 'BRAM2_2_Buffering7/1', 'autorouting', 'on');
add_line(caminho_sub, 'data_in5/1', 'BRAM2_6/2', 'autorouting', 'on');
add_line(caminho_sub, 'data_in5/1', 'BRAM2_2_Buffering5/2', 'autorouting', 'on');
add_line(caminho_sub, 'BRAM2_8/2', 'buf_rd_out/9', 'autorouting', 'on');
add_line(caminho_sub, 'web_in/1', 'BRAM2_4/6', 'autorouting', 'on');
add_line(caminho_sub, 'web_in/1', 'BRAM2_5/6', 'autorouting', 'on');
add_line(caminho_sub, 'web_in/1', 'BRAM2_6/6', 'autorouting', 'on');
add_line(caminho_sub, 'web_in/1', 'BRAM2_7/6', 'autorouting', 'on');
add_line(caminho_sub, 'web_in/1', 'BRAM2_8/6', 'autorouting', 'on');
add_line(caminho_sub, 'web_in/1', 'BRAM2_2/6', 'autorouting', 'on');
add_line(caminho_sub, 'web_in/1', 'BRAM2_3/6', 'autorouting', 'on');
add_line(caminho_sub, 'web_in/1', 'BRAM2_1/6', 'autorouting', 'on');
add_line(caminho_sub, 'web_in/1', 'BRAM2_2_Buffering/6', 'autorouting', 'on');
add_line(caminho_sub, 'web_in/1', 'BRAM2_2_Buffering1/6', 'autorouting', 'on');
add_line(caminho_sub, 'web_in/1', 'BRAM2_2_Buffering2/6', 'autorouting', 'on');
add_line(caminho_sub, 'web_in/1', 'BRAM2_2_Buffering3/6', 'autorouting', 'on');
add_line(caminho_sub, 'web_in/1', 'BRAM2_2_Buffering4/6', 'autorouting', 'on');
add_line(caminho_sub, 'web_in/1', 'BRAM2_2_Buffering5/6', 'autorouting', 'on');
add_line(caminho_sub, 'web_in/1', 'BRAM2_2_Buffering6/6', 'autorouting', 'on');
add_line(caminho_sub, 'web_in/1', 'BRAM2_2_Buffering7/6', 'autorouting', 'on');
add_line(caminho_sub, 'BRAM2_1/2', 'Slice_Imag/1', 'autorouting', 'on');
add_line(caminho_sub, 'BRAM2_1/2', 'Slice_Real/1', 'autorouting', 'on');
add_line(caminho_sub, 'BRAM2_1/2', 'buf_rd_out/2', 'autorouting', 'on');
add_line(caminho_sub, 'Slice_Real1/1', 'Reinterpret1/1', 'autorouting', 'on');
add_line(caminho_sub, 'data_in2/1', 'BRAM2_3/2', 'autorouting', 'on');
add_line(caminho_sub, 'data_in2/1', 'BRAM2_2_Buffering2/2', 'autorouting', 'on');
add_line(caminho_sub, 'data_in7/1', 'BRAM2_2_Buffering7/2', 'autorouting', 'on');
add_line(caminho_sub, 'data_in7/1', 'BRAM2_8/2', 'autorouting', 'on');
add_line(caminho_sub, 'Gateway Out5/1', 'Real-Imag to Complex/2', 'autorouting', 'on');
add_line(caminho_sub, 'data_in1/1', 'BRAM2_2/2', 'autorouting', 'on');
add_line(caminho_sub, 'data_in1/1', 'BRAM2_2_Buffering1/2', 'autorouting', 'on');
add_line(caminho_sub, 'data_in6/1', 'BRAM2_2_Buffering6/2', 'autorouting', 'on');
add_line(caminho_sub, 'data_in6/1', 'BRAM2_7/2', 'autorouting', 'on');
add_line(caminho_sub, 'BRAM2_2_Buffering3/2', 'buf_rd_out/13', 'autorouting', 'on');
add_line(caminho_sub, 'data_in4/1', 'BRAM2_2_Buffering4/2', 'autorouting', 'on');
add_line(caminho_sub, 'data_in4/1', 'BRAM2_5/2', 'autorouting', 'on');

pause(2);

% DD rd

caminho_sub = [novo_modelo, '/OTFS_Tx/DD_rd'];
set_param(caminho_sub, 'BackgroundColor', 'green');

% --- Instanciar m_tready ---
blk = [caminho_sub, '/m_tready'];
add_block('built-in/Inport', blk, 'Position', [995, 398, 1025, 412]);
set_param(blk, 'Port', '1');

% --- Instanciar reset ---
blk = [caminho_sub, '/reset'];
add_block('built-in/Inport', blk, 'Position', [-100, 198, -70, 212]);
set_param(blk, 'Port', '2');

% --- Instanciar data_in0 ---
blk = [caminho_sub, '/data_in0'];
add_block('built-in/Inport', blk, 'Position', [995, 358, 1025, 372]);
set_param(blk, 'Port', '3');

% --- Instanciar data_in1 ---
blk = [caminho_sub, '/data_in1'];
add_block('built-in/Inport', blk, 'Position', [980, 608, 1010, 622]);
set_param(blk, 'Port', '4');

% --- Instanciar data_in2 ---
blk = [caminho_sub, '/data_in2'];
add_block('built-in/Inport', blk, 'Position', [980, 743, 1010, 757]);
set_param(blk, 'Port', '5');

% --- Instanciar data_in3 ---
blk = [caminho_sub, '/data_in3'];
add_block('built-in/Inport', blk, 'Position', [980, 878, 1010, 892]);
set_param(blk, 'Port', '6');

% --- Instanciar data_in4 ---
blk = [caminho_sub, '/data_in4'];
add_block('built-in/Inport', blk, 'Position', [980, 1013, 1010, 1027]);
set_param(blk, 'Port', '7');

% --- Instanciar data_in5 ---
blk = [caminho_sub, '/data_in5'];
add_block('built-in/Inport', blk, 'Position', [980, 1148, 1010, 1162]);
set_param(blk, 'Port', '8');

% --- Instanciar data_in6 ---
blk = [caminho_sub, '/data_in6'];
add_block('built-in/Inport', blk, 'Position', [980, 1283, 1010, 1297]);
set_param(blk, 'Port', '9');

% --- Instanciar data_in7 ---
blk = [caminho_sub, '/data_in7'];
add_block('built-in/Inport', blk, 'Position', [980, 1393, 1010, 1407]);
set_param(blk, 'Port', '10');

% --- Instanciar can_read ---
blk = [caminho_sub, '/can_read'];
add_block('built-in/Inport', blk, 'Position', [-510, 508, -480, 522]);
set_param(blk, 'Port', '11');

% --- Instanciar AXI FIFO ---
blk = [caminho_sub, '/AXI FIFO'];
add_block('hdlBasic/AXI FIFO', blk, 'Position', [1120, 313, 1210, 387]);
try set_param(blk, 'input_depth_axis', '16'); catch; end
try set_param(blk, 'actual_fifo_depth_label', '18'); catch; end
try set_param(blk, 'enable_tdata', 'on'); catch; end
try set_param(blk, 'enable_tdest', 'off'); catch; end
try set_param(blk, 'enable_tstrb', 'off'); catch; end
try set_param(blk, 'enable_tready', 'on'); catch; end
try set_param(blk, 'enable_tid', 'off'); catch; end
try set_param(blk, 'enable_tuser', 'off'); catch; end
try set_param(blk, 'enable_tkeep', 'off'); catch; end
try set_param(blk, 'enable_tlast', 'on'); catch; end
try set_param(blk, 'has_aresetn', 'on'); catch; end
try set_param(blk, 'enable_data_counts_axis', 'on'); catch; end
try set_param(blk, 'fifo_implementation_type_axis', 'Common Clock Block RAM'); catch; end
try set_param(blk, 'trim_axipin_name', 'on'); catch; end
try set_param(blk, 'xlcconfig', ''); catch; end
try set_param(blk, 'programmable_full_type_axis', 'Full'); catch; end
try set_param(blk, 'full_threshold_assert_value_axis', '0'); catch; end
try set_param(blk, 'programmable_empty_type_axis', 'Empty'); catch; end
try set_param(blk, 'empty_threshold_assert_value_axis', '1022'); catch; end
try set_param(blk, 'underflow_flag_axi', '0'); catch; end
try set_param(blk, 'underflow_sense_axi', 'Active High'); catch; end
try set_param(blk, 'overflow_flag_axi', '0'); catch; end
try set_param(blk, 'overflow_sense_axi', 'Active High'); catch; end
try set_param(blk, 'simulation_type', 'fast_sim'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:AXI_FIFO_config'); catch; end

% --- Instanciar AXI FIFO1 ---
blk = [caminho_sub, '/AXI FIFO1'];
add_block('hdlBasic/AXI FIFO', blk, 'Position', [1120, 548, 1210, 622]);
try set_param(blk, 'input_depth_axis', '16'); catch; end
try set_param(blk, 'actual_fifo_depth_label', '18'); catch; end
try set_param(blk, 'enable_tdata', 'on'); catch; end
try set_param(blk, 'enable_tdest', 'off'); catch; end
try set_param(blk, 'enable_tstrb', 'off'); catch; end
try set_param(blk, 'enable_tready', 'on'); catch; end
try set_param(blk, 'enable_tid', 'off'); catch; end
try set_param(blk, 'enable_tuser', 'off'); catch; end
try set_param(blk, 'enable_tkeep', 'off'); catch; end
try set_param(blk, 'enable_tlast', 'off'); catch; end
try set_param(blk, 'has_aresetn', 'on'); catch; end
try set_param(blk, 'enable_data_counts_axis', 'off'); catch; end
try set_param(blk, 'fifo_implementation_type_axis', 'Common Clock Block RAM'); catch; end
try set_param(blk, 'trim_axipin_name', 'on'); catch; end
try set_param(blk, 'xlcconfig', ''); catch; end
try set_param(blk, 'programmable_full_type_axis', 'Full'); catch; end
try set_param(blk, 'full_threshold_assert_value_axis', '0'); catch; end
try set_param(blk, 'programmable_empty_type_axis', 'Empty'); catch; end
try set_param(blk, 'empty_threshold_assert_value_axis', '1022'); catch; end
try set_param(blk, 'underflow_flag_axi', '0'); catch; end
try set_param(blk, 'underflow_sense_axi', 'Active High'); catch; end
try set_param(blk, 'overflow_flag_axi', '0'); catch; end
try set_param(blk, 'overflow_sense_axi', 'Active High'); catch; end
try set_param(blk, 'simulation_type', 'fast_sim'); catch; end
try set_param(blk, 'block_config', 'sysgen:AXI_FIFO_config'); catch; end

% --- Instanciar AXI FIFO2 ---
blk = [caminho_sub, '/AXI FIFO2'];
add_block('hdlBasic/AXI FIFO', blk, 'Position', [1120, 683, 1210, 757]);
try set_param(blk, 'input_depth_axis', '16'); catch; end
try set_param(blk, 'actual_fifo_depth_label', '18'); catch; end
try set_param(blk, 'enable_tdata', 'on'); catch; end
try set_param(blk, 'enable_tdest', 'off'); catch; end
try set_param(blk, 'enable_tstrb', 'off'); catch; end
try set_param(blk, 'enable_tready', 'on'); catch; end
try set_param(blk, 'enable_tid', 'off'); catch; end
try set_param(blk, 'enable_tuser', 'off'); catch; end
try set_param(blk, 'enable_tkeep', 'off'); catch; end
try set_param(blk, 'enable_tlast', 'off'); catch; end
try set_param(blk, 'has_aresetn', 'on'); catch; end
try set_param(blk, 'enable_data_counts_axis', 'off'); catch; end
try set_param(blk, 'fifo_implementation_type_axis', 'Common Clock Block RAM'); catch; end
try set_param(blk, 'trim_axipin_name', 'on'); catch; end
try set_param(blk, 'xlcconfig', ''); catch; end
try set_param(blk, 'programmable_full_type_axis', 'Full'); catch; end
try set_param(blk, 'full_threshold_assert_value_axis', '0'); catch; end
try set_param(blk, 'programmable_empty_type_axis', 'Empty'); catch; end
try set_param(blk, 'empty_threshold_assert_value_axis', '1022'); catch; end
try set_param(blk, 'underflow_flag_axi', '0'); catch; end
try set_param(blk, 'underflow_sense_axi', 'Active High'); catch; end
try set_param(blk, 'overflow_flag_axi', '0'); catch; end
try set_param(blk, 'overflow_sense_axi', 'Active High'); catch; end
try set_param(blk, 'simulation_type', 'fast_sim'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:AXI_FIFO_config'); catch; end

% --- Instanciar AXI FIFO3 ---
blk = [caminho_sub, '/AXI FIFO3'];
add_block('hdlBasic/AXI FIFO', blk, 'Position', [1120, 818, 1210, 892]);
try set_param(blk, 'input_depth_axis', '16'); catch; end
try set_param(blk, 'actual_fifo_depth_label', '18'); catch; end
try set_param(blk, 'enable_tdata', 'on'); catch; end
try set_param(blk, 'enable_tdest', 'off'); catch; end
try set_param(blk, 'enable_tstrb', 'off'); catch; end
try set_param(blk, 'enable_tready', 'on'); catch; end
try set_param(blk, 'enable_tid', 'off'); catch; end
try set_param(blk, 'enable_tuser', 'off'); catch; end
try set_param(blk, 'enable_tkeep', 'off'); catch; end
try set_param(blk, 'enable_tlast', 'off'); catch; end
try set_param(blk, 'has_aresetn', 'on'); catch; end
try set_param(blk, 'enable_data_counts_axis', 'off'); catch; end
try set_param(blk, 'fifo_implementation_type_axis', 'Common Clock Block RAM'); catch; end
try set_param(blk, 'trim_axipin_name', 'on'); catch; end
try set_param(blk, 'xlcconfig', ''); catch; end
try set_param(blk, 'programmable_full_type_axis', 'Full'); catch; end
try set_param(blk, 'full_threshold_assert_value_axis', '0'); catch; end
try set_param(blk, 'programmable_empty_type_axis', 'Empty'); catch; end
try set_param(blk, 'empty_threshold_assert_value_axis', '1022'); catch; end
try set_param(blk, 'underflow_flag_axi', '0'); catch; end
try set_param(blk, 'underflow_sense_axi', 'Active High'); catch; end
try set_param(blk, 'overflow_flag_axi', '0'); catch; end
try set_param(blk, 'overflow_sense_axi', 'Active High'); catch; end
try set_param(blk, 'simulation_type', 'fast_sim'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:AXI_FIFO_config'); catch; end

% --- Instanciar AXI FIFO4 ---
blk = [caminho_sub, '/AXI FIFO4'];
add_block('hdlBasic/AXI FIFO', blk, 'Position', [1120, 953, 1210, 1027]);
try set_param(blk, 'input_depth_axis', '16'); catch; end
try set_param(blk, 'actual_fifo_depth_label', '18'); catch; end
try set_param(blk, 'enable_tdata', 'on'); catch; end
try set_param(blk, 'enable_tdest', 'off'); catch; end
try set_param(blk, 'enable_tstrb', 'off'); catch; end
try set_param(blk, 'enable_tready', 'on'); catch; end
try set_param(blk, 'enable_tid', 'off'); catch; end
try set_param(blk, 'enable_tuser', 'off'); catch; end
try set_param(blk, 'enable_tkeep', 'off'); catch; end
try set_param(blk, 'enable_tlast', 'off'); catch; end
try set_param(blk, 'has_aresetn', 'on'); catch; end
try set_param(blk, 'enable_data_counts_axis', 'off'); catch; end
try set_param(blk, 'fifo_implementation_type_axis', 'Common Clock Block RAM'); catch; end
try set_param(blk, 'trim_axipin_name', 'on'); catch; end
try set_param(blk, 'xlcconfig', ''); catch; end
try set_param(blk, 'programmable_full_type_axis', 'Full'); catch; end
try set_param(blk, 'full_threshold_assert_value_axis', '0'); catch; end
try set_param(blk, 'programmable_empty_type_axis', 'Empty'); catch; end
try set_param(blk, 'empty_threshold_assert_value_axis', '1022'); catch; end
try set_param(blk, 'underflow_flag_axi', '0'); catch; end
try set_param(blk, 'underflow_sense_axi', 'Active High'); catch; end
try set_param(blk, 'overflow_flag_axi', '0'); catch; end
try set_param(blk, 'overflow_sense_axi', 'Active High'); catch; end
try set_param(blk, 'simulation_type', 'fast_sim'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:AXI_FIFO_config'); catch; end

% --- Instanciar AXI FIFO5 ---
blk = [caminho_sub, '/AXI FIFO5'];
add_block('hdlBasic/AXI FIFO', blk, 'Position', [1120, 1088, 1210, 1162]);
try set_param(blk, 'input_depth_axis', '16'); catch; end
try set_param(blk, 'actual_fifo_depth_label', '18'); catch; end
try set_param(blk, 'enable_tdata', 'on'); catch; end
try set_param(blk, 'enable_tdest', 'off'); catch; end
try set_param(blk, 'enable_tstrb', 'off'); catch; end
try set_param(blk, 'enable_tready', 'on'); catch; end
try set_param(blk, 'enable_tid', 'off'); catch; end
try set_param(blk, 'enable_tuser', 'off'); catch; end
try set_param(blk, 'enable_tkeep', 'off'); catch; end
try set_param(blk, 'enable_tlast', 'off'); catch; end
try set_param(blk, 'has_aresetn', 'on'); catch; end
try set_param(blk, 'enable_data_counts_axis', 'off'); catch; end
try set_param(blk, 'fifo_implementation_type_axis', 'Common Clock Block RAM'); catch; end
try set_param(blk, 'trim_axipin_name', 'on'); catch; end
try set_param(blk, 'xlcconfig', ''); catch; end
try set_param(blk, 'programmable_full_type_axis', 'Full'); catch; end
try set_param(blk, 'full_threshold_assert_value_axis', '0'); catch; end
try set_param(blk, 'programmable_empty_type_axis', 'Empty'); catch; end
try set_param(blk, 'empty_threshold_assert_value_axis', '1022'); catch; end
try set_param(blk, 'underflow_flag_axi', '0'); catch; end
try set_param(blk, 'underflow_sense_axi', 'Active High'); catch; end
try set_param(blk, 'overflow_flag_axi', '0'); catch; end
try set_param(blk, 'overflow_sense_axi', 'Active High'); catch; end
try set_param(blk, 'simulation_type', 'fast_sim'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:AXI_FIFO_config'); catch; end

% --- Instanciar AXI FIFO6 ---
blk = [caminho_sub, '/AXI FIFO6'];
add_block('hdlBasic/AXI FIFO', blk, 'Position', [1120, 1223, 1210, 1297]);
try set_param(blk, 'input_depth_axis', '16'); catch; end
try set_param(blk, 'actual_fifo_depth_label', '18'); catch; end
try set_param(blk, 'enable_tdata', 'on'); catch; end
try set_param(blk, 'enable_tdest', 'off'); catch; end
try set_param(blk, 'enable_tstrb', 'off'); catch; end
try set_param(blk, 'enable_tready', 'on'); catch; end
try set_param(blk, 'enable_tid', 'off'); catch; end
try set_param(blk, 'enable_tuser', 'off'); catch; end
try set_param(blk, 'enable_tkeep', 'off'); catch; end
try set_param(blk, 'enable_tlast', 'off'); catch; end
try set_param(blk, 'has_aresetn', 'on'); catch; end
try set_param(blk, 'enable_data_counts_axis', 'off'); catch; end
try set_param(blk, 'fifo_implementation_type_axis', 'Common Clock Block RAM'); catch; end
try set_param(blk, 'trim_axipin_name', 'on'); catch; end
try set_param(blk, 'xlcconfig', ''); catch; end
try set_param(blk, 'programmable_full_type_axis', 'Full'); catch; end
try set_param(blk, 'full_threshold_assert_value_axis', '0'); catch; end
try set_param(blk, 'programmable_empty_type_axis', 'Empty'); catch; end
try set_param(blk, 'empty_threshold_assert_value_axis', '1022'); catch; end
try set_param(blk, 'underflow_flag_axi', '0'); catch; end
try set_param(blk, 'underflow_sense_axi', 'Active High'); catch; end
try set_param(blk, 'overflow_flag_axi', '0'); catch; end
try set_param(blk, 'overflow_sense_axi', 'Active High'); catch; end
try set_param(blk, 'simulation_type', 'fast_sim'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:AXI_FIFO_config'); catch; end

% --- Instanciar AXI FIFO7 ---
blk = [caminho_sub, '/AXI FIFO7'];
add_block('hdlBasic/AXI FIFO', blk, 'Position', [1125, 1333, 1215, 1407]);
try set_param(blk, 'input_depth_axis', '16'); catch; end
try set_param(blk, 'actual_fifo_depth_label', '18'); catch; end
try set_param(blk, 'enable_tdata', 'on'); catch; end
try set_param(blk, 'enable_tdest', 'off'); catch; end
try set_param(blk, 'enable_tstrb', 'off'); catch; end
try set_param(blk, 'enable_tready', 'on'); catch; end
try set_param(blk, 'enable_tid', 'off'); catch; end
try set_param(blk, 'enable_tuser', 'off'); catch; end
try set_param(blk, 'enable_tkeep', 'off'); catch; end
try set_param(blk, 'enable_tlast', 'off'); catch; end
try set_param(blk, 'has_aresetn', 'on'); catch; end
try set_param(blk, 'enable_data_counts_axis', 'off'); catch; end
try set_param(blk, 'fifo_implementation_type_axis', 'Common Clock Block RAM'); catch; end
try set_param(blk, 'trim_axipin_name', 'on'); catch; end
try set_param(blk, 'xlcconfig', ''); catch; end
try set_param(blk, 'programmable_full_type_axis', 'Full'); catch; end
try set_param(blk, 'full_threshold_assert_value_axis', '0'); catch; end
try set_param(blk, 'programmable_empty_type_axis', 'Empty'); catch; end
try set_param(blk, 'empty_threshold_assert_value_axis', '1022'); catch; end
try set_param(blk, 'underflow_flag_axi', '0'); catch; end
try set_param(blk, 'underflow_sense_axi', 'Active High'); catch; end
try set_param(blk, 'overflow_flag_axi', '0'); catch; end
try set_param(blk, 'overflow_sense_axi', 'Active High'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:AXI_FIFO_config'); catch; end

N1_lim = evalin('base', 'N');
bits_N1 = max(1, ceil(log2(N1_lim)));
str_N1 = num2str(bits_N1);

% --- Instanciar Addr_Counter_Mem1_32 ---
blk = [caminho_sub, '/Addr_Counter_Mem1_32'];
add_block('hdlBasic/Counter', blk, 'Position', [760, 252, 820, 288]);
try set_param(blk, 'cnt_type', 'Count limited'); catch; end
try set_param(blk, 'cnt_to', 'N-1'); catch; end
try set_param(blk, 'operation', 'Up'); catch; end
try set_param(blk, 'start_count', '0'); catch; end
try set_param(blk, 'cnt_by_val', '1'); catch; end
try set_param(blk, 'arith_type', 'Unsigned'); catch; end
try set_param(blk, 'bin_pt', '0'); catch; end
try set_param(blk, 'n_bits', str_N1); catch; end
try set_param(blk, 'load_pin', 'off'); catch; end
try set_param(blk, 'rst', 'on'); catch; end
try set_param(blk, 'en', 'on'); catch; end
try set_param(blk, 'explicit_period', 'Explicit'); catch; end
try set_param(blk, 'period', 'T_sim'); catch; end
try set_param(blk, 'use_behavioral_HDL', 'off'); catch; end
try set_param(blk, 'implementation', 'Fabric'); catch; end
try set_param(blk, 'use_rpm', ''); catch; end
try set_param(blk, 'xlcconfig', ''); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Counter_config'); catch; end
try set_param(blk, 'block_width', '531'); catch; end
try set_param(blk, 'block_height', '1023'); catch; end

% --- Instanciar Addr_Read_BRAM3 ---
blk = [caminho_sub, '/Addr_Read_BRAM3'];
add_block('hdlBasic/Counter', blk, 'Position', [35, 508, 80, 557]);
try set_param(blk, 'cnt_type', 'Count limited'); catch; end
try set_param(blk, 'cnt_to', 'M*N/8-1'); catch; end
try set_param(blk, 'operation', 'Up'); catch; end
try set_param(blk, 'start_count', '0'); catch; end
try set_param(blk, 'cnt_by_val', '1'); catch; end
try set_param(blk, 'arith_type', 'Unsigned'); catch; end
try set_param(blk, 'bin_pt', '0'); catch; end
try set_param(blk, 'n_bits', str_bits); catch; end
try set_param(blk, 'load_pin', 'off'); catch; end
try set_param(blk, 'rst', 'on'); catch; end
try set_param(blk, 'en', 'on'); catch; end
try set_param(blk, 'explicit_period', 'Explicit'); catch; end
try set_param(blk, 'period', 'T_sim'); catch; end
try set_param(blk, 'use_behavioral_HDL', 'off'); catch; end
try set_param(blk, 'implementation', 'Fabric'); catch; end
try set_param(blk, 'use_rpm', ''); catch; end
try set_param(blk, 'xlcconfig', ''); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Counter_config'); catch; end
try set_param(blk, 'block_width', '531'); catch; end
try set_param(blk, 'block_height', '1023'); catch; end


% Address reorder automation:
P = 8; % Fator de processamento paralelo (divisor de M)
bits_N = log2(N);          % Ex: se N=32, bits_N = 5
bits_M_para = log2(M / P); % Ex: se M=64 e P=8, bits_M_para = 3
idx_N_max = bits_N - 1;
idx_M_min = bits_N;
idx_M_max = bits_N + bits_M_para - 1;
bitexpr_din = sprintf('out= {b[%d:0], b[%d:%d]}', idx_N_max, idx_M_max, idx_M_min);

% --- Instanciar Address_Reorder ---
blk = [caminho_sub, '/Address_Reorder'];
add_block('hdlBasic/BitBasher', blk, 'Position', [250, 527, 295, 543]);
try set_param(blk, 'bitexpr', bitexpr_din); catch; end
try set_param(blk, 'display_expr', 'off'); catch; end
try set_param(blk, 'sr_1', 'out'); catch; end
try set_param(blk, 'arith_type1', 'Unsigned'); catch; end
try set_param(blk, 'bin_pt1', '0'); catch; end
try set_param(blk, 'sr_2', '2'); catch; end
try set_param(blk, 'arith_type2', 'Unsigned'); catch; end
try set_param(blk, 'bin_pt2', '0'); catch; end
try set_param(blk, 'sr_3', '3'); catch; end
try set_param(blk, 'arith_type3', 'Unsigned'); catch; end
try set_param(blk, 'bin_pt3', '0'); catch; end
try set_param(blk, 'sr_4', '4'); catch; end
try set_param(blk, 'arith_type4', 'Unsigned'); catch; end
try set_param(blk, 'bin_pt4', '0'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:BitBasher_config'); catch; end

% --- Instanciar Constant --- FIFO COMPARISON
blk = [caminho_sub, '/Constant'];
add_block('hdlBasic/Constant', blk, 'Position', [1270, 389, 1300, 411]);
try set_param(blk, 'const', '10'); catch; end
try set_param(blk, 'gui_display_data_type', 'Fixed-point'); catch; end
try set_param(blk, 'arith_type', 'Unsigned'); catch; end
try set_param(blk, 'bin_pt', '0'); catch; end
try set_param(blk, 'n_bits', '5'); catch; end
try set_param(blk, 'explicit_period', 'on'); catch; end
try set_param(blk, 'period', 'T_sim'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Constant_config'); catch; end

% --- Instanciar Constant15 ---
blk = [caminho_sub, '/Constant15'];
add_block('hdlBasic/Constant', blk, 'Position', [150, 369, 185, 391]);
set_param(blk, 'Orientation', 'left');
try set_param(blk, 'const', 'M*N/8-1'); catch; end
try set_param(blk, 'gui_display_data_type', 'Fixed-point'); catch; end
try set_param(blk, 'arith_type', 'Unsigned'); catch; end
try set_param(blk, 'bin_pt', '0'); catch; end
try set_param(blk, 'n_bits', str_bits); catch; end
try set_param(blk, 'explicit_period', 'on'); catch; end
try set_param(blk, 'period', 'T_sim'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Constant_config'); catch; end

% --- Instanciar Delay1 ---
blk = [caminho_sub, '/Delay1'];
add_block('hdlBasic/Delay', blk, 'Position', [-395, 455, -365, 475]);
try set_param(blk, 'rst', 'off'); catch; end
try set_param(blk, 'en', 'off'); catch; end
try set_param(blk, 'latency', '1'); catch; end
try set_param(blk, 'reg_retiming', 'off'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Delay_config'); catch; end

% --- Instanciar Delay2 ---
blk = [caminho_sub, '/Delay2'];
add_block('hdlBasic/Delay', blk, 'Position', [310, 330, 340, 350]);
try set_param(blk, 'rst', 'off'); catch; end
try set_param(blk, 'en', 'off'); catch; end
try set_param(blk, 'latency', '1'); catch; end
try set_param(blk, 'reg_retiming', 'off'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Delay_config'); catch; end

% --- Instanciar Gateway Out18 ---
blk = [caminho_sub, '/Gateway Out18'];
add_block('hdlBasic/Gateway Out', blk, 'Position', [1835, 400, 1865, 420]);
try set_param(blk, 'inherit_from_input', 'off'); catch; end
try set_param(blk, 'bool_to_boolean', 'off'); catch; end
try set_param(blk, 'hdl_port', 'off'); catch; end
try set_param(blk, 'rows', '1'); catch; end
try set_param(blk, 'columns', '1'); catch; end
try set_param(blk, 'UseAsDAC', 'off'); catch; end
try set_param(blk, 'DACChannel', '''1'''); catch; end
try set_param(blk, 'interface', 'None'); catch; end
try set_param(blk, 'automatic_assignment', 'on'); catch; end
try set_param(blk, 'address_offset', 'hex2dec(''00'')'); catch; end
try set_param(blk, 'intf_name', ''''''); catch; end
try set_param(blk, 'intf_description', ''''''); catch; end
try set_param(blk, 'timing_constraint', 'None'); catch; end
try set_param(blk, 'locs_specified', 'off'); catch; end
try set_param(blk, 'LOCs', '{}'); catch; end
try set_param(blk, 'io_standard', '{}'); catch; end
try set_param(blk, 'sginterface', ''); catch; end
try set_param(blk, 'maskContainerNames', 'group4'); catch; end
try set_param(blk, 'block_config', 'sysgen:gateway_out_config'); catch; end
try set_param(blk, 'block_width_w', '590'); catch; end
try set_param(blk, 'block_height_w', '620'); catch; end
try set_param(blk, 'block_width', '620'); catch; end
try set_param(blk, 'block_height', '750'); catch; end

% --- Instanciar Gateway Out19 ---
blk = [caminho_sub, '/Gateway Out19'];
add_block('hdlBasic/Gateway Out', blk, 'Position', [1310, 140, 1330, 170]);
set_param(blk, 'Orientation', 'up');
try set_param(blk, 'inherit_from_input', 'off'); catch; end
try set_param(blk, 'bool_to_boolean', 'off'); catch; end
try set_param(blk, 'hdl_port', 'off'); catch; end
try set_param(blk, 'rows', '1'); catch; end
try set_param(blk, 'columns', '1'); catch; end
try set_param(blk, 'UseAsDAC', 'off'); catch; end
try set_param(blk, 'DACChannel', '''1'''); catch; end
try set_param(blk, 'interface', 'None'); catch; end
try set_param(blk, 'automatic_assignment', 'on'); catch; end
try set_param(blk, 'address_offset', 'hex2dec(''00'')'); catch; end
try set_param(blk, 'intf_name', ''''''); catch; end
try set_param(blk, 'intf_description', ''''''); catch; end
try set_param(blk, 'timing_constraint', 'None'); catch; end
try set_param(blk, 'locs_specified', 'off'); catch; end
try set_param(blk, 'LOCs', '{}'); catch; end
try set_param(blk, 'io_standard', '{}'); catch; end
try set_param(blk, 'sginterface', ''); catch; end
try set_param(blk, 'maskContainerNames', 'group4'); catch; end
try set_param(blk, 'block_config', 'sysgen:gateway_out_config'); catch; end
try set_param(blk, 'block_width_w', '590'); catch; end
try set_param(blk, 'block_height_w', '620'); catch; end
try set_param(blk, 'block_width', '620'); catch; end
try set_param(blk, 'block_height', '750'); catch; end

% --- Instanciar Gateway Out20 ---
blk = [caminho_sub, '/Gateway Out20'];
add_block('hdlBasic/Gateway Out', blk, 'Position', [1435, 140, 1455, 170]);
set_param(blk, 'Orientation', 'up');
try set_param(blk, 'inherit_from_input', 'on'); catch; end
try set_param(blk, 'bool_to_boolean', 'off'); catch; end
try set_param(blk, 'hdl_port', 'off'); catch; end
try set_param(blk, 'rows', '1'); catch; end
try set_param(blk, 'columns', '1'); catch; end
try set_param(blk, 'UseAsDAC', 'off'); catch; end
try set_param(blk, 'DACChannel', '''1'''); catch; end
try set_param(blk, 'interface', 'None'); catch; end
try set_param(blk, 'automatic_assignment', 'on'); catch; end
try set_param(blk, 'address_offset', 'hex2dec(''00'')'); catch; end
try set_param(blk, 'intf_name', ''''''); catch; end
try set_param(blk, 'intf_description', ''''''); catch; end
try set_param(blk, 'timing_constraint', 'None'); catch; end
try set_param(blk, 'locs_specified', 'off'); catch; end
try set_param(blk, 'LOCs', '{}'); catch; end
try set_param(blk, 'io_standard', '{}'); catch; end
try set_param(blk, 'sginterface', ''); catch; end
try set_param(blk, 'maskContainerNames', 'group4'); catch; end
try set_param(blk, 'block_config', 'sysgen:gateway_out_config'); catch; end
try set_param(blk, 'block_width_w', '590'); catch; end
try set_param(blk, 'block_height_w', '620'); catch; end
try set_param(blk, 'block_width', '620'); catch; end
try set_param(blk, 'block_height', '750'); catch; end

% --- Instanciar Gateway Out26 ---
blk = [caminho_sub, '/Gateway Out26'];
add_block('hdlBasic/Gateway Out', blk, 'Position', [1640, 140, 1660, 170]);
set_param(blk, 'Orientation', 'up');
try set_param(blk, 'inherit_from_input', 'on'); catch; end
try set_param(blk, 'bool_to_boolean', 'off'); catch; end
try set_param(blk, 'hdl_port', 'off'); catch; end
try set_param(blk, 'rows', '1'); catch; end
try set_param(blk, 'columns', '1'); catch; end
try set_param(blk, 'UseAsDAC', 'off'); catch; end
try set_param(blk, 'DACChannel', '''1'''); catch; end
try set_param(blk, 'interface', 'None'); catch; end
try set_param(blk, 'automatic_assignment', 'on'); catch; end
try set_param(blk, 'address_offset', 'hex2dec(''00'')'); catch; end
try set_param(blk, 'intf_name', ''''''); catch; end
try set_param(blk, 'intf_description', ''''''); catch; end
try set_param(blk, 'timing_constraint', 'None'); catch; end
try set_param(blk, 'locs_specified', 'off'); catch; end
try set_param(blk, 'LOCs', '{}'); catch; end
try set_param(blk, 'io_standard', '{}'); catch; end
try set_param(blk, 'sginterface', ''); catch; end
try set_param(blk, 'maskContainerNames', 'group4'); catch; end
try set_param(blk, 'block_config', 'sysgen:gateway_out_config'); catch; end
try set_param(blk, 'block_width_w', '590'); catch; end
try set_param(blk, 'block_height_w', '620'); catch; end
try set_param(blk, 'block_width', '620'); catch; end
try set_param(blk, 'block_height', '750'); catch; end

% --- Instanciar Gateway Out5 ---
blk = [caminho_sub, '/Gateway Out5'];
add_block('hdlBasic/Gateway Out', blk, 'Position', [1835, 455, 1865, 475]);
try set_param(blk, 'inherit_from_input', 'off'); catch; end
try set_param(blk, 'bool_to_boolean', 'off'); catch; end
try set_param(blk, 'hdl_port', 'off'); catch; end
try set_param(blk, 'rows', '1'); catch; end
try set_param(blk, 'columns', '1'); catch; end
try set_param(blk, 'UseAsDAC', 'off'); catch; end
try set_param(blk, 'DACChannel', '''1'''); catch; end
try set_param(blk, 'interface', 'None'); catch; end
try set_param(blk, 'automatic_assignment', 'on'); catch; end
try set_param(blk, 'address_offset', 'hex2dec(''00'')'); catch; end
try set_param(blk, 'intf_name', ''''''); catch; end
try set_param(blk, 'intf_description', ''''''); catch; end
try set_param(blk, 'timing_constraint', 'None'); catch; end
try set_param(blk, 'locs_specified', 'off'); catch; end
try set_param(blk, 'LOCs', '{}'); catch; end
try set_param(blk, 'io_standard', '{}'); catch; end
try set_param(blk, 'sginterface', ''); catch; end
try set_param(blk, 'maskContainerNames', 'group4'); catch; end
try set_param(blk, 'block_config', 'sysgen:gateway_out_config'); catch; end
try set_param(blk, 'block_width_w', '590'); catch; end
try set_param(blk, 'block_height_w', '620'); catch; end
try set_param(blk, 'block_width', '620'); catch; end
try set_param(blk, 'block_height', '750'); catch; end

% --- Instanciar Gateway Out6 ---
blk = [caminho_sub, '/Gateway Out6'];
add_block('hdlBasic/Gateway Out', blk, 'Position', [210, 665, 230, 695]);
set_param(blk, 'Orientation', 'down');
try set_param(blk, 'inherit_from_input', 'on'); catch; end
try set_param(blk, 'bool_to_boolean', 'off'); catch; end
try set_param(blk, 'hdl_port', 'off'); catch; end
try set_param(blk, 'rows', '1'); catch; end
try set_param(blk, 'columns', '1'); catch; end
try set_param(blk, 'UseAsDAC', 'off'); catch; end
try set_param(blk, 'DACChannel', '''1'''); catch; end
try set_param(blk, 'interface', 'None'); catch; end
try set_param(blk, 'automatic_assignment', 'on'); catch; end
try set_param(blk, 'address_offset', 'hex2dec(''00'')'); catch; end
try set_param(blk, 'intf_name', ''''''); catch; end
try set_param(blk, 'intf_description', ''''''); catch; end
try set_param(blk, 'timing_constraint', 'None'); catch; end
try set_param(blk, 'locs_specified', 'off'); catch; end
try set_param(blk, 'LOCs', '{}'); catch; end
try set_param(blk, 'io_standard', '{}'); catch; end
try set_param(blk, 'sginterface', ''); catch; end
try set_param(blk, 'maskContainerNames', 'group4'); catch; end
try set_param(blk, 'block_config', 'sysgen:gateway_out_config'); catch; end
try set_param(blk, 'block_width_w', '590'); catch; end
try set_param(blk, 'block_height_w', '620'); catch; end
try set_param(blk, 'block_width', '620'); catch; end
try set_param(blk, 'block_height', '750'); catch; end

% --- Instanciar Gateway Out7 ---
blk = [caminho_sub, '/Gateway Out7'];
add_block('hdlBasic/Gateway Out', blk, 'Position', [635, 155, 665, 175]);
set_param(blk, 'Orientation', 'left');
try set_param(blk, 'inherit_from_input', 'on'); catch; end
try set_param(blk, 'bool_to_boolean', 'off'); catch; end
try set_param(blk, 'hdl_port', 'off'); catch; end
try set_param(blk, 'rows', '1'); catch; end
try set_param(blk, 'columns', '1'); catch; end
try set_param(blk, 'UseAsDAC', 'off'); catch; end
try set_param(blk, 'DACChannel', '''1'''); catch; end
try set_param(blk, 'interface', 'None'); catch; end
try set_param(blk, 'automatic_assignment', 'on'); catch; end
try set_param(blk, 'address_offset', 'hex2dec(''00'')'); catch; end
try set_param(blk, 'intf_name', ''''''); catch; end
try set_param(blk, 'intf_description', ''''''); catch; end
try set_param(blk, 'timing_constraint', 'None'); catch; end
try set_param(blk, 'locs_specified', 'off'); catch; end
try set_param(blk, 'LOCs', '{}'); catch; end
try set_param(blk, 'io_standard', '{}'); catch; end
try set_param(blk, 'sginterface', ''); catch; end
try set_param(blk, 'maskContainerNames', 'group4'); catch; end
try set_param(blk, 'block_config', 'sysgen:gateway_out_config'); catch; end
try set_param(blk, 'block_width_w', '590'); catch; end
try set_param(blk, 'block_height_w', '620'); catch; end
try set_param(blk, 'block_width', '620'); catch; end
try set_param(blk, 'block_height', '750'); catch; end

% --- Instanciar Logical ---
blk = [caminho_sub, '/Logical'];
add_block('hdlBasic/Logical', blk, 'Position', [-245, 502, -210, 588]);
try set_param(blk, 'logical_function', 'AND'); catch; end
try set_param(blk, 'inputs', '3'); catch; end
try set_param(blk, 'en', 'off'); catch; end
try set_param(blk, 'latency', '0'); catch; end
try set_param(blk, 'precision', 'User Defined'); catch; end
try set_param(blk, 'arith_type', 'Boolean'); catch; end
try set_param(blk, 'align_bp', 'on'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Logical_config'); catch; end

% --- Instanciar Logical2 ---
blk = [caminho_sub, '/Logical2'];
add_block('hdlBasic/Logical', blk, 'Position', [-11, 420, 16, 440]);
set_param(blk, 'Orientation', 'down');
try set_param(blk, 'logical_function', 'AND'); catch; end
try set_param(blk, 'inputs', '2'); catch; end
try set_param(blk, 'en', 'off'); catch; end
try set_param(blk, 'latency', '0'); catch; end
try set_param(blk, 'precision', 'User Defined'); catch; end
try set_param(blk, 'arith_type', 'Boolean'); catch; end
try set_param(blk, 'align_bp', 'off'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Logical_config'); catch; end

% --- Instanciar Logical6 ---
blk = [caminho_sub, '/Logical6'];
add_block('hdlBasic/Logical', blk, 'Position', [-36, 485, -9, 505]);
set_param(blk, 'Orientation', 'down');
try set_param(blk, 'logical_function', 'OR'); catch; end
try set_param(blk, 'inputs', '2'); catch; end
try set_param(blk, 'en', 'off'); catch; end
try set_param(blk, 'latency', '0'); catch; end
try set_param(blk, 'precision', 'User Defined'); catch; end
try set_param(blk, 'arith_type', 'Boolean'); catch; end
try set_param(blk, 'align_bp', 'off'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Logical_config'); catch; end

% --- Instanciar Logical7 ---
blk = [caminho_sub, '/Logical7'];
add_block('hdlBasic/Logical', blk, 'Position', [990, 300, 1035, 335]);
try set_param(blk, 'logical_function', 'NAND'); catch; end
try set_param(blk, 'inputs', '2'); catch; end
try set_param(blk, 'en', 'off'); catch; end
try set_param(blk, 'latency', '0'); catch; end
try set_param(blk, 'precision', 'Full'); catch; end
try set_param(blk, 'align_bp', 'on'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Logical_config'); catch; end

% --- Instanciar Logical9 ---
blk = [caminho_sub, '/Logical9'];
add_block('hdlBasic/Logical', blk, 'Position', [1480, 372, 1525, 443]);
try set_param(blk, 'logical_function', 'AND'); catch; end
try set_param(blk, 'inputs', '2'); catch; end
try set_param(blk, 'en', 'off'); catch; end
try set_param(blk, 'latency', '0'); catch; end
try set_param(blk, 'precision', 'Full'); catch; end
try set_param(blk, 'align_bp', 'on'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Logical_config'); catch; end

% --- Instanciar N-1 ---
blk = [caminho_sub, '/N-1'];
add_block('hdlBasic/Constant', blk, 'Position', [875, 197, 905, 213]);
set_param(blk, 'Orientation', 'left');
try set_param(blk, 'const', 'N-1'); catch; end
try set_param(blk, 'gui_display_data_type', 'Fixed-point'); catch; end
try set_param(blk, 'arith_type', 'Unsigned'); catch; end
try set_param(blk, 'bin_pt', '0'); catch; end
try set_param(blk, 'n_bits', str_N1); catch; end
try set_param(blk, 'explicit_period', 'on'); catch; end
try set_param(blk, 'period', 'T_sim'); catch; end
try set_param(blk, 'XmcBlockStatus', '1'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Constant_config'); catch; end

% --- Instanciar READY ---
blk = [caminho_sub, '/READY'];
add_block('hdlBasic/Logical', blk, 'Position', [1565, 958, 1660, 1132]);
try set_param(blk, 'logical_function', 'AND'); catch; end
try set_param(blk, 'inputs', '8'); catch; end
try set_param(blk, 'en', 'off'); catch; end
try set_param(blk, 'latency', '0'); catch; end
try set_param(blk, 'precision', 'Full'); catch; end
try set_param(blk, 'arith_type', 'Unsigned'); catch; end
try set_param(blk, 'align_bp', 'on'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Logical_config'); catch; end

% --- Instanciar Reinterpret17 ---
blk = [caminho_sub, '/Reinterpret17'];
add_block('hdlBasic/Reinterpret', blk, 'Position', [1655, 456, 1715, 474]);
try set_param(blk, 'force_arith_type', 'on'); catch; end
try set_param(blk, 'arith_type', 'Signed  (2''s comp)'); catch; end
try set_param(blk, 'force_bin_pt', 'on'); catch; end
try set_param(blk, 'bin_pt', '15'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Reinterpret_config'); catch; end

% --- Instanciar Relational ---
blk = [caminho_sub, '/Relational'];
add_block('hdlBasic/Relational', blk, 'Position', [1335, 372, 1380, 408]);
try set_param(blk, 'mode', 'a<b'); catch; end
try set_param(blk, 'op_type', 'Bool'); catch; end
try set_param(blk, 'en', 'off'); catch; end
try set_param(blk, 'latency', '0'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Relational_config'); catch; end

% --- Instanciar Relational4 ---
blk = [caminho_sub, '/Relational4'];
add_block('hdlBasic/Relational', blk, 'Position', [50, 369, 100, 416]);
set_param(blk, 'Orientation', 'left');
try set_param(blk, 'mode', 'a=b'); catch; end
try set_param(blk, 'op_type', 'Bool'); catch; end
try set_param(blk, 'en', 'off'); catch; end
try set_param(blk, 'latency', '0'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Relational_config'); catch; end

% --- Instanciar Slice_Real8 ---
blk = [caminho_sub, '/Slice_Real8'];
add_block('hdlBasic/Slice', blk, 'Position', [1555, 455, 1595, 475]);
try set_param(blk, 'nbits', '16'); catch; end
try set_param(blk, 'boolean_output', 'off'); catch; end
try set_param(blk, 'mode', 'Lower Bit Location + Width'); catch; end
try set_param(blk, 'bit1', '0'); catch; end
try set_param(blk, 'base1', 'MSB of Input'); catch; end
try set_param(blk, 'bit0', '0'); catch; end
try set_param(blk, 'base0', 'LSB of Input'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Slice_config'); catch; end

% --- Instanciar VALID ---
blk = [caminho_sub, '/VALID'];
add_block('hdlBasic/Logical', blk, 'Position', [1565, 628, 1660, 802]);
try set_param(blk, 'logical_function', 'AND'); catch; end
try set_param(blk, 'inputs', '8'); catch; end
try set_param(blk, 'en', 'off'); catch; end
try set_param(blk, 'latency', '0'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Logical_config'); catch; end

% --- Instanciar addr_reord ---
blk = [caminho_sub, '/addr_reord'];
add_block('hdlBasic/Gateway Out', blk, 'Position', [430, 710, 450, 740]);
set_param(blk, 'Orientation', 'down');
try set_param(blk, 'inherit_from_input', 'on'); catch; end
try set_param(blk, 'bool_to_boolean', 'off'); catch; end
try set_param(blk, 'hdl_port', 'off'); catch; end
try set_param(blk, 'rows', '1'); catch; end
try set_param(blk, 'columns', '1'); catch; end
try set_param(blk, 'UseAsDAC', 'off'); catch; end
try set_param(blk, 'DACChannel', '''1'''); catch; end
try set_param(blk, 'interface', 'None'); catch; end
try set_param(blk, 'automatic_assignment', 'on'); catch; end
try set_param(blk, 'address_offset', 'hex2dec(''00'')'); catch; end
try set_param(blk, 'intf_name', ''''''); catch; end
try set_param(blk, 'intf_description', ''''''); catch; end
try set_param(blk, 'timing_constraint', 'None'); catch; end
try set_param(blk, 'locs_specified', 'off'); catch; end
try set_param(blk, 'LOCs', '{}'); catch; end
try set_param(blk, 'io_standard', '{}'); catch; end
try set_param(blk, 'sginterface', ''); catch; end
try set_param(blk, 'maskContainerNames', 'group4'); catch; end
try set_param(blk, 'block_config', 'sysgen:gateway_out_config'); catch; end
try set_param(blk, 'block_width_w', '590'); catch; end
try set_param(blk, 'block_height_w', '620'); catch; end
try set_param(blk, 'block_width', '620'); catch; end
try set_param(blk, 'block_height', '750'); catch; end

% --- Instanciar can_rd_ctrl ---
blk = [caminho_sub, '/can_rd_ctrl'];
add_block('hdlBasic/Gateway Out', blk, 'Position', [-440, 615, -420, 645]);
set_param(blk, 'Orientation', 'down');
try set_param(blk, 'inherit_from_input', 'on'); catch; end
try set_param(blk, 'bool_to_boolean', 'off'); catch; end
try set_param(blk, 'hdl_port', 'off'); catch; end
try set_param(blk, 'rows', '1'); catch; end
try set_param(blk, 'columns', '1'); catch; end
try set_param(blk, 'UseAsDAC', 'off'); catch; end
try set_param(blk, 'DACChannel', '''1'''); catch; end
try set_param(blk, 'interface', 'None'); catch; end
try set_param(blk, 'automatic_assignment', 'on'); catch; end
try set_param(blk, 'address_offset', 'hex2dec(''00'')'); catch; end
try set_param(blk, 'intf_name', ''''''); catch; end
try set_param(blk, 'intf_description', ''''''); catch; end
try set_param(blk, 'timing_constraint', 'None'); catch; end
try set_param(blk, 'locs_specified', 'off'); catch; end
try set_param(blk, 'LOCs', '{}'); catch; end
try set_param(blk, 'io_standard', '{}'); catch; end
try set_param(blk, 'sginterface', ''); catch; end
try set_param(blk, 'maskContainerNames', 'group4'); catch; end
try set_param(blk, 'block_config', 'sysgen:gateway_out_config'); catch; end
try set_param(blk, 'block_width_w', '590'); catch; end
try set_param(blk, 'block_height_w', '620'); catch; end
try set_param(blk, 'block_width', '620'); catch; end
try set_param(blk, 'block_height', '750'); catch; end

% --- Instanciar can_rd_valid ---
blk = [caminho_sub, '/can_rd_valid'];
add_block('hdlBasic/Gateway Out', blk, 'Position', [-270, 455, -240, 475]);
try set_param(blk, 'inherit_from_input', 'off'); catch; end
try set_param(blk, 'bool_to_boolean', 'off'); catch; end
try set_param(blk, 'hdl_port', 'off'); catch; end
try set_param(blk, 'rows', '1'); catch; end
try set_param(blk, 'columns', '1'); catch; end
try set_param(blk, 'UseAsDAC', 'off'); catch; end
try set_param(blk, 'DACChannel', '''1'''); catch; end
try set_param(blk, 'interface', 'None'); catch; end
try set_param(blk, 'automatic_assignment', 'on'); catch; end
try set_param(blk, 'address_offset', 'hex2dec(''00'')'); catch; end
try set_param(blk, 'intf_name', ''''''); catch; end
try set_param(blk, 'intf_description', ''''''); catch; end
try set_param(blk, 'timing_constraint', 'None'); catch; end
try set_param(blk, 'locs_specified', 'off'); catch; end
try set_param(blk, 'LOCs', '{}'); catch; end
try set_param(blk, 'io_standard', '{}'); catch; end
try set_param(blk, 'sginterface', ''); catch; end
try set_param(blk, 'maskContainerNames', 'group4'); catch; end
try set_param(blk, 'block_config', 'sysgen:gateway_out_config'); catch; end
try set_param(blk, 'block_width_w', '590'); catch; end
try set_param(blk, 'block_height_w', '620'); catch; end
try set_param(blk, 'block_width', '620'); catch; end
try set_param(blk, 'block_height', '750'); catch; end

% --- Instanciar counter_32 ---
blk = [caminho_sub, '/counter_32'];
add_block('hdlBasic/Gateway Out', blk, 'Position', [945, 215, 975, 235]);
try set_param(blk, 'inherit_from_input', 'on'); catch; end
try set_param(blk, 'bool_to_boolean', 'off'); catch; end
try set_param(blk, 'hdl_port', 'off'); catch; end
try set_param(blk, 'rows', '1'); catch; end
try set_param(blk, 'columns', '1'); catch; end
try set_param(blk, 'UseAsDAC', 'off'); catch; end
try set_param(blk, 'DACChannel', '''1'''); catch; end
try set_param(blk, 'interface', 'None'); catch; end
try set_param(blk, 'automatic_assignment', 'on'); catch; end
try set_param(blk, 'address_offset', 'hex2dec(''00'')'); catch; end
try set_param(blk, 'intf_name', ''''''); catch; end
try set_param(blk, 'intf_description', ''''''); catch; end
try set_param(blk, 'timing_constraint', 'None'); catch; end
try set_param(blk, 'locs_specified', 'off'); catch; end
try set_param(blk, 'LOCs', '{}'); catch; end
try set_param(blk, 'io_standard', '{}'); catch; end
try set_param(blk, 'sginterface', ''); catch; end
try set_param(blk, 'maskContainerNames', 'group4'); catch; end
try set_param(blk, 'block_config', 'sysgen:gateway_out_config'); catch; end
try set_param(blk, 'block_width_w', '590'); catch; end
try set_param(blk, 'block_height_w', '620'); catch; end
try set_param(blk, 'block_width', '620'); catch; end
try set_param(blk, 'block_height', '750'); catch; end

% --- Instanciar dinb ---
blk = [caminho_sub, '/dinb'];
add_block('hdlBasic/Constant', blk, 'Position', [-450, 712, -425, 728]);
try set_param(blk, 'const', '0'); catch; end
try set_param(blk, 'gui_display_data_type', 'Fixed-point'); catch; end
try set_param(blk, 'arith_type', 'Unsigned'); catch; end
try set_param(blk, 'bin_pt', '0'); catch; end
try set_param(blk, 'n_bits', '32'); catch; end
try set_param(blk, 'explicit_period', 'on'); catch; end
try set_param(blk, 'period', 'T_sim'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Constant_config'); catch; end

% --- Instanciar fifo_out_Rd ---
blk = [caminho_sub, '/fifo_out_Rd'];
add_block('hdlBasic/Gateway Out', blk, 'Position', [1730, 1425, 1760, 1445]);
try set_param(blk, 'inherit_from_input', 'off'); catch; end
try set_param(blk, 'bool_to_boolean', 'off'); catch; end
try set_param(blk, 'hdl_port', 'off'); catch; end
try set_param(blk, 'rows', '1'); catch; end
try set_param(blk, 'columns', '1'); catch; end
try set_param(blk, 'UseAsDAC', 'off'); catch; end
try set_param(blk, 'DACChannel', '''1'''); catch; end
try set_param(blk, 'interface', 'None'); catch; end
try set_param(blk, 'automatic_assignment', 'on'); catch; end
try set_param(blk, 'address_offset', 'hex2dec(''00'')'); catch; end
try set_param(blk, 'intf_name', ''''''); catch; end
try set_param(blk, 'intf_description', ''''''); catch; end
try set_param(blk, 'timing_constraint', 'None'); catch; end
try set_param(blk, 'locs_specified', 'off'); catch; end
try set_param(blk, 'LOCs', '{}'); catch; end
try set_param(blk, 'io_standard', '{}'); catch; end
try set_param(blk, 'sginterface', ''); catch; end
try set_param(blk, 'maskContainerNames', 'group4'); catch; end
try set_param(blk, 'block_config', 'sysgen:gateway_out_config'); catch; end
try set_param(blk, 'block_width_w', '590'); catch; end
try set_param(blk, 'block_height_w', '620'); catch; end
try set_param(blk, 'block_width', '620'); catch; end
try set_param(blk, 'block_height', '750'); catch; end

% --- Instanciar grid_line_Read ---
blk = [caminho_sub, '/grid_line_Read'];
add_block('hdlBasic/Relational', blk, 'Position', [770, 196, 810, 234]);
set_param(blk, 'Orientation', 'left');
try set_param(blk, 'mode', 'a=b'); catch; end
try set_param(blk, 'op_type', 'Bool'); catch; end
try set_param(blk, 'en', 'off'); catch; end
try set_param(blk, 'latency', '0'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Relational_config'); catch; end

% --- Instanciar m_tvalid_dd ---
blk = [caminho_sub, '/m_tvalid_dd'];
add_block('hdlBasic/Gateway Out', blk, 'Position', [705, 395, 725, 425]);
set_param(blk, 'Orientation', 'down');
try set_param(blk, 'inherit_from_input', 'off'); catch; end
try set_param(blk, 'bool_to_boolean', 'off'); catch; end
try set_param(blk, 'hdl_port', 'off'); catch; end
try set_param(blk, 'rows', '1'); catch; end
try set_param(blk, 'columns', '1'); catch; end
try set_param(blk, 'UseAsDAC', 'off'); catch; end
try set_param(blk, 'DACChannel', '''1'''); catch; end
try set_param(blk, 'interface', 'None'); catch; end
try set_param(blk, 'automatic_assignment', 'on'); catch; end
try set_param(blk, 'address_offset', 'hex2dec(''00'')'); catch; end
try set_param(blk, 'intf_name', ''''''); catch; end
try set_param(blk, 'intf_description', ''''''); catch; end
try set_param(blk, 'timing_constraint', 'None'); catch; end
try set_param(blk, 'locs_specified', 'off'); catch; end
try set_param(blk, 'LOCs', '{}'); catch; end
try set_param(blk, 'io_standard', '{}'); catch; end
try set_param(blk, 'sginterface', ''); catch; end
try set_param(blk, 'maskContainerNames', 'group4'); catch; end
try set_param(blk, 'block_config', 'sysgen:gateway_out_config'); catch; end
try set_param(blk, 'block_width_w', '590'); catch; end
try set_param(blk, 'block_height_w', '620'); catch; end
try set_param(blk, 'block_width', '620'); catch; end
try set_param(blk, 'block_height', '750'); catch; end

% --- Instanciar m_tvalid_dd1 ---
blk = [caminho_sub, '/m_tvalid_dd1'];
add_block('hdlBasic/Gateway Out', blk, 'Position', [1715, 760, 1735, 790]);
set_param(blk, 'Orientation', 'down');
try set_param(blk, 'inherit_from_input', 'off'); catch; end
try set_param(blk, 'bool_to_boolean', 'off'); catch; end
try set_param(blk, 'hdl_port', 'off'); catch; end
try set_param(blk, 'rows', '1'); catch; end
try set_param(blk, 'columns', '1'); catch; end
try set_param(blk, 'UseAsDAC', 'off'); catch; end
try set_param(blk, 'DACChannel', '''1'''); catch; end
try set_param(blk, 'interface', 'None'); catch; end
try set_param(blk, 'automatic_assignment', 'on'); catch; end
try set_param(blk, 'address_offset', 'hex2dec(''00'')'); catch; end
try set_param(blk, 'intf_name', ''''''); catch; end
try set_param(blk, 'intf_description', ''''''); catch; end
try set_param(blk, 'timing_constraint', 'None'); catch; end
try set_param(blk, 'locs_specified', 'off'); catch; end
try set_param(blk, 'LOCs', '{}'); catch; end
try set_param(blk, 'io_standard', '{}'); catch; end
try set_param(blk, 'sginterface', ''); catch; end
try set_param(blk, 'maskContainerNames', 'group4'); catch; end
try set_param(blk, 'block_config', 'sysgen:gateway_out_config'); catch; end
try set_param(blk, 'block_width_w', '590'); catch; end
try set_param(blk, 'block_height_w', '620'); catch; end
try set_param(blk, 'block_width', '620'); catch; end
try set_param(blk, 'block_height', '750'); catch; end

% --- Instanciar rand1 ---
blk = [caminho_sub, '/rand1'];
add_block('hdlBasic/Logical', blk, 'Position', [697, 230, 728, 250]);
set_param(blk, 'Orientation', 'down');
try set_param(blk, 'logical_function', 'OR'); catch; end
try set_param(blk, 'inputs', '2'); catch; end
try set_param(blk, 'en', 'off'); catch; end
try set_param(blk, 'latency', '0'); catch; end
try set_param(blk, 'precision', 'Full'); catch; end
try set_param(blk, 'arith_type', 'Unsigned'); catch; end
try set_param(blk, 'align_bp', 'on'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Logical_config'); catch; end

% --- Instanciar rd_ctrl_addr ---
blk = [caminho_sub, '/rd_ctrl_addr'];
add_block('hdlBasic/Gateway Out', blk, 'Position', [110, 665, 130, 695]);
set_param(blk, 'Orientation', 'down');
try set_param(blk, 'inherit_from_input', 'on'); catch; end
try set_param(blk, 'bool_to_boolean', 'off'); catch; end
try set_param(blk, 'hdl_port', 'off'); catch; end
try set_param(blk, 'rows', '1'); catch; end
try set_param(blk, 'columns', '1'); catch; end
try set_param(blk, 'UseAsDAC', 'off'); catch; end
try set_param(blk, 'DACChannel', '''1'''); catch; end
try set_param(blk, 'interface', 'None'); catch; end
try set_param(blk, 'automatic_assignment', 'on'); catch; end
try set_param(blk, 'address_offset', 'hex2dec(''00'')'); catch; end
try set_param(blk, 'intf_name', ''''''); catch; end
try set_param(blk, 'intf_description', ''''''); catch; end
try set_param(blk, 'timing_constraint', 'None'); catch; end
try set_param(blk, 'locs_specified', 'off'); catch; end
try set_param(blk, 'LOCs', '{}'); catch; end
try set_param(blk, 'io_standard', '{}'); catch; end
try set_param(blk, 'sginterface', ''); catch; end
try set_param(blk, 'maskContainerNames', 'group4'); catch; end
try set_param(blk, 'block_config', 'sysgen:gateway_out_config'); catch; end
try set_param(blk, 'block_width_w', '590'); catch; end
try set_param(blk, 'block_height_w', '620'); catch; end
try set_param(blk, 'block_width', '620'); catch; end
try set_param(blk, 'block_height', '750'); catch; end

% --- Instanciar rd_ctrl_en ---
blk = [caminho_sub, '/rd_ctrl_en'];
add_block('hdlBasic/Gateway Out', blk, 'Position', [-160, 615, -140, 645]);
set_param(blk, 'Orientation', 'down');
try set_param(blk, 'inherit_from_input', 'off'); catch; end
try set_param(blk, 'bool_to_boolean', 'off'); catch; end
try set_param(blk, 'hdl_port', 'off'); catch; end
try set_param(blk, 'rows', '1'); catch; end
try set_param(blk, 'columns', '1'); catch; end
try set_param(blk, 'UseAsDAC', 'off'); catch; end
try set_param(blk, 'DACChannel', '''1'''); catch; end
try set_param(blk, 'interface', 'None'); catch; end
try set_param(blk, 'automatic_assignment', 'on'); catch; end
try set_param(blk, 'address_offset', 'hex2dec(''00'')'); catch; end
try set_param(blk, 'intf_name', ''''''); catch; end
try set_param(blk, 'intf_description', ''''''); catch; end
try set_param(blk, 'timing_constraint', 'None'); catch; end
try set_param(blk, 'locs_specified', 'off'); catch; end
try set_param(blk, 'LOCs', '{}'); catch; end
try set_param(blk, 'io_standard', '{}'); catch; end
try set_param(blk, 'sginterface', ''); catch; end
try set_param(blk, 'maskContainerNames', 'group4'); catch; end
try set_param(blk, 'block_config', 'sysgen:gateway_out_config'); catch; end
try set_param(blk, 'block_width_w', '590'); catch; end
try set_param(blk, 'block_height_w', '620'); catch; end
try set_param(blk, 'block_width', '620'); catch; end
try set_param(blk, 'block_height', '750'); catch; end

% --- Instanciar rd_ctrl_m_ready ---
blk = [caminho_sub, '/rd_ctrl_m_ready'];
add_block('hdlBasic/Gateway Out', blk, 'Position', [-390, 615, -370, 645]);
set_param(blk, 'Orientation', 'down');
try set_param(blk, 'inherit_from_input', 'on'); catch; end
try set_param(blk, 'bool_to_boolean', 'off'); catch; end
try set_param(blk, 'hdl_port', 'off'); catch; end
try set_param(blk, 'rows', '1'); catch; end
try set_param(blk, 'columns', '1'); catch; end
try set_param(blk, 'UseAsDAC', 'off'); catch; end
try set_param(blk, 'DACChannel', '''1'''); catch; end
try set_param(blk, 'interface', 'None'); catch; end
try set_param(blk, 'automatic_assignment', 'on'); catch; end
try set_param(blk, 'address_offset', 'hex2dec(''00'')'); catch; end
try set_param(blk, 'intf_name', ''''''); catch; end
try set_param(blk, 'intf_description', ''''''); catch; end
try set_param(blk, 'timing_constraint', 'None'); catch; end
try set_param(blk, 'locs_specified', 'off'); catch; end
try set_param(blk, 'LOCs', '{}'); catch; end
try set_param(blk, 'io_standard', '{}'); catch; end
try set_param(blk, 'sginterface', ''); catch; end
try set_param(blk, 'maskContainerNames', 'group4'); catch; end
try set_param(blk, 'block_config', 'sysgen:gateway_out_config'); catch; end
try set_param(blk, 'block_width_w', '590'); catch; end
try set_param(blk, 'block_height_w', '620'); catch; end
try set_param(blk, 'block_width', '620'); catch; end
try set_param(blk, 'block_height', '750'); catch; end

% --- Instanciar web ---
blk = [caminho_sub, '/web'];
add_block('hdlBasic/Constant', blk, 'Position', [-450, 757, -425, 773]);
try set_param(blk, 'const', '0'); catch; end
try set_param(blk, 'gui_display_data_type', 'Boolean'); catch; end
try set_param(blk, 'arith_type', 'Boolean'); catch; end
try set_param(blk, 'explicit_period', 'on'); catch; end
try set_param(blk, 'period', 'T_sim'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Constant_config'); catch; end

% --- Instanciar dinb_out ---
blk = [caminho_sub, '/dinb_out'];
add_block('built-in/Outport', blk, 'Position', [-390, 713, -360, 727]);
set_param(blk, 'Port', '1');

% --- Instanciar addr_rd ---
blk = [caminho_sub, '/addr_rd'];
add_block('built-in/Outport', blk, 'Position', [410, 528, 440, 542]);
set_param(blk, 'Port', '2');

% --- Instanciar web_out ---
blk = [caminho_sub, '/web_out'];
add_block('built-in/Outport', blk, 'Position', [-390, 758, -360, 772]);
set_param(blk, 'Port', '3');

% --- Instanciar global_rd_en ---
blk = [caminho_sub, '/global_rd_en'];
add_block('built-in/Outport', blk, 'Position', [-85, 568, -55, 582]);
set_param(blk, 'Port', '4');

% --- Instanciar rd_frame_done ---
blk = [caminho_sub, '/rd_frame_done'];
add_block('built-in/Outport', blk, 'Position', [410, 488, 440, 502]);
set_param(blk, 'Port', '5');

% --- Instanciar mem1_data_out7 ---
blk = [caminho_sub, '/mem1_data_out7'];
add_block('built-in/Outport', blk, 'Position', [1310, 1363, 1340, 1377]);
set_param(blk, 'Port', '6');

% --- Instanciar mem1_data_out6 ---
blk = [caminho_sub, '/mem1_data_out6'];
add_block('built-in/Outport', blk, 'Position', [1310, 1253, 1340, 1267]);
set_param(blk, 'Port', '7');

% --- Instanciar mem1_data_out5 ---
blk = [caminho_sub, '/mem1_data_out5'];
add_block('built-in/Outport', blk, 'Position', [1310, 1118, 1340, 1132]);
set_param(blk, 'Port', '8');

% --- Instanciar mem1_data_out4 ---
blk = [caminho_sub, '/mem1_data_out4'];
add_block('built-in/Outport', blk, 'Position', [1310, 983, 1340, 997]);
set_param(blk, 'Port', '9');

% --- Instanciar mem1_data_out3 ---
blk = [caminho_sub, '/mem1_data_out3'];
add_block('built-in/Outport', blk, 'Position', [1320, 848, 1350, 862]);
set_param(blk, 'Port', '10');

% --- Instanciar mem1_data_out2 ---
blk = [caminho_sub, '/mem1_data_out2'];
add_block('built-in/Outport', blk, 'Position', [1260, 713, 1290, 727]);
set_param(blk, 'Port', '11');

% --- Instanciar mem1_data_out1 ---
blk = [caminho_sub, '/mem1_data_out1'];
add_block('built-in/Outport', blk, 'Position', [1260, 578, 1290, 592]);
set_param(blk, 'Port', '12');

% --- Instanciar mem1_data_out0 ---
blk = [caminho_sub, '/mem1_data_out0'];
add_block('built-in/Outport', blk, 'Position', [1740, 313, 1770, 327]);
set_param(blk, 'Port', '13');

% --- Instanciar m_tlast ---
blk = [caminho_sub, '/m_tlast'];
add_block('built-in/Outport', blk, 'Position', [1740, 343, 1770, 357]);
set_param(blk, 'Port', '14');

% --- Instanciar m_valid ---
blk = [caminho_sub, '/m_valid'];
add_block('built-in/Outport', blk, 'Position', [1750, 708, 1780, 722]);
set_param(blk, 'Port', '15');

 


 % lines
add_line(caminho_sub, 'Address_Reorder/1', 'addr_rd/1', 'autorouting', 'on');
add_line(caminho_sub, 'Address_Reorder/1', 'addr_reord/1', 'autorouting', 'on');
add_line(caminho_sub, 'Delay2/1', 'm_tvalid_dd/1', 'autorouting', 'on');
add_line(caminho_sub, 'Delay2/1', 'AXI FIFO1/3', 'autorouting', 'on');
add_line(caminho_sub, 'Delay2/1', 'AXI FIFO2/3', 'autorouting', 'on');
add_line(caminho_sub, 'Delay2/1', 'AXI FIFO3/3', 'autorouting', 'on');
add_line(caminho_sub, 'Delay2/1', 'AXI FIFO4/3', 'autorouting', 'on');
add_line(caminho_sub, 'Delay2/1', 'AXI FIFO5/3', 'autorouting', 'on');
add_line(caminho_sub, 'Delay2/1', 'AXI FIFO6/3', 'autorouting', 'on');
add_line(caminho_sub, 'Delay2/1', 'AXI FIFO7/3', 'autorouting', 'on');
add_line(caminho_sub, 'Delay2/1', 'AXI FIFO/3', 'autorouting', 'on');
add_line(caminho_sub, 'Delay2/1', 'Addr_Counter_Mem1_32/2', 'autorouting', 'on');
add_line(caminho_sub, 'data_in0/1', 'AXI FIFO/4', 'autorouting', 'on');
add_line(caminho_sub, 'data_in7/1', 'AXI FIFO7/4', 'autorouting', 'on');
add_line(caminho_sub, 'data_in6/1', 'AXI FIFO6/4', 'autorouting', 'on');
add_line(caminho_sub, 'data_in5/1', 'AXI FIFO5/4', 'autorouting', 'on');
add_line(caminho_sub, 'data_in4/1', 'AXI FIFO4/4', 'autorouting', 'on');
add_line(caminho_sub, 'data_in3/1', 'AXI FIFO3/4', 'autorouting', 'on');
add_line(caminho_sub, 'data_in2/1', 'AXI FIFO2/4', 'autorouting', 'on');
add_line(caminho_sub, 'AXI FIFO/4', 'Gateway Out20/1', 'autorouting', 'on');
add_line(caminho_sub, 'AXI FIFO/4', 'READY/1', 'autorouting', 'on');
add_line(caminho_sub, 'AXI FIFO/4', 'Logical9/2', 'autorouting', 'on');
add_line(caminho_sub, 'AXI FIFO1/1', 'VALID/2', 'autorouting', 'on');
add_line(caminho_sub, 'AXI FIFO6/1', 'VALID/7', 'autorouting', 'on');
add_line(caminho_sub, 'data_in1/1', 'AXI FIFO1/4', 'autorouting', 'on');
add_line(caminho_sub, 'AXI FIFO/5', 'Relational/1', 'autorouting', 'on');
add_line(caminho_sub, 'AXI FIFO/5', 'Gateway Out19/1', 'autorouting', 'on');
add_line(caminho_sub, 'AXI FIFO2/1', 'VALID/3', 'autorouting', 'on');
add_line(caminho_sub, 'READY/1', 'fifo_out_Rd/1', 'autorouting', 'on');
add_line(caminho_sub, 'READY/1', 'Logical/3', 'autorouting', 'on');
add_line(caminho_sub, 'Relational/1', 'Logical9/1', 'autorouting', 'on');
add_line(caminho_sub, 'AXI FIFO5/1', 'VALID/6', 'autorouting', 'on');
add_line(caminho_sub, 'AXI FIFO5/3', 'READY/6', 'autorouting', 'on');
add_line(caminho_sub, 'Slice_Real8/1', 'Reinterpret17/1', 'autorouting', 'on');
add_line(caminho_sub, 'AXI FIFO3/2', 'mem1_data_out3/1', 'autorouting', 'on');
add_line(caminho_sub, 'Constant/1', 'Relational/2', 'autorouting', 'on');
add_line(caminho_sub, 'AXI FIFO2/3', 'READY/3', 'autorouting', 'on');
add_line(caminho_sub, 'Logical7/1', 'AXI FIFO/1', 'autorouting', 'on');
add_line(caminho_sub, 'Logical7/1', 'AXI FIFO1/1', 'autorouting', 'on');
add_line(caminho_sub, 'Logical7/1', 'AXI FIFO2/1', 'autorouting', 'on');
add_line(caminho_sub, 'Logical7/1', 'AXI FIFO3/1', 'autorouting', 'on');
add_line(caminho_sub, 'Logical7/1', 'AXI FIFO4/1', 'autorouting', 'on');
add_line(caminho_sub, 'Logical7/1', 'AXI FIFO5/1', 'autorouting', 'on');
add_line(caminho_sub, 'Logical7/1', 'AXI FIFO6/1', 'autorouting', 'on');
add_line(caminho_sub, 'Logical7/1', 'AXI FIFO7/1', 'autorouting', 'on');
add_line(caminho_sub, 'm_tready/1', 'AXI FIFO/2', 'autorouting', 'on');
add_line(caminho_sub, 'm_tready/1', 'AXI FIFO1/2', 'autorouting', 'on');
add_line(caminho_sub, 'm_tready/1', 'AXI FIFO2/2', 'autorouting', 'on');
add_line(caminho_sub, 'm_tready/1', 'AXI FIFO3/2', 'autorouting', 'on');
add_line(caminho_sub, 'm_tready/1', 'AXI FIFO4/2', 'autorouting', 'on');
add_line(caminho_sub, 'm_tready/1', 'AXI FIFO5/2', 'autorouting', 'on');
add_line(caminho_sub, 'm_tready/1', 'AXI FIFO6/2', 'autorouting', 'on');
add_line(caminho_sub, 'm_tready/1', 'AXI FIFO7/2', 'autorouting', 'on');
add_line(caminho_sub, 'Addr_Counter_Mem1_32/1', 'counter_32/1', 'autorouting', 'on');
add_line(caminho_sub, 'Addr_Counter_Mem1_32/1', 'grid_line_Read/2', 'autorouting', 'on');
add_line(caminho_sub, 'AXI FIFO5/2', 'mem1_data_out5/1', 'autorouting', 'on');
add_line(caminho_sub, 'Logical9/1', 'Gateway Out18/1', 'autorouting', 'on');
add_line(caminho_sub, 'Logical9/1', 'Logical/2', 'autorouting', 'on');
add_line(caminho_sub, 'Logical9/1', 'rd_ctrl_m_ready/1', 'autorouting', 'on');
add_line(caminho_sub, 'AXI FIFO6/3', 'READY/7', 'autorouting', 'on');
add_line(caminho_sub, 'AXI FIFO2/2', 'mem1_data_out2/1', 'autorouting', 'on');
add_line(caminho_sub, 'reset/1', 'rand1/1', 'autorouting', 'on');
add_line(caminho_sub, 'reset/1', 'Logical7/1', 'autorouting', 'on');
add_line(caminho_sub, 'reset/1', 'Logical7/2', 'autorouting', 'on');
add_line(caminho_sub, 'reset/1', 'Logical6/1', 'autorouting', 'on');
add_line(caminho_sub, 'VALID/1', 'm_tvalid_dd1/1', 'autorouting', 'on');
add_line(caminho_sub, 'VALID/1', 'm_valid/1', 'autorouting', 'on');
add_line(caminho_sub, 'AXI FIFO7/1', 'VALID/8', 'autorouting', 'on');
add_line(caminho_sub, 'AXI FIFO7/3', 'READY/8', 'autorouting', 'on');
add_line(caminho_sub, 'Delay1/1', 'can_rd_valid/1', 'autorouting', 'on');
add_line(caminho_sub, 'AXI FIFO3/3', 'READY/4', 'autorouting', 'on');
add_line(caminho_sub, 'AXI FIFO7/2', 'mem1_data_out7/1', 'autorouting', 'on');
add_line(caminho_sub, 'AXI FIFO/3', 'm_tlast/1', 'autorouting', 'on');
add_line(caminho_sub, 'AXI FIFO/3', 'Gateway Out26/1', 'autorouting', 'on');
add_line(caminho_sub, 'rand1/1', 'Addr_Counter_Mem1_32/1', 'autorouting', 'on');
add_line(caminho_sub, 'AXI FIFO4/3', 'READY/5', 'autorouting', 'on');
add_line(caminho_sub, 'grid_line_Read/1', 'rand1/2', 'autorouting', 'on');
add_line(caminho_sub, 'grid_line_Read/1', 'Gateway Out7/1', 'autorouting', 'on');
add_line(caminho_sub, 'grid_line_Read/1', 'AXI FIFO/5', 'autorouting', 'on');
add_line(caminho_sub, 'AXI FIFO3/1', 'VALID/4', 'autorouting', 'on');
add_line(caminho_sub, 'AXI FIFO/1', 'VALID/1', 'autorouting', 'on');
add_line(caminho_sub, 'N-1/1', 'grid_line_Read/1', 'autorouting', 'on');
add_line(caminho_sub, 'AXI FIFO4/2', 'mem1_data_out4/1', 'autorouting', 'on');
add_line(caminho_sub, 'AXI FIFO1/3', 'READY/2', 'autorouting', 'on');
add_line(caminho_sub, 'AXI FIFO1/2', 'mem1_data_out1/1', 'autorouting', 'on');
add_line(caminho_sub, 'AXI FIFO4/1', 'VALID/5', 'autorouting', 'on');
add_line(caminho_sub, 'AXI FIFO/2', 'mem1_data_out0/1', 'autorouting', 'on');
add_line(caminho_sub, 'AXI FIFO/2', 'Slice_Real8/1', 'autorouting', 'on');
add_line(caminho_sub, 'Reinterpret17/1', 'Gateway Out5/1', 'autorouting', 'on');
add_line(caminho_sub, 'AXI FIFO6/2', 'mem1_data_out6/1', 'autorouting', 'on');
add_line(caminho_sub, 'can_read/1', 'Delay1/1', 'autorouting', 'on');
add_line(caminho_sub, 'can_read/1', 'Logical/1', 'autorouting', 'on');
add_line(caminho_sub, 'can_read/1', 'can_rd_ctrl/1', 'autorouting', 'on');
add_line(caminho_sub, 'Logical2/1', 'Logical6/2', 'autorouting', 'on');
add_line(caminho_sub, 'Logical6/1', 'Addr_Read_BRAM3/1', 'autorouting', 'on');
add_line(caminho_sub, 'Logical6/1', 'Gateway Out6/1', 'autorouting', 'on');
add_line(caminho_sub, 'Logical6/1', 'rd_frame_done/1', 'autorouting', 'on');
add_line(caminho_sub, 'Logical/1', 'Logical2/1', 'autorouting', 'on');
add_line(caminho_sub, 'Logical/1', 'Addr_Read_BRAM3/2', 'autorouting', 'on');
add_line(caminho_sub, 'Logical/1', 'rd_ctrl_en/1', 'autorouting', 'on');
add_line(caminho_sub, 'Logical/1', 'global_rd_en/1', 'autorouting', 'on');
add_line(caminho_sub, 'Logical/1', 'Delay2/1', 'autorouting', 'on');
add_line(caminho_sub, 'Addr_Read_BRAM3/1', 'rd_ctrl_addr/1', 'autorouting', 'on');
add_line(caminho_sub, 'Addr_Read_BRAM3/1', 'Relational4/2', 'autorouting', 'on');
add_line(caminho_sub, 'Addr_Read_BRAM3/1', 'Address_Reorder/1', 'autorouting', 'on');
add_line(caminho_sub, 'Constant15/1', 'Relational4/1', 'autorouting', 'on');
add_line(caminho_sub, 'Relational4/1', 'Logical2/2', 'autorouting', 'on');
add_line(caminho_sub, 'web/1', 'web_out/1', 'autorouting', 'on');
add_line(caminho_sub, 'dinb/1', 'dinb_out/1', 'autorouting', 'on');

pause(2);

% IFFT proc

caminho_sub = [novo_modelo, '/OTFS_Tx/IFFT_proc'];
set_param(caminho_sub, 'BackgroundColor', 'cyan');

% --- Instanciar s_tvalid ---
blk = [caminho_sub, '/s_tvalid'];
add_block('built-in/Inport', blk, 'Position', [-85, 313, -55, 327]);
set_param(blk, 'Port', '1');

% --- Instanciar s_tlast ---
blk = [caminho_sub, '/s_tlast'];
add_block('built-in/Inport', blk, 'Position', [-85, 358, -55, 372]);
set_param(blk, 'Port', '2');

% --- Instanciar data_in0 ---
blk = [caminho_sub, '/data_in0'];
add_block('built-in/Inport', blk, 'Position', [-85, 243, -55, 257]);
set_param(blk, 'Port', '3');

% --- Instanciar data_in1 ---
blk = [caminho_sub, '/data_in1'];
add_block('built-in/Inport', blk, 'Position', [-255, 808, -225, 822]);
set_param(blk, 'Port', '4');

% --- Instanciar data_in2 ---
blk = [caminho_sub, '/data_in2'];
add_block('built-in/Inport', blk, 'Position', [-255, 1398, -225, 1412]);
set_param(blk, 'Port', '5');

% --- Instanciar data_in3 ---
blk = [caminho_sub, '/data_in3'];
add_block('built-in/Inport', blk, 'Position', [-255, 2003, -225, 2017]);
set_param(blk, 'Port', '6');

% --- Instanciar data_in4 ---
blk = [caminho_sub, '/data_in4'];
add_block('built-in/Inport', blk, 'Position', [-255, 2633, -225, 2647]);
set_param(blk, 'Port', '7');

% --- Instanciar data_in5 ---
blk = [caminho_sub, '/data_in5'];
add_block('built-in/Inport', blk, 'Position', [-255, 3293, -225, 3307]);
set_param(blk, 'Port', '8');

% --- Instanciar data_in6 ---
blk = [caminho_sub, '/data_in6'];
add_block('built-in/Inport', blk, 'Position', [-255, 3893, -225, 3907]);
set_param(blk, 'Port', '9');

% --- Instanciar data_in7 ---
blk = [caminho_sub, '/data_in7'];
add_block('built-in/Inport', blk, 'Position', [-255, 4523, -225, 4537]);
set_param(blk, 'Port', '10');

% --- Instanciar reset ---
blk = [caminho_sub, '/reset'];
add_block('built-in/Inport', blk, 'Position', [-85, 438, -55, 452]);
set_param(blk, 'Port', '11');

% --- Instanciar m_tready ---
blk = [caminho_sub, '/m_tready'];
add_block('built-in/Inport', blk, 'Position', [840, 518, 870, 532]);
set_param(blk, 'Orientation', 'left');
set_param(blk, 'Port', '12');

% --- Instanciar Concat_IFFT_Out ---
blk = [caminho_sub, '/Concat_IFFT_Out'];
add_block('hdlBasic/Concat', blk, 'Position', [840, 134, 875, 201]);
try set_param(blk, 'num_inputs', '2'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Concat_config'); catch; end

% --- Instanciar Concat_IFFT_Out1 ---
blk = [caminho_sub, '/Concat_IFFT_Out1'];
add_block('hdlBasic/Concat', blk, 'Position', [910, 694, 945, 761]);
try set_param(blk, 'num_inputs', '2'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Concat_config'); catch; end

% --- Instanciar Concat_IFFT_Out2 ---
blk = [caminho_sub, '/Concat_IFFT_Out2'];
add_block('hdlBasic/Concat', blk, 'Position', [910, 1284, 945, 1351]);
try set_param(blk, 'num_inputs', '2'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Concat_config'); catch; end

% --- Instanciar Concat_IFFT_Out3 ---
blk = [caminho_sub, '/Concat_IFFT_Out3'];
add_block('hdlBasic/Concat', blk, 'Position', [910, 1889, 945, 1956]);
try set_param(blk, 'num_inputs', '2'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Concat_config'); catch; end

% --- Instanciar Concat_IFFT_Out4 ---
blk = [caminho_sub, '/Concat_IFFT_Out4'];
add_block('hdlBasic/Concat', blk, 'Position', [910, 2519, 945, 2586]);
try set_param(blk, 'num_inputs', '2'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Concat_config'); catch; end

% --- Instanciar Concat_IFFT_Out5 ---
blk = [caminho_sub, '/Concat_IFFT_Out5'];
add_block('hdlBasic/Concat', blk, 'Position', [910, 3179, 945, 3246]);
try set_param(blk, 'num_inputs', '2'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Concat_config'); catch; end

% --- Instanciar Concat_IFFT_Out6 ---
blk = [caminho_sub, '/Concat_IFFT_Out6'];
add_block('hdlBasic/Concat', blk, 'Position', [910, 3779, 945, 3846]);
try set_param(blk, 'num_inputs', '2'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Concat_config'); catch; end

% --- Instanciar Concat_IFFT_Out7 ---
blk = [caminho_sub, '/Concat_IFFT_Out7'];
add_block('hdlBasic/Concat', blk, 'Position', [905, 4409, 940, 4476]);
try set_param(blk, 'num_inputs', '2'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Concat_config'); catch; end

% --- Instanciar Config_Inv ---
blk = [caminho_sub, '/Config_Inv'];
add_block('hdlBasic/Constant', blk, 'Position', [260, 130, 310, 160]);
try set_param(blk, 'const', '0'); catch; end
try set_param(blk, 'gui_display_data_type', 'Fixed-point'); catch; end
try set_param(blk, 'arith_type', 'Unsigned'); catch; end
try set_param(blk, 'bin_pt', '0'); catch; end
try set_param(blk, 'n_bits', '1'); catch; end
try set_param(blk, 'explicit_period', 'on'); catch; end
try set_param(blk, 'period', 'T_sim'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Constant_config'); catch; end

% --- Instanciar Config_Valid ---
blk = [caminho_sub, '/Config_Valid'];
add_block('hdlBasic/Constant', blk, 'Position', [260, 180, 310, 210]);
try set_param(blk, 'const', '1'); catch; end
try set_param(blk, 'gui_display_data_type', 'Boolean'); catch; end
try set_param(blk, 'arith_type', 'Boolean'); catch; end
try set_param(blk, 'explicit_period', 'on'); catch; end
try set_param(blk, 'period', 'T_sim'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Constant_config'); catch; end

% --- Instanciar Gateway Out1 ---
blk = [caminho_sub, '/Gateway Out1'];
add_block('hdlBasic/Gateway Out', blk, 'Position', [230, 485, 250, 515]);
set_param(blk, 'Orientation', 'down');
try set_param(blk, 'inherit_from_input', 'off'); catch; end
try set_param(blk, 'bool_to_boolean', 'off'); catch; end
try set_param(blk, 'hdl_port', 'off'); catch; end
try set_param(blk, 'rows', '1'); catch; end
try set_param(blk, 'columns', '1'); catch; end
try set_param(blk, 'UseAsDAC', 'off'); catch; end
try set_param(blk, 'DACChannel', '''1'''); catch; end
try set_param(blk, 'interface', 'None'); catch; end
try set_param(blk, 'automatic_assignment', 'on'); catch; end
try set_param(blk, 'address_offset', 'hex2dec(''00'')'); catch; end
try set_param(blk, 'intf_name', ''''''); catch; end
try set_param(blk, 'intf_description', ''''''); catch; end
try set_param(blk, 'timing_constraint', 'None'); catch; end
try set_param(blk, 'locs_specified', 'off'); catch; end
try set_param(blk, 'LOCs', '{}'); catch; end
try set_param(blk, 'io_standard', '{}'); catch; end
try set_param(blk, 'sginterface', ''); catch; end
try set_param(blk, 'maskContainerNames', 'group4'); catch; end
try set_param(blk, 'block_config', 'sysgen:gateway_out_config'); catch; end
try set_param(blk, 'block_width_w', '590'); catch; end
try set_param(blk, 'block_height_w', '620'); catch; end
try set_param(blk, 'block_width', '620'); catch; end
try set_param(blk, 'block_height', '750'); catch; end

% --- Instanciar Gateway Out2 ---
blk = [caminho_sub, '/Gateway Out2'];
add_block('hdlBasic/Gateway Out', blk, 'Position', [155, 535, 175, 565]);
set_param(blk, 'Orientation', 'down');
try set_param(blk, 'inherit_from_input', 'off'); catch; end
try set_param(blk, 'bool_to_boolean', 'off'); catch; end
try set_param(blk, 'hdl_port', 'off'); catch; end
try set_param(blk, 'rows', '1'); catch; end
try set_param(blk, 'columns', '1'); catch; end
try set_param(blk, 'UseAsDAC', 'off'); catch; end
try set_param(blk, 'DACChannel', '''1'''); catch; end
try set_param(blk, 'interface', 'None'); catch; end
try set_param(blk, 'automatic_assignment', 'on'); catch; end
try set_param(blk, 'address_offset', 'hex2dec(''00'')'); catch; end
try set_param(blk, 'intf_name', ''''''); catch; end
try set_param(blk, 'intf_description', ''''''); catch; end
try set_param(blk, 'timing_constraint', 'None'); catch; end
try set_param(blk, 'locs_specified', 'off'); catch; end
try set_param(blk, 'LOCs', '{}'); catch; end
try set_param(blk, 'io_standard', '{}'); catch; end
try set_param(blk, 'sginterface', ''); catch; end
try set_param(blk, 'maskContainerNames', 'group4'); catch; end
try set_param(blk, 'block_config', 'sysgen:gateway_out_config'); catch; end
try set_param(blk, 'block_width_w', '590'); catch; end
try set_param(blk, 'block_height_w', '620'); catch; end
try set_param(blk, 'block_width', '620'); catch; end
try set_param(blk, 'block_height', '750'); catch; end

% --- Instanciar Gwout3 ---
blk = [caminho_sub, '/Gwout3'];
add_block('hdlBasic/Gateway Out', blk, 'Position', [745, 245, 775, 265]);
try set_param(blk, 'inherit_from_input', 'on'); catch; end
try set_param(blk, 'bool_to_boolean', 'off'); catch; end
try set_param(blk, 'hdl_port', 'off'); catch; end
try set_param(blk, 'rows', '1'); catch; end
try set_param(blk, 'columns', '1'); catch; end
try set_param(blk, 'UseAsDAC', 'off'); catch; end
try set_param(blk, 'DACChannel', '''1'''); catch; end
try set_param(blk, 'interface', 'None'); catch; end
try set_param(blk, 'automatic_assignment', 'on'); catch; end
try set_param(blk, 'address_offset', 'hex2dec(''00'')'); catch; end
try set_param(blk, 'intf_name', ''''''); catch; end
try set_param(blk, 'intf_description', ''''''); catch; end
try set_param(blk, 'timing_constraint', 'None'); catch; end
try set_param(blk, 'locs_specified', 'off'); catch; end
try set_param(blk, 'LOCs', '{}'); catch; end
try set_param(blk, 'io_standard', '{}'); catch; end
try set_param(blk, 'sginterface', ''); catch; end
try set_param(blk, 'maskContainerNames', 'group4'); catch; end
try set_param(blk, 'block_config', 'sysgen:gateway_out_config'); catch; end
try set_param(blk, 'block_width_w', '590'); catch; end
try set_param(blk, 'block_height_w', '620'); catch; end
try set_param(blk, 'block_width', '620'); catch; end
try set_param(blk, 'block_height', '750'); catch; end

str_N = num2str(N);

% --- Instanciar IFFT9_1 ---
blk = [caminho_sub, '/IFFT9_1'];
add_block('hdlDSPIP/Fast Fourier Transform 9.1 ', blk, 'Position', [395, 72, 695, 473]);
try set_param(blk, 'transform_length', str_N,...
'number_of_stages_using_block_ram_for_data_and_phase_factors', '0'); catch; end
try set_param(blk, 'target_clock_frequency', 'f_block'); catch; end
try set_param(blk, 'target_data_throughput', '50'); catch; end
try set_param(blk, 'implementation_options', 'pipelined_streaming_io'); catch; end
try set_param(blk, 'run_time_configurable_transform_length', 'off'); catch; end
try set_param(blk, 'enable_ssr', 'off'); catch; end
try set_param(blk, 'super_sample_rates', '1'); catch; end
try set_param(blk, 'data_format', 'fixed_point'); catch; end
try set_param(blk, 'phase_factor_width', '16'); catch; end
try set_param(blk, 'scaling_options', 'scaled'); catch; end
try set_param(blk, 'rounding_modes', 'convergent_rounding'); catch; end
try set_param(blk, 'aclken', 'off'); catch; end
try set_param(blk, 'aresetn', 'on'); catch; end
try set_param(blk, 'output_ordering', 'natural_order'); catch; end
try set_param(blk, 'cyclic_prefix_insertion', 'off'); catch; end
try set_param(blk, 'throttle_scheme', 'nonrealtime'); catch; end
try set_param(blk, 'xk_index', 'off'); catch; end
try set_param(blk, 'ovflo', 'off'); catch; end
try set_param(blk, 'trim_axipin_name', 'off'); catch; end
try set_param(blk, 'memory_options_data', 'block_ram'); catch; end
try set_param(blk, 'memory_options_phase_factors', 'block_ram'); catch; end
try set_param(blk, 'memory_options_reorder', 'block_ram'); catch; end
try set_param(blk, 'memory_options_hybrid', 'off'); catch; end
try set_param(blk, 'complex_mult_type', 'use_mults_performance'); catch; end
try set_param(blk, 'butterfly_type', 'use_luts'); catch; end
try set_param(blk, 'simulation_type', 'hybrid_sim'); catch; end
try set_param(blk, 'simulation_model', 'sysgen:xfftv9_cmodel'); catch; end
try set_param(blk, 'data_path_portlist', '{ ''s_axis_data_tdata'', ''m_axis_data_tdata'', ''m_axis_status_tdata'', ''event_fft_overflow'' }'); catch; end
try set_param(blk, 'channels', '1'); catch; end
try set_param(blk, 'input_ordering', 'natural_order'); catch; end
try set_param(blk, 'xl_use_area', 'off'); catch; end
try set_param(blk, 'xl_area', '[0,0,0,0,0,0,0]'); catch; end
try set_param(blk, 'input_width', '16'); catch; end
try set_param(blk, 'ip_name', 'Fast Fourier Transform'); catch; end
try set_param(blk, 'ip_version', '9.1'); catch; end
try set_param(blk, 'dsptool_ready', 'true'); catch; end
try set_param(blk, 'ipcore_usecache', 'true'); catch; end
try set_param(blk, 'ipcore_useipmodelcache', 'true'); catch; end
try set_param(blk, 'wrapper_available', 'true'); catch; end
try set_param(blk, 'port_translation_map', '{ ''aclken'' => ''en'', ''aresetn'' => ''rst''}'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:rodinimport_config'); catch; end

% --- Instanciar IFFT9_2 ---
blk = [caminho_sub, '/IFFT9_2'];
add_block('hdlDSPIP/Fast Fourier Transform 9.1 ', blk, 'Position', [395, 632, 695, 1033]);
try set_param(blk, 'transform_length', str_N,...
'number_of_stages_using_block_ram_for_data_and_phase_factors', '0'); catch; end
try set_param(blk, 'target_clock_frequency', 'f_block'); catch; end
try set_param(blk, 'target_data_throughput', '50'); catch; end
try set_param(blk, 'implementation_options', 'pipelined_streaming_io'); catch; end
try set_param(blk, 'run_time_configurable_transform_length', 'off'); catch; end
try set_param(blk, 'enable_ssr', 'off'); catch; end
try set_param(blk, 'super_sample_rates', '1'); catch; end
try set_param(blk, 'data_format', 'fixed_point'); catch; end
try set_param(blk, 'phase_factor_width', '16'); catch; end
try set_param(blk, 'scaling_options', 'scaled'); catch; end
try set_param(blk, 'rounding_modes', 'convergent_rounding'); catch; end
try set_param(blk, 'aclken', 'off'); catch; end
try set_param(blk, 'aresetn', 'on'); catch; end
try set_param(blk, 'output_ordering', 'natural_order'); catch; end
try set_param(blk, 'cyclic_prefix_insertion', 'off'); catch; end
try set_param(blk, 'throttle_scheme', 'nonrealtime'); catch; end
try set_param(blk, 'xk_index', 'off'); catch; end
try set_param(blk, 'ovflo', 'off'); catch; end
try set_param(blk, 'trim_axipin_name', 'off'); catch; end
try set_param(blk, 'memory_options_data', 'block_ram'); catch; end
try set_param(blk, 'memory_options_phase_factors', 'block_ram'); catch; end
try set_param(blk, 'memory_options_reorder', 'block_ram'); catch; end
try set_param(blk, 'memory_options_hybrid', 'off'); catch; end
try set_param(blk, 'complex_mult_type', 'use_mults_performance'); catch; end
try set_param(blk, 'butterfly_type', 'use_luts'); catch; end
try set_param(blk, 'simulation_type', 'hybrid_sim'); catch; end
try set_param(blk, 'simulation_model', 'sysgen:xfftv9_cmodel'); catch; end
try set_param(blk, 'data_path_portlist', '{ ''s_axis_data_tdata'', ''m_axis_data_tdata'', ''m_axis_status_tdata'', ''event_fft_overflow'' }'); catch; end
try set_param(blk, 'channels', '1'); catch; end
try set_param(blk, 'input_ordering', 'natural_order'); catch; end
try set_param(blk, 'xl_use_area', 'off'); catch; end
try set_param(blk, 'xl_area', '[0,0,0,0,0,0,0]'); catch; end
try set_param(blk, 'input_width', '16'); catch; end
try set_param(blk, 'ip_name', 'Fast Fourier Transform'); catch; end
try set_param(blk, 'ip_version', '9.1'); catch; end
try set_param(blk, 'dsptool_ready', 'true'); catch; end
try set_param(blk, 'ipcore_usecache', 'true'); catch; end
try set_param(blk, 'ipcore_useipmodelcache', 'true'); catch; end
try set_param(blk, 'wrapper_available', 'true'); catch; end
try set_param(blk, 'port_translation_map', '{ ''aclken'' => ''en'', ''aresetn'' => ''rst''}'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:rodinimport_config'); catch; end


% --- Instanciar IFFT9_3 ---
blk = [caminho_sub, '/IFFT9_3'];
add_block('hdlDSPIP/Fast Fourier Transform 9.1 ', blk, 'Position', [395, 1222, 695, 1623]);
try set_param(blk, 'transform_length', str_N,...
'number_of_stages_using_block_ram_for_data_and_phase_factors', '0'); catch; end
try set_param(blk, 'target_clock_frequency', 'f_block'); catch; end
try set_param(blk, 'target_data_throughput', '50'); catch; end
try set_param(blk, 'implementation_options', 'pipelined_streaming_io'); catch; end
try set_param(blk, 'run_time_configurable_transform_length', 'off'); catch; end
try set_param(blk, 'enable_ssr', 'off'); catch; end
try set_param(blk, 'super_sample_rates', '1'); catch; end
try set_param(blk, 'data_format', 'fixed_point'); catch; end
try set_param(blk, 'phase_factor_width', '16'); catch; end
try set_param(blk, 'scaling_options', 'scaled'); catch; end
try set_param(blk, 'rounding_modes', 'convergent_rounding'); catch; end
try set_param(blk, 'aclken', 'off'); catch; end
try set_param(blk, 'aresetn', 'on'); catch; end
try set_param(blk, 'output_ordering', 'natural_order'); catch; end
try set_param(blk, 'cyclic_prefix_insertion', 'off'); catch; end
try set_param(blk, 'throttle_scheme', 'nonrealtime'); catch; end
try set_param(blk, 'xk_index', 'off'); catch; end
try set_param(blk, 'ovflo', 'off'); catch; end
try set_param(blk, 'trim_axipin_name', 'off'); catch; end
try set_param(blk, 'memory_options_data', 'block_ram'); catch; end
try set_param(blk, 'memory_options_phase_factors', 'block_ram'); catch; end
try set_param(blk, 'memory_options_reorder', 'block_ram'); catch; end
try set_param(blk, 'memory_options_hybrid', 'off'); catch; end
try set_param(blk, 'complex_mult_type', 'use_mults_performance'); catch; end
try set_param(blk, 'butterfly_type', 'use_luts'); catch; end
try set_param(blk, 'simulation_type', 'hybrid_sim'); catch; end
try set_param(blk, 'simulation_model', 'sysgen:xfftv9_cmodel'); catch; end
try set_param(blk, 'data_path_portlist', '{ ''s_axis_data_tdata'', ''m_axis_data_tdata'', ''m_axis_status_tdata'', ''event_fft_overflow'' }'); catch; end
try set_param(blk, 'channels', '1'); catch; end
try set_param(blk, 'input_ordering', 'natural_order'); catch; end
try set_param(blk, 'xl_use_area', 'off'); catch; end
try set_param(blk, 'xl_area', '[0,0,0,0,0,0,0]'); catch; end
try set_param(blk, 'input_width', '16'); catch; end
try set_param(blk, 'ip_name', 'Fast Fourier Transform'); catch; end
try set_param(blk, 'ip_version', '9.1'); catch; end
try set_param(blk, 'dsptool_ready', 'true'); catch; end
try set_param(blk, 'ipcore_usecache', 'true'); catch; end
try set_param(blk, 'ipcore_useipmodelcache', 'true'); catch; end
try set_param(blk, 'wrapper_available', 'true'); catch; end
try set_param(blk, 'port_translation_map', '{ ''aclken'' => ''en'', ''aresetn'' => ''rst''}'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:rodinimport_config'); catch; end


% --- Instanciar IFFT9_4 ---
blk = [caminho_sub, '/IFFT9_4'];
add_block('hdlDSPIP/Fast Fourier Transform 9.1 ', blk, 'Position', [395, 1827, 695, 2228]);
try set_param(blk, 'transform_length', str_N,...
'number_of_stages_using_block_ram_for_data_and_phase_factors', '0'); catch; end
try set_param(blk, 'target_clock_frequency', 'f_block'); catch; end
try set_param(blk, 'target_data_throughput', '50'); catch; end
try set_param(blk, 'implementation_options', 'pipelined_streaming_io'); catch; end
try set_param(blk, 'run_time_configurable_transform_length', 'off'); catch; end
try set_param(blk, 'enable_ssr', 'off'); catch; end
try set_param(blk, 'super_sample_rates', '1'); catch; end
try set_param(blk, 'data_format', 'fixed_point'); catch; end
try set_param(blk, 'phase_factor_width', '16'); catch; end
try set_param(blk, 'scaling_options', 'scaled'); catch; end
try set_param(blk, 'rounding_modes', 'convergent_rounding'); catch; end
try set_param(blk, 'aclken', 'off'); catch; end
try set_param(blk, 'aresetn', 'on'); catch; end
try set_param(blk, 'output_ordering', 'natural_order'); catch; end
try set_param(blk, 'cyclic_prefix_insertion', 'off'); catch; end
try set_param(blk, 'throttle_scheme', 'nonrealtime'); catch; end
try set_param(blk, 'xk_index', 'off'); catch; end
try set_param(blk, 'ovflo', 'off'); catch; end
try set_param(blk, 'trim_axipin_name', 'off'); catch; end
try set_param(blk, 'memory_options_data', 'block_ram'); catch; end
try set_param(blk, 'memory_options_phase_factors', 'block_ram'); catch; end
try set_param(blk, 'memory_options_reorder', 'block_ram'); catch; end
try set_param(blk, 'memory_options_hybrid', 'off'); catch; end
try set_param(blk, 'complex_mult_type', 'use_mults_performance'); catch; end
try set_param(blk, 'butterfly_type', 'use_luts'); catch; end
try set_param(blk, 'simulation_type', 'hybrid_sim'); catch; end
try set_param(blk, 'simulation_model', 'sysgen:xfftv9_cmodel'); catch; end
try set_param(blk, 'data_path_portlist', '{ ''s_axis_data_tdata'', ''m_axis_data_tdata'', ''m_axis_status_tdata'', ''event_fft_overflow'' }'); catch; end
try set_param(blk, 'channels', '1'); catch; end
try set_param(blk, 'input_ordering', 'natural_order'); catch; end
try set_param(blk, 'xl_use_area', 'off'); catch; end
try set_param(blk, 'xl_area', '[0,0,0,0,0,0,0]'); catch; end
try set_param(blk, 'input_width', '16'); catch; end
try set_param(blk, 'ip_name', 'Fast Fourier Transform'); catch; end
try set_param(blk, 'ip_version', '9.1'); catch; end
try set_param(blk, 'dsptool_ready', 'true'); catch; end
try set_param(blk, 'ipcore_usecache', 'true'); catch; end
try set_param(blk, 'ipcore_useipmodelcache', 'true'); catch; end
try set_param(blk, 'wrapper_available', 'true'); catch; end
try set_param(blk, 'port_translation_map', '{ ''aclken'' => ''en'', ''aresetn'' => ''rst''}'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:rodinimport_config'); catch; end


% --- Instanciar IFFT9_5 ---
blk = [caminho_sub, '/IFFT9_5'];
add_block('hdlDSPIP/Fast Fourier Transform 9.1 ', blk, 'Position', [395, 2457, 695, 2858]);
try set_param(blk, 'transform_length', str_N,...
'number_of_stages_using_block_ram_for_data_and_phase_factors', '0'); catch; end
try set_param(blk, 'target_clock_frequency', 'f_block'); catch; end
try set_param(blk, 'target_data_throughput', '50'); catch; end
try set_param(blk, 'implementation_options', 'pipelined_streaming_io'); catch; end
try set_param(blk, 'run_time_configurable_transform_length', 'off'); catch; end
try set_param(blk, 'enable_ssr', 'off'); catch; end
try set_param(blk, 'super_sample_rates', '1'); catch; end
try set_param(blk, 'data_format', 'fixed_point'); catch; end
try set_param(blk, 'phase_factor_width', '16'); catch; end
try set_param(blk, 'scaling_options', 'scaled'); catch; end
try set_param(blk, 'rounding_modes', 'convergent_rounding'); catch; end
try set_param(blk, 'aclken', 'off'); catch; end
try set_param(blk, 'aresetn', 'on'); catch; end
try set_param(blk, 'output_ordering', 'natural_order'); catch; end
try set_param(blk, 'cyclic_prefix_insertion', 'off'); catch; end
try set_param(blk, 'throttle_scheme', 'nonrealtime'); catch; end
try set_param(blk, 'xk_index', 'off'); catch; end
try set_param(blk, 'ovflo', 'off'); catch; end
try set_param(blk, 'trim_axipin_name', 'off'); catch; end
try set_param(blk, 'memory_options_data', 'block_ram'); catch; end
try set_param(blk, 'memory_options_phase_factors', 'block_ram'); catch; end
try set_param(blk, 'memory_options_reorder', 'block_ram'); catch; end
try set_param(blk, 'memory_options_hybrid', 'off'); catch; end
try set_param(blk, 'complex_mult_type', 'use_mults_performance'); catch; end
try set_param(blk, 'butterfly_type', 'use_luts'); catch; end
try set_param(blk, 'simulation_type', 'hybrid_sim'); catch; end
try set_param(blk, 'simulation_model', 'sysgen:xfftv9_cmodel'); catch; end
try set_param(blk, 'data_path_portlist', '{ ''s_axis_data_tdata'', ''m_axis_data_tdata'', ''m_axis_status_tdata'', ''event_fft_overflow'' }'); catch; end
try set_param(blk, 'channels', '1'); catch; end
try set_param(blk, 'input_ordering', 'natural_order'); catch; end
try set_param(blk, 'xl_use_area', 'off'); catch; end
try set_param(blk, 'xl_area', '[0,0,0,0,0,0,0]'); catch; end
try set_param(blk, 'input_width', '16'); catch; end
try set_param(blk, 'ip_name', 'Fast Fourier Transform'); catch; end
try set_param(blk, 'ip_version', '9.1'); catch; end
try set_param(blk, 'dsptool_ready', 'true'); catch; end
try set_param(blk, 'ipcore_usecache', 'true'); catch; end
try set_param(blk, 'ipcore_useipmodelcache', 'true'); catch; end
try set_param(blk, 'wrapper_available', 'true'); catch; end
try set_param(blk, 'port_translation_map', '{ ''aclken'' => ''en'', ''aresetn'' => ''rst''}'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:rodinimport_config'); catch; end


% --- Instanciar IFFT9_6 ---
blk = [caminho_sub, '/IFFT9_6'];
add_block('hdlDSPIP/Fast Fourier Transform 9.1 ', blk, 'Position', [395, 3117, 695, 3518]);
try set_param(blk, 'transform_length', str_N,...
'number_of_stages_using_block_ram_for_data_and_phase_factors', '0'); catch; end
try set_param(blk, 'target_clock_frequency', 'f_block'); catch; end
try set_param(blk, 'target_data_throughput', '50'); catch; end
try set_param(blk, 'implementation_options', 'pipelined_streaming_io'); catch; end
try set_param(blk, 'run_time_configurable_transform_length', 'off'); catch; end
try set_param(blk, 'enable_ssr', 'off'); catch; end
try set_param(blk, 'super_sample_rates', '1'); catch; end
try set_param(blk, 'data_format', 'fixed_point'); catch; end
try set_param(blk, 'phase_factor_width', '16'); catch; end
try set_param(blk, 'scaling_options', 'scaled'); catch; end
try set_param(blk, 'rounding_modes', 'convergent_rounding'); catch; end
try set_param(blk, 'aclken', 'off'); catch; end
try set_param(blk, 'aresetn', 'on'); catch; end
try set_param(blk, 'output_ordering', 'natural_order'); catch; end
try set_param(blk, 'cyclic_prefix_insertion', 'off'); catch; end
try set_param(blk, 'throttle_scheme', 'nonrealtime'); catch; end
try set_param(blk, 'xk_index', 'off'); catch; end
try set_param(blk, 'ovflo', 'off'); catch; end
try set_param(blk, 'trim_axipin_name', 'off'); catch; end
try set_param(blk, 'memory_options_data', 'block_ram'); catch; end
try set_param(blk, 'memory_options_phase_factors', 'block_ram'); catch; end
try set_param(blk, 'memory_options_reorder', 'block_ram'); catch; end
try set_param(blk, 'memory_options_hybrid', 'off'); catch; end
try set_param(blk, 'complex_mult_type', 'use_mults_performance'); catch; end
try set_param(blk, 'butterfly_type', 'use_luts'); catch; end
try set_param(blk, 'simulation_type', 'hybrid_sim'); catch; end
try set_param(blk, 'simulation_model', 'sysgen:xfftv9_cmodel'); catch; end
try set_param(blk, 'data_path_portlist', '{ ''s_axis_data_tdata'', ''m_axis_data_tdata'', ''m_axis_status_tdata'', ''event_fft_overflow'' }'); catch; end
try set_param(blk, 'channels', '1'); catch; end
try set_param(blk, 'input_ordering', 'natural_order'); catch; end
try set_param(blk, 'xl_use_area', 'off'); catch; end
try set_param(blk, 'xl_area', '[0,0,0,0,0,0,0]'); catch; end
try set_param(blk, 'input_width', '16'); catch; end
try set_param(blk, 'ip_name', 'Fast Fourier Transform'); catch; end
try set_param(blk, 'ip_version', '9.1'); catch; end
try set_param(blk, 'dsptool_ready', 'true'); catch; end
try set_param(blk, 'ipcore_usecache', 'true'); catch; end
try set_param(blk, 'ipcore_useipmodelcache', 'true'); catch; end
try set_param(blk, 'wrapper_available', 'true'); catch; end
try set_param(blk, 'port_translation_map', '{ ''aclken'' => ''en'', ''aresetn'' => ''rst''}'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:rodinimport_config'); catch; end


% --- Instanciar IFFT9_7 ---
blk = [caminho_sub, '/IFFT9_7'];
add_block('hdlDSPIP/Fast Fourier Transform 9.1 ', blk, 'Position', [395, 3717, 695, 4118]);
try set_param(blk, 'transform_length', str_N,...
'number_of_stages_using_block_ram_for_data_and_phase_factors', '0'); catch; end
try set_param(blk, 'target_clock_frequency', 'f_block'); catch; end
try set_param(blk, 'target_data_throughput', '50'); catch; end
try set_param(blk, 'implementation_options', 'pipelined_streaming_io'); catch; end
try set_param(blk, 'run_time_configurable_transform_length', 'off'); catch; end
try set_param(blk, 'enable_ssr', 'off'); catch; end
try set_param(blk, 'super_sample_rates', '1'); catch; end
try set_param(blk, 'data_format', 'fixed_point'); catch; end
try set_param(blk, 'phase_factor_width', '16'); catch; end
try set_param(blk, 'scaling_options', 'scaled'); catch; end
try set_param(blk, 'rounding_modes', 'convergent_rounding'); catch; end
try set_param(blk, 'aclken', 'off'); catch; end
try set_param(blk, 'aresetn', 'on'); catch; end
try set_param(blk, 'output_ordering', 'natural_order'); catch; end
try set_param(blk, 'cyclic_prefix_insertion', 'off'); catch; end
try set_param(blk, 'throttle_scheme', 'nonrealtime'); catch; end
try set_param(blk, 'xk_index', 'off'); catch; end
try set_param(blk, 'ovflo', 'off'); catch; end
try set_param(blk, 'trim_axipin_name', 'off'); catch; end
try set_param(blk, 'memory_options_data', 'block_ram'); catch; end
try set_param(blk, 'memory_options_phase_factors', 'block_ram'); catch; end
try set_param(blk, 'memory_options_reorder', 'block_ram'); catch; end
try set_param(blk, 'memory_options_hybrid', 'off'); catch; end
try set_param(blk, 'complex_mult_type', 'use_mults_performance'); catch; end
try set_param(blk, 'butterfly_type', 'use_luts'); catch; end
try set_param(blk, 'simulation_type', 'hybrid_sim'); catch; end
try set_param(blk, 'simulation_model', 'sysgen:xfftv9_cmodel'); catch; end
try set_param(blk, 'data_path_portlist', '{ ''s_axis_data_tdata'', ''m_axis_data_tdata'', ''m_axis_status_tdata'', ''event_fft_overflow'' }'); catch; end
try set_param(blk, 'channels', '1'); catch; end
try set_param(blk, 'input_ordering', 'natural_order'); catch; end
try set_param(blk, 'xl_use_area', 'off'); catch; end
try set_param(blk, 'xl_area', '[0,0,0,0,0,0,0]'); catch; end
try set_param(blk, 'input_width', '16'); catch; end
try set_param(blk, 'ip_name', 'Fast Fourier Transform'); catch; end
try set_param(blk, 'ip_version', '9.1'); catch; end
try set_param(blk, 'dsptool_ready', 'true'); catch; end
try set_param(blk, 'ipcore_usecache', 'true'); catch; end
try set_param(blk, 'ipcore_useipmodelcache', 'true'); catch; end
try set_param(blk, 'wrapper_available', 'true'); catch; end
try set_param(blk, 'port_translation_map', '{ ''aclken'' => ''en'', ''aresetn'' => ''rst''}'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:rodinimport_config'); catch; end


% --- Instanciar IFFT9_8 ---
blk = [caminho_sub, '/IFFT9_8'];
add_block('hdlDSPIP/Fast Fourier Transform 9.1 ', blk, 'Position', [395, 4347, 695, 4748]);
try set_param(blk, 'transform_length', str_N,...
'number_of_stages_using_block_ram_for_data_and_phase_factors', '0'); catch; end
try set_param(blk, 'target_clock_frequency', 'f_block'); catch; end
try set_param(blk, 'target_data_throughput', '50'); catch; end
try set_param(blk, 'implementation_options', 'pipelined_streaming_io'); catch; end
try set_param(blk, 'run_time_configurable_transform_length', 'off'); catch; end
try set_param(blk, 'enable_ssr', 'off'); catch; end
try set_param(blk, 'super_sample_rates', '1'); catch; end
try set_param(blk, 'data_format', 'fixed_point'); catch; end
try set_param(blk, 'phase_factor_width', '16'); catch; end
try set_param(blk, 'scaling_options', 'scaled'); catch; end
try set_param(blk, 'rounding_modes', 'convergent_rounding'); catch; end
try set_param(blk, 'aclken', 'off'); catch; end
try set_param(blk, 'aresetn', 'on'); catch; end
try set_param(blk, 'output_ordering', 'natural_order'); catch; end
try set_param(blk, 'cyclic_prefix_insertion', 'off'); catch; end
try set_param(blk, 'throttle_scheme', 'nonrealtime'); catch; end
try set_param(blk, 'xk_index', 'off'); catch; end
try set_param(blk, 'ovflo', 'off'); catch; end
try set_param(blk, 'trim_axipin_name', 'off'); catch; end
try set_param(blk, 'memory_options_data', 'block_ram'); catch; end
try set_param(blk, 'memory_options_phase_factors', 'block_ram'); catch; end
try set_param(blk, 'memory_options_reorder', 'block_ram'); catch; end
try set_param(blk, 'memory_options_hybrid', 'off'); catch; end
try set_param(blk, 'complex_mult_type', 'use_mults_performance'); catch; end
try set_param(blk, 'butterfly_type', 'use_luts'); catch; end
try set_param(blk, 'simulation_type', 'hybrid_sim'); catch; end
try set_param(blk, 'simulation_model', 'sysgen:xfftv9_cmodel'); catch; end
try set_param(blk, 'data_path_portlist', '{ ''s_axis_data_tdata'', ''m_axis_data_tdata'', ''m_axis_status_tdata'', ''event_fft_overflow'' }'); catch; end
try set_param(blk, 'channels', '1'); catch; end
try set_param(blk, 'input_ordering', 'natural_order'); catch; end
try set_param(blk, 'xl_use_area', 'off'); catch; end
try set_param(blk, 'xl_area', '[0,0,0,0,0,0,0]'); catch; end
try set_param(blk, 'input_width', '16'); catch; end
try set_param(blk, 'ip_name', 'Fast Fourier Transform'); catch; end
try set_param(blk, 'ip_version', '9.1'); catch; end
try set_param(blk, 'dsptool_ready', 'true'); catch; end
try set_param(blk, 'ipcore_usecache', 'true'); catch; end
try set_param(blk, 'ipcore_useipmodelcache', 'true'); catch; end
try set_param(blk, 'wrapper_available', 'true'); catch; end
try set_param(blk, 'port_translation_map', '{ ''aclken'' => ''en'', ''aresetn'' => ''rst''}'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:rodinimport_config'); catch; end


% --- Instanciar Logical ---
blk = [caminho_sub, '/Logical'];
add_block('hdlBasic/Logical', blk, 'Position', [-5, 437, 45, 468]);
try set_param(blk, 'logical_function', 'NAND'); catch; end
try set_param(blk, 'inputs', '2'); catch; end
try set_param(blk, 'en', 'off'); catch; end
try set_param(blk, 'latency', '0'); catch; end
try set_param(blk, 'precision', 'Full'); catch; end
try set_param(blk, 'arith_type', 'Unsigned'); catch; end
try set_param(blk, 'bin_pt', '0'); catch; end
try set_param(blk, 'n_bits', '16'); catch; end
try set_param(blk, 'align_bp', 'on'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Logical_config'); catch; end

% --- Instanciar READY_AND ---
blk = [caminho_sub, '/READY_AND'];
add_block('hdlBasic/Logical', blk, 'Position', [1320, 327, 1380, 483]);
try set_param(blk, 'logical_function', 'AND'); catch; end
try set_param(blk, 'inputs', '8'); catch; end
try set_param(blk, 'en', 'off'); catch; end
try set_param(blk, 'latency', '0'); catch; end
try set_param(blk, 'precision', 'Full'); catch; end
try set_param(blk, 'arith_type', 'Unsigned'); catch; end
try set_param(blk, 'bin_pt', '0'); catch; end
try set_param(blk, 'n_bits', '16'); catch; end
try set_param(blk, 'align_bp', 'on'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Logical_config'); catch; end

% --- Instanciar Reinterpret ---
blk = [caminho_sub, '/Reinterpret'];
add_block('hdlBasic/Reinterpret', blk, 'Position', [750, 141, 805, 159]);
try set_param(blk, 'force_arith_type', 'on'); catch; end
try set_param(blk, 'arith_type', 'Unsigned'); catch; end
try set_param(blk, 'force_bin_pt', 'on'); catch; end
try set_param(blk, 'bin_pt', '0'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Reinterpret_config'); catch; end

% --- Instanciar Reinterpret1 ---
blk = [caminho_sub, '/Reinterpret1'];
add_block('hdlBasic/Reinterpret', blk, 'Position', [-40, 819, 25, 851]);
try set_param(blk, 'force_arith_type', 'on'); catch; end
try set_param(blk, 'arith_type', 'Signed  (2''s comp)'); catch; end
try set_param(blk, 'force_bin_pt', 'on'); catch; end
try set_param(blk, 'bin_pt', '15'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Reinterpret_config'); catch; end

% --- Instanciar Reinterpret10 ---
blk = [caminho_sub, '/Reinterpret10'];
add_block('hdlBasic/Reinterpret', blk, 'Position', [-40, 2599, 25, 2631]);
try set_param(blk, 'force_arith_type', 'on'); catch; end
try set_param(blk, 'arith_type', 'Signed  (2''s comp)'); catch; end
try set_param(blk, 'force_bin_pt', 'on'); catch; end
try set_param(blk, 'bin_pt', '15'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Reinterpret_config'); catch; end

% --- Instanciar Reinterpret11 ---
blk = [caminho_sub, '/Reinterpret11'];
add_block('hdlBasic/Reinterpret', blk, 'Position', [-40, 3304, 25, 3336]);
try set_param(blk, 'force_arith_type', 'on'); catch; end
try set_param(blk, 'arith_type', 'Signed  (2''s comp)'); catch; end
try set_param(blk, 'force_bin_pt', 'on'); catch; end
try set_param(blk, 'bin_pt', '15'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Reinterpret_config'); catch; end

% --- Instanciar Reinterpret12 ---
blk = [caminho_sub, '/Reinterpret12'];
add_block('hdlBasic/Reinterpret', blk, 'Position', [-40, 3259, 25, 3291]);
try set_param(blk, 'force_arith_type', 'on'); catch; end
try set_param(blk, 'arith_type', 'Signed  (2''s comp)'); catch; end
try set_param(blk, 'force_bin_pt', 'on'); catch; end
try set_param(blk, 'bin_pt', '15'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Reinterpret_config'); catch; end

% --- Instanciar Reinterpret13 ---
blk = [caminho_sub, '/Reinterpret13'];
add_block('hdlBasic/Reinterpret', blk, 'Position', [-40, 3904, 25, 3936]);
try set_param(blk, 'force_arith_type', 'on'); catch; end
try set_param(blk, 'arith_type', 'Signed  (2''s comp)'); catch; end
try set_param(blk, 'force_bin_pt', 'on'); catch; end
try set_param(blk, 'bin_pt', '15'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Reinterpret_config'); catch; end

% --- Instanciar Reinterpret14 ---
blk = [caminho_sub, '/Reinterpret14'];
add_block('hdlBasic/Reinterpret', blk, 'Position', [-40, 3859, 25, 3891]);
try set_param(blk, 'force_arith_type', 'on'); catch; end
try set_param(blk, 'arith_type', 'Signed  (2''s comp)'); catch; end
try set_param(blk, 'force_bin_pt', 'on'); catch; end
try set_param(blk, 'bin_pt', '15'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Reinterpret_config'); catch; end

% --- Instanciar Reinterpret15 ---
blk = [caminho_sub, '/Reinterpret15'];
add_block('hdlBasic/Reinterpret', blk, 'Position', [-40, 4534, 25, 4566]);
try set_param(blk, 'force_arith_type', 'on'); catch; end
try set_param(blk, 'arith_type', 'Signed  (2''s comp)'); catch; end
try set_param(blk, 'force_bin_pt', 'on'); catch; end
try set_param(blk, 'bin_pt', '15'); catch; end
try set_param(blk, 'XmcBlockStatus', '1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Reinterpret_config'); catch; end

% --- Instanciar Reinterpret16 ---
blk = [caminho_sub, '/Reinterpret16'];
add_block('hdlBasic/Reinterpret', blk, 'Position', [-40, 4489, 25, 4521]);
try set_param(blk, 'force_arith_type', 'on'); catch; end
try set_param(blk, 'arith_type', 'Signed  (2''s comp)'); catch; end
try set_param(blk, 'force_bin_pt', 'on'); catch; end
try set_param(blk, 'bin_pt', '15'); catch; end
try set_param(blk, 'block_config', 'sysgen:Reinterpret_config'); catch; end

% --- Instanciar Reinterpret17 ---
blk = [caminho_sub, '/Reinterpret17'];
add_block('hdlBasic/Reinterpret', blk, 'Position', [750, 174, 805, 196]);
try set_param(blk, 'force_arith_type', 'on'); catch; end
try set_param(blk, 'arith_type', 'Unsigned'); catch; end
try set_param(blk, 'force_bin_pt', 'on'); catch; end
try set_param(blk, 'bin_pt', '0'); catch; end
try set_param(blk, 'XmcBlockStatus', '1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Reinterpret_config'); catch; end

% --- Instanciar Reinterpret18 ---
blk = [caminho_sub, '/Reinterpret18'];
add_block('hdlBasic/Reinterpret', blk, 'Position', [830, 701, 885, 719]);
try set_param(blk, 'force_arith_type', 'on'); catch; end
try set_param(blk, 'arith_type', 'Unsigned'); catch; end
try set_param(blk, 'force_bin_pt', 'on'); catch; end
try set_param(blk, 'bin_pt', '0'); catch; end
try set_param(blk, 'XmcBlockStatus', '1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Reinterpret_config'); catch; end

% --- Instanciar Reinterpret19 ---
blk = [caminho_sub, '/Reinterpret19'];
add_block('hdlBasic/Reinterpret', blk, 'Position', [830, 734, 885, 756]);
try set_param(blk, 'force_arith_type', 'on'); catch; end
try set_param(blk, 'arith_type', 'Unsigned'); catch; end
try set_param(blk, 'force_bin_pt', 'on'); catch; end
try set_param(blk, 'bin_pt', '0'); catch; end
try set_param(blk, 'XmcBlockStatus', '1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Reinterpret_config'); catch; end

% --- Instanciar Reinterpret2 ---
blk = [caminho_sub, '/Reinterpret2'];
add_block('hdlBasic/Reinterpret', blk, 'Position', [-40, 774, 25, 806]);
try set_param(blk, 'force_arith_type', 'on'); catch; end
try set_param(blk, 'arith_type', 'Signed  (2''s comp)'); catch; end
try set_param(blk, 'force_bin_pt', 'on'); catch; end
try set_param(blk, 'bin_pt', '15'); catch; end
try set_param(blk, 'XmcBlockStatus', '1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Reinterpret_config'); catch; end

% --- Instanciar Reinterpret20 ---
blk = [caminho_sub, '/Reinterpret20'];
add_block('hdlBasic/Reinterpret', blk, 'Position', [830, 1291, 885, 1309]);
try set_param(blk, 'force_arith_type', 'on'); catch; end
try set_param(blk, 'arith_type', 'Unsigned'); catch; end
try set_param(blk, 'force_bin_pt', 'on'); catch; end
try set_param(blk, 'bin_pt', '0'); catch; end
try set_param(blk, 'XmcBlockStatus', '1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Reinterpret_config'); catch; end

% --- Instanciar Reinterpret21 ---
blk = [caminho_sub, '/Reinterpret21'];
add_block('hdlBasic/Reinterpret', blk, 'Position', [830, 1324, 885, 1346]);
try set_param(blk, 'force_arith_type', 'on'); catch; end
try set_param(blk, 'arith_type', 'Unsigned'); catch; end
try set_param(blk, 'force_bin_pt', 'on'); catch; end
try set_param(blk, 'bin_pt', '0'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Reinterpret_config'); catch; end

% --- Instanciar Reinterpret22 ---
blk = [caminho_sub, '/Reinterpret22'];
add_block('hdlBasic/Reinterpret', blk, 'Position', [830, 1896, 885, 1914]);
try set_param(blk, 'force_arith_type', 'on'); catch; end
try set_param(blk, 'arith_type', 'Unsigned'); catch; end
try set_param(blk, 'force_bin_pt', 'on'); catch; end
try set_param(blk, 'bin_pt', '0'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Reinterpret_config'); catch; end

% --- Instanciar Reinterpret23 ---
blk = [caminho_sub, '/Reinterpret23'];
add_block('hdlBasic/Reinterpret', blk, 'Position', [830, 1929, 885, 1951]);
try set_param(blk, 'force_arith_type', 'on'); catch; end
try set_param(blk, 'arith_type', 'Unsigned'); catch; end
try set_param(blk, 'force_bin_pt', 'on'); catch; end
try set_param(blk, 'bin_pt', '0'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Reinterpret_config'); catch; end

% --- Instanciar Reinterpret24 ---
blk = [caminho_sub, '/Reinterpret24'];
add_block('hdlBasic/Reinterpret', blk, 'Position', [830, 2526, 885, 2544]);
try set_param(blk, 'force_arith_type', 'on'); catch; end
try set_param(blk, 'arith_type', 'Unsigned'); catch; end
try set_param(blk, 'force_bin_pt', 'on'); catch; end
try set_param(blk, 'bin_pt', '0'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Reinterpret_config'); catch; end

% --- Instanciar Reinterpret25 ---
blk = [caminho_sub, '/Reinterpret25'];
add_block('hdlBasic/Reinterpret', blk, 'Position', [830, 2559, 885, 2581]);
try set_param(blk, 'force_arith_type', 'on'); catch; end
try set_param(blk, 'arith_type', 'Unsigned'); catch; end
try set_param(blk, 'force_bin_pt', 'on'); catch; end
try set_param(blk, 'bin_pt', '0'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Reinterpret_config'); catch; end

% --- Instanciar Reinterpret26 ---
blk = [caminho_sub, '/Reinterpret26'];
add_block('hdlBasic/Reinterpret', blk, 'Position', [830, 3186, 885, 3204]);
try set_param(blk, 'force_arith_type', 'on'); catch; end
try set_param(blk, 'arith_type', 'Unsigned'); catch; end
try set_param(blk, 'force_bin_pt', 'on'); catch; end
try set_param(blk, 'bin_pt', '0'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Reinterpret_config'); catch; end

% --- Instanciar Reinterpret27 ---
blk = [caminho_sub, '/Reinterpret27'];
add_block('hdlBasic/Reinterpret', blk, 'Position', [830, 3219, 885, 3241]);
try set_param(blk, 'force_arith_type', 'on'); catch; end
try set_param(blk, 'arith_type', 'Unsigned'); catch; end
try set_param(blk, 'force_bin_pt', 'on'); catch; end
try set_param(blk, 'bin_pt', '0'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Reinterpret_config'); catch; end

% --- Instanciar Reinterpret28 ---
blk = [caminho_sub, '/Reinterpret28'];
add_block('hdlBasic/Reinterpret', blk, 'Position', [830, 3786, 885, 3804]);
try set_param(blk, 'force_arith_type', 'on'); catch; end
try set_param(blk, 'arith_type', 'Unsigned'); catch; end
try set_param(blk, 'force_bin_pt', 'on'); catch; end
try set_param(blk, 'bin_pt', '0'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Reinterpret_config'); catch; end

% --- Instanciar Reinterpret29 ---
blk = [caminho_sub, '/Reinterpret29'];
add_block('hdlBasic/Reinterpret', blk, 'Position', [830, 3819, 885, 3841]);
try set_param(blk, 'force_arith_type', 'on'); catch; end
try set_param(blk, 'arith_type', 'Unsigned'); catch; end
try set_param(blk, 'force_bin_pt', 'on'); catch; end
try set_param(blk, 'bin_pt', '0'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Reinterpret_config'); catch; end

% --- Instanciar Reinterpret3 ---
blk = [caminho_sub, '/Reinterpret3'];
add_block('hdlBasic/Reinterpret', blk, 'Position', [-40, 1409, 25, 1441]);
try set_param(blk, 'force_arith_type', 'on'); catch; end
try set_param(blk, 'arith_type', 'Signed  (2''s comp)'); catch; end
try set_param(blk, 'force_bin_pt', 'on'); catch; end
try set_param(blk, 'bin_pt', '15'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Reinterpret_config'); catch; end

% --- Instanciar Reinterpret30 ---
blk = [caminho_sub, '/Reinterpret30'];
add_block('hdlBasic/Reinterpret', blk, 'Position', [825, 4416, 880, 4434]);
try set_param(blk, 'force_arith_type', 'on'); catch; end
try set_param(blk, 'arith_type', 'Unsigned'); catch; end
try set_param(blk, 'force_bin_pt', 'on'); catch; end
try set_param(blk, 'bin_pt', '0'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Reinterpret_config'); catch; end

% --- Instanciar Reinterpret31 ---
blk = [caminho_sub, '/Reinterpret31'];
add_block('hdlBasic/Reinterpret', blk, 'Position', [825, 4449, 880, 4471]);
try set_param(blk, 'force_arith_type', 'on'); catch; end
try set_param(blk, 'arith_type', 'Unsigned'); catch; end
try set_param(blk, 'force_bin_pt', 'on'); catch; end
try set_param(blk, 'bin_pt', '0'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Reinterpret_config'); catch; end

% --- Instanciar Reinterpret4 ---
blk = [caminho_sub, '/Reinterpret4'];
add_block('hdlBasic/Reinterpret', blk, 'Position', [-40, 1364, 25, 1396]);
try set_param(blk, 'force_arith_type', 'on'); catch; end
try set_param(blk, 'arith_type', 'Signed  (2''s comp)'); catch; end
try set_param(blk, 'force_bin_pt', 'on'); catch; end
try set_param(blk, 'bin_pt', '15'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Reinterpret_config'); catch; end

% --- Instanciar Reinterpret5 ---
blk = [caminho_sub, '/Reinterpret5'];
add_block('hdlBasic/Reinterpret', blk, 'Position', [-40, 2014, 25, 2046]);
try set_param(blk, 'force_arith_type', 'on'); catch; end
try set_param(blk, 'arith_type', 'Signed  (2''s comp)'); catch; end
try set_param(blk, 'force_bin_pt', 'on'); catch; end
try set_param(blk, 'bin_pt', '15'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Reinterpret_config'); catch; end

% --- Instanciar Reinterpret6 ---
blk = [caminho_sub, '/Reinterpret6'];
add_block('hdlBasic/Reinterpret', blk, 'Position', [135, 259, 200, 291]);
try set_param(blk, 'force_arith_type', 'on'); catch; end
try set_param(blk, 'arith_type', 'Signed  (2''s comp)'); catch; end
try set_param(blk, 'force_bin_pt', 'on'); catch; end
try set_param(blk, 'bin_pt', '15'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Reinterpret_config'); catch; end

% --- Instanciar Reinterpret7 ---
blk = [caminho_sub, '/Reinterpret7'];
add_block('hdlBasic/Reinterpret', blk, 'Position', [135, 214, 200, 246]);
try set_param(blk, 'force_arith_type', 'on'); catch; end
try set_param(blk, 'arith_type', 'Signed  (2''s comp)'); catch; end
try set_param(blk, 'force_bin_pt', 'on'); catch; end
try set_param(blk, 'bin_pt', '15'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Reinterpret_config'); catch; end

% --- Instanciar Reinterpret8 ---
blk = [caminho_sub, '/Reinterpret8'];
add_block('hdlBasic/Reinterpret', blk, 'Position', [-40, 1969, 25, 2001]);
try set_param(blk, 'force_arith_type', 'on'); catch; end
try set_param(blk, 'arith_type', 'Signed  (2''s comp)'); catch; end
try set_param(blk, 'force_bin_pt', 'on'); catch; end
try set_param(blk, 'bin_pt', '15'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Reinterpret_config'); catch; end

% --- Instanciar Reinterpret9 ---
blk = [caminho_sub, '/Reinterpret9'];
add_block('hdlBasic/Reinterpret', blk, 'Position', [-40, 2644, 25, 2676]);
try set_param(blk, 'force_arith_type', 'on'); catch; end
try set_param(blk, 'arith_type', 'Signed  (2''s comp)'); catch; end
try set_param(blk, 'force_bin_pt', 'on'); catch; end
try set_param(blk, 'bin_pt', '15'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Reinterpret_config'); catch; end

% --- CÁLCULO DINÂMICO DO SCALING SCHEDULE (IFFT 1/N) ---
L = log2(N);                % Total de bit-shifts necessários (ex: se N=32, L=5)
num_pares = ceil(L / 2);     % Quantidade de estágios de bits necessários
n_bits_scale = num_pares * 2;% Número total de bits (sempre par, ex: 6 bits)

num_10_pairs = floor(L / 2); % Quantos estágios vão dividir por 4 (bit mask '10')
has_01_pair = mod(L, 2);     % Se L for ímpar, precisamos de um estágio que divida por 2 (bit mask '01')

% Reconstrução do valor decimal com base nos pesos binários de cada par (base 4)
val_const = 0;
for idx = 0:(num_10_pairs - 1)
    val_const = val_const + 2 * (4^idx); % Injeta o par '10' (valor 2) na posição do estágio
end

if has_01_pair
    val_const = val_const + 1 * (4^num_10_pairs); % Injeta o par '01' (valor 1) no último estágio
end
str_n_bits = num2str(n_bits_scale);
str_const = num2str(val_const);

% --- Instanciar SCALE_Val ---
blk = [caminho_sub, '/SCALE_Val'];
add_block('hdlBasic/Constant', blk, 'Position', [260, 80, 310, 110]);
try set_param(blk, 'const', str_const); catch; end
try set_param(blk, 'gui_display_data_type', 'Fixed-point'); catch; end
try set_param(blk, 'arith_type', 'Unsigned'); catch; end
try set_param(blk, 'bin_pt', '0'); catch; end
try set_param(blk, 'n_bits', str_n_bits); catch; end
try set_param(blk, 'explicit_period', 'on'); catch; end
try set_param(blk, 'period', 'T_sim'); catch; end
try set_param(blk, 'XmcBlockStatus', '1'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Constant_config'); catch; end

% --- Instanciar Slice_Imag1 ---
blk = [caminho_sub, '/Slice_Imag1'];
add_block('hdlBasic/Slice', blk, 'Position', [-115, 775, -75, 805]);
try set_param(blk, 'nbits', '16'); catch; end
try set_param(blk, 'boolean_output', 'off'); catch; end
try set_param(blk, 'mode', 'Upper Bit Location + Width'); catch; end
try set_param(blk, 'bit1', '0'); catch; end
try set_param(blk, 'base1', 'MSB of Input'); catch; end
try set_param(blk, 'bit0', '0'); catch; end
try set_param(blk, 'base0', 'LSB of Input'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Slice_config'); catch; end

% --- Instanciar Slice_Imag2 ---
blk = [caminho_sub, '/Slice_Imag2'];
add_block('hdlBasic/Slice', blk, 'Position', [40, 215, 80, 245]);
try set_param(blk, 'nbits', '16'); catch; end
try set_param(blk, 'boolean_output', 'off'); catch; end
try set_param(blk, 'mode', 'Upper Bit Location + Width'); catch; end
try set_param(blk, 'bit1', '0'); catch; end
try set_param(blk, 'base1', 'MSB of Input'); catch; end
try set_param(blk, 'bit0', '0'); catch; end
try set_param(blk, 'base0', 'LSB of Input'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Slice_config'); catch; end

% --- Instanciar Slice_Imag3 ---
blk = [caminho_sub, '/Slice_Imag3'];
add_block('hdlBasic/Slice', blk, 'Position', [-115, 1365, -75, 1395]);
try set_param(blk, 'nbits', '16'); catch; end
try set_param(blk, 'boolean_output', 'off'); catch; end
try set_param(blk, 'mode', 'Upper Bit Location + Width'); catch; end
try set_param(blk, 'bit1', '0'); catch; end
try set_param(blk, 'base1', 'MSB of Input'); catch; end
try set_param(blk, 'bit0', '0'); catch; end
try set_param(blk, 'base0', 'LSB of Input'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Slice_config'); catch; end

% --- Instanciar Slice_Imag4 ---
blk = [caminho_sub, '/Slice_Imag4'];
add_block('hdlBasic/Slice', blk, 'Position', [-115, 1970, -75, 2000]);
try set_param(blk, 'nbits', '16'); catch; end
try set_param(blk, 'boolean_output', 'off'); catch; end
try set_param(blk, 'mode', 'Upper Bit Location + Width'); catch; end
try set_param(blk, 'bit1', '0'); catch; end
try set_param(blk, 'base1', 'MSB of Input'); catch; end
try set_param(blk, 'bit0', '0'); catch; end
try set_param(blk, 'base0', 'LSB of Input'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Slice_config'); catch; end

% --- Instanciar Slice_Imag5 ---
blk = [caminho_sub, '/Slice_Imag5'];
add_block('hdlBasic/Slice', blk, 'Position', [-115, 2600, -75, 2630]);
try set_param(blk, 'nbits', '16'); catch; end
try set_param(blk, 'boolean_output', 'off'); catch; end
try set_param(blk, 'mode', 'Upper Bit Location + Width'); catch; end
try set_param(blk, 'bit1', '0'); catch; end
try set_param(blk, 'base1', 'MSB of Input'); catch; end
try set_param(blk, 'bit0', '0'); catch; end
try set_param(blk, 'base0', 'LSB of Input'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Slice_config'); catch; end

% --- Instanciar Slice_Imag6 ---
blk = [caminho_sub, '/Slice_Imag6'];
add_block('hdlBasic/Slice', blk, 'Position', [-115, 3260, -75, 3290]);
try set_param(blk, 'nbits', '16'); catch; end
try set_param(blk, 'boolean_output', 'off'); catch; end
try set_param(blk, 'mode', 'Upper Bit Location + Width'); catch; end
try set_param(blk, 'bit1', '0'); catch; end
try set_param(blk, 'base1', 'MSB of Input'); catch; end
try set_param(blk, 'bit0', '0'); catch; end
try set_param(blk, 'base0', 'LSB of Input'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Slice_config'); catch; end

% --- Instanciar Slice_Imag7 ---
blk = [caminho_sub, '/Slice_Imag7'];
add_block('hdlBasic/Slice', blk, 'Position', [-115, 3860, -75, 3890]);
try set_param(blk, 'nbits', '16'); catch; end
try set_param(blk, 'boolean_output', 'off'); catch; end
try set_param(blk, 'mode', 'Upper Bit Location + Width'); catch; end
try set_param(blk, 'bit1', '0'); catch; end
try set_param(blk, 'base1', 'MSB of Input'); catch; end
try set_param(blk, 'bit0', '0'); catch; end
try set_param(blk, 'base0', 'LSB of Input'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Slice_config'); catch; end

% --- Instanciar Slice_Imag8 ---
blk = [caminho_sub, '/Slice_Imag8'];
add_block('hdlBasic/Slice', blk, 'Position', [-115, 4490, -75, 4520]);
try set_param(blk, 'nbits', '16'); catch; end
try set_param(blk, 'boolean_output', 'off'); catch; end
try set_param(blk, 'mode', 'Upper Bit Location + Width'); catch; end
try set_param(blk, 'bit1', '0'); catch; end
try set_param(blk, 'base1', 'MSB of Input'); catch; end
try set_param(blk, 'bit0', '0'); catch; end
try set_param(blk, 'base0', 'LSB of Input'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Slice_config'); catch; end

% --- Instanciar Slice_Real1 ---
blk = [caminho_sub, '/Slice_Real1'];
add_block('hdlBasic/Slice', blk, 'Position', [-115, 820, -75, 850]);
try set_param(blk, 'nbits', '16'); catch; end
try set_param(blk, 'boolean_output', 'off'); catch; end
try set_param(blk, 'mode', 'Lower Bit Location + Width'); catch; end
try set_param(blk, 'bit1', '0'); catch; end
try set_param(blk, 'base1', 'MSB of Input'); catch; end
try set_param(blk, 'bit0', '0'); catch; end
try set_param(blk, 'base0', 'LSB of Input'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Slice_config'); catch; end

% --- Instanciar Slice_Real2 ---
blk = [caminho_sub, '/Slice_Real2'];
add_block('hdlBasic/Slice', blk, 'Position', [40, 260, 80, 290]);
try set_param(blk, 'nbits', '16'); catch; end
try set_param(blk, 'boolean_output', 'off'); catch; end
try set_param(blk, 'mode', 'Lower Bit Location + Width'); catch; end
try set_param(blk, 'bit1', '0'); catch; end
try set_param(blk, 'base1', 'MSB of Input'); catch; end
try set_param(blk, 'bit0', '0'); catch; end
try set_param(blk, 'base0', 'LSB of Input'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Slice_config'); catch; end

% --- Instanciar Slice_Real3 ---
blk = [caminho_sub, '/Slice_Real3'];
add_block('hdlBasic/Slice', blk, 'Position', [-115, 1410, -75, 1440]);
try set_param(blk, 'nbits', '16'); catch; end
try set_param(blk, 'boolean_output', 'off'); catch; end
try set_param(blk, 'mode', 'Lower Bit Location + Width'); catch; end
try set_param(blk, 'bit1', '0'); catch; end
try set_param(blk, 'base1', 'MSB of Input'); catch; end
try set_param(blk, 'bit0', '0'); catch; end
try set_param(blk, 'base0', 'LSB of Input'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Slice_config'); catch; end

% --- Instanciar Slice_Real4 ---
blk = [caminho_sub, '/Slice_Real4'];
add_block('hdlBasic/Slice', blk, 'Position', [-115, 2015, -75, 2045]);
try set_param(blk, 'nbits', '16'); catch; end
try set_param(blk, 'boolean_output', 'off'); catch; end
try set_param(blk, 'mode', 'Lower Bit Location + Width'); catch; end
try set_param(blk, 'bit1', '0'); catch; end
try set_param(blk, 'base1', 'MSB of Input'); catch; end
try set_param(blk, 'bit0', '0'); catch; end
try set_param(blk, 'base0', 'LSB of Input'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Slice_config'); catch; end

% --- Instanciar Slice_Real5 ---
blk = [caminho_sub, '/Slice_Real5'];
add_block('hdlBasic/Slice', blk, 'Position', [-115, 2645, -75, 2675]);
try set_param(blk, 'nbits', '16'); catch; end
try set_param(blk, 'boolean_output', 'off'); catch; end
try set_param(blk, 'mode', 'Lower Bit Location + Width'); catch; end
try set_param(blk, 'bit1', '0'); catch; end
try set_param(blk, 'base1', 'MSB of Input'); catch; end
try set_param(blk, 'bit0', '0'); catch; end
try set_param(blk, 'base0', 'LSB of Input'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Slice_config'); catch; end

% --- Instanciar Slice_Real6 ---
blk = [caminho_sub, '/Slice_Real6'];
add_block('hdlBasic/Slice', blk, 'Position', [-115, 3305, -75, 3335]);
try set_param(blk, 'nbits', '16'); catch; end
try set_param(blk, 'boolean_output', 'off'); catch; end
try set_param(blk, 'mode', 'Lower Bit Location + Width'); catch; end
try set_param(blk, 'bit1', '0'); catch; end
try set_param(blk, 'base1', 'MSB of Input'); catch; end
try set_param(blk, 'bit0', '0'); catch; end
try set_param(blk, 'base0', 'LSB of Input'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Slice_config'); catch; end

% --- Instanciar Slice_Real7 ---
blk = [caminho_sub, '/Slice_Real7'];
add_block('hdlBasic/Slice', blk, 'Position', [-115, 3905, -75, 3935]);
try set_param(blk, 'nbits', '16'); catch; end
try set_param(blk, 'boolean_output', 'off'); catch; end
try set_param(blk, 'mode', 'Lower Bit Location + Width'); catch; end
try set_param(blk, 'bit1', '0'); catch; end
try set_param(blk, 'base1', 'MSB of Input'); catch; end
try set_param(blk, 'bit0', '0'); catch; end
try set_param(blk, 'base0', 'LSB of Input'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Slice_config'); catch; end

% --- Instanciar Slice_Real8 ---
blk = [caminho_sub, '/Slice_Real8'];
add_block('hdlBasic/Slice', blk, 'Position', [-115, 4535, -75, 4565]);
try set_param(blk, 'nbits', '16'); catch; end
try set_param(blk, 'boolean_output', 'off'); catch; end
try set_param(blk, 'mode', 'Lower Bit Location + Width'); catch; end
try set_param(blk, 'bit1', '0'); catch; end
try set_param(blk, 'base1', 'MSB of Input'); catch; end
try set_param(blk, 'bit0', '0'); catch; end
try set_param(blk, 'base0', 'LSB of Input'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Slice_config'); catch; end

% --- Instanciar VALID_AND ---
blk = [caminho_sub, '/VALID_AND'];
add_block('hdlBasic/Logical', blk, 'Position', [1170, 92, 1230, 248]);
try set_param(blk, 'logical_function', 'AND'); catch; end
try set_param(blk, 'inputs', '8'); catch; end
try set_param(blk, 'en', 'off'); catch; end
try set_param(blk, 'latency', '0'); catch; end
try set_param(blk, 'precision', 'Full'); catch; end
try set_param(blk, 'align_bp', 'on'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Logical_config'); catch; end

% --- Instanciar ifft_re_out ---
blk = [caminho_sub, '/ifft_re_out'];
add_block('hdlBasic/Gateway Out', blk, 'Position', [750, 10, 810, 30]);
try set_param(blk, 'inherit_from_input', 'on'); catch; end
try set_param(blk, 'bool_to_boolean', 'off'); catch; end
try set_param(blk, 'hdl_port', 'off'); catch; end
try set_param(blk, 'rows', '1'); catch; end
try set_param(blk, 'columns', '1'); catch; end
try set_param(blk, 'UseAsDAC', 'off'); catch; end
try set_param(blk, 'DACChannel', '''1'''); catch; end
try set_param(blk, 'interface', 'None'); catch; end
try set_param(blk, 'automatic_assignment', 'on'); catch; end
try set_param(blk, 'address_offset', 'hex2dec(''00'')'); catch; end
try set_param(blk, 'intf_name', ''''''); catch; end
try set_param(blk, 'intf_description', ''''''); catch; end
try set_param(blk, 'timing_constraint', 'None'); catch; end
try set_param(blk, 'locs_specified', 'off'); catch; end
try set_param(blk, 'LOCs', '{}'); catch; end
try set_param(blk, 'io_standard', '{}'); catch; end
try set_param(blk, 'sginterface', ''); catch; end
try set_param(blk, 'maskContainerNames', 'group4'); catch; end
try set_param(blk, 'block_config', 'sysgen:gateway_out_config'); catch; end
try set_param(blk, 'block_width_w', '590'); catch; end
try set_param(blk, 'block_height_w', '620'); catch; end
try set_param(blk, 'block_width', '620'); catch; end
try set_param(blk, 'block_height', '750'); catch; end

% --- Instanciar m_tready_ifft ---
blk = [caminho_sub, '/m_tready_ifft'];
add_block('hdlBasic/Gateway Out', blk, 'Position', [785, 555, 805, 585]);
set_param(blk, 'Orientation', 'down');
try set_param(blk, 'inherit_from_input', 'on'); catch; end
try set_param(blk, 'bool_to_boolean', 'off'); catch; end
try set_param(blk, 'hdl_port', 'off'); catch; end
try set_param(blk, 'rows', '1'); catch; end
try set_param(blk, 'columns', '1'); catch; end
try set_param(blk, 'UseAsDAC', 'off'); catch; end
try set_param(blk, 'DACChannel', '''1'''); catch; end
try set_param(blk, 'interface', 'None'); catch; end
try set_param(blk, 'automatic_assignment', 'on'); catch; end
try set_param(blk, 'address_offset', 'hex2dec(''00'')'); catch; end
try set_param(blk, 'intf_name', ''''''); catch; end
try set_param(blk, 'intf_description', ''''''); catch; end
try set_param(blk, 'timing_constraint', 'None'); catch; end
try set_param(blk, 'locs_specified', 'off'); catch; end
try set_param(blk, 'LOCs', '{}'); catch; end
try set_param(blk, 'io_standard', '{}'); catch; end
try set_param(blk, 'sginterface', ''); catch; end
try set_param(blk, 'maskContainerNames', 'group4'); catch; end
try set_param(blk, 'block_config', 'sysgen:gateway_out_config'); catch; end
try set_param(blk, 'block_width_w', '590'); catch; end
try set_param(blk, 'block_height_w', '620'); catch; end
try set_param(blk, 'block_width', '620'); catch; end
try set_param(blk, 'block_height', '750'); catch; end

% --- Instanciar m_tvalid_ifft ---
blk = [caminho_sub, '/m_tvalid_ifft'];
add_block('hdlBasic/Gateway Out', blk, 'Position', [1460, 120, 1490, 140]);
try set_param(blk, 'inherit_from_input', 'off'); catch; end
try set_param(blk, 'bool_to_boolean', 'off'); catch; end
try set_param(blk, 'hdl_port', 'off'); catch; end
try set_param(blk, 'rows', '1'); catch; end
try set_param(blk, 'columns', '1'); catch; end
try set_param(blk, 'UseAsDAC', 'off'); catch; end
try set_param(blk, 'DACChannel', '''1'''); catch; end
try set_param(blk, 'interface', 'None'); catch; end
try set_param(blk, 'automatic_assignment', 'on'); catch; end
try set_param(blk, 'address_offset', 'hex2dec(''00'')'); catch; end
try set_param(blk, 'intf_name', ''''''); catch; end
try set_param(blk, 'intf_description', ''''''); catch; end
try set_param(blk, 'timing_constraint', 'None'); catch; end
try set_param(blk, 'locs_specified', 'off'); catch; end
try set_param(blk, 'LOCs', '{}'); catch; end
try set_param(blk, 'io_standard', '{}'); catch; end
try set_param(blk, 'sginterface', ''); catch; end
try set_param(blk, 'maskContainerNames', 'group4'); catch; end
try set_param(blk, 'block_config', 'sysgen:gateway_out_config'); catch; end
try set_param(blk, 'block_width_w', '590'); catch; end
try set_param(blk, 'block_height_w', '620'); catch; end
try set_param(blk, 'block_width', '620'); catch; end
try set_param(blk, 'block_height', '750'); catch; end

% --- Instanciar s_tlast_ifft ---
blk = [caminho_sub, '/s_tlast_ifft'];
add_block('hdlBasic/Gateway Out', blk, 'Position', [105, 620, 125, 650]);
set_param(blk, 'Orientation', 'down');
try set_param(blk, 'inherit_from_input', 'off'); catch; end
try set_param(blk, 'bool_to_boolean', 'off'); catch; end
try set_param(blk, 'hdl_port', 'off'); catch; end
try set_param(blk, 'rows', '1'); catch; end
try set_param(blk, 'columns', '1'); catch; end
try set_param(blk, 'UseAsDAC', 'off'); catch; end
try set_param(blk, 'DACChannel', '''1'''); catch; end
try set_param(blk, 'interface', 'None'); catch; end
try set_param(blk, 'automatic_assignment', 'on'); catch; end
try set_param(blk, 'address_offset', 'hex2dec(''00'')'); catch; end
try set_param(blk, 'intf_name', ''''''); catch; end
try set_param(blk, 'intf_description', ''''''); catch; end
try set_param(blk, 'timing_constraint', 'None'); catch; end
try set_param(blk, 'locs_specified', 'off'); catch; end
try set_param(blk, 'LOCs', '{}'); catch; end
try set_param(blk, 'io_standard', '{}'); catch; end
try set_param(blk, 'sginterface', ''); catch; end
try set_param(blk, 'maskContainerNames', 'group4'); catch; end
try set_param(blk, 'block_config', 'sysgen:gateway_out_config'); catch; end
try set_param(blk, 'block_width_w', '590'); catch; end
try set_param(blk, 'block_height_w', '620'); catch; end
try set_param(blk, 'block_width', '620'); catch; end
try set_param(blk, 'block_height', '750'); catch; end

% --- Instanciar s_tready_ifft ---
blk = [caminho_sub, '/s_tready_ifft'];
add_block('hdlBasic/Gateway Out', blk, 'Position', [1600, 355, 1630, 375]);
try set_param(blk, 'inherit_from_input', 'on'); catch; end
try set_param(blk, 'bool_to_boolean', 'off'); catch; end
try set_param(blk, 'hdl_port', 'off'); catch; end
try set_param(blk, 'rows', '1'); catch; end
try set_param(blk, 'columns', '1'); catch; end
try set_param(blk, 'UseAsDAC', 'off'); catch; end
try set_param(blk, 'DACChannel', '''1'''); catch; end
try set_param(blk, 'interface', 'None'); catch; end
try set_param(blk, 'automatic_assignment', 'on'); catch; end
try set_param(blk, 'address_offset', 'hex2dec(''00'')'); catch; end
try set_param(blk, 'intf_name', ''''''); catch; end
try set_param(blk, 'intf_description', ''''''); catch; end
try set_param(blk, 'timing_constraint', 'None'); catch; end
try set_param(blk, 'locs_specified', 'off'); catch; end
try set_param(blk, 'LOCs', '{}'); catch; end
try set_param(blk, 'io_standard', '{}'); catch; end
try set_param(blk, 'sginterface', ''); catch; end
try set_param(blk, 'maskContainerNames', 'group4'); catch; end
try set_param(blk, 'block_config', 'sysgen:gateway_out_config'); catch; end
try set_param(blk, 'block_width_w', '590'); catch; end
try set_param(blk, 'block_height_w', '620'); catch; end
try set_param(blk, 'block_width', '620'); catch; end
try set_param(blk, 'block_height', '750'); catch; end

% --- Instanciar m_tvalid ---
blk = [caminho_sub, '/m_tvalid'];
add_block('built-in/Outport', blk, 'Position', [1460, 163, 1490, 177]);
set_param(blk, 'Port', '1');

% --- Instanciar data_out0 ---
blk = [caminho_sub, '/data_out0'];
add_block('built-in/Outport', blk, 'Position', [930, 163, 960, 177]);
set_param(blk, 'Port', '2');

% --- Instanciar data_out1 ---
blk = [caminho_sub, '/data_out1'];
add_block('built-in/Outport', blk, 'Position', [1095, 723, 1125, 737]);
set_param(blk, 'Port', '3');

% --- Instanciar data_out2 ---
blk = [caminho_sub, '/data_out2'];
add_block('built-in/Outport', blk, 'Position', [1000, 1313, 1030, 1327]);
set_param(blk, 'Port', '4');

% --- Instanciar data_out3 ---
blk = [caminho_sub, '/data_out3'];
add_block('built-in/Outport', blk, 'Position', [1000, 1918, 1030, 1932]);
set_param(blk, 'Port', '5');

% --- Instanciar data_out4 ---
blk = [caminho_sub, '/data_out4'];
add_block('built-in/Outport', blk, 'Position', [1000, 2548, 1030, 2562]);
set_param(blk, 'Port', '6');

% --- Instanciar data_out5 ---
blk = [caminho_sub, '/data_out5'];
add_block('built-in/Outport', blk, 'Position', [1000, 3208, 1030, 3222]);
set_param(blk, 'Port', '7');

% --- Instanciar data_out6 ---
blk = [caminho_sub, '/data_out6'];
add_block('built-in/Outport', blk, 'Position', [1000, 3808, 1030, 3822]);
set_param(blk, 'Port', '8');

% --- Instanciar data_out7 ---
blk = [caminho_sub, '/data_out7'];
add_block('built-in/Outport', blk, 'Position', [995, 4438, 1025, 4452]);
set_param(blk, 'Port', '9');

% --- Instanciar s_tready ---
blk = [caminho_sub, '/s_tready'];
add_block('built-in/Outport', blk, 'Position', [1600, 398, 1630, 412]);
set_param(blk, 'Port', '10');

 


 % lines
add_line(caminho_sub, 'Reinterpret15/1', 'IFFT9_8/5', 'autorouting', 'on');
add_line(caminho_sub, 'Reinterpret16/1', 'IFFT9_8/4', 'autorouting', 'on');
add_line(caminho_sub, 'Logical/1', 'IFFT9_7/9', 'autorouting', 'on');
add_line(caminho_sub, 'Logical/1', 'IFFT9_8/9', 'autorouting', 'on');
add_line(caminho_sub, 'Logical/1', 'IFFT9_6/9', 'autorouting', 'on');
add_line(caminho_sub, 'Logical/1', 'IFFT9_5/9', 'autorouting', 'on');
add_line(caminho_sub, 'Logical/1', 'IFFT9_4/9', 'autorouting', 'on');
add_line(caminho_sub, 'Logical/1', 'IFFT9_3/9', 'autorouting', 'on');
add_line(caminho_sub, 'Logical/1', 'IFFT9_2/9', 'autorouting', 'on');
add_line(caminho_sub, 'Logical/1', 'IFFT9_1/9', 'autorouting', 'on');
add_line(caminho_sub, 'Reinterpret13/1', 'IFFT9_7/5', 'autorouting', 'on');
add_line(caminho_sub, 'Reinterpret14/1', 'IFFT9_7/4', 'autorouting', 'on');
add_line(caminho_sub, 'Reinterpret11/1', 'IFFT9_6/5', 'autorouting', 'on');
add_line(caminho_sub, 'Reinterpret12/1', 'IFFT9_6/4', 'autorouting', 'on');
add_line(caminho_sub, 'Reinterpret9/1', 'IFFT9_5/5', 'autorouting', 'on');
add_line(caminho_sub, 'Reinterpret10/1', 'IFFT9_5/4', 'autorouting', 'on');
add_line(caminho_sub, 'Reinterpret5/1', 'IFFT9_4/5', 'autorouting', 'on');
add_line(caminho_sub, 'Reinterpret8/1', 'IFFT9_4/4', 'autorouting', 'on');
add_line(caminho_sub, 'Reinterpret3/1', 'IFFT9_3/5', 'autorouting', 'on');
add_line(caminho_sub, 'Reinterpret4/1', 'IFFT9_3/4', 'autorouting', 'on');
add_line(caminho_sub, 'Reinterpret1/1', 'IFFT9_2/5', 'autorouting', 'on');
add_line(caminho_sub, 'Reinterpret2/1', 'IFFT9_2/4', 'autorouting', 'on');
add_line(caminho_sub, 'Reinterpret7/1', 'IFFT9_1/4', 'autorouting', 'on');
add_line(caminho_sub, 'reset/1', 'Logical/2', 'autorouting', 'on');
add_line(caminho_sub, 'reset/1', 'Logical/1', 'autorouting', 'on');
add_line(caminho_sub, 'READY_AND/1', 's_tready_ifft/1', 'autorouting', 'on');
add_line(caminho_sub, 'READY_AND/1', 's_tready/1', 'autorouting', 'on');
add_line(caminho_sub, 'VALID_AND/1', 'm_tvalid_ifft/1', 'autorouting', 'on');
add_line(caminho_sub, 'VALID_AND/1', 'm_tvalid/1', 'autorouting', 'on');
add_line(caminho_sub, 's_tlast/1', 'IFFT9_8/7', 'autorouting', 'on');
add_line(caminho_sub, 's_tlast/1', 'IFFT9_7/7', 'autorouting', 'on');
add_line(caminho_sub, 's_tlast/1', 'IFFT9_6/7', 'autorouting', 'on');
add_line(caminho_sub, 's_tlast/1', 'IFFT9_5/7', 'autorouting', 'on');
add_line(caminho_sub, 's_tlast/1', 'IFFT9_4/7', 'autorouting', 'on');
add_line(caminho_sub, 's_tlast/1', 'IFFT9_3/7', 'autorouting', 'on');
add_line(caminho_sub, 's_tlast/1', 'IFFT9_2/7', 'autorouting', 'on');
add_line(caminho_sub, 's_tlast/1', 's_tlast_ifft/1', 'autorouting', 'on');
add_line(caminho_sub, 's_tlast/1', 'IFFT9_1/7', 'autorouting', 'on');
add_line(caminho_sub, 's_tvalid/1', 'IFFT9_8/6', 'autorouting', 'on');
add_line(caminho_sub, 's_tvalid/1', 'IFFT9_7/6', 'autorouting', 'on');
add_line(caminho_sub, 's_tvalid/1', 'IFFT9_6/6', 'autorouting', 'on');
add_line(caminho_sub, 's_tvalid/1', 'IFFT9_5/6', 'autorouting', 'on');
add_line(caminho_sub, 's_tvalid/1', 'IFFT9_4/6', 'autorouting', 'on');
add_line(caminho_sub, 's_tvalid/1', 'IFFT9_3/6', 'autorouting', 'on');
add_line(caminho_sub, 's_tvalid/1', 'IFFT9_2/6', 'autorouting', 'on');
add_line(caminho_sub, 's_tvalid/1', 'Gateway Out2/1', 'autorouting', 'on');
add_line(caminho_sub, 's_tvalid/1', 'IFFT9_1/6', 'autorouting', 'on');
add_line(caminho_sub, 'IFFT9_1/6', 'Gwout3/1', 'autorouting', 'on');
add_line(caminho_sub, 'IFFT9_8/5', 'VALID_AND/8', 'autorouting', 'on');
add_line(caminho_sub, 'IFFT9_7/5', 'VALID_AND/7', 'autorouting', 'on');
add_line(caminho_sub, 'IFFT9_6/5', 'VALID_AND/6', 'autorouting', 'on');
add_line(caminho_sub, 'IFFT9_5/5', 'VALID_AND/5', 'autorouting', 'on');
add_line(caminho_sub, 'IFFT9_4/5', 'VALID_AND/4', 'autorouting', 'on');
add_line(caminho_sub, 'IFFT9_3/5', 'VALID_AND/3', 'autorouting', 'on');
add_line(caminho_sub, 'IFFT9_2/5', 'VALID_AND/2', 'autorouting', 'on');
add_line(caminho_sub, 'IFFT9_8/2', 'READY_AND/8', 'autorouting', 'on');
add_line(caminho_sub, 'IFFT9_7/2', 'READY_AND/7', 'autorouting', 'on');
add_line(caminho_sub, 'IFFT9_6/2', 'READY_AND/6', 'autorouting', 'on');
add_line(caminho_sub, 'IFFT9_5/2', 'READY_AND/5', 'autorouting', 'on');
add_line(caminho_sub, 'IFFT9_4/2', 'READY_AND/4', 'autorouting', 'on');
add_line(caminho_sub, 'IFFT9_3/2', 'READY_AND/3', 'autorouting', 'on');
add_line(caminho_sub, 'IFFT9_2/2', 'READY_AND/2', 'autorouting', 'on');
add_line(caminho_sub, 'IFFT9_1/2', 'READY_AND/1', 'autorouting', 'on');
add_line(caminho_sub, 'Concat_IFFT_Out/1', 'data_out0/1', 'autorouting', 'on');
add_line(caminho_sub, 'IFFT9_1/5', 'VALID_AND/1', 'autorouting', 'on');
add_line(caminho_sub, 'IFFT9_8/3', 'Reinterpret30/1', 'autorouting', 'on');
add_line(caminho_sub, 'IFFT9_8/4', 'Reinterpret31/1', 'autorouting', 'on');
add_line(caminho_sub, 'Reinterpret30/1', 'Concat_IFFT_Out7/1', 'autorouting', 'on');
add_line(caminho_sub, 'Reinterpret31/1', 'Concat_IFFT_Out7/2', 'autorouting', 'on');
add_line(caminho_sub, 'Concat_IFFT_Out7/1', 'data_out7/1', 'autorouting', 'on');
add_line(caminho_sub, 'IFFT9_7/3', 'Reinterpret28/1', 'autorouting', 'on');
add_line(caminho_sub, 'IFFT9_7/4', 'Reinterpret29/1', 'autorouting', 'on');
add_line(caminho_sub, 'Reinterpret28/1', 'Concat_IFFT_Out6/1', 'autorouting', 'on');
add_line(caminho_sub, 'Reinterpret29/1', 'Concat_IFFT_Out6/2', 'autorouting', 'on');
add_line(caminho_sub, 'Concat_IFFT_Out6/1', 'data_out6/1', 'autorouting', 'on');
add_line(caminho_sub, 'IFFT9_6/3', 'Reinterpret26/1', 'autorouting', 'on');
add_line(caminho_sub, 'IFFT9_6/4', 'Reinterpret27/1', 'autorouting', 'on');
add_line(caminho_sub, 'Reinterpret26/1', 'Concat_IFFT_Out5/1', 'autorouting', 'on');
add_line(caminho_sub, 'Reinterpret27/1', 'Concat_IFFT_Out5/2', 'autorouting', 'on');
add_line(caminho_sub, 'Concat_IFFT_Out5/1', 'data_out5/1', 'autorouting', 'on');
add_line(caminho_sub, 'IFFT9_5/3', 'Reinterpret24/1', 'autorouting', 'on');
add_line(caminho_sub, 'IFFT9_5/4', 'Reinterpret25/1', 'autorouting', 'on');
add_line(caminho_sub, 'Reinterpret24/1', 'Concat_IFFT_Out4/1', 'autorouting', 'on');
add_line(caminho_sub, 'Reinterpret25/1', 'Concat_IFFT_Out4/2', 'autorouting', 'on');
add_line(caminho_sub, 'Concat_IFFT_Out4/1', 'data_out4/1', 'autorouting', 'on');
add_line(caminho_sub, 'IFFT9_4/3', 'Reinterpret22/1', 'autorouting', 'on');
add_line(caminho_sub, 'IFFT9_4/4', 'Reinterpret23/1', 'autorouting', 'on');
add_line(caminho_sub, 'Reinterpret22/1', 'Concat_IFFT_Out3/1', 'autorouting', 'on');
add_line(caminho_sub, 'Reinterpret23/1', 'Concat_IFFT_Out3/2', 'autorouting', 'on');
add_line(caminho_sub, 'Concat_IFFT_Out3/1', 'data_out3/1', 'autorouting', 'on');
add_line(caminho_sub, 'Concat_IFFT_Out2/1', 'data_out2/1', 'autorouting', 'on');
add_line(caminho_sub, 'Reinterpret20/1', 'Concat_IFFT_Out2/1', 'autorouting', 'on');
add_line(caminho_sub, 'Reinterpret21/1', 'Concat_IFFT_Out2/2', 'autorouting', 'on');
add_line(caminho_sub, 'IFFT9_3/4', 'Reinterpret21/1', 'autorouting', 'on');
add_line(caminho_sub, 'IFFT9_3/3', 'Reinterpret20/1', 'autorouting', 'on');
add_line(caminho_sub, 'Reinterpret18/1', 'Concat_IFFT_Out1/1', 'autorouting', 'on');
add_line(caminho_sub, 'Reinterpret19/1', 'Concat_IFFT_Out1/2', 'autorouting', 'on');
add_line(caminho_sub, 'IFFT9_2/3', 'Reinterpret18/1', 'autorouting', 'on');
add_line(caminho_sub, 'Concat_IFFT_Out1/1', 'data_out1/1', 'autorouting', 'on');
add_line(caminho_sub, 'IFFT9_2/4', 'Reinterpret19/1', 'autorouting', 'on');
add_line(caminho_sub, 'IFFT9_1/4', 'ifft_re_out/1', 'autorouting', 'on');
add_line(caminho_sub, 'IFFT9_1/4', 'Reinterpret17/1', 'autorouting', 'on');
add_line(caminho_sub, 'IFFT9_1/3', 'Reinterpret/1', 'autorouting', 'on');
add_line(caminho_sub, 'Reinterpret/1', 'Concat_IFFT_Out/1', 'autorouting', 'on');
add_line(caminho_sub, 'Reinterpret17/1', 'Concat_IFFT_Out/2', 'autorouting', 'on');
add_line(caminho_sub, 'data_in7/1', 'Slice_Imag8/1', 'autorouting', 'on');
add_line(caminho_sub, 'data_in7/1', 'Slice_Real8/1', 'autorouting', 'on');
add_line(caminho_sub, 'Slice_Imag8/1', 'Reinterpret16/1', 'autorouting', 'on');
add_line(caminho_sub, 'Slice_Real8/1', 'Reinterpret15/1', 'autorouting', 'on');
add_line(caminho_sub, 'data_in6/1', 'Slice_Imag7/1', 'autorouting', 'on');
add_line(caminho_sub, 'data_in6/1', 'Slice_Real7/1', 'autorouting', 'on');
add_line(caminho_sub, 'Slice_Imag7/1', 'Reinterpret14/1', 'autorouting', 'on');
add_line(caminho_sub, 'Slice_Real7/1', 'Reinterpret13/1', 'autorouting', 'on');
add_line(caminho_sub, 'data_in5/1', 'Slice_Imag6/1', 'autorouting', 'on');
add_line(caminho_sub, 'data_in5/1', 'Slice_Real6/1', 'autorouting', 'on');
add_line(caminho_sub, 'Slice_Imag6/1', 'Reinterpret12/1', 'autorouting', 'on');
add_line(caminho_sub, 'Slice_Real6/1', 'Reinterpret11/1', 'autorouting', 'on');
add_line(caminho_sub, 'data_in4/1', 'Slice_Imag5/1', 'autorouting', 'on');
add_line(caminho_sub, 'data_in4/1', 'Slice_Real5/1', 'autorouting', 'on');
add_line(caminho_sub, 'Slice_Imag5/1', 'Reinterpret10/1', 'autorouting', 'on');
add_line(caminho_sub, 'Slice_Real5/1', 'Reinterpret9/1', 'autorouting', 'on');
add_line(caminho_sub, 'data_in3/1', 'Slice_Imag4/1', 'autorouting', 'on');
add_line(caminho_sub, 'data_in3/1', 'Slice_Real4/1', 'autorouting', 'on');
add_line(caminho_sub, 'Slice_Imag4/1', 'Reinterpret8/1', 'autorouting', 'on');
add_line(caminho_sub, 'Slice_Real4/1', 'Reinterpret5/1', 'autorouting', 'on');
add_line(caminho_sub, 'data_in2/1', 'Slice_Imag3/1', 'autorouting', 'on');
add_line(caminho_sub, 'data_in2/1', 'Slice_Real3/1', 'autorouting', 'on');
add_line(caminho_sub, 'Slice_Imag3/1', 'Reinterpret4/1', 'autorouting', 'on');
add_line(caminho_sub, 'Slice_Real3/1', 'Reinterpret3/1', 'autorouting', 'on');
add_line(caminho_sub, 'Slice_Real1/1', 'Reinterpret1/1', 'autorouting', 'on');
add_line(caminho_sub, 'Slice_Imag1/1', 'Reinterpret2/1', 'autorouting', 'on');
add_line(caminho_sub, 'data_in1/1', 'Slice_Imag1/1', 'autorouting', 'on');
add_line(caminho_sub, 'data_in1/1', 'Slice_Real1/1', 'autorouting', 'on');
add_line(caminho_sub, 'Config_Inv/1', 'IFFT9_1/2', 'autorouting', 'on');
add_line(caminho_sub, 'Config_Inv/1', 'IFFT9_3/2', 'autorouting', 'on');
add_line(caminho_sub, 'Config_Inv/1', 'IFFT9_4/2', 'autorouting', 'on');
add_line(caminho_sub, 'Config_Inv/1', 'IFFT9_5/2', 'autorouting', 'on');
add_line(caminho_sub, 'Config_Inv/1', 'IFFT9_6/2', 'autorouting', 'on');
add_line(caminho_sub, 'Config_Inv/1', 'IFFT9_7/2', 'autorouting', 'on');
add_line(caminho_sub, 'Config_Inv/1', 'IFFT9_8/2', 'autorouting', 'on');
add_line(caminho_sub, 'Config_Inv/1', 'IFFT9_2/2', 'autorouting', 'on');
add_line(caminho_sub, 'Config_Valid/1', 'IFFT9_8/3', 'autorouting', 'on');
add_line(caminho_sub, 'Config_Valid/1', 'IFFT9_7/3', 'autorouting', 'on');
add_line(caminho_sub, 'Config_Valid/1', 'IFFT9_6/3', 'autorouting', 'on');
add_line(caminho_sub, 'Config_Valid/1', 'IFFT9_5/3', 'autorouting', 'on');
add_line(caminho_sub, 'Config_Valid/1', 'IFFT9_4/3', 'autorouting', 'on');
add_line(caminho_sub, 'Config_Valid/1', 'IFFT9_3/3', 'autorouting', 'on');
add_line(caminho_sub, 'Config_Valid/1', 'IFFT9_2/3', 'autorouting', 'on');
add_line(caminho_sub, 'Config_Valid/1', 'IFFT9_1/3', 'autorouting', 'on');
add_line(caminho_sub, 'SCALE_Val/1', 'IFFT9_1/1', 'autorouting', 'on');
add_line(caminho_sub, 'SCALE_Val/1', 'IFFT9_4/1', 'autorouting', 'on');
add_line(caminho_sub, 'SCALE_Val/1', 'IFFT9_5/1', 'autorouting', 'on');
add_line(caminho_sub, 'SCALE_Val/1', 'IFFT9_6/1', 'autorouting', 'on');
add_line(caminho_sub, 'SCALE_Val/1', 'IFFT9_7/1', 'autorouting', 'on');
add_line(caminho_sub, 'SCALE_Val/1', 'IFFT9_8/1', 'autorouting', 'on');
add_line(caminho_sub, 'SCALE_Val/1', 'IFFT9_3/1', 'autorouting', 'on');
add_line(caminho_sub, 'SCALE_Val/1', 'IFFT9_2/1', 'autorouting', 'on');
add_line(caminho_sub, 'm_tready/1', 'IFFT9_8/8', 'autorouting', 'on');
add_line(caminho_sub, 'm_tready/1', 'IFFT9_7/8', 'autorouting', 'on');
add_line(caminho_sub, 'm_tready/1', 'IFFT9_6/8', 'autorouting', 'on');
add_line(caminho_sub, 'm_tready/1', 'IFFT9_5/8', 'autorouting', 'on');
add_line(caminho_sub, 'm_tready/1', 'IFFT9_4/8', 'autorouting', 'on');
add_line(caminho_sub, 'm_tready/1', 'IFFT9_3/8', 'autorouting', 'on');
add_line(caminho_sub, 'm_tready/1', 'IFFT9_2/8', 'autorouting', 'on');
add_line(caminho_sub, 'm_tready/1', 'IFFT9_1/8', 'autorouting', 'on');
add_line(caminho_sub, 'm_tready/1', 'm_tready_ifft/1', 'autorouting', 'on');
add_line(caminho_sub, 'data_in0/1', 'Slice_Imag2/1', 'autorouting', 'on');
add_line(caminho_sub, 'data_in0/1', 'Slice_Real2/1', 'autorouting', 'on');
add_line(caminho_sub, 'Slice_Real2/1', 'Reinterpret6/1', 'autorouting', 'on');
add_line(caminho_sub, 'Reinterpret6/1', 'Gateway Out1/1', 'autorouting', 'on');
add_line(caminho_sub, 'Reinterpret6/1', 'IFFT9_1/5', 'autorouting', 'on');
add_line(caminho_sub, 'Slice_Imag2/1', 'Reinterpret7/1', 'autorouting', 'on');

pause(2);

% DT wr
caminho_sub = [novo_modelo, '/OTFS_Tx/DT_wr'];
set_param(caminho_sub, 'BackgroundColor', 'orange');

 
% --- Instanciar s_valid ---
blk = [caminho_sub, '/s_valid'];
add_block('built-in/Inport', blk, 'Position', [-390, 383, -360, 397]);
set_param(blk, 'Port', '1');

% --- Instanciar data_in0 ---
blk = [caminho_sub, '/data_in0'];
add_block('built-in/Inport', blk, 'Position', [-705, 203, -675, 217]);
set_param(blk, 'Port', '2');

% --- Instanciar data_in1 ---
blk = [caminho_sub, '/data_in1'];
add_block('built-in/Inport', blk, 'Position', [-705, 233, -675, 247]);
set_param(blk, 'Port', '3');

% --- Instanciar data_in2 ---
blk = [caminho_sub, '/data_in2'];
add_block('built-in/Inport', blk, 'Position', [-705, 263, -675, 277]);
set_param(blk, 'Port', '4');

% --- Instanciar data_in3 ---
blk = [caminho_sub, '/data_in3'];
add_block('built-in/Inport', blk, 'Position', [-705, 293, -675, 307]);
set_param(blk, 'Port', '5');

% --- Instanciar data_in4 ---
blk = [caminho_sub, '/data_in4'];
add_block('built-in/Inport', blk, 'Position', [-705, 323, -675, 337]);
set_param(blk, 'Port', '6');

% --- Instanciar data_in5 ---
blk = [caminho_sub, '/data_in5'];
add_block('built-in/Inport', blk, 'Position', [-705, 353, -675, 367]);
set_param(blk, 'Port', '7');

% --- Instanciar data_in6 ---
blk = [caminho_sub, '/data_in6'];
add_block('built-in/Inport', blk, 'Position', [-705, 383, -675, 397]);
set_param(blk, 'Port', '8');

% --- Instanciar data_in7 ---
blk = [caminho_sub, '/data_in7'];
add_block('built-in/Inport', blk, 'Position', [-705, 413, -675, 427]);
set_param(blk, 'Port', '9');

% --- Instanciar reset ---
blk = [caminho_sub, '/reset'];
add_block('built-in/Inport', blk, 'Position', [-45, 248, -15, 262]);
set_param(blk, 'Port', '10');

% --- Instanciar can_write ---
blk = [caminho_sub, '/can_write'];
add_block('built-in/Inport', blk, 'Position', [-390, 308, -360, 322]);
set_param(blk, 'Port', '11');

% --- Instanciar Addr_Write_BRAM2_1 ---
blk = [caminho_sub, '/Addr_Write_BRAM2_1'];
add_block('hdlBasic/Counter', blk, 'Position', [165, 313, 210, 362]);
try set_param(blk, 'cnt_type', 'Count limited'); catch; end
try set_param(blk, 'cnt_to', '(M*N/8)-1'); catch; end
try set_param(blk, 'operation', 'Up'); catch; end
try set_param(blk, 'start_count', '0'); catch; end
try set_param(blk, 'cnt_by_val', '1'); catch; end
try set_param(blk, 'arith_type', 'Unsigned'); catch; end
try set_param(blk, 'n_bits', str_bits); catch; end
try set_param(blk, 'bin_pt', '0'); catch; end
try set_param(blk, 'load_pin', 'off'); catch; end
try set_param(blk, 'rst', 'on'); catch; end
try set_param(blk, 'en', 'on'); catch; end
try set_param(blk, 'explicit_period', 'Explicit'); catch; end
try set_param(blk, 'period', 'T_sim'); catch; end
try set_param(blk, 'use_behavioral_HDL', 'off'); catch; end
try set_param(blk, 'implementation', 'Fabric'); catch; end
try set_param(blk, 'use_rpm', ''); catch; end
try set_param(blk, 'xlcconfig', ''); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Counter_config'); catch; end
try set_param(blk, 'block_width', '531'); catch; end
try set_param(blk, 'block_height', '1023'); catch; end

% --- Instanciar BitBasher ---
blk = [caminho_sub, '/BitBasher'];
add_block('hdlBasic/BitBasher', blk, 'Position', [270, 330, 315, 350]);
try set_param(blk, 'bitexpr', bitexpr_din); catch; end
try set_param(blk, 'display_expr', 'off'); catch; end
try set_param(blk, 'sr_1', 'out'); catch; end
try set_param(blk, 'arith_type1', 'Unsigned'); catch; end
try set_param(blk, 'bin_pt1', '0'); catch; end
try set_param(blk, 'sr_2', '2'); catch; end
try set_param(blk, 'arith_type2', 'Unsigned'); catch; end
try set_param(blk, 'bin_pt2', '0'); catch; end
try set_param(blk, 'sr_3', '3'); catch; end
try set_param(blk, 'arith_type3', 'Unsigned'); catch; end
try set_param(blk, 'bin_pt3', '0'); catch; end
try set_param(blk, 'sr_4', '4'); catch; end
try set_param(blk, 'arith_type4', 'Unsigned'); catch; end
try set_param(blk, 'bin_pt4', '0'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:BitBasher_config'); catch; end

% --- Instanciar Constant8 ---
blk = [caminho_sub, '/Constant8'];
add_block('hdlBasic/Constant', blk, 'Position', [275, 184, 310, 206]);
set_param(blk, 'Orientation', 'left');
try set_param(blk, 'const', '(M*N/8)-1'); catch; end
try set_param(blk, 'gui_display_data_type', 'Fixed-point'); catch; end
try set_param(blk, 'arith_type', 'Unsigned'); catch; end
try set_param(blk, 'bin_pt', '0'); catch; end
try set_param(blk, 'n_bits', str_bits); catch; end
try set_param(blk, 'explicit_period', 'on'); catch; end
try set_param(blk, 'period', 'T_sim'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Constant_config'); catch; end

% --- Instanciar Gateway Out ---
blk = [caminho_sub, '/Gateway Out'];
add_block('hdlBasic/Gateway Out', blk, 'Position', [355, 120, 375, 150]);
set_param(blk, 'Orientation', 'up');
try set_param(blk, 'inherit_from_input', 'off'); catch; end
try set_param(blk, 'bool_to_boolean', 'off'); catch; end
try set_param(blk, 'hdl_port', 'off'); catch; end
try set_param(blk, 'rows', '1'); catch; end
try set_param(blk, 'columns', '1'); catch; end
try set_param(blk, 'UseAsDAC', 'off'); catch; end
try set_param(blk, 'DACChannel', '''1'''); catch; end
try set_param(blk, 'interface', 'None'); catch; end
try set_param(blk, 'automatic_assignment', 'on'); catch; end
try set_param(blk, 'address_offset', 'hex2dec(''00'')'); catch; end
try set_param(blk, 'intf_name', ''''''); catch; end
try set_param(blk, 'intf_description', ''''''); catch; end
try set_param(blk, 'timing_constraint', 'None'); catch; end
try set_param(blk, 'locs_specified', 'off'); catch; end
try set_param(blk, 'LOCs', '{}'); catch; end
try set_param(blk, 'io_standard', '{}'); catch; end
try set_param(blk, 'sginterface', ''); catch; end
try set_param(blk, 'maskContainerNames', 'group4'); catch; end
try set_param(blk, 'block_config', 'sysgen:gateway_out_config'); catch; end
try set_param(blk, 'block_width_w', '590'); catch; end
try set_param(blk, 'block_height_w', '620'); catch; end
try set_param(blk, 'block_width', '620'); catch; end
try set_param(blk, 'block_height', '750'); catch; end

% --- Instanciar Gateway Out3 ---
blk = [caminho_sub, '/Gateway Out3'];
add_block('hdlBasic/Gateway Out', blk, 'Position', [460, 490, 480, 520]);
set_param(blk, 'Orientation', 'down');
try set_param(blk, 'inherit_from_input', 'on'); catch; end
try set_param(blk, 'bool_to_boolean', 'off'); catch; end
try set_param(blk, 'hdl_port', 'off'); catch; end
try set_param(blk, 'rows', '1'); catch; end
try set_param(blk, 'columns', '1'); catch; end
try set_param(blk, 'UseAsDAC', 'off'); catch; end
try set_param(blk, 'DACChannel', '''1'''); catch; end
try set_param(blk, 'interface', 'None'); catch; end
try set_param(blk, 'automatic_assignment', 'on'); catch; end
try set_param(blk, 'address_offset', 'hex2dec(''00'')'); catch; end
try set_param(blk, 'intf_name', ''''''); catch; end
try set_param(blk, 'intf_description', ''''''); catch; end
try set_param(blk, 'timing_constraint', 'None'); catch; end
try set_param(blk, 'locs_specified', 'off'); catch; end
try set_param(blk, 'LOCs', '{}'); catch; end
try set_param(blk, 'io_standard', '{}'); catch; end
try set_param(blk, 'sginterface', ''); catch; end
try set_param(blk, 'maskContainerNames', 'group4'); catch; end
try set_param(blk, 'block_config', 'sysgen:gateway_out_config'); catch; end
try set_param(blk, 'block_width_w', '590'); catch; end
try set_param(blk, 'block_height_w', '620'); catch; end
try set_param(blk, 'block_width', '620'); catch; end
try set_param(blk, 'block_height', '750'); catch; end

% --- Instanciar Relational ---
blk = [caminho_sub, '/Relational'];
add_block('hdlBasic/Relational', blk, 'Position', [160, 189, 210, 216]);
set_param(blk, 'Orientation', 'left');
try set_param(blk, 'mode', 'a=b'); catch; end
try set_param(blk, 'op_type', 'Bool'); catch; end
try set_param(blk, 'en', 'off'); catch; end
try set_param(blk, 'latency', '0'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Relational_config'); catch; end

% --- Instanciar VALID_NOT_ZP ---
blk = [caminho_sub, '/VALID_NOT_ZP'];
add_block('hdlBasic/Logical', blk, 'Position', [-275, 276, -240, 429]);
try set_param(blk, 'logical_function', 'AND'); catch; end
try set_param(blk, 'inputs', '2'); catch; end
try set_param(blk, 'en', 'off'); catch; end
try set_param(blk, 'latency', '0'); catch; end
try set_param(blk, 'precision', 'Full'); catch; end
try set_param(blk, 'align_bp', 'on'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Logical_config'); catch; end

% --- Instanciar WR_END ---
blk = [caminho_sub, '/WR_END'];
add_block('hdlBasic/Logical', blk, 'Position', [83, 225, 112, 240]);
set_param(blk, 'Orientation', 'down');
try set_param(blk, 'logical_function', 'AND'); catch; end
try set_param(blk, 'inputs', '2'); catch; end
try set_param(blk, 'en', 'off'); catch; end
try set_param(blk, 'latency', '0'); catch; end
try set_param(blk, 'precision', 'Full'); catch; end
try set_param(blk, 'align_bp', 'on'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Logical_config'); catch; end

% --- Instanciar WR_END_rst ---
blk = [caminho_sub, '/WR_END_rst'];
add_block('hdlBasic/Logical', blk, 'Position', [78, 270, 107, 285]);
set_param(blk, 'Orientation', 'down');
try set_param(blk, 'logical_function', 'OR'); catch; end
try set_param(blk, 'inputs', '2'); catch; end
try set_param(blk, 'en', 'off'); catch; end
try set_param(blk, 'latency', '0'); catch; end
try set_param(blk, 'precision', 'Full'); catch; end
try set_param(blk, 'align_bp', 'on'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Logical_config'); catch; end

% --- Instanciar addr_dt ---
blk = [caminho_sub, '/addr_dt'];
add_block('hdlBasic/Gateway Out', blk, 'Position', [245, 490, 265, 520]);
set_param(blk, 'Orientation', 'down');
try set_param(blk, 'inherit_from_input', 'on'); catch; end
try set_param(blk, 'bool_to_boolean', 'off'); catch; end
try set_param(blk, 'hdl_port', 'off'); catch; end
try set_param(blk, 'rows', '1'); catch; end
try set_param(blk, 'columns', '1'); catch; end
try set_param(blk, 'UseAsDAC', 'off'); catch; end
try set_param(blk, 'DACChannel', '''1'''); catch; end
try set_param(blk, 'interface', 'None'); catch; end
try set_param(blk, 'automatic_assignment', 'on'); catch; end
try set_param(blk, 'address_offset', 'hex2dec(''00'')'); catch; end
try set_param(blk, 'intf_name', ''''''); catch; end
try set_param(blk, 'intf_description', ''''''); catch; end
try set_param(blk, 'timing_constraint', 'None'); catch; end
try set_param(blk, 'locs_specified', 'off'); catch; end
try set_param(blk, 'LOCs', '{}'); catch; end
try set_param(blk, 'io_standard', '{}'); catch; end
try set_param(blk, 'sginterface', ''); catch; end
try set_param(blk, 'maskContainerNames', 'group4'); catch; end
try set_param(blk, 'block_config', 'sysgen:gateway_out_config'); catch; end
try set_param(blk, 'block_width_w', '590'); catch; end
try set_param(blk, 'block_height_w', '620'); catch; end
try set_param(blk, 'block_width', '620'); catch; end
try set_param(blk, 'block_height', '750'); catch; end

% --- Instanciar can_write_dt ---
blk = [caminho_sub, '/can_write_dt'];
add_block('hdlBasic/Gateway Out', blk, 'Position', [-240, 490, -220, 520]);
set_param(blk, 'Orientation', 'down');
try set_param(blk, 'inherit_from_input', 'on'); catch; end
try set_param(blk, 'bool_to_boolean', 'off'); catch; end
try set_param(blk, 'hdl_port', 'off'); catch; end
try set_param(blk, 'rows', '1'); catch; end
try set_param(blk, 'columns', '1'); catch; end
try set_param(blk, 'UseAsDAC', 'off'); catch; end
try set_param(blk, 'DACChannel', '''1'''); catch; end
try set_param(blk, 'interface', 'None'); catch; end
try set_param(blk, 'automatic_assignment', 'on'); catch; end
try set_param(blk, 'address_offset', 'hex2dec(''00'')'); catch; end
try set_param(blk, 'intf_name', ''''''); catch; end
try set_param(blk, 'intf_description', ''''''); catch; end
try set_param(blk, 'timing_constraint', 'None'); catch; end
try set_param(blk, 'locs_specified', 'off'); catch; end
try set_param(blk, 'LOCs', '{}'); catch; end
try set_param(blk, 'io_standard', '{}'); catch; end
try set_param(blk, 'sginterface', ''); catch; end
try set_param(blk, 'maskContainerNames', 'group4'); catch; end
try set_param(blk, 'block_config', 'sysgen:gateway_out_config'); catch; end
try set_param(blk, 'block_width_w', '590'); catch; end
try set_param(blk, 'block_height_w', '620'); catch; end
try set_param(blk, 'block_width', '620'); catch; end
try set_param(blk, 'block_height', '750'); catch; end

% --- Instanciar globalwr_en ---
blk = [caminho_sub, '/globalwr_en'];
add_block('hdlBasic/Gateway Out', blk, 'Position', [-10, 490, 10, 520]);
set_param(blk, 'Orientation', 'down');
try set_param(blk, 'inherit_from_input', 'off'); catch; end
try set_param(blk, 'bool_to_boolean', 'off'); catch; end
try set_param(blk, 'hdl_port', 'off'); catch; end
try set_param(blk, 'rows', '1'); catch; end
try set_param(blk, 'columns', '1'); catch; end
try set_param(blk, 'UseAsDAC', 'off'); catch; end
try set_param(blk, 'DACChannel', '''1'''); catch; end
try set_param(blk, 'interface', 'None'); catch; end
try set_param(blk, 'automatic_assignment', 'on'); catch; end
try set_param(blk, 'address_offset', 'hex2dec(''00'')'); catch; end
try set_param(blk, 'intf_name', ''''''); catch; end
try set_param(blk, 'intf_description', ''''''); catch; end
try set_param(blk, 'timing_constraint', 'None'); catch; end
try set_param(blk, 'locs_specified', 'off'); catch; end
try set_param(blk, 'LOCs', '{}'); catch; end
try set_param(blk, 'io_standard', '{}'); catch; end
try set_param(blk, 'sginterface', ''); catch; end
try set_param(blk, 'maskContainerNames', 'group4'); catch; end
try set_param(blk, 'block_config', 'sysgen:gateway_out_config'); catch; end
try set_param(blk, 'block_width_w', '590'); catch; end
try set_param(blk, 'block_height_w', '620'); catch; end
try set_param(blk, 'block_width', '620'); catch; end
try set_param(blk, 'block_height', '750'); catch; end

% --- Instanciar s_ready_dt ---
blk = [caminho_sub, '/s_ready_dt'];
add_block('hdlBasic/Gateway Out', blk, 'Position', [-125, 490, -105, 520]);
set_param(blk, 'Orientation', 'down');
try set_param(blk, 'inherit_from_input', 'on'); catch; end
try set_param(blk, 'bool_to_boolean', 'off'); catch; end
try set_param(blk, 'hdl_port', 'off'); catch; end
try set_param(blk, 'rows', '1'); catch; end
try set_param(blk, 'columns', '1'); catch; end
try set_param(blk, 'UseAsDAC', 'off'); catch; end
try set_param(blk, 'DACChannel', '''1'''); catch; end
try set_param(blk, 'interface', 'None'); catch; end
try set_param(blk, 'automatic_assignment', 'on'); catch; end
try set_param(blk, 'address_offset', 'hex2dec(''00'')'); catch; end
try set_param(blk, 'intf_name', ''''''); catch; end
try set_param(blk, 'intf_description', ''''''); catch; end
try set_param(blk, 'timing_constraint', 'None'); catch; end
try set_param(blk, 'locs_specified', 'off'); catch; end
try set_param(blk, 'LOCs', '{}'); catch; end
try set_param(blk, 'io_standard', '{}'); catch; end
try set_param(blk, 'sginterface', ''); catch; end
try set_param(blk, 'maskContainerNames', 'group4'); catch; end
try set_param(blk, 'block_config', 'sysgen:gateway_out_config'); catch; end
try set_param(blk, 'block_width_w', '590'); catch; end
try set_param(blk, 'block_height_w', '620'); catch; end
try set_param(blk, 'block_width', '620'); catch; end
try set_param(blk, 'block_height', '750'); catch; end

% --- Instanciar s_valid_wrctrl ---
blk = [caminho_sub, '/s_valid_wrctrl'];
add_block('hdlBasic/Gateway Out', blk, 'Position', [-335, 490, -315, 520]);
set_param(blk, 'Orientation', 'down');
try set_param(blk, 'inherit_from_input', 'off'); catch; end
try set_param(blk, 'bool_to_boolean', 'off'); catch; end
try set_param(blk, 'hdl_port', 'off'); catch; end
try set_param(blk, 'rows', '1'); catch; end
try set_param(blk, 'columns', '1'); catch; end
try set_param(blk, 'UseAsDAC', 'off'); catch; end
try set_param(blk, 'DACChannel', '''1'''); catch; end
try set_param(blk, 'interface', 'None'); catch; end
try set_param(blk, 'automatic_assignment', 'on'); catch; end
try set_param(blk, 'address_offset', 'hex2dec(''00'')'); catch; end
try set_param(blk, 'intf_name', ''''''); catch; end
try set_param(blk, 'intf_description', ''''''); catch; end
try set_param(blk, 'timing_constraint', 'None'); catch; end
try set_param(blk, 'locs_specified', 'off'); catch; end
try set_param(blk, 'LOCs', '{}'); catch; end
try set_param(blk, 'io_standard', '{}'); catch; end
try set_param(blk, 'sginterface', ''); catch; end
try set_param(blk, 'maskContainerNames', 'group4'); catch; end
try set_param(blk, 'block_config', 'sysgen:gateway_out_config'); catch; end
try set_param(blk, 'block_width_w', '590'); catch; end
try set_param(blk, 'block_height_w', '620'); catch; end
try set_param(blk, 'block_width', '620'); catch; end
try set_param(blk, 'block_height', '750'); catch; end

% --- Instanciar wr_frame_done ---
blk = [caminho_sub, '/wr_frame_done'];
add_block('built-in/Outport', blk, 'Position', [495, 293, 525, 307]);
set_param(blk, 'Port', '1');

% --- Instanciar addr_wr ---
blk = [caminho_sub, '/addr_wr'];
add_block('built-in/Outport', blk, 'Position', [495, 333, 525, 347]);
set_param(blk, 'Port', '2');

% --- Instanciar global_wr_en ---
blk = [caminho_sub, '/global_wr_en'];
add_block('built-in/Outport', blk, 'Position', [495, 393, 525, 407]);
set_param(blk, 'Port', '3');

% --- Instanciar data_out0 ---
blk = [caminho_sub, '/data_out0'];
add_block('built-in/Outport', blk, 'Position', [-600, 203, -570, 217]);
set_param(blk, 'Port', '4');

% --- Instanciar data_out1 ---
blk = [caminho_sub, '/data_out1'];
add_block('built-in/Outport', blk, 'Position', [-600, 233, -570, 247]);
set_param(blk, 'Port', '5');

% --- Instanciar data_out2 ---
blk = [caminho_sub, '/data_out2'];
add_block('built-in/Outport', blk, 'Position', [-600, 263, -570, 277]);
set_param(blk, 'Port', '6');

% --- Instanciar data_out3 ---
blk = [caminho_sub, '/data_out3'];
add_block('built-in/Outport', blk, 'Position', [-600, 293, -570, 307]);
set_param(blk, 'Port', '7');

% --- Instanciar data_out4 ---
blk = [caminho_sub, '/data_out4'];
add_block('built-in/Outport', blk, 'Position', [-600, 323, -570, 337]);
set_param(blk, 'Port', '8');

% --- Instanciar data_out5 ---
blk = [caminho_sub, '/data_out5'];
add_block('built-in/Outport', blk, 'Position', [-600, 353, -570, 367]);
set_param(blk, 'Port', '9');

% --- Instanciar data_out6 ---
blk = [caminho_sub, '/data_out6'];
add_block('built-in/Outport', blk, 'Position', [-600, 383, -570, 397]);
set_param(blk, 'Port', '10');

% --- Instanciar data_out7 ---
blk = [caminho_sub, '/data_out7'];
add_block('built-in/Outport', blk, 'Position', [-600, 413, -570, 427]);
set_param(blk, 'Port', '11');

% --- Instanciar s_ready ---
blk = [caminho_sub, '/s_ready'];
add_block('built-in/Outport', blk, 'Position', [-70, 208, -40, 222]);
set_param(blk, 'Port', '12');

 


 % lines
add_line(caminho_sub, 'WR_END_rst/1', 'wr_frame_done/1', 'autorouting', 'on');
add_line(caminho_sub, 'WR_END_rst/1', 'Addr_Write_BRAM2_1/1', 'autorouting', 'on');
add_line(caminho_sub, 'WR_END/1', 'WR_END_rst/2', 'autorouting', 'on');
add_line(caminho_sub, 'reset/1', 'WR_END_rst/1', 'autorouting', 'on');
add_line(caminho_sub, 's_valid/1', 's_valid_wrctrl/1', 'autorouting', 'on');
add_line(caminho_sub, 's_valid/1', 'VALID_NOT_ZP/2', 'autorouting', 'on');
add_line(caminho_sub, 'Addr_Write_BRAM2_1/1', 'Relational/2', 'autorouting', 'on');
add_line(caminho_sub, 'Addr_Write_BRAM2_1/1', 'BitBasher/1', 'autorouting', 'on');
add_line(caminho_sub, 'Addr_Write_BRAM2_1/1', 'addr_dt/1', 'autorouting', 'on');
add_line(caminho_sub, 'can_write/1', 's_ready/1', 'autorouting', 'on');
add_line(caminho_sub, 'can_write/1', 's_ready_dt/1', 'autorouting', 'on');
add_line(caminho_sub, 'can_write/1', 'VALID_NOT_ZP/1', 'autorouting', 'on');
add_line(caminho_sub, 'can_write/1', 'can_write_dt/1', 'autorouting', 'on');
add_line(caminho_sub, 'data_in0/1', 'data_out0/1', 'autorouting', 'on');
add_line(caminho_sub, 'data_in1/1', 'data_out1/1', 'autorouting', 'on');
add_line(caminho_sub, 'data_in2/1', 'data_out2/1', 'autorouting', 'on');
add_line(caminho_sub, 'data_in3/1', 'data_out3/1', 'autorouting', 'on');
add_line(caminho_sub, 'data_in4/1', 'data_out4/1', 'autorouting', 'on');
add_line(caminho_sub, 'data_in5/1', 'data_out5/1', 'autorouting', 'on');
add_line(caminho_sub, 'data_in6/1', 'data_out6/1', 'autorouting', 'on');
add_line(caminho_sub, 'data_in7/1', 'data_out7/1', 'autorouting', 'on');
add_line(caminho_sub, 'VALID_NOT_ZP/1', 'WR_END/1', 'autorouting', 'on');
add_line(caminho_sub, 'VALID_NOT_ZP/1', 'Addr_Write_BRAM2_1/2', 'autorouting', 'on');
add_line(caminho_sub, 'VALID_NOT_ZP/1', 'global_wr_en/1', 'autorouting', 'on');
add_line(caminho_sub, 'VALID_NOT_ZP/1', 'globalwr_en/1', 'autorouting', 'on');
add_line(caminho_sub, 'Constant8/1', 'Relational/1', 'autorouting', 'on');
add_line(caminho_sub, 'Relational/1', 'WR_END/2', 'autorouting', 'on');
add_line(caminho_sub, 'BitBasher/1', 'Gateway Out/1', 'autorouting', 'on');
add_line(caminho_sub, 'BitBasher/1', 'addr_wr/1', 'autorouting', 'on');
add_line(caminho_sub, 'BitBasher/1', 'Gateway Out3/1', 'autorouting', 'on');

pause(2);

% Buf Ctrl DT
caminho_sub = [novo_modelo, '/OTFS_Tx/BufCtrlDT'];
set_param(caminho_sub, 'BackgroundColor', 'orange');

 
% --- Instanciar wr_frame_done ---
blk = [caminho_sub, '/wr_frame_done'];
add_block('built-in/Inport', blk, 'Position', [785, 113, 815, 127]);
set_param(blk, 'Orientation', 'left');
set_param(blk, 'Port', '1');

% --- Instanciar reset ---
blk = [caminho_sub, '/reset'];
add_block('built-in/Inport', blk, 'Position', [845, 133, 875, 147]);
set_param(blk, 'Orientation', 'left');
set_param(blk, 'Port', '2');

% --- Instanciar rd_frame_done ---
blk = [caminho_sub, '/rd_frame_done'];
add_block('built-in/Inport', blk, 'Position', [790, 178, 820, 192]);
set_param(blk, 'Orientation', 'left');
set_param(blk, 'Port', '3');

% --- Instanciar AddSub ---
blk = [caminho_sub, '/AddSub'];
add_block('hdlBasic/AddSub', blk, 'Position', [510, 226, 555, 264]);
set_param(blk, 'Orientation', 'left');
try set_param(blk, 'mode', 'Addition'); catch; end
try set_param(blk, 'use_carryin', 'off'); catch; end
try set_param(blk, 'use_carryout', 'off'); catch; end
try set_param(blk, 'en', 'off'); catch; end
try set_param(blk, 'latency', '0'); catch; end
try set_param(blk, 'precision', 'User Defined'); catch; end
try set_param(blk, 'arith_type', 'Signed  (2''s comp)'); catch; end
try set_param(blk, 'bin_pt', '0'); catch; end
try set_param(blk, 'n_bits', '3'); catch; end
try set_param(blk, 'quantization', 'Truncate'); catch; end
try set_param(blk, 'overflow', 'Saturate'); catch; end
try set_param(blk, 'use_behavioral_HDL', 'off'); catch; end
try set_param(blk, 'hw_selection', 'Fabric'); catch; end
try set_param(blk, 'pipelined', 'off'); catch; end
try set_param(blk, 'use_rpm', ''); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Addsub_config'); catch; end

% --- Instanciar AddSub1 ---
blk = [caminho_sub, '/AddSub1'];
add_block('hdlBasic/AddSub', blk, 'Position', [395, 225, 445, 300]);
set_param(blk, 'Orientation', 'left');
try set_param(blk, 'mode', 'Subtraction'); catch; end
try set_param(blk, 'use_carryin', 'off'); catch; end
try set_param(blk, 'use_carryout', 'off'); catch; end
try set_param(blk, 'en', 'off'); catch; end
try set_param(blk, 'latency', '0'); catch; end
try set_param(blk, 'precision', 'User Defined'); catch; end
try set_param(blk, 'arith_type', 'Unsigned'); catch; end
try set_param(blk, 'bin_pt', '0'); catch; end
try set_param(blk, 'n_bits', '2'); catch; end
try set_param(blk, 'quantization', 'Truncate'); catch; end
try set_param(blk, 'overflow', 'Saturate'); catch; end
try set_param(blk, 'use_behavioral_HDL', 'off'); catch; end
try set_param(blk, 'hw_selection', 'Fabric'); catch; end
try set_param(blk, 'pipelined', 'off'); catch; end
try set_param(blk, 'use_rpm', ''); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Addsub_config'); catch; end

% --- Instanciar Constant ---
blk = [caminho_sub, '/Constant'];
add_block('hdlBasic/Constant', blk, 'Position', [290, 349, 325, 371]);
try set_param(blk, 'const', '0'); catch; end
try set_param(blk, 'gui_display_data_type', 'Fixed-point'); catch; end
try set_param(blk, 'arith_type', 'Unsigned'); catch; end
try set_param(blk, 'bin_pt', '0'); catch; end
try set_param(blk, 'n_bits', '2'); catch; end
try set_param(blk, 'explicit_period', 'on'); catch; end
try set_param(blk, 'period', 'T_sim'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Constant_config'); catch; end

% --- Instanciar Constant1 ---
blk = [caminho_sub, '/Constant1'];
add_block('hdlBasic/Constant', blk, 'Position', [290, 434, 325, 456]);
try set_param(blk, 'const', '2'); catch; end
try set_param(blk, 'gui_display_data_type', 'Fixed-point'); catch; end
try set_param(blk, 'arith_type', 'Unsigned'); catch; end
try set_param(blk, 'bin_pt', '0'); catch; end
try set_param(blk, 'n_bits', '2'); catch; end
try set_param(blk, 'explicit_period', 'on'); catch; end
try set_param(blk, 'period', 'T_sim'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Constant_config'); catch; end

% --- Instanciar Convert ---
blk = [caminho_sub, '/Convert'];
add_block('hdlBasic/Convert', blk, 'Position', [620, 267, 655, 293]);
set_param(blk, 'Orientation', 'left');
try set_param(blk, 'gui_display_data_type', 'Fixed-point'); catch; end
try set_param(blk, 'arith_type', 'Unsigned'); catch; end
try set_param(blk, 'bin_pt', '0'); catch; end
try set_param(blk, 'n_bits', '2'); catch; end
try set_param(blk, 'quantization', 'Truncate'); catch; end
try set_param(blk, 'overflow', 'Saturate'); catch; end
try set_param(blk, 'en', 'off'); catch; end
try set_param(blk, 'latency', '0'); catch; end
try set_param(blk, 'pipeline', 'off'); catch; end
try set_param(blk, 'maskContainerNames', 'group2'); catch; end
try set_param(blk, 'block_config', 'sysgen:Convert_config'); catch; end
try set_param(blk, 'block_width', '595'); catch; end
try set_param(blk, 'block_height', '885'); catch; end

% --- Instanciar Convert1 ---
blk = [caminho_sub, '/Convert1'];
add_block('hdlBasic/Convert', blk, 'Position', [620, 222, 655, 248]);
set_param(blk, 'Orientation', 'left');
try set_param(blk, 'gui_display_data_type', 'Fixed-point'); catch; end
try set_param(blk, 'arith_type', 'Unsigned'); catch; end
try set_param(blk, 'bin_pt', '0'); catch; end
try set_param(blk, 'n_bits', '2'); catch; end
try set_param(blk, 'quantization', 'Truncate'); catch; end
try set_param(blk, 'overflow', 'Saturate'); catch; end
try set_param(blk, 'en', 'off'); catch; end
try set_param(blk, 'latency', '0'); catch; end
try set_param(blk, 'pipeline', 'off'); catch; end
try set_param(blk, 'param_sync_needed', ''); catch; end
try set_param(blk, 'block_config', 'sysgen:Convert_config'); catch; end
try set_param(blk, 'block_width', '595'); catch; end
try set_param(blk, 'block_height', '885'); catch; end

% --- Instanciar Gateway Out3 ---
blk = [caminho_sub, '/Gateway Out3'];
add_block('hdlBasic/Gateway Out', blk, 'Position', [300, -115, 320, -75]);
set_param(blk, 'Orientation', 'up');
try set_param(blk, 'inherit_from_input', 'off'); catch; end
try set_param(blk, 'bool_to_boolean', 'off'); catch; end
try set_param(blk, 'hdl_port', 'off'); catch; end
try set_param(blk, 'rows', '1'); catch; end
try set_param(blk, 'columns', '1'); catch; end
try set_param(blk, 'UseAsDAC', 'off'); catch; end
try set_param(blk, 'DACChannel', '''1'''); catch; end
try set_param(blk, 'interface', 'None'); catch; end
try set_param(blk, 'automatic_assignment', 'on'); catch; end
try set_param(blk, 'address_offset', 'hex2dec(''00'')'); catch; end
try set_param(blk, 'intf_name', ''''''); catch; end
try set_param(blk, 'intf_description', ''''''); catch; end
try set_param(blk, 'timing_constraint', 'None'); catch; end
try set_param(blk, 'locs_specified', 'off'); catch; end
try set_param(blk, 'LOCs', '{}'); catch; end
try set_param(blk, 'io_standard', '{}'); catch; end
try set_param(blk, 'sginterface', ''); catch; end
try set_param(blk, 'maskContainerNames', 'group4'); catch; end
try set_param(blk, 'block_config', 'sysgen:gateway_out_config'); catch; end
try set_param(blk, 'block_width_w', '590'); catch; end
try set_param(blk, 'block_height_w', '620'); catch; end
try set_param(blk, 'block_width', '620'); catch; end
try set_param(blk, 'block_height', '750'); catch; end

% --- Instanciar Gateway Out5 ---
blk = [caminho_sub, '/Gateway Out5'];
add_block('hdlBasic/Gateway Out', blk, 'Position', [350, -115, 370, -75]);
set_param(blk, 'Orientation', 'up');
try set_param(blk, 'inherit_from_input', 'off'); catch; end
try set_param(blk, 'bool_to_boolean', 'off'); catch; end
try set_param(blk, 'hdl_port', 'off'); catch; end
try set_param(blk, 'rows', '1'); catch; end
try set_param(blk, 'columns', '1'); catch; end
try set_param(blk, 'UseAsDAC', 'off'); catch; end
try set_param(blk, 'DACChannel', '''1'''); catch; end
try set_param(blk, 'interface', 'None'); catch; end
try set_param(blk, 'automatic_assignment', 'on'); catch; end
try set_param(blk, 'address_offset', 'hex2dec(''00'')'); catch; end
try set_param(blk, 'intf_name', ''''''); catch; end
try set_param(blk, 'intf_description', ''''''); catch; end
try set_param(blk, 'timing_constraint', 'None'); catch; end
try set_param(blk, 'locs_specified', 'off'); catch; end
try set_param(blk, 'LOCs', '{}'); catch; end
try set_param(blk, 'io_standard', '{}'); catch; end
try set_param(blk, 'sginterface', ''); catch; end
try set_param(blk, 'maskContainerNames', 'group4'); catch; end
try set_param(blk, 'block_config', 'sysgen:gateway_out_config'); catch; end
try set_param(blk, 'block_width_w', '590'); catch; end
try set_param(blk, 'block_height_w', '620'); catch; end
try set_param(blk, 'block_width', '620'); catch; end
try set_param(blk, 'block_height', '750'); catch; end

% --- Instanciar Relational ---
blk = [caminho_sub, '/Relational'];
add_block('hdlBasic/Relational', blk, 'Position', [360, 317, 415, 373]);
try set_param(blk, 'mode', 'a>b'); catch; end
try set_param(blk, 'op_type', 'Bool'); catch; end
try set_param(blk, 'en', 'off'); catch; end
try set_param(blk, 'latency', '0'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Relational_config'); catch; end

% --- Instanciar Relational1 ---
blk = [caminho_sub, '/Relational1'];
add_block('hdlBasic/Relational', blk, 'Position', [360, 402, 415, 458]);
try set_param(blk, 'mode', 'a<b'); catch; end
try set_param(blk, 'op_type', 'Bool'); catch; end
try set_param(blk, 'en', 'off'); catch; end
try set_param(blk, 'latency', '0'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Relational_config'); catch; end

% --- Instanciar Slice2 ---
blk = [caminho_sub, '/Slice2'];
add_block('hdlBasic/Slice', blk, 'Position', [450, 162, 490, 188]);
set_param(blk, 'Orientation', 'left');
try set_param(blk, 'nbits', '1'); catch; end
try set_param(blk, 'boolean_output', 'on'); catch; end
try set_param(blk, 'mode', 'Lower Bit Location + Width'); catch; end
try set_param(blk, 'bit1', '0'); catch; end
try set_param(blk, 'base1', 'MSB of Input'); catch; end
try set_param(blk, 'bit0', '0'); catch; end
try set_param(blk, 'base0', 'LSB of Input'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Slice_config'); catch; end

% --- Instanciar Slice3 ---
blk = [caminho_sub, '/Slice3'];
add_block('hdlBasic/Slice', blk, 'Position', [450, 97, 490, 123]);
set_param(blk, 'Orientation', 'left');
try set_param(blk, 'nbits', '1'); catch; end
try set_param(blk, 'boolean_output', 'on'); catch; end
try set_param(blk, 'mode', 'Lower Bit Location + Width'); catch; end
try set_param(blk, 'bit1', '0'); catch; end
try set_param(blk, 'base1', 'MSB of Input'); catch; end
try set_param(blk, 'bit0', '0'); catch; end
try set_param(blk, 'base0', 'LSB of Input'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Slice_config'); catch; end

% --- Instanciar db_bank_rd Out4 ---
blk = [caminho_sub, '/db_bank_rd Out4'];
add_block('hdlBasic/Gateway Out', blk, 'Position', [540, -115, 560, -75]);
set_param(blk, 'Orientation', 'up');
try set_param(blk, 'inherit_from_input', 'off'); catch; end
try set_param(blk, 'bool_to_boolean', 'off'); catch; end
try set_param(blk, 'hdl_port', 'off'); catch; end
try set_param(blk, 'rows', '1'); catch; end
try set_param(blk, 'columns', '1'); catch; end
try set_param(blk, 'UseAsDAC', 'off'); catch; end
try set_param(blk, 'DACChannel', '''1'''); catch; end
try set_param(blk, 'interface', 'None'); catch; end
try set_param(blk, 'automatic_assignment', 'on'); catch; end
try set_param(blk, 'address_offset', 'hex2dec(''00'')'); catch; end
try set_param(blk, 'intf_name', ''''''); catch; end
try set_param(blk, 'intf_description', ''''''); catch; end
try set_param(blk, 'timing_constraint', 'None'); catch; end
try set_param(blk, 'locs_specified', 'off'); catch; end
try set_param(blk, 'LOCs', '{}'); catch; end
try set_param(blk, 'io_standard', '{}'); catch; end
try set_param(blk, 'sginterface', ''); catch; end
try set_param(blk, 'maskContainerNames', 'group4'); catch; end
try set_param(blk, 'block_config', 'sysgen:gateway_out_config'); catch; end
try set_param(blk, 'block_width_w', '590'); catch; end
try set_param(blk, 'block_height_w', '620'); catch; end
try set_param(blk, 'block_width', '620'); catch; end
try set_param(blk, 'block_height', '750'); catch; end

% --- Instanciar db_bank_wr ---
blk = [caminho_sub, '/db_bank_wr'];
add_block('hdlBasic/Gateway Out', blk, 'Position', [490, 15, 510, 55]);
set_param(blk, 'Orientation', 'up');
try set_param(blk, 'inherit_from_input', 'off'); catch; end
try set_param(blk, 'bool_to_boolean', 'off'); catch; end
try set_param(blk, 'hdl_port', 'off'); catch; end
try set_param(blk, 'rows', '1'); catch; end
try set_param(blk, 'columns', '1'); catch; end
try set_param(blk, 'UseAsDAC', 'off'); catch; end
try set_param(blk, 'DACChannel', '''1'''); catch; end
try set_param(blk, 'interface', 'None'); catch; end
try set_param(blk, 'automatic_assignment', 'on'); catch; end
try set_param(blk, 'address_offset', 'hex2dec(''00'')'); catch; end
try set_param(blk, 'intf_name', ''''''); catch; end
try set_param(blk, 'intf_description', ''''''); catch; end
try set_param(blk, 'timing_constraint', 'None'); catch; end
try set_param(blk, 'locs_specified', 'off'); catch; end
try set_param(blk, 'LOCs', '{}'); catch; end
try set_param(blk, 'io_standard', '{}'); catch; end
try set_param(blk, 'sginterface', ''); catch; end
try set_param(blk, 'maskContainerNames', 'group4'); catch; end
try set_param(blk, 'block_config', 'sysgen:gateway_out_config'); catch; end
try set_param(blk, 'block_width_w', '590'); catch; end
try set_param(blk, 'block_height_w', '620'); catch; end
try set_param(blk, 'block_width', '620'); catch; end
try set_param(blk, 'block_height', '750'); catch; end

% --- Instanciar db_frames_in_buf ---
blk = [caminho_sub, '/db_frames_in_buf'];
add_block('hdlBasic/Gateway Out', blk, 'Position', [130, 255, 170, 275]);
set_param(blk, 'Orientation', 'left');
try set_param(blk, 'inherit_from_input', 'off'); catch; end
try set_param(blk, 'bool_to_boolean', 'off'); catch; end
try set_param(blk, 'hdl_port', 'off'); catch; end
try set_param(blk, 'rows', '1'); catch; end
try set_param(blk, 'columns', '1'); catch; end
try set_param(blk, 'UseAsDAC', 'off'); catch; end
try set_param(blk, 'DACChannel', '''1'''); catch; end
try set_param(blk, 'interface', 'None'); catch; end
try set_param(blk, 'automatic_assignment', 'on'); catch; end
try set_param(blk, 'address_offset', 'hex2dec(''00'')'); catch; end
try set_param(blk, 'intf_name', ''''''); catch; end
try set_param(blk, 'intf_description', ''''''); catch; end
try set_param(blk, 'timing_constraint', 'None'); catch; end
try set_param(blk, 'locs_specified', 'off'); catch; end
try set_param(blk, 'LOCs', '{}'); catch; end
try set_param(blk, 'io_standard', '{}'); catch; end
try set_param(blk, 'sginterface', ''); catch; end
try set_param(blk, 'maskContainerNames', 'group4'); catch; end
try set_param(blk, 'block_config', 'sysgen:gateway_out_config'); catch; end
try set_param(blk, 'block_width_w', '590'); catch; end
try set_param(blk, 'block_height_w', '620'); catch; end
try set_param(blk, 'block_width', '620'); catch; end
try set_param(blk, 'block_height', '750'); catch; end

% --- Instanciar db_rd_done ---
blk = [caminho_sub, '/db_rd_done'];
add_block('hdlBasic/Gateway Out', blk, 'Position', [705, -35, 725, 5]);
set_param(blk, 'Orientation', 'up');
try set_param(blk, 'inherit_from_input', 'off'); catch; end
try set_param(blk, 'bool_to_boolean', 'off'); catch; end
try set_param(blk, 'hdl_port', 'off'); catch; end
try set_param(blk, 'rows', '1'); catch; end
try set_param(blk, 'columns', '1'); catch; end
try set_param(blk, 'UseAsDAC', 'off'); catch; end
try set_param(blk, 'DACChannel', '''1'''); catch; end
try set_param(blk, 'interface', 'None'); catch; end
try set_param(blk, 'automatic_assignment', 'on'); catch; end
try set_param(blk, 'address_offset', 'hex2dec(''00'')'); catch; end
try set_param(blk, 'intf_name', ''''''); catch; end
try set_param(blk, 'intf_description', ''''''); catch; end
try set_param(blk, 'timing_constraint', 'None'); catch; end
try set_param(blk, 'locs_specified', 'off'); catch; end
try set_param(blk, 'LOCs', '{}'); catch; end
try set_param(blk, 'io_standard', '{}'); catch; end
try set_param(blk, 'sginterface', ''); catch; end
try set_param(blk, 'maskContainerNames', 'group4'); catch; end
try set_param(blk, 'block_config', 'sysgen:gateway_out_config'); catch; end
try set_param(blk, 'block_width_w', '590'); catch; end
try set_param(blk, 'block_height_w', '620'); catch; end
try set_param(blk, 'block_width', '620'); catch; end
try set_param(blk, 'block_height', '750'); catch; end

% --- Instanciar db_wr_done ---
blk = [caminho_sub, '/db_wr_done'];
add_block('hdlBasic/Gateway Out', blk, 'Position', [675, -35, 695, 5]);
set_param(blk, 'Orientation', 'up');
try set_param(blk, 'inherit_from_input', 'off'); catch; end
try set_param(blk, 'bool_to_boolean', 'off'); catch; end
try set_param(blk, 'hdl_port', 'off'); catch; end
try set_param(blk, 'rows', '1'); catch; end
try set_param(blk, 'columns', '1'); catch; end
try set_param(blk, 'UseAsDAC', 'off'); catch; end
try set_param(blk, 'DACChannel', '''1'''); catch; end
try set_param(blk, 'interface', 'None'); catch; end
try set_param(blk, 'automatic_assignment', 'on'); catch; end
try set_param(blk, 'address_offset', 'hex2dec(''00'')'); catch; end
try set_param(blk, 'intf_name', ''''''); catch; end
try set_param(blk, 'intf_description', ''''''); catch; end
try set_param(blk, 'timing_constraint', 'None'); catch; end
try set_param(blk, 'locs_specified', 'off'); catch; end
try set_param(blk, 'LOCs', '{}'); catch; end
try set_param(blk, 'io_standard', '{}'); catch; end
try set_param(blk, 'sginterface', ''); catch; end
try set_param(blk, 'maskContainerNames', 'group4'); catch; end
try set_param(blk, 'block_config', 'sysgen:gateway_out_config'); catch; end
try set_param(blk, 'block_width_w', '590'); catch; end
try set_param(blk, 'block_height_w', '620'); catch; end
try set_param(blk, 'block_width', '620'); catch; end
try set_param(blk, 'block_height', '750'); catch; end

% --- Instanciar frames_in_buffer ---
blk = [caminho_sub, '/frames_in_buffer'];
add_block('hdlBasic/Register', blk, 'Position', [285, 247, 330, 283]);
set_param(blk, 'Orientation', 'left');
try set_param(blk, 'init', '0'); catch; end
try set_param(blk, 'rst', 'on'); catch; end
try set_param(blk, 'en', 'off'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Register_config'); catch; end

% --- Instanciar rd_bank ---
blk = [caminho_sub, '/rd_bank'];
add_block('hdlBasic/Counter', blk, 'Position', [580, 161, 645, 194]);
set_param(blk, 'Orientation', 'left');
try set_param(blk, 'cnt_type', 'Count limited'); catch; end
try set_param(blk, 'cnt_to', '1'); catch; end
try set_param(blk, 'operation', 'Up'); catch; end
try set_param(blk, 'start_count', '0'); catch; end
try set_param(blk, 'cnt_by_val', '1'); catch; end
try set_param(blk, 'arith_type', 'Unsigned'); catch; end
try set_param(blk, 'n_bits', '2'); catch; end
try set_param(blk, 'bin_pt', '0'); catch; end
try set_param(blk, 'load_pin', 'off'); catch; end
try set_param(blk, 'rst', 'on'); catch; end
try set_param(blk, 'en', 'on'); catch; end
try set_param(blk, 'explicit_period', 'Explicit'); catch; end
try set_param(blk, 'period', 'T_sim'); catch; end
try set_param(blk, 'use_behavioral_HDL', 'off'); catch; end
try set_param(blk, 'implementation', 'Fabric'); catch; end
try set_param(blk, 'use_rpm', ''); catch; end
try set_param(blk, 'xlcconfig', ''); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Counter_config'); catch; end
try set_param(blk, 'block_width', '531'); catch; end
try set_param(blk, 'block_height', '1023'); catch; end

% --- Instanciar wr_bank_sel ---
blk = [caminho_sub, '/wr_bank_sel'];
add_block('hdlBasic/Counter', blk, 'Position', [580, 96, 645, 129]);
set_param(blk, 'Orientation', 'left');
try set_param(blk, 'cnt_type', 'Count limited'); catch; end
try set_param(blk, 'cnt_to', '1'); catch; end
try set_param(blk, 'operation', 'Up'); catch; end
try set_param(blk, 'start_count', '0'); catch; end
try set_param(blk, 'cnt_by_val', '1'); catch; end
try set_param(blk, 'arith_type', 'Unsigned'); catch; end
try set_param(blk, 'n_bits', '2'); catch; end
try set_param(blk, 'bin_pt', '0'); catch; end
try set_param(blk, 'load_pin', 'off'); catch; end
try set_param(blk, 'rst', 'on'); catch; end
try set_param(blk, 'en', 'on'); catch; end
try set_param(blk, 'explicit_period', 'Explicit'); catch; end
try set_param(blk, 'period', 'T_sim'); catch; end
try set_param(blk, 'use_behavioral_HDL', 'off'); catch; end
try set_param(blk, 'implementation', 'Fabric'); catch; end
try set_param(blk, 'use_rpm', ''); catch; end
try set_param(blk, 'xlcconfig', ''); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Counter_config'); catch; end
try set_param(blk, 'block_width', '531'); catch; end
try set_param(blk, 'block_height', '1023'); catch; end

% --- Instanciar can_read ---
blk = [caminho_sub, '/can_read'];
add_block('built-in/Outport', blk, 'Position', [580, 338, 610, 352]);
set_param(blk, 'Port', '1');

% --- Instanciar bank_to_write ---
blk = [caminho_sub, '/bank_to_write'];
add_block('built-in/Outport', blk, 'Position', [265, 103, 295, 117]);
set_param(blk, 'Orientation', 'left');
set_param(blk, 'Port', '2');

% --- Instanciar bank_to_read ---
blk = [caminho_sub, '/bank_to_read'];
add_block('built-in/Outport', blk, 'Position', [265, 168, 295, 182]);
set_param(blk, 'Orientation', 'left');
set_param(blk, 'Port', '3');

% --- Instanciar can_write ---
blk = [caminho_sub, '/can_write'];
add_block('built-in/Outport', blk, 'Position', [580, 423, 610, 437]);
set_param(blk, 'Port', '4');

 


 % lines
add_line(caminho_sub, 'rd_frame_done/1', 'Convert/1', 'autorouting', 'on');
add_line(caminho_sub, 'rd_frame_done/1', 'rd_bank/2', 'autorouting', 'on');
add_line(caminho_sub, 'rd_frame_done/1', 'db_rd_done/1', 'autorouting', 'on');
add_line(caminho_sub, 'wr_frame_done/1', 'Convert1/1', 'autorouting', 'on');
add_line(caminho_sub, 'wr_frame_done/1', 'wr_bank_sel/2', 'autorouting', 'on');
add_line(caminho_sub, 'wr_frame_done/1', 'db_wr_done/1', 'autorouting', 'on');
add_line(caminho_sub, 'reset/1', 'wr_bank_sel/1', 'autorouting', 'on');
add_line(caminho_sub, 'reset/1', 'frames_in_buffer/2', 'autorouting', 'on');
add_line(caminho_sub, 'reset/1', 'rd_bank/1', 'autorouting', 'on');
add_line(caminho_sub, 'Convert1/1', 'AddSub/1', 'autorouting', 'on');
add_line(caminho_sub, 'Convert/1', 'AddSub1/2', 'autorouting', 'on');
add_line(caminho_sub, 'AddSub/1', 'AddSub1/1', 'autorouting', 'on');
add_line(caminho_sub, 'AddSub1/1', 'Gateway Out5/1', 'autorouting', 'on');
add_line(caminho_sub, 'AddSub1/1', 'frames_in_buffer/1', 'autorouting', 'on');
add_line(caminho_sub, 'Slice3/1', 'Gateway Out3/1', 'autorouting', 'on');
add_line(caminho_sub, 'Slice3/1', 'bank_to_write/1', 'autorouting', 'on');
add_line(caminho_sub, 'Slice2/1', 'bank_to_read/1', 'autorouting', 'on');
add_line(caminho_sub, 'Relational1/1', 'can_write/1', 'autorouting', 'on');
add_line(caminho_sub, 'Relational/1', 'can_read/1', 'autorouting', 'on');
add_line(caminho_sub, 'wr_bank_sel/1', 'Slice3/1', 'autorouting', 'on');
add_line(caminho_sub, 'wr_bank_sel/1', 'db_bank_wr/1', 'autorouting', 'on');
add_line(caminho_sub, 'rd_bank/1', 'Slice2/1', 'autorouting', 'on');
add_line(caminho_sub, 'rd_bank/1', 'db_bank_rd Out4/1', 'autorouting', 'on');
add_line(caminho_sub, 'Constant/1', 'Relational/2', 'autorouting', 'on');
add_line(caminho_sub, 'Constant1/1', 'Relational1/2', 'autorouting', 'on');
add_line(caminho_sub, 'frames_in_buffer/1', 'AddSub/2', 'autorouting', 'on');
add_line(caminho_sub, 'frames_in_buffer/1', 'Relational/1', 'autorouting', 'on');
add_line(caminho_sub, 'frames_in_buffer/1', 'Relational1/1', 'autorouting', 'on');
add_line(caminho_sub, 'frames_in_buffer/1', 'db_frames_in_buf/1', 'autorouting', 'on');

pause(2);

% Mem DT
caminho_sub = [novo_modelo, '/OTFS_Tx/Mem_DT'];
set_param(caminho_sub, 'BackgroundColor', 'orange');

% --- Instanciar bank_wr_sel ---
blk = [caminho_sub, '/bank_wr_sel'];
add_block('built-in/Inport', blk, 'Position', [560, -17, 590, -3]);
set_param(blk, 'Port', '1');

% --- Instanciar bank_rd_sel ---
blk = [caminho_sub, '/bank_rd_sel'];
add_block('built-in/Inport', blk, 'Position', [705, 238, 735, 252]);
set_param(blk, 'Port', '2');

% --- Instanciar addra ---
blk = [caminho_sub, '/addra'];
add_block('built-in/Inport', blk, 'Position', [650, 63, 680, 77]);
set_param(blk, 'Port', '3');

% --- Instanciar global_wr_en ---
blk = [caminho_sub, '/global_wr_en'];
add_block('built-in/Inport', blk, 'Position', [560, -62, 590, -48]);
set_param(blk, 'Port', '4');

% --- Instanciar data_in0 ---
blk = [caminho_sub, '/data_in0'];
add_block('built-in/Inport', blk, 'Position', [705, 83, 735, 97]);
set_param(blk, 'Port', '5');

% --- Instanciar data_in1 ---
blk = [caminho_sub, '/data_in1'];
add_block('built-in/Inport', blk, 'Position', [935, 283, 965, 297]);
set_param(blk, 'Port', '6');

% --- Instanciar data_in2 ---
blk = [caminho_sub, '/data_in2'];
add_block('built-in/Inport', blk, 'Position', [900, 443, 930, 457]);
set_param(blk, 'Port', '7');

% --- Instanciar data_in3 ---
blk = [caminho_sub, '/data_in3'];
add_block('built-in/Inport', blk, 'Position', [900, 633, 930, 647]);
set_param(blk, 'Port', '8');

% --- Instanciar data_in4 ---
blk = [caminho_sub, '/data_in4'];
add_block('built-in/Inport', blk, 'Position', [900, 823, 930, 837]);
set_param(blk, 'Port', '9');

% --- Instanciar data_in5 ---
blk = [caminho_sub, '/data_in5'];
add_block('built-in/Inport', blk, 'Position', [900, 1083, 930, 1097]);
set_param(blk, 'Port', '10');

% --- Instanciar data_in6 ---
blk = [caminho_sub, '/data_in6'];
add_block('built-in/Inport', blk, 'Position', [900, 1228, 930, 1242]);
set_param(blk, 'Port', '11');

% --- Instanciar data_in7 ---
blk = [caminho_sub, '/data_in7'];
add_block('built-in/Inport', blk, 'Position', [900, 1428, 930, 1442]);
set_param(blk, 'Port', '12');

% --- Instanciar reset ---
blk = [caminho_sub, '/reset'];
add_block('built-in/Inport', blk, 'Position', [485, -107, 515, -93]);
set_param(blk, 'Port', '13');

% --- Instanciar global_rd_en ---
blk = [caminho_sub, '/global_rd_en'];
add_block('built-in/Inport', blk, 'Position', [705, 203, 735, 217]);
set_param(blk, 'Port', '14');

% --- Instanciar web_in ---
blk = [caminho_sub, '/web_in'];
add_block('built-in/Inport', blk, 'Position', [900, 163, 930, 177]);
set_param(blk, 'Port', '15');

% --- Instanciar addr_rd ---
blk = [caminho_sub, '/addr_rd'];
add_block('built-in/Inport', blk, 'Position', [820, 123, 850, 137]);
set_param(blk, 'Port', '16');

% --- Instanciar dinb ---
blk = [caminho_sub, '/dinb'];
add_block('built-in/Inport', blk, 'Position', [860, 143, 890, 157]);
set_param(blk, 'Port', '17');

% --- Instanciar BRAM2_1 ---
blk = [caminho_sub, '/BRAM2_1'];
add_block('hdlBasic/Dual Port RAM', blk, 'Position', [1140, 54, 1290, 216]);
try set_param(blk, 'depth', 'M*N/8'); catch; end
try set_param(blk, 'initVector', '0'); catch; end
try set_param(blk, 'distributed_mem', 'Block RAM'); catch; end
try set_param(blk, 'init_a', '0'); catch; end
try set_param(blk, 'init_b', '0'); catch; end
try set_param(blk, 'rst_a', 'on'); catch; end
try set_param(blk, 'rst_b', 'on'); catch; end
try set_param(blk, 'en_a', 'off'); catch; end
try set_param(blk, 'en_b', 'on'); catch; end
try set_param(blk, 'latency', '1'); catch; end
try set_param(blk, 'write_mode_A', 'Read After Write'); catch; end
try set_param(blk, 'write_mode_B', 'Read After Write'); catch; end
try set_param(blk, 'explicit_period', '[]'); catch; end
try set_param(blk, 'period', '[]'); catch; end
try set_param(blk, 'simulation_type', 'fast_sim'); catch; end
try set_param(blk, 'XmcBlockStatus', '1'); catch; end
try set_param(blk, 'SD', '{''depth''=>''Int'',''initVector''=>''DoubleVector'',''distributed_mem''=>''Int'',''init_a''=>''Double'',''init_b''=>''Double'',''rst_a''=>''Int'',''rst_b''=>''Int'',''en_a''=>''Int'',''en_b''=>''Int'',''latency''=>''Int'',''write_mode_A''=>''Int'',''write_mode_B''=>''Int'',''optimize''=>''Int'',''init''=>''DoubleVector'',''write_mode_a''=>''Int'',''write_mode_b''=>''Int'',''dblOvrd''=>''Int'',''sim_engine''=>''Int'',''simulation_type''=>''String'',''xinports''=>''DoubleVector'',''xoutports''=>''DoubleVector'',''block_type''=>''String''}'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Dpram_config'); catch; end
try set_param(blk, 'optimize', 'Area'); catch; end

% --- Instanciar BRAM2_2 ---
blk = [caminho_sub, '/BRAM2_2'];
add_block('hdlBasic/Dual Port RAM', blk, 'Position', [1140, 254, 1290, 406]);
try set_param(blk, 'depth', 'M*N/8'); catch; end
try set_param(blk, 'initVector', '0'); catch; end
try set_param(blk, 'distributed_mem', 'Block RAM'); catch; end
try set_param(blk, 'init_a', '0'); catch; end
try set_param(blk, 'init_b', '0'); catch; end
try set_param(blk, 'rst_a', 'on'); catch; end
try set_param(blk, 'rst_b', 'on'); catch; end
try set_param(blk, 'en_a', 'off'); catch; end
try set_param(blk, 'en_b', 'on'); catch; end
try set_param(blk, 'latency', '1'); catch; end
try set_param(blk, 'write_mode_A', 'Read After Write'); catch; end
try set_param(blk, 'write_mode_B', 'Read After Write'); catch; end
try set_param(blk, 'explicit_period', '[]'); catch; end
try set_param(blk, 'period', '[]'); catch; end
try set_param(blk, 'simulation_type', 'fast_sim'); catch; end
try set_param(blk, 'XmcBlockStatus', '1'); catch; end
try set_param(blk, 'SD', '{''depth''=>''Int'',''initVector''=>''DoubleVector'',''distributed_mem''=>''Int'',''init_a''=>''Double'',''init_b''=>''Double'',''rst_a''=>''Int'',''rst_b''=>''Int'',''en_a''=>''Int'',''en_b''=>''Int'',''latency''=>''Int'',''write_mode_A''=>''Int'',''write_mode_B''=>''Int'',''optimize''=>''Int'',''init''=>''DoubleVector'',''write_mode_a''=>''Int'',''write_mode_b''=>''Int'',''dblOvrd''=>''Int'',''sim_engine''=>''Int'',''simulation_type''=>''String'',''xinports''=>''DoubleVector'',''xoutports''=>''DoubleVector'',''block_type''=>''String''}'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Dpram_config'); catch; end
try set_param(blk, 'optimize', 'Area'); catch; end

% --- Instanciar BRAM2_2_Buffering ---
blk = [caminho_sub, '/BRAM2_2_Buffering'];
add_block('hdlBasic/Dual Port RAM', blk, 'Position', [1880, 44, 2030, 196]);
try set_param(blk, 'depth', 'M*N/8'); catch; end
try set_param(blk, 'initVector', '0'); catch; end
try set_param(blk, 'distributed_mem', 'Block RAM'); catch; end
try set_param(blk, 'init_a', '0'); catch; end
try set_param(blk, 'init_b', '0'); catch; end
try set_param(blk, 'rst_a', 'on'); catch; end
try set_param(blk, 'rst_b', 'on'); catch; end
try set_param(blk, 'en_a', 'off'); catch; end
try set_param(blk, 'en_b', 'on'); catch; end
try set_param(blk, 'latency', '1'); catch; end
try set_param(blk, 'write_mode_A', 'Read After Write'); catch; end
try set_param(blk, 'write_mode_B', 'Read After Write'); catch; end
try set_param(blk, 'explicit_period', '[]'); catch; end
try set_param(blk, 'period', '[]'); catch; end
try set_param(blk, 'simulation_type', 'fast_sim'); catch; end
try set_param(blk, 'XmcBlockStatus', '1'); catch; end
try set_param(blk, 'SD', '{''depth''=>''Int'',''initVector''=>''DoubleVector'',''distributed_mem''=>''Int'',''init_a''=>''Double'',''init_b''=>''Double'',''rst_a''=>''Int'',''rst_b''=>''Int'',''en_a''=>''Int'',''en_b''=>''Int'',''latency''=>''Int'',''write_mode_A''=>''Int'',''write_mode_B''=>''Int'',''optimize''=>''Int'',''init''=>''DoubleVector'',''write_mode_a''=>''Int'',''write_mode_b''=>''Int'',''dblOvrd''=>''Int'',''sim_engine''=>''Int'',''simulation_type''=>''String'',''xinports''=>''DoubleVector'',''xoutports''=>''DoubleVector'',''block_type''=>''String''}'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Dpram_config'); catch; end
try set_param(blk, 'optimize', 'Area'); catch; end

% --- Instanciar BRAM2_2_Buffering1 ---
blk = [caminho_sub, '/BRAM2_2_Buffering1'];
add_block('hdlBasic/Dual Port RAM', blk, 'Position', [1880, 249, 2030, 401]);
try set_param(blk, 'depth', 'M*N/8'); catch; end
try set_param(blk, 'initVector', '0'); catch; end
try set_param(blk, 'distributed_mem', 'Block RAM'); catch; end
try set_param(blk, 'init_a', '0'); catch; end
try set_param(blk, 'init_b', '0'); catch; end
try set_param(blk, 'rst_a', 'on'); catch; end
try set_param(blk, 'rst_b', 'on'); catch; end
try set_param(blk, 'en_a', 'off'); catch; end
try set_param(blk, 'en_b', 'on'); catch; end
try set_param(blk, 'latency', '1'); catch; end
try set_param(blk, 'write_mode_A', 'Read After Write'); catch; end
try set_param(blk, 'write_mode_B', 'Read After Write'); catch; end
try set_param(blk, 'explicit_period', '[]'); catch; end
try set_param(blk, 'period', '[]'); catch; end
try set_param(blk, 'simulation_type', 'fast_sim'); catch; end
try set_param(blk, 'XmcBlockStatus', '1'); catch; end
try set_param(blk, 'SD', '{''depth''=>''Int'',''initVector''=>''DoubleVector'',''distributed_mem''=>''Int'',''init_a''=>''Double'',''init_b''=>''Double'',''rst_a''=>''Int'',''rst_b''=>''Int'',''en_a''=>''Int'',''en_b''=>''Int'',''latency''=>''Int'',''write_mode_A''=>''Int'',''write_mode_B''=>''Int'',''optimize''=>''Int'',''init''=>''DoubleVector'',''write_mode_a''=>''Int'',''write_mode_b''=>''Int'',''dblOvrd''=>''Int'',''sim_engine''=>''Int'',''simulation_type''=>''String'',''xinports''=>''DoubleVector'',''xoutports''=>''DoubleVector'',''block_type''=>''String''}'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Dpram_config'); catch; end
try set_param(blk, 'optimize', 'Area'); catch; end

% --- Instanciar BRAM2_2_Buffering2 ---
blk = [caminho_sub, '/BRAM2_2_Buffering2'];
add_block('hdlBasic/Dual Port RAM', blk, 'Position', [1880, 454, 2030, 606]);
try set_param(blk, 'depth', 'M*N/8'); catch; end
try set_param(blk, 'initVector', '0'); catch; end
try set_param(blk, 'distributed_mem', 'Block RAM'); catch; end
try set_param(blk, 'init_a', '0'); catch; end
try set_param(blk, 'init_b', '0'); catch; end
try set_param(blk, 'rst_a', 'on'); catch; end
try set_param(blk, 'rst_b', 'on'); catch; end
try set_param(blk, 'en_a', 'off'); catch; end
try set_param(blk, 'en_b', 'on'); catch; end
try set_param(blk, 'latency', '1'); catch; end
try set_param(blk, 'write_mode_A', 'Read After Write'); catch; end
try set_param(blk, 'write_mode_B', 'Read After Write'); catch; end
try set_param(blk, 'explicit_period', '[]'); catch; end
try set_param(blk, 'period', '[]'); catch; end
try set_param(blk, 'simulation_type', 'fast_sim'); catch; end
try set_param(blk, 'XmcBlockStatus', '1'); catch; end
try set_param(blk, 'SD', '{''depth''=>''Int'',''initVector''=>''DoubleVector'',''distributed_mem''=>''Int'',''init_a''=>''Double'',''init_b''=>''Double'',''rst_a''=>''Int'',''rst_b''=>''Int'',''en_a''=>''Int'',''en_b''=>''Int'',''latency''=>''Int'',''write_mode_A''=>''Int'',''write_mode_B''=>''Int'',''optimize''=>''Int'',''init''=>''DoubleVector'',''write_mode_a''=>''Int'',''write_mode_b''=>''Int'',''dblOvrd''=>''Int'',''sim_engine''=>''Int'',''simulation_type''=>''String'',''xinports''=>''DoubleVector'',''xoutports''=>''DoubleVector'',''block_type''=>''String''}'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Dpram_config'); catch; end
try set_param(blk, 'optimize', 'Area'); catch; end

% --- Instanciar BRAM2_2_Buffering3 ---
blk = [caminho_sub, '/BRAM2_2_Buffering3'];
add_block('hdlBasic/Dual Port RAM', blk, 'Position', [1880, 659, 2030, 811]);
try set_param(blk, 'depth', 'M*N/8'); catch; end
try set_param(blk, 'initVector', '0'); catch; end
try set_param(blk, 'distributed_mem', 'Block RAM'); catch; end
try set_param(blk, 'init_a', '0'); catch; end
try set_param(blk, 'init_b', '0'); catch; end
try set_param(blk, 'rst_a', 'on'); catch; end
try set_param(blk, 'rst_b', 'on'); catch; end
try set_param(blk, 'en_a', 'off'); catch; end
try set_param(blk, 'en_b', 'on'); catch; end
try set_param(blk, 'latency', '1'); catch; end
try set_param(blk, 'write_mode_A', 'Read After Write'); catch; end
try set_param(blk, 'write_mode_B', 'Read After Write'); catch; end
try set_param(blk, 'explicit_period', '[]'); catch; end
try set_param(blk, 'period', '[]'); catch; end
try set_param(blk, 'simulation_type', 'fast_sim'); catch; end
try set_param(blk, 'XmcBlockStatus', '1'); catch; end
try set_param(blk, 'SD', '{''depth''=>''Int'',''initVector''=>''DoubleVector'',''distributed_mem''=>''Int'',''init_a''=>''Double'',''init_b''=>''Double'',''rst_a''=>''Int'',''rst_b''=>''Int'',''en_a''=>''Int'',''en_b''=>''Int'',''latency''=>''Int'',''write_mode_A''=>''Int'',''write_mode_B''=>''Int'',''optimize''=>''Int'',''init''=>''DoubleVector'',''write_mode_a''=>''Int'',''write_mode_b''=>''Int'',''dblOvrd''=>''Int'',''sim_engine''=>''Int'',''simulation_type''=>''String'',''xinports''=>''DoubleVector'',''xoutports''=>''DoubleVector'',''block_type''=>''String''}'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Dpram_config'); catch; end
try set_param(blk, 'optimize', 'Area'); catch; end

% --- Instanciar BRAM2_2_Buffering4 ---
blk = [caminho_sub, '/BRAM2_2_Buffering4'];
add_block('hdlBasic/Dual Port RAM', blk, 'Position', [1880, 864, 2030, 1016]);
try set_param(blk, 'depth', 'M*N/8'); catch; end
try set_param(blk, 'initVector', '0'); catch; end
try set_param(blk, 'distributed_mem', 'Block RAM'); catch; end
try set_param(blk, 'init_a', '0'); catch; end
try set_param(blk, 'init_b', '0'); catch; end
try set_param(blk, 'rst_a', 'on'); catch; end
try set_param(blk, 'rst_b', 'on'); catch; end
try set_param(blk, 'en_a', 'off'); catch; end
try set_param(blk, 'en_b', 'on'); catch; end
try set_param(blk, 'latency', '1'); catch; end
try set_param(blk, 'write_mode_A', 'Read After Write'); catch; end
try set_param(blk, 'write_mode_B', 'Read After Write'); catch; end
try set_param(blk, 'explicit_period', '[]'); catch; end
try set_param(blk, 'period', '[]'); catch; end
try set_param(blk, 'simulation_type', 'fast_sim'); catch; end
try set_param(blk, 'XmcBlockStatus', '1'); catch; end
try set_param(blk, 'SD', '{''depth''=>''Int'',''initVector''=>''DoubleVector'',''distributed_mem''=>''Int'',''init_a''=>''Double'',''init_b''=>''Double'',''rst_a''=>''Int'',''rst_b''=>''Int'',''en_a''=>''Int'',''en_b''=>''Int'',''latency''=>''Int'',''write_mode_A''=>''Int'',''write_mode_B''=>''Int'',''optimize''=>''Int'',''init''=>''DoubleVector'',''write_mode_a''=>''Int'',''write_mode_b''=>''Int'',''dblOvrd''=>''Int'',''sim_engine''=>''Int'',''simulation_type''=>''String'',''xinports''=>''DoubleVector'',''xoutports''=>''DoubleVector'',''block_type''=>''String''}'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Dpram_config'); catch; end
try set_param(blk, 'optimize', 'Area'); catch; end

% --- Instanciar BRAM2_2_Buffering5 ---
blk = [caminho_sub, '/BRAM2_2_Buffering5'];
add_block('hdlBasic/Dual Port RAM', blk, 'Position', [1880, 1069, 2030, 1221]);
try set_param(blk, 'depth', 'M*N/8'); catch; end
try set_param(blk, 'initVector', '0'); catch; end
try set_param(blk, 'distributed_mem', 'Block RAM'); catch; end
try set_param(blk, 'init_a', '0'); catch; end
try set_param(blk, 'init_b', '0'); catch; end
try set_param(blk, 'rst_a', 'on'); catch; end
try set_param(blk, 'rst_b', 'on'); catch; end
try set_param(blk, 'en_a', 'off'); catch; end
try set_param(blk, 'en_b', 'on'); catch; end
try set_param(blk, 'latency', '1'); catch; end
try set_param(blk, 'write_mode_A', 'Read After Write'); catch; end
try set_param(blk, 'write_mode_B', 'Read After Write'); catch; end
try set_param(blk, 'explicit_period', '[]'); catch; end
try set_param(blk, 'period', '[]'); catch; end
try set_param(blk, 'simulation_type', 'fast_sim'); catch; end
try set_param(blk, 'XmcBlockStatus', '1'); catch; end
try set_param(blk, 'SD', '{''depth''=>''Int'',''initVector''=>''DoubleVector'',''distributed_mem''=>''Int'',''init_a''=>''Double'',''init_b''=>''Double'',''rst_a''=>''Int'',''rst_b''=>''Int'',''en_a''=>''Int'',''en_b''=>''Int'',''latency''=>''Int'',''write_mode_A''=>''Int'',''write_mode_B''=>''Int'',''optimize''=>''Int'',''init''=>''DoubleVector'',''write_mode_a''=>''Int'',''write_mode_b''=>''Int'',''dblOvrd''=>''Int'',''sim_engine''=>''Int'',''simulation_type''=>''String'',''xinports''=>''DoubleVector'',''xoutports''=>''DoubleVector'',''block_type''=>''String''}'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Dpram_config'); catch; end
try set_param(blk, 'optimize', 'Area'); catch; end

% --- Instanciar BRAM2_2_Buffering6 ---
blk = [caminho_sub, '/BRAM2_2_Buffering6'];
add_block('hdlBasic/Dual Port RAM', blk, 'Position', [1880, 1274, 2030, 1426]);
try set_param(blk, 'depth', 'M*N/8'); catch; end
try set_param(blk, 'initVector', '0'); catch; end
try set_param(blk, 'distributed_mem', 'Block RAM'); catch; end
try set_param(blk, 'init_a', '0'); catch; end
try set_param(blk, 'init_b', '0'); catch; end
try set_param(blk, 'rst_a', 'on'); catch; end
try set_param(blk, 'rst_b', 'on'); catch; end
try set_param(blk, 'en_a', 'off'); catch; end
try set_param(blk, 'en_b', 'on'); catch; end
try set_param(blk, 'latency', '1'); catch; end
try set_param(blk, 'write_mode_A', 'Read After Write'); catch; end
try set_param(blk, 'write_mode_B', 'Read After Write'); catch; end
try set_param(blk, 'explicit_period', '[]'); catch; end
try set_param(blk, 'period', '[]'); catch; end
try set_param(blk, 'simulation_type', 'fast_sim'); catch; end
try set_param(blk, 'XmcBlockStatus', '1'); catch; end
try set_param(blk, 'SD', '{''depth''=>''Int'',''initVector''=>''DoubleVector'',''distributed_mem''=>''Int'',''init_a''=>''Double'',''init_b''=>''Double'',''rst_a''=>''Int'',''rst_b''=>''Int'',''en_a''=>''Int'',''en_b''=>''Int'',''latency''=>''Int'',''write_mode_A''=>''Int'',''write_mode_B''=>''Int'',''optimize''=>''Int'',''init''=>''DoubleVector'',''write_mode_a''=>''Int'',''write_mode_b''=>''Int'',''dblOvrd''=>''Int'',''sim_engine''=>''Int'',''simulation_type''=>''String'',''xinports''=>''DoubleVector'',''xoutports''=>''DoubleVector'',''block_type''=>''String''}'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Dpram_config'); catch; end
try set_param(blk, 'optimize', 'Area'); catch; end

% --- Instanciar BRAM2_2_Buffering7 ---
blk = [caminho_sub, '/BRAM2_2_Buffering7'];
add_block('hdlBasic/Dual Port RAM', blk, 'Position', [1880, 1479, 2030, 1631]);
try set_param(blk, 'depth', 'M*N/8'); catch; end
try set_param(blk, 'initVector', '0'); catch; end
try set_param(blk, 'distributed_mem', 'Block RAM'); catch; end
try set_param(blk, 'init_a', '0'); catch; end
try set_param(blk, 'init_b', '0'); catch; end
try set_param(blk, 'rst_a', 'on'); catch; end
try set_param(blk, 'rst_b', 'on'); catch; end
try set_param(blk, 'en_a', 'off'); catch; end
try set_param(blk, 'en_b', 'on'); catch; end
try set_param(blk, 'latency', '1'); catch; end
try set_param(blk, 'write_mode_A', 'Read After Write'); catch; end
try set_param(blk, 'write_mode_B', 'Read After Write'); catch; end
try set_param(blk, 'explicit_period', '[]'); catch; end
try set_param(blk, 'period', '[]'); catch; end
try set_param(blk, 'simulation_type', 'fast_sim'); catch; end
try set_param(blk, 'XmcBlockStatus', '1'); catch; end
try set_param(blk, 'SD', '{''depth''=>''Int'',''initVector''=>''DoubleVector'',''distributed_mem''=>''Int'',''init_a''=>''Double'',''init_b''=>''Double'',''rst_a''=>''Int'',''rst_b''=>''Int'',''en_a''=>''Int'',''en_b''=>''Int'',''latency''=>''Int'',''write_mode_A''=>''Int'',''write_mode_B''=>''Int'',''optimize''=>''Int'',''init''=>''DoubleVector'',''write_mode_a''=>''Int'',''write_mode_b''=>''Int'',''dblOvrd''=>''Int'',''sim_engine''=>''Int'',''simulation_type''=>''String'',''xinports''=>''DoubleVector'',''xoutports''=>''DoubleVector'',''block_type''=>''String''}'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Dpram_config'); catch; end
try set_param(blk, 'optimize', 'Area'); catch; end

% --- Instanciar BRAM2_3 ---
blk = [caminho_sub, '/BRAM2_3'];
add_block('hdlBasic/Dual Port RAM', blk, 'Position', [1140, 454, 1290, 606]);
try set_param(blk, 'depth', 'M*N/8'); catch; end
try set_param(blk, 'initVector', '0'); catch; end
try set_param(blk, 'distributed_mem', 'Block RAM'); catch; end
try set_param(blk, 'init_a', '0'); catch; end
try set_param(blk, 'init_b', '0'); catch; end
try set_param(blk, 'rst_a', 'on'); catch; end
try set_param(blk, 'rst_b', 'on'); catch; end
try set_param(blk, 'en_a', 'off'); catch; end
try set_param(blk, 'en_b', 'on'); catch; end
try set_param(blk, 'latency', '1'); catch; end
try set_param(blk, 'write_mode_A', 'Read After Write'); catch; end
try set_param(blk, 'write_mode_B', 'Read After Write'); catch; end
try set_param(blk, 'explicit_period', '[]'); catch; end
try set_param(blk, 'period', '[]'); catch; end
try set_param(blk, 'simulation_type', 'fast_sim'); catch; end
try set_param(blk, 'XmcBlockStatus', '1'); catch; end
try set_param(blk, 'SD', '{''depth''=>''Int'',''initVector''=>''DoubleVector'',''distributed_mem''=>''Int'',''init_a''=>''Double'',''init_b''=>''Double'',''rst_a''=>''Int'',''rst_b''=>''Int'',''en_a''=>''Int'',''en_b''=>''Int'',''latency''=>''Int'',''write_mode_A''=>''Int'',''write_mode_B''=>''Int'',''optimize''=>''Int'',''init''=>''DoubleVector'',''write_mode_a''=>''Int'',''write_mode_b''=>''Int'',''dblOvrd''=>''Int'',''sim_engine''=>''Int'',''simulation_type''=>''String'',''xinports''=>''DoubleVector'',''xoutports''=>''DoubleVector'',''block_type''=>''String''}'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Dpram_config'); catch; end
try set_param(blk, 'optimize', 'Area'); catch; end

% --- Instanciar BRAM2_4 ---
blk = [caminho_sub, '/BRAM2_4'];
add_block('hdlBasic/Dual Port RAM', blk, 'Position', [1140, 654, 1290, 806]);
try set_param(blk, 'depth', 'M*N/8'); catch; end
try set_param(blk, 'initVector', '0'); catch; end
try set_param(blk, 'distributed_mem', 'Block RAM'); catch; end
try set_param(blk, 'init_a', '0'); catch; end
try set_param(blk, 'init_b', '0'); catch; end
try set_param(blk, 'rst_a', 'on'); catch; end
try set_param(blk, 'rst_b', 'on'); catch; end
try set_param(blk, 'en_a', 'off'); catch; end
try set_param(blk, 'en_b', 'on'); catch; end
try set_param(blk, 'latency', '1'); catch; end
try set_param(blk, 'write_mode_A', 'Read After Write'); catch; end
try set_param(blk, 'write_mode_B', 'Read After Write'); catch; end
try set_param(blk, 'explicit_period', '[]'); catch; end
try set_param(blk, 'period', '[]'); catch; end
try set_param(blk, 'simulation_type', 'fast_sim'); catch; end
try set_param(blk, 'XmcBlockStatus', '1'); catch; end
try set_param(blk, 'SD', '{''depth''=>''Int'',''initVector''=>''DoubleVector'',''distributed_mem''=>''Int'',''init_a''=>''Double'',''init_b''=>''Double'',''rst_a''=>''Int'',''rst_b''=>''Int'',''en_a''=>''Int'',''en_b''=>''Int'',''latency''=>''Int'',''write_mode_A''=>''Int'',''write_mode_B''=>''Int'',''optimize''=>''Int'',''init''=>''DoubleVector'',''write_mode_a''=>''Int'',''write_mode_b''=>''Int'',''dblOvrd''=>''Int'',''sim_engine''=>''Int'',''simulation_type''=>''String'',''xinports''=>''DoubleVector'',''xoutports''=>''DoubleVector'',''block_type''=>''String''}'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Dpram_config'); catch; end
try set_param(blk, 'optimize', 'Area'); catch; end

% --- Instanciar BRAM2_5 ---
blk = [caminho_sub, '/BRAM2_5'];
add_block('hdlBasic/Dual Port RAM', blk, 'Position', [1140, 854, 1290, 1006]);
try set_param(blk, 'depth', 'M*N/8'); catch; end
try set_param(blk, 'initVector', '0'); catch; end
try set_param(blk, 'distributed_mem', 'Block RAM'); catch; end
try set_param(blk, 'init_a', '0'); catch; end
try set_param(blk, 'init_b', '0'); catch; end
try set_param(blk, 'rst_a', 'on'); catch; end
try set_param(blk, 'rst_b', 'on'); catch; end
try set_param(blk, 'en_a', 'off'); catch; end
try set_param(blk, 'en_b', 'on'); catch; end
try set_param(blk, 'latency', '1'); catch; end
try set_param(blk, 'write_mode_A', 'Read After Write'); catch; end
try set_param(blk, 'write_mode_B', 'Read After Write'); catch; end
try set_param(blk, 'explicit_period', '[]'); catch; end
try set_param(blk, 'period', '[]'); catch; end
try set_param(blk, 'simulation_type', 'fast_sim'); catch; end
try set_param(blk, 'XmcBlockStatus', '1'); catch; end
try set_param(blk, 'SD', '{''depth''=>''Int'',''initVector''=>''DoubleVector'',''distributed_mem''=>''Int'',''init_a''=>''Double'',''init_b''=>''Double'',''rst_a''=>''Int'',''rst_b''=>''Int'',''en_a''=>''Int'',''en_b''=>''Int'',''latency''=>''Int'',''write_mode_A''=>''Int'',''write_mode_B''=>''Int'',''optimize''=>''Int'',''init''=>''DoubleVector'',''write_mode_a''=>''Int'',''write_mode_b''=>''Int'',''dblOvrd''=>''Int'',''sim_engine''=>''Int'',''simulation_type''=>''String'',''xinports''=>''DoubleVector'',''xoutports''=>''DoubleVector'',''block_type''=>''String''}'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Dpram_config'); catch; end
try set_param(blk, 'optimize', 'Area'); catch; end

% --- Instanciar BRAM2_6 ---
blk = [caminho_sub, '/BRAM2_6'];
add_block('hdlBasic/Dual Port RAM', blk, 'Position', [1140, 1054, 1290, 1206]);
try set_param(blk, 'depth', 'M*N/8'); catch; end
try set_param(blk, 'initVector', '0'); catch; end
try set_param(blk, 'distributed_mem', 'Block RAM'); catch; end
try set_param(blk, 'init_a', '0'); catch; end
try set_param(blk, 'init_b', '0'); catch; end
try set_param(blk, 'rst_a', 'on'); catch; end
try set_param(blk, 'rst_b', 'on'); catch; end
try set_param(blk, 'en_a', 'off'); catch; end
try set_param(blk, 'en_b', 'on'); catch; end
try set_param(blk, 'latency', '1'); catch; end
try set_param(blk, 'write_mode_A', 'Read After Write'); catch; end
try set_param(blk, 'write_mode_B', 'Read After Write'); catch; end
try set_param(blk, 'explicit_period', '[]'); catch; end
try set_param(blk, 'period', '[]'); catch; end
try set_param(blk, 'simulation_type', 'fast_sim'); catch; end
try set_param(blk, 'XmcBlockStatus', '1'); catch; end
try set_param(blk, 'SD', '{''depth''=>''Int'',''initVector''=>''DoubleVector'',''distributed_mem''=>''Int'',''init_a''=>''Double'',''init_b''=>''Double'',''rst_a''=>''Int'',''rst_b''=>''Int'',''en_a''=>''Int'',''en_b''=>''Int'',''latency''=>''Int'',''write_mode_A''=>''Int'',''write_mode_B''=>''Int'',''optimize''=>''Int'',''init''=>''DoubleVector'',''write_mode_a''=>''Int'',''write_mode_b''=>''Int'',''dblOvrd''=>''Int'',''sim_engine''=>''Int'',''simulation_type''=>''String'',''xinports''=>''DoubleVector'',''xoutports''=>''DoubleVector'',''block_type''=>''String''}'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Dpram_config'); catch; end
try set_param(blk, 'optimize', 'Area'); catch; end

% --- Instanciar BRAM2_7 ---
blk = [caminho_sub, '/BRAM2_7'];
add_block('hdlBasic/Dual Port RAM', blk, 'Position', [1140, 1254, 1290, 1406]);
try set_param(blk, 'depth', 'M*N/8'); catch; end
try set_param(blk, 'initVector', '0'); catch; end
try set_param(blk, 'distributed_mem', 'Block RAM'); catch; end
try set_param(blk, 'init_a', '0'); catch; end
try set_param(blk, 'init_b', '0'); catch; end
try set_param(blk, 'rst_a', 'on'); catch; end
try set_param(blk, 'rst_b', 'on'); catch; end
try set_param(blk, 'en_a', 'off'); catch; end
try set_param(blk, 'en_b', 'on'); catch; end
try set_param(blk, 'latency', '1'); catch; end
try set_param(blk, 'write_mode_A', 'Read After Write'); catch; end
try set_param(blk, 'write_mode_B', 'Read After Write'); catch; end
try set_param(blk, 'explicit_period', '[]'); catch; end
try set_param(blk, 'period', '[]'); catch; end
try set_param(blk, 'simulation_type', 'fast_sim'); catch; end
try set_param(blk, 'XmcBlockStatus', '1'); catch; end
try set_param(blk, 'SD', '{''depth''=>''Int'',''initVector''=>''DoubleVector'',''distributed_mem''=>''Int'',''init_a''=>''Double'',''init_b''=>''Double'',''rst_a''=>''Int'',''rst_b''=>''Int'',''en_a''=>''Int'',''en_b''=>''Int'',''latency''=>''Int'',''write_mode_A''=>''Int'',''write_mode_B''=>''Int'',''optimize''=>''Int'',''init''=>''DoubleVector'',''write_mode_a''=>''Int'',''write_mode_b''=>''Int'',''dblOvrd''=>''Int'',''sim_engine''=>''Int'',''simulation_type''=>''String'',''xinports''=>''DoubleVector'',''xoutports''=>''DoubleVector'',''block_type''=>''String''}'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Dpram_config'); catch; end
try set_param(blk, 'optimize', 'Area'); catch; end

% --- Instanciar BRAM2_8 ---
blk = [caminho_sub, '/BRAM2_8'];
add_block('hdlBasic/Dual Port RAM', blk, 'Position', [1140, 1454, 1290, 1606]);
try set_param(blk, 'depth', 'M*N/8'); catch; end
try set_param(blk, 'initVector', '0'); catch; end
try set_param(blk, 'distributed_mem', 'Block RAM'); catch; end
try set_param(blk, 'init_a', '0'); catch; end
try set_param(blk, 'init_b', '0'); catch; end
try set_param(blk, 'rst_a', 'on'); catch; end
try set_param(blk, 'rst_b', 'on'); catch; end
try set_param(blk, 'en_a', 'off'); catch; end
try set_param(blk, 'en_b', 'on'); catch; end
try set_param(blk, 'latency', '1'); catch; end
try set_param(blk, 'write_mode_A', 'Read After Write'); catch; end
try set_param(blk, 'write_mode_B', 'Read After Write'); catch; end
try set_param(blk, 'explicit_period', '[]'); catch; end
try set_param(blk, 'period', '[]'); catch; end
try set_param(blk, 'simulation_type', 'fast_sim'); catch; end
try set_param(blk, 'XmcBlockStatus', '1'); catch; end
try set_param(blk, 'SD', '{''depth''=>''Int'',''initVector''=>''DoubleVector'',''distributed_mem''=>''Int'',''init_a''=>''Double'',''init_b''=>''Double'',''rst_a''=>''Int'',''rst_b''=>''Int'',''en_a''=>''Int'',''en_b''=>''Int'',''latency''=>''Int'',''write_mode_A''=>''Int'',''write_mode_B''=>''Int'',''optimize''=>''Int'',''init''=>''DoubleVector'',''write_mode_a''=>''Int'',''write_mode_b''=>''Int'',''dblOvrd''=>''Int'',''sim_engine''=>''Int'',''simulation_type''=>''String'',''xinports''=>''DoubleVector'',''xoutports''=>''DoubleVector'',''block_type''=>''String''}'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Dpram_config'); catch; end
try set_param(blk, 'optimize', 'Area'); catch; end

% --- Instanciar Gateway Out1 ---
blk = [caminho_sub, '/Gateway Out1'];
add_block('hdlBasic/Gateway Out', blk, 'Position', [2220, 100, 2250, 120]);
try set_param(blk, 'inherit_from_input', 'off'); catch; end
try set_param(blk, 'bool_to_boolean', 'off'); catch; end
try set_param(blk, 'hdl_port', 'off'); catch; end
try set_param(blk, 'rows', '1'); catch; end
try set_param(blk, 'columns', '1'); catch; end
try set_param(blk, 'UseAsDAC', 'off'); catch; end
try set_param(blk, 'DACChannel', '''1'''); catch; end
try set_param(blk, 'interface', 'None'); catch; end
try set_param(blk, 'automatic_assignment', 'on'); catch; end
try set_param(blk, 'address_offset', 'hex2dec(''00'')'); catch; end
try set_param(blk, 'intf_name', ''''''); catch; end
try set_param(blk, 'intf_description', ''''''); catch; end
try set_param(blk, 'timing_constraint', 'None'); catch; end
try set_param(blk, 'locs_specified', 'off'); catch; end
try set_param(blk, 'LOCs', '{}'); catch; end
try set_param(blk, 'io_standard', '{}'); catch; end
try set_param(blk, 'sginterface', ''); catch; end
try set_param(blk, 'XmcBlockStatus', '1'); catch; end
try set_param(blk, 'SD', '{''inherit_from_input''=>''Int'',''bool_to_boolean''=>''Int'',''hdl_port''=>''Int'',''rows''=>''Int'',''columns''=>''Int'',''UseAsDAC''=>''Int'',''DACChannel''=>''String'',''interface''=>''Int'',''automatic_assignment''=>''Int'',''address_offset''=>''Int'',''intf_name''=>''String'',''intf_description''=>''String'',''timing_constraint''=>''Int'',''locs_specified''=>''Int'',''LOCs''=>''StringVector'',''io_standard''=>''StringVector'',''sginterface''=>''String'',''xinports''=>''DoubleVector'',''xoutports''=>''DoubleVector'',''block_type''=>''String''}'); catch; end
try set_param(blk, 'maskContainerNames', 'group4'); catch; end
try set_param(blk, 'block_config', 'sysgen:gateway_out_config'); catch; end
try set_param(blk, 'block_width_w', '590'); catch; end
try set_param(blk, 'block_height_w', '620'); catch; end
try set_param(blk, 'block_width', '620'); catch; end
try set_param(blk, 'block_height', '750'); catch; end

% --- Instanciar Gateway Out10 ---
blk = [caminho_sub, '/Gateway Out10'];
add_block('hdlBasic/Gateway Out', blk, 'Position', [3110, 540, 3140, 560]);
try set_param(blk, 'inherit_from_input', 'off'); catch; end
try set_param(blk, 'bool_to_boolean', 'off'); catch; end
try set_param(blk, 'hdl_port', 'off'); catch; end
try set_param(blk, 'rows', '1'); catch; end
try set_param(blk, 'columns', '1'); catch; end
try set_param(blk, 'UseAsDAC', 'off'); catch; end
try set_param(blk, 'DACChannel', '''1'''); catch; end
try set_param(blk, 'interface', 'None'); catch; end
try set_param(blk, 'automatic_assignment', 'on'); catch; end
try set_param(blk, 'address_offset', 'hex2dec(''00'')'); catch; end
try set_param(blk, 'intf_name', ''''''); catch; end
try set_param(blk, 'intf_description', ''''''); catch; end
try set_param(blk, 'timing_constraint', 'None'); catch; end
try set_param(blk, 'locs_specified', 'off'); catch; end
try set_param(blk, 'LOCs', '{}'); catch; end
try set_param(blk, 'io_standard', '{}'); catch; end
try set_param(blk, 'sginterface', ''); catch; end
try set_param(blk, 'XmcBlockStatus', '1'); catch; end
try set_param(blk, 'SD', '{''inherit_from_input''=>''Int'',''bool_to_boolean''=>''Int'',''hdl_port''=>''Int'',''rows''=>''Int'',''columns''=>''Int'',''UseAsDAC''=>''Int'',''DACChannel''=>''String'',''interface''=>''Int'',''automatic_assignment''=>''Int'',''address_offset''=>''Int'',''intf_name''=>''String'',''intf_description''=>''String'',''timing_constraint''=>''Int'',''locs_specified''=>''Int'',''LOCs''=>''StringVector'',''io_standard''=>''StringVector'',''sginterface''=>''String'',''xinports''=>''DoubleVector'',''xoutports''=>''DoubleVector'',''block_type''=>''String''}'); catch; end
try set_param(blk, 'maskContainerNames', 'group4'); catch; end
try set_param(blk, 'block_config', 'sysgen:gateway_out_config'); catch; end
try set_param(blk, 'block_width_w', '590'); catch; end
try set_param(blk, 'block_height_w', '620'); catch; end
try set_param(blk, 'block_width', '620'); catch; end
try set_param(blk, 'block_height', '750'); catch; end

% --- Instanciar Gateway Out5 ---
blk = [caminho_sub, '/Gateway Out5'];
add_block('hdlBasic/Gateway Out', blk, 'Position', [1480, 110, 1510, 130]);
try set_param(blk, 'inherit_from_input', 'off'); catch; end
try set_param(blk, 'bool_to_boolean', 'off'); catch; end
try set_param(blk, 'hdl_port', 'off'); catch; end
try set_param(blk, 'rows', '1'); catch; end
try set_param(blk, 'columns', '1'); catch; end
try set_param(blk, 'UseAsDAC', 'off'); catch; end
try set_param(blk, 'DACChannel', '''1'''); catch; end
try set_param(blk, 'interface', 'None'); catch; end
try set_param(blk, 'automatic_assignment', 'on'); catch; end
try set_param(blk, 'address_offset', 'hex2dec(''00'')'); catch; end
try set_param(blk, 'intf_name', ''''''); catch; end
try set_param(blk, 'intf_description', ''''''); catch; end
try set_param(blk, 'timing_constraint', 'None'); catch; end
try set_param(blk, 'locs_specified', 'off'); catch; end
try set_param(blk, 'LOCs', '{}'); catch; end
try set_param(blk, 'io_standard', '{}'); catch; end
try set_param(blk, 'sginterface', ''); catch; end
try set_param(blk, 'XmcBlockStatus', '1'); catch; end
try set_param(blk, 'SD', '{''inherit_from_input''=>''Int'',''bool_to_boolean''=>''Int'',''hdl_port''=>''Int'',''rows''=>''Int'',''columns''=>''Int'',''UseAsDAC''=>''Int'',''DACChannel''=>''String'',''interface''=>''Int'',''automatic_assignment''=>''Int'',''address_offset''=>''Int'',''intf_name''=>''String'',''intf_description''=>''String'',''timing_constraint''=>''Int'',''locs_specified''=>''Int'',''LOCs''=>''StringVector'',''io_standard''=>''StringVector'',''sginterface''=>''String'',''xinports''=>''DoubleVector'',''xoutports''=>''DoubleVector'',''block_type''=>''String''}'); catch; end
try set_param(blk, 'maskContainerNames', 'group4'); catch; end
try set_param(blk, 'block_config', 'sysgen:gateway_out_config'); catch; end
try set_param(blk, 'block_width_w', '590'); catch; end
try set_param(blk, 'block_height_w', '620'); catch; end
try set_param(blk, 'block_width', '620'); catch; end
try set_param(blk, 'block_height', '750'); catch; end

% --- Instanciar Gateway Out8 ---
blk = [caminho_sub, '/Gateway Out8'];
add_block('hdlBasic/Gateway Out', blk, 'Position', [740, 345, 760, 380]);
set_param(blk, 'Orientation', 'down');
try set_param(blk, 'inherit_from_input', 'off'); catch; end
try set_param(blk, 'bool_to_boolean', 'off'); catch; end
try set_param(blk, 'hdl_port', 'off'); catch; end
try set_param(blk, 'rows', '1'); catch; end
try set_param(blk, 'columns', '1'); catch; end
try set_param(blk, 'UseAsDAC', 'off'); catch; end
try set_param(blk, 'DACChannel', '''1'''); catch; end
try set_param(blk, 'interface', 'None'); catch; end
try set_param(blk, 'automatic_assignment', 'on'); catch; end
try set_param(blk, 'address_offset', 'hex2dec(''00'')'); catch; end
try set_param(blk, 'intf_name', ''''''); catch; end
try set_param(blk, 'intf_description', ''''''); catch; end
try set_param(blk, 'timing_constraint', 'None'); catch; end
try set_param(blk, 'locs_specified', 'off'); catch; end
try set_param(blk, 'LOCs', '{}'); catch; end
try set_param(blk, 'io_standard', '{}'); catch; end
try set_param(blk, 'sginterface', ''); catch; end
try set_param(blk, 'XmcBlockStatus', '1'); catch; end
try set_param(blk, 'SD', '{''inherit_from_input''=>''Int'',''bool_to_boolean''=>''Int'',''hdl_port''=>''Int'',''rows''=>''Int'',''columns''=>''Int'',''UseAsDAC''=>''Int'',''DACChannel''=>''String'',''interface''=>''Int'',''automatic_assignment''=>''Int'',''address_offset''=>''Int'',''intf_name''=>''String'',''intf_description''=>''String'',''timing_constraint''=>''Int'',''locs_specified''=>''Int'',''LOCs''=>''StringVector'',''io_standard''=>''StringVector'',''sginterface''=>''String'',''xinports''=>''DoubleVector'',''xoutports''=>''DoubleVector'',''block_type''=>''String''}'); catch; end
try set_param(blk, 'maskContainerNames', 'group4'); catch; end
try set_param(blk, 'block_config', 'sysgen:gateway_out_config'); catch; end
try set_param(blk, 'block_width_w', '590'); catch; end
try set_param(blk, 'block_height_w', '620'); catch; end
try set_param(blk, 'block_width', '620'); catch; end
try set_param(blk, 'block_height', '750'); catch; end

% --- Instanciar Logical ---
blk = [caminho_sub, '/Logical'];
add_block('hdlBasic/Logical', blk, 'Position', [740, -38, 780, -7]);
try set_param(blk, 'logical_function', 'AND'); catch; end
try set_param(blk, 'inputs', '2'); catch; end
try set_param(blk, 'en', 'off'); catch; end
try set_param(blk, 'latency', '0'); catch; end
try set_param(blk, 'precision', 'Full'); catch; end
try set_param(blk, 'arith_type', 'Unsigned'); catch; end
try set_param(blk, 'n_bits', '16'); catch; end
try set_param(blk, 'bin_pt', '0'); catch; end
try set_param(blk, 'align_bp', 'on'); catch; end
try set_param(blk, 'overflow', '[]'); catch; end
try set_param(blk, 'quantization', '[]'); catch; end
try set_param(blk, 'XmcBlockStatus', '1'); catch; end
try set_param(blk, 'SD', '{''logical_function''=>''Int'',''inputs''=>''Int'',''en''=>''Int'',''latency''=>''Int'',''precision''=>''Int'',''arith_type''=>''Int'',''n_bits''=>''Int'',''bin_pt''=>''Int'',''sysgen_root''=>''String'',''sim_engine''=>''Int'',''xinports''=>''DoubleVector'',''xoutports''=>''DoubleVector'',''block_type''=>''String''}'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Logical_config'); catch; end

% --- Instanciar Logical1 ---
blk = [caminho_sub, '/Logical1'];
add_block('hdlBasic/Logical', blk, 'Position', [1665, -63, 1705, -32]);
try set_param(blk, 'logical_function', 'AND'); catch; end
try set_param(blk, 'inputs', '2'); catch; end
try set_param(blk, 'en', 'off'); catch; end
try set_param(blk, 'latency', '0'); catch; end
try set_param(blk, 'precision', 'Full'); catch; end
try set_param(blk, 'arith_type', 'Unsigned'); catch; end
try set_param(blk, 'n_bits', '16'); catch; end
try set_param(blk, 'bin_pt', '0'); catch; end
try set_param(blk, 'align_bp', 'on'); catch; end
try set_param(blk, 'overflow', '[]'); catch; end
try set_param(blk, 'quantization', '[]'); catch; end
try set_param(blk, 'XmcBlockStatus', '1'); catch; end
try set_param(blk, 'SD', '{''logical_function''=>''Int'',''inputs''=>''Int'',''en''=>''Int'',''latency''=>''Int'',''precision''=>''Int'',''arith_type''=>''Int'',''n_bits''=>''Int'',''bin_pt''=>''Int'',''sysgen_root''=>''String'',''sim_engine''=>''Int'',''xinports''=>''DoubleVector'',''xoutports''=>''DoubleVector'',''block_type''=>''String''}'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Logical_config'); catch; end

% --- Instanciar Logical2 ---
blk = [caminho_sub, '/Logical2'];
add_block('hdlBasic/Logical', blk, 'Position', [645, -33, 685, -2]);
try set_param(blk, 'logical_function', 'NAND'); catch; end
try set_param(blk, 'inputs', '2'); catch; end
try set_param(blk, 'en', 'off'); catch; end
try set_param(blk, 'latency', '0'); catch; end
try set_param(blk, 'precision', 'Full'); catch; end
try set_param(blk, 'arith_type', 'Unsigned'); catch; end
try set_param(blk, 'n_bits', '1'); catch; end
try set_param(blk, 'bin_pt', '0'); catch; end
try set_param(blk, 'align_bp', 'on'); catch; end
try set_param(blk, 'overflow', '[]'); catch; end
try set_param(blk, 'quantization', '[]'); catch; end
try set_param(blk, 'XmcBlockStatus', '1'); catch; end
try set_param(blk, 'SD', '{''logical_function''=>''Int'',''inputs''=>''Int'',''en''=>''Int'',''latency''=>''Int'',''precision''=>''Int'',''arith_type''=>''Int'',''n_bits''=>''Int'',''bin_pt''=>''Int'',''sysgen_root''=>''String'',''sim_engine''=>''Int'',''xinports''=>''DoubleVector'',''xoutports''=>''DoubleVector'',''block_type''=>''String''}'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Logical_config'); catch; end

% --- Instanciar Logical3 ---
blk = [caminho_sub, '/Logical3'];
add_block('hdlBasic/Logical', blk, 'Position', [880, 202, 920, 233]);
try set_param(blk, 'logical_function', 'AND'); catch; end
try set_param(blk, 'inputs', '2'); catch; end
try set_param(blk, 'en', 'off'); catch; end
try set_param(blk, 'latency', '0'); catch; end
try set_param(blk, 'precision', 'Full'); catch; end
try set_param(blk, 'arith_type', 'Unsigned'); catch; end
try set_param(blk, 'n_bits', '16'); catch; end
try set_param(blk, 'bin_pt', '0'); catch; end
try set_param(blk, 'align_bp', 'on'); catch; end
try set_param(blk, 'overflow', '[]'); catch; end
try set_param(blk, 'quantization', '[]'); catch; end
try set_param(blk, 'XmcBlockStatus', '1'); catch; end
try set_param(blk, 'SD', '{''logical_function''=>''Int'',''inputs''=>''Int'',''en''=>''Int'',''latency''=>''Int'',''precision''=>''Int'',''arith_type''=>''Int'',''n_bits''=>''Int'',''bin_pt''=>''Int'',''sysgen_root''=>''String'',''sim_engine''=>''Int'',''xinports''=>''DoubleVector'',''xoutports''=>''DoubleVector'',''block_type''=>''String''}'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Logical_config'); catch; end

% --- Instanciar Logical4 ---
blk = [caminho_sub, '/Logical4'];
add_block('hdlBasic/Logical', blk, 'Position', [1565, 197, 1605, 228]);
try set_param(blk, 'logical_function', 'AND'); catch; end
try set_param(blk, 'inputs', '2'); catch; end
try set_param(blk, 'en', 'off'); catch; end
try set_param(blk, 'latency', '0'); catch; end
try set_param(blk, 'precision', 'Full'); catch; end
try set_param(blk, 'arith_type', 'Unsigned'); catch; end
try set_param(blk, 'n_bits', '16'); catch; end
try set_param(blk, 'bin_pt', '0'); catch; end
try set_param(blk, 'align_bp', 'on'); catch; end
try set_param(blk, 'overflow', '[]'); catch; end
try set_param(blk, 'quantization', '[]'); catch; end
try set_param(blk, 'XmcBlockStatus', '1'); catch; end
try set_param(blk, 'SD', '{''logical_function''=>''Int'',''inputs''=>''Int'',''en''=>''Int'',''latency''=>''Int'',''precision''=>''Int'',''arith_type''=>''Int'',''n_bits''=>''Int'',''bin_pt''=>''Int'',''sysgen_root''=>''String'',''sim_engine''=>''Int'',''xinports''=>''DoubleVector'',''xoutports''=>''DoubleVector'',''block_type''=>''String''}'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Logical_config'); catch; end

% --- Instanciar Logical6 ---
blk = [caminho_sub, '/Logical6'];
add_block('hdlBasic/Logical', blk, 'Position', [790, 222, 830, 253]);
try set_param(blk, 'logical_function', 'NAND'); catch; end
try set_param(blk, 'inputs', '2'); catch; end
try set_param(blk, 'en', 'off'); catch; end
try set_param(blk, 'latency', '0'); catch; end
try set_param(blk, 'precision', 'Full'); catch; end
try set_param(blk, 'arith_type', 'Unsigned'); catch; end
try set_param(blk, 'n_bits', '1'); catch; end
try set_param(blk, 'bin_pt', '0'); catch; end
try set_param(blk, 'align_bp', 'on'); catch; end
try set_param(blk, 'overflow', '[]'); catch; end
try set_param(blk, 'quantization', '[]'); catch; end
try set_param(blk, 'XmcBlockStatus', '1'); catch; end
try set_param(blk, 'SD', '{''logical_function''=>''Int'',''inputs''=>''Int'',''en''=>''Int'',''latency''=>''Int'',''precision''=>''Int'',''arith_type''=>''Int'',''n_bits''=>''Int'',''bin_pt''=>''Int'',''sysgen_root''=>''String'',''sim_engine''=>''Int'',''xinports''=>''DoubleVector'',''xoutports''=>''DoubleVector'',''block_type''=>''String''}'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Logical_config'); catch; end

% --- Instanciar Real-Imag to Complex ---
blk = [caminho_sub, '/Real-Imag to Complex'];
add_block('built-in/RealImagToComplex', blk, 'Position', [1540, 73, 1570, 102]);

% --- Instanciar Real-Imag to Complex1 ---
blk = [caminho_sub, '/Real-Imag to Complex1'];
add_block('built-in/RealImagToComplex', blk, 'Position', [2280, 63, 2310, 92]);

% --- Instanciar Real-Imag to Complex2 ---
blk = [caminho_sub, '/Real-Imag to Complex2'];
add_block('built-in/RealImagToComplex', blk, 'Position', [3170, 503, 3200, 532]);

% --- Instanciar Reinterpret1 ---
blk = [caminho_sub, '/Reinterpret1'];
add_block('hdlBasic/Reinterpret', blk, 'Position', [2135, 39, 2190, 71]);
try set_param(blk, 'force_arith_type', 'on'); catch; end
try set_param(blk, 'arith_type', 'Signed  (2''s comp)'); catch; end
try set_param(blk, 'force_bin_pt', 'on'); catch; end
try set_param(blk, 'bin_pt', '15'); catch; end
try set_param(blk, 'XmcBlockStatus', '1'); catch; end
try set_param(blk, 'SD', '{''force_arith_type''=>''Bool'',''arith_type''=>''Int'',''force_bin_pt''=>''Bool'',''bin_pt''=>''Int'',''xinports''=>''DoubleVector'',''xoutports''=>''DoubleVector'',''block_type''=>''String''}'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Reinterpret_config'); catch; end

% --- Instanciar Reinterpret2 ---
blk = [caminho_sub, '/Reinterpret2'];
add_block('hdlBasic/Reinterpret', blk, 'Position', [1395, 49, 1450, 81]);
try set_param(blk, 'force_arith_type', 'on'); catch; end
try set_param(blk, 'arith_type', 'Signed  (2''s comp)'); catch; end
try set_param(blk, 'force_bin_pt', 'on'); catch; end
try set_param(blk, 'bin_pt', '15'); catch; end
try set_param(blk, 'XmcBlockStatus', '1'); catch; end
try set_param(blk, 'SD', '{''force_arith_type''=>''Bool'',''arith_type''=>''Int'',''force_bin_pt''=>''Bool'',''bin_pt''=>''Int'',''xinports''=>''DoubleVector'',''xoutports''=>''DoubleVector'',''block_type''=>''String''}'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Reinterpret_config'); catch; end

% --- Instanciar Reinterpret3 ---
blk = [caminho_sub, '/Reinterpret3'];
add_block('hdlBasic/Reinterpret', blk, 'Position', [1395, 104, 1450, 136]);
try set_param(blk, 'force_arith_type', 'on'); catch; end
try set_param(blk, 'arith_type', 'Signed  (2''s comp)'); catch; end
try set_param(blk, 'force_bin_pt', 'on'); catch; end
try set_param(blk, 'bin_pt', '15'); catch; end
try set_param(blk, 'XmcBlockStatus', '1'); catch; end
try set_param(blk, 'SD', '{''force_arith_type''=>''Bool'',''arith_type''=>''Int'',''force_bin_pt''=>''Bool'',''bin_pt''=>''Int'',''xinports''=>''DoubleVector'',''xoutports''=>''DoubleVector'',''block_type''=>''String''}'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Reinterpret_config'); catch; end

% --- Instanciar Reinterpret4 ---
blk = [caminho_sub, '/Reinterpret4'];
add_block('hdlBasic/Reinterpret', blk, 'Position', [2135, 94, 2190, 126]);
try set_param(blk, 'force_arith_type', 'on'); catch; end
try set_param(blk, 'arith_type', 'Signed  (2''s comp)'); catch; end
try set_param(blk, 'force_bin_pt', 'on'); catch; end
try set_param(blk, 'bin_pt', '15'); catch; end
try set_param(blk, 'XmcBlockStatus', '1'); catch; end
try set_param(blk, 'SD', '{''force_arith_type''=>''Bool'',''arith_type''=>''Int'',''force_bin_pt''=>''Bool'',''bin_pt''=>''Int'',''xinports''=>''DoubleVector'',''xoutports''=>''DoubleVector'',''block_type''=>''String''}'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Reinterpret_config'); catch; end

% --- Instanciar Reinterpret5 ---
blk = [caminho_sub, '/Reinterpret5'];
add_block('hdlBasic/Reinterpret', blk, 'Position', [3025, 479, 3080, 511]);
try set_param(blk, 'force_arith_type', 'on'); catch; end
try set_param(blk, 'arith_type', 'Signed  (2''s comp)'); catch; end
try set_param(blk, 'force_bin_pt', 'on'); catch; end
try set_param(blk, 'bin_pt', '15'); catch; end
try set_param(blk, 'XmcBlockStatus', '1'); catch; end
try set_param(blk, 'SD', '{''force_arith_type''=>''Bool'',''arith_type''=>''Int'',''force_bin_pt''=>''Bool'',''bin_pt''=>''Int'',''xinports''=>''DoubleVector'',''xoutports''=>''DoubleVector'',''block_type''=>''String''}'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Reinterpret_config'); catch; end

% --- Instanciar Reinterpret6 ---
blk = [caminho_sub, '/Reinterpret6'];
add_block('hdlBasic/Reinterpret', blk, 'Position', [3025, 534, 3080, 566]);
try set_param(blk, 'force_arith_type', 'on'); catch; end
try set_param(blk, 'arith_type', 'Signed  (2''s comp)'); catch; end
try set_param(blk, 'force_bin_pt', 'on'); catch; end
try set_param(blk, 'bin_pt', '15'); catch; end
try set_param(blk, 'XmcBlockStatus', '1'); catch; end
try set_param(blk, 'SD', '{''force_arith_type''=>''Bool'',''arith_type''=>''Int'',''force_bin_pt''=>''Bool'',''bin_pt''=>''Int'',''xinports''=>''DoubleVector'',''xoutports''=>''DoubleVector'',''block_type''=>''String''}'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Reinterpret_config'); catch; end

% --- Instanciar Slice_Imag ---
blk = [caminho_sub, '/Slice_Imag'];
add_block('hdlBasic/Slice', blk, 'Position', [1340, 105, 1380, 135]);
try set_param(blk, 'nbits', '16'); catch; end
try set_param(blk, 'boolean_output', 'off'); catch; end
try set_param(blk, 'mode', 'Upper Bit Location + Width'); catch; end
try set_param(blk, 'bit1', '0'); catch; end
try set_param(blk, 'base1', 'MSB of Input'); catch; end
try set_param(blk, 'bit0', '0'); catch; end
try set_param(blk, 'base0', 'LSB of Input'); catch; end
try set_param(blk, 'XmcBlockStatus', '1'); catch; end
try set_param(blk, 'SD', '{''nbits''=>''Int'',''boolean_output''=>''Int'',''mode''=>''Int'',''bit1''=>''Int'',''base1''=>''Int'',''bit0''=>''Int'',''base0''=>''Int'',''sysgen_root''=>''String'',''sim_engine''=>''Int'',''xinports''=>''DoubleVector'',''xoutports''=>''DoubleVector'',''block_type''=>''String''}'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Slice_config'); catch; end

% --- Instanciar Slice_Imag1 ---
blk = [caminho_sub, '/Slice_Imag1'];
add_block('hdlBasic/Slice', blk, 'Position', [2080, 95, 2120, 125]);
try set_param(blk, 'nbits', '16'); catch; end
try set_param(blk, 'boolean_output', 'off'); catch; end
try set_param(blk, 'mode', 'Upper Bit Location + Width'); catch; end
try set_param(blk, 'bit1', '0'); catch; end
try set_param(blk, 'base1', 'MSB of Input'); catch; end
try set_param(blk, 'bit0', '0'); catch; end
try set_param(blk, 'base0', 'LSB of Input'); catch; end
try set_param(blk, 'XmcBlockStatus', '1'); catch; end
try set_param(blk, 'SD', '{''nbits''=>''Int'',''boolean_output''=>''Int'',''mode''=>''Int'',''bit1''=>''Int'',''base1''=>''Int'',''bit0''=>''Int'',''base0''=>''Int'',''sysgen_root''=>''String'',''sim_engine''=>''Int'',''xinports''=>''DoubleVector'',''xoutports''=>''DoubleVector'',''block_type''=>''String''}'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Slice_config'); catch; end

% --- Instanciar Slice_Imag2 ---
blk = [caminho_sub, '/Slice_Imag2'];
add_block('hdlBasic/Slice', blk, 'Position', [2970, 535, 3010, 565]);
try set_param(blk, 'nbits', '16'); catch; end
try set_param(blk, 'boolean_output', 'off'); catch; end
try set_param(blk, 'mode', 'Upper Bit Location + Width'); catch; end
try set_param(blk, 'bit1', '0'); catch; end
try set_param(blk, 'base1', 'MSB of Input'); catch; end
try set_param(blk, 'bit0', '0'); catch; end
try set_param(blk, 'base0', 'LSB of Input'); catch; end
try set_param(blk, 'XmcBlockStatus', '1'); catch; end
try set_param(blk, 'SD', '{''nbits''=>''Int'',''boolean_output''=>''Int'',''mode''=>''Int'',''bit1''=>''Int'',''base1''=>''Int'',''bit0''=>''Int'',''base0''=>''Int'',''sysgen_root''=>''String'',''sim_engine''=>''Int'',''xinports''=>''DoubleVector'',''xoutports''=>''DoubleVector'',''block_type''=>''String''}'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Slice_config'); catch; end

% --- Instanciar Slice_Real ---
blk = [caminho_sub, '/Slice_Real'];
add_block('hdlBasic/Slice', blk, 'Position', [1340, 50, 1380, 80]);
try set_param(blk, 'nbits', '16'); catch; end
try set_param(blk, 'boolean_output', 'off'); catch; end
try set_param(blk, 'mode', 'Lower Bit Location + Width'); catch; end
try set_param(blk, 'bit1', '0'); catch; end
try set_param(blk, 'base1', 'MSB of Input'); catch; end
try set_param(blk, 'bit0', '0'); catch; end
try set_param(blk, 'base0', 'LSB of Input'); catch; end
try set_param(blk, 'XmcBlockStatus', '1'); catch; end
try set_param(blk, 'SD', '{''nbits''=>''Int'',''boolean_output''=>''Int'',''mode''=>''Int'',''bit1''=>''Int'',''base1''=>''Int'',''bit0''=>''Int'',''base0''=>''Int'',''sysgen_root''=>''String'',''sim_engine''=>''Int'',''xinports''=>''DoubleVector'',''xoutports''=>''DoubleVector'',''block_type''=>''String''}'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Slice_config'); catch; end

% --- Instanciar Slice_Real1 ---
blk = [caminho_sub, '/Slice_Real1'];
add_block('hdlBasic/Slice', blk, 'Position', [2080, 40, 2120, 70]);
try set_param(blk, 'nbits', '16'); catch; end
try set_param(blk, 'boolean_output', 'off'); catch; end
try set_param(blk, 'mode', 'Lower Bit Location + Width'); catch; end
try set_param(blk, 'bit1', '0'); catch; end
try set_param(blk, 'base1', 'MSB of Input'); catch; end
try set_param(blk, 'bit0', '0'); catch; end
try set_param(blk, 'base0', 'LSB of Input'); catch; end
try set_param(blk, 'XmcBlockStatus', '1'); catch; end
try set_param(blk, 'SD', '{''nbits''=>''Int'',''boolean_output''=>''Int'',''mode''=>''Int'',''bit1''=>''Int'',''base1''=>''Int'',''bit0''=>''Int'',''base0''=>''Int'',''sysgen_root''=>''String'',''sim_engine''=>''Int'',''xinports''=>''DoubleVector'',''xoutports''=>''DoubleVector'',''block_type''=>''String''}'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Slice_config'); catch; end

% --- Instanciar Slice_Real2 ---
blk = [caminho_sub, '/Slice_Real2'];
add_block('hdlBasic/Slice', blk, 'Position', [2970, 480, 3010, 510]);
try set_param(blk, 'nbits', '16'); catch; end
try set_param(blk, 'boolean_output', 'off'); catch; end
try set_param(blk, 'mode', 'Lower Bit Location + Width'); catch; end
try set_param(blk, 'bit1', '0'); catch; end
try set_param(blk, 'base1', 'MSB of Input'); catch; end
try set_param(blk, 'bit0', '0'); catch; end
try set_param(blk, 'base0', 'LSB of Input'); catch; end
try set_param(blk, 'XmcBlockStatus', '1'); catch; end
try set_param(blk, 'SD', '{''nbits''=>''Int'',''boolean_output''=>''Int'',''mode''=>''Int'',''bit1''=>''Int'',''base1''=>''Int'',''bit0''=>''Int'',''base0''=>''Int'',''sysgen_root''=>''String'',''sim_engine''=>''Int'',''xinports''=>''DoubleVector'',''xoutports''=>''DoubleVector'',''block_type''=>''String''}'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Slice_config'); catch; end

% --- Instanciar buf_rd_out ---
blk = [caminho_sub, '/buf_rd_out'];
add_block('built-in/SubSystem', blk, 'Position', [2660, -19, 2815, 509]);

pause(2);

% BUF_RD_OUT

caminho_sub = [novo_modelo, '/OTFS_Tx/Mem_DT/buf_rd_out'];

blk = [caminho_sub, '/bank_rd_sel'];
add_block('built-in/Inport', blk, 'Position', [-85, 38, -55, 52]);
set_param(blk, 'Port', '1');

% --- Instanciar data_in0 ---
blk = [caminho_sub, '/data_in0'];
add_block('built-in/Inport', blk, 'Position', [180, 1243, 210, 1257]);
set_param(blk, 'Port', '2');

% --- Instanciar data_in1 ---
blk = [caminho_sub, '/data_in1'];
add_block('built-in/Inport', blk, 'Position', [180, 1088, 210, 1102]);
set_param(blk, 'Port', '3');

% --- Instanciar data_in2 ---
blk = [caminho_sub, '/data_in2'];
add_block('built-in/Inport', blk, 'Position', [180, 933, 210, 947]);
set_param(blk, 'Port', '4');

% --- Instanciar data_in3 ---
blk = [caminho_sub, '/data_in3'];
add_block('built-in/Inport', blk, 'Position', [180, 778, 210, 792]);
set_param(blk, 'Port', '5');

% --- Instanciar data_in4 ---
blk = [caminho_sub, '/data_in4'];
add_block('built-in/Inport', blk, 'Position', [180, 623, 210, 637]);
set_param(blk, 'Port', '6');

% --- Instanciar data_in5 ---
blk = [caminho_sub, '/data_in5'];
add_block('built-in/Inport', blk, 'Position', [180, 468, 210, 482]);
set_param(blk, 'Port', '7');

% --- Instanciar data_in6 ---
blk = [caminho_sub, '/data_in6'];
add_block('built-in/Inport', blk, 'Position', [180, 313, 210, 327]);
set_param(blk, 'Port', '8');

% --- Instanciar data_in7 ---
blk = [caminho_sub, '/data_in7'];
add_block('built-in/Inport', blk, 'Position', [180, 158, 210, 172]);
set_param(blk, 'Port', '9');

% --- Instanciar data_in0_buf ---
blk = [caminho_sub, '/data_in0_buf'];
add_block('built-in/Inport', blk, 'Position', [180, 1208, 210, 1222]);
set_param(blk, 'Port', '10');

% --- Instanciar data_in1_buf ---
blk = [caminho_sub, '/data_in1_buf'];
add_block('built-in/Inport', blk, 'Position', [180, 1053, 210, 1067]);
set_param(blk, 'Port', '11');

% --- Instanciar data_in2_buf ---
blk = [caminho_sub, '/data_in2_buf'];
add_block('built-in/Inport', blk, 'Position', [180, 898, 210, 912]);
set_param(blk, 'Port', '12');

% --- Instanciar data_in3_buf ---
blk = [caminho_sub, '/data_in3_buf'];
add_block('built-in/Inport', blk, 'Position', [180, 743, 210, 757]);
set_param(blk, 'Port', '13');

% --- Instanciar data_in4_buf ---
blk = [caminho_sub, '/data_in4_buf'];
add_block('built-in/Inport', blk, 'Position', [180, 588, 210, 602]);
set_param(blk, 'Port', '14');

% --- Instanciar data_in5_buf ---
blk = [caminho_sub, '/data_in5_buf'];
add_block('built-in/Inport', blk, 'Position', [180, 433, 210, 447]);
set_param(blk, 'Port', '15');

% --- Instanciar data_in6_buf ---
blk = [caminho_sub, '/data_in6_buf'];
add_block('built-in/Inport', blk, 'Position', [180, 278, 210, 292]);
set_param(blk, 'Port', '16');

% --- Instanciar data_in7_buf ---
blk = [caminho_sub, '/data_in7_buf'];
add_block('built-in/Inport', blk, 'Position', [180, 123, 210, 137]);
set_param(blk, 'Port', '17');

% --- Instanciar Delay ---
blk = [caminho_sub, '/Delay'];
add_block('hdlBasic/Delay', blk, 'Position', [-15, 34, 15, 56]);
try set_param(blk, 'rst', 'off'); catch; end
try set_param(blk, 'en', 'off'); catch; end
try set_param(blk, 'latency', '1'); catch; end
try set_param(blk, 'reg_retiming', 'off'); catch; end
try set_param(blk, 'XmcBlockStatus', '1'); catch; end
try set_param(blk, 'SD', '{''rst''=>''Int'',''en''=>''Int'',''latency''=>''Int'',''reg_retiming''=>''Int'',''xinports''=>''DoubleVector'',''xoutports''=>''DoubleVector'',''block_type''=>''String''}'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Delay_config'); catch; end

% --- Instanciar Gateway Out10 ---
blk = [caminho_sub, '/Gateway Out10'];
add_block('hdlBasic/Gateway Out', blk, 'Position', [445, 1350, 465, 1380]);
set_param(blk, 'Orientation', 'down');
try set_param(blk, 'inherit_from_input', 'on'); catch; end
try set_param(blk, 'bool_to_boolean', 'off'); catch; end
try set_param(blk, 'hdl_port', 'off'); catch; end
try set_param(blk, 'rows', '1'); catch; end
try set_param(blk, 'columns', '1'); catch; end
try set_param(blk, 'UseAsDAC', 'off'); catch; end
try set_param(blk, 'DACChannel', '''1'''); catch; end
try set_param(blk, 'interface', 'None'); catch; end
try set_param(blk, 'automatic_assignment', 'on'); catch; end
try set_param(blk, 'address_offset', 'hex2dec(''00'')'); catch; end
try set_param(blk, 'intf_name', ''''''); catch; end
try set_param(blk, 'intf_description', ''''''); catch; end
try set_param(blk, 'timing_constraint', 'None'); catch; end
try set_param(blk, 'locs_specified', 'off'); catch; end
try set_param(blk, 'LOCs', '{}'); catch; end
try set_param(blk, 'io_standard', '{}'); catch; end
try set_param(blk, 'sginterface', ''); catch; end
try set_param(blk, 'XmcBlockStatus', '1'); catch; end
try set_param(blk, 'SD', '{''inherit_from_input''=>''Int'',''bool_to_boolean''=>''Int'',''hdl_port''=>''Int'',''rows''=>''Int'',''columns''=>''Int'',''UseAsDAC''=>''Int'',''DACChannel''=>''String'',''interface''=>''Int'',''automatic_assignment''=>''Int'',''address_offset''=>''Int'',''intf_name''=>''String'',''intf_description''=>''String'',''timing_constraint''=>''Int'',''locs_specified''=>''Int'',''LOCs''=>''StringVector'',''io_standard''=>''StringVector'',''sginterface''=>''String'',''xinports''=>''DoubleVector'',''xoutports''=>''DoubleVector'',''block_type''=>''String''}'); catch; end
try set_param(blk, 'maskContainerNames', 'group4'); catch; end
try set_param(blk, 'block_config', 'sysgen:gateway_out_config'); catch; end
try set_param(blk, 'block_width_w', '590'); catch; end
try set_param(blk, 'block_height_w', '620'); catch; end
try set_param(blk, 'block_width', '620'); catch; end
try set_param(blk, 'block_height', '750'); catch; end

% --- Instanciar Gateway Out11 ---
blk = [caminho_sub, '/Gateway Out11'];
add_block('hdlBasic/Gateway Out', blk, 'Position', [585, 1520, 615, 1540]);
try set_param(blk, 'inherit_from_input', 'off'); catch; end
try set_param(blk, 'bool_to_boolean', 'off'); catch; end
try set_param(blk, 'hdl_port', 'off'); catch; end
try set_param(blk, 'rows', '1'); catch; end
try set_param(blk, 'columns', '1'); catch; end
try set_param(blk, 'UseAsDAC', 'off'); catch; end
try set_param(blk, 'DACChannel', '''1'''); catch; end
try set_param(blk, 'interface', 'None'); catch; end
try set_param(blk, 'automatic_assignment', 'on'); catch; end
try set_param(blk, 'address_offset', 'hex2dec(''00'')'); catch; end
try set_param(blk, 'intf_name', ''''''); catch; end
try set_param(blk, 'intf_description', ''''''); catch; end
try set_param(blk, 'timing_constraint', 'None'); catch; end
try set_param(blk, 'locs_specified', 'off'); catch; end
try set_param(blk, 'LOCs', '{}'); catch; end
try set_param(blk, 'io_standard', '{}'); catch; end
try set_param(blk, 'sginterface', ''); catch; end
try set_param(blk, 'XmcBlockStatus', '1'); catch; end
try set_param(blk, 'SD', '{''inherit_from_input''=>''Int'',''bool_to_boolean''=>''Int'',''hdl_port''=>''Int'',''rows''=>''Int'',''columns''=>''Int'',''UseAsDAC''=>''Int'',''DACChannel''=>''String'',''interface''=>''Int'',''automatic_assignment''=>''Int'',''address_offset''=>''Int'',''intf_name''=>''String'',''intf_description''=>''String'',''timing_constraint''=>''Int'',''locs_specified''=>''Int'',''LOCs''=>''StringVector'',''io_standard''=>''StringVector'',''sginterface''=>''String'',''xinports''=>''DoubleVector'',''xoutports''=>''DoubleVector'',''block_type''=>''String''}'); catch; end
try set_param(blk, 'maskContainerNames', 'group4'); catch; end
try set_param(blk, 'block_config', 'sysgen:gateway_out_config'); catch; end
try set_param(blk, 'block_width_w', '590'); catch; end
try set_param(blk, 'block_height_w', '620'); catch; end
try set_param(blk, 'block_width', '620'); catch; end
try set_param(blk, 'block_height', '750'); catch; end

% --- Instanciar Gateway Out12 ---
blk = [caminho_sub, '/Gateway Out12'];
add_block('hdlBasic/Gateway Out', blk, 'Position', [585, 1465, 615, 1485]);
try set_param(blk, 'inherit_from_input', 'off'); catch; end
try set_param(blk, 'bool_to_boolean', 'off'); catch; end
try set_param(blk, 'hdl_port', 'off'); catch; end
try set_param(blk, 'rows', '1'); catch; end
try set_param(blk, 'columns', '1'); catch; end
try set_param(blk, 'UseAsDAC', 'off'); catch; end
try set_param(blk, 'DACChannel', '''1'''); catch; end
try set_param(blk, 'interface', 'None'); catch; end
try set_param(blk, 'automatic_assignment', 'on'); catch; end
try set_param(blk, 'address_offset', 'hex2dec(''00'')'); catch; end
try set_param(blk, 'intf_name', ''''''); catch; end
try set_param(blk, 'intf_description', ''''''); catch; end
try set_param(blk, 'timing_constraint', 'None'); catch; end
try set_param(blk, 'locs_specified', 'off'); catch; end
try set_param(blk, 'LOCs', '{}'); catch; end
try set_param(blk, 'io_standard', '{}'); catch; end
try set_param(blk, 'sginterface', ''); catch; end
try set_param(blk, 'XmcBlockStatus', '1'); catch; end
try set_param(blk, 'SD', '{''inherit_from_input''=>''Int'',''bool_to_boolean''=>''Int'',''hdl_port''=>''Int'',''rows''=>''Int'',''columns''=>''Int'',''UseAsDAC''=>''Int'',''DACChannel''=>''String'',''interface''=>''Int'',''automatic_assignment''=>''Int'',''address_offset''=>''Int'',''intf_name''=>''String'',''intf_description''=>''String'',''timing_constraint''=>''Int'',''locs_specified''=>''Int'',''LOCs''=>''StringVector'',''io_standard''=>''StringVector'',''sginterface''=>''String'',''xinports''=>''DoubleVector'',''xoutports''=>''DoubleVector'',''block_type''=>''String''}'); catch; end
try set_param(blk, 'maskContainerNames', 'group4'); catch; end
try set_param(blk, 'block_config', 'sysgen:gateway_out_config'); catch; end
try set_param(blk, 'block_width_w', '590'); catch; end
try set_param(blk, 'block_height_w', '620'); catch; end
try set_param(blk, 'block_width', '620'); catch; end
try set_param(blk, 'block_height', '750'); catch; end

% --- Instanciar Gateway Out8 ---
blk = [caminho_sub, '/Gateway Out8'];
add_block('hdlBasic/Gateway Out', blk, 'Position', [500, 1350, 520, 1380]);
set_param(blk, 'Orientation', 'down');
try set_param(blk, 'inherit_from_input', 'on'); catch; end
try set_param(blk, 'bool_to_boolean', 'off'); catch; end
try set_param(blk, 'hdl_port', 'off'); catch; end
try set_param(blk, 'rows', '1'); catch; end
try set_param(blk, 'columns', '1'); catch; end
try set_param(blk, 'UseAsDAC', 'off'); catch; end
try set_param(blk, 'DACChannel', '''1'''); catch; end
try set_param(blk, 'interface', 'None'); catch; end
try set_param(blk, 'automatic_assignment', 'on'); catch; end
try set_param(blk, 'address_offset', 'hex2dec(''00'')'); catch; end
try set_param(blk, 'intf_name', ''''''); catch; end
try set_param(blk, 'intf_description', ''''''); catch; end
try set_param(blk, 'timing_constraint', 'None'); catch; end
try set_param(blk, 'locs_specified', 'off'); catch; end
try set_param(blk, 'LOCs', '{}'); catch; end
try set_param(blk, 'io_standard', '{}'); catch; end
try set_param(blk, 'sginterface', ''); catch; end
try set_param(blk, 'XmcBlockStatus', '1'); catch; end
try set_param(blk, 'SD', '{''inherit_from_input''=>''Int'',''bool_to_boolean''=>''Int'',''hdl_port''=>''Int'',''rows''=>''Int'',''columns''=>''Int'',''UseAsDAC''=>''Int'',''DACChannel''=>''String'',''interface''=>''Int'',''automatic_assignment''=>''Int'',''address_offset''=>''Int'',''intf_name''=>''String'',''intf_description''=>''String'',''timing_constraint''=>''Int'',''locs_specified''=>''Int'',''LOCs''=>''StringVector'',''io_standard''=>''StringVector'',''sginterface''=>''String'',''xinports''=>''DoubleVector'',''xoutports''=>''DoubleVector'',''block_type''=>''String''}'); catch; end
try set_param(blk, 'maskContainerNames', 'group4'); catch; end
try set_param(blk, 'block_config', 'sysgen:gateway_out_config'); catch; end
try set_param(blk, 'block_width_w', '590'); catch; end
try set_param(blk, 'block_height_w', '620'); catch; end
try set_param(blk, 'block_width', '620'); catch; end
try set_param(blk, 'block_height', '750'); catch; end

% --- Instanciar Logical5 ---
blk = [caminho_sub, '/Logical5'];
add_block('hdlBasic/Logical', blk, 'Position', [80, 22, 135, 53]);
try set_param(blk, 'logical_function', 'NAND'); catch; end
try set_param(blk, 'inputs', '2'); catch; end
try set_param(blk, 'en', 'off'); catch; end
try set_param(blk, 'latency', '0'); catch; end
try set_param(blk, 'precision', 'Full'); catch; end
try set_param(blk, 'arith_type', 'Unsigned'); catch; end
try set_param(blk, 'n_bits', '16'); catch; end
try set_param(blk, 'bin_pt', '0'); catch; end
try set_param(blk, 'align_bp', 'on'); catch; end
try set_param(blk, 'overflow', '[]'); catch; end
try set_param(blk, 'quantization', '[]'); catch; end
try set_param(blk, 'XmcBlockStatus', '1'); catch; end
try set_param(blk, 'SD', '{''logical_function''=>''Int'',''inputs''=>''Int'',''en''=>''Int'',''latency''=>''Int'',''precision''=>''Int'',''arith_type''=>''Int'',''n_bits''=>''Int'',''bin_pt''=>''Int'',''sysgen_root''=>''String'',''sim_engine''=>''Int'',''xinports''=>''DoubleVector'',''xoutports''=>''DoubleVector'',''block_type''=>''String''}'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Logical_config'); catch; end

% --- Instanciar Mux ---
blk = [caminho_sub, '/Mux'];
add_block('hdlBasic/Mux', blk, 'Position', [330, 1165, 385, 1265]);
try set_param(blk, 'inputs', '2'); catch; end
try set_param(blk, 'en', 'off'); catch; end
try set_param(blk, 'latency', '0'); catch; end
try set_param(blk, 'precision', 'Full'); catch; end
try set_param(blk, 'arith_type', 'Unsigned'); catch; end
try set_param(blk, 'n_bits', '16'); catch; end
try set_param(blk, 'bin_pt', '14'); catch; end
try set_param(blk, 'quantization', 'Truncate'); catch; end
try set_param(blk, 'overflow', 'Wrap'); catch; end
try set_param(blk, 'XmcBlockStatus', '1'); catch; end
try set_param(blk, 'SD', '{''inputs''=>''Int'',''en''=>''Int'',''latency''=>''Int'',''precision''=>''Int'',''arith_type''=>''Int'',''n_bits''=>''Int'',''bin_pt''=>''Int'',''quantization''=>''Int'',''overflow''=>''Int'',''period''=>''Double'',''sysgen_root''=>''String'',''sim_engine''=>''Int'',''xinports''=>''DoubleVector'',''xoutports''=>''DoubleVector'',''block_type''=>''String''}'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Mux_config'); catch; end

% --- Instanciar Mux1 ---
blk = [caminho_sub, '/Mux1'];
add_block('hdlBasic/Mux', blk, 'Position', [330, 1010, 385, 1110]);
try set_param(blk, 'inputs', '2'); catch; end
try set_param(blk, 'en', 'off'); catch; end
try set_param(blk, 'latency', '0'); catch; end
try set_param(blk, 'precision', 'Full'); catch; end
try set_param(blk, 'arith_type', 'Unsigned'); catch; end
try set_param(blk, 'n_bits', '16'); catch; end
try set_param(blk, 'bin_pt', '14'); catch; end
try set_param(blk, 'quantization', 'Truncate'); catch; end
try set_param(blk, 'overflow', 'Wrap'); catch; end
try set_param(blk, 'XmcBlockStatus', '1'); catch; end
try set_param(blk, 'SD', '{''inputs''=>''Int'',''en''=>''Int'',''latency''=>''Int'',''precision''=>''Int'',''arith_type''=>''Int'',''n_bits''=>''Int'',''bin_pt''=>''Int'',''quantization''=>''Int'',''overflow''=>''Int'',''period''=>''Double'',''sysgen_root''=>''String'',''sim_engine''=>''Int'',''xinports''=>''DoubleVector'',''xoutports''=>''DoubleVector'',''block_type''=>''String''}'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Mux_config'); catch; end

% --- Instanciar Mux2 ---
blk = [caminho_sub, '/Mux2'];
add_block('hdlBasic/Mux', blk, 'Position', [320, 855, 375, 955]);
try set_param(blk, 'inputs', '2'); catch; end
try set_param(blk, 'en', 'off'); catch; end
try set_param(blk, 'latency', '0'); catch; end
try set_param(blk, 'precision', 'Full'); catch; end
try set_param(blk, 'arith_type', 'Unsigned'); catch; end
try set_param(blk, 'n_bits', '16'); catch; end
try set_param(blk, 'bin_pt', '14'); catch; end
try set_param(blk, 'quantization', 'Truncate'); catch; end
try set_param(blk, 'overflow', 'Wrap'); catch; end
try set_param(blk, 'XmcBlockStatus', '1'); catch; end
try set_param(blk, 'SD', '{''inputs''=>''Int'',''en''=>''Int'',''latency''=>''Int'',''precision''=>''Int'',''arith_type''=>''Int'',''n_bits''=>''Int'',''bin_pt''=>''Int'',''quantization''=>''Int'',''overflow''=>''Int'',''period''=>''Double'',''sysgen_root''=>''String'',''sim_engine''=>''Int'',''xinports''=>''DoubleVector'',''xoutports''=>''DoubleVector'',''block_type''=>''String''}'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Mux_config'); catch; end

% --- Instanciar Mux3 ---
blk = [caminho_sub, '/Mux3'];
add_block('hdlBasic/Mux', blk, 'Position', [320, 700, 375, 800]);
try set_param(blk, 'inputs', '2'); catch; end
try set_param(blk, 'en', 'off'); catch; end
try set_param(blk, 'latency', '0'); catch; end
try set_param(blk, 'precision', 'Full'); catch; end
try set_param(blk, 'arith_type', 'Unsigned'); catch; end
try set_param(blk, 'n_bits', '16'); catch; end
try set_param(blk, 'bin_pt', '14'); catch; end
try set_param(blk, 'quantization', 'Truncate'); catch; end
try set_param(blk, 'overflow', 'Wrap'); catch; end
try set_param(blk, 'XmcBlockStatus', '1'); catch; end
try set_param(blk, 'SD', '{''inputs''=>''Int'',''en''=>''Int'',''latency''=>''Int'',''precision''=>''Int'',''arith_type''=>''Int'',''n_bits''=>''Int'',''bin_pt''=>''Int'',''quantization''=>''Int'',''overflow''=>''Int'',''period''=>''Double'',''sysgen_root''=>''String'',''sim_engine''=>''Int'',''xinports''=>''DoubleVector'',''xoutports''=>''DoubleVector'',''block_type''=>''String''}'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Mux_config'); catch; end

% --- Instanciar Mux4 ---
blk = [caminho_sub, '/Mux4'];
add_block('hdlBasic/Mux', blk, 'Position', [320, 545, 375, 645]);
try set_param(blk, 'inputs', '2'); catch; end
try set_param(blk, 'en', 'off'); catch; end
try set_param(blk, 'latency', '0'); catch; end
try set_param(blk, 'precision', 'Full'); catch; end
try set_param(blk, 'arith_type', 'Unsigned'); catch; end
try set_param(blk, 'n_bits', '16'); catch; end
try set_param(blk, 'bin_pt', '14'); catch; end
try set_param(blk, 'quantization', 'Truncate'); catch; end
try set_param(blk, 'overflow', 'Wrap'); catch; end
try set_param(blk, 'XmcBlockStatus', '1'); catch; end
try set_param(blk, 'SD', '{''inputs''=>''Int'',''en''=>''Int'',''latency''=>''Int'',''precision''=>''Int'',''arith_type''=>''Int'',''n_bits''=>''Int'',''bin_pt''=>''Int'',''quantization''=>''Int'',''overflow''=>''Int'',''period''=>''Double'',''sysgen_root''=>''String'',''sim_engine''=>''Int'',''xinports''=>''DoubleVector'',''xoutports''=>''DoubleVector'',''block_type''=>''String''}'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Mux_config'); catch; end

% --- Instanciar Mux5 ---
blk = [caminho_sub, '/Mux5'];
add_block('hdlBasic/Mux', blk, 'Position', [320, 390, 375, 490]);
try set_param(blk, 'inputs', '2'); catch; end
try set_param(blk, 'en', 'off'); catch; end
try set_param(blk, 'latency', '0'); catch; end
try set_param(blk, 'precision', 'Full'); catch; end
try set_param(blk, 'arith_type', 'Unsigned'); catch; end
try set_param(blk, 'n_bits', '16'); catch; end
try set_param(blk, 'bin_pt', '14'); catch; end
try set_param(blk, 'quantization', 'Truncate'); catch; end
try set_param(blk, 'overflow', 'Wrap'); catch; end
try set_param(blk, 'XmcBlockStatus', '1'); catch; end
try set_param(blk, 'SD', '{''inputs''=>''Int'',''en''=>''Int'',''latency''=>''Int'',''precision''=>''Int'',''arith_type''=>''Int'',''n_bits''=>''Int'',''bin_pt''=>''Int'',''quantization''=>''Int'',''overflow''=>''Int'',''period''=>''Double'',''sysgen_root''=>''String'',''sim_engine''=>''Int'',''xinports''=>''DoubleVector'',''xoutports''=>''DoubleVector'',''block_type''=>''String''}'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Mux_config'); catch; end

% --- Instanciar Mux6 ---
blk = [caminho_sub, '/Mux6'];
add_block('hdlBasic/Mux', blk, 'Position', [320, 235, 375, 335]);
try set_param(blk, 'inputs', '2'); catch; end
try set_param(blk, 'en', 'off'); catch; end
try set_param(blk, 'latency', '0'); catch; end
try set_param(blk, 'precision', 'Full'); catch; end
try set_param(blk, 'arith_type', 'Unsigned'); catch; end
try set_param(blk, 'n_bits', '16'); catch; end
try set_param(blk, 'bin_pt', '14'); catch; end
try set_param(blk, 'quantization', 'Truncate'); catch; end
try set_param(blk, 'overflow', 'Wrap'); catch; end
try set_param(blk, 'XmcBlockStatus', '1'); catch; end
try set_param(blk, 'SD', '{''inputs''=>''Int'',''en''=>''Int'',''latency''=>''Int'',''precision''=>''Int'',''arith_type''=>''Int'',''n_bits''=>''Int'',''bin_pt''=>''Int'',''quantization''=>''Int'',''overflow''=>''Int'',''period''=>''Double'',''sysgen_root''=>''String'',''sim_engine''=>''Int'',''xinports''=>''DoubleVector'',''xoutports''=>''DoubleVector'',''block_type''=>''String''}'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Mux_config'); catch; end

% --- Instanciar Mux7 ---
blk = [caminho_sub, '/Mux7'];
add_block('hdlBasic/Mux', blk, 'Position', [320, 80, 375, 180]);
try set_param(blk, 'inputs', '2'); catch; end
try set_param(blk, 'en', 'off'); catch; end
try set_param(blk, 'latency', '0'); catch; end
try set_param(blk, 'precision', 'Full'); catch; end
try set_param(blk, 'arith_type', 'Unsigned'); catch; end
try set_param(blk, 'n_bits', '16'); catch; end
try set_param(blk, 'bin_pt', '14'); catch; end
try set_param(blk, 'quantization', 'Truncate'); catch; end
try set_param(blk, 'overflow', 'Wrap'); catch; end
try set_param(blk, 'XmcBlockStatus', '1'); catch; end
try set_param(blk, 'SD', '{''inputs''=>''Int'',''en''=>''Int'',''latency''=>''Int'',''precision''=>''Int'',''arith_type''=>''Int'',''n_bits''=>''Int'',''bin_pt''=>''Int'',''quantization''=>''Int'',''overflow''=>''Int'',''period''=>''Double'',''sysgen_root''=>''String'',''sim_engine''=>''Int'',''xinports''=>''DoubleVector'',''xoutports''=>''DoubleVector'',''block_type''=>''String''}'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Mux_config'); catch; end

% --- Instanciar Real-Imag to Complex2 ---
blk = [caminho_sub, '/Real-Imag to Complex2'];
add_block('built-in/RealImagToComplex', blk, 'Position', [645, 1483, 675, 1512]);

% --- Instanciar Reinterpret5 ---
blk = [caminho_sub, '/Reinterpret5'];
add_block('hdlBasic/Reinterpret', blk, 'Position', [500, 1459, 555, 1491]);
try set_param(blk, 'force_arith_type', 'on'); catch; end
try set_param(blk, 'arith_type', 'Signed  (2''s comp)'); catch; end
try set_param(blk, 'force_bin_pt', 'on'); catch; end
try set_param(blk, 'bin_pt', '15'); catch; end
try set_param(blk, 'XmcBlockStatus', '1'); catch; end
try set_param(blk, 'SD', '{''force_arith_type''=>''Bool'',''arith_type''=>''Int'',''force_bin_pt''=>''Bool'',''bin_pt''=>''Int'',''xinports''=>''DoubleVector'',''xoutports''=>''DoubleVector'',''block_type''=>''String''}'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Reinterpret_config'); catch; end

% --- Instanciar Reinterpret6 ---
blk = [caminho_sub, '/Reinterpret6'];
add_block('hdlBasic/Reinterpret', blk, 'Position', [500, 1514, 555, 1546]);
try set_param(blk, 'force_arith_type', 'on'); catch; end
try set_param(blk, 'arith_type', 'Signed  (2''s comp)'); catch; end
try set_param(blk, 'force_bin_pt', 'on'); catch; end
try set_param(blk, 'bin_pt', '15'); catch; end
try set_param(blk, 'XmcBlockStatus', '1'); catch; end
try set_param(blk, 'SD', '{''force_arith_type''=>''Bool'',''arith_type''=>''Int'',''force_bin_pt''=>''Bool'',''bin_pt''=>''Int'',''xinports''=>''DoubleVector'',''xoutports''=>''DoubleVector'',''block_type''=>''String''}'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Reinterpret_config'); catch; end

% --- Instanciar Slice_Imag2 ---
blk = [caminho_sub, '/Slice_Imag2'];
add_block('hdlBasic/Slice', blk, 'Position', [445, 1515, 485, 1545]);
try set_param(blk, 'nbits', '16'); catch; end
try set_param(blk, 'boolean_output', 'off'); catch; end
try set_param(blk, 'mode', 'Upper Bit Location + Width'); catch; end
try set_param(blk, 'bit1', '0'); catch; end
try set_param(blk, 'base1', 'MSB of Input'); catch; end
try set_param(blk, 'bit0', '0'); catch; end
try set_param(blk, 'base0', 'LSB of Input'); catch; end
try set_param(blk, 'XmcBlockStatus', '1'); catch; end
try set_param(blk, 'SD', '{''nbits''=>''Int'',''boolean_output''=>''Int'',''mode''=>''Int'',''bit1''=>''Int'',''base1''=>''Int'',''bit0''=>''Int'',''base0''=>''Int'',''sysgen_root''=>''String'',''sim_engine''=>''Int'',''xinports''=>''DoubleVector'',''xoutports''=>''DoubleVector'',''block_type''=>''String''}'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Slice_config'); catch; end

% --- Instanciar Slice_Real2 ---
blk = [caminho_sub, '/Slice_Real2'];
add_block('hdlBasic/Slice', blk, 'Position', [445, 1460, 485, 1490]);
try set_param(blk, 'nbits', '16'); catch; end
try set_param(blk, 'boolean_output', 'off'); catch; end
try set_param(blk, 'mode', 'Lower Bit Location + Width'); catch; end
try set_param(blk, 'bit1', '0'); catch; end
try set_param(blk, 'base1', 'MSB of Input'); catch; end
try set_param(blk, 'bit0', '0'); catch; end
try set_param(blk, 'base0', 'LSB of Input'); catch; end
try set_param(blk, 'XmcBlockStatus', '1'); catch; end
try set_param(blk, 'SD', '{''nbits''=>''Int'',''boolean_output''=>''Int'',''mode''=>''Int'',''bit1''=>''Int'',''base1''=>''Int'',''bit0''=>''Int'',''base0''=>''Int'',''sysgen_root''=>''String'',''sim_engine''=>''Int'',''xinports''=>''DoubleVector'',''xoutports''=>''DoubleVector'',''block_type''=>''String''}'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Slice_config'); catch; end

% --- Instanciar buf_sel_mux ---
blk = [caminho_sub, '/buf_sel_mux'];
add_block('hdlBasic/Gateway Out', blk, 'Position', [320, 30, 350, 50]);
try set_param(blk, 'inherit_from_input', 'off'); catch; end
try set_param(blk, 'bool_to_boolean', 'off'); catch; end
try set_param(blk, 'hdl_port', 'off'); catch; end
try set_param(blk, 'rows', '1'); catch; end
try set_param(blk, 'columns', '1'); catch; end
try set_param(blk, 'UseAsDAC', 'off'); catch; end
try set_param(blk, 'DACChannel', '''1'''); catch; end
try set_param(blk, 'interface', 'None'); catch; end
try set_param(blk, 'automatic_assignment', 'on'); catch; end
try set_param(blk, 'address_offset', 'hex2dec(''00'')'); catch; end
try set_param(blk, 'intf_name', ''''''); catch; end
try set_param(blk, 'intf_description', ''''''); catch; end
try set_param(blk, 'timing_constraint', 'None'); catch; end
try set_param(blk, 'locs_specified', 'off'); catch; end
try set_param(blk, 'LOCs', '{}'); catch; end
try set_param(blk, 'io_standard', '{}'); catch; end
try set_param(blk, 'sginterface', ''); catch; end
try set_param(blk, 'XmcBlockStatus', '1'); catch; end
try set_param(blk, 'SD', '{''inherit_from_input''=>''Int'',''bool_to_boolean''=>''Int'',''hdl_port''=>''Int'',''rows''=>''Int'',''columns''=>''Int'',''UseAsDAC''=>''Int'',''DACChannel''=>''String'',''interface''=>''Int'',''automatic_assignment''=>''Int'',''address_offset''=>''Int'',''intf_name''=>''String'',''intf_description''=>''String'',''timing_constraint''=>''Int'',''locs_specified''=>''Int'',''LOCs''=>''StringVector'',''io_standard''=>''StringVector'',''sginterface''=>''String'',''xinports''=>''DoubleVector'',''xoutports''=>''DoubleVector'',''block_type''=>''String''}'); catch; end
try set_param(blk, 'maskContainerNames', 'group4'); catch; end
try set_param(blk, 'block_config', 'sysgen:gateway_out_config'); catch; end
try set_param(blk, 'block_width_w', '590'); catch; end
try set_param(blk, 'block_height_w', '620'); catch; end
try set_param(blk, 'block_width', '620'); catch; end
try set_param(blk, 'block_height', '750'); catch; end

% --- Instanciar data_out7 ---
blk = [caminho_sub, '/data_out7'];
add_block('built-in/Outport', blk, 'Position', [510, 123, 540, 137]);
set_param(blk, 'Port', '1');

% --- Instanciar data_out6 ---
blk = [caminho_sub, '/data_out6'];
add_block('built-in/Outport', blk, 'Position', [510, 278, 540, 292]);
set_param(blk, 'Port', '2');

% --- Instanciar data_out5 ---
blk = [caminho_sub, '/data_out5'];
add_block('built-in/Outport', blk, 'Position', [510, 433, 540, 447]);
set_param(blk, 'Port', '3');

% --- Instanciar data_out4 ---
blk = [caminho_sub, '/data_out4'];
add_block('built-in/Outport', blk, 'Position', [510, 588, 540, 602]);
set_param(blk, 'Port', '4');

% --- Instanciar data_out3 ---
blk = [caminho_sub, '/data_out3'];
add_block('built-in/Outport', blk, 'Position', [510, 743, 540, 757]);
set_param(blk, 'Port', '5');

% --- Instanciar data_out2 ---
blk = [caminho_sub, '/data_out2'];
add_block('built-in/Outport', blk, 'Position', [510, 898, 540, 912]);
set_param(blk, 'Port', '6');

% --- Instanciar data_out1 ---
blk = [caminho_sub, '/data_out1'];
add_block('built-in/Outport', blk, 'Position', [510, 1053, 540, 1067]);
set_param(blk, 'Port', '7');

% --- Instanciar data_out0 ---
blk = [caminho_sub, '/data_out0'];
add_block('built-in/Outport', blk, 'Position', [515, 1208, 545, 1222]);
set_param(blk, 'Port', '8');

 


 % lines
add_line(caminho_sub, 'Reinterpret6/1', 'Gateway Out11/1', 'autorouting', 'on');
add_line(caminho_sub, 'Mux1/1', 'Gateway Out10/1', 'autorouting', 'on');
add_line(caminho_sub, 'Mux1/1', 'data_out1/1', 'autorouting', 'on');
add_line(caminho_sub, 'data_in3_buf/1', 'Mux3/2', 'autorouting', 'on');
add_line(caminho_sub, 'data_in2_buf/1', 'Mux2/2', 'autorouting', 'on');
add_line(caminho_sub, 'data_in3/1', 'Mux3/3', 'autorouting', 'on');
add_line(caminho_sub, 'data_in6/1', 'Mux6/3', 'autorouting', 'on');
add_line(caminho_sub, 'data_in7_buf/1', 'Mux7/2', 'autorouting', 'on');
add_line(caminho_sub, 'data_in0_buf/1', 'Mux/2', 'autorouting', 'on');
add_line(caminho_sub, 'Delay/1', 'Logical5/1', 'autorouting', 'on');
add_line(caminho_sub, 'Delay/1', 'Logical5/2', 'autorouting', 'on');
add_line(caminho_sub, 'Mux5/1', 'data_out5/1', 'autorouting', 'on');
add_line(caminho_sub, 'data_in6_buf/1', 'Mux6/2', 'autorouting', 'on');
add_line(caminho_sub, 'data_in1_buf/1', 'Mux1/2', 'autorouting', 'on');
add_line(caminho_sub, 'Slice_Real2/1', 'Reinterpret5/1', 'autorouting', 'on');
add_line(caminho_sub, 'data_in1/1', 'Mux1/3', 'autorouting', 'on');
add_line(caminho_sub, 'Mux3/1', 'data_out3/1', 'autorouting', 'on');
add_line(caminho_sub, 'Gateway Out11/1', 'Real-Imag to Complex2/2', 'autorouting', 'on');
add_line(caminho_sub, 'data_in5/1', 'Mux5/3', 'autorouting', 'on');
add_line(caminho_sub, 'Reinterpret5/1', 'Gateway Out12/1', 'autorouting', 'on');
add_line(caminho_sub, 'Mux4/1', 'data_out4/1', 'autorouting', 'on');
add_line(caminho_sub, 'Mux/1', 'Slice_Real2/1', 'autorouting', 'on');
add_line(caminho_sub, 'Mux/1', 'Slice_Imag2/1', 'autorouting', 'on');
add_line(caminho_sub, 'Mux/1', 'Gateway Out8/1', 'autorouting', 'on');
add_line(caminho_sub, 'Mux/1', 'data_out0/1', 'autorouting', 'on');
add_line(caminho_sub, 'Mux2/1', 'data_out2/1', 'autorouting', 'on');
add_line(caminho_sub, 'Slice_Imag2/1', 'Reinterpret6/1', 'autorouting', 'on');
add_line(caminho_sub, 'Mux7/1', 'data_out7/1', 'autorouting', 'on');
add_line(caminho_sub, 'data_in7/1', 'Mux7/3', 'autorouting', 'on');
add_line(caminho_sub, 'data_in4/1', 'Mux4/3', 'autorouting', 'on');
add_line(caminho_sub, 'data_in2/1', 'Mux2/3', 'autorouting', 'on');
add_line(caminho_sub, 'bank_rd_sel/1', 'Delay/1', 'autorouting', 'on');
add_line(caminho_sub, 'data_in0/1', 'Mux/3', 'autorouting', 'on');
add_line(caminho_sub, 'Mux6/1', 'data_out6/1', 'autorouting', 'on');
add_line(caminho_sub, 'data_in5_buf/1', 'Mux5/2', 'autorouting', 'on');
add_line(caminho_sub, 'Logical5/1', 'Mux7/1', 'autorouting', 'on');
add_line(caminho_sub, 'Logical5/1', 'Mux6/1', 'autorouting', 'on');
add_line(caminho_sub, 'Logical5/1', 'Mux5/1', 'autorouting', 'on');
add_line(caminho_sub, 'Logical5/1', 'Mux4/1', 'autorouting', 'on');
add_line(caminho_sub, 'Logical5/1', 'Mux3/1', 'autorouting', 'on');
add_line(caminho_sub, 'Logical5/1', 'Mux2/1', 'autorouting', 'on');
add_line(caminho_sub, 'Logical5/1', 'Mux1/1', 'autorouting', 'on');
add_line(caminho_sub, 'Logical5/1', 'Mux/1', 'autorouting', 'on');
add_line(caminho_sub, 'Logical5/1', 'buf_sel_mux/1', 'autorouting', 'on');
add_line(caminho_sub, 'data_in4_buf/1', 'Mux4/2', 'autorouting', 'on');
add_line(caminho_sub, 'Gateway Out12/1', 'Real-Imag to Complex2/1', 'autorouting', 'on');

pause(2);

% --- Instanciar mem0_re_out ---
caminho_sub = [novo_modelo, '/OTFS_Tx/Mem_DT'];
blk = [caminho_sub, '/mem0_re_out'];
add_block('hdlBasic/Gateway Out', blk, 'Position', [3110, 485, 3140, 505]);
try set_param(blk, 'inherit_from_input', 'off'); catch; end
try set_param(blk, 'bool_to_boolean', 'off'); catch; end
try set_param(blk, 'hdl_port', 'off'); catch; end
try set_param(blk, 'rows', '1'); catch; end
try set_param(blk, 'columns', '1'); catch; end
try set_param(blk, 'UseAsDAC', 'off'); catch; end
try set_param(blk, 'DACChannel', '''1'''); catch; end
try set_param(blk, 'interface', 'None'); catch; end
try set_param(blk, 'automatic_assignment', 'on'); catch; end
try set_param(blk, 'address_offset', 'hex2dec(''00'')'); catch; end
try set_param(blk, 'intf_name', ''''''); catch; end
try set_param(blk, 'intf_description', ''''''); catch; end
try set_param(blk, 'timing_constraint', 'None'); catch; end
try set_param(blk, 'locs_specified', 'off'); catch; end
try set_param(blk, 'LOCs', '{}'); catch; end
try set_param(blk, 'io_standard', '{}'); catch; end
try set_param(blk, 'sginterface', ''); catch; end
try set_param(blk, 'XmcBlockStatus', '1'); catch; end
try set_param(blk, 'SD', '{''inherit_from_input''=>''Int'',''bool_to_boolean''=>''Int'',''hdl_port''=>''Int'',''rows''=>''Int'',''columns''=>''Int'',''UseAsDAC''=>''Int'',''DACChannel''=>''String'',''interface''=>''Int'',''automatic_assignment''=>''Int'',''address_offset''=>''Int'',''intf_name''=>''String'',''intf_description''=>''String'',''timing_constraint''=>''Int'',''locs_specified''=>''Int'',''LOCs''=>''StringVector'',''io_standard''=>''StringVector'',''sginterface''=>''String'',''xinports''=>''DoubleVector'',''xoutports''=>''DoubleVector'',''block_type''=>''String''}'); catch; end
try set_param(blk, 'maskContainerNames', 'group4'); catch; end
try set_param(blk, 'block_config', 'sysgen:gateway_out_config'); catch; end
try set_param(blk, 'block_width_w', '590'); catch; end
try set_param(blk, 'block_height_w', '620'); catch; end
try set_param(blk, 'block_width', '620'); catch; end
try set_param(blk, 'block_height', '750'); catch; end

% --- Instanciar mem2_rd_en ---
blk = [caminho_sub, '/mem2_rd_en'];
add_block('hdlBasic/Gateway Out', blk, 'Position', [1765, 390, 1785, 425]);
set_param(blk, 'Orientation', 'down');
try set_param(blk, 'inherit_from_input', 'off'); catch; end
try set_param(blk, 'bool_to_boolean', 'off'); catch; end
try set_param(blk, 'hdl_port', 'off'); catch; end
try set_param(blk, 'rows', '1'); catch; end
try set_param(blk, 'columns', '1'); catch; end
try set_param(blk, 'UseAsDAC', 'off'); catch; end
try set_param(blk, 'DACChannel', '''1'''); catch; end
try set_param(blk, 'interface', 'None'); catch; end
try set_param(blk, 'automatic_assignment', 'on'); catch; end
try set_param(blk, 'address_offset', 'hex2dec(''00'')'); catch; end
try set_param(blk, 'intf_name', ''''''); catch; end
try set_param(blk, 'intf_description', ''''''); catch; end
try set_param(blk, 'timing_constraint', 'None'); catch; end
try set_param(blk, 'locs_specified', 'off'); catch; end
try set_param(blk, 'LOCs', '{}'); catch; end
try set_param(blk, 'io_standard', '{}'); catch; end
try set_param(blk, 'sginterface', ''); catch; end
try set_param(blk, 'XmcBlockStatus', '1'); catch; end
try set_param(blk, 'SD', '{''inherit_from_input''=>''Int'',''bool_to_boolean''=>''Int'',''hdl_port''=>''Int'',''rows''=>''Int'',''columns''=>''Int'',''UseAsDAC''=>''Int'',''DACChannel''=>''String'',''interface''=>''Int'',''automatic_assignment''=>''Int'',''address_offset''=>''Int'',''intf_name''=>''String'',''intf_description''=>''String'',''timing_constraint''=>''Int'',''locs_specified''=>''Int'',''LOCs''=>''StringVector'',''io_standard''=>''StringVector'',''sginterface''=>''String'',''xinports''=>''DoubleVector'',''xoutports''=>''DoubleVector'',''block_type''=>''String''}'); catch; end
try set_param(blk, 'maskContainerNames', 'group4'); catch; end
try set_param(blk, 'block_config', 'sysgen:gateway_out_config'); catch; end
try set_param(blk, 'block_width_w', '590'); catch; end
try set_param(blk, 'block_height_w', '620'); catch; end
try set_param(blk, 'block_width', '620'); catch; end
try set_param(blk, 'block_height', '750'); catch; end

% --- Instanciar mem2_re_out ---
blk = [caminho_sub, '/mem2_re_out'];
add_block('hdlBasic/Gateway Out', blk, 'Position', [2220, 45, 2250, 65]);
try set_param(blk, 'inherit_from_input', 'off'); catch; end
try set_param(blk, 'bool_to_boolean', 'off'); catch; end
try set_param(blk, 'hdl_port', 'off'); catch; end
try set_param(blk, 'rows', '1'); catch; end
try set_param(blk, 'columns', '1'); catch; end
try set_param(blk, 'UseAsDAC', 'off'); catch; end
try set_param(blk, 'DACChannel', '''1'''); catch; end
try set_param(blk, 'interface', 'None'); catch; end
try set_param(blk, 'automatic_assignment', 'on'); catch; end
try set_param(blk, 'address_offset', 'hex2dec(''00'')'); catch; end
try set_param(blk, 'intf_name', ''''''); catch; end
try set_param(blk, 'intf_description', ''''''); catch; end
try set_param(blk, 'timing_constraint', 'None'); catch; end
try set_param(blk, 'locs_specified', 'off'); catch; end
try set_param(blk, 'LOCs', '{}'); catch; end
try set_param(blk, 'io_standard', '{}'); catch; end
try set_param(blk, 'sginterface', ''); catch; end
try set_param(blk, 'XmcBlockStatus', '1'); catch; end
try set_param(blk, 'SD', '{''inherit_from_input''=>''Int'',''bool_to_boolean''=>''Int'',''hdl_port''=>''Int'',''rows''=>''Int'',''columns''=>''Int'',''UseAsDAC''=>''Int'',''DACChannel''=>''String'',''interface''=>''Int'',''automatic_assignment''=>''Int'',''address_offset''=>''Int'',''intf_name''=>''String'',''intf_description''=>''String'',''timing_constraint''=>''Int'',''locs_specified''=>''Int'',''LOCs''=>''StringVector'',''io_standard''=>''StringVector'',''sginterface''=>''String'',''xinports''=>''DoubleVector'',''xoutports''=>''DoubleVector'',''block_type''=>''String''}'); catch; end
try set_param(blk, 'maskContainerNames', 'group4'); catch; end
try set_param(blk, 'block_config', 'sysgen:gateway_out_config'); catch; end
try set_param(blk, 'block_width_w', '590'); catch; end
try set_param(blk, 'block_height_w', '620'); catch; end
try set_param(blk, 'block_width', '620'); catch; end
try set_param(blk, 'block_height', '750'); catch; end

% --- Instanciar mem2_wr_en ---
blk = [caminho_sub, '/mem2_wr_en'];
add_block('hdlBasic/Gateway Out', blk, 'Position', [1815, -155, 1835, -95]);
set_param(blk, 'Orientation', 'up');
try set_param(blk, 'inherit_from_input', 'off'); catch; end
try set_param(blk, 'bool_to_boolean', 'off'); catch; end
try set_param(blk, 'hdl_port', 'off'); catch; end
try set_param(blk, 'rows', '1'); catch; end
try set_param(blk, 'columns', '1'); catch; end
try set_param(blk, 'UseAsDAC', 'off'); catch; end
try set_param(blk, 'DACChannel', '''1'''); catch; end
try set_param(blk, 'interface', 'None'); catch; end
try set_param(blk, 'automatic_assignment', 'on'); catch; end
try set_param(blk, 'address_offset', 'hex2dec(''00'')'); catch; end
try set_param(blk, 'intf_name', ''''''); catch; end
try set_param(blk, 'intf_description', ''''''); catch; end
try set_param(blk, 'timing_constraint', 'None'); catch; end
try set_param(blk, 'locs_specified', 'off'); catch; end
try set_param(blk, 'LOCs', '{}'); catch; end
try set_param(blk, 'io_standard', '{}'); catch; end
try set_param(blk, 'sginterface', ''); catch; end
try set_param(blk, 'XmcBlockStatus', '1'); catch; end
try set_param(blk, 'SD', '{''inherit_from_input''=>''Int'',''bool_to_boolean''=>''Int'',''hdl_port''=>''Int'',''rows''=>''Int'',''columns''=>''Int'',''UseAsDAC''=>''Int'',''DACChannel''=>''String'',''interface''=>''Int'',''automatic_assignment''=>''Int'',''address_offset''=>''Int'',''intf_name''=>''String'',''intf_description''=>''String'',''timing_constraint''=>''Int'',''locs_specified''=>''Int'',''LOCs''=>''StringVector'',''io_standard''=>''StringVector'',''sginterface''=>''String'',''xinports''=>''DoubleVector'',''xoutports''=>''DoubleVector'',''block_type''=>''String''}'); catch; end
try set_param(blk, 'maskContainerNames', 'group4'); catch; end
try set_param(blk, 'block_config', 'sysgen:gateway_out_config'); catch; end
try set_param(blk, 'block_width_w', '590'); catch; end
try set_param(blk, 'block_height_w', '620'); catch; end
try set_param(blk, 'block_width', '620'); catch; end
try set_param(blk, 'block_height', '750'); catch; end

% --- Instanciar mem_re_out ---
blk = [caminho_sub, '/mem_re_out'];
add_block('hdlBasic/Gateway Out', blk, 'Position', [1480, 55, 1510, 75]);
try set_param(blk, 'inherit_from_input', 'off'); catch; end
try set_param(blk, 'bool_to_boolean', 'off'); catch; end
try set_param(blk, 'hdl_port', 'off'); catch; end
try set_param(blk, 'rows', '1'); catch; end
try set_param(blk, 'columns', '1'); catch; end
try set_param(blk, 'UseAsDAC', 'off'); catch; end
try set_param(blk, 'DACChannel', '''1'''); catch; end
try set_param(blk, 'interface', 'None'); catch; end
try set_param(blk, 'automatic_assignment', 'on'); catch; end
try set_param(blk, 'address_offset', 'hex2dec(''00'')'); catch; end
try set_param(blk, 'intf_name', ''''''); catch; end
try set_param(blk, 'intf_description', ''''''); catch; end
try set_param(blk, 'timing_constraint', 'None'); catch; end
try set_param(blk, 'locs_specified', 'off'); catch; end
try set_param(blk, 'LOCs', '{}'); catch; end
try set_param(blk, 'io_standard', '{}'); catch; end
try set_param(blk, 'sginterface', ''); catch; end
try set_param(blk, 'XmcBlockStatus', '1'); catch; end
try set_param(blk, 'SD', '{''inherit_from_input''=>''Int'',''bool_to_boolean''=>''Int'',''hdl_port''=>''Int'',''rows''=>''Int'',''columns''=>''Int'',''UseAsDAC''=>''Int'',''DACChannel''=>''String'',''interface''=>''Int'',''automatic_assignment''=>''Int'',''address_offset''=>''Int'',''intf_name''=>''String'',''intf_description''=>''String'',''timing_constraint''=>''Int'',''locs_specified''=>''Int'',''LOCs''=>''StringVector'',''io_standard''=>''StringVector'',''sginterface''=>''String'',''xinports''=>''DoubleVector'',''xoutports''=>''DoubleVector'',''block_type''=>''String''}'); catch; end
try set_param(blk, 'maskContainerNames', 'group4'); catch; end
try set_param(blk, 'block_config', 'sysgen:gateway_out_config'); catch; end
try set_param(blk, 'block_width_w', '590'); catch; end
try set_param(blk, 'block_height_w', '620'); catch; end
try set_param(blk, 'block_width', '620'); catch; end
try set_param(blk, 'block_height', '750'); catch; end

% --- Instanciar memdt_rd_en ---
blk = [caminho_sub, '/memdt_rd_en'];
add_block('hdlBasic/Gateway Out', blk, 'Position', [982, 335, 1008, 370]);
set_param(blk, 'Orientation', 'down');
try set_param(blk, 'inherit_from_input', 'off'); catch; end
try set_param(blk, 'bool_to_boolean', 'off'); catch; end
try set_param(blk, 'hdl_port', 'off'); catch; end
try set_param(blk, 'rows', '1'); catch; end
try set_param(blk, 'columns', '1'); catch; end
try set_param(blk, 'UseAsDAC', 'off'); catch; end
try set_param(blk, 'DACChannel', '''1'''); catch; end
try set_param(blk, 'interface', 'None'); catch; end
try set_param(blk, 'automatic_assignment', 'on'); catch; end
try set_param(blk, 'address_offset', 'hex2dec(''00'')'); catch; end
try set_param(blk, 'intf_name', ''''''); catch; end
try set_param(blk, 'intf_description', ''''''); catch; end
try set_param(blk, 'timing_constraint', 'None'); catch; end
try set_param(blk, 'locs_specified', 'off'); catch; end
try set_param(blk, 'LOCs', '{}'); catch; end
try set_param(blk, 'io_standard', '{}'); catch; end
try set_param(blk, 'sginterface', ''); catch; end
try set_param(blk, 'XmcBlockStatus', '1'); catch; end
try set_param(blk, 'SD', '{''inherit_from_input''=>''Int'',''bool_to_boolean''=>''Int'',''hdl_port''=>''Int'',''rows''=>''Int'',''columns''=>''Int'',''UseAsDAC''=>''Int'',''DACChannel''=>''String'',''interface''=>''Int'',''automatic_assignment''=>''Int'',''address_offset''=>''Int'',''intf_name''=>''String'',''intf_description''=>''String'',''timing_constraint''=>''Int'',''locs_specified''=>''Int'',''LOCs''=>''StringVector'',''io_standard''=>''StringVector'',''sginterface''=>''String'',''xinports''=>''DoubleVector'',''xoutports''=>''DoubleVector'',''block_type''=>''String''}'); catch; end
try set_param(blk, 'maskContainerNames', 'group4'); catch; end
try set_param(blk, 'block_config', 'sysgen:gateway_out_config'); catch; end
try set_param(blk, 'block_width_w', '590'); catch; end
try set_param(blk, 'block_height_w', '620'); catch; end
try set_param(blk, 'block_width', '620'); catch; end
try set_param(blk, 'block_height', '750'); catch; end

% --- Instanciar memdt_wr_en ---
blk = [caminho_sub, '/memdt_wr_en'];
add_block('hdlBasic/Gateway Out', blk, 'Position', [560, 225, 580, 265]);
set_param(blk, 'Orientation', 'down');
try set_param(blk, 'inherit_from_input', 'off'); catch; end
try set_param(blk, 'bool_to_boolean', 'off'); catch; end
try set_param(blk, 'hdl_port', 'off'); catch; end
try set_param(blk, 'rows', '1'); catch; end
try set_param(blk, 'columns', '1'); catch; end
try set_param(blk, 'UseAsDAC', 'off'); catch; end
try set_param(blk, 'DACChannel', '''1'''); catch; end
try set_param(blk, 'interface', 'None'); catch; end
try set_param(blk, 'automatic_assignment', 'on'); catch; end
try set_param(blk, 'address_offset', 'hex2dec(''00'')'); catch; end
try set_param(blk, 'intf_name', ''''''); catch; end
try set_param(blk, 'intf_description', ''''''); catch; end
try set_param(blk, 'timing_constraint', 'None'); catch; end
try set_param(blk, 'locs_specified', 'off'); catch; end
try set_param(blk, 'LOCs', '{}'); catch; end
try set_param(blk, 'io_standard', '{}'); catch; end
try set_param(blk, 'sginterface', ''); catch; end
try set_param(blk, 'XmcBlockStatus', '1'); catch; end
try set_param(blk, 'SD', '{''inherit_from_input''=>''Int'',''bool_to_boolean''=>''Int'',''hdl_port''=>''Int'',''rows''=>''Int'',''columns''=>''Int'',''UseAsDAC''=>''Int'',''DACChannel''=>''String'',''interface''=>''Int'',''automatic_assignment''=>''Int'',''address_offset''=>''Int'',''intf_name''=>''String'',''intf_description''=>''String'',''timing_constraint''=>''Int'',''locs_specified''=>''Int'',''LOCs''=>''StringVector'',''io_standard''=>''StringVector'',''sginterface''=>''String'',''xinports''=>''DoubleVector'',''xoutports''=>''DoubleVector'',''block_type''=>''String''}'); catch; end
try set_param(blk, 'maskContainerNames', 'group4'); catch; end
try set_param(blk, 'block_config', 'sysgen:gateway_out_config'); catch; end
try set_param(blk, 'block_width_w', '590'); catch; end
try set_param(blk, 'block_height_w', '620'); catch; end
try set_param(blk, 'block_width', '620'); catch; end
try set_param(blk, 'block_height', '750'); catch; end

% --- Instanciar data_out7 ---
blk = [caminho_sub, '/data_out7'];
add_block('built-in/Outport', blk, 'Position', [2870, 13, 2900, 27]);
set_param(blk, 'Port', '1');

% --- Instanciar data_out6 ---
blk = [caminho_sub, '/data_out6'];
add_block('built-in/Outport', blk, 'Position', [2870, 78, 2900, 92]);
set_param(blk, 'Port', '2');

% --- Instanciar data_out5 ---
blk = [caminho_sub, '/data_out5'];
add_block('built-in/Outport', blk, 'Position', [2870, 143, 2900, 157]);
set_param(blk, 'Port', '3');

% --- Instanciar data_out4 ---
blk = [caminho_sub, '/data_out4'];
add_block('built-in/Outport', blk, 'Position', [2870, 208, 2900, 222]);
set_param(blk, 'Port', '4');

% --- Instanciar data_out3 ---
blk = [caminho_sub, '/data_out3'];
add_block('built-in/Outport', blk, 'Position', [2870, 273, 2900, 287]);
set_param(blk, 'Port', '5');

% --- Instanciar data_out2 ---
blk = [caminho_sub, '/data_out2'];
add_block('built-in/Outport', blk, 'Position', [2870, 338, 2900, 352]);
set_param(blk, 'Port', '6');

% --- Instanciar data_out1 ---
blk = [caminho_sub, '/data_out1'];
add_block('built-in/Outport', blk, 'Position', [2870, 403, 2900, 417]);
set_param(blk, 'Port', '7');

% --- Instanciar data_out0 ---
blk = [caminho_sub, '/data_out0'];
add_block('built-in/Outport', blk, 'Position', [2870, 468, 2900, 482]);
set_param(blk, 'Port', '8');

 


 % lines
add_line(caminho_sub, 'addr_rd/1', 'BRAM2_1/4', 'autorouting', 'on');
add_line(caminho_sub, 'addr_rd/1', 'BRAM2_2/4', 'autorouting', 'on');
add_line(caminho_sub, 'addr_rd/1', 'BRAM2_3/4', 'autorouting', 'on');
add_line(caminho_sub, 'addr_rd/1', 'BRAM2_4/4', 'autorouting', 'on');
add_line(caminho_sub, 'addr_rd/1', 'BRAM2_5/4', 'autorouting', 'on');
add_line(caminho_sub, 'addr_rd/1', 'BRAM2_6/4', 'autorouting', 'on');
add_line(caminho_sub, 'addr_rd/1', 'BRAM2_7/4', 'autorouting', 'on');
add_line(caminho_sub, 'addr_rd/1', 'BRAM2_8/4', 'autorouting', 'on');
add_line(caminho_sub, 'addr_rd/1', 'BRAM2_2_Buffering/4', 'autorouting', 'on');
add_line(caminho_sub, 'addr_rd/1', 'BRAM2_2_Buffering1/4', 'autorouting', 'on');
add_line(caminho_sub, 'addr_rd/1', 'BRAM2_2_Buffering2/4', 'autorouting', 'on');
add_line(caminho_sub, 'addr_rd/1', 'BRAM2_2_Buffering3/4', 'autorouting', 'on');
add_line(caminho_sub, 'addr_rd/1', 'BRAM2_2_Buffering4/4', 'autorouting', 'on');
add_line(caminho_sub, 'addr_rd/1', 'BRAM2_2_Buffering5/4', 'autorouting', 'on');
add_line(caminho_sub, 'addr_rd/1', 'BRAM2_2_Buffering6/4', 'autorouting', 'on');
add_line(caminho_sub, 'addr_rd/1', 'BRAM2_2_Buffering7/4', 'autorouting', 'on');
add_line(caminho_sub, 'reset/1', 'BRAM2_2_Buffering/8', 'autorouting', 'on');
add_line(caminho_sub, 'reset/1', 'BRAM2_2_Buffering1/7', 'autorouting', 'on');
add_line(caminho_sub, 'reset/1', 'BRAM2_2_Buffering1/8', 'autorouting', 'on');
add_line(caminho_sub, 'reset/1', 'BRAM2_2_Buffering2/7', 'autorouting', 'on');
add_line(caminho_sub, 'reset/1', 'BRAM2_2_Buffering2/8', 'autorouting', 'on');
add_line(caminho_sub, 'reset/1', 'BRAM2_2_Buffering3/7', 'autorouting', 'on');
add_line(caminho_sub, 'reset/1', 'BRAM2_2_Buffering3/8', 'autorouting', 'on');
add_line(caminho_sub, 'reset/1', 'BRAM2_2_Buffering4/7', 'autorouting', 'on');
add_line(caminho_sub, 'reset/1', 'BRAM2_2_Buffering4/8', 'autorouting', 'on');
add_line(caminho_sub, 'reset/1', 'BRAM2_2_Buffering5/7', 'autorouting', 'on');
add_line(caminho_sub, 'reset/1', 'BRAM2_2_Buffering5/8', 'autorouting', 'on');
add_line(caminho_sub, 'reset/1', 'BRAM2_2_Buffering6/7', 'autorouting', 'on');
add_line(caminho_sub, 'reset/1', 'BRAM2_2_Buffering6/8', 'autorouting', 'on');
add_line(caminho_sub, 'reset/1', 'BRAM2_2_Buffering7/7', 'autorouting', 'on');
add_line(caminho_sub, 'reset/1', 'BRAM2_2_Buffering7/8', 'autorouting', 'on');
add_line(caminho_sub, 'reset/1', 'BRAM2_2_Buffering/7', 'autorouting', 'on');
add_line(caminho_sub, 'reset/1', 'BRAM2_2/8', 'autorouting', 'on');
add_line(caminho_sub, 'reset/1', 'BRAM2_3/7', 'autorouting', 'on');
add_line(caminho_sub, 'reset/1', 'BRAM2_4/8', 'autorouting', 'on');
add_line(caminho_sub, 'reset/1', 'BRAM2_5/7', 'autorouting', 'on');
add_line(caminho_sub, 'reset/1', 'BRAM2_5/8', 'autorouting', 'on');
add_line(caminho_sub, 'reset/1', 'BRAM2_6/8', 'autorouting', 'on');
add_line(caminho_sub, 'reset/1', 'BRAM2_7/7', 'autorouting', 'on');
add_line(caminho_sub, 'reset/1', 'BRAM2_7/8', 'autorouting', 'on');
add_line(caminho_sub, 'reset/1', 'BRAM2_8/7', 'autorouting', 'on');
add_line(caminho_sub, 'reset/1', 'BRAM2_8/8', 'autorouting', 'on');
add_line(caminho_sub, 'reset/1', 'BRAM2_6/7', 'autorouting', 'on');
add_line(caminho_sub, 'reset/1', 'BRAM2_4/7', 'autorouting', 'on');
add_line(caminho_sub, 'reset/1', 'BRAM2_3/8', 'autorouting', 'on');
add_line(caminho_sub, 'reset/1', 'BRAM2_2/7', 'autorouting', 'on');
add_line(caminho_sub, 'reset/1', 'BRAM2_1/8', 'autorouting', 'on');
add_line(caminho_sub, 'reset/1', 'BRAM2_1/7', 'autorouting', 'on');
add_line(caminho_sub, 'Logical3/1', 'memdt_rd_en/1', 'autorouting', 'on');
add_line(caminho_sub, 'Logical3/1', 'BRAM2_3/9', 'autorouting', 'on');
add_line(caminho_sub, 'Logical3/1', 'BRAM2_6/9', 'autorouting', 'on');
add_line(caminho_sub, 'Logical3/1', 'BRAM2_7/9', 'autorouting', 'on');
add_line(caminho_sub, 'Logical3/1', 'BRAM2_8/9', 'autorouting', 'on');
add_line(caminho_sub, 'Logical3/1', 'BRAM2_5/9', 'autorouting', 'on');
add_line(caminho_sub, 'Logical3/1', 'BRAM2_4/9', 'autorouting', 'on');
add_line(caminho_sub, 'Logical3/1', 'BRAM2_2/9', 'autorouting', 'on');
add_line(caminho_sub, 'Logical3/1', 'BRAM2_1/9', 'autorouting', 'on');
add_line(caminho_sub, 'Slice_Real2/1', 'Reinterpret5/1', 'autorouting', 'on');
add_line(caminho_sub, 'Gateway Out10/1', 'Real-Imag to Complex2/2', 'autorouting', 'on');
add_line(caminho_sub, 'Reinterpret5/1', 'mem0_re_out/1', 'autorouting', 'on');
add_line(caminho_sub, 'Reinterpret6/1', 'Gateway Out10/1', 'autorouting', 'on');
add_line(caminho_sub, 'mem0_re_out/1', 'Real-Imag to Complex2/1', 'autorouting', 'on');
add_line(caminho_sub, 'Slice_Imag2/1', 'Reinterpret6/1', 'autorouting', 'on');
add_line(caminho_sub, 'buf_rd_out/8', 'data_out0/1', 'autorouting', 'on');
add_line(caminho_sub, 'buf_rd_out/8', 'Slice_Real2/1', 'autorouting', 'on');
add_line(caminho_sub, 'buf_rd_out/8', 'Slice_Imag2/1', 'autorouting', 'on');
add_line(caminho_sub, 'bank_rd_sel/1', 'Logical6/2', 'autorouting', 'on');
add_line(caminho_sub, 'bank_rd_sel/1', 'buf_rd_out/1', 'autorouting', 'on');
add_line(caminho_sub, 'bank_rd_sel/1', 'Logical4/2', 'autorouting', 'on');
add_line(caminho_sub, 'bank_rd_sel/1', 'Logical6/1', 'autorouting', 'on');
add_line(caminho_sub, 'bank_rd_sel/1', 'Gateway Out8/1', 'autorouting', 'on');
add_line(caminho_sub, 'BRAM2_7/2', 'buf_rd_out/8', 'autorouting', 'on');
add_line(caminho_sub, 'BRAM2_2_Buffering7/2', 'buf_rd_out/17', 'autorouting', 'on');
add_line(caminho_sub, 'BRAM2_2_Buffering5/2', 'buf_rd_out/15', 'autorouting', 'on');
add_line(caminho_sub, 'BRAM2_6/2', 'buf_rd_out/7', 'autorouting', 'on');
add_line(caminho_sub, 'BRAM2_2_Buffering4/2', 'buf_rd_out/14', 'autorouting', 'on');
add_line(caminho_sub, 'BRAM2_5/2', 'buf_rd_out/6', 'autorouting', 'on');
add_line(caminho_sub, 'BRAM2_4/2', 'buf_rd_out/5', 'autorouting', 'on');
add_line(caminho_sub, 'BRAM2_2_Buffering2/2', 'buf_rd_out/12', 'autorouting', 'on');
add_line(caminho_sub, 'BRAM2_2_Buffering1/2', 'buf_rd_out/11', 'autorouting', 'on');
add_line(caminho_sub, 'buf_rd_out/7', 'data_out1/1', 'autorouting', 'on');
add_line(caminho_sub, 'buf_rd_out/6', 'data_out2/1', 'autorouting', 'on');
add_line(caminho_sub, 'buf_rd_out/5', 'data_out3/1', 'autorouting', 'on');
add_line(caminho_sub, 'buf_rd_out/4', 'data_out4/1', 'autorouting', 'on');
add_line(caminho_sub, 'buf_rd_out/3', 'data_out5/1', 'autorouting', 'on');
add_line(caminho_sub, 'buf_rd_out/2', 'data_out6/1', 'autorouting', 'on');
add_line(caminho_sub, 'buf_rd_out/1', 'data_out7/1', 'autorouting', 'on');
add_line(caminho_sub, 'bank_wr_sel/1', 'Logical2/1', 'autorouting', 'on');
add_line(caminho_sub, 'bank_wr_sel/1', 'Logical1/2', 'autorouting', 'on');
add_line(caminho_sub, 'bank_wr_sel/1', 'Logical2/2', 'autorouting', 'on');
add_line(caminho_sub, 'Logical2/1', 'Logical/2', 'autorouting', 'on');
add_line(caminho_sub, 'global_wr_en/1', 'Logical/1', 'autorouting', 'on');
add_line(caminho_sub, 'global_wr_en/1', 'Logical1/1', 'autorouting', 'on');
add_line(caminho_sub, 'Logical6/1', 'Logical3/2', 'autorouting', 'on');
add_line(caminho_sub, 'Logical4/1', 'mem2_rd_en/1', 'autorouting', 'on');
add_line(caminho_sub, 'Logical4/1', 'BRAM2_2_Buffering6/9', 'autorouting', 'on');
add_line(caminho_sub, 'Logical4/1', 'BRAM2_2_Buffering7/9', 'autorouting', 'on');
add_line(caminho_sub, 'Logical4/1', 'BRAM2_2_Buffering5/9', 'autorouting', 'on');
add_line(caminho_sub, 'Logical4/1', 'BRAM2_2_Buffering4/9', 'autorouting', 'on');
add_line(caminho_sub, 'Logical4/1', 'BRAM2_2_Buffering3/9', 'autorouting', 'on');
add_line(caminho_sub, 'Logical4/1', 'BRAM2_2_Buffering2/9', 'autorouting', 'on');
add_line(caminho_sub, 'Logical4/1', 'BRAM2_2_Buffering1/9', 'autorouting', 'on');
add_line(caminho_sub, 'Logical4/1', 'BRAM2_2_Buffering/9', 'autorouting', 'on');
add_line(caminho_sub, 'global_rd_en/1', 'Logical3/1', 'autorouting', 'on');
add_line(caminho_sub, 'global_rd_en/1', 'Logical4/1', 'autorouting', 'on');
add_line(caminho_sub, 'Logical1/1', 'BRAM2_2_Buffering/3', 'autorouting', 'on');
add_line(caminho_sub, 'Logical1/1', 'BRAM2_2_Buffering1/3', 'autorouting', 'on');
add_line(caminho_sub, 'Logical1/1', 'BRAM2_2_Buffering2/3', 'autorouting', 'on');
add_line(caminho_sub, 'Logical1/1', 'BRAM2_2_Buffering3/3', 'autorouting', 'on');
add_line(caminho_sub, 'Logical1/1', 'BRAM2_2_Buffering4/3', 'autorouting', 'on');
add_line(caminho_sub, 'Logical1/1', 'BRAM2_2_Buffering5/3', 'autorouting', 'on');
add_line(caminho_sub, 'Logical1/1', 'BRAM2_2_Buffering6/3', 'autorouting', 'on');
add_line(caminho_sub, 'Logical1/1', 'BRAM2_2_Buffering7/3', 'autorouting', 'on');
add_line(caminho_sub, 'Logical1/1', 'mem2_wr_en/1', 'autorouting', 'on');
add_line(caminho_sub, 'Logical/1', 'BRAM2_2/3', 'autorouting', 'on');
add_line(caminho_sub, 'Logical/1', 'BRAM2_3/3', 'autorouting', 'on');
add_line(caminho_sub, 'Logical/1', 'BRAM2_4/3', 'autorouting', 'on');
add_line(caminho_sub, 'Logical/1', 'BRAM2_5/3', 'autorouting', 'on');
add_line(caminho_sub, 'Logical/1', 'BRAM2_6/3', 'autorouting', 'on');
add_line(caminho_sub, 'Logical/1', 'BRAM2_7/3', 'autorouting', 'on');
add_line(caminho_sub, 'Logical/1', 'BRAM2_8/3', 'autorouting', 'on');
add_line(caminho_sub, 'Logical/1', 'BRAM2_1/3', 'autorouting', 'on');
add_line(caminho_sub, 'Logical/1', 'memdt_wr_en/1', 'autorouting', 'on');
add_line(caminho_sub, 'Reinterpret4/1', 'Gateway Out1/1', 'autorouting', 'on');
add_line(caminho_sub, 'Slice_Imag1/1', 'Reinterpret4/1', 'autorouting', 'on');
add_line(caminho_sub, 'BRAM2_2_Buffering6/2', 'buf_rd_out/16', 'autorouting', 'on');
add_line(caminho_sub, 'BRAM2_3/2', 'buf_rd_out/4', 'autorouting', 'on');
add_line(caminho_sub, 'Slice_Real/1', 'Reinterpret2/1', 'autorouting', 'on');
add_line(caminho_sub, 'data_in0/1', 'BRAM2_1/2', 'autorouting', 'on');
add_line(caminho_sub, 'data_in0/1', 'BRAM2_2_Buffering/2', 'autorouting', 'on');
add_line(caminho_sub, 'Slice_Imag/1', 'Reinterpret3/1', 'autorouting', 'on');
add_line(caminho_sub, 'Reinterpret3/1', 'Gateway Out5/1', 'autorouting', 'on');
add_line(caminho_sub, 'mem_re_out/1', 'Real-Imag to Complex/1', 'autorouting', 'on');
add_line(caminho_sub, 'mem2_re_out/1', 'Real-Imag to Complex1/1', 'autorouting', 'on');
add_line(caminho_sub, 'Reinterpret2/1', 'mem_re_out/1', 'autorouting', 'on');
add_line(caminho_sub, 'data_in3/1', 'BRAM2_2_Buffering3/2', 'autorouting', 'on');
add_line(caminho_sub, 'data_in3/1', 'BRAM2_4/2', 'autorouting', 'on');
add_line(caminho_sub, 'Reinterpret1/1', 'mem2_re_out/1', 'autorouting', 'on');
add_line(caminho_sub, 'dinb/1', 'BRAM2_1/5', 'autorouting', 'on');
add_line(caminho_sub, 'dinb/1', 'BRAM2_2_Buffering1/5', 'autorouting', 'on');
add_line(caminho_sub, 'dinb/1', 'BRAM2_2_Buffering2/5', 'autorouting', 'on');
add_line(caminho_sub, 'dinb/1', 'BRAM2_2_Buffering3/5', 'autorouting', 'on');
add_line(caminho_sub, 'dinb/1', 'BRAM2_2_Buffering4/5', 'autorouting', 'on');
add_line(caminho_sub, 'dinb/1', 'BRAM2_2_Buffering5/5', 'autorouting', 'on');
add_line(caminho_sub, 'dinb/1', 'BRAM2_2_Buffering6/5', 'autorouting', 'on');
add_line(caminho_sub, 'dinb/1', 'BRAM2_2_Buffering7/5', 'autorouting', 'on');
add_line(caminho_sub, 'dinb/1', 'BRAM2_2_Buffering/5', 'autorouting', 'on');
add_line(caminho_sub, 'dinb/1', 'BRAM2_2/5', 'autorouting', 'on');
add_line(caminho_sub, 'dinb/1', 'BRAM2_3/5', 'autorouting', 'on');
add_line(caminho_sub, 'dinb/1', 'BRAM2_4/5', 'autorouting', 'on');
add_line(caminho_sub, 'dinb/1', 'BRAM2_5/5', 'autorouting', 'on');
add_line(caminho_sub, 'dinb/1', 'BRAM2_6/5', 'autorouting', 'on');
add_line(caminho_sub, 'dinb/1', 'BRAM2_7/5', 'autorouting', 'on');
add_line(caminho_sub, 'dinb/1', 'BRAM2_8/5', 'autorouting', 'on');
add_line(caminho_sub, 'BRAM2_2/2', 'buf_rd_out/3', 'autorouting', 'on');
add_line(caminho_sub, 'Gateway Out1/1', 'Real-Imag to Complex1/2', 'autorouting', 'on');
add_line(caminho_sub, 'BRAM2_2_Buffering/2', 'buf_rd_out/10', 'autorouting', 'on');
add_line(caminho_sub, 'BRAM2_2_Buffering/2', 'Slice_Imag1/1', 'autorouting', 'on');
add_line(caminho_sub, 'BRAM2_2_Buffering/2', 'Slice_Real1/1', 'autorouting', 'on');
add_line(caminho_sub, 'addra/1', 'BRAM2_1/1', 'autorouting', 'on');
add_line(caminho_sub, 'addra/1', 'BRAM2_2/1', 'autorouting', 'on');
add_line(caminho_sub, 'addra/1', 'BRAM2_3/1', 'autorouting', 'on');
add_line(caminho_sub, 'addra/1', 'BRAM2_4/1', 'autorouting', 'on');
add_line(caminho_sub, 'addra/1', 'BRAM2_5/1', 'autorouting', 'on');
add_line(caminho_sub, 'addra/1', 'BRAM2_6/1', 'autorouting', 'on');
add_line(caminho_sub, 'addra/1', 'BRAM2_7/1', 'autorouting', 'on');
add_line(caminho_sub, 'addra/1', 'BRAM2_8/1', 'autorouting', 'on');
add_line(caminho_sub, 'addra/1', 'BRAM2_2_Buffering/1', 'autorouting', 'on');
add_line(caminho_sub, 'addra/1', 'BRAM2_2_Buffering1/1', 'autorouting', 'on');
add_line(caminho_sub, 'addra/1', 'BRAM2_2_Buffering2/1', 'autorouting', 'on');
add_line(caminho_sub, 'addra/1', 'BRAM2_2_Buffering3/1', 'autorouting', 'on');
add_line(caminho_sub, 'addra/1', 'BRAM2_2_Buffering4/1', 'autorouting', 'on');
add_line(caminho_sub, 'addra/1', 'BRAM2_2_Buffering5/1', 'autorouting', 'on');
add_line(caminho_sub, 'addra/1', 'BRAM2_2_Buffering6/1', 'autorouting', 'on');
add_line(caminho_sub, 'addra/1', 'BRAM2_2_Buffering7/1', 'autorouting', 'on');
add_line(caminho_sub, 'data_in5/1', 'BRAM2_6/2', 'autorouting', 'on');
add_line(caminho_sub, 'data_in5/1', 'BRAM2_2_Buffering5/2', 'autorouting', 'on');
add_line(caminho_sub, 'BRAM2_8/2', 'buf_rd_out/9', 'autorouting', 'on');
add_line(caminho_sub, 'web_in/1', 'BRAM2_4/6', 'autorouting', 'on');
add_line(caminho_sub, 'web_in/1', 'BRAM2_5/6', 'autorouting', 'on');
add_line(caminho_sub, 'web_in/1', 'BRAM2_6/6', 'autorouting', 'on');
add_line(caminho_sub, 'web_in/1', 'BRAM2_7/6', 'autorouting', 'on');
add_line(caminho_sub, 'web_in/1', 'BRAM2_8/6', 'autorouting', 'on');
add_line(caminho_sub, 'web_in/1', 'BRAM2_2/6', 'autorouting', 'on');
add_line(caminho_sub, 'web_in/1', 'BRAM2_3/6', 'autorouting', 'on');
add_line(caminho_sub, 'web_in/1', 'BRAM2_1/6', 'autorouting', 'on');
add_line(caminho_sub, 'web_in/1', 'BRAM2_2_Buffering/6', 'autorouting', 'on');
add_line(caminho_sub, 'web_in/1', 'BRAM2_2_Buffering1/6', 'autorouting', 'on');
add_line(caminho_sub, 'web_in/1', 'BRAM2_2_Buffering2/6', 'autorouting', 'on');
add_line(caminho_sub, 'web_in/1', 'BRAM2_2_Buffering3/6', 'autorouting', 'on');
add_line(caminho_sub, 'web_in/1', 'BRAM2_2_Buffering4/6', 'autorouting', 'on');
add_line(caminho_sub, 'web_in/1', 'BRAM2_2_Buffering5/6', 'autorouting', 'on');
add_line(caminho_sub, 'web_in/1', 'BRAM2_2_Buffering6/6', 'autorouting', 'on');
add_line(caminho_sub, 'web_in/1', 'BRAM2_2_Buffering7/6', 'autorouting', 'on');
add_line(caminho_sub, 'BRAM2_1/2', 'Slice_Imag/1', 'autorouting', 'on');
add_line(caminho_sub, 'BRAM2_1/2', 'Slice_Real/1', 'autorouting', 'on');
add_line(caminho_sub, 'BRAM2_1/2', 'buf_rd_out/2', 'autorouting', 'on');
add_line(caminho_sub, 'Slice_Real1/1', 'Reinterpret1/1', 'autorouting', 'on');
add_line(caminho_sub, 'data_in2/1', 'BRAM2_3/2', 'autorouting', 'on');
add_line(caminho_sub, 'data_in2/1', 'BRAM2_2_Buffering2/2', 'autorouting', 'on');
add_line(caminho_sub, 'data_in7/1', 'BRAM2_2_Buffering7/2', 'autorouting', 'on');
add_line(caminho_sub, 'data_in7/1', 'BRAM2_8/2', 'autorouting', 'on');
add_line(caminho_sub, 'Gateway Out5/1', 'Real-Imag to Complex/2', 'autorouting', 'on');
add_line(caminho_sub, 'data_in1/1', 'BRAM2_2/2', 'autorouting', 'on');
add_line(caminho_sub, 'data_in1/1', 'BRAM2_2_Buffering1/2', 'autorouting', 'on');
add_line(caminho_sub, 'data_in6/1', 'BRAM2_2_Buffering6/2', 'autorouting', 'on');
add_line(caminho_sub, 'data_in6/1', 'BRAM2_7/2', 'autorouting', 'on');
add_line(caminho_sub, 'BRAM2_2_Buffering3/2', 'buf_rd_out/13', 'autorouting', 'on');
add_line(caminho_sub, 'data_in4/1', 'BRAM2_2_Buffering4/2', 'autorouting', 'on');
add_line(caminho_sub, 'data_in4/1', 'BRAM2_5/2', 'autorouting', 'on');

pause(2);

% DT Read
caminho_sub = [novo_modelo, '/OTFS_Tx/DT_rd'];
set_param(caminho_sub, 'BackgroundColor', 'orange');

% --- Instanciar m_ready ---
blk = [caminho_sub, '/m_ready'];
add_block('built-in/Inport', blk, 'Position', [-515, 553, -485, 567]);
set_param(blk, 'Port', '1');

% --- Instanciar reset ---
blk = [caminho_sub, '/reset'];
add_block('built-in/Inport', blk, 'Position', [-155, 458, -125, 472]);
set_param(blk, 'Port', '2');

% --- Instanciar data_in0 ---
blk = [caminho_sub, '/data_in0'];
add_block('built-in/Inport', blk, 'Position', [-695, 443, -665, 457]);
set_param(blk, 'Port', '3');

% --- Instanciar data_in1 ---
blk = [caminho_sub, '/data_in1'];
add_block('built-in/Inport', blk, 'Position', [-695, 473, -665, 487]);
set_param(blk, 'Port', '4');

% --- Instanciar data_in2 ---
blk = [caminho_sub, '/data_in2'];
add_block('built-in/Inport', blk, 'Position', [-695, 503, -665, 517]);
set_param(blk, 'Port', '5');

% --- Instanciar data_in3 ---
blk = [caminho_sub, '/data_in3'];
add_block('built-in/Inport', blk, 'Position', [-695, 533, -665, 547]);
set_param(blk, 'Port', '6');

% --- Instanciar data_in4 ---
blk = [caminho_sub, '/data_in4'];
add_block('built-in/Inport', blk, 'Position', [-695, 563, -665, 577]);
set_param(blk, 'Port', '7');

% --- Instanciar data_in5 ---
blk = [caminho_sub, '/data_in5'];
add_block('built-in/Inport', blk, 'Position', [-695, 593, -665, 607]);
set_param(blk, 'Port', '8');

% --- Instanciar data_in6 ---
blk = [caminho_sub, '/data_in6'];
add_block('built-in/Inport', blk, 'Position', [-695, 623, -665, 637]);
set_param(blk, 'Port', '9');

% --- Instanciar data_in7 ---
blk = [caminho_sub, '/data_in7'];
add_block('built-in/Inport', blk, 'Position', [-695, 653, -665, 667]);
set_param(blk, 'Port', '10');

% --- Instanciar can_read ---
blk = [caminho_sub, '/can_read'];
add_block('built-in/Inport', blk, 'Position', [-515, 518, -485, 532]);
set_param(blk, 'Port', '11');

limite_max_cnst = evalin('base', '((M+padLen)*N)/8 -1');
bits_cnst = max(1, ceil(log2(limite_max_cnst)));
str_cnst = num2str(bits_cnst);

% --- Instanciar Addr_Read_BRAM1 ---
blk = [caminho_sub, '/Addr_Read_BRAM1'];
add_block('hdlBasic/Counter', blk, 'Position', [50, 268, 95, 317]);
try set_param(blk, 'cnt_type', 'Count limited'); catch; end
try set_param(blk, 'cnt_to', '((M+padLen)*N)/8 -1'); catch; end
try set_param(blk, 'operation', 'Up'); catch; end
try set_param(blk, 'start_count', '0'); catch; end
try set_param(blk, 'cnt_by_val', '1'); catch; end
try set_param(blk, 'arith_type', 'Unsigned'); catch; end
try set_param(blk, 'bin_pt', '0'); catch; end
try set_param(blk, 'n_bits', str_cnst); catch; end
try set_param(blk, 'load_pin', 'off'); catch; end
try set_param(blk, 'rst', 'on'); catch; end
try set_param(blk, 'en', 'on'); catch; end
try set_param(blk, 'explicit_period', 'Explicit'); catch; end
try set_param(blk, 'period', 'T_sim'); catch; end
try set_param(blk, 'use_behavioral_HDL', 'off'); catch; end
try set_param(blk, 'implementation', 'Fabric'); catch; end
try set_param(blk, 'use_rpm', ''); catch; end
try set_param(blk, 'xlcconfig', ''); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Counter_config'); catch; end
try set_param(blk, 'block_width', '531'); catch; end
try set_param(blk, 'block_height', '1023'); catch; end

% --- Instanciar Addr_Read_BRAM3 ---
blk = [caminho_sub, '/Addr_Read_BRAM3'];
add_block('hdlBasic/Counter', blk, 'Position', [35, 508, 80, 557]);
try set_param(blk, 'cnt_type', 'Count limited'); catch; end
try set_param(blk, 'cnt_to', '(M*N/8)-1','bin_pt', '0','n_bits', str_bits); catch; end
try set_param(blk, 'operation', 'Up'); catch; end
try set_param(blk, 'start_count', '0'); catch; end
try set_param(blk, 'cnt_by_val', '1'); catch; end
try set_param(blk, 'arith_type', 'Unsigned'); catch; end
% try set_param(blk, 'bin_pt', '0'); catch; end
% try set_param(blk, 'n_bits', str_bits); catch; end
try set_param(blk, 'load_pin', 'off'); catch; end
try set_param(blk, 'rst', 'on'); catch; end
try set_param(blk, 'en', 'on'); catch; end
try set_param(blk, 'explicit_period', 'Explicit'); catch; end
try set_param(blk, 'period', 'T_sim'); catch; end
try set_param(blk, 'use_behavioral_HDL', 'off'); catch; end
try set_param(blk, 'implementation', 'Fabric'); catch; end
try set_param(blk, 'use_rpm', ''); catch; end
try set_param(blk, 'xlcconfig', ''); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Counter_config'); catch; end
try set_param(blk, 'block_width', '531'); catch; end
try set_param(blk, 'block_height', '1023'); catch; end


% --- Instanciar Constant1 ---
blk = [caminho_sub, '/Constant1'];
add_block('hdlBasic/Constant', blk, 'Position', [165, 129, 200, 151]);
set_param(blk, 'Orientation', 'left');
try set_param(blk, 'const', '((M+padLen)*N)/8 -1'); catch; end
try set_param(blk, 'gui_display_data_type', 'Fixed-point'); catch; end
try set_param(blk, 'arith_type', 'Unsigned'); catch; end
try set_param(blk, 'bin_pt', '0'); catch; end
try set_param(blk, 'n_bits', str_cnst); catch; end
try set_param(blk, 'explicit_period', 'on'); catch; end
try set_param(blk, 'period', 'T_sim'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Constant_config'); catch; end

% --- Instanciar Constant15 ---
blk = [caminho_sub, '/Constant15'];
add_block('hdlBasic/Constant', blk, 'Position', [150, 369, 185, 391]);
set_param(blk, 'Orientation', 'left');
try set_param(blk, 'const', '(M*N/8)-1'); catch; end
try set_param(blk, 'gui_display_data_type', 'Fixed-point'); catch; end
try set_param(blk, 'arith_type', 'Unsigned'); catch; end
try set_param(blk, 'bin_pt', '0'); catch; end
try set_param(blk, 'n_bits', str_bits); catch; end
try set_param(blk, 'explicit_period', 'on'); catch; end
try set_param(blk, 'period', 'T_sim'); catch; end
try set_param(blk, 'XmcBlockStatus', '1'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Constant_config'); catch; end

% --- Instanciar Delay1 ---
blk = [caminho_sub, '/Delay1'];
add_block('hdlBasic/Delay', blk, 'Position', [-365, 375, -335, 395]);
try set_param(blk, 'rst', 'off'); catch; end
try set_param(blk, 'en', 'off'); catch; end
try set_param(blk, 'latency', '1'); catch; end
try set_param(blk, 'reg_retiming', 'off'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Delay_config'); catch; end

% --- Instanciar Logical ---
blk = [caminho_sub, '/Logical'];
add_block('hdlBasic/Logical', blk, 'Position', [-325, 508, -295, 577]);
try set_param(blk, 'logical_function', 'AND'); catch; end
try set_param(blk, 'inputs', '2'); catch; end
try set_param(blk, 'en', 'off'); catch; end
try set_param(blk, 'latency', '0'); catch; end
try set_param(blk, 'precision', 'User Defined'); catch; end
try set_param(blk, 'arith_type', 'Boolean'); catch; end
try set_param(blk, 'bin_pt', '0'); catch; end
try set_param(blk, 'n_bits', '1'); catch; end
try set_param(blk, 'align_bp', 'on'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Logical_config'); catch; end

% --- Instanciar Logical1 ---
blk = [caminho_sub, '/Logical1'];
add_block('hdlBasic/Logical', blk, 'Position', [-285, 425, -250, 460]);
try set_param(blk, 'logical_function', 'AND'); catch; end
try set_param(blk, 'inputs', '2'); catch; end
try set_param(blk, 'en', 'off'); catch; end
try set_param(blk, 'latency', '0'); catch; end
try set_param(blk, 'precision', 'User Defined'); catch; end
try set_param(blk, 'arith_type', 'Boolean'); catch; end
try set_param(blk, 'bin_pt', '0'); catch; end
try set_param(blk, 'n_bits', '1'); catch; end
try set_param(blk, 'align_bp', 'on'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Logical_config'); catch; end

% --- Instanciar Logical2 ---
blk = [caminho_sub, '/Logical2'];
add_block('hdlBasic/Logical', blk, 'Position', [-11, 420, 16, 440]);
set_param(blk, 'Orientation', 'down');
try set_param(blk, 'logical_function', 'AND'); catch; end
try set_param(blk, 'inputs', '2'); catch; end
try set_param(blk, 'en', 'off'); catch; end
try set_param(blk, 'latency', '0'); catch; end
try set_param(blk, 'precision', 'User Defined'); catch; end
try set_param(blk, 'arith_type', 'Boolean'); catch; end
try set_param(blk, 'bin_pt', '0'); catch; end
try set_param(blk, 'n_bits', '1'); catch; end
try set_param(blk, 'align_bp', 'off'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Logical_config'); catch; end

% --- Instanciar Logical3 ---
blk = [caminho_sub, '/Logical3'];
add_block('hdlBasic/Logical', blk, 'Position', [4, 180, 31, 200]);
set_param(blk, 'Orientation', 'down');
try set_param(blk, 'logical_function', 'AND'); catch; end
try set_param(blk, 'inputs', '2'); catch; end
try set_param(blk, 'en', 'off'); catch; end
try set_param(blk, 'latency', '0'); catch; end
try set_param(blk, 'precision', 'User Defined'); catch; end
try set_param(blk, 'arith_type', 'Boolean'); catch; end
try set_param(blk, 'bin_pt', '0'); catch; end
try set_param(blk, 'n_bits', '1'); catch; end
try set_param(blk, 'align_bp', 'off'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Logical_config'); catch; end

% --- Instanciar Logical4 ---
blk = [caminho_sub, '/Logical4'];
add_block('hdlBasic/Logical', blk, 'Position', [-21, 245, 6, 265]);
set_param(blk, 'Orientation', 'down');
try set_param(blk, 'logical_function', 'OR'); catch; end
try set_param(blk, 'inputs', '2'); catch; end
try set_param(blk, 'en', 'off'); catch; end
try set_param(blk, 'latency', '0'); catch; end
try set_param(blk, 'precision', 'User Defined'); catch; end
try set_param(blk, 'arith_type', 'Boolean'); catch; end
try set_param(blk, 'bin_pt', '0'); catch; end
try set_param(blk, 'n_bits', '1'); catch; end
try set_param(blk, 'align_bp', 'off'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Logical_config'); catch; end

% --- Instanciar Logical6 ---
blk = [caminho_sub, '/Logical6'];
add_block('hdlBasic/Logical', blk, 'Position', [-36, 485, -9, 505]);
set_param(blk, 'Orientation', 'down');
try set_param(blk, 'logical_function', 'OR'); catch; end
try set_param(blk, 'inputs', '2'); catch; end
try set_param(blk, 'en', 'off'); catch; end
try set_param(blk, 'latency', '0'); catch; end
try set_param(blk, 'precision', 'User Defined'); catch; end
try set_param(blk, 'arith_type', 'Boolean'); catch; end
try set_param(blk, 'bin_pt', '0'); catch; end
try set_param(blk, 'n_bits', '1'); catch; end
try set_param(blk, 'align_bp', 'off'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Logical_config'); catch; end

% --- Instanciar Relational1 ---
blk = [caminho_sub, '/Relational1'];
add_block('hdlBasic/Relational', blk, 'Position', [65, 129, 115, 176]);
set_param(blk, 'Orientation', 'left');
try set_param(blk, 'mode', 'a=b'); catch; end
try set_param(blk, 'op_type', 'Bool'); catch; end
try set_param(blk, 'en', 'off'); catch; end
try set_param(blk, 'latency', '0'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Relational_config'); catch; end

% --- Instanciar Relational4 ---
blk = [caminho_sub, '/Relational4'];
add_block('hdlBasic/Relational', blk, 'Position', [50, 369, 100, 416]);
set_param(blk, 'Orientation', 'left');
try set_param(blk, 'mode', 'a=b'); catch; end
try set_param(blk, 'op_type', 'Bool'); catch; end
try set_param(blk, 'en', 'off'); catch; end
try set_param(blk, 'latency', '0'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Relational_config'); catch; end

% --- Instanciar can_rd ---
blk = [caminho_sub, '/can_rd'];
add_block('hdlBasic/Gateway Out', blk, 'Position', [-290, 200, -270, 230]);
set_param(blk, 'Orientation', 'up');
try set_param(blk, 'inherit_from_input', 'off'); catch; end
try set_param(blk, 'bool_to_boolean', 'off'); catch; end
try set_param(blk, 'hdl_port', 'off'); catch; end
try set_param(blk, 'rows', '1'); catch; end
try set_param(blk, 'columns', '1'); catch; end
try set_param(blk, 'UseAsDAC', 'off'); catch; end
try set_param(blk, 'DACChannel', '''1'''); catch; end
try set_param(blk, 'interface', 'None'); catch; end
try set_param(blk, 'automatic_assignment', 'on'); catch; end
try set_param(blk, 'address_offset', 'hex2dec(''00'')'); catch; end
try set_param(blk, 'intf_name', ''''''); catch; end
try set_param(blk, 'intf_description', ''''''); catch; end
try set_param(blk, 'timing_constraint', 'None'); catch; end
try set_param(blk, 'locs_specified', 'off'); catch; end
try set_param(blk, 'LOCs', '{}'); catch; end
try set_param(blk, 'io_standard', '{}'); catch; end
try set_param(blk, 'sginterface', ''); catch; end
try set_param(blk, 'maskContainerNames', 'group4'); catch; end
try set_param(blk, 'block_config', 'sysgen:gateway_out_config'); catch; end
try set_param(blk, 'block_width_w', '590'); catch; end
try set_param(blk, 'block_height_w', '620'); catch; end
try set_param(blk, 'block_width', '620'); catch; end
try set_param(blk, 'block_height', '750'); catch; end

% --- Instanciar can_rd_ctrl ---
blk = [caminho_sub, '/can_rd_ctrl'];
add_block('hdlBasic/Gateway Out', blk, 'Position', [-440, 615, -420, 645]);
set_param(blk, 'Orientation', 'down');
try set_param(blk, 'inherit_from_input', 'on'); catch; end
try set_param(blk, 'bool_to_boolean', 'off'); catch; end
try set_param(blk, 'hdl_port', 'off'); catch; end
try set_param(blk, 'rows', '1'); catch; end
try set_param(blk, 'columns', '1'); catch; end
try set_param(blk, 'UseAsDAC', 'off'); catch; end
try set_param(blk, 'DACChannel', '''1'''); catch; end
try set_param(blk, 'interface', 'None'); catch; end
try set_param(blk, 'automatic_assignment', 'on'); catch; end
try set_param(blk, 'address_offset', 'hex2dec(''00'')'); catch; end
try set_param(blk, 'intf_name', ''''''); catch; end
try set_param(blk, 'intf_description', ''''''); catch; end
try set_param(blk, 'timing_constraint', 'None'); catch; end
try set_param(blk, 'locs_specified', 'off'); catch; end
try set_param(blk, 'LOCs', '{}'); catch; end
try set_param(blk, 'io_standard', '{}'); catch; end
try set_param(blk, 'sginterface', ''); catch; end
try set_param(blk, 'maskContainerNames', 'group4'); catch; end
try set_param(blk, 'block_config', 'sysgen:gateway_out_config'); catch; end
try set_param(blk, 'block_width_w', '590'); catch; end
try set_param(blk, 'block_height_w', '620'); catch; end
try set_param(blk, 'block_width', '620'); catch; end
try set_param(blk, 'block_height', '750'); catch; end

% --- Instanciar can_rd_valid ---
blk = [caminho_sub, '/can_rd_valid'];
add_block('hdlBasic/Gateway Out', blk, 'Position', [-320, 320, -300, 350]);
set_param(blk, 'Orientation', 'up');
try set_param(blk, 'inherit_from_input', 'off'); catch; end
try set_param(blk, 'bool_to_boolean', 'off'); catch; end
try set_param(blk, 'hdl_port', 'off'); catch; end
try set_param(blk, 'rows', '1'); catch; end
try set_param(blk, 'columns', '1'); catch; end
try set_param(blk, 'UseAsDAC', 'off'); catch; end
try set_param(blk, 'DACChannel', '''1'''); catch; end
try set_param(blk, 'interface', 'None'); catch; end
try set_param(blk, 'automatic_assignment', 'on'); catch; end
try set_param(blk, 'address_offset', 'hex2dec(''00'')'); catch; end
try set_param(blk, 'intf_name', ''''''); catch; end
try set_param(blk, 'intf_description', ''''''); catch; end
try set_param(blk, 'timing_constraint', 'None'); catch; end
try set_param(blk, 'locs_specified', 'off'); catch; end
try set_param(blk, 'LOCs', '{}'); catch; end
try set_param(blk, 'io_standard', '{}'); catch; end
try set_param(blk, 'sginterface', ''); catch; end
try set_param(blk, 'maskContainerNames', 'group4'); catch; end
try set_param(blk, 'block_config', 'sysgen:gateway_out_config'); catch; end
try set_param(blk, 'block_width_w', '590'); catch; end
try set_param(blk, 'block_height_w', '620'); catch; end
try set_param(blk, 'block_width', '620'); catch; end
try set_param(blk, 'block_height', '750'); catch; end

% --- Instanciar dinb ---
blk = [caminho_sub, '/dinb'];
add_block('hdlBasic/Constant', blk, 'Position', [-695, 352, -670, 368]);
try set_param(blk, 'const', '0'); catch; end
try set_param(blk, 'gui_display_data_type', 'Fixed-point'); catch; end
try set_param(blk, 'arith_type', 'Unsigned'); catch; end
try set_param(blk, 'bin_pt', '0'); catch; end
try set_param(blk, 'n_bits', '32'); catch; end
try set_param(blk, 'explicit_period', 'on'); catch; end
try set_param(blk, 'period', 'T_sim'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Constant_config'); catch; end

% --- Instanciar rd_ctrl_addr ---
blk = [caminho_sub, '/rd_ctrl_addr'];
add_block('hdlBasic/Gateway Out', blk, 'Position', [110, 615, 130, 645]);
set_param(blk, 'Orientation', 'down');
try set_param(blk, 'inherit_from_input', 'on'); catch; end
try set_param(blk, 'bool_to_boolean', 'off'); catch; end
try set_param(blk, 'hdl_port', 'off'); catch; end
try set_param(blk, 'rows', '1'); catch; end
try set_param(blk, 'columns', '1'); catch; end
try set_param(blk, 'UseAsDAC', 'off'); catch; end
try set_param(blk, 'DACChannel', '''1'''); catch; end
try set_param(blk, 'interface', 'None'); catch; end
try set_param(blk, 'automatic_assignment', 'on'); catch; end
try set_param(blk, 'address_offset', 'hex2dec(''00'')'); catch; end
try set_param(blk, 'intf_name', ''''''); catch; end
try set_param(blk, 'intf_description', ''''''); catch; end
try set_param(blk, 'timing_constraint', 'None'); catch; end
try set_param(blk, 'locs_specified', 'off'); catch; end
try set_param(blk, 'LOCs', '{}'); catch; end
try set_param(blk, 'io_standard', '{}'); catch; end
try set_param(blk, 'sginterface', ''); catch; end
try set_param(blk, 'maskContainerNames', 'group4'); catch; end
try set_param(blk, 'block_config', 'sysgen:gateway_out_config'); catch; end
try set_param(blk, 'block_width_w', '590'); catch; end
try set_param(blk, 'block_height_w', '620'); catch; end
try set_param(blk, 'block_width', '620'); catch; end
try set_param(blk, 'block_height', '750'); catch; end

% --- Instanciar rd_ctrl_en ---
blk = [caminho_sub, '/rd_ctrl_en'];
add_block('hdlBasic/Gateway Out', blk, 'Position', [-155, 615, -135, 645]);
set_param(blk, 'Orientation', 'down');
try set_param(blk, 'inherit_from_input', 'off'); catch; end
try set_param(blk, 'bool_to_boolean', 'off'); catch; end
try set_param(blk, 'hdl_port', 'off'); catch; end
try set_param(blk, 'rows', '1'); catch; end
try set_param(blk, 'columns', '1'); catch; end
try set_param(blk, 'UseAsDAC', 'off'); catch; end
try set_param(blk, 'DACChannel', '''1'''); catch; end
try set_param(blk, 'interface', 'None'); catch; end
try set_param(blk, 'automatic_assignment', 'on'); catch; end
try set_param(blk, 'address_offset', 'hex2dec(''00'')'); catch; end
try set_param(blk, 'intf_name', ''''''); catch; end
try set_param(blk, 'intf_description', ''''''); catch; end
try set_param(blk, 'timing_constraint', 'None'); catch; end
try set_param(blk, 'locs_specified', 'off'); catch; end
try set_param(blk, 'LOCs', '{}'); catch; end
try set_param(blk, 'io_standard', '{}'); catch; end
try set_param(blk, 'sginterface', ''); catch; end
try set_param(blk, 'maskContainerNames', 'group4'); catch; end
try set_param(blk, 'block_config', 'sysgen:gateway_out_config'); catch; end
try set_param(blk, 'block_width_w', '590'); catch; end
try set_param(blk, 'block_height_w', '620'); catch; end
try set_param(blk, 'block_width', '620'); catch; end
try set_param(blk, 'block_height', '750'); catch; end

% --- Instanciar rd_ctrl_m_ready ---
blk = [caminho_sub, '/rd_ctrl_m_ready'];
add_block('hdlBasic/Gateway Out', blk, 'Position', [-360, 615, -340, 645]);
set_param(blk, 'Orientation', 'down');
try set_param(blk, 'inherit_from_input', 'on'); catch; end
try set_param(blk, 'bool_to_boolean', 'off'); catch; end
try set_param(blk, 'hdl_port', 'off'); catch; end
try set_param(blk, 'rows', '1'); catch; end
try set_param(blk, 'columns', '1'); catch; end
try set_param(blk, 'UseAsDAC', 'off'); catch; end
try set_param(blk, 'DACChannel', '''1'''); catch; end
try set_param(blk, 'interface', 'None'); catch; end
try set_param(blk, 'automatic_assignment', 'on'); catch; end
try set_param(blk, 'address_offset', 'hex2dec(''00'')'); catch; end
try set_param(blk, 'intf_name', ''''''); catch; end
try set_param(blk, 'intf_description', ''''''); catch; end
try set_param(blk, 'timing_constraint', 'None'); catch; end
try set_param(blk, 'locs_specified', 'off'); catch; end
try set_param(blk, 'LOCs', '{}'); catch; end
try set_param(blk, 'io_standard', '{}'); catch; end
try set_param(blk, 'sginterface', ''); catch; end
try set_param(blk, 'maskContainerNames', 'group4'); catch; end
try set_param(blk, 'block_config', 'sysgen:gateway_out_config'); catch; end
try set_param(blk, 'block_width_w', '590'); catch; end
try set_param(blk, 'block_height_w', '620'); catch; end
try set_param(blk, 'block_width', '620'); catch; end
try set_param(blk, 'block_height', '750'); catch; end

% --- Instanciar rd_frame_done1 ---
blk = [caminho_sub, '/rd_frame_done1'];
add_block('hdlBasic/Gateway Out', blk, 'Position', [255, 410, 285, 430]);
try set_param(blk, 'inherit_from_input', 'on'); catch; end
try set_param(blk, 'bool_to_boolean', 'off'); catch; end
try set_param(blk, 'hdl_port', 'off'); catch; end
try set_param(blk, 'rows', '1'); catch; end
try set_param(blk, 'columns', '1'); catch; end
try set_param(blk, 'UseAsDAC', 'off'); catch; end
try set_param(blk, 'DACChannel', '''1'''); catch; end
try set_param(blk, 'interface', 'None'); catch; end
try set_param(blk, 'automatic_assignment', 'on'); catch; end
try set_param(blk, 'address_offset', 'hex2dec(''00'')'); catch; end
try set_param(blk, 'intf_name', ''''''); catch; end
try set_param(blk, 'intf_description', ''''''); catch; end
try set_param(blk, 'timing_constraint', 'None'); catch; end
try set_param(blk, 'locs_specified', 'off'); catch; end
try set_param(blk, 'LOCs', '{}'); catch; end
try set_param(blk, 'io_standard', '{}'); catch; end
try set_param(blk, 'sginterface', ''); catch; end
try set_param(blk, 'maskContainerNames', 'group4'); catch; end
try set_param(blk, 'block_config', 'sysgen:gateway_out_config'); catch; end
try set_param(blk, 'block_width_w', '590'); catch; end
try set_param(blk, 'block_height_w', '620'); catch; end
try set_param(blk, 'block_width', '620'); catch; end
try set_param(blk, 'block_height', '750'); catch; end

% --- Instanciar rd_symb_done ---
blk = [caminho_sub, '/rd_symb_done'];
add_block('hdlBasic/Gateway Out', blk, 'Position', [270, 180, 300, 200]);
try set_param(blk, 'inherit_from_input', 'on'); catch; end
try set_param(blk, 'bool_to_boolean', 'off'); catch; end
try set_param(blk, 'hdl_port', 'off'); catch; end
try set_param(blk, 'rows', '1'); catch; end
try set_param(blk, 'columns', '1'); catch; end
try set_param(blk, 'UseAsDAC', 'off'); catch; end
try set_param(blk, 'DACChannel', '''1'''); catch; end
try set_param(blk, 'interface', 'None'); catch; end
try set_param(blk, 'automatic_assignment', 'on'); catch; end
try set_param(blk, 'address_offset', 'hex2dec(''00'')'); catch; end
try set_param(blk, 'intf_name', ''''''); catch; end
try set_param(blk, 'intf_description', ''''''); catch; end
try set_param(blk, 'timing_constraint', 'None'); catch; end
try set_param(blk, 'locs_specified', 'off'); catch; end
try set_param(blk, 'LOCs', '{}'); catch; end
try set_param(blk, 'io_standard', '{}'); catch; end
try set_param(blk, 'sginterface', ''); catch; end
try set_param(blk, 'maskContainerNames', 'group4'); catch; end
try set_param(blk, 'block_config', 'sysgen:gateway_out_config'); catch; end
try set_param(blk, 'block_width_w', '590'); catch; end
try set_param(blk, 'block_height_w', '620'); catch; end
try set_param(blk, 'block_width', '620'); catch; end
try set_param(blk, 'block_height', '750'); catch; end

% --- Instanciar symbol_counter ---
blk = [caminho_sub, '/symbol_counter'];
add_block('hdlBasic/Gateway Out', blk, 'Position', [315, 335, 345, 355]);
try set_param(blk, 'inherit_from_input', 'on'); catch; end
try set_param(blk, 'bool_to_boolean', 'off'); catch; end
try set_param(blk, 'hdl_port', 'off'); catch; end
try set_param(blk, 'rows', '1'); catch; end
try set_param(blk, 'columns', '1'); catch; end
try set_param(blk, 'UseAsDAC', 'off'); catch; end
try set_param(blk, 'DACChannel', '''1'''); catch; end
try set_param(blk, 'interface', 'None'); catch; end
try set_param(blk, 'automatic_assignment', 'on'); catch; end
try set_param(blk, 'address_offset', 'hex2dec(''00'')'); catch; end
try set_param(blk, 'intf_name', ''''''); catch; end
try set_param(blk, 'intf_description', ''''''); catch; end
try set_param(blk, 'timing_constraint', 'None'); catch; end
try set_param(blk, 'locs_specified', 'off'); catch; end
try set_param(blk, 'LOCs', '{}'); catch; end
try set_param(blk, 'io_standard', '{}'); catch; end
try set_param(blk, 'sginterface', ''); catch; end
try set_param(blk, 'maskContainerNames', 'group4'); catch; end
try set_param(blk, 'block_config', 'sysgen:gateway_out_config'); catch; end
try set_param(blk, 'block_width_w', '590'); catch; end
try set_param(blk, 'block_height_w', '620'); catch; end
try set_param(blk, 'block_width', '620'); catch; end
try set_param(blk, 'block_height', '750'); catch; end

% --- Instanciar web ---
blk = [caminho_sub, '/web'];
add_block('hdlBasic/Constant', blk, 'Position', [-695, 397, -670, 413]);
try set_param(blk, 'const', '0'); catch; end
try set_param(blk, 'gui_display_data_type', 'Boolean'); catch; end
try set_param(blk, 'arith_type', 'Boolean'); catch; end
try set_param(blk, 'explicit_period', 'on'); catch; end
try set_param(blk, 'period', 'T_sim'); catch; end
try set_param(blk, 'XmcBlockStatus', '1'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Constant_config'); catch; end

% --- Instanciar dinb_out ---
blk = [caminho_sub, '/dinb_out'];
add_block('built-in/Outport', blk, 'Position', [-600, 353, -570, 367]);
set_param(blk, 'Port', '1');

% --- Instanciar addr_rd ---
blk = [caminho_sub, '/addr_rd'];
add_block('built-in/Outport', blk, 'Position', [255, 528, 285, 542]);
set_param(blk, 'Port', '2');

% --- Instanciar web_out ---
blk = [caminho_sub, '/web_out'];
add_block('built-in/Outport', blk, 'Position', [-600, 398, -570, 412]);
set_param(blk, 'Port', '3');

% --- Instanciar global_rd_en ---
blk = [caminho_sub, '/global_rd_en'];
add_block('built-in/Outport', blk, 'Position', [-85, 568, -55, 582]);
set_param(blk, 'Port', '4');

% --- Instanciar rd_frame_done ---
blk = [caminho_sub, '/rd_frame_done'];
add_block('built-in/Outport', blk, 'Position', [255, 488, 285, 502]);
set_param(blk, 'Port', '5');

% --- Instanciar m_valid ---
blk = [caminho_sub, '/m_valid'];
add_block('built-in/Outport', blk, 'Position', [-160, 378, -130, 392]);
set_param(blk, 'Port', '6');

% --- Instanciar data_out0 ---
blk = [caminho_sub, '/data_out0'];
add_block('built-in/Outport', blk, 'Position', [-600, 443, -570, 457]);
set_param(blk, 'Port', '7');

% --- Instanciar data_out1 ---
blk = [caminho_sub, '/data_out1'];
add_block('built-in/Outport', blk, 'Position', [-600, 473, -570, 487]);
set_param(blk, 'Port', '8');

% --- Instanciar data_out2 ---
blk = [caminho_sub, '/data_out2'];
add_block('built-in/Outport', blk, 'Position', [-600, 503, -570, 517]);
set_param(blk, 'Port', '9');

% --- Instanciar data_out3 ---
blk = [caminho_sub, '/data_out3'];
add_block('built-in/Outport', blk, 'Position', [-600, 533, -570, 547]);
set_param(blk, 'Port', '10');

% --- Instanciar data_out4 ---
blk = [caminho_sub, '/data_out4'];
add_block('built-in/Outport', blk, 'Position', [-600, 563, -570, 577]);
set_param(blk, 'Port', '11');

% --- Instanciar data_out5 ---
blk = [caminho_sub, '/data_out5'];
add_block('built-in/Outport', blk, 'Position', [-600, 593, -570, 607]);
set_param(blk, 'Port', '12');

% --- Instanciar data_out6 ---
blk = [caminho_sub, '/data_out6'];
add_block('built-in/Outport', blk, 'Position', [-600, 623, -570, 637]);
set_param(blk, 'Port', '13');

% --- Instanciar data_out7 ---
blk = [caminho_sub, '/data_out7'];
add_block('built-in/Outport', blk, 'Position', [-600, 653, -570, 667]);
set_param(blk, 'Port', '14');

% --- Instanciar rd_symbol_done ---
blk = [caminho_sub, '/rd_symbol_done'];
add_block('built-in/Outport', blk, 'Position', [270, 248, 300, 262]);
set_param(blk, 'Port', '15');

% --- Instanciar reading_valid ---
blk = [caminho_sub, '/reading_valid'];
add_block('built-in/Outport', blk, 'Position', [-220, 438, -190, 452]);
set_param(blk, 'Port', '16');

% --- Instanciar addr_rd_en ---
blk = [caminho_sub, '/addr_rd_en'];
add_block('built-in/Outport', blk, 'Position', [-235, 568, -205, 582]);
set_param(blk, 'Port', '17');

 
 % lines
add_line(caminho_sub, 'Addr_Read_BRAM1/1', 'symbol_counter/1', 'autorouting', 'on');
add_line(caminho_sub, 'Addr_Read_BRAM1/1', 'Relational1/2', 'autorouting', 'on');
add_line(caminho_sub, 'Logical1/1', 'reading_valid/1', 'autorouting', 'on');
add_line(caminho_sub, 'reset/1', 'Logical4/1', 'autorouting', 'on');
add_line(caminho_sub, 'reset/1', 'Logical6/1', 'autorouting', 'on');
add_line(caminho_sub, 'Relational1/1', 'Logical3/2', 'autorouting', 'on');
add_line(caminho_sub, 'Constant1/1', 'Relational1/1', 'autorouting', 'on');
add_line(caminho_sub, 'Logical3/1', 'Logical4/2', 'autorouting', 'on');
add_line(caminho_sub, 'Logical4/1', 'Addr_Read_BRAM1/1', 'autorouting', 'on');
add_line(caminho_sub, 'Logical4/1', 'rd_symbol_done/1', 'autorouting', 'on');
add_line(caminho_sub, 'Logical4/1', 'rd_symb_done/1', 'autorouting', 'on');
add_line(caminho_sub, 'Delay1/1', 'can_rd_valid/1', 'autorouting', 'on');
add_line(caminho_sub, 'Delay1/1', 'm_valid/1', 'autorouting', 'on');
add_line(caminho_sub, 'Delay1/1', 'Logical1/1', 'autorouting', 'on');
add_line(caminho_sub, 'can_read/1', 'can_rd_ctrl/1', 'autorouting', 'on');
add_line(caminho_sub, 'can_read/1', 'Logical/1', 'autorouting', 'on');
add_line(caminho_sub, 'can_read/1', 'Delay1/1', 'autorouting', 'on');
add_line(caminho_sub, 'can_read/1', 'can_rd/1', 'autorouting', 'on');
add_line(caminho_sub, 'can_read/1', 'Addr_Read_BRAM1/2', 'autorouting', 'on');
add_line(caminho_sub, 'can_read/1', 'Logical3/1', 'autorouting', 'on');
add_line(caminho_sub, 'm_ready/1', 'rd_ctrl_m_ready/1', 'autorouting', 'on');
add_line(caminho_sub, 'm_ready/1', 'Logical/2', 'autorouting', 'on');
add_line(caminho_sub, 'm_ready/1', 'Logical1/2', 'autorouting', 'on');
add_line(caminho_sub, 'Logical2/1', 'Logical6/2', 'autorouting', 'on');
add_line(caminho_sub, 'Logical6/1', 'Addr_Read_BRAM3/1', 'autorouting', 'on');
add_line(caminho_sub, 'Logical6/1', 'rd_frame_done1/1', 'autorouting', 'on');
add_line(caminho_sub, 'Logical6/1', 'rd_frame_done/1', 'autorouting', 'on');
add_line(caminho_sub, 'Logical/1', 'global_rd_en/1', 'autorouting', 'on');
add_line(caminho_sub, 'Logical/1', 'rd_ctrl_en/1', 'autorouting', 'on');
add_line(caminho_sub, 'Logical/1', 'Logical2/1', 'autorouting', 'on');
add_line(caminho_sub, 'Logical/1', 'Addr_Read_BRAM3/2', 'autorouting', 'on');
add_line(caminho_sub, 'Logical/1', 'addr_rd_en/1', 'autorouting', 'on');
add_line(caminho_sub, 'data_in1/1', 'data_out1/1', 'autorouting', 'on');
add_line(caminho_sub, 'data_in7/1', 'data_out7/1', 'autorouting', 'on');
add_line(caminho_sub, 'data_in0/1', 'data_out0/1', 'autorouting', 'on');
add_line(caminho_sub, 'data_in3/1', 'data_out3/1', 'autorouting', 'on');
add_line(caminho_sub, 'data_in5/1', 'data_out5/1', 'autorouting', 'on');
add_line(caminho_sub, 'data_in2/1', 'data_out2/1', 'autorouting', 'on');
add_line(caminho_sub, 'data_in4/1', 'data_out4/1', 'autorouting', 'on');
add_line(caminho_sub, 'data_in6/1', 'data_out6/1', 'autorouting', 'on');
add_line(caminho_sub, 'Addr_Read_BRAM3/1', 'rd_ctrl_addr/1', 'autorouting', 'on');
add_line(caminho_sub, 'Addr_Read_BRAM3/1', 'Relational4/2', 'autorouting', 'on');
add_line(caminho_sub, 'Addr_Read_BRAM3/1', 'addr_rd/1', 'autorouting', 'on');
add_line(caminho_sub, 'Constant15/1', 'Relational4/1', 'autorouting', 'on');
add_line(caminho_sub, 'Relational4/1', 'Logical2/2', 'autorouting', 'on');
add_line(caminho_sub, 'web/1', 'web_out/1', 'autorouting', 'on');
add_line(caminho_sub, 'dinb/1', 'dinb_out/1', 'autorouting', 'on');

pause(2);

% ZP_CTRL

caminho_sub = [novo_modelo, '/OTFS_Tx/ZP_ctrl'];
set_param(caminho_sub, 'BackgroundColor', 'gray');


% --- Instanciar rd_symbol_done ---
blk = [caminho_sub, '/rd_symbol_done'];
add_block('built-in/Inport', blk, 'Position', [0, 268, 30, 282]);
set_param(blk, 'Port', '1');

% --- Instanciar read_active ---
blk = [caminho_sub, '/read_active'];
add_block('built-in/Inport', blk, 'Position', [0, 138, 30, 152]);
set_param(blk, 'Port', '2');

% --- Instanciar reset ---
blk = [caminho_sub, '/reset'];
add_block('built-in/Inport', blk, 'Position', [0, 233, 30, 247]);
set_param(blk, 'Port', '3');

% --- Instanciar addr_rd_en ---
blk = [caminho_sub, '/addr_rd_en'];
add_block('built-in/Inport', blk, 'Position', [115, 318, 145, 332]);
set_param(blk, 'Port', '4');

% --- Instanciar Constant1 ---
blk = [caminho_sub, '/Constant1'];
add_block('hdlBasic/Constant', blk, 'Position', [460, 100, 485, 120]);
try set_param(blk, 'const', '1'); catch; end
try set_param(blk, 'gui_display_data_type', 'Boolean'); catch; end
try set_param(blk, 'arith_type', 'Boolean'); catch; end
try set_param(blk, 'explicit_period', 'on'); catch; end
try set_param(blk, 'period', 'T_sim'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Constant_config'); catch; end

% --- Instanciar Constant2 ---
blk = [caminho_sub, '/Constant2'];
add_block('hdlBasic/Constant', blk, 'Position', [495, 400, 520, 420]);
try set_param(blk, 'const', '1'); catch; end
try set_param(blk, 'gui_display_data_type', 'Boolean'); catch; end
try set_param(blk, 'arith_type', 'Boolean'); catch; end
try set_param(blk, 'explicit_period', 'on'); catch; end
try set_param(blk, 'period', 'T_sim'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Constant_config'); catch; end

lim_M_8 = evalin('base', 'M/8');
bits_M_8 = max(1, ceil(log2(lim_M_8)));
str_M_8 = num2str(bits_M_8);


% --- Instanciar Counter_M_Data ---
blk = [caminho_sub, '/Counter_M_Data'];
add_block('hdlBasic/Counter', blk, 'Position', [210, 115, 270, 155]);
try set_param(blk, 'cnt_type', 'Count limited'); catch; end
try set_param(blk, 'cnt_to', 'M/8-1'); catch; end
try set_param(blk, 'operation', 'Up'); catch; end
try set_param(blk, 'start_count', '0'); catch; end
try set_param(blk, 'cnt_by_val', '1'); catch; end
try set_param(blk, 'arith_type', 'Unsigned'); catch; end
try set_param(blk, 'bin_pt', '0'); catch; end
try set_param(blk, 'n_bits', str_M_8); catch; end
try set_param(blk, 'load_pin', 'off'); catch; end
try set_param(blk, 'rst', 'on'); catch; end
try set_param(blk, 'en', 'on'); catch; end
try set_param(blk, 'explicit_period', 'Explicit'); catch; end
try set_param(blk, 'period', 'T_sim'); catch; end
try set_param(blk, 'use_behavioral_HDL', 'off'); catch; end
try set_param(blk, 'implementation', 'Fabric'); catch; end
try set_param(blk, 'use_rpm', ''); catch; end
try set_param(blk, 'xlcconfig', ''); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Counter_config'); catch; end
try set_param(blk, 'block_width', '531'); catch; end
try set_param(blk, 'block_height', '1023'); catch; end

% --- Instanciar Counter_M_Data1 ---
blk = [caminho_sub, '/Counter_M_Data1'];
add_block('hdlBasic/Counter', blk, 'Position', [210, 295, 270, 335]);
try set_param(blk, 'cnt_type', 'Count limited'); catch; end
try set_param(blk, 'cnt_to', 'M/8-1'); catch; end
try set_param(blk, 'operation', 'Up'); catch; end
try set_param(blk, 'start_count', '0'); catch; end
try set_param(blk, 'cnt_by_val', '1'); catch; end
try set_param(blk, 'arith_type', 'Unsigned'); catch; end
try set_param(blk, 'bin_pt', '0'); catch; end
try set_param(blk, 'n_bits', str_M_8); catch; end
try set_param(blk, 'load_pin', 'off'); catch; end
try set_param(blk, 'rst', 'on'); catch; end
try set_param(blk, 'en', 'on'); catch; end
try set_param(blk, 'explicit_period', 'Explicit'); catch; end
try set_param(blk, 'period', 'T_sim'); catch; end
try set_param(blk, 'use_behavioral_HDL', 'off'); catch; end
try set_param(blk, 'implementation', 'Fabric'); catch; end
try set_param(blk, 'use_rpm', ''); catch; end
try set_param(blk, 'xlcconfig', ''); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Counter_config'); catch; end
try set_param(blk, 'block_width', '531'); catch; end
try set_param(blk, 'block_height', '1023'); catch; end

% --- Instanciar Delay ---
blk = [caminho_sub, '/Delay'];
add_block('hdlBasic/Delay', blk, 'Position', [134, 190, 166, 220]);
set_param(blk, 'Orientation', 'up');
try set_param(blk, 'rst', 'off'); catch; end
try set_param(blk, 'en', 'off'); catch; end
try set_param(blk, 'latency', '1'); catch; end
try set_param(blk, 'reg_retiming', 'off'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Delay_config'); catch; end

% --- Instanciar Delay1 ---
blk = [caminho_sub, '/Delay1'];
add_block('hdlBasic/Delay', blk, 'Position', [604, 190, 636, 220]);
set_param(blk, 'Orientation', 'up');
try set_param(blk, 'rst', 'off'); catch; end
try set_param(blk, 'en', 'off'); catch; end
try set_param(blk, 'latency', '1'); catch; end
try set_param(blk, 'reg_retiming', 'off'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Delay_config'); catch; end

% --- Instanciar Delay2 ---
blk = [caminho_sub, '/Delay2'];
add_block('hdlBasic/Delay', blk, 'Position', [779, 210, 811, 240]);
set_param(blk, 'Orientation', 'up');
try set_param(blk, 'rst', 'off'); catch; end
try set_param(blk, 'en', 'off'); catch; end
try set_param(blk, 'latency', '1'); catch; end
try set_param(blk, 'reg_retiming', 'off'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Delay_config'); catch; end

% --- Instanciar Logical ---
blk = [caminho_sub, '/Logical'];
add_block('hdlBasic/Logical', blk, 'Position', [80, 220, 100, 295]);
try set_param(blk, 'logical_function', 'OR'); catch; end
try set_param(blk, 'inputs', '2'); catch; end
try set_param(blk, 'en', 'off'); catch; end
try set_param(blk, 'latency', '0'); catch; end
try set_param(blk, 'precision', 'Full'); catch; end
try set_param(blk, 'arith_type', 'Unsigned'); catch; end
try set_param(blk, 'bin_pt', '0'); catch; end
try set_param(blk, 'n_bits', '16'); catch; end
try set_param(blk, 'align_bp', 'on'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Logical_config'); catch; end

% --- Instanciar Logical1 ---
blk = [caminho_sub, '/Logical1'];
add_block('hdlBasic/Logical', blk, 'Position', [825, 140, 855, 175]);
try set_param(blk, 'logical_function', 'OR'); catch; end
try set_param(blk, 'inputs', '2'); catch; end
try set_param(blk, 'en', 'off'); catch; end
try set_param(blk, 'latency', '0'); catch; end
try set_param(blk, 'precision', 'Full'); catch; end
try set_param(blk, 'arith_type', 'Unsigned'); catch; end
try set_param(blk, 'bin_pt', '0'); catch; end
try set_param(blk, 'n_bits', '16'); catch; end
try set_param(blk, 'align_bp', 'on'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Logical_config'); catch; end

% --- Instanciar Logical2 ---
blk = [caminho_sub, '/Logical2'];
add_block('hdlBasic/Logical', blk, 'Position', [860, 440, 890, 475]);
try set_param(blk, 'logical_function', 'OR'); catch; end
try set_param(blk, 'inputs', '2'); catch; end
try set_param(blk, 'en', 'off'); catch; end
try set_param(blk, 'latency', '0'); catch; end
try set_param(blk, 'precision', 'Full'); catch; end
try set_param(blk, 'arith_type', 'Unsigned'); catch; end
try set_param(blk, 'bin_pt', '0'); catch; end
try set_param(blk, 'n_bits', '16'); catch; end
try set_param(blk, 'align_bp', 'on'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Logical_config'); catch; end

% --- Instanciar M ---
blk = [caminho_sub, '/M'];
add_block('hdlBasic/Constant', blk, 'Position', [300, 152, 330, 178]);
try set_param(blk, 'const', 'M/8-1'); catch; end
try set_param(blk, 'gui_display_data_type', 'Fixed-point'); catch; end
try set_param(blk, 'arith_type', 'Unsigned'); catch; end
try set_param(blk, 'bin_pt', '0'); catch; end
try set_param(blk, 'n_bits', str_M_8); catch; end
try set_param(blk, 'explicit_period', 'on'); catch; end
try set_param(blk, 'period', 'T_sim'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Constant_config'); catch; end



% --- Instanciar M1 ---
blk = [caminho_sub, '/M1'];
add_block('hdlBasic/Constant', blk, 'Position', [300, 332, 330, 358]);
try set_param(blk, 'const', 'M/8-1'); catch; end
try set_param(blk, 'gui_display_data_type', 'Fixed-point'); catch; end
try set_param(blk, 'arith_type', 'Unsigned'); catch; end
try set_param(blk, 'bin_pt', '0'); catch; end
try set_param(blk, 'n_bits', str_M_8); catch; end
try set_param(blk, 'explicit_period', 'on'); catch; end
try set_param(blk, 'period', 'T_sim'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Constant_config'); catch; end

% --- Instanciar Reg_ ---
blk = [caminho_sub, '/Reg_'];
add_block('hdlBasic/Register', blk, 'Position', [520, 102, 580, 158]);
try set_param(blk, 'init', '0'); catch; end
try set_param(blk, 'rst', 'on'); catch; end
try set_param(blk, 'en', 'on'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Register_config'); catch; end

% --- Instanciar Reg_1 ---
blk = [caminho_sub, '/Reg_1'];
add_block('hdlBasic/Register', blk, 'Position', [555, 402, 615, 458]);
try set_param(blk, 'init', '0'); catch; end
try set_param(blk, 'rst', 'on'); catch; end
try set_param(blk, 'en', 'on'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Register_config'); catch; end

limite_zp = evalin('base', 'padLen/8 -1');
bits_zp = max(1, ceil(log2(limite_zp+1)));
str_zp = num2str(bits_zp);


% --- Instanciar ZP Counter ---
blk = [caminho_sub, '/ZP Counter'];
add_block('hdlBasic/Counter', blk, 'Position', [640, 92, 695, 143]);
try set_param(blk, 'cnt_type', 'Count limited'); catch; end
try set_param(blk, 'cnt_to', 'padLen/8 -1'); catch; end
try set_param(blk, 'operation', 'Up'); catch; end
try set_param(blk, 'start_count', '0'); catch; end
try set_param(blk, 'cnt_by_val', '1'); catch; end
try set_param(blk, 'arith_type', 'Unsigned'); catch; end
try set_param(blk, 'bin_pt', '0'); catch; end
try set_param(blk, 'n_bits', str_zp); catch; end
try set_param(blk, 'load_pin', 'off'); catch; end
try set_param(blk, 'rst', 'on'); catch; end
try set_param(blk, 'en', 'on'); catch; end
try set_param(blk, 'explicit_period', 'Explicit'); catch; end
try set_param(blk, 'period', 'T_sim'); catch; end
try set_param(blk, 'use_behavioral_HDL', 'off'); catch; end
try set_param(blk, 'implementation', 'Fabric'); catch; end
try set_param(blk, 'use_rpm', ''); catch; end
try set_param(blk, 'xlcconfig', ''); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Counter_config'); catch; end
try set_param(blk, 'block_width', '531'); catch; end
try set_param(blk, 'block_height', '1023'); catch; end

% --- Instanciar ZP Counter1 ---
blk = [caminho_sub, '/ZP Counter1'];
add_block('hdlBasic/Counter', blk, 'Position', [675, 392, 730, 443]);
try set_param(blk, 'cnt_type', 'Count limited'); catch; end
try set_param(blk, 'cnt_to', 'padLen/8 -1'); catch; end
try set_param(blk, 'operation', 'Up'); catch; end
try set_param(blk, 'start_count', '0'); catch; end
try set_param(blk, 'cnt_by_val', '1'); catch; end
try set_param(blk, 'arith_type', 'Unsigned'); catch; end
try set_param(blk, 'bin_pt', '0'); catch; end
try set_param(blk, 'n_bits', str_zp); catch; end
try set_param(blk, 'load_pin', 'off'); catch; end
try set_param(blk, 'rst', 'on'); catch; end
try set_param(blk, 'en', 'on'); catch; end
try set_param(blk, 'explicit_period', 'Explicit'); catch; end
try set_param(blk, 'period', 'T_sim'); catch; end
try set_param(blk, 'use_behavioral_HDL', 'off'); catch; end
try set_param(blk, 'implementation', 'Fabric'); catch; end
try set_param(blk, 'use_rpm', ''); catch; end
try set_param(blk, 'xlcconfig', ''); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Counter_config'); catch; end
try set_param(blk, 'block_width', '531'); catch; end
try set_param(blk, 'block_height', '1023'); catch; end

% --- Instanciar ZP end ---
blk = [caminho_sub, '/ZP end'];
add_block('hdlBasic/Relational', blk, 'Position', [735, 92, 780, 208]);
try set_param(blk, 'mode', 'a=b'); catch; end
try set_param(blk, 'op_type', 'Bool'); catch; end
try set_param(blk, 'en', 'off'); catch; end
try set_param(blk, 'latency', '0'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Relational_config'); catch; end

% --- Instanciar ZP end1 ---
blk = [caminho_sub, '/ZP end1'];
add_block('hdlBasic/Relational', blk, 'Position', [770, 392, 815, 508]);
try set_param(blk, 'mode', 'a=b'); catch; end
try set_param(blk, 'op_type', 'Bool'); catch; end
try set_param(blk, 'en', 'off'); catch; end
try set_param(blk, 'latency', '0'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Relational_config'); catch; end

% --- Instanciar ZP length ---
blk = [caminho_sub, '/ZP length'];
add_block('hdlBasic/Constant', blk, 'Position', [670, 169, 700, 191]);
try set_param(blk, 'const', 'padLen/8 -1'); catch; end
try set_param(blk, 'gui_display_data_type', 'Fixed-point'); catch; end
try set_param(blk, 'arith_type', 'Unsigned'); catch; end
try set_param(blk, 'bin_pt', '0'); catch; end
try set_param(blk, 'n_bits', str_zp); catch; end
try set_param(blk, 'explicit_period', 'on'); catch; end
try set_param(blk, 'period', 'T_sim'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Constant_config'); catch; end

% --- Instanciar ZP length1 ---
blk = [caminho_sub, '/ZP length1'];
add_block('hdlBasic/Constant', blk, 'Position', [705, 469, 735, 491]);
try set_param(blk, 'const', 'padLen/8 -1'); catch; end
try set_param(blk, 'gui_display_data_type', 'Fixed-point'); catch; end
try set_param(blk, 'arith_type', 'Unsigned'); catch; end
try set_param(blk, 'bin_pt', '0'); catch; end
try set_param(blk, 'n_bits', str_zp); catch; end
try set_param(blk, 'explicit_period', 'on'); catch; end
try set_param(blk, 'period', 'T_sim'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Constant_config'); catch; end

% --- Instanciar counter_7_val ---
blk = [caminho_sub, '/counter_7_val'];
add_block('hdlBasic/Relational', blk, 'Position', [380, 121, 425, 179]);
try set_param(blk, 'mode', 'a=b'); catch; end
try set_param(blk, 'op_type', 'Bool'); catch; end
try set_param(blk, 'en', 'off'); catch; end
try set_param(blk, 'latency', '0'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Relational_config'); catch; end

% --- Instanciar counter_7_val1 ---
blk = [caminho_sub, '/counter_7_val1'];
add_block('hdlBasic/Relational', blk, 'Position', [380, 301, 425, 359]);
try set_param(blk, 'mode', 'a=b'); catch; end
try set_param(blk, 'op_type', 'Bool'); catch; end
try set_param(blk, 'en', 'off'); catch; end
try set_param(blk, 'latency', '0'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Relational_config'); catch; end

% --- Instanciar counter_zp1 ---
blk = [caminho_sub, '/counter_zp1'];
add_block('hdlBasic/Gateway Out', blk, 'Position', [690, -30, 710, 0]);
set_param(blk, 'Orientation', 'up');
try set_param(blk, 'inherit_from_input', 'off'); catch; end
try set_param(blk, 'bool_to_boolean', 'off'); catch; end
try set_param(blk, 'hdl_port', 'off'); catch; end
try set_param(blk, 'rows', '1'); catch; end
try set_param(blk, 'columns', '1'); catch; end
try set_param(blk, 'UseAsDAC', 'off'); catch; end
try set_param(blk, 'DACChannel', '''1'''); catch; end
try set_param(blk, 'interface', 'None'); catch; end
try set_param(blk, 'automatic_assignment', 'on'); catch; end
try set_param(blk, 'address_offset', 'hex2dec(''00'')'); catch; end
try set_param(blk, 'intf_name', ''''''); catch; end
try set_param(blk, 'intf_description', ''''''); catch; end
try set_param(blk, 'timing_constraint', 'None'); catch; end
try set_param(blk, 'locs_specified', 'off'); catch; end
try set_param(blk, 'LOCs', '{}'); catch; end
try set_param(blk, 'io_standard', '{}'); catch; end
try set_param(blk, 'sginterface', ''); catch; end
try set_param(blk, 'maskContainerNames', 'group4'); catch; end
try set_param(blk, 'block_config', 'sysgen:gateway_out_config'); catch; end
try set_param(blk, 'block_width_w', '590'); catch; end
try set_param(blk, 'block_height_w', '620'); catch; end
try set_param(blk, 'block_width', '620'); catch; end
try set_param(blk, 'block_height', '750'); catch; end

% --- Instanciar counter_zp7 ---
blk = [caminho_sub, '/counter_zp7'];
add_block('hdlBasic/Gateway Out', blk, 'Position', [320, -30, 340, 0]);
set_param(blk, 'Orientation', 'up');
try set_param(blk, 'inherit_from_input', 'off'); catch; end
try set_param(blk, 'bool_to_boolean', 'off'); catch; end
try set_param(blk, 'hdl_port', 'off'); catch; end
try set_param(blk, 'rows', '1'); catch; end
try set_param(blk, 'columns', '1'); catch; end
try set_param(blk, 'UseAsDAC', 'off'); catch; end
try set_param(blk, 'DACChannel', '''1'''); catch; end
try set_param(blk, 'interface', 'None'); catch; end
try set_param(blk, 'automatic_assignment', 'on'); catch; end
try set_param(blk, 'address_offset', 'hex2dec(''00'')'); catch; end
try set_param(blk, 'intf_name', ''''''); catch; end
try set_param(blk, 'intf_description', ''''''); catch; end
try set_param(blk, 'timing_constraint', 'None'); catch; end
try set_param(blk, 'locs_specified', 'off'); catch; end
try set_param(blk, 'LOCs', '{}'); catch; end
try set_param(blk, 'io_standard', '{}'); catch; end
try set_param(blk, 'sginterface', ''); catch; end
try set_param(blk, 'maskContainerNames', 'group4'); catch; end
try set_param(blk, 'block_config', 'sysgen:gateway_out_config'); catch; end
try set_param(blk, 'block_width_w', '590'); catch; end
try set_param(blk, 'block_height_w', '620'); catch; end
try set_param(blk, 'block_width', '620'); catch; end
try set_param(blk, 'block_height', '750'); catch; end

% --- Instanciar isZP ---
blk = [caminho_sub, '/isZP'];
add_block('hdlBasic/Gateway Out', blk, 'Position', [735, -30, 755, 0]);
set_param(blk, 'Orientation', 'up');
try set_param(blk, 'inherit_from_input', 'off'); catch; end
try set_param(blk, 'bool_to_boolean', 'off'); catch; end
try set_param(blk, 'hdl_port', 'off'); catch; end
try set_param(blk, 'rows', '1'); catch; end
try set_param(blk, 'columns', '1'); catch; end
try set_param(blk, 'UseAsDAC', 'off'); catch; end
try set_param(blk, 'DACChannel', '''1'''); catch; end
try set_param(blk, 'interface', 'None'); catch; end
try set_param(blk, 'automatic_assignment', 'on'); catch; end
try set_param(blk, 'address_offset', 'hex2dec(''00'')'); catch; end
try set_param(blk, 'intf_name', ''''''); catch; end
try set_param(blk, 'intf_description', ''''''); catch; end
try set_param(blk, 'timing_constraint', 'None'); catch; end
try set_param(blk, 'locs_specified', 'off'); catch; end
try set_param(blk, 'LOCs', '{}'); catch; end
try set_param(blk, 'io_standard', '{}'); catch; end
try set_param(blk, 'sginterface', ''); catch; end
try set_param(blk, 'maskContainerNames', 'group4'); catch; end
try set_param(blk, 'block_config', 'sysgen:gateway_out_config'); catch; end
try set_param(blk, 'block_width_w', '590'); catch; end
try set_param(blk, 'block_height_w', '620'); catch; end
try set_param(blk, 'block_width', '620'); catch; end
try set_param(blk, 'block_height', '750'); catch; end

% --- Instanciar read_Ready ---
blk = [caminho_sub, '/read_Ready'];
add_block('hdlBasic/Gateway Out', blk, 'Position', [915, 325, 935, 355]);
set_param(blk, 'Orientation', 'up');
try set_param(blk, 'inherit_from_input', 'off'); catch; end
try set_param(blk, 'bool_to_boolean', 'off'); catch; end
try set_param(blk, 'hdl_port', 'off'); catch; end
try set_param(blk, 'rows', '1'); catch; end
try set_param(blk, 'columns', '1'); catch; end
try set_param(blk, 'UseAsDAC', 'off'); catch; end
try set_param(blk, 'DACChannel', '''1'''); catch; end
try set_param(blk, 'interface', 'None'); catch; end
try set_param(blk, 'automatic_assignment', 'on'); catch; end
try set_param(blk, 'address_offset', 'hex2dec(''00'')'); catch; end
try set_param(blk, 'intf_name', ''''''); catch; end
try set_param(blk, 'intf_description', ''''''); catch; end
try set_param(blk, 'timing_constraint', 'None'); catch; end
try set_param(blk, 'locs_specified', 'off'); catch; end
try set_param(blk, 'LOCs', '{}'); catch; end
try set_param(blk, 'io_standard', '{}'); catch; end
try set_param(blk, 'sginterface', ''); catch; end
try set_param(blk, 'maskContainerNames', 'group4'); catch; end
try set_param(blk, 'block_config', 'sysgen:gateway_out_config'); catch; end
try set_param(blk, 'block_width_w', '590'); catch; end
try set_param(blk, 'block_height_w', '620'); catch; end
try set_param(blk, 'block_width', '620'); catch; end
try set_param(blk, 'block_height', '750'); catch; end

% --- Instanciar zp_rd_active ---
blk = [caminho_sub, '/zp_rd_active'];
add_block('hdlBasic/Gateway Out', blk, 'Position', [55, -30, 75, 0]);
set_param(blk, 'Orientation', 'up');
try set_param(blk, 'inherit_from_input', 'off'); catch; end
try set_param(blk, 'bool_to_boolean', 'off'); catch; end
try set_param(blk, 'hdl_port', 'off'); catch; end
try set_param(blk, 'rows', '1'); catch; end
try set_param(blk, 'columns', '1'); catch; end
try set_param(blk, 'UseAsDAC', 'off'); catch; end
try set_param(blk, 'DACChannel', '''1'''); catch; end
try set_param(blk, 'interface', 'None'); catch; end
try set_param(blk, 'automatic_assignment', 'on'); catch; end
try set_param(blk, 'address_offset', 'hex2dec(''00'')'); catch; end
try set_param(blk, 'intf_name', ''''''); catch; end
try set_param(blk, 'intf_description', ''''''); catch; end
try set_param(blk, 'timing_constraint', 'None'); catch; end
try set_param(blk, 'locs_specified', 'off'); catch; end
try set_param(blk, 'LOCs', '{}'); catch; end
try set_param(blk, 'io_standard', '{}'); catch; end
try set_param(blk, 'sginterface', ''); catch; end
try set_param(blk, 'maskContainerNames', 'group4'); catch; end
try set_param(blk, 'block_config', 'sysgen:gateway_out_config'); catch; end
try set_param(blk, 'block_width_w', '590'); catch; end
try set_param(blk, 'block_height_w', '620'); catch; end
try set_param(blk, 'block_width', '620'); catch; end
try set_param(blk, 'block_height', '750'); catch; end

% --- Instanciar rd_Ready ---
blk = [caminho_sub, '/rd_Ready'];
add_block('built-in/Outport', blk, 'Position', [860, 343, 890, 357]);
set_param(blk, 'Port', '1');

% --- Instanciar is_zp ---
blk = [caminho_sub, '/is_zp'];
add_block('built-in/Outport', blk, 'Position', [825, 43, 855, 57]);
set_param(blk, 'Port', '2');

 


 % lines
add_line(caminho_sub, 'Reg_1/1', 'ZP Counter1/2', 'autorouting', 'on');
add_line(caminho_sub, 'Reg_1/1', 'rd_Ready/1', 'autorouting', 'on');
add_line(caminho_sub, 'Reg_1/1', 'read_Ready/1', 'autorouting', 'on');
add_line(caminho_sub, 'Delay2/1', 'Logical1/2', 'autorouting', 'on');
add_line(caminho_sub, 'Delay1/1', 'ZP Counter/1', 'autorouting', 'on');
add_line(caminho_sub, 'Delay/1', 'Counter_M_Data/1', 'autorouting', 'on');
add_line(caminho_sub, 'Logical2/1', 'Reg_1/2', 'autorouting', 'on');
add_line(caminho_sub, 'ZP end1/1', 'Logical2/1', 'autorouting', 'on');
add_line(caminho_sub, 'Constant2/1', 'Reg_1/1', 'autorouting', 'on');
add_line(caminho_sub, 'Logical/1', 'Counter_M_Data1/1', 'autorouting', 'on');
add_line(caminho_sub, 'Logical/1', 'Delay1/1', 'autorouting', 'on');
add_line(caminho_sub, 'Logical/1', 'ZP Counter1/1', 'autorouting', 'on');
add_line(caminho_sub, 'Logical/1', 'Delay2/1', 'autorouting', 'on');
add_line(caminho_sub, 'Logical/1', 'Logical2/2', 'autorouting', 'on');
add_line(caminho_sub, 'Logical/1', 'Delay/1', 'autorouting', 'on');
add_line(caminho_sub, 'ZP length1/1', 'ZP end1/2', 'autorouting', 'on');
add_line(caminho_sub, 'ZP Counter1/1', 'ZP end1/1', 'autorouting', 'on');
add_line(caminho_sub, 'addr_rd_en/1', 'Counter_M_Data1/2', 'autorouting', 'on');
add_line(caminho_sub, 'Counter_M_Data1/1', 'counter_7_val1/1', 'autorouting', 'on');
add_line(caminho_sub, 'M1/1', 'counter_7_val1/2', 'autorouting', 'on');
add_line(caminho_sub, 'counter_7_val1/1', 'Reg_1/3', 'autorouting', 'on');
add_line(caminho_sub, 'reset/1', 'Logical/1', 'autorouting', 'on');
add_line(caminho_sub, 'rd_symbol_done/1', 'Logical/2', 'autorouting', 'on');
add_line(caminho_sub, 'ZP end/1', 'Logical1/1', 'autorouting', 'on');
add_line(caminho_sub, 'Counter_M_Data/1', 'counter_zp7/1', 'autorouting', 'on');
add_line(caminho_sub, 'Counter_M_Data/1', 'counter_7_val/1', 'autorouting', 'on');
add_line(caminho_sub, 'read_active/1', 'zp_rd_active/1', 'autorouting', 'on');
add_line(caminho_sub, 'read_active/1', 'Counter_M_Data/2', 'autorouting', 'on');
add_line(caminho_sub, 'counter_7_val/1', 'Reg_/3', 'autorouting', 'on');
add_line(caminho_sub, 'ZP Counter/1', 'counter_zp1/1', 'autorouting', 'on');
add_line(caminho_sub, 'ZP Counter/1', 'ZP end/1', 'autorouting', 'on');
add_line(caminho_sub, 'M/1', 'counter_7_val/2', 'autorouting', 'on');
add_line(caminho_sub, 'Constant1/1', 'Reg_/1', 'autorouting', 'on');
add_line(caminho_sub, 'Logical1/1', 'Reg_/2', 'autorouting', 'on');
add_line(caminho_sub, 'ZP length/1', 'ZP end/2', 'autorouting', 'on');
add_line(caminho_sub, 'Reg_/1', 'ZP Counter/2', 'autorouting', 'on');
add_line(caminho_sub, 'Reg_/1', 'isZP/1', 'autorouting', 'on');
add_line(caminho_sub, 'Reg_/1', 'is_zp/1', 'autorouting', 'on');

pause(2);
% DAC_out

caminho_sub = [novo_modelo, '/OTFS_Tx/DAC_out'];
set_param(caminho_sub, 'BackgroundColor', 'red');

% Instanciar is_zp ---
blk = [caminho_sub, '/is_zp'];
add_block('built-in/Inport', blk, 'Position', [-415, 873, -385, 887]);
set_param(blk, 'Port', '1');

% Instanciar rd_ready ---
blk = [caminho_sub, '/rd_ready'];
add_block('built-in/Inport', blk, 'Position', [-415, 823, -385, 837]);
set_param(blk, 'Port', '2');

% Instanciar s_valid ---
blk = [caminho_sub, '/s_valid'];
add_block('built-in/Inport', blk, 'Position', [-415, 718, -385, 732]);
set_param(blk, 'Port', '3');

% Instanciar data_in0 ---
blk = [caminho_sub, '/data_in0'];
add_block('built-in/Inport', blk, 'Position', [-580, 133, -550, 147]);
set_param(blk, 'Port', '4');

% Instanciar data_in1 ---
blk = [caminho_sub, '/data_in1'];
add_block('built-in/Inport', blk, 'Position', [-580, -47, -550, -33]);
set_param(blk, 'Port', '5');

% Instanciar data_in2 ---
blk = [caminho_sub, '/data_in2'];
add_block('built-in/Inport', blk, 'Position', [-580, -237, -550, -223]);
set_param(blk, 'Port', '6');

% Instanciar data_in3 ---
blk = [caminho_sub, '/data_in3'];
add_block('built-in/Inport', blk, 'Position', [-580, -417, -550, -403]);
set_param(blk, 'Port', '7');

% Instanciar data_in4 ---
blk = [caminho_sub, '/data_in4'];
add_block('built-in/Inport', blk, 'Position', [-555, -597, -525, -583]);
set_param(blk, 'Port', '8');

% Instanciar data_in5 ---
blk = [caminho_sub, '/data_in5'];
add_block('built-in/Inport', blk, 'Position', [-555, -777, -525, -763]);
set_param(blk, 'Port', '9');

% Instanciar data_in6 ---
blk = [caminho_sub, '/data_in6'];
add_block('built-in/Inport', blk, 'Position', [-555, -957, -525, -943]);
set_param(blk, 'Port', '10');

% Instanciar data_in7 ---
blk = [caminho_sub, '/data_in7'];
add_block('built-in/Inport', blk, 'Position', [-555, -1142, -525, -1128]);
set_param(blk, 'Port', '11');

% Instanciar gain ---
blk = [caminho_sub, '/gain'];
add_block('built-in/Inport', blk, 'Position', [-555, -1247, -525, -1233]);
set_param(blk, 'Port', '12');

% Instanciar m_ready ---
blk = [caminho_sub, '/m_ready'];
add_block('built-in/Inport', blk, 'Position', [-415, 778, -385, 792]);
set_param(blk, 'Port', '13');

% Instanciar 32_done ---
blk = [caminho_sub, '/32_done'];
add_block('hdlBasic/Gateway Out', blk, 'Position', [-215, 470, -185, 490]);
try set_param(blk, 'inherit_from_input', 'on'); catch; end
try set_param(blk, 'bool_to_boolean', 'off'); catch; end
try set_param(blk, 'hdl_port', 'off'); catch; end
try set_param(blk, 'rows', '1'); catch; end
try set_param(blk, 'columns', '1'); catch; end
try set_param(blk, 'UseAsDAC', 'off'); catch; end
try set_param(blk, 'DACChannel', '''1'''); catch; end
try set_param(blk, 'interface', 'None'); catch; end
try set_param(blk, 'automatic_assignment', 'on'); catch; end
try set_param(blk, 'address_offset', 'hex2dec(''00'')'); catch; end
try set_param(blk, 'intf_name', ''''''); catch; end
try set_param(blk, 'intf_description', ''''''); catch; end
try set_param(blk, 'timing_constraint', 'None'); catch; end
try set_param(blk, 'locs_specified', 'off'); catch; end
try set_param(blk, 'LOCs', '{}'); catch; end
try set_param(blk, 'io_standard', '{}'); catch; end
try set_param(blk, 'maskContainerNames', 'group4'); catch; end
try set_param(blk, 'block_config', 'sysgen:gateway_out_config'); catch; end
try set_param(blk, 'block_width_w', '590'); catch; end
try set_param(blk, 'block_height_w', '620'); catch; end
try set_param(blk, 'block_width', '620'); catch; end
try set_param(blk, 'block_height', '750'); catch; end

% Instanciar Concat ---
blk = [caminho_sub, '/Concat'];
add_block('hdlBasic/Concat', blk, 'Position', [385, -166, 415, 821]);
try set_param(blk, 'num_inputs', '8'); catch; end
try set_param(blk, 'block_config', 'sysgen:Concat_config'); catch; end

% Instanciar Concat_IFFT_Out ---
blk = [caminho_sub, '/Concat_IFFT_Out'];
add_block('hdlBasic/Concat', blk, 'Position', [-60, -1197, -30, -1048]);
try set_param(blk, 'num_inputs', '2'); catch; end
try set_param(blk, 'block_config', 'sysgen:Concat_config'); catch; end

% Instanciar Concat_IFFT_Out1 ---
blk = [caminho_sub, '/Concat_IFFT_Out1'];
add_block('hdlBasic/Concat', blk, 'Position', [-60, -1017, -30, -868]);
try set_param(blk, 'num_inputs', '2'); catch; end
try set_param(blk, 'block_config', 'sysgen:Concat_config'); catch; end

% Instanciar Concat_IFFT_Out2 ---
blk = [caminho_sub, '/Concat_IFFT_Out2'];
add_block('hdlBasic/Concat', blk, 'Position', [-60, -832, -30, -683]);
try set_param(blk, 'num_inputs', '2'); catch; end
try set_param(blk, 'block_config', 'sysgen:Concat_config'); catch; end

% Instanciar Concat_IFFT_Out3 ---
blk = [caminho_sub, '/Concat_IFFT_Out3'];
add_block('hdlBasic/Concat', blk, 'Position', [-60, -652, -30, -503]);
try set_param(blk, 'num_inputs', '2'); catch; end
try set_param(blk, 'block_config', 'sysgen:Concat_config'); catch; end

% Instanciar Concat_IFFT_Out4 ---
blk = [caminho_sub, '/Concat_IFFT_Out4'];
add_block('hdlBasic/Concat', blk, 'Position', [-60, -472, -30, -323]);
try set_param(blk, 'num_inputs', '2'); catch; end
try set_param(blk, 'block_config', 'sysgen:Concat_config'); catch; end

% Instanciar Concat_IFFT_Out5 ---
blk = [caminho_sub, '/Concat_IFFT_Out5'];
add_block('hdlBasic/Concat', blk, 'Position', [-60, -292, -30, -143]);
try set_param(blk, 'num_inputs', '2'); catch; end
try set_param(blk, 'block_config', 'sysgen:Concat_config'); catch; end

% Instanciar Concat_IFFT_Out6 ---
blk = [caminho_sub, '/Concat_IFFT_Out6'];
add_block('hdlBasic/Concat', blk, 'Position', [-60, -107, -30, 42]);
try set_param(blk, 'num_inputs', '2'); catch; end
try set_param(blk, 'block_config', 'sysgen:Concat_config'); catch; end

% Instanciar Concat_IFFT_Out7 ---
blk = [caminho_sub, '/Concat_IFFT_Out7'];
add_block('hdlBasic/Concat', blk, 'Position', [-60, 73, -30, 222]);
try set_param(blk, 'num_inputs', '2'); catch; end
try set_param(blk, 'block_config', 'sysgen:Concat_config'); catch; end

% Instanciar Constant ---
blk = [caminho_sub, '/Constant'];
add_block('hdlBasic/Constant', blk, 'Position', [-615, 632, -560, 658]);
try set_param(blk, 'const', '((M+padLen)*N)/8 -1'); catch; end
try set_param(blk, 'gui_display_data_type', 'Fixed-point'); catch; end
try set_param(blk, 'arith_type', 'Unsigned'); catch; end
try set_param(blk, 'bin_pt', '0'); catch; end
try set_param(blk, 'n_bits', str_cnst); catch; end
try set_param(blk, 'explicit_period', 'on'); catch; end
try set_param(blk, 'period', 'T_sim'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Constant_config'); catch; end

% Instanciar Constant1 ---
blk = [caminho_sub, '/Constant1'];
add_block('hdlBasic/Constant', blk, 'Position', [-425, 482, -370, 508]);
try set_param(blk, 'const', 'N'); catch; end
try set_param(blk, 'gui_display_data_type', 'Fixed-point'); catch; end
try set_param(blk, 'arith_type', 'Unsigned'); catch; end
try set_param(blk, 'bin_pt', '0'); catch; end
try set_param(blk, 'n_bits', str_N); catch; end
try set_param(blk, 'explicit_period', 'on'); catch; end
try set_param(blk, 'period', 'T_sim'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Constant_config'); catch; end

% Instanciar Counter ---
blk = [caminho_sub, '/Counter'];
add_block('hdlBasic/Counter', blk, 'Position', [-295, 545, -235, 605]);
try set_param(blk, 'cnt_type', 'Count limited'); catch; end
try set_param(blk, 'cnt_to', '((M+padLen)*N)/8 -1'); catch; end
try set_param(blk, 'operation', 'Up'); catch; end
try set_param(blk, 'start_count', '0'); catch; end
try set_param(blk, 'cnt_by_val', '1'); catch; end
try set_param(blk, 'arith_type', 'Unsigned'); catch; end
try set_param(blk, 'bin_pt', '0'); catch; end
try set_param(blk, 'n_bits', str_cnst); catch; end
try set_param(blk, 'load_pin', 'off'); catch; end
try set_param(blk, 'rst', 'off'); catch; end
try set_param(blk, 'en', 'on'); catch; end
try set_param(blk, 'explicit_period', 'Explicit'); catch; end
try set_param(blk, 'period', 'T_sim'); catch; end
try set_param(blk, 'use_behavioral_HDL', 'off'); catch; end
try set_param(blk, 'implementation', 'Fabric'); catch; end
try set_param(blk, 'use_rpm', ''); catch; end
try set_param(blk, 'xlcconfig', ''); catch; end
try set_param(blk, 'block_config', 'sysgen:Counter_config'); catch; end
try set_param(blk, 'block_width', '531'); catch; end
try set_param(blk, 'block_height', '1023'); catch; end

% Instanciar Counter1 ---
blk = [caminho_sub, '/Counter1'];
add_block('hdlBasic/Counter', blk, 'Position', [-430, 400, -370, 460]);
try set_param(blk, 'cnt_type', 'Count limited'); catch; end
try set_param(blk, 'cnt_to', 'N'); catch; end
try set_param(blk, 'operation', 'Up'); catch; end
try set_param(blk, 'start_count', '0'); catch; end
try set_param(blk, 'cnt_by_val', '1'); catch; end
try set_param(blk, 'arith_type', 'Unsigned'); catch; end
try set_param(blk, 'bin_pt', '0'); catch; end
try set_param(blk, 'n_bits', str_N); catch; end
try set_param(blk, 'load_pin', 'off'); catch; end
try set_param(blk, 'rst', 'off'); catch; end
try set_param(blk, 'en', 'on'); catch; end
try set_param(blk, 'explicit_period', 'Explicit'); catch; end
try set_param(blk, 'period', 'T_sim'); catch; end
try set_param(blk, 'use_behavioral_HDL', 'off'); catch; end
try set_param(blk, 'implementation', 'Fabric'); catch; end
try set_param(blk, 'use_rpm', ''); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Counter_config'); catch; end
try set_param(blk, 'block_width', '531'); catch; end
try set_param(blk, 'block_height', '1023'); catch; end

% Instanciar Data_ZP_Mux ---
blk = [caminho_sub, '/Data_ZP_Mux'];
add_block('hdlBasic/Mux', blk, 'Position', [265, 709, 305, 811]);
try set_param(blk, 'inputs', '2'); catch; end
try set_param(blk, 'en', 'off'); catch; end
try set_param(blk, 'latency', '0'); catch; end
try set_param(blk, 'precision', 'Full'); catch; end
try set_param(blk, 'quantization', 'Truncate'); catch; end
try set_param(blk, 'overflow', 'Wrap'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Mux_config'); catch; end

% Instanciar Data_ZP_Mux1 ---
blk = [caminho_sub, '/Data_ZP_Mux1'];
add_block('hdlBasic/Mux', blk, 'Position', [265, 584, 305, 686]);
try set_param(blk, 'inputs', '2'); catch; end
try set_param(blk, 'en', 'off'); catch; end
try set_param(blk, 'latency', '0'); catch; end
try set_param(blk, 'precision', 'Full'); catch; end
try set_param(blk, 'quantization', 'Truncate'); catch; end
try set_param(blk, 'overflow', 'Wrap'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Mux_config'); catch; end

% Instanciar Data_ZP_Mux2 ---
blk = [caminho_sub, '/Data_ZP_Mux2'];
add_block('hdlBasic/Mux', blk, 'Position', [265, 459, 305, 561]);
try set_param(blk, 'inputs', '2'); catch; end
try set_param(blk, 'en', 'off'); catch; end
try set_param(blk, 'latency', '0'); catch; end
try set_param(blk, 'precision', 'Full'); catch; end
try set_param(blk, 'arith_type', 'Unsigned'); catch; end
try set_param(blk, 'quantization', 'Truncate'); catch; end
try set_param(blk, 'overflow', 'Wrap'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Mux_config'); catch; end

% Instanciar Data_ZP_Mux3 ---
blk = [caminho_sub, '/Data_ZP_Mux3'];
add_block('hdlBasic/Mux', blk, 'Position', [265, 334, 305, 436]);
try set_param(blk, 'inputs', '2'); catch; end
try set_param(blk, 'en', 'off'); catch; end
try set_param(blk, 'latency', '0'); catch; end
try set_param(blk, 'precision', 'Full'); catch; end
try set_param(blk, 'quantization', 'Truncate'); catch; end
try set_param(blk, 'overflow', 'Wrap'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Mux_config'); catch; end

% Instanciar Data_ZP_Mux4 ---
blk = [caminho_sub, '/Data_ZP_Mux4'];
add_block('hdlBasic/Mux', blk, 'Position', [265, 209, 305, 311]);
try set_param(blk, 'inputs', '2'); catch; end
try set_param(blk, 'en', 'off'); catch; end
try set_param(blk, 'latency', '0'); catch; end
try set_param(blk, 'precision', 'Full'); catch; end
try set_param(blk, 'quantization', 'Truncate'); catch; end
try set_param(blk, 'overflow', 'Wrap'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Mux_config'); catch; end

% Instanciar Data_ZP_Mux5 ---
blk = [caminho_sub, '/Data_ZP_Mux5'];
add_block('hdlBasic/Mux', blk, 'Position', [265, 84, 305, 186]);
try set_param(blk, 'inputs', '2'); catch; end
try set_param(blk, 'en', 'off'); catch; end
try set_param(blk, 'latency', '0'); catch; end
try set_param(blk, 'precision', 'Full'); catch; end
try set_param(blk, 'quantization', 'Truncate'); catch; end
try set_param(blk, 'overflow', 'Wrap'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Mux_config'); catch; end

% Instanciar Data_ZP_Mux6 ---
blk = [caminho_sub, '/Data_ZP_Mux6'];
add_block('hdlBasic/Mux', blk, 'Position', [265, -41, 305, 61]);
try set_param(blk, 'inputs', '2'); catch; end
try set_param(blk, 'en', 'off'); catch; end
try set_param(blk, 'latency', '0'); catch; end
try set_param(blk, 'precision', 'Full'); catch; end
try set_param(blk, 'quantization', 'Truncate'); catch; end
try set_param(blk, 'overflow', 'Wrap'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Mux_config'); catch; end

% Instanciar Data_ZP_Mux7 ---
blk = [caminho_sub, '/Data_ZP_Mux7'];
add_block('hdlBasic/Mux', blk, 'Position', [265, -166, 305, -64]);
try set_param(blk, 'inputs', '2'); catch; end
try set_param(blk, 'en', 'off'); catch; end
try set_param(blk, 'latency', '0'); catch; end
try set_param(blk, 'precision', 'Full'); catch; end
try set_param(blk, 'arith_type', 'Unsigned'); catch; end
try set_param(blk, 'quantization', 'Truncate'); catch; end
try set_param(blk, 'overflow', 'Wrap'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Mux_config'); catch; end

% Instanciar First_Im ---
blk = [caminho_sub, '/First_Im'];
add_block('hdlBasic/Slice', blk, 'Position', [400, 1140, 440, 1170]);
try set_param(blk, 'nbits', '16'); catch; end
try set_param(blk, 'boolean_output', 'off'); catch; end
try set_param(blk, 'mode', 'Lower Bit Location + Width'); catch; end
try set_param(blk, 'bit1', '0'); catch; end
try set_param(blk, 'base1', 'MSB of Input'); catch; end
try set_param(blk, 'bit0', '16'); catch; end
try set_param(blk, 'base0', 'LSB of Input'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Slice_config'); catch; end

% Instanciar First_Re ---
blk = [caminho_sub, '/First_Re'];
add_block('hdlBasic/Slice', blk, 'Position', [375, 1055, 415, 1085]);
try set_param(blk, 'nbits', '16'); catch; end
try set_param(blk, 'boolean_output', 'off'); catch; end
try set_param(blk, 'mode', 'Lower Bit Location + Width'); catch; end
try set_param(blk, 'bit1', '0'); catch; end
try set_param(blk, 'base1', 'MSB of Input'); catch; end
try set_param(blk, 'bit0', '0'); catch; end
try set_param(blk, 'base0', 'LSB of Input'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Slice_config'); catch; end

% Instanciar First_Re2 ---
blk = [caminho_sub, '/First_Re2'];
add_block('hdlBasic/Slice', blk, 'Position', [395, -325, 435, -295]);
try set_param(blk, 'nbits', '16'); catch; end
try set_param(blk, 'boolean_output', 'off'); catch; end
try set_param(blk, 'mode', 'Lower Bit Location + Width'); catch; end
try set_param(blk, 'bit1', '0'); catch; end
try set_param(blk, 'base1', 'MSB of Input'); catch; end
try set_param(blk, 'bit0', '0'); catch; end
try set_param(blk, 'base0', 'LSB of Input'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Slice_config'); catch; end

% Instanciar First_Re3 ---
blk = [caminho_sub, '/First_Re3'];
add_block('hdlBasic/Slice', blk, 'Position', [645, 440, 685, 470]);
try set_param(blk, 'nbits', '16'); catch; end
try set_param(blk, 'boolean_output', 'off'); catch; end
try set_param(blk, 'mode', 'Lower Bit Location + Width'); catch; end
try set_param(blk, 'bit1', '0'); catch; end
try set_param(blk, 'base1', 'MSB of Input'); catch; end
try set_param(blk, 'bit0', '0'); catch; end
try set_param(blk, 'base0', 'LSB of Input'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Slice_config'); catch; end

% Instanciar Mux ---
blk = [caminho_sub, '/Mux'];
add_block('hdlBasic/Mux', blk, 'Position', [-35, 673, 10, 777]);
try set_param(blk, 'inputs', '2'); catch; end
try set_param(blk, 'en', 'off'); catch; end
try set_param(blk, 'latency', '0'); catch; end
try set_param(blk, 'precision', 'Full'); catch; end
try set_param(blk, 'quantization', 'Truncate'); catch; end
try set_param(blk, 'overflow', 'Wrap'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Mux_config'); catch; end

% Instanciar Real-Imag to Complex1 ---
blk = [caminho_sub, '/Real-Imag to Complex1'];
add_block('built-in/RealImagToComplex', blk, 'Position', [625, 1104, 655, 1171]);

% Instanciar Reinterpret ---
blk = [caminho_sub, '/Reinterpret'];
add_block('hdlBasic/Reinterpret', blk, 'Position', [-145, -1169, -90, -1151]);
try set_param(blk, 'force_arith_type', 'on'); catch; end
try set_param(blk, 'arith_type', 'Unsigned'); catch; end
try set_param(blk, 'force_bin_pt', 'on'); catch; end
try set_param(blk, 'bin_pt', '0'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Reinterpret_config'); catch; end

% Instanciar Reinterpret1 ---
blk = [caminho_sub, '/Reinterpret1'];
add_block('hdlBasic/Reinterpret', blk, 'Position', [-145, -804, -90, -786]);
try set_param(blk, 'force_arith_type', 'on'); catch; end
try set_param(blk, 'arith_type', 'Unsigned'); catch; end
try set_param(blk, 'force_bin_pt', 'on'); catch; end
try set_param(blk, 'bin_pt', '0'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Reinterpret_config'); catch; end

% Instanciar Reinterpret10 ---
blk = [caminho_sub, '/Reinterpret10'];
add_block('hdlBasic/Reinterpret', blk, 'Position', [-145, -916, -90, -894]);
try set_param(blk, 'force_arith_type', 'on'); catch; end
try set_param(blk, 'arith_type', 'Unsigned'); catch; end
try set_param(blk, 'force_bin_pt', 'on'); catch; end
try set_param(blk, 'bin_pt', '0'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Reinterpret_config'); catch; end

% Instanciar Reinterpret11 ---
blk = [caminho_sub, '/Reinterpret11'];
add_block('hdlBasic/Reinterpret', blk, 'Position', [-365, -931, -300, -899]);
try set_param(blk, 'force_arith_type', 'on'); catch; end
try set_param(blk, 'arith_type', 'Signed  (2''s comp)'); catch; end
try set_param(blk, 'force_bin_pt', 'on'); catch; end
try set_param(blk, 'bin_pt', '15'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Reinterpret_config'); catch; end

% Instanciar Reinterpret12 ---
blk = [caminho_sub, '/Reinterpret12'];
add_block('hdlBasic/Reinterpret', blk, 'Position', [-365, -1006, -300, -974]);
try set_param(blk, 'force_arith_type', 'on'); catch; end
try set_param(blk, 'arith_type', 'Signed  (2''s comp)'); catch; end
try set_param(blk, 'force_bin_pt', 'on'); catch; end
try set_param(blk, 'bin_pt', '15'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Reinterpret_config'); catch; end

% Instanciar Reinterpret13 ---
blk = [caminho_sub, '/Reinterpret13'];
add_block('hdlBasic/Reinterpret', blk, 'Position', [-365, -566, -300, -534]);
try set_param(blk, 'force_arith_type', 'on'); catch; end
try set_param(blk, 'arith_type', 'Signed  (2''s comp)'); catch; end
try set_param(blk, 'force_bin_pt', 'on'); catch; end
try set_param(blk, 'bin_pt', '15'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Reinterpret_config'); catch; end

% Instanciar Reinterpret14 ---
blk = [caminho_sub, '/Reinterpret14'];
add_block('hdlBasic/Reinterpret', blk, 'Position', [-365, -641, -300, -609]);
try set_param(blk, 'force_arith_type', 'on'); catch; end
try set_param(blk, 'arith_type', 'Signed  (2''s comp)'); catch; end
try set_param(blk, 'force_bin_pt', 'on'); catch; end
try set_param(blk, 'bin_pt', '15'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Reinterpret_config'); catch; end

% Instanciar Reinterpret15 ---
blk = [caminho_sub, '/Reinterpret15'];
add_block('hdlBasic/Reinterpret', blk, 'Position', [-145, -731, -90, -709]);
try set_param(blk, 'force_arith_type', 'on'); catch; end
try set_param(blk, 'arith_type', 'Unsigned'); catch; end
try set_param(blk, 'force_bin_pt', 'on'); catch; end
try set_param(blk, 'bin_pt', '0'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Reinterpret_config'); catch; end

% Instanciar Reinterpret16 ---
blk = [caminho_sub, '/Reinterpret16'];
add_block('hdlBasic/Reinterpret', blk, 'Position', [-365, -746, -300, -714]);
try set_param(blk, 'force_arith_type', 'on'); catch; end
try set_param(blk, 'arith_type', 'Signed  (2''s comp)'); catch; end
try set_param(blk, 'force_bin_pt', 'on'); catch; end
try set_param(blk, 'bin_pt', '15'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Reinterpret_config'); catch; end

% Instanciar Reinterpret17 ---
blk = [caminho_sub, '/Reinterpret17'];
add_block('hdlBasic/Reinterpret', blk, 'Position', [-145, -1096, -90, -1074]);
try set_param(blk, 'force_arith_type', 'on'); catch; end
try set_param(blk, 'arith_type', 'Unsigned'); catch; end
try set_param(blk, 'force_bin_pt', 'on'); catch; end
try set_param(blk, 'bin_pt', '0'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Reinterpret_config'); catch; end

% Instanciar Reinterpret18 ---
blk = [caminho_sub, '/Reinterpret18'];
add_block('hdlBasic/Reinterpret', blk, 'Position', [-365, -821, -300, -789]);
try set_param(blk, 'force_arith_type', 'on'); catch; end
try set_param(blk, 'arith_type', 'Signed  (2''s comp)'); catch; end
try set_param(blk, 'force_bin_pt', 'on'); catch; end
try set_param(blk, 'bin_pt', '15'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Reinterpret_config'); catch; end

% Instanciar Reinterpret19 ---
blk = [caminho_sub, '/Reinterpret19'];
add_block('hdlBasic/Reinterpret', blk, 'Position', [-145, -624, -90, -606]);
try set_param(blk, 'force_arith_type', 'on'); catch; end
try set_param(blk, 'arith_type', 'Unsigned'); catch; end
try set_param(blk, 'force_bin_pt', 'on'); catch; end
try set_param(blk, 'bin_pt', '0'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Reinterpret_config'); catch; end

% Instanciar Reinterpret2 ---
blk = [caminho_sub, '/Reinterpret2'];
add_block('hdlBasic/Reinterpret', blk, 'Position', [-145, -551, -90, -529]);
try set_param(blk, 'force_arith_type', 'on'); catch; end
try set_param(blk, 'arith_type', 'Unsigned'); catch; end
try set_param(blk, 'force_bin_pt', 'on'); catch; end
try set_param(blk, 'bin_pt', '0'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Reinterpret_config'); catch; end

% Instanciar Reinterpret20 ---
blk = [caminho_sub, '/Reinterpret20'];
add_block('hdlBasic/Reinterpret', blk, 'Position', [-145, -444, -90, -426]);
try set_param(blk, 'force_arith_type', 'on'); catch; end
try set_param(blk, 'arith_type', 'Unsigned'); catch; end
try set_param(blk, 'force_bin_pt', 'on'); catch; end
try set_param(blk, 'bin_pt', '0'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Reinterpret_config'); catch; end

% Instanciar Reinterpret21 ---
blk = [caminho_sub, '/Reinterpret21'];
add_block('hdlBasic/Reinterpret', blk, 'Position', [-145, -79, -90, -61]);
try set_param(blk, 'force_arith_type', 'on'); catch; end
try set_param(blk, 'arith_type', 'Unsigned'); catch; end
try set_param(blk, 'force_bin_pt', 'on'); catch; end
try set_param(blk, 'bin_pt', '0'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Reinterpret_config'); catch; end

% Instanciar Reinterpret22 ---
blk = [caminho_sub, '/Reinterpret22'];
add_block('hdlBasic/Reinterpret', blk, 'Position', [-145, -191, -90, -169]);
try set_param(blk, 'force_arith_type', 'on'); catch; end
try set_param(blk, 'arith_type', 'Unsigned'); catch; end
try set_param(blk, 'force_bin_pt', 'on'); catch; end
try set_param(blk, 'bin_pt', '0'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Reinterpret_config'); catch; end

% Instanciar Reinterpret23 ---
blk = [caminho_sub, '/Reinterpret23'];
add_block('hdlBasic/Reinterpret', blk, 'Position', [-365, -206, -300, -174]);
try set_param(blk, 'force_arith_type', 'on'); catch; end
try set_param(blk, 'arith_type', 'Signed  (2''s comp)'); catch; end
try set_param(blk, 'force_bin_pt', 'on'); catch; end
try set_param(blk, 'bin_pt', '15'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Reinterpret_config'); catch; end

% Instanciar Reinterpret24 ---
blk = [caminho_sub, '/Reinterpret24'];
add_block('hdlBasic/Reinterpret', blk, 'Position', [-365, -281, -300, -249]);
try set_param(blk, 'force_arith_type', 'on'); catch; end
try set_param(blk, 'arith_type', 'Signed  (2''s comp)'); catch; end
try set_param(blk, 'force_bin_pt', 'on'); catch; end
try set_param(blk, 'bin_pt', '15'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Reinterpret_config'); catch; end

% Instanciar Reinterpret25 ---
blk = [caminho_sub, '/Reinterpret25'];
add_block('hdlBasic/Reinterpret', blk, 'Position', [-365, 159, -300, 191]);
try set_param(blk, 'force_arith_type', 'on'); catch; end
try set_param(blk, 'arith_type', 'Signed  (2''s comp)'); catch; end
try set_param(blk, 'force_bin_pt', 'on'); catch; end
try set_param(blk, 'bin_pt', '15'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Reinterpret_config'); catch; end

% Instanciar Reinterpret26 ---
blk = [caminho_sub, '/Reinterpret26'];
add_block('hdlBasic/Reinterpret', blk, 'Position', [-365, 84, -300, 116]);
try set_param(blk, 'force_arith_type', 'on'); catch; end
try set_param(blk, 'arith_type', 'Signed  (2''s comp)'); catch; end
try set_param(blk, 'force_bin_pt', 'on'); catch; end
try set_param(blk, 'bin_pt', '15'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Reinterpret_config'); catch; end

% Instanciar Reinterpret27 ---
blk = [caminho_sub, '/Reinterpret27'];
add_block('hdlBasic/Reinterpret', blk, 'Position', [-145, -6, -90, 16]);
try set_param(blk, 'force_arith_type', 'on'); catch; end
try set_param(blk, 'arith_type', 'Unsigned'); catch; end
try set_param(blk, 'force_bin_pt', 'on'); catch; end
try set_param(blk, 'bin_pt', '0'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Reinterpret_config'); catch; end

% Instanciar Reinterpret28 ---
blk = [caminho_sub, '/Reinterpret28'];
add_block('hdlBasic/Reinterpret', blk, 'Position', [-365, -21, -300, 11]);
try set_param(blk, 'force_arith_type', 'on'); catch; end
try set_param(blk, 'arith_type', 'Signed  (2''s comp)'); catch; end
try set_param(blk, 'force_bin_pt', 'on'); catch; end
try set_param(blk, 'bin_pt', '15'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Reinterpret_config'); catch; end

% Instanciar Reinterpret29 ---
blk = [caminho_sub, '/Reinterpret29'];
add_block('hdlBasic/Reinterpret', blk, 'Position', [-145, -371, -90, -349]);
try set_param(blk, 'force_arith_type', 'on'); catch; end
try set_param(blk, 'arith_type', 'Unsigned'); catch; end
try set_param(blk, 'force_bin_pt', 'on'); catch; end
try set_param(blk, 'bin_pt', '0'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Reinterpret_config'); catch; end

% Instanciar Reinterpret3 ---
blk = [caminho_sub, '/Reinterpret3'];
add_block('hdlBasic/Reinterpret', blk, 'Position', [460, -326, 525, -294]);
try set_param(blk, 'force_arith_type', 'on'); catch; end
try set_param(blk, 'arith_type', 'Signed  (2''s comp)'); catch; end
try set_param(blk, 'force_bin_pt', 'on'); catch; end
try set_param(blk, 'bin_pt', '15'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Reinterpret_config'); catch; end

% Instanciar Reinterpret30 ---
blk = [caminho_sub, '/Reinterpret30'];
add_block('hdlBasic/Reinterpret', blk, 'Position', [-365, -96, -300, -64]);
try set_param(blk, 'force_arith_type', 'on'); catch; end
try set_param(blk, 'arith_type', 'Signed  (2''s comp)'); catch; end
try set_param(blk, 'force_bin_pt', 'on'); catch; end
try set_param(blk, 'bin_pt', '15'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Reinterpret_config'); catch; end

% Instanciar Reinterpret31 ---
blk = [caminho_sub, '/Reinterpret31'];
add_block('hdlBasic/Reinterpret', blk, 'Position', [-145, 101, -90, 119]);
try set_param(blk, 'force_arith_type', 'on'); catch; end
try set_param(blk, 'arith_type', 'Unsigned'); catch; end
try set_param(blk, 'force_bin_pt', 'on'); catch; end
try set_param(blk, 'bin_pt', '0'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Reinterpret_config'); catch; end

% Instanciar Reinterpret32 ---
blk = [caminho_sub, '/Reinterpret32'];
add_block('hdlBasic/Reinterpret', blk, 'Position', [-145, 174, -90, 196]);
try set_param(blk, 'force_arith_type', 'on'); catch; end
try set_param(blk, 'arith_type', 'Unsigned'); catch; end
try set_param(blk, 'force_bin_pt', 'on'); catch; end
try set_param(blk, 'bin_pt', '0'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Reinterpret_config'); catch; end

% Instanciar Reinterpret33 ---
blk = [caminho_sub, '/Reinterpret33'];
add_block('hdlBasic/Reinterpret', blk, 'Position', [-365, -386, -300, -354]);
try set_param(blk, 'force_arith_type', 'on'); catch; end
try set_param(blk, 'arith_type', 'Signed  (2''s comp)'); catch; end
try set_param(blk, 'force_bin_pt', 'on'); catch; end
try set_param(blk, 'bin_pt', '15'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Reinterpret_config'); catch; end

% Instanciar Reinterpret34 ---
blk = [caminho_sub, '/Reinterpret34'];
add_block('hdlBasic/Reinterpret', blk, 'Position', [-365, -461, -300, -429]);
try set_param(blk, 'force_arith_type', 'on'); catch; end
try set_param(blk, 'arith_type', 'Signed  (2''s comp)'); catch; end
try set_param(blk, 'force_bin_pt', 'on'); catch; end
try set_param(blk, 'bin_pt', '15'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Reinterpret_config'); catch; end

% Instanciar Reinterpret35 ---
blk = [caminho_sub, '/Reinterpret35'];
add_block('hdlBasic/Reinterpret', blk, 'Position', [-145, -264, -90, -246]);
try set_param(blk, 'force_arith_type', 'on'); catch; end
try set_param(blk, 'arith_type', 'Unsigned'); catch; end
try set_param(blk, 'force_bin_pt', 'on'); catch; end
try set_param(blk, 'bin_pt', '0'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Reinterpret_config'); catch; end

% Instanciar Reinterpret4 ---
blk = [caminho_sub, '/Reinterpret4'];
add_block('hdlBasic/Reinterpret', blk, 'Position', [440, 1054, 505, 1086]);
try set_param(blk, 'force_arith_type', 'on'); catch; end
try set_param(blk, 'arith_type', 'Signed  (2''s comp)'); catch; end
try set_param(blk, 'force_bin_pt', 'on'); catch; end
try set_param(blk, 'bin_pt', '15'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Reinterpret_config'); catch; end

% Instanciar Reinterpret5 ---
blk = [caminho_sub, '/Reinterpret5'];
add_block('hdlBasic/Reinterpret', blk, 'Position', [465, 1139, 530, 1171]);
try set_param(blk, 'force_arith_type', 'on'); catch; end
try set_param(blk, 'arith_type', 'Signed  (2''s comp)'); catch; end
try set_param(blk, 'force_bin_pt', 'on'); catch; end
try set_param(blk, 'bin_pt', '15'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Reinterpret_config'); catch; end

% Instanciar Reinterpret6 ---
blk = [caminho_sub, '/Reinterpret6'];
add_block('hdlBasic/Reinterpret', blk, 'Position', [710, 439, 775, 471]);
try set_param(blk, 'force_arith_type', 'on'); catch; end
try set_param(blk, 'arith_type', 'Signed  (2''s comp)'); catch; end
try set_param(blk, 'force_bin_pt', 'on'); catch; end
try set_param(blk, 'bin_pt', '15'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Reinterpret_config'); catch; end

% Instanciar Reinterpret7 ---
blk = [caminho_sub, '/Reinterpret7'];
add_block('hdlBasic/Reinterpret', blk, 'Position', [-365, -1111, -300, -1079]);
try set_param(blk, 'force_arith_type', 'on'); catch; end
try set_param(blk, 'arith_type', 'Signed  (2''s comp)'); catch; end
try set_param(blk, 'force_bin_pt', 'on'); catch; end
try set_param(blk, 'bin_pt', '15'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Reinterpret_config'); catch; end

% Instanciar Reinterpret8 ---
blk = [caminho_sub, '/Reinterpret8'];
add_block('hdlBasic/Reinterpret', blk, 'Position', [-365, -1186, -300, -1154]);
try set_param(blk, 'force_arith_type', 'on'); catch; end
try set_param(blk, 'arith_type', 'Signed  (2''s comp)'); catch; end
try set_param(blk, 'force_bin_pt', 'on'); catch; end
try set_param(blk, 'bin_pt', '15'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Reinterpret_config'); catch; end

% Instanciar Reinterpret9 ---
blk = [caminho_sub, '/Reinterpret9'];
add_block('hdlBasic/Reinterpret', blk, 'Position', [-145, -989, -90, -971]);
try set_param(blk, 'force_arith_type', 'on'); catch; end
try set_param(blk, 'arith_type', 'Unsigned'); catch; end
try set_param(blk, 'force_bin_pt', 'on'); catch; end
try set_param(blk, 'bin_pt', '0'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Reinterpret_config'); catch; end

% Instanciar Relational ---
blk = [caminho_sub, '/Relational'];
add_block('hdlBasic/Relational', blk, 'Position', [-505, 602, -450, 658]);
try set_param(blk, 'mode', 'a=b'); catch; end
try set_param(blk, 'op_type', 'Bool'); catch; end
try set_param(blk, 'en', 'off'); catch; end
try set_param(blk, 'latency', '0'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Relational_config'); catch; end

% Instanciar Relational1 ---
blk = [caminho_sub, '/Relational1'];
add_block('hdlBasic/Relational', blk, 'Position', [-315, 452, -260, 508]);
try set_param(blk, 'mode', 'a=b'); catch; end
try set_param(blk, 'op_type', 'Bool'); catch; end
try set_param(blk, 'en', 'off'); catch; end
try set_param(blk, 'latency', '0'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Relational_config'); catch; end

% Instanciar ZP ---
blk = [caminho_sub, '/ZP'];
add_block('hdlBasic/Constant', blk, 'Position', [95, 749, 130, 771]);
try set_param(blk, 'const', '0'); catch; end
try set_param(blk, 'gui_display_data_type', 'Fixed-point'); catch; end
try set_param(blk, 'arith_type', 'Unsigned'); catch; end
try set_param(blk, 'bin_pt', '0'); catch; end
try set_param(blk, 'n_bits', '32'); catch; end
try set_param(blk, 'explicit_period', 'on'); catch; end
try set_param(blk, 'period', 'T_sim'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Constant_config'); catch; end

% Instanciar cte ---
blk = [caminho_sub, '/cte'];
add_block('hdlBasic/Gateway Out', blk, 'Position', [-125, 395, -95, 415]);
try set_param(blk, 'inherit_from_input', 'off'); catch; end
try set_param(blk, 'bool_to_boolean', 'off'); catch; end
try set_param(blk, 'hdl_port', 'off'); catch; end
try set_param(blk, 'rows', '1'); catch; end
try set_param(blk, 'columns', '1'); catch; end
try set_param(blk, 'UseAsDAC', 'off'); catch; end
try set_param(blk, 'DACChannel', '''1'''); catch; end
try set_param(blk, 'interface', 'None'); catch; end
try set_param(blk, 'automatic_assignment', 'on'); catch; end
try set_param(blk, 'address_offset', 'hex2dec(''00'')'); catch; end
try set_param(blk, 'intf_name', ''''''); catch; end
try set_param(blk, 'intf_description', ''''''); catch; end
try set_param(blk, 'timing_constraint', 'None'); catch; end
try set_param(blk, 'locs_specified', 'off'); catch; end
try set_param(blk, 'LOCs', '{}'); catch; end
try set_param(blk, 'io_standard', '{}'); catch; end
try set_param(blk, 'sginterface', ''); catch; end
try set_param(blk, 'maskContainerNames', 'group4'); catch; end
try set_param(blk, 'block_config', 'sysgen:gateway_out_config'); catch; end
try set_param(blk, 'block_width_w', '590'); catch; end
try set_param(blk, 'block_height_w', '620'); catch; end
try set_param(blk, 'block_width', '620'); catch; end
try set_param(blk, 'block_height', '750'); catch; end

% Instanciar dac_im_out0 ---
blk = [caminho_sub, '/dac_im_out0'];
add_block('hdlBasic/Gateway Out', blk, 'Position', [555, 1145, 585, 1165]);
try set_param(blk, 'inherit_from_input', 'off'); catch; end
try set_param(blk, 'bool_to_boolean', 'off'); catch; end
try set_param(blk, 'hdl_port', 'on'); catch; end
try set_param(blk, 'rows', '1'); catch; end
try set_param(blk, 'columns', '1'); catch; end
try set_param(blk, 'UseAsDAC', 'off'); catch; end
try set_param(blk, 'DACChannel', '''1'''); catch; end
try set_param(blk, 'interface', 'None'); catch; end
try set_param(blk, 'automatic_assignment', 'on'); catch; end
try set_param(blk, 'address_offset', 'hex2dec(''00'')'); catch; end
try set_param(blk, 'intf_name', ''''''); catch; end
try set_param(blk, 'intf_description', ''''''); catch; end
try set_param(blk, 'timing_constraint', 'None'); catch; end
try set_param(blk, 'locs_specified', 'off'); catch; end
try set_param(blk, 'LOCs', '{}'); catch; end
try set_param(blk, 'io_standard', '{}'); catch; end
try set_param(blk, 'sginterface', ''); catch; end
try set_param(blk, 'maskContainerNames', 'group4'); catch; end
try set_param(blk, 'block_config', 'sysgen:gateway_out_config'); catch; end
try set_param(blk, 'block_width_w', '590'); catch; end
try set_param(blk, 'block_height_w', '620'); catch; end
try set_param(blk, 'block_width', '620'); catch; end
try set_param(blk, 'block_height', '750'); catch; end

% Instanciar dac_not_zp ---
blk = [caminho_sub, '/dac_not_zp'];
add_block('hdlBasic/Gateway Out', blk, 'Position', [-95, 920, -65, 940]);
set_param(blk, 'Orientation', 'down');
try set_param(blk, 'inherit_from_input', 'on'); catch; end
try set_param(blk, 'bool_to_boolean', 'off'); catch; end
try set_param(blk, 'hdl_port', 'off'); catch; end
try set_param(blk, 'rows', '1'); catch; end
try set_param(blk, 'columns', '1'); catch; end
try set_param(blk, 'UseAsDAC', 'off'); catch; end
try set_param(blk, 'DACChannel', '''1'''); catch; end
try set_param(blk, 'interface', 'None'); catch; end
try set_param(blk, 'automatic_assignment', 'on'); catch; end
try set_param(blk, 'address_offset', 'hex2dec(''00'')'); catch; end
try set_param(blk, 'intf_name', ''''''); catch; end
try set_param(blk, 'intf_description', ''''''); catch; end
try set_param(blk, 'timing_constraint', 'None'); catch; end
try set_param(blk, 'locs_specified', 'off'); catch; end
try set_param(blk, 'LOCs', '{}'); catch; end
try set_param(blk, 'io_standard', '{}'); catch; end
try set_param(blk, 'sginterface', ''); catch; end
try set_param(blk, 'maskContainerNames', 'group4'); catch; end
try set_param(blk, 'block_config', 'sysgen:gateway_out_config'); catch; end
try set_param(blk, 'block_width_w', '590'); catch; end
try set_param(blk, 'block_height_w', '620'); catch; end
try set_param(blk, 'block_width', '620'); catch; end
try set_param(blk, 'block_height', '750'); catch; end

% Instanciar dac_re_out0 ---
blk = [caminho_sub, '/dac_re_out0'];
add_block('hdlBasic/Gateway Out', blk, 'Position', [530, 1060, 560, 1080]);
try set_param(blk, 'inherit_from_input', 'off'); catch; end
try set_param(blk, 'bool_to_boolean', 'off'); catch; end
try set_param(blk, 'hdl_port', 'on'); catch; end
try set_param(blk, 'rows', '1'); catch; end
try set_param(blk, 'columns', '1'); catch; end
try set_param(blk, 'UseAsDAC', 'off'); catch; end
try set_param(blk, 'DACChannel', '''1'''); catch; end
try set_param(blk, 'interface', 'None'); catch; end
try set_param(blk, 'automatic_assignment', 'on'); catch; end
try set_param(blk, 'address_offset', 'hex2dec(''00'')'); catch; end
try set_param(blk, 'intf_name', ''''''); catch; end
try set_param(blk, 'intf_description', ''''''); catch; end
try set_param(blk, 'timing_constraint', 'None'); catch; end
try set_param(blk, 'locs_specified', 'off'); catch; end
try set_param(blk, 'LOCs', '{}'); catch; end
try set_param(blk, 'io_standard', '{}'); catch; end
try set_param(blk, 'sginterface', ''); catch; end
try set_param(blk, 'maskContainerNames', 'group4'); catch; end
try set_param(blk, 'block_config', 'sysgen:gateway_out_config'); catch; end
try set_param(blk, 'block_width_w', '590'); catch; end
try set_param(blk, 'block_height_w', '620'); catch; end
try set_param(blk, 'block_width', '620'); catch; end
try set_param(blk, 'block_height', '750'); catch; end

% Instanciar dac_re_out1 ---
blk = [caminho_sub, '/dac_re_out1'];
add_block('hdlBasic/Gateway Out', blk, 'Position', [800, 445, 830, 465]);
try set_param(blk, 'inherit_from_input', 'off'); catch; end
try set_param(blk, 'bool_to_boolean', 'off'); catch; end
try set_param(blk, 'hdl_port', 'off'); catch; end
try set_param(blk, 'rows', '1'); catch; end
try set_param(blk, 'columns', '1'); catch; end
try set_param(blk, 'UseAsDAC', 'off'); catch; end
try set_param(blk, 'DACChannel', '''1'''); catch; end
try set_param(blk, 'interface', 'None'); catch; end
try set_param(blk, 'automatic_assignment', 'on'); catch; end
try set_param(blk, 'address_offset', 'hex2dec(''00'')'); catch; end
try set_param(blk, 'intf_name', ''''''); catch; end
try set_param(blk, 'intf_description', ''''''); catch; end
try set_param(blk, 'timing_constraint', 'None'); catch; end
try set_param(blk, 'locs_specified', 'off'); catch; end
try set_param(blk, 'LOCs', '{}'); catch; end
try set_param(blk, 'io_standard', '{}'); catch; end
try set_param(blk, 'sginterface', ''); catch; end
try set_param(blk, 'maskContainerNames', 'group4'); catch; end
try set_param(blk, 'block_config', 'sysgen:gateway_out_config'); catch; end
try set_param(blk, 'block_width_w', '590'); catch; end
try set_param(blk, 'block_height_w', '620'); catch; end
try set_param(blk, 'block_width', '620'); catch; end
try set_param(blk, 'block_height', '750'); catch; end

% Instanciar dac_re_out7 ---
blk = [caminho_sub, '/dac_re_out7'];
add_block('hdlBasic/Gateway Out', blk, 'Position', [550, -320, 580, -300]);
try set_param(blk, 'inherit_from_input', 'off'); catch; end
try set_param(blk, 'bool_to_boolean', 'off'); catch; end
try set_param(blk, 'hdl_port', 'on'); catch; end
try set_param(blk, 'rows', '1'); catch; end
try set_param(blk, 'columns', '1'); catch; end
try set_param(blk, 'UseAsDAC', 'off'); catch; end
try set_param(blk, 'DACChannel', '''1'''); catch; end
try set_param(blk, 'interface', 'None'); catch; end
try set_param(blk, 'automatic_assignment', 'on'); catch; end
try set_param(blk, 'address_offset', 'hex2dec(''00'')'); catch; end
try set_param(blk, 'intf_name', ''''''); catch; end
try set_param(blk, 'intf_description', ''''''); catch; end
try set_param(blk, 'timing_constraint', 'None'); catch; end
try set_param(blk, 'locs_specified', 'off'); catch; end
try set_param(blk, 'LOCs', '{}'); catch; end
try set_param(blk, 'io_standard', '{}'); catch; end
try set_param(blk, 'sginterface', ''); catch; end
try set_param(blk, 'maskContainerNames', 'group4'); catch; end
try set_param(blk, 'block_config', 'sysgen:gateway_out_config'); catch; end
try set_param(blk, 'block_width_w', '590'); catch; end
try set_param(blk, 'block_height_w', '620'); catch; end
try set_param(blk, 'block_width', '620'); catch; end
try set_param(blk, 'block_height', '750'); catch; end

% Instanciar dac_re_out_prev ---
blk = [caminho_sub, '/dac_re_out_prev'];
add_block('hdlBasic/Gateway Out', blk, 'Position', [-280, 270, -250, 290]);
try set_param(blk, 'inherit_from_input', 'off'); catch; end
try set_param(blk, 'bool_to_boolean', 'off'); catch; end
try set_param(blk, 'hdl_port', 'off'); catch; end
try set_param(blk, 'rows', '1'); catch; end
try set_param(blk, 'columns', '1'); catch; end
try set_param(blk, 'UseAsDAC', 'off'); catch; end
try set_param(blk, 'DACChannel', '''1'''); catch; end
try set_param(blk, 'interface', 'None'); catch; end
try set_param(blk, 'automatic_assignment', 'on'); catch; end
try set_param(blk, 'address_offset', 'hex2dec(''00'')'); catch; end
try set_param(blk, 'intf_name', ''''''); catch; end
try set_param(blk, 'intf_description', ''''''); catch; end
try set_param(blk, 'timing_constraint', 'None'); catch; end
try set_param(blk, 'locs_specified', 'off'); catch; end
try set_param(blk, 'LOCs', '{}'); catch; end
try set_param(blk, 'io_standard', '{}'); catch; end
try set_param(blk, 'sginterface', ''); catch; end
try set_param(blk, 'maskContainerNames', 'group4'); catch; end
try set_param(blk, 'block_config', 'sysgen:gateway_out_config'); catch; end
try set_param(blk, 'block_width_w', '590'); catch; end
try set_param(blk, 'block_height_w', '620'); catch; end
try set_param(blk, 'block_width', '620'); catch; end
try set_param(blk, 'block_height', '750'); catch; end

% Instanciar data_mux_sel ---
blk = [caminho_sub, '/data_mux_sel'];
add_block('hdlBasic/Gateway Out', blk, 'Position', [10, 920, 40, 940]);
set_param(blk, 'Orientation', 'down');
try set_param(blk, 'inherit_from_input', 'off'); catch; end
try set_param(blk, 'bool_to_boolean', 'off'); catch; end
try set_param(blk, 'hdl_port', 'off'); catch; end
try set_param(blk, 'rows', '1'); catch; end
try set_param(blk, 'columns', '1'); catch; end
try set_param(blk, 'UseAsDAC', 'off'); catch; end
try set_param(blk, 'DACChannel', '''1'''); catch; end
try set_param(blk, 'interface', 'None'); catch; end
try set_param(blk, 'automatic_assignment', 'on'); catch; end
try set_param(blk, 'address_offset', 'hex2dec(''00'')'); catch; end
try set_param(blk, 'intf_name', ''''''); catch; end
try set_param(blk, 'intf_description', ''''''); catch; end
try set_param(blk, 'timing_constraint', 'None'); catch; end
try set_param(blk, 'locs_specified', 'off'); catch; end
try set_param(blk, 'LOCs', '{}'); catch; end
try set_param(blk, 'io_standard', '{}'); catch; end
try set_param(blk, 'sginterface', ''); catch; end
try set_param(blk, 'maskContainerNames', 'group4'); catch; end
try set_param(blk, 'block_config', 'sysgen:gateway_out_config'); catch; end
try set_param(blk, 'block_width_w', '590'); catch; end
try set_param(blk, 'block_height_w', '620'); catch; end
try set_param(blk, 'block_width', '620'); catch; end
try set_param(blk, 'block_height', '750'); catch; end

% Instanciar im_1 ---
blk = [caminho_sub, '/im_1'];
add_block('hdlBasic/Slice', blk, 'Position', [-430, -1005, -390, -975]);
try set_param(blk, 'nbits', '16'); catch; end
try set_param(blk, 'boolean_output', 'off'); catch; end
try set_param(blk, 'mode', 'Lower Bit Location + Width'); catch; end
try set_param(blk, 'bit1', '0'); catch; end
try set_param(blk, 'base1', 'MSB of Input'); catch; end
try set_param(blk, 'bit0', '16'); catch; end
try set_param(blk, 'base0', 'LSB of Input'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Slice_config'); catch; end

% Instanciar im_2 ---
blk = [caminho_sub, '/im_2'];
add_block('hdlBasic/Slice', blk, 'Position', [-430, -640, -390, -610]);
try set_param(blk, 'nbits', '16'); catch; end
try set_param(blk, 'boolean_output', 'off'); catch; end
try set_param(blk, 'mode', 'Lower Bit Location + Width'); catch; end
try set_param(blk, 'bit1', '0'); catch; end
try set_param(blk, 'base1', 'MSB of Input'); catch; end
try set_param(blk, 'bit0', '16'); catch; end
try set_param(blk, 'base0', 'LSB of Input'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Slice_config'); catch; end

% Instanciar im_3 ---
blk = [caminho_sub, '/im_3'];
add_block('hdlBasic/Slice', blk, 'Position', [-430, -820, -390, -790]);
try set_param(blk, 'nbits', '16'); catch; end
try set_param(blk, 'boolean_output', 'off'); catch; end
try set_param(blk, 'mode', 'Lower Bit Location + Width'); catch; end
try set_param(blk, 'bit1', '0'); catch; end
try set_param(blk, 'base1', 'MSB of Input'); catch; end
try set_param(blk, 'bit0', '16'); catch; end
try set_param(blk, 'base0', 'LSB of Input'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Slice_config'); catch; end

% Instanciar im_4 ---
blk = [caminho_sub, '/im_4'];
add_block('hdlBasic/Slice', blk, 'Position', [-430, -280, -390, -250]);
try set_param(blk, 'nbits', '16'); catch; end
try set_param(blk, 'boolean_output', 'off'); catch; end
try set_param(blk, 'mode', 'Lower Bit Location + Width'); catch; end
try set_param(blk, 'bit1', '0'); catch; end
try set_param(blk, 'base1', 'MSB of Input'); catch; end
try set_param(blk, 'bit0', '16'); catch; end
try set_param(blk, 'base0', 'LSB of Input'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Slice_config'); catch; end

% Instanciar im_5 ---
blk = [caminho_sub, '/im_5'];
add_block('hdlBasic/Slice', blk, 'Position', [-430, 85, -390, 115]);
try set_param(blk, 'nbits', '16'); catch; end
try set_param(blk, 'boolean_output', 'off'); catch; end
try set_param(blk, 'mode', 'Lower Bit Location + Width'); catch; end
try set_param(blk, 'bit1', '0'); catch; end
try set_param(blk, 'base1', 'MSB of Input'); catch; end
try set_param(blk, 'bit0', '16'); catch; end
try set_param(blk, 'base0', 'LSB of Input'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Slice_config'); catch; end

% Instanciar im_6 ---
blk = [caminho_sub, '/im_6'];
add_block('hdlBasic/Slice', blk, 'Position', [-430, -95, -390, -65]);
try set_param(blk, 'nbits', '16'); catch; end
try set_param(blk, 'boolean_output', 'off'); catch; end
try set_param(blk, 'mode', 'Lower Bit Location + Width'); catch; end
try set_param(blk, 'bit1', '0'); catch; end
try set_param(blk, 'base1', 'MSB of Input'); catch; end
try set_param(blk, 'bit0', '16'); catch; end
try set_param(blk, 'base0', 'LSB of Input'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Slice_config'); catch; end

% Instanciar im_7 ---
blk = [caminho_sub, '/im_7'];
add_block('hdlBasic/Slice', blk, 'Position', [-430, -1185, -390, -1155]);
try set_param(blk, 'nbits', '16'); catch; end
try set_param(blk, 'boolean_output', 'off'); catch; end
try set_param(blk, 'mode', 'Lower Bit Location + Width'); catch; end
try set_param(blk, 'bit1', '0'); catch; end
try set_param(blk, 'base1', 'MSB of Input'); catch; end
try set_param(blk, 'bit0', '16'); catch; end
try set_param(blk, 'base0', 'LSB of Input'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Slice_config'); catch; end

% Instanciar im_8 ---
blk = [caminho_sub, '/im_8'];
add_block('hdlBasic/Slice', blk, 'Position', [-430, -460, -390, -430]);
try set_param(blk, 'nbits', '16'); catch; end
try set_param(blk, 'boolean_output', 'off'); catch; end
try set_param(blk, 'mode', 'Lower Bit Location + Width'); catch; end
try set_param(blk, 'bit1', '0'); catch; end
try set_param(blk, 'base1', 'MSB of Input'); catch; end
try set_param(blk, 'bit0', '16'); catch; end
try set_param(blk, 'base0', 'LSB of Input'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Slice_config'); catch; end

% Instanciar is_zpad ---
blk = [caminho_sub, '/is_zpad'];
add_block('hdlBasic/Gateway Out', blk, 'Position', [-390, 985, -360, 1005]);
set_param(blk, 'Orientation', 'down');
try set_param(blk, 'inherit_from_input', 'on'); catch; end
try set_param(blk, 'bool_to_boolean', 'off'); catch; end
try set_param(blk, 'hdl_port', 'off'); catch; end
try set_param(blk, 'rows', '1'); catch; end
try set_param(blk, 'columns', '1'); catch; end
try set_param(blk, 'UseAsDAC', 'off'); catch; end
try set_param(blk, 'DACChannel', '''1'''); catch; end
try set_param(blk, 'interface', 'None'); catch; end
try set_param(blk, 'automatic_assignment', 'on'); catch; end
try set_param(blk, 'address_offset', 'hex2dec(''00'')'); catch; end
try set_param(blk, 'intf_name', ''''''); catch; end
try set_param(blk, 'intf_description', ''''''); catch; end
try set_param(blk, 'timing_constraint', 'None'); catch; end
try set_param(blk, 'locs_specified', 'off'); catch; end
try set_param(blk, 'LOCs', '{}'); catch; end
try set_param(blk, 'io_standard', '{}'); catch; end
try set_param(blk, 'sginterface', ''); catch; end
try set_param(blk, 'maskContainerNames', 'group4'); catch; end
try set_param(blk, 'block_config', 'sysgen:gateway_out_config'); catch; end
try set_param(blk, 'block_width_w', '590'); catch; end
try set_param(blk, 'block_height_w', '620'); catch; end
try set_param(blk, 'block_width', '620'); catch; end
try set_param(blk, 'block_height', '750'); catch; end

% Instanciar is_zpad1 ---
blk = [caminho_sub, '/is_zpad1'];
add_block('hdlBasic/Gateway Out', blk, 'Position', [-95, 590, -65, 610]);
set_param(blk, 'Orientation', 'up');
try set_param(blk, 'inherit_from_input', 'on'); catch; end
try set_param(blk, 'bool_to_boolean', 'off'); catch; end
try set_param(blk, 'hdl_port', 'off'); catch; end
try set_param(blk, 'rows', '1'); catch; end
try set_param(blk, 'columns', '1'); catch; end
try set_param(blk, 'UseAsDAC', 'off'); catch; end
try set_param(blk, 'DACChannel', '''1'''); catch; end
try set_param(blk, 'interface', 'None'); catch; end
try set_param(blk, 'automatic_assignment', 'on'); catch; end
try set_param(blk, 'address_offset', 'hex2dec(''00'')'); catch; end
try set_param(blk, 'intf_name', ''''''); catch; end
try set_param(blk, 'intf_description', ''''''); catch; end
try set_param(blk, 'timing_constraint', 'None'); catch; end
try set_param(blk, 'locs_specified', 'off'); catch; end
try set_param(blk, 'LOCs', '{}'); catch; end
try set_param(blk, 'io_standard', '{}'); catch; end
try set_param(blk, 'sginterface', ''); catch; end
try set_param(blk, 'maskContainerNames', 'group4'); catch; end
try set_param(blk, 'block_config', 'sysgen:gateway_out_config'); catch; end
try set_param(blk, 'block_width_w', '590'); catch; end
try set_param(blk, 'block_height_w', '620'); catch; end
try set_param(blk, 'block_width', '620'); catch; end
try set_param(blk, 'block_height', '750'); catch; end

% Instanciar matrix_sent ---
blk = [caminho_sub, '/matrix_sent'];
add_block('hdlBasic/Gateway Out', blk, 'Position', [-155, 535, -125, 555]);
set_param(blk, 'Orientation', 'up');
try set_param(blk, 'inherit_from_input', 'on'); catch; end
try set_param(blk, 'bool_to_boolean', 'off'); catch; end
try set_param(blk, 'hdl_port', 'off'); catch; end
try set_param(blk, 'rows', '1'); catch; end
try set_param(blk, 'columns', '1'); catch; end
try set_param(blk, 'UseAsDAC', 'off'); catch; end
try set_param(blk, 'DACChannel', '''1'''); catch; end
try set_param(blk, 'interface', 'None'); catch; end
try set_param(blk, 'automatic_assignment', 'on'); catch; end
try set_param(blk, 'address_offset', 'hex2dec(''00'')'); catch; end
try set_param(blk, 'intf_name', ''''''); catch; end
try set_param(blk, 'intf_description', ''''''); catch; end
try set_param(blk, 'timing_constraint', 'None'); catch; end
try set_param(blk, 'locs_specified', 'off'); catch; end
try set_param(blk, 'LOCs', '{}'); catch; end
try set_param(blk, 'io_standard', '{}'); catch; end
try set_param(blk, 'sginterface', ''); catch; end
try set_param(blk, 'maskContainerNames', 'group4'); catch; end
try set_param(blk, 'block_config', 'sysgen:gateway_out_config'); catch; end
try set_param(blk, 'block_width_w', '590'); catch; end
try set_param(blk, 'block_height_w', '620'); catch; end
try set_param(blk, 'block_width', '620'); catch; end
try set_param(blk, 'block_height', '750'); catch; end

% Instanciar mult_re_1 ---
blk = [caminho_sub, '/mult_re_1'];
add_block('hdlBasic/Mult', blk, 'Position', [-235, -925, -185, -885]);
try set_param(blk, 'precision', 'User Defined'); catch; end
try set_param(blk, 'arith_type', 'Signed  (2''s comp)'); catch; end
try set_param(blk, 'bin_pt', '15'); catch; end
try set_param(blk, 'n_bits', '16'); catch; end
try set_param(blk, 'quantization', 'Truncate'); catch; end
try set_param(blk, 'overflow', 'Wrap'); catch; end
try set_param(blk, 'en', 'off'); catch; end
try set_param(blk, 'latency', '0'); catch; end
try set_param(blk, 'opt_float', 'off'); catch; end
try set_param(blk, 'fp_mult_usage', 'No Usage'); catch; end
try set_param(blk, 'use_behavioral_HDL', 'off'); catch; end
try set_param(blk, 'opt', 'Speed'); catch; end
try set_param(blk, 'use_embedded', 'on'); catch; end
try set_param(blk, 'optimum_pipeline', 'off'); catch; end
try set_param(blk, 'pipeline', 'on'); catch; end
try set_param(blk, 'use_rpm', 'on'); catch; end
try set_param(blk, 'placement_style', 'Triangular'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Mult_config'); catch; end
try set_param(blk, 'block_width', '598'); catch; end
try set_param(blk, 'block_height', '876'); catch; end

% Instanciar mult_re_10 ---
blk = [caminho_sub, '/mult_re_10'];
add_block('hdlBasic/Mult', blk, 'Position', [-235, -90, -185, -50]);
try set_param(blk, 'precision', 'User Defined'); catch; end
try set_param(blk, 'arith_type', 'Signed  (2''s comp)'); catch; end
try set_param(blk, 'bin_pt', '15'); catch; end
try set_param(blk, 'n_bits', '16'); catch; end
try set_param(blk, 'quantization', 'Truncate'); catch; end
try set_param(blk, 'overflow', 'Wrap'); catch; end
try set_param(blk, 'en', 'off'); catch; end
try set_param(blk, 'latency', '0'); catch; end
try set_param(blk, 'opt_float', 'off'); catch; end
try set_param(blk, 'fp_mult_usage', 'No Usage'); catch; end
try set_param(blk, 'use_behavioral_HDL', 'off'); catch; end
try set_param(blk, 'opt', 'Speed'); catch; end
try set_param(blk, 'use_embedded', 'on'); catch; end
try set_param(blk, 'optimum_pipeline', 'off'); catch; end
try set_param(blk, 'pipeline', 'on'); catch; end
try set_param(blk, 'use_rpm', 'on'); catch; end
try set_param(blk, 'placement_style', 'Triangular'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Mult_config'); catch; end
try set_param(blk, 'block_width', '598'); catch; end
try set_param(blk, 'block_height', '876'); catch; end

% Instanciar mult_re_11 ---
blk = [caminho_sub, '/mult_re_11'];
add_block('hdlBasic/Mult', blk, 'Position', [-235, -275, -185, -235]);
try set_param(blk, 'precision', 'User Defined'); catch; end
try set_param(blk, 'arith_type', 'Signed  (2''s comp)'); catch; end
try set_param(blk, 'bin_pt', '15'); catch; end
try set_param(blk, 'n_bits', '16'); catch; end
try set_param(blk, 'quantization', 'Truncate'); catch; end
try set_param(blk, 'overflow', 'Wrap'); catch; end
try set_param(blk, 'en', 'off'); catch; end
try set_param(blk, 'latency', '0'); catch; end
try set_param(blk, 'opt_float', 'off'); catch; end
try set_param(blk, 'fp_mult_usage', 'No Usage'); catch; end
try set_param(blk, 'use_behavioral_HDL', 'off'); catch; end
try set_param(blk, 'opt', 'Speed'); catch; end
try set_param(blk, 'use_embedded', 'on'); catch; end
try set_param(blk, 'optimum_pipeline', 'off'); catch; end
try set_param(blk, 'pipeline', 'on'); catch; end
try set_param(blk, 'use_rpm', 'on'); catch; end
try set_param(blk, 'placement_style', 'Triangular'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Mult_config'); catch; end
try set_param(blk, 'block_width', '598'); catch; end
try set_param(blk, 'block_height', '876'); catch; end

% Instanciar mult_re_12 ---
blk = [caminho_sub, '/mult_re_12'];
add_block('hdlBasic/Mult', blk, 'Position', [-235, -455, -185, -415]);
try set_param(blk, 'precision', 'User Defined'); catch; end
try set_param(blk, 'arith_type', 'Signed  (2''s comp)'); catch; end
try set_param(blk, 'bin_pt', '15'); catch; end
try set_param(blk, 'n_bits', '16'); catch; end
try set_param(blk, 'quantization', 'Truncate'); catch; end
try set_param(blk, 'overflow', 'Wrap'); catch; end
try set_param(blk, 'en', 'off'); catch; end
try set_param(blk, 'latency', '0'); catch; end
try set_param(blk, 'opt_float', 'off'); catch; end
try set_param(blk, 'fp_mult_usage', 'No Usage'); catch; end
try set_param(blk, 'use_behavioral_HDL', 'off'); catch; end
try set_param(blk, 'opt', 'Speed'); catch; end
try set_param(blk, 'use_embedded', 'on'); catch; end
try set_param(blk, 'optimum_pipeline', 'off'); catch; end
try set_param(blk, 'pipeline', 'on'); catch; end
try set_param(blk, 'use_rpm', 'on'); catch; end
try set_param(blk, 'placement_style', 'Triangular'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Mult_config'); catch; end
try set_param(blk, 'block_width', '598'); catch; end
try set_param(blk, 'block_height', '876'); catch; end

% Instanciar mult_re_13 ---
blk = [caminho_sub, '/mult_re_13'];
add_block('hdlBasic/Mult', blk, 'Position', [-235, -635, -185, -595]);
try set_param(blk, 'precision', 'User Defined'); catch; end
try set_param(blk, 'arith_type', 'Signed  (2''s comp)'); catch; end
try set_param(blk, 'bin_pt', '15'); catch; end
try set_param(blk, 'n_bits', '16'); catch; end
try set_param(blk, 'quantization', 'Truncate'); catch; end
try set_param(blk, 'overflow', 'Wrap'); catch; end
try set_param(blk, 'en', 'off'); catch; end
try set_param(blk, 'latency', '0'); catch; end
try set_param(blk, 'opt_float', 'off'); catch; end
try set_param(blk, 'fp_mult_usage', 'No Usage'); catch; end
try set_param(blk, 'use_behavioral_HDL', 'off'); catch; end
try set_param(blk, 'opt', 'Speed'); catch; end
try set_param(blk, 'use_embedded', 'on'); catch; end
try set_param(blk, 'optimum_pipeline', 'off'); catch; end
try set_param(blk, 'pipeline', 'on'); catch; end
try set_param(blk, 'use_rpm', 'on'); catch; end
try set_param(blk, 'placement_style', 'Triangular'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Mult_config'); catch; end
try set_param(blk, 'block_width', '598'); catch; end
try set_param(blk, 'block_height', '876'); catch; end

% Instanciar mult_re_14 ---
blk = [caminho_sub, '/mult_re_14'];
add_block('hdlBasic/Mult', blk, 'Position', [-235, -815, -185, -775]);
try set_param(blk, 'precision', 'User Defined'); catch; end
try set_param(blk, 'arith_type', 'Signed  (2''s comp)'); catch; end
try set_param(blk, 'bin_pt', '15'); catch; end
try set_param(blk, 'n_bits', '16'); catch; end
try set_param(blk, 'quantization', 'Truncate'); catch; end
try set_param(blk, 'overflow', 'Wrap'); catch; end
try set_param(blk, 'en', 'off'); catch; end
try set_param(blk, 'latency', '0'); catch; end
try set_param(blk, 'opt_float', 'off'); catch; end
try set_param(blk, 'fp_mult_usage', 'No Usage'); catch; end
try set_param(blk, 'use_behavioral_HDL', 'off'); catch; end
try set_param(blk, 'opt', 'Speed'); catch; end
try set_param(blk, 'use_embedded', 'on'); catch; end
try set_param(blk, 'optimum_pipeline', 'off'); catch; end
try set_param(blk, 'pipeline', 'on'); catch; end
try set_param(blk, 'use_rpm', 'on'); catch; end
try set_param(blk, 'placement_style', 'Triangular'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Mult_config'); catch; end
try set_param(blk, 'block_width', '598'); catch; end
try set_param(blk, 'block_height', '876'); catch; end

% Instanciar mult_re_15 ---
blk = [caminho_sub, '/mult_re_15'];
add_block('hdlBasic/Mult', blk, 'Position', [-235, -1000, -185, -960]);
try set_param(blk, 'precision', 'User Defined'); catch; end
try set_param(blk, 'arith_type', 'Signed  (2''s comp)'); catch; end
try set_param(blk, 'bin_pt', '15'); catch; end
try set_param(blk, 'n_bits', '16'); catch; end
try set_param(blk, 'quantization', 'Truncate'); catch; end
try set_param(blk, 'overflow', 'Wrap'); catch; end
try set_param(blk, 'en', 'off'); catch; end
try set_param(blk, 'latency', '0'); catch; end
try set_param(blk, 'opt_float', 'off'); catch; end
try set_param(blk, 'fp_mult_usage', 'No Usage'); catch; end
try set_param(blk, 'use_behavioral_HDL', 'off'); catch; end
try set_param(blk, 'opt', 'Speed'); catch; end
try set_param(blk, 'use_embedded', 'on'); catch; end
try set_param(blk, 'optimum_pipeline', 'off'); catch; end
try set_param(blk, 'pipeline', 'on'); catch; end
try set_param(blk, 'use_rpm', 'on'); catch; end
try set_param(blk, 'placement_style', 'Triangular'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Mult_config'); catch; end
try set_param(blk, 'block_width', '598'); catch; end
try set_param(blk, 'block_height', '876'); catch; end

% Instanciar mult_re_16 ---
blk = [caminho_sub, '/mult_re_16'];
add_block('hdlBasic/Mult', blk, 'Position', [-235, -1105, -185, -1065]);
try set_param(blk, 'precision', 'User Defined'); catch; end
try set_param(blk, 'arith_type', 'Signed  (2''s comp)'); catch; end
try set_param(blk, 'bin_pt', '15'); catch; end
try set_param(blk, 'n_bits', '16'); catch; end
try set_param(blk, 'quantization', 'Truncate'); catch; end
try set_param(blk, 'overflow', 'Wrap'); catch; end
try set_param(blk, 'en', 'off'); catch; end
try set_param(blk, 'latency', '0'); catch; end
try set_param(blk, 'opt_float', 'off'); catch; end
try set_param(blk, 'fp_mult_usage', 'No Usage'); catch; end
try set_param(blk, 'use_behavioral_HDL', 'off'); catch; end
try set_param(blk, 'opt', 'Speed'); catch; end
try set_param(blk, 'use_embedded', 'on'); catch; end
try set_param(blk, 'optimum_pipeline', 'off'); catch; end
try set_param(blk, 'pipeline', 'on'); catch; end
try set_param(blk, 'use_rpm', 'on'); catch; end
try set_param(blk, 'placement_style', 'Triangular'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Mult_config'); catch; end
try set_param(blk, 'block_width', '598'); catch; end
try set_param(blk, 'block_height', '876'); catch; end

% Instanciar mult_re_2 ---
blk = [caminho_sub, '/mult_re_2'];
add_block('hdlBasic/Mult', blk, 'Position', [-235, -560, -185, -520]);
try set_param(blk, 'precision', 'User Defined'); catch; end
try set_param(blk, 'arith_type', 'Signed  (2''s comp)'); catch; end
try set_param(blk, 'bin_pt', '15'); catch; end
try set_param(blk, 'n_bits', '16'); catch; end
try set_param(blk, 'quantization', 'Truncate'); catch; end
try set_param(blk, 'overflow', 'Wrap'); catch; end
try set_param(blk, 'en', 'off'); catch; end
try set_param(blk, 'latency', '0'); catch; end
try set_param(blk, 'opt_float', 'off'); catch; end
try set_param(blk, 'fp_mult_usage', 'No Usage'); catch; end
try set_param(blk, 'use_behavioral_HDL', 'off'); catch; end
try set_param(blk, 'opt', 'Speed'); catch; end
try set_param(blk, 'use_embedded', 'on'); catch; end
try set_param(blk, 'optimum_pipeline', 'off'); catch; end
try set_param(blk, 'pipeline', 'on'); catch; end
try set_param(blk, 'use_rpm', 'on'); catch; end
try set_param(blk, 'placement_style', 'Triangular'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Mult_config'); catch; end
try set_param(blk, 'block_width', '598'); catch; end
try set_param(blk, 'block_height', '876'); catch; end

% Instanciar mult_re_3 ---
blk = [caminho_sub, '/mult_re_3'];
add_block('hdlBasic/Mult', blk, 'Position', [-235, -740, -185, -700]);
try set_param(blk, 'precision', 'User Defined'); catch; end
try set_param(blk, 'arith_type', 'Signed  (2''s comp)'); catch; end
try set_param(blk, 'bin_pt', '15'); catch; end
try set_param(blk, 'n_bits', '16'); catch; end
try set_param(blk, 'quantization', 'Truncate'); catch; end
try set_param(blk, 'overflow', 'Wrap'); catch; end
try set_param(blk, 'en', 'off'); catch; end
try set_param(blk, 'latency', '0'); catch; end
try set_param(blk, 'opt_float', 'off'); catch; end
try set_param(blk, 'fp_mult_usage', 'No Usage'); catch; end
try set_param(blk, 'use_behavioral_HDL', 'off'); catch; end
try set_param(blk, 'opt', 'Speed'); catch; end
try set_param(blk, 'use_embedded', 'on'); catch; end
try set_param(blk, 'optimum_pipeline', 'off'); catch; end
try set_param(blk, 'pipeline', 'on'); catch; end
try set_param(blk, 'use_rpm', 'on'); catch; end
try set_param(blk, 'placement_style', 'Triangular'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Mult_config'); catch; end
try set_param(blk, 'block_width', '598'); catch; end
try set_param(blk, 'block_height', '876'); catch; end

% Instanciar mult_re_4 ---
blk = [caminho_sub, '/mult_re_4'];
add_block('hdlBasic/Mult', blk, 'Position', [-235, -200, -185, -160]);
try set_param(blk, 'precision', 'User Defined'); catch; end
try set_param(blk, 'arith_type', 'Signed  (2''s comp)'); catch; end
try set_param(blk, 'bin_pt', '15'); catch; end
try set_param(blk, 'n_bits', '16'); catch; end
try set_param(blk, 'quantization', 'Truncate'); catch; end
try set_param(blk, 'overflow', 'Wrap'); catch; end
try set_param(blk, 'en', 'off'); catch; end
try set_param(blk, 'latency', '0'); catch; end
try set_param(blk, 'opt_float', 'off'); catch; end
try set_param(blk, 'fp_mult_usage', 'No Usage'); catch; end
try set_param(blk, 'use_behavioral_HDL', 'off'); catch; end
try set_param(blk, 'opt', 'Speed'); catch; end
try set_param(blk, 'use_embedded', 'on'); catch; end
try set_param(blk, 'optimum_pipeline', 'off'); catch; end
try set_param(blk, 'pipeline', 'on'); catch; end
try set_param(blk, 'use_rpm', 'on'); catch; end
try set_param(blk, 'placement_style', 'Triangular'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Mult_config'); catch; end
try set_param(blk, 'block_width', '598'); catch; end
try set_param(blk, 'block_height', '876'); catch; end

% Instanciar mult_re_5 ---
blk = [caminho_sub, '/mult_re_5'];
add_block('hdlBasic/Mult', blk, 'Position', [-235, 165, -185, 205]);
try set_param(blk, 'precision', 'User Defined'); catch; end
try set_param(blk, 'arith_type', 'Signed  (2''s comp)'); catch; end
try set_param(blk, 'bin_pt', '15'); catch; end
try set_param(blk, 'n_bits', '16'); catch; end
try set_param(blk, 'quantization', 'Truncate'); catch; end
try set_param(blk, 'overflow', 'Wrap'); catch; end
try set_param(blk, 'en', 'off'); catch; end
try set_param(blk, 'latency', '0'); catch; end
try set_param(blk, 'opt_float', 'off'); catch; end
try set_param(blk, 'fp_mult_usage', 'No Usage'); catch; end
try set_param(blk, 'use_behavioral_HDL', 'off'); catch; end
try set_param(blk, 'opt', 'Speed'); catch; end
try set_param(blk, 'use_embedded', 'on'); catch; end
try set_param(blk, 'optimum_pipeline', 'off'); catch; end
try set_param(blk, 'pipeline', 'on'); catch; end
try set_param(blk, 'use_rpm', 'on'); catch; end
try set_param(blk, 'placement_style', 'Triangular'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Mult_config'); catch; end
try set_param(blk, 'block_width', '598'); catch; end
try set_param(blk, 'block_height', '876'); catch; end

% Instanciar mult_re_6 ---
blk = [caminho_sub, '/mult_re_6'];
add_block('hdlBasic/Mult', blk, 'Position', [-235, -15, -185, 25]);
try set_param(blk, 'precision', 'User Defined'); catch; end
try set_param(blk, 'arith_type', 'Signed  (2''s comp)'); catch; end
try set_param(blk, 'bin_pt', '15'); catch; end
try set_param(blk, 'n_bits', '16'); catch; end
try set_param(blk, 'quantization', 'Truncate'); catch; end
try set_param(blk, 'overflow', 'Wrap'); catch; end
try set_param(blk, 'en', 'off'); catch; end
try set_param(blk, 'latency', '0'); catch; end
try set_param(blk, 'opt_float', 'off'); catch; end
try set_param(blk, 'fp_mult_usage', 'No Usage'); catch; end
try set_param(blk, 'use_behavioral_HDL', 'off'); catch; end
try set_param(blk, 'opt', 'Speed'); catch; end
try set_param(blk, 'use_embedded', 'on'); catch; end
try set_param(blk, 'optimum_pipeline', 'off'); catch; end
try set_param(blk, 'pipeline', 'on'); catch; end
try set_param(blk, 'use_rpm', 'on'); catch; end
try set_param(blk, 'placement_style', 'Triangular'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Mult_config'); catch; end
try set_param(blk, 'block_width', '598'); catch; end
try set_param(blk, 'block_height', '876'); catch; end

% Instanciar mult_re_7 ---
blk = [caminho_sub, '/mult_re_7'];
add_block('hdlBasic/Mult', blk, 'Position', [-235, -1180, -185, -1140]);
try set_param(blk, 'precision', 'User Defined'); catch; end
try set_param(blk, 'arith_type', 'Signed  (2''s comp)'); catch; end
try set_param(blk, 'bin_pt', '15'); catch; end
try set_param(blk, 'n_bits', '16'); catch; end
try set_param(blk, 'quantization', 'Truncate'); catch; end
try set_param(blk, 'overflow', 'Wrap'); catch; end
try set_param(blk, 'en', 'off'); catch; end
try set_param(blk, 'latency', '0'); catch; end
try set_param(blk, 'opt_float', 'off'); catch; end
try set_param(blk, 'fp_mult_usage', 'No Usage'); catch; end
try set_param(blk, 'use_behavioral_HDL', 'off'); catch; end
try set_param(blk, 'opt', 'Speed'); catch; end
try set_param(blk, 'use_embedded', 'on'); catch; end
try set_param(blk, 'optimum_pipeline', 'off'); catch; end
try set_param(blk, 'pipeline', 'on'); catch; end
try set_param(blk, 'use_rpm', 'on'); catch; end
try set_param(blk, 'placement_style', 'Triangular'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Mult_config'); catch; end
try set_param(blk, 'block_width', '598'); catch; end
try set_param(blk, 'block_height', '876'); catch; end

% Instanciar mult_re_8 ---
blk = [caminho_sub, '/mult_re_8'];
add_block('hdlBasic/Mult', blk, 'Position', [-235, -380, -185, -340]);
try set_param(blk, 'precision', 'User Defined'); catch; end
try set_param(blk, 'arith_type', 'Signed  (2''s comp)'); catch; end
try set_param(blk, 'bin_pt', '15'); catch; end
try set_param(blk, 'n_bits', '16'); catch; end
try set_param(blk, 'quantization', 'Truncate'); catch; end
try set_param(blk, 'overflow', 'Wrap'); catch; end
try set_param(blk, 'en', 'off'); catch; end
try set_param(blk, 'latency', '0'); catch; end
try set_param(blk, 'opt_float', 'off'); catch; end
try set_param(blk, 'fp_mult_usage', 'No Usage'); catch; end
try set_param(blk, 'use_behavioral_HDL', 'off'); catch; end
try set_param(blk, 'opt', 'Speed'); catch; end
try set_param(blk, 'use_embedded', 'on'); catch; end
try set_param(blk, 'optimum_pipeline', 'off'); catch; end
try set_param(blk, 'pipeline', 'on'); catch; end
try set_param(blk, 'use_rpm', 'on'); catch; end
try set_param(blk, 'placement_style', 'Triangular'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Mult_config'); catch; end
try set_param(blk, 'block_width', '598'); catch; end
try set_param(blk, 'block_height', '876'); catch; end

% Instanciar mult_re_9 ---
blk = [caminho_sub, '/mult_re_9'];
add_block('hdlBasic/Mult', blk, 'Position', [-235, 90, -185, 130]);
try set_param(blk, 'precision', 'User Defined'); catch; end
try set_param(blk, 'arith_type', 'Signed  (2''s comp)'); catch; end
try set_param(blk, 'bin_pt', '15'); catch; end
try set_param(blk, 'n_bits', '16'); catch; end
try set_param(blk, 'quantization', 'Truncate'); catch; end
try set_param(blk, 'overflow', 'Wrap'); catch; end
try set_param(blk, 'en', 'off'); catch; end
try set_param(blk, 'latency', '0'); catch; end
try set_param(blk, 'opt_float', 'off'); catch; end
try set_param(blk, 'fp_mult_usage', 'No Usage'); catch; end
try set_param(blk, 'use_behavioral_HDL', 'off'); catch; end
try set_param(blk, 'opt', 'Speed'); catch; end
try set_param(blk, 'use_embedded', 'on'); catch; end
try set_param(blk, 'optimum_pipeline', 'off'); catch; end
try set_param(blk, 'pipeline', 'on'); catch; end
try set_param(blk, 'use_rpm', 'on'); catch; end
try set_param(blk, 'placement_style', 'Triangular'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Mult_config'); catch; end
try set_param(blk, 'block_width', '598'); catch; end
try set_param(blk, 'block_height', '876'); catch; end

% Instanciar not_valid ---
blk = [caminho_sub, '/not_valid'];
add_block('hdlBasic/Constant', blk, 'Position', [-135, 714, -100, 736]);
try set_param(blk, 'const', '0'); catch; end
try set_param(blk, 'gui_display_data_type', 'Boolean'); catch; end
try set_param(blk, 'arith_type', 'Boolean'); catch; end
try set_param(blk, 'bin_pt', '15'); catch; end
try set_param(blk, 'n_bits', '16'); catch; end
try set_param(blk, 'explicit_period', 'on'); catch; end
try set_param(blk, 'period', 'T_sim'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Constant_config'); catch; end

% Instanciar not_zp ---
blk = [caminho_sub, '/not_zp'];
add_block('hdlBasic/Logical', blk, 'Position', [-325, 850, -290, 890]);
try set_param(blk, 'logical_function', 'NAND'); catch; end
try set_param(blk, 'inputs', '2'); catch; end
try set_param(blk, 'en', 'off'); catch; end
try set_param(blk, 'latency', '0'); catch; end
try set_param(blk, 'precision', 'Full'); catch; end
try set_param(blk, 'arith_type', 'Unsigned'); catch; end
try set_param(blk, 'bin_pt', '0'); catch; end
try set_param(blk, 'n_bits', '16'); catch; end
try set_param(blk, 'align_bp', 'on'); catch; end
try set_param(blk, 'overflow', '[]'); catch; end
try set_param(blk, 'quantization', '[]'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Logical_config'); catch; end

% Instanciar not_zp1 ---
blk = [caminho_sub, '/not_zp1'];
add_block('hdlBasic/Logical', blk, 'Position', [-215, 775, -180, 815]);
try set_param(blk, 'logical_function', 'AND'); catch; end
try set_param(blk, 'inputs', '2'); catch; end
try set_param(blk, 'en', 'off'); catch; end
try set_param(blk, 'latency', '0'); catch; end
try set_param(blk, 'precision', 'Full'); catch; end
try set_param(blk, 'arith_type', 'Unsigned'); catch; end
try set_param(blk, 'bin_pt', '0'); catch; end
try set_param(blk, 'n_bits', '16'); catch; end
try set_param(blk, 'align_bp', 'on'); catch; end
try set_param(blk, 'overflow', '[]'); catch; end
try set_param(blk, 'quantization', '[]'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Logical_config'); catch; end

% Instanciar not_zp2 ---
blk = [caminho_sub, '/not_zp2'];
add_block('hdlBasic/Logical', blk, 'Position', [-340, 800, -305, 840]);
try set_param(blk, 'logical_function', 'NAND'); catch; end
try set_param(blk, 'inputs', '2'); catch; end
try set_param(blk, 'en', 'off'); catch; end
try set_param(blk, 'latency', '0'); catch; end
try set_param(blk, 'precision', 'Full'); catch; end
try set_param(blk, 'arith_type', 'Unsigned'); catch; end
try set_param(blk, 'bin_pt', '0'); catch; end
try set_param(blk, 'n_bits', '16'); catch; end
try set_param(blk, 'align_bp', 'on'); catch; end
try set_param(blk, 'overflow', '[]'); catch; end
try set_param(blk, 'quantization', '[]'); catch; end
try set_param(blk, 'maskContainerNames', 'tabcontainer1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Logical_config'); catch; end

% Instanciar re_1 ---
blk = [caminho_sub, '/re_1'];
add_block('hdlBasic/Slice', blk, 'Position', [-430, -930, -390, -900]);
try set_param(blk, 'nbits', '16'); catch; end
try set_param(blk, 'boolean_output', 'off'); catch; end
try set_param(blk, 'mode', 'Lower Bit Location + Width'); catch; end
try set_param(blk, 'bit1', '0'); catch; end
try set_param(blk, 'base1', 'MSB of Input'); catch; end
try set_param(blk, 'bit0', '0'); catch; end
try set_param(blk, 'base0', 'LSB of Input'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Slice_config'); catch; end

% Instanciar re_2 ---
blk = [caminho_sub, '/re_2'];
add_block('hdlBasic/Slice', blk, 'Position', [-430, -565, -390, -535]);
try set_param(blk, 'nbits', '16'); catch; end
try set_param(blk, 'boolean_output', 'off'); catch; end
try set_param(blk, 'mode', 'Lower Bit Location + Width'); catch; end
try set_param(blk, 'bit1', '0'); catch; end
try set_param(blk, 'base1', 'MSB of Input'); catch; end
try set_param(blk, 'bit0', '0'); catch; end
try set_param(blk, 'base0', 'LSB of Input'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Slice_config'); catch; end

% Instanciar re_3 ---
blk = [caminho_sub, '/re_3'];
add_block('hdlBasic/Slice', blk, 'Position', [-430, -745, -390, -715]);
try set_param(blk, 'nbits', '16'); catch; end
try set_param(blk, 'boolean_output', 'off'); catch; end
try set_param(blk, 'mode', 'Lower Bit Location + Width'); catch; end
try set_param(blk, 'bit1', '0'); catch; end
try set_param(blk, 'base1', 'MSB of Input'); catch; end
try set_param(blk, 'bit0', '0'); catch; end
try set_param(blk, 'base0', 'LSB of Input'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Slice_config'); catch; end

% Instanciar re_4 ---
blk = [caminho_sub, '/re_4'];
add_block('hdlBasic/Slice', blk, 'Position', [-430, -205, -390, -175]);
try set_param(blk, 'nbits', '16'); catch; end
try set_param(blk, 'boolean_output', 'off'); catch; end
try set_param(blk, 'mode', 'Lower Bit Location + Width'); catch; end
try set_param(blk, 'bit1', '0'); catch; end
try set_param(blk, 'base1', 'MSB of Input'); catch; end
try set_param(blk, 'bit0', '0'); catch; end
try set_param(blk, 'base0', 'LSB of Input'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Slice_config'); catch; end

% Instanciar re_5 ---
blk = [caminho_sub, '/re_5'];
add_block('hdlBasic/Slice', blk, 'Position', [-430, 160, -390, 190]);
try set_param(blk, 'nbits', '16'); catch; end
try set_param(blk, 'boolean_output', 'off'); catch; end
try set_param(blk, 'mode', 'Lower Bit Location + Width'); catch; end
try set_param(blk, 'bit1', '0'); catch; end
try set_param(blk, 'base1', 'MSB of Input'); catch; end
try set_param(blk, 'bit0', '0'); catch; end
try set_param(blk, 'base0', 'LSB of Input'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Slice_config'); catch; end

% Instanciar re_6 ---
blk = [caminho_sub, '/re_6'];
add_block('hdlBasic/Slice', blk, 'Position', [-430, -20, -390, 10]);
try set_param(blk, 'nbits', '16'); catch; end
try set_param(blk, 'boolean_output', 'off'); catch; end
try set_param(blk, 'mode', 'Lower Bit Location + Width'); catch; end
try set_param(blk, 'bit1', '0'); catch; end
try set_param(blk, 'base1', 'MSB of Input'); catch; end
try set_param(blk, 'bit0', '0'); catch; end
try set_param(blk, 'base0', 'LSB of Input'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Slice_config'); catch; end

% Instanciar re_7 ---
blk = [caminho_sub, '/re_7'];
add_block('hdlBasic/Slice', blk, 'Position', [-430, -1110, -390, -1080]);
try set_param(blk, 'nbits', '16'); catch; end
try set_param(blk, 'boolean_output', 'off'); catch; end
try set_param(blk, 'mode', 'Lower Bit Location + Width'); catch; end
try set_param(blk, 'bit1', '0'); catch; end
try set_param(blk, 'base1', 'MSB of Input'); catch; end
try set_param(blk, 'bit0', '0'); catch; end
try set_param(blk, 'base0', 'LSB of Input'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Slice_config'); catch; end

% Instanciar re_8 ---
blk = [caminho_sub, '/re_8'];
add_block('hdlBasic/Slice', blk, 'Position', [-430, -385, -390, -355]);
try set_param(blk, 'nbits', '16'); catch; end
try set_param(blk, 'boolean_output', 'off'); catch; end
try set_param(blk, 'mode', 'Lower Bit Location + Width'); catch; end
try set_param(blk, 'bit1', '0'); catch; end
try set_param(blk, 'base1', 'MSB of Input'); catch; end
try set_param(blk, 'bit0', '0'); catch; end
try set_param(blk, 'base0', 'LSB of Input'); catch; end
try set_param(blk, 'maskContainerNames', 'group1'); catch; end
try set_param(blk, 'block_config', 'sysgen:Slice_config'); catch; end

% Instanciar m_valid ---
blk = [caminho_sub, '/m_valid'];
add_block('built-in/Outport', blk, 'Position', [-215, 718, -185, 732]);
set_param(blk, 'Port', '1');

% Instanciar data_out ---
blk = [caminho_sub, '/data_out'];
add_block('built-in/Outport', blk, 'Position', [650, 323, 680, 337]);
set_param(blk, 'Port', '2');

% Instanciar s_ready ---
blk = [caminho_sub, '/s_ready'];
add_block('built-in/Outport', blk, 'Position', [-135, 788, -105, 802]);
set_param(blk, 'Port', '3');

add_line(caminho_sub, 'gain/1', 'mult_re_16/2', 'autorouting', 'on');
add_line(caminho_sub, 'gain/1', 'mult_re_7/2', 'autorouting', 'on');
add_line(caminho_sub, 'gain/1', 'mult_re_15/2', 'autorouting', 'on');
add_line(caminho_sub, 'gain/1', 'mult_re_1/2', 'autorouting', 'on');
add_line(caminho_sub, 'gain/1', 'mult_re_14/2', 'autorouting', 'on');
add_line(caminho_sub, 'gain/1', 'mult_re_3/2', 'autorouting', 'on');
add_line(caminho_sub, 'gain/1', 'mult_re_13/2', 'autorouting', 'on');
add_line(caminho_sub, 'gain/1', 'mult_re_2/2', 'autorouting', 'on');
add_line(caminho_sub, 'gain/1', 'mult_re_12/2', 'autorouting', 'on');
add_line(caminho_sub, 'gain/1', 'mult_re_8/2', 'autorouting', 'on');
add_line(caminho_sub, 'gain/1', 'mult_re_11/2', 'autorouting', 'on');
add_line(caminho_sub, 'gain/1', 'mult_re_4/2', 'autorouting', 'on');
add_line(caminho_sub, 'gain/1', 'mult_re_10/2', 'autorouting', 'on');
add_line(caminho_sub, 'gain/1', 'mult_re_6/2', 'autorouting', 'on');
add_line(caminho_sub, 'gain/1', 'mult_re_9/2', 'autorouting', 'on');
add_line(caminho_sub, 'gain/1', 'cte/1', 'autorouting', 'on');
add_line(caminho_sub, 'gain/1', 'mult_re_5/2', 'autorouting', 'on');
add_line(caminho_sub, 'Concat_IFFT_Out7/1', 'Data_ZP_Mux/3', 'autorouting', 'on');
add_line(caminho_sub, 'Concat_IFFT_Out6/1', 'Data_ZP_Mux1/3', 'autorouting', 'on');
add_line(caminho_sub, 'Concat_IFFT_Out5/1', 'Data_ZP_Mux2/3', 'autorouting', 'on');
add_line(caminho_sub, 'Concat_IFFT_Out4/1', 'Data_ZP_Mux3/3', 'autorouting', 'on');
add_line(caminho_sub, 'data_in0/1', 're_5/1', 'autorouting', 'on');
add_line(caminho_sub, 'data_in0/1', 'im_5/1', 'autorouting', 'on');
add_line(caminho_sub, 'data_in1/1', 'im_6/1', 'autorouting', 'on');
add_line(caminho_sub, 'data_in1/1', 're_6/1', 'autorouting', 'on');
add_line(caminho_sub, 'data_in2/1', 're_4/1', 'autorouting', 'on');
add_line(caminho_sub, 'data_in2/1', 'im_4/1', 'autorouting', 'on');
add_line(caminho_sub, 'data_in3/1', 'im_8/1', 'autorouting', 'on');
add_line(caminho_sub, 'data_in3/1', 're_8/1', 'autorouting', 'on');
add_line(caminho_sub, 'Reinterpret24/1', 'mult_re_11/1', 'autorouting', 'on');
add_line(caminho_sub, 'mult_re_4/1', 'Reinterpret22/1', 'autorouting', 'on');
add_line(caminho_sub, 're_4/1', 'Reinterpret23/1', 'autorouting', 'on');
add_line(caminho_sub, 'Reinterpret27/1', 'Concat_IFFT_Out6/2', 'autorouting', 'on');
add_line(caminho_sub, 'mult_re_11/1', 'Reinterpret35/1', 'autorouting', 'on');
add_line(caminho_sub, 'Reinterpret22/1', 'Concat_IFFT_Out5/2', 'autorouting', 'on');
add_line(caminho_sub, 'Reinterpret35/1', 'Concat_IFFT_Out5/1', 'autorouting', 'on');
add_line(caminho_sub, 'im_4/1', 'Reinterpret24/1', 'autorouting', 'on');
add_line(caminho_sub, 'Reinterpret20/1', 'Concat_IFFT_Out4/1', 'autorouting', 'on');
add_line(caminho_sub, 're_5/1', 'Reinterpret25/1', 'autorouting', 'on');
add_line(caminho_sub, 'Reinterpret25/1', 'dac_re_out_prev/1', 'autorouting', 'on');
add_line(caminho_sub, 'Reinterpret25/1', 'mult_re_5/1', 'autorouting', 'on');
add_line(caminho_sub, 'Reinterpret23/1', 'mult_re_4/1', 'autorouting', 'on');
add_line(caminho_sub, 'mult_re_8/1', 'Reinterpret29/1', 'autorouting', 'on');
add_line(caminho_sub, 'mult_re_5/1', 'Reinterpret32/1', 'autorouting', 'on');
add_line(caminho_sub, 'mult_re_10/1', 'Reinterpret21/1', 'autorouting', 'on');
add_line(caminho_sub, 'Reinterpret28/1', 'mult_re_6/1', 'autorouting', 'on');
add_line(caminho_sub, 'mult_re_9/1', 'Reinterpret31/1', 'autorouting', 'on');
add_line(caminho_sub, 'Reinterpret33/1', 'mult_re_8/1', 'autorouting', 'on');
add_line(caminho_sub, 'im_6/1', 'Reinterpret30/1', 'autorouting', 'on');
add_line(caminho_sub, 're_6/1', 'Reinterpret28/1', 'autorouting', 'on');
add_line(caminho_sub, 'Reinterpret30/1', 'mult_re_10/1', 'autorouting', 'on');
add_line(caminho_sub, 'mult_re_6/1', 'Reinterpret27/1', 'autorouting', 'on');
add_line(caminho_sub, 'Reinterpret21/1', 'Concat_IFFT_Out6/1', 'autorouting', 'on');
add_line(caminho_sub, 'im_5/1', 'Reinterpret26/1', 'autorouting', 'on');
add_line(caminho_sub, 'Reinterpret32/1', 'Concat_IFFT_Out7/2', 'autorouting', 'on');
add_line(caminho_sub, 'Reinterpret31/1', 'Concat_IFFT_Out7/1', 'autorouting', 'on');
add_line(caminho_sub, 'Reinterpret26/1', 'mult_re_9/1', 'autorouting', 'on');
add_line(caminho_sub, 'Reinterpret34/1', 'mult_re_12/1', 'autorouting', 'on');
add_line(caminho_sub, 're_8/1', 'Reinterpret33/1', 'autorouting', 'on');
add_line(caminho_sub, 'im_8/1', 'Reinterpret34/1', 'autorouting', 'on');
add_line(caminho_sub, 'mult_re_12/1', 'Reinterpret20/1', 'autorouting', 'on');
add_line(caminho_sub, 'Reinterpret29/1', 'Concat_IFFT_Out4/2', 'autorouting', 'on');
add_line(caminho_sub, 'Concat_IFFT_Out3/1', 'Data_ZP_Mux4/3', 'autorouting', 'on');
add_line(caminho_sub, 'Reinterpret14/1', 'mult_re_13/1', 'autorouting', 'on');
add_line(caminho_sub, 'Concat_IFFT_Out2/1', 'Data_ZP_Mux5/3', 'autorouting', 'on');
add_line(caminho_sub, 'data_in4/1', 'im_2/1', 'autorouting', 'on');
add_line(caminho_sub, 'data_in4/1', 're_2/1', 'autorouting', 'on');
add_line(caminho_sub, 'mult_re_2/1', 'Reinterpret2/1', 'autorouting', 'on');
add_line(caminho_sub, 're_2/1', 'Reinterpret13/1', 'autorouting', 'on');
add_line(caminho_sub, 'mult_re_13/1', 'Reinterpret19/1', 'autorouting', 'on');
add_line(caminho_sub, 'Reinterpret2/1', 'Concat_IFFT_Out3/2', 'autorouting', 'on');
add_line(caminho_sub, 'Reinterpret19/1', 'Concat_IFFT_Out3/1', 'autorouting', 'on');
add_line(caminho_sub, 'im_2/1', 'Reinterpret14/1', 'autorouting', 'on');
add_line(caminho_sub, 'data_in5/1', 're_3/1', 'autorouting', 'on');
add_line(caminho_sub, 'data_in5/1', 'im_3/1', 'autorouting', 'on');
add_line(caminho_sub, 'Reinterpret1/1', 'Concat_IFFT_Out2/1', 'autorouting', 'on');
add_line(caminho_sub, 'Reinterpret13/1', 'mult_re_2/1', 'autorouting', 'on');
add_line(caminho_sub, 'mult_re_3/1', 'Reinterpret15/1', 'autorouting', 'on');
add_line(caminho_sub, 'Reinterpret16/1', 'mult_re_3/1', 'autorouting', 'on');
add_line(caminho_sub, 'Reinterpret18/1', 'mult_re_14/1', 'autorouting', 'on');
add_line(caminho_sub, 're_3/1', 'Reinterpret16/1', 'autorouting', 'on');
add_line(caminho_sub, 'im_3/1', 'Reinterpret18/1', 'autorouting', 'on');
add_line(caminho_sub, 'mult_re_14/1', 'Reinterpret1/1', 'autorouting', 'on');
add_line(caminho_sub, 'Reinterpret15/1', 'Concat_IFFT_Out2/2', 'autorouting', 'on');
add_line(caminho_sub, 'Concat_IFFT_Out1/1', 'Data_ZP_Mux6/3', 'autorouting', 'on');
add_line(caminho_sub, 'im_1/1', 'Reinterpret12/1', 'autorouting', 'on');
add_line(caminho_sub, 'data_in6/1', 'im_1/1', 'autorouting', 'on');
add_line(caminho_sub, 'data_in6/1', 're_1/1', 'autorouting', 'on');
add_line(caminho_sub, 'Reinterpret12/1', 'mult_re_15/1', 'autorouting', 'on');
add_line(caminho_sub, 'mult_re_1/1', 'Reinterpret10/1', 'autorouting', 'on');
add_line(caminho_sub, 're_1/1', 'Reinterpret11/1', 'autorouting', 'on');
add_line(caminho_sub, 'Reinterpret11/1', 'mult_re_1/1', 'autorouting', 'on');
add_line(caminho_sub, 'mult_re_15/1', 'Reinterpret9/1', 'autorouting', 'on');
add_line(caminho_sub, 'Reinterpret9/1', 'Concat_IFFT_Out1/1', 'autorouting', 'on');
add_line(caminho_sub, 'Reinterpret10/1', 'Concat_IFFT_Out1/2', 'autorouting', 'on');
add_line(caminho_sub, 'Concat_IFFT_Out/1', 'Data_ZP_Mux7/3', 'autorouting', 'on');
add_line(caminho_sub, 'mult_re_16/1', 'Reinterpret17/1', 'autorouting', 'on');
add_line(caminho_sub, 'mult_re_7/1', 'Reinterpret/1', 'autorouting', 'on');
add_line(caminho_sub, 'Reinterpret17/1', 'Concat_IFFT_Out/2', 'autorouting', 'on');
add_line(caminho_sub, 'Reinterpret/1', 'Concat_IFFT_Out/1', 'autorouting', 'on');
add_line(caminho_sub, 'data_in7/1', 're_7/1', 'autorouting', 'on');
add_line(caminho_sub, 'data_in7/1', 'im_7/1', 'autorouting', 'on');
add_line(caminho_sub, 're_7/1', 'Reinterpret7/1', 'autorouting', 'on');
add_line(caminho_sub, 'Reinterpret8/1', 'mult_re_7/1', 'autorouting', 'on');
add_line(caminho_sub, 'im_7/1', 'Reinterpret8/1', 'autorouting', 'on');
add_line(caminho_sub, 'Reinterpret7/1', 'mult_re_16/1', 'autorouting', 'on');
add_line(caminho_sub, 'Concat/1', 'First_Re3/1', 'autorouting', 'on');
add_line(caminho_sub, 'Concat/1', 'data_out/1', 'autorouting', 'on');
add_line(caminho_sub, 'Data_ZP_Mux/1', 'First_Re/1', 'autorouting', 'on');
add_line(caminho_sub, 'Data_ZP_Mux/1', 'First_Im/1', 'autorouting', 'on');
add_line(caminho_sub, 'Data_ZP_Mux/1', 'Concat/8', 'autorouting', 'on');
add_line(caminho_sub, 'First_Im/1', 'Reinterpret5/1', 'autorouting', 'on');
add_line(caminho_sub, 'Reinterpret4/1', 'dac_re_out0/1', 'autorouting', 'on');
add_line(caminho_sub, 'dac_re_out0/1', 'Real-Imag to Complex1/1', 'autorouting', 'on');
add_line(caminho_sub, 'Reinterpret5/1', 'dac_im_out0/1', 'autorouting', 'on');
add_line(caminho_sub, 'First_Re/1', 'Reinterpret4/1', 'autorouting', 'on');
add_line(caminho_sub, 'ZP/1', 'Data_ZP_Mux/2', 'autorouting', 'on');
add_line(caminho_sub, 'ZP/1', 'Data_ZP_Mux1/2', 'autorouting', 'on');
add_line(caminho_sub, 'ZP/1', 'Data_ZP_Mux2/2', 'autorouting', 'on');
add_line(caminho_sub, 'ZP/1', 'Data_ZP_Mux3/2', 'autorouting', 'on');
add_line(caminho_sub, 'ZP/1', 'Data_ZP_Mux4/2', 'autorouting', 'on');
add_line(caminho_sub, 'ZP/1', 'Data_ZP_Mux5/2', 'autorouting', 'on');
add_line(caminho_sub, 'ZP/1', 'Data_ZP_Mux6/2', 'autorouting', 'on');
add_line(caminho_sub, 'ZP/1', 'Data_ZP_Mux7/2', 'autorouting', 'on');
add_line(caminho_sub, 'Data_ZP_Mux1/1', 'Concat/7', 'autorouting', 'on');
add_line(caminho_sub, 'Data_ZP_Mux2/1', 'Concat/6', 'autorouting', 'on');
add_line(caminho_sub, 'Data_ZP_Mux3/1', 'Concat/5', 'autorouting', 'on');
add_line(caminho_sub, 'Data_ZP_Mux4/1', 'Concat/4', 'autorouting', 'on');
add_line(caminho_sub, 'Data_ZP_Mux5/1', 'Concat/3', 'autorouting', 'on');
add_line(caminho_sub, 'Data_ZP_Mux6/1', 'Concat/2', 'autorouting', 'on');
add_line(caminho_sub, 'is_zp/1', 'is_zpad/1', 'autorouting', 'on');
add_line(caminho_sub, 'is_zp/1', 'not_zp/1', 'autorouting', 'on');
add_line(caminho_sub, 'is_zp/1', 'not_zp/2', 'autorouting', 'on');
add_line(caminho_sub, 'not_valid/1', 'Mux/2', 'autorouting', 'on');
add_line(caminho_sub, 'Mux/1', 'Data_ZP_Mux5/1', 'autorouting', 'on');
add_line(caminho_sub, 'Mux/1', 'Data_ZP_Mux6/1', 'autorouting', 'on');
add_line(caminho_sub, 'Mux/1', 'Data_ZP_Mux7/1', 'autorouting', 'on');
add_line(caminho_sub, 'Mux/1', 'Data_ZP_Mux4/1', 'autorouting', 'on');
add_line(caminho_sub, 'Mux/1', 'Data_ZP_Mux3/1', 'autorouting', 'on');
add_line(caminho_sub, 'Mux/1', 'Data_ZP_Mux2/1', 'autorouting', 'on');
add_line(caminho_sub, 'Mux/1', 'Data_ZP_Mux1/1', 'autorouting', 'on');
add_line(caminho_sub, 'Mux/1', 'Data_ZP_Mux/1', 'autorouting', 'on');
add_line(caminho_sub, 'Mux/1', 'data_mux_sel/1', 'autorouting', 'on');
add_line(caminho_sub, 'dac_im_out0/1', 'Real-Imag to Complex1/2', 'autorouting', 'on');
add_line(caminho_sub, 's_valid/1', 'Counter/1', 'autorouting', 'on');
add_line(caminho_sub, 's_valid/1', 'm_valid/1', 'autorouting', 'on');
add_line(caminho_sub, 's_valid/1', 'Mux/1', 'autorouting', 'on');
add_line(caminho_sub, 's_valid/1', 'is_zpad1/1', 'autorouting', 'on');
add_line(caminho_sub, 'm_ready/1', 'not_zp1/1', 'autorouting', 'on');
add_line(caminho_sub, 'not_zp1/1', 's_ready/1', 'autorouting', 'on');
add_line(caminho_sub, 'First_Re2/1', 'Reinterpret3/1', 'autorouting', 'on');
add_line(caminho_sub, 'Data_ZP_Mux7/1', 'First_Re2/1', 'autorouting', 'on');
add_line(caminho_sub, 'Data_ZP_Mux7/1', 'Concat/1', 'autorouting', 'on');
add_line(caminho_sub, 'Reinterpret3/1', 'dac_re_out7/1', 'autorouting', 'on');
add_line(caminho_sub, 'Reinterpret6/1', 'dac_re_out1/1', 'autorouting', 'on');
add_line(caminho_sub, 'First_Re3/1', 'Reinterpret6/1', 'autorouting', 'on');
add_line(caminho_sub, 'Counter/1', 'Relational/1', 'autorouting', 'on');
add_line(caminho_sub, 'Constant/1', 'Relational/2', 'autorouting', 'on');
add_line(caminho_sub, 'Relational/1', 'Counter1/1', 'autorouting', 'on');
add_line(caminho_sub, 'Relational/1', 'matrix_sent/1', 'autorouting', 'on');
add_line(caminho_sub, 'Constant1/1', 'Relational1/2', 'autorouting', 'on');
add_line(caminho_sub, 'Counter1/1', 'Relational1/1', 'autorouting', 'on');
add_line(caminho_sub, 'Relational1/1', '32_done/1', 'autorouting', 'on');
add_line(caminho_sub, 'not_zp/1', 'Mux/3', 'autorouting', 'on');
add_line(caminho_sub, 'not_zp/1', 'dac_not_zp/1', 'autorouting', 'on');
add_line(caminho_sub, 'not_zp2/1', 'not_zp1/2', 'autorouting', 'on');
add_line(caminho_sub, 'rd_ready/1', 'not_zp2/2', 'autorouting', 'on');
add_line(caminho_sub, 'rd_ready/1', 'not_zp2/1', 'autorouting', 'on');

pause(2);
% ADD ALL LINES OTFS_tx

% lines
caminho_sub = [novo_modelo, '/OTFS_Tx'];

add_line(caminho_sub, 'digital_gain/1', [ 'DAC_out/' num2str(obter_porta_in([caminho_sub '/DAC_out'], 'gain')) ], 'autorouting', 'on');
add_line(caminho_sub, 'gain/1', 'digital_gain/1', 'autorouting', 'on');
add_line(caminho_sub, [ 'DT_wr/' num2str(obter_porta_out([caminho_sub '/DT_wr'], 'data_out1')) ], [ 'Mem_DT/' num2str(obter_porta_in([caminho_sub '/Mem_DT'], 'data_in1')) ], 'autorouting', 'on');
add_line(caminho_sub, [ 'DT_wr/' num2str(obter_porta_out([caminho_sub '/DT_wr'], 'data_out2')) ], [ 'Mem_DT/' num2str(obter_porta_in([caminho_sub '/Mem_DT'], 'data_in2')) ], 'autorouting', 'on');
add_line(caminho_sub, [ 'DT_wr/' num2str(obter_porta_out([caminho_sub '/DT_wr'], 'data_out3')) ], [ 'Mem_DT/' num2str(obter_porta_in([caminho_sub '/Mem_DT'], 'data_in3')) ], 'autorouting', 'on');
add_line(caminho_sub, [ 'DT_wr/' num2str(obter_porta_out([caminho_sub '/DT_wr'], 'data_out4')) ], [ 'Mem_DT/' num2str(obter_porta_in([caminho_sub '/Mem_DT'], 'data_in4')) ], 'autorouting', 'on');
add_line(caminho_sub, [ 'DT_wr/' num2str(obter_porta_out([caminho_sub '/DT_wr'], 'data_out5')) ], [ 'Mem_DT/' num2str(obter_porta_in([caminho_sub '/Mem_DT'], 'data_in5')) ], 'autorouting', 'on');
add_line(caminho_sub, [ 'DT_wr/' num2str(obter_porta_out([caminho_sub '/DT_wr'], 'data_out6')) ], [ 'Mem_DT/' num2str(obter_porta_in([caminho_sub '/Mem_DT'], 'data_in6')) ], 'autorouting', 'on');
add_line(caminho_sub, [ 'DT_wr/' num2str(obter_porta_out([caminho_sub '/DT_wr'], 'data_out7')) ], [ 'Mem_DT/' num2str(obter_porta_in([caminho_sub '/Mem_DT'], 'data_in7')) ], 'autorouting', 'on');
add_line(caminho_sub, [ 'DT_rd/' num2str(obter_porta_out([caminho_sub '/DT_rd'], 'addr_rd')) ], [ 'Mem_DT/' num2str(obter_porta_in([caminho_sub '/Mem_DT'], 'addr_rd')) ], 'autorouting', 'on');
add_line(caminho_sub, [ 'DT_rd/' num2str(obter_porta_out([caminho_sub '/DT_rd'], 'dinb_out')) ], [ 'Mem_DT/' num2str(obter_porta_in([caminho_sub '/Mem_DT'], 'dinb')) ], 'autorouting', 'on');
add_line(caminho_sub, [ 'DT_rd/' num2str(obter_porta_out([caminho_sub '/DT_rd'], 'web_out')) ], [ 'Mem_DT/' num2str(obter_porta_in([caminho_sub '/Mem_DT'], 'web_in')) ], 'autorouting', 'on');
add_line(caminho_sub, [ 'DT_rd/' num2str(obter_porta_out([caminho_sub '/DT_rd'], 'global_rd_en')) ], [ 'Mem_DT/' num2str(obter_porta_in([caminho_sub '/Mem_DT'], 'global_rd_en')) ], 'autorouting', 'on');
add_line(caminho_sub, [ 'ZP_ctrl/' num2str(obter_porta_out([caminho_sub '/ZP_ctrl'], 'is_zp')) ], [ 'DAC_out/' num2str(obter_porta_in([caminho_sub '/DAC_out'], 'is_zp')) ], 'autorouting', 'on');
add_line(caminho_sub, [ 'DAC_out/' num2str(obter_porta_out([caminho_sub '/DAC_out'], 's_ready')) ], [ 'DT_rd/' num2str(obter_porta_in([caminho_sub '/DT_rd'], 'm_ready')) ], 'autorouting', 'on');
add_line(caminho_sub, [ 'DT_rd/' num2str(obter_porta_out([caminho_sub '/DT_rd'], 'm_valid')) ], [ 'DAC_out/' num2str(obter_porta_in([caminho_sub '/DAC_out'], 's_valid')) ], 'autorouting', 'on');
add_line(caminho_sub, [ 'Mem_DT/' num2str(obter_porta_out([caminho_sub '/Mem_DT'], 'data_out0')) ], [ 'DT_rd/' num2str(obter_porta_in([caminho_sub '/DT_rd'], 'data_in0')) ], 'autorouting', 'on');
add_line(caminho_sub, [ 'Mem_DT/' num2str(obter_porta_out([caminho_sub '/Mem_DT'], 'data_out1')) ], [ 'DT_rd/' num2str(obter_porta_in([caminho_sub '/DT_rd'], 'data_in1')) ], 'autorouting', 'on');
add_line(caminho_sub, [ 'Mem_DT/' num2str(obter_porta_out([caminho_sub '/Mem_DT'], 'data_out2')) ], [ 'DT_rd/' num2str(obter_porta_in([caminho_sub '/DT_rd'], 'data_in2')) ], 'autorouting', 'on');
add_line(caminho_sub, [ 'Mem_DT/' num2str(obter_porta_out([caminho_sub '/Mem_DT'], 'data_out3')) ], [ 'DT_rd/' num2str(obter_porta_in([caminho_sub '/DT_rd'], 'data_in3')) ], 'autorouting', 'on');
add_line(caminho_sub, [ 'Mem_DT/' num2str(obter_porta_out([caminho_sub '/Mem_DT'], 'data_out4')) ], [ 'DT_rd/' num2str(obter_porta_in([caminho_sub '/DT_rd'], 'data_in4')) ], 'autorouting', 'on');
add_line(caminho_sub, [ 'Mem_DT/' num2str(obter_porta_out([caminho_sub '/Mem_DT'], 'data_out5')) ], [ 'DT_rd/' num2str(obter_porta_in([caminho_sub '/DT_rd'], 'data_in5')) ], 'autorouting', 'on');
add_line(caminho_sub, [ 'Mem_DT/' num2str(obter_porta_out([caminho_sub '/Mem_DT'], 'data_out6')) ], [ 'DT_rd/' num2str(obter_porta_in([caminho_sub '/DT_rd'], 'data_in6')) ], 'autorouting', 'on');
add_line(caminho_sub, [ 'Mem_DT/' num2str(obter_porta_out([caminho_sub '/Mem_DT'], 'data_out7')) ], [ 'DT_rd/' num2str(obter_porta_in([caminho_sub '/DT_rd'], 'data_in7')) ], 'autorouting', 'on');
add_line(caminho_sub, [ 'DT_rd/' num2str(obter_porta_out([caminho_sub '/DT_rd'], 'data_out0')) ], [ 'DAC_out/' num2str(obter_porta_in([caminho_sub '/DAC_out'], 'data_in0')) ], 'autorouting', 'on');
add_line(caminho_sub, [ 'DT_rd/' num2str(obter_porta_out([caminho_sub '/DT_rd'], 'data_out1')) ], [ 'DAC_out/' num2str(obter_porta_in([caminho_sub '/DAC_out'], 'data_in1')) ], 'autorouting', 'on');
add_line(caminho_sub, [ 'DT_rd/' num2str(obter_porta_out([caminho_sub '/DT_rd'], 'data_out2')) ], [ 'DAC_out/' num2str(obter_porta_in([caminho_sub '/DAC_out'], 'data_in2')) ], 'autorouting', 'on');
add_line(caminho_sub, [ 'DT_rd/' num2str(obter_porta_out([caminho_sub '/DT_rd'], 'data_out3')) ], [ 'DAC_out/' num2str(obter_porta_in([caminho_sub '/DAC_out'], 'data_in3')) ], 'autorouting', 'on');
add_line(caminho_sub, [ 'DT_rd/' num2str(obter_porta_out([caminho_sub '/DT_rd'], 'data_out4')) ], [ 'DAC_out/' num2str(obter_porta_in([caminho_sub '/DAC_out'], 'data_in4')) ], 'autorouting', 'on');
add_line(caminho_sub, [ 'DT_rd/' num2str(obter_porta_out([caminho_sub '/DT_rd'], 'data_out5')) ], [ 'DAC_out/' num2str(obter_porta_in([caminho_sub '/DAC_out'], 'data_in5')) ], 'autorouting', 'on');
add_line(caminho_sub, [ 'DT_rd/' num2str(obter_porta_out([caminho_sub '/DT_rd'], 'data_out6')) ], [ 'DAC_out/' num2str(obter_porta_in([caminho_sub '/DAC_out'], 'data_in6')) ], 'autorouting', 'on');
add_line(caminho_sub, [ 'DT_rd/' num2str(obter_porta_out([caminho_sub '/DT_rd'], 'data_out7')) ], [ 'DAC_out/' num2str(obter_porta_in([caminho_sub '/DAC_out'], 'data_in7')) ], 'autorouting', 'on');
add_line(caminho_sub, [ 'DT_wr/' num2str(obter_porta_out([caminho_sub '/DT_wr'], 'wr_frame_done')) ], [ 'BufCtrlDT/' num2str(obter_porta_in([caminho_sub '/BufCtrlDT'], 'wr_frame_done')) ], 'autorouting', 'on');
add_line(caminho_sub, [ 'DT_rd/' num2str(obter_porta_out([caminho_sub '/DT_rd'], 'rd_frame_done')) ], [ 'BufCtrlDT/' num2str(obter_porta_in([caminho_sub '/BufCtrlDT'], 'rd_frame_done')) ], 'autorouting', 'on');
add_line(caminho_sub, [ 'BufCtrlDT/' num2str(obter_porta_out([caminho_sub '/BufCtrlDT'], 'can_write')) ], [ 'DT_wr/' num2str(obter_porta_in([caminho_sub '/DT_wr'], 'can_write')) ], 'autorouting', 'on');
add_line(caminho_sub, [ 'BufCtrlDT/' num2str(obter_porta_out([caminho_sub '/BufCtrlDT'], 'can_read')) ], [ 'DT_rd/' num2str(obter_porta_in([caminho_sub '/DT_rd'], 'can_read')) ], 'autorouting', 'on');
add_line(caminho_sub, [ 'BufCtrlDT/' num2str(obter_porta_out([caminho_sub '/BufCtrlDT'], 'bank_to_read')) ], [ 'Mem_DT/' num2str(obter_porta_in([caminho_sub '/Mem_DT'], 'bank_rd_sel')) ], 'autorouting', 'on');
add_line(caminho_sub, [ 'BufCtrlDT/' num2str(obter_porta_out([caminho_sub '/BufCtrlDT'], 'bank_to_write')) ], [ 'Mem_DT/' num2str(obter_porta_in([caminho_sub '/Mem_DT'], 'bank_wr_sel')) ], 'autorouting', 'on');
add_line(caminho_sub, [ 'DAC_out/' num2str(obter_porta_out([caminho_sub '/DAC_out'], 'data_out')) ], 'm_tdata/1', 'autorouting', 'on');
add_line(caminho_sub, 'm_tdata/1', 'data_out/1', 'autorouting', 'on');
add_line(caminho_sub, 'reset_high/1', 'reset/1', 'autorouting', 'on');
add_line(caminho_sub, 'reset/1', [ 'Pilot_Insertion/' num2str(obter_porta_in([caminho_sub '/Pilot_Insertion'], 'reset')) ], 'autorouting', 'on');
add_line(caminho_sub, 'reset/1', [ 'Mem_DT/' num2str(obter_porta_in([caminho_sub '/Mem_DT'], 'reset')) ], 'autorouting', 'on');
add_line(caminho_sub, 'reset/1', [ 'DT_rd/' num2str(obter_porta_in([caminho_sub '/DT_rd'], 'reset')) ], 'autorouting', 'on');
add_line(caminho_sub, 'reset/1', [ 'DT_wr/' num2str(obter_porta_in([caminho_sub '/DT_wr'], 'reset')) ], 'autorouting', 'on');
add_line(caminho_sub, 'reset/1', [ 'IFFT_proc/' num2str(obter_porta_in([caminho_sub '/IFFT_proc'], 'reset')) ], 'autorouting', 'on');
add_line(caminho_sub, 'reset/1', [ 'Mem_DD/' num2str(obter_porta_in([caminho_sub '/Mem_DD'], 'reset')) ], 'autorouting', 'on');
add_line(caminho_sub, 'reset/1', [ 'DD_wr/' num2str(obter_porta_in([caminho_sub '/DD_wr'], 'reset')) ], 'autorouting', 'on');
add_line(caminho_sub, 'reset/1', [ 'Pilot_Data_Ctrl/' num2str(obter_porta_in([caminho_sub '/Pilot_Data_Ctrl'], 'reset')) ], 'autorouting', 'on');
add_line(caminho_sub, 'reset/1', [ 'BufCtrlDT/' num2str(obter_porta_in([caminho_sub '/BufCtrlDT'], 'reset')) ], 'autorouting', 'on');
add_line(caminho_sub, 'reset/1', [ 'ZP_ctrl/' num2str(obter_porta_in([caminho_sub '/ZP_ctrl'], 'reset')) ], 'autorouting', 'on');
add_line(caminho_sub, 'reset/1', [ 'DD_rd/' num2str(obter_porta_in([caminho_sub '/DD_rd'], 'reset')) ], 'autorouting', 'on');
add_line(caminho_sub, 'reset/1', [ 'BufCtrlDD/' num2str(obter_porta_in([caminho_sub '/BufCtrlDD'], 'reset')) ], 'autorouting', 'on');
add_line(caminho_sub, [ 'DAC_out/' num2str(obter_porta_out([caminho_sub '/DAC_out'], 'm_valid')) ], 'm_tvalid/1', 'autorouting', 'on');
add_line(caminho_sub, 'm_tvalid/1', 'm_valid/1', 'autorouting', 'on');
add_line(caminho_sub, [ 'DT_rd/' num2str(obter_porta_out([caminho_sub '/DT_rd'], 'rd_symbol_done')) ], [ 'ZP_ctrl/' num2str(obter_porta_in([caminho_sub '/ZP_ctrl'], 'rd_symbol_done')) ], 'autorouting', 'on');
add_line(caminho_sub, 'data_valid/1', 'data_tvalid/1', 'autorouting', 'on');
add_line(caminho_sub, 'data_in/1', 's_tdata/1', 'autorouting', 'on');
add_line(caminho_sub, 'm_tready/1', [ 'DAC_out/' num2str(obter_porta_in([caminho_sub '/DAC_out'], 'm_ready')) ], 'autorouting', 'on');
add_line(caminho_sub, 'm_ready/1', 'm_tready/1', 'autorouting', 'on');
add_line(caminho_sub, [ 'IFFT_proc/' num2str(obter_porta_out([caminho_sub '/IFFT_proc'], 'data_out0')) ], [ 'DT_wr/' num2str(obter_porta_in([caminho_sub '/DT_wr'], 'data_in0')) ], 'autorouting', 'on');
add_line(caminho_sub, [ 'IFFT_proc/' num2str(obter_porta_out([caminho_sub '/IFFT_proc'], 'data_out6')) ], [ 'DT_wr/' num2str(obter_porta_in([caminho_sub '/DT_wr'], 'data_in6')) ], 'autorouting', 'on');
add_line(caminho_sub, [ 'IFFT_proc/' num2str(obter_porta_out([caminho_sub '/IFFT_proc'], 'data_out3')) ], [ 'DT_wr/' num2str(obter_porta_in([caminho_sub '/DT_wr'], 'data_in3')) ], 'autorouting', 'on');
add_line(caminho_sub, [ 'IFFT_proc/' num2str(obter_porta_out([caminho_sub '/IFFT_proc'], 'data_out2')) ], [ 'DT_wr/' num2str(obter_porta_in([caminho_sub '/DT_wr'], 'data_in2')) ], 'autorouting', 'on');
add_line(caminho_sub, [ 'IFFT_proc/' num2str(obter_porta_out([caminho_sub '/IFFT_proc'], 'data_out1')) ], [ 'DT_wr/' num2str(obter_porta_in([caminho_sub '/DT_wr'], 'data_in1')) ], 'autorouting', 'on');
add_line(caminho_sub, [ 'IFFT_proc/' num2str(obter_porta_out([caminho_sub '/IFFT_proc'], 'data_out4')) ], [ 'DT_wr/' num2str(obter_porta_in([caminho_sub '/DT_wr'], 'data_in4')) ], 'autorouting', 'on');
add_line(caminho_sub, [ 'DT_wr/' num2str(obter_porta_out([caminho_sub '/DT_wr'], 's_ready')) ], [ 'IFFT_proc/' num2str(obter_porta_in([caminho_sub '/IFFT_proc'], 'm_tready')) ], 'autorouting', 'on');
add_line(caminho_sub, [ 'IFFT_proc/' num2str(obter_porta_out([caminho_sub '/IFFT_proc'], 'data_out5')) ], [ 'DT_wr/' num2str(obter_porta_in([caminho_sub '/DT_wr'], 'data_in5')) ], 'autorouting', 'on');
add_line(caminho_sub, [ 'IFFT_proc/' num2str(obter_porta_out([caminho_sub '/IFFT_proc'], 'data_out7')) ], [ 'DT_wr/' num2str(obter_porta_in([caminho_sub '/DT_wr'], 'data_in7')) ], 'autorouting', 'on');
add_line(caminho_sub, [ 'IFFT_proc/' num2str(obter_porta_out([caminho_sub '/IFFT_proc'], 'm_tvalid')) ], [ 'DT_wr/' num2str(obter_porta_in([caminho_sub '/DT_wr'], 's_valid')) ], 'autorouting', 'on');
add_line(caminho_sub, [ 'DT_wr/' num2str(obter_porta_out([caminho_sub '/DT_wr'], 'addr_wr')) ], [ 'Mem_DT/' num2str(obter_porta_in([caminho_sub '/Mem_DT'], 'addra')) ], 'autorouting', 'on');
add_line(caminho_sub, [ 'DT_wr/' num2str(obter_porta_out([caminho_sub '/DT_wr'], 'global_wr_en')) ], [ 'Mem_DT/' num2str(obter_porta_in([caminho_sub '/Mem_DT'], 'global_wr_en')) ], 'autorouting', 'on');
add_line(caminho_sub, [ 'DT_wr/' num2str(obter_porta_out([caminho_sub '/DT_wr'], 'data_out0')) ], [ 'Mem_DT/' num2str(obter_porta_in([caminho_sub '/Mem_DT'], 'data_in0')) ], 'autorouting', 'on');
add_line(caminho_sub, [ 'BufCtrlDD/' num2str(obter_porta_out([caminho_sub '/BufCtrlDD'], 'bank_to_write')) ], [ 'Mem_DD/' num2str(obter_porta_in([caminho_sub '/Mem_DD'], 'bank_wr_sel')) ], 'autorouting', 'on');
add_line(caminho_sub, [ 'BufCtrlDD/' num2str(obter_porta_out([caminho_sub '/BufCtrlDD'], 'bank_to_read')) ], [ 'Mem_DD/' num2str(obter_porta_in([caminho_sub '/Mem_DD'], 'bank_rd_sel')) ], 'autorouting', 'on');
add_line(caminho_sub, [ 'DD_wr/' num2str(obter_porta_out([caminho_sub '/DD_wr'], 'addr_wr')) ], [ 'Mem_DD/' num2str(obter_porta_in([caminho_sub '/Mem_DD'], 'addra')) ], 'autorouting', 'on');
add_line(caminho_sub, [ 'DD_wr/' num2str(obter_porta_out([caminho_sub '/DD_wr'], 'wr_frame_done')) ], [ 'BufCtrlDD/' num2str(obter_porta_in([caminho_sub '/BufCtrlDD'], 'wr_frame_done')) ], 'autorouting', 'on');
add_line(caminho_sub, [ 'DD_wr/' num2str(obter_porta_out([caminho_sub '/DD_wr'], 'global_wr_en')) ], [ 'Mem_DD/' num2str(obter_porta_in([caminho_sub '/Mem_DD'], 'global_wr_en')) ], 'autorouting', 'on');
add_line(caminho_sub, [ 'BufCtrlDD/' num2str(obter_porta_out([caminho_sub '/BufCtrlDD'], 'can_write')) ], [ 'DD_wr/' num2str(obter_porta_in([caminho_sub '/DD_wr'], 'can_write')) ], 'autorouting', 'on');
add_line(caminho_sub, [ 'DD_rd/' num2str(obter_porta_out([caminho_sub '/DD_rd'], 'global_rd_en')) ], [ 'Mem_DD/' num2str(obter_porta_in([caminho_sub '/Mem_DD'], 'global_rd_en')) ], 'autorouting', 'on');
add_line(caminho_sub, [ 'DD_rd/' num2str(obter_porta_out([caminho_sub '/DD_rd'], 'm_valid')) ], [ 'IFFT_proc/' num2str(obter_porta_in([caminho_sub '/IFFT_proc'], 's_tvalid')) ], 'autorouting', 'on');
add_line(caminho_sub, [ 'DD_rd/' num2str(obter_porta_out([caminho_sub '/DD_rd'], 'm_tlast')) ], [ 'IFFT_proc/' num2str(obter_porta_in([caminho_sub '/IFFT_proc'], 's_tlast')) ], 'autorouting', 'on');
add_line(caminho_sub, [ 'DD_rd/' num2str(obter_porta_out([caminho_sub '/DD_rd'], 'mem1_data_out0')) ], [ 'IFFT_proc/' num2str(obter_porta_in([caminho_sub '/IFFT_proc'], 'data_in0')) ], 'autorouting', 'on');
add_line(caminho_sub, [ 'Mem_DD/' num2str(obter_porta_out([caminho_sub '/Mem_DD'], 'data_out7')) ], [ 'DD_rd/' num2str(obter_porta_in([caminho_sub '/DD_rd'], 'data_in7')) ], 'autorouting', 'on');
add_line(caminho_sub, [ 'Mem_DD/' num2str(obter_porta_out([caminho_sub '/Mem_DD'], 'data_out6')) ], [ 'DD_rd/' num2str(obter_porta_in([caminho_sub '/DD_rd'], 'data_in6')) ], 'autorouting', 'on');
add_line(caminho_sub, [ 'Mem_DD/' num2str(obter_porta_out([caminho_sub '/Mem_DD'], 'data_out5')) ], [ 'DD_rd/' num2str(obter_porta_in([caminho_sub '/DD_rd'], 'data_in5')) ], 'autorouting', 'on');
add_line(caminho_sub, [ 'Mem_DD/' num2str(obter_porta_out([caminho_sub '/Mem_DD'], 'data_out4')) ], [ 'DD_rd/' num2str(obter_porta_in([caminho_sub '/DD_rd'], 'data_in4')) ], 'autorouting', 'on');
add_line(caminho_sub, [ 'Mem_DD/' num2str(obter_porta_out([caminho_sub '/Mem_DD'], 'data_out3')) ], [ 'DD_rd/' num2str(obter_porta_in([caminho_sub '/DD_rd'], 'data_in3')) ], 'autorouting', 'on');
add_line(caminho_sub, [ 'Mem_DD/' num2str(obter_porta_out([caminho_sub '/Mem_DD'], 'data_out2')) ], [ 'DD_rd/' num2str(obter_porta_in([caminho_sub '/DD_rd'], 'data_in2')) ], 'autorouting', 'on');
add_line(caminho_sub, [ 'Mem_DD/' num2str(obter_porta_out([caminho_sub '/Mem_DD'], 'data_out1')) ], [ 'DD_rd/' num2str(obter_porta_in([caminho_sub '/DD_rd'], 'data_in1')) ], 'autorouting', 'on');
add_line(caminho_sub, [ 'Mem_DD/' num2str(obter_porta_out([caminho_sub '/Mem_DD'], 'data_out0')) ], [ 'DD_rd/' num2str(obter_porta_in([caminho_sub '/DD_rd'], 'data_in0')) ], 'autorouting', 'on');
add_line(caminho_sub, [ 'DD_rd/' num2str(obter_porta_out([caminho_sub '/DD_rd'], 'mem1_data_out7')) ], [ 'IFFT_proc/' num2str(obter_porta_in([caminho_sub '/IFFT_proc'], 'data_in7')) ], 'autorouting', 'on');
add_line(caminho_sub, [ 'DD_rd/' num2str(obter_porta_out([caminho_sub '/DD_rd'], 'mem1_data_out1')) ], [ 'IFFT_proc/' num2str(obter_porta_in([caminho_sub '/IFFT_proc'], 'data_in1')) ], 'autorouting', 'on');
add_line(caminho_sub, [ 'DD_rd/' num2str(obter_porta_out([caminho_sub '/DD_rd'], 'mem1_data_out6')) ], [ 'IFFT_proc/' num2str(obter_porta_in([caminho_sub '/IFFT_proc'], 'data_in6')) ], 'autorouting', 'on');
add_line(caminho_sub, [ 'DD_rd/' num2str(obter_porta_out([caminho_sub '/DD_rd'], 'mem1_data_out5')) ], [ 'IFFT_proc/' num2str(obter_porta_in([caminho_sub '/IFFT_proc'], 'data_in5')) ], 'autorouting', 'on');
add_line(caminho_sub, [ 'DD_rd/' num2str(obter_porta_out([caminho_sub '/DD_rd'], 'mem1_data_out2')) ], [ 'IFFT_proc/' num2str(obter_porta_in([caminho_sub '/IFFT_proc'], 'data_in2')) ], 'autorouting', 'on');
add_line(caminho_sub, [ 'DD_rd/' num2str(obter_porta_out([caminho_sub '/DD_rd'], 'mem1_data_out3')) ], [ 'IFFT_proc/' num2str(obter_porta_in([caminho_sub '/IFFT_proc'], 'data_in3')) ], 'autorouting', 'on');
add_line(caminho_sub, [ 'DD_rd/' num2str(obter_porta_out([caminho_sub '/DD_rd'], 'mem1_data_out4')) ], [ 'IFFT_proc/' num2str(obter_porta_in([caminho_sub '/IFFT_proc'], 'data_in4')) ], 'autorouting', 'on');
add_line(caminho_sub, [ 'BufCtrlDD/' num2str(obter_porta_out([caminho_sub '/BufCtrlDD'], 'can_read')) ], [ 'DD_rd/' num2str(obter_porta_in([caminho_sub '/DD_rd'], 'can_read')) ], 'autorouting', 'on');
add_line(caminho_sub, [ 'DD_rd/' num2str(obter_porta_out([caminho_sub '/DD_rd'], 'rd_frame_done')) ], [ 'BufCtrlDD/' num2str(obter_porta_in([caminho_sub '/BufCtrlDD'], 'rd_frame_done')) ], 'autorouting', 'on');
add_line(caminho_sub, [ 'DD_rd/' num2str(obter_porta_out([caminho_sub '/DD_rd'], 'addr_rd')) ], [ 'Mem_DD/' num2str(obter_porta_in([caminho_sub '/Mem_DD'], 'addr_rd')) ], 'autorouting', 'on');
add_line(caminho_sub, [ 'DD_rd/' num2str(obter_porta_out([caminho_sub '/DD_rd'], 'dinb_out')) ], [ 'Mem_DD/' num2str(obter_porta_in([caminho_sub '/Mem_DD'], 'dinb')) ], 'autorouting', 'on');
add_line(caminho_sub, [ 'DD_rd/' num2str(obter_porta_out([caminho_sub '/DD_rd'], 'web_out')) ], [ 'Mem_DD/' num2str(obter_porta_in([caminho_sub '/Mem_DD'], 'web_in')) ], 'autorouting', 'on');
add_line(caminho_sub, [ 'IFFT_proc/' num2str(obter_porta_out([caminho_sub '/IFFT_proc'], 's_tready')) ], [ 'DD_rd/' num2str(obter_porta_in([caminho_sub '/DD_rd'], 'm_tready')) ], 'autorouting', 'on');
add_line(caminho_sub, [ 'DD_wr/' num2str(obter_porta_out([caminho_sub '/DD_wr'], 'data_out0')) ], [ 'Mem_DD/' num2str(obter_porta_in([caminho_sub '/Mem_DD'], 'data_in0')) ], 'autorouting', 'on');
add_line(caminho_sub, [ 'DD_wr/' num2str(obter_porta_out([caminho_sub '/DD_wr'], 'data_out1')) ], [ 'Mem_DD/' num2str(obter_porta_in([caminho_sub '/Mem_DD'], 'data_in1')) ], 'autorouting', 'on');
add_line(caminho_sub, [ 'DD_wr/' num2str(obter_porta_out([caminho_sub '/DD_wr'], 'data_out2')) ], [ 'Mem_DD/' num2str(obter_porta_in([caminho_sub '/Mem_DD'], 'data_in2')) ], 'autorouting', 'on');
add_line(caminho_sub, [ 'DD_wr/' num2str(obter_porta_out([caminho_sub '/DD_wr'], 'data_out3')) ], [ 'Mem_DD/' num2str(obter_porta_in([caminho_sub '/Mem_DD'], 'data_in3')) ], 'autorouting', 'on');
add_line(caminho_sub, [ 'DD_wr/' num2str(obter_porta_out([caminho_sub '/DD_wr'], 'data_out4')) ], [ 'Mem_DD/' num2str(obter_porta_in([caminho_sub '/Mem_DD'], 'data_in4')) ], 'autorouting', 'on');
add_line(caminho_sub, [ 'DD_wr/' num2str(obter_porta_out([caminho_sub '/DD_wr'], 'data_out5')) ], [ 'Mem_DD/' num2str(obter_porta_in([caminho_sub '/Mem_DD'], 'data_in5')) ], 'autorouting', 'on');
add_line(caminho_sub, [ 'DD_wr/' num2str(obter_porta_out([caminho_sub '/DD_wr'], 'data_out6')) ], [ 'Mem_DD/' num2str(obter_porta_in([caminho_sub '/Mem_DD'], 'data_in6')) ], 'autorouting', 'on');
add_line(caminho_sub, [ 'DD_wr/' num2str(obter_porta_out([caminho_sub '/DD_wr'], 'data_out7')) ], [ 'Mem_DD/' num2str(obter_porta_in([caminho_sub '/Mem_DD'], 'data_in7')) ], 'autorouting', 'on');
add_line(caminho_sub, [ 'DD_wr/' num2str(obter_porta_out([caminho_sub '/DD_wr'], 's_ready')) ], [ 'Pilot_Insertion/' num2str(obter_porta_in([caminho_sub '/Pilot_Insertion'], 'm_ready')) ], 'autorouting', 'on');
add_line(caminho_sub, 's_tdata/1', [ 'Pilot_Insertion/' num2str(obter_porta_in([caminho_sub '/Pilot_Insertion'], 's_data')) ], 'autorouting', 'on');
add_line(caminho_sub, [ 'Pilot_Insertion/' num2str(obter_porta_out([caminho_sub '/Pilot_Insertion'], 's_ready')) ], 'Logical/2', 'autorouting', 'on');
add_line(caminho_sub, [ 'Pilot_Insertion/' num2str(obter_porta_out([caminho_sub '/Pilot_Insertion'], 'm_valid')) ], [ 'DD_wr/' num2str(obter_porta_in([caminho_sub '/DD_wr'], 's_valid')) ], 'autorouting', 'on');
add_line(caminho_sub, [ 'Pilot_Insertion/' num2str(obter_porta_out([caminho_sub '/Pilot_Insertion'], 'm_data')) ], [ 'DD_wr/' num2str(obter_porta_in([caminho_sub '/DD_wr'], 'data')) ], 'autorouting', 'on');
add_line(caminho_sub, [ 'Pilot_Insertion/' num2str(obter_porta_out([caminho_sub '/Pilot_Insertion'], 'pilot_end')) ], [ 'Pilot_Data_Ctrl/' num2str(obter_porta_in([caminho_sub '/Pilot_Data_Ctrl'], 'pilot_end')) ], 'autorouting', 'on');
add_line(caminho_sub, 's_tready/1', 's_ready/1', 'autorouting', 'on');
add_line(caminho_sub, [ 'Pilot_Data_Ctrl/' num2str(obter_porta_out([caminho_sub '/Pilot_Data_Ctrl'], 'data_wr')) ], [ 'Pilot_Insertion/' num2str(obter_porta_in([caminho_sub '/Pilot_Insertion'], 'data_wr')) ], 'autorouting', 'on');
add_line(caminho_sub, [ 'Pilot_Data_Ctrl/' num2str(obter_porta_out([caminho_sub '/Pilot_Data_Ctrl'], 'data_wr')) ], 'Logical/1', 'autorouting', 'on');
add_line(caminho_sub, 'data_tvalid/1', [ 'Pilot_Insertion/' num2str(obter_porta_in([caminho_sub '/Pilot_Insertion'], 'data_valid')) ], 'autorouting', 'on');
add_line(caminho_sub, 'data_tvalid/1', [ 'Pilot_Data_Ctrl/' num2str(obter_porta_in([caminho_sub '/Pilot_Data_Ctrl'], 'data_valid')) ], 'autorouting', 'on');
add_line(caminho_sub, 'Logical/1', 's_tready/1', 'autorouting', 'on');
add_line(caminho_sub, 'Logical/1', 's_Ready/1', 'autorouting', 'on');
add_line(caminho_sub, [ 'DT_rd/' num2str(obter_porta_out([caminho_sub '/DT_rd'], 'reading_valid')) ], [ 'ZP_ctrl/' num2str(obter_porta_in([caminho_sub '/ZP_ctrl'], 'read_active')) ], 'autorouting', 'on');
add_line(caminho_sub, [ 'DT_rd/' num2str(obter_porta_out([caminho_sub '/DT_rd'], 'addr_rd_en')) ], [ 'ZP_ctrl/' num2str(obter_porta_in([caminho_sub '/ZP_ctrl'], 'addr_rd_en')) ], 'autorouting', 'on');
add_line(caminho_sub, [ 'ZP_ctrl/' num2str(obter_porta_out([caminho_sub '/ZP_ctrl'], 'rd_Ready')) ], [ 'DAC_out/' num2str(obter_porta_in([caminho_sub '/DAC_out'], 'rd_ready')) ], 'autorouting', 'on');

pause(2);

% add rest of blocks of main model

blk = [novo_modelo, '/Bit Slice'];
add_block('hdlsllib/Logic and Bit Operations/Bit Slice', blk, 'Position', [-285, 167, -200, 193]);
try set_param(blk, 'lidx', '31'); catch; end
try set_param(blk, 'ridx', '0'); catch; end

% --- Instanciar Bit Slice1 ---
blk = [novo_modelo, '/Bit Slice1'];
add_block('hdlsllib/Logic and Bit Operations/Bit Slice', blk, 'Position', [-285, 167, -200, 193]);
try set_param(blk, 'lidx', '63'); catch; end
try set_param(blk, 'ridx', '32'); catch; end

% --- Instanciar Bit Slice2 ---
blk = [novo_modelo, '/Bit Slice2'];
add_block('hdlsllib/Logic and Bit Operations/Bit Slice', blk, 'Position', [-285, 207, -200, 233]);
try set_param(blk, 'lidx', '95'); catch; end
try set_param(blk, 'ridx', '64'); catch; end


% --- Instanciar Bit Slice3 ---
blk = [novo_modelo, '/Bit Slice3'];
add_block('hdlsllib/Logic and Bit Operations/Bit Slice', blk, 'Position', [-285, 247, -200, 273]);
try set_param(blk, 'lidx', '127'); catch; end
try set_param(blk, 'ridx', '96'); catch; end

% --- Instanciar Bit Slice4 ---
blk = [novo_modelo, '/Bit Slice4'];
add_block('hdlsllib/Logic and Bit Operations/Bit Slice', blk, 'Position', [-285, 291, -200, 319]);
try set_param(blk, 'lidx', '159'); catch; end
try set_param(blk, 'ridx', '128'); catch; end

% --- Instanciar Bit Slice5 ---
blk = [novo_modelo, '/Bit Slice5'];
add_block('hdlsllib/Logic and Bit Operations/Bit Slice', blk, 'Position', [-285, 337, -200, 363]);
try set_param(blk, 'lidx', '191'); catch; end
try set_param(blk, 'ridx', '160'); catch; end

% --- Instanciar Bit Slice6 ---
blk = [novo_modelo, '/Bit Slice6'];
add_block('hdlsllib/Logic and Bit Operations/Bit Slice', blk, 'Position', [-285, 384, -200, 406]);
try set_param(blk, 'lidx', '223'); catch; end
try set_param(blk, 'ridx', '192'); catch; end

% --- Instanciar Bit Slice7 ---
blk = [novo_modelo, '/Bit Slice7'];
add_block('hdlsllib/Logic and Bit Operations/Bit Slice', blk, 'Position', [-285, 427, -200, 453]);
try set_param(blk, 'lidx', '255'); catch; end
try set_param(blk, 'ridx', '224'); catch; end

% --- Instanciar Constant ---
blk = [novo_modelo, '/Constant'];
add_block('built-in/Constant', blk, 'Position', [-1235, 320, -1205, 350]);
try set_param(blk, 'Value', '0'); catch; end
try set_param(blk, 'SampleTime', 'T_sim'); catch; end

% --- Instanciar Constant1 ---
blk = [novo_modelo, '/Constant1'];
add_block('built-in/Constant', blk, 'Position', [-420, 272, -395, 288]);
try set_param(blk, 'Orientation', 'left'); catch;end
try set_param(blk, 'Value', '1'); catch; end
try set_param(blk, 'OutDataTypeStr', 'Inherit: Inherit from ''Constant value'''); catch; end
try set_param(blk, 'SampleTime', 'T_sim'); catch; end

% --- Instanciar Data Type Conversion ---
blk = [novo_modelo, '/Data Type Conversion'];
add_block('built-in/DataTypeConversion', blk, 'Position', [-695, 203, -660, 217]);
set_param(blk, 'Orientation', 'left');
try set_param(blk, 'OutDataTypeStr', 'boolean'); catch; end
try set_param(blk, 'ConvertRealWorld', 'Real World Value (RWV)'); catch; end
try set_param(blk, 'RndMeth', 'Floor'); catch; end
try set_param(blk, 'SaturateOnIntegerOverflow', 'on'); catch; end
try set_param(blk, 'SampleTime', '-1'); catch; end

% --- Instanciar Delay ---
blk = [novo_modelo, '/Delay'];
add_block('built-in/Delay', blk, 'Position', [-1150, 230, -1120, 260]);
set_param(blk, 'Orientation', 'left');
try set_param(blk, 'DelayLengthSource', 'Dialog'); catch; end
try set_param(blk, 'DelayLength', '1'); catch; end
try set_param(blk, 'InitialConditionSource', 'Dialog'); catch; end
try set_param(blk, 'InitialCondition', '0.0'); catch; end
try set_param(blk, 'InputProcessing', 'Elements as channels (sample based)'); catch; end
try set_param(blk, 'SampleTime', '-1'); catch; end

% --- Instanciar Direct Lookup Table (n-D) ---
blk = [novo_modelo, '/Direct Lookup Table (n-D)'];
add_block('built-in/LookupNDDirect', blk, 'Position', [-1160, 295, -1110, 315]);
try set_param(blk, 'IOType', 'none'); catch; end
try set_param(blk, 'NameLocation', 'bottom'); catch; end
try set_param(blk, 'HideAutomaticName', 'on'); catch; end
try set_param(blk, 'CodeProfilingOverride', 'inherit'); catch; end
try set_param(blk, 'ExecutionOrder', 'Based on priority'); catch; end
try set_param(blk, 'StatePerturbationForJacobian', 'auto'); catch; end
try set_param(blk, 'ExtModeUploadOption', 'none'); catch; end
try set_param(blk, 'NumberOfTableDimensions', '1'); catch; end
try set_param(blk, 'InputsSelectThisObjectFromTable', 'Element'); catch; end
try set_param(blk, 'Table', 'lfsr_seeds'); catch; end
try set_param(blk, 'DiagnosticForOutOfRangeInput', 'Warning'); catch; end
try set_param(blk, 'SampleTime', '-1'); catch; end
try set_param(blk, 'TableMin', '[]'); catch; end
try set_param(blk, 'TableMax', '[]'); catch; end
try set_param(blk, 'TableDataTypeStr', 'Inherit: Inherit from ''Table data'''); catch; end

% --- Instanciar From Workspace ---
blk = [novo_modelo, '/From Workspace'];
add_block('built-in/FromWorkspace', blk, 'Position', [-1270, 278, -1205, 292]);
try set_param(blk, 'IOType', 'none'); catch; end
try set_param(blk, 'NameLocation', 'bottom'); catch; end
try set_param(blk, 'HideAutomaticName', 'on'); catch; end
try set_param(blk, 'CodeProfilingOverride', 'inherit'); catch; end
try set_param(blk, 'ExecutionOrder', 'Based on priority'); catch; end
try set_param(blk, 'StatePerturbationForJacobian', 'auto'); catch; end
try set_param(blk, 'ExtModeUploadOption', 'none'); catch; end
try set_param(blk, 'VariableName', 'ts_select_lfsr'); catch; end
try set_param(blk, 'OutDataTypeStr', 'Inherit: auto'); catch; end
try set_param(blk, 'SampleTime', 'T_sim'); catch; end
try set_param(blk, 'Interpolate', 'on'); catch; end
try set_param(blk, 'ZeroCross', 'on'); catch; end
try set_param(blk, 'OutputAfterFinalValue', 'Setting to zero'); catch; end

% --- Instanciar Pulse Generator ---
blk = [novo_modelo, '/Pulse Generator'];
add_block('built-in/DiscretePulseGenerator', blk, 'Position', [-700, 544, -670, 576]);
try set_param(blk, 'IOType', 'none'); catch; end
try set_param(blk, 'NameLocation', 'bottom'); catch; end
try set_param(blk, 'HideAutomaticName', 'on'); catch; end
try set_param(blk, 'CodeProfilingOverride', 'inherit'); catch; end
try set_param(blk, 'ExecutionOrder', 'Based on priority'); catch; end
try set_param(blk, 'StatePerturbationForJacobian', 'auto'); catch; end
try set_param(blk, 'ExtModeUploadOption', 'none'); catch; end
try set_param(blk, 'PulseType', 'Time based'); catch; end
try set_param(blk, 'TimeSource', 'Use simulation time'); catch; end
try set_param(blk, 'Amplitude', '1'); catch; end
try set_param(blk, 'Period', 'T_sim'); catch; end
try set_param(blk, 'PulseWidth', '50'); catch; end
try set_param(blk, 'SampleTime', '1'); catch; end
try set_param(blk, 'VectorParams1D', 'on'); catch; end

% --- Instanciar To Workspace ---
blk = [novo_modelo, '/To Workspace'];
add_block('built-in/ToWorkspace', blk, 'Position', [-600, 545, -510, 575]);
try set_param(blk, 'IOType', 'none'); catch; end
try set_param(blk, 'NameLocation', 'bottom'); catch; end
try set_param(blk, 'HideAutomaticName', 'on'); catch; end
try set_param(blk, 'CodeProfilingOverride', 'inherit'); catch; end
try set_param(blk, 'ExecutionOrder', 'Based on priority'); catch; end
try set_param(blk, 'StatePerturbationForJacobian', 'auto'); catch; end
try set_param(blk, 'ExtModeUploadOption', 'none'); catch; end
try set_param(blk, 'VariableName', 'clk_out1'); catch; end
try set_param(blk, 'MaxDataPoints', 'inf'); catch; end
try set_param(blk, 'Decimation', '1'); catch; end
try set_param(blk, 'SaveFormat', 'Timeseries'); catch; end
try set_param(blk, 'Save2DSignal', '3-D array (concatenate along third dimension)'); catch; end
try set_param(blk, 'FixptAsFi', 'on'); catch; end
try set_param(blk, 'SampleTime', '-1'); catch; end

% --- Instanciar To Workspace1 ---
blk = [novo_modelo, '/To Workspace1'];
add_block('built-in/ToWorkspace', blk, 'Position', [-1270, 139, -1200, 151]);
set_param(blk, 'Orientation', 'left');
try set_param(blk, 'IOType', 'none'); catch; end
try set_param(blk, 'NameLocation', 'top'); catch; end
try set_param(blk, 'HideAutomaticName', 'on'); catch; end
try set_param(blk, 'CodeProfilingOverride', 'inherit'); catch; end
try set_param(blk, 'ExecutionOrder', 'Based on priority'); catch; end
try set_param(blk, 'StatePerturbationForJacobian', 'auto'); catch; end
try set_param(blk, 'ExtModeUploadOption', 'none'); catch; end
try set_param(blk, 'VariableName', 'lfsr_data'); catch; end
try set_param(blk, 'MaxDataPoints', 'inf'); catch; end
try set_param(blk, 'Decimation', '1'); catch; end
try set_param(blk, 'SaveFormat', 'Array'); catch; end
try set_param(blk, 'Save2DSignal', '2-D array (concatenate along first dimension)'); catch; end
try set_param(blk, 'FixptAsFi', 'on'); catch; end
try set_param(blk, 'SampleTime', '-1'); catch; end

% --- Instanciar To Workspace10 ---
blk = [novo_modelo, '/To Workspace10'];
add_block('built-in/ToWorkspace', blk, 'Position', [-595, 355, -535, 375]);
try set_param(blk, 'IOType', 'none'); catch; end
try set_param(blk, 'NameLocation', 'bottom'); catch; end
try set_param(blk, 'HideAutomaticName', 'on'); catch; end
try set_param(blk, 'CodeProfilingOverride', 'inherit'); catch; end
try set_param(blk, 'ExecutionOrder', 'Based on priority'); catch; end
try set_param(blk, 'StatePerturbationForJacobian', 'auto'); catch; end
try set_param(blk, 'ExtModeUploadOption', 'none'); catch; end
try set_param(blk, 'VariableName', 'svalid'); catch; end
try set_param(blk, 'MaxDataPoints', 'inf'); catch; end
try set_param(blk, 'Decimation', '1'); catch; end
try set_param(blk, 'SaveFormat', 'Array'); catch; end
try set_param(blk, 'Save2DSignal', '2-D array (concatenate along first dimension)'); catch; end
try set_param(blk, 'FixptAsFi', 'on'); catch; end
try set_param(blk, 'SampleTime', '-1'); catch; end

% --- Instanciar To Workspace11 ---
blk = [novo_modelo, '/To Workspace11'];
add_block('built-in/ToWorkspace', blk, 'Position', [-1275, 237, -1205, 253]);
set_param(blk, 'Orientation', 'left');
try set_param(blk, 'IOType', 'none'); catch; end
try set_param(blk, 'NameLocation', 'top'); catch; end
try set_param(blk, 'HideAutomaticName', 'on'); catch; end
try set_param(blk, 'CodeProfilingOverride', 'inherit'); catch; end
try set_param(blk, 'ExecutionOrder', 'Based on priority'); catch; end
try set_param(blk, 'StatePerturbationForJacobian', 'auto'); catch; end
try set_param(blk, 'ExtModeUploadOption', 'none'); catch; end
try set_param(blk, 'VariableName', 'en_lfsr'); catch; end
try set_param(blk, 'MaxDataPoints', 'inf'); catch; end
try set_param(blk, 'Decimation', '1'); catch; end
try set_param(blk, 'SaveFormat', 'Array'); catch; end
try set_param(blk, 'Save2DSignal', '2-D array (concatenate along first dimension)'); catch; end
try set_param(blk, 'FixptAsFi', 'on'); catch; end
try set_param(blk, 'SampleTime', '-1'); catch; end

% --- Instanciar To Workspace12 ---
blk = [novo_modelo, '/To Workspace12'];
add_block('built-in/ToWorkspace', blk, 'Position', [-400, 200, -340, 220]);
try set_param(blk, 'IOType', 'none'); catch; end
try set_param(blk, 'NameLocation', 'bottom'); catch; end
try set_param(blk, 'HideAutomaticName', 'on'); catch; end
try set_param(blk, 'CodeProfilingOverride', 'inherit'); catch; end
try set_param(blk, 'ExecutionOrder', 'Based on priority'); catch; end
try set_param(blk, 'StatePerturbationForJacobian', 'auto'); catch; end
try set_param(blk, 'ExtModeUploadOption', 'none'); catch; end
try set_param(blk, 'VariableName', 'dac_valid'); catch; end
try set_param(blk, 'MaxDataPoints', 'inf'); catch; end
try set_param(blk, 'Decimation', '1'); catch; end
try set_param(blk, 'SaveFormat', 'Array'); catch; end
try set_param(blk, 'Save2DSignal', '2-D array (concatenate along first dimension)'); catch; end
try set_param(blk, 'FixptAsFi', 'on'); catch; end
try set_param(blk, 'SampleTime', '-1'); catch; end

% --- Instanciar To Workspace13 ---
blk = [novo_modelo, '/To Workspace13'];
add_block('built-in/ToWorkspace', blk, 'Position', [-825, 130, -735, 160]);
try set_param(blk, 'IOType', 'none'); catch; end
try set_param(blk, 'NameLocation', 'bottom'); catch; end
try set_param(blk, 'HideAutomaticName', 'on'); catch; end
try set_param(blk, 'CodeProfilingOverride', 'inherit'); catch; end
try set_param(blk, 'ExecutionOrder', 'Based on priority'); catch; end
try set_param(blk, 'StatePerturbationForJacobian', 'auto'); catch; end
try set_param(blk, 'ExtModeUploadOption', 'none'); catch; end
try set_param(blk, 'VariableName', 'LFSR'); catch; end
try set_param(blk, 'MaxDataPoints', 'inf'); catch; end
try set_param(blk, 'Decimation', '1'); catch; end
try set_param(blk, 'SaveFormat', 'Array'); catch; end
try set_param(blk, 'Save2DSignal', '2-D array (concatenate along first dimension)'); catch; end
try set_param(blk, 'FixptAsFi', 'on'); catch; end
try set_param(blk, 'SampleTime', '-1'); catch; end

% --- Instanciar To Workspace2 ---
blk = [novo_modelo, '/To Workspace2'];
add_block('built-in/ToWorkspace', blk, 'Position', [-155, 125, -65, 155]);
try set_param(blk, 'IOType', 'none'); catch; end
try set_param(blk, 'NameLocation', 'bottom'); catch; end
try set_param(blk, 'HideAutomaticName', 'on'); catch; end
try set_param(blk, 'CodeProfilingOverride', 'inherit'); catch; end
try set_param(blk, 'ExecutionOrder', 'Based on priority'); catch; end
try set_param(blk, 'StatePerturbationForJacobian', 'auto'); catch; end
try set_param(blk, 'ExtModeUploadOption', 'none'); catch; end
try set_param(blk, 'VariableName', 'data_out_f0'); catch; end
try set_param(blk, 'MaxDataPoints', 'inf'); catch; end
try set_param(blk, 'Decimation', '1'); catch; end
try set_param(blk, 'SaveFormat', 'Array'); catch; end
try set_param(blk, 'Save2DSignal', '2-D array (concatenate along first dimension)'); catch; end
try set_param(blk, 'FixptAsFi', 'on'); catch; end
try set_param(blk, 'SampleTime', '-1'); catch; end


% --- Instanciar To Workspace3 ---
blk = [novo_modelo, '/To Workspace3'];
add_block('built-in/ToWorkspace', blk, 'Position', [-155, 165, -65, 195]);
try set_param(blk, 'IOType', 'none'); catch; end
try set_param(blk, 'NameLocation', 'bottom'); catch; end
try set_param(blk, 'HideAutomaticName', 'on'); catch; end
try set_param(blk, 'CodeProfilingOverride', 'inherit'); catch; end
try set_param(blk, 'ExecutionOrder', 'Based on priority'); catch; end
try set_param(blk, 'StatePerturbationForJacobian', 'auto'); catch; end
try set_param(blk, 'ExtModeUploadOption', 'none'); catch; end
try set_param(blk, 'VariableName', 'data_out_f1'); catch; end
try set_param(blk, 'MaxDataPoints', 'inf'); catch; end
try set_param(blk, 'Decimation', '1'); catch; end
try set_param(blk, 'SaveFormat', 'Array'); catch; end
try set_param(blk, 'Save2DSignal', '2-D array (concatenate along first dimension)'); catch; end
try set_param(blk, 'FixptAsFi', 'on'); catch; end
try set_param(blk, 'SampleTime', '-1'); catch; end

% --- Instanciar To Workspace4 ---
blk = [novo_modelo, '/To Workspace4'];
add_block('built-in/ToWorkspace', blk, 'Position', [-155, 205, -65, 235]);
try set_param(blk, 'IOType', 'none'); catch; end
try set_param(blk, 'NameLocation', 'bottom'); catch; end
try set_param(blk, 'HideAutomaticName', 'on'); catch; end
try set_param(blk, 'CodeProfilingOverride', 'inherit'); catch; end
try set_param(blk, 'ExecutionOrder', 'Based on priority'); catch; end
try set_param(blk, 'StatePerturbationForJacobian', 'auto'); catch; end
try set_param(blk, 'ExtModeUploadOption', 'none'); catch; end
try set_param(blk, 'VariableName', 'data_out_f2'); catch; end
try set_param(blk, 'MaxDataPoints', 'inf'); catch; end
try set_param(blk, 'Decimation', '1'); catch; end
try set_param(blk, 'SaveFormat', 'Array'); catch; end
try set_param(blk, 'Save2DSignal', '2-D array (concatenate along first dimension)'); catch; end
try set_param(blk, 'FixptAsFi', 'on'); catch; end
try set_param(blk, 'SampleTime', '-1'); catch; end

% --- Instanciar To Workspace5 ---
blk = [novo_modelo, '/To Workspace5'];
add_block('built-in/ToWorkspace', blk, 'Position', [-155, 245, -65, 275]);
try set_param(blk, 'IOType', 'none'); catch; end
try set_param(blk, 'NameLocation', 'bottom'); catch; end
try set_param(blk, 'HideAutomaticName', 'on'); catch; end
try set_param(blk, 'CodeProfilingOverride', 'inherit'); catch; end
try set_param(blk, 'ExecutionOrder', 'Based on priority'); catch; end
try set_param(blk, 'StatePerturbationForJacobian', 'auto'); catch; end
try set_param(blk, 'ExtModeUploadOption', 'none'); catch; end
try set_param(blk, 'VariableName', 'data_out_f3'); catch; end
try set_param(blk, 'MaxDataPoints', 'inf'); catch; end
try set_param(blk, 'Decimation', '1'); catch; end
try set_param(blk, 'SaveFormat', 'Array'); catch; end
try set_param(blk, 'Save2DSignal', '2-D array (concatenate along first dimension)'); catch; end
try set_param(blk, 'FixptAsFi', 'on'); catch; end
try set_param(blk, 'SampleTime', '-1'); catch; end

% --- Instanciar To Workspace6 ---
blk = [novo_modelo, '/To Workspace6'];
add_block('built-in/ToWorkspace', blk, 'Position', [-155, 290, -65, 320]);
try set_param(blk, 'IOType', 'none'); catch; end
try set_param(blk, 'NameLocation', 'bottom'); catch; end
try set_param(blk, 'HideAutomaticName', 'on'); catch; end
try set_param(blk, 'CodeProfilingOverride', 'inherit'); catch; end
try set_param(blk, 'ExecutionOrder', 'Based on priority'); catch; end
try set_param(blk, 'StatePerturbationForJacobian', 'auto'); catch; end
try set_param(blk, 'ExtModeUploadOption', 'none'); catch; end
try set_param(blk, 'VariableName', 'data_out_f4'); catch; end
try set_param(blk, 'MaxDataPoints', 'inf'); catch; end
try set_param(blk, 'Decimation', '1'); catch; end
try set_param(blk, 'SaveFormat', 'Array'); catch; end
try set_param(blk, 'Save2DSignal', '2-D array (concatenate along first dimension)'); catch; end
try set_param(blk, 'FixptAsFi', 'on'); catch; end
try set_param(blk, 'SampleTime', '-1'); catch; end

% --- Instanciar To Workspace7 ---
blk = [novo_modelo, '/To Workspace7'];
add_block('built-in/ToWorkspace', blk, 'Position', [-155, 335, -65, 365]);
try set_param(blk, 'IOType', 'none'); catch; end
try set_param(blk, 'NameLocation', 'bottom'); catch; end
try set_param(blk, 'HideAutomaticName', 'on'); catch; end
try set_param(blk, 'CodeProfilingOverride', 'inherit'); catch; end
try set_param(blk, 'ExecutionOrder', 'Based on priority'); catch; end
try set_param(blk, 'StatePerturbationForJacobian', 'auto'); catch; end
try set_param(blk, 'ExtModeUploadOption', 'none'); catch; end
try set_param(blk, 'VariableName', 'data_out_f5'); catch; end
try set_param(blk, 'MaxDataPoints', 'inf'); catch; end
try set_param(blk, 'Decimation', '1'); catch; end
try set_param(blk, 'SaveFormat', 'Array'); catch; end
try set_param(blk, 'Save2DSignal', '2-D array (concatenate along first dimension)'); catch; end
try set_param(blk, 'FixptAsFi', 'on'); catch; end
try set_param(blk, 'SampleTime', '-1'); catch; end

% --- Instanciar To Workspace8 ---
blk = [novo_modelo, '/To Workspace8'];
add_block('built-in/ToWorkspace', blk, 'Position', [-155, 380, -65, 410]);
try set_param(blk, 'IOType', 'none'); catch; end
try set_param(blk, 'NameLocation', 'bottom'); catch; end
try set_param(blk, 'HideAutomaticName', 'on'); catch; end
try set_param(blk, 'CodeProfilingOverride', 'inherit'); catch; end
try set_param(blk, 'ExecutionOrder', 'Based on priority'); catch; end
try set_param(blk, 'StatePerturbationForJacobian', 'auto'); catch; end
try set_param(blk, 'ExtModeUploadOption', 'none'); catch; end
try set_param(blk, 'VariableName', 'data_out_f6'); catch; end
try set_param(blk, 'MaxDataPoints', 'inf'); catch; end
try set_param(blk, 'Decimation', '1'); catch; end
try set_param(blk, 'SaveFormat', 'Array'); catch; end
try set_param(blk, 'Save2DSignal', '2-D array (concatenate along first dimension)'); catch; end
try set_param(blk, 'FixptAsFi', 'on'); catch; end
try set_param(blk, 'SampleTime', '-1'); catch; end

% --- Instanciar To Workspace9 ---
blk = [novo_modelo, '/To Workspace9'];
add_block('built-in/ToWorkspace', blk, 'Position', [-155, 425, -65, 455]);
try set_param(blk, 'IOType', 'none'); catch; end
try set_param(blk, 'NameLocation', 'bottom'); catch; end
try set_param(blk, 'HideAutomaticName', 'on'); catch; end
try set_param(blk, 'CodeProfilingOverride', 'inherit'); catch; end
try set_param(blk, 'ExecutionOrder', 'Based on priority'); catch; end
try set_param(blk, 'StatePerturbationForJacobian', 'auto'); catch; end
try set_param(blk, 'ExtModeUploadOption', 'none'); catch; end
try set_param(blk, 'VariableName', 'data_out_f7'); catch; end
try set_param(blk, 'MaxDataPoints', 'inf'); catch; end
try set_param(blk, 'Decimation', '1'); catch; end
try set_param(blk, 'SaveFormat', 'Array'); catch; end
try set_param(blk, 'Save2DSignal', '2-D array (concatenate along first dimension)'); catch; end
try set_param(blk, 'FixptAsFi', 'on'); catch; end
try set_param(blk, 'SampleTime', '-1'); catch; end

% --- Instanciar Vitis Model Composer Hub ---
blk = [novo_modelo, '/Vitis Model Composer Hub'];
add_block('vmcUtilities/Vitis Model Composer Hub', blk, 'Position', [-623, 453, -568, 506]);
try set_param(blk, 'CodeGeneration', 'off'); catch; end
try set_param(blk, 'SubsystemName', 'OTFS_Tx'); catch; end
try set_param(blk, 'DUTSubsystemName', ''); catch; end
try set_param(blk, 'BlockHierPath', 'OTFS_M256N32B154P40/OTFS_Tx'); catch; end
try set_param(blk, 'CompilationType', 'HDLCompilation'); catch; end
try set_param(blk, 'SubsystemType', 'HDLNode'); catch; end
try set_param(blk, 'ExportTypeV2', 'IP Catalog'); catch; end
try set_param(blk, 'AIEArrayConfig', ''); catch; end
try set_param(blk, 'StartColumn', '1'); catch; end
try set_param(blk, 'NumberOfColumns', '1'); catch; end
try set_param(blk, 'TargetDirectory', './netlist'); catch; end
try set_param(blk, 'exportDesign', 'off'); catch; end
try set_param(blk, 'analyzeDesign', 'off'); catch; end
try set_param(blk, 'validateDesignOnHw', 'off'); catch; end
try set_param(blk, 'ExportType', 'AI Engines'); catch; end
try set_param(blk, 'IpVendor', 'xilinx.com'); catch; end
try set_param(blk, 'IpLibrary', 'hls'); catch; end
try set_param(blk, 'IpName', ''); catch; end
try set_param(blk, 'IpVersion', '1.0'); catch; end
try set_param(blk, 'IpHWLanguage', 'Verilog'); catch; end
try set_param(blk, 'AieCompilerOptions', '{}'); catch; end
try set_param(blk, 'AieSimulatorOptions', '{}'); catch; end
try set_param(blk, 'CreateTestbench', 'off'); catch; end
try set_param(blk, 'TestbenchStackSize', '10'); catch; end
try set_param(blk, 'RunRtlSim', 'off'); catch; end
try set_param(blk, 'RunCSim', 'off'); catch; end
try set_param(blk, 'RunAieSim', 'off'); catch; end
try set_param(blk, 'AieSimTimeout', '50000'); catch; end
try set_param(blk, 'RunAieSimProfiling', 'off'); catch; end
try set_param(blk, 'LaunchVitisAnalyzer', 'off'); catch; end
try set_param(blk, 'PlotOutput', 'off'); catch; end
try set_param(blk, 'RunX86Sim', 'off'); catch; end
try set_param(blk, 'X86SimTimeout', '10'); catch; end
try set_param(blk, 'GenHwImage', 'off'); catch; end
try set_param(blk, 'GenLibadfXo', 'off'); catch; end
try set_param(blk, 'GenHwValidationCode', 'off'); catch; end
try set_param(blk, 'PlatformType', 'Not Specified'); catch; end
try set_param(blk, 'Platform', ''); catch; end
try set_param(blk, 'HwSystemType', 'Baremetal'); catch; end
try set_param(blk, 'HwValidationTarget', 'hw'); catch; end
try set_param(blk, 'CommonSwDir', ''); catch; end
try set_param(blk, 'SdkDirectory', ''); catch; end
try set_param(blk, 'ProjDevice', 'xczu48dr-fsvg1517-2-e'); catch; end
try set_param(blk, 'ProjDevicePart', 'xczu48dr-fsvg1517-2-e'); catch; end
try set_param(blk, 'AIEType', 'None'); catch; end
try set_param(blk, 'SamplePeriod', '-1'); catch; end
try set_param(blk, 'ClockFrequency', '200'); catch; end
try set_param(blk, 'DataPathParallelism', '1'); catch; end
try set_param(blk, 'xilinxfamily', 'zynquplusRFSOC'); catch; end
try set_param(blk, 'part', 'xczu48dr'); catch; end
try set_param(blk, 'speed', '-2-e'); catch; end
try set_param(blk, 'package', 'fsvg1517'); catch; end
try set_param(blk, 'directory', './netlist'); catch; end
try set_param(blk, 'testbench', 'off'); catch; end
try set_param(blk, 'incr_netlist', 'off'); catch; end
try set_param(blk, 'synthesis_tool', 'Vivado'); catch; end
try set_param(blk, 'clock_wrapper', 'Clock Enables'); catch; end
try set_param(blk, 'dbl_ovrd', 'According to Block Masks'); catch; end
try set_param(blk, 'dcm_input_clock_period', '10'); catch; end
try set_param(blk, 'sysclk_period', str_tsim); catch; end
try set_param(blk, 'simulink_period', str_tfpga); catch; end
try set_param(blk, 'eval_field', '0'); catch; end
try set_param(blk, 'IPInfoJsonString', '{"DUTSubsystemName":"OTFS_Tx","HDLSubsystem":{"SubsystemName":"OTFS_Tx","IPName":"OTFS_Tx","IPLibrary":"VMC","IPVendor":"User Company","IPVersion":"1.0","TargetDirectory":"C:/IPs/M256N32B154P40/IP_OTFS","SubsystemDir":"C:/IPs/M256N32B154P40/IP_OTFS\\ip\\OTFS_Tx","FreqHz":"19200000"},"SubsystemTag":"HDLNode"}'); catch; end
try set_param(blk, 'LogFileName', 'C:\IPs\M256N32B154P40\IP_OTFS\model_composer.log'); catch; end
try set_param(blk, 'NThreads', '4'); catch; end
try set_param(blk, 'IPConfigFile', 'C:\Users\pedro\AppData\Local\Temp\vmctmp-15970944911762700632\OTFS_M256N32B154P40_ipconfig.json'); catch; end
try set_param(blk, 'IOType', 'none'); catch; end
try set_param(blk, 'NameLocation', 'bottom'); catch; end
try set_param(blk, 'CodeProfilingOverride', 'inherit'); catch; end
try set_param(blk, 'LibraryVersion', '7.3'); catch; end
try set_param(blk, 'UserDataPersistent', 'on'); catch; end
try set_param(blk, 'ExecutionOrder', 'Based on priority'); catch; end
try set_param(blk, 'StatePerturbationForJacobian', 'auto'); catch; end
try set_param(blk, 'CopyFcn', 'vmcHubCallback(gcb, ''copy'');'); catch; end
try set_param(blk, 'DeleteFcn', 'vmcHubCallback(gcb, ''close'');'); catch; end
try set_param(blk, 'LoadFcn', 'xmcHubInit(gcbh);'); catch; end
try set_param(blk, 'ModelCloseFcn', 'vmcHubCallback(gcb, ''close'');'); catch; end
try set_param(blk, 'PreSaveFcn', 'vmcHubCallback(gcb, ''preSave'');'); catch; end
try set_param(blk, 'InitFcn', 'set_param(bdroot, ''SortAllBlocksInOneTask'', ''on'');'); catch; end
try set_param(blk, 'StopFcn', 'set_param(bdroot, ''SortAllBlocksInOneTask'', ''off'');'); catch; end
try set_param(blk, 'OpenFcn', 'vmcHubCallback(gcbh, ''open'')'); catch; end
try set_param(blk, 'ExtModeUploadOption', 'none'); catch; end
try set_param(blk, 'FunctionName', 'XilinxCompiler'); catch; end
try set_param(blk, 'Parameters', 'maskwsvariables'); catch; end
try set_param(blk, 'SFunctionModules', ''''''); catch; end
try set_param(blk, 'SubsystemName', 'OTFS_Tx'); catch; end
try set_param(blk, 'BlockHierPath', 'OTFS_M256N32B154P40/OTFS_Tx'); catch; end
try set_param(blk, 'CompilationType', 'HDLCompilation'); catch; end
try set_param(blk, 'SubsystemType', 'HDLNode'); catch; end
try set_param(blk, 'ExportTypeV2', 'IP Catalog'); catch; end
try set_param(blk, 'StartColumn', '1'); catch; end
try set_param(blk, 'NumberOfColumns', '1'); catch; end
try set_param(blk, 'TargetDirectory', './netlist'); catch; end
try set_param(blk, 'ExportType', 'AI Engines'); catch; end
try set_param(blk, 'IpVendor', 'xilinx.com'); catch; end
try set_param(blk, 'IpLibrary', 'hls'); catch; end
try set_param(blk, 'IpVersion', '1.0'); catch; end
try set_param(blk, 'IpHWLanguage', 'Verilog'); catch; end
try set_param(blk, 'AieCompilerOptions', '{}'); catch; end
try set_param(blk, 'TestbenchStackSize', '10'); catch; end
try set_param(blk, 'AieSimTimeout', '50000'); catch; end
try set_param(blk, 'PlatformType', 'Not Specified'); catch; end
try set_param(blk, 'HwSystemType', 'Baremetal'); catch; end
try set_param(blk, 'HwValidationTarget', 'hw'); catch; end
try set_param(blk, 'ProjDevice', 'xczu48dr-fsvg1517-2-e'); catch; end
try set_param(blk, 'SamplePeriod', '-1'); catch; end
try set_param(blk, 'ClockFrequency', '200'); catch; end
try set_param(blk, 'DataPathParallelism', '1'); catch; end
try set_param(blk, 'xilinxfamily', 'zynquplusRFSOC'); catch; end
try set_param(blk, 'part', 'xczu48dr'); catch; end
try set_param(blk, 'speed', '-2-e'); catch; end
try set_param(blk, 'package', 'fsvg1517'); catch; end
try set_param(blk, 'directory', './netlist'); catch; end
try set_param(blk, 'synthesis_tool', 'Vivado'); catch; end
try set_param(blk, 'clock_wrapper', 'Clock Enables'); catch; end
try set_param(blk, 'dbl_ovrd', 'According to Block Masks'); catch; end
try set_param(blk, 'dcm_input_clock_period', '10'); catch; end
try set_param(blk, 'sysclk_period', '5.2083333333333336e+01'); catch; end
try set_param(blk, 'simulink_period', '5.2083333333333333e-08'); catch; end
try set_param(blk, 'LogFileName', 'C:\IPs\M256N32B154P40\IP_OTFS\model_composer.log'); catch; end
try set_param(blk, 'NThreads', '4'); catch; end

% --- Instanciar m_ready ---
blk = [novo_modelo, '/m_ready'];
add_block('built-in/Step', blk, 'Position', [-690, 162, -660, 178]);
try set_param(blk, 'IOType', 'none'); catch; end
try set_param(blk, 'NameLocation', 'bottom'); catch; end
try set_param(blk, 'HideAutomaticName', 'on'); catch; end
try set_param(blk, 'CodeProfilingOverride', 'inherit'); catch; end
try set_param(blk, 'ExecutionOrder', 'Based on priority'); catch; end
try set_param(blk, 'StatePerturbationForJacobian', 'auto'); catch; end
try set_param(blk, 'ExtModeUploadOption', 'none'); catch; end
try set_param(blk, 'Time', '20*T_sim'); catch; end
try set_param(blk, 'Before', '0'); catch; end
try set_param(blk, 'After', '1'); catch; end
try set_param(blk, 'OutDataTypeStr', 'double'); catch; end
try set_param(blk, 'SampleTime', 'T_sim'); catch; end
try set_param(blk, 'VectorParams1D', 'on'); catch; end
try set_param(blk, 'ZeroCross', 'on'); catch; end

% --- Instanciar reset ---
blk = [novo_modelo, '/reset'];
add_block('built-in/Step', blk, 'Position', [-1270, 178, -1200, 192]);
try set_param(blk, 'IOType', 'none'); catch; end
try set_param(blk, 'NameLocation', 'bottom'); catch; end
try set_param(blk, 'HideAutomaticName', 'on'); catch; end
try set_param(blk, 'CodeProfilingOverride', 'inherit'); catch; end
try set_param(blk, 'ExecutionOrder', 'Based on priority'); catch; end
try set_param(blk, 'StatePerturbationForJacobian', 'auto'); catch; end
try set_param(blk, 'ExtModeUploadOption', 'none'); catch; end
try set_param(blk, 'Time', '40*T_sim'); catch; end
try set_param(blk, 'Before', '1'); catch; end
try set_param(blk, 'After', '0'); catch; end
try set_param(blk, 'OutDataTypeStr', 'double'); catch; end
try set_param(blk, 'SampleTime', 'T_sim'); catch; end
try set_param(blk, 'VectorParams1D', 'on'); catch; end
try set_param(blk, 'ZeroCross', 'on'); catch; end

pause(2);

% add lines - main
add_line(novo_modelo, 'Constant1/1', 'OTFS_Tx/5', 'autorouting', 'on');
add_line(novo_modelo, 'Pulse Generator/1', 'To Workspace/1', 'autorouting', 'on');
add_line(novo_modelo, 'reset/1', 'LFSR_Tx/1', 'autorouting', 'on');
add_line(novo_modelo, 'reset/1', 'OTFS_Tx/1', 'autorouting', 'on');
add_line(novo_modelo, 'm_ready/1', 'OTFS_Tx/2', 'autorouting', 'on');
add_line(novo_modelo, 'OTFS_Tx/1', 'Bit Slice6/1', 'autorouting', 'on');
add_line(novo_modelo, 'OTFS_Tx/1', 'Bit Slice7/1', 'autorouting', 'on');
add_line(novo_modelo, 'OTFS_Tx/1', 'Bit Slice5/1', 'autorouting', 'on');
add_line(novo_modelo, 'OTFS_Tx/1', 'Bit Slice4/1', 'autorouting', 'on');
add_line(novo_modelo, 'OTFS_Tx/1', 'Bit Slice3/1', 'autorouting', 'on');
add_line(novo_modelo, 'OTFS_Tx/1', 'Bit Slice2/1', 'autorouting', 'on');
add_line(novo_modelo, 'OTFS_Tx/1', 'Bit Slice1/1', 'autorouting', 'on');
add_line(novo_modelo, 'OTFS_Tx/1', 'Bit Slice/1', 'autorouting', 'on');
add_line(novo_modelo, 'Bit Slice/1', 'To Workspace2/1', 'autorouting', 'on');
add_line(novo_modelo, 'Bit Slice1/1', 'To Workspace3/1', 'autorouting', 'on');
add_line(novo_modelo, 'Bit Slice2/1', 'To Workspace4/1', 'autorouting', 'on');
add_line(novo_modelo, 'Bit Slice3/1', 'To Workspace5/1', 'autorouting', 'on');
add_line(novo_modelo, 'Bit Slice4/1', 'To Workspace6/1', 'autorouting', 'on');
add_line(novo_modelo, 'Bit Slice5/1', 'To Workspace7/1', 'autorouting', 'on');
add_line(novo_modelo, 'Bit Slice6/1', 'To Workspace8/1', 'autorouting', 'on');
add_line(novo_modelo, 'Bit Slice7/1', 'To Workspace9/1', 'autorouting', 'on');
add_line(novo_modelo, 'OTFS_Tx/3', 'Data Type Conversion/1', 'autorouting', 'on');
add_line(novo_modelo, 'QAM_Mapper/1', 'OTFS_Tx/3', 'autorouting', 'on');
add_line(novo_modelo, 'LFSR_Tx/1', 'To Workspace1/1', 'autorouting', 'on');
add_line(novo_modelo, 'LFSR_Tx/1', 'To Workspace13/1', 'autorouting', 'on');
add_line(novo_modelo, 'LFSR_Tx/1', 'QAM_Mapper/1', 'autorouting', 'on');
add_line(novo_modelo, 'Direct Lookup Table (n-D)/1', 'LFSR_Tx/3', 'autorouting', 'on');
add_line(novo_modelo, 'From Workspace/1', 'Direct Lookup Table (n-D)/1', 'autorouting', 'on');
add_line(novo_modelo, 'Constant/1', 'LFSR_Tx/4', 'autorouting', 'on');
add_line(novo_modelo, 'Delay/1', 'To Workspace11/1', 'autorouting', 'on');
add_line(novo_modelo, 'LFSR_Tx/2', 'QAM_Mapper/2', 'autorouting', 'on');
add_line(novo_modelo, 'OTFS_Tx/2', 'To Workspace12/1', 'autorouting', 'on');
add_line(novo_modelo, 'QAM_Mapper/3', 'To Workspace10/1', 'autorouting', 'on');
add_line(novo_modelo, 'QAM_Mapper/3', 'OTFS_Tx/4', 'autorouting', 'on');
add_line(novo_modelo, 'Data Type Conversion/1', 'Delay/1', 'autorouting', 'on');
add_line(novo_modelo, 'Data Type Conversion/1', 'LFSR_Tx/2', 'autorouting', 'on');

function idx = obter_porta_in(subsys, nome)
    blks = find_system(subsys, 'SearchDepth', 1, 'BlockType', 'Inport');
    idx = 1; 
    for k = 1:length(blks)
        if strcmp(get_param(blks{k}, 'Name'), nome)
            idx = str2double(get_param(blks{k}, 'Port')); return;
        end
    end
end
function idx = obter_porta_out(subsys, nome)
    blks = find_system(subsys, 'SearchDepth', 1, 'BlockType', 'Outport');
    idx = 1; 
    for k = 1:length(blks)
        if strcmp(get_param(blks{k}, 'Name'), nome)
            idx = str2double(get_param(blks{k}, 'Port')); return;
        end
    end
end
