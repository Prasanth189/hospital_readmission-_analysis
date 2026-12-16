-- Analysis queries on encounters_clean (MySQL 8.0+)

-- 1. Overall 30-day readmission rate
SELECT COUNT(*) AS encounters, SUM(readmit_30) AS readmits_30d,
       ROUND(100.0*AVG(readmit_30),2) AS rate_pct FROM encounters_clean;

-- 2. Rate by age group
SELECT age, COUNT(*) AS n, ROUND(100.0*AVG(readmit_30),2) AS rate_pct
FROM encounters_clean GROUP BY age ORDER BY age;

-- 3. Rate by prior inpatient visits (capped at 4+)
SELECT LEAST(number_inpatient,4) AS prior_inpatient, COUNT(*) AS n,
       ROUND(100.0*AVG(readmit_30),2) AS rate_pct
FROM encounters_clean GROUP BY LEAST(number_inpatient,4) ORDER BY prior_inpatient;

-- 4. Rate by primary diagnosis group
SELECT diag_1_group, COUNT(*) AS n, ROUND(100.0*AVG(readmit_30),2) AS rate_pct
FROM encounters_clean GROUP BY diag_1_group ORDER BY rate_pct DESC;

-- 5. Rate by discharge disposition (min 200 encounters)
SELECT discharge_disposition_desc, COUNT(*) AS n, ROUND(100.0*AVG(readmit_30),2) AS rate_pct
FROM encounters_clean GROUP BY discharge_disposition_desc HAVING COUNT(*) >= 200 ORDER BY rate_pct DESC;

-- 6. Length of stay buckets
SELECT CASE WHEN time_in_hospital <= 3 THEN '1-3' WHEN time_in_hospital <= 7 THEN '4-7' ELSE '8+' END AS los,
       COUNT(*) AS n, ROUND(100.0*AVG(readmit_30),2) AS rate_pct
FROM encounters_clean
GROUP BY CASE WHEN time_in_hospital <= 3 THEN '1-3' WHEN time_in_hospital <= 7 THEN '4-7' ELSE '8+' END
ORDER BY los;

-- 7. Insulin status and medication change
SELECT insulin, `change`, COUNT(*) AS n, ROUND(100.0*AVG(readmit_30),2) AS rate_pct
FROM encounters_clean GROUP BY insulin, `change` ORDER BY insulin, `change`;

-- 8. HbA1c testing
SELECT A1Cresult, COUNT(*) AS n, ROUND(100.0*AVG(readmit_30),2) AS rate_pct
FROM encounters_clean GROUP BY A1Cresult ORDER BY rate_pct DESC;

-- 9. First encounter per patient (useful for a one-row-per-patient modeling set)
--     join to each patient's lowest encounter_id.
CREATE OR REPLACE VIEW first_encounter_per_patient AS
SELECT e.*
FROM encounters_clean e
JOIN (SELECT patient_nbr, MIN(encounter_id) AS encounter_id
      FROM encounters_clean GROUP BY patient_nbr) f
  ON f.patient_nbr = e.patient_nbr AND f.encounter_id = e.encounter_id;

-- 10. Window function: encounter sequence within patient
SELECT patient_nbr, encounter_id, readmit_30,
       ROW_NUMBER() OVER (PARTITION BY patient_nbr ORDER BY encounter_id) AS enc_seq
FROM encounters_clean LIMIT 50;
