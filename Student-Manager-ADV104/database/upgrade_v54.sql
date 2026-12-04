-- WS101 V5.4: select an existing V5.3 database in phpMyAdmin. Run ONCE.
-- Stop all website writers, export a FULL backup (including views), and test on a copy.
-- DDL auto-commits. On ANY error restore backup; do not retry a partial upgrade.
-- The procedure gates source-table removal on copy and view checks.
DROP PROCEDURE IF EXISTS ws101_upgrade_v54;
DELIMITER $$
CREATE PROCEDURE ws101_upgrade_v54()
BEGIN
 DECLARE old_periods, old_legacy, old_raw, old_part, old_assess, old_scores, expected_rows INT DEFAULT 0;
 DECLARE EXIT HANDLER FOR SQLEXCEPTION
 BEGIN
  ROLLBACK;
  RESIGNAL;
 END;
 IF DATABASE() IS NULL OR (SELECT COUNT(*) FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_TYPE='BASE TABLE' AND TABLE_NAME IN ('grades','grade_periods','grade_assessments','gradebook_participation','assessments','assessment_scores','grade_correction_requests'))<>7
 OR EXISTS(SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='grade_records')
 OR NOT EXISTS(SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='staff_accounts' AND COLUMN_NAME='email') THEN
  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Expected an unmodified V5.3 schema. Stop and restore/check your backup.';
 END IF;
 SELECT COUNT(*) INTO old_periods FROM grade_periods;
 SELECT COUNT(*) INTO old_legacy FROM grades;
 SELECT COUNT(*) INTO old_raw FROM grade_assessments;
 SELECT COUNT(*) INTO old_part FROM gradebook_participation;
 SELECT COUNT(*) INTO old_assess FROM assessments;
 SELECT COUNT(*) INTO old_scores FROM assessment_scores;
 SELECT old_periods+old_legacy+COUNT(*) INTO expected_rows FROM gradebook_participation b LEFT JOIN grade_periods p ON p.enrollment_id=b.enrollment_id AND p.period=b.period WHERE p.id IS NULL;
 CREATE TEMPORARY TABLE v54_before_all AS SELECT * FROM grade_summary;
 CREATE TEMPORARY TABLE v54_before_published AS SELECT * FROM published_grade_summary;
 -- Rename rather than regenerate IDs; correction-request foreign keys follow the table.
 RENAME TABLE grade_periods TO grade_records;
 ALTER TABLE grade_records
  MODIFY period ENUM('prelim','midterm','finals','legacy') NOT NULL,
  MODIFY exam_score DECIMAL(5,2) NULL,
  MODIFY quiz_score DECIMAL(5,2) NULL,
  MODIFY project_score DECIMAL(5,2) NULL,
  MODIFY attendance_score DECIMAL(5,2) NULL,
  MODIFY participation_score DECIMAL(5,2) NULL,
  MODIFY score DECIMAL(5,2) NULL,
  MODIFY recorded_by INT UNSIGNED NULL,
  ADD legacy_source_id INT UNSIGNED NULL UNIQUE,
  ADD draft_participation_score DECIMAL(5,2) NULL CHECK(draft_participation_score BETWEEN 0 AND 100),
  ADD CONSTRAINT chk_v54_scores CHECK ((exam_score IS NULL OR exam_score BETWEEN 0 AND 100) AND (quiz_score IS NULL OR quiz_score BETWEEN 0 AND 100) AND (project_score IS NULL OR project_score BETWEEN 0 AND 100) AND (attendance_score IS NULL OR attendance_score BETWEEN 0 AND 100) AND (participation_score IS NULL OR participation_score BETWEEN 0 AND 100) AND (score IS NULL OR score BETWEEN 0 AND 100)),
  ADD CONSTRAINT chk_v54_grade_state CHECK ((period='legacy' AND legacy_source_id IS NOT NULL AND score IS NOT NULL AND locked_at IS NULL AND locked_by IS NULL AND draft_participation_score IS NULL) OR (period<>'legacy' AND legacy_source_id IS NULL AND ((score IS NULL AND draft_participation_score IS NOT NULL AND exam_score IS NULL AND quiz_score IS NULL AND project_score IS NULL AND attendance_score IS NULL AND participation_score IS NULL AND recorded_by IS NULL AND locked_at IS NULL AND locked_by IS NULL) OR (score IS NOT NULL AND exam_score IS NOT NULL AND quiz_score IS NOT NULL AND project_score IS NOT NULL AND attendance_score IS NOT NULL AND participation_score IS NOT NULL AND recorded_by IS NOT NULL))));
 -- Keep the existing definition IDs/score foreign keys. Private snapshots may share a title.
 ALTER TABLE assessments ADD grade_record_id INT UNSIGNED NULL,
  ADD migration_source_id INT UNSIGNED NULL UNIQUE,
  ADD shared_scope TINYINT GENERATED ALWAYS AS (CASE WHEN grade_record_id IS NULL THEN 1 ELSE NULL END) STORED,
  ADD INDEX idx_assessment_scope(class_id,period,grade_record_id),
  ADD CONSTRAINT fk_assessment_grade_record FOREIGN KEY(grade_record_id) REFERENCES grade_records(id) ON DELETE RESTRICT;
 ALTER TABLE assessments DROP INDEX class_id, ADD UNIQUE KEY uq_shared_assessment(class_id,period,category,title,shared_scope);
 -- Copy historical grades without fabricating grading periods or lock dates.
 START TRANSACTION;
 INSERT INTO grade_records(enrollment_id,period,score,exam_score,quiz_score,project_score,attendance_score,participation_score,recorded_by,updated_at,legacy_source_id)
 SELECT enrollment_id,'legacy',score,exam_score,quiz_score,project_score,attendance_score,participation_score,recorded_by,updated_at,id FROM grades;
 -- Preserve pending participation separately from a computed grade's saved component.
 INSERT INTO grade_records(enrollment_id,period,draft_participation_score)
 SELECT enrollment_id,period,score FROM gradebook_participation
 ON DUPLICATE KEY UPDATE draft_participation_score=VALUES(draft_participation_score),updated_at=grade_records.updated_at;
 -- Preserve each saved breakdown, including any individual or shared snapshot.
 INSERT INTO assessments(class_id,period,category,title,maximum,grade_record_id,migration_source_id)
 SELECT e.class_id,p.period,a.category,a.title,a.maximum,p.id,a.id FROM grade_assessments a JOIN grade_records p ON p.id=a.grade_period_id JOIN enrollments e ON e.id=p.enrollment_id ORDER BY a.id;
 INSERT INTO assessment_scores(assessment_id,enrollment_id,earned)
 SELECT a.id,p.enrollment_id,old.earned FROM assessments a JOIN grade_assessments old ON old.id=a.migration_source_id JOIN grade_records p ON p.id=a.grade_record_id;
 IF (SELECT COUNT(*) FROM grade_records)<>expected_rows
 OR (SELECT COUNT(*) FROM grade_records WHERE period='legacy')<>old_legacy
 OR (SELECT COUNT(*) FROM grade_records WHERE period<>'legacy' AND score IS NOT NULL)<>old_periods
 OR (SELECT COUNT(*) FROM grade_records WHERE draft_participation_score IS NOT NULL)<>old_part
 OR (SELECT COUNT(*) FROM assessments)<>old_assess+old_raw
 OR (SELECT COUNT(*) FROM assessment_scores)<>old_scores+old_raw
 OR EXISTS(SELECT 1 FROM grades g LEFT JOIN grade_records r ON r.legacy_source_id=g.id WHERE r.id IS NULL OR NOT(r.enrollment_id<=>g.enrollment_id AND r.score<=>g.score AND r.exam_score<=>g.exam_score AND r.quiz_score<=>g.quiz_score AND r.project_score<=>g.project_score AND r.attendance_score<=>g.attendance_score AND r.participation_score<=>g.participation_score AND r.recorded_by<=>g.recorded_by AND r.updated_at<=>g.updated_at))
 OR EXISTS(SELECT 1 FROM gradebook_participation b LEFT JOIN grade_records r ON r.enrollment_id=b.enrollment_id AND r.period=b.period WHERE r.id IS NULL OR NOT(r.draft_participation_score<=>b.score))
 OR EXISTS(SELECT 1 FROM grade_assessments o LEFT JOIN assessments a ON a.migration_source_id=o.id LEFT JOIN grade_records r ON r.id=o.grade_period_id LEFT JOIN assessment_scores s ON s.assessment_id=a.id AND s.enrollment_id=r.enrollment_id WHERE a.id IS NULL OR s.assessment_id IS NULL OR NOT(a.grade_record_id<=>o.grade_period_id AND a.category<=>o.category AND BINARY a.title<=>BINARY o.title AND a.maximum<=>o.maximum AND s.earned<=>o.earned)) THEN
  ROLLBACK;
  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='V5.4 record checks failed; restore backup. Source tables not removed.';
 END IF;
 COMMIT;
 CREATE OR REPLACE VIEW grade_summary AS
