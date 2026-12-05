-- ============================================================================
-- SCRIPT: 02_verificar_tablas_control.sql
-- Verifica que el esquema etl y sus 4 tablas existan y estén vacías.
-- También confirma que staging y dwh conservan sus conteos.
-- ============================================================================

-- 1. Esquema etl
SELECT schema_name
FROM information_schema.schemata
WHERE schema_name = 'etl';

-- 2. Tablas del esquema etl
SELECT table_name
FROM information_schema.tables
WHERE table_schema = 'etl'
  AND table_type = 'BASE TABLE'
ORDER BY table_name;

-- 3. Columnas de cada tabla
SELECT table_name, column_name, data_type, is_nullable, column_default
FROM information_schema.columns
WHERE table_schema = 'etl'
ORDER BY table_name, ordinal_position;

-- 4. Índices
SELECT tablename, indexname
FROM pg_indexes
WHERE schemaname = 'etl'
ORDER BY tablename, indexname;

-- 5. Conteos actuales de las tablas de control (deben ser 0)
SELECT 'control_ejecucion' AS tabla, count(*) AS filas FROM etl.control_ejecucion
UNION ALL
SELECT 'control_calidad', count(*) FROM etl.control_calidad
UNION ALL
SELECT 'rechazos', count(*) FROM etl.rechazos
UNION ALL
SELECT 'marca_agua', count(*) FROM etl.marca_agua;

-- 6. Conteos que no deben cambiar
SELECT table_schema, count(*) AS tablas
FROM information_schema.tables
WHERE table_schema IN ('staging', 'dwh')
  AND table_type = 'BASE TABLE'
GROUP BY table_schema
ORDER BY table_schema;
