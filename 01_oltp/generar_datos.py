#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
Hospital SanaSalud - Fase 2
generar_datos.py : genera los scripts SQL con los datos de prueba del OLTP.

Uso:
    python generar_datos.py <carpeta_con_los_3_archivos> <carpeta_de_salida>

Lee   : EPIDEMIOLOGIA.txt, HISTORIAS_MEDICAS.csv, POLIZAS_DE_SEGUROS.csv
Escribe: 02_catalogos.sql
         03_datos_1_pacientes_y_archivos.sql
         04_datos_2_ingresos_y_servicios.sql
         05_datos_3_facturacion.sql

La semilla es fija (SEED): cada ejecucion produce EXACTAMENTE los mismos datos.

Reglas que se respetan (informe Fase 1):
  - Los 26 pacientes de los CSV existen en PAC (S-02) + 4 pacientes nuevos.
  - Una factura por servicio (S-07), sin pagos parciales.
  - Cliente de la factura: poliza PRINCIPAL aprobada; si no, SECUNDARIA
    aprobada; si no, la persona (S-10).
  - Egreso solo en intervenciones (gasto de equipos + honorarios); en
    diagnosticos y tratamientos queda NULL (S-08).
  - Los archivos se cargan ya normalizados en el OLTP (espacios, 'NI',
    puntos de miles, tension separada, nulos -> DESCONOCIDO / NULL).
