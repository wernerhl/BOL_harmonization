*******************************************************************************
* =================  COMPUTES ACTIVITY CONDITION VARIABLES ===================*
*******************************************************************************
****																	   ****
***			   ~~~~~~~~~~~~~~~  	ISCO	   ~~~~~~~~~~~~~~~~				***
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

														
							
cap program drop isco							
program define isco 
qui{
		
	syntax [if], codvar(string) iso(string) version(string) [digits(integer 2)]
	
	noi: di "Computing ocupation clasiffier variables using" _skip(1) as result "`codvar'"
	 capture confirm numeric variable `codvar'
     if !_rc {
	 tostring `codvar' , force replace
     noi: display as result "`codvar'" _skip(1) as text "was coarced into" as result " string"                   
     }
     
	
	if "`iso'" == "BOL" {
	noi: di as text "Computing variable in reference to:" _skip(1) as result "COB" 
	
		if "`digits'" == "2"{
		
		* 5 DIGITS CAEB (4 DIGITS ISIC EQUIVALENCE) ===========================
		cap drop cob4
		gen cob4 = `codvar'
		
		* TWO DIGITS CAEB =====================================================
		cap drop cob2
		gen cob2 = substr(cob4,1,2)
				
		* SECTOR OF ACTIVITY ==================================================
		
	    capture drop ocup 
		gen byte ocup = real(substr(cob4,1,1))
		
				 
		 *======================================================================
		if "`if'" != " "{
			noi: di "reemplazo valores `if'"
			
			tempvar flag 
			gen `flag' =  0  `if'
			recode `flag'  .=1
			
			replace cob4  = " " if `flag' == 1 
			replace cob2  = " " if `flag' == 1
			replace ocup  = .   if `flag' == 1
		  }		
 	   }
	
	}
	
}	
end 