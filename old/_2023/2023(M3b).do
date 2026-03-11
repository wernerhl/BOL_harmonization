clear all
set more off
args on
*==============================================================================*
**		=      BOLIVIA'S HOUSEHOLDS SURVEY HARMONIZATION MODULE 	    =	  **
**		DATASET	 :  INE's 2023 downloaded data set (SPSS format)	  **
**								--------> SECTION: Non-labor Income	  **
** 		COUNTRY  :  BOLIVIA		YEAR: 2023							  **
**		(OUT) DATA FILE : EH2023(M3b).dta							  **
**									>> versioning status: BETA 0	  **
*  2023 non-labor income: s05a_/s05b_/s05c_ prefix				               *
*  Key change: s05a_01e_1/e_2 (2020) -> s05a_01e/s05a_01e0 (2021+)	           *
*  Remittance vars: s05c_08-10 restructured in 2021+				           *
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
import spss using "$in/EH2023_Persona.sav", clear
*---------------------------------
ren folio _idcheck
ren nro   idper
*---------------------------------




note: this variable is temporal, final variable will be merged from Module 0
* DECLARED AGE IN YEARS
cap drop age
gen age = s01a_03 if s01a_03<100

local year = 2023

*=============================================================================*
* 				  		NON LABOR INCOME
*=============================================================================*
* in monthly terms !

			*** EXCHANGE RATE (Dolar)
			 capture drop tc
			 gen 		tc= .
			 replace 	tc=	6.96 	if `year'==2023

			*** EXCHANGE RATE 2 (Euro)
			 capture drop tc2
			 gen 		tc2=.
			replace 	tc2= 8.24 	if `year'==2023

			*** EXCHANGE RATE 3 (Pesos argentinos)
			 capture drop tc3
			 gen 		tc3=.
			 replace 	tc3= 0.071 	if `year'==2023

			*** EXCHANGE RATE 4 (Reales)
			 capture drop tc4
			 gen 		tc4=.
			 replace 	tc4= 1.28 	if `year'==2023

			*** EXCHANGE RATE 5 (Pesos Chilenos)
			 capture drop tc5
			 gen 		tc5=.
			 replace 	tc5= 0.0087 	if `year'==2023

			*** EXCHANGE RATE 6 (soles)
			 capture drop tc6
			 gen 		tc6=.
			 replace 	tc6= 1.75 	if `year'==2023

			 *** EXCHANGE RATE 7 (bolivares)
			 capture drop tc7
			 gen 		tc7=.
			 replace 	tc7= 1.09 	if `year'==2023

			*** EXCHANGE RATE 8 (libras)
			 capture drop tc8
			 gen 		tc8=.
			 replace 	tc8= 9.49 	if `year'==2023

			 *** EXHANGE RATE 9 (Pesos Cubanos)
			 capture drop tc9
			 gen tc9=.
			 replace 	tc9= 6.96 	if `year'==2023
*-----------------------------------------------------------------------------*
						* PREPARING INPUTS *
*-----------------------------------------------------------------------------*

* (A) RENTAS   (mensuales)
* 2023: s05a_01e_2 (2020 Renta Dignidad amount) -> s05a_01e0 (2021+)
cap drop A_*
cap rename (s05a_01a-s05a_01d s05a_01e0 ) A_#, addnumber
if _rc {
	* fallback: try 2020 name
	cap rename (s05a_01a-s05a_01d s05a_01e_2 ) A_#, addnumber
}

* (B) RENTAS - PROPIEDADES (mensuales)
cap drop B_*
rename (s05a_02a-s05a_02c) B_#, addnumber

* (C) RENTAS DE CAPITAL (anuales)
cap drop C_*
rename (s05a_03a-s05a_03c) C_#, addnumber

* (D) INGRESOS EXTRAORDINARIOS (anuales)
cap drop D_*
rename (s05a_04a-s05a_04d) D_#, addnumber

* (E) TRANSFERENCIAS
note: "otros bonos sociales" son excluidos por incosistencia en medicion

cap drop E_*
rename (s05b_05aa s05b_05ba s05b_05ca ) E_#, addnumber   // montos
rename (s05b_05ab s05b_05bb s05b_05cb ) Ef_#, addnumber  // frecuencias

ds E_*
local x = wordcount("`r(varlist)'")

