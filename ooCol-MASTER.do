*====================================================================*
*  WORLD BANK- Microdecompostion-Colombia                            *
*                                                                    *
*  00Col-MASTER.DO                                                   *                 
*                                                                    * 
*--------------------------------------------------------------------*
*                                                                    *
* Author: Juan Manuel Monroy based on Sergio Olivieri                *  
* Update: 01/11/2017                                                 *
*====================================================================*

clear 
clear mata
clear matrix 
*set men 800m
set matsize 800
*=====================================================================*
* ROUTES                                                              *
*=====================================================================*

glo dir       "/Users/juanmonroy/Documents/Decompo/Decomp/do/Colombia"
glo path_do   "/Users/juanmonroy/Documents/Decompo/Decomp/do/Colombia/micro_decomp"
glo path_db   "/Users/juanmonroy/Documents/Decompo/Decomp/data/Colombia"
glo path_tab   "/Users/juanmonroy/Documents/Decompo/Decomp/xls/Colombia"
glo path_prog "/Users/juanmonroy/Documents/Decompo/Decomp/do/programs"

*=====================================================================*
* I.PROGRAMS                                                          *
*=====================================================================*
loc programa "fgt gini theil cuantiles mtab1 zk shares simchoiceres desigual param_res"
foreach p of local programa {
  run "$path_prog//`p'.do"
}
*loc program "education occupaion demographic"
loc programa "education occupation occupation1 laborincome laborincome1 laborincome2 laborincome3"
foreach p of local programa {
  run "$path_do//`p'.do"
  
  }
  
  */
*=====================================================================*
* A. ECONOMETRIC MODELS                                               *
*=====================================================================*
* Initial and end years
loc t0 "2002"
loc t1 "2012"

*---------------------------------------------------------------------*
* A.I PARAMETERS & RESIDUALS ALL MODELS							      *
*---------------------------------------------------------------------*

*---------------------------------------------------------------------*
* A.I.1 EDUCATION MODELS            							      *
*---------------------------------------------------------------------*
*A.I.1.1 Multinomial EDUCATION HHead
*A.I.1.1.1 Dependent 
loc y_edu "nivedu2"

*A.I.1.1.2 Independent variables
#d ;
loc xvar_edu_hh "mujer miembros strata_1 strata_2 strata_4 strata_5 strata_6 edad13_24
 edad25_34 edad35_44 edad45_65 region_pac region_car region_ori"
;
#d cr


* A.I.1.2 Multinomial EDUCATION spouses 
* A.I.1.2.1 Independent variables 
#d ;
loc xvar_edu_s "mujer miembros strata_1 strata_2 strata_4 strata_5 strata_6 edad13_24
 edad25_34 edad35_44 edad45_65 region_pac region_car region_ori"
;
#d cr

* A.I.1.3 Multinomial EDUCATION others 
* A.I.1.3.1 Independent variables 
#d ;
loc xvar_edu_oth "mujer miembros strata_1 strata_2 strata_4 strata_5 strata_6 edad13_24
 edad25_34 edad35_44 edad45_65 region_pac region_car region_ori"
;
#d cr

*---------------------------------------------------------------------*
* A.I.2 OCCUPATION MODEL             							      *
*---------------------------------------------------------------------*
* A.I.2.1 Multonomial OCCUPATION/SECTOR HHead
* A.I.2.1.1 Dependent
loc y_occ_hh "relab_hh"
* A.I.2.1.2 Independent variables
#d ;
loc xvar_occ_hh "mujer casado casa_muj miembros strata_1 strata_2 strata_4 strata_5 strata_6 nivel3
nivel4 nivel5 nivel6 edad edad_2 region_pac region_car region_ori"
;
#d cr

* A.I.2.2 Multinomial OCCUPATION/SECTOR Spouses
* A.I.2.2.1 Dependent 
loc y_occ_s "relab_s"

* A.I.2.2.2 Independent variables

