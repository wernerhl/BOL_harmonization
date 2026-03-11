set more off
capture log close
log using "/tmp/stata_run/test_all_years.log", replace text

* ===========================================================================
* TEST ALL UNIFIED DO-FILES vs ORIGINAL PIPELINE OUTPUTS
* Strategy:
*   1. Back up original .dta from _temp
*   2. Run unified do-file (writes to _temp/YYYY.dta)
*   3. Compare unified output vs backed-up original
*   4. Restore original
* ===========================================================================

global path  "/Users/whl/pCloud Drive/_GitHub/_dofiles/BO.HouseholdSurvey"
global data  "/Users/whl/pCloud Drive/_Data/_BOL"
global temp  "${path}/_temp"

* Key variables to compare (present across most years)
local keyv age eduyrs yprijb phrs wt_hh hhsize yalljb ynonjb categ salaried emppri

local allyears 2011 2012 2013 2014 2015 2016 2017 2018 2019 2020 2021 2022 2023 2024

local pass = 0
local fail = 0

foreach yr of local allyears {

	di _n(3) as result "============================================================"
	di as result "  TESTING YEAR `yr'"
	di as result "============================================================"

	* --- Step 1: Load & save original output as backup ---
	cap confirm file "$temp/`yr'.dta"
	if _rc {
		di as error "  SKIP: No original output for `yr'"
		continue
	}

	use "$temp/`yr'.dta", clear
	local orig_N = _N
	qui ds
	local orig_vars : word count `r(varlist)'
	di as text "  Original: `orig_N' obs, `orig_vars' variables"

	* Save summary stats of key vars from original
	foreach v of local keyv {
		cap confirm variable `v'
		if !_rc {
			qui sum `v'
			local o_`v'_N = r(N)
			local o_`v'_mean = r(mean)
			local o_`v'_sd = r(sd)
		}
		else {
			local o_`v'_N = -1
		}
	}

	* Back up original
	save "/tmp/stata_run/backup_`yr'.dta", replace

	* --- Step 2: Run the unified do-file ---
	di as text "  Running unified do-file..."
	timer clear 1
	timer on 1

	capture noisily do "/tmp/stata_run/`yr'_unified.do"
	local rc1 = _rc

	timer off 1
	qui timer list 1
	local elapsed = r(t1)

	if `rc1' != 0 {
		di as error "  FAIL: `yr' unified do-file returned error `rc1'"
		* Restore original
		copy "/tmp/stata_run/backup_`yr'.dta" "$temp/`yr'.dta", replace
		local ++fail
		continue
	}

	di as text "  Unified completed in " %5.1f `elapsed' " seconds"

	* --- Step 3: Load unified output ---
	use "$temp/`yr'.dta", clear
	local u_N = _N
	qui ds
	local u_vars : word count `r(varlist)'
	di as text "  Unified:  `u_N' obs, `u_vars' variables"

	* --- Step 4: Compare obs count ---
	if `u_N' != `orig_N' {
		di as error "  WARNING: Obs count differs! Original=`orig_N' Unified=`u_N'"
	}
	else {
		di as result "  Obs count matches: `u_N'"
	}

	* --- Step 5: Compare key variable summary stats ---
	local yr_ok = 1
	foreach v of local keyv {
		cap confirm variable `v'
		if !_rc {
			qui sum `v'
			local u_N_v = r(N)
			local u_mean = r(mean)
			local u_sd = r(sd)

			if `o_`v'_N' == -1 {
				di as text "    `v': new in unified (N=`u_N_v')"
			}
			else {
				local diff_N = `u_N_v' - `o_`v'_N'
				local diff_m = abs(`u_mean' - `o_`v'_mean')
				local diff_s = abs(`u_sd' - `o_`v'_sd')

				if `diff_N' == 0 & `diff_m' < 0.01 & `diff_s' < 0.01 {
					di as result "    `v': MATCH (N=`u_N_v' mean=" %12.4f `u_mean' ")"
				}
				else if `diff_N' == 0 & `diff_m' < 1 {
					di as text "    `v': CLOSE (dN=`diff_N' dmean=" %8.4f `diff_m' " dsd=" %8.4f `diff_s' ")"
				}
				else {
					di as error "    `v': DIFFERS (dN=`diff_N' dmean=" %8.4f `diff_m' " dsd=" %8.4f `diff_s' ")"
					local yr_ok = 0
				}
			}
		}
		else {
			if `o_`v'_N' != -1 {
				di as error "    `v': MISSING in unified (was in original)"
				local yr_ok = 0
			}
		}
	}

	* --- Step 6: Restore original ---
	copy "/tmp/stata_run/backup_`yr'.dta" "$temp/`yr'.dta", replace
	cap erase "/tmp/stata_run/backup_`yr'.dta"

	if `yr_ok' {
		di as result "  PASS: `yr'"
		local ++pass
	}
	else {
		di as error "  DIFFERENCES FOUND: `yr'"
		local ++fail
	}
}

di _n(3) as result "============================================================"
di as result "  FINAL SUMMARY"
di as result "============================================================"
di as result "  Passed: `pass' / " (`pass' + `fail')
di as result "  Failed: `fail' / " (`pass' + `fail')
di as result "============================================================"

log close
