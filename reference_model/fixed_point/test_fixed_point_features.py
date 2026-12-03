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



def extract_fixed_features(emg_window):

    # Quantize samples to signed Q4.12
    samples = np.clip(
        np.rint(emg_window * 4096),
        -32768, 32767
    ).astype(np.int64)

    # RMS: integer square root of sum of squares
    sum_squares = np.sum(samples**2, axis=0)
    rms = np.floor(np.sqrt(sum_squares)).astype(np.int64)

    # WL
    differences = np.diff(samples, axis=0)
    wl = np.sum(np.abs(differences), axis=0)

    # ZC
    sign_changes = samples[:-1] * samples[1:] < 0
    amplitude_changes = np.abs(differences) >= 2
    zc = np.sum(sign_changes & amplitude_changes, axis=0)

    # SSC
    diff1 = samples[1:-1] - samples[:-2]
    diff2 = samples[1:-1] - samples[2:]

    slope_changes = diff1 * diff2 > 0
    amplitude_changes = np.maximum(
        np.abs(diff1), np.abs(diff2)
    ) >= 2

    ssc = np.sum(slope_changes & amplitude_changes, axis=0)

    return np.concatenate((rms, wl, zc, ssc))

x_fixed = []

for i, path in enumerate(test_paths):

    record = wfdb.rdrecord(str(path))
    emg_window = record.p_signal[512:2048]

    features = extract_fixed_features(emg_window)
    x_fixed.append(features)

    if (i + 1) % 50 == 0:
        print(f"Processed {i+1}/{len(test_paths)}")

x_fixed = np.array(x_fixed)

np.savez_compressed(
    "results/fixed_point_test_features.npz",
    x_test=x_fixed,
    y_test=y[test_indices]
)

print("Fixed-point features:", x_fixed.shape)