from pathlib import Path
import re

import wfdb
import numpy as np
import matplotlib.pyplot as plt

# Folder containing all Session 1 recordings
data_dir = Path("data/dynamic_preprocess_subject01_session1")

# Find recording headers
recordings = list(data_dir.glob("dynamic_preprocess_sample*.hea"))

# Sort numerically (sample1, sample2, ... sample10)
recordings.sort(
    key=lambda p: int(re.search(r"sample(\d+)", p.stem).group(1))
)

print(f"Found {len(recordings)} recordings")

plt.figure(figsize=(16, 7))

elapsed_time = 0

for header in recordings:

    # Load one recording
    record = wfdb.rdrecord(str(header.with_suffix("")))

    emg = record.p_signal
    fs = record.fs

    print(f"Loading {header.stem}: {emg.shape}")

    # Reduce number of plotted samples
    step = max(1, len(emg) // 2000)

    emg_plot = emg[::step, :]

    # Continuous time axis
    time = (
        np.arange(0, len(emg), step) / fs
        + elapsed_time
    )

    # Plot every channel
    for channel in range(emg.shape[1]):
        plt.plot(
            time,
            emg_plot[:, channel],
            linewidth=0.3,
            alpha=0.3,
            color="blue"
        )

    # Advance time to next recording
    elapsed_time += len(emg) / fs

plt.xlabel("Time (seconds)")
plt.ylabel("EMG Amplitude")
plt.title("Subject 1 - Session 1 - Dynamic EMG")
plt.grid(True)
plt.tight_layout()
plt.show()
