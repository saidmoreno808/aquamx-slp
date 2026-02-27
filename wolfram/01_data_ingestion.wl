(* ============================================================
   AquaMX SLP — Módulo 1: Ingesta y Normalización de Datos
   Carga los CSV procesados y define variables globales para
   los módulos posteriores del pipeline.
   ============================================================ *)

Print["╔══════════════════════════════════════════╗"];
Print["║  AquaMX SLP — Módulo 1: Ingesta Datos   ║"];
Print["╚══════════════════════════════════════════╝"];

(* Usar $InputFileName para compatibilidad con wolframscript -file *)
baseDir = If[
  $InputFileName === "",
  NotebookDirectory[],
  DirectoryName @ ExpandFileName[$InputFileName]
];
dataDir = FileNameJoin[{baseDir, "..", "data", "processed"}];

Print["[FASE 1] Directorio base: ", baseDir];
Print["[FASE 1] Directorio de datos: ", dataDir];

(* --- 1.1 CARGAR SERIES TEMPORALES --- *)
seriesPath = FileNameJoin[{dataDir, "acuifero_2411_series.csv"}];
If[!FileExistsQ[seriesPath],
  Print["✗ ERROR: No se encontró ", seriesPath];
  Abort[],
  Print["✓ Cargando: ", seriesPath]
];

rawSeries = Import[seriesPath, "CSV", "HeaderLines" -> 1];

(* Columnas: anio, nivel_freatico_m, recarga_mm3, extraccion_mm3, balance_mm3, precipitacion_mm, fuente *)
Global`years        = rawSeries[[All, 1]];
Global`nivelFr      = N @ rawSeries[[All, 2]];
Global`recarga      = N @ rawSeries[[All, 3]];
Global`extraccion   = N @ rawSeries[[All, 4]];
Global`balance      = N @ rawSeries[[All, 5]];
Global`precipMM     = N @ rawSeries[[All, 6]];

Print["✓ Series temporales cargadas: ", Length[Global`years], " registros (",
      First[Global`years], "–", Last[Global`years], ")"];

(* --- 1.2 CARGAR TABLA DE RIESGO MUNICIPAL --- *)
riskPath = FileNameJoin[{dataDir, "municipios_riesgo.csv"}];
If[!FileExistsQ[riskPath],
  Print["✗ ERROR: No se encontró ", riskPath];
  Abort[],
  Print["✓ Cargando: ", riskPath]
];

rawRisk = Import[riskPath, "CSV", "HeaderLines" -> 1];

(* Columnas: municipio, acuifero, extraccion_mm3, recarga_mm3, balance_mm3,
             industria_score, poblacion_2020, lat, lon, riesgo_nivel,
             ratio_extr_recarga, indice_riesgo *)
Global`rMunicipios    = rawRisk[[All, 1]];
Global`rExtraccion    = N @ rawRisk[[All, 3]];
Global`rRecarga       = N @ rawRisk[[All, 4]];
Global`rBalance       = N @ rawRisk[[All, 5]];
Global`rIndustria     = N @ rawRisk[[All, 6]];
Global`rPoblacion     = rawRisk[[All, 7]];
Global`rLats          = N @ rawRisk[[All, 8]];
Global`rLons          = N @ rawRisk[[All, 9]];
Global`rNivelRiesgo   = rawRisk[[All, 10]];
Global`rIndiceRiesgo  = N @ rawRisk[[All, 12]];

Print["✓ Tabla de riesgo municipal cargada: ", Length[Global`rMunicipios], " municipios"];

(* --- 1.3 VALIDAR PARÁMETROS CLAVE CONAGUA 2024 --- *)
Global`acuiferoID        = "2411";
Global`deficitReal       = -59.6;  (* Mm³/año *)
Global`extraccionReal    = 137.7;  (* Mm³/año *)
Global`recargaReal       = 78.9;   (* Mm³/año *)
Global`nivelCriticoRef   = -130.0; (* m — límite operacional *)

Print[""];
Print["═══════════════════════════════════════════════════"];
Print["  Parámetros CONAGUA 2024 — Acuífero ", Global`acuiferoID];
Print["  Extracción:   ", Global`extraccionReal, " Mm³/año"];
Print["  Recarga:      ", Global`recargaReal, " Mm³/año"];
Print["  Déficit:      ", Global`deficitReal, " Mm³/año"];
Print["═══════════════════════════════════════════════════"];
Print["[FASE 1] ✓ Ingesta de datos completada"];

(* Retornar resumen *)
<|
  "registros"     -> Length[Global`years],
  "municipios"    -> Length[Global`rMunicipios],
  "anio_inicio"   -> First[Global`years],
  "anio_fin"      -> Last[Global`years],
  "deficit_real"  -> Global`deficitReal
|>
