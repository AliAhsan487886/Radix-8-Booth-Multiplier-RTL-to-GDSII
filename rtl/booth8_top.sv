`timescale 1ns/10ps
module booth8_top #(
    parameter int Width = 8
) (
    input  logic clk_i,
    input  logic rst_ni,
    input  logic start_i,
    input  logic [Width-1:0] a_i,
    input  logic [Width-1:0] b_i,
    output logic [2*Width-1:0] product_o,
    output logic done_o,
    output logic busy_o
);

typedef enum logic [1:0] { Idle, Load, Booth8Step, Done } state_t;
state_t state_q, state_d;

logic load_en, step_en;
logic [1:0] iter_q, iter_d;
logic done_o_r;
logic [2*Width-1:0] dp_product;

booth8_datapath #(.Width(Width)) u_datapath (
    .clk_i     (clk_i),
    .rst_ni    (rst_ni),
    .load_en   (load_en),
    .step_en   (step_en),
    .iter_i    (iter_q),
    .a_i       (a_i),
    .b_i       (b_i),
    .product_o (dp_product)
);

always_comb begin
    state_d  = state_q;
    load_en  = 1'b0;
    step_en  = 1'b0;
    iter_d   = iter_q;
    done_o_r = 1'b0;
    case (state_q)
        Idle:       if (start_i) state_d = Load;
        Load:       begin load_en = 1'b1; iter_d = 2'd0; state_d = Booth8Step; end
        Booth8Step: begin
            step_en = 1'b1;
            iter_d  = iter_q + 2'd1;
            if (iter_q == 2'd2) state_d = Done;
        end
        Done:       begin done_o_r = 1'b1; state_d = Idle; end
        default:    state_d = Idle;
    endcase
end

always_comb busy_o = (state_q != Idle);

always_ff @(posedge clk_i, negedge rst_ni) begin
    if (rst_ni == 1'b0) begin
        state_q <= Idle;
        iter_q  <= '0;
    end else begin
        state_q <= state_d;
        iter_q  <= iter_d;
    end
end

assign done_o = done_o_r;
assign product_o = dp_product;

endmodule
