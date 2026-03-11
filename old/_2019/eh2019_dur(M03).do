clear all
set more off

********************************************************************************
********************************************************************************
*** 																	     ***
**				MODULE OF SHAPING AND HARMONIZING DATA   					  **													  
**				--------------------------------------						  **
**					    --- ARU FOUNDATION ---								  **
**																			  **	
**		DATA SET DESCRIPTION: 	Household Survey					 		  **	
**		YEAR:					2018										  **
**		DATA'S COUNTRY:			Bolivia										  **	
**		DATA IN FILE:			ehperviv_2018.dta			     		      **
**		DATA OUT FILE:			eh2018(dur)M03.dta							  **
***																			 ***	
********************************************************************************
***																			 ***
**     	SCRIPT CAT: 														  **		
**			SUB MODULE:   - HOUSEHOLD'S EQUIPMENT (DURABLES) DATA SET -  	  **
**		SCRIPT FILE: eh2018_dur(M03).do	 									  **
**	    VERSION: 01 														  **
**											>comments: pojeda@aru.org.bo	  **
**																			  **
***		              													     ***
********************************************************************************
********************************************************************************
********************************************************************************


********************************************************************************

						/* SETTING PRIMARY GLOBALS */

						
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
		global in 		"$path\_data(raw)\2019\"
		global out 		"$path\_out\"
		global log 		"$path\_log\"
		global temp 	"$path\_temp\"
		global cb 		"$path\_codebook/"
		
	}
}							
						
********************************************************************************
					    /* SETTING OTHER GLOBALS */
					   
					   
global year 2019
global country "Bolivia"
********************************************************************************
					      /* IMPORTING DATA */
						  
use "$in/eh2019(dur).dta", clear

********************************************************************************						  
						  /* FILTERING DATA */ 
						  
capture drop _merge	


					  
						  
			************************************************
			************************************************
			************************************************
			************************************************
				    /*--- MAIN CODE STARTS HERE ---*/
					
						  					  
*YEAR
capture drop year
gen year = "$year"
											  
*COUNTRY 
capture drop country
gen country = "$country"

			
					
					

*******************************************************************************
*******************************************************************************
note: as most required variables to construct the usual unique id aren't available /*
*/ data will be merged by the back check id variable

*****>>> back check id variabelsd
rename folio _idcheck
tostring(_idcheck), replace


*******************************************************************************

						/* DURABLES */
						**************
						
 
 *item selection
 *************** 
 rename s10c_14 available
 *rename ITEM item
 
 
 capture drop act*
 capture drop aux*

 gen aux01 = .								/* Telfono */ 
 gen aux02 = (item == 5 & available == 1)   /* Refrigerador */
 gen aux03 = (item ==12 & available == 1)   /* Lavadora */
 gen aux04 = (item == 6 & available == 1)   /* Aire acondicionado */
 gen aux05 = .                              /* Calefaccion */
 gen aux06 = .                              /* Telefono fijo */
 gen aux07 = (item ==10 & available == 1)   /* Televisor CTR antiguo */
 gen aux08 = (item ==11 & available == 1)   /* Televisor plasma / LCD / LED */
 gen aux09 = .                              /* Tvcable */
 gen aux10 = (item == 7 & available == 1)   /* Computadora */
 gen aux11 = (item ==13 & available == 1)   /* Bicicleta */
 gen aux12 = (item ==15 & available == 1)   /* Automovil */
 gen aux13 = (item ==14 & available == 1)   /* Motocicleta */
 gen aux14 = (item == 4 & available == 1)   /* Microondas */
 gen aux15 = (item == 9 & available == 1)   /* Minicomponente */
 gen aux16 = .                              /* Juego de living */
 gen aux17 = (item == 1 & available == 1)   /* Juego de comedor */
 gen aux18 = (item == 2 & available == 1)   /* Cama / catre */
 gen aux19 = (item == 3 & available == 1)   /* Horno */
 gen aux20 = .                              /* Maquina de coser */
 gen aux21 = .                              /* Reproductor de video dvd / vhs */
 gen aux22 = .                              /* Juegos de video */

 * Nota1: Aire acondicionado / calefaccion están agregados, pero por la frecuencia en la EH2011 se puso todo en aire acondicionado.
 * Nota2: Juego de living / comedor están agregados, pero por la frecuencia en la EH2011 se puso todo en juego de comedor.

global nlist 03 04 06 08 09 11 15 18 19 22 23 

 
 ds aux* 
 local varlist = r(varlist)
 foreach vvv of local varlist{
 replace `vvv'=. if item==. | available==.
 }
 *
 foreach num of global nlist{
 bysort _idcheck: egen act`num' = max(aux`num')
 }
 *
********************************************************************************


