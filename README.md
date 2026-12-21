# ETL-Trabajo-Grupal
# Pipeline de ingesta y calidad del dato · Hostelería y viviendas turísticas en Madrid

Trabajo 1 · ETL · CUNEF Universidad · Grupo: Natalia Benavente Melgar y Dany Gómez Segura

## Dominio
Hostelería y viviendas de uso turístico en Madrid: terrazas, locales censados y viviendas turísticas con licencia.

Preguntas de negocio:
1. ¿Qué barrios concentran más terrazas por cada local de hostelería?
2. ¿Coinciden las zonas con más viviendas turísticas con licencia con las de más hostelería?
3. ¿Qué parte de los locales está cerrada o de baja en cada distrito?

## Fuentes y licencia
Los tres conjuntos son del Ayuntamiento de Madrid y están publicados con licencia CC BY 4.0.

| Fuente | Formato | Volumen | Enlace |
|---|---|---|---|
| Terrazas | API REST CKAN (JSON), paginada | 6.634 filas | https://datos.madrid.es/api/3/action/datastore_search?resource_id=200085-6-censo-locales |
| Censo de locales | CSV | 203.866 filas | https://datos.madrid.es/dataset/200085-0-censo-locales/resource/200085-1-censo-locales/download/200085-1-censo-locales.csv |
| Viviendas de uso turístico con licencia | Excel (XLSX) | 1.031 filas | https://datos.madrid.es/dataset/300694-0-viviendas-turisticas-geoportal/resource/300694-1-viviendas-turisticas-geoportal/download/300694-1-viviendas-turisticas-geoportal.xlsx |

Claves comunes: `id_local` (terrazas ↔ locales) y distrito (viviendas ↔ locales).

El Excel se convierte con pandas (openpyxl) solo en la extracción; todas las transformaciones a silver se hacen con PySpark y SQL.

## Cómo ejecutar
1. Clonar la carpeta en Databricks (Git folder) y hacer Pull de la rama `main`.
2. Los ficheros de origen se descargan al volumen `/Volumes/workspace/etl_trabajo_grupo/raw`. Si la descarga o la API fallan tras varios reintentos, se usa la copia de respaldo en `raw/ayuntamiento` (`terrazas.csv`, `locales.csv`, `vut.xlsx`). En un workspace nuevo, subir ahí esos tres ficheros para tener el respaldo disponible. No hace falta clave de API.
3. En cada notebook, las dos primeras celdas son, en este orden y en celdas separadas: `%pip install openpyxl` y `%run ./00_config`.
4. Ejecutar los notebooks completos (Run all) en este orden: `00_config`, `01a`, `01b`, `02a`, `02b`, `03a`, `03b`, `04`.
5. La carga es idempotente: ejecutar dos veces no duplica filas.

## Parámetros
En `00_config`: `RAW` (volumen), `LOCALES_URL`, `VUT_URL`, `FALLBACK_DIR`, `CKAN_API` (endpoint de la API), `TERRAZAS_RESOURCE_ID` (recurso de terrazas) y `API_PAGINA` (registros por página, 1.000).

## Estructura del repositorio
| Notebook | Qué hace |
|---|---|
| 00_config | Rutas y parámetros |
| 01a_bronze_locales_vut | Descarga locales y viviendas y los carga en bronze, tal cual |
| 01b_bronze_terrazas | Llama a la API paginada (timeout, reintentos con backoff ante 429/5xx, fallback a CSV), guarda las páginas JSON en bruto y carga `bronze_terrazas` |
| 02a_perfilado_locales_vut | Mide los problemas de calidad con cifras |
| 02b_perfilado_terrazas | Perfilado de terrazas e integridad referencial contra el censo de locales |
| 03a_silver_locales_vut | Reglas R01–R08 y R14, cuarentena, comentarios y etiquetas |
| 03b_silver_terrazas | Reglas R09–R13, cuarentena, restricciones Delta (NOT NULL y CHECK) y comentarios |
| 04_metricas_calidad | Métricas antes/después en `calidad_metricas` y controles con `assert` |

## Decisiones de diseño
- Bronze guarda todo como texto, sin limpiar, con `_ingest_ts` y `_source_file`.
- El CSV se lee con `multiLine` y `PERMISSIVE` para no perder filas con saltos de línea dentro de un campo.
- La API solo reintenta errores temporales (429 y 5xx); otros códigos detienen la carga con un error claro y se pasa al respaldo.
- Nada se borra: lo que no se puede corregir va a una tabla `_cuarentena` con su `motivo`.
- Dirección y planta se etiquetan como cuasi identificadores (PII).

## Resultados de calidad
Media de completitud, consistencia, validez y unicidad:

| Tabla | Antes | Después |
|---|---|---|
| Terrazas | 91,0 | 99,8 |
| Locales | 67,0 | 98,1 |
| Viviendas turísticas | 62,9 | 95,6 |
| **Proyecto** | **73,6** | **97,8** |

En cuarentena: 18 terrazas (0,27 %). Todos los controles del notebook `04` pasan.