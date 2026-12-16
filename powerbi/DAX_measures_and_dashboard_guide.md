# Power BI Build Guide

## 1. Import (Home > Get Data > Text/CSV)
| File | Role |
|---|---|
| `fact_encounters.csv` | Fact table, all cleaned encounters (EDA pages) |
| `fact_predictions_test.csv` | Fact table, held-out test encounters with `risk_score`, `risk_tier` |
| `dim_admission_type.csv`, `dim_discharge_disposition.csv`, `dim_admission_source.csv` | Optional lookups (descriptions are also already in the facts) |
| `model_metrics.csv`, `subgroup_metrics.csv` | Model-performance page |

Relationships: `fact_predictions_test[encounter_id]` -> `fact_encounters[encounter_id]` (one-to-one, single direction).
Sort `age` by itself (text sorts correctly: `[0-10)` ... `[90-100)`); sort `risk_tier` by a helper column Low=1, Medium=2, High=3, Very High=4.

## 2. DAX measures
```DAX
Encounters = COUNTROWS(fact_encounters)

Patients = DISTINCTCOUNT(fact_encounters[patient_nbr])

Readmits 30d = CALCULATE(COUNTROWS(fact_encounters), fact_encounters[readmit_30] = 1)

Readmission Rate 30d = DIVIDE([Readmits 30d], [Encounters])

Avg Length of Stay = AVERAGE(fact_encounters[time_in_hospital])

Avg Medications = AVERAGE(fact_encounters[num_medications])

Rate vs Overall =
VAR overall = CALCULATE([Readmission Rate 30d], ALL(fact_encounters))
RETURN [Readmission Rate 30d] - overall

-- Model page (test set) --
Test Encounters = COUNTROWS(fact_predictions_test)

Test Readmission Rate = AVERAGE(fact_predictions_test[readmit_30])

High-Risk Share =
DIVIDE(
    CALCULATE(COUNTROWS(fact_predictions_test), fact_predictions_test[risk_tier] IN {"High","Very High"}),
    [Test Encounters]
)

Rate in High+Very High =
CALCULATE(AVERAGE(fact_predictions_test[readmit_30]),
          fact_predictions_test[risk_tier] IN {"High","Very High"})

Lift (High+Very High) = DIVIDE([Rate in High+Very High], [Test Readmission Rate])

Precision (flagged) =
DIVIDE(
  CALCULATE(COUNTROWS(fact_predictions_test), fact_predictions_test[pred_high_risk]=1, fact_predictions_test[readmit_30]=1),
  CALCULATE(COUNTROWS(fact_predictions_test), fact_predictions_test[pred_high_risk]=1))

Recall (flagged) =
DIVIDE(
  CALCULATE(COUNTROWS(fact_predictions_test), fact_predictions_test[pred_high_risk]=1, fact_predictions_test[readmit_30]=1),
  CALCULATE(COUNTROWS(fact_predictions_test), fact_predictions_test[readmit_30]=1))
```

## 3. Pages
1. **Overview**: cards (Encounters, Patients, Readmission Rate 30d, Avg LOS); column chart of rate by age; donut of `readmitted`; slicers for gender, race, age.
2. **Drivers**: bar charts of rate by primary diagnosis group, discharge disposition, admission source; column chart by prior inpatient visits (capped at 4); decomposition tree on `readmit_30`.
3. **Medications and labs**: rate by insulin x change (matrix), by A1C result, avg medications by outcome.
4. **Model performance**: table from `model_metrics.csv`; clustered columns of `subgroup_metrics` AUC and recall by group; risk tier table (count, actual rate, lift); embed `roc_curves.png`, `calibration.png` as images.
5. **Notes and limitations**: text box: de-identified 1999-2008 data; associations not causation; modest AUC (~0.68); scores uncalibrated; not for clinical decisions.

## 4. Style tips
Use one accent colour for "readmitted" everywhere, show sample size (n) beside every rate, and add a reference line for the overall rate (~11.4%).
