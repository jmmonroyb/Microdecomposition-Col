*===================================================================*
* WORLD BANK - PRMPR						    					*
* PROYECT: Poverty Assessment Colombia							    *
*								    								*
* 02- MODEL ESTIMATION.DO					    					*
*								    								*
*-------------------------------------------------------------------*
*								    								*
* Author: Juan Manuel Monroy based on Sergio Olivieri  				*
* Update: 11/20/2017						    					*
*===================================================================*

*===================================================================*
* I. ARGUMENTS		                                    	        *
*===================================================================*
args  y_edu xvar_edu_hh  xvar_edu_s xvar_edu_oth y_occ_s xvar_edu_oth y_occ_hh xvar_occ_hh y_occ_oth xvar_occ_oth y_wage hhead_earn other_earn spouses_earn dep_high_prof reg_high_prof dep_low_prof reg_low_prof t0 t1 

di in ye "`y_edu'" 
di in ye "`xvar_edu_hh'"  
di in ye "`xvar_edu_s'" 
di in ye "`xvar_edu_oth'"
di in ye "`y_occ_s'" 
di in ye "`xvar_edu_oth'" 
di in ye "`y_occ_hh'" 
di in ye "`xvar_occ_hh'" 
di in ye "`y_occ_oth'" 
di in ye "`xvar_occ_oth'" 

di in ye "`y_wage'" 
di in ye "`hhead_earn'" 
di in ye "`other_earn'" 
di in ye "`spouses_earn'"

di in ye "`dep_high_prof'" 
di in ye "`reg_high_prof'" 
di in ye "`dep_low_prof'" 
di in ye "`reg_low_prof'" 
di in ye "`t0'" 
di in ye "`t1'" 



*-------------------------------------------------------------------*
* II. OPEN DATASET
*-------------------------------------------------------------------*
foreach year in `t0' `t1' {

drop _all
use "$path_db/col.dta"
keep if year == `year'
keep if urbano==1
set seed 12121212



*-------------------------------------------------------------------*
* I. EDUCATION MODELS
*-------------------------------------------------------------------*

* I.1 Multinomial EDUCATION HHead
mlogit    `y_edu' `xvar_edu_hh' [aw = pondera] if jefe == 1 & year == `year', baseoutcome(2)  vce(robust) iter(20)
outreg2 using "$path_tab/edu_hhd_`year'.txt", addstat("Pseudo R2", e(r2_p)) replace
param_res `y_edu'  jefe if jefe == 1 & year == `year', suffix(edu) year("`year'") yearini("`t0'")
if `year'  == `t0' glo education "$edu"
* I.2 Multinomial EDUCATION Spouses
mlogit    `y_edu' `xvar_edu_hh' [aw = pondera] if spouses == 1 & year == `year', baseoutcome(2)  vce(robust)  iter(20)
outreg2 using "$path_tab/edu_sp_`year'.txt", addstat("Pseudo R2", e(r2_p)) replace
param_res `y_edu'  spouses if spouses == 1 & year == `year', suffix(edu) year("`year'") yearini("`t0'")
if `year'  == `t0' glo education  "$education $edu" 
* I.3 Multinomial EDUCATION Others
mlogit    `y_edu' `xvar_edu_oth' [aw = pondera] if others == 1 & year == `year', baseoutcome(2)  vce(robust) iter(20)
outreg2 using "$path_tab/edu_oth_`year'.txt", addstat("Pseudo R2", e(r2_p)) replace
param_res `y_edu'  others if others == 1 & year == `year', suffix(edu) year("`year'") yearini("`t0'")
if `year'  == `t0' glo education "$education $edu"

