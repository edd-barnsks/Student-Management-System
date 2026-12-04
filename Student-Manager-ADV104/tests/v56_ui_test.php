<?php
require __DIR__.'/../includes/functions.php';
require __DIR__.'/../includes/v5.php';
function expect56($ok,$message){if(!$ok)throw new RuntimeException($message);}
foreach(['10'=>10,'20'=>20,'50'=>50,'999'=>20,'0'=>20,'bad'=>20] as $input=>$expected){$_GET=['per_page'=>(string)$input];expect56(chosen_page_size()===$expected,'size validation');}
$_GET=[];expect56(chosen_page_size(10)===10,'accounts default');
$_GET=['page'=>'staff','per_page'=>'50'];expect56(chosen_page_size(20,31)===20,'safe cap');expect56(str_contains(url('staff',['p'=>2]),'per_page=50'),'same-page preservation');expect56(!str_contains(url('students'),'per_page'),'no preference leak to another module');
expect56(page_size_options(31)===[10,20],'restricted options');
ob_start();page_controls(['page'=>2,'pages'=>3,'count'=>60,'size'=>20,'sizes'=>[10,20,50]],'staff',['q'=>'Alice & Bob','term'=>3,'p'=>2]);$html=ob_get_clean();expect56(str_contains($html,'name="per_page"'),'size picker');expect56(str_contains($html,'Alice &amp; Bob'),'escaped search');expect56(!str_contains($html,'name="p"'),'resize resets page');
expect56(str_contains(status_label('Active'),'status-positive'),'active tone');expect56(str_contains(status_label('<script>'),'&lt;script&gt;'),'safe status escaping');
echo "V5.6 page sizes, safe caps, filters and status checks passed.\n";
