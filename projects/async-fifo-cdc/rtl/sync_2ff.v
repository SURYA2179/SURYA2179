`timescale 1ns/1ps

// Two-stage flip-flop synchronizer for Clock Domain Crossing (CDC).
// Synchronizes a Gray-coded pointer or single-bit control signal into the
// destination clock domain to reduce metastability risk.
module sync_2ff #(
    parameter integer WIDTH = 4
) (
    input  wire             clk,
    input  wire             rst_n,
    input  wire [WIDTH-1:0] d_in,
    output reg  [WIDTH-1:0] d_out
);

    reg [WIDTH-1:0] sync_stage1;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            sync_stage1 <= {WIDTH{1'b0}};
            d_out       <= {WIDTH{1'b0}};
        end else begin
            sync_stage1 <= d_in;
            d_out       <= sync_stage1;
        end
    end

endmodule
