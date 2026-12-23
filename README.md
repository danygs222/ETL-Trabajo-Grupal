# ETL-Trabajo-Grupal
# Hostelería y viviendas turísticas en Madrid · del dato abierto al modelo de negocio

Trabajos 1 y 2 · ETL · CUNEF Universidad · Grupo: Natalia Benavente Melgar y Dany Gómez Segura

## Dominio
Hostelería y viviendas de uso turístico en Madrid: terrazas, locales censados y viviendas turísticas con licencia.

Preguntas de negocio:
1. ¿Qué barrios tienen más terrazas por cada 100 locales abiertos?
2. ¿Coincide el ranking de distritos por viviendas turísticas con el de sillas de terraza?
3. ¿Qué porcentaje de locales está cerrado o de baja en cada distrito?
4. ¿Cómo han crecido las viviendas turísticas con licencia año a año?
5. ¿Cuántas terrazas tienen un local cuya situación o rótulo ha cambiado desde que se contó la terraza?

## Fuentes y licencia
Los tres conjuntos son del Ayuntamiento de Madrid y están publicados con licencia CC BY 4.0.

| Fuente | Formato | Tipo de dato | Volumen (dic. 2026) | Enlace |
|---|---|---|---|---|
| Terrazas | API REST CKAN (JSON), paginada; histórico mensual en CSV | Semiestructurado | 6.639 filas | https://datos.madrid.es/api/3/action/datastore_search?resource_id=200085-6-censo-locales |
| Censo de locales | CSV; histórico mensual en CSV | Estructurado | 203.888 filas | https://datos.madrid.es/dataset/200085-0-censo-locales/resource/200085-1-censo-locales/download/200085-1-censo-locales.csv |
| Viviendas de uso turístico con licencia | Excel (XLSX) | Estructurado | 1.031 licencias, 1.490 viviendas | https://datos.madrid.es/dataset/300694-0-viviendas-turisticas-geoportal/resource/300694-1-viviendas-turisticas-geoportal/download/300694-1-viviendas-turisticas-geoportal.xlsx |

Histórico mensual del censo (noviembre de 2026 y anteriores): dataset `209548-0-censo-locales-historico`. Las URL de descarga se obtienen con `resource_show` de la API CKAN.

Claves comunes: `id_local` (terrazas ↔ locales) y distrito (viviendas ↔ locales ↔ terrazas).

El Excel se convierte con pandas (openpyxl) solo en la extracción; todas las transformaciones se hacen con PySpark y SQL.

## Arquitectura
Bronze → silver → gold en Databricks Free Edition (serverless), con Unity Catalog `workspace.etl_trabajo_grupo` y tablas Delta.

- **Bronze**: copia exacta de la fuente, todo como texto, con `_ingest_ts`, `_source_file` y `_mes_censo`.
- **Silver**: reglas R01–R14, cuarentena con `motivo`, restricciones Delta (NOT NULL y CHECK) y etiquetas de PII.
- **Gold**: modelo en estrella.
  - Hechos: `fact_terrazas` (terraza × mes) y `fact_licencias_vut` (licencia).
  - Dimensiones: `dim_fecha` (generada), `dim_distrito` y `dim_local` (SCD tipo 2).
  - Claves subrogadas con `xxhash64` y miembro desconocido `-1`.
  - Carga incremental con `MERGE`.
  - `fact_terrazas` con liquid clustering por `sk_fecha, sk_distrito`.
- **Vistas materializadas**: `mv_terrazas_distrito_mes` y `mv_p1` … `mv_p5`, una por pregunta de negocio.

## Cómo ejecutar
1. Clonar la carpeta en Databricks (Git folder) y hacer Pull de la rama `main`.
2. Crear el Job a partir de `docs/job_etl_t2.yml`, o ejecutar los notebooks en el orden de la tabla del Job.
3. En cada notebook, las dos primeras celdas son, en este orden y en celdas separadas: `%pip install openpyxl` y `%run ./00_config`.
4. Los ficheros de origen se descargan al volumen `/Volumes/workspace/etl_trabajo_grupo/raw`. Si la descarga o la API fallan tras varios reintentos, se usa la copia de respaldo en `raw/ayuntamiento`. No hace falta clave de API.
5. Volver a cargar un mes ya cargado no duplica filas: el `MERGE` reconoce cada registro por su clave.

## Parámetros
Widgets de `00_config`, que el Job rellena como parámetros:
- `catalogo`: por defecto `workspace`.
- `esquema`: por defecto `etl_trabajo_grupo`.
- `mes_censo`: `2026-12` (censo vigente) o `2026-11` (histórico). Para otro mes histórico, añadir sus ids de recurso en `HISTORICO`.

Otros valores en `00_config`: `RAW`, `LOCALES_URL`, `VUT_URL`, `FALLBACK_DIR`, `CKAN_API`, `TERRAZAS_RESOURCE_ID` y `API_PAGINA` (1.000 registros por página).

