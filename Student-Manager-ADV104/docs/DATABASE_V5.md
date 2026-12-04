# V5 schema notes
V4.1 is the migration baseline. The 12 original tables are retained; the previous `grade_summary` remains for teacher/admin use. `published_grade_summary` exposes only locked periods (or legacy overall when no period exists). `grade_assessments` retains V4 individual data and gradebook snapshots; it now also supports project snapshots. New relational structures:

| Table | Purpose |
|---|---|
| subjects | Stable catalog, unique code; class title/units retained as offering snapshots |
| sections | Named section identity |
| class_schedules | Structured weekday/time/room, FK to class |
| grading_policies | One optional term policy, totals 100%; frozen by PHP once used |
| assessments | Class/period/category definition and maximum |
| assessment_scores | One earned score per enrollment and assessment |
| gradebook_participation | One participation percentage per enrollment and period, including incomplete drafts |
| attendance_sessions | Class meeting date and grading period |
| attendance_records | Student enrollment's status at a meeting |
| system_settings | Default enrollment unit limit |
| enrollment_overrides | Admin-approved per-student/term unit cap |
| academic_events | Dated calendar events |
| announcements | Role or all-account announcements |
| notifications | Per-account notice and read status |
| grade_correction_requests | Teacher request, reason and admin decision |
| login_attempts | Time-bounded login throttle counters |

`classes.subject_id`, `classes.section_id`, `classes.capacity` are added. Unique offering key is subject + term + section. `curriculum_subjects` includes subject and prerequisite-subject references and optional semester, retaining the original class references for compatibility. Account avatar images are validated and stored in account BLOB columns, never executed. Existing foreign keys preserve academic history. Some invariants (score ≤ maximum, teacher ownership, matching enrollment and assessment class, schedule conflicts, term policy immutability, role-based mutation) are enforced by PHP in transactions rather than database triggers. Old versions must not write to the new database.
