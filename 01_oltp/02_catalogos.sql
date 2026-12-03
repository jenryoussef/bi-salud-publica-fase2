-- Catalogos y estructura del hospital (OLTP)
-- Generado por generar_datos.py (semilla 2026). No editar a mano.

-- estado: 24 filas
INSERT INTO oltp.estado (id_estado, nombre) VALUES
  (1, 'Amazonas'),
  (2, 'Anzoátegui'),
  (3, 'Apure'),
  (4, 'Aragua'),
  (5, 'Barinas'),
  (6, 'Bolívar'),
  (7, 'Carabobo'),
  (8, 'Cojedes'),
  (9, 'Delta Amacuro'),
  (10, 'Distrito Capital'),
  (11, 'Falcón'),
  (12, 'Guárico'),
  (13, 'Lara'),
  (14, 'Mérida'),
  (15, 'Miranda'),
  (16, 'Monagas'),
  (17, 'Nueva Esparta'),
  (18, 'Portuguesa'),
  (19, 'Sucre'),
  (20, 'Táchira'),
  (21, 'Trujillo'),
  (22, 'Vargas'),
  (23, 'Yaracuy'),
  (24, 'Zulia');

-- ciudad: 18 filas
INSERT INTO oltp.ciudad (id_ciudad, nombre, id_estado) VALUES
  (1, 'Puerto Ayacucho', 1),
  (2, 'Barcelona', 2),
  (3, 'Puerto La Cruz', 2),
  (4, 'San Fernando de Apure', 3),
  (5, 'Maracay', 4),
  (6, 'Ciudad Bolívar', 6),
  (7, 'Puerto Ordaz', 6),
  (8, 'Valencia', 7),
  (9, 'Caracas', 10),
  (10, 'Barquisimeto', 13),
  (11, 'Los Teques', 15),
  (12, 'Guarenas', 15),
  (13, 'Cumaná', 19),
  (14, 'Carúpano', 19),
  (15, 'La Guaira', 22),
  (16, 'San Felipe', 23),
  (17, 'Maracaibo', 24),
  (18, 'Cabimas', 24);

-- tipo_provee: 3 filas
INSERT INTO oltp.tipo_provee (id_tipo, descripcion) VALUES
  (1, 'Laboratorio'),
  (2, 'Distribuidor'),
  (3, 'Equipos médicos');

-- provee: 10 filas
INSERT INTO oltp.provee (id_provee, nombre, rif, telefono, fax, id_tipo, id_ciudad, direccion) VALUES
  (1, 'Laboratorios Andes C.A.', 'J-30111111-1', '0212-5551007', '0212-5562007', 1, 9, 'Zona Industrial, galpón 1'),
  (2, 'FarmaVida C.A.', 'J-30222222-2', '0212-5551014', '0212-5562014', 1, 8, 'Zona Industrial, galpón 2'),
  (3, 'BioSalud C.A.', 'J-30333333-3', '0212-5551021', '0212-5562021', 1, 17, 'Zona Industrial, galpón 3'),
  (4, 'Química del Caribe C.A.', 'J-30444444-4', '0212-5551028', '0212-5562028', 1, 10, 'Zona Industrial, galpón 4'),
  (5, 'MedPharma C.A.', 'J-30555555-5', '0212-5551035', '0212-5562035', 1, 5, 'Zona Industrial, galpón 5'),
  (6, 'Laboratorios Orinoco C.A.', 'J-30666666-6', '0212-5551042', '0212-5562042', 1, 11, 'Zona Industrial, galpón 6'),
  (7, 'Vitalis Farma C.A.', 'J-30777777-7', '0212-5551049', '0212-5562049', 1, 3, 'Zona Industrial, galpón 7'),
  (8, 'NovaCura C.A.', 'J-30888888-8', '0212-5551056', '0212-5562056', 1, 9, 'Zona Industrial, galpón 8'),
  (9, 'Distribuidora Médica Central C.A.', 'J-30999999-9', '0212-5551063', NULL, 2, 8, 'Av. Principal, local 9'),
  (10, 'Equipos Clínicos de Venezuela C.A.', 'J-31111110-0', '0212-5551070', NULL, 3, 9, 'Av. Principal, local 10');

