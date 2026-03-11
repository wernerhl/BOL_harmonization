# Bolivia Household Survey -- Harmonized Variable Dictionary

**Coverage:** 2011--2024 (14 annual waves)
**Source:** Encuesta de Hogares (EH), Instituto Nacional de Estadistica (INE)
**Pipeline:** Unified do-files (`YYYY_unified.do`) producing `_temp/YYYY.dta`
**~195 harmonized variables** across 3 merged file blocks (persons, dwellings, expenditure)

---

## A0. Identifiers, Geography, Sampling & Demographics

| Variable | Type | Label | Notes |
|----------|------|-------|-------|
| `version` | str | Version tag | "Beta 0" |
| `version_date` | str | Processing date | `$S_DATE` |
| `year` | int | Survey year | 2011--2024 |
| `country` | str | Country name | "Bolivia" |
| `ISO` | str | ISO-3166 alpha-3 | "BOL" |
| `ISO_cod` | str | ISO-3166 numeric | "068" |
| `region` | int | Department code | 1--9 (from `depto` / `id01`) |
| `city` | int | City code | Always missing (placeholder) |
| `rural` | bin | Rural area | 1 if area==2 |
| `psu` | num | Primary sampling unit | From `upm` |
| `strata1` | num | Sampling stratum | From `estrato` |
| `strata2` | num | Secondary stratum | Always missing (placeholder) |
| `wt_hh` | num | Household expansion weight | From `factor` |
| `idhh` | str | Household ID | "068-YYYY-######DD" constructed |
| `idper` | int | Person number within HH | From `nro` |
| `female` | bin | Female | 1 if sex==2 |
| `age` | int | Age in years | Capped <100 |
| `age_c` | num | Computed age | From birthdate via `personage` ado |
| `bdate` | date | Date of birth | `%td` format |
| `marital` | cat | Marital status | 1=married, 2=cohabiting, 3=single, 4=separated/divorced, 5=widowed |
| `relat` | cat | Relationship to head | 1=head, 2=spouse, 3=child, 4=parent, 5=other rel., 6=sibling, 7=other family, 8=domestic worker, 9=non-family |
| `hhmember` | bin | Household member | 1 if relat 1--7 |
| `head` | bin | Household head | 1 if relat==1 |
| `mother` | int | Mother's person number | Within-HH link |
| `father` | int | Father's person number | Within-HH link |
| `hhsize` | int | Household size (members) | Count of hhmember==1 |
| `hhsize_nf` | int | Total persons in HH | Including non-family |
| `_idcheck` | str | Original HH ID (`folio`) | Validation; ordered last |

---

## A1. Education

| Variable | Type | Label | Notes |
|----------|------|-------|-------|
| `ed_mod_age` | int | Education module min age | Always 4 |
| `literacy` | bin | Can read and write | |
| `math0` | . | Numeracy | Always missing (placeholder) |
| `enroll` | bin | Currently enrolled in school | |
| `attend` | bin | Currently attending | Conditional on enrolled |
| `whyout` | cat | Reason not attending | 1=vacation, 2=illness, 3=economic, 4=work, 5=distance, 6=family, 8=other; missing in 2019+ |
| `atschool` | bin | Enrolled AND attending | |
| `school` | cat | School type | 1=public, 2=private |
| `preved` | int | Previous education (years) | Via `eduvars` ado |
| `eduyrs` | int | Completed years of education | Via `eduvars` ado |
| `educat` | cat | Education level attained | 0=none, 1=preschool, 2=pre-primary, 3=primary inc., 4=primary comp., 5=secondary inc., 6=secondary comp., 7=normalista, 8=technical, 9=university, 10=postgrad |
| `educat_ISCED` | cat | ISCED-2011 mapping | 0,1,2,3,5,6,7,8 |
| `eduyrs_at` | int | Years currently being attained | Age <21 only |
| `educat_at` | cat | Level currently enrolled | 0=pre-primary, 1=primary, 2=secondary |

---

## A2. Labor Force Status

