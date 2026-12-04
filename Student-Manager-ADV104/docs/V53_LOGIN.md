# V5.3 — Automatic role detection

This targeted update preserves V5.2 functionality, numbered pagination, frontend design and role permissions. It removes the account type selector from sign-in. The same form accepts an email address or username plus password. PHP searches both account tables using prepared statements, verifies the stored password hash and active status, and creates a session using the role from the database. An ambiguous identifier is denied instead of choosing an account by priority. Existing duplicate usernames across tables must be resolved by an administrator or users can use their distinct email addresses. The application checks cross-table identifier collisions when creating or editing records; the login check remains fail-closed even if manual database changes introduce a collision. Each table still has its own uniqueness constraints, not a cross-table database constraint.

## Installation for existing V5/V5.1/V5.2
1. Back up your database and current application folder.
2. Select your existing database in phpMyAdmin (normally student_management_ws101). Import `database/upgrade_v53_login.sql`. This adds a nullable staff email column and unique index; no passwords or academic records are changed. Do not import the full installation SQL into an existing database.
3. Extract V5.3 into htdocs (or apply the supplied patch to V5.2). If using a new folder copy your previous config/database.php. Use the updated files together.
4. Start Apache and MySQL and open http://localhost/Student-Manager-WS101-V5.3/ (or your patched V5.2 URL).
5. Sign in using your existing admin username/password. Under Staff accounts, edit administrators, teachers and enrollment staff and enter their actual unique email addresses. The password field can remain blank; the existing hash is retained. Students can already use the email in their student record, provided their account is activated. Username login remains supported for all roles. No email addresses are guessed or assigned by the migration.

## Verification
PHP syntax validation and all existing standalone tests passed. The new fixture-based test `php tests/v53_login_test.php` passed username/email lookups for all four roles, database role selection despite forged POST role, session regeneration, disabled/unknown accounts, wrong passwords, duplicate identifiers, malformed input and login throttling. A local HTTP GET of the login page returned the identifier/password fields and CSRF token, with no account type selector. These are not live database tests. PDO MySQL and a MySQL/MariaDB server were unavailable in the editing environment.

## Local checks (not yet run)
- Import migration in a test copy, confirm existing accounts and grades remain unchanged.
- Log in with existing admin username; add unique email without changing password; log out and log in with email.
- Repeat with teacher, enrollment staff and student accounts; verify each sees only its authorized dashboard and pages.
- Try wrong passwords, disabled accounts, direct restricted URLs, and attempts to save a duplicate identifier.
- Confirm student activation and remembered identifier still work. Confirm repeated migration import on the test copy is safe.
- Confirm teacher gradebook, locked grades, enrollment and pagination are unchanged.

Throttling retains the existing 8 attempts per identifier/IP and 60 per IP per 15-minute window. Username and email are separate identifiers for that limit. Existing password hashes are retained, not reset. Staff email is optional for compatibility; users without an email configured must use username. The migration is required before using the new email and staff-account management functionality.
