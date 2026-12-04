<?php
function e($value): string { return htmlspecialchars((string)$value, ENT_QUOTES | ENT_SUBSTITUTE, 'UTF-8'); }
function rows(string $sql, array $params=[]): array { $s=db()->prepare($sql); $s->execute($params); return $s->fetchAll(); }
function one(string $sql, array $params=[]): ?array { $s=db()->prepare($sql); $s->execute($params); $r=$s->fetch(); $s->closeCursor(); return $r===false?null:$r; }
function execute(string $sql, array $params=[]): int { $s=db()->prepare($sql); $s->execute($params); return $s->rowCount(); }
function url(string $page, array $params=[]): string { return 'index.php?'.http_build_query(['page'=>$page]+$params); }
function redirect(string $page, array $params=[]): never { header('Location: '.url($page,$params),true,303); exit; }
function flash(string $message): void { $_SESSION['flash']=$message; }
function csrf(): string { return $_SESSION['csrf'] ??= bin2hex(random_bytes(32)); }
function csrf_field(): string { return '<input type="hidden" name="csrf" value="'.e(csrf()).'">'; }
function check_csrf(): void { if (!hash_equals(csrf(), post('csrf'))) { http_response_code(403); exit('Invalid form token. Refresh and try again.'); } }
function post(string $key): string { return is_string($_POST[$key]??null) ? $_POST[$key] : ''; }
function query(string $key): string { return is_string($_GET[$key]??null) ? $_GET[$key] : ''; }
function text_field(string $key, int $max, string $label, bool $required=true): string { $v=trim(post($key)); if (($required && $v==='') || strlen($v)>$max) throw new DomainException("$label is required or exceeds $max characters."); return $v; }
function id_field(string $key): int { $v=filter_var(post($key),FILTER_VALIDATE_INT,['options'=>['min_range'=>1]]); if ($v===false) throw new DomainException('Select a valid record.'); return $v; }
function password_field(string $key='password'): string { $p=post($key); if(strlen($p)<10 || strlen($p)>72 || str_contains($p,"\0")) throw new DomainException('Password must contain 10–72 bytes.'); return $p; }
function username_field(): string { $v=trim(post('username')); if(!preg_match('/^[a-zA-Z0-9_.-]{3,50}$/D',$v)) throw new DomainException('Username must be 3–50 letters, numbers, dots, underscores or hyphens.'); return $v; }
function error_log_file(Throwable $ex): void { error_log(date('c').' '.get_class($ex).' '.$ex->getMessage().PHP_EOL,3,__DIR__.'/../logs/error.log'); }
function audit(string $action, string $target): void { $u=$_SESSION['auth']??[]; execute('INSERT INTO audit_logs(actor_role,actor_id,action,target) VALUES(?,?,?,?)',[$u['role']??'public',$u['id']??null,$action,$target]); }
function transaction(callable $fn) { $pdo=db(); $pdo->beginTransaction(); try { $r=$fn(); $pdo->commit(); return $r; } catch(Throwable $e) { if($pdo->inTransaction())$pdo->rollBack(); throw $e; } }
function val(string $key, array $record=[]): string { return e($_SERVER['REQUEST_METHOD']==='POST' && isset($_POST[$key]) ? post($key) : ($record[$key]??'')); }
function selected($a,$b): string { return (string)$a===(string)$b?' selected':''; }
function deny(): never { http_response_code(403); exit('Access denied. <a href="index.php">Return to Student Manager</a>'); }
function missing(): never { http_response_code(404); exit('Record not found. <a href="index.php">Return to Student Manager</a>'); }
function confirmed(): void { if(post('confirm')!=='yes') throw new DomainException('Confirm the deletion before continuing.'); }
function search_term(): string { return substr(trim(query('q')),0,100); }
function search_form(string $page,?int $term=null): void { ?><form method="get" class="search"><input type="hidden" name="page" value="<?=e($page)?>"><input name="q" maxlength="100" placeholder="Search records…" value="<?=e(search_term())?>"><?php if($page==='classes')term_select($term);?><button>Search</button><a class="button secondary" href="<?=e(url($page))?>">Clear</a></form><?php }
function delete_form(string $page,int $id,string $action='delete',array $context=[]): void { ?><form method="post" action="<?=e(url($page,$context))?>" class="inline delete" data-confirm><?=csrf_field()?><input type="hidden" name="action" value="<?=e($action)?>"><input type="hidden" name="id" value="<?=$id?>"><label class="check"><input type="checkbox" name="confirm" value="yes" required> Confirm</label><button class="danger">Delete</button></form><?php }

