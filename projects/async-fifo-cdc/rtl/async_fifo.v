`timescale 1ns/1ps

// Top-level parameterized Asynchronous FIFO with Gray-code CDC.
// Supports independent write and read clocks (DEPTH = 2^ADDR_WIDTH).
// Note: ADDR_WIDTH must be >= 2 for the full-flag MSB inversion slice.
module async_fifo #(
    parameter integer DATA_WIDTH = 8,
    parameter integer ADDR_WIDTH = 4
) (
    // Write clock domain
    input  wire                  wr_clk,
    input  wire                  wr_rst_n,
    input  wire                  wr_en,
    input  wire [DATA_WIDTH-1:0] wr_data,
    output wire                  full,

    // Read clock domain
    input  wire                  rd_clk,
    input  wire                  rd_rst_n,
    input  wire                  rd_en,
    output wire [DATA_WIDTH-1:0] rd_data,
    output wire                  empty
);

    wire [ADDR_WIDTH-1:0] wr_addr;
    wire [ADDR_WIDTH-1:0] rd_addr;
    wire [ADDR_WIDTH:0]   wr_ptr_gray;
    wire [ADDR_WIDTH:0]   rd_ptr_gray;
    wire [ADDR_WIDTH:0]   wr_ptr_gray_sync;
    wire [ADDR_WIDTH:0]   rd_ptr_gray_sync;

    // Synchronize read pointer into write clock domain.
    sync_2ff #(
        .WIDTH(ADDR_WIDTH + 1)
    ) u_sync_r2w (
        .clk   (wr_clk),
        .rst_n (wr_rst_n),
        .d_in  (rd_ptr_gray),
        .d_out (rd_ptr_gray_sync)
    );

    // Synchronize write pointer into read clock domain.
    sync_2ff #(
        .WIDTH(ADDR_WIDTH + 1)
    ) u_sync_w2r (
        .clk   (rd_clk),
        .rst_n (rd_rst_n),
        .d_in  (wr_ptr_gray),
        .d_out (wr_ptr_gray_sync)
    );

    // Write domain pointer and full logic.
    wr_ptr_full #(
        .ADDR_WIDTH(ADDR_WIDTH)
    ) u_wr_ptr_full (
        .wr_clk           (wr_clk),
        .wr_rst_n         (wr_rst_n),
        .wr_en            (wr_en),
        .rd_ptr_gray_sync (rd_ptr_gray_sync),
        .wr_addr          (wr_addr),
        .wr_ptr_gray      (wr_ptr_gray),
        .full             (full)
    );

    // Read domain pointer and empty logic.
    rd_ptr_empty #(
        .ADDR_WIDTH(ADDR_WIDTH)
    ) u_rd_ptr_empty (
        .rd_clk           (rd_clk),
        .rd_rst_n         (rd_rst_n),
        .rd_en            (rd_en),
        .wr_ptr_gray_sync (wr_ptr_gray_sync),
        .rd_addr          (rd_addr),
        .rd_ptr_gray      (rd_ptr_gray),
        .empty            (empty)
    );

    // Dual-clock storage memory.
    fifo_mem #(
        .DATA_WIDTH(DATA_WIDTH),
        .ADDR_WIDTH(ADDR_WIDTH)
    ) u_fifo_mem (
        .wr_clk  (wr_clk),
        .wr_en   (wr_en),
        .full    (full),
        .wr_addr (wr_addr),
        .wr_data (wr_data),
        .rd_addr (rd_addr),
        .rd_data (rd_data)
    );

endmodule
