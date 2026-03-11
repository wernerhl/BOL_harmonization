clear all
set more off
*==============================================================================*
*  UNIFIED HARMONIZATION — BOLIVIA HOUSEHOLD SURVEY 2021
*  Single do-file: opens each raw file ONCE, produces one harmonized dataset.
*  Replaces M0-M6 modular pipeline.
*==============================================================================*

*------------------------------------------------------------------------------*
*                           WORKING DIRECTORIES
*------------------------------------------------------------------------------*

local year      2021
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

global in       "${data}/`year'/"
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
cap confirm file "${data}/`year'/EH`year'_Persona.sav"
if _rc {
	global in "$path/_data(raw)/`year'/"
}


*##############################################################################*
*#                                                                            #*
*#        PART A:  PERSON-LEVEL DATA  (single import)                         #*
*#                                                                            #*
*##############################################################################*

import spss using "$in/EH`year'_Persona.sav", clear

ren folio _idcheck
ren nro   idper

gen age = s01a_03 if s01a_03 < 100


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
gen female = (s01a_02==2) if !mi(s01a_02)

cap drop marital
gen marital = s01a_10
recode marital (2=1) (3=2) (1=3) (4 5=4) (6=5) (*=.)

* Date of birth
gen _d1 = s01a_04b   // month
gen _d2 = s01a_04a   // day
gen _d3 = s01a_04c   // year
gen bdate = mdy(_d1, _d2, _d3)
format bdate %td
drop _d1 _d2 _d3

