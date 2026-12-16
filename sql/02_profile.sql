-- Data-quality profiling on the raw table (MySQL 8.0+)

-- Row counts and patient counts
SELECT COUNT(*) AS encounters, COUNT(DISTINCT patient_nbr) AS patients FROM encounters_raw;

-- Duplicate encounter ids (expect 0)
SELECT encounter_id, COUNT(*) AS n FROM encounters_raw GROUP BY encounter_id HAVING COUNT(*) > 1;

-- Target distribution
SELECT readmitted, COUNT(*) AS n, ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 2) AS pct
FROM encounters_raw GROUP BY readmitted ORDER BY n DESC;

-- Missing ('?') counts for the columns that have them
SELECT
  SUM(race = '?')              AS race_missing,
  SUM(weight = '?')            AS weight_missing,
  SUM(payer_code = '?')        AS payer_missing,
  SUM(medical_specialty = '?') AS specialty_missing,
  SUM(diag_1 = '?')            AS diag1_missing,
  SUM(diag_2 = '?')            AS diag2_missing,
  SUM(diag_3 = '?')            AS diag3_missing
FROM encounters_raw;

-- Invalid gender values
SELECT gender, COUNT(*) AS n FROM encounters_raw GROUP BY gender;

-- Discharges that cannot lead to readmission (expired / hospice)
SELECT d.discharge_disposition_id, d.description, COUNT(*) AS n
FROM encounters_raw r
JOIN dim_discharge_disposition d ON d.discharge_disposition_id = CAST(r.discharge_disposition_id AS SIGNED)
WHERE CAST(r.discharge_disposition_id AS SIGNED) IN (11,13,14,19,20,21)
GROUP BY d.discharge_disposition_id, d.description ORDER BY n DESC;

-- Encounters per patient (repeat-patient / leakage risk)
SELECT enc_per_patient, COUNT(*) AS patients
FROM (SELECT patient_nbr, COUNT(*) AS enc_per_patient FROM encounters_raw GROUP BY patient_nbr) t
GROUP BY enc_per_patient ORDER BY enc_per_patient;

-- Near-constant medication columns
SELECT 'examide' AS col, examide AS val, COUNT(*) AS n FROM encounters_raw GROUP BY examide
UNION ALL
SELECT 'citoglipton', citoglipton, COUNT(*) FROM encounters_raw GROUP BY citoglipton;
