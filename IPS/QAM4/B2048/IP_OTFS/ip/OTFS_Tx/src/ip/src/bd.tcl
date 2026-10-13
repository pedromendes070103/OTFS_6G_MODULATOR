proc init { cellpath otherInfo } {                                                                                                     
	set_property CONFIG.FREQ_HZ.VALUE_SRC PROPAGATED [get_bd_pins $cellpath/clk] 
	set_property CONFIG.CLK_DOMAIN.VALUE_SRC PROPAGATED [get_bd_pins $cellpath/clk]
	set_property CONFIG.FREQ_TOLERANCE_HZ.VALUE_SRC PROPAGATED [get_bd_pins $cellpath/clk]
	set_property CONFIG.PHASE.VALUE_SRC PROPAGATED [get_bd_pins $cellpath/clk]      	
}

proc pre_propagate {cellpath otherInfo } {
    # Vivado runs this at the begining of validation
}

proc propagate {cellpath otherInfo } {
    # Vivado runs this at the end of validation
}
