# ####################################################################

#  Created by Genus(TM) Synthesis Solution 25.14-s049_1 on Thu Dec 17 11:17:16 PKT 2026

# ####################################################################

set sdc_version 2.0

set_units -capacitance 1000fF
set_units -time 1000ps

# Set the current design
current_design booth8_top

create_clock -name "clk_i" -period 10.0 -waveform {0.0 5.0} [get_ports clk_i]
set_clock_transition 0.1 [get_clocks clk_i]
set_clock_gating_check -setup 0.0 
set_input_delay -clock [get_clocks clk_i] -add_delay -max 1.0 [get_ports rst_ni]
set_input_delay -clock [get_clocks clk_i] -add_delay -max 1.0 [get_ports start_i]
set_input_delay -clock [get_clocks clk_i] -add_delay -max 1.0 [get_ports {a_i[7]}]
set_input_delay -clock [get_clocks clk_i] -add_delay -max 1.0 [get_ports {a_i[6]}]
set_input_delay -clock [get_clocks clk_i] -add_delay -max 1.0 [get_ports {a_i[5]}]
set_input_delay -clock [get_clocks clk_i] -add_delay -max 1.0 [get_ports {a_i[4]}]
set_input_delay -clock [get_clocks clk_i] -add_delay -max 1.0 [get_ports {a_i[3]}]
set_input_delay -clock [get_clocks clk_i] -add_delay -max 1.0 [get_ports {a_i[2]}]
set_input_delay -clock [get_clocks clk_i] -add_delay -max 1.0 [get_ports {a_i[1]}]
set_input_delay -clock [get_clocks clk_i] -add_delay -max 1.0 [get_ports {a_i[0]}]
set_input_delay -clock [get_clocks clk_i] -add_delay -max 1.0 [get_ports {b_i[7]}]
set_input_delay -clock [get_clocks clk_i] -add_delay -max 1.0 [get_ports {b_i[6]}]
set_input_delay -clock [get_clocks clk_i] -add_delay -max 1.0 [get_ports {b_i[5]}]
set_input_delay -clock [get_clocks clk_i] -add_delay -max 1.0 [get_ports {b_i[4]}]
set_input_delay -clock [get_clocks clk_i] -add_delay -max 1.0 [get_ports {b_i[3]}]
set_input_delay -clock [get_clocks clk_i] -add_delay -max 1.0 [get_ports {b_i[2]}]
set_input_delay -clock [get_clocks clk_i] -add_delay -max 1.0 [get_ports {b_i[1]}]
set_input_delay -clock [get_clocks clk_i] -add_delay -max 1.0 [get_ports {b_i[0]}]
set_output_delay -clock [get_clocks clk_i] -add_delay -max 1.0 [get_ports {product_o[15]}]
set_output_delay -clock [get_clocks clk_i] -add_delay -max 1.0 [get_ports {product_o[14]}]
set_output_delay -clock [get_clocks clk_i] -add_delay -max 1.0 [get_ports {product_o[13]}]
set_output_delay -clock [get_clocks clk_i] -add_delay -max 1.0 [get_ports {product_o[12]}]
set_output_delay -clock [get_clocks clk_i] -add_delay -max 1.0 [get_ports {product_o[11]}]
set_output_delay -clock [get_clocks clk_i] -add_delay -max 1.0 [get_ports {product_o[10]}]
set_output_delay -clock [get_clocks clk_i] -add_delay -max 1.0 [get_ports {product_o[9]}]
set_output_delay -clock [get_clocks clk_i] -add_delay -max 1.0 [get_ports {product_o[8]}]
set_output_delay -clock [get_clocks clk_i] -add_delay -max 1.0 [get_ports {product_o[7]}]
set_output_delay -clock [get_clocks clk_i] -add_delay -max 1.0 [get_ports {product_o[6]}]
set_output_delay -clock [get_clocks clk_i] -add_delay -max 1.0 [get_ports {product_o[5]}]
set_output_delay -clock [get_clocks clk_i] -add_delay -max 1.0 [get_ports {product_o[4]}]
set_output_delay -clock [get_clocks clk_i] -add_delay -max 1.0 [get_ports {product_o[3]}]
set_output_delay -clock [get_clocks clk_i] -add_delay -max 1.0 [get_ports {product_o[2]}]
set_output_delay -clock [get_clocks clk_i] -add_delay -max 1.0 [get_ports {product_o[1]}]
set_output_delay -clock [get_clocks clk_i] -add_delay -max 1.0 [get_ports {product_o[0]}]
set_output_delay -clock [get_clocks clk_i] -add_delay -max 1.0 [get_ports done_o]
set_output_delay -clock [get_clocks clk_i] -add_delay -max 1.0 [get_ports busy_o]
set_ideal_network [get_ports rst_ni]
set_wire_load_mode "enclosed"
set_dont_use [get_lib_cells {*/HOLDX* */BUFX2 */BUFX4}]
set_clock_uncertainty -setup 0.01 [get_ports clk_i]
set_clock_uncertainty -hold 0.01 [get_ports clk_i]
set_input_delay -min 1.0 -clock clk_i [get_ports {rst_ni start_i a_i[*] b_i[*]}]
set_input_delay -min 1.0 -clock clk_i [get_ports {rst_ni start_i a_i[*] b_i[*]}]
