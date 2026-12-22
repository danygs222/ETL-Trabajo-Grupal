-- P3 · ¿Qué porcentaje de locales está cerrado o de baja en cada distrito?
SELECT distrito, COUNT(*) AS locales,
       SUM(CASE WHEN situacion IN ('Cerrado', 'Baja', 'Baja Reunificación') THEN 1 ELSE 0 END) AS cerrados_o_baja,
       ROUND(100 * SUM(CASE WHEN situacion IN ('Cerrado', 'Baja', 'Baja Reunificación') THEN 1 ELSE 0 END) / COUNT(*), 1) AS pct_cerrados
FROM dim_local
WHERE es_actual AND sk_local <> -1
GROUP BY distrito
ORDER BY pct_cerrados DESC;
