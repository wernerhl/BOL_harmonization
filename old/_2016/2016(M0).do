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
**		DATASET	 :  INE's 2016' downloaded data set 						  **
**																			  **	
**								--------> SECTION: Expenditure		 		  **	
** 		COUNTRY  :  BOLIVIA												  	  **
**		YEAR	 :  2016													  **
**		-----------------------------------------------------------------	  **																				  
**		Coding team:					 									  **				
**		-----------------------------------------------------------------	  ** 	
**		(IN)  DATA FILE : 													  **	
**		(OUT) DATA FILE : EH2016(M0).dta									  **	
**		-----------------------------------------------------------------     **
**		COMMENTS		 :	guillermo.prado@ucb.edu.bo					      **
**																			  **		   
**																			  **		   
**									>> versioning status: BETA 4	(B01)	  **	  	   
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
	global path  "D:\ARU\_Harmon(bol)"
	}
	if `user' == 2 { // user
	global path  "D:\_DATA\!harmonized\_BOL\_EH"
	}
	* SUBFOLDERS						
	global in 		"$path\_data(raw)\2016\"
	global out 		"$path\_out\"
	global log 		"$path\_log\"
	global temp 	"$path\_temp\"		
	*----------------------------------------------------*
	global country 		"Bolivia"	
	global ISO_alpha  	"BOL"
	global ISO_num  	"068"
	global version      "Beta 4"
  }
}			


						 


	    
/* 
				--- SCRIPT BRIEF INDEX ---

please fill with the order of the sections.

					 
				
*/			

	 			
				
				***********************************************
				***********************************************
				***********************************************
				***********************************************
					 *===== MAIN CODE STARTS HERE =====* 
					 


*---------------------------------
use "$in/eh2016(per).dta", clear
*---------------------------------					 
local year 	2016					 
*---------------------------------


*=============================================================================*
* 				(1)   BASIC DATA INDENTIFIERS  
*=============================================================================*					 

* version control (string)
cap drop version
gen version = "$version"

* version control (date string)   -> system defined global 
cap drop version_date
gen version_date = "$S_DATE"
					 
* year					 
cap drop year
gen year = `year'

* country name (string)
cap drop country 
gen country = "$country"

* country ISO Alpha-3 code
cap drop ISO
gen ISO = "$ISO_alpha"

* country ISO numeric code
cap drop ISO_cod
gen ISO_cod = "$ISO_num"


*---------------------
local p1 version version_date year country ISO ISO_cod
*---------------------
 					 
*=============================================================================*
* 			 	(2)   SAMPLING AND GEOGRAPHIC VARIABLES
*=============================================================================*						 

*------------------------------------------------------------------------------*
*  GEOGRAPHIC VARS
*------------------------------------------------------------------------------*			
		 
* Subnational level 1: region  (numeric)					 
cap drop region
gen region = depto

* subnational level 2: city    (numeric)
cap drop city 
gen city = .

* rural areas (dummy) 
cap drop rural
gen rural = (area == 2) if !mi(area) 				 
					 

*------------------------------------------------------------------------------*
*  SAMPLING VARS
*------------------------------------------------------------------------------*						 

* primary sampling unit  (string)					 
cap drop psu
gen psu = upm					 
					 
* Statistical strata     (string)
cap drop strata1
gen strata1 = estrato 					 

* Geographic strata (if bi-etapic sampling desing and available, string)					 		 
cap drop strata2
gen strata2 = .

* sampling weights
cap drop wt_hh
gen wt_hh = factor
*------------------------
local p2 region city rural psu strata1 strata2 wt_hh
*------------------------

*=============================================================================*
* 			 	(3)   HOUSEHOLD AND PERSON ID VARIABLES 
*=============================================================================*	


* STORES DEFAULT HH ID IN DATASET (string) -------------------------------------
cap drop _idcheck 
gen _idcheck = folio 

* PERSON'S ID IN SURVEY --------------------------------------------------------
cap drop idper
gen idper = nro

* UNIQUE HH ID FOR THE HARMONIZED SET ------------------------------------------


* obtaining a HH number variable
preserve
sort _idcheck idper
keep _idcheck

tempfile hh 
bys _idcheck: keep if _n == 1

gen hhnro = string(_n)

save "`hh'"
restore

merge m:1 _idcheck using "`hh'", nogen


* building a new HH ID

*(1)  creating space in the HHNRO variable up to the 100000's place

replace hhnro = "00000" + hhnro 		if strlen(hhnro) == 1
replace hhnro = "0000"	+ hhnro 		if strlen(hhnro) == 2
replace hhnro = "000"	+ hhnro 		if strlen(hhnro) == 3
replace hhnro = "00"	+ hhnro 		if strlen(hhnro) == 4
replace hhnro = "0"		+ hhnro 		if strlen(hhnro) == 5

