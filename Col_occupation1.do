*===================================================================*
* WORLD BANK - PRMPR						    *
* PROYECT: Microdecomposition Bangladesh			    *
*								    *
* 06- OCCUPATION STRUCTURE					    *
*								    *
*-------------------------------------------------------------------*
*								    *
* Author: Sergio Olivieri					    *
* Update: 10/01/2011						    *
*===================================================================*
clear mata
capture program drop occupation1
program define occupation1

syntax varlist(max=1) [if], T0(str) T1(str) MEmber(namelist min=1 max=3) Names(namelist)

marksample touse
tokenize `varlist'

ta `1' if `touse'
assert r(r) == wordcount("`names'")
loc tot = r(r)
sum `1'
loc min = r(min)
loc max = r(max)
*-------------------------------------------------------------------*
* A. OCCUPATION STRUCTURE					    *
*-------------------------------------------------------------------*
loc acum_name ""

foreach mem in `member' {

  forvalues i = `min'(1)`max' {
 
  loc name = word("`names'", `i'+1)
  
  di in ye "`name'"

  loc yr_int `t0'
  loc yr_end `t1'
  loc mat_name "occ_`mem'_`i'_"
  loc coeff    : colnames(`mat_name'`t0')
  loc ifcond_1 "`mem'_samplocc_`yr_int' == 1"
  loc res_t0   "rocc_`i'_`mem'_`yr_int'"
  loc sim_name "`name'_`mem'_`i'"

*set trace on

  mata: st_check("`mat_name'`yr_end'")
  if scalar(total) == 0 {
	loc baseoutcome = 1 
	loc coeff = ""
  }

  if scalar(total) != 0 loc baseoutcome = 0

  parameters, matrix_name("`mat_name'") t0("`yr_int'") t1("`yr_end'") coeff("`coeff'")  ifcond("`ifcond_1'") res_t0("`res_t0'") sim_name("`sim_name'") baseoutcome(`baseoutcome')

  loc acum_name_`mem' "`acum_name_`mem'' sim_`sim_name'"

  } //ends occupation categories: non-employed, agriculture, daily-ind, self-ind, sal-ind, daily-serv, self-serv, sal-serv


} //ends member

* * Merging all the simulated variables
*-------------------------------------------------------------------*
gen    sim_`1' = .
la var sim_`1' "occupation category -`mem' simulated"

foreach mem in `member' {
 forvalues i = `min'(1)`max' {
   loc v`i' = word("`acum_name_`mem''", `i'+1)
 }

 forvalues i = `min'(1)`max' {
  loc vo = word("`acum_name_`mem''",`i'+1)
  replace sim_`1' = `i' if  `vo' == max(`v0',`v1',`v2',`v3',`v4',`v5') & `touse' & `vo' != .
 }
}

* * Eliminating some simulated variables
*-------------------------------------------------------------------*
foreach mem in `member' {
drop `acum_name_`mem''
}

tab sim_`1' `1' if `touse',m
compare sim_`1' `1'

/*(-------------------------------------------------------------------*
*   RENAME OCCUPATION VARIABLES					      *
*  ------------------------------------------------------------------)*/
rename `1' `1'_`t0'
rename sim_`1' `1'

* Adding those out of sample: they remain in their baseline level
replace `1' = `1'_`t0' if `1' == . 
tab `1' `1'_`t0',m

end



capture program drop parameters
program define parameters

syntax [varlist], Matrix_name(name) T0(str) T1(str) [COeff(namelist)] ifcond(str) Res_t0(name) Sim_name(name) Baseoutcome(real)

if "`coeff'" == ""  gen sim_`sim_name' = `res_t0' if `ifcond' 
if "`coeff'" != "" {

  mat sim_`sim_name' = `matrix_name'`t0'

* Column names
   foreach name of local coeff {
	
	loc c = colnumb(sim_`sim_name',"`name'") 
        mat sim_`sim_name'[1,`c'] = `matrix_name'`t1'[1,`c']
   }

  matrix score sim_`sim_name' = sim_`sim_name' if `ifcond'
  replace      sim_`sim_name' = sim_`sim_name' + `res_t0' 

* Control of changes in coefficients
  mat diff = sim_`sim_name'-`matrix_name'`t0'
  mat list diff

}

end


mata:
void st_check(string scalar name1)
{
	real matrix M

	M = st_matrix(name1)
	M = sum(M)
	st_numscalar("total", M)
}
end

