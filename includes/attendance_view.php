<?php
// V5.7 attendance report helpers: the Daily / Weekly / Semester filters shared by the teacher and student attendance tabs.
// The date and rate helpers are pure (see tests/v57_attendance_test.php). The SQL helpers only ever bind values;
// the FROM/WHERE fragments passed in are fixed strings written by the pages themselves, never request data.

const ATT_RANGES=['day'=>'Daily','week'=>'Weekly','term'=>'Semester'];

function att_valid_date(string $v): ?string {
    return preg_match('/^(\d{4})-(\d{2})-(\d{2})$/D',$v,$m)&&checkdate((int)$m[2],(int)$m[3],(int)$m[1])?$v:null;
}
function att_shift(string $date,int $days): string {
    return (new DateTimeImmutable($date))->modify(sprintf('%+d days',$days))->format('Y-m-d');
}
/** Monday..Sunday (ISO week) containing $date, as [from, to]. */
function att_week_bounds(string $date): array {
    $d=new DateTimeImmutable($date);
    $monday=$d->modify('-'.((int)$d->format('N')-1).' days');
    return [$monday->format('Y-m-d'),$monday->modify('+6 days')->format('Y-m-d')];
}
function att_day_label(string $date): string { return (new DateTimeImmutable($date))->format('D, j M Y'); }
function att_week_label(string $from,string $to): string {
    $a=new DateTimeImmutable($from);$b=new DateTimeImmutable($to);
    return $a->format('Y')===$b->format('Y')?$a->format('j M').' – '.$b->format('j M Y'):$a->format('j M Y').' – '.$b->format('j M Y');
}
/** Attendance rate in percent: present = 1, late = 0.5, absent = 0; excused is left out. Null when nothing counts. */
function att_rate($present,$late,$absent): ?float {
    $counted=(int)$present+(int)$late+(int)$absent;
    return $counted>0?round(100*((int)$present+0.5*(int)$late)/$counted,1):null;
}
function att_rate_label($present,$late,$absent): string {
    $r=att_rate($present,$late,$absent);
    return $r===null?'—':number_format($r,1).'%';
}

/**
 * Resolve ?range, ?date and ?term for a viewer.
 * $scopeFrom / $scopeWhere describe the viewer's attendance (aliases: s = attendance_sessions, c = classes).
 * Defaults point at the viewer's most recent recorded meeting, so the first view is never an empty page.
 * $forcedTerm lets a page pin the semester (a class belongs to exactly one semester).
 */
function att_filter(string $scopeFrom,string $scopeWhere,array $scopeParams,array $termIds,?int $forcedTerm=null): array {
    $today=date('Y-m-d');
    $latest=one("SELECT s.meeting_date d,c.term_id t FROM $scopeFrom WHERE $scopeWhere AND s.meeting_date<=? ORDER BY s.meeting_date DESC LIMIT 1",[...$scopeParams,$today]);
    $range=query('range');if(!isset(ATT_RANGES[$range]))$range='term';
    $date=att_valid_date(query('date'))??($latest['d']??$today);
    $term=$forcedTerm?:positive_query('term');
    if(!$term||!in_array($term,$termIds,true))$term=$latest?(int)$latest['t']:($termIds[0]??null);
    if($range==='day')$from=$to=$date;elseif($range==='week')[$from,$to]=att_week_bounds($date);else$from=$to=null;
    return ['range'=>$range,'date'=>$date,'term'=>$term,'from'=>$from,'to'=>$to];
}
/** SQL condition (aliases s and c) and its bound values for the resolved filter. */
function att_condition(array $f): array {
    if($f['range']==='day')return ['s.meeting_date=?',[$f['from']]];
    if($f['range']==='week')return ['s.meeting_date BETWEEN ? AND ?',[$f['from'],$f['to']]];
    return ['c.term_id=?',[(int)$f['term']]];
}
/** Nearest earlier / later class day (a day with at least one recorded meeting), or null. */
function att_neighbors(string $scopeFrom,string $scopeWhere,array $scopeParams,string $date): array {
    $prev=one("SELECT MAX(s.meeting_date) d FROM $scopeFrom WHERE $scopeWhere AND s.meeting_date<?",[...$scopeParams,$date]);
    $next=one("SELECT MIN(s.meeting_date) d FROM $scopeFrom WHERE $scopeWhere AND s.meeting_date>? AND s.meeting_date<=?",[...$scopeParams,$date,date('Y-m-d')]);
    return [$prev['d']??null,$next['d']??null];
}
function att_term_ids(array $termRows): array {
    $out=[];foreach($termRows as $t)$out[(int)$t['id']]=term_label($t);return $out;
}

