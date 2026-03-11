capture program drop makec100
**************************************************************************** 
program define makec100
syntax varlist(max=1 numeric) [if] [fweight] [, by(varname) d10 q20]
quietly {

local wt : word 2 of `exp'

display "`wt'"

if "`by'"=="" {
  tempvar by
  gen `by'=1
  }


sort `by' `varlist'

* Rank of the population
tempvar rank totrank
if "`wt'"=="" {
by `by': gen `rank'=sum(1) 	`if'
}
if "`wt'"~="" {
by `by': gen `rank'=sum(`wt')	`if'
}
egen `totrank'=max(`rank'), by(`by')

capture drop P
gen P=(`rank'/`totrank')*100

* Centiles
capture drop c100
gen c100=.
forvalues c=1( 1)100 {
replace c100=`c' if P>(`c'-1) & P<=(`c')
} 

* Deciles
if "`d10'"~="" {
capture drop d10
gen d10=autocode(c100,10,0,100)
}

* 20 quantiles
if "`q20'"~="" {
capture drop q20
gen q20=autocode(c100,20,0,100)
}

}

end
**************************************************************************** 
