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
**		DATASET	 :  INE's 2015' downloaded data set 						  **
**																			  **	
**								--------> SECTION: Expenditure		 		  **	
** 		COUNTRY  :  BOLIVIA												  	  **
**		YEAR	 :  2015													  **
**		-----------------------------------------------------------------	  **																				  
**		Coding team:					 									  **				
**		-----------------------------------------------------------------	  ** 	
**		(IN)  DATA FILE : 													  **	
**		(OUT) DATA FILE : EH2015(M4).dta									  **	
**		-----------------------------------------------------------------     **
**		COMMENTS		 :	guillermo.prado@ucb.edu.bo					      **
**																			  **		   
**																			  **		   
**									>> versioning status: BETA 5	(B01)	  **	  	   
***																			 ***		   
*==============================================================================*
*==============================================================================*		   
			
			
							
							
							
*------------------------------------------------------------------------------*							
*                    		 WORKING DIRECTORIES												
* ---------------------------------------------------------------------------- *	
		

if "$master" != "on"     {
	
	if missing("`on'") {
	
 	local user = 2
	// users:
	// Guillermo Prado -> 1
	// Pavel Ojeda     -> 2
	
	* MAIN PATH
	if `user' == 1 { // user
	global path  "D:\ARU\_Harmon(bol)"
	global data  " "
	}
	if `user' == 2 { // user
	global path  "D:\_DATA\Bolivia\!Harmonized\_HouseholdSurvey"
	global data  "D:\_DATA\Bolivia\!Harmonized\_data(raw)"
	}
	* SUBFOLDERS						
	global in 		"${data}\2015\"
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
use "$in/eh2015(per).dta", clear
*---------------------------------					 
ren folio _idcheck 				
ren nro   idper	 				 
*---------------------------------

note: this variable is temporal, final variable will be merged from Module 0
* DECLARED AGE IN YEARS 
cap drop age 
gen age = s2a_03 if s2a_03<100 




*==============================================================================*
		*  (1)  CASH TRANSFERS PROGRAMS * (Mensualizado)  - country specific 
*==============================================================================*


** (1) RENTA DIGNIDAD --------------------------------------------------------------

* DUMMY 
cap drop rdig 
gen rdig = (s7a_1ea==1) if !mi(s7a_1ea)

* CASH transfer (Bs.)
cap drop rdig_y 
gen rdig_y = s7a_1eb if rdig == 1 



** (2) BJP -------------------------------------------------------------------------
*  Bono Juancito Pinto 

* DUMMY 
cap drop bjp 
gen bjp = (s5a_8==1) if !mi(s5a_8)

* CASH transfer (Bs.) -mensualizado-
cap drop bjp_y 
gen bjp_y = 200/12 if bjp == 1  


** (3) BJA -------------------------------------------------------------------------
* En la EH2015 no se cuenta con datos desagregados de el BJA

* == componente (A): prenatal y parto
*....................................

cap drop bja_a*
* DUMMY (prenatal)
gen bja_a1 = .

* DUMMY (parto )
gen bja_a2 = .  

* DUMMY (beneficiaria parto o prenatal)
gen bja_a = .

*.....................................

* CASH transfer (prenatal) -mensualizado-
note: el monto de la transferencia para 2019 es 50bs por control 

gen bja_a1_y = .

* CASH transfer (parto) -mensualizado-
note: el monto de la transferencia para 2019 es 120bs por el parto

gen bja_a2_y = .

* CASH transfer (total componente A) 

gen bja_a_y = .


* == componente (B): controles integrales posnatales
*....................................................

cap drop bja_b*

* DUMMY (controles integrales)
gen bja_b = .

* CASH transfer (controles integrales) -mensualizado-
note: el monto de la transferencia para 2019 es 125bs por control 

gen bja_b_y = .


* == TOTAL transferencias por BJA
*....................................................
gen bja_ytot = .
											

 											
																				
											
											
** (4) RENTA(s) POR DISCAPACIDAD ------------------------------------------------------
* asistencia a personas con discapacidad  (cegera, renta solidaria, renta discapacidad)
* En la EH2015 no se cuenta con esta variable							


* DUMMY 					
cap drop rdisc 
gen rdisc = . 					

* CASH transfer -mensualizado-					
note: Revisar montos tope de esta tranferencia !!!

cap drop rdisc_y 
gen rdisc_y = .
	

*---------------------------------					
local p1 rdig rdig_y bjp bjp_y bja_a bja_a1 bja_a2 bja_a_y bja_a1_y bja_a2_y ///
bja_ytot bja_b bja_b_y rdisc rdisc_y					
*---------------------------------					





*==============================================================================*
	* (2)  IN KIND TRANSFERS AND SUBSIDIES  (Mensualizado) -country specific
*==============================================================================*


** (1) DESAYUNO ESCOLAR --------------------------------------------------------

*DUMMY
cap drop desayuno 
gen desayuno = (s5a_7 == 1) if !mi(s5a_7)


** (2) SUBSIDIO UNIVERSAL PRENTAL ----------------------------------------------
cap drop sprenat* 

* DUMMY
gen sprenat = (s4b_16a == 1) if !mi(s4b_16a) 

* CASH EQUIVALENT OF in-kind transferencia
note: Desde el 2015 los paquetes alimentarios mensuales son equivalentes a 300Bs
note: aplica a partir del 5to mes de embarazo

gen sprenat_y = (s4b_16c*300)/12 if sprenat==1 & s4b_16c<=4				



*----------------------
local p2  desayuno sprenat sprenat_y
*----------------------


*==============================================================================*
				* (3)  OTHER RELEVANT TRANSFERS * (Mensualizado)
**=============================================================================*

** (1) Renta Jubilados ---------------------------------------------------------
cap drop rjub*

* INCOME -monthly-
gen rjub_y  = s7a_1a if s7a_1a<99995 
 
* DUMMY (recibe monto positivo)
gen rjub = (rjub_y>0) if !mi(rjub_y) 
 
 
** (2) Renta Benemeritos -------------------------------------------------------
cap drop rben*
 
* INCOME -monthly-
gen rben_y  = s7a_1b if s7a_1b<99995  
 
* DUMMY (recibe monto positivo)
gen rben = (rben_y>0) if !mi(rben_y) 


** (3) Renta de invalidez ----------------------------------------------------- 
cap drop rinv* 

* INCOME -monthly-
gen rinv_y  = s7a_1c if s7a_1c<99995 
 
* DUMMY (recibe monto positivo)
gen rinv = (rinv_y>0) if !mi(rinv_y) 
 
 
** (4) Asistencia Familiar -----------------------------------------------------
cap drop asisfam* 

* INCOME -monthly-
freqme s7b_5aa, fvar(s7b_5ab) monthly m mcut(99995) 
gen asisfam_y  = freqed 
 
* DUMMY (recibe monto positivo)
gen asisfam = (asisfam_y>0) if !mi(asisfam_y) 
 

*---------------------------------					
local p3 rjub rjub_y rben rben_y ///
rinv rinv_y asisfam asisfam_y
*---------------------------------		


 
*=============================================================================*
* dropping non harmonized variables 
keep `p1' /// Cash transfer programs
	 `p2' /// inkind transfers and subsidies 
	 `p3' _idcheck idper // other relevant transfers and rents   
	
*=============================================================================*	


*----------------------
compress 
save "$temp/2015(M4).dta", replace
*----------------------
		