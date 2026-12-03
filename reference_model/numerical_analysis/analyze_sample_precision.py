
import numpy as np
import wfdb
from pathlib import Path

FRACTIONAL_BITS = [8, 10, 12, 14, 16]
NUM_RECORDINGS = 100
rng = np.random.default_rng(42)

# Find available recordings
paths = sorted(Path("data").glob(
    "subject*/session*/dynamic_preprocess_sample*.hea"
))

selected = rng.choice(paths, size=min(NUM_RECORDINGS, len(paths)),
                      replace=False)

samples_list = []

for path in selected:
    try:
        record = wfdb.rdrecord(str(path.with_suffix("")))
        samples = record.p_signal

        if samples.shape[0] < 2048:
            continue

        samples_list.append(samples[512:2048].ravel())

    except (ValueError, EOFError, OSError):
        continue

samples = np.concatenate(samples_list)

print(f"Samples analyzed: {len(samples):,}")
print(f"Original range: {samples.min():.6f} to {samples.max():.6f} V")
print()

print("Bits | Resolution (V) | Mean Error (V) | 99th % Error (V)")
print("-" * 65)

for bits in FRACTIONAL_BITS:
    scale = 2**bits

    # Signed Q4.F range
    clipped = np.clip(samples, -8.0, 8.0 - 1/scale)
    quantized = np.round(clipped * scale) / scale

    error = np.abs(samples - quantized)

    print(
        f"{bits:4d} | "
        f"{1/scale:14.8f} | "
        f"{np.mean(error):14.8f} | "
        f"{np.percentile(error, 99):17.8f}"
    )
