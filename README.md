# Potential Outcomes & Causal Inference Library in Lean 4 (`Mathlib4`)

[![License: Apache-2.0](https://img.shields.io/badge/License-Apache_2.0-blue.svg)](LICENSE)
[![DOI](https://zenodo.org/badge/DOI/10.5281/zenodo.25655121.svg)](https://doi.org/10.5281/zenodo.25655121)

An idiomatic **Lean 4 / Mathlib4** (`ℝ`) formalization of the **Rubin–Neyman Potential Outcomes** framework (`leanprover/lean4:v4.38.0-rc2`), accompanied by Python Monte Carlo verification (`10,000` random strata) and plots.

**Author:** Vladimir Kulanov (`flakeman`)  
**Domain:** Statistics Signals & Finance / `Causal Inference`

## Library Overview (`CausalInferenceLibrary.lean` / `Module/Proof.lean`)

**3 documented structures:** `PotentialOutcomes`, `BinaryStratum`, `CausalSummary`.

**10 verified theorems (0 `sorry`, 0 `admit`, 0 warnings):**
1. `ate_eq_weighted_att_atu` — `ATE = p * ATT + (1 - p) * ATU`.
2. `naive_diff_eq_att_plus_bias` — `naiveDiff = ATT + selectionBias`.
3. `naive_diff_decomposition` — `naiveDiff = ATE + selectionBias + (1 - p) * (ATT - ATU)`.
4. `constant_effect_bias_only` — when `ATT = ATU`, `naiveDiff = ATE + selectionBias`.
5. `selection_bias_zero` — under `Ignorable`, `selectionBias = 0`.
6. `att_eq_atu_under_ignorability` — under `Ignorable`, `ATT = ATU`.
7. `ate_eq_att_under_ignorability` — under `Ignorable`, `ATE = ATT`.
8. `confounded_false_positive_counterexample` — formal proof that `ATE = 0` yet `naiveDiff = +4 > 0`.
9. `sign_reversal_counterexample` — formal Simpson-type reversal (`ATE = -2 < 0` yet `naiveDiff = +3 > 0`).
10. **`ate_identified_under_ignorability_e2e`** — end-to-end identification theorem under `Ignorable`.

### Verification Status
- `lake env lean CausalInferenceLibrary.lean` → **exit code `0`** (`0` errors, `0` warnings, `0 sorry`, `0 admit`).
- `#print axioms` → `[propext, Classical.choice, Quot.sound]`.

![Causal Bias](causal_bias.png)

## Quick Start
```bash
git clone https://github.com/flakeman/causal-inference-ate.git
cd causal-inference-ate
lake env lean CausalInferenceLibrary.lean
python simulate.py
```

## Citation
```bibtex
@software{kulanov2026_causal_inference_ate,
  author = {Kulanov, Vladimir},
  title = {Potential Outcomes and Causal Inference Library in Lean 4},
  version = {2.0.0},
  year = {2026},
  doi = {10.5281/zenodo.25655121},
  url = {https://github.com/flakeman/causal-inference-ate}
}
```
