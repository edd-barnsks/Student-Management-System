<?php
function current_user(): ?array {
    $s=$_SESSION['auth']??null; if(!$s)return null;if(time()-(int)($_SESSION['last_activity']??time())>1800){logout_user();redirect('login');}$_SESSION['last_activity']=time();
    if($s['role']==='student') $u=one('SELECT a.id,a.username,a.student_id,a.active,a.session_version,(a.avatar IS NOT NULL) has_avatar,s.name FROM student_accounts a JOIN students s ON s.id=a.student_id WHERE a.id=? AND a.active=1',[$s['id']]);
    else $u=one('SELECT id,username,name,role,active,session_version,(avatar IS NOT NULL) has_avatar FROM staff_accounts WHERE id=? AND active=1',[$s['id']]);
    if(!$u || (int)$u['session_version']!==(int)($s['version']??0) || (isset($u['role']) && $u['role']!==$s['role'])) { unset($_SESSION['auth']); return null; }
    $u['role']=$s['role']; return $u;
}
function require_user(array $roles=[]): array { $u=current_user(); if(!$u)redirect('login'); if($roles && !in_array($u['role'],$roles,true))deny(); return $u; }
// The identifier is never used to select a role supplied by the browser.
function valid_login_identifier(string $identifier): bool {
    if (str_contains($identifier, '@')) {
        return strlen($identifier) <= 100 && filter_var($identifier, FILTER_VALIDATE_EMAIL) !== false;
    }
    return preg_match('/^[a-zA-Z0-9_.-]{3,50}$/D', $identifier) === 1;
}
function login_candidates(string $identifier): array {
    if (str_contains($identifier, '@')) {
        return rows("SELECT a.id,a.password_hash,a.session_version,a.active,'student' AS role
                     FROM student_accounts a JOIN students s ON s.id=a.student_id WHERE s.email=?
                     UNION ALL
                     SELECT id,password_hash,session_version,active,role FROM staff_accounts WHERE email=?",
                    [$identifier,$identifier]);
    }
    return rows("SELECT id,password_hash,session_version,active,'student' AS role FROM student_accounts WHERE username=?
                 UNION ALL
                 SELECT id,password_hash,session_version,active,role FROM staff_accounts WHERE username=?",
                [$identifier,$identifier]);
}
// Reject ambiguous identifiers, even if one of the duplicate accounts is inactive.
// Never choose an account based on table order or a user-provided role.
function verified_login_account(array $candidates,string $password): ?array {
    $u=count($candidates)===1 ? $candidates[0] : null;
    // Perform a dummy hash check for unknown or ambiguous identifiers as well.
    $hash=$u['password_hash']??'$2y$12$Sv2zVU9U9kIQrhxpeI1I2O7r6oAWpRDyuMqXWYvQql3qhwDnOGWSq';
    $matches=password_verify($password,$hash);
    if(!$u || !$matches || (int)$u['active']!==1 || !in_array($u['role'],['student','teacher','staff','admin'],true))return null;
    return $u;
}
function login_user(string $identifier,string $password): bool {
    $identifier=trim($identifier);
    if(!valid_login_identifier($identifier) || $password==='' || strlen($password)>72 || str_contains($password,"\0"))return false;
    $ip=$_SERVER['REMOTE_ADDR']??'local';
    $key=hash('sha256',strtolower($identifier).'|'.$ip);
    $ipKey=hash('sha256','ip|'.$ip);
    execute('DELETE FROM login_attempts WHERE window_start<DATE_SUB(NOW(),INTERVAL 15 MINUTE)');
    foreach([$key,$ipKey] as $attemptKey)execute('INSERT INTO login_attempts(attempt_key,attempts,window_start) VALUES(?,1,NOW()) ON DUPLICATE KEY UPDATE attempts=attempts+1',[$attemptKey]);
    if((int)one('SELECT attempts FROM login_attempts WHERE attempt_key=?',[$key])['attempts']>8||(int)one('SELECT attempts FROM login_attempts WHERE attempt_key=?',[$ipKey])['attempts']>60)return false;
    $u=verified_login_account(login_candidates($identifier),$password);
    if(!$u)return false;
    execute('DELETE FROM login_attempts WHERE attempt_key=?',[$key]);
    session_regenerate_id(true);
    $_SESSION=['last_activity'=>time(),'auth'=>['id'=>(int)$u['id'],'role'=>$u['role'],'version'=>(int)$u['session_version']]];
    return true;
}
function logout_user(): void { $_SESSION=[]; $p=session_get_cookie_params(); setcookie(session_name(),'',time()-3600,$p['path'],$p['domain'],$p['secure'],$p['httponly']); session_destroy(); }
function teacher_class(int $classId,int $teacherId): bool { return one('SELECT id FROM classes WHERE id=? AND teacher_id=?',[$classId,$teacherId])!==null; }