*-------------------------------------------------------------------*
* II. OCCUPATION MODEL
*-------------------------------------------------------------------*
* II.1 Multinomial OCCUPATION/SECTOR HHead
mlogit `y_occ_hh' `xvar_occ_hh' [aw = pondera]   if jefe == 1 & year == `year', baseoutcome(5) vce(robust) iter(20)
outreg2 using "$path_tab/occ_hhd_`year'.txt", addstat("Pseudo R2", e(r2_p)) replace
param_res `y_occ_hh' jefe if jefe == 1 & year ==`year', suffix(occ) year("`year'") yearini("`t0'")
if `year'  == `t0' glo occ_hh "$occ"

* II.3 Multinomial OCCUPATION/SECTOR Others
mlogit `y_occ_oth' `xvar_occ_oth' [aw = pondera] if others  == 1 & year == `year', baseoutcome(5) vce(robust) iter(20)
outreg2 using "$path_tab/occ_oth_`year'.txt", addstat("Pseudo R2", e(r2_p)) replace
param_res `y_occ_oth' others if others == 1 & year == `year', suffix(occ) year("`year'") yearini("`t0'")
if `year'  == `t0' glo occ_oth "$occ"

* II.2 Multinomial OCCUPATION/SECTOR spouses
mlogit relab_s `xvar_occ_hh' [aw = pondera]   if spouses == 1 & year == `year', baseoutcome(5) vce(robust) iter(20)
outreg2 using "$path_tab/occ_sp_`year'.txt", addstat("Pseudo R2", e(r2_p)) replace
param_res relab_s spouses if spouses == 1 & year ==`year', suffix(occ) year("`year'") yearini("`t0'")
if `year'  == `t0' glo occ_s "$occ"



*sum  cons_`year' - other_samplocc_`year'

*-------------------------------------------------------------------*
* III. EARNING MODELS
*-------------------------------------------------------------------*
*-------------------------------------------------------------------*
* A. PAID WORKERS
*-------------------------------------------------------------------*
* HOUSEHOLD HEADS:
*-------------------------------------------------------------------*
* 1. In High-skilled
xi: regress `y_wage' `hhead_earn' [aw = pondera] if (jefe== 1 & edad >= 15 & h_skill == 1 & year == `year'),  vce(robust)
outreg2 using "$path_tab/earn_hhead_`year'.txt", addstat(Adj R-squared, e(r2_a)) replace

* * IV.1.1 Parameters
*-------------------------------------------------------------------*
mat     wage_h_hhead_`year'    = e(b)
scalar  wage_h_hhead_sd_`year' = e(rmse)
predict wage_h_hhead_`year'  if year == `year'
if `year'  == `t0' glo wage_h_hhead "wage_h_hhead_"
if `year'  == `t0' glo res_wage_h_hhead "wage_h_hhead_sd_"

* * IV.1.2 Residuals
*-------------------------------------------------------------------*
predict rwage_h_hhead_`year' if e(sample) & year == `year', resid 
replace rwage_h_hhead_`year' = e(rmse) * rnormal() if jefe == 1 & rwage_h_hhead_`year' == . & year == `year'

* * Identifies the sample 
*-------------------------------------------------------------------*
gen hhead_sampl_wage_f_`year' = 1 if e(sample) & year == `year'


* 2. IN Low-Skilled
xi: regress `y_wage' `hhead_earn' [aw = pondera] if (jefe == 1 & edad >= 15 & l_skill == 1 & year == `year'), vce(robust)
outreg2 using "$path_tab/earn_hhead_`year'.txt", addstat(Adj R-squared, e(r2_a)) append

* * IV.1.1 Parameters
*-------------------------------------------------------------------*
mat     wage_l_hhead_`year'    = e(b)
scalar  wage_l_hhead_sd_`year' = e(rmse)
predict wage_l_hhead_`year' if year == `year' 
if `year'  == `t0' glo wage_l_hhead "wage_l_hhead_"
if `year'  == `t0' glo res_wage_l_hhead "wage_l_hhead_sd_"

