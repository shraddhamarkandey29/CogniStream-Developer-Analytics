from pathlib import Path
import pandas as pd

df = pd.read_csv("data/cleaned_dev_logs.csv")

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

bucket_summary = (
    df.groupby("switch_bucket", observed=False)
    .agg(
        logs=("focus_score", "count"),
        avg_focus=("focus_score", "mean"),
        avg_slack=("slack_notifications", "mean"),
        avg_distraction=("distraction_index", "mean"),
    )
    .reindex(order)
    .round(2)
)

role_risk = df.groupby("role")["burnout_risk_level"].agg(
    total="count",
    high=lambda s: (s == "High").sum(),
)
role_risk["high_pct"] = (role_risk["high"] / role_risk["total"] * 100).round(2)

out_dir = Path("dashboard/exports")
out_dir.mkdir(parents=True, exist_ok=True)
bucket_summary.reset_index().to_csv(out_dir / "page3_bucket_summary.csv", index=False)
role_risk.reset_index().to_csv(out_dir / "page3_role_burnout.csv", index=False)
print("=== Context Switch Buckets ===")
print(bucket_summary)
print("\n=== Role-wise High Burnout % ===")
print(role_risk)
print("\nSaved CSVs to dashboard/exports/")
