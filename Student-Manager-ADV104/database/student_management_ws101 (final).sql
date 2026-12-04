-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Host: 127.0.0.1
-- Generation Time: Dec 04, 2026 at 02:08 PM
-- Server version: 10.4.32-MariaDB
-- PHP Version: 8.2.12

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `student_management_ws101`
--

-- --------------------------------------------------------

--
-- Table structure for table `academic_events`
--

CREATE TABLE `academic_events` (
  `id` int(10) UNSIGNED NOT NULL,
  `title` varchar(150) NOT NULL,
  `event_date` date NOT NULL,
  `description` varchar(255) NOT NULL DEFAULT '',
  `term_id` int(10) UNSIGNED DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `academic_terms`
--

CREATE TABLE `academic_terms` (
  `id` int(10) UNSIGNED NOT NULL,
  `academic_year` varchar(12) NOT NULL,
  `semester` enum('first','second','summer','unspecified') NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `academic_terms`
--

INSERT INTO `academic_terms` (`id`, `academic_year`, `semester`) VALUES
(2, '2026-2027', 'first'),
(3, '2026-2027', 'second'),
(1, 'Unassigned', 'unspecified');

-- --------------------------------------------------------

--
-- Table structure for table `announcements`
--

CREATE TABLE `announcements` (
  `id` int(10) UNSIGNED NOT NULL,
  `title` varchar(150) NOT NULL,
  `body` varchar(255) NOT NULL,
  `audience` enum('all','student','teacher','staff','admin') NOT NULL DEFAULT 'all',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `assessments`
--

CREATE TABLE `assessments` (
  `id` int(10) UNSIGNED NOT NULL,
  `class_id` int(10) UNSIGNED NOT NULL,
  `period` enum('prelim','midterm','finals') NOT NULL,
  `category` enum('exam','quiz','project') NOT NULL,
  `title` varchar(100) NOT NULL,
  `maximum` decimal(7,2) NOT NULL CHECK (`maximum` > 0),
  `grade_record_id` int(10) UNSIGNED DEFAULT NULL,
  `shared_scope` tinyint(4) GENERATED ALWAYS AS (case when `grade_record_id` is null then 1 else NULL end) STORED
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `assessments`
--

INSERT INTO `assessments` (`id`, `class_id`, `period`, `category`, `title`, `maximum`, `grade_record_id`) VALUES
(1, 3, 'prelim', 'exam', 'good', 90.00, 1),
(2, 3, 'prelim', 'quiz', 'good', 90.00, 1),
(3, 4, 'prelim', 'exam', 'Good', 100.00, 2),
(4, 4, 'prelim', 'quiz', 'very god cunt', 100.00, 2),
(5, 4, 'midterm', 'exam', 'Good term cunt!', 50.00, 3),
(6, 4, 'midterm', 'quiz', 'Good term cunt!', 100.00, 3);

-- --------------------------------------------------------

--
-- Table structure for table `assessment_scores`
--

CREATE TABLE `assessment_scores` (
  `assessment_id` int(10) UNSIGNED NOT NULL,
  `enrollment_id` int(10) UNSIGNED NOT NULL,
  `earned` decimal(7,2) NOT NULL CHECK (`earned` >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `assessment_scores`
--

INSERT INTO `assessment_scores` (`assessment_id`, `enrollment_id`, `earned`) VALUES
(1, 53, 90.00),
(2, 53, 76.00),
(3, 4, 79.00),
(4, 4, 89.00),
(5, 4, 38.00),
(6, 4, 70.00);

-- --------------------------------------------------------

--
-- Table structure for table `attendance_records`
--

CREATE TABLE `attendance_records` (
  `session_id` int(10) UNSIGNED NOT NULL,
  `enrollment_id` int(10) UNSIGNED NOT NULL,
  `status` enum('present','late','absent','excused') NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `attendance_sessions`
--

CREATE TABLE `attendance_sessions` (
  `id` int(10) UNSIGNED NOT NULL,
  `class_id` int(10) UNSIGNED NOT NULL,
  `period` enum('prelim','midterm','finals') NOT NULL,
  `meeting_date` date NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `audit_logs`
--

CREATE TABLE `audit_logs` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `actor_role` varchar(20) NOT NULL,
  `actor_id` int(10) UNSIGNED DEFAULT NULL,
  `action` varchar(60) NOT NULL,
  `target` varchar(150) NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `audit_logs`
--

INSERT INTO `audit_logs` (`id`, `actor_role`, `actor_id`, `action`, `target`, `created_at`) VALUES
(1, 'admin', 1, 'save', 'courses #4', '2026-11-25 04:16:14'),
(2, 'admin', 1, 'save', 'staff_accounts #3', '2026-11-26 14:43:31'),
(3, 'admin', 1, 'save', 'staff_accounts #3', '2026-11-26 14:43:56'),
(4, 'teacher', 3, 'grade saved', 'enrollment #4', '2026-11-26 14:46:30'),
(5, 'teacher', 3, 'grade saved', 'enrollment #4: 97.00 -> 84.50', '2026-11-26 15:26:32'),
(6, 'teacher', 3, 'grade saved', 'enrollment #7: 81.00 -> 86.50', '2026-11-26 15:27:01'),
(7, 'admin', 1, 'save', 'staff_accounts #7', '2026-11-26 15:28:33'),
(8, 'staff', 7, 'enroll', 'student #5 / class #2', '2026-11-26 15:29:21'),
(9, 'staff', 7, 'enroll', 'student #5 / class #3', '2026-11-26 15:29:21'),
(10, 'staff', 7, 'enroll', 'student #5 / class #12', '2026-11-26 15:29:21'),
(11, 'staff', 7, 'enroll', 'student #5 / class #13', '2026-11-26 15:29:21'),
(12, 'admin', 1, 'save', 'staff_accounts #3', '2026-11-26 15:33:50'),
(13, 'admin', 1, 'save', 'staff_accounts #3', '2026-11-26 15:34:51'),
(14, 'admin', 1, 'toggle student account', 'student #6', '2026-11-26 15:40:36'),
(15, 'admin', 1, 'toggle student account', 'student #6', '2026-11-26 15:41:34'),
(16, 'admin', 1, 'save', 'staff_accounts #3', '2026-11-26 16:15:08'),
(17, 'admin', 1, 'reset student password', 'student #7', '2026-11-26 16:17:12'),
(18, 'teacher', 2, 'period draft saved', 'enrollment #53 / prelim: none -> 92.89', '2026-11-26 16:57:40'),
(19, 'teacher', 3, 'period draft saved', 'enrollment #4 / prelim: none -> 84.80', '2026-11-27 02:16:09'),
(20, 'teacher', 3, 'period draft saved', 'enrollment #4 / midterm: none -> 79.90', '2026-11-27 02:18:01'),
(21, 'admin', 1, 'save', 'staff_accounts #8', '2026-12-04 11:00:35');

-- --------------------------------------------------------

--
-- Table structure for table `classes`
--

CREATE TABLE `classes` (
  `id` int(10) UNSIGNED NOT NULL,
  `class_name` varchar(100) NOT NULL,
  `description` varchar(255) NOT NULL,
  `teacher_id` int(10) UNSIGNED DEFAULT NULL,
  `schedule` varchar(100) NOT NULL,
  `legacy_teacher` varchar(100) DEFAULT NULL,
  `term_id` int(10) UNSIGNED NOT NULL DEFAULT 1,
  `units` decimal(4,1) DEFAULT NULL CHECK (`units` > 0 and `units` <= 12),
  `subject_id` int(10) UNSIGNED NOT NULL,
  `section_id` int(10) UNSIGNED NOT NULL,
  `capacity` smallint(5) UNSIGNED DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `classes`
--

INSERT INTO `classes` (`id`, `class_name`, `description`, `teacher_id`, `schedule`, `legacy_teacher`, `term_id`, `units`, `subject_id`, `section_id`, `capacity`) VALUES
(1, 'ADV1021', 'Structure102', NULL, 'Wednesday | 00:40 - 01:12', 'Faith', 1, NULL, 3, 1, NULL),
(2, 'ADV102', 'Legacy grade subject — verify with registrar', NULL, 'Not recorded', NULL, 1, NULL, 2, 1, NULL),
(3, 'DEMO101', 'Demo academic class', 2, 'Monday | 09:00 - 10:00', NULL, 2, 3.0, 10, 1, 40),
(4, 'CC 101 - DEMO A', 'Introduction to Computing', 3, 'Monday | 08:00 - 09:30', NULL, 1, NULL, 6, 1, NULL),
(5, 'CC 102 - DEMO A', 'Computer Programming 1', 3, 'Wednesday | 08:00 - 09:30', NULL, 1, NULL, 7, 1, NULL),
(6, 'CC 103 - DEMO A', 'Computer Programming 2', 3, 'Friday | 08:00 - 09:30', NULL, 1, NULL, 8, 1, NULL),
(7, 'HCI 101 - DEMO A', 'Introduction to Human Computer Interaction', 6, 'Tuesday | 10:00 - 11:30', NULL, 2, 3.0, 14, 1, 40),
(8, 'Acctg 101 - DEMO A', 'Financial Accounting and Reporting', 4, 'Monday | 10:00 - 11:30', NULL, 2, 3.0, 1, 1, 40),
(9, 'AFM 101 - DEMO A', 'Advanced Finance', 4, 'Tuesday | 13:00 - 14:30', NULL, 2, 3.0, 4, 1, 40),
(10, 'BACC 1 - DEMO A', 'Basic Microeconomics', 4, 'Thursday | 10:00 - 11:30', NULL, 2, 3.0, 5, 1, 40),
(11, 'Comm 101 - DEMO A', 'Purposive Communication', 5, 'Monday | 13:00 - 14:30', NULL, 2, 3.0, 9, 1, 40),
(12, 'Ethics 101 - DEMO A', 'Ethics', 5, 'Wednesday | 13:00 - 14:30', NULL, 2, 3.0, 13, 1, 40),
(13, 'Hist 101 - DEMO A', 'Readings in Philippine History', 5, 'Friday | 13:00 - 14:30', NULL, 2, 3.0, 15, 1, 40),
(14, 'Math 101 - DEMO A', 'Mathematics in the Modern World', 6, 'Tuesday | 08:00 - 09:30', NULL, 2, 3.0, 17, 1, 40),
(15, 'Hum 101 - DEMO A', 'Art Appreciation', 6, 'Thursday | 13:00 - 14:30', NULL, 2, 3.0, 16, 1, 40),
(16, 'DEMO102', 'Demo computing laboratory', 2, 'Tuesday | 09:00 - 10:00', NULL, 2, 3.0, 11, 1, 40),
(17, 'DEMO103', 'Demo applied computing', 2, 'Thursday | 09:00 - 10:00', NULL, 2, 3.0, 12, 1, 40);

-- --------------------------------------------------------

--
-- Table structure for table `class_schedules`
--

CREATE TABLE `class_schedules` (
  `id` int(10) UNSIGNED NOT NULL,
  `class_id` int(10) UNSIGNED NOT NULL,
  `weekday` tinyint(3) UNSIGNED NOT NULL CHECK (`weekday` between 1 and 7),
  `starts` time NOT NULL,
  `ends` time NOT NULL,
  `room` varchar(100) NOT NULL
) ;

--
-- Dumping data for table `class_schedules`
--

INSERT INTO `class_schedules` (`id`, `class_id`, `weekday`, `starts`, `ends`, `room`) VALUES
(1, 8, 1, '10:00:00', '11:30:00', 'Demo room (not verified)'),
(2, 9, 2, '13:00:00', '14:30:00', 'Demo room (not verified)'),
(3, 10, 4, '10:00:00', '11:30:00', 'Demo room (not verified)'),
(4, 11, 1, '13:00:00', '14:30:00', 'Demo room (not verified)'),
(5, 12, 3, '13:00:00', '14:30:00', 'Demo room (not verified)'),
(6, 13, 5, '13:00:00', '14:30:00', 'Demo room (not verified)'),
(7, 7, 2, '10:00:00', '11:30:00', 'Demo room (not verified)'),
(8, 14, 2, '08:00:00', '09:30:00', 'Demo room (not verified)'),
(9, 15, 4, '13:00:00', '14:30:00', 'Demo room (not verified)'),
(10, 3, 1, '09:00:00', '10:00:00', 'Demo room (not verified)'),
(11, 16, 2, '09:00:00', '10:00:00', 'Demo room (not verified)'),
(12, 17, 4, '09:00:00', '10:00:00', 'Demo room (not verified)');

-- --------------------------------------------------------

--
-- Table structure for table `courses`
--

CREATE TABLE `courses` (
  `id` int(10) UNSIGNED NOT NULL,
  `course_name` varchar(100) NOT NULL,
  `description` varchar(255) NOT NULL DEFAULT ''
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `courses`
--

INSERT INTO `courses` (`id`, `course_name`, `description`) VALUES
(1, 'BSIT', ''),
(2, 'BSHRM', ''),
(3, 'BSHM', ''),
(4, 'BSCS', 'Computer Science'),
(5, 'BSCpE', 'Bachelor of Science in Computer Engineering'),
(6, 'BSECE', 'Bachelor of Science in Electronics Engineering'),
(7, 'BLIS', 'Bachelor of Library and Information Science'),
(8, 'BSCrim', 'Bachelor of Science in Criminology'),
(9, 'BSTM', 'Bachelor of Science in Tourism Management'),
(10, 'BSA', 'Bachelor of Science in Accountancy'),
(11, 'BSBA-FM', 'Bachelor of Science in Business Administration major in Financial Management'),
(12, 'BSBA-HRM', 'Bachelor of Science in Business Administration major in Human Resource Management'),
(13, 'BSBA-MM', 'Bachelor of Science in Business Administration major in Marketing Management'),
(14, 'BSCA', 'Bachelor of Science in Customs Administration'),
(15, 'BSMA', 'Bachelor of Science in Management Accounting'),
(16, 'BSREM', 'Bachelor of Science in Real Estate Management'),
(17, 'BSPsych', 'Bachelor of Science in Psychology'),
(18, 'BSSW', 'Bachelor of Science in Social Work'),
(19, 'BSMT', 'Bachelor of Science in Marine Transportation'),
(20, 'BA-PolSci', 'Bachelor of Arts in Political Science'),
(21, 'BA-Econ', 'Bachelor of Arts in Economics'),
(22, 'BA-ELS', 'Bachelor of Arts in English Language Studies'),
(23, 'BEEd', 'Bachelor of Elementary Education'),
(24, 'BECEd', 'Bachelor of Early Childhood Education'),
(25, 'BPEd', 'Bachelor of Physical Education'),
(26, 'BSEd-English', 'Bachelor of Secondary Education major in English'),
(27, 'BSEd-Filipino', 'Bachelor of Secondary Education major in Filipino');

-- --------------------------------------------------------

--
-- Table structure for table `curriculum_subjects`
--

CREATE TABLE `curriculum_subjects` (
  `id` int(10) UNSIGNED NOT NULL,
  `course_id` int(10) UNSIGNED NOT NULL,
  `class_id` int(10) UNSIGNED NOT NULL,
  `year_level` tinyint(3) UNSIGNED NOT NULL CHECK (`year_level` between 1 and 4),
  `prerequisite_class_id` int(10) UNSIGNED DEFAULT NULL,
  `semester` enum('first','second','summer') DEFAULT NULL,
  `subject_id` int(10) UNSIGNED NOT NULL,
  `prerequisite_subject_id` int(10) UNSIGNED DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `curriculum_subjects`
--

INSERT INTO `curriculum_subjects` (`id`, `course_id`, `class_id`, `year_level`, `prerequisite_class_id`, `semester`, `subject_id`, `prerequisite_subject_id`) VALUES
(1, 11, 11, 1, NULL, NULL, 9, NULL),
(2, 11, 12, 1, NULL, NULL, 13, NULL),
(3, 11, 13, 1, NULL, NULL, 15, NULL),
(4, 11, 15, 1, NULL, NULL, 16, NULL),
(5, 11, 14, 1, NULL, NULL, 17, NULL),
(6, 8, 11, 1, NULL, NULL, 9, NULL),
(7, 8, 12, 1, NULL, NULL, 13, NULL),
(8, 8, 13, 1, NULL, NULL, 15, NULL),
(9, 8, 15, 1, NULL, NULL, 16, NULL),
(10, 8, 14, 1, NULL, NULL, 17, NULL),
(11, 3, 11, 1, NULL, NULL, 9, NULL),
(12, 3, 12, 1, NULL, NULL, 13, NULL),
(13, 3, 13, 1, NULL, NULL, 15, NULL),
(14, 3, 15, 1, NULL, NULL, 16, NULL),
(15, 3, 14, 1, NULL, NULL, 17, NULL),
(16, 2, 11, 1, NULL, NULL, 9, NULL),
(17, 2, 12, 1, NULL, NULL, 13, NULL),
(18, 2, 13, 1, NULL, NULL, 15, NULL),
(19, 2, 15, 1, NULL, NULL, 16, NULL),
(20, 2, 14, 1, NULL, NULL, 17, NULL),
(21, 1, 11, 1, NULL, NULL, 9, NULL),
(22, 1, 12, 1, NULL, NULL, 13, NULL),
(23, 1, 13, 1, NULL, NULL, 15, NULL),
(24, 1, 15, 1, NULL, NULL, 16, NULL),
(25, 1, 14, 1, NULL, NULL, 17, NULL),
(26, 17, 11, 1, NULL, NULL, 9, NULL),
(27, 17, 12, 1, NULL, NULL, 13, NULL),
(28, 17, 13, 1, NULL, NULL, 15, NULL),
(29, 17, 15, 1, NULL, NULL, 16, NULL),
(30, 17, 14, 1, NULL, NULL, 17, NULL),
(31, 9, 11, 1, NULL, NULL, 9, NULL),
(32, 9, 12, 1, NULL, NULL, 13, NULL),
(33, 9, 13, 1, NULL, NULL, 15, NULL),
(34, 9, 15, 1, NULL, NULL, 16, NULL),
(35, 9, 14, 1, NULL, NULL, 17, NULL),
(64, 11, 8, 1, NULL, NULL, 1, NULL),
(65, 11, 10, 1, NULL, NULL, 5, NULL),
(66, 1, 4, 1, NULL, NULL, 6, NULL),
(67, 1, 5, 1, NULL, NULL, 7, NULL),
(68, 1, 3, 1, NULL, NULL, 10, NULL),
(69, 1, 16, 1, NULL, NULL, 11, NULL),
(70, 1, 7, 1, NULL, NULL, 14, NULL),
(71, 1, 6, 1, 5, NULL, 8, 7),
(72, 11, 9, 2, NULL, NULL, 4, NULL),
(73, 1, 17, 2, NULL, NULL, 12, NULL);

-- --------------------------------------------------------

--
-- Table structure for table `enrollments`
--

CREATE TABLE `enrollments` (
  `id` int(10) UNSIGNED NOT NULL,
  `student_id` int(10) UNSIGNED NOT NULL,
  `class_id` int(10) UNSIGNED NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `enrollments`
--

INSERT INTO `enrollments` (`id`, `student_id`, `class_id`) VALUES
(1, 1, 2),
(2, 3, 2),
(3, 4, 3),
(52, 5, 2),
(53, 5, 3),
(4, 5, 4),
(5, 5, 5),
(6, 5, 11),
(54, 5, 12),
(55, 5, 13),
(7, 6, 4),
(8, 6, 5),
(9, 6, 14),
(10, 7, 6),
(11, 7, 7),
(12, 7, 12),
(13, 8, 6),
(14, 8, 7),
(15, 8, 15),
(16, 9, 8),
(17, 9, 9),
(18, 9, 11),
(19, 10, 8),
(20, 10, 9),
(21, 10, 14),
(22, 11, 10),
(23, 11, 12),
(24, 11, 15),
(25, 12, 10),
(26, 12, 13),
(27, 12, 14),
(28, 13, 11),
(29, 13, 12),
(30, 13, 14),
(31, 14, 11),
(32, 14, 13),
(33, 14, 15),
(34, 15, 12),
(35, 15, 13),
(36, 15, 14),
(37, 16, 11),
(38, 16, 14),
(39, 16, 15),
(40, 17, 11),
(41, 17, 13),
(42, 17, 15),
(43, 18, 11),
(44, 18, 12),
(45, 18, 14),
(46, 19, 12),
(47, 19, 13),
(48, 19, 15),
(49, 20, 11),
(50, 20, 12),
(51, 20, 15);

-- --------------------------------------------------------

--
-- Table structure for table `enrollment_overrides`
--

CREATE TABLE `enrollment_overrides` (
  `student_id` int(10) UNSIGNED NOT NULL,
  `term_id` int(10) UNSIGNED NOT NULL,
  `max_units` decimal(5,1) NOT NULL CHECK (`max_units` > 0),
  `reason` varchar(150) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `grade_correction_requests`
--

CREATE TABLE `grade_correction_requests` (
  `id` int(10) UNSIGNED NOT NULL,
  `grade_period_id` int(10) UNSIGNED NOT NULL,
  `teacher_id` int(10) UNSIGNED NOT NULL,
  `reason` varchar(255) NOT NULL,
  `status` enum('pending','approved','rejected') NOT NULL DEFAULT 'pending',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `grade_records`
--

CREATE TABLE `grade_records` (
  `id` int(10) UNSIGNED NOT NULL,
  `enrollment_id` int(10) UNSIGNED NOT NULL,
  `period` enum('prelim','midterm','finals','legacy') NOT NULL,
  `exam_score` decimal(5,2) DEFAULT NULL,
  `quiz_score` decimal(5,2) DEFAULT NULL,
  `project_score` decimal(5,2) DEFAULT NULL,
  `attendance_score` decimal(5,2) DEFAULT NULL,
  `participation_score` decimal(5,2) DEFAULT NULL,
  `score` decimal(5,2) DEFAULT NULL,
  `recorded_by` int(10) UNSIGNED DEFAULT NULL,
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `locked_at` datetime DEFAULT NULL,
  `locked_by` int(10) UNSIGNED DEFAULT NULL,
  `legacy_source_id` int(10) UNSIGNED DEFAULT NULL,
  `draft_participation_score` decimal(5,2) DEFAULT NULL CHECK (`draft_participation_score` between 0 and 100)
) ;

--
-- Dumping data for table `grade_records`
--

INSERT INTO `grade_records` (`id`, `enrollment_id`, `period`, `exam_score`, `quiz_score`, `project_score`, `attendance_score`, `participation_score`, `score`, `recorded_by`, `updated_at`, `locked_at`, `locked_by`, `legacy_source_id`, `draft_participation_score`) VALUES
(1, 53, 'prelim', 100.00, 84.44, 90.00, 90.00, 90.00, 92.89, 2, '2026-11-26 16:57:40', NULL, NULL, NULL, NULL),
(2, 4, 'prelim', 79.00, 89.00, 90.00, 79.00, 100.00, 84.80, 3, '2026-11-27 02:16:09', NULL, NULL, NULL, NULL),
(3, 4, 'midterm', 76.00, 70.00, 90.00, 80.00, 100.00, 79.90, 3, '2026-11-27 02:18:01', NULL, NULL, NULL, NULL),
(4, 1, 'legacy', NULL, NULL, NULL, NULL, NULL, 98.00, NULL, '2026-11-25 04:07:51', NULL, NULL, 1, NULL),
(5, 2, 'legacy', NULL, NULL, NULL, NULL, NULL, 1.00, NULL, '2026-11-25 04:07:51', NULL, NULL, 2, NULL),
(6, 3, 'legacy', NULL, NULL, NULL, NULL, NULL, 90.00, 2, '2026-11-25 04:07:51', NULL, NULL, 3, NULL),
(7, 4, 'legacy', 80.00, 75.00, 90.00, 100.00, 100.00, 84.50, 3, '2026-11-26 15:26:32', NULL, NULL, 4, NULL),
(8, 5, 'legacy', NULL, NULL, NULL, NULL, NULL, 83.50, 3, '2026-11-25 16:32:42', NULL, NULL, 5, NULL),
(9, 6, 'legacy', NULL, NULL, NULL, NULL, NULL, 92.50, 5, '2026-11-25 16:32:42', NULL, NULL, 6, NULL),
(10, 7, 'legacy', 100.00, 75.00, 80.00, 70.00, 90.00, 86.50, 3, '2026-11-26 15:27:01', NULL, NULL, 7, NULL),
(11, 8, 'legacy', NULL, NULL, NULL, NULL, NULL, 90.00, 3, '2026-11-25 16:32:42', NULL, NULL, 8, NULL),
(12, 10, 'legacy', NULL, NULL, NULL, NULL, NULL, 88.00, 3, '2026-11-25 16:32:42', NULL, NULL, 9, NULL),
(13, 11, 'legacy', NULL, NULL, NULL, NULL, NULL, 97.00, 3, '2026-11-25 16:32:42', NULL, NULL, 10, NULL),
(14, 12, 'legacy', NULL, NULL, NULL, NULL, NULL, 81.00, 5, '2026-11-25 16:32:42', NULL, NULL, 11, NULL),
(15, 13, 'legacy', NULL, NULL, NULL, NULL, NULL, 95.50, 3, '2026-11-25 16:32:42', NULL, NULL, 12, NULL),
(16, 14, 'legacy', NULL, NULL, NULL, NULL, NULL, 79.50, 3, '2026-11-25 16:32:42', NULL, NULL, 13, NULL),
(17, 16, 'legacy', NULL, NULL, NULL, NULL, NULL, 77.00, 4, '2026-11-25 16:32:42', NULL, NULL, 14, NULL),
(18, 17, 'legacy', NULL, NULL, NULL, NULL, NULL, 86.00, 4, '2026-11-25 16:32:42', NULL, NULL, 15, NULL),
(19, 18, 'legacy', NULL, NULL, NULL, NULL, NULL, 95.00, 5, '2026-11-25 16:32:42', NULL, NULL, 16, NULL),
(20, 19, 'legacy', NULL, NULL, NULL, NULL, NULL, 84.00, 4, '2026-11-25 16:32:42', NULL, NULL, 17, NULL),
(21, 20, 'legacy', NULL, NULL, NULL, NULL, NULL, 93.00, 4, '2026-11-25 16:32:42', NULL, NULL, 18, NULL),
(22, 22, 'legacy', NULL, NULL, NULL, NULL, NULL, 91.50, 4, '2026-11-25 16:32:42', NULL, NULL, 19, NULL),
(23, 23, 'legacy', NULL, NULL, NULL, NULL, NULL, 75.50, 5, '2026-11-25 16:32:42', NULL, NULL, 20, NULL),
(24, 24, 'legacy', NULL, NULL, NULL, NULL, NULL, 84.50, 6, '2026-11-25 16:32:42', NULL, NULL, 21, NULL),
(25, 25, 'legacy', NULL, NULL, NULL, NULL, NULL, 98.00, 4, '2026-11-25 16:32:42', NULL, NULL, 22, NULL),
(26, 26, 'legacy', NULL, NULL, NULL, NULL, NULL, 82.00, 5, '2026-11-25 16:32:42', NULL, NULL, 23, NULL),
(27, 28, 'legacy', NULL, NULL, NULL, NULL, NULL, 80.00, 5, '2026-11-25 16:32:42', NULL, NULL, 24, NULL),
(28, 29, 'legacy', NULL, NULL, NULL, NULL, NULL, 89.00, 5, '2026-11-25 16:32:42', NULL, NULL, 25, NULL),
(29, 30, 'legacy', NULL, NULL, NULL, NULL, NULL, 98.00, 6, '2026-11-25 16:32:42', NULL, NULL, 26, NULL),
(30, 31, 'legacy', NULL, NULL, NULL, NULL, NULL, 87.50, 5, '2026-11-25 16:32:42', NULL, NULL, 27, NULL),
(31, 32, 'legacy', NULL, NULL, NULL, NULL, NULL, 96.50, 5, '2026-11-25 16:32:42', NULL, NULL, 28, NULL),
(32, 34, 'legacy', NULL, NULL, NULL, NULL, NULL, 94.00, 5, '2026-11-25 16:32:42', NULL, NULL, 29, NULL),
(33, 35, 'legacy', NULL, NULL, NULL, NULL, NULL, 78.00, 5, '2026-11-25 16:32:42', NULL, NULL, 30, NULL),
(34, 36, 'legacy', NULL, NULL, NULL, NULL, NULL, 87.00, 6, '2026-11-25 16:32:42', NULL, NULL, 31, NULL),
(35, 37, 'legacy', NULL, NULL, NULL, NULL, NULL, 76.00, 5, '2026-11-25 16:32:42', NULL, NULL, 32, NULL),
(36, 38, 'legacy', NULL, NULL, NULL, NULL, NULL, 85.00, 6, '2026-11-25 16:32:42', NULL, NULL, 33, NULL),
(37, 40, 'legacy', NULL, NULL, NULL, NULL, NULL, 83.50, 5, '2026-11-25 16:32:42', NULL, NULL, 34, NULL),
(38, 41, 'legacy', NULL, NULL, NULL, NULL, NULL, 92.50, 5, '2026-11-25 16:32:42', NULL, NULL, 35, NULL),
(39, 42, 'legacy', NULL, NULL, NULL, NULL, NULL, 76.50, 6, '2026-11-25 16:32:42', NULL, NULL, 36, NULL),
(40, 43, 'legacy', NULL, NULL, NULL, NULL, NULL, 90.00, 5, '2026-11-25 16:32:42', NULL, NULL, 37, NULL),
(41, 44, 'legacy', NULL, NULL, NULL, NULL, NULL, 74.00, 5, '2026-11-25 16:32:42', NULL, NULL, 38, NULL),
(42, 46, 'legacy', NULL, NULL, NULL, NULL, NULL, 97.00, 5, '2026-11-25 16:32:42', NULL, NULL, 39, NULL),
(43, 47, 'legacy', NULL, NULL, NULL, NULL, NULL, 81.00, 5, '2026-11-25 16:32:42', NULL, NULL, 40, NULL),
(44, 48, 'legacy', NULL, NULL, NULL, NULL, NULL, 90.00, 6, '2026-11-25 16:32:42', NULL, NULL, 41, NULL),
(45, 49, 'legacy', NULL, NULL, NULL, NULL, NULL, 79.50, 5, '2026-11-25 16:32:42', NULL, NULL, 42, NULL),
(46, 50, 'legacy', NULL, NULL, NULL, NULL, NULL, 88.50, 5, '2026-11-25 16:32:42', NULL, NULL, 43, NULL);

-- --------------------------------------------------------

--
-- Stand-in structure for view `grade_summary`
-- (See below for the actual view)
--
CREATE TABLE `grade_summary` (
`enrollment_id` int(10) unsigned
,`prelim` decimal(5,2)
,`midterm` decimal(5,2)
,`finals` decimal(5,2)
,`period_count` bigint(21)
,`locked_count` bigint(21)
,`overall` decimal(6,2)
,`legacy_score` decimal(5,2)
,`legacy_id` bigint(10) unsigned
);

-- --------------------------------------------------------

--
-- Table structure for table `grading_policies`
--

CREATE TABLE `grading_policies` (
  `term_id` int(10) UNSIGNED NOT NULL,
  `exam_weight` tinyint(3) UNSIGNED NOT NULL DEFAULT 40,
  `quiz_weight` tinyint(3) UNSIGNED NOT NULL DEFAULT 20,
  `project_weight` tinyint(3) UNSIGNED NOT NULL DEFAULT 25,
  `attendance_weight` tinyint(3) UNSIGNED NOT NULL DEFAULT 10,
  `participation_weight` tinyint(3) UNSIGNED NOT NULL DEFAULT 5
) ;

-- --------------------------------------------------------

--
-- Table structure for table `login_attempts`
--

CREATE TABLE `login_attempts` (
  `attempt_key` char(64) NOT NULL,
  `attempts` int(11) NOT NULL,
  `window_start` datetime NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `login_attempts`
--

INSERT INTO `login_attempts` (`attempt_key`, `attempts`, `window_start`) VALUES
('477d9f64244a7f8802a7420c5f1a61284f55ad262f7211bf8d99f71ec448df14', 1, '2026-12-04 18:59:25');

-- --------------------------------------------------------

--
-- Table structure for table `notifications`
--

CREATE TABLE `notifications` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `recipient_role` enum('student','teacher','staff','admin') NOT NULL,
  `recipient_id` int(10) UNSIGNED NOT NULL,
  `message` varchar(255) NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `read_at` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Stand-in structure for view `published_grade_summary`
-- (See below for the actual view)
--
CREATE TABLE `published_grade_summary` (
`enrollment_id` int(10) unsigned
,`prelim` decimal(5,2)
,`midterm` decimal(5,2)
,`finals` decimal(5,2)
,`period_count` bigint(21)
,`locked_count` bigint(21)
,`overall` decimal(6,2)
,`legacy_score` decimal(5,2)
,`legacy_id` bigint(10) unsigned
);

-- --------------------------------------------------------

--
-- Table structure for table `sections`
--

CREATE TABLE `sections` (
  `id` int(10) UNSIGNED NOT NULL,
  `name` varchar(100) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `sections`
--

INSERT INTO `sections` (`id`, `name`) VALUES
(1, 'Unassigned');

-- --------------------------------------------------------

--
-- Table structure for table `staff_accounts`
--

CREATE TABLE `staff_accounts` (
  `id` int(10) UNSIGNED NOT NULL,
  `name` varchar(100) NOT NULL,
  `username` varchar(50) NOT NULL,
  `email` varchar(100) DEFAULT NULL,
  `password_hash` varchar(255) NOT NULL,
  `role` enum('admin','teacher','staff') NOT NULL,
  `active` tinyint(1) NOT NULL DEFAULT 1,
  `session_version` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `avatar` mediumblob DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `staff_accounts`
--

INSERT INTO `staff_accounts` (`id`, `name`, `username`, `email`, `password_hash`, `role`, `active`, `session_version`, `avatar`) VALUES
(1, 'System Administrator', 'admin', NULL, '$2y$12$hXs./BcDhpjZ8hHLrCCd6eQ5U9HwU/BtXdn9/f5ZWGGHuxzlqNG.i', 'admin', 1, 0, NULL),
(2, 'Demo Teacher', 'teacher', NULL, '$2y$12$3DHgHUqv9D4aGlwDgR0Yje8s2P5YAOD6SJpWGJniiS34JlWFWV2dG', 'teacher', 1, 0, NULL),
(3, 'Alex Santos (Demo)', 'hcdc_teacher', NULL, '$2y$10$gt4v2uVPFXtgAaysqnjcFercdDpmDTpOTsGylj9O5/0RFcR18W4gq', 'teacher', 1, 5, NULL),
(4, 'Jamie Reyes (Demo)', 'demo_hcdc_teacher02', NULL, '$2y$12$waly2Gz7ZV1yhEQiioFyjO29vLog1fkjkj.pTGeGYr0Qo7uhxn.Mi', 'teacher', 1, 0, NULL),
(5, 'Morgan Cruz (Demo)', 'demo_hcdc_teacher03', NULL, '$2y$12$gJ9GCnb.p0cz1oomi8vLl.uIHyopSuPVmLy/90FK29tMa5/jahJce', 'teacher', 1, 0, NULL),
(6, 'Taylor Garcia (Demo)', 'demo_hcdc_teacher04', NULL, '$2y$12$G1VKgspq3f2r/XaYY6w.m.RbBjvvMcdocBLujm3AL1wvgw1wOLDaW', 'teacher', 1, 0, NULL),
(7, 'Dong Juan', 'Juan', NULL, '$2y$10$IF/ZYfRZvEwpiZO7VcEUpum9a0KP28brc/46r45E6eHx.7NdsWmi6', 'staff', 1, 0, NULL),
(8, 'Jose Santos', 'joe', 'jose@example.com', '$2y$10$HM0UAw3Vtf8YC6vhPEwHn.SZpY12RivWInFOgb8AoL9bQROCQBS2a', 'teacher', 1, 0, NULL);

-- --------------------------------------------------------

--
-- Table structure for table `students`
--

CREATE TABLE `students` (
  `id` int(10) UNSIGNED NOT NULL,
  `name` varchar(100) NOT NULL,
  `email` varchar(100) NOT NULL,
  `age` tinyint(3) UNSIGNED NOT NULL,
  `course_id` int(10) UNSIGNED NOT NULL,
  `address` varchar(255) NOT NULL,
  `contact_number` varchar(20) NOT NULL,
  `gender` enum('Male','Female','Other') NOT NULL,
  `invite_hash` char(64) DEFAULT NULL,
  `invite_expires` datetime DEFAULT NULL,
  `year_level` tinyint(3) UNSIGNED DEFAULT NULL CHECK (`year_level` between 1 and 4)
) ;

--
-- Dumping data for table `students`
--

INSERT INTO `students` (`id`, `name`, `email`, `age`, `course_id`, `address`, `contact_number`, `gender`, `invite_hash`, `invite_expires`, `year_level`) VALUES
(1, 'John Lester D. Defensor', 'john.defensor@hcdc.edu.ph', 23, 1, 'Davao City', '09123456789', 'Female', NULL, NULL, NULL),
(2, 'Tabigue1', 'Tabigue@gmail.com', 19, 2, 'Davao City', '09123445678', 'Male', NULL, NULL, NULL),
(3, 'Admin', 'Admin@gmail.com', 23, 3, 'Davao City', '0912345566', 'Male', NULL, NULL, NULL),
(4, 'Demo Student', 'student.demo@example.test', 20, 1, 'Demo address', '09000000000', 'Other', NULL, NULL, 1),
(5, 'Avery Mendoza (Demo)', 'hcdc.demo.student01@example.test', 18, 1, 'Demo address, Davao City', '09000000001', 'Other', NULL, NULL, 1),
(6, 'Bianca Flores (Demo)', 'hcdc.demo.student02@example.test', 19, 1, 'Demo address, Davao City', '09000000002', 'Female', NULL, NULL, 1),
(7, 'Cameron Lim (Demo)', 'hcdc.demo.student03@example.test', 20, 1, 'Demo address, Davao City', '09000000003', 'Male', NULL, NULL, 2),
(8, 'Dani Bautista (Demo)', 'hcdc.demo.student04@example.test', 21, 1, 'Demo address, Davao City', '09000000004', 'Female', NULL, NULL, 2),
(9, 'Eli Navarro (Demo)', 'hcdc.demo.student05@example.test', 22, 11, 'Demo address, Davao City', '09000000005', 'Other', NULL, NULL, 1),
(10, 'Frances Ramos (Demo)', 'hcdc.demo.student06@example.test', 18, 11, 'Demo address, Davao City', '09000000006', 'Female', NULL, NULL, 1),
(11, 'Gabriel Tan (Demo)', 'hcdc.demo.student07@example.test', 19, 11, 'Demo address, Davao City', '09000000007', 'Male', NULL, NULL, 2),
(12, 'Harper Aquino (Demo)', 'hcdc.demo.student08@example.test', 20, 11, 'Demo address, Davao City', '09000000008', 'Female', NULL, NULL, 2),
(13, 'Isabel Castillo (Demo)', 'hcdc.demo.student09@example.test', 21, 3, 'Demo address, Davao City', '09000000009', 'Other', NULL, NULL, 1),
(14, 'Jules Rivera (Demo)', 'hcdc.demo.student10@example.test', 22, 3, 'Demo address, Davao City', '09000000010', 'Female', NULL, NULL, 1),
(15, 'Kai Villanueva (Demo)', 'hcdc.demo.student11@example.test', 18, 3, 'Demo address, Davao City', '09000000011', 'Male', NULL, NULL, 1),
(16, 'Leah Morales (Demo)', 'hcdc.demo.student12@example.test', 19, 3, 'Demo address, Davao City', '09000000012', 'Female', NULL, NULL, 1),
(17, 'Mika Torres (Demo)', 'hcdc.demo.student13@example.test', 20, 9, 'Demo address, Davao City', '09000000013', 'Other', NULL, NULL, 1),
(18, 'Noel Santiago (Demo)', 'hcdc.demo.student14@example.test', 21, 4, 'Demo address, Davao City', '09000000014', 'Female', NULL, NULL, 1),
(19, 'Pia Valdez (Demo)', 'hcdc.demo.student15@example.test', 22, 8, 'Demo address, Davao City', '09000000015', 'Male', NULL, NULL, 1),
(20, 'Quinn Soriano (Demo)', 'hcdc.demo.student16@example.test', 18, 17, 'Demo address, Davao City', '09000000016', 'Female', NULL, NULL, 1);

-- --------------------------------------------------------

--
-- Table structure for table `student_accounts`
--

CREATE TABLE `student_accounts` (
  `id` int(10) UNSIGNED NOT NULL,
  `student_id` int(10) UNSIGNED NOT NULL,
  `username` varchar(50) NOT NULL,
  `password_hash` varchar(255) NOT NULL,
  `active` tinyint(1) NOT NULL DEFAULT 1,
  `session_version` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `avatar` mediumblob DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `student_accounts`
--

INSERT INTO `student_accounts` (`id`, `student_id`, `username`, `password_hash`, `active`, `session_version`, `avatar`) VALUES
(1, 4, 'student', '$2y$12$tR7wqX2p4b.MExDGsW4A6eswiSPVQ4dZaRfNGSeepfTnHMi6uG4ee', 1, 0, NULL),
(2, 5, 'demo_hcdc_student01', '$2y$12$mecTx2DOxAinJRB.XGu18eVpm6xS5eiNIo0A8MM.E6a5LVi0n8gtS', 1, 0, NULL),
(3, 6, 'demo_hcdc_student02', '$2y$12$ByZ2S4Aku8p/cbiHaCkgcur6A15JEK.IWCWGnuYmyn44Gz1qEuaGG', 1, 2, NULL),
(4, 7, 'demo_hcdc_student03', '$2y$10$bCFr3ZJxfGP/ewBRofOoOeKoMIVlYo/Cd/OmS8tjeTR5UEib4qpLq', 1, 1, NULL),
(5, 8, 'demo_hcdc_student04', '$2y$12$BXbc1uamfFNQCGM8O/Gkf.fMlufh5GNrhZL6rc57HJ9Rk9J7RGtmW', 1, 0, NULL),
(6, 9, 'demo_hcdc_student05', '$2y$12$sj7KWbJGIWRcisTW4FtcDeJNzSeC4gdbgF4pVO87V29stIyqnjXz.', 1, 0, NULL),
(7, 10, 'demo_hcdc_student06', '$2y$12$nnb9Kw/MnOJ.Spgbivxq7uFbGTGk7opfsUbFtJ/kwI9FBfpeJitUK', 1, 0, NULL),
(8, 11, 'demo_hcdc_student07', '$2y$12$lKElGNLMT59/VE9lkdLL6.UkYXeIPj7iubaRbIIXQcx2gKL6EZE9a', 1, 0, NULL),
(9, 12, 'demo_hcdc_student08', '$2y$12$WBITP6QylnW4XF4PvT.uo.6DNo6mkt8S8uStBStEaGPxUhsuiNane', 1, 0, NULL),
(10, 13, 'demo_hcdc_student09', '$2y$12$lF0PYhUv2Ku6acGLP9chw.XSueet8O4IBWa9w5AfEa3zoHnHQaVa6', 1, 0, NULL),
(11, 14, 'demo_hcdc_student10', '$2y$12$ApFMzpIw5JWDcIUqW0OgTOnH8YcqWBo23gxx3akFA9Tf8bBz.ZsGu', 1, 0, NULL),
(12, 15, 'demo_hcdc_student11', '$2y$12$2cuobjypWmlW5GhUhxvlEuSiFgPrhzid0zDRcpMY/hCzn0hJdzjwO', 1, 0, NULL),
(13, 16, 'demo_hcdc_student12', '$2y$12$cUVkGCwC/249A/utF8yXROJ.VUuifs1Eqi0dDtwye6YqubipcD3qS', 1, 0, NULL),
(14, 17, 'demo_hcdc_student13', '$2y$12$Y6pVNBMWO9bDb.NdbvQX5.DSrDA63.R189KwZTiEIainpTNnqYAzW', 1, 0, NULL),
(15, 18, 'demo_hcdc_student14', '$2y$12$AQ.MbVulPstiarm9nLXbzu9QKGpkkime6kOrbDqzR9PBGnIwVt5i2', 1, 0, NULL),
(16, 19, 'demo_hcdc_student15', '$2y$12$suBkGB9gBpDeFulvsnWb8eapColHB/S7UnQiIDqjOAKdC2NEyXVXC', 1, 0, NULL),
(17, 20, 'demo_hcdc_student16', '$2y$12$vEGYprU05eS3WlE2YiGtsOE/yUgjWLBJMnJe6uGn6N0sCMlbFJrhO', 1, 0, NULL);

-- --------------------------------------------------------

--
-- Table structure for table `subjects`
--

CREATE TABLE `subjects` (
  `id` int(10) UNSIGNED NOT NULL,
  `code` varchar(100) NOT NULL,
  `title` varchar(255) NOT NULL,
  `units` decimal(4,1) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `subjects`
--

INSERT INTO `subjects` (`id`, `code`, `title`, `units`) VALUES
(1, 'Acctg 101 - DEMO A', 'Financial Accounting and Reporting', 3.0),
(2, 'ADV102', 'Legacy grade subject — verify with registrar', NULL),
(3, 'ADV1021', 'Structure102', NULL),
(4, 'AFM 101 - DEMO A', 'Advanced Finance', 3.0),
(5, 'BACC 1 - DEMO A', 'Basic Microeconomics', 3.0),
(6, 'CC 101 - DEMO A', 'Introduction to Computing', NULL),
(7, 'CC 102 - DEMO A', 'Computer Programming 1', NULL),
(8, 'CC 103 - DEMO A', 'Computer Programming 2', NULL),
(9, 'Comm 101 - DEMO A', 'Purposive Communication', 3.0),
(10, 'DEMO101', 'Demo academic class', 3.0),
(11, 'DEMO102', 'Demo computing laboratory', 3.0),
(12, 'DEMO103', 'Demo applied computing', 3.0),
(13, 'Ethics 101 - DEMO A', 'Ethics', 3.0),
(14, 'HCI 101 - DEMO A', 'Introduction to Human Computer Interaction', 3.0),
(15, 'Hist 101 - DEMO A', 'Readings in Philippine History', 3.0),
(16, 'Hum 101 - DEMO A', 'Art Appreciation', 3.0),
(17, 'Math 101 - DEMO A', 'Mathematics in the Modern World', 3.0);

-- --------------------------------------------------------

--
-- Table structure for table `system_settings`
--

CREATE TABLE `system_settings` (
  `id` tinyint(3) UNSIGNED NOT NULL,
  `max_units` decimal(5,1) NOT NULL DEFAULT 24.0
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `system_settings`
--

INSERT INTO `system_settings` (`id`, `max_units`) VALUES
(1, 24.0);

-- --------------------------------------------------------

--
-- Structure for view `grade_summary`
--
DROP TABLE IF EXISTS `grade_summary`;

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `grade_summary`  AS SELECT `e`.`id` AS `enrollment_id`, max(case when `r`.`period` = 'prelim' then `r`.`score` end) AS `prelim`, max(case when `r`.`period` = 'midterm' then `r`.`score` end) AS `midterm`, max(case when `r`.`period` = 'finals' then `r`.`score` end) AS `finals`, count(case when `r`.`period` <> 'legacy' and `r`.`score` is not null then 1 end) AS `period_count`, count(case when `r`.`period` <> 'legacy' and `r`.`score` is not null and `r`.`locked_at` is not null then 1 end) AS `locked_count`, CASE WHEN count(case when `r`.`period` <> 'legacy' AND `r`.`score` is not null then 1 end) = 3 THEN round(avg(case when `r`.`period` <> 'legacy' and `r`.`score` is not null then `r`.`score` end),2) WHEN count(case when `r`.`period` <> 'legacy' AND `r`.`score` is not null then 1 end) = 0 THEN max(case when `r`.`period` = 'legacy' then `r`.`score` end) ELSE NULL END AS `overall`, max(case when `r`.`period` = 'legacy' then `r`.`score` end) AS `legacy_score`, max(case when `r`.`period` = 'legacy' then `r`.`legacy_source_id` end) AS `legacy_id` FROM (`enrollments` `e` left join `grade_records` `r` on(`r`.`enrollment_id` = `e`.`id`)) GROUP BY `e`.`id` ;

-- --------------------------------------------------------

--
-- Structure for view `published_grade_summary`
--
DROP TABLE IF EXISTS `published_grade_summary`;

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `published_grade_summary`  AS SELECT `e`.`id` AS `enrollment_id`, max(case when `r`.`period` = 'prelim' and `r`.`locked_at` is not null then `r`.`score` end) AS `prelim`, max(case when `r`.`period` = 'midterm' and `r`.`locked_at` is not null then `r`.`score` end) AS `midterm`, max(case when `r`.`period` = 'finals' and `r`.`locked_at` is not null then `r`.`score` end) AS `finals`, count(case when `r`.`period` <> 'legacy' and `r`.`score` is not null and `r`.`locked_at` is not null then 1 end) AS `period_count`, count(case when `r`.`period` <> 'legacy' and `r`.`score` is not null and `r`.`locked_at` is not null then 1 end) AS `locked_count`, CASE WHEN count(case when `r`.`period` <> 'legacy' AND `r`.`score` is not null AND `r`.`locked_at` is not null then 1 end) = 3 THEN round(avg(case when `r`.`period` <> 'legacy' and `r`.`score` is not null and `r`.`locked_at` is not null then `r`.`score` end),2) WHEN count(case when `r`.`period` <> 'legacy' AND `r`.`score` is not null then 1 end) = 0 THEN max(case when `r`.`period` = 'legacy' then `r`.`score` end) ELSE NULL END AS `overall`, CASE WHEN count(case when `r`.`period` <> 'legacy' AND `r`.`score` is not null then 1 end) = 0 THEN max(case when `r`.`period` = 'legacy' then `r`.`score` end) ELSE NULL END AS `legacy_score`, max(case when `r`.`period` = 'legacy' then `r`.`legacy_source_id` end) AS `legacy_id` FROM (`enrollments` `e` left join `grade_records` `r` on(`r`.`enrollment_id` = `e`.`id`)) GROUP BY `e`.`id` ;

--
-- Indexes for dumped tables
--

--
-- Indexes for table `academic_events`
--
ALTER TABLE `academic_events`
  ADD PRIMARY KEY (`id`),
  ADD KEY `term_id` (`term_id`),
  ADD KEY `idx_events_date` (`event_date`);

--
-- Indexes for table `academic_terms`
--
ALTER TABLE `academic_terms`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_term` (`academic_year`,`semester`);

--
-- Indexes for table `announcements`
--
ALTER TABLE `announcements`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `assessments`
--
ALTER TABLE `assessments`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_shared_assessment` (`class_id`,`period`,`category`,`title`,`shared_scope`),
  ADD KEY `idx_assessment_scope` (`class_id`,`period`,`grade_record_id`),
  ADD KEY `fk_assessment_grade_record` (`grade_record_id`);

--
-- Indexes for table `assessment_scores`
--
ALTER TABLE `assessment_scores`
  ADD PRIMARY KEY (`assessment_id`,`enrollment_id`),
  ADD KEY `enrollment_id` (`enrollment_id`);

--
-- Indexes for table `attendance_records`
--
ALTER TABLE `attendance_records`
  ADD PRIMARY KEY (`session_id`,`enrollment_id`),
  ADD KEY `enrollment_id` (`enrollment_id`);

--
-- Indexes for table `attendance_sessions`
--
ALTER TABLE `attendance_sessions`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `class_id` (`class_id`,`meeting_date`);

--
-- Indexes for table `audit_logs`
--
ALTER TABLE `audit_logs`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_audit_time` (`created_at`);

--
-- Indexes for table `classes`
--
ALTER TABLE `classes`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_offering` (`subject_id`,`term_id`,`section_id`),
  ADD KEY `idx_classes_teacher` (`teacher_id`),
  ADD KEY `fk_class_term` (`term_id`),
  ADD KEY `section_id` (`section_id`),
  ADD KEY `idx_classes_teacher_term` (`teacher_id`,`term_id`);

--
-- Indexes for table `class_schedules`
--
ALTER TABLE `class_schedules`
  ADD PRIMARY KEY (`id`),
  ADD KEY `class_id` (`class_id`,`weekday`,`starts`);

--
-- Indexes for table `courses`
--
ALTER TABLE `courses`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `course_name` (`course_name`);

--
-- Indexes for table `curriculum_subjects`
--
ALTER TABLE `curriculum_subjects`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_curriculum` (`course_id`,`class_id`),
  ADD UNIQUE KEY `uq_course_subject` (`course_id`,`subject_id`),
  ADD KEY `idx_curriculum_year` (`course_id`,`year_level`),
  ADD KEY `class_id` (`class_id`),
  ADD KEY `prerequisite_class_id` (`prerequisite_class_id`),
  ADD KEY `subject_id` (`subject_id`),
  ADD KEY `prerequisite_subject_id` (`prerequisite_subject_id`);

--
-- Indexes for table `enrollments`
--
ALTER TABLE `enrollments`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_enrollment` (`student_id`,`class_id`),
  ADD KEY `idx_enroll_class` (`class_id`);

--
-- Indexes for table `enrollment_overrides`
--
ALTER TABLE `enrollment_overrides`
  ADD PRIMARY KEY (`student_id`,`term_id`),
  ADD KEY `term_id` (`term_id`);

--
-- Indexes for table `grade_correction_requests`
--
ALTER TABLE `grade_correction_requests`
  ADD PRIMARY KEY (`id`),
  ADD KEY `grade_period_id` (`grade_period_id`),
  ADD KEY `teacher_id` (`teacher_id`),
  ADD KEY `idx_grade_corrections_status` (`status`,`created_at`);

--
-- Indexes for table `grade_records`
--
ALTER TABLE `grade_records`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_period` (`enrollment_id`,`period`),
  ADD UNIQUE KEY `legacy_source_id` (`legacy_source_id`),
  ADD KEY `recorded_by` (`recorded_by`),
  ADD KEY `fk_grade_lock_user` (`locked_by`),
  ADD KEY `idx_grade_period_lock` (`period`,`locked_at`);

--
-- Indexes for table `grading_policies`
--
ALTER TABLE `grading_policies`
  ADD PRIMARY KEY (`term_id`);

--
-- Indexes for table `login_attempts`
--
ALTER TABLE `login_attempts`
  ADD PRIMARY KEY (`attempt_key`);

--
-- Indexes for table `notifications`
--
ALTER TABLE `notifications`
  ADD PRIMARY KEY (`id`),
  ADD KEY `recipient_role` (`recipient_role`,`recipient_id`,`read_at`);

--
-- Indexes for table `sections`
--
ALTER TABLE `sections`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `name` (`name`);

--
-- Indexes for table `staff_accounts`
--
ALTER TABLE `staff_accounts`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `username` (`username`),
  ADD UNIQUE KEY `uq_staff_email` (`email`),
  ADD KEY `idx_staff_role` (`role`,`active`);

--
-- Indexes for table `students`
--
ALTER TABLE `students`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `email` (`email`),
  ADD UNIQUE KEY `invite_hash` (`invite_hash`),
  ADD KEY `idx_student_name` (`name`),
  ADD KEY `course_id` (`course_id`);

--
-- Indexes for table `student_accounts`
--
ALTER TABLE `student_accounts`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `student_id` (`student_id`),
  ADD UNIQUE KEY `username` (`username`);

--
-- Indexes for table `subjects`
--
ALTER TABLE `subjects`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `code` (`code`);

--
-- Indexes for table `system_settings`
--
ALTER TABLE `system_settings`
  ADD PRIMARY KEY (`id`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `academic_events`
--
ALTER TABLE `academic_events`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `academic_terms`
--
ALTER TABLE `academic_terms`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- AUTO_INCREMENT for table `announcements`
--
ALTER TABLE `announcements`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `assessments`
--
ALTER TABLE `assessments`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=8;

--
-- AUTO_INCREMENT for table `attendance_sessions`
--
ALTER TABLE `attendance_sessions`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `audit_logs`
--
ALTER TABLE `audit_logs`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=22;

--
-- AUTO_INCREMENT for table `classes`
--
ALTER TABLE `classes`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=18;

--
-- AUTO_INCREMENT for table `class_schedules`
--
ALTER TABLE `class_schedules`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `courses`
--
ALTER TABLE `courses`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=28;

--
-- AUTO_INCREMENT for table `curriculum_subjects`
--
ALTER TABLE `curriculum_subjects`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=74;

--
-- AUTO_INCREMENT for table `enrollments`
--
ALTER TABLE `enrollments`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=56;

--
-- AUTO_INCREMENT for table `grade_correction_requests`
--
ALTER TABLE `grade_correction_requests`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `grade_records`
--
ALTER TABLE `grade_records`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `notifications`
--
ALTER TABLE `notifications`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `sections`
--
ALTER TABLE `sections`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT for table `staff_accounts`
--
ALTER TABLE `staff_accounts`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=9;

--
-- AUTO_INCREMENT for table `students`
--
ALTER TABLE `students`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `student_accounts`
--
ALTER TABLE `student_accounts`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=18;

--
-- AUTO_INCREMENT for table `subjects`
--
ALTER TABLE `subjects`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=18;

--
-- Constraints for dumped tables
--

--
-- Constraints for table `academic_events`
--
ALTER TABLE `academic_events`
  ADD CONSTRAINT `academic_events_ibfk_1` FOREIGN KEY (`term_id`) REFERENCES `academic_terms` (`id`);

--
-- Constraints for table `assessments`
--
ALTER TABLE `assessments`
  ADD CONSTRAINT `assessments_ibfk_1` FOREIGN KEY (`class_id`) REFERENCES `classes` (`id`),
  ADD CONSTRAINT `fk_assessment_grade_record` FOREIGN KEY (`grade_record_id`) REFERENCES `grade_records` (`id`);

--
-- Constraints for table `assessment_scores`
--
ALTER TABLE `assessment_scores`
  ADD CONSTRAINT `assessment_scores_ibfk_1` FOREIGN KEY (`assessment_id`) REFERENCES `assessments` (`id`),
  ADD CONSTRAINT `assessment_scores_ibfk_2` FOREIGN KEY (`enrollment_id`) REFERENCES `enrollments` (`id`);

--
-- Constraints for table `attendance_records`
--
ALTER TABLE `attendance_records`
  ADD CONSTRAINT `attendance_records_ibfk_1` FOREIGN KEY (`session_id`) REFERENCES `attendance_sessions` (`id`),
  ADD CONSTRAINT `attendance_records_ibfk_2` FOREIGN KEY (`enrollment_id`) REFERENCES `enrollments` (`id`);

--
-- Constraints for table `attendance_sessions`
--
ALTER TABLE `attendance_sessions`
  ADD CONSTRAINT `attendance_sessions_ibfk_1` FOREIGN KEY (`class_id`) REFERENCES `classes` (`id`);

--
-- Constraints for table `classes`
--
ALTER TABLE `classes`
  ADD CONSTRAINT `classes_ibfk_1` FOREIGN KEY (`teacher_id`) REFERENCES `staff_accounts` (`id`),
  ADD CONSTRAINT `classes_ibfk_2` FOREIGN KEY (`subject_id`) REFERENCES `subjects` (`id`),
  ADD CONSTRAINT `classes_ibfk_3` FOREIGN KEY (`section_id`) REFERENCES `sections` (`id`),
  ADD CONSTRAINT `fk_class_term` FOREIGN KEY (`term_id`) REFERENCES `academic_terms` (`id`);

--
-- Constraints for table `class_schedules`
--
ALTER TABLE `class_schedules`
  ADD CONSTRAINT `class_schedules_ibfk_1` FOREIGN KEY (`class_id`) REFERENCES `classes` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `curriculum_subjects`
--
ALTER TABLE `curriculum_subjects`
  ADD CONSTRAINT `curriculum_subjects_ibfk_1` FOREIGN KEY (`course_id`) REFERENCES `courses` (`id`),
  ADD CONSTRAINT `curriculum_subjects_ibfk_2` FOREIGN KEY (`class_id`) REFERENCES `classes` (`id`),
  ADD CONSTRAINT `curriculum_subjects_ibfk_3` FOREIGN KEY (`prerequisite_class_id`) REFERENCES `classes` (`id`),
  ADD CONSTRAINT `curriculum_subjects_ibfk_4` FOREIGN KEY (`subject_id`) REFERENCES `subjects` (`id`),
  ADD CONSTRAINT `curriculum_subjects_ibfk_5` FOREIGN KEY (`prerequisite_subject_id`) REFERENCES `subjects` (`id`);

--
-- Constraints for table `enrollments`
--
ALTER TABLE `enrollments`
  ADD CONSTRAINT `enrollments_ibfk_1` FOREIGN KEY (`student_id`) REFERENCES `students` (`id`),
  ADD CONSTRAINT `enrollments_ibfk_2` FOREIGN KEY (`class_id`) REFERENCES `classes` (`id`);

--
-- Constraints for table `enrollment_overrides`
--
ALTER TABLE `enrollment_overrides`
  ADD CONSTRAINT `enrollment_overrides_ibfk_1` FOREIGN KEY (`student_id`) REFERENCES `students` (`id`),
  ADD CONSTRAINT `enrollment_overrides_ibfk_2` FOREIGN KEY (`term_id`) REFERENCES `academic_terms` (`id`);

--
-- Constraints for table `grade_correction_requests`
--
ALTER TABLE `grade_correction_requests`
  ADD CONSTRAINT `grade_correction_requests_ibfk_1` FOREIGN KEY (`grade_period_id`) REFERENCES `grade_records` (`id`),
  ADD CONSTRAINT `grade_correction_requests_ibfk_2` FOREIGN KEY (`teacher_id`) REFERENCES `staff_accounts` (`id`);

--
-- Constraints for table `grade_records`
--
ALTER TABLE `grade_records`
  ADD CONSTRAINT `fk_grade_lock_user` FOREIGN KEY (`locked_by`) REFERENCES `staff_accounts` (`id`),
  ADD CONSTRAINT `grade_records_ibfk_1` FOREIGN KEY (`enrollment_id`) REFERENCES `enrollments` (`id`),
  ADD CONSTRAINT `grade_records_ibfk_2` FOREIGN KEY (`recorded_by`) REFERENCES `staff_accounts` (`id`);

--
-- Constraints for table `grading_policies`
--
ALTER TABLE `grading_policies`
  ADD CONSTRAINT `grading_policies_ibfk_1` FOREIGN KEY (`term_id`) REFERENCES `academic_terms` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `students`
--
ALTER TABLE `students`
  ADD CONSTRAINT `students_ibfk_1` FOREIGN KEY (`course_id`) REFERENCES `courses` (`id`);

--
-- Constraints for table `student_accounts`
--
ALTER TABLE `student_accounts`
  ADD CONSTRAINT `student_accounts_ibfk_1` FOREIGN KEY (`student_id`) REFERENCES `students` (`id`) ON DELETE CASCADE;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
