-- Otázka 1: Rostou v průběhu let mzdy ve všech odvětvích, nebo v některých klesají?
-- Metodika: Místo vrácení pouze roků s poklesem skript vrací kompletní časovou řadu.
-- Pomocí CASE WHEN je každý rok explicitně označen jako 'Nárůst', 'Pokles' nebo 'Stagnace'.

WITH WageChanges AS (
    SELECT
        year,
        industry_name,
        industry_avg_wage,
        LAG(industry_avg_wage, 1) OVER (PARTITION BY industry_name ORDER BY year) AS previous_year_wage
    FROM (
        -- Použití DISTINCT k odstranění duplicit mezd vzniklých
        -- spojením s cenami potravin v primární tabulce.
        SELECT DISTINCT
            year,
            industry_name,
            industry_avg_wage
        FROM t_josef_nuhlicek_project_SQL_primary_final
    ) AS distinct_wages
)
SELECT
    industry_name,
    year,
    industry_avg_wage AS current_wage,
    previous_year_wage,
    -- Nový sloupec s explicitním popisem změny
    CASE
        WHEN previous_year_wage IS NULL THEN 'N/A' -- První rok nemá srovnání
        WHEN industry_avg_wage > previous_year_wage THEN 'Nárůst'
        WHEN industry_avg_wage < previous_year_wage THEN 'Pokles'
        ELSE 'Stagnace'
    END AS wage_change_type,
    -- Přímý výpočet rozdílu
    ROUND((industry_avg_wage - previous_year_wage)::numeric, 2) AS difference
FROM WageChanges
ORDER BY industry_name, year;