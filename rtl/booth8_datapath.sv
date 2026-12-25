`timescale 1ns/10ps
module booth8_datapath #(
    parameter int Width = 8
) (
    input  logic clk_i,
    input  logic rst_ni,
    input  logic load_en,
    input  logic step_en,
    input  logic [1:0] iter_i,          // 0..2, current radix-8 iteration
    input  logic [Width-1:0] a_i,
    input  logic [Width-1:0] b_i,
    output logic [2*Width-1:0] product_o
);

logic [Width-1:0]   mc_q, mc_d;
logic [Width-1:0]   mq_q, mq_d;
logic [2:0]         qlow_q, qlow_d;
logic [2*Width-1:0] acc_q, acc_d;

logic [3:0]         booth_bits;
logic               neg_sel;
logic [Width+2:0]   pp_mag;          // 0..4x with sign, Width+3 bits
logic [2*Width-1:0] pp_ext;
logic [2*Width-1:0] pp_shifted;

logic [Width+2:0]   mc_x1, mc_x3;

always_comb begin
    mc_x1 = {3'b000, mc_q};
    mc_x3 = {3'b000, mc_q} + {2'b00, mc_q, 1'b0};

    booth_bits = {mq_q[2:0], qlow_q[2]};
    neg_sel    = 1'b0;
    pp_mag     = '0;
    case (booth_bits)
        4'b0000, 4'b1111: begin neg_sel = 1'b0; pp_mag = '0; end
        4'b0001, 4'b0010: begin neg_sel = 1'b0; pp_mag = mc_x1; end
        4'b0011, 4'b0100: begin neg_sel = 1'b0; pp_mag = {mc_x1[Width+1:0], 1'b0}; end
        4'b0101, 4'b0110: begin neg_sel = 1'b0; pp_mag = mc_x3; end
        4'b0111:          begin neg_sel = 1'b0; pp_mag = {mc_x1[Width:0], 2'b00}; end
        4'b1000:          begin neg_sel = 1'b1; pp_mag = {mc_x1[Width:0], 2'b00}; end
        4'b1001, 4'b1010: begin neg_sel = 1'b1; pp_mag = mc_x3; end
        4'b1011, 4'b1100: begin neg_sel = 1'b1; pp_mag = {mc_x1[Width+1:0], 1'b0}; end
        4'b1101, 4'b1110: begin neg_sel = 1'b1; pp_mag = mc_x1; end
        default:          begin neg_sel = 1'b0; pp_mag = '0; end
    endcase
    if (neg_sel) pp_mag = -pp_mag;
    pp_ext     = {{(2*Width-(Width+3)){pp_mag[Width+2]}}, pp_mag};
    pp_shifted = pp_ext << (3*iter_i);
end

always_comb begin
    mc_d      = mc_q;
    mq_d      = mq_q;
    qlow_d    = qlow_q;
    acc_d     = acc_q;

    if (load_en) begin
        mc_d   = a_i;
        mq_d   = b_i;
        qlow_d = 3'b000;
        acc_d  = '0;
    end else if (step_en) begin
        acc_d  = acc_q + pp_shifted;
        qlow_d = mq_q[2:0];
        mq_d   = {3'b000, mq_q[Width-1:3]};
    end
end

always_ff @(posedge clk_i, negedge rst_ni) begin
    if (rst_ni == 1'b0) begin
        mc_q      <= '0;
        mq_q      <= '0;
        qlow_q    <= '0;
        acc_q     <= '0;
    end else begin
        mc_q      <= mc_d;
        mq_q      <= mq_d;
        qlow_q    <= qlow_d;
        acc_q     <= acc_d;
    end
end

assign product_o = acc_q;

endmodule
