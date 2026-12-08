<?php
function e($value): string { return htmlspecialchars((string)$value, ENT_QUOTES | ENT_SUBSTITUTE, 'UTF-8'); }
function rows(string $sql, array $params=[]): array { $s=db()->prepare($sql); $s->execute($params); return $s->fetchAll(); }
function one(string $sql, array $params=[]): ?array { $s=db()->prepare($sql); $s->execute($params); $r=$s->fetch(); $s->closeCursor(); return $r===false?null:$r; }
function execute(string $sql, array $params=[]): int { $s=db()->prepare($sql); $s->execute($params); return $s->rowCount(); }
function url(string $page, array $params=[]): string { if($page===query('page') && !isset($params['per_page']) && in_array(query('per_page'),['10','20','50'],true))$params['per_page']=query('per_page'); return 'index.php?'.http_build_query(['page'=>$page]+$params); }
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
function search_form(string $page,?int $term=null): void { ?><form method="get" class="search"><input type="hidden" name="page" value="<?=e($page)?>"><input name="q" aria-label="Search records" maxlength="100" placeholder="Search records…" value="<?=e(search_term())?>"><?php if($page==='classes')term_select($term);?><button>Search</button><a class="button secondary" href="<?=e(url($page))?>">Clear</a></form><?php }
function delete_form(string $page,int $id,string $action='delete',array $context=[]): void { ?><form method="post" action="<?=e(url($page,$context))?>" class="inline delete" data-confirm><?=csrf_field()?><input type="hidden" name="action" value="<?=e($action)?>"><input type="hidden" name="id" value="<?=$id?>"><label class="check"><input type="checkbox" name="confirm" value="yes" required> Confirm</label><button class="danger">Delete</button></form><?php }

// Page only trusted SQL built by application modules; all filter values remain bound.
function page_size_options(int $max=50): array { return array_values(array_filter([10,20,50],fn($n)=>$n<=$max)); }
function chosen_page_size(int $default=20,int $max=50): int { $options=page_size_options($max); if(!$options)return max(1,$max); $requested=query('per_page'); if(in_array($requested,array_map('strval',$options),true))return (int)$requested; return in_array($default,$options,true)?$default:max($options); }
function page_rows(string $sql,array $params=[],int $size=20,string $key='p',int $max=50): array {
    $size=chosen_page_size($size,$max);
    $count=(int)(one('SELECT COUNT(*) AS n FROM ('.$sql.') AS matched_records',$params)['n']??0);
    $pages=max(1,(int)ceil($count/$size));
    $requested=filter_var(query($key),FILTER_VALIDATE_INT,['options'=>['min_range'=>1]])?:1;
    $page=min($pages,$requested); $offset=($page-1)*$size;
    // LIMIT and OFFSET are calculated integers, not interpolated user input.
    return ['rows'=>rows($sql.' LIMIT '.$size.' OFFSET '.$offset,$params),'page'=>$page,'pages'=>$pages,'count'=>$count,'size'=>$size,'sizes'=>page_size_options($max)];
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
    ?><nav class="server-pagination" aria-label="<?=e($label)?>"><form class="page-size-form" method="get"><input type="hidden" name="page" value="<?=e($route)?>"><?php foreach($params as $k=>$v):if(in_array($k,[$key,'page','per_page'],true))continue;?><input type="hidden" name="<?=e($k)?>" value="<?=e($v)?>"><?php endforeach;?><label>Rows per page <select name="per_page" data-page-size aria-label="Rows per page"><?php foreach(($result['sizes']??[10,20,50])?:[$result['size']] as $n):?><option value="<?=$n?>"<?=selected($result['size'],$n)?>><?=$n?></option><?php endforeach;?></select></label><button type="submit" class="secondary page-size-apply">Apply</button></form><span class="page-count muted"><?=e($first)?>–<?=e($last)?> of <?=e($result['count'])?> records</span><?php if($pages>1):?><div class="page-buttons">
    <?php if($current>1):?><a class="page-link page-direction" href="<?=$href($current-1)?>" rel="prev">← Previous</a><?php else:?><span class="page-link page-direction page-disabled" aria-disabled="true">← Previous</span><?php endif;?>
    <?php foreach(page_window($current,$pages) as $n):?><?php if($n===null):?><span class="page-ellipsis" aria-hidden="true">…</span><?php elseif($n===$current):?><span class="page-link page-current" aria-current="page" aria-label="Page <?=$n?>"><?=$n?></span><?php else:?><a class="page-link" href="<?=$href($n)?>" aria-label="Page <?=$n?>"><?=$n?></a><?php endif;?><?php endforeach;?>
    <?php if($current<$pages):?><a class="page-link page-direction" href="<?=$href($current+1)?>" rel="next">Next →</a><?php else:?><span class="page-link page-direction page-disabled" aria-disabled="true">Next →</span><?php endif;?></div><?php endif;?></nav><?php
}

