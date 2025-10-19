-- Otázka 4: Existuje rok, ve kterém byl meziroční nárůst cen potravin výrazně vyšší než růst mezd (větší než 10 %)?
-- Metodika: Skript je postaven tak, aby vracel vývoj rozdílu pro všechny roky,
-- nikoli jen ty, které splňují extrémní podmínku. 
-- Takto můžeme kvantifikovat, jaký byl rozdíl v jednotlivých letech.

WITH YearlyAverages AS (
    SELECT
        year,
        AVG(DISTINCT industry_avg_wage) AS avg_wage,
        AVG(DISTINCT avg_price) AS avg_food_price
    FROM t_josef_nuhlicek_project_SQL_primary_final
    GROUP BY year
),
YearlyGrowth AS (
    SELECT
        year,
        ((avg_wage - LAG(avg_wage, 1) 
            OVER (ORDER BY year)) / LAG(avg_wage, 1) 
            OVER (ORDER BY year)) * 100 AS wage_growth_pct,
        ((avg_food_price - LAG(avg_food_price, 1) 
            OVER (ORDER BY year)) / LAG(avg_food_price, 1) 
            OVER (ORDER BY year)) * 100 AS price_growth_pct
    FROM YearlyAverages
)
SELECT
    year,
    ROUND(price_growth_pct::numeric, 2) AS price_growth_pct,
    ROUND(wage_growth_pct::numeric, 2) AS wage_growth_pct,
    ROUND((price_growth_pct - wage_growth_pct)::numeric, 2) AS difference_pct
FROM YearlyGrowth
WHERE price_growth_pct IS NOT NULL
ORDER BY year;