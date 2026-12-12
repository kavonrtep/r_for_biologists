# Course authoring environment

Use Conda with conda-forge for the authoring R and Python dependencies. M0 uses base R for the console examples and PyYAML for metadata validation. Add packages when published material needs them. Later student projects can use their own renv lockfiles.

Use Quarto CLI 1.11.9 for local and CI renders. The development machine supplies it with Positron. Keep Quarto separate from the Conda environment so contributors using Ubuntu R packages can run the same renderer. The first exercises use Quarto Live v0.2.0 with knitr and rmarkdown during rendering. Base R suffices for the downloadable starter.

Render only the nested website project. Pull requests and pushes to main validate it. Deployments use a manual workflow run from main and upload only the rendered site. Pages eligibility, repository settings, and hosted checks remain to be confirmed before publication.

Use the advanced Conda environment for assemblyQC package checks and Shiny tests. The package records its current reserved rights in a license file while the instructor decides public reuse terms. The site source stays independent of these software-development dependencies.

Use Ubuntu 24.04 for the site workflow. The initial browser job showed that Playwright 1.56 could not install Chromium on the runner selected by ubuntu-latest (26.04).
