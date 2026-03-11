set more off
capture log close
log using "/tmp/stata_run/trend_analysis.log", replace text

global temp "/Users/whl/pCloud Drive/_GitHub/_dofiles/BO.HouseholdSurvey/_temp"

di "============================================================"
di "  TREND ANALYSIS: Bolivia Household Survey 2011-2024"
di "============================================================"

* Append all years
local first = 1
forval yr = 2011/2024 {
    if `first' {
        use "$temp/`yr'.dta", clear
        local first = 0
    }
    else {
        append using "$temp/`yr'.dta", force
    }
}

di "Total appended: " _N " observations"
tab year

di _n(3) "============================================================"
di "  (1) SAMPLE SIZE BY YEAR"
di "============================================================"
tab year, mi

di _n(3) "============================================================"
di "  (2) FEMALE SHARE BY YEAR"
di "============================================================"
tab year female, row nofreq

di _n(3) "============================================================"
di "  (3) MEAN AGE BY YEAR"
di "============================================================"
table year, stat(mean age) stat(sd age) stat(n age)

di _n(3) "============================================================"
di "  (4) MARITAL STATUS DISTRIBUTION BY YEAR"
di "============================================================"
* marital: 1=married, 2=cohabiting, 3=single, 4=divorced/separated, 5=widowed
tab year marital, row nofreq

di _n(3) "============================================================"
di "  (5) RELATIONSHIP TO HEAD BY YEAR"
di "============================================================"
* relat: 1=head, 2=spouse, 3=child, 4=parent, 5=grandchild, 6=in-law, 7=other rel, 8=domestic, 9=non-rel
tab year relat, row nofreq

di _n(3) "============================================================"
di "  (6) RURAL SHARE BY YEAR"
di "============================================================"
tab year rural, row nofreq

di _n(3) "============================================================"
di "  (7) LITERACY BY YEAR"
di "============================================================"
cap tab year literacy, row nofreq

di _n(3) "============================================================"
di "  (8) MEAN EDUCATION YEARS BY YEAR"
di "============================================================"
cap table year, stat(mean eduyrs) stat(sd eduyrs) stat(n eduyrs)

di _n(3) "============================================================"
di "  (9) EMPLOYMENT (emppri) BY YEAR"
di "============================================================"
cap tab year emppri, row nofreq

di _n(3) "============================================================"
di "  (10) UNEMPLOYMENT BY YEAR"
di "============================================================"
cap tab year unemp, row nofreq

di _n(3) "============================================================"
di "  (11) MEAN PRIMARY LABOR INCOME BY YEAR"
di "============================================================"
cap table year if yprijb > 0 & !mi(yprijb), stat(mean yprijb) stat(median yprijb) stat(n yprijb)

di _n(3) "============================================================"
di "  (12) DWELLING TYPE BY YEAR"
di "============================================================"
cap tab year dwtype, row nofreq

di _n(3) "============================================================"
di "  (13) WALL MATERIAL BY YEAR"
di "============================================================"
cap tab year dwwall, row nofreq

di _n(3) "============================================================"
di "  (14) ROOF MATERIAL BY YEAR"
di "============================================================"
cap tab year dwroof, row nofreq

di _n(3) "============================================================"
di "  (15) FLOOR MATERIAL BY YEAR"
di "============================================================"
cap tab year dwfloor, row nofreq

di _n(3) "============================================================"
di "  (16) WATER SOURCE BY YEAR"
di "============================================================"
cap tab year water7, row nofreq

di _n(3) "============================================================"
di "  (17) ELECTRICITY BY YEAR"
di "============================================================"
cap tab year electricity, row nofreq

di _n(3) "============================================================"
di "  (18) TOILET TYPE BY YEAR"
di "============================================================"
cap tab year toilet, row nofreq

di _n(3) "============================================================"
di "  (19) SCHOOL ENROLLMENT BY YEAR (age 6-17)"
di "============================================================"
cap tab year enroll if age>=6 & age<=17, row nofreq

di _n(3) "============================================================"
di "  (20) EDUCATION CATEGORY BY YEAR (age 25+)"
di "============================================================"
cap tab year educat if age>=25, row nofreq

di _n(3) "============================================================"
di "  (21) HH SIZE BY YEAR"
di "============================================================"
cap table year, stat(mean hhsize) stat(sd hhsize) stat(n hhsize)

di _n(3) "============================================================"
di "  (22) REGION DISTRIBUTION BY YEAR"
di "============================================================"
tab year region, row nofreq

di _n(3) "============================================================"
di "  (23) FOOD EXPENDITURE BY YEAR (HH level)"
di "============================================================"
cap table year if expfood > 0 & !mi(expfood), stat(mean expfood) stat(median expfood) stat(n expfood)

di _n(3) "============================================================"
di "  (24) HEALTH INSURANCE (ss_short) BY YEAR"
di "============================================================"
cap tab year ss_short if emppri==1, row nofreq

di _n(3) "============================================================"
di "  (25) AFP AFFILIATION BY YEAR"
di "============================================================"
cap tab year afp if emppri==1, row nofreq

di _n(3) "============================================================"
di "  DONE"
di "============================================================"

log close
