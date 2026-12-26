<div align="center">

# Surya GS

**Aspiring ASIC / VLSI Design Engineer**  
*RTL Design · Functional Verification · Logic Synthesis · Static Timing Analysis · Physical Design*

[![LinkedIn](https://img.shields.io/badge/LinkedIn-Connect-0A66C2?style=flat-square&logo=linkedin&logoColor=white)](https://www.linkedin.com/in/surya-gs-a433ab331)
[![GitHub](https://img.shields.io/badge/GitHub-SURYA2179-181717?style=flat-square&logo=github&logoColor=white)](https://github.com/SURYA2179)
[![Traffic-light RTL CI](https://github.com/SURYA2179/SURYA2179/actions/workflows/traffic-light-controller-sim.yml/badge.svg)](https://github.com/SURYA2179/SURYA2179/actions/workflows/traffic-light-controller-sim.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-green?style=flat-square)](https://github.com/SURYA2179/SURYA2179/blob/main/LICENSE)
[![Focus](https://img.shields.io/badge/Seeking-Semiconductor%20Internships-0F766E?style=flat-square)](#career-interests)

</div>

---

## Profile Snapshot

B.E. **Electronics and Communication Engineering** candidate at **Mahendra Engineering College** (Class of **2027**, CGPA **7.55 / 10**), focused on building disciplined, evidence-backed engineering skills across the digital **RTL-to-GDSII** flow.

| Area | Details |
| :--- | :--- |
| **Target Roles** | ASIC Design · RTL Design · Design Verification · Digital Design · Physical Design |
| **Core Flow** | Synthesizable RTL → Self-Checking Verification → Synthesis → STA → Physical Design |
| **HDLs & Languages** | Verilog HDL · SystemVerilog (fundamentals) · Python · C · C++ · Java |
| **EDA Exposure** | Cadence Virtuoso, Genus, Innovus, Xcelium, Pegasus, PSpice · Icarus Verilog · GTKWave |
| **Top Distinction** | **Rank 39 / 1,250 (Top 3%)** — NIT Jamshedpur × VLSI For All FPGA Hackathon (2025) |
| **Location** | Namakkal, Tamil Nadu, India |

---

## Digital Design & Verification Workflow

```mermaid
flowchart LR
    A["Spec & Architecture"] --> B["Verilog RTL<br/>(FSM, Parameters)"]
    B --> C["Verification<br/>(Icarus / Xcelium)"]
    C --> D["Logic Synthesis<br/>(Cadence Genus)"]
    D --> E["Timing & PPA<br/>(STA Concepts)"]
    E --> F["Physical Design<br/>(Innovus / Pegasus)"]
    C -. "Logs & VCD<br/>Waveforms" .-> G["CI Evidence<br/>(GitHub Actions)"]
```

---

## Technical Capabilities

| Domain | Skills & Concepts |
| :--- | :--- |
| **Digital & RTL Design** | Synthesizable Verilog HDL, parameterized modules, synchronous/asynchronous reset design, Moore/Mealy FSMs, minimum-width counter sizing (`$clog2`) |
| **Functional Verification** | Self-checking testbenches, directed & corner-case stimulus, safety invariant monitors, X-propagation checks (`!==`), waveform debug (VCD / GTKWave), SystemVerilog fundamentals |
| **Synthesis & Timing** | Logic synthesis fundamentals, Static Timing Analysis (STA), critical-path review, PPA (Power, Performance, Area) trade-off analysis |
| **Physical Design** | Floorplanning, placement and routing fundamentals, DRC / LVS verification concepts |
| **EDA & Automation** | Cadence Virtuoso, Genus, Innovus, Xcelium, Pegasus, PSpice · Icarus Verilog · Git/GitHub Actions · Python scripting for workflow automation |
| **Software Foundations** | Python, C, C++, Java |

<sub>*Listed tools and topics reflect structured training, academic coursework, and hands-on exposure; proficiency varies by tool and flow stage.*</sub>

---

## Featured Engineering Work

### 1. Verilog Traffic Light Controller with Pedestrian Request `Public · CI Verified`
**Verilog HDL · Parameterized FSM · Functional Verification · GitHub Actions**

A synthesizable, portfolio-ready RTL module with documented verification rigor and automated regression execution.

- **Architecture:** 5-state FSM (`NS_GREEN`, `NS_YELLOW`, `EW_GREEN`, `EW_YELLOW`, `PED_WALK`) with active-low asynchronous reset and synchronous latched pedestrian request handling.
- **Area-Conscious RTL:** Replaces fixed 32-bit counters with a parameterized minimum-width timer (`$clog2(MAX_CYCLES)` — 3 bits for default max 5 cycles) to eliminate unnecessary flip-flops during synthesis.
- **Verification Rigor:** Self-checking testbench executing **16 directed checks** including safety invariants (no conflicting greens, `walk` only when both roads are red), final-cycle request edge cases on `EW_YELLOW` and `PED_WALK`, and counter bit-width verification.
- **Reproducible CI:** Automated **Icarus Verilog 12.0** (`-g2012 -Wall`) workflow archiving `compile.log`, `simulation.log`, and `.vcd` waveform evidence for 90 days.

> **Links:** [Source & Verification Plan](https://github.com/SURYA2179/SURYA2179/tree/main/projects/verilog-traffic-light-controller) · [Test Plan](https://github.com/SURYA2179/SURYA2179/blob/main/projects/verilog-traffic-light-controller/docs/test_plan.md) · [Simulation Evidence](https://github.com/SURYA2179/SURYA2179/blob/main/projects/verilog-traffic-light-controller/docs/evidence.md) · [CI Runs](https://github.com/SURYA2179/SURYA2179/actions/workflows/traffic-light-controller-sim.yml)

---

### 2. Confidential Digital ASIC Design Project `Private · Ongoing`
**Digital VLSI · RTL Design · ASIC Methodologies**

Ongoing private hardware-design exploration covering FSM-based Verilog RTL development, functional verification, synthesis, static timing concepts, and ASIC implementation workflows.

*Source code, architecture details, and design-specific results are intentionally kept private.*

---

### Additional Technical Explorations

| Project | Domain | Summary |
| :--- | :--- | :--- |
| **FPGA–TinyML Speech Command Recognition** | FPGA · Embedded AI · DSP | Exploring lightweight speech-command preprocessing, feature extraction, and hardware-oriented FPGA implementation trade-offs. |
| **AI-Powered Smart Pen for Assistive Learning** | Assistive Tech · AI · Embedded | Concept exploration integrating sensor-assisted writing input with handwriting-pattern analysis and AI-guided feedback. |
| **Fake News Detection** | Python · ML · NLP | Text preprocessing, feature extraction, and classification mini-project. *Recognized at INNOVAX-2025 Mini Project Expo (ECE, MEC).* |

---

## Industry Experience

### Digital Electronics & VLSI Intern — Codec Technologies Pvt. Ltd.
*November 2025 – February 2026*

- Gained structured exposure to digital electronics and end-to-end VLSI design methodologies.
- Explored RTL design, simulation, and synthesis workflows using Cadence EDA tools.
- Studied module-level verification, logic optimization, and backend physical implementation concepts.

### Embedded Systems Intern — Caliber Embedded Technologies India Pvt. Ltd.
*June 2025*

- Trained in embedded-system design, microcontroller architecture, and hardware interfacing.
- Practiced embedded programming concepts and explored real-time system applications.

---

## Recognition & Technical Leadership

- **Rank 39 / 1,250 (Top 3%)** — *AI/ML-Powered FPGA Design & Simulation Hackathon*, NIT Jamshedpur, Industry Academia Conclave 2025 (in collaboration with VLSI For All).
- **Resource Person** — Delivered a technical session on *“High Performance System Design using EDA Tools”* at Mahendra Engineering College (March 9, 2026).
- **Expo Recognition** — *INNOVAX-2025 Mini Project Expo*, Department of ECE, Mahendra Engineering College (*Fake News Detection*).

---

## Certifications & Technical Training

| Certification / Training | Organization / Program | Year |
| :--- | :--- | :--- |
| Cadence RTL-to-GDSII Flow v6.0 | Cadence | 2026 |
| Cadence Basic Static Timing Analysis v3.0 | Cadence | 2026 |
| Semiconductor Circuit Design & Simulation | VIT Vellore (sponsored by the British Council) | Jan 2026 |
| VLSI for Beginners — 7-Day Training | VLSI For All | Jan 2026 |
| Cadence SystemVerilog for Design and Verification v25.03 | Cadence | 2025 |
| PIC Microcontroller Hands-on Training | PSG Institute of Technology (Yukta 2K25) | 2025 |

---

## Current Engineering Priorities

- Author clean, synthesizable RTL modules with clear interfaces, reset discipline, and documented FSMs.
- Build self-checking testbenches covering boundary and corner-case stimulus with reproducible logs and waveforms.
- Deepen practical fluency in synthesis constraints, STA timing reports, and PPA trade-offs.
- Expand Python automation scripts for EDA simulation and regression workflows.

## Career Interests

Open to semiconductor **internships** and early-career engineering roles in **ASIC Design, RTL Design, Design Verification, Digital Design, and Physical Design**.

---

<div align="center">

*Design with intent. Verify with evidence. Improve through iteration.*

</div>
