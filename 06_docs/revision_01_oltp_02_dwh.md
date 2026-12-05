# Revisión técnica de `01_oltp` y `02_dwh`

**Proyecto:** Caso de Estudio Salud Pública — Fase 2  
**Alcance:** scripts DDL y datos de prueba de `01_oltp`; DDL de staging y modelo dimensional de `02_dwh`  
**Fecha de revisión:** 03/12/2026  
**Método:** revisión estática contra el enunciado de la Fase 2, el informe de la Fase I y el modelo dimensional oficial; ejecución en PostgreSQL 18 sobre una base limpia; validaciones de integridad, conteos y totales.  
**Resultado general:** el OLTP está correcto y bien validado. El DWH es fiel al modelo oficial, pero todavía no está listo para la Fase 2 tal cual: tiene tres bloqueantes de ejecución/carga y varios ajustes necesarios para cubrir los ocho indicadores.

---

## 1. Resumen ejecutivo

### 1.1. `01_oltp`

Está correcto en lo esencial:

- Los scripts se ejecutan completos desde cero.
- Se crean 34 tablas y se cargan los datos de prueba.
- Se cumplen todos los volúmenes mínimos del enunciado.
- Los datos son consistentes con `HISTORIAS_MEDICAS.csv`, `POLIZAS_DE_SEGUROS.csv` y `EPIDEMIOLOGIA.txt`.
- Las validaciones de integridad referencial, facturación, fechas, ocupación de camas y reglas de negocio dieron cero errores.

### 1.2. `02_dwh`

El DDL coincide prácticamente columna por columna con el modelo dimensional oficial. Sin embargo:

- Los scripts no crean los esquemas `staging` y `dwh`, por lo que fallan en una base limpia.
- `dim_tiempo` no cubre las historias médicas de 2014 y no hay miembros desconocidos para las dimensiones.
- El staging no representa la cardinalidad real de las intervenciones ni de los tratamientos.
- Faltan campos y hechos para varios de los ocho indicadores de la Fase I.

---

## 2. Metodología y evidencia

La revisión se hizo en dos pasos:

1. **Revisión estática:** comparación de los scripts con el enunciado, el informe de Fase I y la imagen `UCAB_Modelo Dimensional_Salud_Nov2026.png`.
2. **Ejecución real:** carga de los scripts en una instancia temporal de PostgreSQL 18, desde una base vacía, con `ON_ERROR_STOP`. Luego se ejecutaron consultas de conteo, integridad y reconciliación.

No se modificaron los scripts revisados.

### 2.1. Volúmenes verificados en el OLTP

| Control | Mínimo | Obtenido | Resultado |
|---|---:|---:|---|
| Pacientes | 30 | 30 | OK |
| Médicos | 10 | 10 | OK |
| Áreas | 10 | 10 | OK |
| Personal sanitario | 10 | 10 | OK |
| Diagnósticos realizados | 100 | 120 | OK |
| Prescripciones | 100 | 120 | OK |
| Intervenciones realizadas | 50 | 60 | OK |
| Facturas totales | 200 | 300 | OK |
| Facturas pagadas | 1 | 213 | OK |
| Facturas pendientes | 1 | 87 | OK |
| Ocupaciones de cama | 40 | 45 | OK |
| Meses con facturación | 12 | 12 | OK |
| Pacientes con historia médica | 26 | 26 | OK |
| Pacientes con póliza | 26 | 26 | OK |
| Registros epidemiológicos | 7 | 7 | OK |

### 2.2. Controles que dieron cero errores

- Integridad referencial entre tablas.
- Total de cada factura contra la suma de su detalle.
- Una factura por servicio, sin duplicados.
- Fechas de servicios dentro del ingreso correspondiente.
- Solapamiento de camas y de pacientes.
- Camas fuera del piso indicado por su código.
- Médicos en más de un área al mismo tiempo (RN-05).
- Correspondencia de cédulas, pólizas, historias, flags, tensiones, pesos, fechas y montos con las fuentes.

