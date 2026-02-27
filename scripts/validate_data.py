"""
AquaMX SLP — Validación de Integridad de Datos
Verifica que todos los CSV procesados existen, tienen las columnas correctas
y los valores están dentro de rangos esperados.
"""

import sys
import logging
import pandas as pd
from pathlib import Path

logging.basicConfig(
    level=logging.INFO,
    format='[%(asctime)s][VALIDATE] %(levelname)s: %(message)s',
    datefmt='%H:%M:%S'
)
log = logging.getLogger(__name__)

PROJECT_ROOT = Path(__file__).parent.parent

# Definición de expectativas
EXPECTED = {
    "data/processed/acuifero_2411_series.csv": {
        "min_rows": 20,
        "columns": ["anio", "nivel_freatico_m", "recarga_mm3", "extraccion_mm3",
                    "balance_mm3", "precipitacion_mm"],
        "ranges": {
            "nivel_freatico_m": (-200, 0),
            "recarga_mm3": (0, 200),
            "extraccion_mm3": (0, 300),
        }
    },
    "data/processed/municipios_riesgo.csv": {
        "min_rows": 5,
        "columns": ["municipio", "acuifero", "extraccion_mm3", "recarga_mm3",
                    "balance_mm3", "industria_score", "poblacion_2020",
                    "lat", "lon", "riesgo_nivel"],
        "ranges": {
            "extraccion_mm3": (0, 200),
            "lat": (20, 25),
            "lon": (-104, -98),
        }
    },
    "data/processed/balance_hidrico_slp.csv": {
        "min_rows": 20,
        "columns": ["anio", "recarga_estatal_mm3", "extraccion_estatal_mm3",
                    "balance_estatal_mm3", "acuiferos_sobreexplotados"],
        "ranges": {}
    }
}


def validate_csv(rel_path: str, spec: dict) -> dict:
    """Valida un CSV contra sus especificaciones."""
    result = {"path": rel_path, "passed": True, "issues": []}
    path = PROJECT_ROOT / rel_path

    # Existe?
    if not path.exists():
        result["issues"].append(f"Archivo no encontrado: {path}")
        result["passed"] = False
        return result

    try:
        df = pd.read_csv(path)
    except Exception as e:
        result["issues"].append(f"Error al leer CSV: {e}")
        result["passed"] = False
        return result

    # Mínimo de filas
    if len(df) < spec["min_rows"]:
        result["issues"].append(
            f"Filas insuficientes: {len(df)} < {spec['min_rows']}"
        )
        result["passed"] = False

    # Columnas requeridas
    missing_cols = [c for c in spec["columns"] if c not in df.columns]
    if missing_cols:
        result["issues"].append(f"Columnas faltantes: {missing_cols}")
        result["passed"] = False

    # Rangos de valores
    for col, (lo, hi) in spec.get("ranges", {}).items():
        if col in df.columns:
            out_of_range = df[(df[col] < lo) | (df[col] > hi)]
            if not out_of_range.empty:
                result["issues"].append(
                    f"Columna '{col}': {len(out_of_range)} valores fuera de [{lo}, {hi}]"
                )

    result["rows"] = len(df)
    return result


def main():
    log.info("=" * 55)
    log.info("VALIDACIÓN DE INTEGRIDAD — AquaMX SLP")
    log.info("=" * 55)

    all_ok = True
    for rel_path, spec in EXPECTED.items():
        result = validate_csv(rel_path, spec)
        status = "✓ OK" if result["passed"] else "✗ FALLÓ"
        rows_str = f" ({result.get('rows', '?')} filas)" if result["passed"] else ""
        log.info(f"  {status} — {rel_path}{rows_str}")
        for issue in result["issues"]:
            log.warning(f"    ⚠ {issue}")
        if not result["passed"]:
            all_ok = False

    log.info("")
    if all_ok:
        log.info("✓ TODOS LOS DATOS SON VÁLIDOS — pipeline listo para Wolfram")
    else:
        log.error("✗ HAY PROBLEMAS DE INTEGRIDAD — corregir antes de continuar")
        sys.exit(1)

    log.info("=" * 55)


if __name__ == "__main__":
    main()
