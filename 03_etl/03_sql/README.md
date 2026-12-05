# 03_sql — Scripts de control del ETL

Scripts SQL de apoyo para el ETL. No son las transformaciones de Pentaho; son
el DDL de control y las consultas de verificación/reconciliación.

## Orden de uso

| # | Script | Cuándo se ejecuta | ¿Modifica datos? |
|---|---|---|---|
| 01 | `01_tablas_control.sql` | Una sola vez, antes del ETL | Crea el esquema `etl` |
| 02 | `02_verificar_tablas_control.sql` | Después del 01 | No |
| 03 | `03_inicializar_marca_agua.sql` | Antes de la primera carga incremental | Sí, inserta marcas |
| 04 | `04_limpieza_para_carga_inicial.sql` | Solo antes de una carga inicial | **Sí, borra filas del DWH** |
| 05 | `05_consultas_reconciliacion.sql` | Después de la carga inicial | No |
| 06 | `06_reporte_calidad.sql` | Después de cada job | No |
| 07 | `07_validacion_archivos_externos.sql` | Después de `trans_02` | No |
| 08 | `08_cargar_dimensiones.sql` | SQL de `trans_04` | Sí, UPSERT |
| 08 | `08_cargar_hechos.sql` | SQL de `trans_05` | Sí, UPSERT |
| 09 | `09_cargar_puentes.sql` | SQL de `trans_06` | Sí, UPSERT |
| 10 | `10_extraer_facturacion_incremental.sql` | SQL de `trans_08` | Sí, solo cambios |
| 11 | `11_demo_insert_factura.sql` | Demostración de factura nueva | Sí, una vez |
| 12 | `12_demo_update_factura.sql` | Demostración de factura pagada | Sí, una vez |
| 14 | `14_verificar_incremental.sql` | Antes y después de cada prueba | No |
| 15 | `15_resumen_actividad3.sql` | Resumen final | No |
| 16 | `16_verificar_especiales.sql` | Miembros `-1` y `0` | No |
| 17 | `17_verificar_pesos_puentes.sql` | Suma de pesos por hecho | No |

## Notas

- El script **01 ya fue ejecutado** en Supabase. Las tablas existen en el
  esquema `etl`.
- El script **04 es destructivo**. Conserva `dim_tiempo` y los miembros `-1`/`0`,
  pero borra hechos, puentes y filas de negocio de las dimensiones. No lo
  ejecutes después de una carga exitosa salvo que quieras recargar todo.
- El script **03** es opcional: si el ETL inserta sus propias marcas de agua,
  no hace falta. Sirve para dejar la primera carga incremental lista desde
  `1900-01-01`.
- Las credenciales de Supabase no se guardan en estos scripts. Se configuran en
  Pentaho o en un `.env` local.

## Verificación rápida

```sql
select table_name
from information_schema.tables
where table_schema = 'etl'
order by table_name;
```

Deben aparecer:

- `control_ejecucion`
- `control_calidad`
- `rechazos`
- `marca_agua`