### 2.3. Estado del DWH

- 16 dimensiones y 4 tablas de hechos.
- 13 tablas de staging, incluidas las tres fuentes externas.
- `dim_tiempo` poblada con 5.845 filas: 2015-01-01 a 2030-12-31 más el comodín 1900-01-01.
- Índices del dashboard creados correctamente.
- El DWH queda vacío salvo `dim_tiempo` porque el repositorio todavía no incluye la carpeta `/03_etl`; esto no es un error de `02_dwh`, pero impide validar los hechos.

---

## 3. Matriz de hallazgos

| ID | Severidad | Hallazgo | Acción principal |
|---|---|---|---|
| H-01 | Bloqueante | Los scripts de staging y DWH no crean los esquemas `staging` y `dwh`. | Agregar `CREATE SCHEMA IF NOT EXISTS` o un script `00_schemas.sql`. |
| H-02 | Bloqueante | `dim_tiempo` empieza en 2015 y hay 14 historias de 2014; además, 12 historias tienen fecha nula. | Extender la serie a 2014 y mapear nulos al comodín. |
| H-03 | Bloqueante | No existen miembros desconocidos en las dimensiones; 33 facturas de 4 pacientes sin póliza ni historia no se pueden cargar correctamente. | Crear miembros `-1`/`0` en todas las dimensiones. |
| H-04 | Alta | El staging no representa los múltiples médicos/personal por intervención ni las múltiples medicinas por prescripción. | Tablas puente o reglas explícitas de grano. |
| H-05 | Alta | Faltan campos/hechos para los indicadores 3, 4, 6, 7 y 8; el 5 solo se puede aproximar. | Extender el DWH o documentar los ajustes. |
| H-06 | Media | `area.pasillo` no coincide con el pasillo que codifican las camas 101–104, etc. | Aclarar la semántica del código y corregir dato/chequeo. |
| H-07 | Media | Las dimensiones no tienen unicidad en sus claves naturales. | Agregar `UNIQUE` o índices únicos. |
| H-08 | Media | `fact_facturacion` no tiene clave natural única; una recarga duplica filas. | Agregar `numero_factura` + `UNIQUE` o limpiar antes de cargar. |
| H-09 | Baja | Faltan índices en varias claves foráneas de hechos. | Agregar índices para las rutas del dashboard. |
| H-10 | Baja | `02_ddl_dwh.sql` y el script de índices no son idempotentes. | Usar `DROP`/`IF NOT EXISTS` o un script de recreación. |
| H-11 | Baja | `06_verificacion_oltp.sql` tiene un bloque duplicado de conteos. | Eliminar las líneas 54–70. |
| H-12 | Baja | El docstring de `generar_datos.py` nombra archivos que no son los reales. | Actualizar los nombres. |
| H-13 | Baja | El comodín de fecha es `1900-01-01`, mientras que la Fase I hablaba de `-1/0`. | Documentar el cambio y usarlo consistentemente. |
| H-14 | Informativo | Varias rarezas vienen del modelo oficial, no de los scripts. | No cambiarlas sin documentar el ajuste. |

---

## 4. Detalle de los hallazgos

### H-01. Los scripts del DWH no crean los esquemas

**Severidad:** bloqueante.

`01_ddl_staging.sql` asume que existe el esquema `staging` y `02_ddl_dwh.sql` asume que existe `dwh`. En una base limpia, el primero falla en la línea 25:

```text
ERROR: schema "staging" does not exist
```

El segundo falla de la misma forma. Para poder cargar el resto fue necesario ejecutar manualmente:

```sql
CREATE SCHEMA staging;
CREATE SCHEMA dwh;
```

**Acción recomendada:** agregar al inicio de cada script:

```sql
CREATE SCHEMA IF NOT EXISTS staging;
CREATE SCHEMA IF NOT EXISTS dwh;
```

O crear un `00_schemas.sql` que se ejecute antes. Los scripts de entrega deben ser autocontenidos.

