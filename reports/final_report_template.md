# Hospital Readmission Risk Analysis: Final Report

## 1. Problem and scope
## 2. Data (UCI Diabetes 130-US Hospitals, 1999-2008)
Source, licence, de-identification, population limits.
## 3. Cleaning decisions
See `data_cleaning_log.md`. Justify each exclusion (expired/hospice, invalid gender, dropped columns).
## 4. Exploratory findings
Cite figures in `reports/figures/`. Describe associations only.
## 5. Modeling approach
Target definition (<30 days), patient-grouped split, features, class imbalance handling, threshold selection.
## 6. Results
Insert `model_metrics.csv`, ROC/PR/calibration figures, top features, subgroup table.
## 7. Limitations and risks
Modest discrimination, uncalibrated scores, historical data, observational design, subgroup gaps.
## 8. Cautious recommendations
Analytical support for follow-up planning only; not clinical advice.
## 9. Reproducibility
Commands in README; random seed 42.
