"""
AquaMX SLP — Preprocesamiento y Normalización de Datos
Limpia, normaliza y genera los CSV procesados a partir de los raw.
"""

import logging
import pandas as pd
import numpy as np
from pathlib import Path

logging.basicConfig(
    level=logging.INFO,
    format='[%(asctime)s][PREPROCESS] %(levelname)s: %(message)s',
    datefmt='%H:%M:%S'
)
log = logging.getLogger(__name__)

PROJECT_ROOT = Path(__file__).parent.parent


def generate_balance_hidrico_slp() -> str:
    """
    Genera data/processed/balance_hidrico_slp.csv — resumen anual
    del balance hídrico del estado de San Luis Potosí (todos los acuíferos).
    
    SYNTHETIC_DATA — reason: CONAGUA no publica serie histórica anual 
    de balance por acuífero en CSV descargable. Datos estimados a partir 
    de publicaciones anuales DOF y Planos Informativos de Disponibilidad 2024.
    """
    log.info("[PREPROCESS] Generando balance_hidrico_slp.csv...")

    np.random.seed(43)
    years = list(range(2000, 2025))
    n = len(years)

    # SLP tiene 19 acuíferos — 11 sobreexplotados (CONAGUA 2024)
    # Balance global estatal estimado
    recarga_estatal    = [320 + np.random.normal(0, 15) - (i * 0.8) for i in range(n)]
    extraccion_estatal = [290 + np.random.normal(0, 10) + (i * 3.2) for i in range(n)]
    balance_estatal    = [r - e for r, e in zip(recarga_estatal, extraccion_estatal)]

    # Acuíferos sobreexplotados (de 19 totales)
    n_sobreexplotados = [8 + (1 if i >= 10 else 0) + (1 if i >= 18 else 0) + (1 if i >= 22 else 0)
                         for i in range(n)]

    df = pd.DataFrame({
        "anio":                years,
        "recarga_estatal_mm3": [round(r, 1) for r in recarga_estatal],
        "extraccion_estatal_mm3": [round(e, 1) for e in extraccion_estatal],
        "balance_estatal_mm3": [round(b, 1) for b in balance_estatal],
        "acuiferos_sobreexplotados": n_sobreexplotados,
        "total_acuiferos": [19] * n,
        "fuente": ["SYNTHETIC_CONAGUA_DOF_BASE"] * n
    })

    out_path = PROJECT_ROOT / "data/processed/balance_hidrico_slp.csv"
    df.to_csv(out_path, index=False, encoding="utf-8")
    log.info(f"✓ balance_hidrico_slp.csv generado: {out_path}")
    log.info(f"  Balance 2024: {balance_estatal[-1]:.1f} Mm³")
    log.info(f"  Acuíferos sobreexplotados 2024: {n_sobreexplotados[-1]}/19")
    return str(out_path)


def generate_repda_concesiones() -> str:
    """
    Genera data/raw/repda_slp_concesiones.csv — concesiones de agua significativas
    del Registro Público de Derechos de Agua para SLP.
    
    SYNTHETIC_DATA — reason: El REPDA requiere acceso autenticado y descarga
    manual desde conagua.gob.mx/repda. Los registros sintéticos replican
    los totales publicados en el Estudio Técnico Justificativo CONAGUA 2020.
    """
    log.info("[PREPROCESS] Generando repda_slp_concesiones.csv...")

    np.random.seed(44)

    sectores = {
        "Uso_publico_urbano": {"n": 45, "vol_base": 800000, "vol_std": 200000},
        "Uso_industrial":     {"n": 120, "vol_base": 300000, "vol_std": 150000},
        "Uso_agricola":       {"n": 320, "vol_base": 120000, "vol_std": 80000},
        "Uso_servicios":      {"n": 38,  "vol_base": 50000,  "vol_std": 20000},
    }

    registros = []
    for sector, params in sectores.items():
        for j in range(params["n"]):
            vol = max(1000, np.random.normal(params["vol_base"], params["vol_std"]))
            municipios_acuifero = [
                "San Luis Potosí", "Soledad de Graciano Sánchez",
                "Cerro de San Pedro", "Mexquitic de Carmona", "Villa de Reyes"
            ]
            registros.append({
                "titulo_numero":  f"SLP-{sector[:3].upper()}-{j+1:04d}",
                "tipo_uso":       sector,
                "municipio":      np.random.choice(municipios_acuifero),
                "acuifero_clave": "2411",
                "volumen_m3_anio": round(vol, 0),
                "vigencia_años":   np.random.choice([5, 10, 15, 20, 25]),
                "fuente": "SYNTHETIC_REPDA_2020_BASE"
            })

    df = pd.DataFrame(registros)
    out_path = PROJECT_ROOT / "data/raw/repda_slp_concesiones.csv"
    df.to_csv(out_path, index=False, encoding="utf-8")
    log.info(f"✓ repda_slp_concesiones.csv generado: {out_path} ({len(df)} registros)")
    return str(out_path)


