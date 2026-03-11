*******************************************************************************
* =================  COMPUTES ACTIVITY CONDITION VARIABLES ===================*
*******************************************************************************
****																	   ****
***			   ~~~~~~~~~~~~~~~  	ISIC	   ~~~~~~~~~~~~~~~~				***
**																			 **		
*																			  *	
*	DESCRIPTION: generates a set of condtion of labor activity variables      *	
*																			  *	
**						developed by: Pavel Ojeda							 **	
***						comments	: pavel.ojeda@outlook.com			   	***										 ****																		****
********************************************************************************
********************************************************************************


* --------------- version log --------------- *
*~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~*
* VERSION 0 ,  corrections made: 				  	
*~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~*


							*****************************
							*****************************
							*****************************
							/* MAIN SCRIPT STARTS HERE */

														
							
cap program drop isic							
program define isic 
qui{
		
	syntax [if], codvar(string) iso(string) version(string) [digits(integer 2)]
	
	noi: di "Computing sector clasfication variables using" _skip(1) as result "`codvar'"
	 capture confirm numeric variable `codvar'
     if !_rc {
	 tostring `codvar' , force replace
     noi: display as result "`codvar'" _skip(1) as text "was coarced into" as result " string"                   
     }
     
	
	if "`iso'" == "BOL" {
	noi: di as text "Computing variable in reference to:" _skip(1) as result "COB" 
	
		if "`digits'" == "2"{
		
		* 5 DIGITS CAEB (4 DIGITS ISIC EQUIVALENCE) ===========================
		cap drop caeb4
		gen caeb4 = `codvar'
		
		* TWO DIGITS CAEB =====================================================
		cap drop caeb2
		gen caeb2 = substr(caeb4,1,2)
				
		* SECTOR OF ACTIVITY ==================================================
		
	    capture drop sector 
		gen byte sector=.
		
		 * AGRICULTURA, GANADERÍA, CAZA , PESCA Y SILVICULTURA
		 replace sector=1 		if inlist(caeb2, "01","02", "03", "A")
		 * EXPLOTACIÓN DE MINAS Y CANTERAS
		 replace sector=2	 	if inlist(caeb2, "05","06", "07", "08", "09", "B")
		 * INDUSTRIA MANUFACTURERA
		 replace sector=3	 	if inlist(caeb2, "10", "11", "12", "13", "14") 
		 replace sector=3	 	if inlist(caeb2, "15", "16", "17", "18", "19") 
		 replace sector=3	 	if inlist(caeb2, "20", "21", "22", "23", "24") 
		 replace sector=3	 	if inlist(caeb2, "25", "26", "27", "28", "29") 
		 replace sector=3	 	if inlist(caeb2, "30", "31", "32", "33", "C")
		 * SUMINISTRO DE ELECTRICIDAD, GAS, VAPOR Y AIRE ACONDICIONADO
		 replace sector=4  		if inlist(caeb2, "35", "D")
		 * SUMINISTRO DE AGUA; EVACUACIÓN DE AGUAS RESIDUALES, GESTIÓN DEDESECHOS Y DESCONTAMINACIÓN
		 replace sector=5 		if inlist(caeb2, "36", "37", "38", "39", "E")
		 * CONSTRUCCIÓN
		 replace sector=6 		if inlist(caeb2, "41", "42", "43", "F")
		 * VENTA POR MAYOR Y POR MENOR; REPARACIÓN DE VEHÍCULOS AUTOMOTORES Y MOTOCICLETAS
		 replace sector=7 		if inlist(caeb2, "45", "46", "47", "G")
		 * TRANSPORTE Y ALMACENAMIENTO
		 replace sector=8 		if inlist(caeb2, "49", "50", "51", "52", "53", "H")
		 * ACTIVIDADES DE ALOJAMIENTO Y SERVICIO DE COMIDAS
		 replace sector=9 		if inlist(caeb2, "55", "56", "I")
		 * INFORMACIÓN Y COMUNICACIONES
		 replace sector=10 		if inlist(caeb2, "58", "59", "60", "61", "62", "63", "J")
		 *  INTERMEDIACIÓN FINANCIERA Y SEGUROS
		 replace sector=11 		if inlist(caeb2, "64", "65", "66", "K")
		 * ACTIVIDADES INMOBILIARIAS
		 replace sector=12 		if inlist(caeb2, "68", "L")
		 * SERVICIOS PROFESIONALES Y TECNICOS
		 replace sector=13 		if inlist(caeb2, "69", "70", "71", "72", "73", ///
											 "74", "75", "M" )
		 * ACTIVIDADES DE SERVICIOS ADMINISTRATIVOS Y DE APOYO
		 replace sector=14 		if inlist(caeb2, "77", "78", "79", "80", "81", ///
											 "82", "N")
		 * ADMINISTRACIÓN PÚBLICA, DEFENSA Y PLANES DE SEGURIDAD SOCIAL 
		 replace sector=15 		if inlist(caeb2, "84", "O")
		 * SERVICIOS DE EDUCACIÓN
		 replace sector=16 		if inlist(caeb2, "85", "P" )
		 * SERVICIOS DE SALUD Y DE ASISTENCIA SOCIAL 
		 replace sector=17 		if inlist(caeb2, "86", "87", "88", "Q")
		 * ACTIVIDADES ARTÍSTICAS, DE ENTRETENIMIENTO Y RECREATIVAS
		 replace sector=18 		if inlist(caeb2, "90", "91", "92", "93", "R")
		 * OTRAS ACTIVIDADES DE SERVICIOS
		 replace sector=19 		if inlist(caeb2, "94", "95", "96", "S")
		 * ACTIVIDADES DE HOGARES PRIVADOS COMO EMPLEADORES; ACTIVIDADES NO
		 * DIFERENCIADAS DE LOS HOGARES COMO PRODUCTORES DE BIENES Y SERVICIOS
		 * PARA USO PROPIO
		 replace sector=20 		if inlist(caeb2, "97", "98", "T")
		 * SERVICIO DE ORGANIZACIONES Y ÓRGANOS EXTRATERRITORIALES
		 replace sector=21    	if inlist(caeb2, "99", "U")
		 * CLASIFICACION AMBIGUA
		 replace sector=99 		if sector == . & caeb2 == "89"
		 
		 *======================================================================
		if "`if'" != " "{
			noi: di "reemplazo valores `if'"
			
			tempvar flag 
			gen `flag' =  0  `if'
			recode `flag'  .=1
			
			replace caeb4  = " " if `flag' == 1 
			replace caeb2  = " " if `flag' == 1
			replace sector = .   if `flag' == 1
		  }		
 	   }
	
	}
	
}	
end 