#d ;
loc xvar_occ_s "mujer casado casa_muj miembros strata_1 strata_2 strata_4 strata_5 strata_6 nivel3
nivel4 nivel5 nivel6 edad edad_2 region_pac region_car region_ori"
;
#d cr
* A.I.2.3 Multinomial OCCUPATION/SECTOR others
* A.I.2.3.1 Dependent 
loc y_occ_oth "relab_oth"
* A.I.2.3.2 Independent variables
#d ;
loc xvar_occ_oth "mujer casado casa_muj miembros strata_1 strata_2 strata_4 strata_5 strata_6 nivel3
nivel4 nivel5 nivel6 edad edad_2 region_pac region_car region_ori"
;
#d cr

loc END_edu "hhd_ed_lvl_1 hhd_ed_lvl_2 hhd_ed_lvl_3 hhd_ed_lvl_4"
loc END_occ "hh_emp"

*---------------------------------------------------------------------*
* A.I.3 EARNING MODELS              							      *
*---------------------------------------------------------------------*
* A.I.3.1 PAID WORKERS

*_____________________________________________________________________*
*ln_wage for employer and salaried worker*

* A.I.3.1.1 Dependent variables: earning in principal activity-log terms
loc y_wage "ln_wage"

* A.I.3.1.2 Independent variables

loc hhead_earn "edad edad_2 mujer strata_1 strata_2 strata_4 strata_5 strata_6 nivel3 nivel4 nivel5 nivel6 region_pac region_car region_ori "
loc spouses_earn "edad edad_2 mujer strata_1 strata_2 strata_4 strata_5 strata_6 nivel3 nivel4 nivel5 nivel6 region_pac region_car region_ori  "
loc other_earn "edad edad_2 mujer strata_1 strata_2 strata_4 strata_5 strata_6 nivel3 nivel4 nivel5 nivel6 region_pac region_car region_ori  "
***************************
* A.I.3.2 SELF-EMPLOYMENT**
***************************


* A.I.3.2.1 Profit high skill
* A.I.3.2.1.1 Dependent variable: earnings in main activity - log terms
loc dep_high_prof = "ln_self_hs"
* A.I.3.2.1.2 Independent variables 
loc reg_high_prof = "edad edad_2 miembros max_edlevel mujer strata_1 strata_2 strata_4 strata_5 strata_6 region_pac region_car region_ori"
* A.I.3.2.2 Profit low skill
* A.I.3.2.2.1 Dependent variable: earnings in main activity - log terms
loc dep_low_prof = "ln_self_ls"
* A.I.3.2.2.2 Independent variables 
loc reg_low_prof = "edad edad_2 miembros max_edlevel mujer strata_1 strata_2 strata_4 strata_5 strata_6 region_pac region_car region_ori" 


#d ;
do "$path_do/01_Col_paramet_residuals.do" "`y_edu'" "`xvar_edu_hh'"  "`xvar_edu_s'" 
                      "`xvar_edu_oth'""y_occ_s'" "`xvar_edu_oth'" 
				      "`y_occ_hh'" "`xvar_occ_hh'" 
				      "`y_occ_oth'" "`xvar_occ_oth'" 
					  "`y_wage'" "`hhead_earn'" "`other_earn'" "`spouses_earn'"
					  "`dep_high_prof'" "`reg_high_prof'" "`dep_low_prof'" "`reg_low_prof'" 
				      "`t0'" "`t1'"  
;
#d cr

*foreach inc in `y_wage' `dep_high_prof' `dep_low_prof' {
 * scalar `inc'_min = min(`inc'_`t0'_min, `inc'_`t1'_min)
  *scalar `inc'_max = max(`inc'_`t0'_max, `inc'_`t1'_max)
*}


*----------------------------------------------------------------------*
* A.II. NON-LABOR INCOME            							       *
*----------------------------------------------------------------------*
loc men_rel "jefe"
loc nl_inc "divid_r f_trans_r other_r pension_r renta_imp "
loc pc_inc "ii_real"
loc pc_con ""
loc nro_qua "100"
loc type "3"

