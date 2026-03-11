clear all
set more off
args on
*==============================================================================*
**		=      BOLIVIA'S HOUSEHOLDS SURVEY HARMONIZATION MODULE 	    =	  **
**		DATASET	 :  INE's 2023 downloaded data set (SPSS format)		  **
**								--------> SECTION: Education		 	  **
** 		COUNTRY  :  BOLIVIA		YEAR: 2023								  **
**		(OUT) DATA FILE : EH2023(M2).dta								  **
**									>> versioning status: BETA 0		  **
*  2023 education: s03a_ prefix (same as 2021)							   *
*  Variable mapping: s03a_01=literacy, s03a_02a/c=level/grade attained,	   *
*                    s03a_03a/c=prev level/grade, s03a_04=enrolled,		   *
*                    s03a_06a/c=enrolled level, s03a_09=school type           *
*==============================================================================*


if "$master" != "on"     {
	if "`on'" == " " {
	local user = 2
	if `user' == 2 {
	global path  "/Users/whl/pCloud Drive/_GitHub/_dofiles/BO.HouseholdSurvey"
	}
	global in 		"$path/_data(raw)/2023/"
	global temp 	"$path/_temp/"
	adopath + "$path/_ado"
	}
}



				 *===== MAIN CODE STARTS HERE =====*

*---------------------------------
import spss using "$in/EH2023_Persona.sav", clear
*---------------------------------
rename folio _idcheck
rename nro 	 idper
*---------------------------------
* DECLARED AGE IN YEARS
cap drop age
gen age = s01a_03 if s01a_03<100
*---------------------------------



*=============================================================================*
* 				(1)   LITERACY AND ATTENDANCE/ENROLLMENT
*=============================================================================*


*-- EDUCATION MODULE APPLICATION AGE (country specific)
cap drop ed_mod_age
gen ed_mod_age = 4


*-- LITERACY reads and writes
cap drop literacy
gen literacy = (s03a_01==1) if !mi(s03a_01)


*-- BASIC QUANTITATIVE LITERACY
cap drop math0
gen math0 = .


*-- ENROLLED
cap drop enroll
gen enroll = (s03a_04 == 1 ) if !mi(s03a_04) & (age>=ed_mod_age)


*-- ATTEND
cap drop attend
gen attend = s03b_10 == 1 if enroll == 1


*-- WHY NOT CURRENTLY ATTENDING
cap drop whyout
gen whyout = .


*-- AT SCHOOL
cap drop atschool
gen atschool = (enroll==1 & attend==1) if !mi(enroll) & (age>=ed_mod_age)
replace atschool = 1 if enroll == 1


*-- SCHOOL TYPE
cap drop school
gen school = s03a_09 if atschool==1

recode school  ///
					1 = 1 /// Fiscal/publico/convenio  (public)
					2 = 2 // particular/privado (private)


*---------------------
local p1  ed_mod_age literacy math0 enroll attend whyout atschool school
*---------------------


*=============================================================================*
* 					(2)   EDUCATIONAL ATTAINMENT
*=============================================================================*

* CREATES "preved" (previous number schooling years prior to highest ed level attained)
*-----------------------------------------------------------------
eduvars if age>ed_mod_age, preved level(s03a_03a) grade(s03a_03c) year(2023)
*-----------------------------------------------------------------

*------------------------------------------------------------------------------*
*------------------------==== SCHOOLING YEARS =======--------------------------*
*------------------------------------------------------------------------------*

* CREATES "eduyrs" (number of schooling years)
*-----------------------------------------------------------------
eduvars if age>ed_mod_age, eduyrs level(s03a_02a) grade(s03a_02c) year(2023)
*-----------------------------------------------------------------
local level = r(level)



cap drop educat
gen educat = .

replace  educat=0  if (eduyrs==0 & `level'==11) 					// NINGUNA
replace  educat=1  if (eduyrs==0 & `level'==12)						// Programa alfabetizacion
replace  educat=2  if (eduyrs==0 & `level'==13)						// Prescolar
replace  educat=3  if (eduyrs>=1 & eduyrs<6)						// PRIMARIA INCOMPLETA
replace  educat=4  if (eduyrs==6)									// PRIMARIA COMPLETA
replace  educat=5  if (eduyrs>=7 & eduyrs<12) 						// SECUNDARIA INCOMPLETA
replace  educat=6  if (eduyrs==12) 									// SECUNDARIA COMPLETA
* 2023 codes: 71=Normal, 72=TecMedioUni, 73=TecSupUni, 74=Licenciatura,
* 75=Diplomado, 76=Maestria, 77=Doctorado, 78=LicEscSupForm,
* 79=TecMedioInst, 80=TecSupInst, 81=TecMilPol, 82=LicMilPol, 83=ETA, 84=Otros
replace  educat=7  if (`level' ==71 | `level'==78)                                    // NORMALISTA
replace  educat=8  if inlist(`level', 72, 73, 79, 80, 81, 83)                         // TECNICA
replace  educat=9  if (`level' ==74 | `level'==82)                                    // UNIVERSITARIA
replace  educat=10 if (`level' ==75 | `level' ==76 | `level' ==77)                    // POSTGRADO


cap drop educat_ISCED
gen educat_ISCED = .

replace  educat_ISCED=0  if (eduyrs==0  & `level'==13) 				// Early childhood
replace  educat_ISCED=1  if (eduyrs>=1  & eduyrs<=6)				// primary
replace  educat_ISCED=2  if (eduyrs>=7  & eduyrs<=8)				// lower secondary
replace  educat_ISCED=3  if (eduyrs>=9  & eduyrs<12) 				// upper secondary
replace  educat_ISCED=5  if  educat == 8			 				// short-cycle tertiary
replace  educat_ISCED=6  if  educat == 7 | educat==9				// Bachelors
replace  educat_ISCED=7  if  `level' == 76							// Master
replace  educat_ISCED=8  if  `level' == 77							// PhD


*------------------------------------------------------------------------------*
*------------------------==== ENROLLED  LEVEL =======--------------------------*
*------------------------------------------------------------------------------*

* only for 21 years or younger
*---------------------------------------------------------------------
eduvars if age<21, eduyrs_at level(s03a_06a) grade(s03a_06c) year(2023)
*---------------------------------------------------------------------
local level = r(level)


cap drop educat_at
gen educat_at = .

replace  educat_at=0  if `level' == 13 			// Early childhood
replace  educat_at=1  if `level' == 41          // primary
replace  educat_at=2  if `level' == 42   		// secondary



*-------------------------------
local p2 preved eduyrs 	educat educat_ISCED eduyrs_at educat_at
*-------------------------------


*=============================================================================*
* dropping non harmonized variables
keep `p1' /// literacy and enrollment/assistance
	 `p2' _idcheck idper //  educational attainment


*=============================================================================*

*------------------------------------
compress
save "$temp/2023(M2).dta", replace
*------------------------------------
