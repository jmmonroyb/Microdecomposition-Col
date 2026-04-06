*===================================================================*
* WORLD BANK - PRMPR						   						*
* PROYECT: Microdecomposition Colombia							    *
*								   									*
* 09- POPULATION DECOMPOSITION					    				*
*								    								*
*-------------------------------------------------------------------*
*								    								*
* Author: Juan Manuel Monroy based on Sergio Olivieri  				*
* Update: 11/5/2017						        					*
*===================================================================*

args t0 t1 mem_rel prior_wgt nw_names


foreach nw_name in `nw_names' {

  if scalar(total_`nw_name'_`t1') != scalar(total_`nw_name'_`t0') {
    tempvar factor_`nw_name' 
    loc total_p = total_`nw_name'_`t1'
    loc varlist : rownames(mean_`nw_name'_`t0')
    maxentropy `varlist' if `mem_rel' == 1 & year == `t0', matrix(mean_`nw_name'_`t1') prior(`prior_wgt') generate(`factor_`nw_name'') total(`total_p')

    bysort id: gen sim_`nw_name'_wgt = `prior_wgt' * `factor_`nw_name''[1]/_sumw_`nw_name'_`t0'
    la var sim_`nw_name'_wgt "Simulated `nw_name' weights with population `t1'"

  }

  if scalar(total_`nw_name'_`t1') == scalar(total_`nw_name'_`t0') {
    gen sim_`nw_name'_wgt = `prior_wgt'    
    la var sim_`nw_name'_wgt "Simulated `nw_name' weights with population `t1'"
  }

* Keep the last name which is the accumulation of demographic effects
    loc name "`nw_name'"
 
}

* RENAME USUAL WEIGHTS FOR LAST WEIGHTS IN ORDER TO BE USED IN FOLLOWING STEPS
rename `prior_wgt' `prior_wgt'_`t0'
rename  sim_`name'_wgt `prior_wgt' 



