# defining design clk
create_clock -name clk_i -period 10 -waveform {0 5} [get_ports "clk_i"]
set_clock_transition -rise 0.1 [get_clocks "clk_i"]
set_clock_transition -fall 0.1 [get_clocks "clk_i"]
set_clock_uncertainty 0.01 [get_ports "clk_i"]

# setting I/Os delays
set_input_delay -max 1.0 [get_ports rst_ni]  -clock [get_clocks clk_i]
set_input_delay -max 1.0 [get_ports start_i] -clock [get_clocks clk_i]
set_input_delay -max 1.0 [get_ports a_i]     -clock [get_clocks clk_i]
set_input_delay -max 1.0 [get_ports b_i]     -clock [get_clocks clk_i]

set_output_delay -max 1.0 [get_ports product_o] -clock [get_clocks clk_i]
set_output_delay -max 1.0 [get_ports done_o]    -clock [get_clocks clk_i]
set_output_delay -max 1.0 [get_ports busy_o]    -clock [get_clocks clk_i]
# Apply only when the external interface guarantees a 1 ns minimum arrival.
set_input_delay -min 1.0 -clock clk_i [get_ports {rst_ni start_i a_i[*] b_i[*]}]
