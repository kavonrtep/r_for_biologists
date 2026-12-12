# Author a teaching unit

Copy the lesson and exercise templates into their respective website directories. Assign a stable lesson ID, reference it from the exercise, and give the exercise its own ID. Keep new material in draft status through scientific and classroom review. The catalogues read page metadata automatically.

For each worked example, write down a small expected result independently of the code. Run it in a clean R session. Exercise graders should accept equivalent numeric answers, reject a plausible incorrect answer, and explain how to investigate. Include a local equivalent for every browser task.

List each new starter file explicitly in manifests/projects.yml. Record the data source, units, processing, and redistribution terms in the starter. Run the README build sequence to validate a fresh extraction. Review the rendered pages under the project URL path, including the download and any package requirements. Record the source revision and review status for adapted legacy materials in docs/migration.tsv.
