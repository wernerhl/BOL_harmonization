
*******************************************************************************
* =================  COMPUTES CONVERSION TIME FACTORS   ===================*
*******************************************************************************
****																	   ****
***			   ~~~~~~~~~~~~~~~  	FREQME	   ~~~~~~~~~~~~~~~~				***
**																			 **		
*																			  *	
*	DESCRIPTION: generates varaible converted to a selected variable 	      *	
*																			  *	
**						developed by: Pavel Ojeda							 **	
***						comments	: pavel.ojeda@outlook.com			   	***	
*****								    								  *****																		
*******************************************************************************
*******************************************************************************

* --------------- version log --------------- *
*~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~*
* VERSION Beta1 ,  corrections made:  NONE			  	
*~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~*


							*****************************
							*****************************
							*****************************
							/* MAIN SCRIPT STARTS HERE */


capture program drop freqme
program define freqme

 
	syntax varlist(max=1), fvar(varname) [wdays(varname)] [EXPenditure] [MONTHly] [YEARly] [WEEKly] [Missing] [mcut(integer 880000)]
	
qui {		
	*--------------------------------------------------------------------------*
	* variable existance flow and warning message check
	
	if "`fvar'"!="" {
        noi: display as text "Computing `Monthly' convertion factor for" _skip(2) ///
		in yellow "`varlist'" _skip(1) as text " using frequencies in " in yellow "`fvar'"
    }
	else {
		  noi: display in red "Please provide a variable containig reported frequencies"
	}	
	*--------------------------------------------------------------------------*
	* if missing option is ON coarces data up to given criterio into missing values
	* when threshold is not given asummes 888888 as a default criteria
	
	if "`missing'" == "missing" {
		noi: di as text "values bigger than: " as result "`mcut'," _skip(1) as text "were coarced into missing values"
		noi:replace `varlist' = . if  `varlist' > `mcut'
	}
	*--------------------------------------------------------------------------*
	
	
	if "`fvar'"!="" {
	
	tempvar freq
    gen `freq' =.
		
		if "`monthly'" == "monthly"{
	    			
			  if "`wdays'" == "" {
			  
			  			  
			  replace  `freq'=     5 *(52/12)    	if `fvar'==1 & !mi(`varlist') // daily
			  replace  `freq'=        (52/12)       if `fvar'==2 & !mi(`varlist') // weekly
			  replace  `freq'= (52/12)* (1/2)	 	if `fvar'==3 & !mi(`varlist') // quinquenial
			  replace  `freq'=            (1)       if `fvar'==4 & !mi(`varlist') // monthly
			  replace  `freq'=		    (1/2)	    if `fvar'==5 & !mi(`varlist') // bimestral
			  replace  `freq'=		    (1/3)       if `fvar'==6 & !mi(`varlist') // trimestral
			  replace  `freq'=		    (1/6)     	if `fvar'==7 & !mi(`varlist') // semestral
			  replace  `freq'=		   (1/12)     	if `fvar'==8 & !mi(`varlist') // yearly
			  
			  }
			  else {
			  replace `wdays' = . if `wdays'>7 
			 
			  replace  `freq'= `wdays'*(52/12)    	if `fvar'==1 & !mi(`varlist') // daily
			  replace  `freq'=         (52/12)      if `fvar'==2 & !mi(`varlist') // weekly
			  replace  `freq'= (52/12)* (1/2)	 	if `fvar'==3 & !mi(`varlist') // quinquenial
			  replace  `freq'=            (1)       if `fvar'==4 & !mi(`varlist') // monthly
			  replace  `freq'=		    (1/2)	    if `fvar'==5 & !mi(`varlist') // bimestral
			  replace  `freq'=		    (1/3)       if `fvar'==6 & !mi(`varlist') // trimestral
			  replace  `freq'=		    (1/6)     	if `fvar'==7 & !mi(`varlist') // semestral
			  replace  `freq'=		   (1/12)     	if `fvar'==8 & !mi(`varlist') // yearly
			  }
			  *---------------------------------
			  capture drop freqed	  
			  gen freqed = `freq' * `varlist'
			  noi display as text "Monthly income/ependiture stored in variable:" as result "freqed"
			  *---------------------------------	
        
		  }
		  
	    if "`yearly'" == "yearly"{
	    		
				 if "`expenditure'" == "expenditure"{
				noi: di "llego aquii 1"					
					  replace  `freq'=     	   	 30      if `fvar'==1 & !mi(`varlist') // daily
					  replace  `freq'=        (30/2)     if `fvar'==2 & !mi(`varlist') // every other day
					  replace  `freq'=     (52/12)*2	 if `fvar'==3 & !mi(`varlist') // twice a week
					  replace  `freq'=       (52/12)     if `fvar'==4 & !mi(`varlist') // weekly
					  replace  `freq'=      (52/12)/2    if `fvar'==5 & !mi(`varlist') // quinquenial
					  replace  `freq'=	    	 1		 if `fvar'==6 & !mi(`varlist') // monthly
					  replace  `freq'=		     1/3     if `fvar'==7 & !mi(`varlist') // trimestral
					  replace  `freq'=		     1/6     if `fvar'==8 & !mi(`varlist') // semestral
					  replace  `freq'=		    1/12     if `fvar'==9 & !mi(`varlist') // yearly				 
				 }		
				 else {		
				
				}
				*---------------------------------
				capture drop freqed	  
				gen freqed = `freq' * `varlist' * 12
				noi: display as text "Yearly income/ependiture stored in variable:" as result "freqed"
				*---------------------------------	
		  }
    }
	
	}
end
