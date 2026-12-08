-- Read-only verification after migration. Select the upgraded database first.
SELECT TABLE_TYPE, COUNT(*) AS objects FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() GROUP BY TABLE_TYPE;
SELECT TABLE_NAME FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME IN ('grades','grade_periods','grade_assessments','gradebook_participation');
SELECT period, COUNT(*) AS records, COUNT(score) AS computed_or_legacy, COUNT(locked_at) AS submitted, COUNT(draft_participation_score) AS participation_inputs FROM grade_records GROUP BY period;
SELECT COUNT(*) AS shared_definitions FROM assessments WHERE grade_record_id IS NULL;
SELECT COUNT(*) AS saved_snapshot_definitions FROM assessments WHERE grade_record_id IS NOT NULL;
SELECT COUNT(*) AS invalid_snapshot_scores FROM assessments a JOIN grade_records g ON g.id=a.grade_record_id JOIN enrollments e ON e.id=g.enrollment_id LEFT JOIN assessment_scores s ON s.assessment_id=a.id AND s.enrollment_id=g.enrollment_id WHERE a.grade_record_id IS NOT NULL AND (s.assessment_id IS NULL OR s.earned>a.maximum OR a.class_id<>e.class_id OR a.period<>g.period OR EXISTS(SELECT 1 FROM assessment_scores x WHERE x.assessment_id=a.id AND x.enrollment_id<>g.enrollment_id));
SELECT COUNT(*) AS orphan_corrections FROM grade_correction_requests c LEFT JOIN grade_records g ON g.id=c.grade_period_id WHERE g.id IS NULL;
SELECT TABLE_NAME, COLUMN_NAME, REFERENCED_TABLE_NAME FROM information_schema.KEY_COLUMN_USAGE WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='grade_correction_requests' AND REFERENCED_TABLE_NAME IS NOT NULL;
SELECT COUNT(*) AS internal_summary_rows FROM grade_summary;
SELECT COUNT(*) AS published_summary_rows FROM published_grade_summary;
SHOW INDEX FROM grade_records;
SHOW INDEX FROM assessments;
-- Replace demo IDs with actual IDs for representative query plans.
EXPLAIN SELECT * FROM grade_summary WHERE enrollment_id=1;
EXPLAIN SELECT * FROM published_grade_summary WHERE enrollment_id=1;
EXPLAIN SELECT a.id,a.category,a.title,a.maximum,s.earned FROM assessments a LEFT JOIN assessment_scores s ON s.assessment_id=a.id AND s.enrollment_id=1 WHERE a.class_id=1 AND a.period='prelim' AND a.grade_record_id IS NULL;
