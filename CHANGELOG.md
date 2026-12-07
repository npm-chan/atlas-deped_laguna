# ATLAS update – Phase 0 + Smart Scheduling Engine + UI Refresh (v2)

## Phase 4 – SQLite & SQL Migration + Complete Database Restoration
- **SQLite Database Integration**:
  - Imported and restored full production dataset from `edusched-database-2026-11-11.sqlite` (71 teachers, 48 sections, 61 subjects, 7 rooms, 3 school years, 3 terms, bell break groups, and section-period configurations).
  - Bundled initial database as `atlas/js/00-initial-database.js` (`INITIAL_SQLITE_DATABASE`) and cached in Service Worker (`atlas-v41`).
  - Stored offline database in SQLite store `edusched:data:sqlite:v1`.
- **SQL & SQLite Backup / Restore UI**:
  - Replaced all JSON-specific backup and restore buttons, inputs, and descriptions with SQL (`.sql`) and SQLite (`.sqlite` / `.db`).
  - Added "⬇ Export Database (SQL)" producing valid, portable SQLite transaction DDL & DML scripts (`app_meta`, `app_snapshot`, and relational tables `teachers`, `sections`, `subjects`, `rooms`, `school_years`, `terms`, `schedules`).
  - Added "⬇ Export SQLite Database (.sqlite)" for direct SQLite database backup downloads.
  - Added "⬆ Import Database (SQL / SQLite)" supporting both SQL text files and SQLite binary files.
  - Added "Import Teacher Loads (SQL)" supporting SQL scripts.
- **Service Worker & Local Server**:
  - Bumped cache to `atlas-v41` including `00-initial-database.js`.
  - Configured `run-localhost.ps1` to serve `.sqlite`, `.db`, and `.sql` with proper MIME types.

## How to test
Install Node.js, then in this folder run:  `node tests/run-all.js`
(16 checks: zero-conflict generation on 6 sample schools, one-teacher-per-subject, load caps,
scoped regeneration, regenerating twice, Auto-Fix, teacher lunch, manual edits.)

## Scheduling engine (now js/06-scheduler-engine.js)
- Every (section, subject) is one decision with one teacher for the whole week.
- Constraint search (most-constrained-first, forward checking, backtracking, restarts,
  min-conflicts repair) instead of the greedy pass + shuffles.
- Searches teacher choices AND each section's subject rotation together (SECTION_ROTATION_OFFSET, saved per term).
- Respects teachers booked in grades not being regenerated, manual edits, and teacher lunch windows.
- Retries automatically with new random seeds before showing anything.
- Friday: Homeroom Guidance opens the day for every section; other subjects rotate (new schedules only).
- HGP can be taught by any teacher assigned to the grade.
- Rotation warnings are no longer raised where they are mathematically unavoidable.

## UI behaviour
- No conflict banners on Dashboard / Teachers / sidebar. Class Schedule shows a calm
  "conflict-free" note, or, only if something truly could not be placed, a Regenerate button.
- Progress overlay while generating.

## ATLAS AI
- Answers offline from your real data: why classes are unplaced, teacher shortages, heaviest loads, regenerate on request.
- Online model receives richer anonymized context.

## Fixes
- Removed duplicate openSectionViewModal (the dead copy displayed blank subjects).
- esc() now escapes > and '.
- run-localhost.ps1 serves all icons; service worker cache v22 precaches maskable icons and favicon.


## Phase 3 – UI refresh (style.css "UI REFRESH v2", index.html, js/16-tour-startup.js)
- Persistent sidebar on screens >= 1200px; drawer menu kept for tablets/phones.
- Calmer top bar (quiet chips; extras hide on smaller screens), design tokens, refined buttons/inputs/cards,
  visible keyboard focus, skip-to-content link, aria-current on the active menu item.
- Class Schedule: the timetable now comes first; CSV import/export is a collapsible panel below it.
- Phones: data tables become labeled cards, the timetable becomes per-time cards (no clipped text),
  modals become bottom sheets, bigger touch targets, compact top bar.
- Fixed: teacher-card checkbox overlapped the name; empty teacher status printed "undefined";
  teacher names/roles are now HTML-escaped.

## Engine hardening found during testing
- FIXED: after retries the schedule could be paired with the wrong timetable layout (shared-object bug).
- Smarter starting layout: sections' subject rotations are chosen so teacher demand is spread across the day
  and peers stay different on every day's subject count. Typical schools now solve in under 1 second
  (previously 3-14 s), including tight-capacity schools.
- Random restarts when the layout search stalls; retries use shorter budgets.
- Regression suite now has 16 checks incl. a forced-retry check; passes under 4x CPU contention.
- Tools: tests/shots.js (screenshots), tests/seeds.js (seed sweep), tests/prof.js (profiling).

