-- Tvorba sekundární tabulky s makroekonomickými daty pro Evropu
CREATE TABLE t_josef_nuhlicek_project_SQL_secondary_final AS
SELECT
    c.country,
    e.year,
    e.gdp,
    e.population,
    e.gini
FROM economies e
JOIN countries c ON e.country = c.country
WHERE
    c.continent = 'Europe' AND
    -- Filtrujeme pouze na roky relevantní pro naši primární analýzu
    e.year IN (SELECT DISTINCT year FROM t_josef_nuhlicek_project_SQL_primary_final)
ORDER BY c.country, e.year;