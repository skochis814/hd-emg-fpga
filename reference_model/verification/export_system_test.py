import numpy as np
import wfdb
from pathlib import Path

# Select EMG recording
record_path = Path(
    "data/subject05/session1/dynamic_preprocess_sample57"
)

output_dir = Path("system_test_mem")
output_dir.mkdir(exist_ok=True)

coefficient_dir = Path("results/fixed_point")

# Load raw EMG recording
record = wfdb.rdrecord(str(record_path))
emg = record.p_signal

if emg.shape[0] < 2048 or emg.shape[1] != 256:
    raise ValueError(f"Unexpected recording shape: {emg.shape}")

# Extract 1536-sample window
window = emg[512:2048, :]

if not np.all(np.isfinite(window)):
    raise ValueError("Recording contains invalid samples")

# Quantize samples to Q4.12
samples = np.clip(
    np.rint(window * 4096),
    -32768,
    32767
).astype(np.int64)

# Write hexadecimal memory files
def write_mem(filename, values, width):
    digits = (width + 3) // 4
    mask = (1 << width) - 1

    with open(output_dir / filename, "w") as f:
        for value in values.flat:
            f.write(f"{int(value) & mask:0{digits}X}\n")

# Export channel-interleaved samples
write_mem("emg_samples.mem", samples, 16)

# Calculate expected RMS accumulator
rms_raw = np.sum(samples ** 2, axis=0)
rms = np.floor(np.sqrt(rms_raw)).astype(np.int64)

# Calculate expected waveform length
diff = np.diff(samples, axis=0)
wl = np.sum(np.abs(diff), axis=0)

# Calculate expected zero crossings
threshold = 2

zc = np.sum(
    (samples[:-1] * samples[1:] < 0)
    & (np.abs(diff) >= threshold),
    axis=0
)

# Calculate expected slope sign changes
diff1 = samples[1:-1] - samples[:-2]
diff2 = samples[1:-1] - samples[2:]

ssc = np.sum(
    (diff1 * diff2 > 0)
    & (
        (np.abs(diff1) >= threshold)
        | (np.abs(diff2) >= threshold)
    ),
    axis=0
)

# Export expected feature values
write_mem("expected_rms.mem", rms_raw, 41)
write_mem("expected_wl.mem", wl, 27)
write_mem("expected_zc.mem", zc, 11)
write_mem("expected_ssc.mem", ssc, 11)

# Read existing signed coefficients
def read_mem(filename, width):
    values = []

    with open(coefficient_dir / filename) as f:
        for line in f:
            value = int(line.strip(), 16)

            if value >= (1 << (width - 1)):
                value -= (1 << width)

            values.append(value)

    return np.array(values, dtype=np.int64)

rms_weights = read_mem("rms_weights.mem", 14).reshape(34, 256)
wl_weights = read_mem("wl_weights.mem", 11).reshape(34, 256)
zc_weights = read_mem("zc_weights.mem", 9).reshape(34, 256)
ssc_weights = read_mem("ssc_weights.mem", 9).reshape(34, 256)
biases = read_mem("biases.mem", 20)

# Calculate expected classifier scores
rms_acc = rms_weights @ rms
wl_acc = wl_weights @ wl
zc_acc = zc_weights @ zc
ssc_acc = ssc_weights @ ssc

scores = (
    rms_acc
    + wl_acc
    + (zc_acc << 12)
    + (ssc_acc << 12)
    + (biases << 12)
)

gesture_id = np.argmax(scores)
classes = np.load(coefficient_dir / "lda_classes.npy")

# Export expected classification scores
write_mem("expected_scores.mem", scores, 48)

# Display results
print("Recording:", record_path)
print("Window shape:", samples.shape)
print("Total input samples:", samples.size)

print("\nFirst five channels:")
for ch in range(5):
    print(
        f"Channel {ch}: "
        f"RMS_RAW={rms_raw[ch]}, "
        f"RMS={rms[ch]}, "
        f"WL={wl[ch]}, "
        f"ZC={zc[ch]}, "
        f"SSC={ssc[ch]}"
    )

print("\nExpected classification scores:")
for i in range(34):
    print(f"Gesture {i}: {scores[i]}")

print("\nPredicted gesture ID:", gesture_id)
print("Predicted gesture label:", classes[gesture_id])
print("Winning score:", scores[gesture_id])