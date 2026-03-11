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
**		DATASET	 :  INE's 2018' downloaded data set 						  **
**																			  **	
**								--------> SECTION: Expenditure		 		  **	
** 		COUNTRY  :  BOLIVIA												  	  **
**		YEAR	 :  2018													  **
**		-----------------------------------------------------------------	  **																				  
**		Coding team:					 									  **				
**		-----------------------------------------------------------------	  ** 	
**		(IN)  DATA FILE : 													  **	
**		(OUT) DATA FILE : EH2018(M2).dta									  **	
**		-----------------------------------------------------------------     **
**		COMMENTS		 :	guillermo.prado@ucb.edu.bo					      **
**																			  **		   
**																			  **		   
**									>> versioning status: BETA 2	(B01)	  **	  	   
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
	// Guillermo Prado -> 1
	// Pavel Ojeda     -> 2
	
	* MAIN PATH
	if `user' == 1 { // user
	global path  "D:\ARU\_Harmon(bol)"
	}
	if `user' == 2 { // user
	global path  "D:\_DATA\!harmonized\_BOL\_EH"
	}
	* SUBFOLDERS						
	global in 		"$path\_data(raw)\2018\"
	global out 		"$path\_out\"
	global log 		"$path\_log\"
	global temp 	"$path\_temp\"	
  }			
}			



			 
						 
 			
				
				***********************************************
				***********************************************
				***********************************************
				***********************************************
					 *===== MAIN CODE STARTS HERE =====* 
					 

*---------------------------------
use "$in/eh2018(per).dta", clear
*---------------------------------					 
rename folio _idcheck 	
rename nro 	 idper
*---------------------------------
note: this variable is temporal, final variable will be merged from Module 0
* DECLARED AGE IN YEARS 
cap drop age 
gen age = s02a_03 if s02a_03<100 
*---------------------------------




*=============================================================================*
* 				(1)   LITERACY AND ATTENDANCE/ENROLLMENT    
*=============================================================================*	


*-- EDUCATION MODULE APLICATION AGE (country especfific: check questionaty)
cap drop ed_mod_age
gen ed_mod_age = 4 


*-- LITERACY reads and writes (Dummy for litarate individuals )
cap drop literacy 
gen literacy = (s05a_01==1) if !mi(s05a_01)


*-- BASIC QUANTITATIVE LITERACY (Dummy for those who can perform basic aritmethic ops)
cap drop math0
gen math0 = (s05a_01a == 1) if !mi(s05a_01a)


*-- ENROLLED (dummy if individual is/was errolled to any educational program in survey year)
cap drop enroll
gen enroll = (s05a_05 == 1 ) if !mi(s05a_05) & (age>=ed_mod_age)


*-- ATTEND: Assitance  (dummy if the student have assited to the enrolled program)
cap drop attend 
gen attend = (s05b_10 == 1)  if !mi(s05b_10) & enroll == 1 & (age>=ed_mod_age)


*-- WHY NOT CURRENTLY ATTENDING (availability is country especific)
cap drop whyout
gen whyout = s05b_11 if enroll == 1

recode whyout ///		  
				  1 2 = 1 /// Vacacion/gradelmino estudios
					5 = 2 /// falto de dinero
					3 = 3 /// enfermedad/accidente/discapacidad
					6 = 4 /// establecimiento distante
				 4 10 = 5 /// labores de casa / cuidado de ninhos / embarazo
				11 12 = 6 /// por trabajo  
		  7 8 9 13 14 = 8  *=. //  Otro

*in eh2018 there are two questions about whyout, when in the second question
*the answer is vacation/finished studies, the whyout main question is overrided 
*and recoded to "1"

replace whyout = 1 if s05b_11a == 1 & enroll == 1 & (age>=ed_mod_age)
		  
		  
*-- AT SCHOOL (dummy if individaul its enrolled and attends ) 
cap drop atschool 
gen atschool = (enroll==1 & attend==1) if !mi(enroll) & (age>=ed_mod_age)

*if the student is on vaction or has finished his studies atscholl == 1
replace atschool = 1 if whyout == 1 & enroll == 1


*-- SCHOOL TYPE
cap drop school
gen school = s05a_09 if atschool==1

recode school  ///
					1 = 1 /// Fiscal/publico/convenio  (public)
					2 = 2 // partivular/privado (private)

	
*---------------------	
local p1  ed_mod_age literacy math0 enroll attend whyout atschool school	
*---------------------

					
*=============================================================================*
* 					(2)   EDUCATIONAL ATTAINMENT 
*=============================================================================*	

note: The construction of these variables is country specific.
note: Follows WB main suggestions 			

