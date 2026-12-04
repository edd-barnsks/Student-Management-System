# V5.6 – UI simplification

Base: V5.5. No SQL changes, no migration required. Existing V5.4 consolidated database remains compatible. Back up your current project; copy the patch paths over the same files in your project, or extract the full project and copy your existing config/database.php if customized. Reload with Ctrl+F5.

- Sidebar: native expandable groups; the current page's group always opens, with other groups remembered locally. Inline SVG outline icons; no external library.
- Administration: shared CRUD modules (students, staff, classes, subjects, sections, schedules, programs, terms, curriculum) use Add/Edit dialogs and three-dot row action menus. Editing fetches the existing record via its existing GET route; validation stays on the server. Calendar and announcement creation also use dialogs.
- Student accounts: activation, enable/disable and password reset in the action menu; separate password dialog. Ten rows by default.
- Profile: top-right account dropdown with My account and Sign out. Existing sign-out POST and CSRF token retained.
- Forms, filters, status text/color, sticky headers, and flash/toast presentation standardized. Errors remain visible inline; activation codes never auto-dismiss on the same page.
- Pagination: 10/20/50 on database-paged lists and longer local lists; filters preserved on size changes, page resets to first. The gradebook may omit larger page sizes to respect PHP max_input_vars and avoid incomplete score submissions. Printable registration and reports are unaffected. Delete prompts replace the visible checkbox with JavaScript, but the original server confirmation and CSRF checks remain; without JavaScript the checkbox remains visible. Grade submission confirmations are unchanged.

## Testing
All PHP syntax and existing PHP test scripts, new page-size/status tests, 256 grade summary fixture comparisons, JavaScript syntax, and Chromium interactions using actual PHP-rendered fixture pages passed. Browser test covered staff add/edit modal, cancel deletion, account dropdown, student password modal, sidebar disclosure, 10/50 record fixtures, light theme and mobile modal. HTTP navigation is blocked in Chromium in this environment, so HTML was injected into the browser with the project's CSS and JS. No live MySQL PDO driver/server was available; live login, database writes, and complete navigation must be tested locally. Database scripts are byte-identical to V5.5. No new functionality outside approved UI scope.

## Local smoke tests
1. Open admin; expand/collapse sidebar groups and refresh. Verify correct current group stays open.
2. Add/edit staff or a student; check invalid inputs show errors; close or cancel. Confirm role restrictions still apply.
3. Open a row action menu; cancel deletion, then confirm only on a disposable demo record.
4. Change list size to 10/20/50; search and move between pages; verify no duplicates or missing records.
5. Reset a demo student password; issue an activation code only for an unactivated test student. Check the code remains visible until dismissed or navigation.
6. Sign in as each role; verify profile dropdown/sign out, and authorized navigation only.
7. Use gradebook and attendance with multiple page sizes; save and verify the correct page, check locking and submissions on test records.
8. Check desktop, tablet and mobile in both themes, scrolling long tables and checking sticky headings.
