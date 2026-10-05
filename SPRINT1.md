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

## Hardware

FPGA TBD

## Tooling

- **Python** - Loading and analyzing the EMG dataset, developing feature-extraction and classification methods, training and evaluating classifiers, and creating a reference implementation for FPGA verification.
- **Verilog** - Implementation of the EMG processing and classification architecture on the FPGA.
- **Vivado** - Simulation, synthesis, implementation, and analysis of the FPGA design.

## Two-Week Demo

## Demo

At the end of the sprint, I will demonstrate a Python program that loads labeled EMG recordings from the Hyser dataset, selects data from multiple hand gestures, and organizes the EMG data and corresponding gesture labels for classifier training.

## Assumptions and Risk


