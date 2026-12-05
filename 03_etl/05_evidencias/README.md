# Evidencias de la Actividad 3

Ejecuciones reales contra Supabase con Pentaho 9.4, el 4 de diciembre de
2026 (hora de Caracas). PostgreSQL registra los timestamps en UTC.

| Momento | `etl.control_ejecucion.id` | Estado | Facturación | Diagnóstico |
|---|---:|---|---:|---:|
| Carga inicial | 1 | OK | 300 | 120 |
| Incremental: factura nueva | 2 | OK | 301 | 121 |
| Incremental: actualización | 3 | OK | 301 | 121 |
| Restauración tras ejecuciones manuales en Spoon | 4 | OK | 301 | 121 |
| Carga inicial desde Spoon | 7 | OK | 301 | 121 |
| Carga incremental desde Spoon | 8 | OK | 301 | 121 |

La factura nueva es la **1301**, pendiente por 500. La factura **1080** pasó
de pendiente a pagada: cobrado **0 → 4800**, pendiente **4800 → 0**.

## Archivos

- `incremental_antes.txt`, `incremental_despues_insert.txt`,
  `incremental_despues_update.txt`: consultas a staging, DWH y control.
- `captura_incremental_antes.png`, `captura_incremental_despues_insert.png`,
  `captura_incremental_despues_update.png`: capturas de las tres consultas
  históricas, con los conteos y el cambio de la factura 1080 visibles.
- `incremental_insert_origen.txt`, `incremental_update_origen.txt`: resultado
  de las modificaciones de prueba en OLTP.
- `reporte_calidad_ejecucion_1.csv`, `_2.csv`, `_3.csv`, `_4.csv`: 41 métricas por cada
  ejecución; `reporte_calidad.csv` es la última exportación de Pentaho.
- `validacion_archivos.txt`: 26/26/7, 14 fechas ISO y 12 nulas.
- `resumen_actividad3.txt`: dimensiones, hechos, puentes, calidad y finanzas.
- `miembros_especiales.txt`: las 15 dimensiones con `-1` y `0`.
- `pesos_puentes.txt`: suma de pesos cercana a 1 en cada hecho.
- `rechazos_inicial.txt`: las cuatro líneas vacías rechazadas en la carga
  inicial; `captura_rechazos_inicial.png`: captura de esas cuatro filas;
  `consulta_reporte_calidad.txt`: consulta del último control.
- `../04_logs/job_01_carga_inicial.log`, `job_02_incremental_insert.log`,
  `job_02_incremental_update.log`, `job_02_reconciliar_tras_spoon.log`:
  ejecución de Kitchen sin errores.
- `spoon_trans_01.png`, `spoon_trans_02.png`, `spoon_trans_03.png`:
  capturas reales aportadas desde Spoon; las tres transformaciones finalizaron
  en verde. `../04_logs/trans_01_spoon_2358.log` es el log adjunto de Spoon.
- `spoon_trans_04.png` a `spoon_trans_08.png`: capturas reales de las otras
  cinco transformaciones ejecutadas desde Spoon. En los pasos `ExecSQL`, `W=1`
  corresponde a una ejecución del script SQL; los conteos cargados se prueban
  con `resumen_actividad3.txt` y los reportes de calidad.
- `spoon_job_01_carga_inicial.png` y `spoon_job_02_carga_incremental.png`:
  ambos jobs completos en verde, capturados después de terminar.
- `../04_logs/job_01_spoon_0010.log` y `job_02_spoon_0014.log`: logs aportados
  desde Spoon. Las ejecuciones 7 y 8 figuran `OK` en Supabase; sus reportes
  están en `reporte_calidad_ejecucion_7.csv` y `_8.csv`.

Las capturas de ambos jobs, los logs de Spoon y `etl.control_ejecucion`
acreditan que terminaron correctamente.

Las capturas de `trans_01`, `trans_02` y `trans_03` se tomaron por separado.
Después de `trans_03`, se volvieron a ejecutar `trans_01` y `trans_02`; por
eso el job incremental 4 volvió a aplicar limpieza y dejó 3 ambulancias como
`NO ESPECIFICADO`. Los cuatro rechazos de la ejecución manual se conservaron
sin asociarlos al job 3 ya cerrado.
