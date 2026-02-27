# 🔬 Metodología — AquaMX SLP

Descripción técnica del modelo de predicción de crisis hídrica para el Acuífero 2411, San Luis Potosí.

---

## 1. Marco Conceptual

El sistema AquaMX SLP integra tres componentes metodológicos:

```
Datos CONAGUA        →  Python (limpieza)  →  Wolfram Language (modelo)
(SIGAGIS / REPDA)       pandas / requests     TimeSeries + ARIMA + GeoGraphics
```

---

## 2. Modelo de Series de Tiempo — ARIMA(1,1,1)

### Justificación del modelo
El nivel freático de un acuífero sobreexplotado exhibe:
- **Tendencia clara descendente** → requiere diferenciación (d=1)
- **Autocorrelación de orden 1** → AR(1) captura la inercia hídrica anual
- **Ruido climático** → MA(1) modela la variabilidad de lluvias año a año

El modelo **ARIMA(1,1,1)** es el estándar aplicado en hidrogeología predictiva para series de 20-30 años (Box-Jenkins 1970; Yeh et al., 2015).

### Ecuación de ajuste
```
Δy_t = φ₁·Δy_{t-1} + ε_t + θ₁·ε_{t-1}
```
Donde `y_t = nivel freático (m)`, `Δy_t = y_t - y_{t-1}`.

### Implementación en Wolfram Language
```wolfram
modeloNivel = TimeSeriesModelFit[tsNivel, {"ARIMA", {1, 1, 1}}];
proyeccion  = TimeSeriesForecast[modeloNivel, {15}, ConfidenceLevel -> 0.95];
```

---

## 3. Ecuación de Balance Hídrico

La ecuación fundamental del balance de un acuífero:

```
ΔS = R - E - D_nat
```

Donde:
- `ΔS` = cambio en almacenamiento (Mm³/año)
- `R` = recarga natural (78.9 Mm³/año, CONAGUA 2024)
- `E` = extracción total (137.7 Mm³/año, CONAGUA 2024)
- `D_nat` = descarga natural (flujo base a ríos, ~1 Mm³/año)

**Déficit actual:** `78.9 − 137.7 = −59.6 Mm³/año`

---

## 4. Índice de Riesgo Municipal

El índice `IR` se calcula como una suma ponderada de tres factores:

```
IR = 0.5 × (E/R)_norm + 0.3 × I_sector + 0.2 × (1 − B_norm)
```

Donde:
- `(E/R)_norm` = ratio extracción/recarga normalizado a [0, 100]
- `I_sector` = índice de densidad industrial (0-1)
- `B_norm` = balance normalizado

| Rango IR | Nivel | Color |
|---|---|---|
| 75–100 | CRÍTICO | 🔴 Rojo |
| 50–74  | ALTO | 🟠 Naranja |
| 25–49  | MODERADO | 🟡 Amarillo |
| 0–24   | BAJO | 🟢 Verde |

---

## 5. Cálculo del Año de Crisis

El "año de crisis operacional" se define como el año en que el nivel freático alcanza **-130 metros de profundidad**, límite a partir del cual el costo de bombeo supera la viabilidad económica para infraestructura municipal estándar en SLP.

```
t_crisis = t_actual + (nivel_critico − nivel_actual) / tasa_descenso
```

Con los datos actuales:
- Nivel 2024: ~-65.2 m
- Tasa descenso: ~-1.8 m/año
- **Año estimado: ~2041–2043** (intervalo de confianza 95%)

---

## 6. Limitaciones del Modelo

1. **Datos sintéticos:** La serie histórica de nivel freático es estimada. CONAGUA no publica series anuales en formato descargable.
2. **Homogeneidad espacial:** El modelo trata el acuífero como un solo compartimento. En realidad hay gradientes espaciales.
3. **Recarga variable:** El modelo asume tendencia lineal descendente en recarga. El cambio climático puede acelerar este proceso de forma no lineal.
4. **Extrapolación lineal:** ARIMA asume estacionariedad en la tendencia. Eventos extremos (sequías o lluvias atípicas) no están modelados.

---

## 7. Referencias

- Box, G.E.P. & Jenkins, G.M. (1970). *Time Series Analysis.* Holden-Day.
- CONAGUA (2024). *Actualización de la Disponibilidad Media Anual de Agua Subterránea — DR_2411.* SIGAGIS.
- Yeh, H.F. et al. (2015). *Applying the ARIMA model to forecast groundwater level fluctuations.* Environmental Earth Sciences.
- Wolfram Research (2024). *TimeSeriesModelFit.* Wolfram Language Documentation.

---

*AquaMX SLP — Hack for Humanity 2026 — Wolfram Award*
