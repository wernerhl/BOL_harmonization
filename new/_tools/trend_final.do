set more off
capture log close
log using "/tmp/stata_run/trend_final.log", replace text

global path  "/Users/whl/pCloud Drive/_GitHub/_dofiles/BO.HouseholdSurvey"
global temp  "${path}/_temp"

* Append all years
clear
foreach year in 2011 2012 2013 2014 2015 2016 2017 2018 2019 2020 2021 2022 2023 2024 {
    cap confirm file "$temp/`year'.dta"
    if _rc {
        di as error "`year'.dta not found"
        continue
    }
    append using "$temp/`year'.dta", force
    di "`year' appended — cumulative N=" _N
}

di _n(3) "Total observations: " _N

* Create year variable if not present
cap confirm variable year
if _rc {
    di as error "No year variable found"
    log close
    exit
}

* ============================================================
* TABLE 1: DWELLING TYPE
* ============================================================
di _n(3) "========== TABLE 1: DWELLING TYPE =========="
tab year dwtype, row nofreq

* ============================================================
* TABLE 2: DWELLING OWNERSHIP
* ============================================================
di _n(3) "========== TABLE 2: DWELLING OWNERSHIP =========="
tab year ownhouse, row nofreq

* ============================================================
* TABLE 3: WALL MATERIAL
* ============================================================
di _n(3) "========== TABLE 3: WALL MATERIAL =========="
tab year dwwall, row nofreq

* ============================================================
* TABLE 4: ROOF MATERIAL
* ============================================================
di _n(3) "========== TABLE 4: ROOF MATERIAL =========="
tab year dwroof, row nofreq

* ============================================================
* TABLE 5: FLOOR MATERIAL
* ============================================================
di _n(3) "========== TABLE 5: FLOOR MATERIAL =========="
tab year dwfloor, row nofreq

* ============================================================
* TABLE 6: WATER SOURCE (7 categories)
* ============================================================
di _n(3) "========== TABLE 6: WATER SOURCE (7-cat) =========="
tab year water7, row nofreq

* ============================================================
* TABLE 7: TOILET TYPE
* ============================================================
di _n(3) "========== TABLE 7: TOILET TYPE =========="
tab year toilet, row nofreq

* ============================================================
* TABLE 8: ELECTRICITY
* ============================================================
di _n(3) "========== TABLE 8: ELECTRICITY =========="
tab year electricity, row nofreq

* ============================================================
* TABLE 9: GARBAGE DISPOSAL
* ============================================================
di _n(3) "========== TABLE 9: GARBAGE DISPOSAL =========="
tab year garbdisp, row nofreq

* ============================================================
* TABLE 10: COOKING FUEL
* ============================================================
di _n(3) "========== TABLE 10: COOKING FUEL =========="
tab year fuelcook, row nofreq

* ============================================================
* TABLE 11: EMPLOYMENT STATUS (emppri)
* ============================================================
di _n(3) "========== TABLE 11: EMPLOYMENT (emppri) =========="
tab year emppri, row nofreq

* ============================================================
* TABLE 12: UNEMPLOYMENT
* ============================================================
di _n(3) "========== TABLE 12: UNEMPLOYMENT =========="
tab year unemp, row nofreq

* ============================================================
* TABLE 13: EDUCATION CATEGORY (age 25+)
* ============================================================
di _n(3) "========== TABLE 13: EDUCATION (age 25+) =========="
tab year educat if age>=25, row nofreq

* ============================================================
* TABLE 14: LITERACY
* ============================================================
di _n(3) "========== TABLE 14: LITERACY =========="
tab year literacy, row nofreq

* ============================================================
* TABLE 15: ENROLLMENT
* ============================================================
di _n(3) "========== TABLE 15: ENROLLMENT =========="
tab year enroll, row nofreq

* ============================================================
* TABLE 16: INCOME SUMMARY
* ============================================================
di _n(3) "========== TABLE 16: INCOME (ypctot) =========="
tabstat ypctot if ypctot>0, by(year) stat(n mean p10 p25 p50 p75 p90)

* ============================================================
* TABLE 17: FOOD EXPENDITURE SUMMARY
* ============================================================
di _n(3) "========== TABLE 17: FOOD EXPENDITURE (expfood) =========="
tabstat expfood if expfood>0, by(year) stat(n mean p10 p25 p50 p75 p90)

* ============================================================
* TABLE 18: SOCIAL SECURITY (ss_short)
* ============================================================
di _n(3) "========== TABLE 18: SOCIAL SECURITY (ss_short) =========="
tab year ss_short, row nofreq

* ============================================================
* TABLE 19: EDUCATION YEARS (age 25+) — mean by year
* ============================================================
di _n(3) "========== TABLE 19: EDUCATION YEARS (age 25+) =========="
tabstat eduyrs if age>=25, by(year) stat(n mean sd p25 p50 p75)

* ============================================================
* TABLE 20: DWELLING PLASTER
* ============================================================
di _n(3) "========== TABLE 20: PLASTER ON WALLS =========="
tab year dwplast, row nofreq

* ============================================================
* TABLE 21: ROOMS & BEDROOMS — mean by year
* ============================================================
di _n(3) "========== TABLE 21: ROOMS/BEDROOMS =========="
tabstat rooms bedrooms, by(year) stat(n mean p50)

* ============================================================
* TABLE 22: BASIC SERVICES EXPENDITURE
* ============================================================
di _n(3) "========== TABLE 22: BASIC SERVICES EXPENDITURE =========="
tabstat expbstot if expbstot>0, by(year) stat(n mean p25 p50 p75)

* ============================================================
* TABLE 23: RENT EXPENDITURE
* ============================================================
di _n(3) "========== TABLE 23: RENT EXPENDITURE =========="
tabstat exprent_f if exprent_f>0, by(year) stat(n mean p25 p50 p75)

* ============================================================
* TABLE 24: SCHOOL TYPE
* ============================================================
di _n(3) "========== TABLE 24: SCHOOL TYPE =========="
tab year school, row nofreq

* ============================================================
* TABLE 25: HEALTH INSURANCE
* ============================================================
di _n(3) "========== TABLE 25: HEALTH INSURANCE =========="
cap tab year healthins, row nofreq

di _n(3) "========== TREND ANALYSIS COMPLETE =========="

log close