* * IV.1.2 Residuals
*-------------------------------------------------------------------*
predict rwage_l_hhead_`year' if e(sample) & year == `year', resid 
replace rwage_l_hhead_`year' = e(rmse) * rnormal() if jefe == 1 & rwage_l_hhead_`year' == . & year == `year'

* * Identifies the sample 
*-------------------------------------------------------------------*
gen hhead_sampl_wage_l_`year' = 1 if e(sample) & year == `year'

*-------------------------------------------------------------------*
* SPOUSES:
*-------------------------------------------------------------------*
* 1. In High-skilled
xi: regress `y_wage' `spouses_earn' [aw = pondera] if (spouses== 1 & edad >= 15 & h_skill == 1 & year == `year'),  vce(robust)
outreg2 using "$path_tab/earn_spouses_`year'.txt", addstat(Adj R-squared, e(r2_a)) replace

* * IV.1.1 Parameters
*-------------------------------------------------------------------*
mat     wage_h_spouses_`year'    = e(b)
scalar  wage_h_spouses_sd_`year' = e(rmse)
predict wage_h_spouses_`year'  if year == `year'
if `year'  == `t0' glo wage_h_spouses "wage_h_others_"
if `year'  == `t0' glo res_wage_h_spouses "wage_h_others_sd_"

* * IV.1.2 Residuals
*-------------------------------------------------------------------*
predict rwage_h_spouses_`year' if e(sample) & year == `year', resid 
replace rwage_h_spouses_`year' = e(rmse) * rnormal() if spouses == 1 & rwage_h_spouses_`year' == . & year == `year'

* * Identifies the sample 
*-------------------------------------------------------------------*
gen spouses_sampl_wage_h_`year' = 1 if e(sample) & year == `year'


* 2. IN Low-Skilled
xi: regress `y_wage' `spouses_earn' [aw = pondera] if (spouses == 1 & edad >= 15 & l_skill == 1 & year == `year'), vce(robust)
outreg2 using "$path_tab/earn_spouses_`year'.txt", addstat(Adj R-squared, e(r2_a)) append

* * IV.1.1 Parameters
*-------------------------------------------------------------------*
mat     wage_l_spouses_`year'    = e(b)
scalar  wage_l_spouses_sd_`year' = e(rmse)
predict wage_l_spouses_`year' if year == `year' 
if `year'  == `t0' glo wage_l_spouses "wage_l_others_"
if `year'  == `t0' glo res_wage_l_spouses "wage_l_others_sd_"

* * IV.1.2 Residuals
*-------------------------------------------------------------------*
predict rwage_l_spouses_`year' if e(sample) & year == `year', resid 
replace rwage_l_spouses_`year' = e(rmse) * rnormal() if spouses == 1 & rwage_l_spouses_`year' == . & year == `year'

* * Identifies the sample 
*-------------------------------------------------------------------*
gen spouses_sampl_wage_l_`year' = 1 if e(sample) & year == `year'

*-------------------------------------------------------------------*
* OTHER MEMBERS:
*-------------------------------------------------------------------*
* 1. In High-skilled
xi: regress `y_wage' `other_earn' [aw = pondera] if (others== 1 & edad >= 15 & h_skill == 1 & year == `year'),  vce(robust)
outreg2 using "$path_tab/earn_others_`year'.txt", addstat(Adj R-squared, e(r2_a)) replace

* * IV.1.1 Parameters
*-------------------------------------------------------------------*
mat     wage_h_others_`year'    = e(b)
scalar  wage_h_others_sd_`year' = e(rmse)
predict wage_h_others_`year'  if year == `year'
if `year'  == `t0' glo wage_h_others "wage_h_others_"
if `year'  == `t0' glo res_wage_h_others "wage_h_others_sd_"

* * IV.1.2 Residuals
*-------------------------------------------------------------------*
predict rwage_h_others_`year' if e(sample) & year == `year', resid 
replace rwage_h_others_`year' = e(rmse) * rnormal() if others == 1 & rwage_h_others_`year' == . & year == `year'