SELECT e.id AS enrollment_id,
 MAX(CASE WHEN r.period='prelim' THEN r.score END) AS prelim,
 MAX(CASE WHEN r.period='midterm' THEN r.score END) AS midterm,
 MAX(CASE WHEN r.period='finals' THEN r.score END) AS finals,
 COUNT(CASE WHEN r.period<>'legacy' AND r.score IS NOT NULL THEN 1 END) AS period_count,
 COUNT(CASE WHEN r.period<>'legacy' AND r.score IS NOT NULL AND r.locked_at IS NOT NULL THEN 1 END) AS locked_count,
 CASE WHEN COUNT(CASE WHEN r.period<>'legacy' AND r.score IS NOT NULL THEN 1 END)=3 THEN ROUND(AVG(CASE WHEN r.period<>'legacy' AND r.score IS NOT NULL THEN r.score END),2) WHEN COUNT(CASE WHEN r.period<>'legacy' AND r.score IS NOT NULL THEN 1 END)=0 THEN MAX(CASE WHEN r.period='legacy' THEN r.score END) ELSE NULL END AS overall,
 MAX(CASE WHEN r.period='legacy' THEN r.score END) AS legacy_score,
 MAX(CASE WHEN r.period='legacy' THEN r.legacy_source_id END) AS legacy_id
