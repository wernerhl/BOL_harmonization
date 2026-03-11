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
**		DATASET	 :  INE's 2015' downloaded data set 						  **
**																			  **	
**								--------> SECTION: Expenditure		 		  **	
** 		COUNTRY  :  BOLIVIA												  	  **
**		YEAR	 :  2015													  **
**		-----------------------------------------------------------------	  **																				  
**		Coding team:					 									  **				
**		-----------------------------------------------------------------	  ** 	
**		(IN)  DATA FILE : 													  **	
**		(OUT) DATA FILE : EH2015(M3a).dta									  **	
**		-----------------------------------------------------------------     **
**		COMMENTS		 :	guillermo.prado@ucb.edu.bo					      **
**																			  **		   
**																			  **		   
**									>> versioning status: BETA 5	(B01)	  **	  	   
***																			 ***		   
*==============================================================================*
*==============================================================================*		   
			
			
								 			
*------------------------------------------------------------------------------*							
*                    		 WORKING DIRECTORIES												
* ---------------------------------------------------------------------------- *	


if "$master" != "on"     {
	
	if missing("`on'") {
	
 	local user = 2
	// users:
	// Guillermo Prado -> 1
	// Pavel Ojeda     -> 2
	
	* MAIN PATH
	if `user' == 1 { // user
	global path  "D:\ARU\_Harmon(bol)"
	global data  " "
	}
	if `user' == 2 { // user
	global path  "D:\_DATA\Bolivia\!Harmonized\_HouseholdSurvey"
	global data  "D:\_DATA\Bolivia\!Harmonized\_data(raw)"
	}
	* SUBFOLDERS						
	global in 		"${data}\2015\"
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
use "$in/eh2015(per).dta", clear
*---------------------------------					 
ren folio _idcheck 				
ren nro   idper	 
*---------------------------------




note: this variable is temporal, final variable will be merged from Module 0
* DECLARED AGE IN YEARS 
cap drop age 
gen age = s2a_03 if s2a_03<100



*=============================================================================*
* 				(1)   		LABOR PARTICIPATION      
*=============================================================================*	


*------------------------------------------------------------------------------*
				    	* IDENTIFICATION VARIABLES * 
*------------------------------------------------------------------------------*

* SVYAGE (survey minum age to apply questionary module) 
cap drop svyage
gen svyage = 7 


** WORKED LAST WEEK - dummy if worked last week at least one hour  
cap drop  worked_7a
gen worked_7a =  (s6a_01 == 1 ) if !mi(s6a_01)


** ACTIVITIES LAST WEEK
cap drop worked_7b
gen worked_7b = s6a_02 
recode worked_7b ///
						1/6 = 1      /// alguna actividad productiva
						  7 = 0  *=. // no realizo ninguna actividad 
 

** WHY NOT WORKED LAST WEEK 
cap drop abscent
gen abscent = s6a_03
recode abscent ///
						1/7 = 1     ///algun motivo 
						  8 = 0 *=. // ninguno 

						 
** AVAILABLE AND WILLING TO WORK LAST WEEK 
cap drop available
gen available =  (s6a_04==1) if !mi(s6a_04)


** SEARCHED LAST 4 WEEKS
cap drop search
gen search = (s6a_05 == 1) if !mi(s6a_05)


** NOT SEARCHED BEACUSE ALREADY FOUND 
cap drop foundjob
gen foundjob = (s6a_10a == 1) if !mi(s6a_10a)


** NOT SEARCHED BEACUSE WAITING ANSWER
cap drop waiting
gen waiting = (s6a_10a == 2) if !mi(s6a_10a)


** NOT SEARCHED BEACUSE DISCOURAGED
* thinks wont find, stop searching, waits for better times 
cap drop flag_discour
egen flag_discour = anymatch(s6a_10a) if !mi(s6a_10a), v(3 4 5)


** WORKED BEFORE 
cap drop wkbefore
gen wkbefore = (s6a_07 == 1) if !mi(s6a_07)  


** WORKED BEFORE (from underemployment module)
cap drop wkbefore2
gen wkbefore2 = (s6g_51 == 1) if !mi(s6g_51)  


*------------------------------------------------------------------------------*
				    	* ACTIVITY CONDITION * 
*------------------------------------------------------------------------------*

*------------------------
condact, workage(14) 
*------------------------
			
* EMPLEADO CON OCUPACION SECUNDARIA
  capture drop empsec
  gen empsec = (s6d_34==1) if emppri==1	
  
  
*--------------
local p1  emppri unemp unemp2 unemp3 outgoing incoming active inactive ///
	inactive_p inactive_t actstatus empsec search
*--------------

  
*------------------------------------------------------------------------------*
				    	* SEARCH  ACTIVITY * 
*------------------------------------------------------------------------------*					
					

**  SEARCHED LAST 4 WEEKS (estrategy description) -----------------------------

local i = 1
local var s6a_06

foreach x in a b c {
	cap drop search_desc`i'
	gen search_desc`i'  = `var'`x'
	recode search_desc`i'  ///
						  1 = 1  ///  Empleadores (employers)
						  2 = 2  ///  announcements
						  3 = 3  ///  Employment services 
						  4 = 4  ///  Friends/Relatives
						  5 = 5  ///  Get capital/clientes
						  6 = 6  ///  Inquieries on Newspaper/Internet
						         ///  RRSS (linkedin, etc)
						  7 = 9  *=. //  Other	 						 
	local ++i
}


* DUMMIES FOR EACH CATEGORY
foreach x of numlist 1/6 9 {
	cap drop hsearch`x'
	egen hsearch`x' = anymatch(search_desc1 search_desc2 search_desc3) if search==1 , v(`x')
}

