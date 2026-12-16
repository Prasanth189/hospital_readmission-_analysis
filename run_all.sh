#!/usr/bin/env bash
# Reproduce everything by executing the notebooks in order (outputs are saved into each notebook).
set -e
pip install -r requirements.txt
RUN="python -m jupyter nbconvert --to notebook --execute --inplace --ExecutePreprocessor.timeout=1800"
$RUN src/clean_data.ipynb        # cleaning -> data/clean, reports/data_cleaning_log.md, powerbi/dim_*.csv
$RUN src/train_model.ipynb       # modeling -> reports/, powerbi/, models/
$RUN notebooks/01_eda.ipynb
$RUN notebooks/02_modeling.ipynb
echo "Done. Outputs: reports/, powerbi/, notebooks/"
