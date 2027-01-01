from pathlib import Path
import pandas as pd
import matplotlib.pyplot as plt

df = pd.read_csv("data/cleaned_dev_logs.csv")
out_dir = Path("dashboard/exports")
out_dir.mkdir(parents=True, exist_ok=True)

def bucket_switches(x):
    if x <= 5:
        return "1-5"
    if x <= 10:
        return "6-10"
    if x <= 15:
        return "11-15"
    return "16+"

order = ["1-5", "6-10", "11-15", "16+"]
df["switch_bucket"] = df["context_switches"].apply(bucket_switches)

# 1. Context Switch Buckets vs Avg Focus Score
bucket_summary = (
    df.groupby("switch_bucket", observed=False)
    .agg(logs=("focus_score", "count"), avg_focus=("focus_score", "mean"))
    .reindex(order)
)

fig, ax1 = plt.subplots(figsize=(8, 4.5))
bars = ax1.bar(bucket_summary.index, bucket_summary["avg_focus"], color="#2563EB", alpha=0.85)
ax1.set_title("Context Switch Buckets vs. Avg Focus Score")
ax1.set_xlabel("Context Switches Bucket")
ax1.set_ylabel("Average Focus Score")
ax1.set_ylim(0, 100)
for bar, (_, row) in zip(bars, bucket_summary.iterrows()):
    ax1.text(
        bar.get_x() + bar.get_width() / 2,
        bar.get_height() + 2,
        f"{row['avg_focus']:.2f}\n(n={int(row['logs'])})",
        ha="center",
        va="bottom",
        fontsize=9,
    )
plt.tight_layout()
plt.savefig(out_dir / "01_context_switch_vs_focus.png", dpi=150)
plt.close()

# 2. Slack Notifications vs Focus Score (by Burnout Risk)
colors = {"Low": "#16A34A", "Medium": "#F59E0B", "High": "#DC2626"}
fig, ax = plt.subplots(figsize=(8, 4.5))
for level in ["Low", "Medium", "High"]:
    subset = df[df["burnout_risk_level"] == level]
    ax.scatter(subset["slack_notifications"], subset["focus_score"], alpha=0.45, s=18, label=level, color=colors[level])
ax.set_title("Slack Notifications vs. Focus Score by Burnout Risk")
ax.set_xlabel("Slack Notifications")
ax.set_ylabel("Focus Score")
ax.legend(title="Burnout Risk")
plt.tight_layout()
plt.savefig(out_dir / "02_slack_vs_focus_scatter.png", dpi=150)
plt.close()

# 3. Role-wise High Burnout Risk %
role_risk = df.groupby("role")["burnout_risk_level"].agg(
    total="count",
    high=lambda s: (s == "High").sum(),
)
role_risk["high_pct"] = (role_risk["high"] / role_risk["total"] * 100).round(2)
role_risk = role_risk.sort_values("high_pct", ascending=False)

fig, ax = plt.subplots(figsize=(8, 4.5))
bars = ax.bar(role_risk.index, role_risk["high_pct"], color="#DC2626", alpha=0.85)
ax.set_title("High Burnout Risk (%) by Role")
ax.set_xlabel("Role")
ax.set_ylabel("High Burnout Risk (%)")
ax.set_ylim(0, max(role_risk["high_pct"]) + 3)
for bar, (_, row) in zip(bars, role_risk.iterrows()):
    ax.text(
        bar.get_x() + bar.get_width() / 2,
        bar.get_height() + 0.3,
        f"{row['high_pct']:.2f}%\n({int(row['high'])}/{int(row['total'])})",
        ha="center",
        va="bottom",
        fontsize=9,
    )
plt.tight_layout()
plt.savefig(out_dir / "03_burnout_by_role.png", dpi=150)
plt.close()

print("Saved 3 charts to dashboard/exports/:")
for f in sorted(out_dir.glob("*.png")):
    print(" -", f.name)
    