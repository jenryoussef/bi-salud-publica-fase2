# 03_etl — Plan de trabajo de la Fase 2

Documento de seguimiento del ETL y de los entregables de la Fase 2.
Marca cada casilla cuando esté completada y verificada.

## Estado ejecutado (4–5 de diciembre de 2026, hora de Caracas)

**Actividad 3 completada para el alcance documentado de facturación
incremental:** fases A–J ejecutadas y evidenciadas. La reconciliación formal
de la Actividad 4 comienza en la fase K.

La carga inicial `job_01_carga_inicial.kjb` se ejecutó en Supabase y quedó
`OK` en `etl.control_ejecucion` (id 1). Antes de la demostración incremental,
los hechos tenían **300/60/120/120/40/7** filas y los puentes **82/113/211**;
`sum(cant_dias)` era **2532**. Los archivos externos dejaron **26/26/7**,
con 4 pólizas vacías rechazadas, 3 `NI` de ambulancia registrados como
desconocidos y 12 fechas de historia nulas. Las 15 dimensiones conservan sus
miembros `-1` y `0` y `dim_tiempo` conserva 6210 filas.

`job_02_carga_incremental.kjb` se ejecutó dos veces y ambas quedaron `OK`
(ids 2 y 3). La primera incorporó la factura 1301 y el diagnóstico asociado:
facturación pasó de **300 a 301** y diagnóstico de **120 a 121**. La segunda
actualizó la factura 1080 de pendiente a pagada: `monto_cobrado` pasó de 0 a
4800 y `monto_pendiente` de 4800 a 0. Los resultados están en
`05_evidencias/incremental_*.txt` y los logs en `04_logs/`.

La extracción incremental implementada en `trans_08_facturacion_incremental`
filtra `oltp.factura`/`oltp.detalle_factura` y `oltp.realiza` con marcas de agua;
las demás fuentes se refrescan durante una nueva carga inicial. El informe de
calidad presenta los totales del lote completo en staging, y las diferencias
entre los archivos de evidencia muestran las filas nuevas y modificadas.

El 5 de diciembre, después de capturas manuales de `trans_01`, `trans_02` y
`trans_03`, se ejecutó otra vez el incremental (id 4, `OK`) para dejar staging
normalizado. `trans_03` ahora asocia rechazos solo a controles `EN_PROCESO` y
`trans_07` solo actualiza un control activo; sus ejecuciones aisladas ya no
alteran el historial de un job cerrado.

Reglas financieras: `tipo_pagador` viene de `oltp.factura.tipo_cliente`;
`monto_egreso` de `oltp.detalle_factura` y queda nulo si se desconoce;
en esta carga, **240** egresos permanecen nulos tanto en staging como en DWH.
`monto_cobrado`/`monto_pendiente` se derivan del estado de cobro porque no hay
pagos parciales. `fecha_pago` viene del OLTP y `fecha_vencimiento` se estima
como emisión + 30 días. `monto_cubierto_seguro` se estima por factura como el
menor valor entre monto facturado y cobertura de la póliza de la aseguradora;
no representa consumo acumulado del límite de cobertura.

Los `.ktr` y `.kjb` se ejecutaron con Pan, Kitchen y Spoon de Pentaho 9.4.
Los archivos de texto, CSV, logs y capturas son evidencia real. El 5 de
diciembre se ejecutaron los jobs en Spoon (ids 7 y 8, ambos `OK`); las capturas
de ambos jobs muestran los pasos en verde después de terminar.
Las conexiones guardadas en los `.ktr`/`.kjb` contienen la contraseña en el
formato ofuscado de Pentaho; antes de publicar el proyecto hay que sustituirla
por una variable de entorno o una conexión compartida sin clave embebida.

---

## 0. Estado de partida

