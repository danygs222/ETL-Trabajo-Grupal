-- P5 · ¿Cuántas terrazas de noviembre tenían su local en una situación o rótulo distinto del actual? (historial SCD2)
SELECT l_censo.situacion AS situacion_en_noviembre,
       l_hoy.situacion AS situacion_actual,
       COUNT(*) AS terrazas, SUM(f.sillas) AS sillas
FROM fact_terrazas f
JOIN dim_local l_censo ON f.sk_local = l_censo.sk_local                        -- versión vigente en el censo
JOIN dim_local l_hoy ON l_hoy.id_local = l_censo.id_local AND l_hoy.es_actual  -- versión actual
WHERE f.sk_fecha = 20261101 AND f.sk_local <> -1
  AND NOT (l_censo.situacion <=> l_hoy.situacion AND l_censo.rotulo <=> l_hoy.rotulo)
GROUP BY l_censo.situacion, l_hoy.situacion
ORDER BY terrazas DESC;
-- Resultado, terrazas de noviembre cuyo local cambió en diciembre (situación en noviembre → actual):
-- Abierto → Abierto (otro rótulo): 27 terrazas, 717 sillas · Abierto → Cerrado: 2 terrazas, 36 sillas · Cerrado → Cerrado (otro rótulo): 1 terraza, 40 sillas