| Variable | Type | Label | Notes |
|----------|------|-------|-------|
| `emppri` | bin | Employed (primary) | Via `condact` ado |
| `empsec` | bin | Has secondary job | |
| `unemp` | bin | Unemployed (open, 1-week ref) | searched OR found job |
| `unemp2` | bin | Unemployed (4-week ref) | found job only |
| `unemp3` | bin | Unemployed (expanded) | found job OR waiting |
| `outgoing` | bin | Cesante (lost previous job) | |
| `incoming` | bin | Aspirante (first-time seeker) | |
| `active` | bin | Economically active | emppri==1 OR unemp==1 |
| `inactive` | bin | Economically inactive | |
| `inactive_p` | bin | Inactive -- permanent | Never worked before |
| `inactive_t` | bin | Inactive -- temporary | Worked before |
| `actstatus` | cat | Activity status | 1=employed, 2=outgoing, 3=incoming, 4=inactive_t, 5=inactive_p |
| `search` | bin | Actively searching for work | |
| `discour` | bin | Discouraged worker | Inactive + would accept |
| `whynsearch` | cat | Why not searching | 1=found job, 2=waiting, 3=discouraged |
| `whyoutlf` | cat | Reason out of labor force | 1=student, 2=homemaker, 3=retired/disabled, 4=other |
| `whyunemp` | cat | Reason for unemployment | Missing in 2024 |
| `hsearch1`--`hsearch9` | bin | Job search methods | 7 binary dummies; missing in 2024 |
| `duratun` | num | Unemployment duration (months) | Missing in 2024 |

---

## A2. Hours & Underemployment

| Variable | Type | Label | Notes |
|----------|------|-------|-------|
| `phrs` | num | Primary weekly hours | days1 * hours1 via `whrs` ado |
| `shrs` | num | Secondary weekly hours | days2 * hours2 via `whrs` ado |
| `tothrs` | num | Total weekly hours | rowtotal(phrs shrs) |
| `punder` | bin | Visible underemployment | Wants more + available; missing 2024 |
| `under1` | bin | Underemployed (tothrs<=30) | |
| `under2` | bin | Underemployed (alt def) | |

---

## A2. Occupation & Industry

| Variable | Type | Label | Notes |
|----------|------|-------|-------|
| `ocup` | int | ISCO occupation code | Via `isco` ado |
| `cob2` | int | COB 2-digit occupation | Via `isco` ado |
| `cob4` | int | COB 4-digit occupation | Via `isco` ado |
| `sector` | int | Economic sector | Via `isic` ado |
| `caeb2` | int | CAEB 2-digit industry | Via `isic` ado |
| `caeb4` | int | CAEB 4-digit industry | Via `isic` ado |

---

## A2. Employment Characteristics

| Variable | Type | Label | Notes |
|----------|------|-------|-------|
| `categ` | cat | Employment category | 1=employer, 2=self-employed, 3=coop, 4=employee, 5=domestic, 6=unpaid family, 7=apprentice |
| `salaried` | bin | Salaried worker | Employee, employer, domestic |
| `independent` | bin | Independent worker | Self-employed, cooperative |
| `admin4` | cat | Firm admin type (4-cat) | |
| `admin3` | cat | Firm admin type (3-cat) | 1=public, 2=formal private, 3=informal private |
| `public` | bin | Public sector | |
| `contract` | cat | Contract type | 1=indefinite, 2=fixed, 3=por obra, 4=none; missing 2024 |
| `local` | bin | Fixed workplace | Missing 2024 |
| `firm2size` | int | Firm size (exact) | |
| `firmsize` | cat | Firm size category | 1=1-4, 2=5-9, 3=10-14, 4=15-19, 5=20-49, 6=50-99, 7=100+ |
| `taxdesc` | cat | Tax registration | Missing in some years |
| `taxid` | bin | Has tax ID | Derived from taxdesc |
| `account` | bin | Keeps accounts | 2019 only |

---

## A2. Benefits & Experience

| Variable | Type | Label | Notes |
|----------|------|-------|-------|
| `ss_short` | bin | Short-term social security | Health insurance from employer |
| `ss_long` | bin | Long-term social security | Pension beyond AFP |
| `afp` | bin | AFP pension contribution | |
| `aguinaldo` | bin | Christmas bonus received | |
| `vacation` | bin | Paid vacation | Missing 2024 |
| `union` | bin | Union member | Missing 2024 |
| `tenure` | num | Job tenure (years) | |
| `tenuresq` | num | Tenure squared | |
| `wexp` | num | Work experience (years) | Missing 2024 |
| `wexpsq` | num | Experience squared | Missing 2024 |

---

## A2. Labor Income -- Primary Job (Salaried)

| Variable | Type | Label | Notes |
|----------|------|-------|-------|
| `ysal1net` | num | Primary salaried income (monthly) | Via `freqme` ado |
| `naysal1net` | bin | Missing/zero flag | |
| `ysal1ben_1` | num | Prima/bonus (annual/12) | |
| `ysal1ben_2` | num | Aguinaldo (annual/12) | |
| `ysal1ben_3` | num | Commissions (via `freqme`) | **Excluded from total in 2011--2019** |
| `ysal1ben_4` | num | Overtime income (via `freqme`) | |
| `ysal1ben_5` | num | Subsidio de lactancia | min_wage * months / 12 |
| `ysal1ben_6` | num | Bono de natalidad | min_wage / 12 |
| `ysal1ben` | num | Total benefits | Sum of _1,_2,_4,_5,_6 (excl. _3 in 2011--2019) |
| `ysal1esp_1`--`_5` | num | In-kind income components | Food, transport, housing, etc. |
| `ysal1esp` | num | Total in-kind income | Sum of _1 through _5 |

