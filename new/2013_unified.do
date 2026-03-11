clear all
set more off
*==============================================================================*
*  UNIFIED HARMONIZATION — BOLIVIA HOUSEHOLD SURVEY 2013
*  Single do-file: opens each raw file ONCE, produces one harmonized dataset.
*  Replaces M0-M6 modular pipeline.
*==============================================================================*

*------------------------------------------------------------------------------*
*                           WORKING DIRECTORIES
*------------------------------------------------------------------------------*

local year      2013
local country   "Bolivia"
local ccname    "BOL"

local user = 2

if `user' == 0 {
	global path  "D:\_DATA\Bolivia\!Harmonized\_HouseholdSurvey"
	global data  "D:\_DATA\Bolivia\!Harmonized\_data(raw)"
}
if `user' == 1 {
	global path  "D:\ARU\_Harmon(bol)"
	global data  "D:\ARU\_Harmon(bol)\_data(raw)"
}
if `user' == 2 {
	global path  "/Users/whl/pCloud Drive/_GitHub/_dofiles/BO.HouseholdSurvey"
	global data  "/Users/whl/pCloud Drive/_Data/_BOL"
}

global in       "${data}/`year'/bd33/"
global out      "${path}/_out"
global log      "${path}/_log"
global temp     "${path}/_temp"
global cb       "${path}/_codebook"

adopath + "$path/_ado"

global country      "`country'"
global ISO_alpha    "BOL"
global ISO_num      "068"
global version      "Beta 0"

* Verify data path
cap confirm file "${data}/`year'/bd33/BOLIVIA_PERSONAS_2013.sav"
if _rc {
	global in "$path/_data(raw)/`year'/bd33/"
}


*##############################################################################*
*#                                                                            #*
*#        PART A:  PERSON-LEVEL DATA  (single import)                         #*
*#                                                                            #*
*##############################################################################*

import spss using "$in/BOLIVIA_PERSONAS_2013.sav", clear
qui destring _all, replace

ren folio _idcheck
ren nro   idper

gen age = s2_03 if s2_03 < 100


*==============================================================================*
*  A0.  BASIC IDENTIFIERS, GEOGRAPHY, SAMPLING, DEMOGRAPHICS  (was M0)
*==============================================================================*

* --- Version control ---
gen version      = "$version"
gen version_date = "$S_DATE"
gen year         = `year'
gen country      = "$country"
gen ISO          = "$ISO_alpha"
gen ISO_cod      = "$ISO_num"

* --- Geographic ---
gen region  = id01
gen city    = .
gen rural   = (area == 2) if !mi(area)

* --- Sampling ---
gen psu     = upm
gen strata1 = estrato
gen strata2 = .
gen wt_hh   = factor

* --- Unique household ID ---
preserve
	sort _idcheck idper
	keep _idcheck
	bys _idcheck: keep if _n == 1
	gen hhnro = string(_n)
	tempfile hh
	save "`hh'"
restore
merge m:1 _idcheck using "`hh'", nogen

replace hhnro = "00000" + hhnro if strlen(hhnro) == 1
replace hhnro = "0000"  + hhnro if strlen(hhnro) == 2
replace hhnro = "000"   + hhnro if strlen(hhnro) == 3
replace hhnro = "00"    + hhnro if strlen(hhnro) == 4
replace hhnro = "0"     + hhnro if strlen(hhnro) == 5

cap drop aux
gen aux = string(region)
replace aux = "0" + aux if strlen(aux)==1

gen idhh = "$ISO_num" + "-" + string(year) + "-" + hhnro + aux

* --- Demographics ---
gen female = (s2_02==2) if !mi(s2_02)

cap drop marital
gen marital = s2_10
recode marital (2=1) (3=2) (1=3) (4 5=4) (6=5) (*=.)

* Date of birth
gen _d1 = s2_04b   // month
gen _d2 = s2_04a   // day
gen _d3 = s2_04c   // year
gen bdate = mdy(_d1, _d2, _d3)
format bdate %td
drop _d1 _d2 _d3

