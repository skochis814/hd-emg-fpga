import numpy as np

data = np.load("results/fixed_point_test_features.npz")
params = np.load("results/lda_parameters.npz")

x_test = data["x_test"].astype(np.float64)
y_test = data["y_test"]

weights = params["weights"]
biases = params["biases"]
classes = params["classes"]

# Convert hardware features to original feature scale
x_test[:, 0:256] /= 4096 * np.sqrt(1536)
x_test[:, 256:512] /= 4096

# ZC and SSC require no scaling

# Calculate gesture scores
scores = x_test @ weights.T + biases

predictions = classes[np.argmax(scores, axis=1)]

accuracy = np.mean(predictions == y_test)

print("Floating-point baseline: 0.7854")
print("Fixed-point feature accuracy:", accuracy)

weights_adjusted = weights.copy()

# Absorb RMS division and sample scaling
weights_adjusted[:, 0:256] /= 4096 * np.sqrt(1536)

# Absorb WL sample scaling
weights_adjusted[:, 256:512] /= 4096

# ZC, SSC and biases remain unchanged

print("Adjusted RMS weight range:",
      weights_adjusted[:, 0:256].min(),
      weights_adjusted[:, 0:256].max())

print("Adjusted WL weight range:",
      weights_adjusted[:, 256:512].min(),
      weights_adjusted[:, 256:512].max())

x_raw = data["x_test"].astype(np.float64)

for frac_bits in [19, 22, 24, 26, 28, 30]:

    w = weights_adjusted.copy()

    # RMS and WL quantization
    scale = 2**frac_bits
    w[:, :512] = np.rint(w[:, :512] * scale) / scale

    # ZC, SSC and bias quantization
    w[:, 512:] = np.rint(w[:, 512:] * 4096) / 4096
    b = np.rint(biases * 4096) / 4096

    scores = x_raw @ w.T + b
    predictions = classes[np.argmax(scores, axis=1)]

    required_bits = int(np.max(np.abs(
        np.rint(w[:, :512] * scale)
    ))).bit_length() + 1

    print(
        f"Fractional bits: {frac_bits} | "
        f"Required RMS/WL bits: {required_bits} | "
        f"Accuracy: {np.mean(predictions == y_test):.4f}"
    )