// Presentation only: keep readable status text and use color as a secondary cue.
function status_label($value): string { $text=(string)$value; $key=strtolower(trim($text)); $tone=match($key){'active','present','passed','submitted','locked','approved','published','read'=>'positive','inactive','absent','failed','rejected','disabled'=>'negative','pending','draft','late','not activated','review required','enrolled / in progress','new','unmarked'=>'caution',default=>'neutral'}; return '<span class="record-status status-'.$tone.'"><span aria-hidden="true" class="status-dot"></span>'.e(ucfirst($text)).'</span>'; }
function row_actions_start(string $name='record'): void { ?><details class="row-actions" data-action-menu><summary aria-label="Actions for <?=e($name)?>" title="More actions"><span aria-hidden="true">•••</span></summary><div class="row-action-items"><?php }
function row_actions_end(): void { ?></div></details><?php }

function nav_icon(string $key): string { $icons=['dashboard'=>'<rect x="3" y="3" width="7" height="7" rx="1"/><rect x="14" y="3" width="7" height="7" rx="1"/><rect x="3" y="14" width="7" height="7" rx="1"/><rect x="14" y="14" width="7" height="7" rx="1"/>','students'=>'<circle cx="9" cy="8" r="3"/><path d="M3 20v-2a6 6 0 0 1 12 0v2M16 5a3 3 0 0 1 0 6m1 3a5 5 0 0 1 4 5"/>','classes'=>'<path d="M12 6c-3-2-6-2-9-1v14c3-1 6-1 9 1 3-2 6-2 9-1V5c-3-1-6-1-9 1v14"/>','gradebook'=>'<rect x="3" y="4" width="18" height="16" rx="2"/><path d="M3 9h18M9 9v11m6-11v11M3 14h18"/>','grades'=>'<rect x="5" y="4" width="14" height="17" rx="2"/><path d="M9 4V2h6v2M8 13l3 3 5-6"/>','attendance'=>'<rect x="3" y="5" width="18" height="16" rx="2"/><path d="M7 3v4m10-4v4M3 10h18m-12 5 2 2 4-4"/>','enrollments'=>'<path d="M12 5v14M5 12h14"/><circle cx="12" cy="12" r="10"/>','cor'=>'<path d="M6 3h9l4 4v14H6zM14 3v5h5M9 12h7m-7 4h7"/>','corrections'=>'<path d="M4 11a8 8 0 1 1 2 6M4 4v7h7"/>','subjects'=>'<path d="M4 5h6a2 2 0 0 1 2 2v13a3 3 0 0 0-3-3H4zm16 0h-6a2 2 0 0 0-2 2v13a3 3 0 0 1 3-3h5z"/>','sections'=>'<rect x="3" y="4" width="18" height="16" rx="2"/><path d="M3 10h18m-9 0v10"/>','schedules'=>'<circle cx="12" cy="12" r="9"/><path d="M12 7v5l3 2"/>','courses'=>'<path d="m2 9 10-5 10 5-10 5zM6 11v6c4 3 8 3 12 0v-6"/>','calendar'=>'<rect x="3" y="5" width="18" height="16" rx="2"/><path d="M7 3v4m10-4v4M3 10h18"/>','curriculum'=>'<path d="M5 4h14v16H5zM9 8h6m-6 4h6m-6 4h6"/>','policies'=>'<path d="M4 6h16M4 12h16M4 18h16"/><circle cx="8" cy="6" r="2"/><circle cx="16" cy="12" r="2"/><circle cx="10" cy="18" r="2"/>','staff'=>'<circle cx="12" cy="8" r="3"/><path d="M5 20v-2a7 7 0 0 1 14 0v2z"/>','accounts'=>'<circle cx="12" cy="12" r="9"/><circle cx="12" cy="9" r="3"/><path d="M6 19a6 6 0 0 1 12 0"/>','announcements'=>'<path d="M3 10v4h4l11 4V6L7 10zM7 14l2 6h3"/>','notifications'=>'<path d="M5 17h14l-2-4V9a5 5 0 0 0-10 0v4zm5 3h4"/>','audit'=>'<path d="M6 3h12v18H6zM9 7h6m-6 5h6m-6 5h6"/>','terms'=>'<rect x="3" y="5" width="18" height="16" rx="2"/><path d="M7 3v4m10-4v4M3 10h18"/>','settings'=>'<path d="M4 6h16M4 12h16M4 18h16"/><circle cx="8" cy="6" r="2"/><circle cx="16" cy="12" r="2"/><circle cx="10" cy="18" r="2"/>','profile'=>'<circle cx="12" cy="12" r="9"/><circle cx="12" cy="9" r="3"/><path d="M6 19a6 6 0 0 1 12 0"/>']; return '<svg class="nav-icon" aria-hidden="true" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.7" stroke-linecap="round" stroke-linejoin="round">'.($icons[$key]??$icons['cor']).'</svg>'; }