gen hsearch7 = .


*------------------------------------------------------------------------------*
								*  DISCOURGED * 
*------------------------------------------------------------------------------*

** DISCOURAGED WORKER ----------------------------------------------------------

** discouraged DUMMY 
cap drop discour 
gen 		discour = 0
replace 	discour = 1 if active == 0 &  flag_discour== 1  

** WHYNOSEARCH 
cap drop whynsearch 
gen whynsearch		= 0 
replace whynsearch  = 1 if foundjob == 1
replace whynsearch  = 2 if waiting == 1
replace whynsearch  = 3 if flag_discour == 1		

** OUT REASONS  ----------------------------------------------------------------

** WHY out of labor force 
cap drop whyoutlf 
gen whyoutlf = s6a_09a
recode whyoutlf ///	
					1 = 1 /// estudiante
					2 = 2 /// ama de casa 
				  3 5 = 3 /// jubilado/adulto mayor  (retired/elder)
					4 = 4 /// enfermo/discapacitado
					6 = 9 //  otro

					
** WHY not working (anymore) 

cap drop whyunemp
gen whyunemp =  s6g_50
recode whyunemp  ///
						1 = 1 /// Renuncia
						2 = 2 /// Despido
						3 = 3 /// Finalizo contrato
						4 = 4 /// falta captial (clients/pedidos/financiamente)
						5 = 5 /// falta insumos 
						6 = 6 /// Estudios
						7 = 7 /// Enfermedad
						8 = 8 /// motivos personales
						9 = 9 *=. //  otro
						
replace whyunemp = . if wkbefore  == 0 | (mi(wkbefore) & wkbefore2 == 0) 						
		

** DURATION OF UNEMPLOYMENT ----------------------------------------------------

cap drop duratun 

local time s6a_08a 
local freq s6a_08b

gen     duratun 		= `time' / 52 	if `freq' == 2
replace duratun 		= `time' / 12 	if `freq' == 4
replace duratun 		= `time'     	if `freq' == 8



*---------------------
local p2 discour whynsearch  whyoutlf whyunemp ///
 hsearch1-hsearch7 hsearch9 discour whynsearch whyoutlf whyunemp duratun 
*---------------------



*------------------------------------------------------------------------------*
						 *  WORKED HOURS  * 
*------------------------------------------------------------------------------*

** INPUT VARIABLES -------------------------------------------------------------

** WORKED DAYS IN A WEEK (primary ocupation) 
cap drop days1 
gen days1 = s6b_22

** AVERAGE WORKED HOURS IN A DAY (primary ocupation) 
cap drop hours1 
gen hours1 = s6b_23a

** WORKED DAYS IN A WEEK (secondary ocupation) 
cap drop days2 
gen days2 = s6e_39ba

** AVERAGE WORKED HOURS IN A DAY (secondary ocupation) 
cap drop hours2 
gen hours2 = s6e_39bb


