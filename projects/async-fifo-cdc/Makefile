IVERILOG ?= iverilog
VVP      ?= vvp
FLAGS    := -g2012 -Wall

RTL_SRCS := rtl/sync_2ff.v \
            rtl/fifo_mem.v \
            rtl/wr_ptr_full.v \
            rtl/rd_ptr_empty.v \
            rtl/async_fifo.v
TB_SRC   := tb/tb_async_fifo.v

.PHONY: all sim_fast_wr sim_fast_rd sim_equal_clk clean

all: sim_fast_wr sim_fast_rd sim_equal_clk

sim_fast_wr:
	$(IVERILOG) $(FLAGS) -Ptb_async_fifo.WR_HALF_PERIOD=5 -Ptb_async_fifo.RD_HALF_PERIOD=13 -o sim_fast_wr $(RTL_SRCS) $(TB_SRC)
	$(VVP) sim_fast_wr

sim_fast_rd:
	$(IVERILOG) $(FLAGS) -Ptb_async_fifo.WR_HALF_PERIOD=13 -Ptb_async_fifo.RD_HALF_PERIOD=5 -o sim_fast_rd $(RTL_SRCS) $(TB_SRC)
	$(VVP) sim_fast_rd

sim_equal_clk:
	$(IVERILOG) $(FLAGS) -Ptb_async_fifo.WR_HALF_PERIOD=5 -Ptb_async_fifo.RD_HALF_PERIOD=5 -o sim_equal_clk $(RTL_SRCS) $(TB_SRC)
	$(VVP) sim_equal_clk

clean:
	rm -f sim_fast_wr sim_fast_rd sim_equal_clk *.vcd *.log
