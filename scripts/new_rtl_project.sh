#!/usr/bin/env bash
set -euo pipefail

if [[ $# -ne 1 ]]; then
    echo "Usage: $0 <project-slug>   (lowercase letters, digits, hyphens; e.g. uart-tx-rx)"
    exit 1
fi

SLUG="$1"
if [[ ! "$SLUG" =~ ^[a-z0-9][a-z0-9-]*$ ]]; then
    echo "Error: invalid project slug '$SLUG'. Use lowercase letters, digits, and hyphens."
    exit 1
fi

MOD="${SLUG//-/_}"
REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PROJ_DIR="${REPO_ROOT}/projects/${SLUG}"
WF_FILE="${REPO_ROOT}/.github/workflows/${SLUG}-sim.yml"

if [[ -e "$PROJ_DIR" ]]; then
    echo "Error: ${PROJ_DIR} already exists."
    exit 1
fi

mkdir -p "${PROJ_DIR}/rtl" "${PROJ_DIR}/tb"

cat > "${PROJ_DIR}/rtl/${MOD}.v" <<EOF
\`timescale 1ns/1ps

// Module: ${MOD}
// TODO: Describe interface, reset policy, and key design parameters.
module ${MOD} #(
    parameter integer DATA_WIDTH = 8
) (
    input  wire                  clk,
    input  wire                  rst_n,
    input  wire [DATA_WIDTH-1:0] data_in,
    output reg  [DATA_WIDTH-1:0] data_out
);

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            data_out <= {DATA_WIDTH{1'b0}};
        end else begin
            data_out <= data_in;
        end
    end

endmodule
EOF

cat > "${PROJ_DIR}/tb/tb_${MOD}.v" <<EOF
\`timescale 1ns/1ps

module tb_${MOD};

    localparam integer DATA_WIDTH = 8;

    reg                   clk;
    reg                   rst_n;
    reg  [DATA_WIDTH-1:0] data_in;
    wire [DATA_WIDTH-1:0] data_out;
    integer               checks;

    ${MOD} #(
        .DATA_WIDTH(DATA_WIDTH)
    ) dut (
        .clk      (clk),
        .rst_n    (rst_n),
        .data_in  (data_in),
        .data_out (data_out)
    );

    initial begin
        clk = 1'b0;
        forever #5 clk = ~clk;
    end

    initial begin
        \$dumpfile("${MOD}.vcd");
        \$dumpvars(0, tb_${MOD});
    end

    initial begin
        checks  = 0;
        rst_n   = 1'b0;
        data_in = {DATA_WIDTH{1'b0}};

        repeat (2) @(posedge clk);
        #1;
        checks = checks + 1;
        if (data_out !== {DATA_WIDTH{1'b0}}) begin
            \$fatal(1, "FAIL: reset output mismatch got=%h", data_out);
        end
        \$display("PASS: reset clears data_out");

        @(negedge clk);
        rst_n   = 1'b1;
        data_in = 8'hA5;
        @(posedge clk);
        #1;
        checks = checks + 1;
        if (data_out !== 8'hA5) begin
            \$fatal(1, "FAIL: expected A5 got=%h", data_out);
        end
        \$display("PASS: basic smoke check (%0d checks passed)", checks);
        \$finish;
    end

endmodule
EOF

cat > "${PROJ_DIR}/Makefile" <<EOF
IVERILOG ?= iverilog
VVP      ?= vvp
FLAGS    := -g2012 -Wall

RTL_SRCS := rtl/${MOD}.v
TB_SRC   := tb/tb_${MOD}.v

.PHONY: all sim clean

all: sim

sim:
	\$(IVERILOG) \$(FLAGS) -o ${MOD}_sim \$(RTL_SRCS) \$(TB_SRC)
	\$(VVP) ${MOD}_sim

clean:
	rm -f ${MOD}_sim *.vcd *.log
EOF

cat > "${PROJ_DIR}/.gitignore" <<EOF
# Generated simulation outputs
${MOD}_sim
*.vcd
*.log
EOF

cat > "${PROJ_DIR}/README.md" <<EOF
# ${SLUG}

[![${SLUG} RTL simulation](https://github.com/SURYA2179/SURYA2179/actions/workflows/${SLUG}-sim.yml/badge.svg)](https://github.com/SURYA2179/SURYA2179/actions/workflows/${SLUG}-sim.yml)

TODO: One-sentence description of the module and what hardware problem it solves.

## Design Overview

- **Module:** \`rtl/${MOD}.v\`
- **Testbench:** \`tb/tb_${MOD}.v\`
- **Key parameters:** TODO
- **Reset policy:** Active-low asynchronous reset (\`rst_n\`)

## Run Locally

\`\`\`bash
make all
make clean
\`\`\`

Open \`${MOD}.vcd\` with GTKWave to inspect waveforms.

## Verification Summary

- Compile flags: \`iverilog -g2012 -Wall\`
- TODO: List directed checks, invariants, and randomized stress coverage.

## Limitations

TODO: Note synthesis/STA/CDC assumptions not covered by RTL simulation.
EOF

cat > "$WF_FILE" <<EOF
name: ${SLUG} RTL simulation

on:
  push:
    paths:
      - 'projects/${SLUG}/**'
      - '.github/workflows/${SLUG}-sim.yml'
  pull_request:
    paths:
      - 'projects/${SLUG}/**'
      - '.github/workflows/${SLUG}-sim.yml'
  workflow_dispatch:

permissions:
  contents: read

jobs:
  simulate:
    name: Compile and simulate ${SLUG}
    runs-on: ubuntu-latest
    timeout-minutes: 5
    defaults:
      run:
        working-directory: projects/${SLUG}
    steps:
      - name: Check out repository
        uses: actions/checkout@v4

      - name: Install Icarus Verilog
        run: |
          sudo apt-get update
          sudo apt-get install -y iverilog

      - name: Run simulation
        run: |
          set -o pipefail
          make all 2>&1 | tee simulation.log

      - name: Upload simulation log and waveform
        if: always()
        uses: actions/upload-artifact@v4
        with:
          name: ${SLUG}-simulation-evidence
          path: |
            projects/${SLUG}/simulation.log
            projects/${SLUG}/${MOD}.vcd
          if-no-files-found: warn
          retention-days: 90
EOF

echo "Scaffolded project:"
echo "  ${PROJ_DIR}"
echo "  ${WF_FILE}"
echo "Next: make -C projects/${SLUG} all"
