# Draft assessment weights

**Status: a draft for the instructor's decision. Not published on the student site.**
Written 18 December 2026, from the proposal in [the course review of 18 December 2026](reviews/course-review-2026-12-18.md), section 9. The student-facing [assessment page](../website/assessment/index.qmd) still says that weights, pass criteria and the submission route will be confirmed before the course starts, and it should keep saying that until you decide.

## The proposal

| Component | Weight | What it measures | When |
|---|---:|---|---|
| Independent R programming | 25% | Writing correct R without an assistant: import, inspection, filtering, missing values, a function, a plot, a meaningful test, a clean rerun. | A checkpoint in week 6, under supervision. |
| Scientific code review and debugging | 20% | Reading someone else's analysis, finding what is wrong with it, and saying what the error does to the biological conclusion. | One exercise, after module 7. |
| Selected assignments | 20% | The weekly work, of which a named subset is marked. | Across the course. |
| Capstone project | 25% | The 20-hour project: question, provenance, a tested reusable function, reproducible commands, a figure, an interpreted report. | Weeks 6 to 12, with the milestones on the capstone page. |
| Individual defense | 10% | Explaining the decisions and changing one assumption live. | Final session. |

**A minimum standard in two components**, independently of the total: independent programming and the defense. A student who passes on aggregate while failing both has not shown that they can write or explain R themselves, which is the course's main claim.

## What this implies, if you adopt it

1. **The week 6 checkpoint has to be built, and it needs a slot.** It does not exist. The module 6 week plan already uses all 90 minutes of class, and capstone planning starts that week, so the checkpoint either replaces a named part of that class or needs a separately booked session (the course review of 19 December 2026 raised this). It needs a task of about 60 to 90 minutes, done in class without an assistant, covering the eight skills in the first row, with a marking sheet. Week 6 is the right place: it is before agent-assisted work becomes demanding, and it gives students feedback while there is still time to act on it.
2. **The code-review exercise has to be built.** The natural source is a flawed analysis of data the students already know, in the style of the module 7 draft (`starters/crispr-editing/review/draft_import.R`). It should carry at least one fault that changes the conclusion and one that does not, so that a student has to say which matters.
3. **Which assignments count must be named in advance**, in the orientation, or students will treat all ten as assessed and the workload problem returns by another route. Three or four is probably right.
4. **The defense needs a marking sheet.** The practice feedback sheet on the assessment page is the starting point; it currently records one reproduced result and one point to improve, which is not enough to carry 10% of a mark.
5. **Publishing.** Once you decide, the weights, the two minimum standards and the list of marked assignments go on the assessment page, and the sentence about weights being unconfirmed comes off.

## Open questions for you

- Is a supervised in-class checkpoint possible in week 6, and does the classroom allow a no-assistant setting in practice?
- With twelve students, a 90-minute final session gives 7.5 minutes each before transitions. Is the defense long enough at that length to carry 10%, or does it need its own session?
- Should the capstone and the defense be marked by you alone, or does the department require a second marker?