** WORKED HOURS VARIABLES  ----------------------------------------------------

*------------------ phrs, shrs, tothrs 
whrs, nonzero
*------------------



*------------------------------------------------------------------------------*
						 *  UNDEREMPLOYMENT  * 
*------------------------------------------------------------------------------*

** PERCEPTION OF UNDEREMPLOYMENT 
* wants to work more and its available to 
cap drop punder
gen punder = (s6g_46== 1 & s6g_47==1) if emppri == 1

** UNDEREMPLOYMENT (Visible, definition (1) )
cap drop under1
gen under1 = (punder==1 & tothrs<=30)   if emppri == 1

** UNDEREMPLOYMENT (Visible, definition (2) )
cap drop under2
gen under2 = (tothrs<=30) 			    if emppri== 1

** WHY UNDEREMPLOYMENT
cap drop whyunder 
gen whyunder = s6g_49
recode whyunder ///
					1 = 1 /// no encuentra otro trabajo
					2 = 2 /// falta  (clientes/pedidos/finan)
					3 = 3 /// falta  (material/insumo/maquinaria)
					4 = 4 /// Enfermedad
					5 = 5 /// Motivos personales/familiares
					6 = 6  *=. // Otro
					

*---------------------
local p3 phrs shrs tothrs punder under1 under2 
*---------------------					

*=============================================================================*
* 				(2)   		LABOR DEMAND  VARS      
*=============================================================================*	


*------------------------------------------------------------------------------*
* 				* EMPLOYMENT CLASIFFIERS (OCUPATION AND ACTIVITY) 
*------------------------------------------------------------------------------*


* ISCO 2 digits equivalent (Country especific) ---------------------------------
note: Bolivia uses the "clasficador boliviano de ocuapaciones (COB)"

*--------------------------------------------------------------------
isco if emppri == 1, codvar(s6b_11acod) iso(BOL) version(08)  
*--------------------------------------------------------------------
* creates: ocup, cob2 cob4




* ISIC 2 digits equivalent (Country especific) ---------------------------------
note: Bolivia uses the "clasficador boliviano de actividades (CAEB)"


*--------------------------------------------------------------------
isic if emppri == 1, codvar(s6b_12acod) iso(BOL) version(08) 
*--------------------------------------------------------------------
* creates: sector(old rama), caeb2 caeb4



*------------------------------------------------------------------------------*
* 				* OTHER EMPLOYMENT FEATURES VARS *
*------------------------------------------------------------------------------*

