clear all
set more off
*==============================================================================*
*  UNIFIED HARMONIZATION — BOLIVIA HOUSEHOLD SURVEY 2016
*  Single do-file: opens each raw file ONCE, produces one harmonized dataset.
*  Replaces M0-M6 modular pipeline.
*  NOTE: 2016 has NO food/non-food expenditure data (all set to missing).
*==============================================================================*

*------------------------------------------------------------------------------*
*                           WORKING DIRECTORIES
*------------------------------------------------------------------------------*

local year      2016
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

global in       "${data}/`year'/bd39/"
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
cap confirm file "${data}/`year'/bd39/EH2016_Persona.sav"
if _rc {
	global in "$path/_data(raw)/`year'/bd39/"
}


*##############################################################################*
*#                                                                            #*
*#        PART A:  PERSON-LEVEL DATA  (single import)                         #*
*#                                                                            #*
*##############################################################################*

import spss using "$in/EH2016_Persona.sav", clear
qui destring _all, replace

ren folio _idcheck
ren nro   idper

gen age = s02a_03 if s02a_03 < 100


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
gen region  = depto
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
gen female = (s02a_02==2) if !mi(s02a_02)

cap drop marital
gen marital = s02a_10
recode marital (2=1) (3=2) (1=3) (4 5=4) (6=5) (*=.)

* Date of birth
gen _d1 = s02a_04b   // month
gen _d2 = s02a_04a   // day
gen _d3 = s02a_04c   // year
gen bdate = mdy(_d1, _d2, _d3)
format bdate %td
drop _d1 _d2 _d3

