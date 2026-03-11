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
**		(OUT) DATA FILE : EH2016(M3b).dta									  **	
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
	global in 		"$path\_data(raw)\2016\"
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
use "$in/eh2016(per).dta", clear
*---------------------------------					 
ren folio _idcheck 				
ren nro   idper	 				 
*---------------------------------




note: this variable is temporal, final variable will be merged from Module 0
* DECLARED AGE IN YEARS 
cap drop age 
gen age = s02a_03 if s02a_03<100 

local year = 2016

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
			 gen 	tc=	6.9600 		if `year'==2016 
							
			*** EXCHANGE RATE 2 (Euro)
			 capture drop tc2
			 gen 	tc2= 7.1872 	if `year'==2016

			*** EXCHANGE RATE 3 (Pesos argentinos)
			 capture drop tc3
			 gen 	tc3= 0.4307     if `year'==2016
			 
			*** EXCHANGE RATE 4 (Reales)
			 capture drop tc4
			 gen	tc4= 2.1118 	if `year'==2016
					 
			*** EXCHANGE RATE 5 (Pesos Chilenos)
			 capture drop tc5
			 gen 	tc5= 0.0103 	if `year'==2016
			 
			*** EXCHANGE RATE 6 (soles)
			 capture drop tc6 
			 gen 	tc6= 2.0431 	if `year'==2016
			 
			 *** EXCHANGE RATE 7 (bolívares)
			 capture drop tc7
			 gen 	tc7= 1.08889 	if `year'==2016 						
			 
			*** EXCHANGE RATE 8 (libras)
			 capture drop tc8
			 gen 	tc8= 8.3919	 	if `year'==2016
			 
			 *** EXHANGE RATE 9 (Pesos Cubanos)
			 capture drop tc9
			 gen 	tc9= 6.9100 	if `year'==2016 
			 
			 
			 
*-----------------------------------------------------------------------------*
						* PREPARING INPUTS *
*-----------------------------------------------------------------------------*

* (A) RENTAS   (mensuales)
cap drop A_*
rename (s07a_01a s07a_01b s07a_01c s07a_01d s07a_01e0 ) A_#, addnumber 

* (B) RENTAS - PROPIEDADES (mensuales)
cap drop B_*
rename (s07a_02a s07a_02b s07a_02c) B_#, addnumber 

* (C) RENTAS DE CAPITAL (anuales)
cap drop C_*
rename (s07a_03a s07a_03b s07a_03c) C_#, addnumber 

* (D) INGRESOS EXTRAORDINARIOS (anuales)
cap drop D_*
rename (s07a_04a s07a_04b s07a_04c) D_#, addnumber 

* (E) TRANSFERENCIAS 
note: "otros bonos sociales" son excluidos por incosistencia en medición

cap drop E_*
rename (s07b_05aa s07b_05ba) E_#, addnumber   // montos
rename (s07b_05ab s07b_05bb) Ef_#, addnumber  // frecuencias

ds E_*
local x = wordcount("`r(varlist)'")

forval i = 1/`x'{
	freqme E_`i', fvar(Ef_`i') monthly 
	replace E_`i' = freqed 
}


* (F) REMESAS (anuales)
cap drop F_*
rename (s07c_08a s07c_10) F_#, addnumber  // Montos

*----------------------------------------
* Metalico 

cap drop Ff_1 // frecuencia remesas
gen Ff_1 = s07c_07

cap drop Ftc_1 // tc remesas
gen Ftc_1 = s07c_08b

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
ds C_* D_*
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
egen ysstot=rowtotal(A_1 A_2 A_3 A_4), m


**  INCOME FROM PROPERTY 
capture drop yprotot
egen yprotot=rowtotal(B_1 B_2 B_3 C_1 C_2 C_3), m


**  INTRA-HOUSEHOLD TRANSFERS 
capture drop ytrh_*
gen  ytrh_1 = E_1     				 // asistencia familiar
egen ytrh_2 = rowtotal(E_2),m    // dinero y alimentos de regalo (dentro del país)
egen ytrh_3 = rowtotal(F_1 F_2),m 	 // remesas en metalico y especie 
* total intra-household
capture drop ytrhtot
egen ytrhtot=rowtotal(ytrh_1 ytrh_2 ytrh_3),m


** GOVERMENT TRANSFERS 
capture drop ytrgtot
egen ytrgtot=rowtotal(A_5),m // only renta dignidad


** OTHER NON LABOR INCOME 
capture drop yothtot
egen yothtot=rsum(D_1 D_2 D_3)  // UDAPE no lo usa 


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
save "$temp/2016(M3b).dta", replace
*----------------------



