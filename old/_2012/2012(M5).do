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
**		DATASET	 :  INE's 2012' downloaded data set 						  **
**																			  **	
**								--------> SECTION: Expenditure		 		  **	
** 		COUNTRY  :  BOLIVIA												  	  **
**		YEAR	 :  2012													  **
**		-----------------------------------------------------------------	  **																				  
**		Coding team:					 									  **				
**		-----------------------------------------------------------------	  ** 	
**		(IN)  DATA FILE : 													  **	
**		(OUT) DATA FILE : EH2012(M5).dta									  **	
**		-----------------------------------------------------------------     **
**		COMMENTS		 :	guillermo.prado@ucb.edu.bo					      **
**																			  **		   
**																			  **		   
**									>> versioning status: BETA 8	(B01)	  **	  	   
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
	global in 		"$path\_data(raw)\2012\"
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
use "$in/eh2012(per).dta", clear
*---------------------------------					 
rename folio _idcheck 	
rename nro 	 idper				 
*---------------------------------




note: this variable is temporal, final variable will be merged from Module 0
* DECLARED AGE IN YEARS 
cap drop age 
gen age = s1_04 if s1_04<100 



*=============================================================================*
*				(1)				HEALTH CARE  
*=============================================================================*


** HELTH CARE AFFILIATION 
cap drop hcare* 
gen hcare = (s3_24a!=7) if !mi(s3_24a)



** HEALT CARE PROVIDER --------------------------------------------------------
note: Afiliación a un proveedor de seguro de salud (publico o privado)

cap drop aux*
gen aux1 = s3_24a 
gen aux2 = s3_24b 

foreach x of varlist aux1 aux2 {
	recode `x'  ///
					1 = 1 2 ///  SUS/Serv Integral de Salud/SUMI/SSPAM
					2 = 3 ///  Cajas de Salud
					2 = 4 ///  Seguros municipales/departamentales
					2 = 5 ///  Seguros Privados
					2 = 6 ///  Otro 
					* =.  // ninguno 
}

forval i = 1/6 {
egen hcare`i' = anymatch(aux1 aux2), v(`i')
replace  hcare`i' =. if hcare !=1 
}




*----------------
local p1 hcare hcare1-hcare5
*----------------

*=============================================================================*
*				(2)				FECUNDITY   
*=============================================================================*
note: questionary applied only to 13years or older 

** EVER or Currently PREGNAT
cap drop pregnat 
gen pregnat = s3_13a if age >=13
recode pregnat  ///
						1 = 1 ///  si, actualmente embarazada
						2 = 2 ///  si, estuvo embarazada
						3 = 3 *=. //   Nunca estuvo embarazada	

						
** NUMBER OF PREGNANCIES 
cap drop pregnat_num
gen pregnat_num = s3_13b if pregnat == 1 | pregnat == 2

					
** BORN ALIVE CHILDREN 
cap drop bornalive 
gen bornalive  =  s3_14 if pregnat == 1 | pregnat == 2

 
** TODAY ALIVE CHILDREN
cap drop childalive 
gen childalive = .  if (s4_12<=bornalive) & (pregnat == 1 | pregnat == 2)	/// La EH2012 no cuenta con el dato


** AGE OF LAST BORN ALIVE CHILD 
cap drop day
cap drop fdate
cap drop lastbirth_age 
* computes age at aproximate day of interview 
gen day = 1 // synth day
gen fdate = mdy(s3_15a,day,s3_15b )
format fdate %td

cap drop aux*
personage fdate, currdate(mdy(11,30,2012)) gen(aux1 aux2) 

* final age in MONTHS  (asumes 30days months)
gen lastbirth_age =  floor( (aux1*12) + aux2/30)
 

*------------------
local p2 pregnat pregnat_num bornalive childalive lastbirth_age
*------------------



*=============================================================================*
* dropping non harmonized variables 
keep `p1' /// healthcare
	 `p2' _idcheck idper //  fecundity
	
	
*=============================================================================*	


*----------------------
compress 
save "$temp/2012(M5).dta", replace
*----------------------


















