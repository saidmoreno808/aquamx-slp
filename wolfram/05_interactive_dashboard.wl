(* ============================================================
   AquaMX SLP — Módulo 5: Dashboard Interactivo
   Manipulate + CloudDeploy
   ============================================================ *)

Print["[FASE 5] Construyendo dashboard interactivo..."];

(* === FUNCIÓN CORE: Simulador del Acuífero === *)
simuladorAcuifero[
  tasaExtraccionFactor_: 1.0,   (* multiplicador de la tasa actual *)
  añosProyeccion_: 20,
  recargaAdicional_: 0.0         (* Mm³/año de recarga artificial *)
] := Module[
  {
    (* Parámetros base CONAGUA 2024 *)
    extraccionBase = 137.7,  (* Mm³/año *)
    recargaBase    = 78.9,   (* Mm³/año *)
    nivelBase      = -65.0,  (* m profundidad actual *)
    nivelCritico   = -130.0, (* m límite operacional *)
    
    extraccionSim, balanceSim, años, niveles,
    añoColapsoSim, coloresBarras, plotNivel, plotBalance, tablaSummary
  },
  
  extraccionSim = extraccionBase * tasaExtraccionFactor;
  balanceSim    = recargaBase + recargaAdicional - extraccionSim;
  
  (* Simular evolución del nivel freático *)
  años   = Range[2024, 2024 + añosProyeccion];
  niveles = NestList[
    Function[n, n + (balanceSim / 50)],  (* 50 = factor de conversión Mm³ a metros *)
    nivelBase,
    añosProyeccion
  ];
  
  (* Calcular año de crisis *)
  criticoIdx = FirstPosition[niveles, _?(# <= nivelCritico &), {añosProyeccion + 1}][[1]];
  añoColapsoSim = If[criticoIdx <= añosProyeccion + 1,
    años[[criticoIdx]],
    "Sin crisis en horizonte " <> ToString[Max[años]]
  ];
  
  (* Colores de barras por nivel de riesgo *)
  coloresBarras = Table[
    Which[
      niveles[[i]] <= nivelCritico,     Red,
      niveles[[i]] <= nivelCritico * 0.75, Orange,
      True,                              RGBColor[0.2, 0.5, 0.9]
    ],
    {i, Length[niveles]}
  ];
  
  (* Plot del nivel freático *)
  plotNivel = ListLinePlot[
    Transpose[{años, niveles}],
    PlotStyle -> {Thick, Blend[{Blue, Red}, Clip[(nivelBase - Last[niveles]) / 50, {0, 1}]]},
    Filling -> Bottom,
    FillingStyle -> Opacity[0.1],
    GridLines -> {None, {nivelCritico}},
    GridLinesStyle -> Directive[Red, Dashed, Thick],
    PlotLabel -> Style[
      "Evolución del Nivel Freático (Simulación)",
      Bold, 13
    ],
    AxesLabel -> {"Año", "Profundidad (m)"},
    PlotRange -> {{2024, 2024 + añosProyeccion}, {-160, -50}},
    Epilog -> {
      Red, Dashed,
      Text[
        Style["Nivel crítico: -130m", Red, Bold, 10],
        {2024 + añosProyeccion * 0.6, nivelCritico + 4}
      ]
    },
    Background -> White,
    ImageSize -> {580, 280}
  ];
  
  (* Indicadores numéricos *)
  tablaSummary = Grid[{
    {
      Style["Extracción simulada:", Bold],
      Style[ToString[NumberForm[extraccionSim, {6, 1}]] <> " Mm³/año",
        If[extraccionSim > recargaBase, Red, Green], Bold]
    },
    {
      Style["Recarga total:", Bold],
      Style[ToString[NumberForm[recargaBase + recargaAdicional, {6, 1}]] <> " Mm³/año", Blue, Bold]
    },
    {
      Style["Balance hídrico:", Bold],
      Style[ToString[NumberForm[balanceSim, {6, 1}]] <> " Mm³/año",
        If[balanceSim < 0, Red, Green], Bold, 14]
    },
    {
      Style["Crisis operacional:", Bold],
      Style[
        If[StringQ[añoColapsoSim], añoColapsoSim, "Año " <> ToString[añoColapsoSim]],
        If[StringQ[añoColapsoSim], Green, Red], Bold, 14
      ]
    }
  },
  Frame -> All,
  Background -> {None, {GrayLevel[0.95], {White}}},
  Spacings -> {2, 1.5},
  Alignment -> {Left, Center}
  ];
  
  Column[{plotNivel, tablaSummary}, Alignment -> Center, Spacings -> 1.5]
];

(* === DASHBOARD MANIPULATE === *)
dashboard = Manipulate[
  Column[{
    (* Header *)
    Style[
      "🌊 AquaMX SLP — Simulador de Crisis Hídrica",
      Bold, 18, RGBColor[0.1, 0.3, 0.7]
    ],
    Style[
      "Acuífero 2411, San Luis Potosí — Déficit actual: -59.6 Mm³/año",
      Italic, 12, Gray
    ],
    
    Divider,
    
    (* Simulación *)
    simuladorAcuifero[tasaExtraccion, horizonte, recargaExtra],
    
    Divider,
    
    (* Footer con fuentes *)
    Style[
      "Fuentes: CONAGUA 2024, REPDA, SIGAGIS | Modelo: ARIMA + Ecuaciones de Balance",
      9, Gray
    ]
  }, Alignment -> Center, Spacings -> 1],
  
  (* Controles del usuario *)
  {{tasaExtraccion, 1.0,
    "Factor extracción\n(1.0 = situación actual)"},
    0.3, 2.0, 0.05,
    Appearance -> "Labeled"
  },
  {{horizonte, 20, "Horizonte de proyección (años)"},
    5, 30, 1,
    Appearance -> "Labeled"
  },
  {{recargaExtra, 0.0,
    "Recarga artificial añadida\n(Mm³/año)"},
    0.0, 30.0, 1.0,
    Appearance -> "Labeled"
  },
  
  (* Layout *)
  ControlPlacement -> Right,
  AppearanceElements -> {"ResetButton"},
  TrackedSymbols :> {tasaExtraccion, horizonte, recargaExtra},
  
  (* Metadata *)
  Initialization :> (
    tasaExtraccion = 1.0;
    horizonte = 20;
    recargaExtra = 0.0;
  )
];

Print["✓ Dashboard Manipulate construido"];

(* === DEPLOY EN WOLFRAM CLOUD === *)
Print["[FASE 5] Deploying a Wolfram Cloud..."];

cloudURL = CloudDeploy[
  dashboard,
  CloudObject["aquamx-slp-dashboard", Permissions -> "Public"]
];

Print[""];
Print["═══════════════════════════════════════════════"];
Print["✓ DASHBOARD PUBLICADO EN WOLFRAM CLOUD"];
Print["URL: ", cloudURL];
Print["═══════════════════════════════════════════════"];

(* Exportar URL para el README *)
Export[
  FileNameJoin[{NotebookDirectory[], "..", "docs", "wolfram_cloud_url.txt"}],
  ToString[cloudURL]
];
