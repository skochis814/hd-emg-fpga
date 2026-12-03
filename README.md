# FPGA-Based High-Density EMG Gesture Classification

## Overview
This project implements an FPGA-based signal processing and classification architecture for high-density surface electromyography (HD-sEMG) intent recognition. Surface EMG measures the electrical activity produced by muscles, allowing patterns of muscle activation to be associated with intended movements. The inspiration for this project stems from the potential use of high-density EMG in developing more reliable control systems for powered upper-limb prosthetics.

Conventional myoelectric prostheses typically rely on a small number of electrodes to control a limited set of movements. High-density EMG uses larger electrode arrays to capture the spatial distribution of muscle activity across the forearm. Research has demonstrated that increasing the number of EMG channels can improve classification accuracy and robustness to changes in limb position [1].

However, processing hundreds of EMG channels introduces significant computational demands, particularly in embedded applications where processing latency, power consumption, and hardware resources are constrained. FPGAs provide an attractive platform for addressing these challenges through parallel processing and dedicated hardware architectures [2].

The implemented architecture processes 256 channels of EMG data sampled at 2,048 Hz, extracts four time-domain features per channel, and performs fixed-point Linear Discriminant Analysis (LDA) to classify 34 hand gestures. Both feature extraction and classification inference are implemented in RTL.

The objective of this project is to investigate the feasibility and hardware efficiency of high-density EMG processing for embedded intent recognition systems, with an emphasis on parallel datapath design, memory organization, fixed-point arithmetic, resource utilization, and processing latency.

The design was developed, synthesized, and implemented using AMD Vivado, with functional verification performed through simulation rather than physical FPGA deployment.

## System Specifications

| Parameter | Specification |
| :--- | :--- |
| **Signal Processing** | |
| Input channels | 256 |
| Sampling frequency | 2,048 Hz per channel |
| Aggregate sampling rate | 524,288 samples/s |
| Input data format | 16-bit signed fixed-point (Q4.12) |
| Processing window | 1,536 samples per channel (750 ms) |
| **Feature Extraction** | |
| Time-domain features | RMS, WL, ZC, SSC |
| Feature vector size | 1,024 |
| **Classification** | |
| Classification algorithm | Linear Discriminant Analysis (LDA) |
| Gesture classes | 34 |
| **Hardware Implementation** | |
| Target FPGA | AMD (Xilinx) Artix-7 XC7A100T |
| System clock frequency | 100 MHz |
| Hardware description language | Verilog/SystemVerilog |
| Development environment | AMD Vivado |
| Vivado version | 2022.2 |
| **Dataset** | |
| Dataset | PhysioNet Hyser HD-sEMG Dataset |

## System Architecture

The system consists of four major subsystems:

- **Input Interface:** Incoming 16-bit EMG samples are buffered using a FIFO.
  A sample controller manages data flow and assigns a channel identifier to
  each sample, allowing the downstream processing units to maintain independent
  state for all 256 channels.

- **Feature Extraction Engine:** Four parallel datapaths simultaneously compute
  RMS, Waveform Length, Zero Crossings, and Slope Sign Changes. Each datapath
  maintains channel-specific intermediate values and generates a feature for
  each channel upon completion of a processing window.

- **Feature Memory:** A ping-pong buffering architecture stores the extracted
  features, allowing feature extraction and classification to operate
  concurrently. Each completed processing window produces a feature vector
  containing 1,024 values.

- **Classification Engine:** A fixed-point LDA inference engine utilizes
  34 parallel multiply-accumulate (MAC) datapaths to compute a classification
  score for each gesture. Pretrained weights and biases are stored in on-chip
  memory. A maximum-score selection circuit determines the predicted gesture.

Dedicated control logic coordinates sample processing, memory accesses,
feature generation, and classification throughout the system.

The LDA weights and biases are quantized and scaled to account for the
fixed-point representation of each extracted feature. Fixed-point numerical
precision was evaluated through comparison against a floating-point
software reference model.

## Verification and Implementaion Results

The design was functionally verified through RTL simulation and implemented
for the AMD Xilinx Artix-7 XC7A100T FPGA.

### Fixed-Point Classification Performance

The fixed-point software model was evaluated against the floating-point
reference model using 1,370 HD-EMG test recordings.

