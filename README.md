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



## Dataset and Attribution

This project utilizes the [Hyser High-Density Surface Electromyogram Dataset (v1.0.0)](https://physionet.org/content/hd-semg/1.0.0/), available through PhysioNet under the [Open Data Commons Attribution License (ODC-By)](https://opendatacommons.org/licenses/by/1-0/).

The trained classification coefficients and classification performance results presented in this repository were derived using this dataset.

Raw EMG recordings and generated test vectors are not included in this repository to minimize repository size. Scripts for generating the required files from the original dataset are provided.

## Running the Project

The project is currently in the planning/development and does not
yet contain a complete runnable implementation.

## References

## References

[1] A. Boschmann and M. Platzner, "Reducing the Limb Position Effect in Pattern Recognition Based Myoelectric Control Using a High Density Electrode Array," Biosignals and Biorobotics Conference (BRC), 2013.

[2] A. Boschmann, A. Agne, G. Thombansen, L. Witschen, F. Kraus, and M. Platzner, "Zynq-based acceleration of robust high density myoelectric signal processing," Journal of Parallel and Distributed Computing, vol. 123, pp. 77–89, 2019. https://doi.org/10.1016/j.jpdc.2018.07.004
