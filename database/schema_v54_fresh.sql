-- Student Manager V5.4 -- complete fresh-install schema (no data).
-- Equivalent to: student_management_ws101.sql + upgrade_v5.sql + upgrade_v53_login.sql + upgrade_v54.sql.
-- Use this on a NEW, EMPTY database (phpMyAdmin: create `student_management_ws101`, select it, then Import this file).
-- Afterwards import demo_seed_v54.sql if you want sample data. Existing installs keep using the upgrade_* files.
SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS=0;

CREATE TABLE `academic_events` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `title` varchar(150) NOT NULL,
  `event_date` date NOT NULL,
  `description` varchar(255) NOT NULL DEFAULT '',
  `term_id` int(10) unsigned DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `term_id` (`term_id`),
  KEY `idx_events_date` (`event_date`),
  CONSTRAINT `academic_events_ibfk_1` FOREIGN KEY (`term_id`) REFERENCES `academic_terms` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `academic_terms` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `academic_year` varchar(12) NOT NULL,
  `semester` enum('first','second','summer','unspecified') NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_term` (`academic_year`,`semester`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `announcements` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `title` varchar(150) NOT NULL,
  `body` varchar(255) NOT NULL,
  `audience` enum('all','student','teacher','staff','admin') NOT NULL DEFAULT 'all',
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `assessments` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `class_id` int(10) unsigned NOT NULL,
  `period` enum('prelim','midterm','finals') NOT NULL,
  `category` enum('exam','quiz','project') NOT NULL,
  `title` varchar(100) NOT NULL,
  `maximum` decimal(7,2) NOT NULL CHECK (`maximum` > 0),
  `grade_record_id` int(10) unsigned DEFAULT NULL,
  `shared_scope` tinyint(4) GENERATED ALWAYS AS (case when `grade_record_id` is null then 1 else NULL end) STORED,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_shared_assessment` (`class_id`,`period`,`category`,`title`,`shared_scope`),
  KEY `idx_assessment_scope` (`class_id`,`period`,`grade_record_id`),
  KEY `fk_assessment_grade_record` (`grade_record_id`),
  CONSTRAINT `assessments_ibfk_1` FOREIGN KEY (`class_id`) REFERENCES `classes` (`id`),
  CONSTRAINT `fk_assessment_grade_record` FOREIGN KEY (`grade_record_id`) REFERENCES `grade_records` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `assessment_scores` (
  `assessment_id` int(10) unsigned NOT NULL,
  `enrollment_id` int(10) unsigned NOT NULL,
  `earned` decimal(7,2) NOT NULL CHECK (`earned` >= 0),
  PRIMARY KEY (`assessment_id`,`enrollment_id`),
  KEY `enrollment_id` (`enrollment_id`),
  CONSTRAINT `assessment_scores_ibfk_1` FOREIGN KEY (`assessment_id`) REFERENCES `assessments` (`id`),
  CONSTRAINT `assessment_scores_ibfk_2` FOREIGN KEY (`enrollment_id`) REFERENCES `enrollments` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `attendance_records` (
  `session_id` int(10) unsigned NOT NULL,
  `enrollment_id` int(10) unsigned NOT NULL,
  `status` enum('present','late','absent','excused') NOT NULL,
  PRIMARY KEY (`session_id`,`enrollment_id`),
  KEY `enrollment_id` (`enrollment_id`),
  CONSTRAINT `attendance_records_ibfk_1` FOREIGN KEY (`session_id`) REFERENCES `attendance_sessions` (`id`),
  CONSTRAINT `attendance_records_ibfk_2` FOREIGN KEY (`enrollment_id`) REFERENCES `enrollments` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `attendance_sessions` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `class_id` int(10) unsigned NOT NULL,
  `period` enum('prelim','midterm','finals') NOT NULL,
  `meeting_date` date NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `class_id` (`class_id`,`meeting_date`),
  CONSTRAINT `attendance_sessions_ibfk_1` FOREIGN KEY (`class_id`) REFERENCES `classes` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `audit_logs` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `actor_role` varchar(20) NOT NULL,
  `actor_id` int(10) unsigned DEFAULT NULL,
  `action` varchar(60) NOT NULL,
  `target` varchar(150) NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `idx_audit_time` (`created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `classes` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `class_name` varchar(100) NOT NULL,
  `description` varchar(255) NOT NULL,
  `teacher_id` int(10) unsigned DEFAULT NULL,
  `schedule` varchar(100) NOT NULL,
  `legacy_teacher` varchar(100) DEFAULT NULL,
  `term_id` int(10) unsigned NOT NULL DEFAULT 1,
  `units` decimal(4,1) DEFAULT NULL CHECK (`units` > 0 and `units` <= 12),
  `subject_id` int(10) unsigned NOT NULL,
  `section_id` int(10) unsigned NOT NULL,
  `capacity` smallint(5) unsigned DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_offering` (`subject_id`,`term_id`,`section_id`),
  KEY `idx_classes_teacher` (`teacher_id`),
  KEY `fk_class_term` (`term_id`),
  KEY `section_id` (`section_id`),
  KEY `idx_classes_teacher_term` (`teacher_id`,`term_id`),
  CONSTRAINT `classes_ibfk_1` FOREIGN KEY (`teacher_id`) REFERENCES `staff_accounts` (`id`),
  CONSTRAINT `classes_ibfk_2` FOREIGN KEY (`subject_id`) REFERENCES `subjects` (`id`),
  CONSTRAINT `classes_ibfk_3` FOREIGN KEY (`section_id`) REFERENCES `sections` (`id`),
  CONSTRAINT `fk_class_term` FOREIGN KEY (`term_id`) REFERENCES `academic_terms` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `class_schedules` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `class_id` int(10) unsigned NOT NULL,
  `weekday` tinyint(3) unsigned NOT NULL CHECK (`weekday` between 1 and 7),
  `starts` time NOT NULL,
  `ends` time NOT NULL,
  `room` varchar(100) NOT NULL,
  PRIMARY KEY (`id`),
  KEY `class_id` (`class_id`,`weekday`,`starts`),
  CONSTRAINT `class_schedules_ibfk_1` FOREIGN KEY (`class_id`) REFERENCES `classes` (`id`) ON DELETE CASCADE,
  CONSTRAINT `CONSTRAINT_1` CHECK (`starts` < `ends`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `courses` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `course_name` varchar(100) NOT NULL,
  `description` varchar(255) NOT NULL DEFAULT '',
  PRIMARY KEY (`id`),
  UNIQUE KEY `course_name` (`course_name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `curriculum_subjects` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `course_id` int(10) unsigned NOT NULL,
  `class_id` int(10) unsigned NOT NULL,
  `year_level` tinyint(3) unsigned NOT NULL CHECK (`year_level` between 1 and 4),
  `prerequisite_class_id` int(10) unsigned DEFAULT NULL,
  `semester` enum('first','second','summer') DEFAULT NULL,
  `subject_id` int(10) unsigned NOT NULL,
  `prerequisite_subject_id` int(10) unsigned DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_curriculum` (`course_id`,`class_id`),
  UNIQUE KEY `uq_course_subject` (`course_id`,`subject_id`),
  KEY `idx_curriculum_year` (`course_id`,`year_level`),
  KEY `class_id` (`class_id`),
  KEY `prerequisite_class_id` (`prerequisite_class_id`),
  KEY `subject_id` (`subject_id`),
  KEY `prerequisite_subject_id` (`prerequisite_subject_id`),
  CONSTRAINT `curriculum_subjects_ibfk_1` FOREIGN KEY (`course_id`) REFERENCES `courses` (`id`),
  CONSTRAINT `curriculum_subjects_ibfk_2` FOREIGN KEY (`class_id`) REFERENCES `classes` (`id`),
  CONSTRAINT `curriculum_subjects_ibfk_3` FOREIGN KEY (`prerequisite_class_id`) REFERENCES `classes` (`id`),
  CONSTRAINT `curriculum_subjects_ibfk_4` FOREIGN KEY (`subject_id`) REFERENCES `subjects` (`id`),
  CONSTRAINT `curriculum_subjects_ibfk_5` FOREIGN KEY (`prerequisite_subject_id`) REFERENCES `subjects` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `enrollments` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `student_id` int(10) unsigned NOT NULL,
  `class_id` int(10) unsigned NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_enrollment` (`student_id`,`class_id`),
  KEY `idx_enroll_class` (`class_id`),
  CONSTRAINT `enrollments_ibfk_1` FOREIGN KEY (`student_id`) REFERENCES `students` (`id`),
  CONSTRAINT `enrollments_ibfk_2` FOREIGN KEY (`class_id`) REFERENCES `classes` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `enrollment_overrides` (
  `student_id` int(10) unsigned NOT NULL,
  `term_id` int(10) unsigned NOT NULL,
  `max_units` decimal(5,1) NOT NULL CHECK (`max_units` > 0),
  `reason` varchar(150) NOT NULL,
  PRIMARY KEY (`student_id`,`term_id`),
  KEY `term_id` (`term_id`),
  CONSTRAINT `enrollment_overrides_ibfk_1` FOREIGN KEY (`student_id`) REFERENCES `students` (`id`),
  CONSTRAINT `enrollment_overrides_ibfk_2` FOREIGN KEY (`term_id`) REFERENCES `academic_terms` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `grade_correction_requests` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `grade_period_id` int(10) unsigned NOT NULL,
  `teacher_id` int(10) unsigned NOT NULL,
  `reason` varchar(255) NOT NULL,
  `status` enum('pending','approved','rejected') NOT NULL DEFAULT 'pending',
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `grade_period_id` (`grade_period_id`),
  KEY `teacher_id` (`teacher_id`),
  KEY `idx_grade_corrections_status` (`status`,`created_at`),
  CONSTRAINT `grade_correction_requests_ibfk_1` FOREIGN KEY (`grade_period_id`) REFERENCES `grade_records` (`id`),
  CONSTRAINT `grade_correction_requests_ibfk_2` FOREIGN KEY (`teacher_id`) REFERENCES `staff_accounts` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `grade_records` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `enrollment_id` int(10) unsigned NOT NULL,
  `period` enum('prelim','midterm','finals','legacy') NOT NULL,
  `exam_score` decimal(5,2) DEFAULT NULL,
  `quiz_score` decimal(5,2) DEFAULT NULL,
  `project_score` decimal(5,2) DEFAULT NULL,
  `attendance_score` decimal(5,2) DEFAULT NULL,
  `participation_score` decimal(5,2) DEFAULT NULL,
  `score` decimal(5,2) DEFAULT NULL,
  `recorded_by` int(10) unsigned DEFAULT NULL,
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `locked_at` datetime DEFAULT NULL,
  `locked_by` int(10) unsigned DEFAULT NULL,
  `legacy_source_id` int(10) unsigned DEFAULT NULL,
  `draft_participation_score` decimal(5,2) DEFAULT NULL CHECK (`draft_participation_score` between 0 and 100),
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_period` (`enrollment_id`,`period`),
  UNIQUE KEY `legacy_source_id` (`legacy_source_id`),
  KEY `recorded_by` (`recorded_by`),
  KEY `fk_grade_lock_user` (`locked_by`),
  KEY `idx_grade_period_lock` (`period`,`locked_at`),
  CONSTRAINT `fk_grade_lock_user` FOREIGN KEY (`locked_by`) REFERENCES `staff_accounts` (`id`),
  CONSTRAINT `grade_records_ibfk_1` FOREIGN KEY (`enrollment_id`) REFERENCES `enrollments` (`id`),
  CONSTRAINT `grade_records_ibfk_2` FOREIGN KEY (`recorded_by`) REFERENCES `staff_accounts` (`id`),
  CONSTRAINT `chk_v54_scores` CHECK ((`exam_score` is null or `exam_score` between 0 and 100) and (`quiz_score` is null or `quiz_score` between 0 and 100) and (`project_score` is null or `project_score` between 0 and 100) and (`attendance_score` is null or `attendance_score` between 0 and 100) and (`participation_score` is null or `participation_score` between 0 and 100) and (`score` is null or `score` between 0 and 100)),
  CONSTRAINT `chk_v54_grade_state` CHECK (`period` = 'legacy' and `legacy_source_id` is not null and `score` is not null and `locked_at` is null and `locked_by` is null and `draft_participation_score` is null or `period` <> 'legacy' and `legacy_source_id` is null and (`score` is null and `draft_participation_score` is not null and `exam_score` is null and `quiz_score` is null and `project_score` is null and `attendance_score` is null and `participation_score` is null and `recorded_by` is null and `locked_at` is null and `locked_by` is null or `score` is not null and `exam_score` is not null and `quiz_score` is not null and `project_score` is not null and `attendance_score` is not null and `participation_score` is not null and `recorded_by` is not null))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `grading_policies` (
  `term_id` int(10) unsigned NOT NULL,
  `exam_weight` tinyint(3) unsigned NOT NULL DEFAULT 40,
  `quiz_weight` tinyint(3) unsigned NOT NULL DEFAULT 20,
  `project_weight` tinyint(3) unsigned NOT NULL DEFAULT 25,
  `attendance_weight` tinyint(3) unsigned NOT NULL DEFAULT 10,
  `participation_weight` tinyint(3) unsigned NOT NULL DEFAULT 5,
  PRIMARY KEY (`term_id`),
  CONSTRAINT `grading_policies_ibfk_1` FOREIGN KEY (`term_id`) REFERENCES `academic_terms` (`id`) ON DELETE CASCADE,
  CONSTRAINT `CONSTRAINT_1` CHECK (`exam_weight` + `quiz_weight` + `project_weight` + `attendance_weight` + `participation_weight` = 100)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `login_attempts` (
  `attempt_key` char(64) NOT NULL,
  `attempts` int(11) NOT NULL,
  `window_start` datetime NOT NULL,
  PRIMARY KEY (`attempt_key`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `notifications` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `recipient_role` enum('student','teacher','staff','admin') NOT NULL,
  `recipient_id` int(10) unsigned NOT NULL,
  `message` varchar(255) NOT NULL,
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  `read_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `recipient_role` (`recipient_role`,`recipient_id`,`read_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `sections` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(100) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `name` (`name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `staff_accounts` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(100) NOT NULL,
  `username` varchar(50) NOT NULL,
  `email` varchar(100) DEFAULT NULL,
  `password_hash` varchar(255) NOT NULL,
  `role` enum('admin','teacher','staff') NOT NULL,
  `active` tinyint(1) NOT NULL DEFAULT 1,
  `session_version` int(10) unsigned NOT NULL DEFAULT 0,
  `avatar` mediumblob DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `username` (`username`),
  UNIQUE KEY `uq_staff_email` (`email`),
  KEY `idx_staff_role` (`role`,`active`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `students` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(100) NOT NULL,
  `email` varchar(100) NOT NULL,
  `age` tinyint(3) unsigned NOT NULL,
  `course_id` int(10) unsigned NOT NULL,
  `address` varchar(255) NOT NULL,
  `contact_number` varchar(20) NOT NULL,
  `gender` enum('Male','Female','Other') NOT NULL,
  `invite_hash` char(64) DEFAULT NULL,
  `invite_expires` datetime DEFAULT NULL,
  `year_level` tinyint(3) unsigned DEFAULT NULL CHECK (`year_level` between 1 and 4),
  PRIMARY KEY (`id`),
  UNIQUE KEY `email` (`email`),
  UNIQUE KEY `invite_hash` (`invite_hash`),
  KEY `idx_student_name` (`name`),
  KEY `course_id` (`course_id`),
  CONSTRAINT `students_ibfk_1` FOREIGN KEY (`course_id`) REFERENCES `courses` (`id`),
  CONSTRAINT `CONSTRAINT_1` CHECK (`age` between 1 and 120)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `student_accounts` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `student_id` int(10) unsigned NOT NULL,
  `username` varchar(50) NOT NULL,
  `password_hash` varchar(255) NOT NULL,
  `active` tinyint(1) NOT NULL DEFAULT 1,
  `session_version` int(10) unsigned NOT NULL DEFAULT 0,
  `avatar` mediumblob DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `student_id` (`student_id`),
  UNIQUE KEY `username` (`username`),
  CONSTRAINT `student_accounts_ibfk_1` FOREIGN KEY (`student_id`) REFERENCES `students` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `subjects` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `code` varchar(100) NOT NULL,
  `title` varchar(255) NOT NULL,
  `units` decimal(4,1) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `code` (`code`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `system_settings` (
  `id` tinyint(3) unsigned NOT NULL,
  `max_units` decimal(5,1) NOT NULL DEFAULT 24.0,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE VIEW `grade_summary` AS select `e`.`id` AS `enrollment_id`,max(case when `r`.`period` = 'prelim' then `r`.`score` end) AS `prelim`,max(case when `r`.`period` = 'midterm' then `r`.`score` end) AS `midterm`,max(case when `r`.`period` = 'finals' then `r`.`score` end) AS `finals`,count(case when `r`.`period` <> 'legacy' and `r`.`score` is not null then 1 end) AS `period_count`,count(case when `r`.`period` <> 'legacy' and `r`.`score` is not null and `r`.`locked_at` is not null then 1 end) AS `locked_count`,case when count(case when `r`.`period` <> 'legacy' and `r`.`score` is not null then 1 end) = 3 then round(avg(case when `r`.`period` <> 'legacy' and `r`.`score` is not null then `r`.`score` end),2) when count(case when `r`.`period` <> 'legacy' and `r`.`score` is not null then 1 end) = 0 then max(case when `r`.`period` = 'legacy' then `r`.`score` end) else NULL end AS `overall`,max(case when `r`.`period` = 'legacy' then `r`.`score` end) AS `legacy_score`,max(case when `r`.`period` = 'legacy' then `r`.`legacy_source_id` end) AS `legacy_id` from (`enrollments` `e` left join `grade_records` `r` on(`r`.`enrollment_id` = `e`.`id`)) group by `e`.`id`;

CREATE VIEW `published_grade_summary` AS select `e`.`id` AS `enrollment_id`,max(case when `r`.`period` = 'prelim' and `r`.`locked_at` is not null then `r`.`score` end) AS `prelim`,max(case when `r`.`period` = 'midterm' and `r`.`locked_at` is not null then `r`.`score` end) AS `midterm`,max(case when `r`.`period` = 'finals' and `r`.`locked_at` is not null then `r`.`score` end) AS `finals`,count(case when `r`.`period` <> 'legacy' and `r`.`score` is not null and `r`.`locked_at` is not null then 1 end) AS `period_count`,count(case when `r`.`period` <> 'legacy' and `r`.`score` is not null and `r`.`locked_at` is not null then 1 end) AS `locked_count`,case when count(case when `r`.`period` <> 'legacy' and `r`.`score` is not null and `r`.`locked_at` is not null then 1 end) = 3 then round(avg(case when `r`.`period` <> 'legacy' and `r`.`score` is not null and `r`.`locked_at` is not null then `r`.`score` end),2) when count(case when `r`.`period` <> 'legacy' and `r`.`score` is not null then 1 end) = 0 then max(case when `r`.`period` = 'legacy' then `r`.`score` end) else NULL end AS `overall`,case when count(case when `r`.`period` <> 'legacy' and `r`.`score` is not null then 1 end) = 0 then max(case when `r`.`period` = 'legacy' then `r`.`score` end) else NULL end AS `legacy_score`,max(case when `r`.`period` = 'legacy' then `r`.`legacy_source_id` end) AS `legacy_id` from (`enrollments` `e` left join `grade_records` `r` on(`r`.`enrollment_id` = `e`.`id`)) group by `e`.`id`;

SET FOREIGN_KEY_CHECKS=1;
