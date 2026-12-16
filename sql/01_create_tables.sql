-- MySQL 8.0+. Run from the project root so the relative paths below resolve, e.g.:
--   mysql --local-infile=1 -u root -p readmission < sql/01_create_tables.sql
-- (LOAD DATA LOCAL needs local_infile enabled on both server and client:
--    SET GLOBAL local_infile = 1;   and connect with --local-infile=1)
-- Everything lands as text first; typing/cleaning happens in the view (03_clean_view.sql).

DROP TABLE IF EXISTS encounters_raw;
CREATE TABLE encounters_raw (
    encounter_id VARCHAR(20), patient_nbr VARCHAR(20), race VARCHAR(50), gender VARCHAR(30),
    age VARCHAR(20), weight VARCHAR(20),
    admission_type_id VARCHAR(10), discharge_disposition_id VARCHAR(10), admission_source_id VARCHAR(10),
    time_in_hospital VARCHAR(10), payer_code VARCHAR(10), medical_specialty VARCHAR(100),
    num_lab_procedures VARCHAR(10), num_procedures VARCHAR(10), num_medications VARCHAR(10),
    number_outpatient VARCHAR(10), number_emergency VARCHAR(10), number_inpatient VARCHAR(10),
    diag_1 VARCHAR(10), diag_2 VARCHAR(10), diag_3 VARCHAR(10), number_diagnoses VARCHAR(10),
    max_glu_serum VARCHAR(10), A1Cresult VARCHAR(10),
    metformin VARCHAR(10), repaglinide VARCHAR(10), nateglinide VARCHAR(10), chlorpropamide VARCHAR(10),
    glimepiride VARCHAR(10), acetohexamide VARCHAR(10), glipizide VARCHAR(10), glyburide VARCHAR(10),
    tolbutamide VARCHAR(10), pioglitazone VARCHAR(10), rosiglitazone VARCHAR(10), acarbose VARCHAR(10),
    miglitol VARCHAR(10), troglitazone VARCHAR(10), tolazamide VARCHAR(10),
    examide VARCHAR(10), citoglipton VARCHAR(10), insulin VARCHAR(10),
    `glyburide-metformin` VARCHAR(10), `glipizide-metformin` VARCHAR(10),
    `glimepiride-pioglitazone` VARCHAR(10), `metformin-rosiglitazone` VARCHAR(10),
    `metformin-pioglitazone` VARCHAR(10),
    `change` VARCHAR(10), diabetesMed VARCHAR(10), readmitted VARCHAR(10)
);


-- Load (LOCAL = client-side file, equivalent to psql's \copy)
LOAD DATA LOCAL INFILE 'C:/Users/project file/readmission_project/data/raw/diabetic_data.csv'
INTO TABLE encounters_raw
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES; 

-- The raw CSV uses Windows (CRLF) line endings, which leaves a trailing carriage return on the last
-- column. Strip it so readmitted = '<30' matches. (Harmless if your copy uses LF endings.)
UPDATE encounters_raw SET readmitted = TRIM(TRAILING '\r' FROM readmitted);

-- Lookup tables: load from the split CSVs in powerbi/ after running `src/clean_data.ipynb`
-- (IDS_mapping.csv contains three stacked tables, which the Python script splits).
DROP TABLE IF EXISTS dim_admission_type, dim_discharge_disposition, dim_admission_source;
CREATE TABLE dim_admission_type        (admission_type_id INT PRIMARY KEY, description VARCHAR(255));
CREATE TABLE dim_discharge_disposition (discharge_disposition_id INT PRIMARY KEY, description VARCHAR(255));
CREATE TABLE dim_admission_source      (admission_source_id INT PRIMARY KEY, description VARCHAR(255));

-- Empty descriptions become NULL (PostgreSQL's CSV loader did this automatically; MySQL loads '').
LOAD DATA LOCAL INFILE 'C:/Users/project file/readmission_project/powerbi/dim_admission_type.csv'
INTO TABLE dim_admission_type
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' LINES TERMINATED BY '\n'
IGNORE 1 LINES (admission_type_id, @d) SET description = NULLIF(TRIM(TRAILING '\r' FROM TRIM(@d)), '');


LOAD DATA LOCAL INFILE 'C:/Users/project file/readmission_project/powerbi/dim_discharge_disposition.csv'
INTO TABLE dim_discharge_disposition
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' LINES TERMINATED BY '\n'
IGNORE 1 LINES (discharge_disposition_id, @d) SET description = NULLIF(TRIM(TRAILING '\r' FROM TRIM(@d)), '');


LOAD DATA LOCAL INFILE 'C:/Users/project file/readmission_project/powerbi/dim_admission_source.csv'
INTO TABLE dim_admission_source
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' LINES TERMINATED BY '\n'
IGNORE 1 LINES (admission_source_id, @d) SET description = NULLIF(TRIM(TRAILING '\r' FROM TRIM(@d)), '');
