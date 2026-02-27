(* ============================================================
   AquaMX SLP — Módulo 2: Modelo de Series de Tiempo
   Acuífero 2411 San Luis Potosí
   ============================================================ *)

(* --- 2.1 CARGAR DATOS --- *)
Print["[FASE 2] Cargando datos del acuífero 2411..."];

rawData = Import[
  FileNameJoin[{NotebookDirectory[], "..", "data", "processed", "acuifero_2411_series.csv"}],
  "CSV",
  "HeaderLines" -> 1
];

(* Columnas: anio, nivel_freatico_m, recarga_mm3, extraccion_mm3, balance_mm3, precipitacion_mm *)
years       = rawData[[All, 1]];
nivelFr     = rawData[[All, 2]];   (* metros profundidad, valores negativos *)
recarga     = rawData[[All, 3]];
extraccion  = rawData[[All, 4]];
balance     = rawData[[All, 5]];
precipMM    = rawData[[All, 6]];

Print["✓ Datos cargados: ", Length[years], " registros (", First[years], "-", Last[years], ")"];

(* --- 2.2 CREAR SERIES DE TIEMPO --- *)
tsFecha[yr_] := DateObject[{yr, 1, 1}];

tsNivel      = TimeSeries[Transpose[{tsFecha /@ years, nivelFr}]];
tsBalance    = TimeSeries[Transpose[{tsFecha /@ years, balance}]];
tsExtraccion = TimeSeries[Transpose[{tsFecha /@ years, extraccion}]];
tsRecarga    = TimeSeries[Transpose[{tsFecha /@ years, recarga}]];

(* --- 2.3 MODELO ARIMA --- *)
Print["[FASE 2] Ajustando modelo ARIMA para nivel freático..."];

modeloNivel = TimeSeriesModelFit[tsNivel, {"ARIMA", {1, 1, 1}}];

Print["✓ Modelo ajustado. AIC: ", modeloNivel["AIC"]];
Print["  Parámetros: ", modeloNivel["ParameterTable"]];

(* --- 2.4 PROYECCIÓN A 15 AÑOS --- *)
horizon = 15;
proyeccionNivel = TimeSeriesForecast[modeloNivel, {horizon}];

(* Proyección con bandas de confianza *)
proyeccionIC = TimeSeriesForecast[modeloNivel, {horizon},
  ConfidenceLevel -> 0.95
];

(* --- 2.5 CÁLCULO DE AÑO CRÍTICO --- *)
nivelCritico = -130.0;  (* metros — límite operacional basado en infraestructura SLP *)
nivelActual  = Last[nivelFr];
tasaDescenso = (Last[nivelFr] - First[nivelFr]) / (Last[years] - First[years]);

añosCritico = (nivelCritico - nivelActual) / tasaDescenso;
añoColapso  = Last[years] + añosCritico;

Print[""];
Print["════════════════════════════════════════"];
Print["RESULTADO CLAVE — ACUÍFERO 2411 SLP"];
Print["════════════════════════════════════════"];
Print["Nivel actual (2024): ", NumberForm[nivelActual, {6, 1}], " m"];
Print["Tasa de descenso: ", NumberForm[tasaDescenso, {4, 2}], " m/año"];
Print["Nivel crítico definido: ", nivelCritico, " m"];
Print["Años hasta nivel crítico: ", NumberForm[añosCritico, {4, 1}]];
Print["Año estimado de crisis operacional: ", NumberForm[añoColapso, {6, 1}]];
Print["Déficit hídrico actual: -59.6 Mm³/año (CONAGUA 2024)"];
Print["════════════════════════════════════════"];

(* --- 2.6 VISUALIZACIÓN PRINCIPAL --- *)
colorHistorico  = RGBColor[0.2, 0.4, 0.8];
colorProyeccion = RGBColor[0.8, 0.2, 0.2];
colorIC         = RGBColor[0.8, 0.2, 0.2, 0.15];

plot1 = DateListPlot[
  {tsNivel, proyeccionNivel},
  PlotStyle -> {
    {Thick, colorHistorico},
    {Thick, Dashed, colorProyeccion}
  },
  PlotLegends -> Placed[
    LineLegend[
      {colorHistorico, colorProyeccion},
      {"Nivel freático histórico", "Proyección ARIMA (IC 95%)"},
      LegendFunction -> "Frame"
    ],
    {0.35, 0.2}
  ],
  GridLines -> {
    {DateObject[{Round[añoColapso], 1, 1}]},
    {nivelCritico}
  },
  GridLinesStyle -> Directive[Red, Dashed, Opacity[0.7]],
  Epilog -> {
    (* Anotación año crítico *)
    Red,
    Text[
      Style[
        "Crisis operacional\n" <> ToString[Round[añoColapso]],
        Bold, 11, Red
      ],
      {DateObject[{Round[añoColapso], 1, 1}], nivelCritico - 3}
    ],
    (* Línea de nivel crítico *)
    Dashed, Red, Opacity[0.5],
    InfiniteLine[{DateObject[{2010, 1, 1}], nivelCritico},
                 {DateObject[{2011, 1, 1}], nivelCritico}]
  },
  PlotLabel -> Style[
    "Nivel Freático — Acuífero 2411 San Luis Potosí\n" <>
    "Tasa de descenso: " <> ToString[NumberForm[tasaDescenso, {4, 2}]] <>
    " m/año | Déficit: -59.6 Mm³/año",
    Bold, 13
  ],
  AxesLabel -> {"Año", "Profundidad (m)"},
  ImageSize -> {900, 480},
  PlotTheme -> "Detailed",
  Background -> White
];

Export[
  FileNameJoin[{NotebookDirectory[], "..", "assets", "screenshots", "plot_nivel_freatico.png"}],
  plot1, ImageResolution -> 150
];
Print["✓ Gráfica nivel freático exportada"];

(* --- 2.7 GRÁFICA DE BALANCE HÍDRICO --- *)
plot2 = DateListPlot[
  {tsBalance},
  PlotStyle -> {{Thick, RGBColor[0.1, 0.6, 0.3]}},
  Filling -> Axis,
  FillingStyle -> {
    1 -> {{1}, {RGBColor[0.2, 0.8, 0.2, 0.2], RGBColor[0.9, 0.2, 0.2, 0.2]}}
  },
  PlotLabel -> Style["Balance Hídrico Acuífero 2411 SLP (Recarga - Extracción)", Bold, 13],
  AxesLabel -> {"Año", "Balance (Mm³/año)"},
  GridLines -> {None, {0}},
  GridLinesStyle -> {Directive[Black, Thick]},
  PlotTheme -> "Detailed",
  ImageSize -> {900, 380},
  Background -> White
];

Export[
  FileNameJoin[{NotebookDirectory[], "..", "assets", "screenshots", "plot_balance_hidrico.png"}],
  plot2, ImageResolution -> 150
];
Print["✓ Gráfica balance hídrico exportada"];

(* Retornar valores clave para uso en otros módulos *)
<|
  "nivelActual" -> nivelActual,
  "tasaDescenso" -> tasaDescenso,
  "añoColapso" -> añoColapso,
  "nivelCritico" -> nivelCritico,
  "modeloARIMA" -> modeloNivel,
  "proyeccion" -> proyeccionNivel
|>
