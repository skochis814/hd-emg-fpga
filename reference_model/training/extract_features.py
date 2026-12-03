import wfdb
import numpy as np
from pathlib import Path

THRESHOLD = 0.0004
samples_to_remove = int(.25 * 2048)



def extract_features(emg_window):

    # RMS: Root Mean Square
    rms_values = np.sqrt(np.mean(emg_window**2, axis=0))

    # WL: Waveform Length
    differences = np.diff(emg_window, axis=0)
    wl_values = np.sum(np.abs(differences), axis=0)

    # ZC: Zero Crossings
    sign_changes = emg_window[:-1] * emg_window[1:] < 0
    amplitude_changes = np.abs(differences) >= THRESHOLD
    zc_values = np.sum(sign_changes & amplitude_changes, axis=0)

    # SSC: Slope Sign Changes
    diff1 = emg_window[1:-1] - emg_window[:-2]
    diff2 = emg_window[1:-1] - emg_window[2:]

    slope_changes = diff1 * diff2 > 0
    amplitude_changes = np.maximum(
        np.abs(diff1), np.abs(diff2)
    ) >= THRESHOLD

    ssc_values = np.sum(slope_changes & amplitude_changes, axis=0)

    return np.concatenate((
        rms_values,
        wl_values,
        zc_values,
        ssc_values
    ))

def process_session(session_path):
    label_path = f"{session_path}/label_dynamic.txt"
    labels = np.loadtxt(label_path, delimiter=",", dtype=int)

    x = [] # feature vectors
    y = [] # gesture labels

    for i in range(len(labels)):
        recording_path = f"{session_path}/dynamic_preprocess_sample{i+1}"
        try:
            emg_data = wfdb.rdrecord(recording_path).p_signal
        except (ValueError, EOFError, OSError) as error:
            print(f"Skipping unreadable recording: {recording_path}")
            print(f"Reason: {error}")
            continue
        if emg_data.shape[0] < 2048:
            print(f"Skipping short recording: {recording_path}")
            continue
        emg_window = emg_data[samples_to_remove:2048]
        features = extract_features(emg_window)
        x.append(features)
        y.append(labels[i])

    return np.array(x), np.array(y)





data_dir = Path("data")
results_dir = Path("results/features")
results_dir.mkdir(parents=True, exist_ok=True)

for subject in range(1, 18):
    subject_id = f"subject{subject:02d}"

    for session in range(1, 3):
        session_id = f"session{session}"
        session_path = data_dir / subject_id / session_id
        output_path = results_dir / f"{subject_id}_{session_id}.npz"

        # Skip sessions already processed
        if output_path.exists():
            print(f"Already processed: {subject_id}, {session_id}")
            continue

        x, y = process_session(session_path)

        np.savez_compressed(output_path, x=x, y=y)

        print(f"Saved {subject_id}, {session_id}: {x.shape}")
