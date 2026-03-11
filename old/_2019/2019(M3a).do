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
**		DATASET	 :  INE's 2019' downloaded data set 						  **
**																			  **	
**								--------> SECTION: Expenditure		 		  **	
** 		COUNTRY  :  BOLIVIA												  	  **
**		YEAR	 :  2019													  **
**		-----------------------------------------------------------------	  **																				  
**		Coding team:					 									  **				
**		-----------------------------------------------------------------	  ** 	
**		(IN)  DATA FILE : 													  **	
**		(OUT) DATA FILE : EH2019(M3a).dta									  **	
**		-----------------------------------------------------------------     **
**		COMMENTS		 :	guillermo.prado@ucb.edu.bo					      **
**																			  **		   
**																			  **		   
**									>> versioning status: BETA 1	(B01)	  **	  	   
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
	global in 		"${data}\2019\"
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
use "$in/eh2019(per).dta", clear
*---------------------------------					 
ren folio _idcheck 				
ren nro   idper	 
*---------------------------------




note: this variable is temporal, final variable will be merged from Module 0
* DECLARED AGE IN YEARS 
cap drop age 
gen age = s02a_03 if s02a_03<100 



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
gen worked_7a =  (s06a_01 == 1) if !mi(s06a_01)


** ACTIVITIES LAST WEEK
cap drop worked_7b
gen worked_7b = s06a_02 
recode worked_7b ///
						1/7 = 1 /// alguna actividad productiva
						 8  = 0  *=. // no realizo ninguna actividad 
 

** WHY NOT WORKED LAST WEEK 
cap drop abscent
gen abscent = s06a_03
recode abscent ///
						1/9 = 1 ///algun motivo 
						 10 = 0 *=. // ninguno 

						 
** AVAILABLE AND WILLING TO WORK LAST WEEK 
cap drop available
gen available =  (s06a_04==1) if !mi(s06a_04)


** SEARCHED LAST 4 WEEKS
cap drop search
gen search = (s06a_05 == 1) if !mi(s06a_05)


** NOT SEARCHED BEACUSE ALREADY FOUND 
cap drop foundjob
gen foundjob = (s06a_10 == 1) if !mi(s06a_10)


** NOT SEARCHED BEACUSE WAITING ANSWER
cap drop waiting
gen waiting = (s06a_10 == 2) if !mi(s06a_10)


** NOT SEARCHED BEACUSE DISCOURAGED
* thinks wont find, stop searching, waits for better times 
cap drop flag_discour
egen flag_discour = anymatch(s06a_10) if !mi(s06a_10), v(3 4 5)


** WORKED BEFORE 
cap drop wkbefore
gen wkbefore = (s06a_07 == 1) if !mi(s06a_07)  


** WORKED BEFORE (from underemployment module)
cap drop wkbefore2
gen wkbefore2 = (s06g_52 == 1) if !mi(s06g_52)  


*------------------------------------------------------------------------------*
				    	* ACTIVITY CONDITION * 
*------------------------------------------------------------------------------*

*------------------------
condact, workage(14) 
*------------------------
			
* EMPLEADO CON OCUPACION SECUNDARIA
  capture drop empsec
  gen empsec = (s06d_34==1) if emppri==1	
  
  
*--------------
local p1  emppri unemp unemp2 unemp3 outgoing incoming active inactive ///
	inactive_p inactive_t actstatus empsec search
*--------------

  
*------------------------------------------------------------------------------*
				    	* SEARCH  ACTIVITY * 
*------------------------------------------------------------------------------*					
					

**  SEARCHED LAST 4 WEEKS (estrategy description) -----------------------------

local i = 1
local var s06a_06

foreach x in aa ab ac {
	cap drop search_desc`i'
	gen search_desc`i'  = `var'`x'
	recode search_desc`i'  ///
						1/2 = 1  ///  Empleadores (employers)
						  3 = 2  ///  announcements
						  4 = 3  ///  Employment services 
						  6 = 4  ///  Friends/Relatives
						  7 = 5  ///  Get capital/clientes
						5 8 = 6  ///  Inquieries on Newspaper/Internet
						  9 = 7  ///  RRSS (linkedin, etc)
						 10 = 9  *=. //  Other	 						 
	local ++i
}


