<?php
if(!defined('APP_ENTRY'))exit;
if($_SERVER['REQUEST_METHOD']==='POST') {
    $identifier=trim(post('identifier'));
    if(!login_user($identifier,post('password'))) {
        $error='Invalid email or username, or password. Please check your credentials and try again.';
    } else {
        $remember=post('remember')==='yes';
        setcookie('sm_remember',$remember?$identifier:'',['expires'=>$remember?time()+2592000:time()-3600,'path'=>'/','httponly'=>true,'samesite'=>'Lax','secure'=>!empty($_SERVER['HTTPS'])&&$_SERVER['HTTPS']!=='off']);
        redirect('dashboard');
    }
}
$remembered=is_string($_COOKIE['sm_remember']??null)?$_COOKIE['sm_remember']:'';
?>
<p class="muted">Sign in to your academic workspace. Your account determines your permissions.</p>
<?php if($error):?><div class="error" role="alert"><?=e($error)?></div><?php endif;?>
<form method="post">
    <?=csrf_field()?>
    <label>Email or username<input name="identifier" type="text" maxlength="100" required autocomplete="username" autocapitalize="none" spellcheck="false" value="<?=e($_SERVER['REQUEST_METHOD']==='POST'?post('identifier'):$remembered)?>"></label>
    <label>Password<span class="password-control"><input type="password" name="password" required maxlength="72" autocomplete="current-password" id="login-password"><button type="button" class="secondary password-toggle" data-password-toggle="login-password" aria-label="Show password" aria-pressed="false" hidden>Show</button></span></label>
    <label class="check"><input type="checkbox" name="remember" value="yes" <?=($_SERVER['REQUEST_METHOD']==='POST'?post('remember')==='yes':$remembered!=='')?'checked':''?>> Remember email or username on this device</label>
    <button>Sign in</button>
</form>
<p class="spaced muted">New student? <a href="<?=e(url('register'))?>">Activate your account</a> using an administrator-issued code.</p>
