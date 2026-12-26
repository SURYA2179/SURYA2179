# Simulation Evidence

## Latest verified CI result (historical)

**Status: PASS** — GitHub Actions completed the RTL compile and self-checking simulation successfully on **2026-10-25**.

- **Workflow run:** https://github.com/SURYA2179/SURYA2179/actions/runs/40168310846 (later workflow run on `main`: https://github.com/SURYA2179/SURYA2179/actions/runs/40170011986)
- **Tested source commit:** db50c004f1d5f77ae59943fb575d919c03cf5319
- **Simulator:** Icarus Verilog 12.0-2build2 on the GitHub-hosted Ubuntu runner
- **Result:** all 13 directed output checks passed; safety invariants remained satisfied.
- **Evidence artifact:** `traffic-light-controller-simulation-evidence` (previously retained for 30 days; artifacts from the 2026-10-25 runs have since expired).

The CI workflow has been updated to retain future artifacts (`compile.log`, `simulation.log`, and `traffic_light_controller.vcd`) for **90 days**.

## Local verification of timer-width optimization & edge cases

Verified locally on **2026-12-26** with **Icarus Verilog 12.0-2build2** (`iverilog -g2012 -Wall`):

- Compiled with zero warnings.
- Passed all **16** directed checks (including `ped_request` on the final cycle of `EW_YELLOW`, `ped_request` on the final cycle of `PED_WALK`, and `TIMER_WIDTH == 3` for default `MAX_CYCLES = 5`).
- Safety invariants remained satisfied.
- A fresh GitHub Actions CI run will verify this branch on pull request / push.

## What constitutes a pass

A passing run must compile successfully, exit with status zero, display the final PASS summary, and upload both the simulator log and VCD waveform. A failed assertion or compile error fails the workflow.

## Reproducibility

The workflow compiles and runs:

    iverilog -g2012 -Wall -o traffic_light_sim rtl/traffic_light_controller.v tb/tb_traffic_light_controller.v
    vvp traffic_light_sim

The testbench performs directed checks for reset state, phase sequencing, request latching and servicing, final-cycle request edge cases, pedestrian-walk duration, return to vehicle traffic, minimized timer bit-width, and basic safety invariants.

## Evidence integrity

Each CI status above refers to the exact source commit linked. Later changes to RTL or testbench code must be verified by a fresh passing run. CI artifacts expire after their retention window (now 90 days); the workflow run page retains the result and logs subject to GitHub's retention policy.