# Assignment hand-in through Git repositories on the course server

Decided 15 December 2026.

## Context

About 10 students work on the course server over SSH (decision 0002). Assignments need a way to hand in work, return feedback and see when work was done. GitHub Classroom, the usual tool for this, was retired by GitHub on 28 August 2026. Most students do not yet have a GitHub account.

## Decision

- **Modules 01–06 assignments:** one private bare Git repository per student and assignment on the course server, seeded with the starter by `classroom/create-assignment-repos.sh`. Students `git clone` it in their home folder (shown in the first class), commit, and `git push` to hand in. The instructor collects with `classroom/collect-assignment.sh` (report, deadline cut-off, export) and returns feedback as a commit.
- **From module 06 and the capstone:** GitHub. Students register before the first class (setup page, Start here, module 01 hub). After module 06 they connect GitHub with their own SSH key. The capstone is a private GitHub repository shared with the instructor, and is presented in the final session.

## Reasons

- No extra accounts or services for the first half of the course; student work stays on university infrastructure.
- Students practise clone, commit, push and pull from week 1 in a setting that cannot leak work publicly. Module 06 then explains what they have been doing.
- The Git history shows progress, not only the final files.
- GitHub is still introduced, where it matters: collaboration, agent workflows and the capstone.

## Consequences

- The deadline cut-off uses commit dates, which students control on their own clone. With 10 students this is acceptable; a server-side push log can be added if needed.
- Repositories belong to the student and the `r-course-staff` group. Instructors must be in that group. `collect-assignment.sh` reads repositories owned by other users with `safe.directory`; an instructor cloning a student repository by hand needs `git config --global --add safe.directory '*'` or a specific path.
- Automatic grading is not provided. Instructors can run checks over the exported folders.
- Tested locally on 15 December 2026 as a single user (create, clone, push, collect with and without a deadline, export, feedback commit and pull). Cross-user permissions are tested with the server.
