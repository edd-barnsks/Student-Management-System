<?php
// Standalone auth tests using a controlled query fixture, no real database writes.
require __DIR__.'/../includes/auth.php';
function check53(bool $ok,string $name):void{if(!$ok)throw new RuntimeException($name);}
$attempts=[];$fixture=[];$lastQuery='';$lastParams=[];
function execute(string $sql,array $params=[]):int{
    global $attempts;
    if(str_starts_with($sql,'INSERT INTO login_attempts'))$attempts[$params[0]]=($attempts[$params[0]]??0)+1;
    if($sql==='DELETE FROM login_attempts WHERE attempt_key=?')unset($attempts[$params[0]]);
    return 1;
}
function one(string $sql,array $params=[]):?array{global $attempts;return ['attempts'=>$attempts[$params[0]]??0];}
function rows(string $sql,array $params=[]):array{global $fixture,$lastQuery,$lastParams;$lastQuery=$sql;$lastParams=$params;return $fixture;}
session_start();
$hash=password_hash('CorrectTestPassword!',PASSWORD_BCRYPT,['cost'=>4]);
foreach(['student','teacher','staff','admin'] as $role){
    $fixture=[['id'=>7,'role'=>$role,'password_hash'=>$hash,'session_version'=>3,'active'=>1]];
    foreach(['test.user','test@example.test'] as $identifier){
        $_SESSION=[];$oldId=session_id();$_POST=['role'=>'admin'];
        check53(login_user($identifier,'CorrectTestPassword!'),'login '.$role.' '.$identifier);
        check53($_SESSION['auth']===['id'=>7,'role'=>$role,'version'=>3],'database role retained');
        check53(session_id()!==$oldId,'session regenerated');
        check53($lastParams===[$identifier,$identifier]&&substr_count($lastQuery,'?')===2,'parameterized lookup');
        check53(str_contains($lastQuery,str_contains($identifier,'@')?'s.email=?':'username=?'),'correct identifier column');
    }
}
$fixture[0]['active']=0;check53(!login_user('disabled','CorrectTestPassword!'),'disabled account');
$fixture[0]['active']=1;check53(!login_user('wrongpass','incorrect'),'wrong password');
$fixture=[];check53(!login_user('unknown','CorrectTestPassword!'),'unknown account');
$fixture=[['id'=>1,'role'=>'student','password_hash'=>$hash,'session_version'=>0,'active'=>1],['id'=>1,'role'=>'admin','password_hash'=>$hash,'session_version'=>0,'active'=>1]];
check53(!login_user('duplicate','CorrectTestPassword!'),'ambiguous identifier denied');
$fixture[1]['active']=0;check53(!login_user('duplicate','CorrectTestPassword!'),'inactive duplicate still denied');
$fixture=[$fixture[0]];$_SESSION=[];check53(!login_user("' OR 1=1 --",'CorrectTestPassword!'),'invalid identifier');
check53(!login_user('bad@example','CorrectTestPassword!'),'invalid email');check53(!login_user('validuser',str_repeat('a',73)),'oversized password');
check53(!login_user('validuser',"bad\0password"),'null byte password');
for($i=0;$i<8;$i++)check53(!login_user('ratelimit','wrong'),'failed attempt');
check53(!login_user('ratelimit','CorrectTestPassword!'),'throttled ninth attempt');
check53(!isset($_SESSION['auth']),'failed authentication creates no session');
$_SESSION=[];session_destroy();echo "V5.3 automatic login tests passed (fixture-based; not live MySQL).\n";
