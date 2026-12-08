<?php
function policy_components(int $term): array {
 $r=one('SELECT * FROM grading_policies WHERE term_id=?',[$term]);$out=GRADE_COMPONENTS;if($r)foreach($out as $k=>&$v)$v[1]=(int)$r[str_replace('_score','_weight',$k)];return $out;
}
function class_owned(int $id,int $uid,bool $lock=false): array { $c=one('SELECT * FROM classes WHERE id=? AND teacher_id=?'.($lock?' FOR UPDATE':''),[$id,$uid]);if(!$c)deny();return $c; }
function period_locked(int $en,string $p): bool {return (bool)one('SELECT id FROM grade_records WHERE enrollment_id=? AND period=? AND locked_at IS NOT NULL',[$en,$p]);}
function shared_mode(int $class,string $p): bool {return (bool)one('SELECT id FROM assessments WHERE class_id=? AND period=? AND grade_record_id IS NULL LIMIT 1',[$class,$p]);}
function attendance_percentage(int $en,int $class,string $period): ?string {
 $r=one("SELECT COUNT(s.id) total,COUNT(r.status) recorded,SUM(r.status='excused') excused,SUM(CASE r.status WHEN 'present' THEN 1 WHEN 'late' THEN 0.5 ELSE 0 END) points FROM attendance_sessions s LEFT JOIN attendance_records r ON r.session_id=s.id AND r.enrollment_id=? WHERE s.class_id=? AND s.period=?",[$en,$class,$period]);
 return attendance_value($r??['total'=>0]);
}
function shared_category(array $items): ?string {if(!$items)return null;$earned=0;$maximum=0;foreach($items as $a){if($a['earned']===null)return null;$earned+=raw_points((string)$a['earned'],'Earned points');$maximum+=raw_points((string)$a['maximum'],'Maximum points');}return $maximum>0?grade_decimal(intdiv($earned*10000+intdiv($maximum,2),$maximum)):null;}
function refresh_shared_grade(int $en,array $c,string $p,?string $participation,int $uid): void {
 if(period_locked($en,$p))throw new DomainException('Submitted grade cannot be modified.');
 $items=rows('SELECT a.*,s.earned FROM assessments a LEFT JOIN assessment_scores s ON s.assessment_id=a.id AND s.enrollment_id=? WHERE a.class_id=? AND a.period=? AND a.grade_record_id IS NULL ORDER BY a.id',[$en,$c['id'],$p]);$groups=[];foreach($items as $a)$groups[$a['category']][]=$a;
 $values=['exam_score'=>shared_category($groups['exam']??[]),'quiz_score'=>shared_category($groups['quiz']??[]),'project_score'=>shared_category($groups['project']??[]),'attendance_score'=>attendance_percentage($en,(int)$c['id'],$p),'participation_score'=>$participation??(one('SELECT draft_participation_score AS score FROM grade_records WHERE enrollment_id=? AND period=?',[$en,$p])['score']??null)];
 if(in_array(null,$values,true))throw new DomainException('Complete all exam, quiz, project, attendance and participation records before calculating a draft.');
 one('SELECT id FROM academic_terms WHERE id=? FOR UPDATE',[$c['term_id']]);$s=compute_grade($values,policy_components((int)$c['term_id']));execute('INSERT INTO grade_records(enrollment_id,period,exam_score,quiz_score,project_score,attendance_score,participation_score,score,recorded_by) VALUES(?,?,?,?,?,?,?,?,?) ON DUPLICATE KEY UPDATE exam_score=VALUES(exam_score),quiz_score=VALUES(quiz_score),project_score=VALUES(project_score),attendance_score=VALUES(attendance_score),participation_score=VALUES(participation_score),score=VALUES(score),recorded_by=VALUES(recorded_by)',[$en,$p,...array_values($s),$uid]);
 $gp=(int)one('SELECT id FROM grade_records WHERE enrollment_id=? AND period=? AND score IS NOT NULL',[$en,$p])['id'];replace_grade_snapshots($gp,(int)$c['id'],$en,$p,$items);audit('gradebook draft',"enrollment #$en / $p: ".$s['score']);
}
function academic_class_picker(string $page,int $uid,?int $cid,string $period): void { $data=rows('SELECT c.*,t.academic_year,t.semester,sec.name section FROM classes c JOIN academic_terms t ON t.id=c.term_id JOIN sections sec ON sec.id=c.section_id WHERE teacher_id=? ORDER BY t.academic_year DESC,FIELD(t.semester,\'summer\',\'second\',\'first\',\'unspecified\'),c.class_name,sec.name',[$uid]);?><form method="get" class="search"><input type="hidden" name="page" value="<?=e($page)?>"><label>Assigned class<select name="class" required><option value="">Choose a class</option><?php foreach($data as $c):?><option value="<?=$c['id']?>"<?=selected($cid,$c['id'])?>><?=e($c['class_name'].' · '.$c['section'].' · '.term_label($c))?></option><?php endforeach;?></select></label><label>Period<select name="period"><?php foreach(GRADE_PERIODS as $k=>$v):?><option value="<?=$k?>"<?=selected($period,$k)?>><?=$v?></option><?php endforeach;?></select></label><button>Open</button></form><?php }
function class_roster(int $cid): array {return rows('SELECT en.id,s.name FROM enrollments en JOIN students s ON s.id=en.student_id WHERE en.class_id=? ORDER BY s.name,en.id',[$cid]);}
function period_is_frozen(int $class,string $p): bool {return (bool)one('SELECT gp.id FROM grade_records gp JOIN enrollments e ON e.id=gp.enrollment_id WHERE e.class_id=? AND gp.period=? AND gp.locked_at IS NOT NULL LIMIT 1',[$class,$p]);}
function notify_account(string $role,int $id,string $message): void {execute('INSERT INTO notifications(recipient_role,recipient_id,message) VALUES(?,?,?)',[$role,$id,$message]);}
function notify_enrolled_student(int $en,string $message): void {$a=one('SELECT a.id FROM enrollments e JOIN student_accounts a ON a.student_id=e.student_id WHERE e.id=?',[$en]);if($a)notify_account('student',(int)$a['id'],$message);}

