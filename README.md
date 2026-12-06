# ETL-Trabajo-Grupal
# Pipeline de ingesta y calidad del dato · Hostelería y viviendas turísticas en Madrid

Trabajo 1 · ETL · CUNEF Universidad · Grupo: Natalia Benavente Melgar y Dany Gómez Segura

## Dominio
Hostelería y viviendas de uso turístico en Madrid: terrazas, locales censados y viviendas turísticas con licencia.

## Fuentes y licencia
Los tres conjuntos son del Ayuntamiento de Madrid y están publicados con licencia CC BY 4.0.

| Fuente | Formato | Volumen | Enlace |
|---|---|---|---|
| Terrazas | API REST (JSON) | [Dany] | [Dany] |
| Censo de locales | CSV | 203.866 filas | https://datos.madrid.es/dataset/200085-0-censo-locales/resource/ |
| Viviendas de uso turístico con licencia | Excel (XLSX) | 1.031 filas | https://datos.madrid.es/dataset/300694-0-viviendas-turisticas-geoportal/resource/ |

El Excel se convierte con pandas (openpyxl) solo en la extracción; todas las transformaciones a silver se hacen con PySpark y SQL.

## Cómo ejecutar
1. Clonar la carpeta en Databricks (Git folder) y hacer Pull de la rama correspondiente.
2. Los ficheros de origen se descargan al volumen `/Volumes/workspace/etl_trabajo_grupo/raw`. Si la descarga falla tres veces, se usa la copia de respaldo en `raw/ayuntamiento`.
3. En cada notebook, las dos primeras celdas son, en este orden y en celdas separadas: `%pip install openpyxl` y `%run ./00_config`.
4. Ejecutar los notebooks completos (Run all) en este orden: `00_config`,`01a`, `01b`, `02a`, `02b`, `03a`, `03b`, `04`.
5. La carga es idempotente: ejecutar dos veces no duplica filas.

## Parámetros
En `00_config`: `RAW` (volumen), `LOCALES_URL`, `VUT_URL`, `FALLBACK_DIR` y [los de Dany].

## Estructura del repositorio
| Notebook | Qué hace |
|---|---|
| 00_config | Rutas y parámetros |
| 01a_bronze_locales_vut | Descarga locales y viviendas y los carga en bronze, tal cual |
| 01b_[Dany] | [Dany] |
| 02a_perfilado_locales_vut | Mide los problemas de calidad con cifras |
| 02b_[Dany] | [Dany] |
| 03a_silver_locales_vut | Reglas R01–R08 y R14, cuarentena, comentarios y etiquetas |
| 03b_[Dany] | [Dany] |
| 04_[Dany] | [Dany] |

## Decisiones de diseño (bronze y silver de locales y viviendas)
- Bronze guarda todo como texto, sin limpiar, con `_ingest_ts` y `_source_file`.
- El CSV se lee con `multiLine` y `PERMISSIVE` para no perder filas con saltos de línea dentro de un campo.
- Nada se borra: lo que no se puede corregir va a una tabla `_cuarentena` con su `motivo`.
- Dirección y planta se etiquetan como cuasi identificadores (PII).