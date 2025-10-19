-- Tvorba primární tabulky pro analýzu v ČR
CREATE TABLE t_josef_nuhlicek_project_SQL_primary_final AS
WITH industry_wages AS (
    -- Spočítáme průměrnou mzdu pro každý rok a každé odvětví
    SELECT
        payroll_year,
        industry_branch_code,
        ROUND(AVG(value), 2) AS industry_avg_wage
    FROM czechia_payroll
    WHERE
        value_type_code = 5958 AND -- Filtrace na průměrnou hrubou mzdu
        calculation_code = 200     -- Filtrace na přepočtený stav
    GROUP BY payroll_year, industry_branch_code
),
avg_prices AS (
    -- Spočítáme průměrnou cenu pro každou kategorii potravin v daném roce
    SELECT
        EXTRACT(YEAR FROM date_from) AS price_year,
        category_code,
        ROUND(AVG(value)::numeric, 2) AS avg_price
    FROM czechia_price
    GROUP BY price_year, category_code
)
-- Spojíme data o mzdách a cenách do jedné široké tabulky
-- Vytváříme záměrně denormalizovaný formát, kde se pro každý rok opakují hodnoty mezd pro každou potravinu
-- a naopak. To zjednoduší následné analytické dotazy.
SELECT
    iw.payroll_year AS year,
    cpib.name AS industry_name,
    iw.industry_avg_wage,
    ap.avg_price,
    cpc.name AS food_category,
    cpc.price_unit AS food_unit,
    cpc.price_value
FROM industry_wages iw
JOIN avg_prices ap ON iw.payroll_year = ap.price_year
LEFT JOIN czechia_payroll_industry_branch cpib ON iw.industry_branch_code = cpib.code
LEFT JOIN czechia_price_category cpc ON ap.category_code = cpc.code
WHERE cpib.name IS NOT NULL
ORDER BY iw.payroll_year, cpib.name, cpc.name;