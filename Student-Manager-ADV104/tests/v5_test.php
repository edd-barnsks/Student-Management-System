<?php if(PHP_SAPI!=='cli')exit;
require __DIR__.'/../includes/grading.php';require __DIR__.'/../includes/assessments.php';require __DIR__.'/../includes/v5.php';
function check($a,$b){if($a!==$b)throw new RuntimeException(var_export($a,true).' != '.var_export($b,true));}
check(shared_category([['earned'=>'45','maximum'=>'50'],['earned'=>'80','maximum'=>'100']]),'83.33');
check(shared_category([['earned'=>'8','maximum'=>'10'],['earned'=>'18','maximum'=>'20'],['earned'=>'19','maximum'=>'20']]),'90.00');
check(shared_category([['earned'=>null,'maximum'=>'50']]),null);check(shared_category([]),null);check(shared_category([['earned'=>'0','maximum'=>'50']]),'0.00');
$v=['exam_score'=>'90','quiz_score'=>'80','project_score'=>'95','attendance_score'=>'100','participation_score'=>'80'];
check(compute_grade($v)['score'],'89.75');$p=GRADE_COMPONENTS;$p['exam_score'][1]=50;$p['quiz_score'][1]=10;check(compute_grade($v,$p)['score'],'90.75');
echo "7 V5 calculation tests passed.\n";
