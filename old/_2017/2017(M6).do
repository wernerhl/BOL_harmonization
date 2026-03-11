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
**		DATASET	 :  INE's 2017' downloaded data set 						  **
**																			  **	
**								--------> SECTION: Expenditure		 		  **	
** 		COUNTRY  :  BOLIVIA												  	  **
**		YEAR	 :  2017													  **
**		-----------------------------------------------------------------	  **																				  
**		Coding team:					 									  **				
**		-----------------------------------------------------------------	  ** 	
**		(IN)  DATA FILE : 													  **	
**		(OUT) DATA FILE : EH2017(M6).dta									  **	
**		-----------------------------------------------------------------     **
**		COMMENTS		 :	guillermo.prado@ucb.edu.bo					      **
**																			  **		   
**																			  **		   
**									>> versioning status: BETA 3	(B01)	  **	  	   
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
	global in 		"$path\_data(raw)\2017\"
	global out 		"$path\_out\"
	global log 		"$path\_log\"
	global temp 	"$path\_temp\"	
  }			
}			
		

		
			
		 *----- OTHER GLOBALS -----*
						 
local year 			2017

	    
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
use "$in/eh2017(exp1).dta", clear
*----------------------					 
		 
cap drop _idcheck
ren  folio _idcheck
		 

*------------------------------------------------------------------------------*
						* clasfying expenditure *
*------------------------------------------------------------------------------*					 
* Item id variable
cap drop item 
gen item = producto					 
					 
* recoding by chapters 
recode item ///
				1/11  = 1 /// pan y cereales
				12/21 = 2 /// carnes
				22/23 = 3 /// pescado
				24/30 = 4 /// productos lacteos y huevos 
				31/33 = 5 /// aceite y grasas
				34/42 = 6 /// frutas
				43/57 = 7 /// vegetales
				58/63 = 8 /// azucar, mermelada, miel, chocolates y dulces de hogar
				64/66 = 9 /// sal y condimentos.
				67/71 = 10 /// cafe, te, cacao, coca
				72/74 = 11 /// aguas, refrescos, jugos de frutas 
				75	  = 12  *=. // bebidas alcoholicas y tabaco


*------------------------------------------------------------------------------*
				* FOOD EXPENDITURE BY CATEGORIES (anualized)
*------------------------------------------------------------------------------*

** VALOR DE LA CANTIDAD COMPRADA
cap drop va_buy
freqme s10a_04, fvar(s10a_02) yearly exp 

gen va_buy = freqed

** VALOR DE LA CANTIDAD AUTOCONCUMO 

cap drop va_sc
freqme s10a_07, fvar(s10a_05) yearly exp 

gen va_sc = freqed

** VALOR DE LA TRANSFERENCIAS EN ESPECIE (a otros hogares)
cap drop va_tr
gen va_tr = s10a_09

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
use "$in/eh2017(exp2).dta", clear
*----------------------		
ren  folio _idcheck


** PREPARING INPUTS
ds s10b_10*
local varlist = r(varlist)

for varlist `varlist':  recode X *=. if X>888888
rename (  `varlist' ) A_#, addnumber

*-----------------------------------------


**  Alimentos y bebidas fuera del hogar 
cap drop fexp_out
egen fexp_out = rowtotal(A_14-A_21),m 
*anualizando
replace fexp_out=fexp_out*12				 
					 
					 
*---------------------------------------------------------------------------
savesome fexp_out  _idcheck using  "$temp/foexp.dta", replace
*---------------------------------------------------------------------------

					 
*==============================================================================*		
				*  (B)		NON-FOOD HOUSEHOLD EXPENDITURE*
*==============================================================================*	

				
* Loading raw dataset
*----------------------
use "$in/eh2017(exp2).dta", clear
*----------------------		
ren  folio _idcheck



*-------------------------------------------------------------------------------*
				* PREPARING INPUTS (except for health expenditure)		
*-------------------------------------------------------------------------------*
ds s10b_*
foreach x in `r(varlist)' {
	replace `x' = . if `x' >= 888888
}


*--- mensuales
ds s10b_10*
local varlist = r(varlist)

