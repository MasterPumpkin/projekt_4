-- Otázka 5: Má výška HDP vliv na změny ve mzdách a cenách potravin?
-- Metodika: Skript kombinuje data o HDP s agregovanými daty o mzdách a cenách.
-- Použití funkce LEAD() umožňuje přímé srovnání růstu HDP v daném roce s růstem mezd a cen v roce následujícím,
-- což je potřeba pro posouzení hypotézy o zpožděném vlivu.

WITH CzechAverages AS (
    SELECT
        year,
        AVG(DISTINCT industry_avg_wage) AS avg_wage,
        AVG(DISTINCT avg_price) AS avg_food_price
    FROM t_josef_nuhlicek_project_SQL_primary_final
    GROUP BY year
),
CzechGrowth AS (
    SELECT
        year,
        ((avg_wage - LAG(avg_wage) 
            OVER (ORDER BY year)) / LAG(avg_wage) 
            OVER (ORDER BY year)) * 100 AS wage_growth,
        ((avg_food_price - LAG(avg_food_price) 
            OVER (ORDER BY year)) / LAG(avg_food_price) 
            OVER (ORDER BY year)) * 100 AS price_growth
    FROM CzechAverages
),
GdpGrowth AS (
    SELECT
        year,
        gdp,
        ((gdp - LAG(gdp) OVER (ORDER BY year)) / LAG(gdp) 
            OVER (ORDER BY year)) * 100 AS gdp_growth
    FROM t_josef_nuhlicek_project_SQL_secondary_final
    WHERE country = 'Czech Republic'
)
SELECT
    g.year,
    ROUND(g.gdp_growth::numeric, 2) AS gdp_growth_pct,
    ROUND(c.wage_growth::numeric, 2) AS wage_growth_pct,
    ROUND(c.price_growth::numeric, 2) AS price_growth_pct,
    -- Metrika pro posouzení zpoždění vlivu HDP na mzdy a ceny
    ROUND(LEAD(c.wage_growth) OVER (ORDER BY g.year)::numeric, 2) AS next_year_wage_growth_pct,
    ROUND(LEAD(c.price_growth) OVER (ORDER BY g.year)::numeric, 2) AS next_year_price_growth_pct
FROM GdpGrowth g
JOIN CzechGrowth c ON g.year = c.year
WHERE g.gdp_growth IS NOT NULL
ORDER BY g.year;