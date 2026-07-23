


# 20-bit Delta-Sigma ADC & RTL Decimation Filter Design

## Overview
This repository contains the complete MATLAB modeling and Register Transfer Level (RTL) Verilog implementation for a **20-bit Delta-Sigma ($\Delta\Sigma$) ADC decimation filter**. 

The design achieves **18.20 – 20.00 ENOB** across the target Nyquist output sampling rate range ($0.5 - 2.0 \text{ ksps}$) using a 2nd-order single-loop modulator and a multiplier-free 3rd-order Cascaded Integrator-Comb (CIC) filter architecture.

---

## 📂 Directory Structure & File Inventory

```text
.
├── MATLAB/
│   ├── cic_decimator_function.m    # Behavioral model of 3rd-order CIC decimation
│   ├── export_rtl_test.m           # Script to generate & export bitstream/golden vectors
│   ├── generateDSMOutput.m         # Modulator bitstream simulation generator
│   ├── Mash_1_1_1_modulator.m      # MASH 1-1-1 cascade modulator model
│   ├── measureENOB_function.m      # In-band spectral analysis & ENOB calculator
│   ├── modulator_1st_order.m       # 1st-order Delta-Sigma modulator implementation
│   ├── modulator_2nd_3rd_order.m   # 2nd-order & 3rd-order CRFB modulator models
│   └── tradeoff_study.m            # Full OSR vs ENOB architectural sweep script
│
├── RTL/
│   ├── Decimator.v                 # Downsampling counter & valid pulse generator
│   ├── integrator.v                # Free-running 28-bit integrator stage
│   ├── comb.v                      # Valid-gated comb subtractor module
│   ├── output_stage.v              # 28-bit to 20-bit rounding & bit-slicing unit
│   ├── top_cic_filter.v            # Top-level 3rd-order CIC filter wrapper
│   ├── tb_full_compare.v           # Testbench verifying RTL vs MATLAB output
│   ├── modulator_bitstream.txt     # Input 1-bit Delta-Sigma test vector
│   └── golden_output.txt           # Expected 20-bit signed decimal reference values
│
└── README.md                       # Project documentation

```

---

## 🛠 Prerequisites & Dependencies

### 1. MATLAB Environment

* **MATLAB** (R2021a or newer recommended)
* **Signal Processing Toolbox**
* **Schreier Delta-Sigma Toolbox** (`delsig` — Available on MATLAB File Exchange)

### 2. RTL Simulation Environment

* **Icarus Verilog (`iverilog`)** — Open-source Verilog compiler & simulator
* **GTKWave** *(Optional)* — For waveform visualization (`.vcd` files)

---

## 🚀 How to Run the Code

### A. MATLAB Behavioral Simulation & Sweep

1. Open MATLAB and add the `MATLAB/` directory to your path.
2. Run `tradeoff_study.m` to execute the ENOB performance study across 1st, 2nd, 3rd, and MASH modulators:
```matlab
tradeoff_study

```


3. To regenerate clean, synchronized test vectors for Verilog simulation, run:
```matlab
export_rtl_test

```



### B. Verilog RTL Simulation

Navigate to the `RTL/` directory in your terminal/command prompt and run:

```bash
# 1. Change directory to RTL folder
cd RTL

# 2. Compile all Verilog modules and the testbench
iverilog -o cic_sim Decimator.v integrator.v comb.v output_stage.v top_cic_filter.v tb_full_compare.v

# 3. Execute the simulation
vvp cic_sim

```

---

