<?php
const GRADE_PERIODS=['prelim'=>'Prelim','midterm'=>'Midterm','finals'=>'Finals'];
const DEMO_PASS_MARK=75;
function period_field(): string { $p=post('period'); if(!isset(GRADE_PERIODS[$p]))throw new DomainException('Select a valid grading period.'); return $p; }
function positive_query(string $key): ?int { $v=filter_var(query($key),FILTER_VALIDATE_INT,['options'=>['min_range'=>1]]); return $v===false?null:$v; }
function grade_display($value): string { return $value===null?'—':number_format((float)$value,2); }
function summary_label(array $r): string { if((int)$r['period_count']===3)return grade_display($r['overall']); if((int)$r['period_count']===0 && $r['legacy_score']!==null)return grade_display($r['legacy_score']).' (legacy)'; return (int)$r['period_count']===0?'Not graded':'Pending ('.$r['period_count'].'/3)'; }
function enrollment_choices(array $student,int $year,int $term): array {
 return rows("SELECT c.id,c.subject_id,c.class_name,c.description,c.schedule,c.units,c.capacity,sec.name section,COALESCE(t.name,'Unassigned') teacher,cs.year_level,cs.prerequisite_subject_id prerequisite_class_id,pr.code prerequisite,
 (SELECT MIN(e.id) FROM enrollments e JOIN classes ec ON ec.id=e.class_id WHERE e.student_id=? AND ec.subject_id=c.subject_id AND ec.term_id=c.term_id) existing_id,
 (SELECT MAX(g.overall) FROM enrollments e JOIN classes ec ON ec.id=e.class_id JOIN published_grade_summary g ON g.enrollment_id=e.id WHERE e.student_id=? AND ec.subject_id=c.subject_id) overall,
 (SELECT COUNT(*) FROM enrollments e JOIN classes ec ON ec.id=e.class_id JOIN published_grade_summary g ON g.enrollment_id=e.id WHERE e.student_id=? AND ec.subject_id=c.subject_id AND g.overall IS NULL) unfinished,
 (SELECT MAX(pg.overall) FROM enrollments pe JOIN classes pc ON pc.id=pe.class_id JOIN academic_terms pt ON pt.id=pc.term_id JOIN published_grade_summary pg ON pg.enrollment_id=pe.id WHERE pe.student_id=? AND pc.subject_id=pr.id AND (pt.semester='unspecified' OR pt.academic_year<ct.academic_year OR (pt.academic_year=ct.academic_year AND FIELD(pt.semester,'first','second','summer')<FIELD(ct.semester,'first','second','summer')))) prerequisite_grade,
 (SELECT COUNT(*) FROM enrollments en WHERE en.class_id=c.id) enrolled_count,
 (SELECT COUNT(*) FROM class_schedules sc WHERE sc.class_id=c.id) schedule_count
 FROM curriculum_subjects cs JOIN classes c ON c.subject_id=cs.subject_id JOIN sections sec ON sec.id=c.section_id JOIN academic_terms ct ON ct.id=c.term_id LEFT JOIN staff_accounts t ON t.id=c.teacher_id LEFT JOIN subjects pr ON pr.id=cs.prerequisite_subject_id
 WHERE cs.course_id=? AND cs.year_level<=? AND c.term_id=? AND (cs.semester IS NULL OR cs.semester=ct.semester OR cs.year_level<?) ORDER BY cs.year_level,c.class_name,sec.name",[$student['id'],$student['id'],$student['id'],$student['id'],$student['course_id'],$year,$term,$year]);
}
function enrollment_block(array $r): ?string {
 if($r['existing_id']!==null)return 'Already enrolled this term';
 if($r['overall']!==null&&(float)$r['overall']>=DEMO_PASS_MARK)return 'Already taken · passed';
 if(!empty($r['unfinished']))return 'Previous attempt still in progress';
 if($r['prerequisite_class_id']!==null && ($r['prerequisite_grade']===null||(float)$r['prerequisite_grade']<DEMO_PASS_MARK))return 'Prerequisite not passed: '.$r['prerequisite'];
 if(isset($r['capacity'])&&(int)$r['enrolled_count']>=(int)$r['capacity'])return 'Class is full';
 return null;
}
function validate_enrollment_batch(int $student,int $term,array $ids): void {
 $existing=rows('SELECT c.id,c.subject_id,c.units FROM enrollments e JOIN classes c ON c.id=e.class_id WHERE e.student_id=? AND c.term_id=?',[$student,$term]);$all=$existing;$seen=array_column($existing,'subject_id');
 foreach($ids as $id){$c=one('SELECT id,subject_id,units FROM classes WHERE id=? AND term_id=?',[$id,$term]);if(!$c||in_array($c['subject_id'],$seen))throw new DomainException('Choose only one section of each subject.');$seen[]=$c['subject_id'];$all[]=$c;}
 $sum=0;foreach($all as $c){if($c['units']===null)throw new DomainException('Set units on all term subjects before enrollment.');$sum+=(float)$c['units'];}
 $limit=(float)(one('SELECT max_units FROM enrollment_overrides WHERE student_id=? AND term_id=?',[$student,$term])['max_units']??one('SELECT max_units FROM system_settings WHERE id=1')['max_units']);if($sum>$limit)throw new DomainException('Enrollment exceeds the configured '.$limit.' unit limit. Ask admin to review.');
 $meetings=[];foreach($all as $c){$schedule=rows('SELECT weekday,starts,ends FROM class_schedules WHERE class_id=?',[$c['id']]);if(!$schedule)throw new DomainException('A selected or existing class has no structured schedule. Ask admin to configure it before enrolling.');foreach($schedule as $m){foreach($meetings as $other)if($other['weekday']==$m['weekday']&&$m['starts']<$other['ends']&&$m['ends']>$other['starts'])throw new DomainException('Schedule conflict between selected or enrolled classes.');$meetings[]=$m;}}
}
