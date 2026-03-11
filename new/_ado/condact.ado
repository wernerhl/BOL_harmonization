
*******************************************************************************
* =================  COMPUTES ACTIVITY CONDITION VARIABLES ===================*
*******************************************************************************
****																	   ****
***			   ~~~~~~~~~~~~~~~  	CONDACT	   ~~~~~~~~~~~~~~~~				***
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
							
capture program drop condact							
program define condact  
qui{
		// sintax of vars  days months years year_survey
	syntax , workage(integer) [maxage(integer 999)] [cutworkage] 
							
	*==========================================================================
	
	cap drop workage
	gen workage = `workage'
	
	** EMPLOYED  ------------------------------------------------------------------

	*  MAIN OCUPATION (dummy 1 if employed )
	cap drop emppri 
	gen 		emppri = 0
	replace 	emppri = 1 	if worked_7a == 1
	replace 	emppri = 1 	if worked_7a == 0 & worked_7b==1
	replace 	emppri = 1 	if worked_7a == 0 & worked_7b==0 & abscent == 1  


	*  SECONDARY OCUPATION (dummy 1 if employed )
	cap drop empsec



	** UNEMPLOYED ------------------------------------------------------------------

	* DEFINIITION 1  (reference 1 week)
	cap drop unemp 
	gen 		unemp = 0
	replace 	unemp = 1 if emppri == 0 & search == 1
	replace 	unemp = 1 if emppri == 0 & (search == 0 & foundjob==1)

	* DEFINIITION 2  (reference 4 week)
	cap drop unemp2 
	gen 		unemp2 = 0
	replace 	unemp2 = 1 if emppri == 0 & search==0 & foundjob == 1

	* DEFINIITION 3  (waiting)
	cap drop unemp3 
	gen 		unemp3 = 0
	replace 	unemp3 = 1 if emppri == 0 & search==0 & foundjob == 1 
	replace 	unemp3 = 1 if emppri == 0 & search==0 &  waiting == 1

	** UNEMPLOYMENT CATEGORIES -----------------------------------------------------

	* outgoing (cesante) lost previous job
	cap drop outgoing
	gen 		outgoing = 0
	replace 	outgoing = 1  if  unemp ==1 & wkbefore == 1
	replace 	outgoing = 1  if  unemp ==1 & mi(wkbefore) & foundjob==1 & wkbefore2 == 1


	* incoming (aspirante) looks for his first job
	cap drop incoming 
	gen 		 incoming = 0
	replace 	 incoming = 1 if unemp == 1 & wkbefore == 0
	replace 	 incoming = 1  if  unemp==1 & mi(wkbefore) & foundjob==1 & wkbefore2 == 0

	** ACTIVE LABOR FORCE ----------------------------------------------------------

	cap drop active 
	gen active = 0 
	replace active = 1 if emppri == 1 | unemp == 1
	replace active = . if age < svyage

	** IN-ACTIVE LABOR FORCE ----------------------------------------------------------

	** ALL
	cap drop inactive 
	gen inactive = 0 
	replace inactive = (active==0) & !mi(active)
		
	** TEMPORAL
	cap drop inactive_t
	gen inactive_t = (inactive == 1 & (wkbefore == 1  | wkbefore2 == 1) )  if !mi(inactive)
		
	** PERMANENT
	cap drop inactive_p
	gen inactive_p = (inactive == 1 & (wkbefore == 0  | wkbefore2 == 0) ) if !mi(inactive)
		
	** ACTIVITY STATUS -------------------------------------------------------------
		
	cap drop actstatus
	gen actstatus = .
	replace  actstatus = 1 if	emppri == 1
	replace  actstatus = 2 if	emppri == 0 & outgoing == 1
	replace  actstatus = 3 if	emppri == 0 & incoming == 1
	replace  actstatus = 4 if	emppri == 0 & inactive_t == 1
	replace  actstatus = 5 if	emppri == 0 & inactive_p == 1
	
	*---------------------------------------------------------------------*
	* 	CONTROLS FOR QUESTIONATY CONSISTENSY
	*---------------------------------------------------------------------*
		
	local condact emppri unemp unemp2 unemp3 outgoing incoming active inactive ///
	inactive_p inactive_t actstatus
		
	foreach x in `condact' {
		replace `x' = . if age < svyage
	}						
	
	*---------------------------------------------------------------------*
	* 	CONSTRAINT VARS TO LEGAL WORKING AGE 
	*---------------------------------------------------------------------*
	if "`cutworkage'" == "cutworkage" {
		local condact emppri unemp unemp2 unemp3 outgoing incoming active inactive ///
		inactive_p inactive_t actstatus
		
		foreach x in `condact' {
			replace `x' = . if age < `workage'
		}						
	}		
	
	*---------------------------------------------------------------------*
	* 	CONSTRAINT VARIABLES TO DECALRED AGE UPPER BOUND 
	*---------------------------------------------------------------------*
	if "`maxage'" != " " {
		local condact emppri unemp unemp2 unemp3 outgoing incoming active inactive ///
		inactive_p inactive_t actstatus
		
		foreach x in `condact' {
			replace `x' = . if age > `maxage'
		}						
	}
}	
end