import numpy as np
from pathlib import Path

# Load saved fixed-point features
data = np.load("results/fixed_point_test_features.npz")

test_index = 0

features = data["x_test"][test_index].astype(np.int64)
label = data["y_test"][test_index]

# Separate features by type
rms = features[0:256]
wl  = features[256:512]
zc  = features[512:768]
ssc = features[768:1024]

# Reconstruct RMS sum-of-squares input
rms_raw = rms ** 2

# Export feature inputs
output_dir = Path("test_mem")
output_dir.mkdir(exist_ok=True)

def write_mem(filename, values, width):
    digits = (width + 3) // 4
    mask = (1 << width) - 1

    with open(output_dir / filename, "w") as f:
        for value in values:
            f.write(f"{int(value) & mask:0{digits}X}\n")

write_mem("test_rms.mem", rms_raw, 41)
write_mem("test_wl.mem", wl, 27)
write_mem("test_zc.mem", zc, 11)
write_mem("test_ssc.mem", ssc, 11)

# Load signed coefficients from existing memory files
def read_mem(filename, width):
    values = []

    with open(Path("results/fixed_point") / filename) as f:
        for line in f:
            value = int(line.strip(), 16)

            # Convert two's complement to signed integer
            if value >= (1 << (width - 1)):
                value -= (1 << width)

            values.append(value)

    return np.array(values, dtype=np.int64)

rms_weights = read_mem("rms_weights.mem", 14).reshape(34, 256)
wl_weights  = read_mem("wl_weights.mem", 11).reshape(34, 256)
zc_weights  = read_mem("zc_weights.mem", 9).reshape(34, 256)
ssc_weights = read_mem("ssc_weights.mem", 9).reshape(34, 256)
biases      = read_mem("biases.mem", 20)

# Calculate individual feature accumulations
rms_acc = rms_weights @ rms
wl_acc  = wl_weights @ wl
zc_acc  = zc_weights @ zc
ssc_acc = ssc_weights @ ssc

# Align fractional bits and calculate final scores
scores = (
    rms_acc
    + wl_acc
    + (zc_acc << 12)
    + (ssc_acc << 12)
    + (biases << 12)
)

# Determine winning gesture
gesture_id = np.argmax(scores)

classes = np.load("results/fixed_point/lda_classes.npy")

# Export expected scores
write_mem("expected_scores.mem", scores, 48)

print("Test index:", test_index)
print("Actual gesture label:", label)
print("Predicted gesture ID:", gesture_id)
print("Predicted gesture label:", classes[gesture_id])

print("\nExpected classification scores:")
for i in range(34):
    print(f"Gesture {i}: {scores[i]}")

print("\nWinning score:", scores[gesture_id])