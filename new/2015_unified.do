clear all
set more off
*==============================================================================*
*  UNIFIED HARMONIZATION — BOLIVIA HOUSEHOLD SURVEY 2015
*  Single do-file: opens each raw file ONCE, produces one harmonized dataset.
*  Replaces M0-M6 modular pipeline.
*==============================================================================*

*------------------------------------------------------------------------------*
*                           WORKING DIRECTORIES
*------------------------------------------------------------------------------*

local year      2015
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

global in       "${data}/`year'/bd35/"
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
cap confirm file "${data}/`year'/bd35/EH2015_PERSONA.sav"
if _rc {
	global in "$path/_data(raw)/`year'/bd35/"
}


*##############################################################################*
*#                                                                            #*
*#        PART A:  PERSON-LEVEL DATA  (single import)                         #*
*#                                                                            #*
*##############################################################################*

import spss using "$in/EH2015_PERSONA.sav", clear
qui destring _all, replace

ren folio _idcheck
ren nro   idper

gen age = s2a_03 if s2a_03 < 100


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
gen female = (s2a_02==2) if !mi(s2a_02)

cap drop marital
gen marital = s2a_10
recode marital (2=1) (3=2) (1=3) (4 5=4) (6=5) (*=.)

* Date of birth
gen _d1 = s2a_04b   // month
gen _d2 = s2a_04a   // day
gen _d3 = s2a_04c   // year
gen bdate = mdy(_d1, _d2, _d3)
format bdate %td
drop _d1 _d2 _d3

