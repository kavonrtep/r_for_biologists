# Instructor review for the teaching release

Use this review with the published teaching preview and the course source. The original course used 90-minute classes with occasional homework. Current activity times are planning estimates, and learner timing and Debian VPS verification are deferred. [Published course](https://kavonrtep.github.io/r_for_biologists/) · [PRD assessment proposal](../PRD_R_for_Biologists.md#14-assessment-requirements)

## Review the lesson sequence

| Scope | Review a representative student outcome |
|---|---|
| Modules 1–3 | A student can explain logical indexing, preserve a sample ID, and write a test that would fail at the threshold boundary. Verify that manual, tutor, and collaborator tasks match the intended independence. |
| Modules 4–6 | A student keeps the unobserved follow-up visible, makes a plot that connects only paired observations, and reports which plants contribute to the mean change. Review how much of the linked exercise to do in class. |
| Modules 7–9 | A student can check a denominator, an interval convention, and an ID match by hand before trusting package output. Choose which optional count or tree exercise fits the class. |
| Modules 10–12 | A student can use a failing test to change a package, trace a Shiny update to the shared calculation, and defend an assumption with a concrete example. Check the capstone scope against the time available. |

## Review the proposed assessment

The weights below come from the PRD and are ready for instructor discussion. Use the site exercises and peer feedback sheet for formative practice. The instructor needs to confirm formal grading, accommodations, and private submission before assessment opens. [Practice assessment](../website/assessment/index.qmd)

| Component | Proposed weight | Evidence |
|---|---:|---|
| Independent R programming | 30% | A supervised practical with an independent pass. Confirm the threshold and allowed help resources before scheduling. |
| Code review and debugging | 20% | A diagnosis, a justified correction, and an input that distinguishes the corrected behaviour. |
| Agent-assisted project | 35% | A reproducible repository, scientific interpretation, validation, and a concise disclosure of assistance. |
| Live project defense | 15% | The student traces one result and makes a small independent change with a prediction and a check. |

### Project rubric within the project component

| Criterion | Proposed weight | Observable evidence |
|---|---:|---|
| Biological question and specification | 15% | A question, input source and units, observation unit, output, and a stated success criterion. |
| Scientific correctness | 25% | The analysis matches the design and quantities in the specification. Interpretation explains assumptions and limitations. |
| Testing and validation | 20% | Expected values were derived independently. A test covers a failure or boundary that matters to the result. |
| Code readability and organization | 15% | A reviewer can locate the input, transformation, and output and explain the core function. |
| Reproducibility and documentation | 15% | A new copy runs from the documented commands with the stated data and dependencies. |
| Usefulness and presentation | 10% | Tables and figures are readable, labeled, and answer the biological question. |

Try the rubric on the simulated paired plant example. A script that prints 2 cm but computes from wrongly paired rows earns credit for only the evidence it actually demonstrates. Ask the author to trace the two readings for one plant and show a test that would catch the mismatch. The worked paired example deliberately illustrates why the same mean can be obtained from incorrect pairing. [Paired effect lesson](../website/lessons/06-statistics-reporting.qmd)

## Record the release decisions

| Decision | Evidence or decision needed |
|---|---|
| Scope and sequencing | Confirm the core activities for each 90-minute class and which extensions to assign separately. |
| Grading | Confirm weights, the independent R pass threshold, permitted resources, and accommodations. |
| Submission and data access | Name the approved private destination and how reviewers get access to restricted inputs. |
| Pilot | When representative learners and student hosts are available, record blockers, completion points, and setup differences. [Pilot procedure](student-environment-pilot.md) |

After the pilot, compare where students get stuck in the independent practical with the parts of the capstone they can explain and reproduce. Use cohort-level evidence to decide whether to add optional browser demos, a randomized practice set, or a pipeline exercise. Get permission before using student work outside the classroom.
