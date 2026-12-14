# R for Biologists

A Quarto course for biology students learning R through scientific questions, worked examples, and independent projects. The site foundation is available for local preview. The first practice project is a self-contained bacterial-growth analysis with synthetic data.

## Set up the authoring environment

From the repository root, create and activate a Conda environment:

```bash
conda env create --prefix ./.conda --file environment.yml
conda activate ./.conda
```

Install Quarto CLI 1.11.9 separately. On Linux with Positron installed under `/usr/share/positron`, you can use its bundled CLI if the version matches:

```bash
export PATH="/usr/share/positron/resources/app/quarto/bin:$PATH"
quarto --version
Rscript --vanilla -e 'print(R.version.string)'
```

On Ubuntu, an alternative to Conda is `sudo apt install r-base r-cran-knitr r-cran-rmarkdown python3 python3-yaml` plus the same Quarto CLI. Use the system Python with this option. The foundation pages need only base R.

Install the pinned Quarto Live extension from the repository root:

```bash
bash scripts/install_live.sh
```

## Preview and check the site

```bash
python3 scripts/validate_content.py
python3 scripts/build_projects.py --target pages
quarto preview website
```

Open the address printed by Quarto. Stop the preview with Ctrl+C. For a production render and checks of links, public files, archive checksums, and artifact size, run:

```bash
quarto render website
python3 scripts/check_site.py --site website/_site
```

Run publication checks from a fresh source copy when possible. If a local build still contains archives from earlier versions, move them out of the generated `website/downloads/` directory and rerender. The publication check expects the ZIPs listed in the current download manifest.

## Contribute and publish

Add site pages under `website/`. Copy the appropriate file from `templates/` for a new lesson or exercise. Keep IDs stable, declare the assistance mode on exercises, and record adaptations in `docs/migration.tsv`.

### Publish a GitHub Pages preview

1. Open [Settings → Pages](https://github.com/kavonrtep/r_for_biologists/settings/pages). Under **Build and deployment → Source**, select **GitHub Actions**. This is a one-time setting.
2. Open the [Validate course site and publish Pages workflow](https://github.com/kavonrtep/r_for_biologists/actions/workflows/pages.yml). Click **Run workflow**, choose **main**, then click the green **Run workflow** button.
3. Wait for both **build** and **deploy** to turn green. Open the [published course](https://kavonrtep.github.io/r_for_biologists/). Repeat step 2 whenever you want to publish changes from main.

See the [implementation plan](IMPLEMENTATION_PLAN.md), [course requirements](PRD_R_for_Biologists.md), and [environment decision](docs/decisions/0001-course-environment.md).

## Teaching materials and releases

All twelve lesson drafts are under `website/lessons/`. Run `python3 scripts/check_examples.py` to execute each lesson's worked R blocks in a clean session. The first three lessons include interactive practice and local alternatives. The student starters and worked assembly workshop are built from the allowlists in `manifests/projects.yml`. Students use two Conda environments, published with the site: `website/assets/environments/r-course.yml` for the core modules and `r-course-bioc.yml` for Bioconductor modules and extensions. The narrower environment files under `examples/` remain for CI and for the downloadable workshop.

The course uses Positron. Students connect to a classroom server with Positron Remote SSH; see the [classroom server guide](docs/vps-requirements.md) and the account and environment scripts in `classroom/`. Before a classroom release, complete the [student environment pilot](docs/student-environment-pilot.md) and use the [teaching release review](docs/teaching-release-review.md) to review lesson scope, data attribution, and assessment expectations. For an approved release, tag the reviewed commit with a version such as `course-v0.1.0`, then run **Release versioned student projects** on main with that tag. The workflow builds from the tag and publishes ZIPs with checksums.

## Licenses

Original code and code examples use MIT. Original lessons and synthetic teaching data use CC BY 4.0. See the [license terms and attribution](LICENSE.md).
