clear all
set more off 
args on	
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
**		DATASET	 :  INE's 2014' downloaded data set 						  **
**																			  **	
**								--------> SECTION: Expenditure		 		  **	
** 		COUNTRY  :  BOLIVIA												  	  **
**		YEAR	 :  2014													  **
**		-----------------------------------------------------------------	  **																				  
**		Coding team:					 									  **				
**		-----------------------------------------------------------------	  ** 	
**		(IN)  DATA FILE : 													  **	
**		(OUT) DATA FILE : EH2014(M1).dta									  **	
**		-----------------------------------------------------------------     **
**		COMMENTS		 :	guillermo.prado@ucb.edu.bo					      **
**																			  **		   
**																			  **		   
**									>> versioning status: BETA 6	(B01)	  **	  	   
***																			 ***		   
*==============================================================================*
*==============================================================================*		   
			
			
							
							
							
*------------------------------------------------------------------------------*							
*                    		 WORKING DIRECTORIES												
* ---------------------------------------------------------------------------- *	
		
if "$master" == "on" {
	display in red "--WARNING-- : " ///
	" working directory (WD)  defined in master file will be used," ///
	" WD locally defined wont apply" 
}					

if "$master" != "on"     {
	
	if missing("`on'") {
		
 	local user = 1
	// users:
	// GP  -> 1
	// PO  -> 2
	
	* MAIN PATH
	if `user' == 1 { // user
	global path  "D:\ARU\_Harmon(bol)"
	}
	if `user' == 2 { // user
	global path  "D:\_DATA\!harmonized\_BOL\_EH"
	}
	* SUBFOLDERS						
	global in 		"$path\_data(raw)\2014\"
	global out 		"$path\_out\"
	global log 		"$path\_log\"
	global temp 	"$path\_temp\"
	global cb 		"$path/_codebook/"
  }			
}			
			 
			 
					 *----- OTHER GLOBALS -----*
						 
local year 			2014
local country 		"Bolivia"	
local ccname  		"BOL"	
local tc_sus        6.96

	    
/* 
				--- SCRIPT BRIEF INDEX ---

please fill with the order of the sections.

					 
				
*/			
							 			

* Loads raw data.										
*---------------------------------										
use "$in/eh2014(dw).dta", clear										
*---------------------------------

cap drop _idcheck
ren  Folio _idcheck


*==============================================================================*
* 							(1) Ownership 
*==============================================================================*

	 
* dwelling type ----------------------------------------------------------------

cap drop dwtype
gen dwtype = s1a_01

recode dwtype ///
				  1 2 = 1  ///  casa/choza/pahuichi 
					3 = 2  ///  departamento 
					4 = 3  ///  cuartos o habitaciones sueltas
					5 = 4  ///  vivienda improvisada o movil
					6 = 5  *=. // local no destina para habitacion
					
					
* dwelling ownership status ----------------------------------------------------		 

cap drop ownhouse
gen ownhouse =  s1a_02

recode ownhouse ///
					 2 3 = 1  /// Propia
					   1 = 2  /// Alquilada
					   6 = 3  /// Anticretico
					   4 = 4  /// Cedida por servicios 
					   5 = 5  /// Prestada
				       7 = 9 *=.    // Otro
					 
*-----------------------------------------------
local p1 _idcheck dwtype ownhouse
*-----------------------------------------------					 
					 
*------------------------------------------------------------------------------*
* 					(2) Dwelling building materials 
*------------------------------------------------------------------------------*


* Walls ------------------------------------------------------------------------
cap drop dwwall
gen dwwall = s1a_05

recode dwwall ///
					2 = 1 /// adobe/tapial (earth)
					6 = 2 /// canha/palma/tronc (thatch) 
					1 = 3 /// ladrillo/bloques de cemento/hormigon (bricks/cement)
					5 = 4 /// Madera (wood panels) 
			    3 4 7 = 9 *=. // Otro  

* plaster on walls -------------------------------------------------------------
cap drop dwplast
gen dwplast = (s1a_06==1) if !mi(s1a_06)