-- especialidad: 10 filas
INSERT INTO oltp.especialidad (id_especialidad, descripcion) VALUES
  (1, 'Cardiología'),
  (2, 'Cirugía'),
  (3, 'Dermatología'),
  (4, 'Endocrinología'),
  (5, 'Gastroenterología'),
  (6, 'Neurología'),
  (7, 'Pediatría'),
  (8, 'Psiquiatría'),
  (9, 'Radioterapia'),
  (10, 'Traumatología');

-- sx: 2 filas
INSERT INTO oltp.sx (id_sx, descripcion) VALUES
  (1, 'Masculino'),
  (2, 'Femenino');

-- estado_civil: 4 filas
INSERT INTO oltp.estado_civil (id_estado_civil, descripcion) VALUES
  (1, 'Soltero'),
  (2, 'Casado'),
  (3, 'Divorciado'),
  (4, 'Viudo');

-- medico: 10 filas
INSERT INTO oltp.medico (ci_medico, cod_colegio_medico, nombre, apellido, f_nacimiento, f_contratacion, id_sx, id_estado_civil, id_especialidad, id_ciudad) VALUES
  (11000001, 7001, 'Alejandro', 'Navarro', '1976-09-21', '2008-04-20', 1, 4, 1, 9),
  (11000002, 7002, 'Yolanda', 'Martínez', '1967-01-20', '2007-02-10', 2, 4, 2, 8),
  (11000003, 7003, 'Manuel', 'Rojas', '1981-06-07', '2017-05-12', 1, 4, 3, 17),
  (11000004, 7004, 'Alejandro', 'Hernández', '1962-09-18', '2014-05-15', 1, 3, 4, 10),
  (11000005, 7005, 'Gustavo', 'Salazar', '1971-08-14', '2007-07-19', 1, 4, 5, 5),
  (11000006, 7006, 'Fernando', 'Silva', '1976-10-16', '2017-09-09', 1, 4, 6, 9),
  (11000007, 7007, 'Rafael', 'Medina', '1984-03-27', '2006-12-17', 1, 1, 7, 11),
  (11000008, 7008, 'Beatriz', 'Castillo', '1964-08-08', '2008-11-23', 2, 4, 8, 9),
  (11000009, 7009, 'Carolina', 'Mendoza', '1981-05-18', '2021-12-16', 2, 4, 9, 8),
  (11000010, 7010, 'Eduardo', 'Navarro', '1986-05-01', '2006-03-21', 1, 4, 10, 9);

-- area: 10 filas
INSERT INTO oltp.area (id_area, id_especialidad, ci_medico_encargado, piso, pasillo) VALUES
  (1, 1, 11000001, 1, 4),
  (2, 2, 11000002, 2, 4),
  (3, 3, 11000003, 3, 4),
  (4, 4, 11000004, 4, 4),
  (5, 5, 11000005, 5, 4),
  (6, 6, 11000006, 6, 4),
  (7, 7, 11000007, 7, 4),
  (8, 8, 11000008, 8, 4),
  (9, 9, 11000009, 9, 4),
  (10, 10, 11000010, 10, 4);

-- tiene: 6 filas
INSERT INTO oltp.tiene (ci_medico, id_especialidad, anos_experiencia) VALUES
  (11000001, 4, 6),
  (11000002, 5, 4),
  (11000004, 1, 3),
  (11000006, 8, 5),
  (11000007, 3, 2),
  (11000010, 2, 7);

-- trabaja: 10 filas
INSERT INTO oltp.trabaja (id_medico, id_area, f_inicio, f_fin) VALUES
  (11000001, 1, '2008-04-20', NULL),
  (11000002, 2, '2007-02-10', NULL),
  (11000003, 3, '2017-05-12', NULL),
  (11000004, 4, '2014-05-15', NULL),
  (11000005, 5, '2007-07-19', NULL),
  (11000006, 6, '2017-09-09', NULL),
  (11000007, 7, '2006-12-17', NULL),
  (11000008, 8, '2008-11-23', NULL),
  (11000009, 9, '2021-12-16', NULL),
  (11000010, 10, '2006-03-21', NULL);

