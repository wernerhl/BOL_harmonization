clear all
set more off
*==============================================================================*
*  UNIFIED HARMONIZATION — BOLIVIA HOUSEHOLD SURVEY 2012
*  Single do-file: opens each raw file ONCE, produces one harmonized dataset.
*  Replaces M0-M6 modular pipeline.
*==============================================================================*

*------------------------------------------------------------------------------*
*                           WORKING DIRECTORIES
*------------------------------------------------------------------------------*

local year      2012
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

global in       "${data}/`year'/bd32/"
global out      "${path}/_out"
global log      "${path}/_log"
global temp     "${path}/_temp"
global cb       "${path}/_codebook"

adopath + "$path/_ado"

global country      "`country'"
global ISO_alpha    "BOL"
global ISO_num      "068"
global version      "Beta 8"

* Verify data path — try main path first, then fallback to _data(raw)
cap confirm file "${data}/`year'/bd32/BOLIVIA_PERSONAS_2012.sav"
if _rc {
	cap confirm file "${data}/_data(raw)/`year'/bd32/BOLIVIA_PERSONAS_2012.sav"
	if !_rc {
		global in "${data}/_data(raw)/`year'/bd32/"
	}
	else {
		global in "$path/_data(raw)/`year'/bd32/"
	}
}


*##############################################################################*
*#                                                                            #*
*#        PART A:  PERSON-LEVEL DATA  (single import)                         #*
*#                                                                            #*
*##############################################################################*

import spss using "$in/BOLIVIA_PERSONAS_2012.sav", clear
qui destring _all, replace

ren folio _idcheck
ren nro1a idper

gen age = s1_04 if s1_04 < 100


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
gen region  = departamento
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
gen female = (s1_03==2) if !mi(s1_03)

cap drop marital
gen marital = s1_13
recode marital (2=1) (3=2) (1=3) (4 5=4) (6=5) (*=.)

* Date of birth
gen _d1 = s1_05b   // month
gen _d2 = s1_05a   // day
gen _d3 = s1_05c   // year
gen bdate = mdy(_d1, _d2, _d3)
format bdate %td
drop _d1 _d2 _d3

