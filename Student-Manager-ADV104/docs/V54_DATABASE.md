# V5.4 database consolidation

## Compatibility and installation

Target: the bundled Student Manager WS101 V5.3 schema (including `upgrade_v53_login.sql`). The current live database has not been inspected; the screenshot only established object names. Test on a separate database before using it with real academic records. Requires MySQL/MariaDB with InnoDB, stored procedures, generated columns, and CHECK constraints (the existing application already uses CHECK constraints). Use a migration account with ALTER, CREATE, DROP, CREATE ROUTINE, EXECUTE, CREATE VIEW and necessary DML privileges. XAMPP's local administrative account normally has these.

1. Back up the complete existing database (structure, data, views and any custom routines/triggers). Close all application sessions; no other process should write during migration. Keep the V5.3 website and backup together.
2. Restore the backup to a separate test database. In phpMyAdmin make sure the selected database is the TEST copy. Check `SHOW CREATE VIEW grade_summary` and `SHOW CREATE VIEW published_grade_summary` to ensure the views do not reference the original schema. If they do, correct the copied view definitions before proceeding. Do not import a dump with `USE` or `CREATE DATABASE` directives that redirect to the original.
3. Import `database/upgrade_v54.sql` once. It checks the expected source tables and staff email column; preserves period primary keys by renaming the table; verifies copied values, counts and both views before dropping the three source tables. The routine is temporary and removed after the call. MySQL DDL auto-commits: if any step fails, restore the untouched backup to the test DB and diagnose; do not rerun on a partial schema. Do not use V5.3 code on a V5.4 database.
4. Run `database/verify_v54.sql` (read-only). Expected: 25 base tables, 2 views, no old grading tables, zero invalid snapshots and zero orphan correction requests. If you have extra custom tables/views the counts may differ. Review EXPLAIN results locally; they are not benchmark claims.
5. Extract V5.4 into htdocs; configure `config/database.php` to use the test database. Sign in with your existing accounts. Test the workflow checklist below. After successful tests, repeat the backup/migration procedure on the original database with a fresh backup and point V5.4 at it. Do not import the fresh installation or demonstration SQL into an existing database.
6. Rollback: stop V5.4, restore the full pre-upgrade backup into an empty database (not on top of the partially migrated schema), and point the original V5.3 code at it. Changes made after the backup will not be in that restored version. Retain copies of both databases if a rollback is needed.

## Data dictionary changes

| Object | Role |
|---|---|
| grade_records | One row per enrollment and grading period, plus an optional legacy overall record. `score` is null for participation-only drafts. `draft_participation_score` preserves unsummarized gradebook input separately from `participation_score` (the saved grade calculation). `legacy_source_id` retains the original historical grade ID. `locked_at`, `locked_by`, and `recorded_by` retain the previous semantics. Existing period IDs remain unchanged. |
| assessments | Shared definitions use `grade_record_id IS NULL`. Saved individual assessment definitions and calculation snapshots use `grade_record_id` pointing to the exact grade record. `shared_scope` is generated and maintains uniqueness of shared definitions only. Existing shared IDs are unchanged; former raw snapshots receive new assessment IDs. |
| assessment_scores | Earned marks for shared and saved private snapshot definitions. Primary key remains assessment ID + enrollment ID. A snapshot's enrollment is checked by the migration and scoped backend writer. |
| grade_correction_requests | Existing `grade_period_id` column now references `grade_records.id` through the InnoDB rename; original correction links preserved. |
| grade_summary | All completed periods, including private drafts, and the legacy overall fallback. |
| published_grade_summary | Only locked periods; legacy fallback only if no computed periods exist. Incomplete participation alone does not suppress legacy grades or count as a period. |

Removed physical tables: `grades`, `grade_assessments`, `gradebook_participation`. Renamed: `grade_periods` to `grade_records`. The remaining 22 business tables are unchanged, including the separate student and staff account tables. Existing class code/title/unit fields and curriculum references are preserved as compatibility/historical fields; their removal would require broader migration and decisions about historical snapshots.

## Query changes

- Both grade summary views now aggregate a single join of enrollments to grade_records rather than joining separate legacy/period tables. Published summary uses conditional aggregation instead of repeated correlated existence checks.
- Shared assessment reads explicitly filter out private snapshot definitions. Added `(class_id, period, grade_record_id)` index; existing relevant keys are retained.
- Participation values and grade existence checks no longer require a separate table. Incomplete rows are excluded from computed-grade checks and policy/assessment freezes. Enrollment deletion still checks all academic records.
- Snapshot writes are batched in the existing authorized transaction, with exact title/category mapping and no assumptions about contiguous auto-increment IDs. Saved snapshot definitions intentionally retain the values used in the computation, rather than showing mutable live gradebook marks as historical grades. This may add definition rows; fewer tables is not the same as fewer records or guaranteed faster execution.
- No CSS/JS or interface markup changes. No new features, grading weights, role permissions or account changes.

## Verification performed

All previous CLI PHP tests plus the new snapshot helper fixture test passed. `tests/v54_views_test.py` compares the old and new SQL view SELECTs using SQLite fixtures: 128 enrollments each for internal and published summaries (256 comparisons), including missing periods, participation-only rows, drafts, locked periods, legacy fallback and zero scores. This tests result semantics, not MySQL DDL or migration syntax. PHP and JS syntax checked. No live MySQL/MariaDB server or PDO MySQL driver in the build environment; migration execution, actual foreign key behavior, authenticated workflows, and speed measurements remain unverified.

## Local regression checklist (record actual outcomes)

- Compare before/after table counts and grade summaries; compare several historical grades and raw marks. Check correction-request foreign keys and existing lock times.
- Login as admin, teacher, staff and student using username/email; verify unchanged permissions, dashboards, and pagination.
- Teacher: open an existing individual grade, verify the exact marks and grade, save a draft, then submit. Verify submitted grade cannot be edited/deleted.
- Teacher: use class-wide gradebook, add a shared assessment in a new ungraded period, save incomplete marks and participation, then complete and calculate; ensure attendance and participation-only rows do not count as a completed grade. Test zero marks, CSV import/export, bulk submit and lock.
- Student: confirm private drafts and snapshots are not shown; view published grade and breakdown. Staff: read only published summary. Admin: verify correction approval reopens the grade and resubmission works.
- Test enrollment, prerequisite checks, repeat enrollment, blocked removal of graded/partial-score enrollment and registration document.
- Test backup and restore. Run EXPLAIN before/after on equivalent datasets and record results; do not claim faster execution without measurements.
