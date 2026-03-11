clear all
set more off
args on
*==============================================================================*
**		=      BOLIVIA'S HOUSEHOLDS SURVEY HARMONIZATION MODULE 	    =	  **
**		DATASET	 :  INE's 2022 downloaded data set (SPSS format)		  **
**								--------> SECTION: Expenditure		 	  **
** 		COUNTRY  :  BOLIVIA		YEAR: 2022								  **
**		(OUT) DATA FILE : EH2022(M6).dta								  **
**									>> versioning status: BETA 0		  **
*  2022 food expenditure: s08a_ prefix (EH2022_Gastos Alimentarios.sav)	   *
*  CHANGE from 2021: s09a_ -> s08a_ prefix								   *
*  Variable mapping:													   *
*    s08a_02=frequency, s08a_04=purchased value (Bs),					   *
*    s08a_07=self-consumption imputed value, s08a_09=transfer imputed value *
*==============================================================================*


if "$master" != "on"     {
	if "`on'" == " " {
	local user = 2
	if `user' == 2 {
	global path  "/Users/whl/pCloud Drive/_GitHub/_dofiles/BO.HouseholdSurvey"
	}
	global in 		"$path/_data(raw)/2022/"
	global temp 	"$path/_temp/"
	adopath + "$path/_ado"
	}
}


local year 			2022


				 *===== MAIN CODE STARTS HERE =====*


*==============================================================================*
				*  (A)		FOOD HOUSEHOLD EXPENDITURE*
*==============================================================================*


* Loads raw data
*----------------------
import spss using "$in/EH2022_Gastos Alimentarios.sav", clear
*----------------------

cap drop _idcheck
ren  folio _idcheck


*------------------------------------------------------------------------------*
						* classifying expenditure *
*------------------------------------------------------------------------------*
* Item id variable
cap drop item
gen item = producto

* recoding by chapters
recode item ///
				1/7  = 1 /// pan y cereales
				8/15 = 2 /// carnes
				16 = 3 /// pescado
				17/23 = 4 /// productos lacteos y huevos
				24/26 = 5 /// aceite y grasas
				27/34 = 6 /// frutas
				35/45 = 7 /// vegetales
				46/49 = 8 /// azucar, mermelada, miel, chocolates y dulces
				50/51 = 9 /// sal y condimentos
				52/55 = 10 /// cafe, te, cacao, coca
				56/57 = 11 /// aguas, refrescos, jugos de frutas


*------------------------------------------------------------------------------*
				* FOOD EXPENDITURE BY CATEGORIES (annualized)
*------------------------------------------------------------------------------*

** VALOR DE LA CANTIDAD COMPRADA
* s08a_04: Cuanto gasta por comprar esa cantidad (Bs)
* s08a_02: Frecuencia de compra
cap drop va_buy
freqme s08a_04, fvar(s08a_02) yearly exp

gen va_buy = freqed

** VALOR DEL AUTOCONSUMO
* s08a_07: Si tuviera que comprar esa cantidad en el mercado, cuanto pagaria (Bs)
* s08a_05: Frecuencia de consumo de lo que produce
cap drop va_sc
freqme s08a_07, fvar(s08a_05) yearly exp

gen va_sc = freqed

** VALOR DE LAS TRANSFERENCIAS EN ESPECIE
* s08a_09: Cuanto pagaria si tuviera que comprar esa cantidad (Bs)
* NOTE: s08a_08 is a yes/no dummy, s08a_09 is the imputed market value
cap drop va_tr
gen va_tr = s08a_09

* to yearly values
replace va_tr = va_tr*12


** TOTAL GASTOS ALIMENTARIOS
cap drop va_tot
egen va_tot = rowtotal(va_buy va_sc va_tr), m


collapse (sum) fexp_1=va_buy fexp_2=va_sc fexp_3=va_tr expfood=va_tot , by(_idcheck)



*-------------------------------------
compress
save "$temp/fexp.dta", replace
*-------------------------------------


*------------------------------------------------------------------------------*
				* FOOD EXPENDITURE out of HH (annualized)
*------------------------------------------------------------------------------*

* Loading raw dataset
*----------------------
import spss using "$in/EH2022_Persona.sav", clear
keep if nro  == 1
*----------------------
ren  folio _idcheck

keep _idcheck depto area


**  Alimentos y bebidas fuera del hogar
cap drop fexp_out
gen fexp_out = .
*annualizing
replace fexp_out=fexp_out*12


*---------------------------------------------------------------------------
savesome fexp_out  _idcheck using  "$temp/foexp.dta", replace
*---------------------------------------------------------------------------


*==============================================================================*
				*  (B)		NON-FOOD HOUSEHOLD EXPENDITURE*
*==============================================================================*


* Loading raw dataset
*----------------------
import spss using "$in/EH2022_Persona.sav", clear
keep if nro  == 1
*----------------------
ren  folio _idcheck

keep _idcheck depto area


*------------------------------------------------------------------------------*
*					(1)	Gastos educativos anuales
*------------------------------------------------------------------------------*

** Education expenditure (not available in separate file for 2022)
cap drop expedu_1
gen expedu_1 = .
cap drop expedu_2
gen expedu_2 = .
cap drop expedu_3
gen expedu_3 = .
cap drop expedu_4
gen expedu_4 = .
cap drop expedu_5
gen expedu_5 = .
cap drop expedu_6
gen expedu_6 = .
cap drop expedu_7
gen expedu_7 = .
cap drop expedu_8
gen expedu_8 = .

** TOTAL EXPENDITURE IN EDUCATION
cap drop expedutot
gen expedutot = .


*---------------------------------------------------------------------------
savesome expedu_1-expedu_8 expedutot _idcheck using  "$temp/eexp.dta", replace
*---------------------------------------------------------------------------



*------------------------------------------------------------------------------*
*			 	(2) OTHER NON ALIMENTARY EXPENDITURE
*------------------------------------------------------------------------------*

* Non-food expenditure (not available in separate file for 2022)

*--------------- MENSUALES
capture drop nfexp_1
gen    nfexp_1=.

capture drop nfexp_2
gen    nfexp_2=.

capture drop nfexp_3
gen    nfexp_3=.

capture drop nfexp_4
gen    nfexp_4=.

capture drop nfexp_5
gen    nfexp_5=.

cap drop nfexp_7
gen nfexp_7 = .

cap drop nfexp_8
gen nfexp_8 = .

*---------------- TRIMESTRALES
capture drop nfexp_9
gen    nfexp_9=.

capture drop nfexp_10
gen    nfexp_10=.

capture drop nfexp_11
gen    nfexp_11=.

capture drop nfexp_12
gen    nfexp_12=.

*---------------- SEMESTRALES
capture drop nfexp_13
gen    nfexp_13=.

capture drop nfexp_14
gen    nfexp_14=.

*---------------- ANUALES
capture drop eqexp
gen eqexp=.

capture drop nfexp_15
gen nfexp_15=.

capture drop nfexp_16
gen nfexp_16=.

capture drop nfexp_17
gen nfexp_17 = .

capture drop nfexp_18
gen nfexp_18 = .


//  GASTOS NO ALIMENTARIO TOTAL ANUAL
cap drop expnftot
gen expnftot = .


*-------------------------------------
savesome nfexp_1-nfexp_18 expnftot _idcheck using  "$temp/nfexp.dta", replace
*-------------------------------------


*-----------------------------------------------------------------------------*
*		(2)  		HEALTH EXPENDITURE (HOUSEHOLD LEVEL) yearly
*-----------------------------------------------------------------------------*

*---------------------------------
import spss using "$in/EH2022_Persona.sav", clear
keep if nro  == 1
*---------------------------------
rename folio _idcheck
*---------------------------------


** Health expenditure
cap drop hexp_1
gen hexp_1 = .
cap drop hexp_2
gen hexp_2 = .
cap drop hexp_3
gen hexp_3 = .
cap drop hexp_4
gen hexp_4 = .
cap drop hexp_5
gen hexp_5 = .

** TOTAL HEALTH EXPENDITURE
cap drop exphealth
egen exphealth = rowtotal(hexp_1-hexp_5)

bys _idcheck: keep if _n==1

*-------------------------------------------------------------------------------
savesome hexp_1-hexp_5 exphealth _idcheck using  "$temp/hexp.dta", replace
*-------------------------------------------------------------------------------



*=============================================================================*
*				(C)	CONSOLIDATING EXPENDITURE DATA
*=============================================================================*

local i = 1
foreach x in fexp foexp nfexp eexp hexp {
	if `i' == 1{
	use "$temp/`x'.dta", clear
	}
	else{
	merge m:m _idcheck using "$temp/`x'.dta", nogen
	}

	local ++i
	erase "$temp/`x'.dta"
}


*-------------------------
compress
save "$temp/`year'(M6).dta", replace
*-------------------------
