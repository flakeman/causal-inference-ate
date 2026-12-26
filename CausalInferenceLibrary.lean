import Mathlib.Basic.Real.Basic
import Mathlib.Tactic

/-!
# Potential Outcomes & Causal Inference Library

An idiomatic Lean 4 / Mathlib4 formalization of the **Rubin–Neyman Potential Outcomes**
framework for binary treatments over `ℝ`.

## Main Definitions
* `PotentialOutcomes`: Unit-level potential outcomes `(Y(0), Y(1))` and individual effect `Y(1) - Y(0)`.
* `BinaryStratum`: Treatment probability `p ∈ (0, 1)` together with observed and counterfactual
  conditional expectations.
* `ATE`, `ATT`, `ATU`: Average Treatment Effect, Effect on the Treated, and Effect on the Untreated.
* `naiveDiff`, `selectionBias`: Observed mean difference and baseline selection bias.
* `Ignorable`: Unconfoundedness / ignorability assumption.

## Main Results
* `ate_eq_weighted_att_atu`: `ATE = p * ATT + (1 - p) * ATU`.
* `naive_diff_eq_att_plus_bias`: `naiveDiff = ATT + selectionBias`.
* `naive_diff_decomposition`: `naiveDiff = ATE + selectionBias + (1 - p) * (ATT - ATU)`.
* `selection_bias_zero`: Under `Ignorable`, `selectionBias = 0`.
* `att_eq_atu_under_ignorability`: Under `Ignorable` and constant treatment effect, `ATT = ATU`.
* `constant_effect_bias_only`: When `ATT = ATU`, `naiveDiff = ATE + selectionBias`.
* `confounded_false_positive_counterexample`: Formal counterexample where `ATE = 0` yet `naiveDiff > 0`.
* `sign_reversal_counterexample`: Formal counterexample where `ATE < 0` yet `naiveDiff > 0`.
* `ate_identified_under_ignorability_e2e`: End-to-end identification theorem under `Ignorable`.
-/

namespace CausalInference

/-- Unit-level potential outcomes `(Y(0), Y(1))` under binary treatment. -/
structure PotentialOutcomes where
  /-- Potential outcome under control (`T = 0`). -/
  y0 : ℝ
  /-- Potential outcome under treatment (`T = 1`). -/
  y1 : ℝ

/-- Conditional expectations for a binary treatment stratum with `0 < P(T = 1) < 1`. -/
structure BinaryStratum where
  /-- Treatment assignment probability `p = P(T = 1)`. -/
  p : ℝ
  hp_pos : 0 < p
  hp_lt : p < 1
  /-- Observed mean under treatment: `E[Y | T = 1] = E[Y(1) | T = 1]`. -/
  eY1_T1 : ℝ
  /-- Observed mean under control: `E[Y | T = 0] = E[Y(0) | T = 0]`. -/
  eY0_T0 : ℝ
  /-- Counterfactual mean: `E[Y(1) | T = 0]`. -/
  eY1_T0 : ℝ
  /-- Counterfactual mean: `E[Y(0) | T = 1]`. -/
  eY0_T1 : ℝ

/-- Summary bundle of causal estimands and bias terms for a stratum. -/
structure CausalSummary where
  ate : ℝ
  att : ℝ
  atu : ℝ
  naive : ℝ
  bias : ℝ

/-- Individual treatment effect `τ = Y(1) - Y(0)`. -/
def individualEffect (u : PotentialOutcomes) : ℝ := u.y1 - u.y0

/-- Average Treatment Effect on the Treated: `ATT = E[Y(1) - Y(0) | T = 1]`. -/
def ATT (s : BinaryStratum) : ℝ := s.eY1_T1 - s.eY0_T1

/-- Average Treatment Effect on the Untreated: `ATU = E[Y(1) - Y(0) | T = 0]`. -/
def ATU (s : BinaryStratum) : ℝ := s.eY1_T0 - s.eY0_T0

/-- Average Treatment Effect: `ATE = E[Y(1)] - E[Y(0)]`. -/
def ATE (s : BinaryStratum) : ℝ :=
  (s.p * s.eY1_T1 + (1 - s.p) * s.eY1_T0) -
  (s.p * s.eY0_T1 + (1 - s.p) * s.eY0_T0)

/-- Naive observed difference in means: `E[Y | T = 1] - E[Y | T = 0]`. -/
def naiveDiff (s : BinaryStratum) : ℝ := s.eY1_T1 - s.eY0_T0

/-- Baseline selection bias: `E[Y(0) | T = 1] - E[Y(0) | T = 0]`. -/
def selectionBias (s : BinaryStratum) : ℝ := s.eY0_T1 - s.eY0_T0

