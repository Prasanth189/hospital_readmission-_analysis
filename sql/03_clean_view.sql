-- Cleaning rules (mirror of src/clean_data.ipynb). Documented in reports/data_cleaning_log.md.
-- MySQL 8.0+ (uses a CTE inside the view).
DROP VIEW IF EXISTS encounters_clean;
CREATE VIEW encounters_clean AS
WITH base AS (
  SELECT
    CAST(encounter_id AS SIGNED) AS encounter_id,
    CAST(patient_nbr  AS SIGNED) AS patient_nbr,
    COALESCE(NULLIF(race,'?'),'Unknown') AS race,
    gender, age,
    -- age is like '[70-80)': take the lower bound and add 5 for the bin midpoint
    CAST(SUBSTRING_INDEX(SUBSTRING(age, 2), '-', 1) AS SIGNED) + 5 AS age_mid,
    CAST(admission_type_id        AS SIGNED) AS admission_type_id,
    CAST(discharge_disposition_id AS SIGNED) AS discharge_disposition_id,
    CAST(admission_source_id      AS SIGNED) AS admission_source_id,
    CAST(time_in_hospital AS SIGNED) AS time_in_hospital,
    COALESCE(NULLIF(payer_code,'?'),'Unknown')        AS payer_code,
    COALESCE(NULLIF(medical_specialty,'?'),'Unknown') AS medical_specialty,
    CAST(num_lab_procedures AS SIGNED) AS num_lab_procedures,
    CAST(num_procedures     AS SIGNED) AS num_procedures,
    CAST(num_medications    AS SIGNED) AS num_medications,
    CAST(number_outpatient  AS SIGNED) AS number_outpatient,
    CAST(number_emergency   AS SIGNED) AS number_emergency,
    CAST(number_inpatient   AS SIGNED) AS number_inpatient,
    CAST(number_diagnoses   AS SIGNED) AS number_diagnoses,
    NULLIF(diag_1,'?') AS diag_1, NULLIF(diag_2,'?') AS diag_2, NULLIF(diag_3,'?') AS diag_3,
    -- numeric form of diag_1; NULL for missing or V/E codes (CASE below handles those first)
    CASE WHEN diag_1 = '?' OR diag_1 REGEXP '^[VvEe]' THEN NULL
         ELSE CAST(diag_1 AS DECIMAL(8,2)) END AS diag_1_num,
    max_glu_serum, A1Cresult, metformin, insulin, `change`, diabetesMed, readmitted
  FROM encounters_raw
  WHERE gender IN ('Male','Female')
    AND CAST(discharge_disposition_id AS SIGNED) NOT IN (11,13,14,19,20,21)   -- expired / hospice
)
SELECT b.encounter_id, b.patient_nbr, b.race, b.gender, b.age, b.age_mid,
  b.admission_type_id, b.discharge_disposition_id, b.admission_source_id,
  b.time_in_hospital, b.payer_code, b.medical_specialty,
  b.num_lab_procedures, b.num_procedures, b.num_medications,
  b.number_outpatient, b.number_emergency, b.number_inpatient, b.number_diagnoses,
  b.diag_1, b.diag_2, b.diag_3,
  b.max_glu_serum, b.A1Cresult, b.metformin, b.insulin, b.`change`, b.diabetesMed, b.readmitted,
  CASE WHEN atp.description IS NULL OR atp.description IN ('NULL','Not Available','Not Mapped') THEN 'Unknown' ELSE atp.description END AS admission_type_desc,
  CASE WHEN dd.description IS NULL OR dd.description IN ('NULL','Not Mapped','Unknown/Invalid') THEN 'Unknown' ELSE dd.description END AS discharge_disposition_desc,
  CASE WHEN s.description IS NULL OR TRIM(s.description) IN ('NULL','Not Available','Not Mapped','Unknown/Invalid')
       THEN 'Unknown' ELSE TRIM(s.description) END AS admission_source_desc,
  CASE
    WHEN b.diag_1 IS NULL THEN 'Unknown'
    WHEN b.diag_1 REGEXP '^[VvEe]' THEN 'Other'
    WHEN b.diag_1 LIKE '250%' THEN 'Diabetes'
    WHEN (b.diag_1_num >= 390 AND b.diag_1_num < 460) OR b.diag_1_num BETWEEN 785 AND 785.99 THEN 'Circulatory'
    WHEN (b.diag_1_num >= 460 AND b.diag_1_num < 520) OR b.diag_1_num BETWEEN 786 AND 786.99 THEN 'Respiratory'
    WHEN (b.diag_1_num >= 520 AND b.diag_1_num < 580) OR b.diag_1_num BETWEEN 787 AND 787.99 THEN 'Digestive'
    WHEN (b.diag_1_num >= 580 AND b.diag_1_num < 630) OR b.diag_1_num BETWEEN 788 AND 788.99 THEN 'Genitourinary'
    WHEN b.diag_1_num >= 800 AND b.diag_1_num < 1000 THEN 'Injury'
    WHEN b.diag_1_num >= 710 AND b.diag_1_num < 740 THEN 'Musculoskeletal'
    WHEN b.diag_1_num >= 140 AND b.diag_1_num < 240 THEN 'Neoplasms'
    ELSE 'Other'
  END AS diag_1_group,
  (b.number_outpatient + b.number_emergency + b.number_inpatient) AS prior_visits,
  CAST(b.readmitted = '<30' AS SIGNED) AS readmit_30
FROM base b
LEFT JOIN dim_admission_type        atp ON atp.admission_type_id = b.admission_type_id
LEFT JOIN dim_discharge_disposition dd  ON dd.discharge_disposition_id = b.discharge_disposition_id
LEFT JOIN dim_admission_source      s   ON s.admission_source_id = b.admission_source_id;
