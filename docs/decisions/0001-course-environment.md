# Course authoring environment

Use Conda with conda-forge for the authoring R and Python dependencies. M0 uses base R for the console examples and PyYAML for metadata validation. Add packages when published material needs them. Later student projects can use their own renv lockfiles.

Use Quarto CLI 1.11.9 for local and CI renders. The development machine supplies it with Positron. Keep Quarto separate from the Conda environment so contributors using Ubuntu R packages can run the same renderer. Select a compatible Quarto Live extension when browser exercises begin in M1.

Render only the nested website project. Pull requests and pushes to main validate it. Deployments use a manual workflow run from main and upload only the rendered site. Pages eligibility, repository settings, and hosted checks remain to be confirmed before publication.
