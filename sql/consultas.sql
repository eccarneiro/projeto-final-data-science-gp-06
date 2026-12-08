-- =====================================================================
-- Consultas do projeto: qualidade do ar em Anápolis (GO), 2023-2025
-- Banco: dados/projeto.db (SQLite). Rodar com: sqlite3 dados/projeto.db < sql/consultas.sql
-- O notebook 02_etl_sql.ipynb executa cada consulta marcada com "-- Q<n>:".
-- Esquema: dim_data, qualidade_ar, clima, focos_dia, focos_detalhe + view vw_base_diaria
-- =====================================================================

-- Q1: Visão geral por ano (agregação simples: COUNT, AVG, MAX, SUM)
SELECT d.ano,
       COUNT(*)                         AS dias,
       ROUND(AVG(a.pm2_5_media), 2)     AS pm25_medio,
       ROUND(MAX(a.pm2_5_media), 2)     AS pm25_maximo_diario,
       SUM(a.pm2_5_media > 15)          AS dias_acima_15ug
FROM qualidade_ar a
JOIN dim_data d ON d.data = a.data
GROUP BY d.ano
ORDER BY d.ano;

-- Q2: Sazonalidade mensal: PM2.5, umidade mínima, chuva e focos (JOIN de 4 tabelas)
SELECT d.mes,
       ROUND(AVG(a.pm2_5_media), 2)       AS pm25_medio,
       ROUND(AVG(c.umidade_min_pct), 1)   AS umidade_min_media,
       ROUND(SUM(c.chuva_mm) / 3.0, 1)    AS chuva_mm_media_anual,
       SUM(COALESCE(f.focos_go, 0))       AS focos_go_total
FROM dim_data d
JOIN qualidade_ar a ON a.data = d.data
JOIN clima c        ON c.data = d.data
LEFT JOIN focos_dia f ON f.data = d.data
GROUP BY d.mes
ORDER BY d.mes;

-- Q3: Os 10 piores dias de ar e o que havia em volta (JOIN + ORDER BY + LIMIT)
SELECT a.data,
       a.pm2_5_media,
       a.pm10_media,
       c.umidade_min_pct,
       c.chuva_mm,
       c.vento_medio_kmh,
       COALESCE(f.focos_go, 0)         AS focos_go,
       COALESCE(f.focos_ate_300km, 0)  AS focos_ate_300km
FROM qualidade_ar a
JOIN clima c ON c.data = a.data
LEFT JOIN focos_dia f ON f.data = a.data
ORDER BY a.pm2_5_media DESC
LIMIT 10;

-- Q4: Estação seca x chuvosa (CASE + GROUP BY)
SELECT d.estacao,
       COUNT(*)                                AS dias,
       ROUND(AVG(a.pm2_5_media), 2)            AS pm25_medio,
       ROUND(AVG(c.umidade_min_pct), 1)        AS umidade_min_media,
       ROUND(SUM(c.chuva_mm), 0)               AS chuva_total_mm,
       SUM(COALESCE(f.focos_go, 0))            AS focos_go_total
FROM dim_data d
JOIN qualidade_ar a ON a.data = d.data
JOIN clima c        ON c.data = d.data
LEFT JOIN focos_dia f ON f.data = d.data
GROUP BY d.estacao;

-- Q5: Dias com foco x dias sem foco no entorno de 300 km (LEFT JOIN + CASE)
SELECT CASE WHEN COALESCE(f.focos_ate_300km, 0) = 0 THEN 'sem foco em 300 km'
            WHEN f.focos_ate_300km < 20            THEN '1 a 19 focos'
            ELSE '20 ou mais focos' END       AS faixa_focos_300km,
       COUNT(*)                               AS dias,
       ROUND(AVG(a.pm2_5_media), 2)           AS pm25_medio,
       ROUND(AVG(c.vento_medio_kmh), 1)       AS vento_medio
FROM qualidade_ar a
JOIN clima c ON c.data = a.data
LEFT JOIN focos_dia f ON f.data = a.data
GROUP BY faixa_focos_300km
ORDER BY MIN(COALESCE(f.focos_ate_300km, 0));

-- Q6: Dias secos (umidade mínima < 30%) vs. demais, com subconsulta para o limiar de 2x a média
SELECT CASE WHEN c.umidade_min_pct < 30 THEN 'umidade min < 30%' ELSE 'umidade min >= 30%' END AS grupo,
       COUNT(*)                                                        AS dias,
       ROUND(AVG(a.pm2_5_media), 2)                                    AS pm25_medio,
       SUM(a.pm2_5_media > (SELECT AVG(pm2_5_media) + 2 * 3.0 FROM qualidade_ar)) AS dias_pm25_alto
FROM qualidade_ar a
JOIN clima c ON c.data = a.data
GROUP BY grupo;

-- Q7: Mês com mais focos em cada ano (CTE + função de janela RANK)
WITH mensal AS (
    SELECT d.ano, d.mes, SUM(f.focos_go) AS focos
    FROM dim_data d
    JOIN focos_dia f ON f.data = d.data
    GROUP BY d.ano, d.mes
), ranqueado AS (
    SELECT ano, mes, focos,
           RANK() OVER (PARTITION BY ano ORDER BY focos DESC) AS posicao
    FROM mensal
)
SELECT ano, mes, focos
FROM ranqueado
WHERE posicao = 1
ORDER BY ano;

-- Q8: Média móvel de 7 dias do PM2.5 nos meses críticos, ago-out/2024 (janela deslizante)
SELECT data,
       pm2_5_media,
       ROUND(AVG(pm2_5_media) OVER (ORDER BY data ROWS BETWEEN 6 PRECEDING AND CURRENT ROW), 2) AS media_movel_7d
FROM qualidade_ar
WHERE data BETWEEN '2024-08-01' AND '2024-10-31'
ORDER BY data;

-- Q9: Municípios com mais focos de calor em Goiás e distância média até Anápolis
SELECT municipio,
       COUNT(*)                          AS focos,
       ROUND(AVG(dist_anapolis_km), 1)   AS dist_media_km
FROM focos_detalhe
GROUP BY municipio
HAVING COUNT(*) >= 100
ORDER BY focos DESC
LIMIT 10;

-- Q10: PM2.5 do dia em que cada foco foi detectado, por faixa de distância (JOIN detalhe x ar)
SELECT CASE WHEN fd.dist_anapolis_km <= 100 THEN 'até 100 km'
            WHEN fd.dist_anapolis_km <= 300 THEN '100 a 300 km'
            ELSE 'mais de 300 km' END  AS faixa_distancia,
       COUNT(*)                        AS focos,
       ROUND(AVG(a.pm2_5_media), 2)    AS pm25_medio_no_dia
FROM focos_detalhe fd
JOIN qualidade_ar a ON a.data = fd.data
GROUP BY faixa_distancia
ORDER BY MIN(fd.dist_anapolis_km);

-- Q11: Base diária integrada via view (equivale ao CSV base_diaria_integrada)
SELECT * FROM vw_base_diaria ORDER BY data LIMIT 5;

-- Q12: Verificação de qualidade: dias sem registro de clima ou ar (anti-join)
SELECT d.data
FROM dim_data d
LEFT JOIN qualidade_ar a ON a.data = d.data
LEFT JOIN clima c        ON c.data = d.data
WHERE a.data IS NULL OR c.data IS NULL;
