# Sprint 1

## Mission

For transradial amputees who need their powered prosthesis to reliably recognize intended hand movements, the high-channel-count EMG intent-recognition controller is a prosthetic control system that uses muscle activity from across the forearm to determine the user's intended movement. Unlike lower-channel-count EMG approaches, it processes high-density EMG data from many locations across the forearm to capture more detailed patterns of muscle activity.

## Target User

The primary target user is a transradial amputee using a powered upper-limb prosthesis.

## User Stories

### User Story 1

As a transradial amputee using a powered prosthesis, I want my muscle activity from across my forearm to be processed simultaneously, so that information from many muscle locations can contribute to recognizing my intended movement.

**Acceptance Criteria:** EMG data from all channels are processed, with no channels dropped because the architecture cannot keep up with incoming data.

### User Story 2

As a transradial amputee using a powered prosthesis, I want my muscle activity to be processed continuously, so that my intended movement can be recognized while the prosthesis is operating.

**Acceptance Criteria:** The system processes consecutive samples and continuously makes classifications while the input stream or processing operations never get interrupted. The architecture is able to sustain the sampling rate of the data.

### User Story 3

As a transradial amputee using a powered prosthesis, I want my muscle activity to be translated into a hand-movement classification, so that the prosthesis can determine which movement I intend to perform.

**Acceptance Criteria:** The classifier achieves a predefined target classification accuracy (will be specified later). EMG data not used in the training data accurately outputs the correct classification.

### User Story 4

As a transradial amputee using a powered prosthesis, I want my intended movement to be recognized quickly, so that the prosthesis responds to changes in my movement intent without noticeable delay.

**Acceptance Criteria:** Recognition latency is measured from the availability of the required EMG input data to the production of a movement classification. The system will produce a classification within a predefined maximum latency (will be defined later).

## Dataset

The project will use the Hyser high-density surface EMG dataset hosted by PhysioNet. The pattern-recognition portion will be used. This contains 256-channel HD-sEMG recordings of 34 hand gestures of 20 able-bodied subjects collected at 2048 Hz.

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

### Riskiest Assumption

The riskiest assumption is that the computational requirements of
high-channel-count EMG processing are large enough for FPGA parallelism to provide a useful throughput advantage over a sequential implementation on a conventional processor. If this is not the case, the additional throuput provided by FPGA parallelism may offer little practical benefit. This would weaken one of the main motivation for implementing the processing architecture on an FPGA.

### Risky Assumption Test

Once the initial EMG processing and classification algorithm is defined, I will estimate the computational workload required to process all EMG channels in real time. I will compare this workload with the documented processing capabilities of a representative embedded microcontroller and estimate the amount of FPGA parallelism that would be required. This analysis will determine whether the need to complete all required EMG processing before new data arrives exceeds what a sequential processor can handle, making FPGA parallelism likely to provide a useful throughput advantage.

### Pivot

I will change direction if a microcontroller can comfortably satisfy the real-time processing requirements, in which case the FPGA architecture will be reevaluated based on potential advantages in processing latency, power efficiency, or other hardware advantages.

## Evaluation and Baselines

- **Processing Throughput:** Measure whether the FPGA can process the required EMG workload without falling behind the incoming data rate. FPGA throughput will be compared against the estimated throughput of a microcontroller.
- **Classification Accuracy:** Measure the percentage of Hyser gesture samples that are classified correctly.
- **FPGA Implementation Correctness:** Compare intermediate processing results from the FPGA against the Python reference implementation using identical EMG input data to verify that the hardware correctly implements the intended algorithm.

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