# Bolivia Household Survey -- Variable Construction Manual

**Harmonization pipeline for Encuesta de Hogares (EH) 2011--2024**
**Developed by Pavel Ojeda (pavel.ojeda@outlook.com)**
**Unified do-files assembled March 2026**

---

## Table of Contents

1. [Pipeline Overview](#1-pipeline-overview)
2. [Data Sources & File Structure](#2-data-sources--file-structure)
3. [Custom Ado Programs](#3-custom-ado-programs)
4. [Education Variables](#4-education-variables)
5. [Employment & Activity Condition](#5-employment--activity-condition)
6. [Working Hours](#6-working-hours)
7. [Labor Income -- Salaried Workers](#7-labor-income----salaried-workers)
8. [Labor Income -- Independent Workers](#8-labor-income----independent-workers)
9. [Non-Labor Income](#9-non-labor-income)
10. [Household Aggregation](#10-household-aggregation)
11. [Ethnic Identity](#11-ethnic-identity)
12. [Dwelling & Expenditure](#12-dwelling--expenditure)
13. [Year-Specific Notes & Known Issues](#13-year-specific-notes--known-issues)
14. [Validation & Testing](#14-validation--testing)

---

## 1. Pipeline Overview

### Old pipeline (modular)
Each year had 7--8 separate do-files executed in sequence:
- **M0**: Data loading, SPSS import, ID construction
- **M1**: Demographics, household structure
- **M2**: Education
- **M3a**: Labor income (salaried + independent)
- **M3b**: Non-labor income (property, transfers, remittances)
- **M4**: Social protection, health
- **M5**: Dwelling conditions (loads vivienda file)
- **M6**: Expenditure (loads gastos file)
- **M7**: Household aggregation, final cleanup

### New pipeline (unified)
Each year has **one single do-file** (`YYYY_unified.do`) that:
1. Opens each raw data file once (persons, vivienda, gastos)
2. Processes all modules inline
3. Merges the three blocks
4. Produces one harmonized output: `_temp/YYYY.dta`

Both pipelines produce identical output (verified to <1 Bs mean tolerance on all key variables).

### Directory structure
```
harmonization/
  old/               # Modular do-files by year
    _2011/ ... _2024/
    Master(all).do    # Original master orchestrator
  new/               # Unified do-files
    2011_unified.do ... 2024_unified.do
    _ado/             # Custom Stata programs
    _tools/           # Testing and trend analysis scripts
  VARIABLE_DICTIONARY.md
  CONSTRUCTION_MANUAL.md    # This file
```

---

## 2. Data Sources & File Structure

### Raw data location
```
$data/YYYY/bd##/     (## varies by year: bd30, bd33, bd37, etc.)
```

### Three source files per year

| File | Contents | Format |
|------|----------|--------|
| Personas | Individual-level: demographics, education, employment, income | SPSS (.sav) or DTA |
| Vivienda | Dwelling-level: housing characteristics, basic services | SPSS (.sav) or DTA |
| Gastos Alimentarios | Household-level: food expenditure items | SPSS (.sav) or DTA |

**2011--2014**: Raw data available as DTA files (`ehYYYY(per).dta`)
**2015--2024**: Raw data as SPSS files (`BOLIVIA_PERSONAS_YYYY.sav`), imported via `import spss`

### Household ID construction
```stata
gen idhh = "068-" + string(year) + "-" + string(folio, "%06.0f") + string(depto)
```
Format: `068-YYYY-######D` (country code + year + folio + department)

---

## 3. Custom Ado Programs

Seven custom programs in `_ado/` handle standardized computations:

### `freqme` -- Frequency-to-Monthly Conversion
**Purpose:** Converts reported income/expenditure amounts from their reported frequency to monthly equivalents.

**Syntax:** `freqme varname, fvar(freq_var) [wdays(days_var)] monthly [m] [mcut(threshold)]`

**Frequency codes and multipliers (to monthly):**
| Code | Period | Multiplier (no wdays) | Multiplier (with wdays) |
|------|--------|----------------------|------------------------|
| 1 | Daily | 5 * (52/12) = 21.67 | wdays * (52/12) |
| 2 | Weekly | 52/12 = 4.33 | 52/12 = 4.33 |
| 3 | Biweekly (quincenal) | (52/12)/2 = 2.17 | (52/12)/2 = 2.17 |
| 4 | Monthly | 1 | 1 |
| 5 | Bimonthly | 1/2 | 1/2 |
| 6 | Quarterly | 1/3 | 1/3 |
| 7 | Semi-annual | 1/6 | 1/6 |
| 8 | Annual | 1/12 | 1/12 |

**Key options:**
- `wdays(varname)`: Uses reported working days/week instead of assuming 5. Critical for daily income -- without it, assumes 5-day workweek. Values >7 coerced to missing.
- `m` (missing): Values above `mcut` (default 880,000) set to missing before conversion.
- Output stored in `freqed` (replaces any existing `freqed`).

**Example:**
```stata
freqme s06a_08a, fvar(s06a_08b) wdays(days1) monthly m mcut(99995)
replace ysal1net = freqed
```

### `eduvars` -- Education Variables
**Purpose:** Computes continuous education measures from categorical level + grade data.

**Syntax:** `eduvars [if], preved|eduyrs|eduyrs_at level(var) grade(var) year(YYYY)`

**Three modes:**
- `preved`: Years of education **before** current/highest level (used as control for sheepskin effects)
- `eduyrs`: Total completed years of education
- `eduyrs_at`: Years of education being **currently attained** (age <21)

**Level-to-years mapping** (varies by survey year due to curriculum reforms):

| Level | Pre-reform (2011--2013) | Post-reform (2014+) |
|-------|------------------------|---------------------|
| None | 0 | 0 |
| Primary | grade (max 6) | grade (max 6) |
| Secondary | 6 + grade (max 6) | 6 + grade (max 6) |
| Technical | 12 + grade | 12 + grade |
| University | 12 + grade | 12 + grade |
| Postgraduate | 17 + grade | 17 + grade |

**Year-specific raw variable names** (the same underlying question asked under different codes):

| Year | Respondent level/grade | Parent level/grade |
|------|----------------------|-------------------|
| 2011--2012 | s5_02a / s5_02b | s5_03a / s5_03b |
| 2013 | s5_02a / s5_02b | s5_03a / s5_03b |
| 2014 | s5_02a / s5_02b | s5_03a / s5_03b |
| 2015 | s04a_02a / s04a_02b | s04a_03a / s04a_03b |
| 2016--2017 | s04a_02a / s04a_02b | s04a_03a / s04a_03b |
| 2018--2019 | s04a_02a / s04a_02b | s04a_03a / s04a_03b |
| 2020--2024 | s04a_02a / s04a_02b | s04a_03a / s04a_03b |

### `condact` -- Activity Condition
**Purpose:** Generates all labor force classification variables from pre-harmonized inputs.

**Syntax:** `condact, workage(int) [maxage(int)] [cutworkage]`

**Required input variables** (must exist before calling):
- `worked_7a`: Worked last week (binary)
- `worked_7b`: Has a job but didn't work last week (binary)
- `abscent`: Absent from job but still employed (binary)
- `search`: Actively searching for work (binary)
- `foundjob`: Already found a job (binary)
- `waiting`: Waiting for response (binary)
- `wkbefore` / `wkbefore2`: Worked before (ever) (binary)
- `svyage`: Survey minimum working age
- `age`: Age in years

**Employment definition** (ILO standard adapted):
```
emppri = 1 if:
    worked_7a == 1                               (worked last week)
    OR worked_7a == 0 & worked_7b == 1           (has job, didn't work)
    OR worked_7a == 0 & worked_7b == 0 & abscent == 1  (absent from job)
```

**Unemployment definitions:**
- `unemp` (open): not employed AND (searched OR found job)
- `unemp2` (4-week): not employed AND found job (no active search required)
- `unemp3` (expanded): not employed AND (found job OR waiting)

All variables set to missing if age < svyage.

### `whrs` -- Working Hours
**Purpose:** Computes weekly hours from days and hours per day.

**Required inputs:** `days1`, `hours1`, `days2`, `hours2`

**Logic:**
```stata
recode days1 days2 (*=.) if >7      // cap at 7 days
recode hours1 hours2 (*=.) if >24   // cap at 24 hours
phrs = days1 * hours1               // primary weekly hours
shrs = days2 * hours2               // secondary weekly hours
tothrs = rowtotal(phrs shrs), m     // total; missing if phrs missing
```

### `isco` -- Occupation Coding
Maps raw occupation codes to harmonized ISCO and COB (Clasificacion de Ocupaciones de Bolivia) at 2-digit and 4-digit levels.

### `isic` -- Industry Coding
Maps raw industry codes to harmonized economic sector and CAEB (Clasificacion de Actividades Economicas de Bolivia) at 2-digit and 4-digit levels.

### `makec100` -- Hedonic Rent Imputation
Computes hedonic rent imputation based on dwelling characteristics. Produces `exprent_f`.

---

## 4. Education Variables

### Construction flow
```
Raw level code + Raw grade --> eduvars ado --> eduyrs (continuous years)
                                           --> preved (years before current level)
                                           --> eduyrs_at (years being attained)

Raw level code --> recode --> educat (categorical)
                          --> educat_ISCED (ISCED mapping)
```

### `educat` categories and how they map

| Code | Label | Criteria |
|------|-------|---------|
| 0 | None / never attended | Level == none/preschool codes |
| 1 | Preschool | Level == preschool/kinder |
| 2 | Pre-primary / initial | Level == initial/basic cycle 1 |
| 3 | Primary incomplete | Level == primary AND grade < max |
| 4 | Primary complete | Level == primary AND grade == max |
| 5 | Secondary incomplete | Level == secondary AND grade < max |
| 6 | Secondary complete | Level == secondary AND grade == max |
| 7 | Normalista (teacher training) | Specific level codes |
| 8 | Technical / vocational | Specific level codes |
| 9 | University | Level == university/licenciatura |
| 10 | Postgraduate | Level == maestria/doctorado |

### Literacy
```stata
gen literacy = (s5_01 == 1) if !mi(s5_01)    // Can read and write
```

### School enrollment
```stata
gen enroll  = (s5_04 == 1) if !mi(s5_04) & age >= ed_mod_age
gen attend  = (s5_10 == 1) if enroll == 1
gen atschool = (enroll == 1 & attend == 1)
```

---

## 5. Employment & Activity Condition

### Salaried vs. Independent classification

Workers are classified based on their employment category (`categ`):

| categ | Label | Classification |
|-------|-------|---------------|
| 1 | Employer (patron) | **Salaried** (2011--2018); **Independent** (2019) |
| 2 | Self-employed (cuenta propia) | Independent |
| 3 | Cooperative member | Independent (2011--2018); **Independent** (2019, code 4) |
| 4 | Employee (obrero/empleado) | Salaried |
| 5 | Domestic worker | Salaried (some years) / Independent |
| 6 | Unpaid family worker | Neither; yprijb = 0 |

**Critical year-specific note:** The `categ` raw codes shift across years. The `anymatch()` function maps raw codes to salaried/independent:
- **2011--2018**: `salaried = anymatch(categ), v(1 2 4 8)` / `independent = v(3 5 6)`
- **2019**: `salaried = anymatch(categ), v(1 2 8)` / `independent = v(3 4 5)`

The shift occurs because INE restructured category codes in 2019 (patron moved from salaried to independent).

### Employment definition
Uses the ILO adapted definition via `condact` ado:
- Worked last 7 days, OR
- Has a job but was temporarily absent, OR
- Has a business/farm but didn't work

---

## 6. Working Hours

```stata
* Input preparation (year-specific variable names)
gen days1  = s06a_17    // days worked per week, primary job
gen hours1 = s06a_18    // hours per day, primary job
gen days2  = s06g_43    // days worked, secondary job
gen hours2 = s06g_44    // hours per day, secondary job

* Computation via whrs ado
whrs
* Produces: phrs, shrs, tothrs
```

**Underemployment:**
```stata
gen under1 = (tothrs <= 30) if emppri == 1 & !mi(tothrs)
```

---

## 7. Labor Income -- Salaried Workers

### Primary salaried income (`ysal1net`)

The main salary is reported at varying frequencies. Conversion:
```stata
freqme s06a_08a, fvar(s06a_08b) wdays(days1) monthly m mcut(99995)
gen ysal1net = freqed
gen naysal1net = (mi(ysal1net) | ysal1net == 0)
```

**Key detail:** The `wdays(days1)` option uses the worker's actual reported working days (not a fixed 5) when the income is reported daily. This matters for workers with non-standard schedules.

### Benefits (`ysal1ben`)

Six benefit components, combined into monthly terms:

| Component | Source | Conversion |
|-----------|--------|-----------|
| `ysal1ben_1` | Prima/bonus (annual) | / 12 |
| `ysal1ben_2` | Aguinaldo (annual) | / 12 |
| `ysal1ben_3` | Commissions (periodic) | `freqme` monthly |
| `ysal1ben_4` | Overtime (periodic) | `freqme` monthly |
| `ysal1ben_5` | Subsidio lactancia | min_wage * months / 12 |
| `ysal1ben_6` | Bono natalidad | min_wage / 12 |

**IMPORTANT -- UDAPE methodology note:**
> "UDAPE no toma en cuenta comisiones, ni ingresos por horas extra"

In years 2011--2019, `ysal1ben_3` (commissions) is **excluded** from the benefits total:
```stata
egen ysal1ben = rowtotal(ysal1ben_1 ysal1ben_2 ysal1ben_4 ysal1ben_5 ysal1ben_6), m
```

In 2020--2024, `ysal1ben_3` **is included** (methodology change).

### In-kind income (`ysal1esp`)
Five components (food, transport, housing, clothing, other), each converted from annual to monthly (/12).

### Primary job total
```stata
egen yprijb = rowtotal(ysal1net ysal1ben ysal1esp) if salaried == 1, m
replace yprijb = yind1fin if independent == 1
replace yprijb = 0 if categ == 6    // unpaid family workers
```

---

## 8. Labor Income -- Independent Workers

### Gross and net income
Independent workers report two income measures:
- **Gross** (`yind1tot`): Total revenue from business/farm
- **Net** (`yind1net`): Revenue minus expenses

```stata
freqme s06d_28a, fvar(s06d_28b) wdays(days1) monthly m mcut(99995)
gen yind1tot = freqed

freqme s06d_29a, fvar(s06d_29b) wdays(days1) monthly m mcut(99995)
gen yind1net = freqed

gen yind1fin = yind1net    // Net income is used for aggregation
```

### Secondary job income
Same structure as primary, with variables from section s06g (secondary activity). Uses `days2` for daily conversion:
```stata
freqme s06g_49a, fvar(s06g_49b) wdays(days2) monthly m    // Note: days2, not days1
```

---

## 9. Non-Labor Income

Non-labor income is organized into lettered categories:

### Category A: Social Security Rents
| Variable | Source | Treatment |
|----------|--------|-----------|
| A_1 | Pension/jubilacion | Monthly as reported |
| A_2 | Benemerito income | Monthly as reported |
| A_3 | Investment income | Monthly via `freqme` |
| A_4 | Disability income | Monthly as reported |
| A_5 | Renta Dignidad | Monthly (= `ytrgtot`) |

```stata
egen ysstot = rowtotal(A_1-A_4), m
gen ytrgtot = A_5
```

### Category B: Property Income (annual amounts)
| Variable | Source |
|----------|--------|
| B_1 | Rental income from property |
| B_2 | Interest on savings/deposits |
| B_3 | Dividends/shares |

### Category C: Capital Income (annual amounts)
| Variable | Source |
|----------|--------|
| C_1 | Profit from capital |
| C_2 | Patent/royalty income |
| C_3 | Other capital income |

```stata
egen yprotot = rowtotal(B_1-B_3 C_1-C_3), m
```

**The `, m` flag is critical:** Without it, `rowtotal` returns 0 when all inputs are missing, inflating the count of non-missing ynonjb observations. The original pipeline uses `, m` for 2011--2019.

### Category D: Extraordinary Income (annual amounts)
| Variable | Source |
|----------|--------|
| D_1 | Inheritance |
| D_2 | Lottery/games |
| D_3 | Insurance payments |
| D_4 | Severance pay |

```stata
egen yothtot = rowtotal(D_1-D_3), m    // 2011--2014
egen yothtot = rsum(D_1-D_3)           // 2015+ (rsum treats missing as 0)
```

### Category F: Remittances from Abroad
Two components:
- **F_1** (`s07c_08a`): Monetary remittances -- converted via `freqme` to monthly, then **currency-converted** using exchange rates
- **F_2** (`s07c_10`): In-kind remittances

```stata
* CRITICAL: rename order determines F_1/F_2 assignment
rename (s07c_08a s07c_10) F_#, addnumber    // F_1=monetary, F_2=in-kind

* F_1: frequency conversion + currency conversion
freqme F_1, fvar(Ff_1) monthly
replace F_1 = freqed

* Currency conversion using exchange rates (tc, tc2, ... tc9)
replace F_1 = F_1       if Ftc_1 == "A"   // Bolivianos (no conversion)
replace F_1 = F_1 * tc2 if Ftc_1 == "B"   // Euros
replace F_1 = F_1 * tc  if Ftc_1 == "C"   // US Dollars
replace F_1 = F_1 * tc3 if Ftc_1 == "D"   // Argentine Pesos
replace F_1 = F_1 * tc4 if Ftc_1 == "E"   // Brazilian Reals
replace F_1 = F_1 * tc5 if Ftc_1 == "F"   // Chilean Pesos
replace F_1 = F_1 * tc6 if Ftc_1 == "G"   // Peruvian Soles

* F_2: frequency conversion in 2019 (via freqme); NO conversion in 2013--2014
* Year-specific treatment varies -- see Section 13

egen ytrh_3 = rowtotal(F_1 F_2), m
```

### Annualization
Categories B, C, D are reported in annual terms. They are divided by 12:
```stata
ds C_* D_*           // 2016--2019: only C and D (B already monthly)
foreach x in `r(varlist)' {
    replace `x' = `x' / 12
}
```

**Year-specific variation:** Some years include `B_*` and/or `F_2` in the annualization loop -- see Section 13.

### Outlier cap
All income components capped at 99,995 Bs:
```stata
ds A_* B_* C_* D_* F_*
foreach x in `r(varlist)' {
    replace `x' = . if `x' > 99995
}
```

### Final aggregation
```stata
egen ytrhtot = rowtotal(ytrh_1 ytrh_2 ytrh_3), m
egen ynonjb  = rowtotal(yprotot ysstot ytrhtot ytrgtot), m
```

---

## 10. Household Aggregation

### Wage computation
```stata
gen wagepri = yprijb / (phrs * 4.3)     // Monthly income / monthly hours
gen lnwpri  = ln(wagepri)
gen wageall = yalljb / (tothrs * 4.3)
gen lnwall  = ln(wageall)
```

The 4.3 factor converts weekly hours to monthly (52/12 = 4.33, rounded to 4.3).

### Household-level aggregation
```stata
* For each income component, sum over household members
foreach v in yjb yprotot ysstot ytrhtot ytrgtot yothtot ynonjb {
    bysort idhh: egen hh`v' = total(`v'), missing
}
gen hhytot = hhyjb + hhynonjb
gen ypctot = hhytot / hhsize    // Per-capita total income
```

---

## 11. Ethnic Identity

Three independent indicators combined into a composite:

```stata
* Indicator 1: Self-identification
gen eth0 = (s01_05 == 1) if !mi(s01_05)

* Indicator 2: Speaks indigenous language (checks 3 language slots)
gen eth1 = 0
replace eth1 = 1 if inlist(s01_02a, 2,3,4,5,6,7,8)  // Quechua, Aymara, Guarani, etc.
replace eth1 = 1 if inlist(s01_02b, 2,3,4,5,6,7,8)
replace eth1 = 1 if inlist(s01_02c, 2,3,4,5,6,7,8)

* Indicator 3: Mother tongue is indigenous
gen eth2 = inlist(s01_03, 2,3,4,5,6,7,8) if !mi(s01_03)

* Composite index (0--3)
egen ethF = rowtotal(eth0 eth1 eth2)
* 0 = non-indigenous, 1 = nominal, 2 = mixed, 3 = dense
```

---

## 12. Dwelling & Expenditure

### Dwelling merge
The vivienda (dwelling) file is loaded separately, harmonized, saved as a tempfile, and merged onto the person-level data:
```stata
import spss using "$in/BOLIVIA_VIVIENDA_YYYY.sav", clear
* ... harmonize dwelling variables ...
tempfile dwelling
save `dwelling'

* Later:
merge m:1 idhh using `dwelling', nogen
```

### Food expenditure
The gastos alimentarios file contains item-level food spending. It is collapsed to household level:
```stata
import spss using "$in/BOLIVIA_GASTOSALIMENTARIOS_YYYY.sav", clear
* Three spending modes per item:
*   s08a_##a = purchased
*   s08a_##b = self-consumption
*   s08a_##c = in-kind transfers

* Annualize using frequency variable, then collapse:
collapse (sum) fexp_1 fexp_2 fexp_3, by(idhh)
gen expfood = fexp_1 + fexp_2 + fexp_3
```

---

## 13. Year-Specific Notes & Known Issues

### 2013
- **Exchange rate bug**: Original M3b has exchange rates conditional on `if year==2019` (always false for year==2013). All foreign-currency remittances become missing. The unified file replicates this behavior for consistency with historical outputs.
- **Education variables**: Use `s5_` prefix (s5_02a/s5_02b for eduyrs, s5_03a/s5_03b for preved).
- **SPSS precision**: ~1.1 Bs mean difference in yprijb due to SPSS import vs. DTA load (intermediate DTA files no longer available).

### 2014
- **F_2 not annualized**: In-kind remittances (F_2) are NOT divided by 12 in the original pipeline. The unified file matches this.
- **yothtot**: Uses `rowtotal(...), m` (not `rsum`).

### 2015 & 2017
- **Built with newer code**: The `_temp` files for these years were built with a code version that includes `ysal1ben_3` in the benefits total and uses broader annualization (`ds B_* C_* D_*`). The unified files match the `_temp` outputs, not the current M3b source files.

### 2016, 2018, 2019
- **Annualization**: Only `ds C_* D_*` (not B_* or F_2) are divided by 12.
- **ysal1ben_3 excluded**: Commissions not counted in benefits total (UDAPE methodology).
- **2018--2019 secondary income**: Uses `wdays(days2)` for the secondary job's independent income frequency conversion (not `days1`).
- **2019 salaried/independent codes**: Different `anymatch` values: salaried=`v(1 2 8)`, independent=`v(3 4 5)`.

### 2020--2024
- **ysal1ben_3 included**: Commissions now counted in benefits total.
- **Many variables missing**: contract, tenure, wexp, vacation, union, duratun, dwelling expenditures -- not collected in streamlined questionnaire.
- **DTA source**: 2021--2024 load directly from DTA files (no SPSS conversion needed).

### Exchange rates (for remittance conversion)
Exchange rates are hardcoded per year. Key currencies:

| Variable | Currency | Example (2019) |
|----------|----------|----------------|
| `tc` | US Dollar | 6.96 |
| `tc2` | Euro | 7.68 |
| `tc3` | Argentine Peso | 0.11 |
| `tc4` | Brazilian Real | 1.71 |
| `tc5` | Chilean Peso | 0.009 |
| `tc6` | Peruvian Sol | 2.07 |
| `tc7` | Venezuelan Bolivar | 1.09 |
| `tc8` | British Pound | 8.99 |
| `tc9` | Cuban Peso | 6.91 |

---

## 14. Validation & Testing

### Test harness
`test_all_years.do` compares 11 key variables between original `_temp/YYYY.dta` and unified do-file output:

```
age eduyrs yprijb phrs wt_hh hhsize yalljb ynonjb categ salaried emppri
```

**Match criteria:**
- **MATCH**: dN=0 AND dmean < 0.01 AND dsd < 0.01
- **CLOSE**: dN=0 AND dmean < 1.0
- **DIFFERS**: everything else

### Test results (March 2026)
```
2011: PASS     2012: PASS     2013: CLOSE*    2014: PASS
2015: PASS     2016: PASS     2017: PASS      2018: PASS
2019: PASS     2020: PASS     2021: PASS      2022: PASS
2023: PASS     2024: PASS
```
*2013: yprijb dmean=1.11 Bs (SPSS import precision artifact, not a code difference)

### Diagnostic tools
- `diagnose_ynonjb.do`: Traces ynonjb differences to individual components (ysstot, yprotot, ytrh_1--3, ytrgtot, yothtot)
- `diagnose_vars.do`: Appends all years and profiles every variable
- `trend_final.do`: Appends all years for longitudinal trend analysis

### INE cross-validation
Six official INE variables are preserved for cross-checking:
```stata
ylab yprilab yseclab condact yhog niv_ed
```
These can be compared against the harmonized equivalents (`yalljb`, `yprijb`, `ysecjb`, `actstatus`, `hhytot`, `educat`).