function attendance_value(array $r): ?string {
    if(!$r['total']||$r['total']!=$r['recorded']||$r['total']==$r['excused'])return null;
    return number_format(100*$r['points']/($r['total']-$r['excused']),2,'.','');
}
function class_attendance_percentages(int $class,string $period): array {
    $data=rows("SELECT e.id enrollment_id, totals.total, COALESCE(m.recorded,0) recorded, COALESCE(m.excused,0) excused, COALESCE(m.points,0) points FROM enrollments e CROSS JOIN (SELECT COUNT(*) total FROM attendance_sessions WHERE class_id=? AND period=?) totals LEFT JOIN (SELECT r.enrollment_id,COUNT(r.status) recorded,SUM(r.status='excused') excused,SUM(CASE r.status WHEN 'present' THEN 1 WHEN 'late' THEN 0.5 ELSE 0 END) points FROM attendance_records r JOIN attendance_sessions s ON s.id=r.session_id WHERE s.class_id=? AND s.period=? GROUP BY r.enrollment_id) m ON m.enrollment_id=e.id WHERE e.class_id=?",[$class,$period,$class,$period,$class]);
    $out=[];foreach($data as $r)$out[$r['enrollment_id']]=attendance_value($r);return $out;
}
function locked_enrollments(int $class,string $period): array {
    return array_fill_keys(array_column(rows('SELECT p.enrollment_id FROM grade_records p JOIN enrollments e ON e.id=p.enrollment_id WHERE e.class_id=? AND p.period=? AND p.locked_at IS NOT NULL',[$class,$period]),'enrollment_id'),true);
}

// Read only the current roster page for interactive score/attendance forms.
function roster_page(int $cid,int $max=50): array {
    return page_rows('SELECT en.id,s.name FROM enrollments en JOIN students s ON s.id=en.student_id WHERE en.class_id=? ORDER BY s.name,en.id',[$cid],20,'p',$max);
}
function gradebook_page_cap(int $assessments): int { $limit=(int)ini_get('max_input_vars'); return $limit>0?max(1,min(50,intdiv(max(1,$limit-16),max(1,$assessments+1)))):50; }
function editable_roster_ids(array $roster,array $locked): array {
    return array_values(array_map(fn($r)=>(int)$r['id'],array_filter($roster,fn($r)=>!isset($locked[$r['id']]))));
}
function same_record_keys(array $values,array $expected): bool {
    $keys=array_keys($values);sort($keys);sort($expected);return $keys===$expected;
}

// Private assessment definitions preserve the exact calculation snapshot.
// Call only inside the existing authorized grade transaction. Shared definitions are untouched.
function delete_grade_snapshots(int $grade): void {
    execute('DELETE s FROM assessment_scores s JOIN assessments a ON a.id=s.assessment_id WHERE a.grade_record_id=?',[$grade]);
    execute('DELETE FROM assessments WHERE grade_record_id=?',[$grade]);
}
function replace_grade_snapshots(int $grade,int $class,int $enrollment,string $period,array $items): void {
    delete_grade_snapshots($grade);
    if(!$items)return;
    // Batch both inserts; match saved IDs by exact category/title, not auto-increment offsets.
    $params=[];$earned=[];
    foreach($items as $item){
        $key=$item['category']."\0".$item['title'];
        if(array_key_exists($key,$earned))throw new DomainException('Duplicate assessment snapshot title.');
        $earned[$key]=$item['earned'];
        array_push($params,$class,$period,$item['category'],$item['title'],$item['maximum'],$grade);
    }
    execute('INSERT INTO assessments(class_id,period,category,title,maximum,grade_record_id) VALUES '.implode(',',array_fill(0,count($items),'(?,?,?,?,?,?)')),$params);
    $saved=rows('SELECT id,category,title FROM assessments WHERE grade_record_id=?',[$grade]);
    if(count($saved)!==count($items))throw new RuntimeException('Assessment snapshot count mismatch.');
    $params=[];
    foreach($saved as $a){
        $key=$a['category']."\0".$a['title'];
        if(!array_key_exists($key,$earned))throw new RuntimeException('Assessment snapshot mapping failed.');
        array_push($params,$a['id'],$enrollment,$earned[$key]);
        unset($earned[$key]);
    }
    execute('INSERT INTO assessment_scores(assessment_id,enrollment_id,earned) VALUES '.implode(',',array_fill(0,count($saved),'(?,?,?)')),$params);
}
