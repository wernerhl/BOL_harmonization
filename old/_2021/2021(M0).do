clear all
set more off
args on
*==============================================================================*
**		=      BOLIVIA'S HOUSEHOLDS SURVEY HARMONIZATION MODULE 	    =	  **
**		DATASET	 :  INE's 2021 downloaded data set (SPSS format)		  **
**								--------> SECTION: Demographics	 		  **
** 		COUNTRY  :  BOLIVIA		YEAR: 2021								  **
**		(OUT) DATA FILE : EH2021(M0).dta								  **
**									>> versioning status: BETA 0		  **
*==============================================================================*


*------------------------------------------------------------------------------*
*                    		 WORKING DIRECTORIES
* ---------------------------------------------------------------------------- *


if "$master" != "on"     {
	if "`on'" == " " {

 	local user = 2

	if `user' == 2 { // user
	global path  "/Users/whl/pCloud Drive/_GitHub/_dofiles/BO.HouseholdSurvey"
	}
	global in 		"$path/_data(raw)/2021/"
	global out 		"$path/_out/"
	global log 		"$path/_log/"
	global temp 	"$path/_temp/"
	global script   "$path/!_do(arm)"
	global cb       "$path/_codebook"

	adopath + "$path/_ado"

	global country 		"Bolivia"
	global ISO_alpha  	"BOL"
	global ISO_num  	"068"
	global version      "Beta 0"

	}
}


				 *===== MAIN CODE STARTS HERE =====*


*---------------------------------
* 2021: SPSS import (variable names same as 2020: s01a_ prefix)
import spss using "$in/EH2021_Persona.sav", clear
*---------------------------------
local year 	2021
*---------------------------------


*=============================================================================*
* 				(1)   BASIC DATA INDENTIFIERS
*=============================================================================*

* version control (string)
cap drop version
gen version = "$version"

* version control (date string)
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

* Geographic strata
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

*(3)  concatenating final string id of the household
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
gen female = (s01a_02==2) if !mi(s01a_02)

*MARITAL STATUS (civil status)
* 2021+: marital status moved to s01a_10 (s01a_09 is ethnicity/PIOC in 2021+)
* Coding: 1=Soltero, 2=Casado, 3=Conviviente, 4=Separado, 5=Divorciado, 6=Viudo
cap drop marital
gen marital = s01a_10

recode marital ///
					2 = 1 /// Casado (married)
					3 = 2 /// conviviente o concubino (living together)
					1 = 3 /// Soltero (single)
				  4 5 = 4 /// divorciado/separado (divorced/separated)
					6 = 5  *=. // Viudo(a) (widowed)


* DECLARED AGE IN YEARS
cap drop age
gen age = s01a_03 if s01a_03<100


* DATE OF BIRTH
cap drop bdate
cap drop _d*
gen _d1 =  s01a_04b  // month
gen _d2 =  s01a_04a  // day
gen _d3 =  s01a_04c  // year

gen bdate = mdy(_d1, _d2, _d3)
format bdate %td

* COMPUTED AGE IN YEAR TO APPROXIMATE INTERVIEW DATE (NOV 30TH IN BOLIVIA)
cap drop age_c
personage bdate, currdate(mdy(11,30,`year')) gen(age_c)



*------------------------------------------------------------------------------*
*   	 		  RELATIONSHIPS AMONG HOUSEHOLD MEMBERS
*------------------------------------------------------------------------------*

*RELAT (relationship to the head of the household)
* 2021: 12-code scheme (same as 2020)
*   1=Jefe, 2=Esposa/Conviviente, 3=Hijo/a, 4=Yerno/Nuera,
*   5=Hermano/a, 6=Padres, 7=Suegros, 8=Nieto/a,
*   9=Otro pariente, 10=Otro no pariente, 11=Empleada, 12=Pariente empleada
cap drop relat
gen relat = s01a_05

recode relat ///
					1 = 1 /// Jefe de hogar  (Head)
					2 = 2 /// Esposa/Conviviente  (Spouse)
				    3 = 3 /// Hijo(a) (Child)
					6 = 4 /// Padre/Madre (Father/Mother)
					8 = 5 /// Nieto (Grandchild)
				    4 = 6 /// Hijo(a) politica (Son/daughter in law)
			    5 7 9 = 7 /// Otro familiar (Other relative)
				   11 = 8 /// Trabajador domestico (Domestic boarder)
				10 12 = 9 *=. //  No familiar (None relative)


*FAMILY MEMBER (dummy for only familiar members of the HH)
cap drop hhmember
recode relat ///
				  1/7 = 1 /// Family member
				  8/9 = 0 *=. , gen(hhmember) // Non family member


*HEAD of the household
cap drop head
recode relat ///
				  1=1 /// household head
				  2/9=0 *=., gen(head) // other

*MOTHER (identifies the idper of the mother of the obs, if present in the HH)
* 2021: s01a_05c (was s01a_05ac in 2020)
cap drop mother
cap gen mother = s01a_05c if s01a_05c<20
if _rc gen mother = .


*FATHER (identifies the idper of the father of the obs, if present in the HH)
* 2021: s01a_05b (was s01a_05ab in 2020)
cap drop father
cap gen father = s01a_05b if s01a_05b<20
if _rc gen father = .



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

*-------------------------------
local p5 z zext
*-------------------------------


*=============================================================================*
* dropping non harmonized variables
keep `p1' /// basic data id's
	 `p2' /// sampling design variables
	 `p3' /// household and person id's
	 `p4' /// basic demographic variables
	 `p5' ///  poverty lines
	  ylab yprilab yseclab condact yhog niv_ed s03*
*=============================================================================*

order year country ISO ISO_cod idhh idper region city rural psu strata* `p4' , first


*-------------------------------------
compress
save "$temp/2021(M0).dta", replace
*-------------------------------------

savesome _idcheck idper hhmember hhsize age using "$temp/suplemental.dta",replace