* * Identifies the sample 
*-------------------------------------------------------------------*
gen others_sampl_wage_h_`year' = 1 if e(sample) & year == `year'


* 2. IN Low-Skilled
xi: regress `y_wage' `hhead_earn' [aw = pondera] if (others == 1 & edad >= 15 & l_skill == 1 & year == `year'), vce(robust)
outreg2 using "$path_tab/earn_others_`year'.txt", addstat(Adj R-squared, e(r2_a)) append

* * IV.1.1 Parameters
*-------------------------------------------------------------------*
mat     wage_l_others_`year'    = e(b)
scalar  wage_l_others_sd_`year' = e(rmse)
predict wage_l_others_`year' if year == `year' 
if `year'  == `t0' glo wage_l_others "wage_l_others_"
if `year'  == `t0' glo res_wage_l_others "wage_l_others_sd_"

* * IV.1.2 Residuals
*-------------------------------------------------------------------*
predict rwage_l_others_`year' if e(sample) & year == `year', resid 
replace rwage_l_others_`year' = e(rmse) * rnormal() if others == 1 & rwage_l_others_`year' == . & year == `year'

* * Identifies the sample 
*-------------------------------------------------------------------*
gen others_sampl_wage_l_`year' = 1 if e(sample) & year == `year'




*-------------------------------------------------------------------*
* A. SELF-EMPLOYED
*-------------------------------------------------------------------*
* HIGH-SKILLED HOUSEHOLDS 
xi: regress `dep_high_prof' `reg_high_prof' [aw = pondera] if (jefe == 1  & year == `year' & h_skill  == 1), vce(robust)
outreg2 using "$path_tab/profits_`year'.txt", addstat(Adj R-squared, e(r2_a)) replace

* * IV.1.1 Parameters
*-------------------------------------------------------------------*
mat     high_prof_`year'    = e(b)
scalar  high_prof_sd_`year' = e(rmse)
predict high_prof_`year'  if  year == `year'
if `year'  == `t0' glo high_prof "high_prof_"
if `year'  == `t0' glo res_high_prof "high_prof_sd_"

* * IV.1.2 Residuals
*-------------------------------------------------------------------*
predict rhigh_prof_`year' if e(sample) & year == `year', resid 
replace rhigh_prof_`year' = e(rmse) * rnormal() if jefe == 1 & rhigh_prof_`year' == . & year == `year' 

* * Identifies the sample 
*-------------------------------------------------------------------*
gen high_prof_sampl_`year' = 1 if e(sample) & year == `year'

	
* LOW-SKILLED HOUSEHOLDS
xi: regress `dep_low_prof' `reg_low_prof' [aw = pondera] if (jefe == 1  & year == `year' & l_skill == 1), vce(robust)
outreg2 using "$path_tab/profits_`year'.txt", addstat(Adj R-squared, e(r2_a)) append

* * IV.1.1 Parameters
*-------------------------------------------------------------------*
mat     low_prof_`year'    = e(b)
scalar  low_prof_sd_`year' = e(rmse)
predict low_prof_`year'  if  year == `year'
if `year'  == `t0' glo low_prof "low_prof_"
if `year'  == `t0' glo res_low_prof "low_prof_sd_"

* * IV.1.2 Residuals
*-------------------------------------------------------------------*
predict rlow_prof_`year' if e(sample) & year == `year', resid 
replace rlow_prof_`year' = e(rmse) * rnormal() if jefe == 1 & rlow_prof_`year' == .  & year == `year'

* * Identifies the sample 
*-------------------------------------------------------------------*
gen low_prof_sampl_`year' = 1 if e(sample) & year == `year'




foreach inc in `y_wage' `dep_low_prof' `dep_high_prof'  {
  qui sum `inc'
  scalar `inc'_`year'_min = r(min)
  scalar `inc'_`year'_max = r(max)
}

saveold "$path_db/col`year'_sim.dta", replace

} 


