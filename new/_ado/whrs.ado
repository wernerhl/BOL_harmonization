*******************************************************************************
* =================  COMPUTES ACTIVITY CONDITION VARIABLES ===================*
*******************************************************************************
****																	   ****
***			   ~~~~~~~~~~~~~~~  	WHRS	   ~~~~~~~~~~~~~~~~				***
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
							
cap program drop whrs							
program define whrs   
qui{
		
	syntax , [nonzero] 
	
	*--------------------------------------------------------------------
	* checks consistensy data
	 for varlist days1 days2: recode X *=. if X>7
	 for varlist hours1 hours2: recode X *=. if X>24
	*--------------------------------------------------------------------
	

	* ACTIVIDAD PRIMARIA 
	 cap drop phrs 
	 gen phrs= days1 * hours1
	 
	* ACTIVIDAD SECUNDARIA
	cap drop shrs 
	 gen shrs= days2 * hours2
	 
	 *-------------------------------------------------------------------
	 * coareces into missing values zero values 
	 if "`nonzero'" == "`nonzero'"{
		 replace phrs = . if phrs==0
		 replace shrs = . if shrs==0
	 }
	 	 
	 *-------------------------------------------------------------------
	 
	* TOTAL DE HORAS 
	 cap drop tothrs
	 egen tothrs = rowtotal(phrs shrs), m
	 replace tothrs = . if mi(phrs)

	
}	
end 