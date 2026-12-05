-- Student Manager WS101 V5.6 | all-in-one fresh installation (with sample data)
-- Source: the nine installation/verification SQL files bundled in V5.6.
-- IMPORTANT: This is NOT an upgrade or a backup of your live database.
-- Import ONCE into a new or completely empty student_management_ws101 database.
-- The installer refuses to modify a database containing any tables or views.
-- Do not retry a partially completed import. Use a fresh empty database instead.
-- MySQL/MariaDB DDL auto-commits; the handler cannot undo completed DDL.
-- Original starter records and demonstration data are retained from the bundled files.
-- Default login (local test only): admin / AdminDemo!2026
-- Teacher: teacher / TeacherDemo!2026; student: student / StudentDemo!2026
-- Demo teacher/student credentials are documented in the sample-data section.
-- Change test passwords before sharing or deploying. Review starter personal data before sharing.

SET NAMES utf8mb4;
CREATE DATABASE IF NOT EXISTS student_management_ws101 CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE student_management_ws101;
DROP PROCEDURE IF EXISTS ws101_install_v56_once;
DELIMITER $$
CREATE PROCEDURE ws101_install_v56_once()
BEGIN
 DECLARE EXIT HANDLER FOR SQLEXCEPTION
 BEGIN
  ROLLBACK;
  RESIGNAL;
 END;
 IF DATABASE() <> 'student_management_ws101' OR EXISTS (
  SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE()
 ) THEN
  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Fresh install only: target database already has tables or views. No installation changes made.';
 END IF;

-- ============================================================
-- STEP 1: student_management_ws101.sql
-- ============================================================
-- Student Manager WS101. Import once into a NEW database; original database is untouched.
CREATE TABLE courses (
 id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY, course_name VARCHAR(100) NOT NULL UNIQUE,
 description VARCHAR(255) NOT NULL DEFAULT ''
) ENGINE=InnoDB;
CREATE TABLE students (
 id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY, name VARCHAR(100) NOT NULL,
 email VARCHAR(100) NOT NULL UNIQUE, age TINYINT UNSIGNED NOT NULL,
 course_id INT UNSIGNED NOT NULL, address VARCHAR(255) NOT NULL, contact_number VARCHAR(20) NOT NULL,
 gender ENUM('Male','Female','Other') NOT NULL, invite_hash CHAR(64) NULL UNIQUE, invite_expires DATETIME NULL,
 INDEX idx_student_name(name), FOREIGN KEY(course_id) REFERENCES courses(id) ON DELETE RESTRICT,
 CHECK(age BETWEEN 1 AND 120)
) ENGINE=InnoDB;
CREATE TABLE staff_accounts (
 id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY, name VARCHAR(100) NOT NULL,
 username VARCHAR(50) NOT NULL UNIQUE, password_hash VARCHAR(255) NOT NULL,
 role ENUM('admin','teacher','staff') NOT NULL, active TINYINT(1) NOT NULL DEFAULT 1,
 session_version INT UNSIGNED NOT NULL DEFAULT 0, INDEX idx_staff_role(role,active)
) ENGINE=InnoDB;
CREATE TABLE student_accounts (
 id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY, student_id INT UNSIGNED NOT NULL UNIQUE,
 username VARCHAR(50) NOT NULL UNIQUE, password_hash VARCHAR(255) NOT NULL,
 active TINYINT(1) NOT NULL DEFAULT 1, session_version INT UNSIGNED NOT NULL DEFAULT 0,
 FOREIGN KEY(student_id) REFERENCES students(id) ON DELETE CASCADE
) ENGINE=InnoDB;
CREATE TABLE classes (
 id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY, class_name VARCHAR(100) NOT NULL UNIQUE,
 description VARCHAR(255) NOT NULL, teacher_id INT UNSIGNED NULL, schedule VARCHAR(100) NOT NULL,
 legacy_teacher VARCHAR(100) NULL,
 INDEX idx_classes_teacher(teacher_id), FOREIGN KEY(teacher_id) REFERENCES staff_accounts(id) ON DELETE RESTRICT
) ENGINE=InnoDB;
CREATE TABLE enrollments (
 id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY, student_id INT UNSIGNED NOT NULL, class_id INT UNSIGNED NOT NULL,
 UNIQUE KEY uq_enrollment(student_id,class_id), INDEX idx_enroll_class(class_id),
 FOREIGN KEY(student_id) REFERENCES students(id) ON DELETE RESTRICT,
 FOREIGN KEY(class_id) REFERENCES classes(id) ON DELETE RESTRICT
) ENGINE=InnoDB;
CREATE TABLE grades (
 id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY, enrollment_id INT UNSIGNED NOT NULL UNIQUE,
 score DECIMAL(5,2) NOT NULL,
 exam_score DECIMAL(5,2) NULL CHECK(exam_score BETWEEN 0 AND 100),
 quiz_score DECIMAL(5,2) NULL CHECK(quiz_score BETWEEN 0 AND 100),
 project_score DECIMAL(5,2) NULL CHECK(project_score BETWEEN 0 AND 100),
 attendance_score DECIMAL(5,2) NULL CHECK(attendance_score BETWEEN 0 AND 100),
 participation_score DECIMAL(5,2) NULL CHECK(participation_score BETWEEN 0 AND 100),
 recorded_by INT UNSIGNED NULL,
 updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
 CHECK(score BETWEEN 0 AND 100), FOREIGN KEY(enrollment_id) REFERENCES enrollments(id) ON DELETE RESTRICT,
 FOREIGN KEY(recorded_by) REFERENCES staff_accounts(id) ON DELETE RESTRICT
) ENGINE=InnoDB;
CREATE TABLE audit_logs (
 id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY, actor_role VARCHAR(20) NOT NULL, actor_id INT UNSIGNED NULL,
 action VARCHAR(60) NOT NULL, target VARCHAR(150) NOT NULL,
 created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP, INDEX idx_audit_time(created_at)
) ENGINE=InnoDB;
START TRANSACTION;
-- Courses derived from the existing student records; no course rows existed in the source.
INSERT INTO courses(id,course_name,description) VALUES (1,'BSIT',''),(2,'BSHRM',''),(3,'BSHM','');
-- Original student records, including the record named Admin, kept without guessing identities.
INSERT INTO students(id,name,email,age,course_id,address,contact_number,gender) VALUES
(1,'John Lester D. Defensor','john.defensor@hcdc.edu.ph',23,1,'Davao City','09123456789','Female'),
(2,'Tabigue1','Tabigue@gmail.com',19,2,'Davao City','09123445678','Male'),
(3,'Admin','Admin@gmail.com',23,3,'Davao City','0912345566','Male'),
(4,'Demo Student','student.demo@example.test',20,1,'Demo address','09000000000','Other');
-- Local-only demo accounts. The original users had no verified role/student mapping; not imported.
INSERT INTO staff_accounts(id,name,username,password_hash,role) VALUES
(1,'System Administrator','admin','$2y$12$hXs./BcDhpjZ8hHLrCCd6eQ5U9HwU/BtXdn9/f5ZWGGHuxzlqNG.i','admin'),
(2,'Demo Teacher','teacher','$2y$12$3DHgHUqv9D4aGlwDgR0Yje8s2P5YAOD6SJpWGJniiS34JlWFWV2dG','teacher');
INSERT INTO student_accounts(id,student_id,username,password_hash) VALUES (1,4,'student','$2y$12$tR7wqX2p4b.MExDGsW4A6eswiSPVQ4dZaRfNGSeepfTnHMi6uG4ee');
-- Original ADV1021 and teacher display text are retained, but teacher identity is unverified.
-- Original grades use ADV102 instead; a separate placeholder class preserves the distinction.
INSERT INTO classes(id,class_name,description,teacher_id,schedule,legacy_teacher) VALUES
(1,'ADV1021','Structure102',NULL,'Wednesday | 00:40 - 01:12','Faith'),
(2,'ADV102','Legacy grade subject — verify with registrar',NULL,'Not recorded',NULL),
(3,'DEMO101','Demo academic class',2,'Monday | 09:00 - 10:00',NULL);
INSERT INTO enrollments(id,student_id,class_id) VALUES (1,1,2),(2,3,2),(3,4,3);
INSERT INTO grades(id,enrollment_id,score,recorded_by) VALUES (1,1,98,NULL),(2,2,1,NULL),(3,3,90,2);
COMMIT;
-- Apply AFTER upgrade_v2.sql to the existing selected database. Back up first.
-- MySQL/MariaDB DDL auto commits. Re-running is safe; existing grades are retained.
SET @ddl=IF(EXISTS(SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='students' AND COLUMN_NAME='year_level'),'SELECT 1','ALTER TABLE students ADD year_level TINYINT UNSIGNED NULL CHECK(year_level BETWEEN 1 AND 4)');
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;
CREATE TABLE IF NOT EXISTS curriculum_subjects (
 id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
 course_id INT UNSIGNED NOT NULL, class_id INT UNSIGNED NOT NULL,
 year_level TINYINT UNSIGNED NOT NULL CHECK(year_level BETWEEN 1 AND 4),
 prerequisite_class_id INT UNSIGNED NULL,
 UNIQUE KEY uq_curriculum(course_id,class_id), INDEX idx_curriculum_year(course_id,year_level),
 FOREIGN KEY(course_id) REFERENCES courses(id) ON DELETE RESTRICT,
 FOREIGN KEY(class_id) REFERENCES classes(id) ON DELETE RESTRICT,
 FOREIGN KEY(prerequisite_class_id) REFERENCES classes(id) ON DELETE RESTRICT
) ENGINE=InnoDB;
CREATE TABLE IF NOT EXISTS grade_periods (
 id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY, enrollment_id INT UNSIGNED NOT NULL,
 period ENUM('prelim','midterm','finals') NOT NULL,
 exam_score DECIMAL(5,2) NOT NULL CHECK(exam_score BETWEEN 0 AND 100),
 quiz_score DECIMAL(5,2) NOT NULL CHECK(quiz_score BETWEEN 0 AND 100),
 project_score DECIMAL(5,2) NOT NULL CHECK(project_score BETWEEN 0 AND 100),
 attendance_score DECIMAL(5,2) NOT NULL CHECK(attendance_score BETWEEN 0 AND 100),
 participation_score DECIMAL(5,2) NOT NULL CHECK(participation_score BETWEEN 0 AND 100),
 score DECIMAL(5,2) NOT NULL CHECK(score BETWEEN 0 AND 100), recorded_by INT UNSIGNED NOT NULL,
 updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
 UNIQUE KEY uq_period(enrollment_id,period), FOREIGN KEY(enrollment_id) REFERENCES enrollments(id) ON DELETE RESTRICT,
 FOREIGN KEY(recorded_by) REFERENCES staff_accounts(id) ON DELETE RESTRICT
) ENGINE=InnoDB;
-- A live, read-only summary; legacy scores remain untouched in grades.
CREATE OR REPLACE VIEW grade_summary AS
SELECT e.id AS enrollment_id, MAX(CASE WHEN p.period='prelim' THEN p.score END) AS prelim,
 MAX(CASE WHEN p.period='midterm' THEN p.score END) AS midterm,
 MAX(CASE WHEN p.period='finals' THEN p.score END) AS finals,
 COUNT(p.id) AS period_count,
 CASE WHEN COUNT(p.id)=3 THEN ROUND(AVG(p.score),2) WHEN COUNT(p.id)=0 THEN g.score ELSE NULL END AS overall,
 g.score AS legacy_score, g.id AS legacy_id
FROM enrollments e LEFT JOIN grade_periods p ON p.enrollment_id=e.id LEFT JOIN grades g ON g.enrollment_id=e.id
GROUP BY e.id,g.id,g.score;

