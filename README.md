<img width="620" height="365" alt="hd_emg_architecture" src="https://github.com/user-attachments/assets/847c730d-8f74-45dc-a1d5-65128b6edc76" /># FPGA-Based High-Density EMG Gesture Classification

## Overview
This project implements an FPGA-based signal processing and classification architecture for high-density surface electromyography (HD-sEMG) intent recognition. Surface EMG measures the electrical activity produced by muscles, allowing patterns of muscle activation to be associated with intended movements. The inspiration for this project stems from the potential use of high-density EMG in developing more reliable control systems for powered upper-limb prosthetics.

Conventional myoelectric prostheses typically rely on a small number of electrodes to control a limited set of movements. High-density EMG uses larger electrode arrays to capture the spatial distribution of muscle activity across the forearm. Research has demonstrated that increasing the number of EMG channels can improve classification accuracy and robustness to changes in limb position [1].

However, processing hundreds of EMG channels introduces significant computational demands, particularly in embedded applications where processing latency, power consumption, and hardware resources are constrained. FPGAs provide an attractive platform for addressing these challenges through parallel processing and dedicated hardware architectures [2].

The implemented architecture processes 256 channels of EMG data sampled at 2,048 Hz, extracts four time-domain features per channel, and performs fixed-point Linear Discriminant Analysis (LDA) to classify 34 hand gestures. Both feature extraction and classification inference are implemented in RTL.

The objective of this project is to investigate the feasibility and hardware efficiency of high-density EMG processing for embedded intent recognition systems, with an emphasis on parallel datapath design, memory organization, fixed-point arithmetic, resource utilization, and processing latency.

The design was developed, synthesized, and implemented using AMD Vivado, with functional verification performed through simulation rather than physical FPGA deployment.

## System Specifications

