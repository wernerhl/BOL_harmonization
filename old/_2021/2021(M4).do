clear all
set more off
args on
*==============================================================================*
**		=      BOLIVIA'S HOUSEHOLDS SURVEY HARMONIZATION MODULE 	    =	  **
**		DATASET	 :  INE's 2021 downloaded data set (SPSS format)	  **
**								--------> SECTION: Social Protection  **
** 		COUNTRY  :  BOLIVIA		YEAR: 2021							  **
**		(OUT) DATA FILE : EH2021(M4).dta							  **
**									>> versioning status: BETA 0	  **
*  2021 social protection: s02b_/s02c_/s03b_/s05a_ prefixes			           *
*  Key changes: s02b_12->s02b_24 (prenatal), s02b_14->s02b_25 (subsidio),      *
*  s02c_16->s02c_27/28 (postnatal), s05a_01e_1->s05a_01e (Renta Dignidad)     *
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
ren folio _idcheck
ren nro   idper
*---------------------------------

note: this variable is temporal, final variable will be merged from Module 0
* DECLARED AGE IN YEARS
cap drop age
gen age = s01a_03 if s01a_03<100




*==============================================================================*
		*  (1)  CASH TRANSFERS PROGRAMS * (Mensualizado)  - country specific
*==============================================================================*


** (1) RENTA DIGNIDAD --------------------------------------------------------------

* DUMMY (2021: s05a_01e, was s05a_01e_1 in 2020)
cap drop rdig
cap gen rdig = (s05a_01e==1) if !mi(s05a_01e)
if _rc {
	cap gen rdig = (s05a_01e_1==1) if !mi(s05a_01e_1)
	if _rc gen rdig = .
}

* CASH transfer (Bs.) (2021: s05a_01e0, was s05a_01e_2 in 2020)
cap drop rdig_y
cap gen rdig_y = s05a_01e0 if rdig == 1
if _rc {
	cap gen rdig_y = s05a_01e_2 if rdig == 1
	if _rc gen rdig_y = .
}



** (2) BJP -------------------------------------------------------------------------
*  Bono Juancito Pinto

* DUMMY (2021: try s03b_06 first, then s03c_13)
cap drop bjp
cap gen bjp = (s03b_06==1) if !mi(s03b_06)
if _rc {
	cap gen bjp = (s03c_13==1) if !mi(s03c_13)
	if _rc gen bjp = .
}

* CASH transfer (Bs.) -mensualizado-
cap drop bjp_y
gen bjp_y = 200/12 if bjp == 1


** (3) BJA -------------------------------------------------------------------------

* == componente (A): prenatal y parto
*....................................

cap drop bja_a*

* DUMMY (prenatal) (2021: s02b_24a1, was s02b_12a1 in 2020)
cap gen bja_a1 = (s02b_24a1==1) if !mi(s02b_24a1)
if _rc {
	cap gen bja_a1 = (s02b_12a1==1) if !mi(s02b_12a1)
	if _rc gen bja_a1 = .
}

* DUMMY (parto) (2021: s02b_24b, was s02b_12b in 2020)
cap gen bja_a2 = (s02b_24b==1)  if !mi(s02b_24b)
if _rc {
	cap gen bja_a2 = (s02b_12b==1)  if !mi(s02b_12b)
	if _rc gen bja_a2 = .
}

* DUMMY (beneficiaria parto o prenatal)
egen bja_a = anymatch(bja_a1 bja_a2) if !mi(bja_a1) | !mi(bja_a2) , v(1)

*.....................................

* CASH transfer (prenatal) -mensualizado-
note: el monto de la transferencia para 2021 es 50bs por control

cap gen bja_a1_y = (s02b_24a2 * 50)/12  if bja_a1 ==1
if _rc {
	cap gen bja_a1_y = (s02b_12a2 * 50)/12  if bja_a1 ==1
	if _rc gen bja_a1_y = .
}

* CASH transfer (parto) -mensualizado-
note: el monto de la transferencia para 2021 es 120bs por el parto

gen bja_a2_y = (120)/12  if bja_a2 ==1

* CASH transfer (total componente A)

egen bja_a_y = rowtotal(bja_a1_y bja_a2_y),m



* == componente (B): controles integrales posnatales
*....................................................

cap drop bja_b*

* DUMMY (controles integrales) (2021: s02c_27, was s02c_16a in 2020)
cap gen bja_b = (s02c_27==1) if !mi(s02c_27)
if _rc {
	cap gen bja_b = (s02c_16a==1) if !mi(s02c_16a)
	if _rc gen bja_b = .
}