#d ;
do "$path_do/02_Col_nlinc_cons.do" "`mem_rel'" "`nl_inc'" "`pc_con'" "`pc_inc'" 
			       "`nro_qua'" "`t0'" "`t1'" "`type'"
;
#d cr
*/

*----------------------------------------------------------------------*
* A.III. POPULATION                      						       *
*----------------------------------------------------------------------*
 loc men_rel "jefe"
 loc hhd_id "id"
 loc prior_wgt "pondera"
 loc byvars "mujer age_group region_"
 loc nw_name "all"

 #d ;
 do "$path_do/02_Col_population.do" "`mem_rel'" "`byvars'" "`hhd_id'" "`prior_wgt'"  
			       "`t0'" "`t1'" "`nw_name'"
;
#d cr


glo population "mean_`nw_name'_"
glo pop_tot    "total_`nw_name'_"	
*Región

loc byvars    "region_"
loc nw_name   "reg"
#d ;
do "$path_do/02_Col_population.do" "`mem_rel'" "`byvars'" "`hhd_id'" "`prior_wgt'"  
			       "`t0'" "`t1'" "`nw_name'"
;
#d cr			   

* Age + Gender
loc byvars    "age_group mujer"
loc nw_name   "agesex"
#d ;
do "$path_do/02_Col_population.do" "`mem_rel'" "`byvars'" "`hhd_id'" "`prior_wgt'"  
			       "`t0'" "`t1'" "`nw_name'"
;
#d cr
glo population "mean_`nw_name'_ $population"
glo pop_tot    "total_`nw_name'_ $pop_tot"

*Age + Gender + Departamentos
loc byvars    "region_ age_group mujer"
loc nw_name   "agesexreg"

#d ;
do "$path_do/02_Col_population.do" "`mem_rel'" "`byvars'" "`hhd_id'" "`prior_wgt'"  
			       "`t0'" "`t1'" "`nw_name'"
;
#d cr

glo population "mean_`nw_name'_ $population"
glo pop_tot    "total_`nw_name'_ $pop_tot"

*/

*===================================================================*
* B. DECOMPOSITIONS												    *
*===================================================================*
forvalues e = 1(1)19 {
di in ye "===============  `e' ========================================="

if `e' == 1 {
* I. Changing names of matrices in t1
   foreach m in $population $education $occ_hh $occ_oth $occ_s $wage_h_hhead $wage_l_hhead $wage_h_others $wage_l_others $wage_l_spouses $wage_h_spouses $high_prof $low_prof $non_labor {
			mat `m'1    = `m'`t1'
			mat `m'`t1' = `m'`t0'
   }


* II. Changing names of scalars in t1
* $pop_tot $res_nonfarm 

   foreach m in $pop_tot $res_wage_h_hhead $res_wage_l_hhead $res_wage_h_others $res_wage_l_others $res_wage_l_spouses $res_wage_h_spouses $res_high_prof $res_low_prof  {
	scalar `m'1 = `m'`t1'
	scalar `m'`t1' = `m'`t0'
   }
}

* CUMMULATIVE EFFECTS
* --------------------
*   1: Dem
*   2: Dem + Edu
*   3: Dem + Edu + Occ_h + Occ_oth 
*   4: Dem + Edu + Occ_h + Occ_oth + Par: paid farm workers
*   5: Dem + Edu + Occ_h + Occ_oth + Par: paid non-farm workers
*   6: Dem + Edu + Occ_h + Occ_oth + Par: self-employed farm workers
*   7: Dem + Edu + Occ_h + Occ_oth + Par: self-employed non-farm workers
*   8: Dem + Edu + Occ_h + Occ_oth + Par: self-employed mix 
*   9: Dem + Edu + Occ_h + Occ_oth + Par + Res
*  10: Dem + Edu + Occ_h + Occ_oth + Par + Res + Non-Labor
*  11: Dem + Edu + Occ_h + Occ_oth + Par + Res + Non-Labor + C/Y

*	* 1: Dem
	if `e' == 1 {
	  foreach m in $population {
		mat `m'`t1'  = `m'1 
	  }
	  foreach n in $pop_tot {
      		scalar `n'`t1' = `n'1
	  }   
	}

