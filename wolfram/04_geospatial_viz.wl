(* ============================================================
   AquaMX SLP — Módulo 4: Visualización Geoespacial
   GeoGraphics + GeoRegionValuePlot con fallback sin internet
   ============================================================ *)

modBaseDir4 = If[
  $InputFileName === "",
  NotebookDirectory[],
  DirectoryName @ ExpandFileName[$InputFileName]
];

Print["[FASE 4] Generando mapas geoespaciales..."];

centroSLP = GeoPosition[{22.1565, -100.9855}];

municipioData = {
  {"San Luis Potosí",       22.1565, -100.9855, 88.3, "CRITICO"},
  {"Soledad G. Sánchez",    22.1833, -100.9333, 72.1, "ALTO"},
  {"Cerro de San Pedro",    22.2167, -100.8833, 38.5, "MODERADO"},
  {"Mexquitic de Carmona",  22.2833, -101.1167, 35.2, "MODERADO"},
  {"Villa de Reyes",        22.1833, -100.9333, 44.8, "MODERADO"},
  {"Matehuala",             23.6500, -100.6333, 66.7, "ALTO"},
  {"Villa de Arista",       22.8333, -101.2833, 91.2, "CRITICO"},
  {"Salinas de Hidalgo",    22.6167, -101.7167, 58.9, "ALTO"}
};

colorPorNivel = <|
  "CRITICO"  -> RGBColor[0.85, 0.1, 0.1],
  "ALTO"     -> RGBColor[0.95, 0.5, 0.05],
  "MODERADO" -> RGBColor[0.95, 0.85, 0.1],
  "BAJO"     -> RGBColor[0.2, 0.75, 0.2]
|>;

markers = Table[
  Module[{nombre, lat, lon, idx, nivel, color},
    {nombre, lat, lon, idx, nivel} = municipioData[[i]];
    color = colorPorNivel[nivel];
    {
      color, Opacity[0.85],
      GeoDisk[GeoPosition[{lat, lon}], Quantity[idx * 300, "Meters"]],
      Tooltip[
        GeoMarker[GeoPosition[{lat, lon}]],
        Grid[{
          {Style["Municipio:", Bold], nombre},
          {Style["Riesgo:", Bold], Style[nivel, Bold, color]},
          {Style["Índice:", Bold], ToString[idx] <> "/100"},
          {Style["Acuífero:", Bold], "SLP-2411"}
        }, Alignment -> Left]
      ]
    }
  ],
  {i, Length[municipioData]}
];

(* Intentar con StreetMap, caer en None si no hay internet *)
geoBackground = Check[
  GeoStyling["StreetMap"],
  None
];

mapaPrincipal = GeoGraphics[
  {
    {Opacity[0.15], Blue,
     GeoDisk[centroSLP, Quantity[35, "Kilometers"]]},
    markers,
    Table[
      {Black,
       GeoMarker[
         GeoPosition[{municipioData[[i, 2]] + 0.05, municipioData[[i, 3]]}],
         Graphics[Text[Style[municipioData[[i, 1]], 7, Black]]]
       ]
      },
      {i, Length[municipioData]}
    ]
  },
  GeoRange -> {{21.5, 24.5}, {-102.5, -99.5}},
  GeoBackground -> geoBackground,
  GeoProjection -> "Mercator",
  PlotLabel -> Style[
    "AquaMX SLP — Índice de Riesgo Hídrico por Municipio\n" <>
    "Acuífero 2411: Déficit -59.6 Mm³/año | 8 de 19 acuíferos sobreexplotados",
    Bold, 13
  ],
  ImageSize -> {900, 600},
  Background -> White
];

Export[
  FileNameJoin[{modBaseDir4, "..", "assets", "screenshots", "mapa_riesgo_slp.png"}],
  mapaPrincipal, ImageResolution -> 150
];
Print["✓ Mapa de riesgo exportado"];

(* --- 4.2 MAPA DE CALOR --- *)
municipiosEntidades = {
  Entity["City", "SanLuisPotosi::SanLuisPotosi::Mexico"],
  Entity["City", "SoledadDeGracianoSanchez::SanLuisPotosi::Mexico"],
  Entity["City", "Matehuala::SanLuisPotosi::Mexico"],
  Entity["City", "CiudadValles::SanLuisPotosi::Mexico"],
  Entity["City", "Rioverde::SanLuisPotosi::Mexico"]
};

valores = {88.3, 72.1, 66.7, 25.0, 18.5};

mapaCalor = Check[
  GeoRegionValuePlot[
    Thread[municipiosEntidades -> valores],
    ColorFunction -> (Blend[{Green, Yellow, Orange, Red}, #] &),
    GeoBackground -> geoBackground,
    PlotLabel -> Style["Mapa de Calor — Intensidad de Riesgo Hídrico", Bold, 13],
    PlotLegends -> BarLegend[
      {(Blend[{Green, Yellow, Orange, Red}, #] &), {0, 100}},
      LegendLabel -> Style["Índice de Riesgo\n(0=Bajo, 100=Crítico)", 9]
    ],
    ImageSize -> {700, 500}
  ],
  (* Fallback: scatter plot si GeoRegionValuePlot falla *)
  ListPlot[
    Table[
      Tooltip[
        {municipioData[[i, 3]], municipioData[[i, 2]]},
        municipioData[[i, 1]]
      ],
      {i, Length[municipioData]}
    ],
    PlotLabel -> Style["Mapa de Riesgo (modo offline)", Bold, 13],
    PlotStyle -> (colorPorNivel[#] & /@ municipioData[[All, 5]]),
    ImageSize -> {700, 500}
  ]
];

Export[
  FileNameJoin[{modBaseDir4, "..", "assets", "screenshots", "mapa_calor_riesgo.png"}],
  mapaCalor, ImageResolution -> 150
];
Print["✓ Mapa de calor exportado"];
Print["[FASE 4] ✓ Mapas geoespaciales completados"];
