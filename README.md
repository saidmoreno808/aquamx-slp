# 🌊 AquaMX SLP — Predictive Water Intelligence for San Luis Potosí

**Hack for Humanity 2026 — Wolfram Award Submission**

[![Wolfram Language](https://img.shields.io/badge/Wolfram-Language-DD1100?logo=wolfram)](https://wolfram.com)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

## 🎯 El Problema

San Luis Potosí enfrenta una crisis hídrica silenciosa:
- **11 de 19 acuíferos** están sobreexplotados (CONAGUA 2024)
- El Acuífero 2411 (Ciudad de SLP) tiene un **déficit de -59.6 Mm³/año**
- La extracción (137.7 Mm³) supera la recarga (78.9 Mm³) en un **74%**
- Sin intervención, la ciudad podría alcanzar un nivel crítico de bombeo en **~2037** (modelo ARIMA calibrado)

## 💡 La Solución

AquaMX SLP es un sistema computacional construido en **Wolfram Language** que:
1. Integra datos hídricos de CONAGUA (SIGAGIS, REPDA, SINA)
2. Modela la evolución del nivel freático con **ARIMA + ecuaciones de balance**
3. Calcula un **índice de riesgo municipal** basado en extracción, recarga e industria
4. Genera **mapas interactivos** con GeoGraphics y GeoRegionValuePlot
5. Provee un **dashboard interactivo** donde autoridades pueden simular escenarios

## 🚀 Demo en Vivo

**Wolfram Cloud Dashboard:** [https://www.wolframcloud.com/obj/saidmoreno808/aquamx-slp-dashboard](https://www.wolframcloud.com/obj/saidmoreno808/aquamx-slp-dashboard)

### Escenarios del Dashboard

| Escenario actual (extracción base) | Escenario crisis (+55% extracción) |
|---|---|
| ![Dashboard default](assets/screenshots/dashboard_wolfram_cloud.png) | ![Escenario crisis](assets/screenshots/dashboard_escenario_crisis.png) |

| Escenario sostenible (−50% extracción) |
|---|
| ![Escenario sostenible](assets/screenshots/dashboard_escenario_sostenible.png) |

## 🛠️ Stack Tecnológico

| Componente | Tecnología |
|---|---|
| Modelado predictivo | Wolfram Language — TimeSeriesModelFit, ARIMA |
| Visualización geoespacial | Wolfram Language — GeoGraphics, GeoRegionValuePlot |
| Dashboard interactivo | Wolfram Language — Manipulate, CloudDeploy |
| Ingesta de datos | Python (requests, BeautifulSoup, pandas) |
| Fuentes de datos | CONAGUA SIGAGIS, REPDA, SINA |

## 📊 Resultados Clave

- Nivel freático actual: **~-65m** (profundidad)
- Tasa de descenso: **~-1.8m/año**
- Año estimado crisis operacional: **~2037** (modelo ARIMA, IC 95%: 2034–2040)
- Municipios en riesgo CRÍTICO: San Luis Potosí, Villa de Arista
- Municipios en riesgo ALTO: Soledad de G. Sánchez, Matehuala, Salinas de Hidalgo

## ▶️ Ejecutar el Proyecto

### Prerrequisitos
- Wolfram Engine (wolframscript) — [descargar gratis](https://www.wolfram.com/engine/)
- Python 3.9+

### Instalación y Ejecución
```bash
git clone https://github.com/saidmoreno808/aquamx-slp.git
cd aquamx-slp
pip install requests beautifulsoup4 pandas geopandas
python scripts/download_data.py
wolframscript -file wolfram/06_full_pipeline.wl
```

## 📁 Estructura del Proyecto
[Ver CLAUDE.md para descripción detallada]

## 📚 Fuentes de Datos

- CONAGUA (2024). *Actualización de la Disponibilidad Media Anual de Agua 2024.* SIGAGIS.
- CONAGUA. *Acuífero San Luis Potosí — DR_2411.* sigagis.conagua.gob.mx
- REPDA (2020). *Registro Público de Derechos de Agua.* conagua.gob.mx
- Plano Informativo SLP (2024). *Se agotan acuíferos de San Luis Potosí.*
- Plan Estatal de Desarrollo SLP 2022. Gobierno del Estado.

## 👥 Equipo

[AquaMX Team]

## 📄 Licencia

MIT License