*	* 2: Dem + Edu
	if `e' == 2 {
	  foreach m in $population $education {
		mat `m'`t1'  = `m'1 
	  }
	  foreach n in $pop_tot {
      		scalar `n'`t1' = `n'1
	  }
	}
	
*	* 3:  Dem + Edu + Occ_h + Occ_s Occ_oth 
	if `e' == 3 {
	  foreach m in $population $education $occ_hh $occ_s $occ_oth {
		mat `m'`t1'  = `m'1 
	  }
	  foreach n in $pop_tot {
      		scalar `n'`t1' = `n'1
	  }
	}

*	* 4: Dem + Edu + Occ_h + Occ_s + Occ_oth + Par: Paid workers high
	if `e' == 4 {
	  foreach m in $population $education $occ_hh $occ_s $occ_oth $wage_h_hhead $wage_h_spouses $wage_h_others  {
		mat `m'`t1'  = `m'1 
	  }
	  foreach n in $pop_tot {
      		scalar `n'`t1' = `n'1
	  }
	}

*	* 5: Dem + Edu + Occ_h + Occ_s + Occ_oth + Par: Paid workers Low-skilled
	if `e' == 5 {
	  foreach m in $population $education $occ_hh $occ_s $occ_oth $wage_h_hhead $wage_h_spouses $wage_h_others $wage_l_hhead $wage_l_spouses $wage_l_others  {
		mat `m'`t1'  = `m'1 
	  }
	  foreach n in $pop_tot {
      		scalar `n'`t1' = `n'1
	  }
	}

*	* 6: Dem + Edu + Occ_h + Occ_s + Occ_oth + Par: Self-employed High
	if `e' == 6 {
	  foreach m in $population $education $occ_hh $occ_s $occ_oth $wage_h_hhead $wage_h_spouses $wage_h_others $wage_l_hhead $wage_l_spouses $wage_l_others $high_prof  {
		mat `m'`t1'  = `m'1 
	  }
	  foreach n in $pop_tot {
      		scalar `n'`t1' = `n'1
	  }
	}

*	* 7: Dem + Edu + Occ_h + Occ_s + Occ_oth + Par: Self-employed Low-skilled
	if `e' == 7 {
	  foreach m in $population $education $occ_hh $occ_s $occ_oth $wage_h_hhead $wage_h_spouses $wage_h_others $wage_l_hhead $wage_l_spouses $wage_l_others $high_prof $low_prof {
		mat `m'`t1'  = `m'1 
	  }
	  foreach n in $pop_tot {
      		scalar `n'`t1' = `n'1
	  }
	}


*	* 8:  Dem + Edu + Occ_h + Occ_s + Occ_oth + Par + Res
	if `e' == 8 {
	  foreach m in $population $education $occ_hh $occ_s $occ_oth $wage_h_hhead $wage_h_spouses $wage_h_others $wage_l_hhead $wage_l_spouses $wage_l_others $high_prof $low_prof  {
		mat `m'`t1'  = `m'1 
	  }
	  foreach n in $pop_tot $res_wage_h_hhead $res_wage_l_hhead  $res_wage_h_spouses $res_wage_l_spouses $res_wage_h_others $res_wage_l_others $res_high_prof $res_low_prof  {
      		scalar `n'`t1' = `n'1
	  }
	}

*	* 9: Dem + Edu + Occ_h + Occ_oth + Par + Res + Non-Labor
	if `e' == 9 {
	  foreach m in $population $education $occ_hh $occ_s $occ_oth $wage_h_hhead $wage_h_spouses $wage_h_others $wage_l_hhead $wage_l_spouses $wage_l_others $high_prof $low_prof  $non_labor {
		mat `m'`t1'  = `m'1 
	  }
	  foreach n in $pop_tot $res_wage_h_hhead $res_wage_l_hhead  $res_wage_h_spouses $res_wage_l_spouses $res_wage_h_others $res_wage_l_others $res_high_prof $res_low_prof  {
      		scalar `n'`t1' = `n'1
	  }
	}