- [x] OLTP implementado y poblado en Supabase (34 tablas).
- [x] `staging` creado con 17 tablas.
- [x] `dwh` creado con 25 tablas.
- [x] `dim_tiempo` poblada con 6.210 filas (2014–2030 + `19000101`).
- [x] 15 dimensiones con miembros `-1` y `0`.
- [x] 17 índices únicos `uq_...`.
- [x] `staging` poblado.
- [x] Dimensiones de negocio cargadas.
- [x] Hechos y puentes cargados.
- [x] Carga inicial e incremental demostradas.
- [ ] Validación y dashboard.

---

## 1. Reglas de oro

1. **No volver a ejecutar `02_dwh/05_extension_dwh_y_staging.sql`.**
   Hace `DROP` de `fact_intervencion` y `fact_tratamiento`; si ya hay datos,
   los borra.
2. **No cargar hechos antes de dimensiones.** Faltarían las claves sustitutas.
3. **No hacer `JOIN` directo entre `prescribe` y `aplica` para llenar
   `fact_tratamiento`.** Produce fan-out: 211 filas y `cant_dias` sube de
   2.532 a 3.858.
4. **No usar `INNER JOIN` con póliza o historia.** Se perderían las 33 facturas
   de los 4 pacientes sin póliza/historia.
5. **No crear las tablas de control en `staging` ni en `dwh`.** Van en el
   esquema `etl` para no alterar los conteos de 17 y 25 tablas.
6. **No subir credenciales al repositorio.** La conexión se configura en
   Pentaho o en un `.env` local.
7. **No borrar `dim_tiempo` ni los miembros `-1`/`0`.**

---

## 2. Plan por fases

### Fase A — Preparación

- [x] **A1.** Crear `03_etl/03_sql/01_tablas_control.sql` con:
  - `etl.control_ejecucion`
  - `etl.control_calidad`
  - `etl.rechazos`
  - `etl.marca_agua`
- [x] **A2.** Ejecutar ese script en el **SQL Editor de Supabase**.
- [x] **A3.** Verificar que existen las 4 tablas:
  ```sql
  select table_name
  from information_schema.tables
  where table_schema = 'etl'
  order by table_name;
  ```
- [x] **A4.** Configurar la conexión JDBC de Pentaho:
  - Host: `aws-1-eu-west-1.pooler.supabase.com`
  - Puerto: `6543`
  - Base: `postgres`
  - Usuario: `postgres.vztveyxdzlyaiyaqdgpo`
  - SSL: `require`
- [x] **A5.** Probar la conexión con **Test** y guardarla.

**Evidencia:** captura de las 4 tablas y de la conexión probada.

---

### Fase B — Extracción OLTP → staging

Construir `trans_01_extraer_oltp.ktr`.

- [x] **B1.** Catálogos y pacientes:
  - `pac` + `sx` + `estado_civil` → `stg_paciente`
  - `medico` + `tiene` + `trabaja` + `area` → `stg_medico`
  - `personal_sanitario` + `area` + `especialidad` → `stg_personal_sanit`
  - `area` + `especialidad` → `stg_area`
- [x] **B2.** Catálogo clínico:
  - `diagn`, `intervencion`, `tratamiento`, riesgos, tipos de servicio y
    estados de factura → `stg_catalogo_clinico`
- [x] **B3.** Medicamentos y proveedores:
  - `medicina` + `provee` + `tipo_provee` + `ciudad` + `estado`
    → `stg_medicamento_proveedor`
- [x] **B4.** Facturación:
  - `factura` + `detalle_factura` + `ingreso` + `ocupa` + `poliza`
    → `stg_facturacion`
- [x] **B5.** Intervenciones:
  - `intervencion_realizada` → `stg_intervencion`
  - `interv_medico` → `stg_intervencion_medico`
  - `interv_personal` → `stg_intervencion_personal`
- [x] **B6.** Diagnósticos y tratamientos:
  - `realiza` → `stg_diagnostico`
  - `prescribe` → `stg_tratamiento`
  - `prescribe` + `aplica` → `stg_tratamiento_medicamento`
- [x] **B7.** Efectos secundarios:
  - `registro_efecto_secundario` → `stg_efecto_secundario`
- [x] **B8.** Verificar conteos:

| Tabla | Filas |
|---|---:|
| `stg_paciente` | 30 |
| `stg_medico` | 10 |
| `stg_personal_sanit` | 10 |
| `stg_area` | 10 |
| `stg_catalogo_clinico` | 64 |
| `stg_medicamento_proveedor` | 20 |
| `stg_facturacion` | 300 |
| `stg_intervencion` | 60 |
| `stg_diagnostico` | 120 |
| `stg_tratamiento` | 120 |
| `stg_intervencion_medico` | 82 |
| `stg_intervencion_personal` | 113 |
| `stg_tratamiento_medicamento` | 211 |
| `stg_efecto_secundario` | 40 |

**No avanzar si algún conteo no coincide.**

---

### Fase C — Extracción de los 3 archivos → staging

Construir `trans_02_extraer_archivos.ktr`.

- [x] **C1.** `POLIZAS_DE_SEGUROS.csv` → `stg_ext_polizas`
  - 26 filas válidas.
  - 4 líneas vacías rechazadas.
  - 3 valores `NI` en `AMBULANCIA` advertidos.
  - `COBERTURA` `10.000` → `10000`.
  - `TITULAR` se descarta: ya existe en `oltp.poliza` y el DWH no lo usa.
- [x] **C2.** `HISTORIAS_MEDICAS.csv` → `stg_ext_historias_medicas`
  - 26 filas.
  - 12 fechas nulas advertidas.
  - Fechas `dd/MM/yyyy` convertidas a `yyyy-MM-dd`.
  - `EDAD`, `TIPO_SANGRE`, `HIPERTENSO`, `ARTRITIS`, `OSTEOPOROSIS` y
    `DIABETES` se descartan: ya vienen de `oltp.pac` en `stg_paciente`.
- [x] **C3.** `EPIDEMIOLOGIA.txt` → `stg_ext_registro_epidemiologico`
  - 7 filas.
  - `2.565`, `1.211`, `324.400` → enteros.
  - `FIEMBRE_AMARILLA`, `Chingunkunya`, `sucre` normalizados.
  - `fecha_registro` queda NULL: el archivo no trae fecha.
- [x] **C4.** Verificar que `staging` sigue teniendo 17 tablas y que las 3
  tablas externas tienen 26, 26 y 7 filas.

---

### Fase D — Limpieza y calidad

Construir `trans_03_limpieza_y_calidad.ktr`.

- [x] **D1.** Aplicar `TRIM`, colapsar espacios y estandarizar mayúsculas.
- [x] **D2.** Convertir fechas, números y booleanos.
- [x] **D3.** Separar `TENSION` en sistólica y diastólica.
- [x] **D4.** Corregir ortografía documentada.
- [x] **D5.** Aplicar reglas de nulos:
  - `-1` = desconocido.
  - `0` = no aplica.
  - `19000101` = fecha desconocida.
- [x] **D6.** Registrar rechazos en `etl.rechazos`.
- [x] **D7.** Registrar advertencias y conteos en `etl.control_calidad`.

**Evidencia:** primeras 10 filas de `etl.rechazos` y resumen de
`etl.control_calidad`.

---

### Fase E — Dimensiones

Construir `trans_04_dimensiones.ktr` y respetar el orden:

- [x] **E1.** `dim_paciente`
- [x] **E2.** `dim_proveedor`
- [x] **E3.** `dim_medicamento` (después de proveedor)
- [x] **E4.** `dim_poliza` y `dim_historia_medica` (después de paciente)
- [x] **E5.** `dim_medico`, `dim_personal_sanit`, `dim_area`
- [x] **E6.** `dim_diagnostico`, `dim_intervencion`, `dim_tratamiento`
- [x] **E7.** `dim_riesgo`, `dim_tipo_servicio`, `dim_estado_factura`
- [x] **E8.** `dim_registro_epidemiologico`
- [x] **E9.** Verificar conteos:

| Dimensión | Total esperado |
|---|---:|
| `dim_paciente` | 32 |
| `dim_medico` | 12 |
| `dim_personal_sanit` | 12 |
| `dim_area` | 12 |
| `dim_poliza` | 28 |
| `dim_historia_medica` | 28 |
| `dim_diagnostico` | 32 |
| `dim_intervencion` | 16 |
| `dim_tratamiento` | 14 |
| `dim_riesgo` | 5 |
| `dim_tipo_servicio` | 5 |
| `dim_estado_factura` | 4 |
| `dim_proveedor` | 12 |
| `dim_medicamento` | 22 |
| `dim_registro_epidemiologico` | 9 |

**No avanzar si falta una dimensión o si se duplicaron los miembros `-1`/`0`.**

---

### Fase F — Hechos

Construir `trans_05_hechos.ktr`.

- [x] **F1.** `fact_facturacion` → 300 filas.
- [x] **F2.** `fact_intervencion` → 60 filas.
- [x] **F3.** `fact_diagnostico` → 120 filas.
- [x] **F4.** `fact_tratamiento` → 120 filas.
- [x] **F5.** `fact_efecto_secundario` → 40 filas.
- [x] **F6.** `fact_epidemiologia` → 7 filas.
- [x] **F7.** Verificar suma de días:
  ```sql
  select sum(cant_dias) from dwh.fact_tratamiento; -- 2.532
  ```
- [x] **F8.** Verificar que no haya claves nulas ni `sk_` inexistentes.

---

### Fase G — Tablas puente

Construir `trans_06_puentes.ktr`.

- [x] **G1.** `bridge_intervencion_medico` → 82 filas.
- [x] **G2.** `bridge_intervencion_personal` → 113 filas.
- [x] **G3.** `bridge_tratamiento_medicamento` → 211 filas.
- [x] **G4.** Verificar pesos `1/N` (1.0, 0.5, 0.3333).

---

### Fase H — Reporte de calidad

Construir `trans_07_reporte_calidad.ktr`.

- [x] **H1.** Insertar una fila por proceso en `etl.control_calidad` con:
  - proceso, tabla origen, tabla destino
  - leídos, cargados, rechazados, advertencias
- [x] **H2.** Exportar `03_etl/05_evidencias/reporte_calidad.csv`.
- [x] **H3.** Verificar que los totales cuadren con los conteos de las fases
  anteriores.

---

### Fase I — Carga inicial

Construir y ejecutar `job_01_carga_inicial.kjb`.

- [x] **I1.** Limpiar solo staging y filas de negocio del DWH (conservar
  `-1`, `0` y `dim_tiempo`).
- [x] **I2.** Ejecutar extracción, limpieza, dimensiones, hechos y puentes.
- [x] **I3.** Guardar log en `03_etl/04_logs/`.
- [x] **I4.** Capturar el job en verde.
- [x] **I5.** Capturar los conteos finales.
- [x] **I6.** Registrar la ejecución en `etl.control_ejecucion` como
  `INICIAL` y `OK`.

---

### Fase J — Carga incremental

Construir y ejecutar `job_02_carga_incremental.kjb`.

- [x] **J1.** Crear la marca de agua por tabla en `etl.marca_agua`.
- [x] **J2.** Extraer solo registros con `fecha_actualizacion > ultima_carga`.
- [x] **J3.** Hacer `UPSERT` en dimensiones y hechos.
- [x] **J4.** Demostrar un insert:
  - contador antes: `fact_facturacion = 300`
  - insertar una factura nueva en OLTP
  - ejecutar el incremental
  - contador después: `fact_facturacion = 301`
- [x] **J5.** Demostrar un update:
  - cambiar la factura de `PENDIENTE` a `PAGADA`
  - ejecutar el incremental
  - verificar `monto_cobrado` y `monto_pendiente`
- [x] **J6.** Capturar ambos momentos y el registro `INCREMENTAL` en
  `etl.control_ejecucion`.

---

### Fase K — Validación (Actividad 4)