*(2)  creating space in a auxiliar region variable up to the 10's place
cap drop aux 
gen aux = string(region)
replace aux = "0" + aux if strlen(aux)==1

*(3)  concatanatIin final string id of the household
cap drop idhh
gen idhh = "$ISO_num" + "-" + string(year) + "-" + hhnro + aux 



*------------------------
local p3 idper idhh _idcheck 
*------------------------


*=============================================================================*
* 				(4)   BASIC DEMOGRAFIC CHARACTERISTICS 
*=============================================================================*	

*SEX (Female dummy)
cap drop female 
gen female = (s02a_02==2) if !mi(s02a_02)

*MARITAL STATUS (civil status)
cap drop marital 
gen marital = s02a_10

recode marital ///
					2 = 1 /// Casado (married)
					3 = 2 /// convieinte o concuvino (living together)
					1 = 3 /// Soltero (single)
				  4 5 = 4 /// divorciado/separadado (divorced/separated)
					6 = 5  *=. // Viudo(a) (widowed)

					
* DECLARED AGE IN YEARS - declared (ages of 100 of higher, are set to missing values )
cap drop age 
gen age = s02a_03 if s02a_03<100 		


* DATE OF BIRTH 
cap drop bdate
cap drop _d*
*(1) get day, month and year variables if spearated into numeric values

gen _d1 =  s02a_04b  // month
gen _d2 =  s02a_04a  // day
gen _d3 =  s02a_04c  // year

gen bdate = mdy(_d1, _d2, _d3)
format bdate %td			

* COMPUTED AGE IN YEAR TO APROXIMATE INTERVIEW DATE (NOV 30TH  IN BOLIVIA)
cap drop age_c
personage bdate, currdate(mdy(11,30,`year')) gen(age_c)


					
*------------------------------------------------------------------------------*
*   	 		  RELATIONSHIPS AMONG HOUSEHOLD MEMBERS 
*------------------------------------------------------------------------------*

*RELAT (relationship to the head of the household)
cap drop relat 
gen relat = s02a_05

recode relat ///
					1 = 1 /// Jefe de hogar  (Head)	
					2 = 2 /// Esposa/Concuvina  (Spouse)
				  3 4 = 3 /// Hijo(a) (Child)
					7 = 4 /// Padre/Madre (Father/Mother)
					9 = 5 /// Nieto (Grandchild)
				    5 = 6 /// Hijo(a) politica (Son/daugther in law)
			   6 8 10 = 7 /// Otro familiar (Other relative)
				   12 = 8 /// Trabajador domestico (Domestic boarder)
				11 13 = 9 *=. //  No familiar (None relative)

				
*FAMILY MEMBER (dummy for only familiar members of the HH)
cap drop hhmember 
recode relat ///
				  1/7 = 1 /// Family member
				  8/9 = 0 *=. , gen(hhmember) // Non family member 
				 
				
*HEAD of the household (dummy for the HH head - country and survey specific def.)
cap drop head
recode relat ///
				  1=1 /// household head 
				  2/9=0 *=., gen(head) // other 

*MOTHER (identifies the idper of the mother of the obs, if present in the HH)
cap drop mother 
gen mother = s02a_06c if s02a_06c<20


*FATHER (identifies the idper of the mother of the obs, if present in the HH)
cap drop father
gen father = s02a_06b if s02a_06b<20 
				  
				  

*HOUSEHOLD SIZE (only familiar members of the household)
cap drop hhsize
bys idhh: egen hhsize = total(hhmember) 				  


*HOUSEHOLD SIZE (including non familiar members of the household)
cap drop hhsize_nf
bys idhh: gen hhsize_nf = _N


*------------------------------
local p4 female marital relat hhmember head mother father hhsize hhsize_nf ///
age age_c
*------------------------------
					
					
*=============================================================================*					
* 					      POVERTY LINES 					
*=============================================================================*					

* POVERTY LINE
*cap drop z
*gen z = z 

* FOOD POVERTY LINE 
*cap drop zext
*gen zext = zext 

*-------------------------------
local p5 z zext
*-------------------------------


*=============================================================================*
* dropping non harmonized variables 
keep `p1' /// basic data id's
	 `p2' /// sampling desing variables
	 `p3' /// household and person id's
	 `p4' /// basic demographic variables 
	 `p5' ///  poverty lines  
	 ylab yprilab yseclab condact yhog niv_ed
	 
*=============================================================================*		

order year country ISO ISO_cod idhh idper region city rural psu strata* `p4' , first 


*-------------------------------------
compress
save "$temp/2016(M0).dta", replace
*-------------------------------------

savesome _idcheck idper hhmember hhsize age using "$temp/suplemental.dta",replace


			 