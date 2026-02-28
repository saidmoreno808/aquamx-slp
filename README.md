# 🌊 AquaMX SLP — Predictive Water Crisis Intelligence

**Hack for Humanity 2026 — Wolfram Award Submission**

[![Wolfram Language](https://img.shields.io/badge/Wolfram-Language-DD1100?logo=wolfram)](https://wolfram.com)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

---

## 🎯 The Problem

San Luis Potosí — a city of nearly one million people in central Mexico — is silently draining its water supply:

- **11 of 19 aquifers** in the state are over-exploited (CONAGUA 2024)
- **Aquifer 2411** (the city's primary source) has a deficit of **-59.6 Mm³/yr**
- Extraction (137.7 Mm³) exceeds recharge (78.9 Mm³) by **74%**
- Without intervention, the aquifer reaches operational crisis levels around **~2036** (ARIMA model, 95% CI: 2034–2040)

Authorities make decisions without knowing exactly **when or where** the system will collapse.
AquaMX was built to change that — starting with San Luis Potosí, scaling to all of Mexico.

---

## 💡 The Solution

AquaMX SLP is a computational system built in **Wolfram Language** that:

1. Integrates water data from CONAGUA (SIGAGIS, REPDA, SINA)
2. Models water table evolution with **ARIMA(1,1,1) + balance equations**
3. Calculates a **composite risk index** per municipality (extraction, recharge, industrial pressure)
4. Generates **interactive risk maps** using GeoGraphics and GeoRegionValuePlot
5. Provides an **interactive simulation dashboard** where authorities can model policy scenarios in real time

---

## 🚀 Live Demo

**Wolfram Cloud Dashboard:** [https://www.wolframcloud.com/obj/saidmoreno808/aquamx-slp-dashboard](https://www.wolframcloud.com/obj/saidmoreno808/aquamx-slp-dashboard)

### Dashboard Scenarios

| Current Status (base extraction) | Crisis Scenario (+55% extraction) |
|---|---|
| ![Dashboard default](assets/screenshots/dashboard_wolfram_cloud.png) | ![Crisis scenario](assets/screenshots/dashboard_escenario_crisis.png) |

| Sustainable Scenario (−50% extraction) |
|---|
| ![Sustainable scenario](assets/screenshots/dashboard_escenario_sostenible.png) |

---

## 🛠️ Tech Stack

| Component | Technology |
|---|---|
| Predictive modeling | Wolfram Language — TimeSeriesModelFit, ARIMA |
| Geospatial visualization | Wolfram Language — GeoGraphics, GeoRegionValuePlot |
| Interactive dashboard | Wolfram Language — Manipulate, CloudDeploy |
| Data ingestion | Python (requests, BeautifulSoup, pandas) |
| Data sources | CONAGUA SIGAGIS, REPDA, SINA |

---

## 📊 Key Results

| Metric | Value |
|---|---|
| Current water table depth | ~−65 m |
| Annual descent rate | −1.77 m/yr |
| Estimated operational crisis | ~2036 (95% CI: 2034–2040) |
| Annual water deficit | −59.6 Mm³/yr |
| Municipalities at CRITICAL risk | San Luis Potosí, Villa de Arista |
| Municipalities at HIGH risk | Soledad de G. Sánchez, Matehuala, Salinas de Hidalgo |

---

## 📈 Scalability

AquaMX currently models **Aquifer 2411 in San Luis Potosí**, but the framework is designed to scale nationally:

| Scope | Aquifers | Status |
|---|---|---|
| San Luis Potosí — Aquifer 2411 | 1 | ✅ Live |
| State of San Luis Potosí | 19 | 🔄 Ready to deploy |
| All of Mexico | 653 | 🎯 Same model, new data |

Mexico has **105 over-exploited aquifers** affecting millions of people.
Every one of them deserves a collapse timeline.

---

## 📁 Project Structure

```
aquamx-slp/
├── data/
│   ├── raw/                    ← raw CONAGUA downloads
│   ├── processed/              ← clean CSVs ready for Wolfram
│   └── shapefiles/             ← GIS files
├── wolfram/
│   ├── 01_data_ingestion.wl    ← import & clean data
│   ├── 02_time_series_model.wl ← ARIMA model + forecast
│   ├── 03_risk_index.wl        ← municipal risk index
│   ├── 04_geospatial_viz.wl    ← GeoGraphics maps
│   ├── 05_interactive_dashboard.wl ← Manipulate + CloudDeploy
│   └── 06_full_pipeline.wl     ← master notebook
├── scripts/
│   ├── download_data.py        ← CONAGUA/SINA scraper
│   └── preprocess_data.py      ← cleaning & normalization
├── assets/screenshots/         ← output images & video
└── docs/                       ← methodology & data sources
```

---

## ▶️ Run the Project

### Prerequisites
- Wolfram Engine (wolframscript) — [download free](https://www.wolfram.com/engine/)
- Python 3.9+

### Installation & Execution

```bash
git clone https://github.com/saidmoreno808/aquamx-slp.git
cd aquamx-slp
pip install requests beautifulsoup4 pandas geopandas
python scripts/download_data.py
wolframscript -file wolfram/06_full_pipeline.wl
```

---

## 📚 Data Sources

- CONAGUA (2024). *Actualización de la Disponibilidad Media Anual de Agua 2024.* SIGAGIS.
- CONAGUA. *Acuífero San Luis Potosí — DR_2411.* sigagis.conagua.gob.mx
- REPDA (2020). *Registro Público de Derechos de Agua.* conagua.gob.mx
- Plano Informativo SLP (2024). *Se agotan acuíferos de San Luis Potosí.*
- Plan Estatal de Desarrollo SLP 2022. Gobierno del Estado de San Luis Potosí.

---

## 👥 Team

AquaMX Team — Hack for Humanity 2026

## 📄 License

MIT License
