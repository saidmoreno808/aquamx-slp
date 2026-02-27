# 🚀 Deploy en Wolfram Cloud — AquaMX SLP

Instrucciones paso a paso para publicar el dashboard interactivo en Wolfram Cloud.

---

## Prerrequisitos

- [ ] Wolfram Engine instalado: https://www.wolfram.com/engine/
- [ ] Cuenta Wolfram (gratuita): https://account.wolfram.com/
- [ ] Datos procesados generados (`python scripts/download_data.py`)
- [ ] `wolframscript` disponible en PATH

### Verificar instalación
```bash
wolframscript -version
# Debe mostrar: Wolfram Script 1.x (Wolfram Language 13.x)
```

---

## Paso 1: Autenticar con Wolfram Cloud

Abre una sesión de `wolframscript` interactiva:

```bash
wolframscript
```

Dentro de Wolfram Language:
```wolfram
CloudConnect[]
(* Abrirá el navegador para autenticación — iniciar sesión con tu Wolfram ID *)
```

Verificar autenticación:
```wolfram
CloudAccountData["Username"]
(* Debe retornar tu nombre de usuario *)
```

---

## Paso 2: Ejecutar el Pipeline Completo

Desde la raíz del proyecto:
```bash
wolframscript -file wolfram/06_full_pipeline.wl
```

El pipeline ejecuta en orden:
1. `01_data_ingestion.wl` — carga y valida datos
2. `02_time_series_model.wl` — modelo ARIMA + gráficas
3. `03_risk_index.wl` — tabla de riesgo municipal
4. `04_geospatial_viz.wl` — mapas geoespaciales
5. `05_interactive_dashboard.wl` — deploy en Wolfram Cloud

---

## Paso 3: Verificar el Deploy

Al terminar `05_interactive_dashboard.wl`, debe aparecer:
```
═══════════════════════════════════════════════
✓ DASHBOARD PUBLICADO EN WOLFRAM CLOUD
URL: https://www.wolframcloud.com/obj/[username]/aquamx-slp-dashboard
═══════════════════════════════════════════════
```

La URL también se guarda en `docs/wolfram_cloud_url.txt`.

### Verificar acceso público
```bash
# Abre en navegador o prueba con curl:
curl -I $(cat docs/wolfram_cloud_url.txt)
# Debe retornar HTTP 200
```

---

## Paso 4: Actualizar el README

Reemplaza `[URL AQUÍ]` en `README.md`:
```bash
$url = Get-Content docs/wolfram_cloud_url.txt
(Get-Content README.md) -replace '\[URL AQUÍ\]', $url | Set-Content README.md
```

---

## Solución de Problemas

| Error | Causa | Solución |
|---|---|---|
| `CloudConnect::cred` | No autenticado | Ejecutar `CloudConnect[]` primero |
| `CloudDeploy::badauth` | Token expirado | `CloudConnect[]` de nuevo |
| `Import::noopen` | Ruta inválida | Verificar que los CSV estén en `data/processed/` |
| `TimeSeriesModelFit::series` | Serie muy corta | Verificar que el CSV tenga ≥20 filas |
| `GeoGraphics::igsz` | Sin internet | Normal offline — el mapa usará fallback |
| Dashboard vacío en browser | JavaScript deshabilitado | Habilitar JS en el navegador |

---

## Notas Adicionales

- **Permisos:** El dashboard se publica como `"Public"` — cualquier persona con el link puede acceder.
- **Persistencia:** Los CloudObjects en cuentas gratuitas son permanentes mientras la cuenta esté activa.
- **Actualización:** Para re-deployar con cambios, ejecutar `05_interactive_dashboard.wl` de nuevo.

---

*AquaMX SLP — Hack for Humanity 2026*