-- personal_sanitario: 10 filas
INSERT INTO oltp.personal_sanitario (ci_personal, nombre, apellido, funcion, id_area) VALUES
  (13000001, 'Andrea', 'López', 'Enfermera jefe', 1),
  (13000002, 'Beatriz', 'Castillo', 'Enfermero', 2),
  (13000003, 'Mariana', 'Salazar', 'Anestesiólogo', 3),
  (13000004, 'Eduardo', 'Morales', 'Instrumentista', 4),
  (13000005, 'Luisa', 'Castillo', 'Técnico radiólogo', 5),
  (13000006, 'Yolanda', 'García', 'Auxiliar de enfermería', 6),
  (13000007, 'Beatriz', 'Pérez', 'Circulante', 7),
  (13000008, 'Beatriz', 'Rojas', 'Terapista respiratorio', 8),
  (13000009, 'Jorge', 'Paredes', 'Técnico de laboratorio', 9),
  (13000010, 'Gabriela', 'Castillo', 'Paramédico', 10);

-- cama: 40 filas
INSERT INTO oltp.cama (id_number_cama, id_area_hospital) VALUES
  (101, 1),
  (102, 1),
  (103, 1),
  (104, 1),
  (201, 2),
  (202, 2),
  (203, 2),
  (204, 2),
  (301, 3),
  (302, 3),
  (303, 3),
  (304, 3),
  (401, 4),
  (402, 4),
  (403, 4),
  (404, 4),
  (501, 5),
  (502, 5),
  (503, 5),
  (504, 5),
  (601, 6),
  (602, 6),
  (603, 6),
  (604, 6),
  (701, 7),
  (702, 7),
  (703, 7),
  (704, 7),
  (801, 8),
  (802, 8),
  (803, 8),
  (804, 8),
  (901, 9),
  (902, 9),
  (903, 9),
  (904, 9),
  (1001, 10),
  (1002, 10),
  (1003, 10),
  (1004, 10);

-- medicina: 20 filas
INSERT INTO oltp.medicina (id_medicina, nombre, presentacion, posologia, efectos_secundarios, id_provee) VALUES
  (1, 'Atenolol', 'Tabletas 50 mg', '1 tableta cada 24 horas', 'Bradicardia, fatiga, mareo', 1),
  (2, 'Enalapril', 'Tabletas 10 mg', '1 tableta cada 12 horas', 'Tos seca, hipotensión', 2),
  (3, 'Metformina', 'Tabletas 850 mg', '1 tableta cada 12 horas con las comidas', 'Náuseas, diarrea', 3),
  (4, 'Insulina glargina', 'Solución inyectable 100 UI/ml', 'Dosis nocturna según glicemia', 'Hipoglicemia, aumento de peso', 4),
  (5, 'Levotiroxina', 'Tabletas 100 mcg', '1 tableta en ayunas', 'Palpitaciones, insomnio', 5),
  (6, 'Omeprazol', 'Cápsulas 20 mg', '1 cápsula en ayunas', 'Cefalea, dolor abdominal', 6),
  (7, 'Pantoprazol', 'Tabletas 40 mg', '1 tableta en ayunas', 'Diarrea, cefalea', 7),
  (8, 'Ibuprofeno', 'Tabletas 400 mg', '1 tableta cada 8 horas', 'Gastritis, mareo', 8),
  (9, 'Diclofenaco', 'Tabletas 50 mg', '1 tableta cada 12 horas', 'Irritación gástrica, edema', 1),
  (10, 'Acetaminofén', 'Tabletas 500 mg', '1 tableta cada 6 horas', 'Reacción cutánea (rara)', 2),
  (11, 'Amoxicilina', 'Cápsulas 500 mg', '1 cápsula cada 8 horas', 'Diarrea, erupción cutánea', 3),
  (12, 'Salbutamol', 'Inhalador 100 mcg', '2 inhalaciones cada 6 horas', 'Temblor, taquicardia', 4),
  (13, 'Prednisona', 'Tabletas 20 mg', '1 tableta cada 24 horas', 'Retención de líquidos, insomnio', 5),
  (14, 'Sertralina', 'Tabletas 50 mg', '1 tableta cada 24 horas', 'Náuseas, somnolencia', 6),
  (15, 'Clonazepam', 'Tabletas 2 mg', '1/2 tableta cada 12 horas', 'Somnolencia, mareo', 7),
  (16, 'Carbamazepina', 'Tabletas 200 mg', '1 tableta cada 12 horas', 'Mareo, visión borrosa', 8),
  (17, 'Tamoxifeno', 'Tabletas 20 mg', '1 tableta cada 24 horas', 'Sofocos, náuseas', 1),
  (18, 'Hidrocortisona', 'Crema 1%', 'Aplicar cada 12 horas', 'Irritación local', 2),
  (19, 'Loratadina', 'Tabletas 10 mg', '1 tableta cada 24 horas', 'Somnolencia, boca seca', 3),
  (20, 'Sales de rehidratación oral', 'Sobres', '1 sobre en 1 litro de agua, a demanda', 'Náuseas', 4);

