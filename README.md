# Proyecto de Inteligencia de Negocios — Fase 2

Implementación integral de la solución analítica: base de datos transaccional (`oltp`), área de aterrizaje (`staging`), almacén de datos dimensional (`dwh`), flujos ETL con carga inicial e incremental, reconciliación de datos y cuadro de mando integral.

## Stack Tecnológico

* **Motor de Base de Datos:** PostgreSQL (Supabase) — esquemas `oltp`, `staging`, `dwh` y `etl`.
* **Herramienta ETL:** Pentaho Data Integration (PDI / Spoon) y scripts SQL.
* **Generación de Datos de Prueba:** Python 3 (`01_oltp/generar_datos.py`).
* **Cuadro de Mando Integral:** Power BI

## Estructura del Proyecto

| Carpeta | Contenido |
| :--- | :--- |
| `/01_oltp` | Scripts DDL (`01_ddl_oltp.sql`), catálogos, datos de prueba (`02` a `05`), script de verificación (`06_verificacion_oltp.sql`), generador en Python y capturas de implementación. |
| `/02_dwh` | Scripts DDL de `staging` y `dwh`, carga de `dim_tiempo`, miembros especiales (`-1` y `0`), extensión del modelo e índices para el dashboard. |
| `/03_etl` | *Jobs* (`.kjb`) y transformaciones (`.ktr`) de Pentaho PDI, scripts SQL de control y carga, bitácoras de ejecución (`/04_logs`), evidencias de calidad (`/05_evidencias`) y archivos externos (`/fuentes`). |
| `/04_validacion` | Script consolidado de reconciliación (`01_reconciliacion.sql`), resumen de cuadre (`README.md`) y capturas/evidencias de conteos, sumas de control e indicadores. |
| `/05_dashboard` | Archivo fuente o enlace de acceso al cuadro de mando integral y capturas de cada vista analítica. |
| `/06_docs` | Informe técnico de la Fase 2, fichas técnicas de los 8 indicadores y declaración de uso de herramientas de IA. |

## Orden de Ejecución

1. **Modelo Transaccional (`01_oltp/`):** Ejecutar secuencialmente `01_ddl_oltp.sql`, `02_catalogos.sql`, `03_datos_pacientes.sql`, `04_datos_ingresos_y_servicios.sql` y `05_datos_facturacion.sql`. Validar volúmenes con `06_verificacion_oltp.sql`.
2. **Almacén de Datos (`02_dwh/`):** Ejecutar en orden `01_ddl_staging.sql`, `02_ddl_dwh.sql`, `03_poblar_dim_tiempo.sql`, `04_poblar_miembros_desconocidos.sql`, `05_extension_dwh_y_staging.sql` y `creacion_de_indices_para_dashboard.sql`.
3. **Control ETL (`03_etl/03_sql/`):** Ejecutar `01_tablas_control.sql`, `02_verificar_tablas_control.sql` y `03_inicializar_marca_agua.sql`.
4. **Carga Inicial (`03_etl/01_jobs/`):** Ejecutar `job_01_carga_inicial.kjb` en Pentaho PDI (extrae desde `oltp` y desde los 3 archivos ubicados en `03_etl/fuentes/`).
5. **Carga Incremental (`03_etl/01_jobs/`):** Ejecutar los scripts de prueba `11_demo_insert_factura.sql` y `12_demo_update_factura.sql` (en `03_etl/03_sql/`) y correr `job_02_carga_incremental.kjb`.
6. **Reconciliación (`04_validacion/`):** Ejecutar las consultas de solo lectura de `01_reconciliacion.sql` para verificar diferencias iguales a `0` entre origen, `staging` y `dwh`.
7. **Visualización (`05_dashboard/`):** Abrir el tablero conectado al esquema `dwh`.