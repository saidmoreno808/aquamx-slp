(* ============================================================
   AquaMX SLP — Módulo 3: Índice de Riesgo Municipal
   ============================================================ *)

Print["[FASE 3] Calculando índice de riesgo por municipio..."];

(* Cargar tabla de municipios *)
riskData = Import[
  FileNameJoin[{NotebookDirectory[], "..", "data", "processed", "municipios_riesgo.csv"}],
  "CSV", "HeaderLines" -> 1
];

(* Columnas: municipio, acuifero, extraccion, recarga, balance, industria_score, 
             poblacion_2020, lat, lon, riesgo_nivel, ratio_extr_recarga, indice_riesgo *)
municipios   = riskData[[All, 1]];
extraccion   = riskData[[All, 3]];
recargaM     = riskData[[All, 4]];
balances     = riskData[[All, 5]];
industria    = riskData[[All, 6]];
poblacion    = riskData[[All, 7]];
lats         = N @ riskData[[All, 8]];
lons         = N @ riskData[[All, 9]];
nivelRiesgo  = riskData[[All, 10]];
indiceRiesgo = N @ riskData[[All, 12]];

Print["✓ ", Length[municipios], " municipios cargados"];

(* Función de color por índice de riesgo *)
riskColor[idx_] := Which[
  idx >= 75, RGBColor[0.85, 0.1, 0.1],    (* Crítico: rojo *)
  idx >= 50, RGBColor[0.95, 0.5, 0.05],   (* Alto: naranja *)
  idx >= 25, RGBColor[0.95, 0.85, 0.1],   (* Moderado: amarillo *)
  True,      RGBColor[0.2, 0.75, 0.2]     (* Bajo: verde *)
];

riskLabel[nivel_] := Which[
  nivel == "CRITICO",  "🔴 CRÍTICO",
  nivel == "ALTO",     "🟠 ALTO",
  nivel == "MODERADO", "🟡 MODERADO",
  True,                "🟢 BAJO"
];

(* Tabla de riesgo formateada *)
tablaRiesgo = Grid[
  Prepend[
    Table[
      {
        municipios[[i]],
        Style[riskLabel[nivelRiesgo[[i]]], Bold, 11],
        NumberForm[indiceRiesgo[[i]], {5, 1}],
        ToString[NumberForm[extraccion[[i]], {5, 1}]] <> " Mm³",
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
  FileNameJoin[{NotebookDirectory[], "..", "assets", "screenshots", "tabla_riesgo_municipal.png"}],
  tablaRiesgo, ImageResolution -> 150
];
Print["✓ Tabla de riesgo exportada"];

(* Retornar datos para mapa *)
<|
  "municipios" -> municipios,
  "lats" -> lats,
  "lons" -> lons,
  "indiceRiesgo" -> indiceRiesgo,
  "nivelRiesgo" -> nivelRiesgo,
  "riskColor" -> riskColor
|>
