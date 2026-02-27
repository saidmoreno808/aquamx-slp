# Guión: AquaMX SLP — Video Demo (4 min)

## 0:00-0:45 — EL PROBLEMA (pantalla: mapa México + datos CONAGUA)
"San Luis Potosí tiene 19 acuíferos. 11 están sobreexplotados.
El acuífero que alimenta la ciudad capital —el Acuífero 2411—
tiene un déficit de 59.6 millones de metros cúbicos al año.
Estamos extrayendo 74% más agua de la que la naturaleza repone.
Sin una herramienta que modele CUÁNDO y DÓNDE colapsará el sistema,
las autoridades están tomando decisiones a ciegas."

## 0:45-1:45 — EL MODELO (pantalla: notebook Wolfram)
"Construimos AquaMX SLP en Wolfram Language.
Con 15 líneas de código, tomamos 25 años de datos de CONAGUA,
aplicamos un modelo ARIMA, y obtenemos esta proyección:
[MOSTRAR GRÁFICA nivel freático + línea roja de crisis]
El modelo dice que a la tasa actual de extracción,
la Ciudad de San Luis Potosí alcanzará el nivel crítico de bombeo
en el año 2042. Ese número no es catastrofismo. Es matemática."

## 1:45-2:45 — EL DASHBOARD (pantalla: Wolfram Cloud URL)
"Pero el poder real está aquí — en este dashboard interactivo,
publicado en Wolfram Cloud, accesible desde cualquier navegador.
[MOVER SLIDER: incrementar extracción]
Si la industria aumenta extracción un 20%... la crisis llega 8 años antes.
[MOVER SLIDER: añadir recarga artificial]
Si implementamos recarga artificial de 15 Mm³/año...
ganamos 12 años adicionales.
Esto es lo que necesita un tomador de decisiones: ver el futuro
antes de que ocurra."

## 2:45-3:30 — EL MAPA (pantalla: GeoGraphics + GeoRegionValuePlot)
"El tercer componente es el mapa de riesgo municipal.
[MOSTRAR mapa con círculos de colores]
Rojo crítico: Ciudad de SLP y Villa de Arista.
Naranja alto: Soledad, Matehuala, Salinas de Hidalgo.
Wolfram Language integra GIS, datos CONAGUA y modelado matemático
en un solo ambiente computacional. Eso no se puede replicar
en una semana con ningún otro stack."

## 3:30-4:00 — ESCALABILIDAD Y CIERRE
"Este modelo funciona para San Luis Potosí.
El mismo código —con datos diferentes— aplica a los 653 acuíferos de México.
Las fuentes son públicas. El código tiene 300 líneas.
Wolfram Language hace posible que un equipo pequeño
construya ciencia hídrica seria en 48 horas.
AquaMX SLP: porque el agua no espera."
