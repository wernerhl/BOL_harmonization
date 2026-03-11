set more off
capture log close
log using "/tmp/stata_run/diagnose_vars.log", replace text

global temp "/Users/whl/pCloud Drive/_GitHub/_dofiles/BO.HouseholdSurvey/_temp"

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

di "Total: " _N " observations"

di _n(3) "============================================================"
di "  VARIABLE CHECK: Which variables exist?"
di "============================================================"

foreach v in literacy eduyrs emppri unemp yprijb dwtype dwwall dwroof dwfloor water7 electricity toilet enroll educat hhsize expfood ss_short afp {
    cap confirm variable `v'
    if !_rc {
        di "`v' EXISTS — non-missing: " _N - missing(`v')
    }
    else {
        di "`v' DOES NOT EXIST"
    }
}

di _n(3) "============================================================"
di "  LIST ALL VARIABLE NAMES (to find alternatives)"
di "============================================================"
describe, simple

di _n(3) "============================================================"
di "  SEARCH FOR PARTIAL MATCHES"
di "============================================================"

di "--- Variables containing 'lit' ---"
cap ds *lit*
if !_rc di r(varlist)
else di "none"

di "--- Variables containing 'edu' ---"
cap ds *edu*
if !_rc di r(varlist)
else di "none"

di "--- Variables containing 'emp' ---"
cap ds *emp*
if !_rc di r(varlist)
else di "none"

di "--- Variables containing 'unem' ---"
cap ds *unem*
if !_rc di r(varlist)
else di "none"

di "--- Variables containing 'ypri' ---"
cap ds *ypri*
if !_rc di r(varlist)
else di "none"

di "--- Variables containing 'dw' ---"
cap ds *dw*
if !_rc di r(varlist)
else di "none"

di "--- Variables containing 'water' ---"
cap ds *water*
if !_rc di r(varlist)
else di "none"

di "--- Variables containing 'elec' ---"
cap ds *elec*
if !_rc di r(varlist)
else di "none"

di "--- Variables containing 'toil' ---"
cap ds *toil*
if !_rc di r(varlist)
else di "none"

di "--- Variables containing 'enro' ---"
cap ds *enro*
if !_rc di r(varlist)
else di "none"

di "--- Variables containing 'hh' ---"
cap ds *hh*
if !_rc di r(varlist)
else di "none"

di "--- Variables containing 'exp' ---"
cap ds *exp*
if !_rc di r(varlist)
else di "none"

di "--- Variables containing 'ss_' ---"
cap ds *ss_*
if !_rc di r(varlist)
else di "none"

di "--- Variables containing 'afp' ---"
cap ds *afp*
if !_rc di r(varlist)
else di "none"

di "--- Variables containing 'size' ---"
cap ds *size*
if !_rc di r(varlist)
else di "none"

di _n(3) "============================================================"
di "  CHECK VARIABLES BY YEAR (one year at a time)"
di "============================================================"

foreach v in literacy eduyrs emppri unemp yprijb dwtype dwwall dwroof dwfloor water7 electricity toilet enroll educat hhsize expfood ss_short afp {
    cap confirm variable `v'
    if !_rc {
        di _n "--- `v' by year (non-missing counts) ---"
        bys year: count if !mi(`v')
    }
}

log close