-- V4: apply to selected V3 database after backup. No existing grades are changed.
-- Unknown legacy terms/units are deliberately not fabricated. DDL commits independently.
CREATE TABLE IF NOT EXISTS academic_terms (
 id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
 academic_year VARCHAR(12) NOT NULL,
 semester ENUM('first','second','summer','unspecified') NOT NULL,
 UNIQUE KEY uq_term(academic_year,semester)
) ENGINE=InnoDB;
INSERT INTO academic_terms(academic_year,semester) SELECT 'Unassigned','unspecified' WHERE NOT EXISTS(SELECT 1 FROM academic_terms WHERE semester='unspecified');
SET @legacy_term=(SELECT id FROM academic_terms WHERE semester='unspecified' LIMIT 1);
SET @ddl=IF(NOT EXISTS(SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='classes' AND COLUMN_NAME='term_id'),CONCAT('ALTER TABLE classes ADD term_id INT UNSIGNED NOT NULL DEFAULT ',@legacy_term),'SELECT 1');
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;
SET @ddl=IF(NOT EXISTS(SELECT 1 FROM information_schema.TABLE_CONSTRAINTS WHERE CONSTRAINT_SCHEMA=DATABASE() AND TABLE_NAME='classes' AND CONSTRAINT_NAME='fk_class_term'),'ALTER TABLE classes ADD CONSTRAINT fk_class_term FOREIGN KEY(term_id) REFERENCES academic_terms(id) ON DELETE RESTRICT','SELECT 1');
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;
SET @ddl=IF(NOT EXISTS(SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='classes' AND COLUMN_NAME='units'),'ALTER TABLE classes ADD units DECIMAL(4,1) NULL CHECK(units > 0 AND units <= 12)','SELECT 1');
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;
SET @ddl=IF(NOT EXISTS(SELECT 1 FROM information_schema.STATISTICS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='classes' AND INDEX_NAME='uq_class_term'),'ALTER TABLE classes ADD UNIQUE KEY uq_class_term(class_name,term_id)','SELECT 1');
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;
SET @ddl=IF(EXISTS(SELECT 1 FROM information_schema.STATISTICS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='classes' AND INDEX_NAME='class_name'),'ALTER TABLE classes DROP INDEX class_name','SELECT 1');
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;
SET @ddl=IF(NOT EXISTS(SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='grade_periods' AND COLUMN_NAME='locked_at'),'ALTER TABLE grade_periods ADD locked_at DATETIME NULL, ADD locked_by INT UNSIGNED NULL, ADD CONSTRAINT fk_grade_lock_user FOREIGN KEY(locked_by) REFERENCES staff_accounts(id) ON DELETE RESTRICT','SELECT 1');
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;
CREATE TABLE IF NOT EXISTS grade_assessments (
 id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
 grade_period_id INT UNSIGNED NOT NULL,
 category ENUM('exam','quiz') NOT NULL,
 title VARCHAR(100) NOT NULL,
 earned DECIMAL(7,2) NOT NULL,
 maximum DECIMAL(7,2) NOT NULL,
 CHECK(maximum > 0 AND earned >= 0 AND earned <= maximum),
 FOREIGN KEY(grade_period_id) REFERENCES grade_periods(id) ON DELETE CASCADE,
 INDEX idx_assessment_period(grade_period_id,category)
) ENGINE=InnoDB;
CREATE OR REPLACE VIEW grade_summary AS
SELECT e.id AS enrollment_id, MAX(CASE WHEN p.period='prelim' THEN p.score END) AS prelim,
 MAX(CASE WHEN p.period='midterm' THEN p.score END) AS midterm,
 MAX(CASE WHEN p.period='finals' THEN p.score END) AS finals,
 COUNT(p.id) AS period_count, COUNT(p.locked_at) AS locked_count,
 CASE WHEN COUNT(p.id)=3 THEN ROUND(AVG(p.score),2) WHEN COUNT(p.id)=0 THEN g.score ELSE NULL END AS overall,
 g.score AS legacy_score, g.id AS legacy_id
FROM enrollments e LEFT JOIN grade_periods p ON p.enrollment_id=e.id LEFT JOIN grades g ON g.enrollment_id=e.id
GROUP BY e.id,g.id,g.score;

-- ============================================================
-- STEP 2: HCDC_WS101_sample_data.sql
-- ============================================================
-- HCDC-inspired DEMONSTRATION DATA for Student Manager WS101
-- Import only AFTER the original student_management_ws101.sql schema.
-- Sources: https://studentportal.hcdc.edu.ph/courses
-- BSIT and BSBA Financial Management prospectuses on the HCDC student portal.
-- Program names and selected subject codes/titles are reference data.
-- All names, contact data, schedules, enrollments and grades below are fictional.
-- Existing rows are not overwritten or deleted. Re-running skips existing keys.
-- Local demo only. Change or disable the seeded accounts before public use.
-- Teacher accounts: demo_hcdc_teacher01 through demo_hcdc_teacher04
-- Teacher demo password: HcdcTeacherDemo!2026
-- Student accounts: demo_hcdc_student01 through demo_hcdc_student16
-- Student demo password: HcdcStudentDemo!2026
START TRANSACTION;

-- 1. Academic programs (existing BSIT/BSHM are retained).
INSERT INTO courses (course_name, description) SELECT 'BSIT', 'Bachelor of Science in Information Technology' WHERE NOT EXISTS (SELECT 1 FROM courses WHERE course_name = 'BSIT');
INSERT INTO courses (course_name, description) SELECT 'BSHM', 'Bachelor of Science in Hospitality Management' WHERE NOT EXISTS (SELECT 1 FROM courses WHERE course_name = 'BSHM');
INSERT INTO courses (course_name, description) SELECT 'BSCS', 'Bachelor of Science in Computer Science' WHERE NOT EXISTS (SELECT 1 FROM courses WHERE course_name = 'BSCS');
INSERT INTO courses (course_name, description) SELECT 'BSCpE', 'Bachelor of Science in Computer Engineering' WHERE NOT EXISTS (SELECT 1 FROM courses WHERE course_name = 'BSCpE');
INSERT INTO courses (course_name, description) SELECT 'BSECE', 'Bachelor of Science in Electronics Engineering' WHERE NOT EXISTS (SELECT 1 FROM courses WHERE course_name = 'BSECE');
INSERT INTO courses (course_name, description) SELECT 'BLIS', 'Bachelor of Library and Information Science' WHERE NOT EXISTS (SELECT 1 FROM courses WHERE course_name = 'BLIS');
INSERT INTO courses (course_name, description) SELECT 'BSCrim', 'Bachelor of Science in Criminology' WHERE NOT EXISTS (SELECT 1 FROM courses WHERE course_name = 'BSCrim');
INSERT INTO courses (course_name, description) SELECT 'BSTM', 'Bachelor of Science in Tourism Management' WHERE NOT EXISTS (SELECT 1 FROM courses WHERE course_name = 'BSTM');
INSERT INTO courses (course_name, description) SELECT 'BSA', 'Bachelor of Science in Accountancy' WHERE NOT EXISTS (SELECT 1 FROM courses WHERE course_name = 'BSA');
INSERT INTO courses (course_name, description) SELECT 'BSBA-FM', 'Bachelor of Science in Business Administration major in Financial Management' WHERE NOT EXISTS (SELECT 1 FROM courses WHERE course_name = 'BSBA-FM');
INSERT INTO courses (course_name, description) SELECT 'BSBA-HRM', 'Bachelor of Science in Business Administration major in Human Resource Management' WHERE NOT EXISTS (SELECT 1 FROM courses WHERE course_name = 'BSBA-HRM');
INSERT INTO courses (course_name, description) SELECT 'BSBA-MM', 'Bachelor of Science in Business Administration major in Marketing Management' WHERE NOT EXISTS (SELECT 1 FROM courses WHERE course_name = 'BSBA-MM');
INSERT INTO courses (course_name, description) SELECT 'BSCA', 'Bachelor of Science in Customs Administration' WHERE NOT EXISTS (SELECT 1 FROM courses WHERE course_name = 'BSCA');
INSERT INTO courses (course_name, description) SELECT 'BSMA', 'Bachelor of Science in Management Accounting' WHERE NOT EXISTS (SELECT 1 FROM courses WHERE course_name = 'BSMA');
INSERT INTO courses (course_name, description) SELECT 'BSREM', 'Bachelor of Science in Real Estate Management' WHERE NOT EXISTS (SELECT 1 FROM courses WHERE course_name = 'BSREM');
INSERT INTO courses (course_name, description) SELECT 'BSPsych', 'Bachelor of Science in Psychology' WHERE NOT EXISTS (SELECT 1 FROM courses WHERE course_name = 'BSPsych');
INSERT INTO courses (course_name, description) SELECT 'BSSW', 'Bachelor of Science in Social Work' WHERE NOT EXISTS (SELECT 1 FROM courses WHERE course_name = 'BSSW');
INSERT INTO courses (course_name, description) SELECT 'BSMT', 'Bachelor of Science in Marine Transportation' WHERE NOT EXISTS (SELECT 1 FROM courses WHERE course_name = 'BSMT');
INSERT INTO courses (course_name, description) SELECT 'BA-PolSci', 'Bachelor of Arts in Political Science' WHERE NOT EXISTS (SELECT 1 FROM courses WHERE course_name = 'BA-PolSci');
INSERT INTO courses (course_name, description) SELECT 'BA-Econ', 'Bachelor of Arts in Economics' WHERE NOT EXISTS (SELECT 1 FROM courses WHERE course_name = 'BA-Econ');
INSERT INTO courses (course_name, description) SELECT 'BA-ELS', 'Bachelor of Arts in English Language Studies' WHERE NOT EXISTS (SELECT 1 FROM courses WHERE course_name = 'BA-ELS');
INSERT INTO courses (course_name, description) SELECT 'BEEd', 'Bachelor of Elementary Education' WHERE NOT EXISTS (SELECT 1 FROM courses WHERE course_name = 'BEEd');
INSERT INTO courses (course_name, description) SELECT 'BECEd', 'Bachelor of Early Childhood Education' WHERE NOT EXISTS (SELECT 1 FROM courses WHERE course_name = 'BECEd');
INSERT INTO courses (course_name, description) SELECT 'BPEd', 'Bachelor of Physical Education' WHERE NOT EXISTS (SELECT 1 FROM courses WHERE course_name = 'BPEd');
INSERT INTO courses (course_name, description) SELECT 'BSEd-English', 'Bachelor of Secondary Education major in English' WHERE NOT EXISTS (SELECT 1 FROM courses WHERE course_name = 'BSEd-English');
INSERT INTO courses (course_name, description) SELECT 'BSEd-Filipino', 'Bachelor of Secondary Education major in Filipino' WHERE NOT EXISTS (SELECT 1 FROM courses WHERE course_name = 'BSEd-Filipino');

-- 2. Fictional teacher accounts.
INSERT INTO staff_accounts (name, username, password_hash, role, active) SELECT 'Alex Santos (Demo)', 'demo_hcdc_teacher01', '$2y$12$oqQ6HnuhmSkHCt7XJvhs5eU/0nK91yMBoSAAzyP38H8LOI0s.YdoK', 'teacher', 1 WHERE NOT EXISTS (SELECT 1 FROM staff_accounts WHERE username = 'demo_hcdc_teacher01');
INSERT INTO staff_accounts (name, username, password_hash, role, active) SELECT 'Jamie Reyes (Demo)', 'demo_hcdc_teacher02', '$2y$12$waly2Gz7ZV1yhEQiioFyjO29vLog1fkjkj.pTGeGYr0Qo7uhxn.Mi', 'teacher', 1 WHERE NOT EXISTS (SELECT 1 FROM staff_accounts WHERE username = 'demo_hcdc_teacher02');
INSERT INTO staff_accounts (name, username, password_hash, role, active) SELECT 'Morgan Cruz (Demo)', 'demo_hcdc_teacher03', '$2y$12$gJ9GCnb.p0cz1oomi8vLl.uIHyopSuPVmLy/90FK29tMa5/jahJce', 'teacher', 1 WHERE NOT EXISTS (SELECT 1 FROM staff_accounts WHERE username = 'demo_hcdc_teacher03');
INSERT INTO staff_accounts (name, username, password_hash, role, active) SELECT 'Taylor Garcia (Demo)', 'demo_hcdc_teacher04', '$2y$12$G1VKgspq3f2r/XaYY6w.m.RbBjvvMcdocBLujm3AL1wvgw1wOLDaW', 'teacher', 1 WHERE NOT EXISTS (SELECT 1 FROM staff_accounts WHERE username = 'demo_hcdc_teacher04');