* CREATES "preved" (previous number schooling years prior to higest ed level attained)
*-----------------------------------------------------------------
eduvars if age>ed_mod_age, preved level(s05a_03a) grade(s05a_03c) year(2018)
*-----------------------------------------------------------------
				 
*------------------------------------------------------------------------------*	
*------------------------==== SCHOOLING YEARS =======--------------------------*
*------------------------------------------------------------------------------*

* CREATES "eduyrs" (number of schooling years)
*-----------------------------------------------------------------
eduvars if age>ed_mod_age, eduyrs level(s05a_02a) grade(s05a_02c) year(2018)
*-----------------------------------------------------------------
local level = r(level)
		 
				 
				 
/* aestudio has serious problemas with posgraduate education */				 
/* 
	udape le da +1 de años de educ a "otro's"
  udape computa mal los años para epa (VALEN POR 3 NO POR 2)
  PARA ESA PARTE DE 6 ANHOS, CUANDO SE HAN CUMPLIDO 8 EPA				 
bro grade level aestudio edyears if aestudio ==. & edyears !=.

		UDAPE +5 PARA NORMALISTAS 
				 
*/				 
				 

*------------------------------------------------------------------------------*
				 
cap drop educat
gen educat = .

replace  educat=0  if (eduyrs==0 & `level'==11) 					// NINGUNA
replace  educat=1  if (eduyrs==0 & `level'==12)						// Programa alfabetizacion
replace  educat=2  if (eduyrs==0 & `level'==13)						// Prescolar
replace  educat=3  if (eduyrs>=1 & eduyrs<6)						// PRIMARIA INCOMPLETA
replace  educat=4  if (eduyrs==6)									// PRIMARIA COMPLETA
replace  educat=5  if (eduyrs>=7 & eduyrs<12) 						// SECUNDARIA INCOMPLETA
replace  educat=6  if (eduyrs==12) 									// SECUNDARIA COMPLETA
replace  educat=7  if (`level' ==71)						    	// NORMALISTA
replace  educat=8  if (`level' ==76 | `level' ==77  | `level' ==80)	// TECNICA (universitaria, instituto, ETA)
replace  educat=9  if (`level' ==72 )					   			// UNIVERSITARIA (pregrado)
replace  educat=10 if (`level' ==73 | `level' ==74  | `level' ==75)	// POSTGRADO
replace  educat=11 if (`level' ==78 | `level' ==79)					// Mil/Pol/Fomacion artistica 
/// replace  educat=12 if (`level' ==81)				        		// OTRO

/// EH2018 doesn't have the option 'others'
				 
				 
				 
*------------------------------------------------------------------------------*				 
cap drop educat_ISCED
gen educat_ISCED = .

replace  educat_ISCED=0  if (eduyrs==0  & `level'==13) 				// Early childhood education
replace  educat_ISCED=1  if (eduyrs>=1  & eduyrs<=6)				// primary education
replace  educat_ISCED=2  if (eduyrs>=7  & eduyrs<=8)				// lower secondary
replace  educat_ISCED=3  if (eduyrs>=9  & eduyrs<12) 				// upper secondary
replace  educat_ISCED=5  if  educat == 8			 				// shortcycle tertiary (VET)
replace  educat_ISCED=6  if  educat == 7 | educat==9 | `level'==73 	// Bachelors 
replace  educat_ISCED=7  if  `level' == 74							// Master
replace  educat_ISCED=8  if  `level' == 75							// phd
		 
				 
*------------------------------------------------------------------------------*	
*------------------------==== ENROLLED  LEVEL =======--------------------------*
*------------------------------------------------------------------------------*


* only for 21years or younger
*---------------------------------------------------------------------
eduvars if age<21, eduyrs_at level(s05a_06a) grade(s05a_06c) year(2018)
*---------------------------------------------------------------------
local level = r(level)   //  CREATES "eduyears_at"


*------------------------------------------------------------------------------*
cap drop educat_at
gen educat_at = .

replace  educat_at=0  if `level' == 13 			// Early childhood education
replace  educat_at=1  if `level' == 41          // primary education
replace  educat_at=2  if `level' == 42   		//  secondary

		 


*-------------------------------		 
local p2 preved eduyrs 	educat educat_ISCED eduyrs_at educat_at
*-------------------------------		 
		 
		 
*=============================================================================*
* dropping non harmonized variables 
keep `p1' /// literacy and enrollment/assitance 
	 `p2' _idcheck idper //  educational attainment 
	 

*=============================================================================*		
				   
 
*------------------------------------
compress 
save "$temp/2018(M2).dta", replace 
*------------------------------------		 
		 
		 
				 