* CASH transfer (controles integrales) -mensualizado-
note: el monto de la transferencia para 2021 es 125bs por control
* 2021: number of controls may be s02c_28 (was s02c_16b in 2020)

cap gen bja_b_y = (s02c_28*125)/12 if bja_b==1
if _rc {
	cap gen bja_b_y = (s02c_16b*125)/12 if bja_b==1
	if _rc gen bja_b_y = .
}


* == TOTAL transferencias por BJA
*....................................................
egen bja_ytot = rowtotal(bja_a_y bja_b_y),m


** (4) RENTA(s) POR DISCAPACIDAD ------------------------------------------------------
* asistencia a personas con discapacidad  (cegera, renta solidaria, renta discapacidad)


* DUMMY
cap drop rdisc
gen rdisc = .

* CASH transfer -mensualizado-
note: Revisar montos tope de esta tranferencia !!!

cap drop rdisc_y
gen rdisc_y = .


*---------------------------------
local p1 rdig rdig_y bjp bjp_y bja_a bja_a1 bja_a2 bja_a_y bja_a1_y bja_a2_y ///
bja_ytot bja_b bja_b_y rdisc rdisc_y
*---------------------------------





*==============================================================================*
	* (2)  IN KIND TRANSFERS AND SUBSIDIES  (Mensualizado) -country specific
*==============================================================================*


** (1) DESAYUNO ESCOLAR --------------------------------------------------------

*DUMMY
cap drop desayuno
gen desayuno = .


** (2) SUBSIDIO UNIVERSAL PRENTAL ----------------------------------------------
cap drop sprenat*

* DUMMY (2021: s02b_25, was s02b_14a in 2020)
cap gen sprenat = (s02b_25 == 1) if !mi(s02b_25)
if _rc {
	cap gen sprenat = (s02b_14a == 1) if !mi(s02b_14a)
	if _rc gen sprenat = .
}

* CASH EQUIVALENT OF in-kind transferencia
note: Desde el 2015 los paquetes alimentarios mensuales son equivalentes a 300Bs
note: aplica a partir del 5to mes de embarazo
* 2021: number of packages may be s02b_25b or s02b_14b
cap gen sprenat_y = (s02b_25b*300)/12 if sprenat==1 & s02b_25b<=4
if _rc {
	cap gen sprenat_y = (s02b_14b*300)/12 if sprenat==1 & s02b_14b<=4
	if _rc gen sprenat_y = .
}



*----------------------
local p2  desayuno sprenat sprenat_y
*----------------------


*==============================================================================*
				* (3)  OTHER RELEVANT TRANSFERS * (Mensualizado)
**=============================================================================*

** (1) Renta Jubilados ---------------------------------------------------------
cap drop rjub*

* INCOME -monthly-
gen rjub_y  = s05a_01a if s05a_01a<99995

* DUMMY (recibe monto positivo)
gen rjub = (rjub_y>0) if !mi(rjub_y)


** (2) Renta Benemeritos -------------------------------------------------------
cap drop rben*

* INCOME -monthly-
gen rben_y  = s05a_01b if s05a_01b<99995

* DUMMY (recibe monto positivo)
gen rben = (rben_y>0) if !mi(rben_y)


** (3) Renta de invalidez -----------------------------------------------------
cap drop rinv*

* INCOME -monthly-
gen rinv_y  = s05a_01c if s05a_01c<99995

* DUMMY (recibe monto positivo)
gen rinv = (rinv_y>0) if !mi(rinv_y)


** (4) Asistencia Familiar -----------------------------------------------------
cap drop asisfam*

* INCOME -monthly-
freqme s05b_05aa, fvar(s05b_05ab) monthly m mcut(99995)
gen asisfam_y  = freqed

* DUMMY (recibe monto positivo)
gen asisfam = (asisfam_y>0) if !mi(asisfam_y)


*---------------------------------
local p3 rjub rjub_y rben rben_y ///
rinv rinv_y asisfam asisfam_y
*---------------------------------



*=============================================================================*
* dropping non harmonized variables
keep `p1' /// Cash transfer programs
	 `p2' /// inkind transfers and subsidies
	 `p3' _idcheck idper // other relevant transfers and rents

*=============================================================================*


*----------------------
compress
save "$temp/2021(M4).dta", replace
*----------------------