/-- Bundle all estimands for a stratum. -/
def summarize (s : BinaryStratum) : CausalSummary :=
  ⟨ATE s, ATT s, ATU s, naiveDiff s, selectionBias s⟩

/-- Ignorability (unconfoundedness): counterfactual means equal observed means. -/
def Ignorable (s : BinaryStratum) : Prop :=
  s.eY1_T0 = s.eY1_T1 ∧ s.eY0_T1 = s.eY0_T0

/-! ### Exact Algebraic Decompositions -/

/-- `ATE` is the probability-weighted average of `ATT` and `ATU`. -/
theorem ate_eq_weighted_att_atu (s : BinaryStratum) :
    ATE s = s.p * ATT s + (1 - s.p) * ATU s := by
  dsimp only [ATE, ATT, ATU]
  ring

/-- Observed difference splits cleanly into `ATT` plus baseline selection bias. -/
theorem naive_diff_eq_att_plus_bias (s : BinaryStratum) :
    naiveDiff s = ATT s + selectionBias s := by
  dsimp only [naiveDiff, ATT, selectionBias]
  ring

/-- Full decomposition of the naive difference into `ATE`, selection bias,
and treatment-effect heterogeneity `(1 - p) * (ATT - ATU)`. -/
theorem naive_diff_decomposition (s : BinaryStratum) :
    naiveDiff s = ATE s + selectionBias s + (1 - s.p) * (ATT s - ATU s) := by
  dsimp only [naiveDiff, ATE, selectionBias, ATT, ATU]
  ring

/-- When treatment effect is homogeneous (`ATT = ATU`), heterogeneity bias vanishes. -/
theorem constant_effect_bias_only (s : BinaryStratum) (hhom : ATT s = ATU s) :
    naiveDiff s = ATE s + selectionBias s := by
  rw [naive_diff_decomposition, hhom]
  ring

/-! ### Identification Under Ignorability -/

/-- Under ignorability, baseline selection bias is identically zero. -/
theorem selection_bias_zero (s : BinaryStratum) (h : Ignorable s) :
    selectionBias s = 0 := by
  dsimp only [selectionBias]
  linarith [h.2]

/-- Under ignorability, treatment effect on the treated equals that on the untreated. -/
theorem att_eq_atu_under_ignorability (s : BinaryStratum) (h : Ignorable s) :
    ATT s = ATU s := by
  dsimp only [ATT, ATU]
  rw [h.1, h.2]

/-- Under ignorability, `ATE` equals `ATT`. -/
theorem ate_eq_att_under_ignorability (s : BinaryStratum) (h : Ignorable s) :
    ATE s = ATT s := by
  rw [ate_eq_weighted_att_atu, att_eq_atu_under_ignorability s h]
  ring

/-! ### Formal Counterexamples Without Ignorability -/

/-- **False-positive confounding counterexample**: there exists a valid stratum
with true `ATE = 0` where the naive observed difference is strictly positive (`+4`). -/
theorem confounded_false_positive_counterexample :
    ∃ s : BinaryStratum, ATE s = 0 ∧ 0 < naiveDiff s := by
  let s : BinaryStratum := ⟨0.5, by norm_num, by norm_num, 9, 5, 5, 9⟩
  exact ⟨s, by dsimp only [ATE, s]; norm_num, by dsimp only [naiveDiff, s]; norm_num⟩

/-- **Sign-reversal counterexample (Simpson-type)**: there exists a valid stratum
where the true causal effect is strictly negative (`ATE = -2`) while the naive
observed difference is strictly positive (`+3`). -/
theorem sign_reversal_counterexample :
    ∃ s : BinaryStratum, ATE s < 0 ∧ 0 < naiveDiff s := by
  let s : BinaryStratum := ⟨0.5, by norm_num, by norm_num, 8, 5, 3, 10⟩
  exact ⟨s, by dsimp only [ATE, s]; norm_num, by dsimp only [naiveDiff, s]; norm_num⟩

/-! ### End-to-End Identification Theorem -/

/-- **End-to-end causal identification theorem**: under ignorability, the observed
naive difference exactly identifies `ATE`, selection bias vanishes, and `ATT = ATU`. -/
theorem ate_identified_under_ignorability_e2e (s : BinaryStratum) (h : Ignorable s) :
    naiveDiff s = ATE s ∧ selectionBias s = 0 ∧ ATT s = ATU s := by
  have hbias : selectionBias s = 0 := selection_bias_zero s h
  have hhet : ATT s = ATU s := att_eq_atu_under_ignorability s h
  have hnaive : naiveDiff s = ATE s := by
    rw [constant_effect_bias_only s hhet, hbias]
    ring
  exact ⟨hnaive, hbias, hhet⟩

#print axioms ate_identified_under_ignorability_e2e
#print axioms naive_diff_decomposition
#print axioms sign_reversal_counterexample

end CausalInference