---

### H-02. `dim_tiempo` no cubre las historias de 2014

**Severidad:** bloqueante para el ETL.

`03_poblar_dim_tiempo.sql` genera la serie desde `2015-01-01`. Pero:

- **14 historias médicas** tienen fecha en septiembre/octubre de **2014**.
- **12 historias** tienen fecha nula.

`fact_facturacion.sk_dim_fecha_historia_medica` es `NOT NULL`, así que el ETL necesita una clave para las 26 historias. Las 14 de 2014 no existen en `dim_tiempo`; las 12 nulas deben ir al comodín.

**Evidencia:** de las 26 historias, 14 están fuera del rango 2015–2030 y 12 tienen `f_registro IS NULL`.

**Acción recomendada:** extender la serie desde `2014-01-01` (o desde la fecha mínima de las fuentes) y documentar que las fechas nulas se mapean a `19000101`.

---

### H-03. Faltan miembros desconocidos en las dimensiones

**Severidad:** bloqueante para la carga de hechos.

El diseño de Fase I indicaba que cada dimensión debía tener miembros `-1` (“Desconocido”) y `0` (“No aplica”). El DWH solo tiene el comodín de fecha; las dimensiones están vacías y no hay script que cree esos miembros.

El caso más claro:

- Los 4 pacientes nuevos (`20364227` a `20364230`) no tienen póliza ni historia.
- Tienen **33 facturas**.
- `fact_facturacion.sk_dim_poliza` y `sk_dim_historia_medica` son `NOT NULL`.

Sin miembros desconocidos, esas 33 facturas no se pueden cargar correctamente. También faltan comodines para:

- `sk_dim_personal_sanit_secun` en las 21 intervenciones con un solo personal.
- `sk_dim_area` en facturas ambulatorias o intervenciones con médicos de áreas distintas.
- Cualquier dimensión sin correspondencia.

**Acción recomendada:** crear un script de miembros desconocidos (`-1`) y “no aplica” (`0`) para todas las dimensiones, en orden de dependencias, y mapear ahí los valores faltantes.

---

### H-04. El staging no representa la cardinalidad real

**Severidad:** alta.

#### Intervenciones

`stg_intervencion` tiene un solo `cedula_medico` y solo `ci_personal_prim` / `ci_personal_secun`. Pero la fuente tiene:

- **22 intervenciones con 2 médicos**.
- **14 intervenciones con 3 personal**.
- **21 intervenciones con 1 personal**.
- Esas 22 intervenciones con 2 médicos tienen médicos de **dos áreas distintas**.

Si el ETL se queda con un médico y dos personal, pierde información. Si duplica la fila para conservar a todos, duplica las medidas (`costo`, `gastos_equipos`, `honorario_equipo`, `duracion`) y los indicadores de margen salen mal. Para las 22 facturas de intervención, `fact_facturacion.sk_dim_area` también queda ambigua: no hay una sola área.

#### Tratamientos

`stg_tratamiento` tiene un solo `id_medicina` por fila. Pero:

- **75 de 120 prescripciones** incluyen más de una medicina.
- Al unir con `aplica`, salen **211 filas** en vez de 120.
- `cant_dias` se duplica: la suma pasa de **2.532** a **3.858**.

El grano de `fact_tratamiento` es prescripción-medicina, pero `cant_dias` es una medida a nivel de prescripción. Si el dashboard suma `cant_dias` por medicina o laboratorio, sobrecuenta.

**Acción recomendada:** usar tablas puente (`bridge_intervencion_medico`, `bridge_intervencion_personal`, `bridge_tratamiento_medicina`) o staging con una fila por integrante/medicina, y definir explícitamente qué medida pertenece al evento y cuál al detalle. Si no se extiende el modelo, documentar la simplificación (por ejemplo, “se toma el médico principal y los dos primeros miembros del equipo”) y no duplicar las medidas.

---

### H-05. Faltan campos para varios de los ocho indicadores

**Severidad:** alta.

