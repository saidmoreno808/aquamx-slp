"""
Pruebas de integridad de datos
"""
import os
import sys
from pathlib import Path

def test_data():
    project_root = Path(__file__).parent.parent
    assert (project_root / "data/processed/acuifero_2411_series.csv").exists(), "Falta acuifero_2411_series.csv"
    assert (project_root / "data/processed/municipios_riesgo.csv").exists(), "Falta municipios_riesgo.csv"
    print("✓ Pruebas de integridad de datos pasadas.")

if __name__ == "__main__":
    test_data()
