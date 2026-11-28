-- Calcula a receita mensal (delivered) por país, compara com o mês anterior
-- usando LAG e filtra variações iguais ou acima de 20% (em módulo).

-- Essa consulta foi usada para descobrir quais países apresentavam uma variação acima
-- de 20 pontos percentuais, positivos ou negativos, a fim de entendermos o comportamento
-- de cada mercado mês a mês.

WITH receita_mensal AS (
  SELECT
    country,
    DATE_TRUNC('month', ordered_at) AS mes,
    SUM(order_total) AS receita
  FROM sample_ecommerce_orders
  WHERE status = 'delivered'
  GROUP BY country, DATE_TRUNC('month', ordered_at)
),
comparacao_mensal AS (
  SELECT
    country,
    mes,
    receita,
    LAG(receita) OVER (
      PARTITION BY country
      ORDER BY mes
    ) AS receita_mes_anterior
  FROM receita_mensal
),
variacoes AS (
    SELECT
      country,
      mes,
      receita,
      receita_mes_anterior,
      receita - receita_mes_anterior AS variacao_absoluta,
      (receita - receita_mes_anterior) / NULLIF(receita_mes_anterior, 0) AS variacao_percentual
  FROM comparacao_mensal
)
SELECT
    country,
    mes,
    ROUND(receita, 2) AS receita,
    ROUND(receita_mes_anterior, 2) AS receita_mes_anterior,
    ROUND(variacao_absoluta, 2) AS variacao_absoluta,
    ROUND(variacao_percentual * 100, 1) AS variacao_pct
FROM variacoes
WHERE ABS(variacao_percentual) >= 0.20
ORDER BY country, ABS(variacao_percentual) DESC;