## Job `ETL_T2_madrid_terrazas` (10 tareas, serverless)
| Tarea | Notebook | Depende de |
|---|---|---|
| bronze_locales_vut | 01a_bronze_locales_vut | — |
| bronze_terrazas | 01b_bronze_terrazas | — |
| silver_locales_vut | 03a_silver_locales_vut | bronze_locales_vut |
| silver_terrazas | 03b_silver_terrazas | bronze_terrazas, silver_locales_vut |
| gold_dimensiones | 06a_gold_dimensiones_comunes | silver_locales_vut |
| gold_dim_local | 06_gold_dim_local | silver_locales_vut |
| gold_terrazas | 07_gold_terrazas | silver_terrazas, gold_dim_local, gold_dimensiones |
| gold_vut | 07b_gold_vut | silver_locales_vut, gold_dimensiones |
| calidad_gold | 08_calidad_gold | gold_terrazas, gold_vut |
| vistas_materializadas | 10_vistas_materializadas | calidad_gold |

Ejecución del 22/12/2026: correcta, en 5 min 45 s. Capturas en `docs/job_grafo.png`, `docs/job_ejecucion.png` y `docs/job_timeline.png`.

## Estructura del repositorio
| Notebook / carpeta | Qué hace |
|---|---|
| 00_config | Parámetros, rutas y resolución de URL del histórico |
| 01a_bronze_locales_vut | Descarga locales y viviendas y los carga en bronze, tal cual |
| 01b_bronze_terrazas | API paginada (timeout, reintentos ante 429/5xx, respaldo en CSV) o histórico mensual; carga `bronze_terrazas` |
| 02a_perfilado_locales_vut | Mide los problemas de calidad con cifras |
| 02b_perfilado_terrazas | Perfilado de terrazas e integridad referencial contra el censo de locales |
| 03a_silver_locales_vut | Reglas R01–R08 y R14, cuarentena, comentarios y etiquetas |
| 03b_silver_terrazas | Reglas R09–R13, cuarentena, restricciones Delta y comentarios |
| 04_metricas_calidad | Métricas antes/después en `calidad_metricas` |
| 06a_gold_dimensiones_comunes | `dim_fecha` y `dim_distrito` |
| 06_gold_dim_local | `dim_local` con historial (SCD tipo 2) |
| 07_gold_terrazas | `fact_terrazas` incremental y `mv_terrazas_distrito_mes` |
| 07b_gold_vut | `fact_licencias_vut` incremental y etiquetas de PII |
| 08_calidad_gold | Comprobaciones de gold; si una falla, el Job se detiene |
| 09_preguntas_negocio | Las 5 preguntas con sus gráficos |
| 10_vistas_materializadas | Una vista materializada por pregunta |
| sql/ | P1.sql … P5.sql (P2 y P4 con funciones de ventana; P5 con el historial SCD2) |
| docs/ | Evidencias: capturas, gráficos y `job_etl_t2.yml` |
| docs/matriz_bus.md | Matriz bus y grano de los dos hechos. |
| docs/arquitectura.png | Diagrama de arquitectura (figura 1 de la memoria). |

  Entrega: etiqueta entrega-t2.

## Decisiones de diseño
- Bronze guarda todo como texto, sin limpiar, con `_ingest_ts`, `_source_file` y `_mes_censo`.
- El CSV se lee con `multiLine` y `PERMISSIVE` para no perder filas con saltos de línea dentro de un campo.
- La API solo reintenta errores temporales (429 y 5xx); otros códigos detienen la carga con un error claro y se pasa al respaldo.
- Nada se borra: lo que no se puede corregir va a una tabla `_cuarentena` con su `motivo`.
- Dirección y planta se etiquetan como cuasi identificadores (PII) y no se usan en las respuestas.
- Modelo en estrella, no copo de nieve: el barrio es un atributo de `dim_local`.
- `dim_local` versiona los cambios de situación y rótulo (SCD tipo 2). La dirección, las coordenadas y el horario se actualizan sobre la versión vigente (SCD tipo 1).
- Sin particionado: con pocos MB por tabla crearía ficheros pequeños. Se usa liquid clustering en `fact_terrazas`.

## Resultados
Calidad media (completitud, consistencia, validez y unicidad):

| Tabla | Antes | Después |
|---|---|---|
| Terrazas | 91,0 | 99,8 |
| Locales | 67,0 | 98,1 |
| Viviendas turísticas | 62,9 | 95,6 |
| **Proyecto** | **73,6** | **97,8** |

- En cuarentena: 18 terrazas (0,27 %).
- Historial de noviembre a diciembre de 2026: varios cientos de locales cambian de situación o rótulo y aparecen otros nuevos.
- Todas las comprobaciones de `08_calidad_gold` pasan: grano, huérfanas, nulos, sumas de control frente a silver, una versión vigente por local y menos del 1 % de terrazas sin local.