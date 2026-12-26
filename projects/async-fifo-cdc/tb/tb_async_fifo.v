`timescale 1ns/1ps

// Self-checking scoreboard testbench for async_fifo.
// Supports configurable asynchronous clock half-periods via parameters
// so CI can stress fast-write/slow-read, slow-write/fast-read, and matched clocks.
module tb_async_fifo #(
    parameter integer DATA_WIDTH     = 8,
    parameter integer ADDR_WIDTH     = 4,
    parameter integer WR_HALF_PERIOD = 5,
    parameter integer RD_HALF_PERIOD = 13,
    parameter integer STRESS_WRITES  = 256
);

    localparam integer DEPTH     = 1 << ADDR_WIDTH;
    localparam integer Q_DEPTH   = 2048;

    reg                   wr_clk;
    reg                   wr_rst_n;
    reg                   wr_en;
    reg  [DATA_WIDTH-1:0] wr_data;
    wire                  full;

    reg                   rd_clk;
    reg                   rd_rst_n;
    reg                   rd_en;
    wire [DATA_WIDTH-1:0] rd_data;
    wire                  empty;

    // Scoreboard circular buffer (Verilog-2001 compatible for Icarus Verilog).
    reg [DATA_WIDTH-1:0] sb_mem [0:Q_DEPTH-1];
    integer sb_wr_idx;
    integer sb_rd_idx;
    integer sb_count;

    integer checks;
    integer wr_accepted;
    integer rd_accepted;
    integer gray_wr_checks;
    integer gray_rd_checks;
    integer seed;
    integer i;
    integer timeout_cycles;

    reg [ADDR_WIDTH:0] prev_wr_gray;
    reg [ADDR_WIDTH:0] prev_rd_gray;
    reg                stress_done;

    async_fifo #(
        .DATA_WIDTH(DATA_WIDTH),
        .ADDR_WIDTH(ADDR_WIDTH)
    ) dut (
        .wr_clk   (wr_clk),
        .wr_rst_n (wr_rst_n),
        .wr_en    (wr_en),
        .wr_data  (wr_data),
        .full     (full),
        .rd_clk   (rd_clk),
        .rd_rst_n (rd_rst_n),
        .rd_en    (rd_en),
        .rd_data  (rd_data),
        .empty    (empty)
    );

    // Popcount helper for Gray-code single-bit transition invariant.
    function integer count_ones;
        input [ADDR_WIDTH:0] vec;
        integer k;
        begin
            count_ones = 0;
            for (k = 0; k <= ADDR_WIDTH; k = k + 1) begin
                if (vec[k])
                    count_ones = count_ones + 1;
            end
        end
    endfunction

    // Independent asynchronous clocks.
    initial begin
        wr_clk = 1'b0;
        forever #(WR_HALF_PERIOD) wr_clk = ~wr_clk;
    end

    initial begin
        rd_clk = 1'b0;
        forever #(RD_HALF_PERIOD) rd_clk = ~rd_clk;
    end

    initial begin
        $dumpfile("async_fifo.vcd");
        $dumpvars(0, tb_async_fifo);
    end

    // Scoreboard push task (called strictly when wr_en && !full at posedge wr_clk).
    task sb_push;
        input [DATA_WIDTH-1:0] data;
        begin
            sb_mem[sb_wr_idx] = data;
            sb_wr_idx = (sb_wr_idx + 1) % Q_DEPTH;
            sb_count  = sb_count + 1;
            wr_accepted = wr_accepted + 1;
        end
    endtask

    // Scoreboard pop-and-check task (called strictly when rd_en && !empty at posedge rd_clk).
    task sb_pop_check;
        input [DATA_WIDTH-1:0] observed;
        reg   [DATA_WIDTH-1:0] expected;
        begin
            if (sb_count == 0) begin
                $display("FAIL: underflow / read from empty scoreboard at %0t", $time);
                $fatal(1, "Scoreboard underflow");
            end
            expected  = sb_mem[sb_rd_idx];
            sb_rd_idx = (sb_rd_idx + 1) % Q_DEPTH;
            sb_count  = sb_count - 1;
            rd_accepted = rd_accepted + 1;
            checks    = checks + 1;
            if (observed !== expected) begin
                $display("FAIL: data mismatch at %0t | got=%h expected=%h (rd#%0d)",
                         $time, observed, expected, rd_accepted);
                $fatal(1, "FIFO data mismatch");
            end
        end
    endtask

    // CDC Gray-code invariant: write Gray pointer changes by at most 1 bit per clock.
    always @(posedge wr_clk) begin
        if (!wr_rst_n) begin
            prev_wr_gray <= {(ADDR_WIDTH+1){1'b0}};
        end else begin
            if (count_ones(dut.wr_ptr_gray ^ prev_wr_gray) > 1) begin
                $display("FAIL: wr_ptr_gray multi-bit transition at %0t | prev=%b curr=%b",
                         $time, prev_wr_gray, dut.wr_ptr_gray);
                $fatal(1, "Write Gray-code violation");
            end
            prev_wr_gray   <= dut.wr_ptr_gray;
            gray_wr_checks <= gray_wr_checks + 1;
        end
    end

    // CDC Gray-code invariant: read Gray pointer changes by at most 1 bit per clock.
    always @(posedge rd_clk) begin
        if (!rd_rst_n) begin
            prev_rd_gray <= {(ADDR_WIDTH+1){1'b0}};
        end else begin
            if (count_ones(dut.rd_ptr_gray ^ prev_rd_gray) > 1) begin
                $display("FAIL: rd_ptr_gray multi-bit transition at %0t | prev=%b curr=%b",
                         $time, prev_rd_gray, dut.rd_ptr_gray);
                $fatal(1, "Read Gray-code violation");
            end
            prev_rd_gray   <= dut.rd_ptr_gray;
            gray_rd_checks <= gray_rd_checks + 1;
        end
    end

    // Monitor accepted writes and reads directly at active edges (zero race).
    reg monitor_enable;
    always @(posedge wr_clk) begin
        if (monitor_enable && wr_rst_n && wr_en && !full) begin
            sb_push(wr_data);
        end
    end

    always @(posedge rd_clk) begin
        if (monitor_enable && rd_rst_n && rd_en && !empty) begin
            sb_pop_check(rd_data);
        end
    end

    // Helper: write one word in write clock domain.
    task write_word;
        input [DATA_WIDTH-1:0] data;
        begin
            @(negedge wr_clk);
            wr_en   = 1'b1;
            wr_data = data;
            @(posedge wr_clk);
            @(negedge wr_clk);
            wr_en   = 1'b0;
        end
    endtask

    // Helper: read one word in read clock domain.
    task read_word;
        begin
            @(negedge rd_clk);
            rd_en = 1'b1;
            @(posedge rd_clk);
            @(negedge rd_clk);
            rd_en = 1'b0;
        end
    endtask

    // Main verification sequence.
    initial begin
        wr_rst_n       = 1'b0;
        rd_rst_n       = 1'b0;
        wr_en          = 1'b0;
        rd_en          = 1'b0;
        wr_data        = {DATA_WIDTH{1'b0}};
        sb_wr_idx      = 0;
        sb_rd_idx      = 0;
        sb_count       = 0;
        checks         = 0;
        wr_accepted    = 0;
        rd_accepted    = 0;
        gray_wr_checks = 0;
        gray_rd_checks = 0;
        monitor_enable = 1'b0;
        stress_done    = 1'b0;
        seed           = 32'h2026_1226;

        $display("INFO: Async FIFO TB | DEPTH=%0d DATA_WIDTH=%0d | WR_HP=%0dns RD_HP=%0dns",
                 DEPTH, DATA_WIDTH, WR_HALF_PERIOD, RD_HALF_PERIOD);

        // 1. Reset check
        repeat (3) @(posedge wr_clk);
        repeat (3) @(posedge rd_clk);
        @(negedge wr_clk);
        wr_rst_n = 1'b1;
        @(negedge rd_clk);
        rd_rst_n = 1'b1;
        repeat (2) @(posedge rd_clk);

        checks = checks + 1;
        if (empty !== 1'b1 || full !== 1'b0) begin
            $display("FAIL: reset flags invalid | empty=%b full=%b", empty, full);
            $fatal(1, "Reset flag failure");
        end
        $display("PASS: reset asserts empty=1, full=0");

        // 2. Underflow protection check while empty
        monitor_enable = 1'b1;
        repeat (3) read_word();
        checks = checks + 1;
        if (empty !== 1'b1 || rd_accepted !== 0) begin
            $display("FAIL: underflow protection broken | empty=%b rd_accepted=%0d", empty, rd_accepted);
            $fatal(1, "Underflow failure");
        end
        $display("PASS: underflow ignored while empty");

        // 3. Fill FIFO completely to exact depth and verify full flag
        for (i = 0; i < DEPTH; i = i + 1) begin
            write_word(i[DATA_WIDTH-1:0] ^ 8'hA5);
        end
        checks = checks + 1;
        if (full !== 1'b1) begin
            $display("FAIL: expected full=1 after %0d writes, got full=%b", DEPTH, full);
            $fatal(1, "Full flag failure");
        end
        $display("PASS: exact fill (%0d words) asserts full=1", DEPTH);

        // 4. Overflow protection check while full
        write_word(8'hEE);
        write_word(8'hFF);
        checks = checks + 1;
        if (wr_accepted !== DEPTH || full !== 1'b1) begin
            $display("FAIL: overflow protection broken | wr_accepted=%0d full=%b", wr_accepted, full);
            $fatal(1, "Overflow failure");
        end
        $display("PASS: overflow writes ignored while full");

        // Wait for 2-FF CDC synchronizer latency into read domain
        repeat (4) @(posedge rd_clk);

        // 5. Drain FIFO completely and verify ordering + empty flag
        for (i = 0; i < DEPTH; i = i + 1) begin
            if (empty) begin
                $display("FAIL: premature empty at drain index %0d", i);
                $fatal(1, "Premature empty");
            end
            read_word();
        end
        checks = checks + 1;
        if (empty !== 1'b1 || sb_count !== 0) begin
            $display("FAIL: expected empty after full drain | empty=%b sb_count=%0d", empty, sb_count);
            $fatal(1, "Drain failure");
        end
        $display("PASS: full drain verified FIFO order and re-asserted empty=1");

        // Wait for 2-FF CDC synchronizer latency back into write domain
        repeat (4) @(posedge wr_clk);
        checks = checks + 1;
        if (full !== 1'b0) begin
            $display("FAIL: full did not clear after drain + CDC sync");
            $fatal(1, "Full clear failure");
        end
        $display("PASS: full cleared after read pointer CDC sync");

        // 6. Concurrent randomized dual-clock stress test
        fork
            // Write thread: push STRESS_WRITES accepted transactions with random idle gaps
            begin : wr_thread
                integer target_wr;
                target_wr = wr_accepted + STRESS_WRITES;
                while (wr_accepted < target_wr) begin
                    @(negedge wr_clk);
                    if (($random(seed) & 3) != 0) begin
                        wr_en   = 1'b1;
                        wr_data = $random(seed);
                    end else begin
                        wr_en   = 1'b0;
                    end
                    @(posedge wr_clk);
                end
                @(negedge wr_clk);
                wr_en = 1'b0;
            end

            // Read thread: continuously read with random idle gaps until writer finishes and FIFO drains
            begin : rd_thread
                while (!(stress_done && empty && sb_count == 0)) begin
                    @(negedge rd_clk);
                    if (($random(seed) & 3) != 0) begin
                        rd_en = 1'b1;
                    end else begin
                        rd_en = 1'b0;
                    end
                    @(posedge rd_clk);
                end
                @(negedge rd_clk);
                rd_en = 1'b0;
            end

            // Completion watcher for write thread
            begin : done_watcher
                wait (wr_accepted >= DEPTH + STRESS_WRITES);
                repeat (6) @(posedge rd_clk);
                stress_done = 1'b1;
            end
        join

        // Final verification after stress test
        checks = checks + 1;
        if (sb_count !== 0 || wr_accepted !== rd_accepted) begin
            $display("FAIL: final scoreboard mismatch | wr=%0d rd=%0d remaining=%0d",
                     wr_accepted, rd_accepted, sb_count);
            $fatal(1, "Final count mismatch");
        end

        $display("PASS: randomized dual-clock stress passed (%0d accepted wr/rd pairs)", wr_accepted);
        $display("PASS: Gray-code single-bit checks | wr=%0d rd=%0d", gray_wr_checks, gray_rd_checks);
        $display("PASS: all %0d scoreboard & flag checks completed with zero errors.", checks);
        $finish;
    end

    // Watchdog timeout to prevent hangs on broken CDC flags.
    initial begin
        timeout_cycles = (WR_HALF_PERIOD > RD_HALF_PERIOD ? WR_HALF_PERIOD : RD_HALF_PERIOD) * 2000;
        #(timeout_cycles);
        $fatal(1, "Timeout: async FIFO simulation did not finish");
    end

endmodule
