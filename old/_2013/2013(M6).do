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
**		DATASET	 :  INE's 2013' downloaded data set 						  **
**																			  **	
**								--------> SECTION: Expenditure		 		  **	
** 		COUNTRY  :  BOLIVIA												  	  **
**		YEAR	 :  2013													  **
**		-----------------------------------------------------------------	  **																				  
**		Coding team:					 									  **				
**		-----------------------------------------------------------------	  ** 	
**		(IN)  DATA FILE : 													  **	
**		(OUT) DATA FILE : EH2013(M6).dta									  **	
**		-----------------------------------------------------------------     **
**		COMMENTS		 :	guillermo.prado@ucb.edu.bo					      **
**																			  **		   
**																			  **		   
**									>> versioning status: BETA 7	(B01)	  **	  	   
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
	global in 		"$path\_data(raw)\2013\"
	global out 		"$path\_out\"
	global log 		"$path\_log\"
	global temp 	"$path\_temp\"	
  }			
}			
		

		
			
		 *----- OTHER GLOBALS -----*
						 
local year 			2013

	    
/* 
				--- SCRIPT BRIEF INDEX ---

please fill with the order of the sections.

					 
				
*/			
							 			
				
				***********************************************
				***********************************************
				***********************************************
				***********************************************
					 *===== MAIN CODE STARTS HERE =====* 
					 
					 
					 
					 
*==============================================================================*		
				*  (A)		FOOD HOUSEHOLD EXPENDITURE*
*==============================================================================*	

				
* Loads raw data
*----------------------
use "$in/eh2013(exp1).dta", clear
*----------------------					 
		 
cap drop _idcheck
ren  FOLIO _idcheck
		 

*------------------------------------------------------------------------------*
						* clasfying expenditure *
*------------------------------------------------------------------------------*					 
* Item id variable
cap drop item 
gen item = S8_06COD					 
					 
* recoding by chapters 
recode item ///
				1/9  = 1 /// pan y cereales
				10/19 = 2 /// carnes
				20/22 = 3 /// pescado
				25/29 = 4 /// productos lacteos y huevos 
				23/24 = 5 /// aceite y grasas
				45/52 = 6 /// frutas
				30/44 = 7 /// vegetales
				53/57 = 8 /// azucar, mermelada, miel, chocolates y dulces de hogar
				61/63 = 9 /// sal y condimentos.
				58/60 = 10 /// cafe, te, cacao, coca
				64/65 = 11 /// aguas, refrescos, jugos de frutas 
				66	  = 12  *=. // bebidas alcoholicas y tabaco


*------------------------------------------------------------------------------*
				* FOOD EXPENDITURE BY CATEGORIES (anualized)
*------------------------------------------------------------------------------*

** VALOR DE LA CANTIDAD COMPRADA
cap drop va_buy
freqme S8_09, fvar(S8_07) yearly exp 

gen va_buy = freqed

** VALOR DE LA CANTIDAD AUTOCONCUMO 

cap drop va_sc
freqme S8_12, fvar(S8_10) yearly exp 

gen va_sc = freqed

** VALOR DE LA TRANSFERENCIAS EN ESPECIE (a otros hogares)
cap drop va_tr
gen va_tr = S8_14

* to yearly values 
replace va_tr = va_tr*12


** TOTAL GASTOS ALIEMNTARIOS 
cap drop va_tot
egen va_tot = rowtotal(va_buy va_sc va_tr), m 


collapse (sum) fexp_1=va_buy fexp_2=va_sc fexp_3=va_tr expfood=va_tot , by(_idcheck)




*-------------------------------------
compress
save "$temp/fexp.dta", replace
*-------------------------------------


*------------------------------------------------------------------------------*
				* FOOD EXPENDITURE out hh (anualized)
*------------------------------------------------------------------------------*

* Loading raw dataset
*----------------------
use "$in/eh2013(per).dta", clear
*----------------------		
ren  folio _idcheck


** PREPARING INPUTS
ds s8_01*
local varlist = r(varlist)

for varlist `varlist':  recode X *=. if X>888888
rename (  `varlist' ) A_#, addnumber

*-----------------------------------------


