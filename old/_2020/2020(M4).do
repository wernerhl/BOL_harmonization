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
**		DATASET	 :  INE's 2020' downloaded data set 						  **
**																			  **	
**								--------> SECTION: Expenditure		 		  **	
** 		COUNTRY  :  BOLIVIA												  	  **
**		YEAR	 :  2020													  **
**		-----------------------------------------------------------------	  **																				  
**		Coding team:					 									  **				
**		-----------------------------------------------------------------	  ** 	
**		(IN)  DATA FILE : 													  **	
**		(OUT) DATA FILE : EH2020(M4).dta									  **	
**		-----------------------------------------------------------------     **
**		COMMENTS		 :	guillermo.prado@ucb.edu.bo					      **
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
		
		
		local user = 1
		// users:
		// Guillermo Prado -> 1
		// Pavel Ojeda     -> 2
		
		* MAIN PATH
		if `user' == 1 { // user
		global path  "E:\ARU\_Harmon(bol)\%_working\_beta0"
		}
		if `user' == 2 { // user
		global path  "D:\_DATA\!harmonized\_BOL\_EH"
		}
		* SUBFOLDERS						
		global in 		"$path\_raw(dta)\"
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
use "$in/eh2020(per).dta", clear
*---------------------------------					 
ren folio _idcheck 				
ren nro   idper	 				 
*---------------------------------

note: this variable is temporal, final variable will be merged from Module 0
* DECLARED AGE IN YEARS 
cap drop age 
gen age = s01a_03 if s01a_03<100 




*==============================================================================*
		*  (1)  CASH TRANSFERS PROGRAMS * (Mensualizado)  - country specific 
*==============================================================================*


** (1) RENTA DIGNIDAD --------------------------------------------------------------

* DUMMY 
cap drop rdig 
gen rdig = (s05a_01e_1==1) if !mi(s05a_01e_1)

* CASH transfer (Bs.)
cap drop rdig_y 
gen rdig_y = s05a_01e_2 if rdig == 1 



** (2) BJP -------------------------------------------------------------------------
*  Bono Juancito Pinto 

* DUMMY 
cap drop bjp 
gen bjp = (s03b_06==1) if !mi(s03b_06)

* CASH transfer (Bs.) -mensualizado-
cap drop bjp_y 
gen bjp_y = 200/12 if bjp == 1  


** (3) BJA -------------------------------------------------------------------------

* == componente (A): prenatal y parto
*....................................

cap drop bja_a*
* DUMMY (prenatal)
gen bja_a1 = (s02b_12a1==1) if !mi(s02b_12a1)

* DUMMY (parto )
gen bja_a2 = (s02b_12b==1)  if !mi(s02b_12b)  

* DUMMY (beneficiaria parto o prenatal)
egen bja_a = anymatch(bja_a1 bja_a2) if !mi(bja_a1) | !mi(bja_a2) , v(1)

*.....................................

* CASH transfer (prenatal) -mensualizado-
note: el monto de la transferencia para 2019 es 50bs por control 

gen bja_a1_y = (s02b_12a2 * 50)/12  if bja_a1 ==1

* CASH transfer (parto) -mensualizado-
note: el monto de la transferencia para 2019 es 120bs por el parto

gen bja_a2_y = (120)/12  if bja_a2 ==1

* CASH transfer (total componente A) 

egen bja_a_y = rowtotal(bja_a1_y bja_a2_y),m



* == componente (B): controles integrales posnatales
*....................................................

cap drop bja_b*

* DUMMY (controles integrales)
gen bja_b = (s02c_16a==1) if !mi(s02c_16a)

* CASH transfer (controles integrales) -mensualizado-
note: el monto de la transferencia para 2019 es 125bs por control 

gen bja_b_y = (s02c_16b*125)/12 if bja_b==1


* == TOTAL transferencias por BJA
*....................................................
egen bja_ytot = rowtotal(bja_a_y bja_b_y),m 

												
** (4) RENTA(s) POR DISCAPACIDAD ------------------------------------------------------
* asistencia a personas con discapacidad  (cegera, renta solidaria, renta discapacidad)					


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
gen desayuno = .


** (2) SUBSIDIO UNIVERSAL PRENTAL ----------------------------------------------
cap drop sprenat* 

* DUMMY
gen sprenat = (s02b_14a == 1) if !mi(s02b_14a) 

* CASH EQUIVALENT OF in-kind transferencia
note: Desde el 2015 los paquetes alimentarios mensuales son equivalentes a 300Bs
note: aplica a partir del 5to mes de embarazo

gen sprenat_y = (s02b_14b*300)/12 if sprenat==1 & s02b_14b<=4				



*----------------------
local p2  desayuno sprenat sprenat_y
*----------------------


*==============================================================================*
				* (3)  OTHER RELEVANT TRANSFERS * (Mensualizado)
**=============================================================================*

** (1) Renta Jubilados ---------------------------------------------------------
cap drop rjub*

* INCOME -monthly-
gen rjub_y  = s05a_01a if s05a_01a<99995 
 
* DUMMY (recibe monto positivo)
gen rjub = (rjub_y>0) if !mi(rjub_y) 
 
 
** (2) Renta Benemeritos -------------------------------------------------------
cap drop rben*
 
* INCOME -monthly-
gen rben_y  = s05a_01b if s05a_01b<99995  
 
* DUMMY (recibe monto positivo)
gen rben = (rben_y>0) if !mi(rben_y) 


** (3) Renta de invalidez ----------------------------------------------------- 
cap drop rinv* 

* INCOME -monthly-
gen rinv_y  = s05a_01c if s05a_01c<99995 
 
* DUMMY (recibe monto positivo)
gen rinv = (rinv_y>0) if !mi(rinv_y) 
 
 
** (4) Asistencia Familiar -----------------------------------------------------
cap drop asisfam* 

* INCOME -monthly-
freqme s05b_05aa, fvar(s05b_05ab) monthly m mcut(99995) 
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
save "$temp/2020(M4).dta", replace
*----------------------
		