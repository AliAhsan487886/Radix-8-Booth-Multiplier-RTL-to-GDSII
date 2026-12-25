// Gate-level testbench - D7 VLSI - booth8_top
// Changes vs RTL testbench: (1) SDF annotation, (2) outputs sampled 4 ns after clock edge,
// (3) no hierarchical references to RTL-internal names, (4) no parameter override (netlist has none)
`timescale 1ns/10ps
module tb_booth8_top;
    localparam int Width = 8;
    logic clk_i = 0, rst_ni = 0, start_i = 0;
    logic [Width-1:0] a_i = '0, b_i = '0;
    logic [2*Width-1:0] product_o;
    logic done_o, busy_o;

    booth8_top dut (.*);

`ifdef SDF_TEST
    initial begin
        $sdf_annotate("delays.sdf", dut, , "sdf.log", "MAXIMUM");
    end
`endif

    always #5 clk_i = ~clk_i;

    task automatic run_op(input logic [Width-1:0] a, input logic [Width-1:0] b);
        @(negedge clk_i);
        a_i = a; b_i = b; start_i = 1;
        @(negedge clk_i);
        start_i = 0;
        wait (done_o);
        @(negedge clk_i);
    endtask

    initial begin
        repeat (2) @(posedge clk_i);
        rst_ni = 1;
        run_op(8'h0D, 8'h0B);
        run_op(8'hFF, 8'hFF);
        run_op(8'h80, 8'h02);
        $finish;
    end

    always @(posedge clk_i) begin
        #4;
        if (rst_ni)
            $display("t=%0d ns prod=%h done=%b busy=%b", $time, product_o, done_o, busy_o);
    end
endmodule