/**
 * Range tabs + filter form + "showing" line.
 * $carry   = every parameter that must survive when the viewer switches range (view, class, q ...).
 * $hidden  = the subset of $carry that is not rendered as a visible control and so needs a hidden input.
 * $extra   = optional callable printing page-specific controls (class picker, search box) inside the form.
 */
function att_controls(array $f,array $termOpts,array $carry,array $hidden,array $neighbors,?callable $extra=null): void {
    $keep=fn(array $a)=>array_filter($a,fn($v)=>$v!==null&&$v!=='');
    $link=fn(array $over)=>e(url('attendance',$keep($over+$carry+['range'=>$f['range'],'date'=>$f['date'],'term'=>$f['term']])));
    ?><nav class="mode-tabs" aria-label="Attendance range"><?php foreach(ATT_RANGES as $key=>$label):?><a href="<?=$link(['range'=>$key])?>"<?=$f['range']===$key?' class="is-active" aria-current="true"':''?>><?=e($label)?></a><?php endforeach;?></nav>
    <form method="get" class="search filter-bar" aria-label="Attendance filters"><input type="hidden" name="page" value="attendance"><input type="hidden" name="range" value="<?=e($f['range'])?>">
    <?php foreach($keep($hidden) as $k=>$v):?><input type="hidden" name="<?=e($k)?>" value="<?=e($v)?>"><?php endforeach;?>
    <?php if($extra)$extra();?>
    <?php if($f['range']==='term'):?><input type="hidden" name="date" value="<?=e($f['date'])?>"><label>Semester<select name="term" data-autosubmit><?php foreach($termOpts as $id=>$label):?><option value="<?=e($id)?>"<?=selected($f['term'],$id)?>><?=e($label)?></option><?php endforeach;?></select></label>
    <?php else:?><input type="hidden" name="term" value="<?=e($f['term'])?>"><label><?=$f['range']==='day'?'Date':'Any day in the week'?><input type="date" name="date" value="<?=e($f['date'])?>" required></label><?php endif;?>
    <div class="filter-actions"><button>Apply</button></div></form>
    <div class="att-range"><p class="att-range-label"><?php if($f['range']==='day'):?>Showing <strong><?=e(att_day_label($f['from']))?></strong><?php elseif($f['range']==='week'):?>Showing the week of <strong><?=e(att_week_label($f['from'],$f['to']))?></strong> (Mon–Sun)<?php else:?>Showing the whole semester: <strong><?=e($termOpts[$f['term']]??'No semester')?></strong><?php endif;?></p>
    <?php if($f['range']==='day'):[$prev,$next]=$neighbors;?><div class="att-nav"><?php if($prev):?><a class="button secondary" href="<?=$link(['date'=>$prev])?>">← Previous class day</a><?php else:?><span class="button secondary is-disabled" aria-disabled="true">← Previous class day</span><?php endif;?><?php if($next):?><a class="button secondary" href="<?=$link(['date'=>$next])?>">Next class day →</a><?php else:?><span class="button secondary is-disabled" aria-disabled="true">Next class day →</span><?php endif;?></div>
    <?php elseif($f['range']==='week'):?><div class="att-nav"><a class="button secondary" href="<?=$link(['date'=>att_shift($f['from'],-7)])?>">← Previous week</a><a class="button secondary" href="<?=$link(['date'=>att_shift($f['from'],7)])?>">Next week →</a></div><?php endif;?></div><?php
}

/** Summary tiles. $first = [label, value] for the leading tile; $t holds present / late / absent / excused counts. */
function att_tiles(array $first,array $t): void {
    ?><div class="stats att-stats"><div class="stat"><span><?=e($first[0])?></span><strong><?=e($first[1])?></strong></div>
    <div class="stat"><span>Attendance rate</span><strong><?=e(att_rate_label($t['present'],$t['late'],$t['absent']))?></strong><small>Late counts half; excused is left out</small></div>
    <?php foreach(['present'=>'Present','late'=>'Late','absent'=>'Absent','excused'=>'Excused'] as $k=>$label):?><div class="stat"><span><?=e($label)?></span><strong><?=e((int)$t[$k])?></strong></div><?php endforeach;?></div><?php
}
/** Compact status chip (P / L / A / E) used by the weekly grid. */
function att_chip(?string $status): string {
    if($status===null)return '<span class="att-chip att-none" title="Not recorded">–</span>';
    $tone=['present'=>'positive','late'=>'caution','absent'=>'negative'][$status]??'neutral';
    return '<span class="att-chip status-'.$tone.'" title="'.e(ucfirst($status)).'">'.e(strtoupper($status[0])).'</span>';
}