---

## A2. Labor Income -- Primary Job (Independent)

| Variable | Type | Label | Notes |
|----------|------|-------|-------|
| `yind1tot` | num | Gross independent income (monthly) | Via `freqme` |
| `nayind1tot` | bin | Missing/zero flag | |
| `yind1net` | num | Net independent income (monthly) | Via `freqme` |
| `nayind1net` | bin | Missing/zero flag | |
| `yind1fin` | num | Final independent income | = yind1net |

---

## A2. Labor Income -- Primary Total & Secondary

| Variable | Type | Label | Notes |
|----------|------|-------|-------|
| `yprijb` | num | Primary job total income | salaried: ysal1net+ysal1ben+ysal1esp; independent: yind1fin |
| `nayprijb` | bin | Missing/zero flag | |
| `ysal2net` | num | Secondary salaried income | |
| `ysal2ben_1`,`_2` | num | Secondary benefits | |
| `ysal2ben` | num | Secondary benefits total | |
| `ysal2esp_1`,`_2` | num | Secondary in-kind | |
| `ysal2esp` | num | Secondary in-kind total | |
| `yind2tot` | num | Secondary gross independent | |
| `yind2net` | num | Secondary net independent | |
| `yind2fin` | num | Secondary final independent | |
| `ysecjb` | num | Secondary job total | |
| `yalljb` | num | Total labor income | yprijb + ysecjb |

---

## A2. Wages

| Variable | Type | Label | Notes |
|----------|------|-------|-------|
| `wagepri` | num | Primary hourly wage | yprijb / (phrs * 4.3) |
| `lnwpri` | num | Log primary wage | ln(wagepri) |
| `wageall` | num | Total hourly wage | yalljb / (tothrs * 4.3) |
| `lnwall` | num | Log total wage | ln(wageall) |

---

## A3. Social Protection

| Variable | Type | Label | Notes |
|----------|------|-------|-------|
| `rdig` | bin | Renta Dignidad recipient | Universal old-age pension |
| `rdig_y` | num | Renta Dignidad amount (monthly) | |
| `bjp` | bin | Bono Juancito Pinto recipient | School attendance conditional transfer |
| `bjp_y` | num | BJP amount (200/12 monthly) | |
| `bja_a1` | bin | Bono Juana Azurduy -- prenatal | 2019+ only |
| `bja_a2` | bin | BJA -- postnatal | 2019+ only |
| `bja_a` | bin | Any BJA part A | |
| `bja_a1_y`--`bja_b_y` | num | BJA amounts | |
| `bja_ytot` | num | BJA total | |
| `rdisc` | bin | Disability rent | 2019 only |
| `rdisc_y` | num | Disability rent amount | |
| `desayuno` | bin | School breakfast recipient | Missing 2024 |
| `sprenat` | bin | Prenatal subsidy (in-kind) | 2019+ |
| `sprenat_y` | num | Prenatal subsidy imputed value | |
| `rjub` | bin | Receives pension/jubilacion | |
| `rjub_y` | num | Pension amount (monthly) | |
| `rben` | bin | Benemerito income | |
| `rben_y` | num | Benemerito amount | |
| `rinv` | bin | Investment income | |
| `rinv_y` | num | Investment amount | |
| `asisfam` | bin | Family assistance transfers | |
| `asisfam_y` | num | Family assistance amount | Via `freqme` |

---

## A4. Health & Fecundity

| Variable | Type | Label | Notes |
|----------|------|-------|-------|
| `hcare` | bin | Has healthcare access | |
| `hcare1`--`hcare5` | bin | Healthcare type | 1=social security, 2=public, 3=clinic, 4=pharmacy, 5=traditional |
| `pregnat` | bin | Currently pregnant | Missing in some years |
| `pregnat_num` | int | Number of pregnancies | |
| `bornalive` | int | Children born alive | |
| `childalive` | int | Children currently alive | |
| `lastbirth_age` | num | Age at last birth (months) | |

---

## A5. Non-Labor Income (Aggregates)

