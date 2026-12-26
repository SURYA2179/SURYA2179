`timescale 1ns/1ps

// Read-domain pointer control and empty flag generation.
// Uses (ADDR_WIDTH + 1)-bit binary/Gray pointers synchronized across CDC.
module rd_ptr_empty #(
    parameter integer ADDR_WIDTH = 4
) (
    input  wire                  rd_clk,
    input  wire                  rd_rst_n,
    input  wire                  rd_en,
    input  wire [ADDR_WIDTH:0]   wr_ptr_gray_sync,
    output wire [ADDR_WIDTH-1:0] rd_addr,
    output reg  [ADDR_WIDTH:0]   rd_ptr_gray,
    output reg                   empty
);

    reg  [ADDR_WIDTH:0] rd_ptr_bin;
    wire [ADDR_WIDTH:0] rd_ptr_bin_next;
    wire [ADDR_WIDTH:0] rd_ptr_gray_next;
    wire                empty_next;

    assign rd_addr          = rd_ptr_bin[ADDR_WIDTH-1:0];
    assign rd_ptr_bin_next  = rd_ptr_bin + (rd_en & ~empty);
    assign rd_ptr_gray_next = (rd_ptr_bin_next >> 1) ^ rd_ptr_bin_next;

    // Empty when next read Gray pointer matches synchronized write Gray pointer.
    assign empty_next = (rd_ptr_gray_next == wr_ptr_gray_sync);

    always @(posedge rd_clk or negedge rd_rst_n) begin
        if (!rd_rst_n) begin
            rd_ptr_bin  <= {(ADDR_WIDTH+1){1'b0}};
            rd_ptr_gray <= {(ADDR_WIDTH+1){1'b0}};
            empty       <= 1'b1;
        end else begin
            rd_ptr_bin  <= rd_ptr_bin_next;
            rd_ptr_gray <= rd_ptr_gray_next;
            empty       <= empty_next;
        end
    end

endmodule