El DDL es fiel al modelo oficial, pero ese modelo no cubre todos los indicadores de la Fase I. Estado actual:

| Indicador | Cobertura | Qué falta |
|---|---|---|
| 1. Margen por minuto de quirófano | Cubierto | — |
| 2. Prevalencia por especialidad y edad | Cubierto | Se resuelve con `dim_medico.id_area → dim_area` |
| 3. Efectos secundarios por laboratorio | No cubierto | No hay staging/fact de `registro_efecto_secundario`; `dim_medicamento.efectos_secundarios` es un catálogo, no eventos |
| 4. Ingresos-egresos por tipo de pagador | No cubierto como está definido | `fact_facturacion` no tiene `monto_egreso` ni `monto_cobrado`; `fact_intervencion` no tiene pagador/póliza |
| 5. Aging de cartera por aseguradora | Parcial | No hay `f_pago`, `f_vencimiento`, `monto_pendiente` ni `dias_antiguedad`; se puede aproximar con emisión + estado |
| 6. Epidemiología nacional vs. hospital | No cubierto | `dim_registro_epidemiologico` no guarda estado ni fecha; no hay hecho que lo cruce con diagnósticos |
| 7. Cobertura efectiva de pólizas | No cubierto | `dim_poliza` no tiene `ci_pac`; `fact_intervencion` no tiene llave de póliza ni puente |
| 8. Riesgo cardiometabólico | Forzado/parcial | No hay `fact_historia_medica`; `dim_historia_medica` no tiene paciente ni fecha, y `tension` es texto |

Esto no es un error de tipeo: son limitaciones del modelo oficial. La Fase 2 permite ajustes (“con los ajustes que haya hecho”), así que hay que decidir antes del ETL:

- Extender el DWH con los campos/hechos que faltan, o
- Documentar formalmente qué indicador se aproxima y con qué fórmula.

Sin eso, el dashboard no podrá reproducir los ocho indicadores de la Fase I.

---

### H-06. Inconsistencia cama/pasillo en el OLTP

**Severidad:** media.

`area.pasillo` vale 4 para las 10 áreas, pero las camas se generan como 101–104, 201–204, etc. Si el código es piso + pasillo (como dice S-13/RN-03), la cama 101 es pasillo 1 y el área 1 es pasillo 4: no coinciden.

El script `06_verificacion_oltp.sql` solo valida el piso, por eso no lo detecta.

**Acción recomendada:** definir si los dos últimos dígitos son **pasillo** o **número de cama**:

- Si son pasillo: corregir la asignación área-cama y agregar el chequeo de pasillo.
- Si son número de cama: actualizar S-13 y la jerarquía `área → piso → pasillo → cama`, porque hoy queda ambigua.

---

### H-07. Falta unicidad en las claves naturales de las dimensiones

**Severidad:** media.

Las dimensiones tienen PK sustitutas, pero sus claves naturales no tienen `UNIQUE`:

- `dim_paciente.cedula`
- `dim_medico.cedula`
- `dim_personal_sanit.ci_personal`
- `dim_area.id_area`
- `dim_poliza.nro_poliza`
- `dim_historia_medica.nro_historia`
- `dim_diagnostico.id_diagnostico`
- `dim_intervencion.id_intervencion`
- `dim_tratamiento.id_tratamiento`
- `dim_medicamento.id_medicina`
- `dim_proveedor.id_proveedor`
- `dim_registro_epidemiologico.num_registroe`

Los índices del script son no únicos. Un ETL re-ejecutado puede duplicar dimensiones y romper las búsquedas de claves.

**Acción recomendada:** agregar `UNIQUE` (o índices únicos) en las claves naturales que deben ser únicas.

---

### H-08. `fact_facturacion` no tiene clave natural única

**Severidad:** media.

`fact_facturacion` solo tiene `sk_fact_facturacion SERIAL` como PK. No hay una clave única sobre la factura o la línea. Si el ETL se ejecuta dos veces, duplica las 300 filas.

