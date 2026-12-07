# Weekly scheduling specification — status

Legend: DONE = built and tested · PARTLY = exists but incomplete · TODO = not started

| Requirement | Status | Notes |
|---|---|---|
| Monday–Friday week | DONE | already in ATLAS |
| Each class has 8 subjects for the week | DONE | any number of subjects works; 8 is the typical case |
| Daily subjects follow the grade's Bell Time Periods per Day; Bell settings remain Admin-configurable | DONE | Typical JHS sections schedule 7 subjects Monday–Thursday; no placeholder Open Periods are generated, and remaining day time is available as Open Time |
| JHS subjects meet 4 times weekly; SHS subjects meet 5 times | DONE | SHS is scheduled Monday–Friday; JHS prefers Monday–Thursday with Friday flexible |
| Subject stores: name, grade, section, preferred days, preferred periods, Friday-only, Friday meeting count | DONE | Meeting count follows the grade rule; when Friday is preferred, 1 or 2 Friday meetings are included in the weekly total |
| Excel/CSV import and export of subject fields | DONE | Preferred days, Friday meetings, preferred periods, and section restrictions are supported on import and export |
| Auto-distribute respecting those settings | DONE | min-cost flow; reports a clear warning when meetings cannot fit |
| Preferred periods | DONE | a subject's preferred period becomes its fixed period when free |
| Afternoon break + user-defined activities after the 7th period | TODO | needs the Period Manager |
| Friday Schedule Manager (activities and saved layouts) | PARTLY | Regular, RFS, and ESPS/STEP have separate editable Friday Bell Time; activities such as ARAL remain Admin-added in Open Time |
| Period Management System (number, start, end, duration, break, lunch, Friday-only, enabled) | PARTLY | Per-grade weekday Bell Time and per-program Friday profiles exist; no per-period editor |
| Drag subject to period/day, swap, undo/redo | DONE | drop on any cell (any day) swaps subject+teacher; Undo/Redo; "restore previous placement" = Undo |
| Teacher Teaching Load record: edit subject/section/room/building/day/period, live recalculation using real durations | DONE | Loads and caps editable; per-assignment teacher/room/period editing with real-duration live calculation |
| Pre-save validation: teacher, room, section, frequency, Friday-only, daily limit, overlap — with Auto Fix / Manual Fix | DONE | Teacher, section, room conflicts, weekly frequency, and hard clash Save-time gate prevent double-booking |
| Weekly grid, colour-coded breaks, teacher under subject | DONE | existing grid |
| Swipe between days, expand a day, collapse unused periods on phones | DONE | Day tabs, touch swipe between days, and expand/collapse unused periods on phones |
| "No Sections or Subjects Found." and no incomplete schedules | DONE | |
| Per-account data isolation enforced by Firestore rules | TODO | ATLAS currently uses one shared no-login workspace by your earlier choice; needs a decision, see below |
| Persist period/Friday/frequency/loads/manual edits/final schedules | DONE | Migrated from JSON to offline SQLite database (`edusched-database.sqlite`, `edusched:data:sqlite:v1`), SQL DDL/DML snapshot format, and SQL/SQLite backup & restore |

## Added from the school's later requests
| Request | Status |
|---|---|
| Teacher form shows existing loads; loads per term; Add Section button | DONE |
| Bell periods per day and subject weekly meetings update the schedule automatically | DONE |
| JHS 4 and SHS 5 meetings per regular subject each week | DONE |
| Special Program subjects are restricted to Grade 9–10 Special Program sections | DONE |
| Special Program's own subject shares one period with Research (RFS + Research for RFS; TLE + Research for ESPS) | DONE |
| Same time on Monday–Thursday for each subject | DONE (Friday remains compact and flexible) |
| Remaining time up to configured Class End stays available for manual schedule entries | DONE |
| Class Program heading appears on Class Schedule and Final Classroom Schedule | DONE |
| Break/lunch/afternoon break times per grade level as clock times | DONE |
| Grade 11 and Grade 12 have independent whole-day/AM-PM shifting controls | DONE |
| Only qualified teachers can be assigned | DONE |
| Reports: remove Regular vs Special Program Assignments | DONE |
| Preferred-Friday subjects can choose 1 or 2 Friday meetings, included in their weekly total; HGP stays one Friday period | DONE |
| Grades 8–12 follow Grade 7's generated day/period pattern while keeping their own subjects and weekly meetings | DONE |
| JHS 1st/2nd Term subject lists match 3rd Term | DONE | Third Term is the master; JHS subjects and scheduling settings are copied to the first two terms |
| New sections and grade schedules default to 7 periods; period length defaults to 60 minutes; both remain Admin-editable | DONE |
| Bell Time is authoritative for Monday–Thursday; Special Sections use separate RFS/ESPS start/end offsets; Friday has editable program-specific times | DONE | RFS and ESPS/STEP weekday start/end offsets default to +30 minutes from each grade's Regular profile and are Admin-editable; Friday profiles remain separate |
| Friday periods, morning break, lunch, and afternoon break follow the sample | DONE | Regular/RFS default to five 60-minute Friday periods, a 30-minute break after period 2, 60-minute lunch after period 4, and an editable 15-minute afternoon break after period 5; manual Friday activities move the afternoon break after them when it fits |
| SHS subjects select Sections from the chosen Track/Strand, can apply to all matching sections, and use SHS-only subject types | DONE | JHS retains its existing Program and subject-type choices; SHS offers Core, Applied, Specialized, and Elective Subject types |
| Clear a teacher's current school-year/term loads and schedule assignments without deleting their profile or other-term loads | DONE |
| RFS and ESPS sections receive only their matching Special Program subject | DONE |
| JHS image-based weekday rotation pairs and separate Friday layout | DONE | The combined Timetable keeps an independent Monday–Thursday grid and places Friday's own time column and schedule grid after Thursday, avoiding empty weekday rows for Friday-only times |

For Grades 8–12, Grade 7's current weekly plan guides matching subjects while
each grade keeps its own subjects and weekly meeting requirements. Matching
prefers a grade-suffix-normalized subject name, then falls back to learning
area. Matching subjects are placed in the template period Monday–Thursday when
section constraints allow it; Friday remains governed by the selected Friday
meetings, split rules, and HGP placement.
For seven-period JHS schedules with eight eligible subjects, six subjects meet
Monday–Thursday and the image-matched pair rotates Mon–Tue and Wed–Thu; both
receive two consecutive Friday meetings, followed by Friday HGP. Regular pairs
are Grade 7 TLE/AP, Grade 8 TLE/English, Grade 9 Math/ESP, and Grade 10 ESP/MAPEH.
RFS pairs are Grade 7 Filipino/MAPEH, Grade 8 program subject/MAPEH, Grade 9
MAPEH/AP, and Grade 10 AP/Filipino. Eight-period Bell Time schedules fill up to
eight weekday classes instead of reserving an automatic vacancy. New sections
and grade schedules default to seven periods at 60 minutes each. Admins can
edit Monday–Thursday Bell Time and the separate Regular, RFS, and ESPS/STEP
Friday profiles. No Open Period blocks are generated; remaining Open Time
accepts manual subjects or activities such as ARAL.