"""
import csv
import datetime as dt
import math
import os
import random
import re
import sys
import unicodedata
from collections import defaultdict

CARPETA_ARCHIVOS = sys.argv[1] if len(sys.argv) > 1 else "."
CARPETA_SALIDA = sys.argv[2] if len(sys.argv) > 2 else "."

SEED = 2026
rnd = random.Random(SEED)

# Ventana de 12 meses de servicios y fecha de corte (la antiguedad de las
# facturas pendientes se mide contra F_CORTE).
F_INICIO_DATOS = dt.date(2025, 12, 1)
F_CORTE = dt.date(2026, 11, 30)

N_INGRESOS, N_HOSPITALIZADOS = 100, 45
N_DIAGNOSTICOS, N_PRESCRIPCIONES, N_INTERVENCIONES = 120, 120, 60
N_EFECTOS = 40


# ----------------------------------------------------------------------
# Utilidades
# ----------------------------------------------------------------------
def sin_acentos_mayus(s):
    s = unicodedata.normalize("NFD", s)
    s = "".join(c for c in s if unicodedata.category(c) != "Mn")
    return re.sub(r"\s+", " ", s.strip().upper())


def lit(v):
    """Convierte un valor Python en literal SQL."""
    if v is None:
        return "NULL"
    if isinstance(v, bool):
        return "TRUE" if v else "FALSE"
    if isinstance(v, int):
        return str(v)
    if isinstance(v, float):
        return f"{v:.2f}"
    if isinstance(v, dt.date):
        return f"'{v.isoformat()}'"
    return "'" + str(v).replace("'", "''") + "'"


def insertar(tabla, columnas, filas, trozo=40):
    partes = []
    for i in range(0, len(filas), trozo):
        valores = ",\n  ".join(
            "(" + ", ".join(lit(x) for x in f) + ")" for f in filas[i:i + trozo]
        )
        partes.append(
            f"INSERT INTO oltp.{tabla} ({', '.join(columnas)}) VALUES\n  {valores};"
        )
    return f"-- {tabla}: {len(filas)} filas\n" + "\n".join(partes) + "\n"


def escribir(nombre, titulo, bloques):
    ruta = os.path.join(CARPETA_SALIDA, nombre)
    with open(ruta, "w", encoding="utf-8", newline="\n") as f:
        f.write(f"-- {titulo}\n")
        f.write(f"-- Generado por generar_datos.py (semilla {SEED}). No editar a mano.\n\n")
        f.write("\n".join(bloques))
    print("OK", nombre)


def fecha_entre(a, b):
    return a + dt.timedelta(days=rnd.randint(0, (b - a).days))


# ----------------------------------------------------------------------
# Lectura y limpieza de los tres archivos
# ----------------------------------------------------------------------
def leer_csv(nombre):
    ruta = os.path.join(CARPETA_ARCHIVOS, nombre)
    with open(ruta, encoding="utf-8-sig", newline="") as f:
        filas = list(csv.reader(f, delimiter=";"))
    cab = [c.strip() for c in filas[0]]
    out = []
    for fila in filas[1:]:
        campos = [c.strip() for c in fila]
        if not any(campos):                 # fila totalmente vacia -> se descarta
            continue
        out.append(dict(zip(cab, campos)))
    return out


def si_no(v):
    v = v.strip().upper()
    return v if v in ("SI", "NO") else "DESCONOCIDO"


def si_no_ne(v):
    v = v.strip().upper()
    return v if v in ("SI", "NO") else "NO ESPECIFICADO"      # 'NI' -> NO ESPECIFICADO


historias_csv = leer_csv("HISTORIAS_MEDICAS.csv")
polizas_csv = leer_csv("POLIZAS_DE_SEGUROS.csv")

epi_txt = []
with open(os.path.join(CARPETA_ARCHIVOS, "EPIDEMIOLOGIA.txt"), encoding="utf-8-sig") as f:
    lineas = [l.rstrip("\r\n") for l in f if l.strip()]
for l in lineas[1:]:                         # la primera linea es el encabezado
    m = re.match(r"^(\S.*?)\s+([\d.]+)\s+(\S+)\s+(\d+)\s+(\w+)\s*$", l)
    if not m:
        raise SystemExit(f"Linea no reconocida en EPIDEMIOLOGIA.txt: {l!r}")
    epi_txt.append(m.groups())

# ----------------------------------------------------------------------
# Catalogos
# ----------------------------------------------------------------------
ESTADOS = ["Amazonas", "Anzoátegui", "Apure", "Aragua", "Barinas", "Bolívar", "Carabobo",
           "Cojedes", "Delta Amacuro", "Distrito Capital", "Falcón", "Guárico", "Lara",
           "Mérida", "Miranda", "Monagas", "Nueva Esparta", "Portuguesa", "Sucre",
           "Táchira", "Trujillo", "Vargas", "Yaracuy", "Zulia"]
ID_ESTADO = {n: i + 1 for i, n in enumerate(ESTADOS)}
ID_ESTADO_NORM = {sin_acentos_mayus(n): i for n, i in ID_ESTADO.items()}

CIUDADES_POR_ESTADO = {
    "Amazonas": ["Puerto Ayacucho"], "Anzoátegui": ["Barcelona", "Puerto La Cruz"],
    "Apure": ["San Fernando de Apure"], "Aragua": ["Maracay"],
    "Bolívar": ["Ciudad Bolívar", "Puerto Ordaz"], "Carabobo": ["Valencia"],
    "Distrito Capital": ["Caracas"], "Lara": ["Barquisimeto"],
    "Miranda": ["Los Teques", "Guarenas"], "Sucre": ["Cumaná", "Carúpano"],
    "Vargas": ["La Guaira"], "Yaracuy": ["San Felipe"], "Zulia": ["Maracaibo", "Cabimas"],
}
ciudades, ID_CIUDAD, ESTADO_DE_CIUDAD = [], {}, {}
for est, lista in CIUDADES_POR_ESTADO.items():
    for c in lista:
        cid = len(ciudades) + 1
        ciudades.append((cid, c, ID_ESTADO[est]))
        ID_CIUDAD[c] = cid
        ESTADO_DE_CIUDAD[c] = est

ESPECIALIDADES = ["Cardiología", "Cirugía", "Dermatología", "Endocrinología",
                  "Gastroenterología", "Neurología", "Pediatría", "Psiquiatría",
                  "Radioterapia", "Traumatología"]                     # RN-01

SEXOS = [(1, "Masculino"), (2, "Femenino")]
ESTADOS_CIVILES = [(1, "Soltero"), (2, "Casado"), (3, "Divorciado"), (4, "Viudo")]
TIPOS_PROVEE = [(1, "Laboratorio"), (2, "Distribuidor"), (3, "Equipos médicos")]

NOMBRES_M = ["Carlos", "José", "Luis", "Miguel", "Andrés", "Pedro", "Jorge", "Rafael",
             "Daniel", "Eduardo", "Alejandro", "Gustavo", "Ricardo", "Fernando", "Héctor", "Manuel"]
NOMBRES_F = ["María", "Ana", "Carmen", "Luisa", "Gabriela", "Daniela", "Valentina", "Rosa",
             "Patricia", "Sofía", "Isabel", "Andrea", "Carolina", "Mariana", "Yolanda", "Beatriz"]
APELLIDOS = ["González", "Rodríguez", "Pérez", "Martínez", "Hernández", "García", "López",
             "Ramírez", "Torres", "Díaz", "Morales", "Rojas", "Mendoza", "Silva", "Castillo",
             "Vargas", "Fernández", "Salazar", "Rivas", "Navarro", "Parra", "Medina",
             "Ortega", "Paredes", "Linares"]

LABORATORIOS = ["Laboratorios Andes C.A.", "FarmaVida C.A.", "BioSalud C.A.",
                "Química del Caribe C.A.", "MedPharma C.A.", "Laboratorios Orinoco C.A.",
                "Vitalis Farma C.A.", "NovaCura C.A."]
OTROS_PROVEEDORES = [("Distribuidora Médica Central C.A.", 2), ("Equipos Clínicos de Venezuela C.A.", 3)]
CIUDADES_PROVEE = ["Caracas", "Valencia", "Maracaibo", "Barquisimeto", "Maracay",
                   "Los Teques", "Puerto La Cruz", "Caracas", "Valencia", "Caracas"]

# (id, nombre, presentacion, posologia, efectos esperados)
MEDICINAS = [
    (1, "Atenolol", "Tabletas 50 mg", "1 tableta cada 24 horas", "Bradicardia, fatiga, mareo"),
    (2, "Enalapril", "Tabletas 10 mg", "1 tableta cada 12 horas", "Tos seca, hipotensión"),
    (3, "Metformina", "Tabletas 850 mg", "1 tableta cada 12 horas con las comidas", "Náuseas, diarrea"),
    (4, "Insulina glargina", "Solución inyectable 100 UI/ml", "Dosis nocturna según glicemia", "Hipoglicemia, aumento de peso"),
    (5, "Levotiroxina", "Tabletas 100 mcg", "1 tableta en ayunas", "Palpitaciones, insomnio"),
    (6, "Omeprazol", "Cápsulas 20 mg", "1 cápsula en ayunas", "Cefalea, dolor abdominal"),
    (7, "Pantoprazol", "Tabletas 40 mg", "1 tableta en ayunas", "Diarrea, cefalea"),
    (8, "Ibuprofeno", "Tabletas 400 mg", "1 tableta cada 8 horas", "Gastritis, mareo"),
    (9, "Diclofenaco", "Tabletas 50 mg", "1 tableta cada 12 horas", "Irritación gástrica, edema"),
    (10, "Acetaminofén", "Tabletas 500 mg", "1 tableta cada 6 horas", "Reacción cutánea (rara)"),
    (11, "Amoxicilina", "Cápsulas 500 mg", "1 cápsula cada 8 horas", "Diarrea, erupción cutánea"),
    (12, "Salbutamol", "Inhalador 100 mcg", "2 inhalaciones cada 6 horas", "Temblor, taquicardia"),
    (13, "Prednisona", "Tabletas 20 mg", "1 tableta cada 24 horas", "Retención de líquidos, insomnio"),
    (14, "Sertralina", "Tabletas 50 mg", "1 tableta cada 24 horas", "Náuseas, somnolencia"),
    (15, "Clonazepam", "Tabletas 2 mg", "1/2 tableta cada 12 horas", "Somnolencia, mareo"),
    (16, "Carbamazepina", "Tabletas 200 mg", "1 tableta cada 12 horas", "Mareo, visión borrosa"),
    (17, "Tamoxifeno", "Tabletas 20 mg", "1 tableta cada 24 horas", "Sofocos, náuseas"),
    (18, "Hidrocortisona", "Crema 1%", "Aplicar cada 12 horas", "Irritación local"),
    (19, "Loratadina", "Tabletas 10 mg", "1 tableta cada 24 horas", "Somnolencia, boca seca"),
    (20, "Sales de rehidratación oral", "Sobres", "1 sobre en 1 litro de agua, a demanda", "Náuseas"),
]
LAB_DE_MEDICINA = {m[0]: ((m[0] - 1) % 8) + 1 for m in MEDICINAS}     # 8 laboratorios

# (id, descripcion, costo VES, dias estandar, medicinas)
TRATAMIENTOS = [
    (1, "Control de presión arterial", 900, 30, [1, 2]),
    (2, "Manejo de diabetes", 1400, 30, [3, 4]),
    (3, "Reemplazo hormonal tiroideo", 700, 60, [5]),
    (4, "Protección gástrica", 500, 14, [6, 7]),
    (5, "Analgesia y antiinflamatorio", 450, 7, [8, 9, 10]),
    (6, "Antibioticoterapia", 600, 7, [11]),
    (7, "Control de asma", 750, 14, [12, 13]),
    (8, "Manejo de ansiedad y depresión", 1100, 45, [14, 15]),
    (9, "Control de epilepsia", 950, 60, [16]),
    (10, "Hormonoterapia oncológica", 2800, 90, [17]),
    (11, "Tratamiento dermatológico", 650, 21, [18, 19]),
    (12, "Rehidratación y control febril", 400, 5, [20, 10]),
]
TRAT_POR_ESPECIALIDAD = {1: [1], 2: [6, 5], 3: [11], 4: [2, 3], 5: [4, 6, 12], 6: [9, 5],
                         7: [7, 12, 6], 8: [8], 9: [10, 5], 10: [5, 6]}

# (nombre, tipo, especialidad, costo_min, costo_max, peso)
DIAGNOSTICOS = [
    ("HIPERTENSION ARTERIAL", "CARDIOVASCULAR", 1, 300, 900, 1),
    ("INSUFICIENCIA CARDIACA", "CARDIOVASCULAR", 1, 500, 1600, 1),
    ("ARRITMIA CARDIACA", "CARDIOVASCULAR", 1, 450, 1400, 1),
    ("APENDICITIS AGUDA", "QUIRURGICO", 2, 600, 1500, 1),
    ("HERNIA INGUINAL", "QUIRURGICO", 2, 400, 1100, 1),
    ("COLELITIASIS", "QUIRURGICO", 2, 450, 1200, 1),
    ("DERMATITIS ATOPICA", "DERMATOLOGICO", 3, 200, 600, 1),
    ("PSORIASIS", "DERMATOLOGICO", 3, 250, 700, 1),
    ("ACNE SEVERO", "DERMATOLOGICO", 3, 150, 450, 1),
    ("DIABETES MELLITUS TIPO 2", "ENDOCRINO", 4, 350, 1000, 1),
    ("HIPOTIROIDISMO", "ENDOCRINO", 4, 300, 800, 1),
    ("OBESIDAD", "ENDOCRINO", 4, 250, 700, 1),
    ("GASTRITIS CRONICA", "DIGESTIVO", 5, 250, 750, 1),
    ("ENFERMEDAD POR REFLUJO GASTROESOFAGICO", "DIGESTIVO", 5, 280, 800, 1),
    ("FIEBRE AMARILLA", "INFECCIOSO", 5, 500, 1500, 3),
    ("EBOLA", "INFECCIOSO", 5, 900, 1800, 3),
    ("MIGRAÑA", "NEUROLOGICO", 6, 300, 900, 1),
    ("EPILEPSIA", "NEUROLOGICO", 6, 450, 1300, 1),
    ("ACCIDENTE CEREBROVASCULAR ISQUEMICO", "NEUROLOGICO", 6, 800, 1800, 1),
    ("BRONQUIOLITIS", "PEDIATRICO", 7, 250, 800, 1),
    ("ASMA", "RESPIRATORIO", 7, 250, 850, 3),
    ("DESHIDRATACION", "PEDIATRICO", 7, 150, 500, 1),
    ("TRASTORNO DE ANSIEDAD", "MENTAL", 8, 300, 900, 1),
    ("DEPRESION MAYOR", "MENTAL", 8, 350, 1000, 1),
    ("CANCER DE MAMA", "ONCOLOGICO", 9, 900, 1800, 1),
    ("CANCER DE PROSTATA", "ONCOLOGICO", 9, 900, 1800, 1),
    ("FRACTURA DE FEMUR", "MUSCULOESQUELETICO", 10, 500, 1400, 1),
    ("ARTRITIS REUMATOIDE", "MUSCULOESQUELETICO", 10, 350, 1000, 1),
    ("OSTEOPOROSIS", "MUSCULOESQUELETICO", 10, 300, 900, 1),
    ("CHIKUNGUÑA", "INFECCIOSO", 10, 350, 1100, 3),
]

# (descripcion, tipo, especialidad, requiere hospitalizacion, costo_min, costo_max,
#  duracion_min, duracion_max, riesgos posibles)
INTERVENCIONES = [
    ("Apendicectomía", "QUIRURGICA", 2, True, 12000, 22000, 45, 90, ["MEDIO"]),
    ("Herniorrafia inguinal", "QUIRURGICA", 2, True, 9000, 16000, 40, 80, ["BAJO", "MEDIO"]),
    ("Colecistectomía laparoscópica", "QUIRURGICA", 2, True, 18000, 32000, 60, 120, ["MEDIO"]),
    ("Cateterismo cardíaco", "QUIRURGICA", 1, True, 25000, 45000, 60, 150, ["MEDIO", "ALTO"]),
    ("Colocación de marcapasos", "QUIRURGICA", 1, True, 40000, 70000, 90, 180, ["ALTO"]),
    ("Endoscopia digestiva alta", "ENDOSCOPICA", 5, False, 4000, 8000, 20, 45, ["BAJO"]),
    ("Reducción de fractura de fémur", "QUIRURGICA", 10, True, 30000, 55000, 90, 210, ["ALTO"]),
    ("Artroscopia de rodilla", "QUIRURGICA", 10, True, 15000, 28000, 45, 100, ["MEDIO"]),
    ("Sesión de radioterapia externa", "ONCOLOGICA", 9, False, 6000, 12000, 20, 40, ["BAJO", "MEDIO"]),
    ("Biopsia de piel", "AMBULATORIA", 3, False, 2500, 5000, 15, 30, ["BAJO"]),
    ("Punción lumbar", "AMBULATORIA", 6, False, 3500, 7000, 20, 40, ["MEDIO"]),
    ("Tiroidectomía", "QUIRURGICA", 4, True, 28000, 50000, 90, 180, ["ALTO"]),
    ("Terapia electroconvulsiva", "AMBULATORIA", 8, False, 5000, 10000, 20, 45, ["MEDIO"]),
    ("Drenaje torácico", "QUIRURGICA", 7, True, 11000, 20000, 30, 70, ["MEDIO"]),
]

FUNCIONES_PERSONAL = ["Enfermera jefe", "Enfermero", "Anestesiólogo", "Instrumentista",
                      "Técnico radiólogo", "Auxiliar de enfermería", "Circulante",
                      "Terapista respiratorio", "Técnico de laboratorio", "Paramédico"]
EFECTOS = ["NAUSEAS", "CEFALEA", "MAREO", "ERUPCION CUTANEA", "SOMNOLENCIA", "DIARREA", "TAQUICARDIA"]
DEMORA_PAGO_ASEGURADORA = {"CARACAS": 35, "CONSTITUCION": 45, "MERCANTIL": 75, "QUALITAS": 25,
                           "RESCARVEN": 95, "SANITAS": 30, "VENEZOLANA": 60}

# ======================================================================
# PARTE 0 - CATALOGOS Y ESTRUCTURA DEL HOSPITAL
# ======================================================================
bloques0 = []
bloques0.append(insertar("estado", ["id_estado", "nombre"], [(ID_ESTADO[n], n) for n in ESTADOS]))
bloques0.append(insertar("ciudad", ["id_ciudad", "nombre", "id_estado"], ciudades))
bloques0.append(insertar("tipo_provee", ["id_tipo", "descripcion"], TIPOS_PROVEE))

provee = []
for i, nombre in enumerate(LABORATORIOS, start=1):
    provee.append((i, nombre, f"J-{30000000 + i * 111111:08d}-{i % 10}", f"0212-555{1000 + i * 7}",
                   f"0212-556{2000 + i * 7}", 1, ID_CIUDAD[CIUDADES_PROVEE[i - 1]],
                   f"Zona Industrial, galpón {i}"))
for j, (nombre, tipo) in enumerate(OTROS_PROVEEDORES):
    i = len(LABORATORIOS) + 1 + j
    provee.append((i, nombre, f"J-{30000000 + i * 111111:08d}-{i % 10}", f"0212-555{1000 + i * 7}",
                   None, tipo, ID_CIUDAD[CIUDADES_PROVEE[i - 1]], f"Av. Principal, local {i}"))
bloques0.append(insertar("provee", ["id_provee", "nombre", "rif", "telefono", "fax", "id_tipo",
                                    "id_ciudad", "direccion"], provee))
bloques0.append(insertar("especialidad", ["id_especialidad", "descripcion"],
                         [(i + 1, e) for i, e in enumerate(ESPECIALIDADES)]))
bloques0.append(insertar("sx", ["id_sx", "descripcion"], SEXOS))
bloques0.append(insertar("estado_civil", ["id_estado_civil", "descripcion"], ESTADOS_CIVILES))

# Medicos: uno por especialidad (10)
CI_MEDICO = {}
medicos = []
ciudades_medico = ["Caracas", "Valencia", "Maracaibo", "Barquisimeto", "Maracay",
                   "Caracas", "Los Teques", "Caracas", "Valencia", "Caracas"]
for esp in range(1, 11):
    ci = 11000000 + esp
    CI_MEDICO[esp] = ci
    sx = rnd.choice([1, 2])
    nombre = rnd.choice(NOMBRES_M if sx == 1 else NOMBRES_F)
    f_nac = dt.date(rnd.randint(1960, 1988), rnd.randint(1, 12), rnd.randint(1, 28))
    f_con = dt.date(rnd.randint(2005, 2022), rnd.randint(1, 12), rnd.randint(1, 28))
    medicos.append((ci, 7000 + esp, nombre, rnd.choice(APELLIDOS), f_nac, f_con, sx,
                    rnd.randint(1, 4), esp, ID_CIUDAD[ciudades_medico[esp - 1]]))
bloques0.append(insertar("medico", ["ci_medico", "cod_colegio_medico", "nombre", "apellido",
                                    "f_nacimiento", "f_contratacion", "id_sx", "id_estado_civil",
                                    "id_especialidad", "id_ciudad"], medicos))

# Areas: una por especialidad, un piso completo cada una (RN-02); jefe = el medico de la especialidad
areas = [(esp, esp, CI_MEDICO[esp], esp, 4) for esp in range(1, 11)]
bloques0.append(insertar("area", ["id_area", "id_especialidad", "ci_medico_encargado", "piso",
                                  "pasillo"], areas))

tiene = [(CI_MEDICO[1], 4, 6), (CI_MEDICO[2], 5, 4), (CI_MEDICO[4], 1, 3), (CI_MEDICO[6], 8, 5),
         (CI_MEDICO[7], 3, 2), (CI_MEDICO[10], 2, 7)]                    # RN-05
bloques0.append(insertar("tiene", ["ci_medico", "id_especialidad", "anos_experiencia"], tiene))

trabaja = [(m[0], m[8], m[5], None) for m in medicos]                    # (medico, area=esp, f_inicio, f_fin)
bloques0.append(insertar("trabaja", ["id_medico", "id_area", "f_inicio", "f_fin"], trabaja))

personal = []
for k in range(10):
    sx = rnd.choice([1, 2])
    personal.append((13000001 + k, rnd.choice(NOMBRES_M if sx == 1 else NOMBRES_F),
                     rnd.choice(APELLIDOS), FUNCIONES_PERSONAL[k], (k % 10) + 1))
bloques0.append(insertar("personal_sanitario", ["ci_personal", "nombre", "apellido", "funcion",
                                                 "id_area"], personal))
CI_PERSONAL = [p[0] for p in personal]

camas = [(piso * 100 + pas, piso) for piso in range(1, 11) for pas in range(1, 5)]   # 40 camas (RN-03)
bloques0.append(insertar("cama", ["id_number_cama", "id_area_hospital"], camas))

bloques0.append(insertar("medicina", ["id_medicina", "nombre", "presentacion", "posologia",
                                      "efectos_secundarios", "id_provee"],
                         [(m[0], m[1], m[2], m[3], m[4], LAB_DE_MEDICINA[m[0]]) for m in MEDICINAS]))

diagn_filas = []
for i, (nom, tipo, esp, cmin, cmax, peso) in enumerate(DIAGNOSTICOS, start=1):
    costo = float(rnd.randint(cmin // 10, cmax // 10) * 10)
    diagn_filas.append((i, tipo, nom, f"Diagnóstico de {nom.lower()}", costo))
bloques0.append(insertar("diagn", ["id_diagn", "tipo", "nombre", "descripcion", "costo"], diagn_filas))
COSTO_DIAGN = {f[0]: f[4] for f in diagn_filas}

bloques0.append(insertar("tratamiento", ["id_tratamiento", "descripcion", "costo"],
                         [(t[0], t[1], float(t[2])) for t in TRATAMIENTOS]))
COSTO_TRAT = {t[0]: float(t[2]) for t in TRATAMIENTOS}
DIAS_TRAT = {t[0]: t[3] for t in TRATAMIENTOS}
MEDS_TRAT = {t[0]: t[4] for t in TRATAMIENTOS}

aplica = [(med, t[0], t[3], None, None) for t in TRATAMIENTOS for med in t[4]]
bloques0.append(insertar("aplica", ["id_medicina", "id_tratamiento", "cant_dias", "f_inicio",
                                    "f_fin"], aplica))

bloques0.append(insertar("intervencion", ["id_intervencion", "descripcion", "tipo"],
                         [(i, x[0], x[1]) for i, x in enumerate(INTERVENCIONES, start=1)]))

# Aseguradoras: salen de la columna EMPRESA del CSV de polizas (S-07 / M-07)
empresas = sorted({p["EMPRESA"].strip().upper() for p in polizas_csv})
ID_ASEG = {e: i + 1 for i, e in enumerate(empresas)}
NOMBRE_ASEG = {i: e for e, i in ID_ASEG.items()}
bloques0.append(insertar("aseguradora", ["id_aseguradora", "nombre"],
                         [(i, e) for e, i in ID_ASEG.items()]))

# Enfermedades: salen del TXT, ya normalizadas, y se enlazan con DIAGN por nombre (M-11)
SINONIMOS_ENFERMEDAD = {"EBOLA": "EBOLA", "FIEMBRE_AMARILLA": "FIEBRE AMARILLA",
                        "FIEBRE_AMARILLA": "FIEBRE AMARILLA", "CHINGUNKUNYA": "CHIKUNGUÑA",
                        "CHIKUNGUNYA": "CHIKUNGUÑA", "ASMA": "ASMA"}
ID_DIAGN_POR_NOMBRE = {f[2]: f[0] for f in diagn_filas}
enfermedades = []
ID_ENFERMEDAD = {}
for _, _, enf, _, _ in epi_txt:
    canon = SINONIMOS_ENFERMEDAD[sin_acentos_mayus(enf)]
    if canon not in ID_ENFERMEDAD:
        ID_ENFERMEDAD[canon] = len(ID_ENFERMEDAD) + 1
        enfermedades.append((ID_ENFERMEDAD[canon], canon, ID_DIAGN_POR_NOMBRE.get(canon)))
bloques0.append(insertar("enfermedad", ["id_enfermedad", "nombre", "id_diagn"], enfermedades))

escribir("02_catalogos.sql", "Catalogos y estructura del hospital (OLTP)", bloques0)

# ======================================================================
# PARTE 1 - PACIENTES + los 3 archivos (polizas, historias, epidemiologia)
# ======================================================================
hist_por_ci = {int(float(h["CEDULA"])): h for h in historias_csv}
cedulas = sorted(hist_por_ci) + [20364227, 20364228, 20364229, 20364230]   # 26 del CSV + 4 nuevas

# Los pacientes se reparten sobre las ciudades de los estados del TXT (indicador 6)
ciudades_txt = ["Puerto Ayacucho", "Barcelona", "San Fernando de Apure", "Cumaná", "La Guaira",
                "San Felipe", "Maracaibo"]
otras_ciudades = ["Caracas", "Valencia", "Maracay", "Barquisimeto", "Los Teques", "Puerto Ordaz"]

pacientes, SEXO_PAC, CIUDAD_PAC = [], {}, {}
for idx, ci in enumerate(cedulas):
    sx = rnd.choice([1, 2])
    ciudad = ciudades_txt[idx % 7] if idx < 21 else rnd.choice(otras_ciudades)
    h = hist_por_ci.get(ci)
    if h:                                       # paciente con historia: datos desde el CSV
        edad = int(h["EDAD"])
        f_nac = dt.date(2014 - edad, rnd.randint(1, 12), rnd.randint(1, 28))
        sangre = h["TIPO_SANGRE"].strip().upper()
        hip, art = si_no(h["HIPERTENSO"]), si_no(h["ARTRITIS"])
        osteo, diab = si_no(h["OSTEOPOROSIS"]), si_no(h["DIABETES"])
    else:                                       # paciente nuevo (sin historia ni poliza)
        f_nac = dt.date(2026 - rnd.randint(25, 70), rnd.randint(1, 12), rnd.randint(1, 28))
        sangre = rnd.choice(["O+", "O-", "A+", "A-", "B+", "B-", "AB+", "AB-"])
        hip, art, osteo, diab = (rnd.choice(["SI", "NO"]) for _ in range(4))
    pacientes.append((ci, rnd.choice(NOMBRES_M if sx == 1 else NOMBRES_F), rnd.choice(APELLIDOS),
                      f_nac, sangre, "VENEZOLANA" if rnd.random() < 0.93 else "COLOMBIANA",
                      rnd.randint(1, 4), sx, ID_CIUDAD[ciudad], hip, art, osteo, diab))
    SEXO_PAC[ci], CIUDAD_PAC[ci] = sx, ciudad

bloques1 = [insertar("pac", ["ci_pac", "nombre", "apellido", "f_nacimiento", "tipo_sangre",
                             "nacionalidad", "id_estado_civil", "id_sx", "id_ciudad", "hipertenso",
                             "artritis", "osteoporosis", "diabetes"], pacientes)]

# Polizas (CSV limpio): se descartan filas vacias; 'NI' -> NO ESPECIFICADO; cobertura sin puntos
polizas, POL_POR_CI = [], defaultdict(list)
for n, p in enumerate(polizas_csv, start=1):
    ci = int(float(p["CEDULA"]))
    pol = {"ci": ci, "aseg": ID_ASEG[p["EMPRESA"].strip().upper()],
           "tipo": p["TIPO_POLIZA"].strip().upper(), "aprobada": si_no(p["APROBADA"]),
           "hosp": si_no_ne(p["HOSPITALIZACION"])}
    POL_POR_CI[ci].append(pol)
    polizas.append((n, ci, pol["aseg"], pol["tipo"], si_no(p["TITULAR"]), pol["hosp"],
                    si_no_ne(p["CIRUGIA"]), si_no_ne(p["MATERNIDAD"]), si_no_ne(p["RADIOGRAFIAS"]),
                    si_no_ne(p["EXAMENES"]), si_no_ne(p["AMBULANCIA"]),
                    float(p["COBERTURA"].replace(".", "")), pol["aprobada"]))
bloques1.append(insertar("poliza", ["id_poliza", "ci_pac", "id_aseguradora", "tipo_poliza", "titular",
                                    "hospitalizacion", "cirugia", "maternidad", "radiografias",
                                    "examenes", "ambulancia", "cobertura", "aprobada"], polizas))

# Historias medicas (CSV limpio): tension "120/70" -> dos columnas; fecha vacia -> NULL
historias = []
for n, h in enumerate(historias_csv, start=1):
    sis, dia = (int(x) for x in h["TENSION"].split("/"))
    f = h["FECHA"].strip()
    f_reg = dt.datetime.strptime(f, "%d/%m/%Y").date() if f else None
    historias.append((n, int(float(h["CEDULA"])), f_reg, int(h["EDAD"]),
                      float(h["PESO ACTUAL"]), float(h["PESO IDEAL"]), sis, dia,
                      si_no(h["FUMADOR"]), si_no(h["PROB. RESPIRATORIOS"])))
bloques1.append(insertar("historia_medica", ["id_historia", "ci_pac", "f_registro", "edad",
                                             "peso_actual", "peso_ideal", "tension_sistolica",
                                             "tension_diastolica", "fumador", "prob_respiratorios"],
                         historias))

# Epidemiologia (TXT limpio): estado normalizado, "324.400" -> 324400, enfermedad corregida
epi = []
for n, (est, hab, enf, casos, sit) in enumerate(epi_txt, start=1):
    epi.append((n, ID_ESTADO_NORM[sin_acentos_mayus(est)],
                ID_ENFERMEDAD[SINONIMOS_ENFERMEDAD[sin_acentos_mayus(enf)]],
                F_CORTE, int(hab.replace(".", "")), int(casos), sit.upper()))
bloques1.append(insertar("registro_epidemiologico", ["id_registro", "id_estado", "id_enfermedad",
                                                      "f_corte", "cant_hab", "cant_casos",
                                                      "sit_actual"], epi))
escribir("03_datos_1_pacientes_y_archivos.sql",
         "Pacientes y datos provenientes de los archivos (polizas, historias, epidemiologia)", bloques1)


# ======================================================================
# PARTE 2 - INGRESOS Y SERVICIOS
# ======================================================================
def poliza_efectiva(ci):
    """S-10: principal aprobada; si no, secundaria aprobada; si no, None (paga la persona)."""
    for tipo in ("PRINCIPAL", "SECUNDARIA"):
        for p in POL_POR_CI.get(ci, []):
            if p["tipo"] == tipo and p["aprobada"] == "SI":
                return p
    return None


def solapa(lista, ini, fin):
    return any(not (fin < a or ini > b) for a, b in lista)


# Ingresos: cada paciente tiene al menos uno; 45 son hospitalizaciones (con cama)
pac_orden = cedulas[:]
rnd.shuffle(pac_orden)
pacientes_ingreso = pac_orden + [rnd.choice(cedulas) for _ in range(N_INGRESOS - len(cedulas))]
rnd.shuffle(pacientes_ingreso)
es_hosp = [True] * N_HOSPITALIZADOS + [False] * (N_INGRESOS - N_HOSPITALIZADOS)
rnd.shuffle(es_hosp)

ocup_pac, ocup_cama = defaultdict(list), defaultdict(list)
borrador = []
for ci, hosp in zip(pacientes_ingreso, es_hosp):
    for _ in range(200):
        f_ing = fecha_entre(F_INICIO_DATOS, F_CORTE - dt.timedelta(days=12))
        dias = rnd.randint(2, 9) if hosp else 0
        f_egr = f_ing + dt.timedelta(days=dias)
        if solapa(ocup_pac[ci], f_ing, f_egr):
            continue
        cama = None
        if hosp:
            libres = [c for c, _ in camas if not solapa(ocup_cama[c], f_ing, f_egr)]
            if not libres:
                continue
            cama = rnd.choice(libres)
            ocup_cama[cama].append((f_ing, f_egr))
        ocup_pac[ci].append((f_ing, f_egr))
        borrador.append((f_ing, ci, hosp, f_egr, dias, cama))
        break
    else:
        raise SystemExit("No se pudo ubicar un ingreso sin solapamiento")
borrador.sort(key=lambda x: (x[0], x[1]))

ingresos, ING = [], {}          # ING[numero] = dict
for n, (f_ing, ci, hosp, f_egr, dias, cama) in enumerate(borrador, start=1):
    ingresos.append((n, ci, f_ing, f_egr))
    ING[n] = {"ci": ci, "ini": f_ing, "fin": f_egr, "hosp": hosp, "dias": dias, "cama": cama}
HOSP_IDS = [n for n, d in ING.items() if d["hosp"]]
AMB_IDS = [n for n, d in ING.items() if not d["hosp"]]

costo_diario_area = {a: rnd.randint(150, 600) for a in range(1, 11)}
ocupa = []
for n in HOSP_IDS:
    d = ING[n]
    pol = poliza_efectiva(d["ci"])
    cubiertos = rnd.randint(math.ceil(d["dias"] / 2), d["dias"]) if pol and pol["hosp"] == "SI" else 0
    ocupa.append((n, d["ci"], d["cama"], d["ini"], d["fin"], d["dias"], cubiertos,
                  float(costo_diario_area[d["cama"] // 100]), "FINALIZADA"))

# --- Diagnosticos ------------------------------------------------------
pesos_diag = [d[5] for d in DIAGNOSTICOS]
todos_ing = list(ING)
rnd.shuffle(todos_ing)
asignacion = todos_ing + [rnd.choice(list(ING)) for _ in range(N_DIAGNOSTICOS - len(ING))]
realiza, vistos = [], set()
for ing in asignacion:
    d = ING[ing]
    for _ in range(100):
        idx = rnd.choices(range(len(DIAGNOSTICOS)), weights=pesos_diag)[0]
        esp = DIAGNOSTICOS[idx][2]
        medico = CI_MEDICO[esp] if rnd.random() < 0.85 else CI_MEDICO[rnd.randint(1, 10)]
        f = fecha_entre(d["ini"], d["fin"])
        clave = (medico, d["ci"], idx + 1, ing, f)
        if clave not in vistos:
            vistos.add(clave)
            realiza.append((len(realiza) + 1, medico, d["ci"], idx + 1, ing, f))
            break

# --- Prescripciones ----------------------------------------------------
asignacion = todos_ing + [rnd.choice(list(ING)) for _ in range(N_PRESCRIPCIONES - len(ING))]
prescribe, vistos = [], set()
for ing in asignacion:
    d = ING[ing]
    for _ in range(100):
        esp = rnd.randint(1, 10)
        medico = CI_MEDICO[esp]
        trat = rnd.choice(TRAT_POR_ESPECIALIDAD[esp])
        f_ela = fecha_entre(d["ini"], d["fin"])
        clave = (medico, d["ci"], trat, ing, f_ela)
        if clave in vistos:
            continue
        vistos.add(clave)
        std = DIAS_TRAT[trat]
        cant = rnd.randint(max(3, std // 2), std)
        f_ini = f_ela
        prescribe.append((len(prescribe) + 1, medico, d["ci"], trat, ing, f_ela, f_ini,
                          f_ini + dt.timedelta(days=cant), cant, rnd.randint(1, 4)))
        break

# --- Intervenciones ----------------------------------------------------
interv, interv_med, interv_per = [], [], []
ids_bajo_margen = set(rnd.sample(range(1, N_INTERVENCIONES + 1), 6))     # 10 % con margen bajo
for k in range(1, N_INTERVENCIONES + 1):
    it = rnd.randrange(len(INTERVENCIONES))
    desc, tipo, esp, hosp, cmin, cmax, dmin, dmax, riesgos = INTERVENCIONES[it]
    ing = rnd.choice(HOSP_IDS if hosp else AMB_IDS)
    d = ING[ing]
    costo = float(rnd.randint(cmin // 100, cmax // 100) * 100)
    if k in ids_bajo_margen:
        egreso_total = costo * rnd.uniform(0.85, 1.05)
        gasto = round(egreso_total * rnd.uniform(0.35, 0.5), 2)
        honor = round(egreso_total - gasto, 2)
    else:
        gasto = round(costo * rnd.uniform(0.12, 0.30), 2)
        honor = round(costo * rnd.uniform(0.18, 0.35), 2)
    interv.append((k, ing, d["ci"], it + 1, fecha_entre(d["ini"], d["fin"]), rnd.choice(riesgos),
                   rnd.randint(dmin, dmax), gasto, honor, costo))
    medicos_eq = {CI_MEDICO[esp]}
    if rnd.random() < 0.4:
        medicos_eq.add(CI_MEDICO[rnd.randint(1, 10)])
    for m in sorted(medicos_eq):
        interv_med.append((k, m))
    for p in sorted(rnd.sample(CI_PERSONAL, rnd.randint(1, 3))):
        interv_per.append((k, p))

# --- Efectos secundarios (40 registros sobre prescripciones reales) ----
PESO_LAB = {1: 3.0, 5: 2.0}                       # algunos laboratorios tienen mas incidencia
efectos, usadas = [], set()
candidatas = rnd.sample(range(len(prescribe)), 34)
for pos in candidatas:
    p = prescribe[pos]
    meds = MEDS_TRAT[p[3]]
    med = rnd.choices(meds, weights=[PESO_LAB.get(LAB_DE_MEDICINA[m], 1.0) for m in meds])[0]
    f_ini, f_fin = p[6], min(p[7], F_CORTE)
    f_reg = f_ini + dt.timedelta(days=rnd.randint(1, max(1, (f_fin - f_ini).days))) if f_fin > f_ini else f_ini
    efectos.append([p[0], med, f_reg, rnd.choice(EFECTOS)])
for pos in rnd.sample(candidatas, N_EFECTOS - len(efectos)):      # 6 segundos efectos
    base = efectos[candidatas.index(pos)]
    otro = rnd.choice([e for e in EFECTOS if e != base[3]])
    efectos.append([base[0], base[1], base[2], otro])
efectos = [(i + 1, *e) for i, e in enumerate(efectos)]

bloques2 = [
    insertar("ingreso", ["number_ingreso", "ci_pac", "f_ingreso", "f_egreso"], ingresos),
    insertar("ocupa", ["number_ingreso", "ci_pac", "id_number_cama", "f_inicio", "f_fin",
                       "cantidad_dias", "dias_cubiertos_seguro", "costo_diario", "status"], ocupa),
    insertar("realiza", ["id_realiza", "ci_medico", "ci_pac", "id_diagn", "number_ingreso",
                         "f_elaboracion"], realiza),
    insertar("prescribe", ["id_prescripcion", "ci_medico", "ci_pac", "id_tratamiento",
                           "number_ingreso", "f_elaboracion", "f_inicio", "f_fin", "cant_dias",
                           "dosis_diarias"], prescribe),
    insertar("intervencion_realizada", ["id_interv_realizada", "number_ingreso", "ci_pac",
                                        "id_intervencion", "f", "riesgo", "duracion",
                                        "gasto_equipos", "honorario_equipo", "costo"], interv),
    insertar("interv_medico", ["id_interv_realizada", "ci_medico"], interv_med),
    insertar("interv_personal", ["id_interv_realizada", "ci_personal"], interv_per),
    insertar("registro_efecto_secundario", ["id_registro", "id_prescripcion", "id_medicina",
                                            "f_registro", "efecto"], efectos),
]
escribir("04_datos_2_ingresos_y_servicios.sql",
         "Ingresos, ocupacion de camas, diagnosticos, prescripciones, intervenciones y efectos secundarios",
         bloques2)

# ======================================================================
# PARTE 3 - FACTURACION (una factura por servicio) + resincronizar secuencias
# ======================================================================
servicios = []     # (fecha, orden_tipo, tipo, id_origen, ingreso, ci, monto, egreso)
for r in realiza:
    servicios.append((r[5], 1, "DIAGNOSTICO", r[0], r[4], r[2], COSTO_DIAGN[r[3]], None))
for p in prescribe:
    servicios.append((p[5], 2, "TRATAMIENTO", p[0], p[4], p[2], COSTO_TRAT[p[3]], None))
for i in interv:
    servicios.append((i[4], 3, "INTERVENCION", i[0], i[1], i[2], i[9], round(i[7] + i[8], 2)))
servicios.sort(key=lambda s: (s[0], s[1], s[3]))


def prob_pendiente(edad_dias):
    if edad_dias <= 30:
        return 0.85
    if edad_dias <= 60:
        return 0.55
    if edad_dias <= 90:
        return 0.35
    return 0.15


facturas, detalles = [], []
for n, (f_emi, _, tipo, id_origen, ing, ci, monto, egreso) in enumerate(servicios):
    numero = 1001 + n
    pol = poliza_efectiva(ci)
    tipo_cliente, id_aseg = ("ASEGURADORA", pol["aseg"]) if pol else ("PERSONA", None)
    f_pago, estado = None, "PENDIENTE"
    if rnd.random() >= prob_pendiente((F_CORTE - f_emi).days):
        demora = (max(5, int(rnd.gauss(DEMORA_PAGO_ASEGURADORA[NOMBRE_ASEG[id_aseg]], 10)))
                  if id_aseg else rnd.randint(0, 12))
        if f_emi + dt.timedelta(days=demora) <= F_CORTE:
            f_pago, estado = f_emi + dt.timedelta(days=demora), "PAGADA"
    facturas.append((numero, ing, ci, tipo_cliente, id_aseg, f_emi, f_pago, estado, float(monto)))
    detalles.append((numero, 1, tipo,
                     id_origen if tipo == "DIAGNOSTICO" else None,
                     id_origen if tipo == "TRATAMIENTO" else None,
                     id_origen if tipo == "INTERVENCION" else None,
                     float(monto), egreso))

resync = """-- Resincroniza las secuencias de las columnas IDENTITY (se cargaron ids explicitos)
DO $$
DECLARE r record;
BEGIN
  FOR r IN SELECT * FROM (VALUES
      ('ingreso','number_ingreso'), ('realiza','id_realiza'), ('prescribe','id_prescripcion'),
      ('intervencion_realizada','id_interv_realizada'), ('poliza','id_poliza'),
      ('registro_efecto_secundario','id_registro'), ('historia_medica','id_historia'),
      ('registro_epidemiologico','id_registro')) AS t(tabla, col)
  LOOP
    EXECUTE format('SELECT setval(pg_get_serial_sequence(%L, %L), (SELECT MAX(%I) FROM oltp.%I))',
                   'oltp.' || r.tabla, r.col, r.col, r.tabla);
  END LOOP;
END $$;
"""
bloques3 = [
    insertar("factura", ["numero_factura", "number_ingreso", "ci_pac", "tipo_cliente",
                         "id_aseguradora", "f_emision", "f_pago", "estado_cobro", "monto_total"],
             facturas),
    insertar("detalle_factura", ["numero_factura", "nro_linea", "tipo_servicio", "id_realiza",
                                 "id_prescripcion", "id_interv_realizada", "monto_facturado",
                                 "monto_egreso"], detalles),
    resync,
]
escribir("05_datos_3_facturacion.sql", "Facturas y detalle de factura", bloques3)

print("Resumen: pacientes=%d ingresos=%d ocupaciones=%d diagnosticos=%d prescripciones=%d "
      "intervenciones=%d efectos=%d facturas=%d" % (len(pacientes), len(ingresos), len(ocupa),
      len(realiza), len(prescribe), len(interv), len(efectos), len(facturas)))
