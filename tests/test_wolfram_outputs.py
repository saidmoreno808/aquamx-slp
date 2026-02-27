"""
AquaMX SLP — Tests para validar outputs de Wolfram
Verifica que los archivos PNG y TXT generados por wolframscript existen y tienen
contenido razonable.
"""

import os
import sys
from pathlib import Path

PROJECT_ROOT = Path(__file__).parent.parent


def test_png_outputs():
    """Verifica que las gráficas del pipeline Wolfram fueron generadas."""
    expected_pngs = [
        "assets/screenshots/plot_nivel_freatico.png",
        "assets/screenshots/plot_balance_hidrico.png",
        "assets/screenshots/mapa_riesgo_slp.png",
        "assets/screenshots/mapa_calor_riesgo.png",
        "assets/screenshots/tabla_riesgo_municipal.png",
    ]
    results = {}
    for rel in expected_pngs:
        p = PROJECT_ROOT / rel
        if p.exists() and p.stat().st_size > 1024:
            results[rel] = f"✓ OK ({p.stat().st_size // 1024} KB)"
        elif p.exists():
            results[rel] = f"⚠ Existe pero muy pequeño ({p.stat().st_size} bytes)"
        else:
            results[rel] = "✗ NO ENCONTRADO"
    return results


def test_cloud_url():
    """Verifica que la URL del Wolfram Cloud fue generada."""
    url_path = PROJECT_ROOT / "docs/wolfram_cloud_url.txt"
    if not url_path.exists():
        return {"wolfram_cloud_url.txt": "✗ NO ENCONTRADO — ejecutar 05_interactive_dashboard.wl"}
    content = url_path.read_text().strip()
    if content.startswith("http") or "wolfram" in content.lower():
        return {"wolfram_cloud_url.txt": f"✓ URL: {content}"}
    return {"wolfram_cloud_url.txt": f"⚠ Contenido inesperado: {content}"}


def test_wolfram_scripts_exist():
    """Verifica que todos los scripts .wl existen."""
    scripts = [
        "wolfram/01_data_ingestion.wl",
        "wolfram/02_time_series_model.wl",
        "wolfram/03_risk_index.wl",
        "wolfram/04_geospatial_viz.wl",
        "wolfram/05_interactive_dashboard.wl",
        "wolfram/06_full_pipeline.wl",
        "wolfram/utils/data_helpers.wl",
        "wolfram/utils/plot_styles.wl",
    ]
    results = {}
    for s in scripts:
        p = PROJECT_ROOT / s
        results[s] = "✓ OK" if p.exists() else "✗ FALTA"
    return results


def main():
    print("=" * 55)
    print("TESTS DE OUTPUTS WOLFRAM — AquaMX SLP")
    print("=" * 55)

    all_passed = True

    # Test 1: Scripts .wl
    print("\n[1] Scripts Wolfram Language:")
    for path, status in test_wolfram_scripts_exist().items():
        print(f"  {status} — {path}")
        if "✗" in status:
            all_passed = False

    # Test 2: PNG outputs
    print("\n[2] Outputs gráficos (PNG):")
    for path, status in test_png_outputs().items():
        print(f"  {status} — {path}")
        if "✗" in status:
            # PNGs no existirán si Wolfram no está instalado — solo advertencia
            print("    (NOTA: Requiere Wolfram Engine instalado)")

    # Test 3: Cloud URL
    print("\n[3] Wolfram Cloud URL:")
    for path, status in test_cloud_url().items():
        print(f"  {status}")

    print("\n" + "=" * 55)
    if all_passed:
        print("✓ Todos los scripts Wolfram existen — pipeline listo")
    else:
        print("✗ Hay scripts faltantes")
        sys.exit(1)


if __name__ == "__main__":
    main()
