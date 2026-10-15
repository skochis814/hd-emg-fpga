# Sprint 1

## Mission

For prosthetic manufacturers seeking reliable hand-movement recognition without excessive hardware complexity, the FPGA-based EMG intent-recognition controller is a prosthetic control system designed to balance classification accuracy, processing performance, and hardware efficiency. Unlike controllers designed around a fixed number of EMG channels, it uses an evaluation of channel count, recognition accuracy, and hardware requirements to guide the design of an efficient intent-recognition system.

## Target User

The primary target user is prosthetic manufacturers.

## User Stories

### User Story 1

As a prosthetic manufacturer, I want to minimize the hardware resources required for EMG processing, so that I can reduce controller complexity without sacrificing necessary classification accuracy.

**Acceptance Criteria:** FPGA resource utilization (LUTs, registers, BRAM, DSPs) is measured across different channel counts and compared against classification accuracy.

### User Story 2

As a prosthetic manufacturer, I want to understand how EMG channel count affects movement-recognition accuracy, so that I can select an appropriate number of electrodes for my prosthetic controller.

**Acceptance Criteria:** Classification accuracy is measured and compared across different EMG channel counts.

### User Story 3

As a prosthetic manufacturer, I want the EMG controller to process incoming muscle activity continuously, so that the prosthesis can recognize intended movements during operation.

**Acceptance Criteria:** The system sustains the required sampling rate without losing data. Processing throughput and latency are measured across different channel counts.

### User Story 4

As a transradial amputee using a powered prosthesis, I want my intended movement to be recognized quickly and accurately, so that the prosthesis responds to changes in my movement intent without noticeable delay.

**Acceptance Criteria:** Classification accuracy and processing latency are measured against predefined targets. Meeting these targets in a physical prosthesis would require further validation.

## Dataset

The project will use the Hyser high-density surface EMG dataset hosted by PhysioNet. The pattern-recognition portion will be used. This contains 256-channel HD-sEMG recordings of 34 hand gestures of 20 able-bodied subjects collected at 2048 Hz. All 20 subjects completed 2 sessions where they performed 1 second durations of dynamic tasks.

This project will use the preprocessed Hyser EMG recordings and assume that signal conditioning is performed upstream of the FPGA, such as on a host CPU. This design choice isolates the high-channel-count feature extraction architecture, allowing FPGA resource utilization, throughput, and scalability to be evaluated independently of signal preprocessing.

## Hardware

FPGA TBD

## Tooling

- **Python** - Loading and analyzing the EMG dataset, developing feature-extraction and classification methods, training and evaluating classifiers, and creating a reference implementation for FPGA verification.
- **Verilog** - Implementation of the EMG processing and classification architecture on the FPGA.
- **Vivado** - Simulation, synthesis, implementation, and analysis of the FPGA design.

## Two-Week Demo

At the end of the sprint, I will demonstrate a Python program that loads labeled EMG recordings from the Hyser dataset, selects data from multiple hand gestures, and organizes the EMG data and corresponding gesture labels for classifier training.

## Assumptions and Risk

### Assumptions

1. The Hyser dataset provides suitbale data for developing movement intent classification system.
2. Pre-recorded EMG data can be streamed or replayed to the FPGA at a sufficient rate to represent real-time EMG input.
3. The high channel count creates enough demand that FPGA parallel processing substantially increases throughput compared to sequential implementation.
4. High-channel count leads to a higher classification accuracy.

**Note:** These have changed due to recent pivot in project goals.

### Riskiest Assumption

The riskiest assumption is that the computational requirements of
high-channel-count EMG processing are large enough for FPGA parallelism to provide a useful throughput advantage over a sequential implementation on a conventional processor. If this is not the case, the additional throuput provided by FPGA parallelism may offer little practical benefit. This would weaken one of the main motivation for implementing the processing architecture on an FPGA.

### Risky Assumption Test

Once the initial EMG processing and classification algorithm is defined, I will estimate the computational workload required to process all EMG channels in real time. I will compare this workload with the documented processing capabilities of a representative embedded microcontroller and estimate the amount of FPGA parallelism that would be required. This analysis will determine whether the need to complete all required EMG processing before new data arrives exceeds what a sequential processor can handle, making FPGA parallelism likely to provide a useful throughput advantage.

### Pivot

I will change direction if a microcontroller can comfortably satisfy the real-time processing requirements, in which case the FPGA architecture will be reevaluated based on potential advantages in processing latency, power efficiency, or other hardware advantages.

## Evaluation and Baselines

- **Classification Accuracy:** Measure and compare gesture-classification accuracy across different EMG channel counts.
- **Hardware Resource Utilization:** Measure FPGA resource usage (LUTs, registers, BRAM, and DSPs) across different channel counts to determine the hardware cost of potentially increasing classification accuracy.
- **Processing Performance:** Measure throughput and latency across different channel counts to evaluate whether the FPGA can sustain real-time EMG processing.
- **FPGA Implementation Correctness:** Compare FPGA processing results against a software reference implementation using identical EMG inputs to verify correct hardware operation.
- **Accuracy vs. Hardware Cost:** Evaluate whether improvements in classification accuracy justify the additional FPGA resources required as channel count increases.

## Related Works

### 1. Jiang et al., 2021 - "Open Access Dataset, Toolbox and Benchmark Processing Results of High-Density Surface Electromyogram Recordings"
**What it does:** Provides the Hyser dataset and methods for hand-gesture pattern recognition.

**What it leaves open:** How high-channel-count processing and classification can be implemented on an FPGA hardware architecture.

### 2. Zhang et al., 2012 - "Implementing an FPGA System for Real-Time Intent Recognition for Prosthetic Legs"
**What it does:** Implements a real-time prosthetic intent-recognition system on FPGA and demonstrates substantial processing-speed improvements compared to a software implementation.

**What it leaves open:** If scaling the EMG channel-count significantly provides similar processing benefits.

### 3. Parajuli et al., 2019 - "Real-Time EMG Based Pattern Recognition Control for Hand Prostheses: A Review on Existing Methods, Challenges and Future Implementation"
**What it does:** Reviews EMG pattern-recognition methods for upper-limb prostheses, including feature extraction and classification.

**What it leaves open:** Which processing architecture is most appropriate for real-time high channel-count classification.

### 4. Daley et al., 2012 - "High Density Electromyography Data of Normally Limbed and Transradial Amputee Subjects for Multifunction Prosthetic Control"
**What it does:** Demonstrates that selecting a smaller number of optimally positioned EMG electrodes can maintain movement classification accuracy, suggesting that processing every available channel may not be necessary.

**What it leaves open:** Whether FPGA-based processing of high-density EMG can offer computational advantages over conventional approaches, particularly when processing large numbers of channels.

### 5. Simon et al., 2024 - "Implications of EMG Channel Count: Enhancing Pattern Recognition Online Prosthetic Testing"
**What it does:** Demonstrates the increasing EMG channedl from 8 to 16 significantly improves classification accuracy and real-time prosthetic control performance.

**What it leaves open:** Whether these benefits extend to substantially higher counts.

## Harm

- Incorrect movement classification could cause a prosthesis to perform an unintended movement, potentially creating a safety hazard for the user and their surroundings.
- Delayed movement classifications could cause the prosthesis to respond too slowly to the user's intent, potentially making it unsafe to control.
- Unreliable classification could cause the prosthesis to behave inconsistently, inhibiting the user's confidence to perform everyday tasks.