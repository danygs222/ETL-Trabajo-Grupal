-- P4 · ¿Cómo han crecido las viviendas turísticas con licencia año a año? (función de ventana: acumulado)
SELECT f.anio, SUM(v.num_licencias) AS licencias, SUM(v.viviendas) AS viviendas,
       SUM(SUM(v.viviendas)) OVER (ORDER BY f.anio) AS viviendas_acumuladas
FROM fact_licencias_vut v
JOIN dim_fecha f ON v.sk_fecha_licencia = f.sk_fecha
WHERE f.sk_fecha <> -1
GROUP BY f.anio
ORDER BY f.anio;