* Computed age
personage bdate, currdate(mdy(11,30,`year')) gen(age_c)

* --- Household relationships ---
cap drop relat
gen relat = s2_05
recode relat (1=1) (2=2) (3=3) (6=4) (8=5) (4=6) (5 7 9=7) (11=8) (10 12=9) (*=.)

recode relat (1/7=1) (8/9=0) (*=.), gen(hhmember)
recode relat (1=1) (2/9=0) (*=.), gen(head)

cap gen mother = s2_06c if s2_06c < 20
cap gen father = s2_06b if s2_06b < 20

bys idhh: egen hhsize    = total(hhmember)
bys idhh:  gen hhsize_nf = _N


*==============================================================================*
*  A1.  EDUCATION  (was M2)
*==============================================================================*

gen ed_mod_age = 4
gen literacy   = (s5_01==1) if !mi(s5_01)
gen math0      = .
gen enroll     = (s5_04==1) if !mi(s5_04) & (age >= ed_mod_age)
gen attend     = (s5_10==1) if enroll == 1

gen whyout = s5_11 if enroll == 1
recode whyout (1=1) (2=2) (4=3) (5=4) (9=5) (3=6) (6 7 8 10=8) (*=.)

gen atschool = (enroll==1 & attend==1) if !mi(enroll) & (age >= ed_mod_age)
replace atschool = 1 if whyout == 1 & enroll == 1

gen school = s5_09 if atschool == 1
recode school (1 2=1) (3=2) (4=9) (*=.)

* Previous education years
eduvars if age > ed_mod_age, preved level(s5_03a) grade(s5_03b) year(`year')

* Current education years
eduvars if age > ed_mod_age, eduyrs level(s5_02a) grade(s5_02b) year(`year')
local level = r(level)

* Education category (12-cat)
gen educat = .
replace educat = 0  if (eduyrs==0 & `level'==11)
replace educat = 1  if (eduyrs==0 & `level'==12)
replace educat = 2  if (eduyrs==0 & `level'==13)
replace educat = 3  if (eduyrs>=1 & eduyrs<6)
replace educat = 4  if (eduyrs==6)
replace educat = 5  if (eduyrs>=7 & eduyrs<12)
replace educat = 6  if (eduyrs==12)
replace educat = 7  if (`level'==28)
replace educat = 8  if (`level'==26 | `level'==34 | `level'==35)
replace educat = 9  if (`level'==29 | `level'==30)
replace educat = 10 if (`level'==31 | `level'==32 | `level'==33)
replace educat = 11 if (`level'==36)
replace educat = 12 if (`level'==37)

* ISCED mapping
gen educat_ISCED = .
replace educat_ISCED = 0 if (eduyrs==0  & `level'==13)
replace educat_ISCED = 1 if (eduyrs>=1  & eduyrs<=6)
replace educat_ISCED = 2 if (eduyrs>=7  & eduyrs<=8)
replace educat_ISCED = 3 if (eduyrs>=9  & eduyrs<12)
replace educat_ISCED = 5 if  educat == 8
replace educat_ISCED = 6 if  educat == 7 | educat == 9 | `level' == 31
replace educat_ISCED = 7 if  `level' == 32
replace educat_ISCED = 8 if  `level' == 33

* Currently enrolled level (age < 21)
eduvars if age < 21, eduyrs_at level(s5_05a) grade(s5_05b) year(`year')
local level = r(level)

gen educat_at = .
replace educat_at = 0 if `level' == 13
replace educat_at = 1 if `level' == 19
replace educat_at = 2 if `level' == 20


*==============================================================================*
*  A2.  LABOR & INCOME  (was M3a)
*==============================================================================*

* --- Labor participation ---
gen svyage    = 7
gen worked_7a = (s6_01==1) if !mi(s6_01)

gen worked_7b = s6_02
recode worked_7b (1/6=1) (7=0) (*=.)

gen abscent   = s6_03
recode abscent (1/7=1) (8=0) (*=.)

gen available = (s6_04==1) if !mi(s6_04)
gen search    = (s6_05==1) if !mi(s6_05)
gen foundjob  = (s6_10==1) if !mi(s6_10)
gen waiting   = (s6_10==2) if !mi(s6_10)
egen flag_discour = anymatch(s6_10) if !mi(s6_10), v(3 4 5)
gen wkbefore  = (s6_07==1) if !mi(s6_07)
gen wkbefore2 = (s6_51==1) if !mi(s6_51)

* Activity condition (creates emppri, unemp, unemp2, unemp3, etc.)
condact, workage(14)

cap gen empsec = (s6_34==1) if emppri==1
if _rc gen empsec = .

* --- Search activity ---
* 2013 uses s6_06 with 3 slots (s6_061 s6_062 s6_063)
cap confirm variable s6_061
if !_rc {
	local svar s6_06
	foreach x in 1 2 3 {
		cap drop search_desc`x'
		gen search_desc`x' = `svar'`x'
		recode search_desc`x' (1=1) (2=2) (3=3) (4=4) (5=5) (6=6) (7=9) (*=.)
	}
	foreach x of numlist 1/6 9 {
		cap drop hsearch`x'
		egen hsearch`x' = anymatch(search_desc1 search_desc2 search_desc3) if search==1, v(`x')
	}
	gen hsearch7 = .
	drop search_desc1 search_desc2 search_desc3
}
else {
	gen hsearch1 = .
	gen hsearch2 = .
	gen hsearch3 = .
	gen hsearch4 = .
	gen hsearch5 = .
	gen hsearch6 = .
	gen hsearch7 = .
	gen hsearch9 = .
}

* --- Discouraged workers ---
gen discour = 0
replace discour = 1 if active == 0 & flag_discour == 1

gen whynsearch = 0
replace whynsearch = 1 if foundjob == 1
replace whynsearch = 2 if waiting == 1
replace whynsearch = 3 if flag_discour == 1

gen whyoutlf = s6_09
recode whyoutlf (1=1) (2=2) (3 5=3) (4=4) (6=9)

gen whyunemp = s6_50
gen duratun_m = s6_08a
gen duratun_u = s6_08b
gen     duratun = duratun_m / 52 if duratun_u == 2  // weeks→months
replace duratun = duratun_m / 12 if duratun_u == 4  // months→years? (follows M3a logic)
replace duratun = duratun_m      if duratun_u == 8  // years
drop duratun_m duratun_u

* --- Worked hours ---
gen days1  = s6_22
gen hours1 = s6_23h

cap gen days2  = s6_39a
if _rc gen days2 = .

cap gen hours2 = s6_39b1
if _rc gen hours2 = .

whrs, nonzero

* --- Underemployment ---
gen punder = (s6_46==1 & s6_47==1) if emppri == 1
gen under1 = (punder==1 & tothrs<=30) if emppri == 1
gen under2 = (tothrs <= 30) if emppri == 1
gen whyunder = s6_49

* --- Occupation codes (COB/ISCO) ---
isco if emppri == 1, codvar(cods6_11b) iso(BOL) version(08)

* --- Activity codes (CAEB/ISIC) ---
isic if emppri == 1, codvar(cods6_12b) iso(BOL) version(08)

* --- Employment category ---
local cvar s6_16
gen categ = .
replace categ = 1 if inlist(`cvar', 4, 5)    // patrón/employer
replace categ = 2 if inlist(`cvar', 3)        // cuenta propia
replace categ = 3 if inlist(`cvar', 6)        // cooperativista
replace categ = 4 if inlist(`cvar', 1, 2)     // obrero/empleado
replace categ = 5 if inlist(`cvar', 8)        // trabajador doméstico
replace categ = 6 if inlist(`cvar', 7)        // familiar no remunerado
replace categ = . if emppri != 1

egen salaried    = anymatch(`cvar'), v(1 2 4 8)
replace salaried = . if emppri != 1

egen independent    = anymatch(`cvar'), v(3 5 6)
replace independent = . if emppri != 1

* --- Firm admin type ---
gen admin4 = s6_17 if emppri == 1
recode admin4 (1=1) (2=2) (3=3) (4=4) (*=.)
recode admin4 (1=1) (2 3=2) (4=3) (*=.), gen(admin3)
gen public = (admin3 == 1) if !mi(admin3)

gen taxdesc  = s6_18 if emppri == 1
recode taxdesc (1=1) (2=2) (3=3) (4=.) (*=.)
gen taxid    = (taxdesc == 1) if emppri != . & !mi(taxdesc)
gen account  = .

gen contract = s6_21 if emppri == 1
recode contract (1=1) (2=2) (3=3) (4 5=4) (*=.)

gen local    = s6_19 if emppri == 1

gen firm2size = s6_20 if emppri == 1 & s6_20 < 88000
gen firmsize  = firm2size
recode firmsize (1/4=1) (5/9=2) (10/14=3) (15/19=4) (20/49=5) (50/99=6) (100/20000=7) (*=8)

* --- Benefits ---
gen ss_short = (s6_29b==1) if !mi(s6_29b) & emppri == 1

cap gen afp = (s6_52b==1) if !mi(s6_52b)
if _rc gen afp = .

gen ss_long = .

cap gen aguinaldo = (s6_26b>0) if !mi(s6_26b) & emppri == 1
if _rc gen aguinaldo = .

gen vacation = (s6_29a==1) if !mi(s6_29a) & emppri == 1

cap gen union = (s6_52a==1) if !mi(s6_52a) & emppri == 1
if _rc gen union = .

* --- Tenure ---
gen     tenure = s6_14a / 52 if s6_14b == 2
replace tenure = s6_14a / 12 if s6_14b == 4
replace tenure = s6_14a      if s6_14b == 8
gen tenuresq = tenure * tenure

gen     wexp = s6_15a / 52 if s6_15b == 2
replace wexp = s6_15a / 12 if s6_15b == 4
replace wexp = s6_15a      if s6_15b == 8
gen wexpsq = wexp * wexp

* --- Primary salaried income ---
freqme s6_25a, fvar(s6_25b) wdays(days1) monthly m
gen ysal1net = freqed

gen naysal1net = mi(ysal1net) if emppri == 1
replace naysal1net = 1 if ysal1net == 0
replace naysal1net = . if emppri != 1 | (emppri == 1 & salaried != 1)

* Extra income components
gen ysal1ben_1 = s6_26a if s6_26a < 99995
replace ysal1ben_1 = ysal1ben_1 / 12

gen ysal1ben_2 = s6_26b if s6_26b < 99995
replace ysal1ben_2 = ysal1ben_2 / 12

freqme s6_27a1, fvar(s6_27a2) wdays(days1) monthly m mcut(99995)
cap gen ysal1ben_3 = freqed
if _rc gen ysal1ben_3 = .

freqme s6_27b1, fvar(s6_27b2) wdays(days1) monthly m mcut(99995)
cap gen ysal1ben_4 = freqed
if _rc gen ysal1ben_4 = .

* Subsidio de lactancia (min wage = 1200 for 2013)
cap gen ysal1ben_5 = (s6_28a2 * 1200) / 12 if s6_28a1 == 1
if _rc gen ysal1ben_5 = .

* Bono de natalidad (min wage = 1200 for 2013)
cap gen ysal1ben_6 = 1200 / 12 if s6_28b == 1
if _rc gen ysal1ben_6 = .

egen ysal1ben = rowtotal(ysal1ben_1 ysal1ben_2 ysal1ben_4 ysal1ben_5 ysal1ben_6), m

* In-kind income
freqme s6_30a3, fvar(s6_30a2) wdays(days1) monthly m mcut(99995)
cap gen ysal1esp_1 = freqed
if _rc gen ysal1esp_1 = .

freqme s6_30b3, fvar(s6_30b2) wdays(days1) monthly m mcut(99995)
cap gen ysal1esp_2 = freqed
if _rc gen ysal1esp_2 = .

freqme s6_30c3, fvar(s6_30c2) wdays(days1) monthly m mcut(99995)
cap gen ysal1esp_3 = freqed
if _rc gen ysal1esp_3 = .

freqme s6_30d3, fvar(s6_30d2) wdays(days1) monthly m mcut(99995)
cap gen ysal1esp_4 = freqed
if _rc gen ysal1esp_4 = .

freqme s6_30e3, fvar(s6_30e2) wdays(days1) monthly m mcut(99995)
cap gen ysal1esp_5 = freqed
if _rc gen ysal1esp_5 = .

egen ysal1esp = rowtotal(ysal1esp_1-ysal1esp_5), m

* --- Primary independent income ---
freqme s6_31a, fvar(s6_31b) wdays(days1) monthly m
cap gen yind1tot = freqed
if _rc gen yind1tot = .

gen nayind1tot = mi(yind1tot) if emppri == 1
replace nayind1tot = 1 if yind1tot == 0
replace nayind1tot = . if emppri != 1 | (emppri == 1 & independent != 1)

freqme s6_33a, fvar(s6_33b) wdays(days1) monthly m
cap gen yind1net = freqed
if _rc gen yind1net = .

gen nayind1net = mi(yind1net) if emppri == 1
replace nayind1net = 1 if yind1tot == 0
replace nayind1net = . if emppri != 1 | (emppri == 1 & independent != 1)

gen yind1fin = yind1net

* --- Primary job total ---
egen yprijb = rowtotal(ysal1net ysal1ben ysal1esp) if salaried == 1, m
replace yprijb = yind1fin if independent == 1
replace yprijb = 0        if categ == 6 | categ == 7

gen nayprijb = 0 if emppri == 1
replace nayprijb = 1 if naysal1net == 1 | nayind1net == 1
replace nayprijb = 1 if (yprijb == 0 & emppri == 1 & (salaried == 1 | independent == 1))

* --- Secondary salaried income ---
freqme s6_41a, fvar(s6_41b) wdays(days2) monthly m
cap gen ysal2net = freqed
if _rc gen ysal2net = .

gen naysal2net = mi(ysal2net) if empsec == 1
replace naysal2net = 1 if ysal2net == 0
replace naysal2net = . if empsec != 1 | (empsec == 1 & !inlist(s6_36, 3, 4, 5))

cap gen ysal2ben_1 = s6_42a2 if s6_42a2 < 99995
if _rc gen ysal2ben_1 = .
replace ysal2ben_1 = ysal2ben_1 / 12

gen ysal2ben_2 = .
egen ysal2ben = rowtotal(ysal2ben_1 ysal2ben_2), m

cap gen ysal2esp_1 = s6_42b2 if s6_42b2 < 99995
if _rc gen ysal2esp_1 = .
replace ysal2esp_1 = ysal2esp_1 / 12

cap gen ysal2esp_2 = s6_42c2 if s6_42c2 < 99995
if _rc gen ysal2esp_2 = .
replace ysal2esp_2 = ysal2esp_2 / 12

egen ysal2esp = rowtotal(ysal2esp_1 ysal2esp_2), m

* --- Secondary independent income ---
freqme s6_43a, fvar(s6_43b) wdays(days2) monthly m
cap gen yind2tot = freqed
if _rc gen yind2tot = .

gen nayind2tot = mi(yind2tot) if empsec == 1
replace nayind2tot = 1 if yind2tot == 0
replace nayind2tot = . if yind2tot != 1 | (empsec == 1 & !inlist(s6_36, 1, 2, 7))

freqme s6_45a, fvar(s6_45b) wdays(days2) monthly m
cap gen yind2net = freqed
if _rc gen yind2net = .

gen nayind2net = mi(yind2net) if empsec == 1
replace nayind2net = 1 if yind2net == 0
replace nayind2net = . if yind2net != 1 | (empsec == 1 & !inlist(s6_36, 1, 2, 7))

gen yind2fin = yind2net

* --- Secondary job total ---
egen ysecjb = rowtotal(ysal2net ysal2ben ysal2esp) if inlist(s6_36, 1, 2, 4, 8), m
replace ysecjb = yind2fin if inlist(s6_36, 3, 5, 6)
replace ysecjb = 0        if inlist(s6_36, 7)

gen naysecjb = 0 if empsec == 1
replace naysecjb = 1 if naysal2net == 1 | nayind2net == 1
replace naysecjb = 1 if (ysecjb == 0 & empsec == 1 & !inlist(s6_36, 6))

* --- Total labor income ---
egen yalljb = rowtotal(yprijb ysecjb), m

gen wagepri = yprijb / (phrs * 4.3)
gen lnwpri  = ln(wagepri)
gen wageall = yalljb / (tothrs * 4.3)
gen lnwall  = ln(wageall)


*==============================================================================*
*  A3.  SOCIAL PROTECTION  (was M4)
*  NOTE: runs BEFORE non-labor income because M3b renames s7_ variables
*==============================================================================*

* --- Renta Dignidad ---
cap gen rdig = (s7_01ea == 1) if !mi(s7_01ea)
if _rc gen rdig = .

cap gen rdig_y = s7_01eb if rdig == 1
if _rc gen rdig_y = .

* --- Bono Juancito Pinto ---
cap gen bjp = (s5_08 == 1) if !mi(s5_08)
if _rc gen bjp = .
gen bjp_y = 200 / 12 if bjp == 1

* --- Bono Juana Azurduy ---
* Not available in 2013
gen bja_a1   = .
gen bja_a2   = .
gen bja_a    = .
gen bja_a1_y = .
gen bja_a2_y = .
gen bja_a_y  = .
gen bja_b    = .
gen bja_b_y  = .
gen bja_ytot = .

* --- Renta por discapacidad ---
* Not available in 2013
gen rdisc   = .
gen rdisc_y = .

* --- In-kind transfers ---
cap gen desayuno = (s5_07 == 1) if !mi(s5_07)
if _rc gen desayuno = .

* Subsidio Universal Prenatal not available in 2013
gen sprenat   = .
gen sprenat_y = .

* --- Other rents ---
gen rjub_y = s7_01a if s7_01a < 99995
gen rjub   = (rjub_y > 0) if !mi(rjub_y)

gen rben_y = s7_01b if s7_01b < 99995
gen rben   = (rben_y > 0) if !mi(rben_y)

gen rinv_y = s7_01c if s7_01c < 99995
gen rinv   = (rinv_y > 0) if !mi(rinv_y)

freqme s7_05a1, fvar(s7_05a2) monthly m mcut(99995)
gen asisfam_y = freqed
gen asisfam   = (asisfam_y > 0) if !mi(asisfam_y)


*==============================================================================*
*  A4.  HEALTH & FECUNDITY  (was M5)
*==============================================================================*

gen hcare = (s4_21a != 7) if !mi(s4_21a)

cap drop aux1 aux2
gen aux1 = s4_21a
gen aux2 = s4_21b

foreach x of varlist aux1 aux2 {
	recode `x'  1=1  2=2  2=3  2=4  2=5  *=.
}
forval i = 1/5 {
	egen hcare`i' = anymatch(aux1 aux2), v(`i')
	replace hcare`i' = . if hcare != 1
}
drop aux1 aux2

cap gen pregnat = s4_10a if age >= 13
if _rc gen pregnat = .
recode pregnat (1=1) (2=2) (3=3) (*=.)

cap gen pregnat_num = s4_10b if pregnat == 1 | pregnat == 2
if _rc gen pregnat_num = .

cap gen bornalive = s4_11 if pregnat == 1 | pregnat == 2
if _rc gen bornalive = .

cap gen childalive = s4_12 if (s4_12 <= bornalive) & (pregnat == 1 | pregnat == 2)
if _rc gen childalive = .

* Last birth age (months)
cap confirm variable s4_13a
if !_rc {
	cap drop _day _fdate
	gen _day   = 1
	gen _fdate = mdy(s4_13a, _day, s4_13b)
	format _fdate %td
	cap drop _aux1 _aux2
	personage _fdate, currdate(mdy(11,30,`year')) gen(_aux1 _aux2)
	gen lastbirth_age = floor((_aux1 * 12) + _aux2 / 30)
	drop _day _fdate _aux1 _aux2
}
else {
	gen lastbirth_age = .
}


*==============================================================================*
*  A5.  NON-LABOR INCOME  (was M3b)
*  NOTE: runs AFTER M4 because this section renames s7_ variables
*==============================================================================*

* Exchange rates — original M3b has `if year==2019` (always false for 2013)
* so all tc vars are missing; foreign-currency remittances become missing
gen tc  = 6.9600    if `year'==2019
gen tc2 = 9.4680    if `year'==2019
gen tc3 = 1.0522    if `year'==2019
gen tc4 = 2.9072    if `year'==2019
gen tc5 = 0.0131    if `year'==2019
gen tc6 = 2.4509    if `year'==2019
gen tc7 = 1.08889   if `year'==2019
gen tc8 = 9.5760    if `year'==2019
gen tc9 = 6.9100    if `year'==2019

* (A) Rentas (monthly)
cap rename (s7_01a s7_01b s7_01c s7_01d s7_01eb) A_#, addnumber
if _rc {
	cap rename (s7_01a-s7_01d s7_01eb) A_#, addnumber
}

* (B) Rentas propiedades (monthly)
rename (s7_02a s7_02b s7_02c) B_#, addnumber

* (C) Rentas de capital (annual)
rename (s7_03a s7_03b s7_03c) C_#, addnumber

* (D) Ingresos extraordinarios (annual)
rename (s7_04a s7_04b s7_04c) D_#, addnumber

* (E) Transferencias
* 2013 has only 2 transfer slots (not 3 like 2019)
rename (s7_05a1 s7_05b1) E_#, addnumber
rename (s7_05a2 s7_05b2) Ef_#, addnumber

ds E_*
local x = wordcount("`r(varlist)'")
forval i = 1/`x' {
	freqme E_`i', fvar(Ef_`i') monthly
	replace E_`i' = freqed
}

* (F) Remesas
cap rename (s7_09a s7_10) F_#, addnumber

gen Ff_1 = s7_07

cap gen Ftc_1 = s7_09b
if _rc gen Ftc_1 = ""

freqme F_1, fvar(Ff_1) monthly
replace F_1 = freqed

* 2013 currency codes are STRING: A=Bs, B=Euro, C=USD, D=ARS, E=BRL, F=CLP, G=other
replace F_1 = F_1      if Ftc_1 == "A"
replace F_1 = F_1 * tc2 if Ftc_1 == "B"
replace F_1 = F_1 * tc  if Ftc_1 == "C"
replace F_1 = F_1 * tc3 if Ftc_1 == "D"
replace F_1 = F_1 * tc4 if Ftc_1 == "E"
replace F_1 = F_1 * tc5 if Ftc_1 == "F"
replace F_1 = F_1 * tc6 if Ftc_1 == "G"

* To monthly terms
ds C_* D_*
foreach x in `r(varlist)' {
	replace `x' = `x' / 12
}

* Outlier cap
ds A_* B_* C_* D_* F_*
foreach x in `r(varlist)' {
	replace `x' = . if `x' > 99995
}

* Compute aggregates
egen ysstot  = rowtotal(A_1 A_2 A_3 A_4), m
egen yprotot = rowtotal(B_1 B_2 B_3 C_1 C_2 C_3), m

gen  ytrh_1  = E_1
egen ytrh_2  = rowtotal(E_2), m
egen ytrh_3  = rowtotal(F_1 F_2), m
egen ytrhtot = rowtotal(ytrh_1 ytrh_2 ytrh_3), m

egen ytrgtot = rowtotal(A_5), m
egen yothtot = rowtotal(D_1 D_2 D_3), m
egen ynonjb  = rowtotal(yprotot ysstot ytrhtot ytrgtot), m


*==============================================================================*
*  A6.  HOUSEHOLD INCOME AGGREGATES  (was M3 wrapper)
*==============================================================================*

egen ypertot = rowtotal(yalljb ynonjb), m

bys _idcheck: egen hhyjb = total(yalljb) if hhmember == 1

foreach x in protot sstot trhtot trgtot othtot nonjb {
	bys _idcheck: egen hhy`x' = total(y`x') if hhmember == 1
}

egen hhytot = rowtotal(hhyjb hhynonjb), m

foreach x in jb protot sstot trgtot othtot nonjb {
	gen ypc`x' = hhy`x'
}

gen ypctot = hhytot / hhsize


*==============================================================================*
*  A7.  ETHNIC IDENTITY  (NEW — never in M0-M6)
*==============================================================================*

* Force-destring language/ethnicity variables (may be string after SPSS import)
foreach v in s2_07a s2_07b s2_07c s2_071 s2_072 s2_073 s2_08 s2_09 {
	cap destring `v', replace
}

* Self-identification as indigenous
* 2013: s2_09: 1=pertenece a nación/pueblo indígena, 2=no
cap confirm variable s2_09
if !_rc {
	gen byte eth0 = (s2_09 == 1) if !mi(s2_09)
}
else {
	gen byte eth0 = .
}

* Speaks indigenous language (any of 3 language slots)
* 2013 uses s2_07 prefix; code 6 = Castellano
* After SPSS import, these may be STRING — check and handle
local _eth1_done = 0
cap confirm numeric variable s2_071
if !_rc {
	gen byte _lang1 = (s2_071 != 6 & s2_071 <= 37 & !mi(s2_071))
	gen byte _lang2 = (s2_072 != 6 & s2_072 <= 37 & !mi(s2_072))
	gen byte _lang3 = (s2_073 != 6 & s2_073 <= 37 & !mi(s2_073))
	gen byte eth1 = (_lang1 == 1 | _lang2 == 1 | _lang3 == 1) ///
		if !mi(s2_071)
	drop _lang1 _lang2 _lang3
	local _eth1_done = 1
}
if !`_eth1_done' {
	cap confirm numeric variable s2_07a
	if !_rc {
		gen byte _lang1 = (s2_07a != 6 & s2_07a <= 37 & !mi(s2_07a))
		cap gen byte _lang2 = (s2_07b != 6 & s2_07b <= 37 & !mi(s2_07b))
		if _rc gen byte _lang2 = 0
		cap gen byte _lang3 = (s2_07c != 6 & s2_07c <= 37 & !mi(s2_07c))
		if _rc gen byte _lang3 = 0
		gen byte eth1 = (_lang1 == 1 | _lang2 == 1 | _lang3 == 1) ///
			if !mi(s2_07a)
		drop _lang1 _lang2 _lang3
		local _eth1_done = 1
	}
}
if !`_eth1_done' {
	gen byte eth1 = .
}

* Mother tongue indigenous
* 2013: s2_08; code 6 = Castellano
cap confirm numeric variable s2_08
if !_rc {
	gen byte eth2 = (s2_08 != 6 & s2_08 <= 37 & !mi(s2_08))
}
else {
	gen byte eth2 = .
}

* Composite: number of indigenous criteria met (0-3)
gen byte n_criterios = (eth0 == 1) + (eth1 == 1) + (eth2 == 1) ///
	if !mi(eth0) | !mi(eth1) | !mi(eth2)

gen byte ethF = .
replace ethF = 0 if n_criterios == 0
replace ethF = 1 if n_criterios == 1
replace ethF = 2 if n_criterios == 2
replace ethF = 3 if n_criterios == 3

label define ethF 0 "No indígena" 1 "Indígena nominal (1/3)" ///
	2 "Indígena mixta (2/3)" 3 "Indígena densa (3/3)", replace
label values ethF ethF

drop n_criterios


*==============================================================================*
*  KEEP HARMONIZED + KEY RAW VARIABLES  —  SAVE PERSON TEMPFILE
*==============================================================================*

* Guard: create missing raw vars if they don't exist
foreach v in ylab yprilab yseclab condact yhog niv_ed {
	cap confirm variable `v'
	if _rc gen `v' = .
}

keep ///
	/* A0: identifiers */     version version_date year country ISO ISO_cod ///
	                          region city rural psu strata1 strata2 wt_hh ///
	                          idper idhh _idcheck ///
	/* A0: demographics */    female marital relat hhmember head mother father ///
	                          hhsize hhsize_nf age age_c bdate ///
	/* A1: education */       ed_mod_age literacy math0 enroll attend whyout ///
	                          atschool school preved eduyrs educat educat_ISCED ///
	                          eduyrs_at educat_at ///
	/* A2: labor status */    emppri unemp unemp2 unemp3 outgoing incoming ///
	                          active inactive inactive_p inactive_t actstatus ///
	                          empsec search ///
	                          discour whynsearch whyoutlf whyunemp ///
	                          hsearch1-hsearch7 hsearch9 duratun ///
	/* A2: hours */           phrs shrs tothrs punder under1 under2 ///
	/* A2: occupation */      ocup cob2 cob4 sector caeb2 caeb4 ///
	/* A2: employment */      categ salaried independent admin4 admin3 public ///
	                          taxdesc taxid account contract local ///
	                          firm2size firmsize ///
	/* A2: benefits */        ss_short ss_long afp aguinaldo vacation union ///
	                          tenure tenuresq wexp wexpsq ///
	/* A2: primary income */  ysal1net naysal1net ysal1ben_1-ysal1ben_6 ysal1ben ///
	                          ysal1esp_1-ysal1esp_5 ysal1esp ///
	                          yind1tot nayind1tot yind1net nayind1net yind1fin ///
	                          yprijb nayprijb ///
	/* A2: secondary income */ysal2net naysal2net ysal2ben_1 ysal2ben_2 ysal2ben ///
	                          ysal2esp_1 ysal2esp_2 ysal2esp ///
	                          yind2tot nayind2tot yind2net nayind2net yind2fin ///
	                          ysecjb naysecjb ///
	/* A2: total labor */     yalljb wagepri lnwpri wageall lnwall ///
	/* A3: social protection */ rdig rdig_y bjp bjp_y ///
	                          bja_a bja_a1 bja_a2 bja_a_y bja_a1_y bja_a2_y ///
	                          bja_ytot bja_b bja_b_y rdisc rdisc_y ///
	                          desayuno sprenat sprenat_y ///
	                          rjub rjub_y rben rben_y rinv rinv_y ///
	                          asisfam asisfam_y ///
	/* A4: health */          hcare hcare1-hcare5 ///
	                          pregnat pregnat_num bornalive childalive ///
	                          lastbirth_age ///
	/* A5: non-labor income */ysstot yprotot ytrh_1-ytrh_3 ytrgtot ytrhtot ///
	                          yothtot ynonjb ///
	/* A6: HH aggregates */   ypertot hhyjb hhyprotot hhysstot hhytrhtot ///
	                          hhytrgtot hhyothtot hhynonjb hhytot ///
	                          ypcjb ypcprotot ypcsstot ypctrgtot ypcothtot ///
	                          ypcnonjb ypctot ///
	/* A7: ethnic identity */ eth0 eth1 eth2 ethF ///
	/* raw vars (INE) */      ylab yprilab yseclab condact yhog niv_ed

order year country ISO ISO_cod idhh idper region city rural psu strata* ///
	female marital age age_c, first
order _idcheck, last

compress
tempfile person
save "`person'"

* Supplemental file (for backward compatibility)
savesome _idcheck idper hhmember hhsize age using "$temp/suplemental.dta", replace


*##############################################################################*
*#                                                                            #*
*#        PART B:  DWELLING DATA  (separate import from Vivienda)             #*
*#                                                                            #*
*##############################################################################*

import spss using "$in/BOLIVIA_VIVIENDA_2013.sav", clear
rename *, lower
qui destring _all, replace
ren folio _idcheck

* --- Ownership ---
gen dwtype = s1_01
recode dwtype (1 2=1) (3=2) (4=3) (5=4) (6=5) (*=.)

gen ownhouse = s1_02
recode ownhouse (2 3=1) (1=2) (6=3) (4=4) (5=5) (7=9) (*=.)

* --- Building materials ---
gen dwwall = s1_05
recode dwwall (2=1) (6=2) (1=3) (5=4) (3 4 7=9) (*=.)

gen dwplast = (s1_06 == 1) if !mi(s1_06)

gen dwroof = s1_07
recode dwroof (4=1) (1=2) (3=3) (2=4) (5=9) (*=.)

gen dwfloor = s1_08
recode dwfloor (1=1) (7=2) (5=3) (6=4) (2 3=5) (4 8=9) (*=.)

gen rooms    = s1_22
gen bedrooms = s1_23

* --- Basic services ---
gen water11 = s1_09
recode water11 (1=1) (2=2) (3=3) (4=4) (5=5) (6=6) (7=7) (8=8) (9=9) (10=10) (11=11) (*=.)

recode water11 (1 2=1) (3=2) (4 5 7=3) (6 8=4) (9=5) (10=6) (11=7) (*=.), gen(water7)

gen toilet = s1_11
recode toilet (1=1) (2=2) (3=3) (4=4) (5 6=9) (*=.)

gen hastoilet = (toilet < 5) if !mi(toilet)

gen toiletdrain = s1_12
recode toiletdrain (1=1) (2=2) (3=3) (4=4) (5 6 9=9) (*=.)

gen toiletshare = (s1_13 == 2) if !mi(s1_13)

gen electricity = (s1_14 == 1) if !mi(s1_14)

gen garbdisp = s1_16
recode garbdisp (5 6=1) (2 4=2) (1 3=3) (7=9) (*=.)

gen fuelcook = s1_20
recode fuelcook (6=1) (3=2) (4=3) (1=4) (2 5=9) (7=.) (*=.)

* --- Service expenditures ---
gen expwater    = s1_10 * 12 if s1_10 < 99995
gen expelec     = s1_15 * 12 if s1_15 < 99995
gen expfuelcook = s1_21 * 12 if s1_21 < 99995
gen exptel      = s1_25 * 12 if s1_25 < 99995
gen expcel      = .
gen expint      = .
egen expteltot  = rowtotal(exptel expcel expint), m
egen expbstot   = rowtotal(expwater expelec expfuelcook), m
egen expservtot = rowtotal(expbstot expteltot), m

* --- Rent imputation ---
gen exprent_c   = s1_03 if s1_03 < 99995    // observed rent
gen exprent_e   = s1_04 if s1_04 < 99995    // estimated rent

* Hedonic rent imputation (makec100)
cap makec100
cap gen exprent_f = .

keep _idcheck dwtype ownhouse dwwall dwplast dwroof dwfloor rooms bedrooms ///
	water11 water7 toilet hastoilet toiletdrain toiletshare electricity ///
	garbdisp fuelcook ///
	expwater expelec expfuelcook exptel expcel expint expteltot expbstot ///
	expservtot exprent_f exprent_c exprent_e

compress
tempfile dwelling
save "`dwelling'"


*##############################################################################*
*#                                                                            #*
*#        PART C:  FOOD EXPENDITURE  (separate import)                        #*
*#                                                                            #*
*##############################################################################*

cap confirm file "$in/BOLIVIA_GASTOSALIMENTARIOS_2013.sav"
if !_rc {
	import spss using "$in/BOLIVIA_GASTOSALIMENTARIOS_2013.sav", clear
	rename *, lower
	qui destring _all, replace
	ren folio _idcheck

	gen item = s8_06cod
	recode item (1/9=1) (10/19=2) (20/22=3) (25/29=4) (23/24=5) (45/52=6) ///
		(30/44=7) (53/57=8) (61/63=9) (58/60=10) (64/65=11) (66=12) (*=.)

	* Purchased value (annualized)
	freqme s8_09, fvar(s8_07) yearly exp
	gen va_buy = freqed

	* Self-consumption (annualized)
	freqme s8_12, fvar(s8_10) yearly exp
	gen va_sc = freqed

	* Transfers in-kind (annualized)
	gen va_tr = s8_14 * 12

	* Total
	egen va_tot = rowtotal(va_buy va_sc va_tr), m

	collapse (sum) fexp_1=va_buy fexp_2=va_sc fexp_3=va_tr expfood=va_tot, by(_idcheck)

	* Placeholder expenditure variables
	gen fexp_out = .
	forval i = 1/8 {
		gen expedu_`i' = .
	}
	gen expedutot = .
	forval i = 1/18 {
		gen nfexp_`i' = .
	}
	gen eqexp    = .
	gen expnftot = .
	forval i = 1/5 {
		gen hexp_`i' = .
	}
	gen exphealth = .

	compress
	tempfile expenditure
	save "`expenditure'"
}
else {
	* No food expenditure file — create placeholders
	clear
	gen str20 _idcheck = ""
	gen fexp_1   = .
	gen fexp_2   = .
	gen fexp_3   = .
	gen expfood  = .
	gen fexp_out = .
	forval i = 1/8 {
		gen expedu_`i' = .
	}
	gen expedutot = .
	forval i = 1/18 {
		gen nfexp_`i' = .
	}
	gen eqexp    = .
	gen expnftot = .
	forval i = 1/5 {
		gen hexp_`i' = .
	}
	gen exphealth = .

	compress
	tempfile expenditure
	save "`expenditure'"
}


*##############################################################################*
*#                                                                            #*
*#        PART D:  MERGE & SAVE FINAL DATASET                                #*
*#                                                                            #*
*##############################################################################*

use "`person'", clear

merge m:1 _idcheck using "`dwelling'", nogen
merge m:1 _idcheck using "`expenditure'", nogen

* --- Apply codebook labels ---
cap noisily iecodebook apply using "$cb/M0.xlsx"
cap noisily iecodebook apply using "$cb/M1.xlsx"
cap noisily iecodebook apply using "$cb/M2.xlsx"
cap noisily iecodebook apply using "$cb/M3.xlsx"
cap noisily iecodebook apply using "$cb/M4.xlsx"
cap noisily iecodebook apply using "$cb/M5.xlsx"

compress
save "$temp/`year'.dta", replace

di as result _n "=== UNIFIED HARMONIZATION COMPLETE: `year' ==="
di as result "Output: $temp/`year'.dta"
di as result "Observations: " _N
