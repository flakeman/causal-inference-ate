import os
import json
import numpy as np
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

OUT_DIR = os.path.dirname(os.path.abspath(__file__))

def calc_metrics(p, y1_t1, y0_t0, y1_t0, y0_t1):
    ey1 = p * y1_t1 + (1 - p) * y1_t0
    ey0 = p * y0_t1 + (1 - p) * y0_t0
    ate = ey1 - ey0
    naive = y1_t1 - y0_t0
    bias = y0_t1 - y0_t0
    return ate, naive, bias

def main():
    rng = np.random.default_rng(42)

    # 3 scenarios:
    # 1. Randomized (ignorable)
    ate1, naive1, bias1 = calc_metrics(0.5, 8.0, 5.0, 8.0, 5.0)
    # 2. Confounded (selection bias makes naive look great while true ATE = 0)
    ate2, naive2, bias2 = calc_metrics(0.5, 9.0, 5.0, 5.0, 9.0)
    # 3. Simpson-style reversal (naive > 0, true ATE < 0!)
    ate3, naive3, bias3 = calc_metrics(0.5, 8.0, 5.0, 3.0, 10.0)

    # Monte Carlo: 10,000 random ignorable strata
    M = 10000
    max_err = 0.0
    for _ in range(M):
        p = float(rng.uniform(0.01, 0.99))
        y1 = float(rng.normal(0, 10))
        y0 = float(rng.normal(0, 10))
        ate, naive, bias = calc_metrics(p, y1, y0, y1, y0)
        max_err = max(max_err, abs(naive - ate), abs(bias))

    labels = ["РКИ\n(ignorable)", "Конфаундинг\n(ложный эффект)", "Разворот знака\n(naive>0, ATE<0)"]
    ates = [ate1, ate2, ate3]
    naives = [naive1, naive2, naive3]
    x = np.arange(len(labels))
    w = 0.34
    fig, ax = plt.subplots(figsize=(8.0, 4.5), dpi=150)
    ax.bar(x - w/2, ates, w, label="Истинный ATE", color="#2ca02c")
    ax.bar(x + w/2, naives, w, label="Наивная разница E[Y|T=1]−E[Y|T=0]", color="#d62728")
    ax.axhline(0, color="black", linewidth=1)
    ax.set_xticks(x)
    ax.set_xticklabels(labels)
    ax.set_ylabel("Оценка эффекта")
    ax.set_title("Истинный ATE vs наивная оценка при нарушении ignorability")
    ax.grid(True, axis="y", linestyle=":", alpha=0.5)
    ax.legend()
    plt.tight_layout()
    plt.savefig(os.path.join(OUT_DIR, "causal_bias.png"))
    plt.close(fig)

    summary = {
        "randomized": {"ATE": ate1, "naive": naive1, "bias": bias1},
        "confounded_zero_ate": {"ATE": ate2, "naive": naive2, "bias": bias2},
        "sign_reversal": {"ATE": ate3, "naive": naive3, "bias": bias3},
        "monte_carlo_ignorable": {"N": M, "max_error": max_err},
    }
    with open(os.path.join(OUT_DIR, "results.json"), "w", encoding="utf-8") as f:
        json.dump(summary, f, ensure_ascii=False, indent=2)
    print(json.dumps(summary, ensure_ascii=False, indent=2))

if __name__ == "__main__":
    main()