* CATEGORY ON EMPLOYMENT -------------------------------------------------------
 
 
 cap drop categ 
 local cvar s6b_16

 gen categ=.
 replace categ=1 	if  inlist(`cvar', 4, 5) 	// patron o empleador 
 replace categ=2 	if  inlist(`cvar', 3) 		// cuenta propia 	
 replace categ=3    if  inlist(`cvar', 6)	 	// cooperativista
 replace categ=4    if  inlist(`cvar', 1, 2)	// obrero/empleado
 replace categ=5    if  inlist(`cvar', 8)       // trabajador(a) domestico
 replace categ=6    if  inlist(`cvar', 7)       // Trabajador  no remunerado
 *replace categ=7    if  inlist(`cvar', 666)       // aprendiz o persona en formacion no remunerado
 replace categ = .  if  emppri !=1
 
* SALARIED WORKER (dummy) ------------------------------------------------------
cap drop salaried // obrero/empleado/patron asalariado/domestico
egen salaried = anymatch(`cvar'), v(1 2 4 8)
replace salaried  =. if emppri!=1

* IDEPENDEN WORKER (dummy) ------------------------------------------------------
cap drop independent // obrero/empleado/patron asalariado/domestico
egen independent = anymatch(`cvar'), v(3 5 6)
replace independent  =. if emppri!=1



* FIRM's ADMINISTRATIVE TYPE ------- ------------------------------------------- 
cap drop admin*

* Four categories 
gen admin4 = s6b_18 if emppri == 1

recode admin4 ///
				  1 2 = 1  /// Publica (incluye empresas estrategivas) 
					3 = 2  /// Privada: Mediana y grande 
					4 = 3  /// Privada: Familiar MyPE
				  5 6 = 4  *=. // Sin fines de lucro/embajadas/Org Internac
					
 
* three categories  
recode admin4 ///
					1 = 1 ///  publico
				  2 3 = 2 ///  privado	
				    4 = 3 *=. , gen(admin3)   // ONG's , etc
 
* PUBLIC EMPLOYEE (dummy) ---------- -------------------------------------------  
cap drop public 
gen public = (admin3 == 1) if !mi(admin3) 

* FIRM's TAXING--- -----------------------------------------------------------*

cap drop taxdesc
gen taxdesc = s6b_19 if emppri == 1
recode taxdesc  ///
					  1 = 1 /// Regimen general
					  2 = 2 /// Regimen simplificado
					  3 = 3 /// No tiene/En proceso
					  4 = . *=. // Missing value 	
 
* DUMMY (registered/ not registered) 
cap drop taxid
gen taxid  =  (taxdesc == 1) if emppri !=.  & !mi(taxdesc) 
 
 
* FIRM's ACCOUNTING -----------------------------------------------------------*
cap drop account
gen account = .
/*recode account  ///
					1 2 = 1 /// Se llevan registros contables
					  3 = 2 /// No se llevan registros contables
					  4 = . *=.  // No sabe*/


* TYPE OF CONTRACT ------------------------------------------------------------+
cap drop contract
gen contract =  s6b_17 if emppri == 1
recode contract ///
					1 = 1 /// Firmo contrato con plazo determinado
					2 = 2 /// tiene compromiso por obra o trab. terminado
					4 = 3 /// Es personal de planta con item
				  3 5 = 4  *=. //  No Firmo contrato / acuerdo verbal 

* LOCAL OF WORK ---------------------------------------------------------------*
cap drop local 
gen local = s6b_20a
recode local ///
					1 = 1 /// vivienda particular
				    2 = 2 /// local o terreno exclusivo
					3 = 3 /// puesto movil 
					4 = 4 /// quiosco o puesto fijo
					5 = 5 /// vehiculo o medio de transporte
					6 = 6 /// servicios a domicilio
				  7 8 = 7 /// Ambulante 
				    9 = 8 //  Otro
				   
* FIRM SIZE ------------------------------------------------------------------*

* CONTINUOUS VARIABLE 
capture drop firm2size
gen firm2size=s6b_21 if emppri==1 & s6b_21<88000 

* CATEGORIC 
capture drop firmsize
gen firmsize=firm2size
 
recode firmsize ///
					  1/4=1 ///
					  5/9=2 ///
					10/14=3 ///
					15/19=4 ///
					20/49=5 ///
					50/99=6 ///
				100/20000=7 ///
			  20001/88000=8		   


*---------------------
local p4 ocup cob2 cob4 sector caeb2 caeb4 ///
categ salaried independent admin4 admin3 public taxdesc taxid account ///
contract local firm2size firmsize
*---------------------				 
				 
				 
*------------------------------------------------------------------------------*
* 						* LABORAL BENEFITS  and UNION*
*------------------------------------------------------------------------------*				 
				
** == SOCIAL SECURITY (shot term) ----------------------------------------------
note: provided by employer 

cap drop ss_short 
gen ss_short = (s6c_29b == 1) if !mi(s6c_29b) & emppri == 1
	
	
** == SOCIAL SECURITY (long term) ----------------------------------------------

* Afiliado
cap drop afp 
gen afp = (s6g_52b == 1) if !mi(s6g_52b) 				


* Afiliado y aporta (Bolivia) 
cap drop ss_long 
gen ss_long = . 				


** == OTHER BENEFITS -----------------------------------------------------------

** AGUINALDO (not explicitly declared)
cap drop aguinaldo 
gen aguinaldo = (s6c_26b>0) if !mi(s6c_26b) & emppri == 1 

** VACATIONs 
cap drop vacation
gen vacation = (s6c_29a == 1) if !mi(s6c_29a) & emppri == 1 
 

** == UNION AFILIATION (allowed for both employed and non employed)
cap drop union
gen union = (s6g_52a==1) if !mi(s6g_52a)

 
*------------------------------------------------------------------------------*
* 					* EXPERIENCE AND TENURE *
*------------------------------------------------------------------------------*

** TENURE (in years)------------------------------------------------------------
cap drop tenure* 
local time s6b_14a 
local freq s6b_14b

gen     tenure 		= `time' / 52 	if `freq' == 2
replace tenure 		= `time' / 12 	if `freq' == 4
replace tenure 		= `time'     	if `freq' == 8


* SQUARED
gen tenuresq = tenure * tenure


** JOB EXPERIENCE (in years)----------------------------------------------------
cap drop wexp* 
local time s6b_15a 
local freq s6b_15b

gen     wexp 		= `time' / 52 	if `freq' == 2
replace wexp 		= `time' / 12 	if `freq' == 4
replace wexp 		= `time'     	if `freq' == 8

* SQUARED
gen wexpsq = wexp*wexp



*---------------------
local p5 ss_short ss_long afp aguinaldo vacation union tenure tenuresq wexp wexpsq
*---------------------			


*=============================================================================*
* 				(3)      LABOR INCOME VARIABLES
*=============================================================================*	

*-----------------------------------------------------------------------------*
						* PRIMARY JOB INCOME *
*-----------------------------------------------------------------------------*


* INGRESO DEL ASALARIADO ------------------------------------------------------
*..............................................................................



** == INGRESO LIQUIDO EN HORARIO NORMAL -----------------------------------------

cap drop ysal1net
freqme s6c_25a, fvar(s6c_25b) wdays(days1) monthly m 
gen ysal1net = freqed

** NON AVAILABLE: ysal1net
cap drop naysal1net
gen naysal1net = mi(ysal1net) if emppri == 1

replace naysal1net = 1 if ysal1net == 0 
replace naysal1net = . if emppri!=1 | (emppri==1 & salaried!=1) 


** == INGRESOS EXTRA DEL ASALARIADO --------------------------------------------- 
* monthly terms 

cap drop ysal1ben*

** (1) Bono  / anual 
gen ysal1ben_1 = s6c_26a if s6c_26a <99995 
replace ysal1ben_1 = ysal1ben_1/12 

** (2) Aguinaldo
gen ysal1ben_2 = s6c_26b if s6c_26b <99995 
replace ysal1ben_2 = ysal1ben_2/12 

** (3) Comisiones
freqme s6c_27aa, fvar(s6c_27ab) wdays(days1) monthly m mcut(99995)
gen ysal1ben_3 = freqed

** (4) Ingreso por horas extras
freqme s6c_27ba, fvar(s6c_27bb) wdays(days1) monthly m mcut(99995)
gen ysal1ben_4 = freqed

** (5) Subsidio de lactancia
note: min wage

gen ysal1ben_5 = (s6c_28a1*1656)/12 if s6c_28a==1  

** (6) Bono de natalidad
note: min wage.

gen ysal1ben_6=1656/12 		if s6c_28b==1


** TOTAL ingresos extra del trabajador asalariado
note: UDAPE no toma en cuenta comisiones, ni ingresos por horas extra 
egen ysal1ben = rowtotal(ysal1ben_1 ysal1ben_2 ysal1ben_4 ysal1ben_5 ysal1ben_6  ),m   // CAMBIO


** == INGRESOS EN ESPECIE DEL ASALARIADO --------------------------------------- 

capture drop ysal1esp*


** (1) Alimentos
freqme s6c_30a1a, fvar(s6c_30a1b) wdays(days1) monthly m mcut(99995)
gen     ysal1esp_1=freqed

** (2) Transporte
freqme s6c_30b1a, fvar(s6c_30b1b) wdays(days1) monthly m mcut(99995)
gen     ysal1esp_2=freqed

** (3) Vestidos y calzados
freqme s6c_30c1a, fvar(s6c_30c1b) wdays(days1) monthly m mcut(99995)
gen     ysal1esp_3=freqed

** (4) Vivienda
freqme s6c_30d1a, fvar(s6c_30d1b) wdays(days1) monthly m mcut(99995)
gen     ysal1esp_4=freqed

** (5) Otros
freqme s6c_30e1a, fvar(s6c_30e1b) wdays(days1) monthly m mcut(99995)
gen     ysal1esp_5=freqed

** TOTAL ingresos en especie del trabajador asalariado
note: UDAPE no toma en cuenta "otros"
egen ysal1esp = rowtotal( ///								CAMBIO !!
								ysal1esp_1 ///
								ysal1esp_2 ///
								ysal1esp_3 ///
								ysal1esp_4 ///
								ysal1esp_5 ),m



*---------------------
local p6  ysal1net naysal1net ysal1ben_1-ysal1ben_6 ysal1ben ysal1esp ysal1esp_1-ysal1esp_5
*---------------------


* INGRESO DEL INDEPENDIENTE ----------------------------------------------------
*..............................................................................


** INGRESO TOTAL DEL TRABAJADOR INDEPENDIENTE ----------------------------------
cap drop yind1tot
freqme s6d_31a, fvar(s6d_31b) wdays(days1) monthly m 
gen yind1tot = freqed

note: there was an up to 1M income,  not a extrange missing code 

** NON AVAILABLE: yind1tot
cap drop nayind1tot
gen nayind1tot = mi(yind1tot) if emppri == 1

replace nayind1tot = 1 if yind1tot == 0
replace nayind1tot = . if emppri!=1 | (emppri==1 & independent!=1 )


** INGRESO NETO DEL TRABAJADOR INDEPENDIENTE ----------------------------------
cap drop yind1net
freqme s6d_33a, fvar(s6d_33b) wdays(days1) monthly m 
gen yind1net = freqed

** NON AVAILABLE: yind1net
cap drop nayind1net
gen nayind1net = mi(yind1net) if emppri == 1

replace nayind1net = 1 if yind1tot == 0
replace nayind1net = . if emppri!=1 | (emppri==1 & independent!=1 )


** INGRESO final DEL TRABAJADOR INDEPENDIENTE ----------------------------------
note: non explicit desition rule

cap drop yind1fin
gen yind1fin=yind1net  	



* INGRESO LABORAL ACT. PRINCIPAL ----------------------------------------------
*..............................................................................

* FINAL LABOR INCOME
cap drop yprijb 
egen yprijb = rowtotal(ysal1net ysal1ben ysal1esp) if salaried == 1 ,m 
replace yprijb = yind1fin 						   if independent == 1
replace yprijb = 0								   if categ == 6 | categ == 7
							   
* NON AVAILABLE LABOR INCOME 
cap drop nayprijb
gen      nayprijb = 0		if emppri ==1
replace  nayprijb = 1		if naysal1net==1 | nayind1net == 1
replace  nayprijb = 1 		if (yprijb == 0 & emppri ==1 & (salaried==1 | independent == 1)  )



*---------------------
local p7  yind1tot nayind1tot yind1net nayind1net  yind1fin yprijb nayprijb
*---------------------


*-----------------------------------------------------------------------------*
						* SECONDARY JOB INCOME *
*-----------------------------------------------------------------------------*



* INGRESO DEL ASALARIADO ------------------------------------------------------
*..............................................................................


** == INGRESO LIQUIDO EN HORARIO NORMAL -----------------------------------------

cap drop ysal2net
freqme s6f_41a, fvar(s6f_41b) wdays(days2) monthly m 
gen ysal2net = freqed

** NON AVAILABLE: ysal1net
cap drop naysal2net
gen naysal2net = mi(ysal2net) if empsec== 1  
replace naysal2net = 1 if ysal2net == 0  
replace naysal2net = . if empsec!=1 | (empsec==1 & !inlist(s6e_36, 3, 4, 5 ))


** == INGRESOS EXTRA DEL ASALARIADO --------------------------------------------- 
* monthly terms 

cap drop ysal2ben*

** (A) Ingreso por horas extras/ Bono/ Aguinaldo

gen ysal2ben_1 = s6f_42a1 if s6f_42a1 <99995 
replace ysal2ben_1 = ysal2ben_1/12 


** (X) Subsidio de lactancia/Bono de natalidad
capture drop ysal2ben_2
gen ysal2ben_2=.

** TOTAL ingresos extra del asalariado
egen ysal2ben=rowtotal(ysal2ben_1 ysal2ben_2),m 


** == INGRESOS EN ESPECIE DEL ASALARIADO --------------------------------------- 

capture drop ysal2esp*

** (B)  Alimentos/Transporte/Vestidos y calzados
gen ysal2esp_1 = s6f_42b1 if s6f_42b1<99995 
replace ysal2esp_1 = ysal2esp_1/12 

** (C) Vivienda/Otros
gen ysal2esp_2 = s6f_42c1 if s6f_42c1<99995 
replace ysal2esp_2 = ysal2esp_2/12 


** TOTAL ingresos en especie asalariado
egen ysal2esp=rowtotal(ysal2esp_1 ysal2esp_2),m


*---------------------
local p8  ysal2net naysal2net ysal2ben_1 ysal2ben_2 ysal1ben ysal1esp ysal1esp_1 ysal1esp_2
*---------------------


* INGRESO DEL INDEPENDIENTE ----------------------------------------------------
*..............................................................................


** INGRESO TOTAL DEL TRABAJADOR INDEPENDIENTE ----------------------------------
cap drop yind2tot
freqme s6f_43a, fvar(s6f_43b) wdays(days2) monthly m 
gen yind2tot = freqed

** NON AVAILABLE: yind1tot
cap drop nayind2tot
gen nayind2tot = mi(yind2tot) if  empsec == 1 
replace nayind2tot = 1 if yind2tot == 0  
replace nayind2tot = . if yind2tot!=1 | (empsec==1 & !inlist(s6e_36, 1, 2, 7 ))


** INGRESO NETO DEL TRABAJADOR INDEPENDIENTE ----------------------------------
cap drop yind2net
freqme s6f_45a, fvar(s6f_45b) wdays(days2) monthly m 
gen yind2net = freqed


** NON AVAILABLE: yind1net
cap drop nayind2net
gen nayind2net = mi(yind2net) if  empsec == 1 
replace nayind2net = 1 if yind2net== 0  
replace nayind2net = . if yind2net!=1 | (empsec==1 & !inlist(s6e_36, 1, 2, 7 ))


** INGRESO final DEL TRABAJADOR INDEPENDIENTE ----------------------------------
note: non explicit desition rule

cap drop yind2fin
gen yind2fin=yind2net  	


* INGRESO LABORAL ACT. SECUNDARIA ----------------------------------------------
*...............................................................................

* FINAL LABOR INCOME
cap drop ysecjb 
egen ysecjb = rowtotal(ysal2net ysal2ben ysal2esp) if inlist(s6e_36, 1, 2, 4  8), m // Obrero/empleado/empleador que recibe salario/trabajador domestico
**#
replace ysecjb = yind2fin                          if inlist(s6e_36, 3, 5, 6 ) // Cuenta propia/empleador NO asalariado/cooperativista
replace ysecjb = 0                                 if inlist(s6e_36, 7) // no remunerados
		   
* NON AVAILABLE LABOR INCOME 
cap drop naysecjb
gen      naysecjb = 0		if empsec ==1
replace  naysecjb = 1		if naysal2net==1 | nayind2net == 1
replace  naysecjb = 1 		if (ysecjb == 0 & empsec ==1 & !inlist(s6e_36, 6, 7 ))


*---------------------
local p9  yind2tot nayind2tot yind2net nayind2net  yind2fin ysecjb naysecjb
*---------------------




*-----------------------------------------------------------------------------*
						* FINAL TOTAL LABOR INCOME *
*-----------------------------------------------------------------------------*


** FINAL TOTAL LABOR INCOME ---------------------------------------------------
cap drop yalljb 
egen yalljb = rowtotal(yprijb ysecjb), m 


** WAGE AND LOGWAGE *Assuming everybody works 4.3 weeeks ----------------------

capture drop wagepri
gen wagepri=yprijb/(phrs*4.3)

capture drop lnwpri
gen lnwpri=ln(wagepri)

capture drop wageall
gen wageall=yalljb/(tothrs*4.3)

capture drop lnwall
gen lnwall=ln(wageall)


*---------------------
local p10  yalljb wagepri lnwpri wageall lnwall
*---------------------

cap drop diff
gen      diff  = abs(yprijb - yprilab)

di "`p2'"
*=============================================================================*
* dropping non harmonized variables 
keep `p1' /// activiy condition 
	 `p2' /// labor search and why not...
	 `p3' /// worked hrs and duration of unemp 
	 `p4' /// labor demand
	 `p5' /// benefits of the employed 
	 `p6' /// salaried labor income (primary) 
	 `p7' /// independent labor income and total lab income (primary) 
	 `p8' /// salaried labor income (secondary) 
	 `p9' ///  independent labor income and total lab income (secondary) 
	 `p10' _idcheck idper //  total personal labor income and wages
*=============================================================================*		



*----------------------
compress 
save "$temp/2015(M3a).dta", replace
*----------------------

