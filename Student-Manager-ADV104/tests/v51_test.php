<?php
require __DIR__.'/../includes/v5.php';
$cases=[
 [['total'=>0],null],
 [['total'=>4,'recorded'=>3,'excused'=>0,'points'=>2],null],
 [['total'=>4,'recorded'=>4,'excused'=>4,'points'=>0],null],
 [['total'=>4,'recorded'=>4,'excused'=>1,'points'=>2.5],'83.33'],
 [['total'=>2,'recorded'=>2,'excused'=>0,'points'=>0],'0.00'],
 [['total'=>1,'recorded'=>1,'excused'=>0,'points'=>1],'100.00'],
];
foreach($cases as [$input,$expected])if(attendance_value($input)!==$expected)throw new RuntimeException('Attendance result mismatch');
echo count($cases)." attendance display calculation checks passed.\n";
