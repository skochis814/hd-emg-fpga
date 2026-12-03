import numpy as np

NUM_CHANNELS = 256

FRAC_BITS = {
    "RMS": 24,
    "WL": 24,
    "ZC": 12,
    "SSC": 12
}

BIAS_FRAC = 12
SCORE_FRAC = max(max(FRAC_BITS.values()), BIAS_FRAC)

FEATURE_WIDTHS = {
    "RMS": 21,
    "WL": 39,
    "ZC": 11,
    "SSC": 11
}

data = np.load("results/fixed_point_test_features.npz")
params = np.load("results/lda_parameters.npz")

x = data["x_test"].astype(np.int64)
y = data["y_test"]

weights = params["weights"].copy()
biases = params["biases"]
classes = params["classes"]

# Absorb feature scaling into coefficients
weights[:, 0:256] /= 4096 * np.sqrt(1536)
weights[:, 256:512] /= 4096


def signed_width(values):
    minimum = int(np.min(values))
    maximum = int(np.max(values))

    return max(
        (-minimum - 1).bit_length() + 1,
        maximum.bit_length() + 1
    )


scores = np.zeros(
    (len(x), len(classes)),
    dtype=np.int64
)

score_bound = 0

print("DATAPATH BIT WIDTHS")
print("-" * 65)

for i, feature in enumerate(FRAC_BITS):

    start = i * NUM_CHANNELS
    end = start + NUM_CHANNELS

    frac = FRAC_BITS[feature]
    feature_width = FEATURE_WIDTHS[feature]

    # Quantize coefficients
    w = np.rint(
        weights[:, start:end] * 2**frac
    ).astype(np.int64)

    weight_width = signed_width(w)

    # Full-precision product and accumulator widths
    product_width = feature_width + weight_width
    accumulator_width = product_width + 8

    # Align binary points
    shift = SCORE_FRAC - frac

    # Conservative bound using full feature width
    max_feature = (1 << feature_width) - 1
    max_weight = int(np.max(np.abs(w)))

    bound = NUM_CHANNELS * max_feature * max_weight
    score_bound += bound << shift

    if score_bound > np.iinfo(np.int64).max:
        raise OverflowError("Score may exceed int64")

    # Integer multiplication and accumulation
    accumulator = x[:, start:end] @ w.T

    scores += accumulator << shift

    print(f"\n{feature}")
    print(f"  Weight width:       {weight_width}")
    print(f"  Fractional bits:    {frac}")
    print(f"  Product width:      {product_width}")
    print(f"  Accumulator width:  {accumulator_width}")
    print(f"  Observed acc width:  {signed_width(accumulator)}")
    print(f"  Alignment shift:    {shift}")

# Quantize and align biases
b = np.rint(biases * 2**BIAS_FRAC).astype(np.int64)

bias_shift = SCORE_FRAC - BIAS_FRAC

score_bound += int(np.max(np.abs(b))) << bias_shift

if score_bound > np.iinfo(np.int64).max:
    raise OverflowError("Score may exceed int64")

scores += b << bias_shift

# Classification
predictions = classes[np.argmax(scores, axis=1)]

print("\nFINAL CLASSIFIER")
print("-" * 65)

print("Bias width:", signed_width(b))
print("Bias alignment shift:", bias_shift)
print("Score fractional bits:", SCORE_FRAC)
print("Conservative score width:", score_bound.bit_length() + 1)
print("Observed score width:", signed_width(scores))

print("\nClassification accuracy:",
      np.mean(predictions == y))