![Uploading hd_emg_archite<svg xmlns="http://www.w3.org/2000/svg" width="620" height="365" viewBox="0 0 620 365"><defs><marker id="a" markerWidth="6" markerHeight="6" refX="5" refY="3" orient="auto"><path d="M0 0 L6 3 L0 6Z" fill="#64748b"/></marker></defs><rect width="620" height="365" fill="white"/><g font-family="Calibri, Carlito, sans-serif" text-anchor="middle" fill="#222" font-size="12"><text x="310" y="16" font-size="15" font-weight="bold">256-Channel HD-EMG Input Stream</text><rect x="130" y="27" width="60" height="23" rx="4" fill="#f4f5f6" stroke="#64748b"/><text x="160" y="42" font-size="11" font-weight="normal">CH 0</text><rect x="190" y="27" width="60" height="23" rx="4" fill="#f4f5f6" stroke="#64748b"/><text x="220" y="42" font-size="11" font-weight="normal">CH 1</text><rect x="250" y="27" width="60" height="23" rx="4" fill="#f4f5f6" stroke="#64748b"/><text x="280" y="42" font-size="11" font-weight="normal">···</text><rect x="310" y="27" width="60" height="23" rx="4" fill="#f4f5f6" stroke="#64748b"/><text x="340" y="42" font-size="11" font-weight="normal">CH 255</text><rect x="370" y="27" width="60" height="23" rx="4" fill="#f4f5f6" stroke="#64748b"/><text x="400" y="42" font-size="11" font-weight="normal">CH 0</text><rect x="430" y="27" width="60" height="23" rx="4" fill="#f4f5f6" stroke="#64748b"/><text x="460" y="42" font-size="11" font-weight="normal">···</text><text x="310" y="65" font-size="11" font-weight="normal">16-bit interleaved samples</text><path d="M310 72 V84 M115 84 H505" stroke="#64748b" stroke-width="1.3" fill="none"/><path d="M115 84 V98" stroke="#64748b" stroke-width="1.3" fill="none" marker-end="url(#a)"/><path d="M115 128 V143 H310" stroke="#64748b" stroke-width="1.3" fill="none"/><rect x="65" y="98" width="100" height="30" rx="4" fill="#fbeaea" stroke="#c40000"/><text x="115" y="117" font-size="12" font-weight="bold">RMS</text><path d="M245 84 V98" stroke="#64748b" stroke-width="1.3" fill="none" marker-end="url(#a)"/><path d="M245 128 V143 H310" stroke="#64748b" stroke-width="1.3" fill="none"/><rect x="195" y="98" width="100" height="30" rx="4" fill="#fbeaea" stroke="#c40000"/><text x="245" y="117" font-size="12" font-weight="bold">WL</text><path d="M375 84 V98" stroke="#64748b" stroke-width="1.3" fill="none" marker-end="url(#a)"/><path d="M375 128 V143 H310" stroke="#64748b" stroke-width="1.3" fill="none"/><rect x="325" y="98" width="100" height="30" rx="4" fill="#fbeaea" stroke="#c40000"/><text x="375" y="117" font-size="12" font-weight="bold">ZC</text><path d="M505 84 V98" stroke="#64748b" stroke-width="1.3" fill="none" marker-end="url(#a)"/><path d="M505 128 V143 H310" stroke="#64748b" stroke-width="1.3" fill="none"/><rect x="455" y="98" width="100" height="30" rx="4" fill="#fbeaea" stroke="#c40000"/><text x="505" y="117" font-size="12" font-weight="bold">SSC</text><path d="M310 143 V155" stroke="#64748b" stroke-width="1.3" fill="none" marker-end="url(#a)"/><rect x="135" y="155" width="350" height="47" rx="4" fill="#edf3ff" stroke="#2563eb"/><text x="310" y="170" font-size="12" font-weight="bold">Ping-Pong Feature Memory</text><rect x="145" y="176" width="160" height="19" rx="4" fill="#e0ebff" stroke="#2563eb"/><text x="225" y="189" font-size="12" font-weight="normal">Bank A</text><rect x="315" y="176" width="160" height="19" rx="4" fill="#e0ebff" stroke="#2563eb"/><text x="395" y="189" font-size="12" font-weight="normal">Bank B</text><path d="M310 202 V225" stroke="#64748b" stroke-width="1.3" fill="none" marker-end="url(#a)"/><path d="M108 254 H125" stroke="#64748b" stroke-width="1.3" fill="none" marker-end="url(#a)"/><rect x="8" y="234" width="100" height="40" rx="4" fill="#edf3ff" stroke="#2563eb"/><text x="58" y="250" font-size="11" font-weight="bold">Coefficient ROM</text><text x="58" y="263" font-size="10" font-weight="normal">Weights &amp; biases</text><rect x="125" y="225" width="370" height="58" rx="4" fill="#fff6f6" stroke="#c40000"/><text x="310" y="239" font-size="12" font-weight="bold">34 Parallel Gesture Processing Units</text><rect x="135" y="246" width="75" height="29" rx="4" fill="#fbeaea" stroke="#c40000"/><text x="172.5" y="258" font-size="11" font-weight="bold">Gesture 1</text><text x="172.5" y="270" font-size="10" font-weight="normal">4 MACs</text><rect x="220" y="246" width="75" height="29" rx="4" fill="#fbeaea" stroke="#c40000"/><text x="257.5" y="258" font-size="11" font-weight="bold">Gesture 2</text><text x="257.5" y="270" font-size="10" font-weight="normal">4 MACs</text><rect x="305" y="246" width="75" height="29" rx="4" fill="#fbeaea" stroke="#c40000"/><text x="342.5" y="258" font-size="11" font-weight="bold">Gesture 3</text><text x="342.5" y="270" font-size="10" font-weight="normal">4 MACs</text><rect x="410" y="246" width="75" height="29" rx="4" fill="#fbeaea" stroke="#c40000"/><text x="447.5" y="258" font-size="11" font-weight="bold">Gesture 34</text><text x="447.5" y="270" font-size="10" font-weight="normal">4 MACs</text><text x="395" y="263" font-size="12" font-weight="normal">···</text><path d="M310 283 V295" stroke="#64748b" stroke-width="1.3" fill="none" marker-end="url(#a)"/><rect x="200" y="295" width="220" height="24" rx="4" fill="#fbeaea" stroke="#c40000"/><text x="310" y="311" font-size="12" font-weight="bold">Pipelined Argmax Tree</text><path d="M310 319 V330" stroke="#64748b" stroke-width="1.3" fill="none" marker-end="url(#a)"/><text x="310" y="342" font-size="12" font-weight="bold">Predicted Gesture ID</text><rect x="210" y="352" width="10" height="10" rx="4" fill="#c40000" stroke="#c40000"/><text x="260" y="361" font-size="10" font-weight="normal">Computation</text><rect x="320" y="352" width="10" height="10" rx="4" fill="#2563eb" stroke="#2563eb"/><text x="365" y="361" font-size="10" font-weight="normal">Memory</text></g></svg>cture.svg…]()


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