rename ( `varlist' ) A_#, addnumber

*---- trimestrales
ds s10b_11*
local varlist = r(varlist)

rename ( `varlist' ) B_#, addnumber

*---- semestrales 
ds s10b_12*
local varlist = r(varlist)

rename ( `varlist' ) C_#, addnumber

*---- anuales
ds s10b_13*
local varlist = r(varlist)

rename ( `varlist' ) D_#, addnumber


*------------------------------------------------------------------------------*
*					(1)	Gastos educativos anuales
*------------------------------------------------------------------------------*	

** Pensión escolar, universitaria o cuotas regulares 
cap drop expedu_1
gen expedu_1 = A_11 * 12


** Transporte público o privado al centro educativo
cap drop expedu_2
gen expedu_2 = A_12 * 12


** Fotocopias, refrigerio o recreo, otros gastos
cap drop expedu_3
gen expedu_3 = A_13 * 12


** matricula universitaria
cap drop expedu_4
replace C_1 = C_1*2
egen expedu_4 = rowtotal(C_1  D_5),m


** Uniformes
cap drop expedu_5
gen expedu_5 = D_6


** Textos y utiles
cap drop expedu_6
gen expedu_6 = D_7


** Otros gastos 
cap drop expedu_7
egen expedu_7 = rowtotal(D_8 D_9), m


** parvulario 
cap drop expedu_8
gen expedu_8 = A_27*12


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
egen nfexp_7 = rowtotal(A_22 A_23 A_24 A_25 A_26 A_27 A_28),m 
*anualizando
replace nfexp_7=nfexp_7*12

// Servicios financieros 
cap drop nfexp_8
gen nfexp_8 = .       /// en 2017 se indaga en terminos anuales (Gastos financieros)

*---------------- TRIMESTRALES


// Comunicaciones
capture drop nfexp_9
egen    nfexp_9=rowtotal(B_1)
*anualizando
replace nfexp_9=nfexp_9*4

// Vestidos y Calzados
capture drop nfexp_10
egen    nfexp_10=rowtotal(B_2 B_3 B_4 B_5 B_6),m
*anualizando
replace nfexp_10=nfexp_10*4

// Articulos Textiles y Plasticos
capture drop nfexp_11
egen    nfexp_11=rowtotal(B_7),m
*anualizando
replace nfexp_11=nfexp_11*4

// Servicios a Hogares
capture drop nfexp_12
egen    nfexp_12=rowtotal(B_8)
*anualizando
replace nfexp_12=nfexp_12*4


*---------------- SEMESTRALES

// Reparación y mantenimiento de vehiculos 
capture drop nfexp_13
egen    nfexp_13=rowtotal(C_2)
*anualizando
replace nfexp_13=nfexp_13*2


//  Gastos en animales domesticos 
capture drop nfexp_14
egen    nfexp_14=rowtotal(C_3)
*anualizando
replace nfexp_14=nfexp_14*2



*---------------- ANUALES

// Equipamiento del Hogar !!!!!
capture drop eqexp
egen eqexp=rowtotal(D_1 D_2),m

// Joyeria, Bisuteria y Relojeria
capture drop nfexp_15
egen nfexp_15=rowtotal(D_3)

// Articulos de Distraccion
capture drop nfexp_16
egen nfexp_16=rowtotal(D_4)

//  Gastos financieros 
capture drop nfexp_17
egen nfexp_17 = rowtotal(D_5 D_6 D_7) 

// Otros gastos (turismo, seguros, gastos legales, miscelaneos, compra animales )
capture drop nfexp_18
egen nfexp_18 = rowtotal(D_13 D_14 D_15 D_16 D_17), m


//  GASTOS NO ALIMENTARIO TOTAL ANUAL 
cap drop expnftot
egen expnftot = rowtotal(nfexp_1-nfexp_18),m


*-------------------------------------
savesome nfexp_1-nfexp_18 expnftot _idcheck using  "$temp/nfexp.dta", replace
*-------------------------------------


*-----------------------------------------------------------------------------*
*		(2)  		HEALTH EXPENDITURE (HOUSHOLD LEVEL) yearly
*-----------------------------------------------------------------------------*

*---------------------------------
use "$in/eh2017(per).dta", clear
*---------------------------------					 
rename folio _idcheck 			 
*---------------------------------

 
** (1) consultas
cap drop hexp_1 
bys _idcheck: egen hexp_1 = total(s04a_05a*12) if s04a_05a<99998  

** (2) aparatos
cap drop hexp_2 
bys _idcheck: egen hexp_2 = total(s04a_05b*12) if s04a_05b<99998  


** (3) internacion y examenes
cap drop hexp_3 
bys _idcheck: egen hexp_3 = total(s04a_05c*12) if s04a_05c<99998  


** (4) ambulancia 
cap drop hexp_4 
bys _idcheck: egen hexp_4 = total(s04a_05d*12) if s04a_05d<99998  


** (5) medicamentos
cap drop hexp_5 
bys _idcheck: egen hexp_5 = total(s04a_05e*12) if s04a_05e<99998  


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
	merge 1:1 _idcheck using "$temp/`x'.dta", nogen 
	}
	
	local ++i	
	erase "$temp/`x'.dta"
}


*-------------------------
compress 
save "$temp/`year'(M6).dta", replace
*-------------------------