*	* 10: Dem + Edu + Occ_h + Occ_oth + Par + Res + Non-Labor 
	if `e' == 10 {
	  foreach m in $population $education $occ_hh $occ_s $occ_oth $wage_h_hhead $wage_h_spouses $wage_h_others $wage_l_hhead $wage_l_spouses $wage_l_others $high_prof $low_prof  $non_labor  {
		mat `m'`t1'  = `m'1 
	  }
	  foreach n in $pop_tot $res_wage_h_hhead $res_wage_l_hhead  $res_wage_h_spouses $res_wage_l_spouses $res_wage_h_others $res_wage_l_others $res_high_prof $res_low_prof  {
      		scalar `n'`t1' = `n'1
	  }
	}


* MARGINAL EFFECTS
* --------------------

*	 I. EDUCATION
* --------------------
	if `e' == 11 {

*	 I. Changing names of matrices in t1
	foreach m in $population $education $occ_hh $occ_s $occ_oth $wage_h_hhead $wage_h_spouses $wage_h_others $wage_l_hhead $wage_l_spouses $wage_l_others $high_prof $low_prof  $non_labor {
	   mat `m'1    = `m'`t1'
	   mat `m'`t1' = `m'`t0'
        }

*	II. Changing names of scalars in t1
	foreach m in $pop_tot $res_wage_h_hhead $res_wage_l_hhead  $res_wage_h_spouses $res_wage_l_spouses $res_wage_h_others $res_wage_l_others $res_high_prof $res_low_prof {
	    scalar `m'1 = `m'`t1'
	    scalar `m'`t1' = `m'`t0'
	}


*	 I. EDUCATION
* --------------------
	  foreach m in $education {
		mat `m'`t1'  = `m'1 
	  }
	
	}


*	 II. OCCUPATION
* --------------------
	if `e' == 12 {

*	 I. Changing names of matrices in t1
	foreach m in $education {
		mat `m'`t1' = `m'`t0'
	}

	foreach m in $occ_hh $occ_s $occ_oth {
		mat `m'`t1'  = `m'1 
	  }
	}


*	 III. PARAMETERS: Paid high workers
* --------------------
	if `e' == 13 {

*	 I. Changing names of matrices in t1
	foreach m in $occ_hh $occ_s $occ_oth {
		mat `m'`t1' = `m'`t0'
	}

	foreach m in $wage_h_hhead $wage_h_spouses $wage_h_others  {
		mat `m'`t1'  = `m'1 
	  }
	}

	
*	 III. PARAMETERS: Paid low-skilled workers
* --------------------
	if `e' == 14 {

*	 I. Changing names of matrices in t1
	foreach m in $wage_h_hhead $wage_h_spouses $wage_h_others {
		mat `m'`t1' = `m'`t0'
	}

	foreach m in $wage_l_hhead $wage_l_spouses $wage_l_others   {
		mat `m'`t1'  = `m'1 
	  }
	}

	
*	 III. PARAMETERS: Self-employed high-skilled workers
* --------------------
	if `e' == 15 {

*	 I. Changing names of matrices in t1
	foreach m in $wage_l_hhead $wage_l_spouses $wage_l_others  {
		mat `m'`t1' = `m'`t0'
	}

	foreach m in $high_prof   {
		mat `m'`t1'  = `m'1 
	  }
	}

*	 III. PARAMETERS: Self-employed low-skilled workers
* --------------------
	if `e' == 16 {

*	 I. Changing names of matrices in t1
	foreach m in $high_prof {
		mat `m'`t1' = `m'`t0'
	}

	foreach m in $low_prof   {
		mat `m'`t1'  = `m'1 
	  }
	}
	
	
*	 VI. RESIDUALS
* --------------------
	if `e' == 17 {

*	 I. Changing names of matrices in t1
	foreach m in $low_prof {
		mat `m'`t1' = `m'`t0'
	}

    foreach n in $res_wage_h_hhead $res_wage_l_hhead  $res_wage_h_spouses $res_wage_l_spouses $res_wage_h_others $res_wage_l_others $res_high_prof $res_low_prof {
      		scalar `n'`t1' = `n'1
	  }
	}