* DUMMIES FOR EACH CATEGORY
foreach x of numlist 1/7 9 {
	cap drop hsearch`x'
	egen hsearch`x' = anymatch(search_desc1 search_desc2 search_desc3) if search==1 , v(`x')
}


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
gen whyoutlf = s06a_09
recode whyoutlf ///	
					1 = 1 /// estudiante
					2 = 2 /// ama de casa 
				  3 5 = 3 /// jubilado/adulto mayor  (retired/elder)
					4 = 4 /// enfermo/discapacitado
					6 = 9 //  otro

					
** WHY not working (anymore) 

cap drop whyunemp
gen whyunemp =  s06g_51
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

local time s06a_08a 
local freq s06a_08b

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
gen days1 = s06b_22

** AVERAGE WORKED HOURS IN A DAY (primary ocupation) 
cap drop hours1 
gen hours1 = s06b_23aa

** WORKED DAYS IN A WEEK (secondary ocupation) 
cap drop days2 
gen days2 = s06e_39

** AVERAGE WORKED HOURS IN A DAY (secondary ocupation) 
cap drop hours2 
gen hours2 = s06e_40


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
gen punder = (s06g_47== 1 & s06g_48==1) if emppri == 1

** UNDEREMPLOYMENT (Visible, definition (1) )
cap drop under1
gen under1 = (punder==1 & tothrs<=30)   if emppri == 1

** UNDEREMPLOYMENT (Visible, definition (2) )
cap drop under2
gen under2 = (tothrs<=30) 			    if emppri== 1

** WHY UNDEREMPLOYMENT
cap drop whyunder 
gen whyunder = s06g_50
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
isco if emppri == 1, codvar(s06b_11a_cod) iso(BOL) version(08)  
*--------------------------------------------------------------------
* creates: ocup, cob2 cob4




* ISIC 2 digits equivalent (Country especific) ---------------------------------
note: Bolivia uses the "clasficador boliviano de actividades (CAEB)"

*--------------------------------------------------------------------
isic if emppri == 1, codvar(s06b_12a_cod) iso(BOL) version(08) 
*--------------------------------------------------------------------
* creates: sector(old rama), caeb2 caeb4



*------------------------------------------------------------------------------*
* 				* OTHER EMPLOYMENT FEATURES VARS *
*------------------------------------------------------------------------------*

