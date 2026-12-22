-- P1 · ¿Qué barrios tienen más terrazas por cada 100 locales abiertos? (censo de diciembre de 2026)
WITH abiertos AS (
  SELECT distrito, barrio, COUNT(*) AS locales_abiertos
  FROM dim_local
  WHERE es_actual AND situacion = 'Abierto' AND sk_local <> -1
  GROUP BY distrito, barrio),
terrazas AS (
  SELECT l.distrito, l.barrio, SUM(f.num_terrazas) AS terrazas, SUM(f.sillas) AS sillas
  FROM fact_terrazas f JOIN dim_local l ON f.sk_local = l.sk_local
  WHERE f.sk_fecha = 20261201
  GROUP BY l.distrito, l.barrio)
SELECT t.distrito, t.barrio, t.terrazas, t.sillas, a.locales_abiertos,
       ROUND(100 * t.terrazas / a.locales_abiertos, 1) AS terrazas_por_100_locales
FROM terrazas t JOIN abiertos a ON t.distrito = a.distrito AND t.barrio = a.barrio
WHERE a.locales_abiertos >= 50
ORDER BY terrazas_por_100_locales DESC
LIMIT 15;
