(* ============================================================
   AquaMX SLP — Pipeline Maestro
   Ejecuta todos los módulos en secuencia
   ============================================================ *)

Print["╔══════════════════════════════════════════╗"];
Print["║     AquaMX SLP — Pipeline Maestro       ║"];
Print["║   Wolfram Language — Full Execution      ║"];
Print["╚══════════════════════════════════════════╝"];
Print[""];

baseDir = DirectoryName[$InputFileName];

runModule[name_, file_] := Module[{t0, result},
  Print["\n▶ Ejecutando: ", name, " ..."];
  t0 = AbsoluteTime[];
  result = Check[
    Get[FileNameJoin[{baseDir, file}]],
    Print["  ✗ ERROR en ", name];
    $Failed
  ];
  Print["  ✓ Completado en ", NumberForm[AbsoluteTime[] - t0, {5, 2}], "s"];
  result
];

(* Secuencia de ejecución *)
r1 = runModule["Ingesta de Datos",          "01_data_ingestion.wl"];
r2 = runModule["Modelo de Series",          "02_time_series_model.wl"];
r3 = runModule["Índice de Riesgo",          "03_risk_index.wl"];
r4 = runModule["Visualización Geoespacial", "04_geospatial_viz.wl"];
r5 = runModule["Dashboard Interactivo",     "05_interactive_dashboard.wl"];

(* Reporte final *)
Print["\n╔══════════════════════════════════════════╗"];
Print["║         REPORTE DE EJECUCIÓN             ║"];
Print["╠══════════════════════════════════════════╣"];
Print["║  Módulo 1 — Datos:        ", If[r1 =!= $Failed, "✓ OK", "✗ ERROR"], "            ║"];
Print["║  Módulo 2 — Modelo:       ", If[r2 =!= $Failed, "✓ OK", "✗ ERROR"], "            ║"];
Print["║  Módulo 3 — Riesgo:       ", If[r3 =!= $Failed, "✓ OK", "✗ ERROR"], "            ║"];
Print["║  Módulo 4 — Mapas:        ", If[r4 =!= $Failed, "✓ OK", "✗ ERROR"], "            ║"];
Print["║  Módulo 5 — Dashboard:    ", If[r5 =!= $Failed, "✓ OK", "✗ ERROR"], "            ║"];
Print["╚══════════════════════════════════════════╝"];

If[!MemberQ[{r1, r2, r3, r4, r5}, $Failed],
  Print["\n🎉 Pipeline completado con éxito. Proyecto listo para submitir."],
  Print["\n⚠ Hay errores. Revisar módulos marcados con ✗."]
];
