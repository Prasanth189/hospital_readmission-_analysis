# Data Cleaning Log

| Step | Rows / Value | Notes |
|---|---|---|
| Raw rows loaded | 101,766 |  |
| Distinct patients (raw) | 71,518 |  |
| Remove duplicate encounter_id | 101,766 | removed 0 |
| Remove expired/hospice discharges | 99,343 | removed 2423 |
| Remove invalid gender | 99,340 | removed 3 |
| Drop columns | 99,340 | weight, examide, citoglipton |
| Final rows | 99,340 |  |
| Distinct patients (final) | 69,987 |  |
| Positive rate (<30 days) | 11.39% | target = readmitted == '<30' |
