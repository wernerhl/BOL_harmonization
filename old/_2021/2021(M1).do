clear all
set more off
args on
*==============================================================================*
**		=      BOLIVIA'S HOUSEHOLDS SURVEY HARMONIZATION MODULE 	    =	  **
**		DATASET	 :  INE's 2021 downloaded data set (SPSS format)		  **
**								--------> SECTION: Dwelling			 	  **
** 		COUNTRY  :  BOLIVIA		YEAR: 2021								  **
**		(OUT) DATA FILE : EH2021(M1).dta								  **
**									>> versioning status: BETA 0		  **
*  2021 dwelling: s07a_ prefix (67 vars in EH2021_Vivienda.sav)			   *
*  Variable mapping verified from SPSS variable labels					   *
*==============================================================================*


if "$master" != "on"     {
	if "`on'" == " " {
	local user = 2
	if `user' == 2 {
	global path  "/Users/whl/pCloud Drive/_GitHub/_dofiles/BO.HouseholdSurvey"
	}
	global in 		"$path/_data(raw)/2021/"
	global temp 	"$path/_temp/"
	}
}

local year 			2021
local country 		"Bolivia"
local ccname  		"BOL"
local tc_sus        6.96


				 *===== MAIN CODE STARTS HERE =====*

* Loads raw data.
*---------------------------------
import spss using "$in/EH2021_Vivienda.sav", clear
*---------------------------------

cap drop _idcheck
ren  folio _idcheck


*==============================================================================*
* 							(1) Ownership
*==============================================================================*


* dwelling type ----------------------------------------------------------------
* s07a_01: La vivienda es: (1=Casa/choza, 2=Depto, 3=Habitacion, 4=Improvisada)
cap drop dwtype
gen dwtype = s07a_01

recode dwtype ///
					1/2 = 1  ///  casa/choza/pahuichi
					3 = 2  ///  departamento
					4 = 3  ///  cuartos o habitaciones sueltas
					5 = 4  ///  vivienda improvisada o movil
					6 = 5  *=. // local no destinado para habitacion


* dwelling ownership status ----------------------------------------------------
* s07a_02: La vivienda que ocupa el hogar es:
cap drop ownhouse
gen ownhouse = s07a_02

recode ownhouse ///
					 1/2 = 1  /// Propia
					 3   = 2  /// Alquilada
					 5   = 3  /// Anticretico
					 6   = 4  /// Cedida por servicios
					 7   = 5  /// Prestada
				     4 8 = 9 *=.    // Otro

*-----------------------------------------------
local p1 _idcheck dwtype ownhouse
*-----------------------------------------------

*------------------------------------------------------------------------------*
* 					(2) Dwelling building materials
*------------------------------------------------------------------------------*


* Walls ------------------------------------------------------------------------
* s07a_06: Material de construccion en las paredes
cap drop dwwall
gen dwwall = s07a_06

recode dwwall ///
					2 = 1 /// adobe/tapial (earth)
					6 = 2 /// canha/palma/tronco (thatch)
					1 = 3 /// ladrillo/bloques de cemento/hormigon (bricks/cement)
					5 = 4 /// Madera (wood panels)
				  3 7 = 9 *=. // Otro

* plaster on walls -------------------------------------------------------------
* s07a_07: Las paredes interiores tienen revoque?
cap drop dwplast
gen dwplast = (s07a_07==1) if !mi(s07a_07)  // 1=Si,2=No → dummy 0/1

* roofs	------------------------------------------------------------------------
* s07a_08: Material en los techos
cap drop dwroof
gen dwroof = s07a_08

recode dwroof ///
					4 = 1 /// paja/canha/palma/barro (thatch)
					1 = 2 /// calamina/plancha (iron sheets)
					3 = 3 /// losa de hormigon armado (concrete/cement)
					2 = 4 /// Teja (tiles/bricks)
					5 = 9 *=. // Other

* floors -----------------------------------------------------------------------
* s07a_09: Material en los pisos
cap drop dwfloor
gen dwfloor = s07a_09

recode dwfloor ///
					1 = 1 /// Tierra
					7 = 2 /// Ladrillo
					5 = 3 /// Cemento
					6 = 4 /// Mosaico/baldosas/ceramica
				  2/3 = 5 /// Madera
				  4 8 = 9 *=. //  Otro

*Overcrowding ------------------------------------------------------------------

* numero de habitaciones (habitable rooms)
* s07a_24: Cuantos cuartos o habitaciones
cap drop rooms
gen rooms = s07a_24

* numero de habitaciones para dormir
* s07a_25: Cuantos usan exclusivamente para dormir
cap drop bedrooms
gen bedrooms = s07a_25


*------------------------------------------------
local p2 dwtype ownhouse dwwall dwplast dwroof dwfloor rooms bedrooms
*------------------------------------------------

*==============================================================================*
* 							(3) BASIC SERVICES
*==============================================================================*


* WATER -----------------------------------------------------------------------
* s07a_10: Principalmente el agua para beber y cocinar proviene de...
*--- 11 categories
cap drop water11
gen water11 = s07a_10

recode water11 ///
					1 = 1 /// Canheria dentro de la vivienda
					2 = 2 /// Canheria fuera de la vivienda, dentro del lote
					3 = 3 /// Pileta publica
					5 = 4 /// pozo entubado o perforado
			      6/7 = 5 /// pozo excavado (protegido)
					8 = 6 /// pozo excavado (no protegido)
					9 = 7 /// Manantial o vertiente (protegida)
				   10 = 8 /// rio/acequia/vertiente (no protegida)
				   11 = 9 /// Agua embotellada
				   12 = 10 /// Carro repartidor (aguatero)
		         4 13 = 11 *=. // Otro

*--- 7 categories
cap drop water7
recode water11 ///
					1/2 = 1 /// canheria (pipeline)
					  3 = 2 /// pileta publica (public standpipe)
				  4 5 7 = 3 /// pozo/manantial (protegido)
				    6 8 = 4 /// pozo/manantial (desprotegido)
					  9	= 5 /// agua embotellada
					 10 = 6 /// carro repartidor
					 11 = 7 *=. /// Otro
					 , gen(water7)


* TOILET -----------------------------------------------------------------------
* s07a_13: Tipo de banho/servicio sanitario/letrina
cap drop toilet
gen toilet = s07a_13

recode toilet ///
					1 = 1 /// Banho/letrina con descarga de agua (flush toilet)
					2 = 2 /// Letrina con pozo ciego
					3 = 3 /// Pozo abierto
					4 = 4 /// Banho ecologico
					5 = 9 *=. //  Otro

* dummy
cap drop hastoilet
gen hastoilet = (toilet<5) if !mi(toilet)


* drainage
* s07a_14: El banho tiene desague...
cap drop toiletdrain
gen toiletdrain = s07a_14

recode toiletdrain ///
							1 = 1 /// Red alcantarillado
							2 = 2 /// Camara septica
							3 = 3 /// pozo de absorcion
							4 = 4 /// a la superficie
							5 = 9 *=. // otro


* toilet sharing
* s07a_15: El banho es...
cap drop toiletshare
gen toiletshare = s07a_15



* Electricity ------------------------------------------------------------------
* s07a_16: Usa energia electrica
cap drop electricity
gen electricity = (s07a_16 == 1) if !mi(s07a_16)



* Garbage and trash disposal ---------------------------------------------------
* s07a_18: Habitualmente que hace con la basura
cap drop garbdisp
gen garbdisp = s07a_18

recode garbdisp ///
						5 6 = 1 ///  Recogida (deposita basurero/servicio publico)
						2 4 = 2 ///  Enterrada/Quemada
						1 3 = 3 ///  Tirada en lote baldio/calle/rios
						  7 = 9 *=. //  Otro



* Fuel for cooking ------------------------------------------------------------
* s07a_22: Combustible o energia para cocinar
cap drop fuelcook
gen fuelcook = s07a_22

recode fuelcook ///
					   6 = 1 /// Electricidad
					   3 = 2 /// GLP
					   4 = 3 /// Gas Natural
					   1 = 4 /// Lenha
					 2 5 = 9 /// Otro
					   7 = . *=.  //  No cocina


*-------------------------------------------------------------------------------
local p3 water11  water7 toilet hastoilet toiletdrain toiletshare electricity garbdisp ///
fuelcook
*-------------------------------------------------------------------------------

*==============================================================================*
*			(3) Expenditure in HH services  (Annualized)
*==============================================================================*


* Water expenditure ------------------------------------------------------------
* s07a_12: Cuanto gastan normalmente en agua al mes
cap drop expwater
gen expwater = s07a_12 * 12 if s07a_12 < 99995

* electricity expenditure -------------------------------------------------------
* s07a_17: Cuanto gastan por energia electrica al mes
cap drop expelec
gen expelec  = s07a_17 * 12 if s07a_17 < 99995

* cooking fuel expenditure -----------------------------------------------------
* s07a_23: Cuanto gastan en combustible para cocinar al mes
cap drop expfuelcook
gen expfuelcook = s07a_23 * 12 if s07a_23 < 99995

* landline telephone expenditure -----------------------------------------------
* s07a_27: Cuanto gastan por servicio telefonico fijo al mes
cap drop exptel
gen exptel =  s07a_27 * 12 if s07a_27 < 99995

* mobile cellphone expenditure -------------------------------------------------
cap drop expcel
gen expcel =  .

* internet service expenditure -------------------------------------------------
cap drop expint
gen expint = .

* total telephone expenditure --------------------------------------------------
cap drop expteltot
egen expteltot = rowtotal(exptel expcel expint), m

* total basic services expenditure ---------------------------------------------
cap drop expbstot
egen expbstot = rowtotal(expwater expelec expfuelcook), m

* total hh services expenditure ------------------------------------------------
cap drop expservtot
egen expservtot = rowtotal(expbstot expteltot), m

*--------------------------------------------------------------------------
local p4 expwater expelec expfuelcook exptel expcel expint expteltot ///
expbstot expservtot
*--------------------------------------------------------------------------


*=============================================================================*
*                 (5)  dwelling rent expenditure
*=============================================================================*
set seed 0313237799


* Observed rent expenditure ---------------------------------------------------
* s07a_04: Cuanto paga mensualmente por concepto de alquiler (monthly Bs)
cap drop exprent_c
gen exprent_c = s07a_04 if s07a_04 < 99995


* Controlling possible outliers at ~ +3sd
cap drop out
qui: sum exprent_c
gen out =  r(mean) + (3*r(sd))
replace exprent_c =. if exprent_c > out


* estimated rent expenditure ---------------------------------------------------
* s07a_05: Si tuviese que pagar alquiler, cuanto deberia pagar mensualmente
cap drop exprent_e
gen exprent_e = s07a_05 if s07a_05 < 99995


* ln of Observed rent expenditure ----------------------------------------------
cap drop lnexprent_c
gen lnexprent_c = ln(exprent_c) if exprent_c > 0


* data imputation for non renting households -----------------------------------

*-- BY DWELLING TYPE

cap drop random
gen random=uniform()

cap drop rank
gen rank=.

* casa/choza/pahuichi
makec100 random 	if dwtype==1, d10
replace rank=c100 	if dwtype==1 & lnexprent_c==.

* Departamento
makec100 random 	if dwtype==2, d10
replace rank=c100 	if dwtype==2 & lnexprent_c==.

* Cuarto/Habitacion
makec100 random 	if dwtype==3, d10
replace rank=c100 	if dwtype==3 & lnexprent_c==.


*----------------------------------------
* Hedonic regressions by type of dwelling
*----------------------------------------

// performs separate regressions for :
/*
(1) casa/choza/pahuichi
(2) Departamento
(3) Cuarto/Habitacion
*/

note: rent expenditure available in 2021 vivienda questionnaire (s07a_04, s07a_05)

gen exprent_f = .

* Annualize rent variables
replace exprent_c = exprent_c * 12
replace exprent_e = exprent_e * 12

*-----------------------------------------------------
local p5 exprent_f exprent_c exprent_e
*-----------------------------------------------------



*=============================================================================*
* dropping non harmonized variables
keep `p1' /// ownership status of the dwelling
	 `p2' /// dwelling building materials
	 `p3' /// access to basic services
	 `p4' ///  services expenditure
	 `p5' //  renting expenditure
*=============================================================================*



save "$temp/2021(M1).dta", replace
