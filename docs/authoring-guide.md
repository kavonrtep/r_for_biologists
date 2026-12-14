# Author a teaching unit

Copy the lesson and exercise templates into their respective website directories. Assign a stable lesson ID, reference it from the exercise, and give the exercise its own ID. Keep new material in draft status through scientific and classroom review. The catalogues read page metadata automatically. Lesson pages also display their objectives, activity estimate, and prerequisites from that metadata. Keep prerequisite IDs pointed at earlier lessons. The sidebar groups lessons by their numbered filenames and supplies the previous and next links.

Begin each lesson with the underlying programming or analysis concept. Show how an expression uses its inputs, give an expected result, and ask for a prediction before the larger application. Link the corresponding original lecture sources and keep the module mapping in `website/reference/original-lessons.qmd` current.

For each worked example, write down a small expected result independently of the code. Run it in a clean R session. Exercise graders should accept equivalent numeric answers, reject a plausible incorrect answer, and explain how to investigate. Include a local equivalent for every browser task.

Add a project page under `website/projects/` with a title, description, difficulty, and catalogue order. The Projects listing reads those fields. Include inputs, prerequisites, setup, expected outputs, and independent checks on the project page.

List each new starter file explicitly in manifests/projects.yml. Record the data source, units, processing, and redistribution terms in the starter. Run the README build sequence to validate a fresh extraction. Review the rendered pages under the project URL path, including the download and any package requirements. Record the source revision and review status for adapted legacy materials in docs/migration.tsv.
