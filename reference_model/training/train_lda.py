import numpy as np
from sklearn.preprocessing import StandardScaler
from sklearn.discriminant_analysis import LinearDiscriminantAnalysis
from sklearn.metrics import accuracy_score

data = np.load("results/train_test_split.npz")

x_train = data["x_train"]
x_test = data["x_test"]
y_train = data["y_train"]
y_test = data["y_test"]

# Normalize features
scaler = StandardScaler()
x_train_scaled = scaler.fit_transform(x_train)
x_test_scaled = scaler.transform(x_test)

# Train LDA
lda = LinearDiscriminantAnalysis(
    solver="lsqr",
    shrinkage="auto"
)
lda.fit(x_train_scaled, y_train)

# Evaluate accuracy
train_predictions = lda.predict(x_train_scaled)
test_predictions = lda.predict(x_test_scaled)

print("Training accuracy:", accuracy_score(y_train, train_predictions))
print("Testing accuracy:", accuracy_score(y_test, test_predictions))


# Fold feature normalization into the LDA coefficients
weights = lda.coef_ / scaler.scale_[None, :]

biases = lda.intercept_ - weights @ scaler.mean_

# Save the effective weights and biases
np.savez(
    "results/lda_parameters.npz",
    weights=weights,
    biases=biases,
    classes=lda.classes_
)

print("Weights shape:", weights.shape)
print("Biases shape:", biases.shape)
print("Saved LDA parameters.")

# Load the exported parameters
params = np.load("results/lda_parameters.npz")

weights = params["weights"]
biases = params["biases"]
classes = params["classes"]

# Calculate gesture scores using the exported parameters
scores = x_test @ weights.T + biases

# Select the gesture with the highest score
hardware_predictions = classes[np.argmax(scores, axis=1)]

# Compare against the original LDA classifier
python_predictions = lda.predict(x_test_scaled)

matches = np.sum(hardware_predictions == python_predictions)

print("Matching predictions:", matches, "/", len(y_test))
print("Hardware-style accuracy:",
      accuracy_score(y_test, hardware_predictions))

print("Original predictions:", python_predictions[:10])
print("Hardware predictions:", hardware_predictions[:10])

print("Original accuracy recalculated:",
      accuracy_score(y_test, python_predictions))

print("Hardware accuracy recalculated:",
      accuracy_score(y_test, hardware_predictions))

print("True labels:", y_test[:10])