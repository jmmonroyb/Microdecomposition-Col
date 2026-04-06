*==================================================================*
* WORLD BANK - PRMPR						   					   *
* PROYECT: Microdecomposition Sri Lanka							   *
*								   								   *
* 02- POPULATION						   						   *
*								   								   *
*------------------------------------------------------------------*
*								   								   *
* Author: Juan Manuel Monroy based on Sergio Olivieri			   *
* Update: 07/31/2013						   					   *
*==================================================================*
args mem_rel byvars hhd_id prior_wgt t0 t1 nw_name
loc popul ""

foreach year in `t0' `t1' {
 
 drop _all
use "$path_db/col`year'_sim.dta"  

*------------------------------------------------------------------*
* I. DUMMIES BY CROSS CATEGORIES				  				   *
*------------------------------------------------------------------*
egen int groupvar = group(`byvars') if year == `year'
xi i.groupvar, noomit prefix(_by)
unab caliblist: _by*
*------------------------------------------------------------------*
* II. MEANS BY CATEGORY AND TOTAL POPULATION IN BASE YEAR	 	   *
*------------------------------------------------------------------*
total `caliblist' [pw = `prior_wgt'] if year == `year'
mat  aux_`year' = e(b)
sum `prior_wgt' if e(sample) & year == `year'
scalar total_`nw_name'_`year' = r(sum)
mat aux_`year' = aux_`year'/(r(sum))
* Add n-1 restrictions
mat mean_`nw_name'_`year' = aux_`year'

*------------------------------------------------------------------*
* III. CONSTRAINS						 						   *
*------------------------------------------------------------------*
*gsort +`hhd_id' -`mem_rel' if year == `year'
gen long sort = _n if year == `year'
capture drop aux
gen aux = 1 if year == `year'

bysort `hhd_id' (sort): gen byte _first = (_n == 1) if year == `year'
egen _hhsize = sum(aux) if year == `year', by(`hhd_id')

* I use this expression in case of different wgts by individuals
* within the household
bysort `hhd_id' (sort): gen double _sumw_`nw_name'_`year'   = sum(`prior_wgt')    if year == `year'
bysort `hhd_id' (sort): replace    _sumw_`nw_name'_`year'   = _sumw_`nw_name'_`year'[_N] if year == `year'

foreach x of varlist `caliblist' {
        bysort `hhd_id' (sort): gen double m_`nw_name'_`x'_`year' = sum(`x'*`prior_wgt')                if year == `year'
        bysort `hhd_id' (sort): replace    m_`nw_name'_`x'_`year' = m_`nw_name'_`x'_`year'[_N]/_sumw_`nw_name'_`year' if year == `year'
	loc recaliblist`year' `recaliblist`year'' m_`nw_name'_`x'_`year'
  }

* Add n-1 restrictions
loc first: word 1 of `recaliblist`year''
loc recaliblist`year': list recaliblist`year' - first
*mat rownames mean_`nw_name'_`year' = `recaliblist`year''
drop _hhsize groupvar _by* aux sort _first 


save "$path_db/col`year'_sim.dta" , replace

} //year

