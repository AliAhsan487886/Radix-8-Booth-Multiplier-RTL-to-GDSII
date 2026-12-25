`timescale 1ns/10ps

// Optional self-checking verification for the default, unsigned 8-bit design.
// Run without arguments for every input pair; +SMOKE checks representative cases.
// This testbench was added for the portfolio repository, not part of the original
// archived Cadence simulations. No new HDL simulation was run during packaging.
module tb_booth8_exhaustive;
    logic clk_i = 1'b0;
    logic rst_ni = 1'b0;
    logic start_i = 1'b0;
    logic [7:0] a_i = '0;
    logic [7:0] b_i = '0;
    logic [15:0] product_o;
    logic done_o, busy_o;
    integer tested = 0;

    booth8_top #(.Width(8)) dut (.*);
    always #5 clk_i = ~clk_i;

    task automatic check_case(input logic [7:0] a, input logic [7:0] b);
        logic [15:0] expected;
        logic observed_done;
        integer cycle;
        expected = {8'b0, a} * {8'b0, b};
        observed_done = 1'b0;
        @(negedge clk_i);
        if (busy_o !== 1'b0 || done_o !== 1'b0)
            $fatal(1, "DUT not idle before A=%0d B=%0d", a, b);
        a_i = a;
        b_i = b;
        start_i = 1'b1;
        @(negedge clk_i);
        start_i = 1'b0;
        // Sample away from the clock edge to avoid nonblocking-update races.
        for (cycle = 0; cycle < 6 && !observed_done; cycle = cycle + 1) begin
            @(negedge clk_i);
            if (done_o === 1'b1) begin
                observed_done = 1'b1;
                if (busy_o !== 1'b1 || product_o !== expected)
                    $fatal(1, "Mismatch A=%0d B=%0d got=%h expected=%h", a, b, product_o, expected);
            end
        end
        if (!observed_done)
            $fatal(1, "Timeout A=%0d B=%0d", a, b);
        @(negedge clk_i);
        if (busy_o !== 1'b0 || done_o !== 1'b0)
            $fatal(1, "Controller did not return to Idle");
        tested = tested + 1;
    endtask

    initial begin
        repeat (2) @(negedge clk_i);
        rst_ni = 1'b1;
        if ($test$plusargs("SMOKE")) begin
            check_case(8'd0, 8'd0);
            check_case(8'd0, 8'd255);
            check_case(8'd255, 8'd0);
            check_case(8'd1, 8'd255);
            check_case(8'd13, 8'd11);
            check_case(8'd255, 8'd255);
            check_case(8'd128, 8'd2);
            check_case(8'd128, 8'd128);
        end else begin
            for (integer a = 0; a < 256; a = a + 1)
                for (integer b = 0; b < 256; b = b + 1)
                    check_case(a[7:0], b[7:0]);
        end
        $display("PASS: %0d unsigned 8-bit multiplication cases", tested);
        $finish;
    end
endmodule
