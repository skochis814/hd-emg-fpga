import numpy as np
import wfdb
from pathlib import Path
from sklearn.model_selection import train_test_split

feature_files = sorted(Path("results/features").glob("*.npz"))

all_x = []
all_y = []

for file in feature_files:
    with np.load(file) as data:
        all_x.append(data["x"])
        all_y.append(data["y"])

x = np.vstack(all_x)
y = np.concatenate(all_y)

indices = np.arange(len(y))

train_indices, test_indices = train_test_split(
    indices,
    test_size=0.20,
    random_state=42,
    stratify=y
)

# Verify that we recovered the original test set
original = np.load("results/train_test_split.npz")

assert np.array_equal(x[test_indices], original["x_test"])
assert np.array_equal(y[test_indices], original["y_test"])

print("Test split verified.")
print("Test recordings:", len(test_indices))

recording_paths = []

for file in feature_files:

    subject, session = file.stem.split("_")
    session_path = Path("data") / subject / session

    labels = np.loadtxt(
        session_path / "label_dynamic.txt",
        delimiter=",",
        dtype=int
    )

    session_paths = []
    session_labels = []

    for i in range(len(labels)):

        path = session_path / f"dynamic_preprocess_sample{i+1}"

        try:
            record = wfdb.rdrecord(str(path))

            if record.p_signal.shape[0] < 2048:
                continue

            session_paths.append(path)
            session_labels.append(labels[i])

        except (ValueError, EOFError, OSError):
            continue

    with np.load(file) as data:
        assert len(session_paths) == len(data["y"]), \
            f"Recording count mismatch: {file.stem}"

        assert np.array_equal(session_labels, data["y"]), \
            f"Label mismatch: {file.stem}"

    recording_paths.extend(session_paths)

test_paths = [recording_paths[i] for i in test_indices]

print("Mapped test recordings:", len(test_paths))

# Number of recordings to test per gesture
# Set to None to export the entire test dataset
SAMPLES_PER_CLASS = 1

output_dir = Path("batch_test_mem")
output_dir.mkdir(exist_ok=True)

coefficient_dir = Path("results/fixed_point")

test_labels = y[test_indices]
classes = np.load(coefficient_dir / "lda_classes.npy")

# Select test recordings
if SAMPLES_PER_CLASS is None:
    selected_indices = np.arange(len(test_paths))
else:
    selected_indices = []

    for label in classes:
        candidates = np.where(test_labels == label)[0]

        selected_indices.extend(
            candidates[:SAMPLES_PER_CLASS]
        )

    selected_indices = np.array(selected_indices)

# Shuffle recording order
rng = np.random.default_rng(42)
rng.shuffle(selected_indices)

# Memory file writer
def write_mem(filename, values, width):
    digits = (width + 3) // 4
    mask = (1 << width) - 1

    with open(output_dir / filename, "w") as f:
        for value in np.asarray(values).flat:
            f.write(f"{int(value) & mask:0{digits}X}\n")

# Read signed coefficients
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

actual_ids = []
predicted_ids = []
all_scores = []
all_rms = []
all_wl = []
all_zc = []
all_ssc = []

# Process selected recordings
for i, index in enumerate(selected_indices):

    record = wfdb.rdrecord(str(test_paths[index]))
    window = record.p_signal[512:2048]

    assert window.shape == (1536, 256)
    assert np.all(np.isfinite(window))

    # Quantize raw samples
    samples = np.clip(
        np.rint(window * 4096),
        -32768, 32767
    ).astype(np.int64)

    # Export individual recording
    write_mem(f"recording_{i:04d}.mem", samples, 16)

    # RMS
    rms_raw = np.sum(samples**2, axis=0)
    rms = np.floor(np.sqrt(rms_raw)).astype(np.int64)

    # WL
    differences = np.diff(samples, axis=0)
    wl = np.sum(np.abs(differences), axis=0)

    # ZC
    zc = np.sum(
        (samples[:-1] * samples[1:] < 0)
        & (np.abs(differences) >= 2),
        axis=0
    )

    # SSC
    diff1 = samples[1:-1] - samples[:-2]
    diff2 = samples[1:-1] - samples[2:]

    ssc = np.sum(
        (diff1 * diff2 > 0)
        & (np.maximum(np.abs(diff1), np.abs(diff2)) >= 2),
        axis=0
    )

    # Fixed-point classification
    scores = (
        rms_weights @ rms
        + wl_weights @ wl
        + ((zc_weights @ zc) << 12)
        + ((ssc_weights @ ssc) << 12)
        + (biases << 12)
    )

    # Convert actual label to classifier index
    actual_id = np.where(classes == test_labels[index])[0].item()
    predicted_id = np.argmax(scores)

    actual_ids.append(actual_id)
    predicted_ids.append(predicted_id)

    all_scores.append(scores)
    all_rms.append(rms_raw)
    all_wl.append(wl)
    all_zc.append(zc)
    all_ssc.append(ssc)

    print(
        f"Recording {i:04d}: "
        f"Actual={actual_id}, "
        f"Predicted={predicted_id}, "
        f"Correct={actual_id == predicted_id}"
    )

# Export reference results
write_mem("actual_ids.mem", actual_ids, 6)
write_mem("predicted_ids.mem", predicted_ids, 6)
write_mem("expected_scores.mem", all_scores, 48)

write_mem("expected_rms.mem", all_rms, 41)
write_mem("expected_wl.mem", all_wl, 27)
write_mem("expected_zc.mem", all_zc, 11)
write_mem("expected_ssc.mem", all_ssc, 11)

# Calculate reference accuracy
actual_ids = np.array(actual_ids)
predicted_ids = np.array(predicted_ids)

correct = np.sum(actual_ids == predicted_ids)
accuracy = correct / len(actual_ids)

print("\n--- BATCH TEST SUMMARY ---")
print("Total recordings:", len(actual_ids))
print("Correct classifications:", correct)
print(f"Python classification accuracy: {accuracy * 100:.2f}%")