| Variable | Type | Label | Construction |
|----------|------|-------|-------------|
| `ysstot` | num | Social security total | A_1 + A_2 + A_3 + A_4 (pensions, benemerito, investment, disability) |
| `yprotot` | num | Property + capital income | B_1..B_3 + C_1..C_3 (rents, interest, dividends) |
| `ytrh_1` | num | Private transfers (domestic) | |
| `ytrh_2` | num | Other private transfers | |
| `ytrh_3` | num | Remittances (foreign) | Currency-converted via exchange rates |
| `ytrhtot` | num | Total private transfers | ytrh_1 + ytrh_2 + ytrh_3 |
| `ytrgtot` | num | Government transfers | A_5 (Renta Dignidad) |
| `yothtot` | num | Extraordinary income | D_1..D_4 (inheritance, lottery, insurance, severance) |
| `ynonjb` | num | Total non-labor income | yprotot + ysstot + ytrhtot + ytrgtot |

---

## A6. Household Income Aggregates

| Variable | Type | Label | Construction |
|----------|------|-------|-------------|
| `ypertot` | num | Total personal income | yalljb + ynonjb |
| `hhyjb` | num | HH total labor income | Sum over members |
| `hhyprotot` | num | HH property income | Sum over members |
| `hhysstot` | num | HH social security | Sum over members |
| `hhytrhtot` | num | HH private transfers | Sum over members |
| `hhytrgtot` | num | HH government transfers | Sum over members |
| `hhyothtot` | num | HH extraordinary income | Sum over members |
| `hhynonjb` | num | HH non-labor income | Sum over members |
| `hhytot` | num | HH total income | hhyjb + hhynonjb |
| `ypctot` | num | Per-capita total income | hhytot / hhsize |

---

## A7. Ethnic Identity

| Variable | Type | Label | Notes |
|----------|------|-------|-------|
| `eth0` | bin | Self-identifies as indigenous | |
| `eth1` | bin | Speaks indigenous language | Up to 3 language slots checked |
| `eth2` | bin | Mother tongue is indigenous | |
| `ethF` | cat | Composite ethnicity index | 0=non-indigenous, 1=nominal (1/3), 2=mixed (2/3), 3=dense (3/3) |

---

## B. Dwelling Characteristics (from Vivienda file)

| Variable | Type | Label | Notes |
|----------|------|-------|-------|
| `dwtype` | cat | Dwelling type | 1=house, 2=apartment, 3=room, 4=improvised, 5=other |
| `ownhouse` | cat | Tenure status | 1=owned, 2=rented, 3=ceded, 4=anticresis, 5=other |
| `dwwall` | cat | Wall material | 1=brick, 2=stone, 3=adobe, 4=wood, 9=other |
| `dwplast` | bin | Walls have plastic sheeting | |
| `dwroof` | cat | Roof material | 1=tile, 2=calamina, 3=concrete, 4=straw, 9=other |
| `dwfloor` | cat | Floor material | 1=earth, 2=cement, 3=ceramic, 4=wood, 5=marble, 9=other |
| `rooms` | int | Total rooms | |
| `bedrooms` | int | Bedrooms | |
| `water11` | cat | Water source (detailed) | 11 categories |
| `water7` | cat | Water source (collapsed) | 7 categories |
| `toilet` | cat | Toilet type | Missing in 2011 |
| `hastoilet` | bin | Has toilet | |
| `toiletdrain` | cat | Toilet drainage | |
| `toiletshare` | bin | Shares toilet | |
| `electricity` | bin | Has electricity | |
| `garbdisp` | cat | Garbage disposal | 1=collected, 2=burned/buried, 3=dumped, 9=other |
| `fuelcook` | cat | Cooking fuel | 1=gas, 2=electricity, 3=firewood, 4=dung, 9=other |
| `expwater` | num | Annual water expense | Missing 2024 |
| `expelec` | num | Annual electricity expense | Missing 2024 |
| `expfuelcook` | num | Annual cooking fuel expense | Missing 2024 |
| `exptel` | num | Annual telephone expense | Missing 2024 |
| `expbstot` | num | Total basic services | water+elec+fuel |
| `expservtot` | num | Total service expenditure | basic+telecom |
| `exprent_c` | num | Actual rent paid | Missing 2024 |
| `exprent_e` | num | Self-reported imputed rent | Missing 2024 |

---

## C. Expenditure (from Gastos Alimentarios file)

| Variable | Type | Label | Notes |
|----------|------|-------|-------|
| `fexp_1` | num | Annual food purchased | |
| `fexp_2` | num | Annual food self-consumption | |
| `fexp_3` | num | Annual food in-kind transfers | |
| `expfood` | num | Total annual food expenditure | fexp_1 + fexp_2 + fexp_3 |

---

## INE Validation Variables

| Variable | Type | Label | Notes |
|----------|------|-------|-------|
| `ylab` | num | INE official labor income | For cross-validation |
| `yprilab` | num | INE official primary labor income | |
| `yseclab` | num | INE official secondary labor income | |
| `condact` | cat | INE official activity condition | |
| `yhog` | num | INE official household income | |
| `niv_ed` | cat | INE official education level | |