**Acción recomendada:** agregar `numero_factura` como dimensión degenerada y un `UNIQUE`, o hacer `DELETE`/`TRUNCATE` antes de cada carga.

---

### H-09. Faltan índices en varias claves foráneas de hechos

**Severidad:** baja.

Los índices actuales cubren algunas rutas, pero faltan varias usadas por el dashboard, por ejemplo:

- `fact_facturacion(sk_dim_fecha_historia_medica, sk_fecha_inicio)`
- `fact_intervencion(sk_dim_paciente, sk_dim_intervencion)`
- `fact_diagnostico(sk_dim_paciente, sk_dim_diagnostico)`
- `fact_tratamiento(sk_dim_paciente, sk_dim_tratamiento)`

Los PK compuestos cubren algunas combinaciones, pero no todas las rutas de consulta.

---

### H-10. Los scripts del DWH no son idempotentes

**Severidad:** baja.

`02_ddl_dwh.sql` no tiene `DROP`/`IF NOT EXISTS`; si se vuelve a ejecutar, falla porque las tablas ya existen. El script de índices tampoco es idempotente.

**Acción recomendada:** usar un script de recreación o `DROP TABLE IF EXISTS` / `CREATE INDEX IF NOT EXISTS`, especialmente durante las pruebas del ETL.

---

### H-11. Bloque duplicado en `06_verificacion_oltp.sql`

**Severidad:** baja.

Las líneas 54–70 repiten conteos que ya están en el primer bloque. No rompen nada, pero ensucian la salida y pueden confundir en las capturas.

**Acción recomendada:** eliminar ese bloque.

---

### H-12. Docstring desactualizado en `generar_datos.py`

**Severidad:** baja.

El docstring dice que escribe:

```text
03_datos_1_pacientes_y_archivos.sql
04_datos_2_ingresos_y_servicios.sql
05_datos_3_facturacion.sql
```

Pero los archivos reales son:

```text
03_datos_pacientes.sql
04_datos_ingresos_y_servicios.sql
05_datos_facturacion.sql
```

**Acción recomendada:** actualizar el docstring para que la generación sea reproducible.

---

### H-13. Comodín de fecha `1900-01-01` frente a `-1/0`

**Severidad:** baja.

El DWH usa `19000101` como comodín de fecha, mientras que el diseño de Fase I hablaba de miembros `-1`/`0`. No es un error funcional, pero conviene documentar el cambio y usarlo de forma consistente.

---

### H-14. Rarezas heredadas del modelo oficial

**Severidad:** informativa.

Varias cosas que a primera vista parecen errores no lo son respecto al modelo oficial:

- `dim_proveedor` tiene campos de estado civil.
- `fact_facturacion` no tiene número de factura.
- `dim_registro_epidemiologico` no está conectada a ningún hecho.
- `dim_tiempo` solo tiene fecha, día, mes y año.
- Las medidas de costo están en algunas dimensiones (`dim_diagnostico.costo`, `dim_tratamiento.costo`).

No se deben cambiar sin documentar el ajuste, porque se desviaría del modelo entregado por la profesora.

---

## 5. Plan de corrección recomendado

### Fase A — Antes de construir el ETL

1. Agregar `CREATE SCHEMA IF NOT EXISTS` a staging y DWH.
2. Extender `dim_tiempo` a 2014 y documentar el comodín para fechas nulas.
3. Crear los miembros desconocidos de todas las dimensiones.

### Fase B — Modelado y staging

4. Resolver el grano de intervenciones (médicos/personal) y tratamientos (medicinas) con tablas puente o reglas documentadas.
5. Agregar los campos/hechos que faltan para los indicadores 3, 4, 6, 7 y 8.
6. Definir la fórmula de los indicadores 4 y 5 si se van a aproximar.

### Fase C — Calidad y rendimiento

7. Agregar `UNIQUE` en claves naturales y clave natural en `fact_facturacion`.
8. Agregar índices en las claves foráneas usadas por el dashboard.
9. Hacer idempotentes los scripts de creación y de índices.

