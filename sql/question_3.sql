-- Otázka 3: Která kategorie potravin zdražuje nejpomaleji?
-- Metodika: Místo vrácení pouze jedné kategorie pomocí LIMIT 1, tento skript
-- záměrně vrací kompletní seřazený žebříček všech potravin.

WITH PriceChanges AS (
    SELECT
        food_category,
        year,
        avg_price,
        ((avg_price - LAG(avg_price, 1) 
            OVER (PARTITION BY food_category ORDER BY year)) / LAG(avg_price, 1) 
            OVER (PARTITION BY food_category ORDER BY year)) * 100 AS pct_change
    FROM (
        SELECT DISTINCT year, food_category, avg_price
        FROM t_josef_nuhlicek_project_SQL_primary_final
    ) AS distinct_prices
)
SELECT
    food_category,
    ROUND(AVG(pct_change)::numeric, 2) AS avg_yearly_pct_increase
FROM PriceChanges
WHERE pct_change IS NOT NULL
GROUP BY food_category
ORDER BY avg_yearly_pct_increase ASC;