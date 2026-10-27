set rateCeinterp2x2 interp2x_default_clock_driver/clockdriver/pipelined_ce.ce_pipeline[1].ce_reg/latency_gt_0.fd_array[1].reg_comp/fd_prim_array[0].bit_is_0.fdre_comp
set rateCellsinterp2x2 [get_cells -of [filter [all_fanout -flat -endpoints [get_pins $rateCeinterp2x2/Q]] IS_ENABLE]]
set_multicycle_path -from $rateCellsinterp2x2 -to $rateCellsinterp2x2 -setup 2
set_multicycle_path -from $rateCellsinterp2x2 -to $rateCellsinterp2x2 -hold 1