* Computed age
personage bdate, currdate(mdy(11,30,`year')) gen(age_c)

* --- Household relationships ---
cap drop relat
gen relat = s01a_05
recode relat (1=1) (2=2) (3=3) (6=4) (8=5) (4=6) (5 7 9=7) (11=8) (10 12=9) (*=.)

recode relat (1/7=1) (8/9=0) (*=.), gen(hhmember)
recode relat (1=1) (2/9=0) (*=.), gen(head)

cap gen mother = s01a_05c if s01a_05c < 20
cap gen father = s01a_05b if s01a_05b < 20

bys idhh: egen hhsize    = total(hhmember)
bys idhh:  gen hhsize_nf = _N


*==============================================================================*
*  A1.  EDUCATION  (was M2)
*==============================================================================*

gen ed_mod_age = 4
gen literacy   = (s03a_01==1) if !mi(s03a_01)
gen math0      = .
gen enroll     = (s03a_04==1) if !mi(s03a_04) & (age >= ed_mod_age)
gen attend     = (s03b_10==1) if enroll == 1
gen whyout     = .

gen atschool = (enroll==1 & attend==1) if !mi(enroll) & (age >= ed_mod_age)
replace atschool = 1 if enroll == 1

gen school = s03a_09 if atschool == 1
recode school  1=1  2=2

* Previous education years
eduvars if age > ed_mod_age, preved level(s03a_03a) grade(s03a_03c) year(`year')

* Current education years
eduvars if age > ed_mod_age, eduyrs level(s03a_02a) grade(s03a_02c) year(`year')
local level = r(level)

* Education category (11-cat)
gen educat = .
replace educat = 0  if (eduyrs==0 & `level'==11)
replace educat = 1  if (eduyrs==0 & `level'==12)
replace educat = 2  if (eduyrs==0 & `level'==13)
replace educat = 3  if (eduyrs>=1 & eduyrs<6)
replace educat = 4  if (eduyrs==6)
replace educat = 5  if (eduyrs>=7 & eduyrs<12)
replace educat = 6  if (eduyrs==12)
replace educat = 7  if (`level'==71)
replace educat = 8  if (`level'==76)
replace educat = 9  if (`level'==72)
replace educat = 10 if inlist(`level', 73, 74, 75)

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
eduvars if age < 21, eduyrs_at level(s03a_06a) grade(s03a_06c) year(`year')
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
gen worked_7a = (s04a_01==1) if !mi(s04a_01)

gen worked_7b = s04a_02
recode worked_7b (1/7=1) (8=0) (*=.)

gen abscent   = s04a_03
recode abscent (1/10=1) (11=0) (*=.)

gen available = (s04a_04==1) if !mi(s04a_04)
gen search    = (s04a_05==1) if !mi(s04a_05)
gen foundjob  = (s04a_07==1) if !mi(s04a_07)
gen waiting   = (s04a_07==2) if !mi(s04a_07)
egen flag_discour = anymatch(s04a_07) if !mi(s04a_07), v(3 4 5)
gen wkbefore  = (s04a_08==1) if !mi(s04a_08)
gen wkbefore2 = .

* Activity condition (creates emppri, unemp, unemp2, unemp3, etc.)
condact, workage(14)

cap gen empsec = (s04d_25==1) if emppri==1
if _rc gen empsec = .

* --- Search activity (all missing for 2021) ---
gen hsearch1 = .
gen hsearch2 = .
gen hsearch3 = .
gen hsearch4 = .
gen hsearch5 = .
gen hsearch6 = .
gen hsearch7 = .
gen hsearch9 = .

* --- Discouraged workers ---
gen discour = 0
replace discour = 1 if active == 0 & flag_discour == 1

gen whynsearch = 0
replace whynsearch = 1 if foundjob == 1
replace whynsearch = 2 if waiting == 1
replace whynsearch = 3 if flag_discour == 1

gen whyoutlf = s04a_06
recode whyoutlf (1=1) (2=2) (3 5=3) (4=4) (6=9)

gen whyunemp = .
gen duratun  = .

* --- Worked hours ---
gen days1  = s04b_15
gen hours1 = s04b_16aa

cap gen days2  = s04e_32
if _rc gen days2 = .

cap gen hours2 = s04e_33aa
if _rc gen hours2 = .

whrs, nonzero

* --- Underemployment ---
gen punder = .
gen under1 = (tothrs <= 30) if emppri == 1
gen under2 = (tothrs <= 30) if emppri == 1
gen whyunder = .

* --- Occupation codes (COB/ISCO) ---
cap ren s04b_09a_cod s06b_11a_cod
if _rc cap ren s04b_09_cod s06b_11a_cod
isco if emppri == 1, codvar(s06b_11a_cod) iso(BOL) version(08)

* --- Activity codes (CAEB/ISIC) ---
cap ren s04b_10a_cod s06b_12a_cod
if _rc cap ren s04b_10_cod s06b_12a_cod
isic if emppri == 1, codvar(s06b_12a_cod) iso(BOL) version(08)

* --- Employment category ---
local cvar s04b_12
gen categ = .
replace categ = 1 if inlist(`cvar', 2)       // patrón
replace categ = 2 if inlist(`cvar', 3)       // cuenta propia
replace categ = 3 if inlist(`cvar', 4)       // cooperativista
replace categ = 4 if inlist(`cvar', 1)       // obrero/empleado
replace categ = 5 if inlist(`cvar', 7)       // trabajador doméstico
replace categ = 6 if inlist(`cvar', 5)       // familiar no remunerado
replace categ = 7 if inlist(`cvar', 6)       // aprendiz
replace categ = . if emppri != 1

egen salaried    = anymatch(`cvar'), v(1 2 7)
replace salaried = . if emppri != 1

egen independent    = anymatch(`cvar'), v(3 4)
replace independent = . if emppri != 1

* --- Firm admin type ---
gen admin4 = s04b_13 if emppri == 1
recode admin4 (1 2=1) (3=2) (4=3) (5 6=4) (*=.)
recode admin4 (1=1) (2 3=2) (4=3) (*=.), gen(admin3)
gen public = (admin3 == 1) if !mi(admin3)

gen taxdesc  = .
gen taxid    = .
gen account  = .
gen contract = .
gen local    = .

gen firm2size = s04b_14 if emppri == 1 & s04b_14 < 88000
gen firmsize  = firm2size
recode firmsize (1/4=1) (5/9=2) (10/14=3) (15/19=4) (20/49=5) (50/99=6) (100/20000=7) (*=8)

* --- Benefits ---
gen ss_short = .

cap gen afp = (s04f_35==1) if !mi(s04f_35)
if _rc gen afp = .

cap gen ss_long = (s04f_36==1) if !mi(s04f_36) & afp == 1
if _rc gen ss_long = .

cap gen aguinaldo = (s04c_19ab > 0) if !mi(s04c_19ab) & emppri == 1
if _rc {
	cap gen aguinaldo = (s04c_19b > 0) if !mi(s04c_19b) & emppri == 1
	if _rc gen aguinaldo = .
}

gen vacation = .
gen union    = .

* --- Tenure ---
local time s04b_11ba
local freq s04b_11bb
gen     tenure = `time' / 52 if `freq' == 2
replace tenure = `time' / 12 if `freq' == 4
replace tenure = `time'      if `freq' == 8
gen tenuresq = tenure * tenure

gen wexp   = .
gen wexpsq = .

* --- Primary salaried income ---
freqme s04c_18a, fvar(s04c_18b) wdays(days1) monthly m
gen ysal1net = freqed

gen naysal1net = mi(ysal1net) if emppri == 1
replace naysal1net = 1 if ysal1net == 0
replace naysal1net = . if emppri != 1 | (emppri == 1 & salaried != 1)

* Extra income components
gen ysal1ben_1 = s04c_18a if s04c_18a < 99995
replace ysal1ben_1 = ysal1ben_1 / 12

cap gen ysal1ben_2 = s04c_19ab if s04c_19ab < 99995
if _rc {
	cap gen ysal1ben_2 = s04c_19b if s04c_19b < 99995
	if _rc gen ysal1ben_2 = .
}
replace ysal1ben_2 = ysal1ben_2 / 12

cap confirm variable s04c_19ba
if !_rc {
	freqme s04c_19ba, fvar(s04c_19bb) wdays(days1) monthly m mcut(99995)
}
else {
	cap freqme s04c_20aa, fvar(s04c_20ab) wdays(days1) monthly m mcut(99995)
}
cap gen ysal1ben_3 = freqed
if _rc gen ysal1ben_3 = .

cap confirm variable s04c_20a1
if !_rc {
	freqme s04c_20a1, fvar(s04c_20a2) wdays(days1) monthly m mcut(99995)
}
else {
	cap freqme s04c_20ba, fvar(s04c_20bb) wdays(days1) monthly m mcut(99995)
}
cap gen ysal1ben_4 = freqed
if _rc gen ysal1ben_4 = .

cap gen ysal1ben_5 = (s04c_21a2 * 2000) / 12 if s04c_21a1 == 1
if _rc gen ysal1ben_5 = .

cap gen ysal1ben_6 = 2000 / 12 if s04c_21b == 1
if _rc gen ysal1ben_6 = .

egen ysal1ben = rowtotal(ysal1ben_1-ysal1ben_6), m

* In-kind income
cap confirm variable s04c_21c
if !_rc {
	gen ysal1esp_1 = s04c_21c / 12 if s04c_21c < 99995
}
else {
	cap freqme s04c_22a2, fvar(s04c_22a1) wdays(days1) monthly m mcut(99995)
	cap gen ysal1esp_1 = freqed
	if _rc gen ysal1esp_1 = .
}

cap confirm variable s04c_21d
if !_rc {
	gen ysal1esp_2 = s04c_21d / 12 if s04c_21d < 99995
}
else {
	cap freqme s04c_22b2, fvar(s04c_22b1) wdays(days1) monthly m mcut(99995)
	cap gen ysal1esp_2 = freqed
	if _rc gen ysal1esp_2 = .
}

cap confirm variable s04c_21e
if !_rc {
	gen ysal1esp_3 = s04c_21e / 12 if s04c_21e < 99995
}
else {
	cap freqme s04c_22c2, fvar(s04c_22c1) wdays(days1) monthly m mcut(99995)
	cap gen ysal1esp_3 = freqed
	if _rc gen ysal1esp_3 = .
}

cap freqme s04c_22d2, fvar(s04c_22d1) wdays(days1) monthly m mcut(99995)
cap gen ysal1esp_4 = freqed
if _rc gen ysal1esp_4 = .

cap freqme s04c_22e2, fvar(s04c_22e1) wdays(days1) monthly m mcut(99995)
cap gen ysal1esp_5 = freqed
if _rc gen ysal1esp_5 = .

egen ysal1esp = rowtotal(ysal1esp_1-ysal1esp_5), m

* --- Primary independent income ---
cap confirm variable s04d_22a
if !_rc {
	freqme s04d_22a, fvar(s04d_22b) wdays(days1) monthly m
}
else {
	cap freqme s04d_23a, fvar(s04d_23b) wdays(days1) monthly m
}
cap gen yind1tot = freqed
if _rc gen yind1tot = .

gen nayind1tot = mi(yind1tot) if emppri == 1
replace nayind1tot = 1 if yind1tot == 0
replace nayind1tot = . if emppri != 1 | (emppri == 1 & independent != 1)

cap confirm variable s04d_24a
if !_rc {
	freqme s04d_24a, fvar(s04d_24b) wdays(days1) monthly m
}
else {
	cap freqme s04d_25a, fvar(s04d_25b) wdays(days1) monthly m
}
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
cap confirm variable s04f_31a
if !_rc {
	freqme s04f_31a, fvar(s04f_31b) wdays(days2) monthly m
}
else {
	cap freqme s04f_35a, fvar(s04f_35b) wdays(days2) monthly m
}
cap gen ysal2net = freqed
if _rc gen ysal2net = .

gen naysal2net = mi(ysal2net) if empsec == 1
replace naysal2net = 1 if ysal2net == 0
replace naysal2net = . if empsec != 1 | (empsec == 1 & !inlist(s04e_29, 2, 3, 4))

cap gen ysal2ben_1 = s04f_32a if s04f_32a < 99995
if _rc {
	cap gen ysal2ben_1 = s04f_36a1 if s04f_36a1 < 99995
	if _rc gen ysal2ben_1 = .
}
replace ysal2ben_1 = ysal2ben_1 / 12

gen ysal2ben_2 = .
egen ysal2ben = rowtotal(ysal2ben_1 ysal2ben_2), m

cap gen ysal2esp_1 = s04f_32b if s04f_32b < 99995
if _rc {
	cap gen ysal2esp_1 = s04f_36b1 if s04f_36b1 < 99995
	if _rc gen ysal2esp_1 = .
}
replace ysal2esp_1 = ysal2esp_1 / 12

cap gen ysal2esp_2 = s04f_32c if s04f_32c < 99995
if _rc {
	cap gen ysal2esp_2 = s04f_36c1 if s04f_36c1 < 99995
	if _rc gen ysal2esp_2 = .
}
replace ysal2esp_2 = ysal2esp_2 / 12

egen ysal2esp = rowtotal(ysal2esp_1 ysal2esp_2), m

* --- Secondary independent income ---
cap confirm variable s04f_33a
if !_rc {
	freqme s04f_33a, fvar(s04f_33b) wdays(days1) monthly m
}
else {
	cap freqme s04f_37a, fvar(s04f_37b) wdays(days1) monthly m
}
cap gen yind2tot = freqed
if _rc gen yind2tot = .

gen nayind2tot = mi(yind2tot) if empsec == 1
replace nayind2tot = 1 if yind2tot == 0
replace nayind2tot = . if yind2tot != 1 | (empsec == 1 & !inlist(s04e_29, 1, 2, 7))

cap confirm variable s04f_34a
if !_rc {
	freqme s04f_34a, fvar(s04f_34b) wdays(days1) monthly m
}
else {
	cap freqme s04f_38a, fvar(s04f_38b) wdays(days1) monthly m
}
cap gen yind2net = freqed
if _rc gen yind2net = .

gen nayind2net = mi(yind2net) if empsec == 1
replace nayind2net = 1 if yind2net == 0
replace nayind2net = . if yind2net != 1 | (empsec == 1 & !inlist(s04e_29, 1, 2, 7))

gen yind2fin = yind2net

* --- Secondary job total ---
egen ysecjb = rowtotal(ysal2net ysal2ben ysal2esp) if inlist(s04e_29, 1, 2, 8), m
replace ysecjb = yind2fin if inlist(s04e_29, 3, 4, 5)
replace ysecjb = 0        if inlist(s04e_29, 6, 7)

gen naysecjb = 0 if empsec == 1
replace naysecjb = 1 if naysal2net == 1 | nayind2net == 1
replace naysecjb = 1 if (ysecjb == 0 & empsec == 1 & !inlist(s04e_29, 5, 6))

* --- Total labor income ---
egen yalljb = rowtotal(yprijb ysecjb), m

gen wagepri = yprijb / (phrs * 4.3)
gen lnwpri  = ln(wagepri)
gen wageall = yalljb / (tothrs * 4.3)
gen lnwall  = ln(wageall)


*==============================================================================*
*  A3.  SOCIAL PROTECTION  (was M4)
*  NOTE: runs BEFORE non-labor income because M3b renames s05a_ variables
*==============================================================================*

* --- Renta Dignidad ---
cap gen rdig = (s05a_01e == 1) if !mi(s05a_01e)
if _rc {
	cap gen rdig = (s05a_01e_1 == 1) if !mi(s05a_01e_1)
	if _rc gen rdig = .
}

cap gen rdig_y = s05a_01e0 if rdig == 1
if _rc {
	cap gen rdig_y = s05a_01e_2 if rdig == 1
	if _rc gen rdig_y = .
}

* --- Bono Juancito Pinto ---
cap gen bjp = (s03b_06 == 1) if !mi(s03b_06)
if _rc {
	cap gen bjp = (s03c_13 == 1) if !mi(s03c_13)
	if _rc gen bjp = .
}
gen bjp_y = 200 / 12 if bjp == 1

* --- Bono Juana Azurduy ---
cap gen bja_a1 = (s02b_24a1 == 1) if !mi(s02b_24a1)
if _rc {
	cap gen bja_a1 = (s02b_12a1 == 1) if !mi(s02b_12a1)
	if _rc gen bja_a1 = .
}

cap gen bja_a2 = (s02b_24b == 1) if !mi(s02b_24b)
if _rc {
	cap gen bja_a2 = (s02b_12b == 1) if !mi(s02b_12b)
	if _rc gen bja_a2 = .
}

egen bja_a = anymatch(bja_a1 bja_a2) if !mi(bja_a1) | !mi(bja_a2), v(1)

cap gen bja_a1_y = (s02b_24a2 * 50) / 12 if bja_a1 == 1
if _rc {
	cap gen bja_a1_y = (s02b_12a2 * 50) / 12 if bja_a1 == 1
	if _rc gen bja_a1_y = .
}

gen bja_a2_y = 120 / 12 if bja_a2 == 1
egen bja_a_y = rowtotal(bja_a1_y bja_a2_y), m

cap gen bja_b = (s02c_27 == 1) if !mi(s02c_27)
if _rc {
	cap gen bja_b = (s02c_16a == 1) if !mi(s02c_16a)
	if _rc gen bja_b = .
}

cap gen bja_b_y = (s02c_28 * 125) / 12 if bja_b == 1
if _rc {
	cap gen bja_b_y = (s02c_16b * 125) / 12 if bja_b == 1
	if _rc gen bja_b_y = .
}

egen bja_ytot = rowtotal(bja_a_y bja_b_y), m

gen rdisc   = .
gen rdisc_y = .

* --- In-kind transfers ---
gen desayuno = .

cap gen sprenat = (s02b_25 == 1) if !mi(s02b_25)
if _rc {
	cap gen sprenat = (s02b_14a == 1) if !mi(s02b_14a)
	if _rc gen sprenat = .
}

cap gen sprenat_y = (s02b_25b * 300) / 12 if sprenat == 1 & s02b_25b <= 4
if _rc {
	cap gen sprenat_y = (s02b_14b * 300) / 12 if sprenat == 1 & s02b_14b <= 4
	if _rc gen sprenat_y = .
}

* --- Other rents ---
gen rjub_y = s05a_01a if s05a_01a < 99995
gen rjub   = (rjub_y > 0) if !mi(rjub_y)

gen rben_y = s05a_01b if s05a_01b < 99995
gen rben   = (rben_y > 0) if !mi(rben_y)

gen rinv_y = s05a_01c if s05a_01c < 99995
gen rinv   = (rinv_y > 0) if !mi(rinv_y)

freqme s05b_05aa, fvar(s05b_05ab) monthly m mcut(99995)
gen asisfam_y = freqed
gen asisfam   = (asisfam_y > 0) if !mi(asisfam_y)


*==============================================================================*
*  A4.  HEALTH & FECUNDITY  (was M5)
*==============================================================================*

gen hcare = (s02a_01a != 6) if !mi(s02a_01a)

cap drop aux1 aux2
gen aux1 = s02a_01a
gen aux2 = s02a_01b

foreach x of varlist aux1 aux2 {
	recode `x'  1=1  2=2  2=3  2=4  2=5  *=.
}
forval i = 1/5 {
	egen hcare`i' = anymatch(aux1 aux2), v(`i')
	replace hcare`i' = . if hcare != 1
}
drop aux1 aux2

gen pregnat     = .
gen pregnat_num = .

cap gen bornalive = s02b_17
if _rc {
	cap gen bornalive = s02b_09
	if _rc gen bornalive = .
}

gen childalive = .

* Last birth age (months)
cap confirm variable s02b_18a
if !_rc {
	cap drop _day _fdate
	gen _day   = 1
	gen _fdate = mdy(s02b_18a, _day, s02b_18b)
	format _fdate %td
	cap drop _aux1 _aux2
	personage _fdate, currdate(mdy(11,30,`year')) gen(_aux1 _aux2)
	gen lastbirth_age = floor((_aux1 * 12) + _aux2 / 30)
	drop _day _fdate _aux1 _aux2
}
else {
	cap confirm variable s02b_10a
	if !_rc {
		cap drop _day _fdate
		gen _day   = 1
		gen _fdate = mdy(s02b_10a, _day, s02b_10b)
		format _fdate %td
		cap drop _aux1 _aux2
		personage _fdate, currdate(mdy(11,30,`year')) gen(_aux1 _aux2)
		gen lastbirth_age = floor((_aux1 * 12) + _aux2 / 30)
		drop _day _fdate _aux1 _aux2
	}
	else {
		gen lastbirth_age = .
	}
}


*==============================================================================*
*  A5.  NON-LABOR INCOME  (was M3b)
*  NOTE: runs AFTER M4 because this section renames s05a_ and s05b_ variables
*==============================================================================*

* Exchange rates
gen tc  = 6.96     // USD
gen tc2 = 8.24     // Euro
gen tc3 = 0.071    // Peso argentino
gen tc4 = 1.28     // Real
gen tc5 = 0.0087   // Peso chileno
gen tc6 = 1.75     // Sol
gen tc7 = 1.09     // Bolivar
gen tc8 = 9.49     // Libra
gen tc9 = 6.96     // Peso cubano

* (A) Rentas (monthly)
cap rename (s05a_01a-s05a_01d s05a_01e0) A_#, addnumber
if _rc {
	cap rename (s05a_01a-s05a_01d s05a_01e_2) A_#, addnumber
}

* (B) Rentas propiedades (monthly)
rename (s05a_02a-s05a_02c) B_#, addnumber

* (C) Rentas de capital (annual)
rename (s05a_03a-s05a_03c) C_#, addnumber

* (D) Ingresos extraordinarios (annual)
rename (s05a_04a-s05a_04d) D_#, addnumber

* (E) Transferencias
rename (s05b_05aa s05b_05ba s05b_05ca) E_#, addnumber
rename (s05b_05ab s05b_05bb s05b_05cb) Ef_#, addnumber

ds E_*
local x = wordcount("`r(varlist)'")
forval i = 1/`x' {
	freqme E_`i', fvar(Ef_`i') monthly
	replace E_`i' = freqed
}

* (F) Remesas
cap confirm variable s05c_10a
if !_rc {
	cap rename (s05c_09 s05c_10a) F_#, addnumber
}
else {
	cap rename (s05c_09a s05c_10) F_#, addnumber
}

gen Ff_1 = s05c_08

cap gen Ftc_1 = s05c_09b
if _rc {
	cap gen Ftc_1 = s05c_10b
	if _rc gen Ftc_1 = .
}

freqme F_1, fvar(Ff_1) monthly
replace F_1 = freqed

replace F_1 = F_1      if Ftc_1 == 1
replace F_1 = F_1 * tc2 if Ftc_1 == 2
replace F_1 = F_1 * tc  if Ftc_1 == 3
replace F_1 = F_1 * tc3 if Ftc_1 == 4
replace F_1 = F_1 * tc4 if Ftc_1 == 5
replace F_1 = F_1 * tc5 if Ftc_1 == 6
replace F_1 = F_1 * tc6 if Ftc_1 == 7
replace F_1 = F_1 * tc7 if Ftc_1 == 7

* To monthly terms
ds B_* C_* D_* F_2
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
egen yprotot = rowtotal(B_1-B_3 C_1-C_3)

gen  ytrh_1  = E_1
egen ytrh_2  = rowtotal(E_2 E_3), m
egen ytrh_3  = rowtotal(F_1 F_2), m
egen ytrhtot = rowtotal(ytrh_1 ytrh_2 ytrh_3), m

egen ytrgtot = rowtotal(A_5), m
egen yothtot = rsum(D_1-D_4)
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
foreach v in s01a_07_1 s01a_07_2 s01a_07_3 s01a_08 s01a_09 {
	cap destring `v', replace
}

* Self-identification as indigenous
* s01a_09: 1=pertenece a nación/pueblo indígena, 2=no
cap confirm variable s01a_09
if !_rc {
	gen byte eth0 = (s01a_09 == 1) if !mi(s01a_09)
}
else {
	gen byte eth0 = .
}

* Speaks indigenous language (any of 3 language slots)
* Code 6 = Castellano; codes <= 37 are indigenous
cap confirm variable s01a_07_1
if !_rc {
	gen byte _lang1 = (s01a_07_1 != 6 & s01a_07_1 <= 37 & !mi(s01a_07_1))
	gen byte _lang2 = (s01a_07_2 != 6 & s01a_07_2 <= 37 & !mi(s01a_07_2))
	gen byte _lang3 = (s01a_07_3 != 6 & s01a_07_3 <= 37 & !mi(s01a_07_3))
	gen byte eth1 = (_lang1 == 1 | _lang2 == 1 | _lang3 == 1) ///
		if !mi(s01a_07_1)
	drop _lang1 _lang2 _lang3
}
else {
	gen byte eth1 = .
}

* Mother tongue indigenous
* s01a_08: code 6 = Castellano
cap confirm variable s01a_08
if !_rc {
	gen byte eth2 = (s01a_08 != 6 & s01a_08 <= 37 & !mi(s01a_08))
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

import spss using "$in/EH`year'_Vivienda.sav", clear
ren folio _idcheck

* --- Ownership ---
gen dwtype = s07a_01
recode dwtype (1/2=1) (3=2) (4=3) (5=4) (6=5) (*=.)

gen ownhouse = s07a_02
recode ownhouse (1/2=1) (3=2) (5=3) (6=4) (7=5) (4 8=9) (*=.)

* --- Building materials ---
gen dwwall = s07a_06
recode dwwall (2=1) (6=2) (1=3) (5=4) (3 7=9) (*=.)

gen dwplast = (s07a_07 == 1) if !mi(s07a_07)

gen dwroof = s07a_08
recode dwroof (4=1) (1=2) (3=3) (2=4) (5=9) (*=.)

gen dwfloor = s07a_09
recode dwfloor (1=1) (7=2) (5=3) (6=4) (2/3=5) (4 8=9) (*=.)

gen rooms    = s07a_24
gen bedrooms = s07a_25

* --- Basic services ---
gen water11 = s07a_10
recode water11 (1=1) (2=2) (3=3) (5=4) (6/7=5) (8=6) (9=7) (10=8) (11=9) (12=10) (4 13=11) (*=.)

recode water11 (1/2=1) (3=2) (4 5 7=3) (6 8=4) (9=5) (10=6) (11=7) (*=.), gen(water7)

gen toilet = s07a_13
recode toilet (1=1) (2=2) (3=3) (4=4) (5=9) (*=.)

gen hastoilet = (toilet < 5) if !mi(toilet)

gen toiletdrain = s07a_14
recode toiletdrain (1=1) (2=2) (3=3) (4=4) (5=9) (*=.)

gen toiletshare = s07a_15

gen electricity = (s07a_16 == 1) if !mi(s07a_16)

gen garbdisp = s07a_18
recode garbdisp (5 6=1) (2 4=2) (1 3=3) (7=9) (*=.)

gen fuelcook = s07a_22
recode fuelcook (6=1) (3=2) (4=3) (1=4) (2 5=9) (7=.) (*=.)

* --- Service expenditures (available in 2021) ---
gen expwater    = s07a_12 * 12 if s07a_12 < 99995
gen expelec     = s07a_17 * 12 if s07a_17 < 99995
gen expfuelcook = s07a_23 * 12 if s07a_23 < 99995
gen exptel      = s07a_27 * 12 if s07a_27 < 99995
gen expcel      = .
gen expint      = .
egen expteltot  = rowtotal(exptel expcel expint), m
egen expbstot   = rowtotal(expwater expelec expfuelcook), m
egen expservtot = rowtotal(expbstot expteltot), m

* --- Rent expenditure (available in 2021) ---
set seed 0313237799
gen exprent_c = s07a_04 if s07a_04 < 99995
qui: sum exprent_c
cap drop out
gen out = r(mean) + (3*r(sd))
replace exprent_c = . if exprent_c > out
drop out

gen exprent_e = s07a_05 if s07a_05 < 99995
gen exprent_f = .

replace exprent_c = exprent_c * 12
replace exprent_e = exprent_e * 12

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

import spss using "$in/EH`year'_Gastos Alimentarios.sav", clear
ren folio _idcheck

gen item = producto
recode item (1/7=1) (8/15=2) (16=3) (17/23=4) (24/26=5) (27/34=6) ///
	(35/45=7) (46/49=8) (50/51=9) (52/55=10) (56/57=11)

* Purchased value (annualized)
freqme s09a_04, fvar(s09a_02) yearly exp
gen va_buy = freqed

* Self-consumption (annualized)
freqme s09a_07, fvar(s09a_05) yearly exp
gen va_sc = freqed

* Transfers in-kind (annualized)
gen va_tr = s09a_09 * 12

* Total
egen va_tot = rowtotal(va_buy va_sc va_tr), m

collapse (sum) fexp_1=va_buy fexp_2=va_sc fexp_3=va_tr expfood=va_tot, by(_idcheck)

* Placeholder expenditure variables (not available in 2021)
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
