# Validación y Reconciliación — Actividad 4

Resultados de la reconciliación de solo lectura entre las fuentes transaccionales (`oltp` y archivos externos), el área de aterrizaje (`staging`) y el almacén de datos (`dwh`) tras la carga inicial e incremental.

| Proceso / Entidad | OLTP | Staging | DWH | Diferencia | OK |
| :--- | :---: | :---: | :---: | :---: | :---: |
| Pacientes | 30 | 30 | 30 | 0 | Sí |
| Médicos | 10 | 10 | 10 | 0 | Sí |
| Personal sanitario | 10 | 10 | 10 | 0 | Sí |
| Áreas | 10 | 10 | 10 | 0 | Sí |
| Pólizas (`POLIZAS_DE_SEGUROS.csv`) | 26 | 26 | 26 | 0 | Sí |
| Historias médicas (`HISTORIAS_MEDICAS.csv`) | 26 | 26 | 26 | 0 | Sí |
| Facturas | 301 | 301 | 301 | 0 | Sí |
| Diagnósticos | 121 | 121 | 121 | 0 | Sí |
| Intervenciones | 60 | 60 | 60 | 0 | Sí |
| Prescripciones / Tratamientos | 120 | 120 | 120 | 0 | Sí |
| Efectos secundarios | 40 | 40 | 40 | 0 | Sí |
| Epidemiología (`EPIDEMIOLOGIA.txt`) | 7 | 7 | 7 | 0 | Sí |
| Puente Intervención–Médico | 82 | 82 | 82 | 0 | Sí |
| Puente Intervención–Personal | 113 | 113 | 113 | 0 | Sí |
| Puente Tratamiento–Medicamento | 211 | 211 | 211 | 0 | Sí |
| Suma de control: días de tratamiento (`cant_dias`) | 2.532 | 2.532 | 2.532 | 0 | Sí |

## Notas de control
* **Miembros especiales:** Todas las dimensiones mantienen exactamente `2` miembros comodín (`-1` Desconocido y `0` No aplica), excluidos del conteo de negocio en la tabla anterior.
* **Integridad:** Todas las diferencias entre origen, staging y DWH son iguales a `0`, tanto en conteos de registros como en sumas de control e indicadores de negocio.
```[cite: 1]