
*******************************************************************************
* =================  COMPUTES CONTINUE EDUCATION VARIABLES ===================*
*******************************************************************************
****																	   ****
***			   ~~~~~~~~~~~~~~~  	EDUVARS	   ~~~~~~~~~~~~~~~~				***
**																			 **		
*																			  *	
*	DESCRIPTION: generates continue variables for last education              *
*			     attainment previous to highest, schooling years 			  *			
*				 for the highest attainment and enrolled year				  *	
*																			  *	
**						developed by: Pavel Ojeda							 **	
***						comments	: pavel.ojeda@outlook.com			   	***										 ****																		****
********************************************************************************
********************************************************************************


* --------------- version log --------------- *
*~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~*
* VERSION 1
* year option added,  responsive for 2011-2020
*~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~*
* VERSION 2
* year range extended to 2021-2024 (inlist replaced with inrange)  				  	
*~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~*


							*****************************
							*****************************
							*****************************
							/* MAIN SCRIPT STARTS HERE */
							
							

cap program drop eduvars
program define eduvars  , rclass

		// sintax of vars  days months years year_survey
	syntax  [if] , [preved] [eduyrs] [eduyrs_at] level(string) grade(string) year(integer)	
	
	qui:{
	*==========================================================================*
	*				PREVIOUS EDUCATION TO HIGHEST ATTAINMENT
	*==========================================================================*
		
	if "`preved'" == "preved" {
	*------------------------------------------------------------------------------*
		capture drop preved
		gen preved=0	 					if (`level'==11)			// none
		*-------------------------------------------------------------------------------
		
		
		*----------------------------------------------------------------------*
		*  				EDUCACION ESCOLAR 
		*----------------------------------------------------------------------*
		
		if inrange(`year', 2014, 2024) {
			
			* SISTEMA ESCOLAR ANTIGUO
			replace  `preved'=min(`grade',5) 			if (`level'==21) & !mi(`grade')		// BASICO 5 ANHOS 
			replace  `preved'=0	 						if (`level'==21) &  mi(`grade')
			replace  `preved'=min(`grade'+5,8) 			if (`level'==22) & !mi(`grade')		// INTERMEDIO 3 ANHOS
			replace  `preved'=5	 						if (`level'==22) &  mi(`grade')
			replace  `preved'=min(`grade'+8,12)			if (`level'==23) & !mi(`grade')		// MEDIO 4 ANHOS
			replace  `preved'=8							if (`level'==23) &  mi(`grade')
			*-------------------------------------------------------------------------------
			* SISTEMA ESCOLAR ANTERIOR 

			replace  `preved'=min(`grade',8)			if (`level'==31) & !mi(`grade')		// PRIMARIA 8 ANHOS 
			replace  `preved'=0							if (`level'==31) &  mi(`grade')
			replace  `preved'=min(`grade'+8,12)			if (`level'==32) & !mi(`grade')		// SECUNDARIA 4 ANHOS
			replace  `preved'=8							if (`level'==32) &  mi(`grade')
			*-------------------------------------------------------------------------------
			* SISTEMA ESCOLAR ACTUAL

			replace  `preved'=min(`grade',6)			if (`level'==41) & !mi(`grade')		// PRIMARIA 6 ANHOS
			replace  `preved'=0							if (`level'==41) &  mi(`grade')
			replace  `preved'=min(`grade'+6,12)			if (`level'==42) & !mi(`grade')		// SECUNDARIA 6 ANHOS 
			replace  `preved'=6							if (`level'==42) &  mi(`grade')
			
		}
		
		if inlist(`year',2012,2013){
			
			* SISTEMA ESCOLAR ANTIGUO
			replace  `preved'=min(`grade',5) 			if (`level'==14) & !mi(`grade')		// BASICO 5 ANHOS 
			replace  `preved'=0	 						if (`level'==14) &  mi(`grade')
			replace  `preved'=min(`grade'+5,8) 			if (`level'==15) & !mi(`grade')		// INTERMEDIO 3 ANHOS
			replace  `preved'=5	 						if (`level'==15) &  mi(`grade')
			replace  `preved'=min(`grade'+8,12)			if (`level'==16) & !mi(`grade')		// MEDIO 4 ANHOS
			replace  `preved'=8							if (`level'==16) &  mi(`grade')
			*-------------------------------------------------------------------------------
			* SISTEMA ESCOLAR ANTERIOR 

			replace  `preved'=min(`grade',8)			if (`level'==17) & !mi(`grade')		// PRIMARIA 8 ANHOS 
			replace  `preved'=0							if (`level'==17) &  mi(`grade')
			replace  `preved'=min(`grade'+8,12)			if (`level'==18) & !mi(`grade')		// SECUNDARIA 4 ANHOS
			replace  `preved'=8							if (`level'==18) &  mi(`grade')
			*-------------------------------------------------------------------------------
			* SISTEMA ESCOLAR ACTUAL

			replace  `preved'=min(`grade',6)			if (`level'==19) & !mi(`grade')		// PRIMARIA 6 ANHOS
			replace  `preved'=0							if (`level'==19) &  mi(`grade')
			replace  `preved'=min(`grade'+6,12)			if (`level'==20) & !mi(`grade')		// SECUNDARIA 6 ANHOS 
			replace  `preved'=6							if (`level'==20) &  mi(`grade')
		}	
		
		if inlist(`year',2011){
			
			* SISTEMA ESCOLAR ANTERIOR 
			replace  `preved'=min(`grade',8)			if (`level'==14) & !mi(`grade')		// PRIMARIA 8 ANHOS 
			replace  `preved'=0							if (`level'==14) &  mi(`grade')
			replace  `preved'=min(`grade'+8,12)			if (`level'==15) & !mi(`grade')		// SECUNDARIA 4 ANHOS
			replace  `preved'=8							if (`level'==15) &  mi(`grade')
			*-------------------------------------------------------------------------------
			* SISTEMA ESCOLAR ACTUAL

			replace  `preved'=min(`grade',6)			if (`level'==16) & !mi(`grade')		// PRIMARIA 6 ANHOS
			replace  `preved'=0							if (`level'==16) &  mi(`grade')
			replace  `preved'=min(`grade'+6,12)			if (`level'==17) & !mi(`grade')		// SECUNDARIA 6 ANHOS 
			replace  `preved'=6							if (`level'==17) &  mi(`grade')
			
		}
		
		
		*----------------------------------------------------------------------*
		*  				EDUCACION ESPECIAL
		*----------------------------------------------------------------------*
		
		
		if inrange(`year', 2014, 2024) {
			*-------------------------------------------------------------------------------
			*  EDUCACION PARA ADULTOS, SISTEMA ANTIGUO

			replace  `preved'=min(`grade'*2,6)			if (`level'==51) &  !mi(`grade')		// EBA
			replace  `preved'=0							if (`level'==51) &   mi(`grade')
			replace  `preved'=min(`grade'*2+6,12) 		if (`level'==52) &  !mi(`grade')		// CEMA
			replace  `preved'=6		 					if (`level'==52) &   mi(`grade')
			*-------------------------------------------------------------------------------
			*  EDUCACION ALTERNATIVA Y ESPECIAL

			replace  `preved'=min(`grade',12) 			if (`level'==61) & !mi(`grade')        	// EJA
			replace  `preved'=min(`grade'*2,6) 			if (`level'==62) & !mi(`grade')		// EPA - primaria   
			replace  `preved'=min(`grade'*3+6,12) 		if (`level'==63) & !mi(`grade')		// ESA - secundaria	
			replace  `preved'=8		 					if (`level'==63) &  mi(`grade')
			*-------------------------------------------------------------------------------	 
		
		}
		
		if inlist(`year',2012,2013) {
		
			*  EDUCACION PARA ADULTOS, SISTEMA ANTIGUO
			replace  `preved'=min(`grade'*2,6)			if (`level'==21) &  !mi(`grade')		// EBA
			replace  `preved'=0							if (`level'==21) &   mi(`grade')
			replace  `preved'=min(`grade'*2+6,12) 		if (`level'==22) &  !mi(`grade')		// CEMA
			replace  `preved'=6		 					if (`level'==22) &   mi(`grade')
			*-------------------------------------------------------------------------------
			*  EDUCACION ALTERNATIVA Y ESPECIAL

			replace  `preved'=min(`grade',12) 			if (`level'==23) & !mi(`grade')        	// EJA
			replace  `preved'=min(`grade'*2,6) 			if (`level'==24) & !mi(`grade')		// EPA - primaria   
			replace  `preved'=min(`grade'*3+6,12) 		if (`level'==25) & !mi(`grade')		// ESA - secundaria	
			replace  `preved'=8		 					if (`level'==25) &  mi(`grade')
			*-------------------------------------------------------------------------------	 
		
		}
		
		if inlist(`year',2011) {
		
			*-------------------------------------------------------------------------------
			*  EDUCACION PARA ADULTOS, SISTEMA ANTIGUO

			replace  `preved'=min(`grade'*2,6)			if (`level'==18) &  !mi(`grade')		// EBA
			replace  `preved'=0							if (`level'==18) &   mi(`grade')
			replace  `preved'=min(`grade'*2+6,12) 		if (`level'==19) &  !mi(`grade')		// CEMA
			replace  `preved'=6		 					if (`level'==19) &   mi(`grade')
			*-------------------------------------------------------------------------------
			*  EDUCACION ALTERNATIVA Y ESPECIAL

			replace  `preved'=min(`grade',12) 			if (`level'==20) & !mi(`grade')        	// EJA
			replace  `preved'=min(`grade'*2,6) 			if (`level'==21) & !mi(`grade')		// EPA - primaria   
			replace  `preved'=min(`grade'*3+6,12) 		if (`level'==22) & !mi(`grade')		// ESA - secundaria	
			replace  `preved'=8		 					if (`level'==22) &  mi(`grade')
			*-------------------------------------------------------------------------------	
		}
		
		
		note: No se reemplazan valores para EJA EPA 
		
		if "`if'" != " "{
			tempvar flag 
			gen `flag' =  1  `if'
			replace `preved' = .  if `flag' !=1
		}
		else {
		}
	}
	
	*==========================================================================*
	*								HIGHEST ATTAINMENT 
	*==========================================================================*
	
	if "`eduyrs'" == "eduyrs" {
		
		capture drop `eduyrs' 
		gen `eduyrs'=.

		*------------------------------------------------------------------------------*
		* 							NON SCHOLARIZED EDUCATION
		*------------------------------------------------------------------------------*

		replace  `eduyrs'=0 					if (`level' ==11) | (`level'==10)		// NINGUNO
		replace  `eduyrs'=0 					if (`level' ==12) 						// ALFABETIZADO
		replace  `eduyrs'=0						if (`level' ==13) 						// PRE ESCOLAR
		
		*-------------------------------------------------------------------------------*
		* 					            REGULAR SCHOOL
		*-------------------------------------------------------------------------------*

		if inrange(`year', 2014, 2024) {
			
			* SISTEMA ESCOLAR ANTIGUO ------------------------------------------------------

			replace  `eduyrs'=min(`grade',5)		if (`level'==21) & !mi(`grade')				// BASICO 5 ANHOS
			replace  `eduyrs'=0						if (`level'==21) &  mi(`grade')		

			replace  `eduyrs'=min(`grade'+5,8)		if (`level'==22) & !mi(`grade')				// INTERMEDIO 3 ANHOS 
			replace  `eduyrs'=5						if (`level'==22) &  mi(`grade')

			replace  `eduyrs'=min(`grade'+8,12)		if (`level'==23) & !mi(`grade')				// MEDIO 4 ANHOS
			replace  `eduyrs'=8						if (`level'==23) &  mi(`grade')	
			* SISTEMA ESCOLAR ANTERIOR------------------------------------------------------ 
			replace  `eduyrs'=min(`grade',8)		if (`level' ==31) & !mi(`grade')			// PRIMARIA 8 ANHOS
			replace  `eduyrs'=0						if (`level' ==31) &  mi(`grade')

			replace  `eduyrs'=min(`grade'+8,12)		if (`level' ==32) & !mi(`grade')			// SECUNDARIA 4 ANHOS
			replace  `eduyrs'=8						if (`level' ==32) &  mi(`grade')
			* SISTEMA ESCOLAR NUEVO---------------------------------------------------------
			replace  `eduyrs'=min(`grade',6)		if (`level' ==41) & !mi(`grade')			// PRIMARIA 6 ANHOS 
			replace  `eduyrs'=0						if (`level' ==41) &  mi(`grade')

			replace  `eduyrs'=min(`grade'+6,12)		if (`level' ==42) & !mi(`grade')			// SECUNDARIA 6 ANHOS
			replace  `eduyrs'=6						if (`level' ==42) &  mi(`grade')

		}
		
		
		if inlist(`year',2012,2013) {
			
			* SISTEMA ESCOLAR ANTIGUO ------------------------------------------------------

			replace  `eduyrs'=min(`grade',5)		if (`level'==14) & !mi(`grade')				// BASICO 5 ANHOS
			replace  `eduyrs'=0						if (`level'==14) &  mi(`grade')		

			replace  `eduyrs'=min(`grade'+5,8)		if (`level'==15) & !mi(`grade')				// INTERMEDIO 3 ANHOS 
			replace  `eduyrs'=5						if (`level'==15) &  mi(`grade')

			replace  `eduyrs'=min(`grade'+8,12)		if (`level'==16) & !mi(`grade')				// MEDIO 4 ANHOS
			replace  `eduyrs'=8						if (`level'==16) &  mi(`grade')	
			* SISTEMA ESCOLAR ANTERIOR------------------------------------------------------ 
			replace  `eduyrs'=min(`grade',8)		if (`level' ==17) & !mi(`grade')			// PRIMARIA 8 ANHOS
			replace  `eduyrs'=0						if (`level' ==17) &  mi(`grade')

			replace  `eduyrs'=min(`grade'+8,12)		if (`level' ==18) & !mi(`grade')			// SECUNDARIA 4 ANHOS
			replace  `eduyrs'=8						if (`level' ==18) &  mi(`grade')
			* SISTEMA ESCOLAR NUEVO---------------------------------------------------------
			replace  `eduyrs'=min(`grade',6)		if (`level' ==19) & !mi(`grade')			// PRIMARIA 6 ANHOS 
			replace  `eduyrs'=0						if (`level' ==19) &  mi(`grade')

			replace  `eduyrs'=min(`grade'+6,12)		if (`level' ==20) & !mi(`grade')			// SECUNDARIA 6 ANHOS
			replace  `eduyrs'=6						if (`level' ==20) &  mi(`grade')
			
		}
		
		if inlist(`year',2011) {
			
			
			* SISTEMA ESCOLAR ANTERIOR------------------------------------------------------ 
			replace  `eduyrs'=min(`grade',8)		if (`level' ==14) & !mi(`grade')			// PRIMARIA 8 ANHOS
			replace  `eduyrs'=0						if (`level' ==14) &  mi(`grade')

			replace  `eduyrs'=min(`grade'+8,12)		if (`level' ==15) & !mi(`grade')			// SECUNDARIA 4 ANHOS
			replace  `eduyrs'=8						if (`level' ==15) &  mi(`grade')
			* SISTEMA ESCOLAR NUEVO---------------------------------------------------------
			replace  `eduyrs'=min(`grade',6)		if (`level' ==16) & !mi(`grade')			// PRIMARIA 6 ANHOS 
			replace  `eduyrs'=0						if (`level' ==16) &  mi(`grade')

			replace  `eduyrs'=min(`grade'+6,12)		if (`level' ==17) & !mi(`grade')			// SECUNDARIA 6 ANHOS
			replace  `eduyrs'=6						if (`level' ==17) &  mi(`grade')	
				
		}
		
		
		*-------------------------------------------------------------------------------*
		* 				 ALTERNATIVE EDUCATION AND FOR ADULTS
		*-------------------------------------------------------------------------------*
		
		if inrange(`year', 2014, 2024) {

			*EDUCACIÓN DE ADULTOS (SISTEMA ANTIGUO)-----------------------------------------
			replace  `eduyrs'=min(`grade'*2,6)		if (`level' ==51) & !mi(`grade')			// EBA  
			replace  `eduyrs'=0						if (`level' ==51) &  mi(`grade')

			replace  `eduyrs'=min(`grade'*2+6,12) 	if (`level' ==52) & !mi(`grade')  			// CEMA  
			replace  `eduyrs'=6						if (`level' ==52) &  mi(`grade')
			*EDUCACIÓN ALTERNATIVA Y ESPECIAL-----------------------------------------------
			replace  `eduyrs'=min(`grade',12) 		if (`level' ==61) & !mi(`grade')			// EJA

			replace  `eduyrs'=min(`grade'*3,8) 		if (`level' ==62) & !mi(`grade')			// EPA
			replace  `eduyrs'=preved	 			if (`level' ==62) &  mi(`grade')	

			replace  `eduyrs'=min(`grade'*2+8,12) 	if (`level' ==63) & !mi(`grade')			// ESA
			replace  `eduyrs'=preved				if (`level' ==63) &  mi(`grade')

			replace  `eduyrs'=(`grade') 			if (`level' ==64) & !mi(`grade')			// PROG. DE POSTALFA
			
		}
		
		if inlist(`year',2012,2013) {
		
			*EDUCACIÓN DE ADULTOS (SISTEMA ANTIGUO)-----------------------------------------
			replace  `eduyrs'=min(`grade'*2,6)		if (`level' ==21) & !mi(`grade')			// EBA  
			replace  `eduyrs'=0						if (`level' ==21) &  mi(`grade')

			replace  `eduyrs'=min(`grade'*2+6,12) 	if (`level' ==22) & !mi(`grade')  			// CEMA  
			replace  `eduyrs'=6						if (`level' ==22) &  mi(`grade')
			*EDUCACIÓN ALTERNATIVA Y ESPECIAL-----------------------------------------------
			replace  `eduyrs'=min(`grade',12) 		if (`level' ==23) & !mi(`grade')			// EJA

			replace  `eduyrs'=min(`grade'*3,8) 		if (`level' ==24) & !mi(`grade')			// EPA
			replace  `eduyrs'=preved	 			if (`level' ==24) &  mi(`grade')	

			replace  `eduyrs'=min(`grade'*2+8,12) 	if (`level' ==25) & !mi(`grade')			// ESA
			replace  `eduyrs'=preved				if (`level' ==25) &  mi(`grade')

			replace  `eduyrs'=(`grade') 			if (`level' ==26) & !mi(`grade')			// PROG. DE POSTALFA
		
		}
		
		
		if inlist(`year',2011) {
			
		
			*EDUCACIÓN DE ADULTOS (SISTEMA ANTIGUO)-----------------------------------------
			replace  `eduyrs'=min(`grade'*2,6)		if (`level' ==18) & !mi(`grade')			// EBA  
			replace  `eduyrs'=0						if (`level' ==18) &  mi(`grade')

			replace  `eduyrs'=min(`grade'*2+6,12) 	if (`level' ==19) & !mi(`grade')  			// CEMA  
			replace  `eduyrs'=6						if (`level' ==19) &  mi(`grade')
			*EDUCACIÓN ALTERNATIVA Y ESPECIAL-----------------------------------------------
			replace  `eduyrs'=min(`grade',12) 		if (`level' ==20) & !mi(`grade')			// EJA

			replace  `eduyrs'=min(`grade'*3,8) 		if (`level' ==21) & !mi(`grade')			// EPA
			replace  `eduyrs'=preved	 			if (`level' ==21) &  mi(`grade')	

			replace  `eduyrs'=min(`grade'*2+8,12) 	if (`level' ==22) & !mi(`grade')			// ESA
			replace  `eduyrs'=preved				if (`level' ==22) &  mi(`grade')

			replace  `eduyrs'=(`grade') 			if (`level' ==23) & !mi(`grade')			// PROG. DE POSTALFA
			
		}
		
		
		*-------------------------------------------------------------------------------*
		* 				        SUPERIOR AND TERTIARY EDUCATION
		*-------------------------------------------------------------------------------*
		
		if inrange(`year', 2017, 2022) {

			* FORMACION DE PROFESORES (normal)----------------------------------------------
			replace  `eduyrs'=min(`grade'+12,16)	if (`level' ==71) & !mi(`grade')
			replace  `eduyrs'=12	 				if (`level' ==71) &  mi(`grade')


			* UNIVERSITY EDUCATION----------------------------------------------------------
			replace  `eduyrs'=min(`grade'+12,17)	if (`level' ==72) & !mi(`grade')   	 	// UNIVERSIDAD (Licenciatura)
			replace  `eduyrs'=12					if (`level' ==72) &  mi(`grade')

			replace  `eduyrs'=min(`grade'+17,18)	if (`level' ==73) & !mi(`grade')   	 	// UNIVERSIDAD (diplomado)
			replace  `eduyrs'=preved				if (`level' ==73) &  mi(`grade')

			replace  `eduyrs'=min(`grade'+17,19)	if (`level' ==74) & !mi(`grade')   	 	// UNIVERSIDAD (maestria)
			replace  `eduyrs'=17					if (`level' ==74) &  mi(`grade')

			replace  `eduyrs'=min(`grade'+19,21)	if (`level' ==75) & !mi(`grade')   	 	// UNIVERSIDAD (doctorado)
			replace  `eduyrs'=19					if (`level' ==75) &  mi(`grade')

			replace  `eduyrs'=min(`grade'+12,16)	if (`level' ==76) & !mi(`grade')   	 	// UNIVERSIDAD (tecnico)
			replace  `eduyrs'=12					if (`level' ==76) &  mi(`grade')

			* FORMACION TECNICA ----------------------------------------------------------
			replace  `eduyrs'=min(`grade'+preved,16)	if (`level' ==77) & !mi(`grade')   	 // tecnico instituto
			replace  `eduyrs'=preved					if (`level' ==77) &  mi(`grade')

			replace  `eduyrs'=min(`grade'+preved,16)	if (`level' ==80) & !mi(`grade')   	 // ETA
			replace  `eduyrs'=preved					if (`level' ==80) &  mi(`grade')

			* OTROS ----------------------------------------------------------------------

			replace  `eduyrs'=min(`grade'+preved,17)    if `level'==78 | `level' ==79  		// FORMACION ART. ; POL, MIL
			replace  `eduyrs'=preved					if `level'==81 					// OTROS
			*-----------------------------------------------------------------------------

		}


		* 2023: INE restructured tertiary codes
		* 71=Normal, 72=TecMedioUni(2yr), 73=TecSupUni(3yr), 74=Licenciatura,
		* 75=Diplomado, 76=Maestria, 77=Doctorado, 78=LicEscSupForm,
		* 79=TecMedioInst, 80=TecSupInst, 81=TecMilPol, 82=LicMilPol, 83=ETA, 84=Otros
		if inlist(`year', 2023) {

			replace  `eduyrs'=min(`grade'+12,16)	if (`level' ==71) & !mi(`grade')		// Normal
			replace  `eduyrs'=12	 				if (`level' ==71) &  mi(`grade')

			replace  `eduyrs'=min(`grade'+12,14)	if (`level' ==72) & !mi(`grade')		// Tec Medio Uni (2yr)
			replace  `eduyrs'=12					if (`level' ==72) &  mi(`grade')

			replace  `eduyrs'=min(`grade'+12,15)	if (`level' ==73) & !mi(`grade')		// Tec Superior Uni (3yr)
			replace  `eduyrs'=12					if (`level' ==73) &  mi(`grade')

			replace  `eduyrs'=min(`grade'+12,17)	if (`level' ==74) & !mi(`grade')		// Licenciatura
			replace  `eduyrs'=12					if (`level' ==74) &  mi(`grade')

			replace  `eduyrs'=min(`grade'+17,18)	if (`level' ==75) & !mi(`grade')		// Diplomado
			replace  `eduyrs'=preved				if (`level' ==75) &  mi(`grade')

			replace  `eduyrs'=min(`grade'+17,19)	if (`level' ==76) & !mi(`grade')		// Maestria
			replace  `eduyrs'=17					if (`level' ==76) &  mi(`grade')

			replace  `eduyrs'=min(`grade'+19,21)	if (`level' ==77) & !mi(`grade')		// Doctorado
			replace  `eduyrs'=19					if (`level' ==77) &  mi(`grade')

			replace  `eduyrs'=min(`grade'+12,17)	if (`level' ==78) & !mi(`grade')		// Lic Esc Sup Formacion
			replace  `eduyrs'=12					if (`level' ==78) &  mi(`grade')

			replace  `eduyrs'=min(`grade'+preved,14)	if (`level' ==79) & !mi(`grade')	// Tec Medio Inst
			replace  `eduyrs'=preved					if (`level' ==79) &  mi(`grade')

			replace  `eduyrs'=min(`grade'+preved,16)	if (`level' ==80) & !mi(`grade')	// Tec Superior Inst
			replace  `eduyrs'=preved					if (`level' ==80) &  mi(`grade')

			replace  `eduyrs'=min(`grade'+preved,16)	if (`level' ==81) & !mi(`grade')	// Tec Mil/Pol
			replace  `eduyrs'=preved					if (`level' ==81) &  mi(`grade')

			replace  `eduyrs'=min(`grade'+12,17)		if (`level' ==82) & !mi(`grade')	// Lic Mil/Pol
			replace  `eduyrs'=12						if (`level' ==82) &  mi(`grade')

			replace  `eduyrs'=min(`grade'+preved,16)	if (`level' ==83) & !mi(`grade')	// ETA
			replace  `eduyrs'=preved					if (`level' ==83) &  mi(`grade')

			replace  `eduyrs'=preved					if `level'==84						// Otros

		}


		* 2024: INE further simplified tertiary codes
		* 71=TecMedio, 72=TecSuperior, 73=Licenciatura,
		* 74=Diplomado, 75=Maestria, 76=Doctorado, 77=ETA, 78=Otros
		if inlist(`year', 2024) {

			replace  `eduyrs'=min(`grade'+12,14)	if (`level' ==71) & !mi(`grade')		// Tec Medio
			replace  `eduyrs'=12	 				if (`level' ==71) &  mi(`grade')

			replace  `eduyrs'=min(`grade'+12,15)	if (`level' ==72) & !mi(`grade')		// Tec Superior
			replace  `eduyrs'=12					if (`level' ==72) &  mi(`grade')

			replace  `eduyrs'=min(`grade'+12,17)	if (`level' ==73) & !mi(`grade')		// Licenciatura
			replace  `eduyrs'=12					if (`level' ==73) &  mi(`grade')

			replace  `eduyrs'=min(`grade'+17,18)	if (`level' ==74) & !mi(`grade')		// Diplomado
			replace  `eduyrs'=preved				if (`level' ==74) &  mi(`grade')

			replace  `eduyrs'=min(`grade'+17,19)	if (`level' ==75) & !mi(`grade')		// Maestria
			replace  `eduyrs'=17					if (`level' ==75) &  mi(`grade')

			replace  `eduyrs'=min(`grade'+19,21)	if (`level' ==76) & !mi(`grade')		// Doctorado
			replace  `eduyrs'=19					if (`level' ==76) &  mi(`grade')

			replace  `eduyrs'=min(`grade'+preved,16)	if (`level' ==77) & !mi(`grade')	// ETA
			replace  `eduyrs'=preved					if (`level' ==77) &  mi(`grade')

			replace  `eduyrs'=preved					if `level'==78						// Otros

		}
		
		
		if inlist(`year', 2015, 2016) {
			
			* FORMACION DE PROFESORES (normal)----------------------------------------------
			replace  `eduyrs'=min(`grade'+12,16)	if (`level' ==71) & !mi(`grade') 	 
			replace  `eduyrs'=12	 				if (`level' ==71) &  mi(`grade')	


			* UNIVERSITY EDUCATION----------------------------------------------------------
			replace  `eduyrs'=min(`grade'+12,17)	if (`level' ==72) & !mi(`grade')   	 	// UNIVERSIDAD (Licenciatura) 
			replace  `eduyrs'=12					if (`level' ==72) &  mi(`grade')

			replace  `eduyrs'=min(`grade'+17,18)	if (`level' ==73) & !mi(`grade')   	 	// UNIVERSIDAD (diplomado) 
			replace  `eduyrs'=preved				if (`level' ==73) &  mi(`grade')

			replace  `eduyrs'=min(`grade'+17,19)	if (`level' ==74) & !mi(`grade')   	 	// UNIVERSIDAD (maestria) 
			replace  `eduyrs'=17					if (`level' ==74) &  mi(`grade')

			replace  `eduyrs'=min(`grade'+19,21)	if (`level' ==75) & !mi(`grade')   	 	// UNIVERSIDAD (doctorado) 
			replace  `eduyrs'=19					if (`level' ==75) &  mi(`grade')

			replace  `eduyrs'=min(`grade'+12,16)	if (`level' ==76) & !mi(`grade')   	 	// UNIVERSIDAD (tecnico) 
			replace  `eduyrs'=12					if (`level' ==76) &  mi(`grade')

			* FORMACION TECNICA ----------------------------------------------------------
			replace  `eduyrs'=min(`grade'+preved,16)	if (`level' ==77) & !mi(`grade')   	 // tecnico instituto 
			replace  `eduyrs'=preved					if (`level' ==77) &  mi(`grade')

			replace  `eduyrs'=min(`grade'+preved,16)	if (`level' ==79) & !mi(`grade')   	 // ETA
			replace  `eduyrs'=preved					if (`level' ==79) &  mi(`grade')

			* OTROS ----------------------------------------------------------------------

			replace  `eduyrs'=min(`grade'+preved,17)    if `level'==78 			  		// FORMACION ART. ; POL, MIL
			replace  `eduyrs'=preved					if `level'==80 					// OTROS 
			*-----------------------------------------------------------------------------
		
		}
		
		
		if inlist(`year', 2014) {
			
			* FORMACION DE PROFESORES (normal)----------------------------------------------
			replace  `eduyrs'=min(`grade'+12,16)	if (`level' ==71) & !mi(`grade') 	 
			replace  `eduyrs'=12	 				if (`level' ==71) &  mi(`grade')	


			* UNIVERSITY EDUCATION----------------------------------------------------------
			replace  `eduyrs'=min(`grade'+12,17)	if (`level' ==72 | `level' ==73) & !mi(`grade')   	 	// UNIVERSIDAD (Licenciatura) 
			replace  `eduyrs'=12					if (`level' ==72 | `level' ==73) &  mi(`grade')

			replace  `eduyrs'=min(`grade'+17,18)	if (`level' ==74) & !mi(`grade')   	 	// UNIVERSIDAD (diplomado) 
			replace  `eduyrs'=preved				if (`level' ==74) &  mi(`grade')

			replace  `eduyrs'=min(`grade'+17,19)	if (`level' ==75) & !mi(`grade')   	 	// UNIVERSIDAD (maestria) 
			replace  `eduyrs'=17					if (`level' ==75) &  mi(`grade')

			replace  `eduyrs'=min(`grade'+19,21)	if (`level' ==76) & !mi(`grade')   	 	// UNIVERSIDAD (doctorado) 
			replace  `eduyrs'=19					if (`level' ==76) &  mi(`grade')

			replace  `eduyrs'=min(`grade'+12,16)	if (`level' ==77) & !mi(`grade')   	 	// UNIVERSIDAD (tecnico) 
			replace  `eduyrs'=12					if (`level' ==77) &  mi(`grade')

			* FORMACION TECNICA ----------------------------------------------------------
			replace  `eduyrs'=min(`grade'+preved,16)	if (`level' ==78) & !mi(`grade')   	 // tecnico instituto 
			replace  `eduyrs'=preved					if (`level' ==78) &  mi(`grade')

			replace  `eduyrs'=min(`grade'+preved,16)	if (`level' ==80) & !mi(`grade')   	 // ETA
			replace  `eduyrs'=preved					if (`level' ==80) &  mi(`grade')

			* OTROS ----------------------------------------------------------------------

			replace  `eduyrs'=min(`grade'+preved,17)    if `level'==79 			  		// FORMACION ART. ; POL, MIL
			replace  `eduyrs'=preved					if `level'==81 					// OTROS 
			*-----------------------------------------------------------------------------
		
		}
		
		
		if inlist(`year', 2012,2013) {
			
			* FORMACION DE PROFESORES (normal)----------------------------------------------
			replace  `eduyrs'=min(`grade'+12,16)	if (`level' ==28) & !mi(`grade') 	 
			replace  `eduyrs'=12	 				if (`level' ==28) &  mi(`grade')	


			* UNIVERSITY EDUCATION----------------------------------------------------------
			replace  `eduyrs'=min(`grade'+12,17)	if (`level' ==29 | `level' ==30) & !mi(`grade')   	 	// UNIVERSIDAD (Licenciatura) 
			replace  `eduyrs'=12					if (`level' ==29 | `level' ==30) &  mi(`grade')

			replace  `eduyrs'=min(`grade'+17,18)	if (`level' ==31) & !mi(`grade')   	 	// UNIVERSIDAD (diplomado) 
			replace  `eduyrs'=preved				if (`level' ==31) &  mi(`grade')

			replace  `eduyrs'=min(`grade'+17,19)	if (`level' ==32) & !mi(`grade')   	 	// UNIVERSIDAD (maestria) 
			replace  `eduyrs'=17					if (`level' ==32) &  mi(`grade')

			replace  `eduyrs'=min(`grade'+19,21)	if (`level' ==33) & !mi(`grade')   	 	// UNIVERSIDAD (doctorado) 
			replace  `eduyrs'=19					if (`level' ==33) &  mi(`grade')

			replace  `eduyrs'=min(`grade'+12,16)	if (`level' ==34) & !mi(`grade')   	 	// UNIVERSIDAD (tecnico) 
			replace  `eduyrs'=12					if (`level' ==34) &  mi(`grade')

			* FORMACION TECNICA ----------------------------------------------------------
			replace  `eduyrs'=min(`grade'+preved,16)	if (`level' ==35) & !mi(`grade')   	 // tecnico instituto 
			replace  `eduyrs'=preved					if (`level' ==35) &  mi(`grade')

		   *replace  `eduyrs'=min(`grade'+preved,16)	if (`level' ==80) & !mi(`grade')   	 // ETA             //No tiene datos 2012 - 2013
		   *replace  `eduyrs'=preved					if (`level' ==80) &  mi(`grade')        //No tiene datos 2012 - 2013

			* OTROS ----------------------------------------------------------------------

			replace  `eduyrs'=min(`grade'+preved,17)    if `level'==36 			  		// FORMACION ART. ; POL, MIL
			replace  `eduyrs'=preved					if `level'==37 					// OTROS 
			*-----------------------------------------------------------------------------
		
		}
		
		
		if inlist(`year', 2011) {
			
			* FORMACION DE PROFESORES (normal)----------------------------------------------
			replace  `eduyrs'=min(`grade'+12,16)	if (`level' ==25) & !mi(`grade') 	 
			replace  `eduyrs'=12	 				if (`level' ==25) &  mi(`grade')	


			* UNIVERSITY EDUCATION----------------------------------------------------------
			replace  `eduyrs'=min(`grade'+12,17)	if (`level' ==26 | `level' ==27) & !mi(`grade')   	 	// UNIVERSIDAD (Licenciatura) 
			replace  `eduyrs'=12					if (`level' ==26 | `level' ==27) &  mi(`grade')

			replace  `eduyrs'=min(`grade'+17,18)	if (`level' ==28) & !mi(`grade')   	 	// UNIVERSIDAD (diplomado) 
			replace  `eduyrs'=preved				if (`level' ==28) &  mi(`grade')

			replace  `eduyrs'=min(`grade'+17,19)	if (`level' ==29) & !mi(`grade')   	 	// UNIVERSIDAD (maestria) 
			replace  `eduyrs'=17					if (`level' ==29) &  mi(`grade')

			replace  `eduyrs'=min(`grade'+19,21)	if (`level' ==30) & !mi(`grade')   	 	// UNIVERSIDAD (doctorado) 
			replace  `eduyrs'=19					if (`level' ==30) &  mi(`grade')

			replace  `eduyrs'=min(`grade'+12,16)	if (`level' ==31) & !mi(`grade')   	 	// UNIVERSIDAD (tecnico) 
			replace  `eduyrs'=12					if (`level' ==31) &  mi(`grade')

			* FORMACION TECNICA ----------------------------------------------------------
			replace  `eduyrs'=min(`grade'+preved,16)	if (`level' ==32) & !mi(`grade')   	 // tecnico instituto 
			replace  `eduyrs'=preved					if (`level' ==32) &  mi(`grade')

		   *replace  `eduyrs'=min(`grade'+preved,16)	if (`level' ==80) & !mi(`grade')   	 // ETA             //No tiene datos 2011
		   *replace  `eduyrs'=preved					if (`level' ==80) &  mi(`grade')        //No tiene datos 2011

			* OTROS ----------------------------------------------------------------------

			replace  `eduyrs'=min(`grade'+preved,17)    if `level'==33 			  		// FORMACION ART. ; POL, MIL
			replace  `eduyrs'=preved					if `level'==34 					// OTROS 
			*-----------------------------------------------------------------------------
		
		}
		
		
		
		if "`if'" != " "{
			tempvar flag 
			gen `flag' =  1  `if'
			replace `eduyrs' = .  if `flag' !=1
		}
		else {
		}	 
			
		*-----------------------
		return local level `level'
		*-----------------------
	}
	
	*==========================================================================*
	*								ENROLLED LEVEL 
	*==========================================================================*
	
	if "`eduyrs_at'" == "eduyrs_at"{
		
		capture drop `eduyrs_at' 
		gen `eduyrs_at'=.

		
		
		*------------------------------------------------------------------------------*
		* 							NON SCHOLARIZED EDUCATION
		*------------------------------------------------------------------------------*

		replace  `eduyrs_at'=. 					if (`level' ==11) | (`level'==10)			// NINGUNO
		replace  `eduyrs_at'=. 					if (`level' ==12) 						// ALFABETIZADO

		*-------------------------------------------------------------------------------*
		* 					            REGULAR SCHOOL
		*-------------------------------------------------------------------------------*

		if inrange(`year', 2014, 2024) {
			
			* SISTEMA ESCOLAR ANTIGUO ------------------------------------------------------
			replace  `eduyrs_at'=min(`grade',2)			if (`level' ==13) 						// PRE ESCOLAR
			replace  `eduyrs_at'=1						if (`level' ==13) &  mi(`grade')		
			replace  `eduyrs_at' = `eduyrs_at' * (-1) 	if (`level' ==13)

			replace  `eduyrs_at'=min(`grade',5)			if (`level'==21) & !mi(`grade')				// BASICO 5 ANHOS
			replace  `eduyrs_at'=1						if (`level'==21) &  mi(`grade')		

			replace  `eduyrs_at'=min(`grade'+5,8)		if (`level'==22) & !mi(`grade')				// INTERMEDIO 3 ANHOS 
			replace  `eduyrs_at'=6						if (`level'==22) &  mi(`grade')

			replace  `eduyrs_at'=min(`grade'+8,12)		if (`level'==23) & !mi(`grade')				// MEDIO 4 ANHOS
			replace  `eduyrs_at'=9						if (`level'==23) &  mi(`grade')	
			* SISTEMA ESCOLAR ANTERIOR------------------------------------------------------ 
			replace  `eduyrs_at'=min(`grade',8)			if (`level' ==31) & !mi(`grade')			// PRIMARIA 8 ANHOS
			replace  `eduyrs_at'=1						if (`level' ==31) &  mi(`grade')

			replace  `eduyrs_at'=min(`grade'+8,12)		if (`level' ==32) & !mi(`grade')			// SECUNDARIA 4 ANHOS
			replace  `eduyrs_at'=9						if (`level' ==32) &  mi(`grade')
			* SISTEMA ESCOLAR NUEVO---------------------------------------------------------
			replace  `eduyrs_at'=min(`grade',6)			if (`level' ==41) & !mi(`grade')			// PRIMARIA 6 ANHOS 
			replace  `eduyrs_at'=1						if (`level' ==41) &  mi(`grade')

			replace  `eduyrs_at'=min(`grade'+6,12)		if (`level' ==42) & !mi(`grade')			// SECUNDARIA 6 ANHOS
			replace  `eduyrs_at'=7						if (`level' ==42) &  mi(`grade')

		}
		
		if inlist(`year', 2012,2013) {
		
			* SISTEMA ESCOLAR ANTIGUO ------------------------------------------------------
			replace  `eduyrs_at'=min(`grade',2)			if (`level' ==13) 						// PRE ESCOLAR
			replace  `eduyrs_at'=1						if (`level' ==13) &  mi(`grade')		
			replace  `eduyrs_at' = `eduyrs_at' * (-1) 	if (`level' ==13)

			replace  `eduyrs_at'=min(`grade',5)			if (`level'==14) & !mi(`grade')				// BASICO 5 ANHOS
			replace  `eduyrs_at'=1						if (`level'==14) &  mi(`grade')		

			replace  `eduyrs_at'=min(`grade'+5,8)		if (`level'==15) & !mi(`grade')				// INTERMEDIO 3 ANHOS 
			replace  `eduyrs_at'=6						if (`level'==15) &  mi(`grade')

			replace  `eduyrs_at'=min(`grade'+8,12)		if (`level'==16) & !mi(`grade')				// MEDIO 4 ANHOS
			replace  `eduyrs_at'=9						if (`level'==16) &  mi(`grade')	
			* SISTEMA ESCOLAR ANTERIOR------------------------------------------------------ 
			replace  `eduyrs_at'=min(`grade',8)			if (`level' ==17) & !mi(`grade')			// PRIMARIA 8 ANHOS
			replace  `eduyrs_at'=1						if (`level' ==17) &  mi(`grade')

			replace  `eduyrs_at'=min(`grade'+8,12)		if (`level' ==18) & !mi(`grade')			// SE`grade'NDARIA 4 ANHOS
			replace  `eduyrs_at'=9						if (`level' ==18) &  mi(`grade')
			* SISTEMA ESCOLAR NUEVO---------------------------------------------------------
			replace  `eduyrs_at'=min(`grade',6)			if (`level' ==19) & !mi(`grade')			// PRIMARIA 6 ANHOS 
			replace  `eduyrs_at'=1						if (`level' ==19) &  mi(`grade')

			replace  `eduyrs_at'=min(`grade'+6,12)		if (`level' ==20) & !mi(`grade')			// SE`grade'NDARIA 6 ANHOS
			replace  `eduyrs_at'=7						if (`level' ==20) &  mi(`grade')
		
		}
		
		if inlist(`year', 2011) {
		
			* SISTEMA ESCOLAR ANTIGUO ------------------------------------------------------
			replace  `eduyrs_at'=min(`grade',2)			if (`level' ==13) 						// PRE ESCOLAR
			replace  `eduyrs_at'=1						if (`level' ==13) &  mi(`grade')		
			replace  `eduyrs_at' = `eduyrs_at' * (-1) 	if (`level' ==13)
			* SISTEMA ESCOLAR ANTERIOR------------------------------------------------------ 
			replace  `eduyrs_at'=min(`grade',8)			if (`level' ==14) & !mi(`grade')			// PRIMARIA 8 ANHOS
			replace  `eduyrs_at'=1						if (`level' ==14) &  mi(`grade')

			replace  `eduyrs_at'=min(`grade'+8,12)		if (`level' ==15) & !mi(`grade')			// SE`grade'NDARIA 4 ANHOS
			replace  `eduyrs_at'=9						if (`level' ==15) &  mi(`grade')
			* SISTEMA ESCOLAR NUEVO---------------------------------------------------------
			replace  `eduyrs_at'=min(`grade',6)			if (`level' ==16) & !mi(`grade')			// PRIMARIA 6 ANHOS 
			replace  `eduyrs_at'=1						if (`level' ==16) &  mi(`grade')

			replace  `eduyrs_at'=min(`grade'+6,12)		if (`level' ==17) & !mi(`grade')			// SE`grade'NDARIA 6 ANHOS
			replace  `eduyrs_at'=7						if (`level' ==17) &  mi(`grade')
		
		}
		
		
		*-------------------------------------------------------------------------------*
		* 				 ALTERNATIVE EDUCATION AND FOR ADULTS
		*-------------------------------------------------------------------------------*

		
		if inrange(`year', 2014, 2024) {
		
			*EDUCACIÓN DE ADULTOS (SISTEMA ANTIGUO)-----------------------------------------
			replace  `eduyrs_at'=min(`grade'*2,6)		if (`level' ==51) & !mi(`grade')			// EBA  
			replace  `eduyrs_at'=1						if (`level' ==51) &  mi(`grade')

			replace  `eduyrs_at'=min(`grade'*2+6,12) 	if (`level' ==52) & !mi(`grade')  			// CEMA  
			replace  `eduyrs_at'=7						if (`level' ==52) &  mi(`grade')
			*EDUCACIÓN ALTERNATIVA Y ESPECIAL-----------------------------------------------
			replace  `eduyrs_at'=min(`grade',12) 		if (`level' ==61) & !mi(`grade')			// EJA

			replace  `eduyrs_at'=min(`grade'*3,8) 		if (`level' ==62) & !mi(`grade')			// EPA
			replace  `eduyrs_at'=1		 				if (`level' ==62) &  mi(`grade')	

			replace  `eduyrs_at'=min(`grade'*2+8,12) 	if (`level' ==63) & !mi(`grade')			// ESA
			replace  `eduyrs_at'=9						if (`level' ==63) &  mi(`grade')

			replace  `eduyrs_at'=(`grade') 				if (`level' ==64) & !mi(`grade')			// PROG. DE POSTALFA
			
		}	
			
		if inlist(`year', 2012,2013) {
			
			*EDUCACIÓN DE ADULTOS (SISTEMA ANTIGUO)-----------------------------------------
			replace  `eduyrs_at'=min(`grade'*2,6)		if (`level' ==21) & !mi(`grade')			// EBA  
			replace  `eduyrs_at'=1						if (`level' ==21) &  mi(`grade')

			replace  `eduyrs_at'=min(`grade'*2+6,12) 	if (`level' ==22) & !mi(`grade')  			// CEMA  
			replace  `eduyrs_at'=7						if (`level' ==22) &  mi(`grade')
			*EDUCACIÓN ALTERNATIVA Y ESPECIAL-----------------------------------------------
			replace  `eduyrs_at'=min(`grade',12) 		if (`level' ==23) & !mi(`grade')			// EJA

			replace  `eduyrs_at'=min(`grade'*3,8) 		if (`level' ==24) & !mi(`grade')			// EPA
			replace  `eduyrs_at'=1		 				if (`level' ==24) &  mi(`grade')	

			replace  `eduyrs_at'=min(`grade'*2+8,12) 	if (`level' ==25) & !mi(`grade')			// ESA
			replace  `eduyrs_at'=9						if (`level' ==25) &  mi(`grade')

			replace  `eduyrs_at'=(`grade') 				if (`level' ==26) & !mi(`grade')			// PROG. DE POSTALFA
		}
			
		if inlist(`year', 2011) {
			
			*EDUCACIÓN DE ADULTOS (SISTEMA ANTIGUO)-----------------------------------------
			replace  `eduyrs_at'=min(`grade'*2,6)		if (`level' ==18) & !mi(`grade')			// EBA  
			replace  `eduyrs_at'=1						if (`level' ==18) &  mi(`grade')

			replace  `eduyrs_at'=min(`grade'*2+6,12) 	if (`level' ==19) & !mi(`grade')  			// CEMA  
			replace  `eduyrs_at'=7						if (`level' ==19) &  mi(`grade')
			*EDUCACIÓN ALTERNATIVA Y ESPECIAL-----------------------------------------------
			replace  `eduyrs_at'=min(`grade',12) 		if (`level' ==20) & !mi(`grade')			// EJA

			replace  `eduyrs_at'=min(`grade'*3,8) 		if (`level' ==21) & !mi(`grade')			// EPA
			replace  `eduyrs_at'=1		 				if (`level' ==21) &  mi(`grade')	

			replace  `eduyrs_at'=min(`grade'*2+8,12) 	if (`level' ==22) & !mi(`grade')			// ESA
			replace  `eduyrs_at'=9						if (`level' ==22) &  mi(`grade')

			replace  `eduyrs_at'=(`grade') 				if (`level' ==23) & !mi(`grade')			// PROG. DE POSTALFA
			
		}	
			
		*-------------------------------------------------------------------------------*
		* 				        SUPERIOR AND TERTIARY EDUCATION
		*-------------------------------------------------------------------------------*

		if inrange(`year', 2017, 2022) {

			* FORMACION DE PROFESORES (normal)----------------------------------------------
			replace  `eduyrs_at'=min(`grade'+12,16)		if (`level' ==71) & !mi(`grade')
			replace  `eduyrs_at'=13	 					if (`level' ==71) &  mi(`grade')

			* UNIVERSITY EDUCATION----------------------------------------------------------
			replace  `eduyrs_at'=min(`grade'+12,17)		if (`level' ==72) & !mi(`grade')		// Licenciatura
			replace  `eduyrs_at'=13						if (`level' ==72) &  mi(`grade')

			replace  `eduyrs_at'=min(`grade'+17,18)		if (`level' ==73) & !mi(`grade')		// Diplomado
			replace  `eduyrs_at'=18						if (`level' ==73) &  mi(`grade')

			replace  `eduyrs_at'=min(`grade'+17,19)		if (`level' ==74) & !mi(`grade')		// Maestria
			replace  `eduyrs_at'=18						if (`level' ==74) &  mi(`grade')

			replace  `eduyrs_at'=min(`grade'+19,21)		if (`level' ==75) & !mi(`grade')		// Doctorado
			replace  `eduyrs_at'=20						if (`level' ==75) &  mi(`grade')

			replace  `eduyrs_at'=min(`grade'+12,16)		if (`level' ==76) & !mi(`grade')		// Tec Universidad
			replace  `eduyrs_at'=13						if (`level' ==76) &  mi(`grade')

			* FORMACION TECNICA ----------------------------------------------------------
			replace  `eduyrs_at'=min(`grade'+preved,16)	if (`level' ==77) & !mi(`grade')		// Tec Instituto
			replace  `eduyrs_at'=13						if (`level' ==77) &  mi(`grade')

			replace  `eduyrs_at'=min(`grade'+preved,16)	if (`level' ==80) & !mi(`grade')		// ETA
			replace  `eduyrs_at'=13						if (`level' ==80) &  mi(`grade')

			* OTROS ----------------------------------------------------------------------
			replace  `eduyrs_at'=.						if `level'==78 | `level' ==79		// FORMACION ART. ; POL, MIL
			replace  `eduyrs_at'=.						if `level'==81						// OTROS
			*-----------------------------------------------------------------------------

		}


		* 2023 eduyrs_at: restructured tertiary codes
		if inlist(`year', 2023) {

			replace  `eduyrs_at'=min(`grade'+12,16)		if (`level' ==71) & !mi(`grade')		// Normal
			replace  `eduyrs_at'=13						if (`level' ==71) &  mi(`grade')

			replace  `eduyrs_at'=min(`grade'+12,14)		if (`level' ==72) & !mi(`grade')		// Tec Medio Uni
			replace  `eduyrs_at'=13						if (`level' ==72) &  mi(`grade')

			replace  `eduyrs_at'=min(`grade'+12,15)		if (`level' ==73) & !mi(`grade')		// Tec Sup Uni
			replace  `eduyrs_at'=13						if (`level' ==73) &  mi(`grade')

			replace  `eduyrs_at'=min(`grade'+12,17)		if (`level' ==74) & !mi(`grade')		// Licenciatura
			replace  `eduyrs_at'=13						if (`level' ==74) &  mi(`grade')

			replace  `eduyrs_at'=min(`grade'+17,18)		if (`level' ==75) & !mi(`grade')		// Diplomado
			replace  `eduyrs_at'=18						if (`level' ==75) &  mi(`grade')

			replace  `eduyrs_at'=min(`grade'+17,19)		if (`level' ==76) & !mi(`grade')		// Maestria
			replace  `eduyrs_at'=18						if (`level' ==76) &  mi(`grade')

			replace  `eduyrs_at'=min(`grade'+19,21)		if (`level' ==77) & !mi(`grade')		// Doctorado
			replace  `eduyrs_at'=20						if (`level' ==77) &  mi(`grade')

			replace  `eduyrs_at'=min(`grade'+12,17)		if (`level' ==78) & !mi(`grade')		// Lic Esc Sup Form
			replace  `eduyrs_at'=13						if (`level' ==78) &  mi(`grade')

			replace  `eduyrs_at'=min(`grade'+preved,14)	if (`level' ==79) & !mi(`grade')		// Tec Medio Inst
			replace  `eduyrs_at'=13						if (`level' ==79) &  mi(`grade')

			replace  `eduyrs_at'=min(`grade'+preved,16)	if (`level' ==80) & !mi(`grade')		// Tec Sup Inst
			replace  `eduyrs_at'=13						if (`level' ==80) &  mi(`grade')

			replace  `eduyrs_at'=min(`grade'+preved,16)	if (`level' ==81) & !mi(`grade')		// Tec Mil/Pol
			replace  `eduyrs_at'=13						if (`level' ==81) &  mi(`grade')

			replace  `eduyrs_at'=min(`grade'+12,17)		if (`level' ==82) & !mi(`grade')		// Lic Mil/Pol
			replace  `eduyrs_at'=13						if (`level' ==82) &  mi(`grade')

			replace  `eduyrs_at'=min(`grade'+preved,16)	if (`level' ==83) & !mi(`grade')		// ETA
			replace  `eduyrs_at'=13						if (`level' ==83) &  mi(`grade')

			replace  `eduyrs_at'=.						if `level'==84						// Otros

		}


		* 2024 eduyrs_at: simplified tertiary codes
		if inlist(`year', 2024) {

			replace  `eduyrs_at'=min(`grade'+12,14)		if (`level' ==71) & !mi(`grade')		// Tec Medio
			replace  `eduyrs_at'=13						if (`level' ==71) &  mi(`grade')

			replace  `eduyrs_at'=min(`grade'+12,15)		if (`level' ==72) & !mi(`grade')		// Tec Superior
			replace  `eduyrs_at'=13						if (`level' ==72) &  mi(`grade')

			replace  `eduyrs_at'=min(`grade'+12,17)		if (`level' ==73) & !mi(`grade')		// Licenciatura
			replace  `eduyrs_at'=13						if (`level' ==73) &  mi(`grade')

			replace  `eduyrs_at'=min(`grade'+17,18)		if (`level' ==74) & !mi(`grade')		// Diplomado
			replace  `eduyrs_at'=18						if (`level' ==74) &  mi(`grade')

			replace  `eduyrs_at'=min(`grade'+17,19)		if (`level' ==75) & !mi(`grade')		// Maestria
			replace  `eduyrs_at'=18						if (`level' ==75) &  mi(`grade')

			replace  `eduyrs_at'=min(`grade'+19,21)		if (`level' ==76) & !mi(`grade')		// Doctorado
			replace  `eduyrs_at'=20						if (`level' ==76) &  mi(`grade')

			replace  `eduyrs_at'=min(`grade'+preved,16)	if (`level' ==77) & !mi(`grade')		// ETA
			replace  `eduyrs_at'=13						if (`level' ==77) &  mi(`grade')

			replace  `eduyrs_at'=.						if `level'==78						// Otros

		}
		
		
		if inlist(`year', 2014) {
			
			* FORMACION DE PROFESORES (normal)----------------------------------------------
			replace  `eduyrs_at'=min(`grade'+12,16)		if (`level' ==71) & !mi(`grade') 	 
			replace  `eduyrs_at'=13	 					if (`level' ==71) &  mi(`grade')	


			* UNIVERSITY EDUCATION----------------------------------------------------------
			replace  `eduyrs_at'=min(`grade'+12,17)		if (`level'==72 | `level' ==73) & !mi(`grade')   	 	// UNIVERSIDAD (Licenciatura) 
			replace  `eduyrs_at'=13						if (`level'==72 | `level' ==73) &  mi(`grade')

			replace  `eduyrs_at'=min(`grade'+17,18)		if (`level' ==74) & !mi(`grade')   	 	// UNIVERSIDAD (diplomado) 
			replace  `eduyrs_at'=18						if (`level' ==74) &  mi(`grade')

			replace  `eduyrs_at'=min(`grade'+17,19)		if (`level' ==75) & !mi(`grade')   	 	// UNIVERSIDAD (maestria) 
			replace  `eduyrs_at'=18						if (`level' ==75) &  mi(`grade')

			replace  `eduyrs_at'=min(`grade'+19,21)		if (`level' ==76) & !mi(`grade')   	 	// UNIVERSIDAD (doctorado) 
			replace  `eduyrs_at'=20						if (`level' ==76) &  mi(`grade')

			replace  `eduyrs_at'=min(`grade'+12,16)		if (`level' ==77) & !mi(`grade')   	 	// UNIVERSIDAD (tecnico) 
			replace  `eduyrs_at'=13						if (`level' ==77) &  mi(`grade')

			* FORMACION TECNICA ----------------------------------------------------------
			replace  `eduyrs_at'=min(`grade'+preved,16)	if (`level' ==78) & !mi(`grade')   	 // tecnico instituto 
			replace  `eduyrs_at'=13						if (`level' ==78) &  mi(`grade')

			replace  `eduyrs_at'=min(`grade'+preved,16)	if (`level' ==80) & !mi(`grade')   	 // ETA
			replace  `eduyrs_at'=13						if (`level' ==80) &  mi(`grade')

			* OTROS ----------------------------------------------------------------------

			replace  `eduyrs_at'=.						if `level'==79          		// FORMACION ART. ; POL, MIL
			replace  `eduyrs_at'=.						if `level'==81 					// OTROS 
		
		}
		
		if inlist(`year', 2012,2013) {
			
			* FORMACION DE PROFESORES (normal)----------------------------------------------
			replace  `eduyrs_at'=min(`grade'+12,16)		if (`level' ==28) & !mi(`grade') 	 
			replace  `eduyrs_at'=13	 					if (`level' ==28) &  mi(`grade')	


			* UNIVERSITY EDUCATION----------------------------------------------------------
			replace  `eduyrs_at'=min(`grade'+12,17)		if (`level'==29 | `level' ==30) & !mi(`grade')   	 	// UNIVERSIDAD (Licenciatura) 
			replace  `eduyrs_at'=13						if (`level'==29 | `level' ==30) &  mi(`grade')

			replace  `eduyrs_at'=min(`grade'+17,18)		if (`level' ==31) & !mi(`grade')   	 	// UNIVERSIDAD (diplomado) 
			replace  `eduyrs_at'=18						if (`level' ==31) &  mi(`grade')

			replace  `eduyrs_at'=min(`grade'+17,19)		if (`level' ==32) & !mi(`grade')   	 	// UNIVERSIDAD (maestria) 
			replace  `eduyrs_at'=18						if (`level' ==32) &  mi(`grade')

			replace  `eduyrs_at'=min(`grade'+19,21)		if (`level' ==33) & !mi(`grade')   	 	// UNIVERSIDAD (doctorado) 
			replace  `eduyrs_at'=20						if (`level' ==33) &  mi(`grade')

			replace  `eduyrs_at'=min(`grade'+12,16)		if (`level' ==34) & !mi(`grade')   	 	// UNIVERSIDAD (tecnico) 
			replace  `eduyrs_at'=13						if (`level' ==34) &  mi(`grade')

			* FORMACION TECNICA ----------------------------------------------------------
			replace  `eduyrs_at'=min(`grade'+preved,16)	if (`level' ==35) & !mi(`grade')   	 // tecnico instituto 
			replace  `eduyrs_at'=13						if (`level' ==35) &  mi(`grade')

		   *replace  `eduyrs'=min(`grade'+preved,16)	if (`level' ==80) & !mi(`grade')   	 // ETA             //No tiene datos 2012 - 2013
		   *replace  `eduyrs'=preved					if (`level' ==80) &  mi(`grade')        //No tiene datos 2012 - 2013

			* OTROS ----------------------------------------------------------------------

			replace  `eduyrs_at'=.						if `level'==36          		// FORMACION ART. ; POL, MIL
			replace  `eduyrs_at'=.						if `level'==37 					// OTROS 
		
		}
		
		if inlist(`year', 2011) {
			
			* FORMACION DE PROFESORES (normal)----------------------------------------------
			replace  `eduyrs_at'=min(`grade'+12,16)		if (`level' ==25) & !mi(`grade') 	 
			replace  `eduyrs_at'=13	 					if (`level' ==25) &  mi(`grade')	


			* UNIVERSITY EDUCATION----------------------------------------------------------
			replace  `eduyrs_at'=min(`grade'+12,17)		if (`level'==26 | `level' ==27) & !mi(`grade')   	 	// UNIVERSIDAD (Licenciatura) 
			replace  `eduyrs_at'=13						if (`level'==26 | `level' ==27) &  mi(`grade')

			replace  `eduyrs_at'=min(`grade'+17,18)		if (`level' ==28) & !mi(`grade')   	 	// UNIVERSIDAD (diplomado) 
			replace  `eduyrs_at'=18						if (`level' ==28) &  mi(`grade')

			replace  `eduyrs_at'=min(`grade'+17,19)		if (`level' ==29) & !mi(`grade')   	 	// UNIVERSIDAD (maestria) 
			replace  `eduyrs_at'=18						if (`level' ==29) &  mi(`grade')

			replace  `eduyrs_at'=min(`grade'+19,21)		if (`level' ==30) & !mi(`grade')   	 	// UNIVERSIDAD (doctorado) 
			replace  `eduyrs_at'=20						if (`level' ==30) &  mi(`grade')

			replace  `eduyrs_at'=min(`grade'+12,16)		if (`level' ==31) & !mi(`grade')   	 	// UNIVERSIDAD (tecnico) 
			replace  `eduyrs_at'=13						if (`level' ==31) &  mi(`grade')

			* FORMACION TECNICA ----------------------------------------------------------
			replace  `eduyrs_at'=min(`grade'+preved,16)	if (`level' ==32) & !mi(`grade')   	 // tecnico instituto 
			replace  `eduyrs_at'=13						if (`level' ==32) &  mi(`grade')

		   *replace  `eduyrs'=min(`grade'+preved,16)	if (`level' ==80) & !mi(`grade')   	 // ETA             //No tiene datos 2011
		   *replace  `eduyrs'=preved					if (`level' ==80) &  mi(`grade')        //No tiene datos 2011

			* OTROS ----------------------------------------------------------------------

			replace  `eduyrs_at'=.						if `level'==33          		// FORMACION ART. ; POL, MIL
			replace  `eduyrs_at'=.						if `level'==34 					// OTROS 
			
		}
		
		
		
		
		
		if "`if'" != " "{
		
			tempvar flag 
			gen `flag' =  1  `if'
			replace `eduyrs_at' = .  if `flag' !=1
		}
		else {
		}	 	 
	
		*-----------------------
		return local level `level'
		*-----------------------
	
	}
	
}	

	
	
	
end			