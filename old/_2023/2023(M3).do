clear all
set more off
args on
*==============================================================================*
**		=      BOLIVIA'S HOUSEHOLDS SURVEY HARMONIZATION MODULE 	    =	  **
**		DATASET	 :  INE's 2023 downloaded data set (SPSS format)	  **
**								--------> SECTION: Labor & Income	  **
** 		COUNTRY  :  BOLIVIA		YEAR: 2023							  **
**		(OUT) DATA FILE : EH2023(M3).dta							  **
**									>> versioning status: BETA 0	  **
*  2023: M3 wrapper - calls M3a (labor) and M3b (non-labor), then merges	   *
*  and computes aggregate income variables								       *
*==============================================================================*


*------------------------------------------------------------------------------*
*                    		 WORKING DIRECTORIES
* ---------------------------------------------------------------------------- *


if "$master" != "on"     {
	if "`on'" == " " {
	local user = 2
	if `user' == 2 {
	global path  "/Users/whl/pCloud Drive/_GitHub/_dofiles/BO.HouseholdSurvey"
	}
	global in 		"$path/_data(raw)/2023/"
	global out 		"$path/_out/"
	global log 		"$path/_log/"
	global script   "$path/!_do(arm)"
	global temp 	"$path/_temp/"
	adopath + "$path/_ado"
	}

}



				***********************************************
				***********************************************
				***********************************************
				***********************************************
					 *===== MAIN CODE STARTS HERE =====*


local year 2023


*=========================================================================*
			*	(1) RUNNING LABORAL AND NON LABORAL INCOMES + sp
*=========================================================================*

do "$script/_`year'/`year'(M3a).do" on
do "$script/_`year'/`year'(M3b).do" on


*=========================================================================*
			*   (2) MERGE DATA
*=========================================================================*

merge 1:1  _idcheck idper using "$temp/`year'(M3a)", nogen
cap merge 1:1  _idcheck idper using "$temp/suplemental", nogen


*=========================================================================*
			*   (3) COMPUTES AGGREGATED INCOME VARIABLES
*=========================================================================*

** TOTAL PERSONAL INCOME --------------------------------------------------
cap drop ypertot
egen ypertot = rowtotal(yalljb ynonjb),m


*-------------------------------------------------------------------------*
* 					* HOUSEHOLD INCOME *
*-------------------------------------------------------------------------*

** LABOR HOUSEHOLD INCOME
bys _idcheck: egen hhyjb = total(yalljb)  if hhmember ==1

** NON-LABOR HOUSEHOLD INCOME

foreach x in protot sstot trhtot trgtot othtot nonjb{
	cap drop hhy`x'
	bys _idcheck: egen hhy`x' = total(y`x') if hhmember == 1
}

cap drop yhhtot
egen hhytot = rowtotal(hhyjb hhynonjb),m

*-------------------------------------------------------------------------*
* 					* PERCAPITA INCOME TERMS INCOME *
*-------------------------------------------------------------------------*


foreach x in jb protot sstot /*trhtot*/ trgtot othtot nonjb{
  cap drop 	ypc`x'
  gen ypc`x' = hhy`x'
}

cap drop ypctot
gen ypctot = hhytot/hhsize



*-----------------------------
erase "$temp/`year'(M3a).dta"
erase "$temp/`year'(M3b).dta"

compress
save "$temp/`year'(M3).dta", replace
*-----------------------------


