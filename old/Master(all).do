clear all
set more off
*==============================================================================*
*==============================================================================*
**																			  **
**		=      BOLIVIA'S HOUSEHOLDS SURVEY HARMONIZATION MODULE 	    =	  **
** 		COUNTRY  :  BOLIVIA												  	  **
**		YEAR	 :  2011-2024												  **
**									>> versioning status: RC 2		(B01)	  **
**																			  **
**																			  **
**	  	           ----> ALL IN ONE MASTER FILE <-----						  **
***																			 ***
*==============================================================================*
*==============================================================================*




*==============================================================================*
* 				(I)  set folder path and choose user
*==============================================================================*

local user = 2
// users:
// WHL  -> 2
// GP   -> 1
// PO   -> 0

* MAIN PATH
if `user' == 0 { // user

	global path  "D:\_DATA\Bolivia\!Harmonized\_HouseholdSurvey"
	global data  "D:\_DATA\Bolivia\!Harmonized\_data(raw)"
	global data2 "D:\_DATA\Bolivia\!Harmonized"
}
if `user' == 1 { // user

	global path  "D:\ARU\_Harmon(bol)"
	global data  "D:\ARU\_Harmon(bol)\_data(raw)"
	global data2 "D:\ARU\_Harmon(bol)"
}
if `user' == 2 { // user

	global path  "/Users/whl/pCloud Drive/_GitHub/_dofiles/BO.HouseholdSurvey"
	global data  "/Users/whl/pCloud Drive/_Data/_BOL/_data(raw)"
	global data2 "/Users/whl/pCloud Drive/_Data/_BOL"
}


	global out 		"${path}/_out"
	global log 		"${path}/_log"
	global temp 	"${path}/_temp"
	global script   "${path}/!_do(arm)"
	global cb       "${path}/_codebook"

	adopath + "$path/_ado"

	global country 		"Bolivia"
	global ISO_alpha  	"BOL"
	global ISO_num  	"068"
	global version      "RC 2"


	*-----------------------------  (pooled dataset switch) [on/off]
	local sw_pool "on"
	*-----------------------------

*==============================================================================*
* 		(II)  runs yearly master files and provides year specific paths
*==============================================================================*

forval year = 2011/2024 {

	* data source (2011-2020: _data(raw)/; 2021+: different paths)
	if `year' <= 2020 {
		global in "${data}/`year'/"
	}
	else if `year' == 2022 {
		* 2022 data is in BD_EH2022 subdirectory
		global in "${data2}/2022/BD_EH2022/"
	}
	else {
		* 2021, 2023, 2024: data directly in year folder
		global in "${data2}/`year'/"
	}

	* runs yearly master
	do "${script}/_`year'/_`year'.do"  master

}


if "`sw_pool'" == "on" {

   *===========================================================================*
	* 		(III)  appends all available years into a pooled dataset
	*==========================================================================*

	local i = 1
	forval year = 2011/2024 {

		if `i' == 1 {
			use "${temp}/`year'.dta",clear
		}
		else {
			append using "${temp}/`year'.dta", force
		}

		local ++i
	}


	*==========================================================================*
	* 		(IV)  saves pooled dataset
	*==========================================================================*

	compress
	save "${out}/BOL_EH(all).dta", replace


}
