# CogniStream — Week 2 EDA Findings

Analysis of `data/cleaned_dev_logs.csv` (1,800 developer-day logs, 16 columns, 0 missing values, Sep 1 – Nov 30, 2026) from `notebooks/02_eda_insights.ipynb`.

## Top 5 Business Insights

1. **Deep Work Ratio is the strongest positive driver of Focus Score (+0.76 correlation):**
   Protected coding time drives productivity far more than raw hours logged (`coding_hours`: +0.47, `git_commits`: +0.39). Conversely, `meeting_hours` heavily crowds out deep work (`r = -0.83` with `deep_work_ratio`).

2. **Context switching causes a steep, measurable drop in focus (`r = -0.64`):**
   Average `focus_score` falls by **29.3 points** as daily context switches rise:
   - `1–5` switches: **81.03** avg focus (252 logs)
   - `6–10` switches: **71.51** avg focus (952 logs)
   - `11–15` switches: **63.00** avg focus (525 logs)
   - `16+` switches: **51.71** avg focus (71 logs)

3. **Meeting load, context switching, and cognitive load jointly drag focus down:**
   All three show an idetical **-0.64** correlation with `focus_score`, followed by `distraction_index` (**-0.59**) and `slack_notifications` (**-0.37**). Notably, `sleep_hours` shows near-zero linear correlation with `focus_score` (**0.00**) on its own, though it drops sharply in high-burnout days.

4. **High-burnout days exhibit nearly double the interruptions and meetings:**
   Comparing **High-Risk** (147 logs) vs. **Low-Risk** (649 logs) days:
   - `focus_score`: **56.75** vs. **74.45** (-17.70 points)
   - `context_switches`: **13.79** vs. **7.05** (~2× higher)
   - `meeting_hours`: **3.32** vs. **1.65** (~2× higher)
   - `cognitive_load_rating`: **7.63** vs. **4.18**
   - `deep_work_ratio`: **0.60** vs. **0.76**
   - `sleep_hours`: **5.84** vs. **7.38** (-1.54 hours)

5. **Role-level burnout risk is concentrated in Data Engineers, while DevOps is the steadiest:**
   - **Data Engineer** (614 logs): highest High-Risk share at **8.79%** (54 logs), avg focus **69.20**
   - **Full Stack Dev** (492 logs): **8.54%** High-Risk, highest avg `context_switches` (**9.48**) and `distraction_index` (**44.02**)
   - **Backend Dev** (403 logs): **8.44%** High-Risk, highest Low-Risk share (**39.70%**)
   - **DevOps Engineer** (291 logs): lowest High-Risk share (**5.84%**, 17 logs), highest avg focus (**71.90**) and `deep_work_ratio` (**0.74**)

## Data Quality Notes
- Dataset is clean with 0 nulls.
- Two isolated extreme values exist (`coding_hours >= 12`: 1 row; `sleep_hours == 0`: 1 row) and were retained for transparency.