// Page only trusted SQL built by application modules; all filter values remain bound.
function page_rows(string $sql,array $params=[],int $size=20,string $key='p'): array {
    $size=max(1,min(100,$size));
    $count=(int)(one('SELECT COUNT(*) AS n FROM ('.$sql.') AS matched_records',$params)['n']??0);
    $pages=max(1,(int)ceil($count/$size));
    $requested=filter_var(query($key),FILTER_VALIDATE_INT,['options'=>['min_range'=>1]])?:1;
    $page=min($pages,$requested); $offset=($page-1)*$size;
    // LIMIT and OFFSET are calculated integers, not interpolated user input.
    return ['rows'=>rows($sql.' LIMIT '.$size.' OFFSET '.$offset,$params),'page'=>$page,'pages'=>$pages,'count'=>$count,'size'=>$size];
}
// Include first/last pages and a small window around the current page.
function page_window(int $page,int $pages): array {
    $pages=max(1,$pages);$page=max(1,min($page,$pages));
    if($pages<=7)return range(1,$pages);
    $wanted=[1,$pages];
    $start=max(2,min($page-1,$pages-4));$end=min($pages-1,max($page+1,5));
    for($i=$start;$i<=$end;$i++)$wanted[]=$i;
    $wanted=array_values(array_unique($wanted));sort($wanted);$out=[];$last=0;
    foreach($wanted as $n){if($last&&$n-$last===2)$out[]=$last+1;elseif($last&&$n-$last>2)$out[]=null;$out[]=$n;$last=$n;}
    return $out;
}
function page_controls(array $result,string $route,array $params=[],string $key='p',string $label='Record pages'): void {
    $current=$result['page'];$pages=$result['pages'];
    $first=$result['count']?($current-1)*$result['size']+1:0;
    $last=min($result['count'],$current*$result['size']);
    $params=array_filter($params,fn($v)=>$v!==null&&$v!=='');
    $href=fn($n)=>e(url($route,array_replace($params,[$key=>$n])));
    ?><nav class="server-pagination" aria-label="<?=e($label)?>"><span class="page-count muted"><?=e($first)?>–<?=e($last)?> of <?=e($result['count'])?> records</span><?php if($pages>1):?><div class="page-buttons">
    <?php if($current>1):?><a class="page-link page-direction" href="<?=$href($current-1)?>" rel="prev">← Previous</a><?php else:?><span class="page-link page-direction page-disabled" aria-disabled="true">← Previous</span><?php endif;?>
    <?php foreach(page_window($current,$pages) as $n):?><?php if($n===null):?><span class="page-ellipsis" aria-hidden="true">…</span><?php elseif($n===$current):?><span class="page-link page-current" aria-current="page" aria-label="Page <?=$n?>"><?=$n?></span><?php else:?><a class="page-link" href="<?=$href($n)?>" aria-label="Page <?=$n?>"><?=$n?></a><?php endif;?><?php endforeach;?>
    <?php if($current<$pages):?><a class="page-link page-direction" href="<?=$href($current+1)?>" rel="next">Next →</a><?php else:?><span class="page-link page-direction page-disabled" aria-disabled="true">Next →</span><?php endif;?></div><?php endif;?></nav><?php
}
