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
**		(OUT) DATA FILE : EH2020(M3b).dta									  **	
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

local year = 2020

*=============================================================================*
* 				  		NON LABOR INCOME    
*=============================================================================*	
* in monthly terms !
/*
EN ESTA PARTE SOLO CAMBIALE EL `year' == año que estes trabajando.
Luego cambiaremos esto por un ado... pero para avanzar, trabaja con esto porfavor

*/

			*** EXCHANGE RATE (Dolar)
			 capture drop tc
			 gen 		tc= .
			 replace 	tc=	6.86 	if `year'==2020 
							
			*** EXCHANGE RATE 2 (Euro)
			 capture drop tc2
			 gen 		tc2=.
			replace 	tc2= 7.22425 	if `year'==2020

			*** EXCHANGE RATE 3 (Pesos argentinos)
			 capture drop tc3
			 gen 		tc3=.
			 *replace tc3=X if `year'==1999  
			
			 replace 	tc3= 0.43199 	if `year'==2020
			 
			*** EXCHANGE RATE 4 (Reales)
			 capture drop tc4
			 gen 		tc4=.
			 *replace tc4=x if `year'==1999
			 replace 	tc4= 3.2718 	if `year'==2020
					 
			*** EXCHANGE RATE 5 (Pesos Chilenos)
			 capture drop tc5
			 gen 		tc5=.
			 *replace tc5=x  if `year'==1999
			 replace 	tc5= 0.01023 	if `year'==2020
			 
			*** EXCHANGE RATE 6 (soles)
			 capture drop tc6 
			 gen 		tc6=.
			 *replace tc6=x if `year'==1999
			 replace 	tc6= 2.04410 	if `year'==2020
			 *** EXCHANGE RATE 7 (bolívares)
			 capture drop tc7
			 gen 		tc7=.
			 replace 	tc7= 1.08889 	if `year'==2020 						
			 
			*** EXCHANGE RATE 8 (libras)
			 capture drop tc8
			 gen 		tc8=.
			 replace 	tc8= 10.97266 	if `year'==2020
			 
			 *** EXHANGE RATE 9 (Pesos Cubanos)
			 capture drop tc9
			 gen tc9=.
			 replace 	tc9= 6.9100 	if `year'==2020
*-----------------------------------------------------------------------------*
						* PREPARING INPUTS *
*-----------------------------------------------------------------------------*

* (A) RENTAS   (mensuales)
cap drop A_*
rename (s05a_01a-s05a_01d s05a_01e_2 ) A_#, addnumber 

* (B) RENTAS - PROPIEDADES (mensuales)
cap drop B_*
rename (s05a_02a-s05a_02c) B_#, addnumber 

* (C) RENTAS DE CAPITAL (anuales)
cap drop C_*
rename (s05a_03a-s05a_03c) C_#, addnumber 

* (D) INGRESOS EXTRAORDINARIOS (anuales)
cap drop D_*
rename (s05a_04a-s05a_04d) D_#, addnumber 

* (E) TRANSFERENCIAS 
note: "otros bonos sociales" son excluidos por incosistencia en medición

cap drop E_*
rename (s05b_05aa s05b_05ba s05b_05ca ) E_#, addnumber   // montos
rename (s05b_05ab s05b_05bb s05b_05cb ) Ef_#, addnumber  // frecuencias

ds E_*
local x = wordcount("`r(varlist)'")

forval i = 1/`x'{
	freqme E_`i', fvar(Ef_`i') monthly 
	replace E_`i' = freqed 
}


* (F) REMESAS (anuales)
cap drop F_*
rename (s05c_09a s05c_10) F_#, addnumber  // Montos

*----------------------------------------
* Metalico 

cap drop Ff_1 // frecuencia remesas
gen Ff_1 = s05c_08

cap drop Ftc_1 // tc remesas
gen Ftc_1 = s05c_09b

freqme F_1, fvar(Ff_1) monthly 
replace F_1 = freqed



replace F_1=F_1     if  Ftc_1==1
replace F_1=F_1*tc2 if  Ftc_1==2	//euros
replace F_1=F_1*tc  if  Ftc_1==3	//$us
replace F_1=F_1*tc3 if  Ftc_1==4	//pesos argentinos
replace F_1=F_1*tc4 if  Ftc_1==5	//reales
replace F_1=F_1*tc5 if  Ftc_1==6	//pesos chilenos
replace F_1=F_1*tc6 if  Ftc_1==7 	//soles
replace F_1=F_1*tc7 if  Ftc_1==7   //Bolívares


* (2) Missing values, monthly terms -------------------------------------------
*..............................................................................*


** to monthly terms
ds B_* C_* D_* F_2
foreach x in `r(varlist)' {
	replace `x' =  `x'/12
}


** checking outliers 
ds A_* B_* C_* D_* F_*
foreach x in `r(varlist)' {
	replace `x' = . if `x'> 99995
}



*-----------------------------------------------------------------------------*
							* COMPUTING VARIABLES *
*-----------------------------------------------------------------------------*


**  INCOME FROM SOCIAL SECURITY 
capture drop ysstot
egen ysstot=rowtotal(A_1-A_4), m


**  INCOME FROM PROPERTY 
capture drop yprotot
egen yprotot=rowtotal(B_1-B_3 C_1-C_3)


**  INTRA-HOUSEHOLD TRANSFERS 
capture drop ytrh_*
gen  ytrh_1 = E_1     				 // asistencia familiar
egen ytrh_2 = rowtotal(E_2 E_3),m    // dinero y alimentos de regalo (dentro del país)
egen ytrh_3 = rowtotal(F_1 F_2),m 	 // remesas en metalico y especie 
* total intra-household
capture drop ytrhtot
egen ytrhtot=rowtotal(ytrh_1 ytrh_2 ytrh_3),m


** GOVERMENT TRANSFERS 
capture drop ytrgtot
egen ytrgtot=rowtotal(A_5),m // only renta dignidad


** OTHER NON LABOR INCOME 
capture drop yothtot
egen yothtot=rsum(D_1-D_4)  // UDAPE no lo usa 


* TOTAL
capture drop ynonjb
egen ynonjb=rowtotal(yprotot ysstot ytrhtot ytrgtot), m


*-------------------------
local p1 ysstot yprotot ytrh_1-ytrh_3 ytrgtot ytrhtot yothtot ynonjb
*-------------------------
		 

 
*=============================================================================*
* dropping non harmonized variables 
keep `p1' _idcheck idper /// non labor income 
	
*=============================================================================*		
				   		

*----------------------
compress 
save "$temp/2020(M3b).dta", replace
*----------------------