def generate_clima_historico() -> str:
    """
    Genera data/raw/clima_slp_historico.csv — precipitación y temperatura mensual.
    
    SYNTHETIC_DATA — reason: CLICOM (SMN) requiere acceso interactivo.
    Los valores replican el patrón climático de SLP:
    promedio anual ~400mm, concentrado en junio-septiembre.
    """
    log.info("[PREPROCESS] Generando clima_slp_historico.csv...")

    np.random.seed(45)
    registros = []
    precip_mensual_base = [5, 5, 8, 12, 20, 60, 90, 85, 45, 30, 10, 8]  # mm por mes típico SLP

    for year in range(2000, 2025):
        for mes in range(1, 13):
            precipBase = precip_mensual_base[mes - 1]
            precip = max(0, precipBase + np.random.normal(0, precipBase * 0.3) - ((year - 2000) * 0.05))
            temp_base = [12, 14, 17, 20, 23, 22, 21, 21, 20, 18, 14, 12][mes - 1]
            temp = temp_base + np.random.normal(0, 1.5) + ((year - 2000) * 0.04)
            registros.append({
                "anio": year,
                "mes": mes,
                "precipitacion_mm": round(precip, 1),
                "temperatura_media_c": round(temp, 1),
                "estacion": "SLP-00014-SMN",
                "fuente": "SYNTHETIC_CLICOM_SMN_BASE"
            })

    df = pd.DataFrame(registros)
    out_path = PROJECT_ROOT / "data/raw/clima_slp_historico.csv"
    df.to_csv(out_path, index=False, encoding="utf-8")
    log.info(f"✓ clima_slp_historico.csv generado: {out_path} ({len(df)} registros)")
    return str(out_path)


def normalize_series_csv() -> str:
    """Normaliza y valida acuifero_2411_series.csv si ya existe."""
    path = PROJECT_ROOT / "data/processed/acuifero_2411_series.csv"
    if not path.exists():
        log.warning("No existe acuifero_2411_series.csv — ejecutar download_data.py primero")
        return ""
    df = pd.read_csv(path)
    # Asegurar tipos correctos
    df["anio"] = df["anio"].astype(int)
    numeric_cols = ["nivel_freatico_m", "recarga_mm3", "extraccion_mm3",
                    "balance_mm3", "precipitacion_mm"]
    for col in numeric_cols:
        df[col] = pd.to_numeric(df[col], errors="coerce")
    df.dropna(subset=numeric_cols, inplace=True)
    df.to_csv(path, index=False, encoding="utf-8")
    log.info(f"✓ acuifero_2411_series.csv normalizado: {len(df)} registros")
    return str(path)


def main():
    log.info("=" * 55)
    log.info("PREPROCESS — AquaMX SLP")
    log.info("=" * 55)

    results = {}
    results["balance_hidrico"]      = bool(generate_balance_hidrico_slp())
    results["repda_concesiones"]    = bool(generate_repda_concesiones())
    results["clima_historico"]      = bool(generate_clima_historico())
    results["normalize_series"]     = bool(normalize_series_csv())

    log.info("\n" + "=" * 55)
    log.info("REPORTE PREPROCESS:")
    for key, status in results.items():
        log.info(f"  {'✓' if status else '✗'} {key}: {'OK' if status else 'FALLÓ'}")
    ok = sum(results.values())
    log.info(f"Éxito: {ok}/{len(results)}")
    log.info("=" * 55)


if __name__ == "__main__":
    main()
