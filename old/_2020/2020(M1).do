clear all
set more off 
	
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
**		DATASET	 :  INE's 2020' downloaded data set 						  **
**																			  **	
**								--------> SECTION: Expenditure		 		  **	
** 		COUNTRY  :  BOLIVIA												  	  **
**		YEAR	 :  2020													  **
**		-----------------------------------------------------------------	  **																				  
**		Coding team:					 									  **				
**		-----------------------------------------------------------------	  ** 	
**		(IN)  DATA FILE : 													  **	
**		(OUT) DATA FILE : EH2020(M1).dta									  **	
**		-----------------------------------------------------------------     **
**		COMMENTS		 :	pojeda@aru.org.bo							      **
**																			  **		   
**																			  **		   
**									>> versioning status: BETA 0	(B01)	  **	  	   
***																			 ***		   
*==============================================================================*
*==============================================================================*		   
			
			
							
							
							
*------------------------------------------------------------------------------*							
*                    		 WORKING DIRECTORIES												
* ---------------------------------------------------------------------------- *	
		
					
if "$master" != "on"     {
	if "`on'" == " " {	
		
 	local user = 2
	// users:
	// Guillermo Prado -> 1
	// Pavel Ojeda     -> 2
	
	* MAIN PATH
	if `user' == 1 { // user
	global path  "E:\ARU\_Harmon(bol)\%_working\_beta0"
	}
	if `user' == 2 { // user
	global path  "D:\_CLOUD\_RA2021\_Guillermo\_Harmon(bol)\%_working\_beta0"
	}	
	* SUBFOLDERS						
	global in 		"$path/_raw(dta)/"
	global out 		"$path/_out/"
	global log 		"$path/_log/"
	global temp 	"$path/_temp/"
	global cb 		"$path/_codebook/"
	
	}
}			
			 
			 
					 *----- OTHER GLOBALS -----*
						 
local year 			2020
local country 		"Bolivia"	
local ccname  		"BOL"	
local tc_sus        6.96

	    
/* 
				--- SCRIPT BRIEF INDEX ---

please fill with the order of the sections.

					 
				
*/			
							 			

* Loads raw data.										
*---------------------------------										
use "$in/eh2020(dw).dta", clear										
*---------------------------------

cap drop _idcheck
ren  folio _idcheck


*==============================================================================*
* 							(1) Ownership 
*==============================================================================*

	 
* dwelling type ----------------------------------------------------------------

cap drop dwtype
gen dwtype = .

/*

recode dwtype ///
					1/2 = 1  ///  casa/choza/pahuichi 
					3 = 2  ///  departamento 
					4 = 3  ///  cuartos o habitaciones sueltas
					5 = 4  ///  vivienda improvisada o movil
					6 = 5  *=. // local no destina para habitacion
					
*/
					
					
* dwelling ownership status ----------------------------------------------------		 

cap drop ownhouse
gen ownhouse =  .

/*

recode ownhouse ///
					 1/2 = 1  /// Propia
					 3   = 2  /// Alquilada
					 5   = 3  /// Anticretico
					 6   = 4  /// Cedida por servicios 
					 7   = 5  /// Prestada
				     4 8 = 9 *=.    // Otro
					 
*/
					 
*-----------------------------------------------
local p1 _idcheck dwtype ownhouse
*-----------------------------------------------					 
					 
*------------------------------------------------------------------------------*
* 					(2) Dwelling building materials 
*------------------------------------------------------------------------------*


* Walls ------------------------------------------------------------------------
cap drop dwwall
gen dwwall = .

/*

recode dwwall ///
					2 = 1 /// adobe/tapial (earth)
					6 = 2 /// canha/palma/tronc (thatch) 
					1 = 3 /// ladrillo/bloques de cemento/hormigon (bricks/cement)
					5 = 4 /// Madera (wood panels) 
				  3 7 = 9 *=. // Otro 
				  
*/

* plaster on walls -------------------------------------------------------------
cap drop dwplast
gen dwplast = .

* roofs	------------------------------------------------------------------------

cap drop dwroof
gen dwroof = .

/*

recode dwroof ///
					4 = 1 /// paja/canha/palma/barro (thatch)
					1 = 2 /// calamina/plancha (iron sheets) 
					3 = 3 /// losa de hormigon armado (concrete/cement) 
					2 = 4 /// Teja (tiles/bricks)
					5 = 9 *=. // Other
					
*/

* floors -----------------------------------------------------------------------

cap drop dwfloor 
gen dwfloor = .

/*

recode dwfloor ///
					1 = 1 /// Tierra
					7 = 2 /// Ladrillo
					5 = 3 /// Cemento
					6 = 4 /// Mosaico/baldosas/ceramica
				  2/3 = 5 /// Madera 
				  4 8 = 9 *=. //  Otro
				  
*/

*Overcrowding ------------------------------------------------------------------	
			   
* numero de habitaciones (habitable rooms)
cap drop rooms
gen rooms = .

* numero de habitaciones para dormir
cap drop bedrooms
gen bedrooms = .


				
*------------------------------------------------
local p2 dwtype ownhouse dwwall dwplast dwroof dwfloor rooms bedrooms
*------------------------------------------------
				
