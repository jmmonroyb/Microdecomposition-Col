*===================================================================*
* WORLD BANK - PRMPR						    					*
* PROYECT: Microdecomposition 									    *
*								    								*
* 04- EDUCATION STRUCTURE  					    					*
*								    								*
*-------------------------------------------------------------------*
*								    								*
* Author: Sergio Olivieri					    					*
* Update: 07/31/2013						    					*
*===================================================================*
clear mata
capture program drop education
program define education

syntax varlist(max=1) [if], T0(str) T1(str) MEmber(namelist min=2 max=3) Names(namelist)

marksample touse
tokenize `varlist'


ta `1' if `touse'
assert r(r) == wordcount("`names'")
loc tot = r(r)
sum `1'
loc min = r(min)
loc max = r(max)
*-------------------------------------------------------------------*
* A. EDUCATION STRUCTURE					                        *
*-------------------------------------------------------------------*
loc acum_name ""

foreach mem in `member' {

  forvalues i = `min'(1)`max' {
 
  loc name = word("`names'", `i')
  
  di in ye "`name'"

  loc yr_int `t0'
  loc yr_end `t1'
  loc mat_name "edu_`mem'_`i'_"
  loc coeff    : colnames(`mat_name'`t0')
  loc ifcond_1 "`mem'_sampledu_`yr_int' == 1"
  loc res_t0   "redu_`i'_`mem'_`yr_int'"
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

  } //ends education level: illiterate, pric-low second & high second-terc


} //ends member

* * Merging all the simulated variables
*-------------------------------------------------------------------*
gen    sim_`1' = .
la var sim_`1' "education level simulated"

foreach mem in `member' {
 forvalues i = `min'(1)`max' {
   loc v`i' = word("`acum_name_`mem''", `i')
 }

 forvalues i = `min'(1)`max' {
  loc vo = word("`acum_name_`mem''",`i')
  replace sim_`1' = `i' if  `vo' == max(`v1',`v2',`v3',`v4') & `mem' == 1 & `vo' != .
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
*   RENAME EDUCATION VARIABLES					      *
*  ------------------------------------------------------------------)*/
forvalues i = `min'(1)`max' {
rename   _I`1'_`i' I`1'_`i'_`t0'
}

rename `1' `1'_`t0'
rename sim_`1' `1'

ta `1', gen(_I`1'_)
*xi I.`1' , prefix(_II)
*gen       _II`1'_0 = `1' == 0 if `1' !=.
*label var _II`1'_0 "`1'==0"
*move _II`1'_0 _II`1'_1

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

