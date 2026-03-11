clear all
set more off
args on
*==============================================================================*
**		=      BOLIVIA'S HOUSEHOLDS SURVEY HARMONIZATION MODULE 	    =	  **
**		DATASET	 :  INE's 2023 downloaded data set (SPSS format)	  **
**								--------> SECTION: Labor Income		  **
** 		COUNTRY  :  BOLIVIA		YEAR: 2023							  **
**		(OUT) DATA FILE : EH2023(M3a).dta							  **
**									>> versioning status: BETA 0	  **
*  2023 labor: s04a_-s04f_ prefix (same structure as 2021)				       *
*  Key variable number shifts in s04b/c/d/e/f — see inline notes		       *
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



*=============================================================================*
* 				(1)   		LABOR PARTICIPATION
*=============================================================================*


*------------------------------------------------------------------------------*
				    	* IDENTIFICATION VARIABLES *
*------------------------------------------------------------------------------*

* SVYAGE (survey minum age to apply questionary module)
cap drop svyage
gen svyage = 7


** WORKED LAST WEEK - dummy if worked last week at least one hour
cap drop  worked_7a
gen worked_7a =  (s04a_01 == 1 ) if !mi(s04a_01)


** ACTIVITIES LAST WEEK
cap drop worked_7b
gen worked_7b = s04a_02
recode worked_7b ///
						1/7 = 1      /// alguna actividad productiva
						  8 = 0  *=. // no realizo ninguna actividad


** WHY NOT WORKED LAST WEEK
cap drop abscent
gen abscent = s04a_03
recode abscent ///
				    1/9 = 1     ///algun motivo
					 10 = 0 *=. // ninguno (10 cats in 2022+, no COVID)


** AVAILABLE AND WILLING TO WORK LAST WEEK
cap drop available
gen available =  (s04a_04==1) if !mi(s04a_04)


** SEARCHED LAST 4 WEEKS
cap drop search
gen search = (s04a_05 == 1) if !mi(s04a_05)


** NOT SEARCHED BEACUSE ALREADY FOUND
cap drop foundjob
gen foundjob = (s04a_07 == 1) if !mi(s04a_07)


** NOT SEARCHED BEACUSE WAITING ANSWER
cap drop waiting
gen waiting = (s04a_07 == 2) if !mi(s04a_07)


** NOT SEARCHED BEACUSE DISCOURAGED
* thinks wont find, stop searching, waits for better times
cap drop flag_discour
egen flag_discour = anymatch(s04a_07) if !mi(s04a_07), v(3 4 5)


** WORKED BEFORE
cap drop wkbefore
gen wkbefore = (s04a_08 == 1) if !mi(s04a_08)


** WORKED BEFORE (from underemployment module)
cap drop wkbefore2
gen wkbefore2 = .


*------------------------------------------------------------------------------*
				    	* ACTIVITY CONDITION *
*------------------------------------------------------------------------------*

*  2023: s04d_25 is the secondary occupation dummy (same as 2021)
*------------------------
condact, workage(14)
*------------------------

* EMPLEADO CON OCUPACION SECUNDARIA
  capture drop empsec
  cap gen empsec = (s04d_25==1) if emppri==1
  if _rc gen empsec = .


*--------------
local p1  emppri unemp unemp2 unemp3 outgoing incoming active inactive ///
	inactive_p inactive_t actstatus empsec search
*--------------


*------------------------------------------------------------------------------*
				    	* SEARCH  ACTIVITY *
*------------------------------------------------------------------------------*


**  SEARCHED LAST 4 WEEKS (estrategy description) -----------------------------

