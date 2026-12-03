import numpy as np
import wfdb
from pathlib import Path

data_dir = Path("data")
rng = np.random.default_rng(42)

min_sample = np.inf
max_sample = -np.inf
num_recordings = 0
sample_magnitudes = []

for header in data_dir.rglob("dynamic_preprocess_sample*.hea"):
    record_path = str(header.with_suffix(""))

    try:
        record = wfdb.rdrecord(record_path)
        samples = record.p_signal

        if samples is None or not np.all(np.isfinite(samples)):
            continue

        # Track actual minimum and maximum
        min_sample = min(min_sample, np.min(samples))
        max_sample = max(max_sample, np.max(samples))

        # Randomly sample 1000 values per recording
        flat = np.abs(samples).ravel()
        count = min(1000, flat.size)

        indices = rng.choice(flat.size, size=count, replace=False)
        sample_magnitudes.append(flat[indices])

        num_recordings += 1

    except Exception:
        continue

# Combine sampled values
all_magnitudes = np.concatenate(sample_magnitudes)

print("Recordings analyzed:", num_recordings)
print("Minimum voltage:", min_sample)
print("Maximum voltage:", max_sample)
print("Maximum absolute voltage:", max(abs(min_sample), abs(max_sample)))

print("\nSample magnitude percentiles:")
for percentile in [50, 90, 99, 99.9, 99.99, 100]:
    value = np.percentile(all_magnitudes, percentile)
    print(f"{percentile}th percentile: {value:.8f} V")