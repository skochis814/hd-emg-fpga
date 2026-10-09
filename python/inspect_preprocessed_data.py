from pathlib import Path
import wfdb
import numpy as np
import matplotlib.pyplot as plt

data_dir = Path(__file__).parent.parent / "data" / "dynamic_preprocess_sample1"

record = wfdb.rdrecord(data_dir)

print("Sampling frequency:", record.fs)
print("Number of samples:", record.sig_len)
print("Number of channels:", record.n_sig)
print("Data shape:", record.p_signal.shape)

emg = record.p_signal

channel_1 = emg[:, 0]

time = np.arange(record.sig_len) / record.fs

# plt.plot(time, channel_1)
# plt.xlabel("Time (s)")
# plt.ylabel("EMG Signal")
# plt.title("Channel 1 EMG Signal (Preprocessed)")
# plt.show()

plt.plot(time, emg)
plt.xlabel("Time (s)")
plt.ylabel("EMG Signal")
plt.title("All 256 Channels (Preprocessed)")
plt.show()
