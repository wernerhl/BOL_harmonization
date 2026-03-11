clear all
set more off 
args master
*==============================================================================*
*==============================================================================*
**																			  **
**		=      BOLIVIA'S HOUSEHOLDS SURVEY HARMONIZATION MODULE 	    =	  **	
** 		COUNTRY  :  BOLIVIA												  	  **
**		YEAR	 :  2019													  **
**									>> versioning status: BETA 1	(B01)	  **	  	   
***																			 ***		   
*==============================================================================*
*==============================================================================*		   
			

			
			
*------------------
local year 2019
*------------------			
					
					
					
if missing("`master'") {
	
	local user = 0
	// users:
	// WHL  -> 2
	// GP   -> 1
	// PO   -> 0
	
	* MAIN PATH
	if `user' == 0 { // user
	global path  "D:\_CLOUD\_RA2021\_Guillermo\_Harmon(bol)"
	}
	if `user' == 1 { // user
	global path  "D:\ARU\_Harmon(bol)"
	}
	if `user' == 2 { // user
	global path  "/Users/whl/pCloud Drive/_!RAs/_Pavel/_Harmon(BOL).V0/_beta2"
	}
	
	global in 		"$path/_data(raw)/`year'/"
	global out 		"$path/_out/"
	global log 		"$path/_log/"
	global temp 	"$path/_temp/"	
	global script   "$path/!_do(arm)"
	global cb       "$path/_codebook"
	
	adopath + "$path/_ado"
	
	global country 		"Bolivia"	
	global ISO_alpha  	"BOL"
	global ISO_num  	"068"
	global version      "Beta 1"
}


  

* ============================================================================*
					* (A)  RUNNING SCRIPTS 
* ============================================================================*			
			
* (0) BASE IDENTIFICATION VARS AND DEMOGRAPHICS 
  do "$script/_`year'/`year'(M0).do" on

* (1) DWELLING CHARACTERISTICS AND DURABLES 
  do "$script/_`year'/`year'(M1).do" on

* (2) EDUCATION							
  do "$script/_`year'/`year'(M2).do" on	

* (3) LM - LABOR AND NONLABOR INCOME
  do "$script/_`year'/`year'(M3).do" on
 
* (4) SOCIAL PROTECTION 
  do "$script/_`year'/`year'(M4).do" on	

* (5) HEALTH, MIGRATION AND TICs
  do "$script/_`year'/`year'(M5).do" on		

* (6) EXPENDITURE 
  do "$script/_`year'/`year'(M6).do" on 

* (7) ITEM — no M7 module for 2019
*  do "$script/_`year'/`year'(M7).do" on
 


* ============================================================================*
				* (B) DATA MERGE AND CONSOLIDATION 
*============================================================================*				
local year 2019

forval i = 0/6 {

	
	if `i' == 0 {									
	di as result "opening main module data" 
	use "$temp/`year'(M`i').dta",clear	
	}
	di as text "merging module:" _skip(1) as result "(`i')" 
	if (`i' == 1 | `i' == 6) {						// merges HH level modules
	merge m:1 _idcheck using "$temp/`year'(M`i').dta", nogen 
	}
	if (`i' == 2 | `i' == 3 | `i' == 4 | `i' == 5) {
	
	merge 1:1 _idcheck idper using "$temp/`year'(M`i').dta", nogen 
	}
	
}
order version*, first
order _idcheck, last


* ============================================================================*
				* (C) APPLYING LABELS 
*============================================================================*	


iecodebook apply using "$cb/M0.xlsx"
iecodebook apply using "$cb/M1.xlsx"
iecodebook apply using "$cb/M2.xlsx"
iecodebook apply using "$cb/M3.xlsx"
iecodebook apply using "$cb/M4.xlsx"
iecodebook apply using "$cb/M5.xlsx"
*iecodebook apply using "$cb/M6.xlsx"
*iecodebook apply using "$cb/M7.xlsx"


* ============================================================================*
			* (D) SAVE DATA SET AND ERASE TEMPORAL FILES 
*============================================================================*	

forval i = 0/6 {
	erase "$temp/`year'(M`i').dta"
}

*--------------
save "$temp/`year'.dta", replace
*--------------





*~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~ Restores system adopath					
if missing("`master'") {
	qui: adopath - "$path/_ado"
}
*~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
			