* Computed age
personage bdate, currdate(mdy(11,30,`year')) gen(age_c)

* --- Household relationships ---
cap drop relat
gen relat = s2a_05
recode relat (1=1) (2=2) (3=3) (6=4) (8=5) (4=6) (5 7 9=7) (11=8) (10 12=9) (*=.)

recode relat (1/7=1) (8/9=0) (*=.), gen(hhmember)
recode relat (1=1) (2/9=0) (*=.), gen(head)

cap gen mother = s2a_06c if s2a_06c < 20
cap gen father = s2a_06b if s2a_06b < 20

bys idhh: egen hhsize    = total(hhmember)
bys idhh:  gen hhsize_nf = _N


*==============================================================================*
*  A1.  EDUCATION  (was M2)
*==============================================================================*

gen ed_mod_age = 4
gen literacy   = (s5a_1==1) if !mi(s5a_1)
gen math0      = .
gen enroll     = (s5a_4==1) if !mi(s5a_4) & (age >= ed_mod_age)
gen attend     = (s5b_10==1) if enroll == 1
gen whyout     = .

gen atschool = (enroll==1 & attend==1) if !mi(enroll) & (age >= ed_mod_age)
replace atschool = 1 if enroll == 1

gen school = s5a_9 if atschool == 1
recode school  1=1  2=2

* Previous education years
eduvars if age > ed_mod_age, preved level(s5a_3a) grade(s5a_3b) year(`year')

* Current education years
eduvars if age > ed_mod_age, eduyrs level(s5a_2a) grade(s5a_2b) year(`year')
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
replace educat = 8  if (`level'==76 | `level'==77 | `level'==79)
replace educat = 9  if (`level'==72)
replace educat = 10 if (`level'==73 | `level'==74 | `level'==75)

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
eduvars if age < 21, eduyrs_at level(s5a_5a) grade(s5a_5b) year(`year')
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
gen worked_7a = (s6a_01==1) if !mi(s6a_01)

gen worked_7b = s6a_02
recode worked_7b (1/6=1) (7=0) (*=.)

gen abscent   = s6a_03
recode abscent (1/7=1) (8=0) (*=.)

gen available = (s6a_04==1) if !mi(s6a_04)
gen search    = (s6a_05==1) if !mi(s6a_05)
gen foundjob  = (s6a_10a==1) if !mi(s6a_10a)
gen waiting   = (s6a_10a==2) if !mi(s6a_10a)
egen flag_discour = anymatch(s6a_10a) if !mi(s6a_10a), v(3 4 5)
gen wkbefore  = (s6a_07==1) if !mi(s6a_07)
gen wkbefore2 = (s6g_51==1) if !mi(s6g_51)

* Activity condition (creates emppri, unemp, unemp2, unemp3, etc.)
condact, workage(14)

cap gen empsec = (s6d_34==1) if emppri==1
if _rc gen empsec = .

* --- Search activity ---
* 2015 uses s6a_06a/b/c with values 1-7 (different structure from 2019)
cap confirm variable s6a_06a
if !_rc {
	gen hsearch1 = .
	gen hsearch2 = .
	gen hsearch3 = .
	gen hsearch4 = .
	gen hsearch5 = .
	gen hsearch6 = .
	gen hsearch7 = .
	gen hsearch9 = .
	* Recode search strategies to match harmonized categories
	* 2015: 1=Employers, 2=Announcements, 3=Employment services,
	*       4=Friends/Relatives, 5=Get capital/clients, 6=Newspaper/Internet, 7=Other
	tempvar sd1 sd2 sd3
	gen `sd1' = s6a_06a
	gen `sd2' = s6a_06b
	gen `sd3' = s6a_06c
	foreach x in `sd1' `sd2' `sd3' {
		recode `x' (1=1) (2=2) (3=3) (4=4) (5=5) (6=6) (7=9) (*=.)
	}
	foreach x of numlist 1/6 9 {
		replace hsearch`x' = 0 if search == 1
		replace hsearch`x' = 1 if (`sd1' == `x' | `sd2' == `x' | `sd3' == `x') & search == 1
	}
	replace hsearch7 = .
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

gen whyoutlf = s6a_09a
recode whyoutlf (1=1) (2=2) (3 5=3) (4=4) (6=9)

gen whyunemp = s6g_50
gen duratun_m = s6a_08a
gen duratun_u = s6a_08b
gen     duratun = duratun_m / 52  if duratun_u == 2  // weeks->months
replace duratun = duratun_m / 12  if duratun_u == 4  // months->years (kept as years)
replace duratun = duratun_m       if duratun_u == 8  // years
drop duratun_m duratun_u

* --- Worked hours ---
gen days1  = s6b_22
gen hours1 = s6b_23a

cap gen days2  = s6e_39ba
if _rc gen days2 = .

cap gen hours2 = s6e_39bb
if _rc gen hours2 = .

whrs, nonzero

* --- Underemployment ---
gen punder = (s6g_46==1 & s6g_47==1) if emppri == 1
gen under1 = (punder==1 & tothrs<=30) if emppri == 1
gen under2 = (tothrs <= 30) if emppri == 1
gen whyunder = s6g_49

* --- Occupation codes (COB/ISCO) ---
cap confirm variable s6b_11acod
if !_rc {
	* already named correctly — no rename needed
}
else {
	cap ren s6b_11a s6b_11acod
}
isco if emppri == 1, codvar(s6b_11acod) iso(BOL) version(08)

* --- Activity codes (CAEB/ISIC) ---
cap confirm variable s6b_12acod
if !_rc {
	* already named correctly — no rename needed
}
else {
	cap ren s6b_12a s6b_12acod
}
isic if emppri == 1, codvar(s6b_12acod) iso(BOL) version(08)

* --- Employment category ---
* 2015: 1=obrero, 2=empleado, 3=cuenta propia, 4=empleador con salario,
*       5=empleador sin salario, 6=cooperativista, 7=no remunerado, 8=domestico
local cvar s6b_16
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
gen admin4 = s6b_18 if emppri == 1
recode admin4 (1 2=1) (3=2) (4=3) (5 6=4) (*=.)
recode admin4 (1=1) (2 3=2) (4=3) (*=.), gen(admin3)
gen public = (admin3 == 1) if !mi(admin3)

gen taxdesc  = s6b_19 if emppri == 1
gen taxid    = (taxdesc == 1) if emppri != . & !mi(taxdesc)
gen account  = .

gen contract = s6b_17 if emppri == 1
recode contract (1=1) (2=2) (4=3) (3 5=4) (*=.)

gen local    = s6b_20a if emppri == 1

gen firm2size = s6b_21 if emppri == 1 & s6b_21 < 88000
gen firmsize  = firm2size
recode firmsize (1/4=1) (5/9=2) (10/14=3) (15/19=4) (20/49=5) (50/99=6) (100/20000=7) (*=8)

* --- Benefits ---
gen ss_short = (s6c_29b==1) if !mi(s6c_29b) & emppri == 1

cap gen afp = (s6g_52b==1) if !mi(s6g_52b)
if _rc gen afp = .

* 2015: ss_long not available (afp exists but no "aporta" question)
gen ss_long = .

cap gen aguinaldo = (s6c_26b > 0) if !mi(s6c_26b) & emppri == 1
if _rc gen aguinaldo = .

gen vacation = (s6c_29a==1) if !mi(s6c_29a) & emppri == 1

cap gen union = (s6g_52a==1) if !mi(s6g_52a) & emppri == 1
if _rc gen union = .

* --- Tenure ---
* 2015 uses s6b_14a/b for tenure (simpler structure than 2019)
gen     tenure = s6b_14a / 52 if s6b_14b == 2
replace tenure = s6b_14a / 12 if s6b_14b == 4
replace tenure = s6b_14a      if s6b_14b == 8
gen tenuresq = tenure * tenure

gen     wexp = s6b_15a / 52 if s6b_15b == 2
replace wexp = s6b_15a / 12 if s6b_15b == 4
replace wexp = s6b_15a      if s6b_15b == 8
gen wexpsq = wexp * wexp

* --- Primary salaried income ---
freqme s6c_25a, fvar(s6c_25b) wdays(days1) monthly m
gen ysal1net = freqed

gen naysal1net = mi(ysal1net) if emppri == 1
replace naysal1net = 1 if ysal1net == 0
replace naysal1net = . if emppri != 1 | (emppri == 1 & salaried != 1)

* Extra income components
gen ysal1ben_1 = s6c_26a if s6c_26a < 99995
replace ysal1ben_1 = ysal1ben_1 / 12

gen ysal1ben_2 = s6c_26b if s6c_26b < 99995
replace ysal1ben_2 = ysal1ben_2 / 12

freqme s6c_27aa, fvar(s6c_27ab) wdays(days1) monthly m mcut(99995)
cap gen ysal1ben_3 = freqed
if _rc gen ysal1ben_3 = .

freqme s6c_27ba, fvar(s6c_27bb) wdays(days1) monthly m mcut(99995)
cap gen ysal1ben_4 = freqed
if _rc gen ysal1ben_4 = .

* Subsidio de lactancia (min wage = 1656 for 2015)
cap gen ysal1ben_5 = (s6c_28a1 * 1656) / 12 if s6c_28a == 1
if _rc gen ysal1ben_5 = .

* Bono de natalidad (min wage = 1656 for 2015)
cap gen ysal1ben_6 = 1656 / 12 if s6c_28b == 1
if _rc gen ysal1ben_6 = .

egen ysal1ben = rowtotal(ysal1ben_1-ysal1ben_6), m

* In-kind income
* 2015 uses s6c_30a1a/b, s6c_30b1a/b, etc. (different from 2019 s6c_30a2/a1)
freqme s6c_30a1a, fvar(s6c_30a1b) wdays(days1) monthly m mcut(99995)
cap gen ysal1esp_1 = freqed
if _rc gen ysal1esp_1 = .

freqme s6c_30b1a, fvar(s6c_30b1b) wdays(days1) monthly m mcut(99995)
cap gen ysal1esp_2 = freqed
if _rc gen ysal1esp_2 = .

freqme s6c_30c1a, fvar(s6c_30c1b) wdays(days1) monthly m mcut(99995)
cap gen ysal1esp_3 = freqed
if _rc gen ysal1esp_3 = .

freqme s6c_30d1a, fvar(s6c_30d1b) wdays(days1) monthly m mcut(99995)
cap gen ysal1esp_4 = freqed
if _rc gen ysal1esp_4 = .

freqme s6c_30e1a, fvar(s6c_30e1b) wdays(days1) monthly m mcut(99995)
cap gen ysal1esp_5 = freqed
if _rc gen ysal1esp_5 = .

egen ysal1esp = rowtotal(ysal1esp_1-ysal1esp_5), m

* --- Primary independent income ---
freqme s6d_31a, fvar(s6d_31b) wdays(days1) monthly m
cap gen yind1tot = freqed
if _rc gen yind1tot = .

gen nayind1tot = mi(yind1tot) if emppri == 1
replace nayind1tot = 1 if yind1tot == 0
replace nayind1tot = . if emppri != 1 | (emppri == 1 & independent != 1)

freqme s6d_33a, fvar(s6d_33b) wdays(days1) monthly m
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
* 2015 uses s6f_41a/b (not s6f_42a/b as in 2019)
freqme s6f_41a, fvar(s6f_41b) wdays(days2) monthly m
cap gen ysal2net = freqed
if _rc gen ysal2net = .

gen naysal2net = mi(ysal2net) if empsec == 1
replace naysal2net = 1 if ysal2net == 0
replace naysal2net = . if empsec != 1 | (empsec == 1 & !inlist(s6e_36, 3, 4, 5))

* 2015 uses s6f_42a1 for secondary benefits (not s6f_43a1)
cap gen ysal2ben_1 = s6f_42a1 if s6f_42a1 < 99995
if _rc gen ysal2ben_1 = .
replace ysal2ben_1 = ysal2ben_1 / 12

gen ysal2ben_2 = .
egen ysal2ben = rowtotal(ysal2ben_1 ysal2ben_2), m

* 2015 uses s6f_42b1/c1 for secondary in-kind
cap gen ysal2esp_1 = s6f_42b1 if s6f_42b1 < 99995
if _rc gen ysal2esp_1 = .
replace ysal2esp_1 = ysal2esp_1 / 12

cap gen ysal2esp_2 = s6f_42c1 if s6f_42c1 < 99995
if _rc gen ysal2esp_2 = .
replace ysal2esp_2 = ysal2esp_2 / 12

egen ysal2esp = rowtotal(ysal2esp_1 ysal2esp_2), m

* --- Secondary independent income ---
* 2015 uses s6f_43a/b (not s6f_44a/b as in 2019)
freqme s6f_43a, fvar(s6f_43b) wdays(days2) monthly m
cap gen yind2tot = freqed
if _rc gen yind2tot = .

gen nayind2tot = mi(yind2tot) if empsec == 1
replace nayind2tot = 1 if yind2tot == 0
replace nayind2tot = . if yind2tot != 1 | (empsec == 1 & !inlist(s6e_36, 1, 2, 7))

* 2015 uses s6f_45a/b (not s6f_46a/b as in 2019)
freqme s6f_45a, fvar(s6f_45b) wdays(days2) monthly m
cap gen yind2net = freqed
if _rc gen yind2net = .

gen nayind2net = mi(yind2net) if empsec == 1
replace nayind2net = 1 if yind2net == 0
replace nayind2net = . if yind2net != 1 | (empsec == 1 & !inlist(s6e_36, 1, 2, 7))

gen yind2fin = yind2net

* --- Secondary job total ---
* 2015: salaried secondary includes categories 1,2,4,8 (same logic)
egen ysecjb = rowtotal(ysal2net ysal2ben ysal2esp) if inlist(s6e_36, 1, 2, 4, 8), m
replace ysecjb = yind2fin if inlist(s6e_36, 3, 5, 6)
replace ysecjb = 0        if inlist(s6e_36, 7)

gen naysecjb = 0 if empsec == 1
replace naysecjb = 1 if naysal2net == 1 | nayind2net == 1
replace naysecjb = 1 if (ysecjb == 0 & empsec == 1 & !inlist(s6e_36, 6, 7))

* --- Total labor income ---
egen yalljb = rowtotal(yprijb ysecjb), m

gen wagepri = yprijb / (phrs * 4.3)
gen lnwpri  = ln(wagepri)
gen wageall = yalljb / (tothrs * 4.3)
gen lnwall  = ln(wageall)


*==============================================================================*
*  A3.  SOCIAL PROTECTION  (was M4)
*  NOTE: runs BEFORE non-labor income because M3b renames s7a_ variables
*==============================================================================*

* --- Renta Dignidad ---
cap gen rdig = (s7a_1ea == 1) if !mi(s7a_1ea)
if _rc gen rdig = .

cap gen rdig_y = s7a_1eb if rdig == 1
if _rc gen rdig_y = .

* --- Bono Juancito Pinto ---
cap gen bjp = (s5a_8 == 1) if !mi(s5a_8)
if _rc gen bjp = .
gen bjp_y = 200 / 12 if bjp == 1

* --- Bono Juana Azurduy ---
* 2015: BJA data not available in disaggregated form
gen bja_a1 = .
gen bja_a2 = .
gen bja_a  = .
gen bja_a1_y = .
gen bja_a2_y = .
gen bja_a_y  = .
gen bja_b    = .
gen bja_b_y  = .
gen bja_ytot = .

* --- Disability rents ---
* 2015: not available
gen rdisc   = .
gen rdisc_y = .

* --- In-kind transfers ---
cap gen desayuno = (s5a_7 == 1) if !mi(s5a_7)
if _rc gen desayuno = .

* 2015: s4b_16a (not s04b_21b as in 2019)
cap gen sprenat = (s4b_16a == 1) if !mi(s4b_16a)
if _rc gen sprenat = .

cap gen sprenat_y = (s4b_16c * 300) / 12 if sprenat == 1 & s4b_16c <= 4
if _rc gen sprenat_y = .

* --- Other rents ---
* 2015: s7a_1a/b/c (not s07a_01a/b/c)
gen rjub_y = s7a_1a if s7a_1a < 99995
gen rjub   = (rjub_y > 0) if !mi(rjub_y)

gen rben_y = s7a_1b if s7a_1b < 99995
gen rben   = (rben_y > 0) if !mi(rben_y)

gen rinv_y = s7a_1c if s7a_1c < 99995
gen rinv   = (rinv_y > 0) if !mi(rinv_y)

* 2015: s7b_5aa/ab (not s07b_05aa/ab)
freqme s7b_5aa, fvar(s7b_5ab) monthly m mcut(99995)
gen asisfam_y = freqed
gen asisfam   = (asisfam_y > 0) if !mi(asisfam_y)


*==============================================================================*
*  A4.  HEALTH & FECUNDITY  (was M5)
*==============================================================================*

* 2015: s4a_4a/b (not s04a_04a/b)
gen hcare = (s4a_4a != 6) if !mi(s4a_4a)

cap drop aux1 aux2
gen aux1 = s4a_4a
gen aux2 = s4a_4b

foreach x of varlist aux1 aux2 {
	recode `x'  1=1  2=2  2=3  2=4  2=5  *=.
}
forval i = 1/5 {
	egen hcare`i' = anymatch(aux1 aux2), v(`i')
	replace hcare`i' = . if hcare != 1
}
drop aux1 aux2

* 2015: s4b_08a (pregnat coding: 1=currently, 2=was, 3=never)
cap gen pregnat = (s4b_08a == 1) if !mi(s4b_08a) & female == 1
if _rc gen pregnat = .

cap gen pregnat_num = s4b_08b if pregnat == 1
if _rc gen pregnat_num = .

cap gen bornalive = s4b_09
if _rc gen bornalive = .

cap gen childalive = s4b_10
if _rc gen childalive = .

* Last birth age (months)
* 2015: s4b_11 (month) and s4b_11b (year)
cap confirm variable s4b_11
if !_rc {
	cap drop _day _fdate
	gen _day   = 1
	gen _fdate = mdy(s4b_11, _day, s4b_11b)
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
*  NOTE: runs AFTER M4 because this section renames s7a_ and s7b_ variables
*==============================================================================*

* Exchange rates (2015 values)
gen tc  = 6.96       // USD
gen tc2 = 7.4918     // Euro
gen tc3 = 0.5286     // Peso argentino
gen tc4 = 1.7319     // Real
gen tc5 = 0.0097     // Peso chileno
gen tc6 = 2.0117     // Sol
gen tc7 = 1.08889    // Bolivar
gen tc8 = 10.1728    // Libra
gen tc9 = 6.91       // Peso cubano

* (A) Rentas (monthly)
* 2015: s7a_1a/b/c/d/eb (not s07a_01a-d/e0)
cap rename (s7a_1a s7a_1b s7a_1c s7a_1d s7a_1eb) A_#, addnumber

* (B) Rentas propiedades (monthly)
* 2015: s7a_2a/b/c
rename (s7a_2a s7a_2b s7a_2c) B_#, addnumber

* (C) Rentas de capital (annual)
* 2015: s7a_3a/b/c
rename (s7a_3a s7a_3b s7a_3c) C_#, addnumber

* (D) Ingresos extraordinarios (annual)
* 2015: s7a_4a/b/c (only 3 items, not 4 as in 2019)
rename (s7a_4a s7a_4b s7a_4c) D_#, addnumber

* (E) Transferencias
* 2015: only 2 transfer types (not 3 as in 2019)
rename (s7b_5aa s7b_5ba) E_#, addnumber
rename (s7b_5ab s7b_5bb) Ef_#, addnumber

ds E_*
local x = wordcount("`r(varlist)'")
forval i = 1/`x' {
	freqme E_`i', fvar(Ef_`i') monthly
	replace E_`i' = freqed
}

* (F) Remesas
* 2015: s7c_08a and s7c_10
cap confirm variable s7c_08a
if !_rc {
	cap rename (s7c_08a s7c_10) F_#, addnumber
}
else {
	cap rename (s7c_10a s7c_08) F_#, addnumber
}

gen Ff_1 = s7c_07

cap gen Ftc_1 = s7c_08b
if _rc gen Ftc_1 = ""

freqme F_1, fvar(Ff_1) monthly
replace F_1 = freqed

* 2015: Ftc_1 is STRING (A/B/C/D/E/F/G1/G2), not numeric as in 2019
replace F_1 = F_1       if Ftc_1 == "A"
replace F_1 = F_1 * tc2 if Ftc_1 == "B"
replace F_1 = F_1 * tc  if Ftc_1 == "C"
replace F_1 = F_1 * tc3 if Ftc_1 == "D"
replace F_1 = F_1 * tc4 if Ftc_1 == "E"
replace F_1 = F_1 * tc5 if Ftc_1 == "F"
replace F_1 = F_1 * tc6 if Ftc_1 == "G1"
replace F_1 = F_1 * tc7 if Ftc_1 == "G2"

* To monthly terms
ds B_* C_* D_*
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
*  A7.  ETHNIC IDENTITY  (NEW — never in M0-M6)
*==============================================================================*

* Force-destring language/ethnicity variables (may be string after SPSS import)
foreach v in s2a_07a s2a_07b s2a_07c s2a_07_1 s2a_07_2 s2a_07_3 s2a_08 s2a_09 {
	cap destring `v', replace
}

* Self-identification as indigenous
* s2a_09: check if available in 2015 (NOT FOUND in some datasets)
cap confirm variable s2a_09
if !_rc {
	gen byte eth0 = (s2a_09 == 1) if !mi(s2a_09)
}
else {
	gen byte eth0 = .
}

* Speaks indigenous language (any of language slots)
* 2015: check s2a_07 variants
cap confirm numeric variable s2a_07_1
if !_rc {
	gen byte _lang1 = (s2a_07_1 != 6 & s2a_07_1 <= 37 & !mi(s2a_07_1))
	gen byte _lang2 = (s2a_07_2 != 6 & s2a_07_2 <= 37 & !mi(s2a_07_2))
	gen byte _lang3 = (s2a_07_3 != 6 & s2a_07_3 <= 37 & !mi(s2a_07_3))
	gen byte eth1 = (_lang1 == 1 | _lang2 == 1 | _lang3 == 1) ///
		if !mi(s2a_07_1)
	drop _lang1 _lang2 _lang3
}
else {
	* Try alternative naming for 2015
	cap confirm numeric variable s2a_07a
	if !_rc {
		gen byte _lang1 = (s2a_07a != 6 & s2a_07a <= 37 & !mi(s2a_07a))
		cap gen byte _lang2 = (s2a_07b != 6 & s2a_07b <= 37 & !mi(s2a_07b))
		if _rc gen byte _lang2 = 0
		cap gen byte _lang3 = (s2a_07c != 6 & s2a_07c <= 37 & !mi(s2a_07c))
		if _rc gen byte _lang3 = 0
		gen byte eth1 = (_lang1 == 1 | _lang2 == 1 | _lang3 == 1) ///
			if !mi(s2a_07a)
		drop _lang1 _lang2 _lang3
	}
	else {
		gen byte eth1 = .
	}
}

* Mother tongue indigenous
cap confirm numeric variable s2a_08
if !_rc {
	gen byte eth2 = (s2a_08 != 6 & s2a_08 <= 37 & !mi(s2a_08))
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
foreach v in ylab yprilab yseclab condact yhog niv_ed_d {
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
	/* raw vars (INE) */      ylab yprilab yseclab condact yhog niv_ed_d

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

import spss using "$in/EH2015_VIVIENDA.sav", clear
qui destring _all, replace
ren folio _idcheck

* --- Ownership ---
gen dwtype = s1a_01
recode dwtype (1/2=1) (3=2) (4=3) (5=4) (6=5) (*=.)

gen ownhouse = s1a_02
recode ownhouse (2 3=1) (1=2) (6=3) (4=4) (5=5) (7=9) (*=.)

* --- Building materials ---
* 2015: wall is s1a_07 (not s01a_06); s1a_05-06 are social housing questions
gen dwwall = s1a_07
recode dwwall (2=1) (6=2) (1=3) (5=4) (3 4 7=9) (*=.)

gen dwplast = (s1a_08 == 1) if !mi(s1a_08)

gen dwroof = s1a_09
recode dwroof (4=1) (1=2) (3=3) (2=4) (5=9) (*=.)

gen dwfloor = s1a_10
recode dwfloor (1=1) (7=2) (5=3) (6=4) (2 3=5) (4 8=9) (*=.)

gen rooms    = s1a_26
gen bedrooms = s1a_27

* --- Basic services ---
gen water11 = s1a_11
recode water11 (1=1) (2=2) (3=3) (4=4) (5 6=5) (7=6) (8=7) (9=8) (10=9) (11=10) (12=11) (*=.)

recode water11 (1/2=1) (3=2) (4 5 7=3) (6 8=4) (9=5) (10=6) (11=7) (*=.), gen(water7)

gen toilet = s1a_14
recode toilet (1=1) (2=2) (3=3) (4=4) (5=9) (*=.)

gen hastoilet = (toilet < 5) if !mi(toilet)

gen toiletdrain = s1a_15
recode toiletdrain (1=1) (2=2) (3=3) (4=4) (5=9) (*=.)

gen toiletshare = (s1a_16 == 2) if !mi(s1a_16)

gen electricity = (s1a_18 == 1) if !mi(s1a_18)

gen garbdisp = s1a_20
recode garbdisp (5 6=1) (2 4=2) (1 3=3) (7=9) (*=.)

gen fuelcook = s1a_24
recode fuelcook (6=1) (3=2) (4=3) (1=4) (2=9) (7=.) (*=.)

* --- Service expenditures ---
gen expwater    = s1a_13 * 12 if s1a_13 < 99995
gen expelec     = s1a_19 * 12 if s1a_19 < 99995
gen expfuelcook = s1a_25 * 12 if s1a_25 < 99995
gen exptel      = s1a_29 * 12 if s1a_29 < 99995
gen expcel      = .
gen expint      = .
egen expteltot  = rowtotal(exptel expcel expint), m
egen expbstot   = rowtotal(expwater expelec expfuelcook), m
egen expservtot = rowtotal(expbstot expteltot), m

* --- Rent imputation ---
gen exprent_c   = s1a_03 if s1a_03 < 99995    // observed rent
gen exprent_e   = s1a_04 if s1a_04 < 99995    // estimated rent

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

import spss using "$in/EH2015_GASTOS ALIMENTARIOS.sav", clear
qui destring _all, replace
ren folio _idcheck

* 2015: item variable is nproducto (not producto as in 2019)
gen item = nproducto
recode item (1/9=1) (10/19=2) (20/22=3) (25/29=4) (23/24=5) (30/44=6) ///
	(45/52=7) (53/57=8) (61/63=9) (58/60=10) (64/65=11) (66=12) (*=.)

* Purchased value (annualized)
* 2015: s8a_04 / s8a_02 (not s10a_04 / s10a_02)
freqme s8a_04, fvar(s8a_02) yearly exp
gen va_buy = freqed

* Self-consumption (annualized)
freqme s8a_07, fvar(s8a_05) yearly exp
gen va_sc = freqed

* Transfers in-kind (annualized)
gen va_tr = s8a_09 * 12

* Total
egen va_tot = rowtotal(va_buy va_sc va_tr), m

collapse (sum) fexp_1=va_buy fexp_2=va_sc fexp_3=va_tr expfood=va_tot, by(_idcheck)

* Placeholder expenditure variables (not available in unified import)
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
