<div align="center">

# Surya GS

**RTL Design · Digital ASIC · FPGA Engineering**  
*Verilog HDL · Functional Verification · Logic Synthesis · Static Timing Analysis · Physical Design*

[![LinkedIn](https://img.shields.io/badge/LinkedIn-Connect-0A66C2?style=flat-square&logo=linkedin&logoColor=white)](https://www.linkedin.com/in/surya-gs-a433ab331)
[![GitHub](https://img.shields.io/badge/GitHub-SURYA2179-181717?style=flat-square&logo=github&logoColor=white)](https://github.com/SURYA2179)
[![Async-FIFO CDC CI](https://github.com/SURYA2179/SURYA2179/actions/workflows/async-fifo-cdc-sim.yml/badge.svg)](https://github.com/SURYA2179/SURYA2179/actions/workflows/async-fifo-cdc-sim.yml)
[![Traffic-light RTL CI](https://github.com/SURYA2179/SURYA2179/actions/workflows/traffic-light-controller-sim.yml/badge.svg)](https://github.com/SURYA2179/SURYA2179/actions/workflows/traffic-light-controller-sim.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-green?style=flat-square)](https://github.com/SURYA2179/SURYA2179/blob/main/LICENSE)
[![Focus](https://img.shields.io/badge/Open%20To-RTL%20%2F%20ASIC%20Roles-0F766E?style=flat-square)](#career-interests)

</div>

---

## Profile Snapshot

Final-year B.E. **Electronics and Communication Engineering** student at **Mahendra Engineering College**, Namakkal (**2023–2027**, CGPA **7.55 / 10**), specializing in **RTL design** and **digital VLSI systems** with practical exposure to Verilog HDL, simulation, functional verification, logic synthesis, and Cadence-based **RTL-to-GDSII** implementation workflows.

| Area | Details |
| :--- | :--- |
| **Target Roles** | Entry-Level RTL Design Engineer · ASIC / Digital IC Design · Design Verification · Physical Design |
| **Core Flow** | Synthesizable RTL → Functional Verification → Logic Synthesis → STA → Physical Design |
| **HDLs & Languages** | Verilog HDL · SystemVerilog (fundamentals) · C · C++ · Python |
| **EDA & FPGA Tools** | Cadence Xcelium, Genus, Innovus, Pegasus, Virtuoso, PSpice · AMD Vivado · Quartus · Icarus Verilog · GTKWave |
| **Top Distinction** | **Rank 39 / 1,250 (Top 3%)** — NIT Jamshedpur × VLSI For All FPGA Hackathon (2025) |
| **Location** | Namakkal, Tamil Nadu, India |

---

## Digital Design & Verification Workflow

```mermaid
flowchart LR
    A["Spec & Architecture"] --> B["Verilog RTL<br/>(FSM, Parameters)"]
    B --> C["Verification<br/>(Icarus / Xcelium)"]
    C --> D["Logic Synthesis<br/>(Cadence Genus)"]
    D --> E["Timing & PPA<br/>(STA, RC-Delay)"]
    E --> F["Physical Design<br/>(Innovus / Pegasus)"]
    C -. "Logs & VCD<br/>Waveforms" .-> G["CI Evidence<br/>(GitHub Actions)"]
```

---

## Technical Capabilities

| Domain | Skills & Tools |
| :--- | :--- |
| **RTL & Digital Design** | Verilog HDL, RTL design, FSM-based control, digital logic design, parameterized modules, reset discipline, minimum-width counter sizing (`$clog2`), RTL simulation, logic synthesis |
| **Functional Verification** | Self-checking testbenches, directed & corner-case stimulus, safety invariant monitors, X-propagation checks (`!==`), waveform debug (VCD / GTKWave), SystemVerilog fundamentals |
| **Timing, Power & Physical Design** | Static timing analysis (basic), timing analysis, PPA (Power, Performance, Area) analysis, parasitic & RC-delay analysis, placement & routing exposure, DRC / LVS concepts |
| **Device & Architecture Fundamentals** | CMOS fundamentals, CMOS device physics, FinFET fundamentals, computer & digital system fundamentals |
| **EDA & FPGA Platforms** | Cadence Xcelium, Genus, Innovus, Pegasus, Virtuoso, PSpice · AMD Vivado · Quartus · Icarus Verilog · GitHub Actions |
| **Programming & Dev Tools** | C, C++, Python · VS Code, Google Colab, PyCharm · Python scripting for workflow automation |

<sub>*Listed tools and topics reflect structured training, internships, and academic project exposure; proficiency varies by tool and flow stage.*</sub>

---

## Featured Engineering Work

### 1. Parameterized Asynchronous FIFO with Gray-Code CDC `Public · New`
**Verilog HDL · Clock Domain Crossing (CDC) · Self-Checking Scoreboard · GitHub Actions**

Modular, synthesizable dual-clock FIFO targeting one of the core building blocks of multi-clock SoC / ASIC architectures.

- **Modular Hierarchy:** `sync_2ff.v` (2-stage CDC synchronizer), `fifo_mem.v` (dual-clock array), `wr_ptr_full.v` / `rd_ptr_empty.v` (`(ADDR_WIDTH+1)`-bit binary/Gray pointers & conservative `full`/`empty` logic), and `async_fifo.v` top-level integration.
- **CDC Verification Matrix:** Self-checking scoreboard testbench verified across **3 clock-ratio regressions** (`100/38.5 MHz`, `38.5/100 MHz`, and `100/100 MHz`) with **840/840** scoreboard & flag checks and **3,776** Gray-code single-bit transition checks passing with **0 warnings** (`iverilog -g2012 -Wall`).
- **Edge Cases & Stress:** Reset state, exact fill/drain, overflow & underflow guards, X-propagation (`!==`) checks, and concurrent randomized dual-clock burst stress with `Makefile` + 90-day CI VCD artifacts.

> **Links:** [Source & Architecture](https://github.com/SURYA2179/SURYA2179/tree/main/projects/async-fifo-cdc) · [CI Matrix Runs](https://github.com/SURYA2179/SURYA2179/actions/workflows/async-fifo-cdc-sim.yml)

---

### 2. Verilog Traffic Light Controller with Pedestrian Request `Public · CI Verified`
**Verilog HDL · Parameterized FSM · Functional Verification · GitHub Actions**

A synthesizable, portfolio-ready RTL module with documented verification rigor and automated regression execution.

- **Architecture:** 5-state FSM (`NS_GREEN`, `NS_YELLOW`, `EW_GREEN`, `EW_YELLOW`, `PED_WALK`) with active-low asynchronous reset and synchronous latched pedestrian request handling.
- **Area-Conscious RTL:** Replaces fixed 32-bit counters with a parameterized minimum-width timer (`$clog2(MAX_CYCLES)` — 3 bits for default max 5 cycles) to eliminate unnecessary flip-flops during synthesis.
- **Verification Rigor:** Self-checking testbench executing **16 directed checks** including safety invariants (no conflicting greens, `walk` only when both roads are red), final-cycle request edge cases on `EW_YELLOW` and `PED_WALK`, and counter bit-width verification.
- **Reproducible CI:** Automated **Icarus Verilog 12.0** (`-g2012 -Wall`) workflow archiving `compile.log`, `simulation.log`, and `.vcd` waveform evidence for 90 days.

> **Links:** [Source & Verification Plan](https://github.com/SURYA2179/SURYA2179/tree/main/projects/verilog-traffic-light-controller) · [Test Plan](https://github.com/SURYA2179/SURYA2179/blob/main/projects/verilog-traffic-light-controller/docs/test_plan.md) · [Simulation Evidence](https://github.com/SURYA2179/SURYA2179/blob/main/projects/verilog-traffic-light-controller/docs/evidence.md) · [CI Runs](https://github.com/SURYA2179/SURYA2179/actions/workflows/traffic-light-controller-sim.yml)

---

### 3. Confidential Digital ASIC Design Project `Private · Ongoing`
**Digital VLSI · Verilog RTL · Cadence EDA Flow**

Ongoing private hardware-design exploration covering configurable FSM-based Verilog RTL development, functional verification, logic synthesis, timing analysis, and physical-design exploration using Cadence EDA tools.

*Source code, architecture details, and design-specific results are intentionally kept private.*

---

### 4. Real-Time FPGA TinyML Speech Command Recognition
**FPGA · TinyML · AMD Vivado · Edge AI**

- Designed a real-time speech-command recognition pipeline using a lightweight TinyML model deployed on FPGA hardware.
- Integrated speech preprocessing, feature extraction, and command classification for low-latency edge inference.
- Explored hardware acceleration for embedded inference compared with software-only processing.

---

### Additional Technical Explorations

| Project | Domain | Summary |
| :--- | :--- | :--- |
| **AI-Powered Smart Pen for Assistive Learning** | Assistive Tech · AI · Embedded | Concept exploration integrating sensor-assisted writing input with handwriting-pattern analysis and AI-guided feedback. |
| **Fake News Detection** | Python · ML · NLP | Text preprocessing, feature extraction, and classification mini-project. *Recognized at INNOVAX-2025 Mini Project Expo (ECE, MEC).* |

---

## Industry Experience

### Digital Electronics & VLSI Intern — Codec Technologies Pvt. Ltd.
*November 2025 – February 2026*

- Worked on digital RTL design, simulation, and logic synthesis using Cadence EDA tools.
- Developed and simulated digital modules focusing on functional correctness, timing behavior, and logic optimization.
- Gained exposure to backend implementation stages including placement, routing, and power-performance-area (PPA) analysis.
- Built practical understanding of CMOS design principles and the RTL-to-GDSII implementation flow.

### Embedded Systems Intern — Caliber Embedded Technologies India Pvt. Ltd.
*June 2025*

- Completed hands-on training in embedded-system design, microcontrollers, embedded programming, and hardware interfacing.
- Studied real-time embedded concepts and hardware–software interaction.

---

## Recognition & Technical Leadership

- **Rank 39 / 1,250 (Top 3%)** — *AI/ML-Powered FPGA Design & Simulation Hackathon*, Industry Academia Conclave 2025, NIT Jamshedpur (with VLSI For All).
- **Invited Resource Person** — Presented *“High Performance System Design using EDA Tools”* (Cadence-based VLSI workflows) at Mahendra Engineering College (March 9, 2026).
- **Expo Recognition** — *INNOVAX-2025 Mini Project Expo*, Department of ECE, Mahendra Engineering College (*Fake News Detection*).

---

## Certifications & Technical Training

| Certification / Training | Organization / Program | Year |
| :--- | :--- | :--- |
| Cadence RTL-to-GDSII Flow v6.0 | Cadence | 2026 |
| Cadence Basic Static Timing Analysis v3.0 | Cadence | 2026 |
| Semiconductor Circuit Design and Simulation | VIT Vellore (sponsored by the British Council) | Jan 2026 |
| VLSI for Beginners — 7-Day Training Program | VLSI For All | Jan 2026 |
| Cadence SystemVerilog for Design and Verification v25.03 | Cadence | 2025 |
| PIC Microcontroller Hands-on Training | PSG Institute of Technology (Yukta 2K25) | 2025 |

---

## Education

- **B.E. — Electronics and Communication Engineering** · Mahendra Engineering College, Namakkal (**2023–2027**, CGPA **7.55 / 10**)
- **Higher Secondary (Class XII)** · Government Boys Higher Secondary School, Namagiripet (**2022**)

---

## Career Interests

Seeking **entry-level RTL Design Engineer** roles and semiconductor **internships** in **ASIC Design, Digital IC Design, Design Verification, and Physical Design**.

---

<div align="center">

*Design with intent. Verify with evidence. Improve through iteration.*

</div>