-- 3. Fictional students and matching login accounts.
INSERT INTO students (name, email, age, course_id, address, contact_number, gender) SELECT 'Avery Mendoza (Demo)', 'hcdc.demo.student01@example.test', 18, c.id, 'Demo address, Davao City', '09000000001', 'Other' FROM courses c WHERE c.course_name = 'BSIT' AND NOT EXISTS (SELECT 1 FROM students s WHERE s.email = 'hcdc.demo.student01@example.test');
INSERT INTO student_accounts (student_id, username, password_hash, active) SELECT s.id, 'demo_hcdc_student01', '$2y$12$mecTx2DOxAinJRB.XGu18eVpm6xS5eiNIo0A8MM.E6a5LVi0n8gtS', 1 FROM students s WHERE s.email = 'hcdc.demo.student01@example.test' AND NOT EXISTS (SELECT 1 FROM student_accounts a WHERE a.student_id = s.id OR a.username = 'demo_hcdc_student01');
INSERT INTO students (name, email, age, course_id, address, contact_number, gender) SELECT 'Bianca Flores (Demo)', 'hcdc.demo.student02@example.test', 19, c.id, 'Demo address, Davao City', '09000000002', 'Female' FROM courses c WHERE c.course_name = 'BSIT' AND NOT EXISTS (SELECT 1 FROM students s WHERE s.email = 'hcdc.demo.student02@example.test');
INSERT INTO student_accounts (student_id, username, password_hash, active) SELECT s.id, 'demo_hcdc_student02', '$2y$12$ByZ2S4Aku8p/cbiHaCkgcur6A15JEK.IWCWGnuYmyn44Gz1qEuaGG', 1 FROM students s WHERE s.email = 'hcdc.demo.student02@example.test' AND NOT EXISTS (SELECT 1 FROM student_accounts a WHERE a.student_id = s.id OR a.username = 'demo_hcdc_student02');
INSERT INTO students (name, email, age, course_id, address, contact_number, gender) SELECT 'Cameron Lim (Demo)', 'hcdc.demo.student03@example.test', 20, c.id, 'Demo address, Davao City', '09000000003', 'Male' FROM courses c WHERE c.course_name = 'BSIT' AND NOT EXISTS (SELECT 1 FROM students s WHERE s.email = 'hcdc.demo.student03@example.test');
INSERT INTO student_accounts (student_id, username, password_hash, active) SELECT s.id, 'demo_hcdc_student03', '$2y$12$F1HML6ZAZ7gjX5GqZGJr.OmZgcRzCWYNRVq.xuXNDYXV59f6iF20.', 1 FROM students s WHERE s.email = 'hcdc.demo.student03@example.test' AND NOT EXISTS (SELECT 1 FROM student_accounts a WHERE a.student_id = s.id OR a.username = 'demo_hcdc_student03');
INSERT INTO students (name, email, age, course_id, address, contact_number, gender) SELECT 'Dani Bautista (Demo)', 'hcdc.demo.student04@example.test', 21, c.id, 'Demo address, Davao City', '09000000004', 'Female' FROM courses c WHERE c.course_name = 'BSIT' AND NOT EXISTS (SELECT 1 FROM students s WHERE s.email = 'hcdc.demo.student04@example.test');
INSERT INTO student_accounts (student_id, username, password_hash, active) SELECT s.id, 'demo_hcdc_student04', '$2y$12$BXbc1uamfFNQCGM8O/Gkf.fMlufh5GNrhZL6rc57HJ9Rk9J7RGtmW', 1 FROM students s WHERE s.email = 'hcdc.demo.student04@example.test' AND NOT EXISTS (SELECT 1 FROM student_accounts a WHERE a.student_id = s.id OR a.username = 'demo_hcdc_student04');
INSERT INTO students (name, email, age, course_id, address, contact_number, gender) SELECT 'Eli Navarro (Demo)', 'hcdc.demo.student05@example.test', 22, c.id, 'Demo address, Davao City', '09000000005', 'Other' FROM courses c WHERE c.course_name = 'BSBA-FM' AND NOT EXISTS (SELECT 1 FROM students s WHERE s.email = 'hcdc.demo.student05@example.test');
INSERT INTO student_accounts (student_id, username, password_hash, active) SELECT s.id, 'demo_hcdc_student05', '$2y$12$sj7KWbJGIWRcisTW4FtcDeJNzSeC4gdbgF4pVO87V29stIyqnjXz.', 1 FROM students s WHERE s.email = 'hcdc.demo.student05@example.test' AND NOT EXISTS (SELECT 1 FROM student_accounts a WHERE a.student_id = s.id OR a.username = 'demo_hcdc_student05');
INSERT INTO students (name, email, age, course_id, address, contact_number, gender) SELECT 'Frances Ramos (Demo)', 'hcdc.demo.student06@example.test', 18, c.id, 'Demo address, Davao City', '09000000006', 'Female' FROM courses c WHERE c.course_name = 'BSBA-FM' AND NOT EXISTS (SELECT 1 FROM students s WHERE s.email = 'hcdc.demo.student06@example.test');
INSERT INTO student_accounts (student_id, username, password_hash, active) SELECT s.id, 'demo_hcdc_student06', '$2y$12$nnb9Kw/MnOJ.Spgbivxq7uFbGTGk7opfsUbFtJ/kwI9FBfpeJitUK', 1 FROM students s WHERE s.email = 'hcdc.demo.student06@example.test' AND NOT EXISTS (SELECT 1 FROM student_accounts a WHERE a.student_id = s.id OR a.username = 'demo_hcdc_student06');
INSERT INTO students (name, email, age, course_id, address, contact_number, gender) SELECT 'Gabriel Tan (Demo)', 'hcdc.demo.student07@example.test', 19, c.id, 'Demo address, Davao City', '09000000007', 'Male' FROM courses c WHERE c.course_name = 'BSBA-FM' AND NOT EXISTS (SELECT 1 FROM students s WHERE s.email = 'hcdc.demo.student07@example.test');
INSERT INTO student_accounts (student_id, username, password_hash, active) SELECT s.id, 'demo_hcdc_student07', '$2y$12$lKElGNLMT59/VE9lkdLL6.UkYXeIPj7iubaRbIIXQcx2gKL6EZE9a', 1 FROM students s WHERE s.email = 'hcdc.demo.student07@example.test' AND NOT EXISTS (SELECT 1 FROM student_accounts a WHERE a.student_id = s.id OR a.username = 'demo_hcdc_student07');
INSERT INTO students (name, email, age, course_id, address, contact_number, gender) SELECT 'Harper Aquino (Demo)', 'hcdc.demo.student08@example.test', 20, c.id, 'Demo address, Davao City', '09000000008', 'Female' FROM courses c WHERE c.course_name = 'BSBA-FM' AND NOT EXISTS (SELECT 1 FROM students s WHERE s.email = 'hcdc.demo.student08@example.test');
INSERT INTO student_accounts (student_id, username, password_hash, active) SELECT s.id, 'demo_hcdc_student08', '$2y$12$WBITP6QylnW4XF4PvT.uo.6DNo6mkt8S8uStBStEaGPxUhsuiNane', 1 FROM students s WHERE s.email = 'hcdc.demo.student08@example.test' AND NOT EXISTS (SELECT 1 FROM student_accounts a WHERE a.student_id = s.id OR a.username = 'demo_hcdc_student08');
INSERT INTO students (name, email, age, course_id, address, contact_number, gender) SELECT 'Isabel Castillo (Demo)', 'hcdc.demo.student09@example.test', 21, c.id, 'Demo address, Davao City', '09000000009', 'Other' FROM courses c WHERE c.course_name = 'BSHM' AND NOT EXISTS (SELECT 1 FROM students s WHERE s.email = 'hcdc.demo.student09@example.test');
INSERT INTO student_accounts (student_id, username, password_hash, active) SELECT s.id, 'demo_hcdc_student09', '$2y$12$lF0PYhUv2Ku6acGLP9chw.XSueet8O4IBWa9w5AfEa3zoHnHQaVa6', 1 FROM students s WHERE s.email = 'hcdc.demo.student09@example.test' AND NOT EXISTS (SELECT 1 FROM student_accounts a WHERE a.student_id = s.id OR a.username = 'demo_hcdc_student09');
INSERT INTO students (name, email, age, course_id, address, contact_number, gender) SELECT 'Jules Rivera (Demo)', 'hcdc.demo.student10@example.test', 22, c.id, 'Demo address, Davao City', '09000000010', 'Female' FROM courses c WHERE c.course_name = 'BSHM' AND NOT EXISTS (SELECT 1 FROM students s WHERE s.email = 'hcdc.demo.student10@example.test');
INSERT INTO student_accounts (student_id, username, password_hash, active) SELECT s.id, 'demo_hcdc_student10', '$2y$12$ApFMzpIw5JWDcIUqW0OgTOnH8YcqWBo23gxx3akFA9Tf8bBz.ZsGu', 1 FROM students s WHERE s.email = 'hcdc.demo.student10@example.test' AND NOT EXISTS (SELECT 1 FROM student_accounts a WHERE a.student_id = s.id OR a.username = 'demo_hcdc_student10');
INSERT INTO students (name, email, age, course_id, address, contact_number, gender) SELECT 'Kai Villanueva (Demo)', 'hcdc.demo.student11@example.test', 18, c.id, 'Demo address, Davao City', '09000000011', 'Male' FROM courses c WHERE c.course_name = 'BSHM' AND NOT EXISTS (SELECT 1 FROM students s WHERE s.email = 'hcdc.demo.student11@example.test');
INSERT INTO student_accounts (student_id, username, password_hash, active) SELECT s.id, 'demo_hcdc_student11', '$2y$12$2cuobjypWmlW5GhUhxvlEuSiFgPrhzid0zDRcpMY/hCzn0hJdzjwO', 1 FROM students s WHERE s.email = 'hcdc.demo.student11@example.test' AND NOT EXISTS (SELECT 1 FROM student_accounts a WHERE a.student_id = s.id OR a.username = 'demo_hcdc_student11');
INSERT INTO students (name, email, age, course_id, address, contact_number, gender) SELECT 'Leah Morales (Demo)', 'hcdc.demo.student12@example.test', 19, c.id, 'Demo address, Davao City', '09000000012', 'Female' FROM courses c WHERE c.course_name = 'BSHM' AND NOT EXISTS (SELECT 1 FROM students s WHERE s.email = 'hcdc.demo.student12@example.test');
INSERT INTO student_accounts (student_id, username, password_hash, active) SELECT s.id, 'demo_hcdc_student12', '$2y$12$cUVkGCwC/249A/utF8yXROJ.VUuifs1Eqi0dDtwye6YqubipcD3qS', 1 FROM students s WHERE s.email = 'hcdc.demo.student12@example.test' AND NOT EXISTS (SELECT 1 FROM student_accounts a WHERE a.student_id = s.id OR a.username = 'demo_hcdc_student12');
INSERT INTO students (name, email, age, course_id, address, contact_number, gender) SELECT 'Mika Torres (Demo)', 'hcdc.demo.student13@example.test', 20, c.id, 'Demo address, Davao City', '09000000013', 'Other' FROM courses c WHERE c.course_name = 'BSTM' AND NOT EXISTS (SELECT 1 FROM students s WHERE s.email = 'hcdc.demo.student13@example.test');
INSERT INTO student_accounts (student_id, username, password_hash, active) SELECT s.id, 'demo_hcdc_student13', '$2y$12$Y6pVNBMWO9bDb.NdbvQX5.DSrDA63.R189KwZTiEIainpTNnqYAzW', 1 FROM students s WHERE s.email = 'hcdc.demo.student13@example.test' AND NOT EXISTS (SELECT 1 FROM student_accounts a WHERE a.student_id = s.id OR a.username = 'demo_hcdc_student13');
INSERT INTO students (name, email, age, course_id, address, contact_number, gender) SELECT 'Noel Santiago (Demo)', 'hcdc.demo.student14@example.test', 21, c.id, 'Demo address, Davao City', '09000000014', 'Female' FROM courses c WHERE c.course_name = 'BSCS' AND NOT EXISTS (SELECT 1 FROM students s WHERE s.email = 'hcdc.demo.student14@example.test');
INSERT INTO student_accounts (student_id, username, password_hash, active) SELECT s.id, 'demo_hcdc_student14', '$2y$12$AQ.MbVulPstiarm9nLXbzu9QKGpkkime6kOrbDqzR9PBGnIwVt5i2', 1 FROM students s WHERE s.email = 'hcdc.demo.student14@example.test' AND NOT EXISTS (SELECT 1 FROM student_accounts a WHERE a.student_id = s.id OR a.username = 'demo_hcdc_student14');
INSERT INTO students (name, email, age, course_id, address, contact_number, gender) SELECT 'Pia Valdez (Demo)', 'hcdc.demo.student15@example.test', 22, c.id, 'Demo address, Davao City', '09000000015', 'Male' FROM courses c WHERE c.course_name = 'BSCrim' AND NOT EXISTS (SELECT 1 FROM students s WHERE s.email = 'hcdc.demo.student15@example.test');
INSERT INTO student_accounts (student_id, username, password_hash, active) SELECT s.id, 'demo_hcdc_student15', '$2y$12$suBkGB9gBpDeFulvsnWb8eapColHB/S7UnQiIDqjOAKdC2NEyXVXC', 1 FROM students s WHERE s.email = 'hcdc.demo.student15@example.test' AND NOT EXISTS (SELECT 1 FROM student_accounts a WHERE a.student_id = s.id OR a.username = 'demo_hcdc_student15');
INSERT INTO students (name, email, age, course_id, address, contact_number, gender) SELECT 'Quinn Soriano (Demo)', 'hcdc.demo.student16@example.test', 18, c.id, 'Demo address, Davao City', '09000000016', 'Female' FROM courses c WHERE c.course_name = 'BSPsych' AND NOT EXISTS (SELECT 1 FROM students s WHERE s.email = 'hcdc.demo.student16@example.test');
INSERT INTO student_accounts (student_id, username, password_hash, active) SELECT s.id, 'demo_hcdc_student16', '$2y$12$vEGYprU05eS3WlE2YiGtsOE/yUgjWLBJMnJe6uGn6N0sCMlbFJrhO', 1 FROM students s WHERE s.email = 'hcdc.demo.student16@example.test' AND NOT EXISTS (SELECT 1 FROM student_accounts a WHERE a.student_id = s.id OR a.username = 'demo_hcdc_student16');