* CATEGORY ON EMPLOYMENT -------------------------------------------------------
 
 
 cap drop categ 
 local cvar s06b_14

 gen categ=.
 replace categ=1 	if  inlist(`cvar', 2, 4) 	// patron o empleador 
 replace categ=2 	if  inlist(`cvar', 3) 		// cuenta propia 	
 replace categ=3    if  inlist(`cvar', 5)	 	// cooperativista
 replace categ=4    if  inlist(`cvar', 1)	 	// obrero/empleado
 replace categ=5    if  inlist(`cvar', 8)       // trabajador(a) domestico
 replace categ=6    if  inlist(`cvar', 6 , 7)   // Trabajador no remunerado
 *replace categ=7    if  inlist(`cvar', 7)       // aprendiz o persona en formacion no remunerado
 replace categ = .  if  emppri !=1
 
* SALARIED WORKER (dummy) ------------------------------------------------------
cap drop salaried // obrero/empleado/patron asalariado/domestico
egen salaried = anymatch(`cvar'), v(1 2 8)
replace salaried  =. if emppri!=1

* IDEPENDEN WORKER (dummy) ------------------------------------------------------
cap drop independent // obrero/empleado/patron asalariado/domestico
egen independent = anymatch(`cvar'), v(3 4 5)
replace independent  =. if emppri!=1



* FIRM's ADMINISTRATIVE TYPE ------- ------------------------------------------- 
cap drop admin*

* Four categories 
gen admin4 = s06b_18 if emppri == 1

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
gen taxdesc = s06b_19a if emppri == 1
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
gen account = s06b_19b if emppri == 1
recode account  ///
					1 2 = 1 /// Se llevan registros contables
					  3 = 2 /// No se llevan registros contables
					  4 = . *=.  // No sabe


* TYPE OF CONTRACT ------------------------------------------------------------+
cap drop contract
gen contract =  s06b_17 if emppri == 1
recode contract ///
					1 = 1 /// Firmo contrato con plazo determinado
					2 = 2 /// tiene compromiso por obra o trab. terminado
					4 = 3 /// Es personal de planta con item
				  3 5 = 4  *=. //  No Firmo contrato / acuerdo verbal 

* LOCAL OF WORK ---------------------------------------------------------------*
cap drop local 
gen local = s06b_20
recode local ///
					1 = 1 /// vivienda particular
				2 3 4 = 2 /// local o terreno exclusivo
					5 = 3 /// puesto movil 
					6 = 4 /// quiosco o puesto fijo
					7 = 5 /// vehiculo o medio de transporte
					8 = 6 /// servicios a domicilio
				 9 10 = 7 /// Ambulante 
				   11 = 8 //  Otro
				   
* FIRM SIZE ------------------------------------------------------------------*

* CONTINUOUS VARIABLE 
capture drop firm2size
gen firm2size=s06b_21a if emppri==1 & s06b_21a<88000 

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
gen ss_short = (s06c_29b == 1) if !mi(s06c_29b) & emppri == 1
	
	
** == SOCIAL SECURITY (long term) ----------------------------------------------

* Afiliado
cap drop afp 
gen afp = (s06g_54 == 1) if !mi(s06g_54) 				


* Afiliado y aporta (Bolivia) 
cap drop ss_long 
gen ss_long = (s06g_55 == 1) if !mi(s06g_55) & afp == 1 				


** == OTHER BENEFITS -----------------------------------------------------------

** AGUINALDO (not explicitly declared)
cap drop aguinaldo 
gen aguinaldo = (s06c_26b>0) if !mi(s06c_26b) & emppri == 1 

** VACATIONs 
cap drop vacation
gen vacation = (s06c_29a == 1) if !mi(s06c_29a) & emppri == 1 
 

** == UNION AFILIATION (allowed for both employed and non employed)
cap drop union
gen union = (s06g_53==1) if !mi(s06g_53)

 
*------------------------------------------------------------------------------*
* 					* EXPERIENCE AND TENURE *
*------------------------------------------------------------------------------*

** TENURE (in years)------------------------------------------------------------

note: from 2019, the question has changed and its divided by salaried and idependent workers.

cap drop _auxtime
cap drop _auxfreq 

gen 	_auxtime = s06b_15aa
replace _auxtime = s06b_15ca if mi(s06b_15aa) & !mi(s06b_15ca)

gen 	_auxfreq = s06b_15ab
replace _auxfreq = s06b_15cb if mi(s06b_15ab) & !mi(s06b_15cb)


cap drop tenure* 
local time _auxtime 
local freq _auxfreq

gen     tenure 		= `time' / 52 	if `freq' == 2
replace tenure 		= `time' / 12 	if `freq' == 4
replace tenure 		= `time'     	if `freq' == 8


* SQUARED
gen tenuresq = tenure * tenure


** JOB EXPERIENCE (in years)----------------------------------------------------

note: from 2019, the question has changed and its divided by salaried and idependent workers.

cap drop _auxtime
cap drop _auxfreq 

gen 	_auxtime = s06b_15ba
replace _auxtime = s06b_15da if mi(s06b_15ba) & !mi(s06b_15da)

gen 	_auxfreq = s06b_15bb
replace _auxfreq = s06b_15db if mi(s06b_15bb) & !mi(s06b_15db)



cap drop wexp* 
local time _auxtime 
local freq _auxfreq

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
freqme s06c_25a, fvar(s06c_25b) wdays(days1) monthly m 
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
gen ysal1ben_1 = s06c_26a if s06c_26a <99995 
replace ysal1ben_1 = ysal1ben_1/12 

** (2) Aguinaldo
gen ysal1ben_2 = s06c_26b if s06c_26b <99995 
replace ysal1ben_2 = ysal1ben_2/12 

** (3) Comisiones
freqme s06c_27aa, fvar(s06c_27ab) wdays(days1) monthly m mcut(99995)
gen ysal1ben_3 = freqed

** (4) Ingreso por horas extras
freqme s06c_27ba, fvar(s06c_27bb) wdays(days1) monthly m mcut(99995)
gen ysal1ben_4 = freqed

** (5) Subsidio de lactancia
note: a partir del mayo 2018, por DS 3546 el subsidio de lactancia se fija en 2000 Bs.

gen ysal1ben_5 = (s06c_28a1*2000)/12 if s06c_28a==1  

** (6) Bono de natalidad
note: a partir del mayo 2018, por DS 3546 el bono de natalidad se fija en 2000 Bs.

gen ysal1ben_6=2000/12 		if s06c_28b==1


** TOTAL ingresos extra del trabajador asalariado
note: UDAPE no toma en cuenta comisiones, ni ingresos por horas extra 
egen ysal1ben = rowtotal(ysal1ben_1 ysal1ben_2 ysal1ben_4 ysal1ben_5 ysal1ben_6  ),m   // CAMBIO


** == INGRESOS EN ESPECIE DEL ASALARIADO --------------------------------------- 

capture drop ysal1esp*
/*
WATCH OUT !!!

	VERIFICAR QUE LA VARIABLE LUEGO DEL freqme SEA LA QUE CONTIENE LOS INGRESOS
	Y LA VARIABLE EN fvar TENGA LAS FRECUENCIAS
	
	error (e.g.):
	freqme s06c_30a1, fvar(s06c_30a2) wdays(days1) monthly m mcut(99995)
	

*/

** (1) Alimentos
freqme s06c_30a2, fvar(s06c_30a1) wdays(days1) monthly m mcut(99995)
gen     ysal1esp_1=freqed

** (2) Transporte
freqme s06c_30b2, fvar(s06c_30b1) wdays(days1) monthly m mcut(99995)
gen     ysal1esp_2=freqed

** (3) Vestidos y calzados
freqme s06c_30c2, fvar(s06c_30c1) wdays(days1) monthly m mcut(99995)
gen     ysal1esp_3=freqed

** (4) Vivienda
freqme s06c_30d2, fvar(s06c_30d1) wdays(days1) monthly m mcut(99995)
gen     ysal1esp_4=freqed

** (5) Otros
freqme s06c_30e2, fvar(s06c_30e1) wdays(days1) monthly m mcut(99995)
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
freqme s06d_31a, fvar(s06d_31b) wdays(days1) monthly m 
gen yind1tot = freqed

note: there was an up to 1M income,  not a extrange missing code 

** NON AVAILABLE: yind1tot
cap drop nayind1tot
gen nayind1tot = mi(yind1tot) if emppri == 1

replace nayind1tot = 1 if yind1tot == 0
replace nayind1tot = . if emppri!=1 | (emppri==1 & independent!=1 )


** INGRESO NETO DEL TRABAJADOR INDEPENDIENTE ----------------------------------
cap drop yind1net
freqme s06d_33a, fvar(s06d_33b) wdays(days1) monthly m 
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
freqme s06f_42a, fvar(s06f_42b) wdays(days2) monthly m  // CAMBIO (PARA ES SALARIO SECUNDARIO DEBE USARSE DAYS2)
gen ysal2net = freqed

** NON AVAILABLE: ysal1net
cap drop naysal2net
gen naysal2net = mi(ysal2net) if empsec== 1  
replace naysal2net = 1 if ysal2net == 0  
replace naysal2net = . if empsec!=1 | (empsec==1 & !inlist(s06e_36, 3, 4, 5 ))


** == INGRESOS EXTRA DEL ASALARIADO --------------------------------------------- 
* monthly terms 

cap drop ysal2ben*

** (A) Ingreso por horas extras/ Bono/ Aguinaldo

gen ysal2ben_1 = s06f_43a1 if s06f_43a1 <99995 
replace ysal2ben_1 = ysal2ben_1/12 


** (X) Subsidio de lactancia/Bono de natalidad
capture drop ysal2ben_2
gen ysal2ben_2=.

** TOTAL ingresos extra del asalariado
egen ysal2ben=rowtotal(ysal2ben_1 ysal2ben_2),m 


** == INGRESOS EN ESPECIE DEL ASALARIADO --------------------------------------- 

capture drop ysal2esp*

** (B)  Alimentos/Transporte/Vestidos y calzados
gen ysal2esp_1 = s06f_43b1 if s06f_43b1<99995 
replace ysal2esp_1 = ysal2esp_1/12 

** (C) Vivienda/Otros
gen ysal2esp_2 = s06f_43c1 if s06f_43c1<99995 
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
freqme s06f_44a, fvar(s06f_44b) wdays(days2) monthly m  // CAMBIO (PARA ES SALARIO SECUNDARIO DEBE USARSE DAYS2)
gen yind2tot = freqed

** NON AVAILABLE: yind1tot
cap drop nayind2tot
gen nayind2tot = mi(yind2tot) if  empsec == 1 
replace nayind2tot = 1 if yind2tot == 0  
replace nayind2tot = . if yind2tot!=1 | (empsec==1 & !inlist(s06e_36, 1, 2, 8 ))


** INGRESO NETO DEL TRABAJADOR INDEPENDIENTE ----------------------------------
cap drop yind2net
freqme s06f_46a, fvar(s06f_46b) wdays(days2) monthly m 
gen yind2net = freqed


** NON AVAILABLE: yind1net
cap drop nayind2net
gen nayind2net = mi(yind2net) if  empsec == 1 
replace nayind2net = 1 if yind2net== 0  
replace nayind2net = . if yind2net!=1 | (empsec==1 & !inlist(s06e_36, 1, 2, 8 ))


** INGRESO final DEL TRABAJADOR INDEPENDIENTE ----------------------------------
note: non explicit desition rule

cap drop yind2fin
gen yind2fin=yind2net  	


* INGRESO LABORAL ACT. SECUNDARIA ----------------------------------------------
*...............................................................................

* FINAL LABOR INCOME
cap drop ysecjb 
egen ysecjb = rowtotal(ysal2net ysal2ben ysal2esp) if inlist(s06e_36, 1, 2, 8), m // Obrero/empleado/empleador que recibe salario/trabajador domestico
replace ysecjb = yind2fin                          if inlist(s06e_36, 3, 4, 5) // Cuenta propia/empleador NO asalariado/cooperativista
replace ysecjb = 0     							   if inlist(s06e_36, 6, 7 ) // no remunerados
							   
* NON AVAILABLE LABOR INCOME 
cap drop naysecjb
gen      naysecjb = 0		if empsec ==1
replace  naysecjb = 1		if naysal2net==1 | nayind2net == 1
replace  naysecjb = 1 		if (ysecjb == 0 & empsec ==1 & !inlist(s06e_36, 5, 6))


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
*compress 
save "$temp/2019(M3a).dta", replace
*----------------------

/*

ERROR ->


** (1) Alimentos
freqme s06c_30a2, fvar(s06c_30a1) wdays(days1) monthly m mcut(99995)
gen     ysal1esp_1=freqed

** (2) Transporte
freqme s06c_30b2, fvar(s06c_30b1) wdays(days1) monthly m mcut(99995)
gen     ysal1esp_2=freqed

** (3) Vestidos y calzados
freqme s06c_30c2, fvar(s06c_30c1) wdays(days1) monthly m mcut(99995)
gen     ysal1esp_3=freqed

** (4) Vivienda
freqme s06c_30d2, fvar(s06c_30d1) wdays(days1) monthly m mcut(99995)
gen     ysal1esp_4=freqed

** (5) Otros
freqme s06c_30e2, fvar(s06c_30e1) wdays(days1) monthly m mcut(99995)
gen     ysal1esp_5=freqed

SE INVIRTIERON LOS 1's Y LOS 2's (APLICAR CORRECCIÓN A TODOS LOS DO'S)

*/



