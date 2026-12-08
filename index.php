<?php
// Single front controller; individual page modules are not directly executable.
date_default_timezone_set('Asia/Manila'); ini_set('display_errors','0'); ini_set('session.use_strict_mode','1');
header('X-Content-Type-Options: nosniff'); header('X-Frame-Options: DENY'); header('Cache-Control: no-store'); header("Content-Security-Policy: default-src 'self'; img-src 'self' data:; style-src 'self'; script-src 'self'; form-action 'self'; frame-ancestors 'none'; base-uri 'self'");
session_name('student_manager_session'); session_set_cookie_params(['httponly'=>true,'samesite'=>'Lax','secure'=>!empty($_SERVER['HTTPS']) && $_SERVER['HTTPS']!=='off','path'=>'/']); session_start();
require __DIR__.'/config/database.php'; require __DIR__.'/includes/functions.php'; require __DIR__.'/includes/auth.php'; require __DIR__.'/includes/grading.php'; require __DIR__.'/includes/academic.php'; require __DIR__.'/includes/terms.php'; require __DIR__.'/includes/assessments.php';
require __DIR__.'/includes/v5.php'; require __DIR__.'/includes/attendance_view.php';
define('APP_ENTRY',true);
$page=query('page')?:'dashboard';
$routes=['login'=>[], 'register'=>[], 'dashboard'=>['admin','teacher','student','staff'],'students'=>['admin','teacher','staff'],'classes'=>['admin','teacher','student','staff'],'courses'=>['admin'],'terms'=>['admin'],'curriculum'=>['admin'],'staff'=>['admin'],'enrollments'=>['admin','staff'],'grades'=>['admin','teacher','student','staff'],'accounts'=>['admin'],'profile'=>['admin','teacher','student','staff'],'audit'=>['admin'],'export'=>['admin'],'gradebook'=>['teacher'],'attendance'=>['teacher','student'],'subjects'=>['admin'],'sections'=>['admin'],'schedules'=>['admin'],'policies'=>['admin'],'settings'=>['admin'],'calendar'=>['admin','teacher','student','staff'],'announcements'=>['admin','teacher','student','staff'],'notifications'=>['admin','teacher','student','staff'],'corrections'=>['admin','teacher'],'search'=>['admin','teacher','student','staff'],'student_lookup'=>['admin','staff'],'cor'=>['admin','staff','student'],'avatar'=>['admin','teacher','student','staff'],'logout'=>['admin','teacher','student','staff']];
if(!array_key_exists($page,$routes))missing();
$error=''; $user=null;
try {
    if($routes[$page])$user=require_user($routes[$page]); else $user=current_user();
    if(in_array($page,['login','register'],true)&&$user)redirect('dashboard');
    if($_SERVER['REQUEST_METHOD']==='POST')check_csrf();
    ob_start(); require __DIR__.'/pages/'.$page.'.php'; $content=ob_get_clean();
    require __DIR__.'/includes/layout.php';
} catch(Throwable $ex) { if(ob_get_level())ob_end_clean(); error_log_file($ex); http_response_code(500); echo '<h1>Something went wrong</h1><p>Check MySQL, import the database, and verify config/database.php. See logs/error.log for technical details.</p><a href="index.php">Try again</a>'; }