## Phase 2 – data safety and speed
- Cloud storage format: the shared workspace is now saved as one JSON string (format "json-v2") instead of a
  deeply nested Firestore map, which could hit Firestore's 1 MiB and ~40,000-index-entry document limits as
  schedules grow. Only if the JSON exceeds ~700 KB is it split across documents in /shared/atlas/appChunks
  (committed last, with a revision check so a half-finished write from another device is never read).
  Old nested documents are still readable; the first save upgrades them. Sync Center shows size/parts.
  Note: devices still running the previous ATLAS version cannot read the new format until they update.
- Page drawing: renderAll 500 ms -> ~50 ms on a 40-section school (Reports only draws while open; the
  assignment table is built once per draw instead of once per teacher: Reports 404 ms -> 19 ms, identical output).
- Security: teacher names in timetable cells, break/lunch labels and ~20 other fields are now HTML-escaped.
  tests/xss.js feeds hostile names through every page and modal: 0 injections (previously the schedule ran them).
- tests: cloud.js (11 checks against a fake Firestore), xss.js, equiv.js (HTML identical before/after), perf.js.

## Phase 4 – code structure
- script.js (11,000 lines) is now 16 ordered files in js/ (see js/README.md). Verified lossless: the pieces join
  back to the original byte for byte, every file parses on its own, and all 12 pages render identical HTML.
- Removed 24 unreferenced functions (about 600 lines), including the old shuffle/repair generator that the new engine
  replaced. Found by a reference scan of the code and index.html; proven safe by the same page-HTML comparison.
- Service worker cache v25 lists every file; tests/offline.js installs it, goes offline, reloads, and boots the app.
- Test loader reads the js/ list from index.html, so tests always run the real build.

## Phase 5 – security hardening
- FIXED (important): the Excel/CSV import preview inserted spreadsheet cells and error text straight into the page,
  so a hostile spreadsheet could run script just by being previewed (reproduced: 4 executions; now 0).
- FIXED: conflict messages, suggestions, history, room names and several confirm-dialog messages built from teacher/
  section/subject names were unescaped (Schedule Conflicts page, Fix Manually dialog, conflict history).
- FIXED: CSV exports now neutralise spreadsheet formulas (cells starting with = + @ or -text get a leading apostrophe,
  stripped again on import), so a teacher named =HYPERLINK(...) cannot become a live formula in Excel.
- Verified safe by inspection: toasts and the AI chat use textContent; there are no print windows, document.write or
  HTML exports.
- New tests: xss2.js (poisons every display field, renders all 12 pages, opens 17 dialogs: 0 injections),
  xss-import.js (hostile rows through the real import preview), csv.js (7 checks). Service worker cache v26.

## Phase 6 – dark mode
- Theme switch in the sidebar cycles Auto (follows the device) -> Light -> Dark; saved on this device. The theme is
  applied before the page paints, so there is no light flash.
- dark.css is GENERATED from style.css by tools/make-dark.js (light backgrounds darkened, dark text lightened, borders
  softened); dark-fixes.css holds hand-written corrections. After editing style.css run:  node tools/make-dark.js
- Dark styles apply on screen only; printing is always light.
- The Class Schedule status banner now uses CSS classes (amber when classes could not be placed, green when conflict-free)
  instead of inline colours. Unknown conflict codes now show readable names (e.g. "One Teacher per Subject").
- Service worker cache v28 (27 files).

## Phase 7 – weekly scheduling rules (new specification, part 1)
- NEW js/04b-weekly-plan.js: each subject now has Weekly Meetings, Preferred Days, Preferred Periods, Friday Eligible and
  Friday Only (plus an optional section restriction). A planner (min-cost flow) decides which days each subject meets: at most
  7 subjects a day, one meeting per subject per day, Monday-Thursday first, Friday as the flexible balancing day, preferred
  days honoured, shortfalls shared fairly and reported. All sections of a grade are planned together so no subject is needed
  by more sections than there are periods, and each day is ordered so sections never share a subject in the same period.
- New validations: Weekly Meetings Exceed Capacity, Weekly Meeting Frequency, Daily Subject Limit, Friday Rule Violation.
- Subject form and table updated; "Days per Week" is now "Weekly Meetings" (existing values carry over).
- Applies to schedules generated from now on; schedules generated earlier keep their layout until regenerated.
- Fixed while testing: a possible endless loop in the shortest-path routine (now integer costs plus a guard).
- Tests: plan.js (18), weekly.js (16), subject-form.js (10, real browser); regression suite moved to 4 meetings per subject.
- SPEC_STATUS.md lists what is done, partial and still to do.

## Cleanup
- Removed files the app never loads: icons/apple-touch-icon.png, favicon.ico, icon-16/32/48/180/256.png (the page uses an
  embedded favicon and the manifest lists only the other sizes). favicon.ico was also dropped from the offline cache list.