-- diagn: 30 filas
INSERT INTO oltp.diagn (id_diagn, tipo, nombre, descripcion, costo) VALUES
  (1, 'CARDIOVASCULAR', 'HIPERTENSION ARTERIAL', 'Diagnóstico de hipertension arterial', 880.00),
  (2, 'CARDIOVASCULAR', 'INSUFICIENCIA CARDIACA', 'Diagnóstico de insuficiencia cardiaca', 510.00),
  (3, 'CARDIOVASCULAR', 'ARRITMIA CARDIACA', 'Diagnóstico de arritmia cardiaca', 560.00),
  (4, 'QUIRURGICO', 'APENDICITIS AGUDA', 'Diagnóstico de apendicitis aguda', 600.00),
  (5, 'QUIRURGICO', 'HERNIA INGUINAL', 'Diagnóstico de hernia inguinal', 970.00),
  (6, 'QUIRURGICO', 'COLELITIASIS', 'Diagnóstico de colelitiasis', 1190.00),
  (7, 'DERMATOLOGICO', 'DERMATITIS ATOPICA', 'Diagnóstico de dermatitis atopica', 540.00),
  (8, 'DERMATOLOGICO', 'PSORIASIS', 'Diagnóstico de psoriasis', 300.00),
  (9, 'DERMATOLOGICO', 'ACNE SEVERO', 'Diagnóstico de acne severo', 340.00),
  (10, 'ENDOCRINO', 'DIABETES MELLITUS TIPO 2', 'Diagnóstico de diabetes mellitus tipo 2', 600.00),
  (11, 'ENDOCRINO', 'HIPOTIROIDISMO', 'Diagnóstico de hipotiroidismo', 450.00),
  (12, 'ENDOCRINO', 'OBESIDAD', 'Diagnóstico de obesidad', 320.00),
  (13, 'DIGESTIVO', 'GASTRITIS CRONICA', 'Diagnóstico de gastritis cronica', 640.00),
  (14, 'DIGESTIVO', 'ENFERMEDAD POR REFLUJO GASTROESOFAGICO', 'Diagnóstico de enfermedad por reflujo gastroesofagico', 300.00),
  (15, 'INFECCIOSO', 'FIEBRE AMARILLA', 'Diagnóstico de fiebre amarilla', 1460.00),
  (16, 'INFECCIOSO', 'EBOLA', 'Diagnóstico de ebola', 1590.00),
  (17, 'NEUROLOGICO', 'MIGRAÑA', 'Diagnóstico de migraña', 470.00),
  (18, 'NEUROLOGICO', 'EPILEPSIA', 'Diagnóstico de epilepsia', 1300.00),
  (19, 'NEUROLOGICO', 'ACCIDENTE CEREBROVASCULAR ISQUEMICO', 'Diagnóstico de accidente cerebrovascular isquemico', 1760.00),
  (20, 'PEDIATRICO', 'BRONQUIOLITIS', 'Diagnóstico de bronquiolitis', 650.00),
  (21, 'RESPIRATORIO', 'ASMA', 'Diagnóstico de asma', 470.00),
  (22, 'PEDIATRICO', 'DESHIDRATACION', 'Diagnóstico de deshidratacion', 240.00),
  (23, 'MENTAL', 'TRASTORNO DE ANSIEDAD', 'Diagnóstico de trastorno de ansiedad', 300.00),
  (24, 'MENTAL', 'DEPRESION MAYOR', 'Diagnóstico de depresion mayor', 750.00),
  (25, 'ONCOLOGICO', 'CANCER DE MAMA', 'Diagnóstico de cancer de mama', 1750.00),
  (26, 'ONCOLOGICO', 'CANCER DE PROSTATA', 'Diagnóstico de cancer de prostata', 1640.00),
  (27, 'MUSCULOESQUELETICO', 'FRACTURA DE FEMUR', 'Diagnóstico de fractura de femur', 1230.00),
  (28, 'MUSCULOESQUELETICO', 'ARTRITIS REUMATOIDE', 'Diagnóstico de artritis reumatoide', 970.00),
  (29, 'MUSCULOESQUELETICO', 'OSTEOPOROSIS', 'Diagnóstico de osteoporosis', 740.00),
  (30, 'INFECCIOSO', 'CHIKUNGUÑA', 'Diagnóstico de chikunguña', 520.00);