-- 4. Demonstration class sections using selected official subject codes.
INSERT INTO classes (class_name, description, teacher_id, schedule) SELECT 'CC 101 - DEMO A', 'Introduction to Computing', t.id, 'Monday | 08:00 - 09:30' FROM staff_accounts t WHERE t.username = 'demo_hcdc_teacher01' AND t.role = 'teacher' AND NOT EXISTS (SELECT 1 FROM classes c WHERE c.class_name = 'CC 101 - DEMO A');
INSERT INTO classes (class_name, description, teacher_id, schedule) SELECT 'CC 102 - DEMO A', 'Computer Programming 1', t.id, 'Wednesday | 08:00 - 09:30' FROM staff_accounts t WHERE t.username = 'demo_hcdc_teacher01' AND t.role = 'teacher' AND NOT EXISTS (SELECT 1 FROM classes c WHERE c.class_name = 'CC 102 - DEMO A');
INSERT INTO classes (class_name, description, teacher_id, schedule) SELECT 'CC 103 - DEMO A', 'Computer Programming 2', t.id, 'Friday | 08:00 - 09:30' FROM staff_accounts t WHERE t.username = 'demo_hcdc_teacher01' AND t.role = 'teacher' AND NOT EXISTS (SELECT 1 FROM classes c WHERE c.class_name = 'CC 103 - DEMO A');
INSERT INTO classes (class_name, description, teacher_id, schedule) SELECT 'HCI 101 - DEMO A', 'Introduction to Human Computer Interaction', t.id, 'Tuesday | 10:00 - 11:30' FROM staff_accounts t WHERE t.username = 'demo_hcdc_teacher01' AND t.role = 'teacher' AND NOT EXISTS (SELECT 1 FROM classes c WHERE c.class_name = 'HCI 101 - DEMO A');
INSERT INTO classes (class_name, description, teacher_id, schedule) SELECT 'Acctg 101 - DEMO A', 'Financial Accounting and Reporting', t.id, 'Monday | 10:00 - 11:30' FROM staff_accounts t WHERE t.username = 'demo_hcdc_teacher02' AND t.role = 'teacher' AND NOT EXISTS (SELECT 1 FROM classes c WHERE c.class_name = 'Acctg 101 - DEMO A');
INSERT INTO classes (class_name, description, teacher_id, schedule) SELECT 'AFM 101 - DEMO A', 'Advanced Finance', t.id, 'Tuesday | 13:00 - 14:30' FROM staff_accounts t WHERE t.username = 'demo_hcdc_teacher02' AND t.role = 'teacher' AND NOT EXISTS (SELECT 1 FROM classes c WHERE c.class_name = 'AFM 101 - DEMO A');
INSERT INTO classes (class_name, description, teacher_id, schedule) SELECT 'BACC 1 - DEMO A', 'Basic Microeconomics', t.id, 'Thursday | 10:00 - 11:30' FROM staff_accounts t WHERE t.username = 'demo_hcdc_teacher02' AND t.role = 'teacher' AND NOT EXISTS (SELECT 1 FROM classes c WHERE c.class_name = 'BACC 1 - DEMO A');
INSERT INTO classes (class_name, description, teacher_id, schedule) SELECT 'Comm 101 - DEMO A', 'Purposive Communication', t.id, 'Monday | 13:00 - 14:30' FROM staff_accounts t WHERE t.username = 'demo_hcdc_teacher03' AND t.role = 'teacher' AND NOT EXISTS (SELECT 1 FROM classes c WHERE c.class_name = 'Comm 101 - DEMO A');
INSERT INTO classes (class_name, description, teacher_id, schedule) SELECT 'Ethics 101 - DEMO A', 'Ethics', t.id, 'Wednesday | 13:00 - 14:30' FROM staff_accounts t WHERE t.username = 'demo_hcdc_teacher03' AND t.role = 'teacher' AND NOT EXISTS (SELECT 1 FROM classes c WHERE c.class_name = 'Ethics 101 - DEMO A');
INSERT INTO classes (class_name, description, teacher_id, schedule) SELECT 'Hist 101 - DEMO A', 'Readings in Philippine History', t.id, 'Friday | 13:00 - 14:30' FROM staff_accounts t WHERE t.username = 'demo_hcdc_teacher03' AND t.role = 'teacher' AND NOT EXISTS (SELECT 1 FROM classes c WHERE c.class_name = 'Hist 101 - DEMO A');
INSERT INTO classes (class_name, description, teacher_id, schedule) SELECT 'Math 101 - DEMO A', 'Mathematics in the Modern World', t.id, 'Tuesday | 08:00 - 09:30' FROM staff_accounts t WHERE t.username = 'demo_hcdc_teacher04' AND t.role = 'teacher' AND NOT EXISTS (SELECT 1 FROM classes c WHERE c.class_name = 'Math 101 - DEMO A');
INSERT INTO classes (class_name, description, teacher_id, schedule) SELECT 'Hum 101 - DEMO A', 'Art Appreciation', t.id, 'Thursday | 13:00 - 14:30' FROM staff_accounts t WHERE t.username = 'demo_hcdc_teacher04' AND t.role = 'teacher' AND NOT EXISTS (SELECT 1 FROM classes c WHERE c.class_name = 'Hum 101 - DEMO A');

