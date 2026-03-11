clear all
set more off
args on
*==============================================================================*
**		=      BOLIVIA'S HOUSEHOLDS SURVEY HARMONIZATION MODULE 	    =	  **
**		DATASET	 :  INE's 2021 downloaded data set (SPSS format)	  **
**								--------> SECTION: Health/Fecundity	  **
** 		COUNTRY  :  BOLIVIA		YEAR: 2021							  **
**		(OUT) DATA FILE : EH2021(M5).dta							  **
**									>> versioning status: BETA 0	  **
*  2021 health: s02a_/s02b_/s02c_ prefix							           *
*  Key changes: s02b_09->s02b_17 (born alive), s02b_10a/b->s02b_18 (birth)    *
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
		global in 		"$path/_data(raw)/2021/"
		global out 		"$path/_out/"
		global log 		"$path/_log/"
		global temp 	"$path/_temp/"
		adopath + "$path/_ado"

	}
}



				***********************************************
				***********************************************
				***********************************************
				***********************************************
					 *===== MAIN CODE STARTS HERE =====*


*---------------------------------
import spss using "$in/EH2021_Persona.sav", clear
*---------------------------------
rename folio _idcheck
rename nro 	 idper
*---------------------------------




note: this variable is temporal, final variable will be merged from Module 0
* DECLARED AGE IN YEARS
cap drop age
gen age = s01a_03 if s01a_03<100



*=============================================================================*
*				(1)				HEALTH CARE
*=============================================================================*


** HELTH CARE AFFILIATION
cap drop hcare*
gen hcare = (s02a_01a!=6) if !mi(s02a_01a)



** HEALT CARE PROVIDER --------------------------------------------------------
note: Afiliacion a un proveedor de seguro de salud (publico o privado)

cap drop aux*
gen aux1 = s02a_01a
gen aux2 = s02a_01b

foreach x of varlist aux1 aux2 {
	recode `x'  ///
					1 = 1 ///  SUS/Serv Integral de Salud/SUMI/SSPAM
					2 = 2 ///  Cajas de Salud
					2 = 3 ///  Seguros municipales/departamentales
					2 = 4 ///  Seguros Privados
					2 = 5 ///  Otro
					* =.  // ninguno
}

forval i = 1/5 {
egen hcare`i' = anymatch(aux1 aux2), v(`i')
replace  hcare`i' =. if hcare !=1
}




*----------------
local p1 hcare hcare1-hcare5
*----------------

*=============================================================================*
*				(2)				FECUNDITY
*=============================================================================*
note: questionary applied only to 13years or older

** EVER or Currently PREGNAT
cap drop pregnat
gen pregnat = .


** NUMBER OF PREGNANCIES
cap drop pregnat_num
gen pregnat_num = .


** BORN ALIVE CHILDREN (2021: s02b_17, was s02b_09 in 2020)
cap drop bornalive
cap gen bornalive  =  s02b_17
if _rc {
	cap gen bornalive = s02b_09
	if _rc gen bornalive = .
}


** TODAY ALIVE CHILDREN
cap drop childalive
gen childalive = .


** AGE OF LAST BORN ALIVE CHILD
cap drop day
cap drop fdate
cap drop lastbirth_age

* 2021: last birth date variables may be s02b_18a/s02b_18b (was s02b_10a/s02b_10b in 2020)
* Try 2021 mapping first, fall back to 2020

cap confirm variable s02b_18a
if !_rc {
	* 2021 structure
	gen day = 1 // synth day
	gen fdate = mdy(s02b_18a,day,s02b_18b)
	format fdate %td

	cap drop aux*
	personage fdate, currdate(mdy(11,30,2021)) gen(aux1 aux2)

	* final age in MONTHS  (asumes 30days months)
	gen lastbirth_age =  floor( (aux1*12) + aux2/30)
}
else {
	* try 2020 variable names
	cap confirm variable s02b_10a
	if !_rc {
		gen day = 1
		gen fdate = mdy(s02b_10a,day,s02b_10b)
		format fdate %td

		cap drop aux*
		personage fdate, currdate(mdy(11,30,2021)) gen(aux1 aux2)

		gen lastbirth_age = floor( (aux1*12) + aux2/30)
	}
	else {
		* neither variable exists
		gen lastbirth_age = .
	}
}


*------------------
local p2 pregnat pregnat_num bornalive childalive lastbirth_age
*------------------



*=============================================================================*
* dropping non harmonized variables
keep `p1' /// healthcare
	 `p2' _idcheck idper //  fecundity


*=============================================================================*


*----------------------
compress
save "$temp/2021(M5).dta", replace
*----------------------


