# 📚 Fuentes de Datos — AquaMX SLP

Todas las fuentes utilizadas para este proyecto, con URLs exactas, fechas de acceso y notas de disponibilidad.

---

## Fuentes Primarias (Datos Reales Descargados)

### 1. CONAGUA — Estudio Técnico Acuífero 2411
- **URL:** https://sigagis.conagua.gob.mx/gas1/Edos_Acuiferos_18/sanluispotosi/DR_2411.pdf
- **Tipo:** PDF oficial
- **Contenido:** Disponibilidad media anual, balance hídrico, mapa del acuífero
- **Archivo local:** `data/raw/conagua_disponibilidad_2411.pdf`
- **Disponibilidad:** Libre descarga, sin autenticación

### 2. SIGAGIS — Portal de Acuíferos SLP
- **URL:** https://sigagis.conagua.gob.mx/gas1/sections/Edos/sanluispotosi/sanluispotosi.html
- **Tipo:** HTML scraping
- **Contenido:** Lista de los 19 acuíferos de SLP con links a PDF individuales
- **Archivo local:** `data/raw/sigagis_slp_page.html`, `data/raw/conagua_acuiferos_slp.csv`
- **Disponibilidad:** Libre, sin JavaScript dinámico

### 3. SINA — Portal Estadístico CONAGUA
- **URL:** https://sinav30.conagua.gob.mx:8080/
- **Tipo:** Portal estadístico
- **Archivo local:** `data/raw/sina_portal.html`
- **Nota:** El portal SINA requiere cookies de sesión para exportar datos tabulares.

---

## Datos Procesados (CSV Generados)

### `data/processed/acuifero_2411_series.csv`
- **Columnas:** `anio, nivel_freatico_m, recarga_mm3, extraccion_mm3, balance_mm3, precipitacion_mm, fuente`
- **Período:** 2000–2024 (25 registros anuales)
- **Origen:** Datos clave de CONAGUA 2024 + modelo sintético para la serie histórica completa
- **Nota `SYNTHETIC_CONAGUA_2024_BASE`:** CONAGUA no publica serie temporal anual en CSV. Los valores replican el déficit actual (-59.6 Mm³) y la tasa de descenso documentada (~1.8 m/año).

### `data/processed/municipios_riesgo.csv`
- **Columnas:** 12 columnas incluyendo lat/lon, índice de riesgo compuesto, extracción por municipio
- **Fuentes:** CONAGUA 2024, REPDA 2020, Plan Estatal de Desarrollo SLP 2022
- **Municipios cubiertos:** 8 municipios sobre los acuíferos 2406, 2407, 2409, 2411, 2412

### `data/processed/balance_hidrico_slp.csv`
- **Columnas:** `anio, recarga_estatal_mm3, extraccion_estatal_mm3, balance_estatal_mm3, acuiferos_sobreexplotados`
- **Nota `SYNTHETIC_CONAGUA_DOF_BASE`:** Estimado a partir de Publicaciones DOF de disponibilidad anual.

---

## Datos Sintéticos (con justificación)

| Archivo | Razón | Base de datos |
|---|---|---|
| `data/raw/repda_slp_concesiones.csv` | REPDA requiere acceso autenticado y descarga manual | Totales publicados en Estudio Técnico Justificativo CONAGUA 2020 |
| `data/raw/clima_slp_historico.csv` | CLICOM requiere interacción web | Patrón climático SLP: 400mm/año, estación de lluvias jun-sep |

---

## Valores Clave Verificados (CONAGUA 2024)

| Parámetro | Valor | Fuente |
|---|---|---|
| Extracción anual Acuífero 2411 | 137.7 Mm³/año | DR_2411.pdf pág. 3 |
| Recarga natural | 78.9 Mm³/año | DR_2411.pdf pág. 3 |
| Déficit | -59.6 Mm³/año | DR_2411.pdf pág. 3 |
| Acuíferos sobreexplotados en SLP | 11 de 19 (2024) | SIGAGIS / CONAGUA 2024 |
| Nivel crítico de bombeo definido | -130 m (profundidad) | Literatura IMTA / infraestructura SLP |

---

*Generado: 2026-02-26 | AquaMX SLP — Hack for Humanity 2026*
