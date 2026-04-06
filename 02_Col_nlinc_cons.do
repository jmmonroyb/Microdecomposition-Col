*===================================================================*
* WORLD BANK - PRMPR						    					*
* PROYECT: Microdecomposition Colombia							    *
*								    								*
* 02- NON-LABOR INCOME & CONSUMPTION				    			*
*								    								*
*-------------------------------------------------------------------*
*								    								*
* Author: Juan Manuel Monroy based on Sergio Olivieri				*
* Update: 11/25/2017						    					*
*===================================================================*

args mem_rel nl_inc pc_con pc_inc nro_qua t0 t1 type

foreach year in `t0' `t1' {
  
drop _all
use "$path_db/col`year'_sim.dta"  
  
if `type' == 1 { 

*-------------------------------------------------------------------*
* I. NON-LABOR INCOME
*-------------------------------------------------------------------*

 foreach nl_i in `nl_inc' {

   qui cuantiles `nl_i'         [aw = pondera] if `mem_rel' == 1 & year == `year', n(`nro_qua') g(nl_q_`nl_i'_`year')
   qui mtab1 nl_q_`nl_i'_`year' [aw = pondera] if `mem_rel' == 1 & year == `year', sum(`nl_i') mat(nl_q_`nl_i'_`year')

 }

*-------------------------------------------------------------------*
* II. CONSUMPTION/INCOME RELATION
*-------------------------------------------------------------------*
/* 
capture confirm variable _con_inc_`year'
 if _rc == 111 {
  
   if ("`pc_con'" != "" & "`pc_inc'" != "") { 
       gen    _con_inc_`year' =  `pc_con' / `pc_inc'
       la var _con_inc_`year' "ratio pc consumption - pc income"
  }
  
   if ("`pc_con'" == "" & "`pc_inc'" != "") { 
       gen    _con_inc_`year' =  1
       la var _con_inc_`year' "ratio pc consumption - pc income"
  }
 }

 qui cuantiles _con_inc_`year' [aw = pondera] if `mem_rel' == 1 & year == `year', n(`nro_qua') g(ratio_q_`year')
 qui mtab1 ratio_q_`year'      [aw = pondera] if `mem_rel' == 1 & year == `year', sum(_con_inc_`year') mat(ratio_q_`year')
}


*/
if `type' == 2 {
 loc nro_qua = 5
 capture drop cells_head
 gen cells_head = .
 loc count = 1
 forvalues e = 1(1)6 {
   forvalues s = 0(1)1 {
     replace cells_head = `count' if mujer == `s'  & nivedu == `e' & jefe == 1 & year == `year'
     loc count = `count' + 1
   }
  }
 

 

 
*-------------------------------------------------------------------*
* I. NON-LABOR INCOME
*-------------------------------------------------------------------*
sum cells_head
loc max_cell = r(max)

 foreach nl_i in `nl_inc' {
 
   capture drop nl_q_`nl_i'_`year' 
   gen nl_q_`nl_i'_`year' = .
   mat nl_q_`nl_i'_`year' = J(`nro_qua',`nro_qua',.)

   forvalues i = 1(1)`max_cell' {
     qui cuantiles `nl_i'  [aw = pondera]  if `mem_rel' == 1 & cells_head == `i' & year == `year' , n(`nro_qua') g(paux) 
     replace nl_q_`nl_i'_`year' = paux if `mem_rel' == 1 & cells_head == `i' & year == `year'
   
    forvalues q = 1(1)`nro_qua' {
      sum `nl_i'  [aw = pondera]  if `mem_rel' == 1 & cells_head == `i' &  nl_q_`nl_i'_`year' == `q' & year == `year'
      mat  nl_q_`nl_i'_`year'[`i',`q'] = r(mean)
    }
   drop paux
   }

 }

}
*-------------------------------------------------------------------*
* II. CONSUMPTION/INCOME RELATION
*-------------------------------------------------------------------*
/* capture confirm variable _con_inc_`year'
 if _rc == 111 {
  
   if ("`pc_con'" != "" & "`pc_inc'" != "") { 
       gen    _con_inc_`year' =  `pc_con' / `pc_inc' if year == `year'
       la var _con_inc_`year' "ratio pc consumption - pc income"
  }

   if ("`pc_con'" == "" & "`pc_inc'" != "") { 
       gen    _con_inc_`year' =  1
       la var _con_inc_`year' "ratio pc consumption - pc income"
   }
 }


   capture drop ratio_q_`year'
   gen ratio_q_`year' = .
   mat ratio_q_`year' = J(`nro_qua',`nro_qua',.)

   forvalues i = 1(1)`max_cell' {
     qui cuantiles _con_inc_`year' [aw = pondera] if `mem_rel' == 1 & cells_head == `i' & year == `year' , n(`nro_qua') g(paux)
     replace ratio_q_`year' = paux if `mem_rel' == 1 & cells_head == `i' & year == `year'

     forvalues q = 1(1)`nro_qua' {
       sum _con_inc_`year'  [aw = pondera]  if `mem_rel' == 1 & cells_head == `i' & ratio_q_`year' == `q' & year == `year'
       mat  ratio_q_`year'[`i',`q'] = r(mean)
    }
   drop paux
   }

}



if `type' == 3 {


qui cuantiles `pc_con' [aw = pondera] if `mem_rel' == 1 & year == `year', n(`nro_qua') g(q_`year')
*/
*-------------------------------------------------------------------*
* I. NON-LABOR INCOME
*-------------------------------------------------------------------*
if `year' == `t0' macro drop non_labor
set trace on
foreach nl_i in `nl_inc' {

    qui mtab1 q_`year' [aw = pondera] if `mem_rel' == 1 & year == `year', sum(`nl_i') mat(nl_q_`nl_i'_`year')
	if `year' == `t0' global non_labor "$non_labor nl_q_`nl_i'_"
}


*-------------------------------------------------------------------*
* II. CONSUMPTION/INCOME RATIO
*-------------------------------------------------------------------*
 /* capture confirm variable _con_inc_`year'
 if _rc == 111 {
  
   if ("`pc_con'" != "" & "`pc_inc'" != "") { 
       gen    _con_inc_`year' =  `pc_con' / `pc_inc' if year == `year'
       la var _con_inc_`year' "ratio pc consumption - pc income"
  }

   if ("`pc_con'" == "" & "`pc_inc'" != "") { 
      gen    _con_inc_`year' =  1 if year == `year'
       la var _con_inc_`year' "ratio pc consumption - pc income"
   }
 }

 qui mtab1 q_`year'      [aw = pondera] if `mem_rel' == 1 & year == `year', sum(_con_inc_`year') mat(ratio_q_`year')
 global cons_inc "ratio_q_"
*/}


save "$path_db/col`year'_sim.dta" , replace

} 
*
*