-- 5. Enroll each sample student in three classes.
-- 6. Add sample grades (8 enrollments intentionally left ungraded).
INSERT INTO enrollments (student_id, class_id) SELECT s.id, c.id FROM students s CROSS JOIN classes c WHERE s.email = 'hcdc.demo.student01@example.test' AND c.class_name = 'CC 101 - DEMO A' AND NOT EXISTS (SELECT 1 FROM enrollments e WHERE e.student_id = s.id AND e.class_id = c.id);
INSERT INTO grades (enrollment_id, score, recorded_by) SELECT e.id, 74.50, t.id FROM enrollments e JOIN students s ON s.id=e.student_id JOIN classes c ON c.id=e.class_id JOIN staff_accounts t ON t.id=c.teacher_id WHERE s.email = 'hcdc.demo.student01@example.test' AND c.class_name = 'CC 101 - DEMO A' AND t.username = 'demo_hcdc_teacher01' AND t.role='teacher' AND NOT EXISTS (SELECT 1 FROM grades g WHERE g.enrollment_id=e.id);
INSERT INTO enrollments (student_id, class_id) SELECT s.id, c.id FROM students s CROSS JOIN classes c WHERE s.email = 'hcdc.demo.student01@example.test' AND c.class_name = 'CC 102 - DEMO A' AND NOT EXISTS (SELECT 1 FROM enrollments e WHERE e.student_id = s.id AND e.class_id = c.id);
INSERT INTO grades (enrollment_id, score, recorded_by) SELECT e.id, 83.50, t.id FROM enrollments e JOIN students s ON s.id=e.student_id JOIN classes c ON c.id=e.class_id JOIN staff_accounts t ON t.id=c.teacher_id WHERE s.email = 'hcdc.demo.student01@example.test' AND c.class_name = 'CC 102 - DEMO A' AND t.username = 'demo_hcdc_teacher01' AND t.role='teacher' AND NOT EXISTS (SELECT 1 FROM grades g WHERE g.enrollment_id=e.id);
INSERT INTO enrollments (student_id, class_id) SELECT s.id, c.id FROM students s CROSS JOIN classes c WHERE s.email = 'hcdc.demo.student01@example.test' AND c.class_name = 'Comm 101 - DEMO A' AND NOT EXISTS (SELECT 1 FROM enrollments e WHERE e.student_id = s.id AND e.class_id = c.id);
INSERT INTO grades (enrollment_id, score, recorded_by) SELECT e.id, 92.50, t.id FROM enrollments e JOIN students s ON s.id=e.student_id JOIN classes c ON c.id=e.class_id JOIN staff_accounts t ON t.id=c.teacher_id WHERE s.email = 'hcdc.demo.student01@example.test' AND c.class_name = 'Comm 101 - DEMO A' AND t.username = 'demo_hcdc_teacher03' AND t.role='teacher' AND NOT EXISTS (SELECT 1 FROM grades g WHERE g.enrollment_id=e.id);
INSERT INTO enrollments (student_id, class_id) SELECT s.id, c.id FROM students s CROSS JOIN classes c WHERE s.email = 'hcdc.demo.student02@example.test' AND c.class_name = 'CC 101 - DEMO A' AND NOT EXISTS (SELECT 1 FROM enrollments e WHERE e.student_id = s.id AND e.class_id = c.id);
INSERT INTO grades (enrollment_id, score, recorded_by) SELECT e.id, 81.00, t.id FROM enrollments e JOIN students s ON s.id=e.student_id JOIN classes c ON c.id=e.class_id JOIN staff_accounts t ON t.id=c.teacher_id WHERE s.email = 'hcdc.demo.student02@example.test' AND c.class_name = 'CC 101 - DEMO A' AND t.username = 'demo_hcdc_teacher01' AND t.role='teacher' AND NOT EXISTS (SELECT 1 FROM grades g WHERE g.enrollment_id=e.id);
INSERT INTO enrollments (student_id, class_id) SELECT s.id, c.id FROM students s CROSS JOIN classes c WHERE s.email = 'hcdc.demo.student02@example.test' AND c.class_name = 'CC 102 - DEMO A' AND NOT EXISTS (SELECT 1 FROM enrollments e WHERE e.student_id = s.id AND e.class_id = c.id);
INSERT INTO grades (enrollment_id, score, recorded_by) SELECT e.id, 90.00, t.id FROM enrollments e JOIN students s ON s.id=e.student_id JOIN classes c ON c.id=e.class_id JOIN staff_accounts t ON t.id=c.teacher_id WHERE s.email = 'hcdc.demo.student02@example.test' AND c.class_name = 'CC 102 - DEMO A' AND t.username = 'demo_hcdc_teacher01' AND t.role='teacher' AND NOT EXISTS (SELECT 1 FROM grades g WHERE g.enrollment_id=e.id);
INSERT INTO enrollments (student_id, class_id) SELECT s.id, c.id FROM students s CROSS JOIN classes c WHERE s.email = 'hcdc.demo.student02@example.test' AND c.class_name = 'Math 101 - DEMO A' AND NOT EXISTS (SELECT 1 FROM enrollments e WHERE e.student_id = s.id AND e.class_id = c.id);
INSERT INTO enrollments (student_id, class_id) SELECT s.id, c.id FROM students s CROSS JOIN classes c WHERE s.email = 'hcdc.demo.student03@example.test' AND c.class_name = 'CC 103 - DEMO A' AND NOT EXISTS (SELECT 1 FROM enrollments e WHERE e.student_id = s.id AND e.class_id = c.id);
INSERT INTO grades (enrollment_id, score, recorded_by) SELECT e.id, 88.00, t.id FROM enrollments e JOIN students s ON s.id=e.student_id JOIN classes c ON c.id=e.class_id JOIN staff_accounts t ON t.id=c.teacher_id WHERE s.email = 'hcdc.demo.student03@example.test' AND c.class_name = 'CC 103 - DEMO A' AND t.username = 'demo_hcdc_teacher01' AND t.role='teacher' AND NOT EXISTS (SELECT 1 FROM grades g WHERE g.enrollment_id=e.id);
INSERT INTO enrollments (student_id, class_id) SELECT s.id, c.id FROM students s CROSS JOIN classes c WHERE s.email = 'hcdc.demo.student03@example.test' AND c.class_name = 'HCI 101 - DEMO A' AND NOT EXISTS (SELECT 1 FROM enrollments e WHERE e.student_id = s.id AND e.class_id = c.id);
INSERT INTO grades (enrollment_id, score, recorded_by) SELECT e.id, 97.00, t.id FROM enrollments e JOIN students s ON s.id=e.student_id JOIN classes c ON c.id=e.class_id JOIN staff_accounts t ON t.id=c.teacher_id WHERE s.email = 'hcdc.demo.student03@example.test' AND c.class_name = 'HCI 101 - DEMO A' AND t.username = 'demo_hcdc_teacher01' AND t.role='teacher' AND NOT EXISTS (SELECT 1 FROM grades g WHERE g.enrollment_id=e.id);
INSERT INTO enrollments (student_id, class_id) SELECT s.id, c.id FROM students s CROSS JOIN classes c WHERE s.email = 'hcdc.demo.student03@example.test' AND c.class_name = 'Ethics 101 - DEMO A' AND NOT EXISTS (SELECT 1 FROM enrollments e WHERE e.student_id = s.id AND e.class_id = c.id);
INSERT INTO grades (enrollment_id, score, recorded_by) SELECT e.id, 81.00, t.id FROM enrollments e JOIN students s ON s.id=e.student_id JOIN classes c ON c.id=e.class_id JOIN staff_accounts t ON t.id=c.teacher_id WHERE s.email = 'hcdc.demo.student03@example.test' AND c.class_name = 'Ethics 101 - DEMO A' AND t.username = 'demo_hcdc_teacher03' AND t.role='teacher' AND NOT EXISTS (SELECT 1 FROM grades g WHERE g.enrollment_id=e.id);
INSERT INTO enrollments (student_id, class_id) SELECT s.id, c.id FROM students s CROSS JOIN classes c WHERE s.email = 'hcdc.demo.student04@example.test' AND c.class_name = 'CC 103 - DEMO A' AND NOT EXISTS (SELECT 1 FROM enrollments e WHERE e.student_id = s.id AND e.class_id = c.id);
INSERT INTO grades (enrollment_id, score, recorded_by) SELECT e.id, 95.50, t.id FROM enrollments e JOIN students s ON s.id=e.student_id JOIN classes c ON c.id=e.class_id JOIN staff_accounts t ON t.id=c.teacher_id WHERE s.email = 'hcdc.demo.student04@example.test' AND c.class_name = 'CC 103 - DEMO A' AND t.username = 'demo_hcdc_teacher01' AND t.role='teacher' AND NOT EXISTS (SELECT 1 FROM grades g WHERE g.enrollment_id=e.id);
INSERT INTO enrollments (student_id, class_id) SELECT s.id, c.id FROM students s CROSS JOIN classes c WHERE s.email = 'hcdc.demo.student04@example.test' AND c.class_name = 'HCI 101 - DEMO A' AND NOT EXISTS (SELECT 1 FROM enrollments e WHERE e.student_id = s.id AND e.class_id = c.id);
INSERT INTO grades (enrollment_id, score, recorded_by) SELECT e.id, 79.50, t.id FROM enrollments e JOIN students s ON s.id=e.student_id JOIN classes c ON c.id=e.class_id JOIN staff_accounts t ON t.id=c.teacher_id WHERE s.email = 'hcdc.demo.student04@example.test' AND c.class_name = 'HCI 101 - DEMO A' AND t.username = 'demo_hcdc_teacher01' AND t.role='teacher' AND NOT EXISTS (SELECT 1 FROM grades g WHERE g.enrollment_id=e.id);
INSERT INTO enrollments (student_id, class_id) SELECT s.id, c.id FROM students s CROSS JOIN classes c WHERE s.email = 'hcdc.demo.student04@example.test' AND c.class_name = 'Hum 101 - DEMO A' AND NOT EXISTS (SELECT 1 FROM enrollments e WHERE e.student_id = s.id AND e.class_id = c.id);
INSERT INTO enrollments (student_id, class_id) SELECT s.id, c.id FROM students s CROSS JOIN classes c WHERE s.email = 'hcdc.demo.student05@example.test' AND c.class_name = 'Acctg 101 - DEMO A' AND NOT EXISTS (SELECT 1 FROM enrollments e WHERE e.student_id = s.id AND e.class_id = c.id);
INSERT INTO grades (enrollment_id, score, recorded_by) SELECT e.id, 77.00, t.id FROM enrollments e JOIN students s ON s.id=e.student_id JOIN classes c ON c.id=e.class_id JOIN staff_accounts t ON t.id=c.teacher_id WHERE s.email = 'hcdc.demo.student05@example.test' AND c.class_name = 'Acctg 101 - DEMO A' AND t.username = 'demo_hcdc_teacher02' AND t.role='teacher' AND NOT EXISTS (SELECT 1 FROM grades g WHERE g.enrollment_id=e.id);
INSERT INTO enrollments (student_id, class_id) SELECT s.id, c.id FROM students s CROSS JOIN classes c WHERE s.email = 'hcdc.demo.student05@example.test' AND c.class_name = 'AFM 101 - DEMO A' AND NOT EXISTS (SELECT 1 FROM enrollments e WHERE e.student_id = s.id AND e.class_id = c.id);
INSERT INTO grades (enrollment_id, score, recorded_by) SELECT e.id, 86.00, t.id FROM enrollments e JOIN students s ON s.id=e.student_id JOIN classes c ON c.id=e.class_id JOIN staff_accounts t ON t.id=c.teacher_id WHERE s.email = 'hcdc.demo.student05@example.test' AND c.class_name = 'AFM 101 - DEMO A' AND t.username = 'demo_hcdc_teacher02' AND t.role='teacher' AND NOT EXISTS (SELECT 1 FROM grades g WHERE g.enrollment_id=e.id);
INSERT INTO enrollments (student_id, class_id) SELECT s.id, c.id FROM students s CROSS JOIN classes c WHERE s.email = 'hcdc.demo.student05@example.test' AND c.class_name = 'Comm 101 - DEMO A' AND NOT EXISTS (SELECT 1 FROM enrollments e WHERE e.student_id = s.id AND e.class_id = c.id);
INSERT INTO grades (enrollment_id, score, recorded_by) SELECT e.id, 95.00, t.id FROM enrollments e JOIN students s ON s.id=e.student_id JOIN classes c ON c.id=e.class_id JOIN staff_accounts t ON t.id=c.teacher_id WHERE s.email = 'hcdc.demo.student05@example.test' AND c.class_name = 'Comm 101 - DEMO A' AND t.username = 'demo_hcdc_teacher03' AND t.role='teacher' AND NOT EXISTS (SELECT 1 FROM grades g WHERE g.enrollment_id=e.id);
INSERT INTO enrollments (student_id, class_id) SELECT s.id, c.id FROM students s CROSS JOIN classes c WHERE s.email = 'hcdc.demo.student06@example.test' AND c.class_name = 'Acctg 101 - DEMO A' AND NOT EXISTS (SELECT 1 FROM enrollments e WHERE e.student_id = s.id AND e.class_id = c.id);
INSERT INTO grades (enrollment_id, score, recorded_by) SELECT e.id, 84.00, t.id FROM enrollments e JOIN students s ON s.id=e.student_id JOIN classes c ON c.id=e.class_id JOIN staff_accounts t ON t.id=c.teacher_id WHERE s.email = 'hcdc.demo.student06@example.test' AND c.class_name = 'Acctg 101 - DEMO A' AND t.username = 'demo_hcdc_teacher02' AND t.role='teacher' AND NOT EXISTS (SELECT 1 FROM grades g WHERE g.enrollment_id=e.id);
INSERT INTO enrollments (student_id, class_id) SELECT s.id, c.id FROM students s CROSS JOIN classes c WHERE s.email = 'hcdc.demo.student06@example.test' AND c.class_name = 'AFM 101 - DEMO A' AND NOT EXISTS (SELECT 1 FROM enrollments e WHERE e.student_id = s.id AND e.class_id = c.id);
INSERT INTO grades (enrollment_id, score, recorded_by) SELECT e.id, 93.00, t.id FROM enrollments e JOIN students s ON s.id=e.student_id JOIN classes c ON c.id=e.class_id JOIN staff_accounts t ON t.id=c.teacher_id WHERE s.email = 'hcdc.demo.student06@example.test' AND c.class_name = 'AFM 101 - DEMO A' AND t.username = 'demo_hcdc_teacher02' AND t.role='teacher' AND NOT EXISTS (SELECT 1 FROM grades g WHERE g.enrollment_id=e.id);
INSERT INTO enrollments (student_id, class_id) SELECT s.id, c.id FROM students s CROSS JOIN classes c WHERE s.email = 'hcdc.demo.student06@example.test' AND c.class_name = 'Math 101 - DEMO A' AND NOT EXISTS (SELECT 1 FROM enrollments e WHERE e.student_id = s.id AND e.class_id = c.id);
INSERT INTO enrollments (student_id, class_id) SELECT s.id, c.id FROM students s CROSS JOIN classes c WHERE s.email = 'hcdc.demo.student07@example.test' AND c.class_name = 'BACC 1 - DEMO A' AND NOT EXISTS (SELECT 1 FROM enrollments e WHERE e.student_id = s.id AND e.class_id = c.id);
INSERT INTO grades (enrollment_id, score, recorded_by) SELECT e.id, 91.50, t.id FROM enrollments e JOIN students s ON s.id=e.student_id JOIN classes c ON c.id=e.class_id JOIN staff_accounts t ON t.id=c.teacher_id WHERE s.email = 'hcdc.demo.student07@example.test' AND c.class_name = 'BACC 1 - DEMO A' AND t.username = 'demo_hcdc_teacher02' AND t.role='teacher' AND NOT EXISTS (SELECT 1 FROM grades g WHERE g.enrollment_id=e.id);
INSERT INTO enrollments (student_id, class_id) SELECT s.id, c.id FROM students s CROSS JOIN classes c WHERE s.email = 'hcdc.demo.student07@example.test' AND c.class_name = 'Ethics 101 - DEMO A' AND NOT EXISTS (SELECT 1 FROM enrollments e WHERE e.student_id = s.id AND e.class_id = c.id);
INSERT INTO grades (enrollment_id, score, recorded_by) SELECT e.id, 75.50, t.id FROM enrollments e JOIN students s ON s.id=e.student_id JOIN classes c ON c.id=e.class_id JOIN staff_accounts t ON t.id=c.teacher_id WHERE s.email = 'hcdc.demo.student07@example.test' AND c.class_name = 'Ethics 101 - DEMO A' AND t.username = 'demo_hcdc_teacher03' AND t.role='teacher' AND NOT EXISTS (SELECT 1 FROM grades g WHERE g.enrollment_id=e.id);
INSERT INTO enrollments (student_id, class_id) SELECT s.id, c.id FROM students s CROSS JOIN classes c WHERE s.email = 'hcdc.demo.student07@example.test' AND c.class_name = 'Hum 101 - DEMO A' AND NOT EXISTS (SELECT 1 FROM enrollments e WHERE e.student_id = s.id AND e.class_id = c.id);
INSERT INTO grades (enrollment_id, score, recorded_by) SELECT e.id, 84.50, t.id FROM enrollments e JOIN students s ON s.id=e.student_id JOIN classes c ON c.id=e.class_id JOIN staff_accounts t ON t.id=c.teacher_id WHERE s.email = 'hcdc.demo.student07@example.test' AND c.class_name = 'Hum 101 - DEMO A' AND t.username = 'demo_hcdc_teacher04' AND t.role='teacher' AND NOT EXISTS (SELECT 1 FROM grades g WHERE g.enrollment_id=e.id);
INSERT INTO enrollments (student_id, class_id) SELECT s.id, c.id FROM students s CROSS JOIN classes c WHERE s.email = 'hcdc.demo.student08@example.test' AND c.class_name = 'BACC 1 - DEMO A' AND NOT EXISTS (SELECT 1 FROM enrollments e WHERE e.student_id = s.id AND e.class_id = c.id);
INSERT INTO grades (enrollment_id, score, recorded_by) SELECT e.id, 98.00, t.id FROM enrollments e JOIN students s ON s.id=e.student_id JOIN classes c ON c.id=e.class_id JOIN staff_accounts t ON t.id=c.teacher_id WHERE s.email = 'hcdc.demo.student08@example.test' AND c.class_name = 'BACC 1 - DEMO A' AND t.username = 'demo_hcdc_teacher02' AND t.role='teacher' AND NOT EXISTS (SELECT 1 FROM grades g WHERE g.enrollment_id=e.id);
INSERT INTO enrollments (student_id, class_id) SELECT s.id, c.id FROM students s CROSS JOIN classes c WHERE s.email = 'hcdc.demo.student08@example.test' AND c.class_name = 'Hist 101 - DEMO A' AND NOT EXISTS (SELECT 1 FROM enrollments e WHERE e.student_id = s.id AND e.class_id = c.id);
INSERT INTO grades (enrollment_id, score, recorded_by) SELECT e.id, 82.00, t.id FROM enrollments e JOIN students s ON s.id=e.student_id JOIN classes c ON c.id=e.class_id JOIN staff_accounts t ON t.id=c.teacher_id WHERE s.email = 'hcdc.demo.student08@example.test' AND c.class_name = 'Hist 101 - DEMO A' AND t.username = 'demo_hcdc_teacher03' AND t.role='teacher' AND NOT EXISTS (SELECT 1 FROM grades g WHERE g.enrollment_id=e.id);
INSERT INTO enrollments (student_id, class_id) SELECT s.id, c.id FROM students s CROSS JOIN classes c WHERE s.email = 'hcdc.demo.student08@example.test' AND c.class_name = 'Math 101 - DEMO A' AND NOT EXISTS (SELECT 1 FROM enrollments e WHERE e.student_id = s.id AND e.class_id = c.id);
INSERT INTO enrollments (student_id, class_id) SELECT s.id, c.id FROM students s CROSS JOIN classes c WHERE s.email = 'hcdc.demo.student09@example.test' AND c.class_name = 'Comm 101 - DEMO A' AND NOT EXISTS (SELECT 1 FROM enrollments e WHERE e.student_id = s.id AND e.class_id = c.id);
INSERT INTO grades (enrollment_id, score, recorded_by) SELECT e.id, 80.00, t.id FROM enrollments e JOIN students s ON s.id=e.student_id JOIN classes c ON c.id=e.class_id JOIN staff_accounts t ON t.id=c.teacher_id WHERE s.email = 'hcdc.demo.student09@example.test' AND c.class_name = 'Comm 101 - DEMO A' AND t.username = 'demo_hcdc_teacher03' AND t.role='teacher' AND NOT EXISTS (SELECT 1 FROM grades g WHERE g.enrollment_id=e.id);
INSERT INTO enrollments (student_id, class_id) SELECT s.id, c.id FROM students s CROSS JOIN classes c WHERE s.email = 'hcdc.demo.student09@example.test' AND c.class_name = 'Ethics 101 - DEMO A' AND NOT EXISTS (SELECT 1 FROM enrollments e WHERE e.student_id = s.id AND e.class_id = c.id);
INSERT INTO grades (enrollment_id, score, recorded_by) SELECT e.id, 89.00, t.id FROM enrollments e JOIN students s ON s.id=e.student_id JOIN classes c ON c.id=e.class_id JOIN staff_accounts t ON t.id=c.teacher_id WHERE s.email = 'hcdc.demo.student09@example.test' AND c.class_name = 'Ethics 101 - DEMO A' AND t.username = 'demo_hcdc_teacher03' AND t.role='teacher' AND NOT EXISTS (SELECT 1 FROM grades g WHERE g.enrollment_id=e.id);
INSERT INTO enrollments (student_id, class_id) SELECT s.id, c.id FROM students s CROSS JOIN classes c WHERE s.email = 'hcdc.demo.student09@example.test' AND c.class_name = 'Math 101 - DEMO A' AND NOT EXISTS (SELECT 1 FROM enrollments e WHERE e.student_id = s.id AND e.class_id = c.id);
INSERT INTO grades (enrollment_id, score, recorded_by) SELECT e.id, 98.00, t.id FROM enrollments e JOIN students s ON s.id=e.student_id JOIN classes c ON c.id=e.class_id JOIN staff_accounts t ON t.id=c.teacher_id WHERE s.email = 'hcdc.demo.student09@example.test' AND c.class_name = 'Math 101 - DEMO A' AND t.username = 'demo_hcdc_teacher04' AND t.role='teacher' AND NOT EXISTS (SELECT 1 FROM grades g WHERE g.enrollment_id=e.id);
INSERT INTO enrollments (student_id, class_id) SELECT s.id, c.id FROM students s CROSS JOIN classes c WHERE s.email = 'hcdc.demo.student10@example.test' AND c.class_name = 'Comm 101 - DEMO A' AND NOT EXISTS (SELECT 1 FROM enrollments e WHERE e.student_id = s.id AND e.class_id = c.id);
INSERT INTO grades (enrollment_id, score, recorded_by) SELECT e.id, 87.50, t.id FROM enrollments e JOIN students s ON s.id=e.student_id JOIN classes c ON c.id=e.class_id JOIN staff_accounts t ON t.id=c.teacher_id WHERE s.email = 'hcdc.demo.student10@example.test' AND c.class_name = 'Comm 101 - DEMO A' AND t.username = 'demo_hcdc_teacher03' AND t.role='teacher' AND NOT EXISTS (SELECT 1 FROM grades g WHERE g.enrollment_id=e.id);
INSERT INTO enrollments (student_id, class_id) SELECT s.id, c.id FROM students s CROSS JOIN classes c WHERE s.email = 'hcdc.demo.student10@example.test' AND c.class_name = 'Hist 101 - DEMO A' AND NOT EXISTS (SELECT 1 FROM enrollments e WHERE e.student_id = s.id AND e.class_id = c.id);
INSERT INTO grades (enrollment_id, score, recorded_by) SELECT e.id, 96.50, t.id FROM enrollments e JOIN students s ON s.id=e.student_id JOIN classes c ON c.id=e.class_id JOIN staff_accounts t ON t.id=c.teacher_id WHERE s.email = 'hcdc.demo.student10@example.test' AND c.class_name = 'Hist 101 - DEMO A' AND t.username = 'demo_hcdc_teacher03' AND t.role='teacher' AND NOT EXISTS (SELECT 1 FROM grades g WHERE g.enrollment_id=e.id);
INSERT INTO enrollments (student_id, class_id) SELECT s.id, c.id FROM students s CROSS JOIN classes c WHERE s.email = 'hcdc.demo.student10@example.test' AND c.class_name = 'Hum 101 - DEMO A' AND NOT EXISTS (SELECT 1 FROM enrollments e WHERE e.student_id = s.id AND e.class_id = c.id);
INSERT INTO enrollments (student_id, class_id) SELECT s.id, c.id FROM students s CROSS JOIN classes c WHERE s.email = 'hcdc.demo.student11@example.test' AND c.class_name = 'Ethics 101 - DEMO A' AND NOT EXISTS (SELECT 1 FROM enrollments e WHERE e.student_id = s.id AND e.class_id = c.id);
INSERT INTO grades (enrollment_id, score, recorded_by) SELECT e.id, 94.00, t.id FROM enrollments e JOIN students s ON s.id=e.student_id JOIN classes c ON c.id=e.class_id JOIN staff_accounts t ON t.id=c.teacher_id WHERE s.email = 'hcdc.demo.student11@example.test' AND c.class_name = 'Ethics 101 - DEMO A' AND t.username = 'demo_hcdc_teacher03' AND t.role='teacher' AND NOT EXISTS (SELECT 1 FROM grades g WHERE g.enrollment_id=e.id);
INSERT INTO enrollments (student_id, class_id) SELECT s.id, c.id FROM students s CROSS JOIN classes c WHERE s.email = 'hcdc.demo.student11@example.test' AND c.class_name = 'Hist 101 - DEMO A' AND NOT EXISTS (SELECT 1 FROM enrollments e WHERE e.student_id = s.id AND e.class_id = c.id);
INSERT INTO grades (enrollment_id, score, recorded_by) SELECT e.id, 78.00, t.id FROM enrollments e JOIN students s ON s.id=e.student_id JOIN classes c ON c.id=e.class_id JOIN staff_accounts t ON t.id=c.teacher_id WHERE s.email = 'hcdc.demo.student11@example.test' AND c.class_name = 'Hist 101 - DEMO A' AND t.username = 'demo_hcdc_teacher03' AND t.role='teacher' AND NOT EXISTS (SELECT 1 FROM grades g WHERE g.enrollment_id=e.id);
INSERT INTO enrollments (student_id, class_id) SELECT s.id, c.id FROM students s CROSS JOIN classes c WHERE s.email = 'hcdc.demo.student11@example.test' AND c.class_name = 'Math 101 - DEMO A' AND NOT EXISTS (SELECT 1 FROM enrollments e WHERE e.student_id = s.id AND e.class_id = c.id);
INSERT INTO grades (enrollment_id, score, recorded_by) SELECT e.id, 87.00, t.id FROM enrollments e JOIN students s ON s.id=e.student_id JOIN classes c ON c.id=e.class_id JOIN staff_accounts t ON t.id=c.teacher_id WHERE s.email = 'hcdc.demo.student11@example.test' AND c.class_name = 'Math 101 - DEMO A' AND t.username = 'demo_hcdc_teacher04' AND t.role='teacher' AND NOT EXISTS (SELECT 1 FROM grades g WHERE g.enrollment_id=e.id);
INSERT INTO enrollments (student_id, class_id) SELECT s.id, c.id FROM students s CROSS JOIN classes c WHERE s.email = 'hcdc.demo.student12@example.test' AND c.class_name = 'Comm 101 - DEMO A' AND NOT EXISTS (SELECT 1 FROM enrollments e WHERE e.student_id = s.id AND e.class_id = c.id);
INSERT INTO grades (enrollment_id, score, recorded_by) SELECT e.id, 76.00, t.id FROM enrollments e JOIN students s ON s.id=e.student_id JOIN classes c ON c.id=e.class_id JOIN staff_accounts t ON t.id=c.teacher_id WHERE s.email = 'hcdc.demo.student12@example.test' AND c.class_name = 'Comm 101 - DEMO A' AND t.username = 'demo_hcdc_teacher03' AND t.role='teacher' AND NOT EXISTS (SELECT 1 FROM grades g WHERE g.enrollment_id=e.id);
INSERT INTO enrollments (student_id, class_id) SELECT s.id, c.id FROM students s CROSS JOIN classes c WHERE s.email = 'hcdc.demo.student12@example.test' AND c.class_name = 'Math 101 - DEMO A' AND NOT EXISTS (SELECT 1 FROM enrollments e WHERE e.student_id = s.id AND e.class_id = c.id);
INSERT INTO grades (enrollment_id, score, recorded_by) SELECT e.id, 85.00, t.id FROM enrollments e JOIN students s ON s.id=e.student_id JOIN classes c ON c.id=e.class_id JOIN staff_accounts t ON t.id=c.teacher_id WHERE s.email = 'hcdc.demo.student12@example.test' AND c.class_name = 'Math 101 - DEMO A' AND t.username = 'demo_hcdc_teacher04' AND t.role='teacher' AND NOT EXISTS (SELECT 1 FROM grades g WHERE g.enrollment_id=e.id);
INSERT INTO enrollments (student_id, class_id) SELECT s.id, c.id FROM students s CROSS JOIN classes c WHERE s.email = 'hcdc.demo.student12@example.test' AND c.class_name = 'Hum 101 - DEMO A' AND NOT EXISTS (SELECT 1 FROM enrollments e WHERE e.student_id = s.id AND e.class_id = c.id);
INSERT INTO enrollments (student_id, class_id) SELECT s.id, c.id FROM students s CROSS JOIN classes c WHERE s.email = 'hcdc.demo.student13@example.test' AND c.class_name = 'Comm 101 - DEMO A' AND NOT EXISTS (SELECT 1 FROM enrollments e WHERE e.student_id = s.id AND e.class_id = c.id);
INSERT INTO grades (enrollment_id, score, recorded_by) SELECT e.id, 83.50, t.id FROM enrollments e JOIN students s ON s.id=e.student_id JOIN classes c ON c.id=e.class_id JOIN staff_accounts t ON t.id=c.teacher_id WHERE s.email = 'hcdc.demo.student13@example.test' AND c.class_name = 'Comm 101 - DEMO A' AND t.username = 'demo_hcdc_teacher03' AND t.role='teacher' AND NOT EXISTS (SELECT 1 FROM grades g WHERE g.enrollment_id=e.id);
INSERT INTO enrollments (student_id, class_id) SELECT s.id, c.id FROM students s CROSS JOIN classes c WHERE s.email = 'hcdc.demo.student13@example.test' AND c.class_name = 'Hist 101 - DEMO A' AND NOT EXISTS (SELECT 1 FROM enrollments e WHERE e.student_id = s.id AND e.class_id = c.id);
INSERT INTO grades (enrollment_id, score, recorded_by) SELECT e.id, 92.50, t.id FROM enrollments e JOIN students s ON s.id=e.student_id JOIN classes c ON c.id=e.class_id JOIN staff_accounts t ON t.id=c.teacher_id WHERE s.email = 'hcdc.demo.student13@example.test' AND c.class_name = 'Hist 101 - DEMO A' AND t.username = 'demo_hcdc_teacher03' AND t.role='teacher' AND NOT EXISTS (SELECT 1 FROM grades g WHERE g.enrollment_id=e.id);
INSERT INTO enrollments (student_id, class_id) SELECT s.id, c.id FROM students s CROSS JOIN classes c WHERE s.email = 'hcdc.demo.student13@example.test' AND c.class_name = 'Hum 101 - DEMO A' AND NOT EXISTS (SELECT 1 FROM enrollments e WHERE e.student_id = s.id AND e.class_id = c.id);
INSERT INTO grades (enrollment_id, score, recorded_by) SELECT e.id, 76.50, t.id FROM enrollments e JOIN students s ON s.id=e.student_id JOIN classes c ON c.id=e.class_id JOIN staff_accounts t ON t.id=c.teacher_id WHERE s.email = 'hcdc.demo.student13@example.test' AND c.class_name = 'Hum 101 - DEMO A' AND t.username = 'demo_hcdc_teacher04' AND t.role='teacher' AND NOT EXISTS (SELECT 1 FROM grades g WHERE g.enrollment_id=e.id);
INSERT INTO enrollments (student_id, class_id) SELECT s.id, c.id FROM students s CROSS JOIN classes c WHERE s.email = 'hcdc.demo.student14@example.test' AND c.class_name = 'Comm 101 - DEMO A' AND NOT EXISTS (SELECT 1 FROM enrollments e WHERE e.student_id = s.id AND e.class_id = c.id);
INSERT INTO grades (enrollment_id, score, recorded_by) SELECT e.id, 90.00, t.id FROM enrollments e JOIN students s ON s.id=e.student_id JOIN classes c ON c.id=e.class_id JOIN staff_accounts t ON t.id=c.teacher_id WHERE s.email = 'hcdc.demo.student14@example.test' AND c.class_name = 'Comm 101 - DEMO A' AND t.username = 'demo_hcdc_teacher03' AND t.role='teacher' AND NOT EXISTS (SELECT 1 FROM grades g WHERE g.enrollment_id=e.id);
INSERT INTO enrollments (student_id, class_id) SELECT s.id, c.id FROM students s CROSS JOIN classes c WHERE s.email = 'hcdc.demo.student14@example.test' AND c.class_name = 'Ethics 101 - DEMO A' AND NOT EXISTS (SELECT 1 FROM enrollments e WHERE e.student_id = s.id AND e.class_id = c.id);
INSERT INTO grades (enrollment_id, score, recorded_by) SELECT e.id, 74.00, t.id FROM enrollments e JOIN students s ON s.id=e.student_id JOIN classes c ON c.id=e.class_id JOIN staff_accounts t ON t.id=c.teacher_id WHERE s.email = 'hcdc.demo.student14@example.test' AND c.class_name = 'Ethics 101 - DEMO A' AND t.username = 'demo_hcdc_teacher03' AND t.role='teacher' AND NOT EXISTS (SELECT 1 FROM grades g WHERE g.enrollment_id=e.id);
INSERT INTO enrollments (student_id, class_id) SELECT s.id, c.id FROM students s CROSS JOIN classes c WHERE s.email = 'hcdc.demo.student14@example.test' AND c.class_name = 'Math 101 - DEMO A' AND NOT EXISTS (SELECT 1 FROM enrollments e WHERE e.student_id = s.id AND e.class_id = c.id);
INSERT INTO enrollments (student_id, class_id) SELECT s.id, c.id FROM students s CROSS JOIN classes c WHERE s.email = 'hcdc.demo.student15@example.test' AND c.class_name = 'Ethics 101 - DEMO A' AND NOT EXISTS (SELECT 1 FROM enrollments e WHERE e.student_id = s.id AND e.class_id = c.id);
INSERT INTO grades (enrollment_id, score, recorded_by) SELECT e.id, 97.00, t.id FROM enrollments e JOIN students s ON s.id=e.student_id JOIN classes c ON c.id=e.class_id JOIN staff_accounts t ON t.id=c.teacher_id WHERE s.email = 'hcdc.demo.student15@example.test' AND c.class_name = 'Ethics 101 - DEMO A' AND t.username = 'demo_hcdc_teacher03' AND t.role='teacher' AND NOT EXISTS (SELECT 1 FROM grades g WHERE g.enrollment_id=e.id);
INSERT INTO enrollments (student_id, class_id) SELECT s.id, c.id FROM students s CROSS JOIN classes c WHERE s.email = 'hcdc.demo.student15@example.test' AND c.class_name = 'Hist 101 - DEMO A' AND NOT EXISTS (SELECT 1 FROM enrollments e WHERE e.student_id = s.id AND e.class_id = c.id);
INSERT INTO grades (enrollment_id, score, recorded_by) SELECT e.id, 81.00, t.id FROM enrollments e JOIN students s ON s.id=e.student_id JOIN classes c ON c.id=e.class_id JOIN staff_accounts t ON t.id=c.teacher_id WHERE s.email = 'hcdc.demo.student15@example.test' AND c.class_name = 'Hist 101 - DEMO A' AND t.username = 'demo_hcdc_teacher03' AND t.role='teacher' AND NOT EXISTS (SELECT 1 FROM grades g WHERE g.enrollment_id=e.id);
INSERT INTO enrollments (student_id, class_id) SELECT s.id, c.id FROM students s CROSS JOIN classes c WHERE s.email = 'hcdc.demo.student15@example.test' AND c.class_name = 'Hum 101 - DEMO A' AND NOT EXISTS (SELECT 1 FROM enrollments e WHERE e.student_id = s.id AND e.class_id = c.id);
INSERT INTO grades (enrollment_id, score, recorded_by) SELECT e.id, 90.00, t.id FROM enrollments e JOIN students s ON s.id=e.student_id JOIN classes c ON c.id=e.class_id JOIN staff_accounts t ON t.id=c.teacher_id WHERE s.email = 'hcdc.demo.student15@example.test' AND c.class_name = 'Hum 101 - DEMO A' AND t.username = 'demo_hcdc_teacher04' AND t.role='teacher' AND NOT EXISTS (SELECT 1 FROM grades g WHERE g.enrollment_id=e.id);
INSERT INTO enrollments (student_id, class_id) SELECT s.id, c.id FROM students s CROSS JOIN classes c WHERE s.email = 'hcdc.demo.student16@example.test' AND c.class_name = 'Comm 101 - DEMO A' AND NOT EXISTS (SELECT 1 FROM enrollments e WHERE e.student_id = s.id AND e.class_id = c.id);
INSERT INTO grades (enrollment_id, score, recorded_by) SELECT e.id, 79.50, t.id FROM enrollments e JOIN students s ON s.id=e.student_id JOIN classes c ON c.id=e.class_id JOIN staff_accounts t ON t.id=c.teacher_id WHERE s.email = 'hcdc.demo.student16@example.test' AND c.class_name = 'Comm 101 - DEMO A' AND t.username = 'demo_hcdc_teacher03' AND t.role='teacher' AND NOT EXISTS (SELECT 1 FROM grades g WHERE g.enrollment_id=e.id);
INSERT INTO enrollments (student_id, class_id) SELECT s.id, c.id FROM students s CROSS JOIN classes c WHERE s.email = 'hcdc.demo.student16@example.test' AND c.class_name = 'Ethics 101 - DEMO A' AND NOT EXISTS (SELECT 1 FROM enrollments e WHERE e.student_id = s.id AND e.class_id = c.id);
INSERT INTO grades (enrollment_id, score, recorded_by) SELECT e.id, 88.50, t.id FROM enrollments e JOIN students s ON s.id=e.student_id JOIN classes c ON c.id=e.class_id JOIN staff_accounts t ON t.id=c.teacher_id WHERE s.email = 'hcdc.demo.student16@example.test' AND c.class_name = 'Ethics 101 - DEMO A' AND t.username = 'demo_hcdc_teacher03' AND t.role='teacher' AND NOT EXISTS (SELECT 1 FROM grades g WHERE g.enrollment_id=e.id);
INSERT INTO enrollments (student_id, class_id) SELECT s.id, c.id FROM students s CROSS JOIN classes c WHERE s.email = 'hcdc.demo.student16@example.test' AND c.class_name = 'Hum 101 - DEMO A' AND NOT EXISTS (SELECT 1 FROM enrollments e WHERE e.student_id = s.id AND e.class_id = c.id);

