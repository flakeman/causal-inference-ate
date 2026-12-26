# Potential Outcomes Decomposition and ATE Identification in Lean 4 (`Mathlib4`)

[![License: Apache-2.0](https://img.shields.io/badge/License-Apache_2.0-blue.svg)](LICENSE)

Machine-checked formalization of the **Rubin–Neyman Potential Outcomes** decomposition over `ℝ` (`Mathlib4`) in **Lean 4** (`leanprover/lean4:v4.38.0-rc2`), proving exact identification of the **Average Treatment Effect (ATE)** under ignorability, accompanied by Python Monte Carlo verification and plots.

**Author:** Vladimir Kulanov (`flakeman`)  
**Domain:** Statistics Signals & Finance / `Causal Inference`

## Formalized Theorems (`Module/Proof.lean`)
1. `naive_diff_decomposition` — `naiveDiff = ATE + selectionBias + (1 - p) * (ATT - ATU)`.
2. `selection_bias_zero` — under `Ignorable`, `selectionBias = 0`.
3. **`ate_identified_under_ignorability_e2e`** — under `Ignorable`, `naiveDiff = ATE ∧ selectionBias = 0`.

### Verification Status
- `lake env lean CausalInferenceModel.lean` → **exit code `0`** (0 errors, 0 warnings, 0 `sorry`, 0 `admit`).
- `#print axioms` → `[propext, Classical.choice, Quot.sound]`.

## Numerical Verification (`simulate.py`)
- **Randomized (`Ignorable`):** `ATE = 3.0`, `naive = 3.0`, `bias = 0.0`.
- **Confounded (false effect):** `ATE = 0.0`, `naive = 4.0`, `bias = 4.0`.
- **Sign reversal:** `ATE = -2.0`, `naive = 3.0`, `bias = 5.0`.
- **Monte Carlo (`10,000` random ignorable strata):** `max_error = 7.11e-15`.

![Causal Bias](causal_bias.png)

## Quick Start
```bash
git clone https://github.com/flakeman/causal-inference-ate.git
cd causal-inference-ate
lake env lean Module/Proof.lean
python simulate.py
```
