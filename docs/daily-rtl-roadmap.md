# Daily RTL Portfolio Roadmap & Workflow

A practical, honest workflow for shipping **one small, real, CI-verified Verilog RTL project per day** — building genuine semiconductor-design fluency and an authentic GitHub contribution history.

> **Engineering rule:** Never backdate commits or auto-generate fake code. Every green square and every repo entry should be something you can explain clearly on a whiteboard in an RTL/ASIC/DV interview.

## Completed Foundations

- [x] **Traffic-Light Controller with Pedestrian Request** (`projects/verilog-traffic-light-controller`) — `$clog2` minimum-width timer, 16-check self-checking TB, 90-day CI artifacts.
- [x] **Day 1 — Parameterized Asynchronous FIFO with Gray-Code CDC** (`projects/async-fifo-cdc`) — 2-FF synchronizers, scoreboard TB, Gray-code invariant checks, 3-scenario CI matrix (`840/840` checks PASS).

## 14-Day Queue

| Day | Project Slug | Topic | Core Interview Concept |
| :---: | :--- | :--- | :--- |
| 2 | `uart-tx-rx` | UART TX/RX Controller | Baud tick, 16x oversampling, framing FSM |
| 3 | `sync-fifo-fwft` | Synchronous FIFO (FWFT) | Watermark flags, simultaneous R/W |
| 4 | `round-robin-arbiter` | Round-Robin Arbiter | Fairness masking, one-hot invariant |
| 5 | `axi4-lite-reg-slave` | AXI4-Lite Register Slave | Valid/ready handshake, independent AW/W |
| 6 | `spi-master` | SPI Master (Modes 0–3) | CPOL/CPHA timing, full-duplex shift |
| 7 | `debounce-edge-detect` | Debouncer & Edge Detector | CDC input sync, glitch filtering |
| 8 | `shift-add-multiplier` | Shift-and-Add Multiplier | Datapath/control split, PPA trade-off |
| 9 | `leading-zero-counter` | Priority Encoder & LZC | Combinational depth, normalization |
| 10 | `glitch-free-clk-mux` | Glitch-Free Clock Mux | Negedge interlock, runt-pulse avoidance |
| 11 | `seq-detector-compare` | Mealy vs Moore Detector | Output latency vs glitch immunity |
| 12 | `true-dual-port-ram` | Byte-Enabled Dual-Port RAM | Collision policy, memory inference |
| 13 | `crc8-generator` | CRC-8 Serial & Parallel | LFSR math, throughput vs area |
| 14 | `pipelined-alu` | 2-Stage Pipelined ALU | Pipeline alignment, Z/C/V/N flags |

## Daily 20-Minute Publish Routine

1. **Pick today's issue:** Each morning at **09:00 AM IST**, GitHub Actions (`daily-rtl-challenge.yml`) opens the next un-opened project from `docs/daily-rtl-queue.json` as a GitHub Issue. (You can also trigger it manually from **Actions → Daily RTL Challenge → Run workflow**.)
2. **Scaffold in 1 command:**
   ```bash
   ./scripts/new_rtl_project.sh <slug>
   ```
   This generates:
   - `projects/<slug>/rtl/<module>.v`
   - `projects/<slug>/tb/tb_<module>.v`
   - `projects/<slug>/Makefile`
   - `projects/<slug>/.gitignore`
   - `projects/<slug>/README.md`
   - `.github/workflows/<slug>-sim.yml` (90-day VCD & log artifacts)
3. **Implement & verify locally:**
   ```bash
   make -C projects/<slug> all
   ```
   Ensure **zero warnings** under `iverilog -g2012 -Wall` and inspect the `.vcd` waveform in GTKWave.
4. **Open PR, verify CI, merge:**
   ```bash
   git checkout -b feat/<slug>
   git add projects/<slug> .github/workflows/<slug>-sim.yml
   git commit -m "Add <slug> RTL module, self-checking TB, and CI workflow"
   git push -u origin feat/<slug>
   gh pr create --base main --head feat/<slug> --fill
   ```
   Merge once GitHub Actions turns green, close the daily issue, and link the project in root `README.md`.
5. **Interview prep habit:** Write down 2–3 lines in the project's `README.md` explaining **what breaks without your design guard** (e.g., metastability, overflow, runt pulse) and **one limitation** (e.g., RTL sim vs formal/STA signoff).