**  Alimentos y bebidas fuera del hogar 
cap drop fexp_out
egen fexp_out = rowtotal(A_1-A_16),m				 

			 
					 
*---------------------------------------------------------------------------
savesome fexp_out  _idcheck using  "$temp/foexp.dta", replace
*---------------------------------------------------------------------------

					 
*==============================================================================*		
				*  (B)		NON-FOOD HOUSEHOLD EXPENDITURE*
*==============================================================================*	

				
* Loading raw dataset
*----------------------
use "$in/eh2013(exp2).dta", clear
*----------------------		
ren  FOLIO folio

merge m:m folio using "$in/eh2013(per).dta"

ren  folio _idcheck


*-------------------------------------------------------------------------------*
				* PREPARING INPUTS (except for health expenditure)		
*-------------------------------------------------------------------------------*
ds S8_*
foreach x in `r(varlist)' {
	replace `x' = . if `x' >= 888888
}


*--- mensuales
ds S8_15*
local varlist = r(varlist)

rename ( `varlist' ) A_#, addnumber

*---- trimestrales
ds S8_16*
local varlist = r(varlist)

rename ( `varlist' ) B_#, addnumber

/*
*---- semestrales 
ds s8b_12*
local varlist = r(varlist)

rename ( `varlist' ) C_#, addnumber

// En 2013 no cuenta con datos semestrales

*/

*---- anuales
ds S8_17*
local varlist = r(varlist)

rename ( `varlist' ) D_#, addnumber


*------------------------------------------------------------------------------*
*					(1)	Gastos educativos anuales
*------------------------------------------------------------------------------*	


** Pensión escolar, universitaria o cuotas regulares 
cap drop expedu_1
gen expedu_1 = s8_03a * 12

** Transporte público o privado al centro educativo
cap drop expedu_2
gen expedu_2 = s8_03c * 12


** Fotocopias, refrigerio o recreo, otros gastos
cap drop expedu_3
gen expedu_3 = s8_03b * 12 + s8_03d * 12


** matricula universitaria
cap drop expedu_4
gen expedu_4 = s8_04a


** Uniformes
cap drop expedu_5
gen expedu_5 = s8_04b


** Textos y utiles
cap drop expedu_6
gen expedu_6 = s8_04c


** Otros gastos 
cap drop expedu_7
egen expedu_7 = rowtotal(s8_04e-s8_04f), m


** parvulario 
cap drop expedu_8
gen expedu_8 = A_13*12


** TOTAL EXPENDITURE IN EDUCATION
cap drop expedutot
egen expedutot = rowtotal(expedu_1-expedu_8),m 


*---------------------------------------------------------------------------
savesome expedu_1-expedu_8 expedutot _idcheck using  "$temp/eexp.dta", replace
*---------------------------------------------------------------------------



*------------------------------------------------------------------------------*
*			 	(2) OTHER NON ALIMENTARY EXPENDITURE 
*------------------------------------------------------------------------------*


*--------------- MENSUALES

// Articulos de Limpieza del Hogar
capture drop nfexp_1
egen    nfexp_1=rowtotal(A_1)
*anualizando
replace nfexp_1=nfexp_1*12


// Servicios de Transporte Publico
capture drop nfexp_2
egen    nfexp_2=rowtotal(A_2 A_3),m
*anualizando
replace nfexp_2=nfexp_2*12


// Servicios y Articulos de Esparcimiento y Cultura
capture drop nfexp_3
egen    nfexp_3=rowtotal(A_4 A_5 A_6), m
*anualizando
replace nfexp_3=nfexp_3*12


// Articulos y Servicios de Uso Personal
capture drop nfexp_4
egen    nfexp_4=rowtotal(A_7 A_8 A_9 ), m
*anualizando
replace nfexp_4=nfexp_4*12


// Servicio Domestico
capture drop nfexp_5
egen    nfexp_5=rowtotal(A_10)
*anualizando
replace nfexp_5=nfexp_5*12


// Otros gastos mensuales
cap drop nfexp_7
egen nfexp_7 = rowtotal(A_12 A_14-A_17),m 
*anualizando
replace nfexp_7=nfexp_7*12


// Servicios financieros 
cap drop nfexp_8
gen nfexp_8 = .       /// en 2013 se indaga en terminos anuales (Gastos financieros)

*---------------- TRIMESTRALES


// Comunicaciones
capture drop nfexp_9
egen    nfexp_9=rowtotal(B_1)
*anualizando
replace nfexp_9=nfexp_9*4

// Vestidos y Calzados
capture drop nfexp_10
egen    nfexp_10=rowtotal(B_2-B_6),m
*anualizando
replace nfexp_10=nfexp_10*4

// Articulos Textiles y Plasticos
capture drop nfexp_11
egen    nfexp_11=rowtotal(B_7),m
*anualizando
replace nfexp_11=nfexp_11*4

// Servicios a Hogares
capture drop nfexp_12
egen    nfexp_12=rowtotal(B_9)
*anualizando
replace nfexp_12=nfexp_12*4


*---------------- SEMESTRALES

// Reparación y mantenimiento de vehiculos 
capture drop nfexp_13
gen    nfexp_13=.


//  Gastos en animales domesticos 
capture drop nfexp_14
gen    nfexp_14=.



*---------------- ANUALES

// Equipamiento del Hogar
capture drop eqexp
egen eqexp=rowtotal(D_6 D_7),m

// Joyeria, Bisuteria y Relojeria
capture drop nfexp_15
egen nfexp_15=rowtotal(D_8)

// Articulos de Distraccion
capture drop nfexp_16
egen nfexp_16=rowtotal(D_9)

//  Gastos financieros 
capture drop nfexp_17
egen nfexp_17 = rowtotal(D_14-D_16), m  

// Otros gastos (turismo, seguros, gastos legales, miscelaneos, compra animales )
capture drop nfexp_18
egen nfexp_18 = rowtotal(D_10-D_13), m


//  GASTOS NO ALIMENTARIO TOTAL ANUAL 
cap drop expnftot
egen expnftot = rowtotal(nfexp_1-nfexp_18),m


*-------------------------------------
savesome nfexp_1-nfexp_18 expnftot _idcheck using  "$temp/nfexp.dta", replace
*-------------------------------------


*-----------------------------------------------------------------------------*
*		(2)  		HEALTH EXPENDITURE (HOUSHOLD LEVEL) yearly
*-----------------------------------------------------------------------------*

/// Los datos de salud están en corte anual en la sección 8 (GASTOS)

*---------------------------------
use "$in/eh2013(exp2).dta", clear
*---------------------------------					 
rename FOLIO _idcheck 			 
*---------------------------------

 
** (1) consultas
cap drop hexp_1 
bys _idcheck: egen hexp_1 = total(S8_17_01) if S8_17_01<99998  

** (2) aparatos
cap drop hexp_2 
bys _idcheck: egen hexp_2 = total(S8_17_04) if S8_17_04<99998  


** (3) internacion y examenes
cap drop hexp_3 
bys _idcheck: egen hexp_3 = total(S8_17_03) if S8_17_03<99998  


** (4) ambulancia 
cap drop hexp_4 
bys _idcheck: egen hexp_4 = total(S8_17_02) if S8_17_02<99998  


** (5) medicamentos
cap drop hexp_5 
bys _idcheck: egen hexp_5 = total(S8_16_08*4) if S8_16_08<99998  


** TOTAL HEALTH EXPENDITURE
cap drop exphealth 
egen exphealth = rowtotal(hexp_1-hexp_5) 

bys _idcheck: keep if _n==1

*-------------------------------------------------------------------------------
savesome hexp_1-hexp_5 exphealth _idcheck using  "$temp/hexp.dta", replace
*-------------------------------------------------------------------------------





*=============================================================================*
*				(C)	CONSOLIDATING EXPENDITURE DATA 
*=============================================================================*

local i = 1
foreach x in fexp foexp nfexp eexp hexp {
	if `i' == 1{
	use "$temp/`x'.dta", clear
	}
	else{
	merge m:m _idcheck using "$temp/`x'.dta", nogen 
	}
	
	local ++i	
	erase "$temp/`x'.dta"
}


*-------------------------
compress 
save "$temp/`year'(M6).dta", replace
*-------------------------






