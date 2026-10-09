
from pathlib import Path
import re

import numpy as np
import matplotlib.pyplot as plt
import wfdb

# Dataset directory
data_dir = Path("data/dynamic_preprocess_subject01_session1")

# Gesture names from Hyser Figure 2
gesture_names = {
    1: "Thumb extension",
    2: "Index finger extension",
    3: "Middle finger extension",
    4: "Ring finger extension",
    5: "Little finger extension",
    6: "Wrist flexion",
    7: "Wrist extension",
    8: "Wrist radial deviation",
    9: "Wrist ulnar deviation",
    10: "Wrist pronation",
    11: "Wrist supination",
    12: "Thumb and index extension",
    13: "Index and middle extension",
    14: "Wrist flexion + hand close",
    15: "Wrist extension + hand close",
    16: "Wrist radial + hand close",
    17: "Wrist ulnar + hand close",
    18: "Wrist pronation + hand close",
    19: "Wrist supination + hand close",
    20: "Wrist flexion + hand open",
    21: "Wrist extension + hand open",
    22: "Wrist radial + hand open",
    23: "Wrist ulnar + hand open",
    24: "Wrist pronation + hand open",
    25: "Wrist supination + hand open",
    26: "Thumb, index, middle extension",
    27: "Index, middle, ring extension",
    28: "Middle, ring, little extension",
    29: "Index, middle, ring, little extension",
    30: "Hand close",
    31: "Hand open",
    32: "Thumb and index pinch",
    33: "Thumb, index, middle pinch",
    34: "Thumb and middle pinch"
}

# Load gesture labels
labels = np.loadtxt(
    data_dir / "label_dynamic.txt",
    delimiter=",",
    dtype=int
).reshape(-1)

# Find and sort recordings
recordings = list(data_dir.glob("dynamic_preprocess_sample*.hea"))

def sample_number(path):
    return int(re.search(r"sample(\d+)", path.stem).group(1))

recordings.sort(key=sample_number)

# Validate recordings and labels
print(f"Number of recordings: {len(recordings)}")
print(f"Number of gesture labels: {len(labels)}")

if len(recordings) != len(labels):
    raise ValueError("Recording count does not match label count!")

recording_numbers = [sample_number(p) for p in recordings]

if recording_numbers != list(range(1, len(labels) + 1)):
    raise ValueError("Recording numbers are missing or out of order!")

if not all(label in gesture_names for label in labels):
    raise ValueError("Gesture label outside the expected range of 1-34!")

# Build recording index
recording_index = []

for header in recordings:
    number = sample_number(header)

    recording_index.append({
        "sample": number,
        "gesture": int(labels[number - 1]),
        "path": header.with_suffix("")
    })

print(f"Indexed {len(recording_index)} labeled recordings.")

# Select gesture
gesture_id = int(input("Enter gesture ID (1-34): "))

if gesture_id not in gesture_names:
    raise ValueError("Gesture ID must be between 1 and 34.")

# Find recordings matching the selected gesture
matching = [
    recording
    for recording in recording_index
    if recording["gesture"] == gesture_id
]

print(
    f"Found {len(matching)} recordings for "
    f"{gesture_names[gesture_id]}"
)

if not matching:
    raise ValueError("No recordings found for this gesture.")

# Create separate subplots for each recording
fig, axes = plt.subplots(
    len(matching), 1,
    figsize=(14, 2.5 * len(matching)),
    sharex=True,
    squeeze=False
)

# Load and plot matching recordings
for i, recording in enumerate(matching):

    record = wfdb.rdrecord(str(recording["path"]))

    emg = record.p_signal
    fs = record.fs

    if emg.shape[1] != 256:
        raise ValueError(
            f"Sample {recording['sample']} has "
            f"{emg.shape[1]} channels, expected 256."
        )

    time = np.arange(emg.shape[0]) / fs

    ax = axes[i, 0]

    ax.plot(
        time,
        emg,
        linewidth=0.3,
        alpha=0.3
    )

    ax.set_ylabel(f"Sample {recording['sample']}")
    ax.grid(True)

# Format figure
axes[-1, 0].set_xlabel("Time (seconds)")

fig.suptitle(
    f"Gesture {gesture_id}: {gesture_names[gesture_id]}",
    fontsize=14
)

plt.tight_layout()
plt.show()