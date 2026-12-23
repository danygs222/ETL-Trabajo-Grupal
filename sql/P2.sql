-- P2 · ¿Coincide el ranking de distritos por viviendas turísticas con el de sillas de terraza? (función de ventana RANK)
WITH vut AS (
  SELECT v.sk_distrito, SUM(v.viviendas) AS viviendas_turisticas
  FROM fact_licencias_vut v GROUP BY v.sk_distrito),
ter AS (
  SELECT f.sk_distrito, SUM(f.sillas) AS sillas
  FROM fact_terrazas f WHERE f.sk_fecha = 20261201 GROUP BY f.sk_distrito)
SELECT d.nombre AS distrito, vut.viviendas_turisticas, ter.sillas,
       RANK() OVER (ORDER BY vut.viviendas_turisticas DESC) AS puesto_viviendas,
       RANK() OVER (ORDER BY ter.sillas DESC) AS puesto_terrazas
FROM dim_distrito d
JOIN vut ON d.sk_distrito = vut.sk_distrito
JOIN ter ON d.sk_distrito = ter.sk_distrito
WHERE d.sk_distrito <> -1
ORDER BY puesto_viviendas;
-- Resultado: viviendas turísticas (puesto) / sillas de terraza (puesto)
-- Centro 223 (1.º) / 20.292 (1.º) · Tetuán 181 (2.º) / 9.796 (11.º) · Ciudad Lineal 136 (3.º) / 6.794 (15.º) · Arganzuela 121 (4.º) / 13.005 (5.º) · Chamartín 110 (5.º) / 18.052 (2.º)