FROM enrollments e LEFT JOIN grade_records r ON r.enrollment_id=e.id
GROUP BY e.id;
 CREATE OR REPLACE VIEW published_grade_summary AS
SELECT e.id AS enrollment_id,
 MAX(CASE WHEN r.period='prelim' AND r.locked_at IS NOT NULL THEN r.score END) AS prelim,
 MAX(CASE WHEN r.period='midterm' AND r.locked_at IS NOT NULL THEN r.score END) AS midterm,
 MAX(CASE WHEN r.period='finals' AND r.locked_at IS NOT NULL THEN r.score END) AS finals,
 COUNT(CASE WHEN r.period<>'legacy' AND r.score IS NOT NULL AND r.locked_at IS NOT NULL THEN 1 END) AS period_count,
 COUNT(CASE WHEN r.period<>'legacy' AND r.score IS NOT NULL AND r.locked_at IS NOT NULL THEN 1 END) AS locked_count,
 CASE WHEN COUNT(CASE WHEN r.period<>'legacy' AND r.score IS NOT NULL AND r.locked_at IS NOT NULL THEN 1 END)=3 THEN ROUND(AVG(CASE WHEN r.period<>'legacy' AND r.score IS NOT NULL AND r.locked_at IS NOT NULL THEN r.score END),2) WHEN COUNT(CASE WHEN r.period<>'legacy' AND r.score IS NOT NULL THEN 1 END)=0 THEN MAX(CASE WHEN r.period='legacy' THEN r.score END) ELSE NULL END AS overall,
 CASE WHEN COUNT(CASE WHEN r.period<>'legacy' AND r.score IS NOT NULL THEN 1 END)=0 THEN MAX(CASE WHEN r.period='legacy' THEN r.score END) ELSE NULL END AS legacy_score,
 MAX(CASE WHEN r.period='legacy' THEN r.legacy_source_id END) AS legacy_id
FROM enrollments e LEFT JOIN grade_records r ON r.enrollment_id=e.id
GROUP BY e.id;
 IF (SELECT COUNT(*) FROM v54_before_all)<>(SELECT COUNT(*) FROM grade_summary) THEN
  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Grade summary count mismatch; restore backup. Source tables not removed.';
 END IF;
 IF EXISTS(SELECT 1 FROM v54_before_all b LEFT JOIN grade_summary a ON a.enrollment_id=b.enrollment_id WHERE a.enrollment_id IS NULL OR NOT(a.prelim<=>b.prelim AND a.midterm<=>b.midterm AND a.finals<=>b.finals AND a.period_count<=>b.period_count AND a.locked_count<=>b.locked_count AND a.overall<=>b.overall AND a.legacy_score<=>b.legacy_score AND a.legacy_id<=>b.legacy_id)) THEN
  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Grade summary comparison failed; restore backup. Source tables not removed.';
 END IF;
 IF (SELECT COUNT(*) FROM v54_before_published)<>(SELECT COUNT(*) FROM published_grade_summary) THEN
  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Grade summary count mismatch; restore backup. Source tables not removed.';
 END IF;
 IF EXISTS(SELECT 1 FROM v54_before_published b LEFT JOIN published_grade_summary a ON a.enrollment_id=b.enrollment_id WHERE a.enrollment_id IS NULL OR NOT(a.prelim<=>b.prelim AND a.midterm<=>b.midterm AND a.finals<=>b.finals AND a.period_count<=>b.period_count AND a.locked_count<=>b.locked_count AND a.overall<=>b.overall AND a.legacy_score<=>b.legacy_score AND a.legacy_id<=>b.legacy_id)) THEN
  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Grade summary comparison failed; restore backup. Source tables not removed.';
 END IF;
 -- All source copies and both grade summary views verified. Only now remove redundant tables.
 DROP TABLE grade_assessments, gradebook_participation, grades;
 ALTER TABLE assessments DROP COLUMN migration_source_id;
 DROP TEMPORARY TABLE v54_before_all, v54_before_published;
 SELECT 'V5.4 upgrade complete' AS result, old_periods AS preserved_period_grades,old_legacy AS preserved_historical_grades,old_raw AS preserved_assessment_breakdowns,old_part AS preserved_participation_rows;
END$$
DELIMITER ;
CALL ws101_upgrade_v54();
DROP PROCEDURE IF EXISTS ws101_upgrade_v54;