COMMIT;

-- Verification: totals include any existing records.
SELECT 'courses' AS table_name, COUNT(*) AS total_rows FROM courses
UNION ALL SELECT 'students', COUNT(*) FROM students
UNION ALL SELECT 'student_accounts', COUNT(*) FROM student_accounts
UNION ALL SELECT 'staff_accounts', COUNT(*) FROM staff_accounts
UNION ALL SELECT 'classes', COUNT(*) FROM classes
UNION ALL SELECT 'enrollments', COUNT(*) FROM enrollments
UNION ALL SELECT 'grades', COUNT(*) FROM grades;

-- ============================================================
-- STEP 3: curriculum_demo_v3.sql
-- ============================================================
-- Optional fictional curriculum mappings, NOT official HCDC curriculum. Run after upgrade_v3 and optional HCDC sample data.
-- Only populate known demonstration students with missing year levels.
START TRANSACTION;
UPDATE students SET year_level=CASE WHEN email IN ('hcdc.demo.student03@example.test','hcdc.demo.student04@example.test','hcdc.demo.student07@example.test','hcdc.demo.student08@example.test') THEN 2 ELSE 1 END WHERE year_level IS NULL AND (email='student.demo@example.test' OR email REGEXP '^hcdc[.]demo[.]student(0[1-9]|1[0-6])@example[.]test$');
-- Move only the known sample HCI assignment from the overloaded demo teacher to the demo teacher with spare capacity.
-- Derived count is materialized to avoid reading the updated table directly in the subquery.
UPDATE classes c JOIN staff_accounts src ON src.id=c.teacher_id AND src.username='demo_hcdc_teacher01' AND src.role='teacher'
JOIN staff_accounts dest ON dest.username='demo_hcdc_teacher04' AND dest.role='teacher' AND dest.active=1
LEFT JOIN (SELECT teacher_id,COUNT(*) n FROM classes GROUP BY teacher_id) counts ON counts.teacher_id=dest.id
SET c.teacher_id=dest.id WHERE c.class_name='HCI 101 - DEMO A' AND COALESCE(counts.n,0)<3;
-- Base demo teacher gets two extra demo subjects if there is room; no existing assignments overwritten.
INSERT INTO classes(class_name,description,teacher_id,schedule)
SELECT 'DEMO102','Demo computing laboratory',t.id,'Tuesday | 09:00 - 10:00' FROM staff_accounts t WHERE t.username='teacher' AND t.role='teacher' AND t.active=1 AND (SELECT COUNT(*) FROM classes WHERE teacher_id=t.id)<3 AND NOT EXISTS(SELECT 1 FROM classes WHERE class_name='DEMO102');
INSERT INTO classes(class_name,description,teacher_id,schedule)
SELECT 'DEMO103','Demo applied computing',t.id,'Thursday | 09:00 - 10:00' FROM staff_accounts t WHERE t.username='teacher' AND t.role='teacher' AND t.active=1 AND (SELECT COUNT(*) FROM classes WHERE teacher_id=t.id)<3 AND NOT EXISTS(SELECT 1 FROM classes WHERE class_name='DEMO103');
-- General education offerings are illustrative for the demo programs; verify before real use.
INSERT INTO curriculum_subjects(course_id,class_id,year_level)
SELECT co.id,c.id,1 FROM courses co CROSS JOIN classes c WHERE co.course_name IN ('BSIT','BSHM','BSHRM','BSBA-FM','BSTM','BSCrim','BSPsych') AND c.class_name IN ('Comm 101 - DEMO A','Ethics 101 - DEMO A','Hist 101 - DEMO A','Math 101 - DEMO A','Hum 101 - DEMO A') AND NOT EXISTS(SELECT 1 FROM curriculum_subjects cs WHERE cs.course_id=co.id AND cs.class_id=c.id);
INSERT INTO curriculum_subjects(course_id,class_id,year_level)
SELECT co.id,c.id,1 FROM courses co CROSS JOIN classes c WHERE ((co.course_name='BSIT' AND c.class_name IN ('CC 101 - DEMO A','CC 102 - DEMO A','HCI 101 - DEMO A','DEMO101','DEMO102')) OR (co.course_name='BSBA-FM' AND c.class_name IN ('Acctg 101 - DEMO A','BACC 1 - DEMO A'))) AND NOT EXISTS(SELECT 1 FROM curriculum_subjects cs WHERE cs.course_id=co.id AND cs.class_id=c.id);
INSERT INTO curriculum_subjects(course_id,class_id,year_level,prerequisite_class_id)
SELECT co.id,c.id,1,p.id FROM courses co CROSS JOIN classes c JOIN classes p ON p.class_name='CC 102 - DEMO A' WHERE co.course_name='BSIT' AND c.class_name='CC 103 - DEMO A' AND NOT EXISTS(SELECT 1 FROM curriculum_subjects cs WHERE cs.course_id=co.id AND cs.class_id=c.id);
INSERT INTO curriculum_subjects(course_id,class_id,year_level)
SELECT co.id,c.id,2 FROM courses co CROSS JOIN classes c WHERE ((co.course_name='BSBA-FM' AND c.class_name='AFM 101 - DEMO A') OR (co.course_name='BSIT' AND c.class_name='DEMO103')) AND NOT EXISTS(SELECT 1 FROM curriculum_subjects cs WHERE cs.course_id=co.id AND cs.class_id=c.id);
COMMIT;

