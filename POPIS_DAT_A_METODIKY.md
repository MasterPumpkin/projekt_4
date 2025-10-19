
# Popis dat, metodiky a detailní výsledky

Tento dokument poskytuje kompletní technickou dokumentaci k projektu, včetně popisu finálních datových sad, zvolené analytické metodiky a detailního rozboru jednotlivých výzkumných otázek.

## 1. Popis výstupních dat a jejich charakteristiky

Tato sekce popisuje dvě finální analytické tabulky, které byly vytvořeny jako hlavní výstup projektu. Popis zahrnuje jejich strukturu, význam sloupců a informace o datové kvalitě.

---

### Primární tabulka: `t_josef_nuhlicek_project_SQL_primary_final`

#### Účel
Tato tabulka slouží jako hlavní datový zdroj pro analýzu vývoje mezd a cen potravin v České republice. Sjednocuje data z několika původních tabulek do jednoho přehledného celku pro zjednodušení analytických dotazů.

#### Struktura a formát
Tabulka je záměrně vytvořena v **širokém (denormalizovaném) formátu**. To znamená, že pro každý rok je pro každé odvětví zopakována informace o cenách všech sledovaných potravin. Důvodem pro tuto strukturu je zjednodušení a zrychlení následných SQL dotazů, které si data agregují dle potřeby.

#### Popis sloupců (Data Dictionary)
*   **`year`**: Rok, ke kterému se data vztahují.
*   **`industry_name`**: Název ekonomického odvětví (např. 'Stavebnictví', 'Vzdělávání').
*   **`industry_avg_wage`**: Průměrná hrubá mzda v daném odvětví a roce (v Kč).
*   **`avg_price`**: Průměrná cena dané potraviny v daném roce (v Kč).
*   **`food_category`**: Název kategorie potraviny (např. 'Chléb konzumní kmínový').
*   **`food_unit`**: Měrná jednotka pro danou potravinu (např. 'kg', 'l').
*   **`price_value`**: Množství, ke kterému se vztahuje cena (např. 1 kg, 1 l).

#### Datová kvalita
*   **Chybějící hodnoty (`NULL`):** Tato tabulka **neobsahuje žádné hodnoty `NULL`**. Všechny záznamy jsou kompletní.
*   **Časové období:** Data pokrývají roky **2006 až 2018**. Jedná se o průnik období, pro které byla dostupná data jak o mzdách, tak o cenách potravin v původních zdrojích.
*   **Granularita:** Data jsou agregována na roční úrovni a reprezentují celorepublikové průměry. Tabulka tedy neumožňuje regionální ani sezónní analýzu.

---

### Sekundární tabulka: `t_josef_nuhlicek_project_SQL_secondary_final`

#### Účel
Tato tabulka poskytuje doplňující makroekonomická data pro evropské země a slouží pro srovnávací kontext, zejména pro analýzu vlivu HDP v České republice.

#### Popis sloupců (Data Dictionary)
*   **`country`**: Název evropské země.
*   **`year`**: Rok, ke kterému se data vztahují.
*   **`gdp`**: Hrubý domácí produkt (HDP) dané země v daném roce.
*   **`population`**: Populace dané země v daném roce.
*   **`gini`**: GINI koeficient pro danou zemi a rok, měřící příjmovou nerovnost.

#### Datová kvalita
*   **Chybějící hodnoty (`NULL`):** Na rozdíl od primární tabulky může tato tabulka **obsahovat hodnoty `NULL`**. Chybějící hodnoty se mohou vyskytovat ve sloupcích `gdp` a `gini` pro některé země a roky, kde tato data nebyla k dispozici v původní zdrojové tabulce `economies`. Pro účely analýzy v rámci tohoto projektu (která se zaměřuje pouze na ČR, kde jsou data kompletní) to nepředstavuje problém.
*   **Časové období:** Data jsou filtrována tak, aby pokrývala pouze roky **2006 až 2018**, a korespondovala tak s primární tabulkou.

---

## 2. Přístup k analýze

Při tvorbě SQL dotazů byl kladen důraz nejen na získání konkrétní odpovědi na zadanou otázku, ale především na vytvoření flexibilních a kontextuálně bohatých datových podkladů. Místo dotazů vracejících pouze izolované hodnoty (např. jeden rok nebo jednu kategorii) byly finální skripty navrženy tak, aby zobrazovaly časové trendy a kompletní srovnávací žebříčky. Tento přístup umožňuje hlubší porozumění datům a usnadňuje jejich vizualizaci.

---

## 3. Detailní rozbor výzkumných otázek

### Otázka 1: Rostou v průběhu let mzdy ve všech odvětvích, nebo v některých klesají?

#### Metodika a SQL kód
Místo pouhého filtrování roků s poklesem byl vytvořen kompletní přehled, kde je každý rok pro každé odvětví explicitně označen jako 'Nárůst', 'Pokles' nebo 'Stagnace'. Tento přístup umožňuje komplexní pohled a snadnou vizualizaci pomocí heatmapy, která odhaluje vzorce a intenzitu změn v datech.

```sql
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
```

#### Zjištění
Data potvrzují, že mzdy v některých letech a odvětvích klesaly. Detailní analýza odhalila několik klíčových poznatků:

*   **Systemový pokles v roce 2013:** Tento rok byl zcela výjimečný, s meziročním poklesem mezd v **11 z 19 odvětví**, včetně sektorů jako Informační činnosti, Peněžnictví, Stavebnictví nebo Profesní činnosti.
*   **Největší absolutní propad:** Nejvýraznější pokles byl zaznamenán v odvětví **Peněžnictví a pojišťovnictví** v roce 2013, kde průměrná mzda meziročně klesla o **4 484 Kč** (tj. o cca 8.8 %).
*   **Odvětví s opakovanými poklesy:** Některá odvětví čelila poklesu opakovaně. Nejčastěji se tak dělo v sektoru **Těžba a dobývání** (celkem 4krát) a **Výroba a rozvod elektřiny, plynu, tepla...** (celkem 3krát).

### Otázka 2: Kolik je možné si koupit litrů mléka a kilogramů chleba?

#### Metodika a SQL kód
Místo porovnání pouze prvního a posledního roku byl vytvořen datový výstup pro celou časovou řadu (2006-2018). To umožňuje vizualizovat trend v liniovém grafu a identifikovat období s odlišnou dynamikou.

```sql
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
```

#### Zjištění
Celkový trend je pozitivní – v roce 2018 si spotřebitelé mohli za průměrnou mzdu dovolit o 52 kg chleba a 204 litrů mléka více než v roce 2006. Detailní pohled na časovou řadu však odhaluje mnohem komplexnější příběh:
*   **Propad dostupnosti chleba:** V roce 2008 došlo k prudkému poklesu dostupnosti chleba z 1200 kg na pouhých **1065 kg**. Na úroveň roku 2006 se vrátila až v roce 2016.
*   **Odlišný vývoj u mléka:** Dostupnost mléka naopak zaznamenala skokový nárůst v roce 2009 (na 1603 litrů), po kterém následovalo několik let poklesu.

### Otázka 3: Která kategorie potravin zdražuje nejpomaleji?

#### Metodika a SQL kód
Místo použití `LIMIT 1` pro nalezení jediné kategorie byl vytvořen kompletní žebříček všech potravin seřazený podle jejich průměrného meziročního růstu ceny. To poskytuje cenný kontext pro porovnání.

```sql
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
ORDER BY avg_yearly_pct_increase ASC;...
```

#### Zjištění
Horizontální sloupcový graf přehledně zobrazuje kompletní žebříček:
*   **Zlevňující kategorie:** Dvě potraviny v průměru zlevňovaly: **Cukr krystalový** (-1,92 % ročně) a **Rajská jablka červená kulatá** (-0,74 % ročně).
*   **Nejrychlejší růst:** Naopak nejvíce zdražovaly **Papriky** (+7,29 % ročně) a **Máslo** (+6,67 % ročně).
*   **Střední pásmo:** Většina ostatních základních potravin jako pečivo, maso či mléčné výrobky se pohybuje v pásmu průměrného ročního zdražení od 2 % do 5 %.

### Otázka 4: Existuje rok, kdy růst cen výrazně převýšil růst mezd?

#### Metodika a SQL kód
Dotaz byl navržen tak, aby spočítal rozdíl mezi růstem cen a mezd pro všechny roky, nikoli jen filtroval ty, které splňují podmínku (>10 %).

```sql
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
ORDER BY year;.
```

#### Zjištění
Odpověď na původní otázku je "ne". Analýza kompletních dat však poskytuje další kontext:
*   **Žádný extrém:** Limit 10 % nebyl nikdy překročen.
*   **Nejhorší rok pro spotřebitele:** V roce **2012** rostly ceny potravin o **5,63 procentního bodu** rychleji než mzdy.
*   **Nejlepší rok pro spotřebitele:** Naopak v roce **2009** rostly mzdy o **9,49 p.b.** rychleji než ceny, což bylo způsobeno hlavně poklesem cen potravin v daném roce.

### Otázka 5: Má HDP vliv na změny ve mzdách a cenách potravin?

#### Metodika a SQL kód
Klíčovou metodou bylo použití okenní funkce `LEAD()` pro možnost porovnat růst HDP v roce `X` s růstem mezd a cen v roce `X+1` v jednom řádku, což je nezbytné pro posouzení hypotézy o zpožděném vlivu.

```sql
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
```

#### Zjištění
Kombinovaný graf a data jasně ukazují dva odlišné příběhy:
*   **Silný vliv na mzdy (se zpožděním):** Data konzistentně potvrzují, že dobrý výkon ekonomiky (vysoký růst HDP) se projeví na zrychleném růstu mezd v následujícím roce. Příkladem je vysoký růst HDP v roce 2017 (5,17 %), který byl následován rekordním růstem mezd v roce 2018 (7,70 %).
*   **Nejasný vliv na ceny potravin:** Vztah mezi HDP a cenami potravin je nekonzistentní. Například silný ekonomický růst v roce 2015 (5,39 %) byl doprovázen poklesem cen potravin v letech 2015 i 2016. Ceny potravin jsou tedy pravděpodobně ovlivněny jinými, specifičtějšími faktory (např. úroda, globální ceny komodit).

---

## 4. Omezení analýzy a možné další kroky
*   **Časové omezení:** Analýza je omezena na společně dostupné období let 2006-2018.
*   **Agregace dat:** Veškeré analýzy pracují s celorepublikovými průměry a nezohledňují regionální rozdíly, které mohou být značné.
*   **Možné další kroky:**
    1.  Provedení regionální analýzy pro porovnání kupní síly v jednotlivých krajích.
    2.  Srovnání vývoje v ČR s daty sousedních států (např. Slovensko, Polsko) pomocí sekundární tabulky.
    3.  Zahrnutí dat o počtu zaměstnanců v jednotlivých odvětvích pro výpočet váženého průměru mezd.
