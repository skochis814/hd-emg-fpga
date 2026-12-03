import numpy as np
from pathlib import Path
from sklearn.model_selection import train_test_split

feature_files = sorted(Path("results/features").glob("*.npz"))

assert len(feature_files) == 34, "Expected 34 session files"

all_x = []
all_y = []

for file in feature_files:
    with np.load(file) as data:
        all_x.append(data["x"])
        all_y.append(data["y"])

x = np.vstack(all_x)
y = np.concatenate(all_y)

print("Features:", x.shape)
print("Labels:", y.shape)
print("Unique gestures:", len(np.unique(y)))


x_train, x_test, y_train, y_test = train_test_split(
    x,
    y,
    test_size=0.20,
    random_state=42,
    stratify=y
)

print("Training:", x_train.shape, y_train.shape)
print("Testing:", x_test.shape, y_test.shape)

np.savez_compressed(
    "results/train_test_split.npz",
    x_train=x_train,
    x_test=x_test,
    y_train=y_train,
    y_test=y_test
)