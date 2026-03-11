clear all
set more off
args on
*==============================================================================*
**		=      BOLIVIA'S HOUSEHOLDS SURVEY HARMONIZATION MODULE 	    =	  **
**		DATASET	 :  INE's 2022 downloaded data set (SPSS format)		  **
**								--------> SECTION: Dwelling			 	  **
** 		COUNTRY  :  BOLIVIA		YEAR: 2022								  **
**		(OUT) DATA FILE : EH2022(M1).dta								  **
**									>> versioning status: BETA 0		  **
*  2022 dwelling: s06a_ prefix (EH2022_Vivienda.sav)					   *
*  MAJOR CHANGE from 2021: s07a_ -> s06a_ with different variable ordering *
*  No rent or service expenditure variables in 2022 questionnaire		   *
*==============================================================================*


if "$master" != "on"     {
	if "`on'" == " " {
	local user = 2
	if `user' == 2 {
	global path  "/Users/whl/pCloud Drive/_GitHub/_dofiles/BO.HouseholdSurvey"
	}
	global in 		"$path/_data(raw)/2022/"
	global temp 	"$path/_temp/"
	}
}

local year 			2022
local country 		"Bolivia"
local ccname  		"BOL"
local tc_sus        6.96


				 *===== MAIN CODE STARTS HERE =====*

* Loads raw data.
*---------------------------------
import spss using "$in/EH2022_Vivienda.sav", clear
*---------------------------------

cap drop _idcheck
ren  folio _idcheck


*==============================================================================*
* 							(1) Ownership
*==============================================================================*


* dwelling type ----------------------------------------------------------------
* s06a_01: La vivienda es: (1=Casa/choza, 2=Depto, 3=Habitacion, 4=Improvisada)
cap drop dwtype
gen dwtype = s06a_01

recode dwtype ///
					1/2 = 1  ///  casa/choza/pahuichi
					3 = 2  ///  departamento
					4 = 3  ///  cuartos o habitaciones sueltas
					5 = 4  ///  vivienda improvisada o movil
					6 = 5  *=. // local no destinado para habitacion


* dwelling ownership status ----------------------------------------------------
* s06a_02: La vivienda que ocupa el hogar es:
cap drop ownhouse
gen ownhouse = s06a_02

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
* s06a_03: Material de construccion en las paredes
cap drop dwwall
gen dwwall = s06a_03

recode dwwall ///
					2 = 1 /// adobe/tapial (earth)
					6 = 2 /// canha/palma/tronco (thatch)
					1 = 3 /// ladrillo/bloques de cemento/hormigon (bricks/cement)
					5 = 4 /// Madera (wood panels)
				  3 7 = 9 *=. // Otro

* plaster on walls -------------------------------------------------------------
* s06a_04: Las paredes interiores tienen revoque?
cap drop dwplast
gen dwplast = (s06a_04==1) if !mi(s06a_04)  // 1=Si,2=No → dummy 0/1

* roofs	------------------------------------------------------------------------
* s06a_05: Material en los techos
cap drop dwroof
gen dwroof = s06a_05

recode dwroof ///
					4 = 1 /// paja/canha/palma/barro (thatch)
					1 = 2 /// calamina/plancha (iron sheets)
					3 = 3 /// losa de hormigon armado (concrete/cement)
					2 = 4 /// Teja (tiles/bricks)
					5 = 9 *=. // Other

* floors -----------------------------------------------------------------------
* s06a_06: Material en los pisos
cap drop dwfloor
gen dwfloor = s06a_06

recode dwfloor ///
					1 = 1 /// Tierra
					7 = 2 /// Ladrillo
					5 = 3 /// Cemento
					6 = 4 /// Mosaico/baldosas/ceramica
				  2/3 = 5 /// Madera
				  4 8 = 9 *=. //  Otro

*Overcrowding ------------------------------------------------------------------

* numero de habitaciones (habitable rooms)
* s06a_16: Cuantos cuartos o habitaciones
cap drop rooms
gen rooms = s06a_16

* numero de habitaciones para dormir
* s06a_17: Cuantos usan exclusivamente para dormir
cap drop bedrooms
gen bedrooms = s06a_17


*------------------------------------------------
local p2 dwtype ownhouse dwwall dwplast dwroof dwfloor rooms bedrooms
*------------------------------------------------

*==============================================================================*
* 							(3) BASIC SERVICES
*==============================================================================*


* WATER -----------------------------------------------------------------------
* s06a_07: Principalmente el agua para beber y cocinar proviene de...
*--- 11 categories
cap drop water11
gen water11 = s06a_07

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
* s06a_09: Tipo de banho/servicio sanitario/letrina
cap drop toilet
gen toilet = s06a_09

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
* s06a_10: El banho tiene desague...
cap drop toiletdrain
gen toiletdrain = s06a_10

recode toiletdrain ///
							1 = 1 /// Red alcantarillado
							2 = 2 /// Camara septica
							3 = 3 /// pozo de absorcion
							4 = 4 /// a la superficie
							5 = 9 *=. // otro


* toilet sharing
* s06a_11: El banho es...
cap drop toiletshare
gen toiletshare = s06a_11



* Electricity ------------------------------------------------------------------
* s06a_12: Usa energia electrica
cap drop electricity
gen electricity = (s06a_12 == 1) if !mi(s06a_12)



* Garbage and trash disposal ---------------------------------------------------
* s06a_13: Habitualmente que hace con la basura
cap drop garbdisp
gen garbdisp = s06a_13

recode garbdisp ///
						5 6 = 1 ///  Recogida (deposita basurero/servicio publico)
						2 4 = 2 ///  Enterrada/Quemada
						1 3 = 3 ///  Tirada en lote baldio/calle/rios
						  7 = 9 *=. //  Otro



* Fuel for cooking ------------------------------------------------------------
* s06a_15: Combustible o energia para cocinar
cap drop fuelcook
gen fuelcook = s06a_15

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
* NOTE: 2022 questionnaire (s06a_ prefix) does NOT include service expenditure
* variables. Setting all expenditure variables to missing.

* Water expenditure ------------------------------------------------------------
cap drop expwater
gen expwater = .

* electricity expenditure -------------------------------------------------------
cap drop expelec
gen expelec  = .

* cooking fuel expenditure -----------------------------------------------------
cap drop expfuelcook
gen expfuelcook = .

* landline telephone expenditure -----------------------------------------------
cap drop exptel
gen exptel = .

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

* NOTE: 2022 questionnaire (s06a_ prefix) does NOT include rent variables
* (s07a_04/s07a_05 equivalents do not exist). Setting rent to missing.

* Observed rent expenditure ---------------------------------------------------
cap drop exprent_c
gen exprent_c = .

* estimated rent expenditure ---------------------------------------------------
cap drop exprent_e
gen exprent_e = .

* ln of Observed rent expenditure ----------------------------------------------
cap drop lnexprent_c
gen lnexprent_c = .

* No hedonic regression or imputation possible without rent data
gen exprent_f = .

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



save "$temp/2022(M1).dta", replace
