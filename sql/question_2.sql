-- Otázka 2: Kolik je možné si koupit litrů mléka a kilogramů chleba za první a poslední srovnatelné období?
-- Metodika: Skript je postaven tak, aby nezobrazoval pouze první a poslední rok,
-- ale kompletní časovou řadu. To umožňuje sledovat trend v čase a identifikovat
-- případné výkyvy nebo období stagnace.

WITH NationalAvgWage AS (
    SELECT
        year,
        AVG(industry_avg_wage) AS national_avg_wage
    FROM (
        SELECT DISTINCT year, industry_name, industry_avg_wage
        FROM t_josef_nuhlicek_project_SQL_primary_final
    ) AS distinct_wages
    GROUP BY year
)
SELECT
    fp.year,
    fp.food_category,
    ROUND(naw.national_avg_wage::numeric, 2) AS national_avg_wage,
    fp.avg_price,
    ROUND((naw.national_avg_wage / fp.avg_price)::numeric, 2) AS quantity_purchasable
FROM (
    SELECT DISTINCT year, food_category, avg_price
    FROM t_josef_nuhlicek_project_SQL_primary_final
) AS fp
JOIN NationalAvgWage naw ON fp.year = naw.year
WHERE
    fp.food_category IN ('Mléko polotučné pasterované', 'Chléb konzumní kmínový')
ORDER BY fp.food_category, fp.year;