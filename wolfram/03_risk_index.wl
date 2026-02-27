(* ============================================================
   AquaMX SLP — Módulo 3: Índice de Riesgo Municipal
   ============================================================ *)

modBaseDir3 = If[
  $InputFileName === "",
  NotebookDirectory[],
  DirectoryName @ ExpandFileName[$InputFileName]
];

Print["[FASE 3] Calculando índice de riesgo por municipio..."];

(* Cargar tabla — desde globales o directamente *)
If[!ValueQ[Global`rMunicipios],
  riskData = Import[
    FileNameJoin[{modBaseDir3, "..", "data", "processed", "municipios_riesgo.csv"}],
    "CSV", "HeaderLines" -> 1
  ];
  municipios   = riskData[[All, 1]];
  extraccionR  = N @ riskData[[All, 3]];
  recargaM     = N @ riskData[[All, 4]];
  balances     = N @ riskData[[All, 5]];
  industria    = N @ riskData[[All, 6]];
  poblacion    = riskData[[All, 7]];
  lats         = N @ riskData[[All, 8]];
  lons         = N @ riskData[[All, 9]];
  nivelRiesgo  = riskData[[All, 10]];
  indiceRiesgo = N @ riskData[[All, 12]];,
  municipios   = Global`rMunicipios;
  extraccionR  = Global`rExtraccion;
  recargaM     = Global`rRecarga;
  balances     = Global`rBalance;
  industria    = Global`rIndustria;
  poblacion    = Global`rPoblacion;
  lats         = Global`rLats;
  lons         = Global`rLons;
  nivelRiesgo  = Global`rNivelRiesgo;
  indiceRiesgo = Global`rIndiceRiesgo;
];

Print["✓ ", Length[municipios], " municipios cargados"];

riskColor[idx_] := Which[
  idx >= 75, RGBColor[0.85, 0.1, 0.1],
  idx >= 50, RGBColor[0.95, 0.5, 0.05],
  idx >= 25, RGBColor[0.95, 0.85, 0.1],
  True,      RGBColor[0.2, 0.75, 0.2]
];

riskLabel[nivel_] := Which[
  nivel == "CRITICO",  "🔴 CRÍTICO",
  nivel == "ALTO",     "🟠 ALTO",
  nivel == "MODERADO", "🟡 MODERADO",
  True,                "🟢 BAJO"
];

tablaRiesgo = Grid[
  Prepend[
    Table[
      {
        municipios[[i]],
        Style[riskLabel[nivelRiesgo[[i]]], Bold, 11],
        NumberForm[indiceRiesgo[[i]], {5, 1}],
        ToString[NumberForm[extraccionR[[i]], {5, 1}]] <> " Mm³",
        ToString[NumberForm[recargaM[[i]], {5, 1}]] <> " Mm³",
        Style[
          ToString[NumberForm[balances[[i]], {6, 1}]] <> " Mm³",
          If[balances[[i]] < 0, Red, Darker[Green]]
        ]
      },
      {i, Length[municipios]}
    ],
    {
      Style["Municipio", Bold], Style["Riesgo", Bold],
      Style["Índice", Bold], Style["Extracción", Bold],
      Style["Recarga", Bold], Style["Balance", Bold]
    }
  ],
  Frame -> All,
  Background -> {None, {GrayLevel[0.92], {White, GrayLevel[0.97]}}},
  Alignment -> {Left, Center},
  Spacings -> {2, 1.2}
];

Print[tablaRiesgo];

Export[
  FileNameJoin[{modBaseDir3, "..", "assets", "screenshots", "tabla_riesgo_municipal.png"}],
  tablaRiesgo, ImageResolution -> 150
];
Print["✓ Tabla de riesgo exportada"];

<|
  "municipios"  -> municipios,
  "lats"        -> lats,
  "lons"        -> lons,
  "indiceRiesgo"-> indiceRiesgo,
  "nivelRiesgo" -> nivelRiesgo,
  "riskColor"   -> riskColor
|>
