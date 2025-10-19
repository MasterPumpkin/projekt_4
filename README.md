# Analýza dostupnosti potravin v ČR (2006-2018)

## O projektu
Tento projekt analyzuje vývoj mezd a cen potravin v České republice v období let 2006 až 2018. Cílem bylo připravit robustní datové podklady a zodpovědět pět klíčových výzkumných otázek týkajících se životní úrovně a dostupnosti základních potravin. Projekt využívá otevřená data a veškeré zpracování proběhlo pomocí jazyka SQL.

## Klíčová zjištění

#### 1. Růst mezd není samozřejmostí, zejména v roce 2013
Ačkoliv je celkový trend růstu mezd pozitivní, analýza odhalila, že tento vývoj není konzistentní napříč všemi odvětvími a lety. Identifikovali jsme několik případů meziročního poklesu, přičemž **rok 2013 byl systematicky problematický** – pokles průměrné mzdy v tomto roce zasáhl **11 z 19 sledovaných odvětví**.

![Heatmapa vývoje mezd](./vysledky/grafy/01_vyvoj_mezd_heatmapa_intenzita.png)
*Komentář k vizualizaci: Heatmapa ukazuje intenzitu meziroční změny. Převaha zelené barvy potvrzuje celkový růst. Nepřehlédnutelný je však svislý červený pruh v roce 2013, který vizuálně dokládá systémovou anomálii. Tmavě červená barva v sektoru Peněžnictví odhaluje propad o téměř 9 %.*

#### 2. Dostupnost základních potravin vzrostla, ale s výraznými výkyvy
Porovnáním prvního a posledního roku sice zjišťujeme nárůst kupní síly (za průměrnou mzdu bylo v roce 2018 možné pořídit o **204 litrů mléka** více než v roce 2006), ale celkový vývoj byl turbulentní. Data odhalují **hluboký propad v dostupnosti chleba v roce 2008** a zároveň odlišné chování u mléka, což naznačuje komplexní dynamiku cen.

![Graf vývoje kupní síly](./vysledky/grafy/02_kupni_sila_vyvoj.png)

#### 3. Zlevňující zelenina a zdražující máslo: Rozdíly v cenách jsou velké
Analýza odhalila značné rozdíly ve vývoji cen. Dvě kategorie dokonce v průměru zlevňovaly: **Cukr krystalový (-1,92 %)** a **Rajská jablka (-0,74 %)**. Na opačném konci žebříčku jsou **Papriky (+7,29 %)** a **Máslo (+6,67 %)**, které zdražovaly nejvíce.

![Žebříček růstu cen potravin](./vysledky/grafy/03_ceny_potravin_zebricek.png)

#### 4. Mzdy držely s cenami potravin krok
V datech nebyl nalezen žádný rok, ve kterém by meziroční růst cen potravin převýšil růst mezd o více než 10 procentních bodů. Nejblíže k této hranici bylo v roce **2012**, kdy ceny rostly o **5,63 p.b.** rychleji než mzdy.

![Graf rozdílu růstu cen a mezd](./vysledky/grafy/04_rozdil_rustu_cen_a_mezd.png)

#### 5. Růst HDP se na mzdách projeví s ročním zpožděním
Byla nalezena silná a konzistentní korelace mezi růstem HDP a růstem mezd v **následujícím roce**. Například vysoký růst HDP v roce 2017 (**5,17 %**) se projevil v silném růstu mezd v roce 2018 (**7,70 %**). Naopak přímá souvislost mezi růstem HDP a cenami potravin nalezena nebyla.

![Graf porovnání HDP, mezd a cen](./vysledky/grafy/05_vliv_hdp_final.png)

## Struktura repozitáře
*   `/sql/`: Složka s SQL skripty pro tvorbu tabulek (`table_primary.sql` a `table_secondary.sql`) i všechny analytické dotazy (`question_1.sql` až `question_5.sql`).

*   `/vysledky/data/`: Exportované finální tabulky ve formátu CSV.
*   `/vysledky/grafy/`: Všechny finální grafy exportované z této analýzy.
*   `README.md`: Tento dokument – shrnutí projektu a klíčových zjištění.
*   `POPIS_DAT_A_METODIKY.md`: Detailní technický popis dat, metodiky a jednotlivých SQL dotazů.

## Jak replikovat výsledky
1.  Připravte si databázi s původními datovými sadami.
2.  Spusťte skripty `/sql/table_primary.sql` a `/sql/table_secondary.sql` pro vytvoření dvou finálních tabulek.
3.  Spusťte jednotlivé skripty `/sql/question_1.sql` až `/sql/question_5.sql` pro replikaci analytických výstupů.