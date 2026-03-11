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
**		DATASET	 :  INE's 2016' downloaded data set 						  **
**																			  **	
**								--------> SECTION: Expenditure		 		  **	
** 		COUNTRY  :  BOLIVIA												  	  **
**		YEAR	 :  2016													  **
**		-----------------------------------------------------------------	  **																				  
**		Coding team:					 									  **				
**		-----------------------------------------------------------------	  ** 	
**		(IN)  DATA FILE : 													  **	
**		(OUT) DATA FILE : EH2016(M7).dta									  **	
**		-----------------------------------------------------------------     **
**		COMMENTS		 :	guillermo.prado@ucb.edu.bo					      **
**																			  **		   
**																			  **		   
**									>> versioning status: BETA 4	(B01)	  **	  	   
***																			 ***		   
*==============================================================================*
*==============================================================================*		   
			
			
								 			
*------------------------------------------------------------------------------*							
*                    		 WORKING DIRECTORIES												
* ---------------------------------------------------------------------------- *	
					
if "$master" != "on"     {
	
	if missing("`on'") {	
	
		local user = 1
		// users:
		// Werner Hernani  -> 0
		// Guillermo Prado -> 1
		// Pavel Ojeda     -> 2
		
		* MAIN PATH
		if `user' == 0 { // user
		global path  " "
		}
		if `user' == 1 { // user
		global path  "D:\ARU\_Harmon(bol)"
		}
		if `user' == 2 { // user
		global path  "D:\_CLOUD\_RA2021\_Guillermo\_Harmon(bol)"
		}
		* SUBFOLDERS						
		global in 		"$path\_data(raw)\2016\"
		global out 		"$path\_out\"
		global log 		"$path\_log\"
		global temp 	"$path\_temp\"	
		
	}
			
}			
		


			
		 *----- OTHER GLOBALS -----*
						 
global year 2016
global country "Bolivia"

	    
/* 
				--- SCRIPT BRIEF INDEX ---

please fill with the order of the sections.

					 
				
*/			
							 			
				
				***********************************************
				***********************************************
				***********************************************
				***********************************************
					 *===== MAIN CODE STARTS HERE =====* 
					 

*---------------------------------
use "$in/eh2016(dur).dta", clear
*---------------------------------					 
rename folio _idcheck 	
tostring(_idcheck), replace				 
*--------------------------------- 
					 
					 
					 
					 
*rename ITEM item
						
cap drop phone* fridge* washmachine* airconditioner* heating* landline* television_old* television* cabletv* computer* bicycle* auto* motorcycle* microwave* audiosystem* livingroomset* diningroomset* bed* oven* sewingmachine* videosystem* videogame* radio* wardrobe*

 
*==============================================================================* 
*    (I) Item dummies
*==============================================================================* 

ren s10a_01 available
cap drop act*
  
gen phone          = .	  						  	/* Telfono */ 
gen fridge         = (item == 3 & available == 1)   /* Refrigerador */
gen washmachine    = (item == 8 & available == 1)   /* Lavadora */
gen airconditioner = .							    /* Aire acondicionado */
gen heating        = .                              /* Calefaccion */
gen landline       = .                              /* Telefono fijo */
gen television_old = .							    /* Televisor CTR antiguo */
gen television     = (item == 7 & available == 1)   /* Televisor plasma / LCD / LED */
gen cabletv        = .                              /* Tvcable */
gen computer       = (item == 4 & available == 1)   /* Computadora */
gen bicycle        = .							    /* Bicicleta */
gen auto           = (item ==10 & available == 1)   /* Automovil */
gen motorcycle     = (item == 9 & available == 1)   /* Motocicleta */
gen microwave      = .                              /* Microondas */
gen audiosystem    = (item == 6 & available == 1)   /* Minicomponente */
gen livingroomset  = .                              /* Juego de living */
gen diningroomset  = (item == 1 & available == 1)   /* Juego de comedor */
gen bed            = .						        /* Cama / catre */
gen oven           = (item == 2 & available == 1)   /* Horno */
gen sewingmachine  = .                              /* Maquina de coser */
gen videosystem    = .                              /* Reproductor de video dvd / vhs */
gen videogame      = .                              /* Juegos de video */
gen radio          = (item == 5 & available == 1)   /* Radio / radiograma */
gen wardrobe       = .                              /* Ropero */

* Nota1: Aire acondicionado / calefaccion están agregados, pero por la frecuencia en la EH2011 se puso todo en aire acondicionado.
* Nota2: Juego de living / comedor están agregados, pero por la frecuencia en la EH2011 se puso todo en juego de comedor.
* Nota3: Televisor CTR antiguo / televisor plasma/LCD/LED están agregados, pero por la frecuencia en la EH2019 se puso todo en televisor plasma/LCD/LED.

*-------------------------------
local p1 available phone fridge washmachine airconditioner heating landline ///
television_old television cabletv computer bicycle auto motorcycle microwave ///
audiosystem livingroomset diningroomset bed oven sewingmachine videosystem  ///
videogame radio wardrobe
*-------------------------------
 
 

*=============================================================================== 
*    (II) Item prices
*==============================================================================* 

ren s10a_04 price

cap drop pact*
		
gen phone_p          = .	  						  	 	   /* Telfono */ 
gen fridge_p         = price if (item == 3 & available == 1)   /* Refrigerador */
gen washmachine_p    = price if (item == 8 & available == 1)   /* Lavadora */
gen airconditioner_p = .                                       /* Aire acondicionado */
gen heating_p        = .                                       /* Calefaccion */
gen landline_p       = .                                       /* Telefono fijo */
gen television_old_p = .                                       /* Televisor CTR antiguo */
gen television_p     = price if (item == 7 & available == 1)   /* Televisor plasma / LCD / LED */
gen cabletv_p        = .                                       /* Tvcable */
gen computer_p       = price if (item == 4 & available == 1)   /* Computadora */
gen bicycle_p        = .                                       /* Bicicleta */
gen auto_p           = price if (item ==10 & available == 1)   /* Automovil */
gen motorcycle_p     = price if (item == 9 & available == 1)   /* Motocicleta */
gen microwave_p      = .                                       /* Microondas */
gen audiosystem_p    = price if (item == 6 & available == 1)   /* Minicomponente */
gen livingroomset_p  = .                                       /* Juego de living */
gen diningroomset_p  = price if (item == 1 & available == 1)   /* Juego de comedor */
gen bed_p            = .                                       /* Cama / catre */
gen oven_p           = price if (item == 2 & available == 1)   /* Horno */
gen sewingmachine_p  = .                                       /* Maquina de coser */
gen videosystem_p    = .                                       /* Reproductor de video dvd / vhs */
gen videogame_p      = .                                       /* Juegos de video */
gen radio_p          = price if (item == 5 & available == 1)   /* Radio / radiograma */   
gen wardrobe_p       = .                                       /* Ropero */
 
*-------------------------------
local p2 price phone_p fridge_p washmachine_p airconditioner_p heating_p ///
landline_p television_old_p television_p cabletv_p computer_p bicycle_p  ///
auto_p motorcycle_p microwave_p audiosystem_p livingroomset_p diningroomset_p ///
bed_p oven_p sewingmachine_p videosystem_p videogame_p radio_p wardrobe_p
*-------------------------------
 

 
*=============================================================================== 
*    (III) Item quantities
*==============================================================================* 

ren s10a_02 quant
 
cap drop qact*
	
gen phone_q          = .	  						  	       /* Telfono */ 
gen fridge_q         = quant if (item == 3 & available == 1)   /* Refrigerador */
gen washmachine_q    = quant if (item == 8 & available == 1)   /* Lavadora */
gen airconditioner_q = .                                       /* Aire acondicionado */
gen heating_q        = .                                       /* Calefaccion */
gen landline_q       = .                                       /* Telefono fijo */
gen television_old_q = .                                       /* Televisor CTR antiguo */
gen television_q     = quant if (item == 7 & available == 1)   /* Televisor plasma / LCD / LED */
gen cabletv_q        = .                                       /* Tvcable */
gen computer_q       = quant if (item == 4 & available == 1)   /* Computadora */
gen bicycle_q        = .                                       /* Bicicleta */
gen auto_q           = quant if (item ==10 & available == 1)   /* Automovil */
gen motorcycle_q     = quant if (item == 9 & available == 1)   /* Motocicleta */
gen microwave_q      = .                                       /* Microondas */
gen audiosystem_q    = quant if (item == 6 & available == 1)   /* Minicomponente */
gen livingroomset_q  = .                                       /* Juego de living */
gen diningroomset_q  = quant if (item == 1 & available == 1)   /* Juego de comedor */
gen bed_q            = .                                       /* Cama / catre */
gen oven_q           = quant if (item == 2 & available == 1)   /* Horno */
gen sewingmachine_q  = .                                       /* Maquina de coser */
gen videosystem_q    = .                                       /* Reproductor de video dvd / vhs */
gen videogame_q      = .                                       /* Juegos de video */
gen radio_q          = quant if (item == 5 & available == 1)   /* Radio / radiograma */
gen wardrobe_q       = .                                       /* Ropero */

*-------------------------------
local p3 quant phone_q fridge_q washmachine_q airconditioner_q heating_q ///
landline_q television_old_q television_q cabletv_q computer_q bicycle_q  ///
auto_q motorcycle_q microwave_q audiosystem_q livingroomset_q diningroomset_q ///
bed_q oven_q sewingmachine_q videosystem_q videogame_q radio_q wardrobe_q
*-------------------------------      


*=============================================================================== 
*    (IV) Item age
*==============================================================================* 


ren s10a_03 time
 
cap drop tact*

gen phone_t          = .	  						  	      /* Telfono */ 
gen fridge_t         = time if (item == 3 & available == 1)   /* Refrigerador */
gen washmachine_t    = time if (item == 8 & available == 1)   /* Lavadora */
gen airconditioner_t = .                                      /* Aire acondicionado */
gen heating_t        = .                                      /* Calefaccion */
gen landline_t       = .                                      /* Telefono fijo */
gen television_old_t = .                                      /* Televisor CTR antiguo */
gen television_t     = time if (item == 7 & available == 1)   /* Televisor plasma / LCD / LED */
gen cabletv_t        = .                                      /* Tvcable */
gen computer_t       = time if (item == 4 & available == 1)   /* Computadora */
gen bicycle_t        = .                                      /* Bicicleta */
gen auto_t           = time if (item ==10 & available == 1)   /* Automovil */
gen motorcycle_t     = time if (item == 9 & available == 1)   /* Motocicleta */
gen microwave_t      = .                                      /* Microondas */
gen audiosystem_t    = time if (item == 6 & available == 1)   /* Minicomponente */
gen livingroomset_t  = .                                      /* Juego de living */
gen diningroomset_t  = time if (item == 1 & available == 1)   /* Juego de comedor */
gen bed_t            = .                                      /* Cama / catre */
gen oven_t           = time if (item == 2 & available == 1)   /* Horno */
gen sewingmachine_t  = .                                      /* Maquina de coser */
gen videosystem_t    = .                                      /* Reproductor de video dvd / vhs */
gen videogame_t      = .                                      /* Juegos de video */
gen radio_t          = time if (item == 5 & available == 1)   /* Radio / radiograma */ 
gen wardrobe_t       = .                                      /* Ropero */
 
*-------------------------------
local p4 time phone_t fridge_t washmachine_t airconditioner_t heating_t ///
landline_t television_old_t television_t cabletv_t computer_t bicycle_t  ///
auto_t motorcycle_t microwave_t audiosystem_t livingroomset_t diningroomset_t ///
bed_t oven_t sewingmachine_t videosystem_t videogame_t radio_t wardrobe_t
*------------------------------- 
  
  
*==============================================================================*  
* 					consolidating data 
*==============================================================================*


ds phone* fridge* washmachine* airconditioner* heating* landline* television_old* television* cabletv* computer* bicycle* auto* motorcycle* microwave* audiosystem* livingroomset* diningroomset* bed* oven* sewingmachine* videosystem* videogame* radio* wardrobe*
 
foreach x in `r(varlist)'{
	
	cap drop aux 
	gen      aux = `x'
	
	cap drop `x'
	bys _idcheck: egen `x' = max(aux)
	
}


bys _idcheck: keep if _n == 1
 

*=============================================================================*
* dropping non harmonized variables 
keep `p1' /// item dummies
	 `p2' /// item prices
	 `p3' /// item quantities
	 `p4' /// item age
	 _idcheck
*=============================================================================*


*-------------------------------------
compress
save "$temp/2016(M7).dta", replace
*-------------------------------------