- Developer-only files (tests/, tools/) moved out of the project into ATLAS_dev_tools.zip. No app code changed.
- Service worker cache v31 (27 files); every file listed in the cache, the manifest and index.html exists.

## Phase 8 – requests from the school (teacher loads, sections, schedule, breaks)
- Teacher form: FIXED the bug that showed every grade as unassigned when editing (it read the load with the wrong argument).
  The form now shows the saved Regular/Special loads, and saving keeps them.
- Teaching loads are now per school year + term. A new term (or school year) starts with no loads; nothing carries over.
  Loads saved by older versions are moved once into the first term of the year you were working in (nothing is lost).
- Section picker: the Ctrl-click multi-select is replaced by a dropdown with a "+ Add Section" button and removable chips.
- Section "Periods per day", Subject "Weekly Meetings" (default 4, 5 allowed), and bell settings now update the existing schedule
  automatically (autoApplyScheduleChange). Overlapping requests are queued, never dropped. If a focused update leaves a teacher
  problem, all grades are re-planned once before the Admin is told anything.
- Same time every day: each subject keeps ONE fixed period (time) on every day it meets Monday-Thursday. A subject that skips a day
  leaves that period as a "Free Period". With more subjects than periods, the extra subject takes whichever period is free that day.
  Sections of a grade get different periods for the same subject. The old "same subject, same period" rotation rule is no longer
  applied to these sections (different teachers cover them, which the teacher checks enforce).
- Break times: Morning Break, Lunch Break and Afternoon Break are entered as start and end clock times for every grade level. A time that
  falls inside a period moves to the end of that period and the Admin is told.
- Grade 11 and 12 are whole day by default. A switch on Admin Settings opens shifting for both; closing it sets all Grade 11/12
  sections and teachers back to No Shift. AM/PM times and Class Shift choices appear only while shifting is open.
- Only qualified teachers: schedule-entry dropdowns list only teachers assigned to the grade whose Learning Area matches the subject, and
  saving refuses anyone else (even with "Save Anyway").
- Drag and drop: dropping a subject on another cell swaps the two cells (subject + teacher), across days or within a day, with a
  Free Period too. Cells keep their times. Undo restores. A subject dropped twice into one day is flagged.
- Reports: removed "Regular vs Special Program Assignments".
- New tests: teacher-load.js (12), settings.js (14), drag.js (9); weekly.js now 25 (incl. same-time rule).

## Follow-up audit (fixes found after the Phase 8 changes)
- FIXED: switching school year did not refresh teachers' grade lists (needed because loads are now per school year + term).
- FIXED: old data where a teacher already had their own 2nd-term loads lost their shared (1st Term) loads in the one-time move.
  The shared loads now always become 1st Term's loads (tests/legacy-data.js opens old-format data through the real load path).
- FIXED: updates requested while another automatic update was running were silently dropped; they are now queued and merged.
- FIXED: drawing every page had become slow (about 520 ms) because the weekly planner was recomputed per timetable cell; plans are now
  remembered for the duration of a draw (about 60 ms, identical output).
- FIXED: Excel/CSV imports could put Grade 11/12 sections and teachers on AM/PM while shifting was closed; the shift is now ignored.
  Teacher imports also save loads for the current term only.
- Final Classroom Schedule: a row that is free on every day is no longer marked "Unassigned".
- NEW: "Copy Loads from Another Term" (Teachers & Loads) and "Set Weekly Meetings…" (Subjects) for bulk work; a new term still starts empty.
- NEW: Generate stops with a clear message when the term has no teaching loads yet.
- Teachers page shows which school year and term the loads belong to; the Section form says "Periods per day".
- New tests: legacy-data.js (7), free-period.js (6), import-shift.js (7), bulk-tools.js (12).

## Phase 9 – Subject CSV/Excel enhancements, Pre-save validation & Save-time gate, Mobile Timetable, Teaching Load per-assignment editor
- Excel/CSV Subject Import & Export: added "Preferred Periods" and "Sections" (section restrictions) to subject templates, import parsing with validation, and Excel/CSV export.
- Pre-save validation & Save-time gate: `validateFullSchedule` now verifies room double-booking overlaps (`detectRoomConflicts`), weekly plan conflicts (`detectWeeklyPlanConflicts`), and teaching load cap overruns across the school; hard double-booking room/teacher clashes gate "Save Anyway" in the schedule entry dialog.
- Mobile timetable enhancements: added interactive day tabs (`All`, `Mon`, `Tue`, `Wed`, `Thu`, `Fri`) on phones, swipe gesture to switch between days, and an expand/collapse toggle for unused/empty periods.
- Teaching load per-assignment editor: added per-assignment "Edit Load" action with live modal displaying scheduled weekly periods, durations, and allowing room/teacher updates with immediate real-time recalculation.
