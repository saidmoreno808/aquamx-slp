(* ============================================================
   AquaMX SLP — Utilidades: Helpers de Datos
   Funciones reutilizables para carga y validación de CSVs
   ============================================================ *)

(* Ruta base relativa al archivo utils *)
utilsBaseDir = If[
  $InputFileName === "",
  NotebookDirectory[],
  DirectoryName @ ExpandFileName[$InputFileName]
];
projectRoot = FileNameJoin[{utilsBaseDir, ".."}];

(* ---- loadAcuiferSeries[] ----------------------------------------
   Carga el CSV de series temporales del acuífero 2411.
   Retorna una Association con todas las columnas como listas. *)
loadAcuiferSeries[] := Module[{path, data},
  path = FileNameJoin[{projectRoot, "data", "processed", "acuifero_2411_series.csv"}];
  If[!FileExistsQ[path],
    Print["✗ ERROR: No encontrado: ", path]; Return[$Failed]
  ];
  data = Import[path, "CSV", "HeaderLines" -> 1];
  <|
    "years"      -> data[[All, 1]],
    "nivelFr"    -> N @ data[[All, 2]],
    "recarga"    -> N @ data[[All, 3]],
    "extraccion" -> N @ data[[All, 4]],
    "balance"    -> N @ data[[All, 5]],
    "precip"     -> N @ data[[All, 6]]
  |>
];

(* ---- loadMunicipalRisk[] ----------------------------------------
   Carga el CSV de riesgo por municipio. *)
loadMunicipalRisk[] := Module[{path, data},
  path = FileNameJoin[{projectRoot, "data", "processed", "municipios_riesgo.csv"}];
  If[!FileExistsQ[path],
    Print["✗ ERROR: No encontrado: ", path]; Return[$Failed]
  ];
  data = Import[path, "CSV", "HeaderLines" -> 1];
  <|
    "municipios"   -> data[[All, 1]],
    "acuifero"     -> data[[All, 2]],
    "extraccion"   -> N @ data[[All, 3]],
    "recarga"      -> N @ data[[All, 4]],
    "balance"      -> N @ data[[All, 5]],
    "industria"    -> N @ data[[All, 6]],
    "poblacion"    -> data[[All, 7]],
    "lats"         -> N @ data[[All, 8]],
    "lons"         -> N @ data[[All, 9]],
    "nivelRiesgo"  -> data[[All, 10]],
    "indiceRiesgo" -> N @ data[[All, 12]]
  |>
];

(* ---- validateSeries[data] ----------------------------------------
   Valida integridad básica de los datos de series. *)
validateSeries[data_Association] := Module[{ok = True, issues = {}},
  If[Length[data["years"]] < 20,
    AppendTo[issues, "Serie temporal muy corta (< 20 puntos)"]; ok = False];
  If[!AllTrue[data["extraccion"], Positive],
    AppendTo[issues, "Hay valores de extracción nulos o negativos"]];
  If[!AllTrue[data["recarga"], Positive],
    AppendTo[issues, "Hay valores de recarga nulos o negativos"]];
  If[ok && Length[issues] == 0,
    Print["✓ Validación de datos: OK"],
    Print["⚠ Validación — problemas encontrados:"];
    Scan[Print["  - ", #] &, issues]
  ];
  ok
];

(* ---- toTimeSeries[years, values] --------------------------------
   Convierte listas de años + valores a TimeSeries. *)
toTimeSeries[yearsList_, valuesList_] :=
  TimeSeries[Transpose[{DateObject[{#, 1, 1}] & /@ yearsList, valuesList}]];

Print["✓ data_helpers.wl cargado"];
