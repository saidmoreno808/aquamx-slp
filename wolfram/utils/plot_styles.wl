(* ============================================================
   AquaMX SLP — Utilidades: Estilos de Gráficas
   Paleta de colores y estilos compartidos para todos los módulos
   ============================================================ *)

(* === PALETA DE COLORES === *)
AQColors = <|
  "azulPrincipal"  -> RGBColor[0.13, 0.37, 0.69],   (* Azul agua histórico *)
  "azulClaro"      -> RGBColor[0.53, 0.76, 0.91],
  "rojoRiesgo"     -> RGBColor[0.85, 0.1, 0.1],     (* Riesgo crítico *)
  "naranja"        -> RGBColor[0.95, 0.5, 0.05],    (* Riesgo alto *)
  "amarillo"       -> RGBColor[0.95, 0.85, 0.1],    (* Riesgo moderado *)
  "verde"          -> RGBColor[0.2, 0.75, 0.2],     (* Riesgo bajo *)
  "verdeFondo"     -> RGBColor[0.2, 0.8, 0.2, 0.2], (* Fill positivo *)
  "rojFondo"       -> RGBColor[0.9, 0.2, 0.2, 0.2], (* Fill negativo *)
  "grisClaro"      -> GrayLevel[0.95],
  "grisTabla"      -> GrayLevel[0.92],
  "fondo"          -> White
|>;

(* === FUNCIÓN DE COLOR POR ÍNDICE === *)
riskColorByIndex[idx_] := Which[
  idx >= 75, AQColors["rojoRiesgo"],
  idx >= 50, AQColors["naranja"],
  idx >= 25, AQColors["amarillo"],
  True,      AQColors["verde"]
];

riskColorByLevel[nivel_] := AQColors[Switch[nivel,
  "CRITICO",  "rojoRiesgo",
  "ALTO",     "naranja",
  "MODERADO", "amarillo",
  _,          "verde"
]];

(* === TEMAS Y OPCIONES COMUNES === *)
AQPlotOptions = {
  PlotTheme -> "Detailed",
  Background -> White,
  LabelStyle -> Directive[FontFamily -> "Helvetica", 11]
};

(* Estilo de línea principal *)
AQLineStyle[color_] := {Thick, color};
AQLineStyleDashed[color_] := {Thick, Dashed, color};

(* === ESTILOS DE TABLA === *)
AQTableStyle = {
  Frame -> All,
  Background -> {None, {AQColors["grisTabla"], {White, AQColors["grisClaro"]}}},
  Alignment -> {Left, Center},
  Spacings -> {2, 1.2}
};

(* === EXPORTED SIZES === *)
AQImageSizesWide  = {900, 480};
AQImageSizesMap   = {900, 600};
AQImageSizesMed   = {900, 380};
AQExportDPI       = 150;

Print["✓ plot_styles.wl cargado"];
