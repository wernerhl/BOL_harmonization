set more off
capture log close
log using "/tmp/stata_run/diagnose_ynonjb.log", replace text

global path  "/Users/whl/pCloud Drive/_GitHub/_dofiles/BO.HouseholdSurvey"
global data  "/Users/whl/pCloud Drive/_Data/_BOL"
global temp  "${path}/_temp"

* Components of ynonjb
local compvars ysstot yprotot ytrh_1 ytrh_2 ytrh_3 ytrhtot ytrgtot yothtot ynonjb

foreach yr in 2013 2014 2016 2019 {

	di _n(3) as result "============================================================"
	di as result "  DIAGNOSING YEAR `yr' ynonjb"
	di as result "============================================================"

	* Load original
	use "$temp/`yr'.dta", clear
	di as text "  Original obs: " _N

	foreach v of local compvars {
		cap confirm variable `v'
		if !_rc {
			qui sum `v'
			local o_`v'_N = r(N)
			local o_`v'_mean = r(mean)
			local o_`v'_sd = r(sd)
			di as text "    ORIG `v': N=" %6.0f r(N) " mean=" %12.4f r(mean) " sd=" %12.4f r(sd)
		}
		else {
			local o_`v'_N = -1
			di as text "    ORIG `v': NOT FOUND"
		}
	}

	* Backup original
	save "/tmp/stata_run/backup_`yr'.dta", replace

	* Run unified
	di as text _n "  Running unified..."
	capture noisily do "/tmp/stata_run/`yr'_unified.do"
	if _rc {
		di as error "  ERROR running unified for `yr'"
		copy "/tmp/stata_run/backup_`yr'.dta" "$temp/`yr'.dta", replace
		continue
	}

	* Load unified output
	use "$temp/`yr'.dta", clear
	di as text "  Unified obs: " _N

	foreach v of local compvars {
		cap confirm variable `v'
		if !_rc {
			qui sum `v'
			di as text "    UNIF `v': N=" %6.0f r(N) " mean=" %12.4f r(mean) " sd=" %12.4f r(sd)

			if `o_`v'_N' != -1 {
				local diff_N = r(N) - `o_`v'_N'
				local diff_m = r(mean) - `o_`v'_mean'
				local diff_s = r(sd) - `o_`v'_sd'

				if abs(`diff_m') > 0.01 | `diff_N' != 0 {
					di as error "    DIFF `v': dN=`diff_N' dmean=" %12.4f `diff_m' " dsd=" %12.4f `diff_s'
				}
			}
		}
		else {
			di as text "    UNIF `v': NOT FOUND"
		}
	}

	* Restore original
	copy "/tmp/stata_run/backup_`yr'.dta" "$temp/`yr'.dta", replace
	cap erase "/tmp/stata_run/backup_`yr'.dta"
}

log close