| Metric | Result |
| :--- | :--- |
| Floating-point classification accuracy | 78.54% |
| Fixed-point classification accuracy | 77.37% |

### FPGA Resource Utilization

| Resource | Used | Available | Utilization (%) |
| :--- | ---: | ---: | ---: |
| LUTs | 18679 | 63400 | 29.46 |
| Flip-Flops | 14649 | 126800 | 11.55 |
| Block RAM | 93.5 | 135 | 69.26 |
| DSP Slices | 137 | 240 | 57.08 |

### Timing and Processing Latency

| Metric | Result |
| :--- | :--- |
| Target clock frequency | 100 MHz |
| Critical Path | SSC datapath, 9.785 ns |
| Feature extraction latency | ~750 ms |
| Classification latency | ~2.9 us |

### Estimated Power Consumption

| Metric | Estimated Power |
| :--- | ---: |
| Static power | 0.098 W |
| Dynamic power | 0.363 W |
| Total on-chip power | 0.461 W |

### Functional Verification

A Python-based reference model was used to generate expected numerical
outputs for comparison against RTL simulation results in Vivado.

Verification was performed at both the subsystem and system levels:

- **Feature Extraction:** Extracted feature values were compared against
  corresponding software reference values.
- **Classification:** All 34 signed classification scores were compared
  against expected scores generated by the fixed-point Python model.
- **Gesture Prediction:** The predicted gesture was compared against
  the reference model's prediction to verify the maximum-score
  selection logic.

Reference inputs and expected outputs were exported as memory files
(.mem) for use in Verilog and SystemVerilog testbenches.

## Repository Structure

```text
hd-emg-classifier/
├── ip/                         # Vivado IP configuration files
│   ├── fifo_generator_0/
│   └── sqrt_rms/
├── mem/                        # LDA weights and biases
├── reference_model/            # Python reference model
│   ├── fixed_point/            # Fixed-point modeling and coefficient export
│   ├── numerical_analysis/     # Bit-width and precision analysis
│   ├── training/               # Dataset preparation and LDA training
│   └── verification/           # Test vector generation
├── rtl/                        # Synthesizable hardware source files
│   ├── classification/
│   ├── feature_extraction/
│   ├── interface/
│   └── top/
└── tb/                         # RTL simulation and verification
    ├── classification/
    ├── feature_extraction/
    ├── interface/
    └── test_vectors/
```

The RTL and testbench directories are organized by subsystem.
The Python reference model supports classifier training, fixed-point
numerical analysis, and hardware verification.

## Future Work

- Optimize coefficient memory organization to reduce BRAM utilization.
- Introduce additional pipeline stages in the SSC datapath to increase
  the maximum operating clock frequency.
- Implement overlapping feature extraction windows to increase
  prediction frequency.
- Integrate real-time HD-EMG signal acquisition and validate system
  performance on physical FPGA hardware.
- Conduct a comprehensive power analysis and evaluate trade-offs
  between computational parallelism, resource utilization, processing
  latency, and power consumption.

## Dataset and Attribution

This project utilizes the [Hyser High-Density Surface Electromyogram Dataset (v1.0.0)](https://physionet.org/content/hd-semg/1.0.0/), available through PhysioNet under the [Open Data Commons Attribution License (ODC-By)](https://opendatacommons.org/licenses/by/1-0/).

The trained classification coefficients and classification performance results presented in this repository were derived using this dataset.

Raw EMG recordings and generated test vectors are not included in this repository to minimize repository size. Scripts for generating the required files from the original dataset are provided.

## Running the Project

The project is currently in the planning/development and does not
yet contain a complete runnable implementation.


## References

[1] A. Boschmann and M. Platzner, "Reducing the Limb Position Effect in Pattern Recognition Based Myoelectric Control Using a High Density Electrode Array," Biosignals and Biorobotics Conference (BRC), 2013.

[2] A. Boschmann, A. Agne, G. Thombansen, L. Witschen, F. Kraus, and M. Platzner, "Zynq-based acceleration of robust high density myoelectric signal processing," Journal of Parallel and Distributed Computing, vol. 123, pp. 77–89, 2019. https://doi.org/10.1016/j.jpdc.2018.07.004
