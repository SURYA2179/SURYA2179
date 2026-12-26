# Parameterized Asynchronous FIFO with Gray-Code CDC

[![Async-FIFO CDC simulation](https://github.com/SURYA2179/SURYA2179/actions/workflows/async-fifo-cdc-sim.yml/badge.svg)](https://github.com/SURYA2179/SURYA2179/actions/workflows/async-fifo-cdc-sim.yml)

A modular, synthesizable **Asynchronous FIFO** in Verilog HDL for safe data transfer across independent clock domains (`wr_clk` and `rd_clk`), verified with a self-checking scoreboard testbench across three clock-frequency ratios.

## Architecture

```mermaid
flowchart LR
    subgraph WR["Write Clock Domain (wr_clk)"]
        WP["wr_ptr_full<br/>(Bin + Gray + Full)"]
        S_R2W["sync_2ff<br/>(rd_ptr → wr_clk)"]
    end

    subgraph MEM["Dual-Clock Storage"]
        FM["fifo_mem<br/>(DEPTH = 2^ADDR_WIDTH)"]
    end

    subgraph RD["Read Clock Domain (rd_clk)"]
        RP["rd_ptr_empty<br/>(Bin + Gray + Empty)"]
        S_W2R["sync_2ff<br/>(wr_ptr → rd_clk)"]
    end

    WP -- "wr_addr" --> FM
    WP -- "wr_ptr_gray" --> S_W2R
    S_W2R -- "wr_ptr_gray_sync" --> RP
    RP -- "rd_addr" --> FM
    RP -- "rd_ptr_gray" --> S_R2W
    S_R2W -- "rd_ptr_gray_sync" --> WP
```

## Key Design Decisions

- **`(ADDR_WIDTH + 1)`-bit pointers:** The extra MSB distinguishes full from empty across wraparound without an extra counter.
- **Gray-code pointer crossing:** Adjacent Gray codes differ by exactly one bit, preventing multi-bit bus skew corruption during asynchronous sampling.
- **2-FF synchronizers (`sync_2ff.v`):** Reduce metastability risk when crossing `wr_ptr_gray` and `rd_ptr_gray` into the opposite clock domain.
- **Safe conservative flags:**
  - `full` asserts in `wr_clk` when the top two bits of the next write Gray pointer are inverted relative to the synchronized read Gray pointer and all lower bits match.
  - `empty` asserts in `rd_clk` when the next read Gray pointer equals the synchronized write Gray pointer.
  - Because pointers pass through 2-FF synchronizers, `full` and `empty` may momentarily stay asserted slightly longer (conservative / safe), never causing overflow or underflow.

## Module Layout

| File | Description |
| :--- | :--- |
| `rtl/sync_2ff.v` | Parameterized 2-stage CDC flip-flop synchronizer |
| `rtl/fifo_mem.v` | Dual-clock storage array (`wr_en && !full` synchronous write, combinational read) |
| `rtl/wr_ptr_full.v` | Write-domain binary/Gray pointer and `full` flag generation |
| `rtl/rd_ptr_empty.v` | Read-domain binary/Gray pointer and `empty` flag generation |
| `rtl/async_fifo.v` | Top-level integration (`DATA_WIDTH`, `ADDR_WIDTH`) |
| `tb/tb_async_fifo.v` | Self-checking scoreboard testbench with Gray-code invariant checks & randomized burst stress |
| `Makefile` | Runs all three clock-ratio regressions (`sim_fast_wr`, `sim_fast_rd`, `sim_equal_clk`) |

*Constraint note:* `ADDR_WIDTH` must be `>= 2` for the `full`-flag MSB slice.

## Verification Strategy & Results

Verified locally on **2026-12-26** with **Icarus Verilog 12.0-2build2** (`iverilog -g2012 -Wall`, zero warnings):

| Scenario | Write Half-Period | Read Half-Period | Scoreboard & Flag Checks | Gray-Code Checks (WR / RD) | Result |
| :--- | :---: | :---: | :---: | :---: | :---: |
| `sim_fast_wr` | `5 ns` (100 MHz) | `13 ns` (38.5 MHz) | 280 / 280 (273 wr/rd pairs) | 1046 / 402 | **PASS** |
| `sim_fast_rd` | `13 ns` (38.5 MHz) | `5 ns` (100 MHz) | 280 / 280 (273 wr/rd pairs) | 403 / 1048 | **PASS** |
| `sim_equal_clk` | `5 ns` (100 MHz) | `5 ns` (100 MHz) | 280 / 280 (273 wr/rd pairs) | 439 / 438 | **PASS** |

Checks covered in each scenario:
1. Reset initializes `empty = 1`, `full = 0`.
2. Underflow protection: reads while `empty = 1` are ignored.
3. Exact fill to `DEPTH = 16` asserts `full = 1`.
4. Overflow protection: writes while `full = 1` are ignored without corrupting data.
5. Full drain verifies strict FIFO ordering (`!==` X-propagation check) and re-asserts `empty = 1`.
6. `full` clears correctly after read-pointer CDC synchronization.
7. Concurrent randomized dual-clock stress (256 additional accepted wr/rd transactions with random idle gaps).
8. Continuous Gray-code invariant monitor verifying `<= 1` bit transition per clock edge.

## Run Locally

```bash
make all        # Run all 3 clock-ratio scenarios
make sim_fast_wr
make sim_fast_rd
make sim_equal_clk
make clean
```

Open `async_fifo.vcd` with GTKWave to inspect both clock domains, Gray pointers, synchronized pointers, and `full`/`empty` timing.

## Limitations & Signoff Note

RTL simulation verifies functional correctness, ordering, overflow/underflow guards, and Gray-code encoding, but **does not model physical metastability, silicon setup/hold violations, or asynchronous reset recovery**. Production ASIC/FPGA signoff requires static CDC analysis (e.g., SpyGlass / Questa CDC) and constrained STA (`set_max_delay` / `set_clock_groups` / `set_false_path`).
