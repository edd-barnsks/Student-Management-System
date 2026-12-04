<?php
require __DIR__.'/../includes/functions.php';
require __DIR__.'/../includes/v5.php';
function check52(bool $ok,string $name):void{if(!$ok)throw new RuntimeException($name);}
foreach([1,2,7,8,15,100,1000] as $pages){for($p=1;$p<=$pages;$p++){$items=page_window($p,$pages);$numbers=array_values(array_filter($items,fn($v)=>$v!==null));check52($numbers[0]===1&&end($numbers)===$pages,'ends');check52(in_array($p,$numbers,true),'current');check52(count($items)<=9,'bounded');check52(count($numbers)===count(array_unique($numbers)),'unique');for($i=1;$i<count($items);$i++)if($items[$i]!==null&&$items[$i-1]!==null)check52($items[$i]===$items[$i-1]+1,'no skipped pages without ellipsis');}}
check52(page_window(1,3)===[1,2,3],'small page list');
check52(page_window(50,100)===[1,null,49,50,51,null,100],'middle window');
ob_start();page_controls(['page'=>2,'pages'=>3,'count'=>53,'size'=>20],'grades',['q'=>'A & B','term'=>7,'class'=>4]);$html=ob_get_clean();check52(str_contains($html,'21–40 of 53 records'),'record count');check52(str_contains($html,'q=A+%26+B&amp;term=7&amp;class=4&amp;p=3'),'preserves escaped filters');check52(str_contains($html,'aria-current="page"'),'current accessible');
ob_start();page_controls(['page'=>1,'pages'=>1,'count'=>0,'size'=>20],'students');$html=ob_get_clean();check52(str_contains($html,'0–0 of 0 records')&&!str_contains($html,'Next'),'empty result');
check52(editable_roster_ids([['id'=>1],['id'=>2],['id'=>3]],[2=>true])===[1,3],'locked roster filtering');check52(same_record_keys([3=>'',1=>''],[1,3]),'exact roster keys');check52(!same_record_keys([1=>'',4=>''],[1,3]),'stale roster rejected');check52(!same_record_keys([1=>''],[1,3]),'truncated roster rejected');
echo "V5.2 pagination and roster membership checks passed.\n";