*	 V. NON-LABOR INCOME
* --------------------
	if `e' == 18 {

*	 I. Changing names of matrices in t1
	foreach n in  $res_wage_h_hhead $res_wage_l_hhead  $res_wage_h_spouses $res_wage_l_spouses $res_wage_h_others $res_wage_l_others $res_high_prof $res_low_prof {
		scalar `n'`t1' = `n'`t0'
	}

    foreach m in $non_labor {
      		mat `m'`t1' = `m'1
	  }
	}

*	 VI. POPULATION
* --------------------
	if `e' == 19 {

*	 I. Changing names of matrices in t1
	foreach m in $non_labor  {
		    mat `m'`t1' = `m'`t0'
	}


*	 VII. POPULATION
	  foreach m in $population {
	    mat `m'`t1'  = `m'1 
	  }
        
	  foreach n in $pop_tot {
      	    scalar `n'`t1' = `n'1
	  }
    }

*/

drop _all
use "$path_db/col`t0'_sim.dta"
  
*-------------------------------------------------------------------*
* I. POPULATION
*-------------------------------------------------------------------*
loc mem_rel   "jefe"
loc prior_wgt "pondera"
loc nw_names "edad mujer"
if(`e' >= 1 & `e'<= 10) loc nw_names   "all"
if(`e' == 20)           loc nw_names   "all"

if (`e' >= 1 & `e'<= 9) | (`e' == 19) {
   do "$path_do/03_Col_population.do" "`t0'" "`t1'" "`mem_rel'" "`prior_wgt'" "`nw_names'"
}

*drop  m_all__bygroupvar_*

*-------------------------------------------------------------------*
* II. CHARACTERISTICS
*-------------------------------------------------------------------*
* II.1 EDUCATION STRUCTURE
*-------------------------------------------------------------------*
loc mem_rel   "jefe spouses others"
Col_education nivedu if edad >= 15, t0("`t0'") t1("`t1'") member("`mem_rel'") names("No" "Pre" "Prim" "Seco" "Midd" "Hig")

* II.1.1 Rename old variables and creating new ones
* II.1.1.1. Education variables at household level
*-------------------------------------------------------------------*
foreach eduv of local END_edu {
  rename `eduv'   `eduv'_`t0'
  loc m = substr("`eduv'",12,12)

  gen  aux1 = nivedu if jefe == 1
  egen aux2 = sum(aux1), by(id)
  gen  `eduv' = aux2 == `m'
  capture drop aux1 aux2
}

* Maximum education level of other
rename  max_edlevel max_edlevel_`t0'
egen    max_edlevel = max(nivedu), by(id)
compare max_edlevel_`t0' max_edlevel

*-------------------------------------------------------------------*
* II.2 OCCUPATION													*
*-------------------------------------------------------------------*
* II.2.1 Occupation of household head
*-------------------------------------------------------------------*
loc mem_rel   "jefe"
Col_occupation relab_hh if jefe == 1 & edad >= 15, t0("`t0'") t1("`t1'") member("`mem_rel'") names("empy" "pay_h" "pay_l" "self_h" "self_l" "unpaid")

* Rename old variables and creating new ones
rename hh_emp hh_emp_`t0'
capture drop aux
gen aux = relab_hh > 0 if jefe == 1
egen    hh_emp = sum(aux), by(id)
replace hh_emp = 1 if hh_emp > 1
ta hh_emp hh_emp_`t0'

* II.2.2 Occupation of spouses
*-------------------------------------------------------------------*
loc mem_rel   "spouses"
Col_occupation1 relab_s if spouses == 1 & age >= 15, t0("`t0'") t1("`t1'") member("`mem_rel'") names("empy" "pay_h" "pay_l" "self_h" "self_l" "unpaid")


* II.2.3 Occupation of other members
*-------------------------------------------------------------------*
loc mem_rel   "others"
Col_occupation1 relab_oth if others == 1 & age >= 15, t0("`t0'") t1("`t1'") member("`mem_rel'") names("empy" "pay_h" "pay_l" "self_h" "self_l" "unpaid")

* Rename old variables and creating new ones
foreach occ in total_1_hhd total_2_hhd total_1_spo total_2_spo total_1_oth total_2_oth {
  rename `occ' `occ'_`t0'
}

recode relab_hh (0 1 2 5 = 0) (3 4 = 1)  if relab_hh >= 0 & relab_hh <= 5, gen(occ_1_hhd)
recode relab_hh (0 = 0) (1 = 1) (2 = 2) if relab_hh >= 0 & relab_hh <= 2, gen(occ_2_hhd)
recode relab_hh (3 = 0) (4 = 1)         if r_occ_st_hhead >= 3 & r_occ_st_hhead <= 4, gen(occ_3_hhd)

recode relab_s (0 1 2 5 = 0) (3 4 = 1)   if  relab_s >= 0 & relab_s <= 5 , gen(occ_1_s)
recode relab_s (0 5 = 0) (1 = 1) (2 = 2) if (relab_s >= 0 & relab_s <= 2) | relab_s == 5, gen(occ_2_s)
recode relab_s (3 = 0) (4 = 1)           if  relab_s >= 3 & relab_s <= 4 , gen(occ_3_s)

recode relab_oth (0 1 2 5 = 0) (3 4 = 1)   if  relab_oth >= 0 & relab_oth <= 5, gen(occ_1_oth)
recode relab_oth (0 5 = 0) (1 = 1) (2 = 2) if (relab_oth >= 0 & relab_oth <= 2) | relab_oth == 5, gen(occ_2_oth)
recode relab_oth (3 = 0) (4 = 1)           if  relab_oth >= 3 & relab_oth <= 4, gen(occ_3_oth)

* Total_1
egen   total_1_hhd = sum(occ_1_hhd), by(hhid)
la var total_1_hhd "hhead self-employed"
 
egen   total_1_spo = sum(occ_1_s), by(id)
la var total_1_spo "nro spouses self-employed"
 
egen   total_1_oth = sum(occ_1_oth), by(id)
la var total_1_oth "nro others self-employed"

* Total 2
egen   total_2_hhd = sum(occ_3_hhd), by(id)
la var total_2_hhd "hhead self-employed in low-skilled"

egen   total_2_spo = sum(occ_3_s), by(id)
la var total_2_spo "hhead self-employed in low-skilled"

egen   total_2_oth = sum(occ_3_oth), by(id)
la var total_2_oth "nro others self-employed in low-skilled"
*
gen     occup_st_`t0' = .
replace occup_st_`t0' = relab_hh_`t0'
replace occup_st_`t0' = relab_s_`t0' if  spouses==1 
replace occup_st_`t0' = relab_s_`t0' if occup_st_`t0' == .

gen     occup_st = .
replace occup_st = relab_hh
replace occup_st = relab_s if spouses==1
replace occup_st = relab_oth if occup_st == .

*rename hh_nf_f hh_nf_f_`t0'

gen     hh_l_f = 0
replace hh_l_f = 1 if ( total_1_hhd ==     total_2_hhd &      total_1_oth  > 0 & total_2_oth >  0) | (total_1_hhd == 1 & total_2_hhd == 1 & total_1_oth == 0 & total_2_oth == 0) 
replace hh_l_f = 2 if ((total_1_hhd == 1 & total_2_hhd == 0 & total_1_oth == 0 & total_2_oth == 0) | (total_1_hhd == 1 & total_2_hhd == 0 & total_1_oth >  0 & total_2_oth == 0) | (total_1_hhd == 0 & total_2_hhd == 0 & total_1_oth >  0 & total_2_oth == 0)) & hh_nf_f == 0
replace hh_l_f = 3 if ((total_1_hhd == 1 & total_2_hhd == 1 & total_1_oth >  0 & total_2_oth == 0) | (total_1_hhd == 1 & total_2_hhd == 0 & total_1_oth >  0 & total_2_oth >  0)) & hh_nf_f == 0

replace hh_l_f= . if hhead != 1

*-------------------------------------------------------------------*
* II.3 LABOR INCOME													*
*-------------------------------------------------------------------*
* Paid workers or salaried
loc mem_rel  "jefe spouses others"
loc xvar_edu "nivel2 nivel3 nivel4 nivel5 nivel6 "
loc xvar_exp "edad edad_2"
loc xvar_gen "mujer"
loc xvar_are "urban"
loc xvar_reg "region_pac region_car region_and region_ori"
loc xvar_eth "strata_1 strata_2 strata_3 strata_4 strata_5 strata_6"

laborincome ln_wage, t0("`t0'") t1("`t1'") member("`mem_rel'") namesedu("`xvar_edu'") namesexp("`xvar_exp'") namesgen("`xvar_gen'") namesare("`xvar_are'") namesreg("`xvar_reg'") nameseth("`xvar_eth'")  

* Self-employed 
loc mem_rel  "jefe"
loc xvar_edu "nivedu"
loc xvar_exp "edad edad_2"
loc xvar_gen "mujer"
loc xvar_are "urban"
loc xvar_reg "region_pac region_car region_and region_ori"
loc xvar_eth "strata_1 strata_2 strata_3 strata_4 strata_5 "
loc xvar_hhz "miembros"

ta hh_nf_f_`t0' hh_nf_f if jefe == 1
 
laborincome1 ln_self_ls if jefe == 1, t0("`t0'") t1("`t1'") member("`mem_rel'") namesedu("`xvar_edu'") namesexp("`xvar_exp'") namesgen("`xvar_gen'") namesare("`xvar_are'") namesreg("`xvar_reg'") nameseth("`xvar_eth'")  nameshhz("`xvar_hhz'")  namesmat("low") 
laborincome2 ln_self_hs  if jefe == 1, t0("`t0'") t1("`t1'") member("`mem_rel'") namesedu("`xvar_edu'") namesexp("`xvar_exp'") namesgen("`xvar_gen'") namesare("`xvar_are'") namesreg("`xvar_reg'") nameseth("`xvar_eth'") nameshhz("`xvar_hhz'")  namesmat("high") 

do "$path_do/04_ind_incomes.do" "`t0'" "`t1'" 

*-------------------------------------------------------------------*
* II.4 NON-LABOR INCOME	                            				*
*-------------------------------------------------------------------*
loc mem_rel "jefe"
loc nl_inc  "divid_r f_trans_r other_r pension_r renta_imp"
*loc nl_inc "nlb_inc"
do "$path_do/05_non_labor.do" "`t0'" "`t1'" "`mem_rel'" "`nl_inc'" 

*-------------------------------------------------------------------*
* II.5 FAMILY INCOMES												*
*-------------------------------------------------------------------*
loc pc_inc  "ii_pcf"
loc nl_inc  "in_kind_r pension_r divid_r f_trans_r leasing_r dis_relief_r other_r"
*loc nl_inc "nlb_inc"
do "$path_do/06_family_inc.do" "`t0'" "`t1'" "`pc_inc'" "`nl_inc'" `e'
 

*-------------------------------------------------------------------*
* III. POVERTY & INEQUALITY INDEXES									*
*-------------------------------------------------------------------*
loc mem_rel "jefe"
loc nl_inc  "iet imdit iof1t iof2t iof3 iof3t iof6t"
*loc nl_inc "nlb_inc"
loc pc_con  ""
loc pc_inc  "ii_real"
loc pov_line "lp"
*loc nw_names "agesex reg urb"
if(`e' >= 1 & `e'<= 9) loc nw_names   "all"
if(`e' == 18)           loc nw_names   "all"

do "$path_do/07_pov_ineq.do" "`t0'" "`t1'" "`nl_inc'" "`pc_con'" "`pc_inc'" "`pov_line'" "`nw_names'" `e'
   
}

*			   
 