* roofs	------------------------------------------------------------------------

cap drop dwroof
gen dwroof = s1a_07

recode dwroof ///
					4 = 1 /// paja/canha/palma/barro (thatch)
					1 = 2 /// calamina/plancha (iron sheets) 
					3 = 3 /// losa de hormigon armado (concrete/cement) 
					2 = 4 /// Teja (tiles/bricks)
					5 = 9 *=. // Other

* floors -----------------------------------------------------------------------

cap drop dwfloor 
gen dwfloor = s1a_08

recode dwfloor ///
					1 = 1 /// Tierra
					7 = 2 /// Ladrillo
					5 = 3 /// Cemento
					6 = 4 /// Mosaico/baldosas/ceramica
				  2 3 = 5 /// Madera 
				  4 8 = 9 *=. //  Otro

*Overcrowding ------------------------------------------------------------------	
			   
* numero de habitaciones (habitable rooms)
cap drop rooms
gen rooms = s1a_22

* numero de habitaciones para dormir
cap drop bedrooms
gen bedrooms = s1a_23


				
*------------------------------------------------
local p2 dwtype ownhouse dwwall dwplast dwroof dwfloor rooms bedrooms
*------------------------------------------------
				
*==============================================================================*
* 							(3) BASIC SERVICES 
*==============================================================================*
	


* WATER -----------------------------------------------------------------------

*--- 11 categories
cap drop water11 
gen water11 = s1a_09

recode water11 ///
					1 = 1 /// Canhería dentro de la vivienda
					2 = 2 /// Canhería fuera de la vivienda, pero dentro del lote o terreno
					3 = 3 /// Pileta publica 
					4 = 4 /// pozo entubado o perforado
			        5 = 5 /// pozo excavado (protegido)				
					6 = 6 /// pozo excavado (no protegido)
					7 = 7 /// Manantial o vertiente (protegida)
				    8 = 8 /// rio/asequia/vertiente (no protegida)
				    9 = 9 /// Agua embotellada
				   10 = 10 /// Carro repartidor (aguatero)
		           11 = 11 *=. // Otro 
					
*--- 7 categories
cap drop water7
recode water11 ///
					1 2 = 1 /// canheria (pipeline)
					  3 = 2 /// pileta publica (public standpipe)
				  4 5 7 = 3 /// pozo/manantial (protegido)
				    6 8 = 4 /// pozo/manantial (desprotegido)
					  9	= 5 /// agua embotellada
					 10 = 6 /// carro repartidor
					 11 = 7 *=. /// Otro
					 , gen(water7)
					  
						

* TOILET -----------------------------------------------------------------------
				
cap drop toilet 
gen toilet = s1a_11			

recode toilet ///
					1 = 1 /// Banho/letrina con descarga de agua (flush toilet)
					2 = 2 /// Letrina con pozo ciego
					3 = 3 /// Pozo abierto 
					4 = 4 /// Banho ecologico
				  5 6 = 9 *=. //  Otro (No sabe/otro)

* dummy 					
cap drop hastoilet
gen hastoilet = (toilet<5) if !mi(toilet)


* drainage
cap drop toiletdrain
gen toiletdrain = s1a_12 

recode toiletdrain ///
							1 = 1 /// Red alcantarillado
							2 = 2 /// Camara septica
							3 = 3 /// pozo de absorcion
							4 = 4 /// a la superficie
							5 = 9 *=. // otro (No sabe/otro)
								

* toilet sharing
cap drop toiletshare
gen toiletshare = (s1a_13 == 2) if !mi(s1a_13)						



* Electricity ------------------------------------------------------------------

* dummy
cap drop electricity
gen electricity = (s1a_14 == 1) if !mi(s1a_14)



* Garbage and trash disposal ---------------------------------------------------
cap drop garbdisp
gen garbdisp = s1a_16  // 2014 garbage Q is #16 (not #20 as in 2015+)

