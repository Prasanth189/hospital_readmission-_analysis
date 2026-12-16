# Hospital Readmission Risk Analysis

Capstone project: an end-to-end data science workflow on the
[UCI Diabetes 130-US Hospitals (1999-2008)](https://archive.ics.uci.edu/dataset/296/diabetes+130-us+hospitals+for+years+1999-2008)
dataset: SQL profiling and cleaning, Python EDA, leakage-aware classification, and a Power BI dashboard.

> De-identified historical data. Results describe **associations** and model performance. They are not causal claims, a diagnosis, or clinical advice.

## Workflow
```mermaid
flowchart LR
  A[Raw CSV + ID mapping] --> B[SQL load and profile]
  B --> C[Clean view / clean_data.ipynb]
  C --> D[EDA notebook]
  C --> E[Grouped split by patient]
  E --> F[Baseline, Logistic Regression, Random Forest]
  F --> G[Metrics, calibration, subgroups]
  G --> H[Power BI export]
  D --> H
  H --> I[Dashboard + report]
```

## Project structure
```
data/raw/          original files (untouched)
data/clean/        encounters_clean.csv (generated)
sql/               01_create_tables, 02_profile, 03_clean_view, 04_analysis_queries (MySQL 8.0+)
src/               config.py (shared paths), clean_data.ipynb, train_model.ipynb
notebooks/         01_eda.ipynb, 02_modeling.ipynb
reports/           cleaning log, metrics, subgroup metrics, figures, report template
powerbi/           CSV exports + DAX_measures_and_dashboard_guide.md
models/            trained pipelines (.joblib, git-ignored)
```

## How to run
**Python only (fastest):**
```bash
./run_all.sh          # executes the notebooks in order
# or interactively: jupyter notebook   ->  src/clean_data.ipynb, then src/train_model.ipynb, then notebooks/
```
**SQL path (MySQL 8.0+):**
```bash
# first run src/clean_data.ipynb (also splits IDS_mapping.csv into powerbi/dim_*.csv)
mysql -u root -p -e "CREATE DATABASE readmission; SET GLOBAL local_infile = 1;"
# run from the project root; --local-infile=1 is needed for LOAD DATA LOCAL
mysql -u root -p --local-infile=1 readmission < sql/01_create_tables.sql
mysql -u root -p readmission < sql/02_profile.sql
mysql -u root -p readmission < sql/03_clean_view.sql
mysql -u root -p readmission < sql/04_analysis_queries.sql
```
Then build the dashboard by following `powerbi/DAX_measures_and_dashboard_guide.md`.

## Key design decisions
- **Target:** `readmit_30` = readmitted within 30 days (`<30`), ~11.4% positive.
- **Exclusions:** 2,423 encounters ending in death or hospice (cannot be readmitted) and 3 invalid-gender rows -> 99,340 encounters, 69,987 patients.
- **Leakage control:** 23% of patients have more than one encounter, so train/test are split **by `patient_nbr`** (`GroupShuffleSplit`); identifiers and the raw outcome column are never used as features; threshold is tuned on a validation split, and test is evaluated once.
- **Imbalance:** class-weighted models; evaluation with PR-AUC, precision, recall and F1, not accuracy.

## Results (held-out test set, 19,773 encounters)
| Model | ROC-AUC | PR-AUC | Precision | Recall | F1 |
|---|---|---|---|---|---|
| Baseline (majority) | 0.500 | 0.113 | 0.000 | 0.000 | 0.000 |
| Logistic Regression | 0.672 | 0.225 | 0.212 | 0.400 | 0.277 |
| Random Forest | 0.677 | 0.224 | 0.218 | 0.426 | 0.288 |

Top drivers (permutation importance): discharge disposition, number of prior inpatient visits, prior visits overall, primary diagnosis group.
Discrimination is modest, consistent with published work on this dataset, so the model suits **risk stratification** at best.
See `reports/subgroup_metrics.csv` for performance by age, gender and race (weaker for ages 80+).

## Limitations
Historical data (1999-2008), single dataset and population, observational design, uncalibrated scores (class weighting inflates probabilities), small subgroups, and no external validation.
