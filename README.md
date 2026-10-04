# FPGA-Based High-Channel-Count EMG Prosthetic Controller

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

## Dataset

This project uses the Hyser high-density surface electromyography (HD-sEMG)
dataset hosted by PhysioNet. The dataset contains recordings from 20
able-bodied subjects using 256 EMG channels sampled at 2048 Hz.

## Running the Project

The project is currently in the planning/development and does not
yet contain a complete runnable implementation.