### Fase D — Documentación y cierre

10. Corregir la inconsistencia cama/pasillo o documentar la semántica adoptada.
11. Limpiar el bloque duplicado de `06_verificacion_oltp.sql`.
12. Actualizar el docstring de `generar_datos.py`.
13. Documentar los ajustes al modelo oficial y el tratamiento de los indicadores no cubiertos.

---

## 6. Conclusión

El **OLTP está bien**: los scripts son ejecutables, los volúmenes cumplen y los datos son consistentes con las fuentes. Es la parte más sólida de la entrega.

El **DWH está bien como implementación del modelo oficial**, pero todavía no está listo para la Fase 2 tal cual. Los tres bloqueantes son concretos y fáciles de corregir: creación de esquemas, rango de `dim_tiempo` y miembros desconocidos. Después de eso, el trabajo principal es resolver el grano de intervenciones/tratamientos y agregar los campos necesarios para los indicadores que el modelo oficial no cubre.

---

## Anexo. Consultas de verificación utilizadas

### A.1. Fechas fuera de `dim_tiempo`

```sql
SELECT 'historia' AS fuente, COUNT(*) AS fuera
FROM oltp.historia_medica h
WHERE h.f_registro IS NOT NULL
  AND NOT EXISTS (
      SELECT 1 FROM dwh.dim_tiempo t
      WHERE t.fecha_completa = h.f_registro
  );
```

Resultado: 14 historias de 2014 fuera del rango; 12 historias con fecha nula.

### A.2. Pacientes sin póliza ni historia

```sql
SELECT p.ci_pac,
       COUNT(DISTINCT pol.id_poliza) AS polizas,
       COUNT(DISTINCT h.id_historia) AS historias,
       COUNT(DISTINCT f.numero_factura) AS facturas
FROM oltp.pac p
LEFT JOIN oltp.poliza pol ON pol.ci_pac = p.ci_pac
LEFT JOIN oltp.historia_medica h ON h.ci_pac = p.ci_pac
LEFT JOIN oltp.factura f ON f.ci_pac = p.ci_pac
GROUP BY p.ci_pac
HAVING COUNT(DISTINCT pol.id_poliza) = 0
    OR COUNT(DISTINCT h.id_historia) = 0;
```

Resultado: 4 pacientes (`20364227` a `20364230`), 33 facturas.

### A.3. Cardinalidad de intervenciones

```sql
SELECT 'con 2 médicos' AS control, COUNT(*)
FROM (
    SELECT id_interv_realizada
    FROM oltp.interv_medico
    GROUP BY 1
    HAVING COUNT(*) = 2
) x
UNION ALL
SELECT 'con 1 personal', COUNT(*)
FROM (
    SELECT id_interv_realizada
    FROM oltp.interv_personal
    GROUP BY 1
    HAVING COUNT(*) = 1
) x
UNION ALL
SELECT 'con 3 personal', COUNT(*)
FROM (
    SELECT id_interv_realizada
    FROM oltp.interv_personal
    GROUP BY 1
    HAVING COUNT(*) = 3
) x;
```

Resultado: 22 con 2 médicos, 21 con 1 personal, 14 con 3 personal.

### A.4. Fan-out de tratamientos

```sql
SELECT COUNT(*) AS prescripciones
FROM oltp.prescribe;

SELECT COUNT(*) AS filas_al_unir_con_aplica
FROM oltp.prescribe p
JOIN oltp.aplica a ON a.id_tratamiento = p.id_tratamiento;

SELECT SUM(cant_dias) AS suma_sin_duplicar
FROM oltp.prescribe;

SELECT SUM(p.cant_dias) AS suma_con_fan_out
FROM oltp.prescribe p
JOIN oltp.aplica a ON a.id_tratamiento = p.id_tratamiento;
```

Resultado: 120 prescripciones; 211 filas al unir con `aplica`; `cant_dias` pasa de 2.532 a 3.858.
