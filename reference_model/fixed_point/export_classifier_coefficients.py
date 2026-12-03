import numpy as np
from pathlib import Path

output_dir = Path("results/fixed_point")
output_dir.mkdir(parents=True, exist_ok=True)

data = np.load("results/lda_parameters.npz")

weights = data["weights"].copy()
biases = data["biases"]
classes = data["classes"]

# Absorb feature scaling
weights[:, :256] /= 4096 * np.sqrt(1536)
weights[:, 256:512] /= 4096


def write_mem(filename, values, width, frac_bits):

    fixed = np.rint(values * 2**frac_bits).astype(np.int64)

    min_int = -(2**(width - 1))
    max_int = 2**(width - 1) - 1

    if np.any(fixed < min_int) or np.any(fixed > max_int):
        raise ValueError(f"Overflow: {filename}")

    hex_digits = (width + 3) // 4
    mask = (1 << width) - 1

    with open(output_dir / filename, "w") as f:
        for value in fixed.flat:
            encoded = int(value) & mask
            f.write(f"{encoded:0{hex_digits}X}\n")

    print(f"Exported {filename}: {fixed.size} values")


write_mem("rms_weights.mem", weights[:, :256], 14, 24)
write_mem("wl_weights.mem", weights[:, 256:512], 11, 24)
write_mem("zc_weights.mem", weights[:, 512:768], 9, 12)
write_mem("ssc_weights.mem", weights[:, 768:1024], 9, 12)
write_mem("biases.mem", biases, 20, 12)

np.save(output_dir / "lda_classes.npy", classes)