cap drop hsearch`x'
gen hsearch1 = .
gen hsearch2 = .
gen hsearch3 = .
gen hsearch4 = .
gen hsearch5 = .
gen hsearch6 = .
gen hsearch7 = .
gen hsearch9 = .


*------------------------------------------------------------------------------*
								*  DISCOURGED *
*------------------------------------------------------------------------------*

** DISCOURAGED WORKER ----------------------------------------------------------

** discouraged DUMMY
cap drop discour
gen 		discour = 0
replace 	discour = 1 if active == 0 &  flag_discour== 1

** WHYNOSEARCH
cap drop whynsearch
gen whynsearch		= 0
replace whynsearch  = 1 if foundjob == 1
replace whynsearch  = 2 if waiting == 1
replace whynsearch  = 3 if flag_discour == 1

** OUT REASONS  ----------------------------------------------------------------

** WHY out of labor force
cap drop whyoutlf
gen whyoutlf = s04a_06
recode whyoutlf ///
					1 = 1 /// estudiante
					2 = 2 /// ama de casa
				  3 5 = 3 /// jubilado/adulto mayor  (retired/elder)
					4 = 4 /// enfermo/discapacitado
					6 = 9 //  otro


** WHY not working (anymore)

cap drop whyunemp
gen whyunemp =  .


** DURATION OF UNEMPLOYMENT ----------------------------------------------------

cap drop duratun

gen     duratun 		= .



*---------------------
local p2 discour whynsearch  whyoutlf whyunemp ///
 hsearch1-hsearch7 hsearch9 discour whynsearch whyoutlf whyunemp duratun
*---------------------



*------------------------------------------------------------------------------*
						 *  WORKED HOURS  *
*------------------------------------------------------------------------------*

** INPUT VARIABLES -------------------------------------------------------------

** WORKED DAYS IN A WEEK (primary ocupation)
cap drop days1
gen days1 = s04b_15

** AVERAGE WORKED HOURS IN A DAY (primary ocupation)
cap drop hours1
gen hours1 = s04b_16aa

** WORKED DAYS IN A WEEK (secondary ocupation)
* 2023: check if s04e_32 exists; fall back to missing
cap drop days2
cap gen days2 = s04e_32
if _rc gen days2 = .

** AVERAGE WORKED HOURS IN A DAY (secondary ocupation)
* 2023: check if s04e_33aa exists; fall back to missing
cap drop hours2
cap gen hours2 = s04e_33aa
if _rc gen hours2 = .


** WORKED HOURS VARIABLES  ----------------------------------------------------

*------------------ phrs, shrs, tothrs
whrs, nonzero
*------------------



*------------------------------------------------------------------------------*
						 *  UNDEREMPLOYMENT  *
*------------------------------------------------------------------------------*

** PERCEPTION OF UNDEREMPLOYMENT
* wants to work more and its available to
cap drop punder
gen punder = .

** UNDEREMPLOYMENT (Visible, definition (1) )
cap drop under1
gen under1 = (tothrs<=30)   if emppri == 1

** UNDEREMPLOYMENT (Visible, definition (2) )
cap drop under2
gen under2 = (tothrs<=30) 			    if emppri== 1

** WHY UNDEREMPLOYMENT
cap drop whyunder
gen whyunder = .


*---------------------
local p3 phrs shrs tothrs punder under1 under2
*---------------------

*=============================================================================*
* 				(2)   		LABOR DEMAND  VARS
*=============================================================================*


*------------------------------------------------------------------------------*
* 				* EMPLOYMENT CLASIFFIERS (OCUPATION AND ACTIVITY)
*------------------------------------------------------------------------------*


* ISCO 2 digits equivalent (Country especific) ---------------------------------
note: Bolivia uses the "clasficador boliviano de ocuapaciones (COB)"

* 2023: two COB versions exist; use COB 2009 for backward compatibility
cap confirm variable s04b_09a_cod_cob09
if !_rc {
	ren s04b_09a_cod_cob09 s06b_11a_cod
}
else {
	* fallback: try single-variable naming from earlier years
	cap ren s04b_09a_cod s06b_11a_cod
	if _rc cap ren s04b_09_cod s06b_11a_cod
}
*--------------------------------------------------------------------
isco if emppri == 1, codvar(s06b_11a_cod) iso(BOL) version(08)
*--------------------------------------------------------------------
* creates: ocup, cob2 cob4




* ISIC 2 digits equivalent (Country especific) ---------------------------------
note: Bolivia uses the "clasficador boliviano de actividades (CAEB)"

* 2023: two CAEB versions exist; use CAEB 2011 for backward compatibility
cap confirm variable s04b_10a_cod_caeb11
if !_rc {
	ren s04b_10a_cod_caeb11 s06b_12a_cod
}
else {
	cap ren s04b_10a_cod s06b_12a_cod
	if _rc cap ren s04b_10_cod s06b_12a_cod
}
*--------------------------------------------------------------------
isic if emppri == 1, codvar(s06b_12a_cod) iso(BOL) version(08)
*--------------------------------------------------------------------
* creates: sector(old rama), caeb2 caeb4



*------------------------------------------------------------------------------*
* 				* OTHER EMPLOYMENT FEATURES VARS *
*------------------------------------------------------------------------------*

* CATEGORY ON EMPLOYMENT -------------------------------------------------------


 cap drop categ
 local cvar s04b_12

 gen categ=.
 replace categ=1 	if  inlist(`cvar', 2)     	// patron o empleador
 replace categ=2 	if  inlist(`cvar', 3) 		// cuenta propia
 replace categ=3    if  inlist(`cvar', 4)	 	// cooperativista
 replace categ=4    if  inlist(`cvar', 1)	 	// obrero/empleado
 replace categ=5    if  inlist(`cvar', 7)       // trabajador(a) domestico
 replace categ=6    if  inlist(`cvar', 5)       // Trabajador familiar no remunerado
 replace categ=7    if  inlist(`cvar', 6)       // aprendiz o persona en formacion no remunerado
 replace categ = .  if  emppri !=1

* SALARIED WORKER (dummy) ------------------------------------------------------
cap drop salaried // obrero/empleado/patron asalariado/domestico
egen salaried = anymatch(`cvar'), v(1 2 7)
replace salaried  =. if emppri!=1

* IDEPENDEN WORKER (dummy) ------------------------------------------------------
cap drop independent // obrero/empleado/patron asalariado/domestico
egen independent = anymatch(`cvar'), v(3 4)
replace independent  =. if emppri!=1



* FIRM's ADMINISTRATIVE TYPE ------- -------------------------------------------
cap drop admin*

* Four categories
gen admin4 = s04b_13 if emppri == 1

recode admin4 ///
			  1 2 = 1  /// Publica (incluye empresas estrategivas)
				3 = 2  /// Privada: Mediana y grande
				4 = 3  /// Privada: Familiar MyPE
			  5 6 = 4  *=. // Sin fines de lucro/embajadas/Org Internac


* three categories
recode admin4 ///
					1 = 1 ///  publico
				  2 3 = 2 ///  privado
				    4 = 3 *=. , gen(admin3)   // ONG's , etc

* PUBLIC EMPLOYEE (dummy) ---------- -------------------------------------------
cap drop public
gen public = (admin3 == 1) if !mi(admin3)

* FIRM's TAXING--- -----------------------------------------------------------*

cap drop taxdesc
gen taxdesc = .

* DUMMY (registered/ not registered)
cap drop taxid
gen taxid  =  .


* FIRM's ACCOUNTING -----------------------------------------------------------*
cap drop account
gen account = .


* TYPE OF CONTRACT ------------------------------------------------------------+
cap drop contract
gen contract =  .

* LOCAL OF WORK ---------------------------------------------------------------*
cap drop local
gen local = .

* FIRM SIZE ------------------------------------------------------------------*

* CONTINUOUS VARIABLE
capture drop firm2size
gen firm2size=s04b_14 if emppri==1 & s04b_14<88000

* CATEGORIC
capture drop firmsize
gen firmsize=firm2size

recode firmsize ///
					  1/4=1 ///
					  5/9=2 ///
					10/14=3 ///
					15/19=4 ///
					20/49=5  ///
					50/99=6  ///
				 00/20000=7  *=8


*---------------------
local p4 ocup cob2 cob4 sector caeb2 caeb4 ///
categ salaried independent admin4 admin3 public taxdesc taxid account ///
contract local firm2size firmsize
*---------------------


*------------------------------------------------------------------------------*
* 						* LABORAL BENEFITS  and UNION*
*------------------------------------------------------------------------------*

** == SOCIAL SECURITY (shot term) ----------------------------------------------
note: provided by employer

cap drop ss_short
gen ss_short = .


** == SOCIAL SECURITY (long term) ----------------------------------------------

* Afiliado  (2023: s04f_35, same as 2021)
cap drop afp
cap gen afp = (s04f_35 == 1) if !mi(s04f_35)
if _rc gen afp = .


* Afiliado y aporta (2023: s04f_36, same as 2021)
cap drop ss_long
cap gen ss_long = (s04f_36 == 1) if !mi(s04f_36) & afp == 1
if _rc gen ss_long = .


** == OTHER BENEFITS -----------------------------------------------------------

** AGUINALDO (2023: s04c_19ab, same as 2021)
cap drop aguinaldo
cap gen aguinaldo = (s04c_19ab>0) if !mi(s04c_19ab) & emppri == 1
if _rc {
	cap gen aguinaldo = (s04c_19b>0) if !mi(s04c_19b) & emppri == 1
	if _rc gen aguinaldo = .
}

** VACATIONs
cap drop vacation
gen vacation = .


** == UNION AFILIATION (allowed for both employed and non employed)
cap drop union
gen union = .


*------------------------------------------------------------------------------*
* 					* EXPERIENCE AND TENURE *
*------------------------------------------------------------------------------*

** TENURE (in years)------------------------------------------------------------
cap drop tenure*
local time s04b_11ba
local freq s04b_11bb

gen     tenure 		= `time' / 52 	if `freq' == 2
replace tenure 		= `time' / 12 	if `freq' == 4
replace tenure 		= `time'     	if `freq' == 8


* SQUARED
gen tenuresq = tenure * tenure


** JOB EXPERIENCE (in years)----------------------------------------------------
cap drop wexp*

gen 	wexp		= .

* SQUARED
gen wexpsq = .




*---------------------
local p5 ss_short ss_long afp aguinaldo vacation union tenure tenuresq wexp wexpsq
*---------------------


*=============================================================================*
* 				(3)      LABOR INCOME VARIABLES
*=============================================================================*

*-----------------------------------------------------------------------------*
						* PRIMARY JOB INCOME *
*-----------------------------------------------------------------------------*


* INGRESO DEL ASALARIADO ------------------------------------------------------
*..............................................................................



** == INGRESO LIQUIDO EN HORARIO NORMAL -----------------------------------------

cap drop ysal1net
freqme s04c_18a, fvar(s04c_18b) wdays(days1) monthly m
gen ysal1net = freqed

** NON AVAILABLE: ysal1net
cap drop naysal1net
gen naysal1net = mi(ysal1net) if emppri == 1

replace naysal1net = 1 if ysal1net == 0
replace naysal1net = . if emppri!=1 | (emppri==1 & salaried!=1)


** == INGRESOS EXTRA DEL ASALARIADO ---------------------------------------------
* monthly terms

cap drop ysal1ben*

** (1) Bono  / anual
gen ysal1ben_1 = s04c_18a if s04c_18a <99995
replace ysal1ben_1 = ysal1ben_1/12

** (2) Aguinaldo (2023: s04c_19ab, same as 2021)
cap gen ysal1ben_2 = s04c_19ab if s04c_19ab <99995
if _rc {
	cap gen ysal1ben_2 = s04c_19b if s04c_19b <99995
	if _rc gen ysal1ben_2 = .
}
replace ysal1ben_2 = ysal1ben_2/12

** (3) Comisiones (2023: s04c_19ba/s04c_19bb, same as 2021)
cap confirm variable s04c_19ba
if !_rc {
	freqme s04c_19ba, fvar(s04c_19bb) wdays(days1) monthly m mcut(99995)
}
else {
	cap freqme s04c_20aa, fvar(s04c_20ab) wdays(days1) monthly m mcut(99995)
}
cap gen ysal1ben_3 = freqed
if _rc gen ysal1ben_3 = .

** (4) Ingreso por horas extras (2023: s04c_20a1/20a2, same as 2021)
cap confirm variable s04c_20a1
if !_rc {
	freqme s04c_20a1, fvar(s04c_20a2) wdays(days1) monthly m mcut(99995)
}
else {
	cap freqme s04c_20ba, fvar(s04c_20bb) wdays(days1) monthly m mcut(99995)
}
cap gen ysal1ben_4 = freqed
if _rc gen ysal1ben_4 = .

** (5) Subsidio de lactancia
note: a partir del mayo 2018, por DS 3546 el subsidio de lactancia se fija en 2000 Bs.
* 2023: s04c_21a1/a2 same as 2021
cap gen ysal1ben_5 = (s04c_21a2*2000)/12 if s04c_21a1==1
if _rc gen ysal1ben_5 = .

** (6) Bono de natalidad
note: a partir del mayo 2018, por DS 3546 el bono de natalidad se fija en 2000 Bs.
* 2023: s04c_21b same as 2021
cap gen ysal1ben_6=2000/12 		if s04c_21b==1
if _rc gen ysal1ben_6 = .


** TOTAL ingresos extra del trabajador asalariado
note: UDAPE no toma en cuenta comisiones, ni ingresos por horas extra
egen ysal1ben = rowtotal(ysal1ben_1-ysal1ben_6 ),m


** == INGRESOS EN ESPECIE DEL ASALARIADO ---------------------------------------
* 2023: in-kind variables shifted from s04c_22XX to s04c_21c-21e
* Using cap/fallback for each since exact mapping is uncertain

capture drop ysal1esp*


** (1) Alimentos (2023: try s04c_21c first, fall back to 2020 s04c_22a2/a1)
cap confirm variable s04c_21c
if !_rc {
	* 2023 simplified: single annual amount, convert to monthly
	gen ysal1esp_1 = s04c_21c/12 if s04c_21c < 99995
}
else {
	cap freqme s04c_22a2, fvar(s04c_22a1) wdays(days1) monthly m mcut(99995)
	cap gen ysal1esp_1=freqed
	if _rc gen ysal1esp_1 = .
}

** (2) Transporte (2023: try s04c_21d, fall back to 2020 s04c_22b2/b1)
cap confirm variable s04c_21d
if !_rc {
	gen ysal1esp_2 = s04c_21d/12 if s04c_21d < 99995
}
else {
	cap freqme s04c_22b2, fvar(s04c_22b1) wdays(days1) monthly m mcut(99995)
	cap gen ysal1esp_2=freqed
	if _rc gen ysal1esp_2 = .
}

** (3) Vestidos y calzados (2023: try s04c_21e, fall back to 2020 s04c_22c2/c1)
cap confirm variable s04c_21e
if !_rc {
	gen ysal1esp_3 = s04c_21e/12 if s04c_21e < 99995
}
else {
	cap freqme s04c_22c2, fvar(s04c_22c1) wdays(days1) monthly m mcut(99995)
	cap gen ysal1esp_3=freqed
	if _rc gen ysal1esp_3 = .
}

** (4) Vivienda  (2023: may not exist as separate var)
cap freqme s04c_22d2, fvar(s04c_22d1) wdays(days1) monthly m mcut(99995)
cap gen     ysal1esp_4=freqed
if _rc gen ysal1esp_4 = .

** (5) Otros (2023: may not exist as separate var)
cap freqme s04c_22e2, fvar(s04c_22e1) wdays(days1) monthly m mcut(99995)
cap gen     ysal1esp_5=freqed
if _rc gen ysal1esp_5 = .

** TOTAL ingresos en especie del trabajador asalariado
note: UDAPE no toma en cuenta "otros"
egen ysal1esp = rowtotal(ysal1esp_1-ysal1esp_5),m


*---------------------
local p6  ysal1net naysal1net ysal1ben_1-ysal1ben_6 ysal1ben ysal1esp ysal1esp_1-ysal1esp_5
*---------------------


* INGRESO DEL INDEPENDIENTE ----------------------------------------------------
*..............................................................................


** INGRESO TOTAL DEL TRABAJADOR INDEPENDIENTE ----------------------------------
* 2023: s04d_22a/b (same as 2021)
cap drop yind1tot
cap confirm variable s04d_22a
if !_rc {
	freqme s04d_22a, fvar(s04d_22b) wdays(days1) monthly m
}
else {
	cap freqme s04d_23a, fvar(s04d_23b) wdays(days1) monthly m
}
cap gen yind1tot = freqed
if _rc gen yind1tot = .

note: there was an up to 1M income,  not a extrange missing code

** NON AVAILABLE: yind1tot
cap drop nayind1tot
gen nayind1tot = mi(yind1tot) if emppri == 1

replace nayind1tot = 1 if yind1tot == 0
replace nayind1tot = . if emppri!=1 | (emppri==1 & independent!=1 )


** INGRESO NETO DEL TRABAJADOR INDEPENDIENTE ----------------------------------
* 2023: s04d_24a/b (same as 2021)
cap drop yind1net
cap confirm variable s04d_24a
if !_rc {
	freqme s04d_24a, fvar(s04d_24b) wdays(days1) monthly m
}
else {
	cap freqme s04d_25a, fvar(s04d_25b) wdays(days1) monthly m
}
cap gen yind1net = freqed
if _rc gen yind1net = .

** NON AVAILABLE: yind1net
cap drop nayind1net
gen nayind1net = mi(yind1net) if emppri == 1

replace nayind1net = 1 if yind1tot == 0
replace nayind1net = . if emppri!=1 | (emppri==1 & independent!=1 )


** INGRESO final DEL TRABAJADOR INDEPENDIENTE ----------------------------------
note: non explicit desition rule

cap drop yind1fin
gen yind1fin=yind1net


* INGRESO LABORAL ACT. PRINCIPAL ----------------------------------------------
*..............................................................................

* FINAL LABOR INCOME
cap drop yprijb
egen yprijb = rowtotal(ysal1net ysal1ben ysal1esp) if salaried == 1 ,m
replace yprijb = yind1fin 						   if independent == 1
replace yprijb = 0								   if categ == 6 | categ == 7

* NON AVAILABLE LABOR INCOME
cap drop nayprijb
gen      nayprijb = 0		if emppri ==1
replace  nayprijb = 1		if naysal1net==1 | nayind1net == 1
replace  nayprijb = 1 		if (yprijb == 0 & emppri ==1 & (salaried==1 | independent == 1)  )



*---------------------
local p7  yind1tot nayind1tot yind1net nayind1net  yind1fin yprijb nayprijb
*---------------------


*-----------------------------------------------------------------------------*
						* SECONDARY JOB INCOME *
*-----------------------------------------------------------------------------*



* INGRESO DEL ASALARIADO ------------------------------------------------------
*..............................................................................


** == INGRESO LIQUIDO EN HORARIO NORMAL -----------------------------------------
* 2023: s04f_31a/b (same as 2021)

cap drop ysal2net
cap confirm variable s04f_31a
if !_rc {
	freqme s04f_31a, fvar(s04f_31b) wdays(days2) monthly m
}
else {
	cap freqme s04f_35a, fvar(s04f_35b) wdays(days2) monthly m
}
cap gen ysal2net = freqed
if _rc gen ysal2net = .

** NON AVAILABLE: ysal2net
cap drop naysal2net
gen naysal2net = mi(ysal2net) if empsec== 1
replace naysal2net = 1 if ysal2net == 0
replace naysal2net = . if empsec!=1 | (empsec==1 & !inlist(s04e_29, 2, 3, 4))


** == INGRESOS EXTRA DEL ASALARIADO ---------------------------------------------
* monthly terms

cap drop ysal2ben*

** (A) Ingreso por horas extras/ Bono/ Aguinaldo
* 2023: s04f_32a (same as 2021)
cap gen ysal2ben_1 = s04f_32a if s04f_32a <99995
if _rc {
	cap gen ysal2ben_1 = s04f_36a1 if s04f_36a1 <99995
	if _rc gen ysal2ben_1 = .
}
replace ysal2ben_1 = ysal2ben_1/12


** (X) Subsidio de lactancia/Bono de natalidad
capture drop ysal2ben_2
gen ysal2ben_2=.

** TOTAL ingresos extra del asalariado
egen ysal2ben=rowtotal(ysal2ben_1 ysal2ben_2),m


** == INGRESOS EN ESPECIE DEL ASALARIADO ---------------------------------------

capture drop ysal2esp*

** (B) Alimentos/Transporte/Vestidos y calzados
* 2023: s04f_32b (same as 2021)
cap gen ysal2esp_1 = s04f_32b if s04f_32b<99995
if _rc {
	cap gen ysal2esp_1 = s04f_36b1 if s04f_36b1<99995
	if _rc gen ysal2esp_1 = .
}
replace ysal2esp_1 = ysal2esp_1/12

** (C) Vivienda/Otros
* 2023: s04f_32c (same as 2021)
cap gen ysal2esp_2 = s04f_32c if s04f_32c<99995
if _rc {
	cap gen ysal2esp_2 = s04f_36c1 if s04f_36c1<99995
	if _rc gen ysal2esp_2 = .
}
replace ysal2esp_2 = ysal2esp_2/12


** TOTAL ingresos en especie asalariado
egen ysal2esp=rowtotal(ysal2esp_1 ysal2esp_2),m


*---------------------
local p8  ysal2net naysal2net ysal2ben_1 ysal2ben_2 ysal1ben ysal1esp ysal1esp_1 ysal1esp_2
*---------------------


* INGRESO DEL INDEPENDIENTE ----------------------------------------------------
*..............................................................................


** INGRESO TOTAL DEL TRABAJADOR INDEPENDIENTE ----------------------------------
* 2023: s04f_33a/b (same as 2021)
cap drop yind2tot
cap confirm variable s04f_33a
if !_rc {
	freqme s04f_33a, fvar(s04f_33b) wdays(days1) monthly m
}
else {
	cap freqme s04f_37a, fvar(s04f_37b) wdays(days1) monthly m
}
cap gen yind2tot = freqed
if _rc gen yind2tot = .

** NON AVAILABLE: yind2tot
cap drop nayind2tot
gen nayind2tot = mi(yind2tot) if  empsec == 1
replace nayind2tot = 1 if yind2tot == 0
replace nayind2tot = . if yind2tot!=1 | (empsec==1 & !inlist(s04e_29, 1, 2, 7))


** INGRESO NETO DEL TRABAJADOR INDEPENDIENTE ----------------------------------
* 2023: s04f_34a/b (same as 2021)
cap drop yind2net
cap confirm variable s04f_34a
if !_rc {
	freqme s04f_34a, fvar(s04f_34b) wdays(days1) monthly m
}
else {
	cap freqme s04f_38a, fvar(s04f_38b) wdays(days1) monthly m
}
cap gen yind2net = freqed
if _rc gen yind2net = .


** NON AVAILABLE: yind2net
cap drop nayind2net
gen nayind2net = mi(yind2net) if  empsec == 1
replace nayind2net = 1 if yind2net== 0
replace nayind2net = . if yind2net!=1 | (empsec==1 & !inlist(s04e_29, 1, 2, 7))


** INGRESO final DEL TRABAJADOR INDEPENDIENTE ----------------------------------
note: non explicit desition rule

cap drop yind2fin
gen yind2fin=yind2net


* INGRESO LABORAL ACT. SECUNDARIA ----------------------------------------------
*...............................................................................

* FINAL LABOR INCOME
cap drop ysecjb
egen ysecjb = rowtotal(ysal2net ysal2ben ysal2esp) if inlist(s04e_29, 1, 2, 8), m // Obrero/empleado/empleador que recibe salario/trabajador domestico
replace ysecjb = yind2fin                          if inlist(s04e_29, 3, 4, 5) // Cuenta propia/empleador NO asalariado/cooperativista
replace ysecjb = 0                                 if inlist(s04e_29, 6, 7) // no remunerados

* NON AVAILABLE LABOR INCOME
cap drop naysecjb
gen      naysecjb = 0		if empsec ==1
replace  naysecjb = 1		if naysal2net==1 | nayind2net == 1
replace  naysecjb = 1 		if (ysecjb == 0 & empsec ==1 & !inlist(s04e_29, 5, 6))


*---------------------
local p9  yind2tot nayind2tot yind2net nayind2net  yind2fin ysecjb naysecjb
*---------------------




*-----------------------------------------------------------------------------*
						* FINAL TOTAL LABOR INCOME *
*-----------------------------------------------------------------------------*


** FINAL TOTAL LABOR INCOME ---------------------------------------------------
cap drop yalljb
egen yalljb = rowtotal(yprijb ysecjb), m


** WAGE AND LOGWAGE *Assuming everybody works 4.3 weeeks ----------------------

capture drop wagepri
gen wagepri=yprijb/(phrs*4.3)

capture drop lnwpri
gen lnwpri=ln(wagepri)

capture drop wageall
gen wageall=yalljb/(tothrs*4.3)

capture drop lnwall
gen lnwall=ln(wageall)


*---------------------
local p10  yalljb wagepri lnwpri wageall lnwall
*---------------------


di "`p2'"
*=============================================================================*
* dropping non harmonized variables
keep `p1' /// activiy condition
	 `p2' /// labor search and why not...
	 `p3' /// worked hrs and duration of unemp
	 `p4' /// labor demand
	 `p5' /// benefits of the employed
	 `p6' /// salaried labor income (primary)
	 `p7' /// independent labor income and total lab income (primary)
	 `p8' /// salaried labor income (secondary)
	 `p9' ///  independent labor income and total lab income (secondary)
	 `p10' _idcheck idper //  total personal labor income and wages
*=============================================================================*



*----------------------
compress
save "$temp/2023(M3a).dta", replace
*----------------------