recode garbdisp ///
						5 6 = 1 ///  Recogida (deposita basurero/servicio publico)
						2 4 = 2 ///  Enterrada/Quemada
						1 3 = 3 ///  Tirada en lote baldio/calle/rios 
						  7 = 9 *=. //  Otro


* Fuel for cooking ------------------------------------------------------------

cap drop fuelcook
gen fuelcook = s1a_20  // 2014 cooking fuel Q is #20 (not #24 as in 2015+)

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
*			(3) Expenditure in HH services  (Anualizado)					   *
*==============================================================================*


* Water expenditure ------------------------------------------------------------
cap drop expwater 
gen expwater = s1a_10 * 12

* electricity expenditure -------------------------------------------------------
cap drop expelec
gen expelec  = s1a_15 * 12

* cooking fuel expenditure -----------------------------------------------------
cap drop expfuelcook
gen expfuelcook = s1a_21 * 12

* landline telephone expenditure -----------------------------------------------
cap drop exptel
gen exptel =  s1a_25 *12

* mobile cellphone expenditure -------------------------------------------------
cap drop expcel
gen expcel =  .

* internet service expenditure -------------------------------------------------
cap drop expint 
gen expint = .  // see monthly out of the hh expenditure
 
* total telephone expenditure --------------------------------------------------
cap drop expteltot
egen expteltot = rsum(exptel expcel), m

* total basic services expenditure ---------------------------------------------
cap drop expbstot
egen expbstot = rsum(expwater expelec expfuelcook),m

* total hh services expenditure ---------------------------------------------
cap drop expservtot
egen expservtot = rsum(expwater expelec expfuelcook expteltot expint),m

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
gen exprent_c = s1a_03 



* Controlling posible outliers at ~ +3sd
note: critera taken from WB hh surveys harmonization manual.

cap drop out
qui: sum exprent_c
gen out =  r(mean) + (3*r(sd))
replace exprent_c =. if exprent_c > out



* estimated rent expenditure --------------------------------------------------- 
note: this variable stays in monthly terms until further manipulation

cap drop exprent_e
gen exprent_e = s1a_04


* ln of Observed rent expenditure ---------------------------------------------- 
cap drop lnexprent_c
gen lnexprent_c = ln(exprent_c)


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

local varlist ///
	i.bedrooms i.hastoilet i.dwplast i.dwfloor i.water11 i.garbdisp /*i.dwroof*/


// performs separate regressions for :
/*
(1) casa/choza/pahuichi
(2) Departamento
(3) Cuarto/Habitacion
*/

cap drop lnexprent_ef*
cap drop error*

forval i = 1/3{
	xi: regress  lnexprent_c `varlist' 		if dwtype== `i'
	predict  lnexprent_ef`i' 				if dwtype== `i', xb
	predict  errorf`i' 						if dwtype== `i', resid
	makec100 errorf`i' 						if dwtype== `i' &  !mi(errorf`i'), d10
	replace rank=c100 						if dwtype== `i' &  !mi(lnexprent_c)
	egen error`i'=mean(errorf`i') 			if dwtype== `i', by(rank)

}

cap drop lnexprent_cf
gen lnexprent_cf = .
replace lnexprent_cf=lnexprent_c 				if !mi(lnexprent_c)
replace lnexprent_cf=lnexprent_ef1+error1	 	if mi(lnexprent_c) & dwtype==1
replace lnexprent_cf=lnexprent_ef2+error2 		if mi(lnexprent_c) & dwtype==2
replace lnexprent_cf=lnexprent_ef3+error3 		if mi(lnexprent_c) & dwtype==3

forvalues t=1/3 {
	sum lnexprent_c   if dwtype==`t', det
	sum lnexprent_cf  if dwtype==`t', det
}


kdensity lnexprent_c
kdensity lnexprent_cf


* Inputed rent expenditure ----------------------------------------------------
capture drop exprent_f
gen exprent_f=exp(lnexprent_cf)*12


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
				   
 

 
save "$temp/2014(M1).dta", replace 



