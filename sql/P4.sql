-- P4 · ¿Cómo han crecido las viviendas turísticas con licencia año a año? (función de ventana: acumulado)
SELECT f.anio, SUM(v.num_licencias) AS licencias, SUM(v.viviendas) AS viviendas,
       SUM(SUM(v.viviendas)) OVER (ORDER BY f.anio) AS viviendas_acumuladas
FROM fact_licencias_vut v
JOIN dim_fecha f ON v.sk_fecha_licencia = f.sk_fecha
WHERE f.sk_fecha <> -1
GROUP BY f.anio
ORDER BY f.anio;
-- Resultado, viviendas por año de licencia (acumulado):
-- 2019: 12 (12) · 2020: 77 (89) · 2021: 131 (220) · 2022: 234 (454) · 2023: 494 (948) · 2024: 220 (1.168) · 2025: 188 (1.356) · 2026: 134 (1.490)