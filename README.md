# FPGA-Based High-Density EMG Gesture Classification

## Overview
This project develops an FPGA-based controller for high-channel-count
surface electromyography (EMG) intent recognition for upper-limb
prosthetics. EMG signals measure the electrical activity produced by
muscles and can be used to identify patterns associated with different
intended movements.

The controller will process EMG signals collected simultaneously from many
locations on the forearm and use the resulting muscle-activity patterns to
determine the user's intended hand movement. High-channel-count EMG provides
information about muscle activity across a larger area of the forearm, but
also requires many signals to be processed continuously.

The goal of the project is to implement this processing on an FPGA and
produce a movement classification that could be used as a control input for
a powered upper-limb prosthesis.

## Dataset and Attribution

This project utilizes the [Hyser High-Density Surface Electromyogram Dataset (v1.0.0)](https://physionet.org/content/hd-semg/1.0.0/), available through PhysioNet under the [Open Data Commons Attribution License (ODC-By)](https://opendatacommons.org/licenses/by/1-0/).

The trained classification coefficients and classification performance results presented in this repository were derived using this dataset.

Raw EMG recordings and generated test vectors are not included in this repository to minimize repository size. Scripts for generating the required files from the original dataset are provided.

## Running the Project

The project is currently in the planning/development and does not
yet contain a complete runnable implementation.
