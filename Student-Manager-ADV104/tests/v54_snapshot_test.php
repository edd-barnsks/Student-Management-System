<?php
if(PHP_SAPI!=='cli')exit;
require __DIR__.'/../includes/v5.php';
$calls=[];
function execute(string $sql,array $params=[]):void {global $calls;$calls[]=[$sql,$params];}
function rows(string $sql,array $params=[]):array {global $calls;$calls[]=[$sql,$params];return [['id'=>107,'category'=>'quiz','title'=>'Quiz 1'],['id'=>101,'category'=>'exam','title'=>'Exam 1']];}
replace_grade_snapshots(41,12,8,'prelim',[
 ['category'=>'exam','title'=>'Exam 1','maximum'=>'50.00','earned'=>'45.00'],
 ['category'=>'quiz','title'=>'Quiz 1','maximum'=>'20.00','earned'=>'0.00']
]);
if(count($calls)!==5||$calls[0][1]!==[41]||$calls[1][1]!==[41]||!str_contains($calls[0][0],'a.grade_record_id=?')||!str_contains($calls[1][0],'grade_record_id=?')||$calls[2][1]!==[12,'prelim','exam','Exam 1','50.00',41,12,'prelim','quiz','Quiz 1','20.00',41]||$calls[3][1]!==[41]||$calls[4][1]!==[107,8,'0.00',101,8,'45.00'])throw new RuntimeException('Snapshot scope or score mapping failed.');
echo "V5.4 batch snapshot scope and zero-score fixture checks passed.\n";