*==============================================================================*
* 							(3) BASIC SERVICES 
*==============================================================================*
	


* WATER -----------------------------------------------------------------------

*--- 11 categories
cap drop water11 
gen water11 = s07a_01

recode water11 ///
					1 = 1 /// Canhería dentro de la vivienda
					2 = 2 /// Canhería fuera de la vivienda, pero dentro del lote o terreno
					3 = 3 /// Pileta publica 
					5 = 4 /// pozo entubado o perforado
			      6/7 = 5 /// pozo excavado (protegido)				
					8 = 6 /// pozo excavado (no protegido)
					9 = 7 /// Manantial o vertiente (protegida)
				   10 = 8 /// rio/asequia/vertiente (no protegida)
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
				
cap drop toilet 
gen toilet = s07a_02			

recode toilet ///
					1 = 1 /// Banho/letrina con descarga de agua (flush toilet)
					2 = 2 /// Letrina con pozo ciego
					3 = 3 /// Pozo abierto 
					4 = 4 /// Banho ecologico
					5 = 9 *=. //  Otro (No sabe/otro)

* dummy 					
cap drop hastoilet
gen hastoilet = (toilet<5) if !mi(toilet)


* drainage
cap drop toiletdrain
gen toiletdrain = s07a_03 

recode toiletdrain ///
							1 = 1 /// Red alcantarillado
							2 = 2 /// Camara septica
							3 = 3 /// pozo de absorcion
							4 = 4 /// a la superficie
							5 = 9 *=. // otro (No sabe/otro)
								

* toilet sharing
cap drop toiletshare
gen toiletshare = .						



* Electricity ------------------------------------------------------------------

* dummy
cap drop electricity
gen electricity = (s07a_04 == 1) if !mi(s07a_04)



* Garbage and trash disposal ---------------------------------------------------
cap drop garbdisp
gen garbdisp = .

/*

recode garbdisp ///
						5 6 = 1 ///  Recogida (deposita basurero/servicio publico)
						2 4 = 2 ///  Enterrada/Quemada
						1 3 = 3 ///  Tirada en lote baldio/calle/rios 
						  7 = 9 *=. //  Otro

*/						  
						  

* Fuel for cooking ------------------------------------------------------------

cap drop fuelcook
gen fuelcook = .

/*

recode fuelcook ///
					   6 = 1 /// Electricidad
					   3 = 2 /// GLP
					   4 = 3 /// Gas Natural
					   1 = 4 /// Lenha
					 2 5 = 9 /// Otro
					   7 = . *=.  //  No cocina

*/					   
					   

					   

*-------------------------------------------------------------------------------
local p3 water11  water7 toilet hastoilet toiletdrain toiletshare electricity garbdisp ///
fuelcook
*-------------------------------------------------------------------------------

*==============================================================================*
*			(3) Expenditure in HH services  (Anualizado)					   *
*==============================================================================*


* Water expenditure ------------------------------------------------------------
cap drop expwater 
gen expwater = .

* elctricity expenditure -------------------------------------------------------
cap drop expelec
gen expelec  = .

* cooking fuel expenditure -----------------------------------------------------
cap drop expfuelcook
gen expfuelcook = .

* landline telephone expenditure -----------------------------------------------
cap drop exptel
gen exptel =  .

* mobile cellphone expenditure -------------------------------------------------
cap drop expcel
gen expcel =  .

* internet service expenditure -------------------------------------------------
cap drop expint 
gen expint = .  // see monthly out of the hh expenditure
 
* total telephone expenditure --------------------------------------------------
cap drop expteltot
gen expteltot = .

* total basic services expenditure ---------------------------------------------
cap drop expbstot
gen expbstot = .

* total hh services expenditure ---------------------------------------------
cap drop expservtot
gen expservtot = .

*--------------------------------------------------------------------------
local p4 expwater expelec expfuelcook exptel expcel expcel expteltot ///
expbstot expservtot
*--------------------------------------------------------------------------


*=============================================================================*
*                 (5)  dwelling rent expenditure
*=============================================================================*
set seed 0313237799


* Observed rent expenditure --------------------------------------------------- 
note: this variable stays in monthly terms until further manipulation

cap drop exprent_c
gen exprent_c = .



* Controlling posible outliers at ~ +3sd
note: critera taken from WB hh surveys harmonization manual.

cap drop out
qui: sum exprent_c
gen out =  r(mean) + (3*r(sd))
replace exprent_c =. if exprent_c > out



* estimated rent expenditure --------------------------------------------------- 
note: this variable stays in monthly terms until further manipulation

cap drop exprent_e
gen exprent_e = .


* ln of Observed rent expenditure ---------------------------------------------- 
cap drop lnexprent_c
gen lnexprent_c = .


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
* Hedonic regresions by type of dwelling
*----------------------------------------



// performs separate regressions for :
/*
(1) casa/choza/pahuichi
(2) Departamento
(3) Cuarto/Habitacion
*/


note:  rent expenditure not available in 2020 queestionary, missing values ///
	   are created instead for consistency porpouses.

	   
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
				   
 

 
save "$temp/2020(M1).dta", replace 



