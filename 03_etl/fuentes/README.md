# fuentes — Archivos externos de la Fase 2

Copia de los 3 archivos entregados en:

```text
documentacion/UCAB_Fuentes_Proyecto_BI_Oct2026/
```

Se copiaron aquí porque `documentacion/` está en `.gitignore` (contiene el PDF
del proyecto y la instalación de Pentaho). Esta carpeta sí se versiona para que
el ETL sea reproducible.

## Archivos

| Archivo | Formato | Filas de datos | Columnas |
|---|---|---:|---:|
| `POLIZAS_DE_SEGUROS.csv` | CSV, separador `;`, CRLF | 26 válidas + 4 vacías | 12 |
| `HISTORIAS_MEDICAS.csv` | CSV, separador `;`, CRLF | 26 | 13 |
| `EPIDEMIOLOGIA.txt` | TXT, separador espacio, CRLF | 7 | 5 |

## Checksums

```text
31248908915d6d8c42235f6f5fc76e19bf89de6d9ef8d08ff5dd77c20f308f96  EPIDEMIOLOGIA.txt
68156e57c913f37e0ffc3a50754aef9ff267528dbca8fae563f1c04fc1106ed6  HISTORIAS_MEDICAS.csv
90f26b0281b228bca70d4eceedd7688df5f7e196f265e26e9200cc79e62d6bce  POLIZAS_DE_SEGUROS.csv
```

## Calidad de los archivos

Los archivos son **estructuralmente válidos** (columnas completas, cédulas
únicas, fechas y números parseables), pero traen defectos deliberados que el
ETL debe tratar.

### `POLIZAS_DE_SEGUROS.csv`

- 4 líneas vacías al final (`;;;;;;;;;;;`).
- Espacios finales en varios valores (`"NO "`, `"SI "`).
- 3 valores `NI` en `AMBULANCIA` (cédulas 20364213, 20364218, 20364223).
- `COBERTURA` con separador de miles: `10.000`, `100.000`, etc.
- `TITULAR` no se usa en el DWH.

### `HISTORIAS_MEDICAS.csv`

- 12 fechas vacías (cédulas 20364215 a 20364226).
- 12 valores vacíos en `OSTEOPOROSIS`, `DIABETES` y `PROB. RESPIRATORIOS`
  (las mismas 12 cédulas).
- Fechas en `dd/MM/yyyy`.
- `EDAD`, `TIPO_SANGRE`, `HIPERTENSO`, `ARTRITIS`, `OSTEOPOROSIS` y `DIABETES`
  duplican datos que ya están en `oltp.pac` / `stg_paciente`.

### `EPIDEMIOLOGIA.txt`

- Cabecera con tabulador entre `CANT_HAB` y `ENFERMEDAD`; datos separados por
  espacio.
- Erratas: `FIEMBRE_AMARILLA`, `Chingunkunya`.
- Estado en minúsculas: `sucre`.
- Separador de miles: `2.565`, `324.400`, etc.
- No trae fecha de registro.

## Qué corrige `trans_02` y qué queda para la Fase D

`trans_02_extraer_archivos.ktr` hace la extracción y normalizaciones básicas:

- Trim de espacios y CRLF.
- Descarte de las 4 líneas vacías de pólizas.
- Secuencias `nro_poliza`, `nro_historia`, `num_registroe`.
- `COBERTURA` y `CANT_HAB` sin separador de miles.
- Fechas de historias a `yyyy-MM-dd`.
- Mayúsculas y corrección de erratas en epidemiología.
- Descarte de columnas que no van a staging.

La Fase D (`trans_03_limpieza_y_calidad.ktr`) se encarga de:

- Convertir vacíos a `NULL` / `-1` / `0` según la regla.
- Convertir `NI` a desconocido.
- Validar y registrar rechazos en `etl.rechazos`.
- Registrar conteos y advertencias en `etl.control_calidad`.
- Separar `TENSION` en sistólica/diastólica y calcular IMC.
