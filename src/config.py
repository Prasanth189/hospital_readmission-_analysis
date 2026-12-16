"""Shared paths and constants."""
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
RAW = ROOT / "data" / "raw"
CLEAN = ROOT / "data" / "clean"
REPORTS = ROOT / "reports"
FIGS = REPORTS / "figures"
POWERBI = ROOT / "powerbi"
MODELS = ROOT / "models"

RAW_FILE = RAW / "diabetic_data.csv"
MAP_FILE = RAW / "IDS_mapping.csv"
CLEAN_FILE = CLEAN / "encounters_clean.csv"

RANDOM_STATE = 42
TARGET = "readmit_30"

# Discharge IDs: expired (11,19,20,21) or hospice (13,14). These patients cannot be readmitted.
EXCLUDE_DISCHARGE = [11, 13, 14, 19, 20, 21]

# Columns dropped: weight (~97% missing); examide/citoglipton are constant "No"
DROP_COLS = ["weight", "examide", "citoglipton"]

for d in (CLEAN, FIGS, POWERBI, MODELS):
    d.mkdir(parents=True, exist_ok=True)
