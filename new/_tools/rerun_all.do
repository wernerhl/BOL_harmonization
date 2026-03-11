set more off
capture log close
log using "/tmp/stata_run/rerun_all.log", replace text

global path  "/Users/whl/pCloud Drive/_GitHub/_dofiles/BO.HouseholdSurvey"
global data  "/Users/whl/pCloud Drive/_Data/_BOL/_data(raw)"
global data2 "/Users/whl/pCloud Drive/_Data/_BOL"
global out   "${path}/_out"
global log   "${path}/_log"
global temp  "${path}/_temp"
global script "${path}/!_do(arm)"
global cb    "${path}/_codebook"

adopath + "$path/_ado"

global country    "Bolivia"
global ISO_alpha  "BOL"
global ISO_num    "068"
global version    "RC 2"
global master     "on"

* ==============================
* TEST 2015
* ==============================
di _n(3) "====== RE-RUNNING 2015 ======"
global in "${data}/2015/"
cap noisily do "${script}/_2015/_2015.do" master

if _rc {
    di as error "=== 2015 FAILED with rc=" _rc " ==="
}
else {
    di as result "=== 2015 COMPLETED ==="
    use "$temp/2015.dta", clear
    di "Obs: " _N
    di "Wall material:"
    tab dwwall
    di "Floor material:"
    tab dwfloor
}

* ==============================
* TEST 2016
* ==============================
di _n(3) "====== RE-RUNNING 2016 ======"
global in "${data}/2016/"
cap noisily do "${script}/_2016/_2016.do" master

if _rc {
    di as error "=== 2016 FAILED with rc=" _rc " ==="
}
else {
    di as result "=== 2016 COMPLETED ==="
    use "$temp/2016.dta", clear
    di "Obs: " _N
}

* ==============================
* TEST 2017
* ==============================
di _n(3) "====== RE-RUNNING 2017 ======"
global in "${data}/2017/"
cap noisily do "${script}/_2017/_2017.do" master

if _rc {
    di as error "=== 2017 FAILED with rc=" _rc " ==="
}
else {
    di as result "=== 2017 COMPLETED ==="
    use "$temp/2017.dta", clear
    di "Obs: " _N
}

* ==============================
* TEST 2018
* ==============================
di _n(3) "====== RE-RUNNING 2018 ======"
global in "${data}/2018/"
cap noisily do "${script}/_2018/_2018.do" master

if _rc {
    di as error "=== 2018 FAILED with rc=" _rc " ==="
}
else {
    di as result "=== 2018 COMPLETED ==="
    use "$temp/2018.dta", clear
    di "Obs: " _N
}

* ==============================
* TEST 2019
* ==============================
di _n(3) "====== RE-RUNNING 2019 ======"
global in "${data}/2019/"
cap noisily do "${script}/_2019/_2019.do" master

if _rc {
    di as error "=== 2019 FAILED with rc=" _rc " ==="
}
else {
    di as result "=== 2019 COMPLETED ==="
    use "$temp/2019.dta", clear
    di "Obs: " _N
}

* ==============================
* TEST 2020
* ==============================
di _n(3) "====== RE-RUNNING 2020 ======"
global in "${data}/2020/"
cap noisily do "${script}/_2020/_2020.do" master

if _rc {
    di as error "=== 2020 FAILED with rc=" _rc " ==="
}
else {
    di as result "=== 2020 COMPLETED ==="
    use "$temp/2020.dta", clear
    di "Obs: " _N
}

di _n(3) "====== ALL RE-RUNS COMPLETE ======"

log close