forval i = 1/`x'{
	freqme E_`i', fvar(Ef_`i') monthly
	replace E_`i' = freqed
}


* (F) REMESAS
* 2023: remittance section may have slightly different variable numbers
* s05c_08 = frequency, s05c_09 = amount (metalico), s05c_10a/10b = especie
cap drop F_*

* Try 2021+ structure first
cap confirm variable s05c_10a
if !_rc {
	* 2021+ structure: s05c_09=monto metalico, s05c_10a=especie amount
	cap rename (s05c_09 s05c_10a) F_#, addnumber
}
else {
	* fallback: 2020 structure
	cap rename (s05c_09a s05c_10) F_#, addnumber
}

*----------------------------------------
* Metalico

cap drop Ff_1 // frecuencia remesas
gen Ff_1 = s05c_08

cap drop Ftc_1 // tc remesas
* 2023: currency variable might be s05c_09b (2020) or different
cap gen Ftc_1 = s05c_09b
if _rc {
	cap gen Ftc_1 = s05c_10b
	if _rc gen Ftc_1 = .
}

freqme F_1, fvar(Ff_1) monthly
replace F_1 = freqed



replace F_1=F_1     if  Ftc_1==1
replace F_1=F_1*tc2 if  Ftc_1==2	//euros
replace F_1=F_1*tc  if  Ftc_1==3	//$us
replace F_1=F_1*tc3 if  Ftc_1==4	//pesos argentinos
replace F_1=F_1*tc4 if  Ftc_1==5	//reales
replace F_1=F_1*tc5 if  Ftc_1==6	//pesos chilenos
replace F_1=F_1*tc6 if  Ftc_1==7 	//soles
replace F_1=F_1*tc7 if  Ftc_1==7   //Bolivares


* (2) Missing values, monthly terms -------------------------------------------
*..............................................................................*


** to monthly terms
ds B_* C_* D_* F_2
foreach x in `r(varlist)' {
	replace `x' =  `x'/12
}


** checking outliers
ds A_* B_* C_* D_* F_*
foreach x in `r(varlist)' {
	replace `x' = . if `x'> 99995
}



*-----------------------------------------------------------------------------*
							* COMPUTING VARIABLES *
*-----------------------------------------------------------------------------*


**  INCOME FROM SOCIAL SECURITY
capture drop ysstot
egen ysstot=rowtotal(A_1-A_4), m


**  INCOME FROM PROPERTY
capture drop yprotot
egen yprotot=rowtotal(B_1-B_3 C_1-C_3)


**  INTRA-HOUSEHOLD TRANSFERS
capture drop ytrh_*
gen  ytrh_1 = E_1     				 // asistencia familiar
egen ytrh_2 = rowtotal(E_2 E_3),m    // dinero y alimentos de regalo (dentro del pais)
egen ytrh_3 = rowtotal(F_1 F_2),m 	 // remesas en metalico y especie
* total intra-household
capture drop ytrhtot
egen ytrhtot=rowtotal(ytrh_1 ytrh_2 ytrh_3),m


** GOVERMENT TRANSFERS
capture drop ytrgtot
egen ytrgtot=rowtotal(A_5),m // only renta dignidad


** OTHER NON LABOR INCOME
capture drop yothtot
egen yothtot=rsum(D_1-D_4)  // UDAPE no lo usa


* TOTAL
capture drop ynonjb
egen ynonjb=rowtotal(yprotot ysstot ytrhtot ytrgtot), m


*-------------------------
local p1 ysstot yprotot ytrh_1-ytrh_3 ytrgtot ytrhtot yothtot ynonjb
*-------------------------



*=============================================================================*
* dropping non harmonized variables
keep `p1' _idcheck idper /// non labor income

*=============================================================================*


*----------------------
compress
save "$temp/2023(M3b).dta", replace
*----------------------



