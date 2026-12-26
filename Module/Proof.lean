import Mathlib.Basic.Real.Basic
import Mathlib.Tactic

namespace CausalInference

/-- Binary treatment potential outcomes model (Rubin Causal Model / Neyman-Rubin)
for a single unit or stratum over `ℝ`. -/
structure PotentialOutcomes where
  y0 : ℝ          -- outcome under control (T = 0)
  y1 : ℝ          -- outcome under treatment (T = 1)

/-- Stratum probabilities and observed conditional means under binary treatment `T`. -/
structure BinaryStratum where
  p : ℝ           -- P(T = 1)
  hp_pos : 0 < p
  hp_lt : p < 1
  eY1_given_T1 : ℝ  -- E[Y | T = 1]
  eY0_given_T0 : ℝ  -- E[Y | T = 0]
  eY1_given_T0 : ℝ  -- E[Y(1) | T = 0] (unobserved counterfactual)
  eY0_given_T1 : ℝ  -- E[Y(0) | T = 1] (unobserved counterfactual)

/-- Average Treatment Effect (ATE) = E[Y(1)] - E[Y(0)]. -/
def ATE (s : BinaryStratum) : ℝ :=
  (s.p * s.eY1_given_T1 + (1 - s.p) * s.eY1_given_T0) -
  (s.p * s.eY0_given_T1 + (1 - s.p) * s.eY0_given_T0)

/-- Naive difference in observed means: E[Y | T = 1] - E[Y | T = 0]. -/
def naiveDiff (s : BinaryStratum) : ℝ :=
  s.eY1_given_T1 - s.eY0_given_T0

/-- Selection bias decomposition terms. -/
def selectionBias (s : BinaryStratum) : ℝ :=
  s.eY0_given_T1 - s.eY0_given_T0

def attMinusAtu (s : BinaryStratum) : ℝ :=
  (s.eY1_given_T1 - s.eY0_given_T1) - (s.eY1_given_T0 - s.eY0_given_T0)

/-- Fundamental decomposition: naive observed difference equals
ATE + selection bias + (1 - p) * (ATT - ATU). -/
theorem naive_diff_decomposition (s : BinaryStratum) :
    naiveDiff s = ATE s + selectionBias s + (1 - s.p) * attMinusAtu s := by
  dsimp only [naiveDiff, ATE, selectionBias, attMinusAtu]
  ring

/-- Ignorability (unconfoundedness): potential outcomes are independent of `T`. -/
def Ignorable (s : BinaryStratum) : Prop :=
  s.eY1_given_T0 = s.eY1_given_T1 ∧ s.eY0_given_T1 = s.eY0_given_T0

/-- Under ignorability, selection bias vanishes identically. -/
theorem selection_bias_zero (s : BinaryStratum) (h : Ignorable s) :
    selectionBias s = 0 := by
  dsimp only [selectionBias]
  linarith [h.2]

/-- End-to-end identification theorem: under ignorability, the naive observed
difference in means exactly identifies the true Average Treatment Effect (ATE),
and selection bias is zero. -/
theorem ate_identified_under_ignorability_e2e (s : BinaryStratum) (h : Ignorable s) :
    naiveDiff s = ATE s ∧ selectionBias s = 0 := by
  constructor
  · dsimp only [naiveDiff, ATE]
    rw [h.1, h.2]
    ring
  · exact selection_bias_zero s h

#print axioms ate_identified_under_ignorability_e2e
#print axioms naive_diff_decomposition

end CausalInference
