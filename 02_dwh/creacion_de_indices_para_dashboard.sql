-- =============================================================================
-- INDICES DE NEGOCIO (para acelerar lookups de pentaho en dimensiones)
-- ============================================================================
CREATE INDEX idx_dim_paciente_cedula ON dwh.dim_paciente(cedula);
CREATE INDEX idx_dim_medico_cedula ON dwh.dim_medico(cedula);
CREATE INDEX idx_dim_personal_ci ON dwh.dim_personal_sanit(ci_personal);
CREATE INDEX idx_dim_area_id ON dwh.dim_area(id_area);
CREATE INDEX idx_dim_poliza_nro ON dwh.dim_poliza(nro_poliza);
CREATE INDEX idx_dim_historia_nro ON dwh.dim_historia_medica(nro_historia);
CREATE INDEX idx_dim_diagnostico_id ON dwh.dim_diagnostico(id_diagnostico);
CREATE INDEX idx_dim_intervencion_id ON dwh.dim_intervencion(id_intervencion);
CREATE INDEX idx_dim_tratamiento_id ON dwh.dim_tratamiento(id_tratamiento);
CREATE INDEX idx_dim_medicamento_id ON dwh.dim_medicamento(id_medicina);
CREATE INDEX idx_dim_proveedor_id ON dwh.dim_proveedor(id_proveedor);

-- ============================================================================
-- INDICES EN CLAVES FORANEAS DE HECHOS (para acelerar consultas del dashboard)
-- =================================================================================
CREATE INDEX idx_fact_fact_paciente ON dwh.fact_facturacion(sk_dim_paciente);
CREATE INDEX idx_fact_fact_fecha ON dwh.fact_facturacion(sk_dim_fecha_facturacion);
 CREATE INDEX idx_fact_fact_area ON dwh.fact_facturacion(sk_dim_area);
CREATE INDEX idx_fact_fact_estado ON dwh.fact_facturacion(sk_dim_estado_factura);
CREATE INDEX idx_fact_fact_poliza ON dwh.fact_facturacion(sk_dim_poliza);

CREATE INDEX idx_fact_interv_fecha ON dwh.fact_intervencion(sk_dim_fecha_practica);
CREATE INDEX idx_fact_diag_fecha ON dwh.fact_diagnostico(sk_dim_fecha_elaboracion);
CREATE INDEX idx_fact_trat_fecha ON dwh.fact_tratamiento(sk_dim_fecha_elaboracion_pres);