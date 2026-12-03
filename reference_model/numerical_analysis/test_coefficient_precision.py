import numpy as np
from sklearn.metrics import accuracy_score

data = np.load("results/train_test_split.npz")
params = np.load("results/lda_parameters.npz")

x_test = data["x_test"]
y_test = data["y_test"]

weights = params["weights"]
biases = params["biases"]
classes = params["classes"]

# Floating-point baseline
scores = x_test @ weights.T + biases
predictions = classes[np.argmax(scores, axis=1)]

print("Baseline accuracy:", accuracy_score(y_test, predictions))

# Test different fractional widths
FRACTIONAL_BITS = [4, 6, 8, 10, 12, 14, 16, 18]
INTEGER_BITS = 8

for frac_bits in FRACTIONAL_BITS:

    scale = 2**frac_bits
    total_bits = INTEGER_BITS + frac_bits

    weights_quantized = np.round(weights * scale) / scale
    biases_quantized = np.round(biases * scale) / scale

    scores = x_test @ weights_quantized.T + biases_quantized
    quantized_predictions = classes[np.argmax(scores, axis=1)]

    accuracy = accuracy_score(y_test, quantized_predictions)
    agreement = np.mean(quantized_predictions == predictions)

    print(
        f"Q8.{frac_bits} | "
        f"Width: {total_bits} | "
        f"Accuracy: {accuracy:.4f} | "
        f"Agreement: {agreement:.4f}"
    )