* Computed age
personage bdate, currdate(mdy(11,30,`year')) gen(age_c)

* --- Household relationships ---
cap drop relat
gen relat = s02a_05
recode relat (1=1) (2=2) (3 4=3) (7=4) (9=5) (5=6) (6 8 10=7) (12=8) (11 13=9) (*=.)

recode relat (1/7=1) (8/9=0) (*=.), gen(hhmember)
recode relat (1=1) (2/9=0) (*=.), gen(head)

cap gen mother = s02a_06c if s02a_06c < 20
cap gen father = s02a_06b if s02a_06b < 20

bys idhh: egen hhsize    = total(hhmember)
bys idhh:  gen hhsize_nf = _N


*==============================================================================*
*  A1.  EDUCATION  (was M2)
*==============================================================================*

gen ed_mod_age = 4
gen literacy   = (s05a_01==1) if !mi(s05a_01)
gen math0      = (s05a_01a==1) if !mi(s05a_01a)
gen enroll     = (s05a_05==1) if !mi(s05a_05) & (age >= ed_mod_age)
gen attend     = (s05b_10==1) if enroll == 1
gen whyout     = s05b_11 if enroll == 1

recode whyout (1 2=1) (5=2) (3=3) (6=4) (4 10=5) (11 12=6) (7 8 9 13 14=8) (*=.)
replace whyout = 1 if s05b_11a == 1 & enroll == 1 & (age >= ed_mod_age)

gen atschool = (enroll==1 & attend==1) if !mi(enroll) & (age >= ed_mod_age)
replace atschool = 1 if whyout == 1 & enroll == 1

gen school = s05a_09 if atschool == 1
recode school  1=1  2=2

* Previous education years
eduvars if age > ed_mod_age, preved level(s05a_03a) grade(s05a_03b) year(`year')

* Current education years
eduvars if age > ed_mod_age, eduyrs level(s05a_02a) grade(s05a_02b) year(`year')
local level = r(level)

* Education category (12-cat for 2016)
gen educat = .
replace educat = 0  if (eduyrs==0 & `level'==11)
replace educat = 1  if (eduyrs==0 & `level'==12)
replace educat = 2  if (eduyrs==0 & `level'==13)
replace educat = 3  if (eduyrs>=1 & eduyrs<6)
replace educat = 4  if (eduyrs==6)
replace educat = 5  if (eduyrs>=7 & eduyrs<12)
replace educat = 6  if (eduyrs==12)
replace educat = 7  if (`level'==71)
replace educat = 8  if (`level'==76 | `level'==77 | `level'==79)
replace educat = 9  if (`level'==72)
replace educat = 10 if (`level'==73 | `level'==74 | `level'==75)
replace educat = 11 if (`level'==78)
replace educat = 12 if (`level'==80)

* ISCED mapping
gen educat_ISCED = .
replace educat_ISCED = 0 if (eduyrs==0  & `level'==13)
replace educat_ISCED = 1 if (eduyrs>=1  & eduyrs<=6)
replace educat_ISCED = 2 if (eduyrs>=7  & eduyrs<=8)
replace educat_ISCED = 3 if (eduyrs>=9  & eduyrs<12)
replace educat_ISCED = 5 if  educat == 8
replace educat_ISCED = 6 if  educat == 7 | educat == 9 | `level' == 73
replace educat_ISCED = 7 if  `level' == 74
replace educat_ISCED = 8 if  `level' == 75

* Currently enrolled level (age < 21)
eduvars if age < 21, eduyrs_at level(s05a_06a) grade(s05a_06b) year(`year')
local level = r(level)

gen educat_at = .
replace educat_at = 0 if `level' == 13
replace educat_at = 1 if `level' == 41
replace educat_at = 2 if `level' == 42


*==============================================================================*
*  A2.  LABOR & INCOME  (was M3a)
*==============================================================================*

* --- Labor participation ---
gen svyage    = 7
gen worked_7a = (s06a_01==1) if !mi(s06a_01)

gen worked_7b = s06a_02
recode worked_7b (1/7=1) (8=0) (*=.)

gen abscent   = s06a_03
recode abscent (1/9=1) (10=0) (*=.)

gen available = (s06a_04==1) if !mi(s06a_04)
gen search    = (s06a_05==1) if !mi(s06a_05)
gen foundjob  = (s06a_10==1) if !mi(s06a_10)
gen waiting   = (s06a_10==2) if !mi(s06a_10)
egen flag_discour = anymatch(s06a_10) if !mi(s06a_10), v(3 4 5)
gen wkbefore  = (s06a_07==1) if !mi(s06a_07)
gen wkbefore2 = (s06h_58==1) if !mi(s06h_58)

* Activity condition (creates emppri, unemp, unemp2, unemp3, etc.)
condact, workage(14)

cap gen empsec = (s06e_40==1) if emppri==1
if _rc gen empsec = .

* --- Search activity ---
cap confirm variable s06a_06aa
if !_rc {
	gen hsearch1 = (s06a_06aa == 1 | s06a_06aa == 2) if !mi(s06a_06aa)
	gen hsearch2 = (s06a_06ab == 3) if !mi(s06a_06ab)
	gen hsearch3 = (s06a_06ac == 4) if !mi(s06a_06ac)
	gen hsearch4 = (s06a_06aa == 6 | s06a_06ab == 6 | s06a_06ac == 6) if !mi(s06a_06aa)
	gen hsearch5 = (s06a_06aa == 7 | s06a_06ab == 7 | s06a_06ac == 7) if !mi(s06a_06aa)
	gen hsearch6 = (s06a_06aa == 5 | s06a_06ab == 5 | s06a_06ac == 5 | ///
	                s06a_06aa == 8 | s06a_06ab == 8 | s06a_06ac == 8) if !mi(s06a_06aa)
	gen hsearch7 = (s06a_06aa == 9 | s06a_06ab == 9 | s06a_06ac == 9) if !mi(s06a_06aa)
	gen hsearch9 = (s06a_06aa == 10 | s06a_06ab == 10 | s06a_06ac == 10) if !mi(s06a_06aa)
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

gen whyoutlf = s06a_09
recode whyoutlf (1=1) (2=2) (3 5=3) (4=4) (6=9)

gen whyunemp = s06h_57
gen duratun_m = s06a_08a
gen duratun_u = s06a_08b
gen     duratun = duratun_m / 4  if duratun_u == 2  // weeks->months
replace duratun = duratun_m      if duratun_u == 4  // months
replace duratun = duratun_m * 12 if duratun_u == 8  // years->months
drop duratun_m duratun_u

* --- Worked hours ---
gen days1  = s06b_22
gen hours1 = s06b_23aa

cap gen days2  = s06f_45
if _rc gen days2 = .

cap gen hours2 = s06f_46a
if _rc gen hours2 = .

whrs, nonzero

* --- Underemployment ---
gen punder = (s06h_53==1 & s06h_54==1) if emppri == 1
gen under1 = (tothrs <= 30) if emppri == 1
gen under2 = (tothrs <= 30) if emppri == 1
gen whyunder = s06h_56

* --- Occupation codes (COB/ISCO) ---
cap confirm variable s06b_11a_cod
if !_rc {
	* already named correctly -- no rename needed
}
else {
	cap ren s06b_11acod s06b_11a_cod
	if _rc cap ren s06b_11a s06b_11a_cod
}
isco if emppri == 1, codvar(s06b_11a_cod) iso(BOL) version(08)

* --- Activity codes (CAEB/ISIC) ---
cap confirm variable s06b_12a_cod
if !_rc {
	* already named correctly -- no rename needed
}
else {
	cap ren s06b_12acod s06b_12a_cod
	if _rc cap ren s06b_12a s06b_12a_cod
}
isic if emppri == 1, codvar(s06b_12a_cod) iso(BOL) version(08)

* --- Employment category ---
local cvar s06b_16
gen categ = .
replace categ = 1 if inlist(`cvar', 4, 5)    // patron/employer
replace categ = 2 if inlist(`cvar', 3)        // cuenta propia
replace categ = 3 if inlist(`cvar', 6)        // cooperativista
replace categ = 4 if inlist(`cvar', 1, 2)     // obrero/empleado
replace categ = 5 if inlist(`cvar', 8)        // trabajador domestico
replace categ = 6 if inlist(`cvar', 7)        // familiar no remunerado / unpaid
replace categ = . if emppri != 1

egen salaried    = anymatch(`cvar'), v(1 2 4 8)
replace salaried = . if emppri != 1

egen independent    = anymatch(`cvar'), v(3 5 6)
replace independent = . if emppri != 1

* --- Firm admin type ---
gen admin4 = s06b_18 if emppri == 1
recode admin4 (1 2=1) (3=2) (4=3) (5 6=4) (*=.)
recode admin4 (1=1) (2 3=2) (4=3) (*=.), gen(admin3)
gen public = (admin3 == 1) if !mi(admin3)

gen taxdesc  = s06b_19 if emppri == 1
recode taxdesc (1=1) (2=2) (3=3) (4=.) (*=.)
gen taxid    = (taxdesc == 1) if emppri != . & !mi(taxdesc)
gen account  = s06b_19a if emppri == 1
recode account (1 2=1) (3=2) (4=.) (*=.)

gen contract = s06b_17 if emppri == 1
recode contract (1=1) (2=2) (4=3) (3 5=4) (*=.)

gen local    = s06b_20 if emppri == 1

gen firm2size = s06b_21 if emppri == 1 & s06b_21 < 88000
gen firmsize  = firm2size
recode firmsize (1/4=1) (5/9=2) (10/14=3) (15/19=4) (20/49=5) (50/99=6) (100/20000=7) (*=8)

* --- Benefits ---
gen ss_short = (s06c_29b==1) if !mi(s06c_29b) & emppri == 1

cap gen afp = (s06h_59b==1) if !mi(s06h_59b)
if _rc gen afp = .

gen ss_long = .

cap gen aguinaldo = (s06c_26b > 0) if !mi(s06c_26b) & emppri == 1
if _rc gen aguinaldo = .

gen vacation = (s06c_29a==1) if !mi(s06c_29a) & emppri == 1

cap gen union = (s06h_59a==1) if !mi(s06h_59a)
if _rc gen union = .

* --- Tenure (single pair of variables in 2016) ---
gen     tenure = s06b_14a / 52 if s06b_14b == 2 & emppri == 1
replace tenure = s06b_14a / 12 if s06b_14b == 4 & emppri == 1
replace tenure = s06b_14a      if s06b_14b == 8 & emppri == 1
gen tenuresq = tenure * tenure

gen     wexp = s06b_15a / 52 if s06b_15b == 2 & emppri == 1
replace wexp = s06b_15a / 12 if s06b_15b == 4 & emppri == 1
replace wexp = s06b_15a      if s06b_15b == 8 & emppri == 1
gen wexpsq = wexp * wexp

* --- Primary salaried income ---
freqme s06c_25a, fvar(s06c_25b) wdays(days1) monthly m
gen ysal1net = freqed

gen naysal1net = mi(ysal1net) if emppri == 1
replace naysal1net = 1 if ysal1net == 0
replace naysal1net = . if emppri != 1 | (emppri == 1 & salaried != 1)

* Extra income components
gen ysal1ben_1 = s06c_26a if s06c_26a < 99995
replace ysal1ben_1 = ysal1ben_1 / 12

gen ysal1ben_2 = s06c_26b if s06c_26b < 99995
replace ysal1ben_2 = ysal1ben_2 / 12

freqme s06c_27aa, fvar(s06c_27ab) wdays(days1) monthly m mcut(99995)
cap gen ysal1ben_3 = freqed
if _rc gen ysal1ben_3 = .

freqme s06c_27ba, fvar(s06c_27bb) wdays(days1) monthly m mcut(99995)
cap gen ysal1ben_4 = freqed
if _rc gen ysal1ben_4 = .

cap gen ysal1ben_5 = (s06c_28a1 * 1805) / 12 if s06c_28a == 1
if _rc gen ysal1ben_5 = .

cap gen ysal1ben_6 = 1805 / 12 if s06c_28b == 1
if _rc gen ysal1ben_6 = .

egen ysal1ben = rowtotal(ysal1ben_1 ysal1ben_2 ysal1ben_4 ysal1ben_5 ysal1ben_6), m

* In-kind income
freqme s06c_30a2, fvar(s06c_30a1) wdays(days1) monthly m mcut(99995)
cap gen ysal1esp_1 = freqed
if _rc gen ysal1esp_1 = .

freqme s06c_30b2, fvar(s06c_30b1) wdays(days1) monthly m mcut(99995)
cap gen ysal1esp_2 = freqed
if _rc gen ysal1esp_2 = .

freqme s06c_30c2, fvar(s06c_30c1) wdays(days1) monthly m mcut(99995)
cap gen ysal1esp_3 = freqed
if _rc gen ysal1esp_3 = .

freqme s06c_30d2, fvar(s06c_30d1) wdays(days1) monthly m mcut(99995)
cap gen ysal1esp_4 = freqed
if _rc gen ysal1esp_4 = .

freqme s06c_30e2, fvar(s06c_30e1) wdays(days1) monthly m mcut(99995)
cap gen ysal1esp_5 = freqed
if _rc gen ysal1esp_5 = .

egen ysal1esp = rowtotal(ysal1esp_1-ysal1esp_5), m

* --- Primary independent income ---
freqme s06d_31a, fvar(s06d_31b) wdays(days1) monthly m
cap gen yind1tot = freqed
if _rc gen yind1tot = .

gen nayind1tot = mi(yind1tot) if emppri == 1
replace nayind1tot = 1 if yind1tot == 0
replace nayind1tot = . if emppri != 1 | (emppri == 1 & independent != 1)

freqme s06d_33a, fvar(s06d_33b) wdays(days1) monthly m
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
freqme s06g_48a, fvar(s06g_48b) wdays(days2) monthly m
cap gen ysal2net = freqed
if _rc gen ysal2net = .

gen naysal2net = mi(ysal2net) if empsec == 1
replace naysal2net = 1 if ysal2net == 0
replace naysal2net = . if empsec != 1 | (empsec == 1 & !inlist(s06f_42, 3, 4, 5))

cap gen ysal2ben_1 = s06g_49a1 if s06g_49a1 < 99995
if _rc gen ysal2ben_1 = .
replace ysal2ben_1 = ysal2ben_1 / 12

gen ysal2ben_2 = .
egen ysal2ben = rowtotal(ysal2ben_1 ysal2ben_2), m

cap gen ysal2esp_1 = s06g_49b1 if s06g_49b1 < 99995
if _rc gen ysal2esp_1 = .
replace ysal2esp_1 = ysal2esp_1 / 12

cap gen ysal2esp_2 = s06g_49c1 if s06g_49c1 < 99995
if _rc gen ysal2esp_2 = .
replace ysal2esp_2 = ysal2esp_2 / 12

egen ysal2esp = rowtotal(ysal2esp_1 ysal2esp_2), m

* --- Secondary independent income ---
freqme s06g_50a, fvar(s06g_50b) wdays(days2) monthly m
cap gen yind2tot = freqed
if _rc gen yind2tot = .

gen nayind2tot = mi(yind2tot) if empsec == 1
replace nayind2tot = 1 if yind2tot == 0
replace nayind2tot = . if yind2tot != 1 | (empsec == 1 & !inlist(s06f_42, 1, 2, 8))

freqme s06g_52a, fvar(s06g_52b) wdays(days2) monthly m
cap gen yind2net = freqed
if _rc gen yind2net = .

gen nayind2net = mi(yind2net) if empsec == 1
replace nayind2net = 1 if yind2net == 0
replace nayind2net = . if yind2net != 1 | (empsec == 1 & !inlist(s06f_42, 1, 2, 8))

gen yind2fin = yind2net

* --- Secondary job total ---
egen ysecjb = rowtotal(ysal2net ysal2ben ysal2esp) if inlist(s06f_42, 1, 2, 4, 8), m
replace ysecjb = yind2fin if inlist(s06f_42, 3, 5, 6)
replace ysecjb = 0        if inlist(s06f_42, 7)

gen naysecjb = 0 if empsec == 1
replace naysecjb = 1 if naysal2net == 1 | nayind2net == 1
replace naysecjb = 1 if (ysecjb == 0 & empsec == 1 & !inlist(s06f_42, 6, 7))

* --- Total labor income ---
egen yalljb = rowtotal(yprijb ysecjb), m

gen wagepri = yprijb / (phrs * 4.3)
gen lnwpri  = ln(wagepri)
gen wageall = yalljb / (tothrs * 4.3)
gen lnwall  = ln(wageall)


*==============================================================================*
*  A3.  SOCIAL PROTECTION  (was M4)
*  NOTE: runs BEFORE non-labor income because M3b renames s07a_ variables
*==============================================================================*

* --- Renta Dignidad ---
cap gen rdig = (s07a_01e == 1) if !mi(s07a_01e)
if _rc gen rdig = .

cap gen rdig_y = s07a_01e0 if rdig == 1
if _rc gen rdig_y = .

* --- Bono Juancito Pinto ---
cap gen bjp = (s05a_08 == 1) if !mi(s05a_08)
if _rc gen bjp = .
gen bjp_y = 200 / 12 if bjp == 1

* --- Bono Juana Azurduy ---
cap gen bja_a1 = (s04b_20a1 == 1) if !mi(s04b_20a1)
if _rc gen bja_a1 = .

cap gen bja_a2 = (s04b_20b == 1) if !mi(s04b_20b)
if _rc gen bja_a2 = .

egen bja_a = anymatch(bja_a1 bja_a2) if !mi(bja_a1) | !mi(bja_a2), v(1)

cap gen bja_a1_y = (s04b_20a2 * 50) / 12 if bja_a1 == 1
if _rc gen bja_a1_y = .

gen bja_a2_y = 120 / 12 if bja_a2 == 1
egen bja_a_y = rowtotal(bja_a1_y bja_a2_y), m

cap gen bja_b = (s04d_28a == 1) if !mi(s04d_28a)
if _rc gen bja_b = .

cap gen bja_b_y = (s04d_28b * 125) / 12 if bja_b == 1
if _rc gen bja_b_y = .

egen bja_ytot = rowtotal(bja_a_y bja_b_y), m

cap gen rdisc = (s04a_09 == 1) if !mi(s04a_09)
if _rc gen rdisc = .

cap gen rdisc_y = 1000 / 12 if s04a_09 == 1
if _rc gen rdisc_y = .

* --- In-kind transfers ---
cap gen desayuno = (s05a_07a == 1) if !mi(s05a_07a)
if _rc gen desayuno = .

cap gen sprenat = (s04b_21a == 1) if !mi(s04b_21a)
if _rc gen sprenat = .

cap gen sprenat_y = (s04b_21b * 300) / 12 if sprenat == 1 & s04b_21b <= 4
if _rc gen sprenat_y = .

* --- Other rents ---
gen rjub_y = s07a_01a if s07a_01a < 99995
gen rjub   = (rjub_y > 0) if !mi(rjub_y)

gen rben_y = s07a_01b if s07a_01b < 99995
gen rben   = (rben_y > 0) if !mi(rben_y)

gen rinv_y = s07a_01c if s07a_01c < 99995
gen rinv   = (rinv_y > 0) if !mi(rinv_y)

freqme s07b_05aa, fvar(s07b_05ab) monthly m mcut(99995)
gen asisfam_y = freqed
gen asisfam   = (asisfam_y > 0) if !mi(asisfam_y)


*==============================================================================*
*  A4.  HEALTH & FECUNDITY  (was M5)
*==============================================================================*

gen hcare = (s04a_04a != 6) if !mi(s04a_04a)

cap drop aux1 aux2
gen aux1 = s04a_04a
gen aux2 = s04a_04b

foreach x of varlist aux1 aux2 {
	recode `x'  1=1  2=2  2=3  2=4  2=5  *=.
}
forval i = 1/5 {
	egen hcare`i' = anymatch(aux1 aux2), v(`i')
	replace hcare`i' = . if hcare != 1
}
drop aux1 aux2

cap gen pregnat = s04b_11a if female == 1
if _rc gen pregnat = .
recode pregnat (1=1) (2=2) (3=3) (*=.)

cap gen pregnat_num = s04b_11b if pregnat == 1 | pregnat == 2
if _rc gen pregnat_num = .

cap gen bornalive = s04b_12 if pregnat == 1 | pregnat == 2
if _rc gen bornalive = .

cap gen childalive = s04b_13 if (s04b_13 <= bornalive) & (pregnat == 1 | pregnat == 2)
if _rc gen childalive = .

* Last birth age (months)
cap confirm variable s04b_14a
if !_rc {
	cap drop _day _fdate
	gen _day   = 1
	gen _fdate = mdy(s04b_14a, _day, s04b_14b)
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
*  NOTE: runs AFTER M4 because this section renames s07a_ and s07b_ variables
*==============================================================================*

* Exchange rates (2016 values)
gen tc  = 6.96       // USD
gen tc2 = 7.1872     // Euro
gen tc3 = 0.4307     // Peso argentino
gen tc4 = 2.1118     // Real
gen tc5 = 0.0103     // Peso chileno
gen tc6 = 2.0431     // Sol
gen tc7 = 1.08889    // Bolivar
gen tc8 = 8.3919     // Libra
gen tc9 = 6.91       // Peso cubano

* (A) Rentas (monthly)
cap rename (s07a_01a-s07a_01d s07a_01e0) A_#, addnumber
if _rc {
	cap rename (s07a_01a-s07a_01d s07a_01e_2) A_#, addnumber
}

* (B) Rentas propiedades (monthly)
rename (s07a_02a-s07a_02c) B_#, addnumber

* (C) Rentas de capital (annual) — only 3 items in 2016
rename (s07a_03a-s07a_03c) C_#, addnumber

* (D) Ingresos extraordinarios (annual) — only 3 items in 2016
rename (s07a_04a-s07a_04c) D_#, addnumber

* (E) Transferencias — only 2 items in 2016
rename (s07b_05aa s07b_05ba) E_#, addnumber
rename (s07b_05ab s07b_05bb) Ef_#, addnumber

ds E_*
local x = wordcount("`r(varlist)'")
forval i = 1/`x' {
	freqme E_`i', fvar(Ef_`i') monthly
	replace E_`i' = freqed
}

* (F) Remesas
cap confirm variable s07c_08a
if !_rc {
	cap rename (s07c_08a s07c_10) F_#, addnumber
}
else {
	cap rename (s07c_10a s07c_08) F_#, addnumber
}

gen Ff_1 = s07c_07

cap gen Ftc_1 = s07c_08b
if _rc {
	cap gen Ftc_1 = s07c_09b
	if _rc gen Ftc_1 = .
}

freqme F_1, fvar(Ff_1) monthly
replace F_1 = freqed

replace F_1 = F_1       if Ftc_1 == 1
replace F_1 = F_1 * tc2 if Ftc_1 == 2
replace F_1 = F_1 * tc  if Ftc_1 == 3
replace F_1 = F_1 * tc3 if Ftc_1 == 4
replace F_1 = F_1 * tc4 if Ftc_1 == 5
replace F_1 = F_1 * tc5 if Ftc_1 == 6
replace F_1 = F_1 * tc6 if Ftc_1 == 7
replace F_1 = F_1 * tc7 if Ftc_1 == 7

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
egen ytrh_3  = rowtotal(F_1 F_2), m
egen ytrhtot = rowtotal(ytrh_1 ytrh_2 ytrh_3), m

egen ytrgtot = rowtotal(A_5), m
egen yothtot = rsum(D_1-D_3)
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
*  A7.  ETHNIC IDENTITY  (NEW -- never in M0-M6)
*==============================================================================*

* Force-destring language/ethnicity variables (may be string after SPSS import)
foreach v in s02a_07_1 s02a_07_2 s02a_07_3 s02a_08 s02a_09 {
	cap destring `v', replace
}

* Self-identification as indigenous
* s02a_09: 1=pertenece a nacion/pueblo indigena, 2=no
cap confirm variable s02a_09
if !_rc {
	gen byte eth0 = (s02a_09 == 1) if !mi(s02a_09)
}
else {
	gen byte eth0 = .
}

* Speaks indigenous language (any of 3 language slots)
* Code 6 = Castellano; codes <= 37 are indigenous
cap confirm variable s02a_07_1
if !_rc {
	gen byte _lang1 = (s02a_07_1 != 6 & s02a_07_1 <= 37 & !mi(s02a_07_1))
	gen byte _lang2 = (s02a_07_2 != 6 & s02a_07_2 <= 37 & !mi(s02a_07_2))
	gen byte _lang3 = (s02a_07_3 != 6 & s02a_07_3 <= 37 & !mi(s02a_07_3))
	gen byte eth1 = (_lang1 == 1 | _lang2 == 1 | _lang3 == 1) ///
		if !mi(s02a_07_1)
	drop _lang1 _lang2 _lang3
}
else {
	gen byte eth1 = .
}

* Mother tongue indigenous
* s02a_08: code 6 = Castellano
cap confirm variable s02a_08
if !_rc {
	gen byte eth2 = (s02a_08 != 6 & s02a_08 <= 37 & !mi(s02a_08))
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
*  KEEP HARMONIZED + KEY RAW VARIABLES  --  SAVE PERSON TEMPFILE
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

import spss using "$in/EH2016_Vivienda.sav", clear
qui destring _all, replace
ren folio _idcheck

* --- Ownership ---
gen dwtype = s01a_01
recode dwtype (1/2=1) (3=2) (4=3) (5=4) (6=5) (*=.)

gen ownhouse = s01a_02
recode ownhouse (1/2=1) (3=2) (5=3) (6=4) (7=5) (4 8=9) (*=.)

* --- Building materials ---
gen dwwall = s01a_06
recode dwwall (2=1) (6=2) (1=3) (5=4) (3 7=9) (*=.)

gen dwplast = (s01a_07 == 1) if !mi(s01a_07)

gen dwroof = s01a_08
recode dwroof (4=1) (1=2) (3=3) (2=4) (5=9) (*=.)

gen dwfloor = s01a_09
recode dwfloor (1=1) (7=2) (5=3) (6=4) (2/3=5) (4 8=9) (*=.)

gen rooms    = s01a_27
gen bedrooms = s01a_28

* --- Basic services ---
gen water11 = s01a_10
recode water11 (1=1) (2=2) (3=3) (5=4) (6/7=5) (8=6) (9=7) (10=8) (11=9) (12=10) (4 13=11) (*=.)

recode water11 (1/2=1) (3=2) (4 5 7=3) (6 8=4) (9=5) (10=6) (11=7) (*=.), gen(water7)

gen toilet = s01a_15
recode toilet (1=1) (2=2) (3=3) (4=4) (5=9) (*=.)

gen hastoilet = (toilet < 5) if !mi(toilet)

gen toiletdrain = s01a_16
recode toiletdrain (1=1) (2=2) (3=3) (4=4) (5=9) (*=.)

gen toiletshare = (s01a_17 == 2) if !mi(s01a_17)

gen electricity = (s01a_19 == 1) if !mi(s01a_19)

gen garbdisp = s01a_21
recode garbdisp (5 6=1) (2 4=2) (1 3=3) (7=9) (*=.)

gen fuelcook = s01a_25
recode fuelcook (6=1) (3=2) (4=3) (1=4) (2 5=9) (7=.) (*=.)

* --- Service expenditures ---
gen expwater    = s01a_12 * 12 if s01a_12 < 99995
gen expelec     = s01a_20 * 12 if s01a_20 < 99995
gen expfuelcook = s01a_26 * 12 if s01a_26 < 99995
gen exptel      = s01a_30 * 12 if s01a_30 < 99995
gen expcel      = .
gen expint      = .
egen expteltot  = rowtotal(exptel expcel expint), m
egen expbstot   = rowtotal(expwater expelec expfuelcook), m
egen expservtot = rowtotal(expbstot expteltot), m

* --- Rent imputation ---
gen exprent_c   = s01a_04 if s01a_04 < 99995    // observed rent
gen exprent_e   = s01a_05 if s01a_05 < 99995    // estimated rent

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
*#        PART C:  FOOD EXPENDITURE  (placeholder -- NO DATA for 2016)        #*
*#                                                                            #*
*##############################################################################*

* 2016 has no food/non-food expenditure module.
* Create a minimal dataset with placeholder variables set to missing.

import spss using "$in/EH2016_Persona.sav", clear
qui destring _all, replace
ren folio _idcheck

* Health expenditure IS available in 2016 (from s04a_05a-e)
cap drop hexp_1 hexp_2 hexp_3 hexp_4 hexp_5
bys _idcheck: egen hexp_1 = total(s04a_05a) if s04a_05a < 99998
bys _idcheck: egen hexp_2 = total(s04a_05b) if s04a_05b < 99998
bys _idcheck: egen hexp_3 = total(s04a_05c) if s04a_05c < 99998
bys _idcheck: egen hexp_4 = total(s04a_05d) if s04a_05d < 99998
bys _idcheck: egen hexp_5 = total(s04a_05e) if s04a_05e < 99998
egen exphealth = rowtotal(hexp_1-hexp_5)

bys _idcheck: keep if _n == 1

* Food expenditure placeholders
gen fexp_1  = .
gen fexp_2  = .
gen fexp_3  = .
gen expfood = .
gen fexp_out = .

* Education expenditure placeholders
forval i = 1/8 {
	gen expedu_`i' = .
}
gen expedutot = .

* Non-food expenditure placeholders
forval i = 1/18 {
	gen nfexp_`i' = .
}
gen eqexp    = .
gen expnftot = .

keep _idcheck fexp_1 fexp_2 fexp_3 expfood fexp_out ///
	expedu_1-expedu_8 expedutot ///
	nfexp_1-nfexp_18 eqexp expnftot ///
	hexp_1-hexp_5 exphealth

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
