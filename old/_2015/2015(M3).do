clear all
set more off 
args on	
*==============================================================================*
*==============================================================================*
***																			 ***
**		 																	  **
**																			  **
**	 	-----------------------------------------------------------------	  **		
**		=      BOLIVIA'S HOUSEHOLDS SURVEY HARMONIZATION MODULE 	    =	  **	
**		-----------------------------------------------------------------	  **	
**		OBJECTIVE: 	 cleaning, shaping data and variable    				  **
**					 standarization. 										  **
**		-----------------------------------------------------------------     **
**		DATASET	 :  INE's 2015' downloaded data set 						  **
**																			  **	
**								--------> SECTION: Expenditure		 		  **	
** 		COUNTRY  :  BOLIVIA												  	  **
**		YEAR	 :  2015													  **
**		-----------------------------------------------------------------	  **																				  
**		Coding team:					 									  **				
**		-----------------------------------------------------------------	  ** 	
**		(IN)  DATA FILE : 													  **	
**		(OUT) DATA FILE : EH2015(M3).dta									  **	
**		-----------------------------------------------------------------     **
**		COMMENTS		 :	guillermo.prado@ucb.edu.bo					      **
**																			  **		   
**																			  **		   
**									>> versioning status: BETA 5	(B01)	  **	  	   
***																			 ***		   
*==============================================================================*
*==============================================================================*		   
			
			
								 			
*------------------------------------------------------------------------------*							
*                    		 WORKING DIRECTORIES												
* ---------------------------------------------------------------------------- *	

if "$master" == "on" {
	display in red "--WARNING-- : " ///
	" working directory (WD)  defined in master file will be used," ///
	" WD locally defined wont apply" 
}		

if "$master" != "on"     {
	
	if missing("`on'") {
		
 	local user = 1
	// users:
	// Guillermo Prado -> 1
	// Pavel Ojeda     -> 2
	
	* MAIN PATH
	if `user' == 1 { // user
	global path  "D :\ARU\_Harmon(bol)"
	}
	if `user' == 2 { // user
	global path  "D:\_DATA\!harmonized\_BOL\_EH"
	}
	* SUBFOLDERS						
	global in 		"$path\_data(raw)\2015\"
	global out 		"$path/_out/"
	global log 		"$path/_log/"
	global script   "$path/!_do(arm)"
	global temp 	"$path/_temp/"	
  }		
}			


		
				
				***********************************************
				***********************************************
				***********************************************
				***********************************************
					 *===== MAIN CODE STARTS HERE =====* 
					 

local year 2015					 


*=========================================================================*
			*	(1) RUNNING LABORAL AND NON LABORAL INCOMES + sp
*=========================================================================*

do "$script/_`year'/`year'(M3a).do" on 
do "$script/_`year'/`year'(M3b).do" on 


*=========================================================================*
			*   (2) MERGE DATA 
*=========================================================================*

merge 1:1  _idcheck idper using "$temp/`year'(M3a)", nogen 
merge 1:1  _idcheck idper using "$temp/suplemental", nogen 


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


