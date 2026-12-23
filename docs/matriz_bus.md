%md
# Matriz bus y grano · Trabajo 2

| Proceso de negocio (hecho) | Grano | dim_fecha | dim_distrito | dim_local |
|---|---|---|---|---|
| fact_terrazas | Una fila por terraza y mes de censo | ✓ (mes del censo) | ✓ | ✓ (versión vigente ese mes) |
| fact_licencias_vut | Una fila por licencia (expediente) | ✓ ×2: fecha de licencia y fecha de funcionamiento (role-playing) | ✓ | — |

- Dimensiones conformadas: dim_fecha y dim_distrito, compartidas por los dos hechos.
- Medidas aditivas: num_terrazas, mesas, sillas, superficie_m2; num_licencias, viviendas.
- Medidas no aditivas, calculadas en consulta: sillas por mesa, terrazas por 100 locales, % de locales cerrados.
- dim_local: situación y rótulo son SCD2; vía, número, código postal, coordenadas y horario son SCD1 (son correcciones, no cambios de negocio).