*item prices
**************
capture drop aux*
capture drop pact*
rename s09c_17 price



		
*gen aux01 = 	 (item== )									/* Catre o Cama */
*gen aux02 =	 (item== )									/* Ropero */
gen aux03 =	price if (item==7 & available==1)			/* Minicomponente, equipo de sonido */
gen aux04 =	price if (item==8 & available==1)		    /* Televisor*/
*gen aux05 =	(item== )									/* Reproductor de Video*/
gen aux06 =	price if (item==5 & available==1)			/* Computadora */
*gen aux07 =	(item== )									/* Consola videojuegos */
gen aux08 =	price if (item==2 & available==1)			/* Cocina */	
gen aux09 =	price if (item==3 & available==1)			/* Microondas*/
*gen aux10 =	(item== )									/* Horno Domestico */
gen aux11 =	price if (item==4 & available==1)			/* Refrigerador */
*gen aux12 =	(item== )									/* Aire Acondicionado */
*gen aux13 = (item== ) 										/* Ventilador */
*gen aux14 =	(item== )									/* Estufa */
gen aux15 =	price if (item==9 & available==1)			/* Lavadora */
*gen aux16 =	(item== )									/* Secadora */		
*gen aux17 =	(item== )									/* Bicicleta */
gen aux18 =	price if (item==10 & available==1)			/* Motocicleta */
gen aux19 =	price if (item==11 & available==1)			/* Automovil para uso del hogar */
*gen aux20 =	(item== )									/* Maquina de coser */
*gen aux21 =	(item== )									/* Juego de comedor */
gen aux22 =	price if (item==1 & available==1)			/* Juego de living */
gen aux23 = price if (item==6 & available==1)			/* Radio o radiograbador */   
 

 
foreach num of global nlist {
bysort _idcheck: egen pact`num'= mean(aux`num')
} 
* 
 
*******************************************************************************
 
* Item quantity 
*****************
capture drop aux*
capture drop qact*

rename s09c_15 quant

		
*gen aux01 = 	 (item== )									/* Catre o Cama */
*gen aux02 =	 (item== )									/* Ropero */
gen aux03 =	quant if (item==7 & available==1)			/* Minicomponente, equipo de sonido */
gen aux04 =	quant if (item==8 & available==1)		    /* Televisor*/
*gen aux05 =	(item== )									/* Reproductor de Video*/
gen aux06 =	quant if (item==5 & available==1)			/* Computadora */
*gen aux07 =	(item== )									/* Consola videojuegos */
gen aux08 =	quant if (item==2 & available==1)			/* Cocina */	
gen aux09 =	quant if (item==3 & available==1)			/* Microondas*/
*gen aux10 =	(item== )									/* Horno Domestico */
gen aux11 =	quant if (item==4 & available==1)			/* Refrigerador */
*gen aux12 =	(item== )									/* Aire Acondicionado */
*gen aux13 = (item== ) 										/* Ventilador */
*gen aux14 =	(item== )									/* Estufa */
gen aux15 =	quant if (item==9 & available==1)			/* Lavadora */
*gen aux16 =	(item== )									/* Secadora */		
*gen aux17 =	(item== )									/* Bicicleta */
gen aux18 =	quant if (item==10 & available==1)			/* Motocicleta */
gen aux19 =	quant if (item==11 & available==1)			/* Automovil para uso del hogar */
*gen aux20 =	(item== )									/* Maquina de coser */
*gen aux21 =	(item== )									/* Juego de comedor */
gen aux22 =	quant if (item==1 & available==1)			/* Juego de living */
gen aux23 = quant if (item==6 & available==1)			/* Radio o radiograbador */    
  
 
 foreach num of global nlist {
bysort _idcheck: egen qact`num'= mean(aux`num')
} 
* 
 

*item age   (in years)
********** 
 
capture drop aux*
capture drop tact*

rename s09c_16 time

		
*gen aux01 = 	 (item== )									/* Catre o Cama */
*gen aux02 =	 (item== )									/* Ropero */
gen aux03 =	time if (item==7 & available==1)			/* Minicomponente, equipo de sonido */
gen aux04 =	time if (item==8 & available==1)		    /* Televisor*/
*gen aux05 =	(item== )									/* Reproductor de Video*/
gen aux06 =	time if (item==5 & available==1)			/* Computadora */
*gen aux07 =	(item== )									/* Consola videojuegos */
gen aux08 =	time if (item==2 & available==1)			/* Cocina */	
gen aux09 =	time if (item==3 & available==1)			/* Microondas*/
*gen aux10 =	(item== )									/* Horno Domestico */
gen aux11 =	time if (item==4 & available==1)			/* Refrigerador */
*gen aux12 =	(item== )									/* Aire Acondicionado */
*gen aux13 = (item== ) 										/* Ventilador */
*gen aux14 =	(item== )									/* Estufa */
gen aux15 =	time if (item==9 & available==1)			/* Lavadora */
*gen aux16 =	(item== )									/* Secadora */		
*gen aux17 =	(item== )									/* Bicicleta */
gen aux18 =	time if (item==10 & available==1)			/* Motocicleta */
gen aux19 =	time if (item==11 & available==1)			/* Automovil para uso del hogar */
*gen aux20 =	(item== )									/* Maquina de coser */
*gen aux21 =	(item== )									/* Juego de comedor */
gen aux22 =	time if (item==1 & available==1)			/* Juego de living */
gen aux23 = time if (item==6 & available==1)			/* Radio o radiograbador */    
  
 
 foreach num of global nlist {
bysort _idcheck: egen tact`num'= mean(aux`num')
} 
********************************************************************************
* OBTAINING A UNIQUE OBSERVATION FOR EACH HH

capture drop aux_drop
bysort _idcheck: gen aux_drop = _n
drop if aux_drop > 1 
  
 
 
********************************************************************************
*******************************************************************************
*******************************************************************************

keep _idcheck /// back check ID VARS (main id variables not consisntely available)
act* pact* qact* tact* // DURABLE VARS 


order _idcheck, first







					/*--- MAIN ENDS STARTS HERE ---*/
			************************************************
			************************************************
			************************************************
			************************************************
				   
sort _idcheck 
save "$temp/eh2018(dur)M03.dta", replace 