- [ ] **K1.** Comparar OLTP vs staging vs DWH por proceso.
- [ ] **K2.** Verificar 300 / 60 / 120 / 120 / 40 / 7.
- [ ] **K3.** Verificar 82 / 113 / 211 en los puentes.
- [ ] **K4.** Verificar `sum(cant_dias) = 2.532`.
- [ ] **K5.** Comparar sumas de facturación pagada y pendiente.
- [ ] **K6.** Guardar consultas y resultados en `/04_validacion`.

---

### Fase L — Dashboard (Actividad 5)

- [ ] **L1.** Conectar la herramienta analítica al esquema `dwh`.
- [ ] **L2.** Construir los 8 indicadores de la Fase 1.
- [ ] **L3.** Usar al menos 4 tipos de visualización.
- [ ] **L4.** Agregar filtros: período, especialidad, estado, aseguradora.
- [ ] **L5.** Agregar búsqueda.
- [ ] **L6.** Crear la vista resumen ejecutiva.
- [ ] **L7.** Capturar cada vista del tablero.

---

### Fase M — Documentación y empaquetado

- [ ] **M1.** README raíz.
- [ ] **M2.** Informe técnico.
- [ ] **M3.** Fichas de los 8 indicadores.
- [ ] **M4.** Declaración de uso de herramientas de IA.
- [ ] **M5.** Capturas, logs y consultas en sus carpetas.
- [ ] **M6.** ZIP o RAR con la estructura completa.
- [ ] **M7.** Ensayo de la defensa.

---

## 3. Calendario sugerido

| Fecha | Trabajo |
|---|---|
| 3/12 | Fase A: carpetas, tablas de control y conexión Pentaho |
| 4/12 | Fases B y C: extracción OLTP y archivos |
| 5/12 | Fase D: limpieza y calidad |
| 6/12 | Fase E: dimensiones |
| 7/12 | Fases F y G: hechos y puentes |
| 8/12 | Fases H e I: reporte y carga inicial |
| 9/12 | Fase J: carga incremental y evidencias |
| 10/12 | Fase K: validación |
| 11–12/12 | Fase L: dashboard |
| 13/12 | Fase M: documentación, ZIP y ensayo |
| 14/12 | Defensa |

---

## 4. Evidencias que deben quedar en `05_evidencias/`

- [x] Captura de Spoon con el job completo en verde.
- [x] Captura de cada transformación principal.
- [x] Logs de ejecución.
- [x] Conteos de las 17 tablas de staging.
- [x] Conteos de las 16 dimensiones.
- [x] Conteos de los 6 hechos y 3 puentes.
- [x] Reporte de calidad con leídos, cargados y rechazados.
- [x] Captura de la carga inicial.
- [x] Captura de la carga incremental (insert y update).
- [x] Captura de rechazos reales.

---

## 5. Definición de terminado

El ETL está terminado cuando se cumple todo esto:

- [ ] `staging` tiene las 17 tablas pobladas o con rechazos documentados.
- [ ] Las 15 dimensiones de negocio tienen sus filas y sus `-1`/`0`.
- [ ] `dim_tiempo` sigue con 6.210 filas.
- [ ] Los 6 hechos tienen 300 / 60 / 120 / 120 / 40 / 7 filas.
- [ ] Los 3 puentes tienen 82 / 113 / 211 filas.
- [ ] `sum(cant_dias) = 2.532`.
- [ ] El reporte de calidad existe y cuadra.
- [x] La carga inicial está ejecutada y capturada.
- [x] La carga incremental está ejecutada con un insert y un update.
- [ ] La validación OLTP vs DWH está documentada.
- [ ] El dashboard tiene los 8 indicadores y las evidencias.
- [ ] El paquete `.zip` o `.rar` está listo.

---

## 6. Qué no hacer todavía

- No empezar por el dashboard: depende de los hechos.
- No escribir el informe final antes de tener los conteos.
- No ejecutar `05` otra vez.
- No cargar hechos antes de dimensiones.
- No usar `SELECT *` de `prescribe` + `aplica` para el hecho de tratamiento.
- No poner las tablas de control en `staging` o `dwh`.
