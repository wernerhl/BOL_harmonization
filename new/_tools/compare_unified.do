set more off
capture log close
log using "/tmp/stata_run/compare_unified.log", replace text

* Load unified version
use "/Users/whl/pCloud Drive/_GitHub/_dofiles/BO.HouseholdSurvey/_temp/2023.dta", clear
di "=== UNIFIED VERSION ==="
di "Obs: " _N
sum age eduyrs yprijb phrs wt_hh hhsize yalljb ynonjb

* Rename to _u suffix for comparison
foreach v in age eduyrs yprijb phrs wt_hh hhsize yalljb ynonjb categ salaried emppri {
	rename `v' `v'_u
}
gen _source = "unified"
tempfile unified
save "`unified'"

* Now run the ORIGINAL modular pipeline
di _n(3) "=== RUNNING ORIGINAL MODULAR PIPELINE ==="
global master "on"
global path  "/Users/whl/pCloud Drive/_GitHub/_dofiles/BO.HouseholdSurvey"
global data  "/Users/whl/pCloud Drive/_Data/_BOL"
global in    "${data}/2023/"
global out   "${path}/_out"
global log   "${path}/_log"
global temp  "${path}/_temp"
global script "${path}/!_do(arm)"
global cb    "${path}/_codebook"
adopath + "$path/_ado"
global country  "Bolivia"
global ISO_alpha "BOL"
global ISO_num   "068"
global version   "Beta 0"

cap confirm file "${data}/2023/EH2023_Persona.sav"
if !_rc global in "${data}/2023/"

timer on 2
do "$script/_2023/_2023.do" master
timer off 2

di _n "=== ORIGINAL VERSION ==="
di "Obs: " _N
sum age eduyrs yprijb phrs wt_hh hhsize yalljb ynonjb

* Compare key variables
di _n(3) "=== COMPARISON ==="

* Merge with unified
merge 1:1 _idcheck idper using "`unified'", nogen

* Check differences
foreach v in age eduyrs yprijb phrs wt_hh hhsize yalljb ynonjb categ salaried emppri {
	cap confirm variable `v'_u
	if !_rc {
		gen diff_`v' = `v' - `v'_u
		qui count if diff_`v' != 0 & !mi(diff_`v')
		di "`v': " r(N) " differences out of " _N " obs"
	}
}

di _n "=== TIMER (original pipeline) ==="
timer list 2

log close