-- tratamiento: 12 filas
INSERT INTO oltp.tratamiento (id_tratamiento, descripcion, costo) VALUES
  (1, 'Control de presión arterial', 900.00),
  (2, 'Manejo de diabetes', 1400.00),
  (3, 'Reemplazo hormonal tiroideo', 700.00),
  (4, 'Protección gástrica', 500.00),
  (5, 'Analgesia y antiinflamatorio', 450.00),
  (6, 'Antibioticoterapia', 600.00),
  (7, 'Control de asma', 750.00),
  (8, 'Manejo de ansiedad y depresión', 1100.00),
  (9, 'Control de epilepsia', 950.00),
  (10, 'Hormonoterapia oncológica', 2800.00),
  (11, 'Tratamiento dermatológico', 650.00),
  (12, 'Rehidratación y control febril', 400.00);

-- aplica: 21 filas
INSERT INTO oltp.aplica (id_medicina, id_tratamiento, cant_dias, f_inicio, f_fin) VALUES
  (1, 1, 30, NULL, NULL),
  (2, 1, 30, NULL, NULL),
  (3, 2, 30, NULL, NULL),
  (4, 2, 30, NULL, NULL),
  (5, 3, 60, NULL, NULL),
  (6, 4, 14, NULL, NULL),
  (7, 4, 14, NULL, NULL),
  (8, 5, 7, NULL, NULL),
  (9, 5, 7, NULL, NULL),
  (10, 5, 7, NULL, NULL),
  (11, 6, 7, NULL, NULL),
  (12, 7, 14, NULL, NULL),
  (13, 7, 14, NULL, NULL),
  (14, 8, 45, NULL, NULL),
  (15, 8, 45, NULL, NULL),
  (16, 9, 60, NULL, NULL),
  (17, 10, 90, NULL, NULL),
  (18, 11, 21, NULL, NULL),
  (19, 11, 21, NULL, NULL),
  (20, 12, 5, NULL, NULL),
  (10, 12, 5, NULL, NULL);

-- intervencion: 14 filas
INSERT INTO oltp.intervencion (id_intervencion, descripcion, tipo) VALUES
  (1, 'Apendicectomía', 'QUIRURGICA'),
  (2, 'Herniorrafia inguinal', 'QUIRURGICA'),
  (3, 'Colecistectomía laparoscópica', 'QUIRURGICA'),
  (4, 'Cateterismo cardíaco', 'QUIRURGICA'),
  (5, 'Colocación de marcapasos', 'QUIRURGICA'),
  (6, 'Endoscopia digestiva alta', 'ENDOSCOPICA'),
  (7, 'Reducción de fractura de fémur', 'QUIRURGICA'),
  (8, 'Artroscopia de rodilla', 'QUIRURGICA'),
  (9, 'Sesión de radioterapia externa', 'ONCOLOGICA'),
  (10, 'Biopsia de piel', 'AMBULATORIA'),
  (11, 'Punción lumbar', 'AMBULATORIA'),
  (12, 'Tiroidectomía', 'QUIRURGICA'),
  (13, 'Terapia electroconvulsiva', 'AMBULATORIA'),
  (14, 'Drenaje torácico', 'QUIRURGICA');

-- aseguradora: 7 filas
INSERT INTO oltp.aseguradora (id_aseguradora, nombre) VALUES
  (1, 'CARACAS'),
  (2, 'CONSTITUCION'),
  (3, 'MERCANTIL'),
  (4, 'QUALITAS'),
  (5, 'RESCARVEN'),
  (6, 'SANITAS'),
  (7, 'VENEZOLANA');

-- enfermedad: 4 filas
INSERT INTO oltp.enfermedad (id_enfermedad, nombre, id_diagn) VALUES
  (1, 'EBOLA', 16),
  (2, 'FIEBRE AMARILLA', 15),
  (3, 'CHIKUNGUÑA', 30),
  (4, 'ASMA', 21);