* Computed age
personage bdate, currdate(mdy(11,30,`year')) gen(age_c)

* --- Household relationships ---
cap drop relat
gen relat = s1_08
recode relat (1=1) (2=2) (3=3) (6=4) (8=5) (4=6) (5 7 9=7) (11=8) (10 12=9) (*=.)

recode relat (1/7=1) (8/9=0) (*=.), gen(hhmember)
recode relat (1=1) (2/9=0) (*=.), gen(head)

cap gen mother = s1_09c if s1_09c < 20
cap gen father = s1_09b if s1_09b < 20

bys idhh: egen hhsize    = total(hhmember)
bys idhh:  gen hhsize_nf = _N


*==============================================================================*
*  A1.  EDUCATION  (was M2)
*==============================================================================*

gen ed_mod_age = 4
gen literacy   = (s4_01==1) if !mi(s4_01)
gen math0      = .
gen enroll     = (s4_04==1) if !mi(s4_04) & (age >= ed_mod_age)
gen attend     = (s4_12==1) if !mi(s4_12) & enroll == 1

gen whyout     = s4_13 if enroll == 1
recode whyout (1=1) (2=2) (4=3) (5=4) (9=5) (3=6) (6 7 8 10=8) (*=.)

gen atschool = (enroll==1 & attend==1) if !mi(enroll) & (age >= ed_mod_age)
replace atschool = 1 if whyout == 1 & enroll == 1

gen school = s4_10 if atschool == 1
recode school (1 2=1) (3=2)

* Previous education years
eduvars if age > ed_mod_age, preved level(s4_03a) grade(s4_03b) year(`year')

* Current education years
eduvars if age > ed_mod_age, eduyrs level(s4_02a) grade(s4_02b) year(`year')
local level = r(level)

* Education category (12-cat for 2012 — education level codes 28-37)
gen educat = .
replace educat = 0  if (eduyrs==0 & `level'==11)
replace educat = 1  if (eduyrs==0 & `level'==12)
replace educat = 2  if (eduyrs==0 & `level'==13)
replace educat = 3  if (eduyrs>=1 & eduyrs<6)
replace educat = 4  if (eduyrs==6)
replace educat = 5  if (eduyrs>=7 & eduyrs<12)
replace educat = 6  if (eduyrs==12)
replace educat = 7  if (`level'==28)                                // Normalista
replace educat = 8  if (`level'==26 | `level'==34 | `level'==35)    // Tecnica
replace educat = 9  if (`level'==29 | `level'==30)                  // Universitaria (pregrado)
replace educat = 10 if (`level'==31 | `level'==32 | `level'==33)    // Postgrado
replace educat = 11 if (`level'==36)                                // Mil/Pol/Formacion artistica
replace educat = 12 if (`level'==37)                                // Otro

* ISCED mapping
gen educat_ISCED = .
replace educat_ISCED = 0 if (eduyrs==0  & `level'==13)
replace educat_ISCED = 1 if (eduyrs>=1  & eduyrs<=6)
replace educat_ISCED = 2 if (eduyrs>=7  & eduyrs<=8)
replace educat_ISCED = 3 if (eduyrs>=9  & eduyrs<12)
replace educat_ISCED = 5 if  educat == 8
replace educat_ISCED = 6 if  educat == 7 | educat == 9 | `level'==31
replace educat_ISCED = 7 if  `level' == 32
replace educat_ISCED = 8 if  `level' == 33

* Currently enrolled level (age < 21)
eduvars if age < 21, eduyrs_at level(s4_05a) grade(s4_05b) year(`year')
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
gen worked_7a = (s5_01==1) if !mi(s5_01)

gen worked_7b = s5_02
recode worked_7b (1/6=1) (7=0) (*=.)

gen abscent   = s5_03
recode abscent (1/7=1) (8=0) (*=.)

gen available = (s5_04==1) if !mi(s5_04)
gen search    = (s5_05==1) if !mi(s5_05)
gen foundjob  = (s5_15==1) if !mi(s5_15)
gen waiting   = (s5_15==2) if !mi(s5_15)
egen flag_discour = anymatch(s5_15) if !mi(s5_15), v(3 4 5)
gen wkbefore  = (s5_07==1) if !mi(s5_07)
gen wkbefore2 = (s5_58==1) if !mi(s5_58)

* Activity condition (creates emppri, unemp, unemp2, unemp3, etc.)
condact, workage(14)

cap gen empsec = (s5_40==1) if emppri==1
if _rc gen empsec = .

* --- Search activity ---
* 2012 uses s5_06_1, s5_06_2, s5_06_3
cap confirm variable s5_06_1
if !_rc {
	local i = 1
	local var s5_06
	foreach x in _1 _2 _3 {
		cap drop search_desc`i'
		gen search_desc`i' = `var'`x'
		recode search_desc`i' (1=1) (2=2) (3=3) (4=4) (5=5) (6=6) (7=9) (*=.)
		local ++i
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

gen whyoutlf = s5_14
recode whyoutlf (1=1) (2=2) (3 5=3) (4=4) (6=9)

gen whyunemp = s5_57
recode whyunemp (1=1) (2=2) (3=3) (4=4) (5=5) (6=6) (7=7) (8=8) (9=9) (*=.)
replace whyunemp = . if wkbefore == 0 | (mi(wkbefore) & wkbefore2 == 0)

gen     duratun = s5_13a / 52 if s5_13b == 2   // weeks->months
replace duratun = s5_13a / 12 if s5_13b == 4   // months
replace duratun = s5_13a      if s5_13b == 8   // years

* --- Worked hours ---
gen days1  = s5_29
gen hours1 = s5_29h

cap gen days2  = s5_46a
if _rc gen days2 = .

cap gen hours2 = s5_46b1
if _rc gen hours2 = .

whrs, nonzero

* --- Underemployment ---
gen punder = (s5_53==1 & s5_54==1) if emppri == 1
gen under1 = (punder==1 & tothrs<=30) if emppri == 1
gen under2 = (tothrs<=30) if emppri == 1
gen whyunder = s5_56

* --- Occupation codes (COB/ISCO) ---
cap confirm variable cods5_16a
if !_rc {
	rename cods5_16a s06b_11a_cod
}
else {
	cap confirm variable s06b_11a_cod
	if _rc {
		cap ren s5_16a s06b_11a_cod
	}
}
isco if emppri == 1, codvar(s06b_11a_cod) iso(BOL) version(08)

* --- Activity codes (CAEB/ISIC) ---
cap confirm variable cods5_17a
if !_rc {
	rename cods5_17a s06b_12a_cod
}
else {
	cap confirm variable s06b_12a_cod
	if _rc {
		cap ren s5_17a s06b_12a_cod
	}
}
isic if emppri == 1, codvar(s06b_12a_cod) iso(BOL) version(08)

* --- Employment category ---
local cvar s5_21
gen categ = .
replace categ = 1 if inlist(`cvar', 4, 5)    // patron/employer
replace categ = 2 if inlist(`cvar', 3)        // cuenta propia
replace categ = 3 if inlist(`cvar', 6)        // cooperativista
replace categ = 4 if inlist(`cvar', 1, 2)     // obrero/empleado
replace categ = 5 if inlist(`cvar', 8)        // trabajador domestico
replace categ = 6 if inlist(`cvar', 7)        // familiar no remunerado
replace categ = . if emppri != 1

egen salaried    = anymatch(`cvar'), v(1 2 4 8)
replace salaried = . if emppri != 1

egen independent    = anymatch(`cvar'), v(3 5 6)
replace independent = . if emppri != 1

* --- Firm admin type ---
gen admin4 = s5_22 if emppri == 1
recode admin4 (1=1) (2=2) (4=3) (*=.), gen(admin3)

gen public = (admin3 == 1) if !mi(admin3)

gen taxdesc  = s5_25 if emppri == 1
recode taxdesc (1=1) (2=2) (3 4 5=3) (6=.) (*=.)

gen taxid    = (taxdesc == 1) if emppri != . & !mi(taxdesc)
gen account  = .

gen contract = s5_28 if emppri == 1
recode contract (1=1) (2=2) (3=3) (4=4) (*=.)

gen local    = s5_26 if emppri == 1

gen firm2size = s5_27 if emppri == 1 & s5_27 < 88000
gen firmsize  = firm2size
recode firmsize (1/4=1) (5/9=2) (10/14=3) (15/19=4) (20/49=5) (50/99=6) (100/20000=7) (*=8)

* --- Benefits ---
gen ss_short = (s5_35b==1) if !mi(s5_35b) & emppri == 1

cap gen afp = (s5_59b==1) if !mi(s5_59b)
if _rc gen afp = .

gen ss_long = .

cap gen aguinaldo = (s5_32b > 0) if !mi(s5_32b) & emppri == 1
if _rc gen aguinaldo = .

gen vacation = (s5_35a==1) if !mi(s5_35a) & emppri == 1

cap gen union = (s5_59a==1) if !mi(s5_59a)
if _rc gen union = .

* --- Tenure ---
gen     tenure = s5_19a / 52 if s5_19b == 2
replace tenure = s5_19a / 12 if s5_19b == 4
replace tenure = s5_19a      if s5_19b == 8
gen tenuresq = tenure * tenure

gen     wexp = s5_20a / 52 if s5_20b == 2
replace wexp = s5_20a / 12 if s5_20b == 4
replace wexp = s5_20a      if s5_20b == 8
gen wexpsq = wexp * wexp

* --- Primary salaried income ---
freqme s5_31a, fvar(s5_31b) wdays(days1) monthly m
gen ysal1net = freqed

gen naysal1net = mi(ysal1net) if emppri == 1
replace naysal1net = 1 if ysal1net == 0
replace naysal1net = . if emppri != 1 | (emppri == 1 & salaried != 1)

* Extra income components
gen ysal1ben_1 = s5_32a if s5_32a < 99995
replace ysal1ben_1 = ysal1ben_1 / 12

gen ysal1ben_2 = s5_32b if s5_32b < 99995
replace ysal1ben_2 = ysal1ben_2 / 12

freqme s5_33a1, fvar(s5_33a2) wdays(days1) monthly m mcut(99995)
cap gen ysal1ben_3 = freqed
if _rc gen ysal1ben_3 = .

freqme s5_33b1, fvar(s5_33b2) wdays(days1) monthly m mcut(99995)
cap gen ysal1ben_4 = freqed
if _rc gen ysal1ben_4 = .

* Subsidio de lactancia (minwage = 1000 for 2012)
cap gen ysal1ben_5 = (s5_34a2 * 1000) / 12 if s5_34a1 == 1
if _rc gen ysal1ben_5 = .

* Bono de natalidad (minwage = 1000 for 2012)
cap gen ysal1ben_6 = 1000 / 12 if s5_34b == 1
if _rc gen ysal1ben_6 = .

egen ysal1ben = rowtotal(ysal1ben_1 ysal1ben_2 ysal1ben_4 ysal1ben_5 ysal1ben_6), m

* In-kind income
freqme s5_36a3, fvar(s5_36a2) wdays(days1) monthly m mcut(99995)
cap gen ysal1esp_1 = freqed
if _rc gen ysal1esp_1 = .

freqme s5_36b3, fvar(s5_36b2) wdays(days1) monthly m mcut(99995)
cap gen ysal1esp_2 = freqed
if _rc gen ysal1esp_2 = .

freqme s5_36c3, fvar(s5_36c2) wdays(days1) monthly m mcut(99995)
cap gen ysal1esp_3 = freqed
if _rc gen ysal1esp_3 = .

freqme s5_36d3, fvar(s5_36d2) wdays(days1) monthly m mcut(99995)
cap gen ysal1esp_4 = freqed
if _rc gen ysal1esp_4 = .

freqme s5_36e3, fvar(s5_36e2) wdays(days1) monthly m mcut(99995)
cap gen ysal1esp_5 = freqed
if _rc gen ysal1esp_5 = .

egen ysal1esp = rowtotal(ysal1esp_1-ysal1esp_5), m

* --- Primary independent income ---
freqme s5_37a, fvar(s5_37b) wdays(days1) monthly m
cap gen yind1tot = freqed
if _rc gen yind1tot = .

gen nayind1tot = mi(yind1tot) if emppri == 1
replace nayind1tot = 1 if yind1tot == 0
replace nayind1tot = . if emppri != 1 | (emppri == 1 & independent != 1)

freqme s5_39a, fvar(s5_39b) wdays(days1) monthly m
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
freqme s5_48a, fvar(s5_48b) wdays(days2) monthly m
cap gen ysal2net = freqed
if _rc gen ysal2net = .

gen naysal2net = mi(ysal2net) if empsec == 1
replace naysal2net = 1 if ysal2net == 0
replace naysal2net = . if empsec != 1 | (empsec == 1 & !inlist(s5_43, 3, 4, 5))

cap gen ysal2ben_1 = s5_49a2 if s5_49a2 < 99995
if _rc gen ysal2ben_1 = .
replace ysal2ben_1 = ysal2ben_1 / 12

gen ysal2ben_2 = .
egen ysal2ben = rowtotal(ysal2ben_1 ysal2ben_2), m

cap gen ysal2esp_1 = s5_49b2 if s5_49b2 < 99995
if _rc gen ysal2esp_1 = .
replace ysal2esp_1 = ysal2esp_1 / 12

cap gen ysal2esp_2 = s5_49c2 if s5_49c2 < 99995
if _rc gen ysal2esp_2 = .
replace ysal2esp_2 = ysal2esp_2 / 12

egen ysal2esp = rowtotal(ysal2esp_1 ysal2esp_2), m

* --- Secondary independent income ---
freqme s5_50a, fvar(s5_50b) wdays(days2) monthly m
cap gen yind2tot = freqed
if _rc gen yind2tot = .

gen nayind2tot = mi(yind2tot) if empsec == 1
replace nayind2tot = 1 if yind2tot == 0
replace nayind2tot = . if yind2tot != 1 | (empsec == 1 & !inlist(s5_43, 1, 2, 7))

freqme s5_52a, fvar(s5_52b) wdays(days2) monthly m
cap gen yind2net = freqed
if _rc gen yind2net = .

gen nayind2net = mi(yind2net) if empsec == 1
replace nayind2net = 1 if yind2net == 0
replace nayind2net = . if yind2net != 1 | (empsec == 1 & !inlist(s5_43, 1, 2, 7))

gen yind2fin = yind2net

* --- Secondary job total ---
egen ysecjb = rowtotal(ysal2net ysal2ben ysal2esp) if inlist(s5_43, 1, 2, 4, 8), m
replace ysecjb = yind2fin if inlist(s5_43, 3, 5, 6)
replace ysecjb = 0        if inlist(s5_43, 7)

gen naysecjb = 0 if empsec == 1
replace naysecjb = 1 if naysal2net == 1 | nayind2net == 1
replace naysecjb = 1 if (ysecjb == 0 & empsec == 1 & !inlist(s5_43, 6))

* --- Total labor income ---
egen yalljb = rowtotal(yprijb ysecjb), m

gen wagepri = yprijb / (phrs * 4.3)
gen lnwpri  = ln(wagepri)
gen wageall = yalljb / (tothrs * 4.3)
gen lnwall  = ln(wageall)


*==============================================================================*
*  A3.  SOCIAL PROTECTION  (was M4)
*  NOTE: runs BEFORE non-labor income because M3b renames s6_ variables
*==============================================================================*

* --- Renta Dignidad ---
cap gen rdig = (s6_01ea == 1) if !mi(s6_01ea)
if _rc gen rdig = .

cap gen rdig_y = s6_01eb if rdig == 1
if _rc gen rdig_y = .

* --- Bono Juancito Pinto ---
cap gen bjp = (s4_08 == 1) if !mi(s4_08)
if _rc gen bjp = .
gen bjp_y = 200 / 12 if bjp == 1

* --- Bono Juana Azurduy ---
* Not available in 2012
gen bja_a1 = .
gen bja_a2 = .
gen bja_a  = .
gen bja_a1_y = .
gen bja_a2_y = .
gen bja_a_y  = .
gen bja_b    = .
gen bja_b_y  = .
gen bja_ytot = .

* --- Renta por discapacidad ---
* Not available in 2012
gen rdisc   = .
gen rdisc_y = .

* --- In-kind transfers ---
cap gen desayuno = (s4_07 == 1) if !mi(s4_07)
if _rc gen desayuno = .

gen sprenat   = .
gen sprenat_y = .

* --- Other rents ---
gen rjub_y = s6_01a if s6_01a < 99995
gen rjub   = (rjub_y > 0) if !mi(rjub_y)

gen rben_y = s6_01b if s6_01b < 99995
gen rben   = (rben_y > 0) if !mi(rben_y)

gen rinv_y = s6_01c if s6_01c < 99995
gen rinv   = (rinv_y > 0) if !mi(rinv_y)

freqme s6_05a1, fvar(s6_05a2) monthly m mcut(99995)
gen asisfam_y = freqed
gen asisfam   = (asisfam_y > 0) if !mi(asisfam_y)


*==============================================================================*
*  A4.  HEALTH & FECUNDITY  (was M5)
*==============================================================================*

gen hcare = (s3_24a != 7) if !mi(s3_24a)

cap drop aux1 aux2
gen aux1 = s3_24a
gen aux2 = s3_24b

foreach x of varlist aux1 aux2 {
	recode `x'  1=1  2=2  2=3  2=4  2=5  *=.
}
forval i = 1/5 {
	egen hcare`i' = anymatch(aux1 aux2), v(`i')
	replace hcare`i' = . if hcare != 1
}
drop aux1 aux2

cap gen pregnat = s3_13a if age >= 13
if _rc gen pregnat = .
recode pregnat (1=1) (2=2) (3=3) (*=.)

cap gen pregnat_num = s3_13b if pregnat == 1 | pregnat == 2
if _rc gen pregnat_num = .

cap gen bornalive = s3_14 if pregnat == 1 | pregnat == 2
if _rc gen bornalive = .

gen childalive = .

* Last birth age (months)
cap confirm variable s3_15a
if !_rc {
	cap drop _day _fdate
	gen _day   = 1
	gen _fdate = mdy(s3_15a, _day, s3_15b)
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
*  NOTE: runs AFTER M4 because this section renames s6_ variables
*==============================================================================*

* Exchange rates for 2012
gen tc  = 6.9600    // USD
gen tc2 = 8.8998    // Euro
gen tc3 = 1.4199    // Peso argentino
gen tc4 = 3.2687    // Real
gen tc5 = 0.0143    // Peso chileno
gen tc6 = 2.6589    // Sol
gen tc7 = 1.08889   // Bolivar
gen tc8 = 11.0024   // Libra
gen tc9 = 6.9100    // Peso cubano

* (A) Rentas (monthly)
cap rename (s6_01a s6_01b s6_01c s6_01d s6_01eb) A_#, addnumber

* (B) Rentas propiedades (monthly)
rename (s6_02a s6_02b s6_02c) B_#, addnumber

* (C) Rentas de capital (annual)
rename (s6_03a s6_03b s6_03c) C_#, addnumber

* (D) Ingresos extraordinarios (annual — only 3 vars in 2012)
rename (s6_04a s6_04b s6_04c) D_#, addnumber

* (E) Transferencias (2012 has only 2 components)
rename (s6_05a1 s6_05b1) E_#, addnumber
rename (s6_05a2 s6_05b2) Ef_#, addnumber

ds E_*
local x = wordcount("`r(varlist)'")
forval i = 1/`x' {
	freqme E_`i', fvar(Ef_`i') monthly
	replace E_`i' = freqed
}

* (F) Remesas
cap rename (s6_09a) F_#, addnumber

gen Ff_1 = s6_07

cap gen Ftc_1 = s6_09b
if _rc gen Ftc_1 = ""

freqme F_1, fvar(Ff_1) monthly
replace F_1 = freqed

* 2012 remittance currency uses STRING codes: A=Bs, B=Euro, C=USD, D=ArgPeso, E=Real, F=ChPeso, G=Other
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
egen ysstot  = rowtotal(A_1-A_4), m
egen yprotot = rowtotal(B_1-B_3 C_1-C_3), m

gen  ytrh_1  = E_1
egen ytrh_2  = rowtotal(E_2), m
egen ytrh_3  = rowtotal(F_1), m
egen ytrhtot = rowtotal(ytrh_1 ytrh_2 ytrh_3), m

egen ytrgtot = rowtotal(A_5), m
egen yothtot = rowtotal(D_1-D_3), m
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
foreach v in s1_11a s1_11b s1_11c s1_11_1 s1_11_2 s1_11_3 s1_12 s1_10 {
	cap destring `v', replace
}

* Self-identification as indigenous
* 2012: s1_10 = Pertenece a nacion/pueblo indigena? 1=si, 2=no
cap confirm variable s1_10
if !_rc {
	gen byte eth0 = (s1_10 == 1) if !mi(s1_10)
}
else {
	gen byte eth0 = .
}

* Speaks indigenous language (any of language slots)
* 2012: s1_11a, s1_11b, s1_11c (or s1_11_1, s1_11_2, s1_11_3)
* Code 6 = Castellano; codes <= 37 are indigenous
cap confirm variable s1_11a
if !_rc {
	gen byte _lang1 = (s1_11a != 6 & s1_11a <= 37 & !mi(s1_11a))
	cap gen byte _lang2 = (s1_11b != 6 & s1_11b <= 37 & !mi(s1_11b))
	if _rc gen byte _lang2 = 0
	cap gen byte _lang3 = (s1_11c != 6 & s1_11c <= 37 & !mi(s1_11c))
	if _rc gen byte _lang3 = 0
	gen byte eth1 = (_lang1 == 1 | _lang2 == 1 | _lang3 == 1) ///
		if !mi(s1_11a)
	drop _lang1 _lang2 _lang3
}
else {
	cap confirm variable s1_11_1
	if !_rc {
		gen byte _lang1 = (s1_11_1 != 6 & s1_11_1 <= 37 & !mi(s1_11_1))
		cap gen byte _lang2 = (s1_11_2 != 6 & s1_11_2 <= 37 & !mi(s1_11_2))
		if _rc gen byte _lang2 = 0
		cap gen byte _lang3 = (s1_11_3 != 6 & s1_11_3 <= 37 & !mi(s1_11_3))
		if _rc gen byte _lang3 = 0
		gen byte eth1 = (_lang1 == 1 | _lang2 == 1 | _lang3 == 1) ///
			if !mi(s1_11_1)
		drop _lang1 _lang2 _lang3
	}
	else {
		gen byte eth1 = .
	}
}

* Mother tongue indigenous
* 2012: s1_12 — code 6 = Castellano
cap confirm variable s1_12
if !_rc {
	gen byte eth2 = (s1_12 != 6 & s1_12 <= 37 & !mi(s1_12))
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

label define ethF 0 "No indigena" 1 "Indigena nominal (1/3)" ///
	2 "Indigena mixta (2/3)" 3 "Indigena densa (3/3)", replace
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
	/* raw vars (INE) */      ylab yprilab yseclab condact yhog niv_ed*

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

import spss using "$in/BOLIVIA_VIVIENDA_2012.sav", clear
qui destring _all, replace
ren folio _idcheck

* --- Ownership ---
gen dwtype = s8_01
recode dwtype (1/2=1) (3=2) (4=3) (5=4) (6=5) (*=.)

gen ownhouse = s8_02
recode ownhouse (2 3=1) (1=2) (6=3) (4=4) (5=5) (7=9) (*=.)

* --- Building materials ---
gen dwwall = s8_05
recode dwwall (2=1) (6=2) (1=3) (5=4) (3 4 7=9) (*=.)

gen dwplast = (s8_06 == 1) if !mi(s8_06)

gen dwroof = s8_07
recode dwroof (4=1) (1=2) (3=3) (2=4) (5=9) (*=.)

gen dwfloor = s8_08
recode dwfloor (1=1) (7=2) (5=3) (6=4) (2 3=5) (4 8=9) (*=.)

gen rooms    = s8_22
gen bedrooms = s8_23

* --- Basic services ---
gen water11 = s8_09
recode water11 (1=1) (2=2) (3=3) (4=4) (5=5) (7=6) (6=7) (8=8) (10=9) (11=10) (9 12=11) (*=.)

recode water11 (1/2=1) (3=2) (4 5 7=3) (6 8=4) (9=5) (10=6) (11=7) (*=.), gen(water7)

gen toilet = s8_11
recode toilet (1=1) (2=2) (3=3) (4=4) (5 6=9) (*=.)

gen hastoilet = (toilet < 5) if !mi(toilet)

gen toiletdrain = s8_12
recode toiletdrain (1=1) (2=2) (3=3) (4=4) (5 6=9) (*=.)

gen toiletshare = (s8_13 == 2) if !mi(s8_13)

gen electricity = (s8_14 == 1) if !mi(s8_14)

gen garbdisp = s8_16
recode garbdisp (5 6=1) (2 4=2) (1 3=3) (7=9) (*=.)

gen fuelcook = s8_20
recode fuelcook (7=1) (4=2) (5=3) (1=4) (2 3=9) (8=.) (*=.)

* --- Service expenditures ---
gen expwater    = s8_10 * 12
gen expelec     = s8_15 * 12
gen expfuelcook = s8_21 * 12
gen exptel      = s8_27 * 12
gen expcel      = .
gen expint      = .
egen expteltot  = rowtotal(exptel expcel expint), m
egen expbstot   = rowtotal(expwater expelec expfuelcook), m
egen expservtot = rowtotal(expbstot expteltot), m

* --- Rent imputation ---
gen exprent_c   = s8_03    // observed rent
gen exprent_e   = s8_04    // estimated rent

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

import spss using "$in/BOLIVIA_GASTOSALIMENTARIOS_2012.sav", clear
qui destring _all, replace
ren folio _idcheck

gen item = s7_04cod
recode item (1/9=1) (10/19=2) (20/22=3) (25/29=4) (23/24=5) (45/52=6) ///
	(30/44=7) (53/57=8) (61/63=9) (58/60=10) (64/65=11) (66=12) (*=.)

* Purchased value (annualized)
freqme s7_07, fvar(s7_05) yearly exp
gen va_buy = freqed

* Self-consumption (annualized)
freqme s7_10, fvar(s7_08) yearly exp
gen va_sc = freqed

* Transfers in-kind (annualized)
gen va_tr = s7_12 * 12

* Total
egen va_tot = rowtotal(va_buy va_sc va_tr), m

collapse (sum) fexp_1=va_buy fexp_2=va_sc fexp_3=va_tr expfood=va_tot, by(_idcheck)

* Placeholder expenditure variables (not available in this simplified version)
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