-- ============================================================
-- STEP 4: term_demo_v4.sql
-- ============================================================
-- OPTIONAL: assigns illustrative terms/units ONLY to known V3 demonstration offerings.
-- Not official HCDC units or academic history. Run once after the V4 upgrade.
START TRANSACTION;
INSERT INTO academic_terms(academic_year,semester) SELECT '2026-2027','first' WHERE NOT EXISTS(SELECT 1 FROM academic_terms WHERE academic_year='2026-2027' AND semester='first');
INSERT INTO academic_terms(academic_year,semester) SELECT '2026-2027','second' WHERE NOT EXISTS(SELECT 1 FROM academic_terms WHERE academic_year='2026-2027' AND semester='second');
UPDATE classes c JOIN academic_terms oldterm ON oldterm.id=c.term_id AND oldterm.semester='unspecified'
JOIN academic_terms newterm ON newterm.academic_year='2026-2027' AND newterm.semester='first'
JOIN staff_accounts a ON a.id=c.teacher_id AND (a.username='teacher' OR a.username IN ('demo_hcdc_teacher01','demo_hcdc_teacher02','demo_hcdc_teacher03','demo_hcdc_teacher04'))
LEFT JOIN classes existing ON existing.class_name=c.class_name AND existing.term_id=newterm.id
SET c.term_id=newterm.id,c.units=COALESCE(c.units,3.0)
WHERE existing.id IS NULL AND c.class_name IN ('DEMO101','DEMO102','DEMO103','CC 101 - DEMO A','CC 102 - DEMO A','CC 103 - DEMO A','HCI 101 - DEMO A','Acctg 101 - DEMO A','AFM 101 - DEMO A','BACC 1 - DEMO A','Comm 101 - DEMO A','Ethics 101 - DEMO A','Hist 101 - DEMO A','Math 101 - DEMO A','Hum 101 - DEMO A');
COMMIT;

