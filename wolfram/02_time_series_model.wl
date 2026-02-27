(* ============================================================
   AquaMX SLP — Módulo 2: Modelo de Series de Tiempo
   Acuífero 2411 San Luis Potosí
   ============================================================ *)

(* Ruta robusta: funciona tanto en Notebook como con wolframscript -file *)
modBaseDir = If[
  $InputFileName === "",
  NotebookDirectory[],
  DirectoryName @ ExpandFileName[$InputFileName]
];
modAssetsDir = FileNameJoin[{modBaseDir, "..", "assets", "screenshots"}];

(* --- 2.1 CARGAR DATOS ---
   Reutiliza variables globales si ya las cargó 01_data_ingestion.wl,
   o las carga directamente si se ejecuta este módulo de forma aislada *)
Print["[FASE 2] Cargando datos del acuífero 2411..."];

If[!ValueQ[Global`years],
  rawData = Import[
    FileNameJoin[{modBaseDir, "..", "data", "processed", "acuifero_2411_series.csv"}],
    "CSV", "HeaderLines" -> 1
  ];
  years       = rawData[[All, 1]];
  nivelFr     = N @ rawData[[All, 2]];
  recarga     = N @ rawData[[All, 3]];
  extraccion  = N @ rawData[[All, 4]];
  balance     = N @ rawData[[All, 5]];
  precipMM    = N @ rawData[[All, 6]];
  Print["  (Cargados directamente — no se detectaron variables globales del módulo 1)"],
  (* else: usar variables del módulo 1 *)
  years      = Global`years;
  nivelFr    = Global`nivelFr;
  recarga    = Global`recarga;
  extraccion = Global`extraccion;
  balance    = Global`balance;
  precipMM   = Global`precipMM;
  Print["  (Reutilizando variables del Módulo 1)"]
];

Print["✓ Datos listos: ", Length[years], " registros (", First[years], "–", Last[years], ")"];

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

proyeccionIC = TimeSeriesForecast[modeloNivel, {horizon},
  ConfidenceLevel -> 0.95
];

(* --- 2.5 CÁLCULO DE AÑO CRÍTICO --- *)
nivelCritico = -130.0;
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
    Red,
    Text[
      Style[
        "Crisis operacional\n" <> ToString[Round[añoColapso]],
        Bold, 11, Red
      ],
      {DateObject[{Round[añoColapso], 1, 1}], nivelCritico - 3}
    ],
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
  FileNameJoin[{modAssetsDir, "plot_nivel_freatico.png"}],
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
  FileNameJoin[{modAssetsDir, "plot_balance_hidrico.png"}],
  plot2, ImageResolution -> 150
];
Print["✓ Gráfica balance hídrico exportada"];

<|
  "nivelActual"  -> nivelActual,
  "tasaDescenso" -> tasaDescenso,
  "añoColapso"   -> añoColapso,
  "nivelCritico" -> nivelCritico,
  "modeloARIMA"  -> modeloNivel,
  "proyeccion"   -> proyeccionNivel
|>