-- ============================================================
-- STEP 5: upgrade_v5.sql
-- ============================================================
-- Apply to backed-up V4/V4.1 database only. DDL auto-commits. Run once.
CREATE TABLE subjects(id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,code VARCHAR(100) NOT NULL UNIQUE,title VARCHAR(255) NOT NULL,units DECIMAL(4,1) NULL) ENGINE=InnoDB;
INSERT INTO subjects(code,title,units) SELECT class_name,MIN(description),CASE WHEN COUNT(DISTINCT units)=1 THEN MAX(units) ELSE NULL END FROM classes GROUP BY class_name;
CREATE TABLE sections(id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,name VARCHAR(100) NOT NULL UNIQUE) ENGINE=InnoDB;
INSERT INTO sections(name) VALUES('Unassigned');
ALTER TABLE classes ADD subject_id INT UNSIGNED NULL, ADD section_id INT UNSIGNED NULL, ADD capacity SMALLINT UNSIGNED NULL;
UPDATE classes c JOIN subjects s ON s.code=c.class_name SET c.subject_id=s.id,c.section_id=(SELECT id FROM sections WHERE name='Unassigned');
ALTER TABLE classes MODIFY subject_id INT UNSIGNED NOT NULL, MODIFY section_id INT UNSIGNED NOT NULL, ADD FOREIGN KEY(subject_id) REFERENCES subjects(id), ADD FOREIGN KEY(section_id) REFERENCES sections(id), DROP INDEX uq_class_term, ADD UNIQUE KEY uq_offering(subject_id,term_id,section_id);
CREATE TABLE class_schedules(id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,class_id INT UNSIGNED NOT NULL,weekday TINYINT UNSIGNED NOT NULL CHECK(weekday BETWEEN 1 AND 7),starts TIME NOT NULL,ends TIME NOT NULL,room VARCHAR(100) NOT NULL, CHECK(starts<ends),FOREIGN KEY(class_id) REFERENCES classes(id) ON DELETE CASCADE, INDEX(class_id,weekday,starts)) ENGINE=InnoDB;
ALTER TABLE curriculum_subjects ADD semester ENUM('first','second','summer') NULL, ADD subject_id INT UNSIGNED NULL, ADD prerequisite_subject_id INT UNSIGNED NULL;
UPDATE curriculum_subjects cs JOIN classes c ON c.id=cs.class_id LEFT JOIN classes p ON p.id=cs.prerequisite_class_id SET cs.subject_id=c.subject_id,cs.prerequisite_subject_id=p.subject_id;
ALTER TABLE curriculum_subjects MODIFY subject_id INT UNSIGNED NOT NULL, ADD FOREIGN KEY(subject_id) REFERENCES subjects(id),ADD FOREIGN KEY(prerequisite_subject_id) REFERENCES subjects(id), ADD UNIQUE KEY uq_course_subject(course_id,subject_id);
CREATE TABLE grading_policies(term_id INT UNSIGNED PRIMARY KEY,exam_weight TINYINT UNSIGNED NOT NULL DEFAULT 40,quiz_weight TINYINT UNSIGNED NOT NULL DEFAULT 20,project_weight TINYINT UNSIGNED NOT NULL DEFAULT 25,attendance_weight TINYINT UNSIGNED NOT NULL DEFAULT 10,participation_weight TINYINT UNSIGNED NOT NULL DEFAULT 5, CHECK(exam_weight+quiz_weight+project_weight+attendance_weight+participation_weight=100),FOREIGN KEY(term_id) REFERENCES academic_terms(id) ON DELETE CASCADE) ENGINE=InnoDB;
CREATE TABLE assessments(id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,class_id INT UNSIGNED NOT NULL,period ENUM('prelim','midterm','finals') NOT NULL,category ENUM('exam','quiz','project') NOT NULL,title VARCHAR(100) NOT NULL,maximum DECIMAL(7,2) NOT NULL CHECK(maximum>0), UNIQUE(class_id,period,category,title),FOREIGN KEY(class_id) REFERENCES classes(id) ON DELETE RESTRICT) ENGINE=InnoDB;
CREATE TABLE assessment_scores(assessment_id INT UNSIGNED NOT NULL,enrollment_id INT UNSIGNED NOT NULL,earned DECIMAL(7,2) NOT NULL CHECK(earned>=0),PRIMARY KEY(assessment_id,enrollment_id),FOREIGN KEY(assessment_id) REFERENCES assessments(id) ON DELETE RESTRICT,FOREIGN KEY(enrollment_id) REFERENCES enrollments(id) ON DELETE RESTRICT) ENGINE=InnoDB;
CREATE TABLE attendance_sessions(id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,class_id INT UNSIGNED NOT NULL,period ENUM('prelim','midterm','finals') NOT NULL,meeting_date DATE NOT NULL,UNIQUE(class_id,meeting_date),FOREIGN KEY(class_id) REFERENCES classes(id) ON DELETE RESTRICT) ENGINE=InnoDB;
CREATE TABLE attendance_records(session_id INT UNSIGNED NOT NULL,enrollment_id INT UNSIGNED NOT NULL,status ENUM('present','late','absent','excused') NOT NULL,PRIMARY KEY(session_id,enrollment_id),FOREIGN KEY(session_id) REFERENCES attendance_sessions(id) ON DELETE RESTRICT,FOREIGN KEY(enrollment_id) REFERENCES enrollments(id) ON DELETE RESTRICT) ENGINE=InnoDB;
CREATE TABLE system_settings(id TINYINT UNSIGNED PRIMARY KEY,max_units DECIMAL(5,1) NOT NULL DEFAULT 24);
INSERT INTO system_settings(id) VALUES(1);
CREATE TABLE academic_events(id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,title VARCHAR(150) NOT NULL,event_date DATE NOT NULL,description VARCHAR(255) NOT NULL DEFAULT '',term_id INT UNSIGNED NULL,FOREIGN KEY(term_id) REFERENCES academic_terms(id) ON DELETE RESTRICT) ENGINE=InnoDB;
CREATE TABLE announcements(id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,title VARCHAR(150) NOT NULL,body VARCHAR(255) NOT NULL,audience ENUM('all','student','teacher','staff','admin') NOT NULL DEFAULT 'all',created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP) ENGINE=InnoDB;
CREATE TABLE grade_correction_requests(id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,grade_period_id INT UNSIGNED NOT NULL,teacher_id INT UNSIGNED NOT NULL,reason VARCHAR(255) NOT NULL,status ENUM('pending','approved','rejected') NOT NULL DEFAULT 'pending',created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,FOREIGN KEY(grade_period_id) REFERENCES grade_periods(id) ON DELETE RESTRICT,FOREIGN KEY(teacher_id) REFERENCES staff_accounts(id) ON DELETE RESTRICT) ENGINE=InnoDB;
CREATE TABLE login_attempts(attempt_key CHAR(64) PRIMARY KEY,attempts INT NOT NULL,window_start DATETIME NOT NULL) ENGINE=InnoDB;
ALTER TABLE student_accounts ADD avatar MEDIUMBLOB NULL;
ALTER TABLE staff_accounts ADD avatar MEDIUMBLOB NULL;
CREATE OR REPLACE VIEW published_grade_summary AS SELECT e.id enrollment_id,MAX(CASE WHEN p.period='prelim' THEN p.score END) prelim,MAX(CASE WHEN p.period='midterm' THEN p.score END) midterm,MAX(CASE WHEN p.period='finals' THEN p.score END) finals,COUNT(p.id) period_count,COUNT(p.id) locked_count,CASE WHEN COUNT(p.id)=3 THEN ROUND(AVG(p.score),2) WHEN NOT EXISTS(SELECT 1 FROM grade_periods x WHERE x.enrollment_id=e.id) THEN g.score ELSE NULL END overall,CASE WHEN NOT EXISTS(SELECT 1 FROM grade_periods x WHERE x.enrollment_id=e.id) THEN g.score ELSE NULL END legacy_score,g.id legacy_id FROM enrollments e LEFT JOIN grade_periods p ON p.enrollment_id=e.id AND p.locked_at IS NOT NULL LEFT JOIN grades g ON g.enrollment_id=e.id GROUP BY e.id,g.id,g.score;
ALTER TABLE grade_assessments MODIFY category ENUM('exam','quiz','project') NOT NULL;
CREATE TABLE gradebook_participation(enrollment_id INT UNSIGNED NOT NULL,period ENUM('prelim','midterm','finals') NOT NULL,score DECIMAL(5,2) NOT NULL CHECK(score BETWEEN 0 AND 100),PRIMARY KEY(enrollment_id,period),FOREIGN KEY(enrollment_id) REFERENCES enrollments(id) ON DELETE RESTRICT) ENGINE=InnoDB;
-- Store explicit permission for a particular student's overload in a particular term.
CREATE TABLE enrollment_overrides(student_id INT UNSIGNED NOT NULL,term_id INT UNSIGNED NOT NULL,max_units DECIMAL(5,1) NOT NULL CHECK(max_units>0),reason VARCHAR(150) NOT NULL,PRIMARY KEY(student_id,term_id),FOREIGN KEY(student_id) REFERENCES students(id) ON DELETE RESTRICT,FOREIGN KEY(term_id) REFERENCES academic_terms(id) ON DELETE RESTRICT) ENGINE=InnoDB;
CREATE INDEX idx_classes_teacher_term ON classes(teacher_id,term_id);
CREATE INDEX idx_grade_period_lock ON grade_periods(period,locked_at);
CREATE INDEX idx_grade_corrections_status ON grade_correction_requests(status,created_at);
CREATE INDEX idx_events_date ON academic_events(event_date);
CREATE TABLE notifications(id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,recipient_role ENUM('student','teacher','staff','admin') NOT NULL,recipient_id INT UNSIGNED NOT NULL,message VARCHAR(255) NOT NULL,created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,read_at DATETIME NULL,INDEX(recipient_role,recipient_id,read_at)) ENGINE=InnoDB;

-- ============================================================
-- STEP 6: demo_v5.sql
-- ============================================================
-- Optional fictional demo schedules/capacities, for known HCDC demo offerings only.
-- Existing actual academic records are not changed. No fabricated assessment results.
START TRANSACTION;
INSERT INTO class_schedules(class_id,weekday,starts,ends,room)
SELECT c.id,FIELD(TRIM(SUBSTRING_INDEX(c.schedule,'|',1)),'Monday','Tuesday','Wednesday','Thursday','Friday','Saturday','Sunday'),TRIM(SUBSTRING_INDEX(SUBSTRING_INDEX(c.schedule,'|',-1),'-',1)),TRIM(SUBSTRING_INDEX(c.schedule,'-',-1)),'Demo room (not verified)'
FROM classes c JOIN staff_accounts a ON a.id=c.teacher_id
WHERE a.username IN ('teacher','demo_hcdc_teacher01','demo_hcdc_teacher02','demo_hcdc_teacher03','demo_hcdc_teacher04')
AND c.class_name IN ('DEMO101','DEMO102','DEMO103','CC 101 - DEMO A','CC 102 - DEMO A','CC 103 - DEMO A','HCI 101 - DEMO A','Acctg 101 - DEMO A','AFM 101 - DEMO A','BACC 1 - DEMO A','Comm 101 - DEMO A','Ethics 101 - DEMO A','Hist 101 - DEMO A','Math 101 - DEMO A','Hum 101 - DEMO A')
AND c.schedule REGEXP '^(Monday|Tuesday|Wednesday|Thursday|Friday|Saturday|Sunday) [|] [0-2][0-9]:[0-5][0-9] - [0-2][0-9]:[0-5][0-9]$'
AND TRIM(SUBSTRING_INDEX(SUBSTRING_INDEX(c.schedule,'|',-1),'-',1))<TRIM(SUBSTRING_INDEX(c.schedule,'-',-1))
AND NOT EXISTS(SELECT 1 FROM class_schedules sc WHERE sc.class_id=c.id);
UPDATE classes c JOIN staff_accounts a ON a.id=c.teacher_id SET c.capacity=40
WHERE c.capacity IS NULL AND a.username IN ('teacher','demo_hcdc_teacher01','demo_hcdc_teacher02','demo_hcdc_teacher03','demo_hcdc_teacher04') AND (c.class_name LIKE '% - DEMO A' OR c.class_name IN ('DEMO101','DEMO102','DEMO103')) AND (SELECT COUNT(*) FROM enrollments e WHERE e.class_id=c.id)<=40;
COMMIT;

-- ============================================================
-- STEP 7: upgrade_v53_login.sql
-- ============================================================
-- V5.3 automatic-role login. Select your existing V5/V5.1/V5.2 database in phpMyAdmin first.
-- Back up before importing. MySQL/MariaDB DDL auto-commits.
-- Adds one nullable, unique field; preserves every account and password hash.
-- Safe to import again when the column was created by this script.
SET @ddl = IF(EXISTS(SELECT 1 FROM information_schema.COLUMNS
 WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='staff_accounts' AND COLUMN_NAME='email'),
 'SELECT 1', 'ALTER TABLE staff_accounts ADD COLUMN email VARCHAR(100) NULL AFTER username');
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;
SET @ddl = IF(EXISTS(SELECT 1 FROM information_schema.STATISTICS
 WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='staff_accounts' AND INDEX_NAME='uq_staff_email'),
 'SELECT 1', 'ALTER TABLE staff_accounts ADD UNIQUE KEY uq_staff_email (email)');
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;
-- Existing staff email addresses are unknown: enter real addresses through Admin > Staff accounts.
-- Students can use the email already stored in students after account activation.

-- ============================================================
-- STEP 8: upgrade_v54.sql
-- ============================================================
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
END;

-- ============================================================
-- STEP 9: verify_v54.sql
-- ============================================================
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

-- Final installation checks.
 IF (SELECT COUNT(*) FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_TYPE='BASE TABLE') <> 25
 OR (SELECT COUNT(*) FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_TYPE='VIEW') <> 2
 OR EXISTS(SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME IN ('grades','grade_periods','grade_assessments','gradebook_participation')) THEN
  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Unexpected final schema. Stop; do not use this partial installation.';
 END IF;
 SELECT 'V5.6 fresh installation complete' AS result, 25 AS physical_tables, 2 AS database_views;
 SELECT 'courses' AS table_name, COUNT(*) AS total_rows FROM courses
 UNION ALL SELECT 'students',COUNT(*) FROM students
 UNION ALL SELECT 'student_accounts',COUNT(*) FROM student_accounts
 UNION ALL SELECT 'staff_accounts',COUNT(*) FROM staff_accounts
 UNION ALL SELECT 'classes',COUNT(*) FROM classes
 UNION ALL SELECT 'enrollments',COUNT(*) FROM enrollments
 UNION ALL SELECT 'grade_records',COUNT(*) FROM grade_records;
END$$
DELIMITER ;
CALL ws101_install_v56_once();
DROP PROCEDURE IF EXISTS ws101_install_v56_once;
