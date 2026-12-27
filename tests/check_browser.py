"""Exercise the rendered student journey on a server mounted at the project path."""
import argparse
import hashlib
import os
import re
import subprocess
from zipfile import ZipFile
from pathlib import Path
import tempfile
from functools import partial
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
from threading import Thread

from playwright.sync_api import expect, sync_playwright

# Starting webR and loading packages can take several minutes on a slow runner
# (Firefox on GitHub Actions needed over four for the tidyverse); passing
# checks still move on as soon as the output appears.
WEBR_TIMEOUT = 600_000


def check_exercises(page, exercises):
    for section_id, wrong, hint, right, success in exercises:
        section = page.locator(f"section#{section_id}")
        editor = section.locator(".cm-content")
        expect(editor).to_be_visible(timeout=WEBR_TIMEOUT)
        for code, feedback in ((wrong, hint), (right, success)):
            editor.click()
            editor.press("Control+a")
            page.keyboard.insert_text(code)
            editor.press("Control+Enter")
            try:
                expect(section.locator(".exercise-grade")).to_have_text(feedback, timeout=WEBR_TIMEOUT)
            except AssertionError:
                print(f"{page.url}, {section_id}: {section.inner_text()}", flush=True)
                raise


def check_catalogues(page, base):
    page.goto(base + "projects/")
    filter_input = page.get_by_placeholder("Filter")
    project_rows = page.locator("tbody.list tr")
    expect(project_rows).to_have_count(20)
    expect(project_rows.first).to_contain_text("Compare two growth curves")
    filter_input.press_sequentially("intermediate")
    expect(project_rows).to_have_count(13)
    expect(project_rows.first).to_contain_text("CRISPR editing efficiency")
    filter_input.fill("")
    filter_input.press_sequentially("threshold rule")
    expect(project_rows).to_have_count(1)
    project_rows.first.get_by_role("link", name="From growth curves to a reproducible report").click()
    expect(page).to_have_url(base + "projects/growth-report.html")

    page.goto(base + "exercises/")
    page.get_by_placeholder("Filter").press_sequentially("objects, vectors and indexing")
    exercise_rows = page.locator("tbody.list tr")
    expect(exercise_rows).to_have_count(1)
    expect(exercise_rows.first).to_contain_text("R, objects and vectors")
    page.get_by_placeholder("Filter").fill("")
    page.get_by_placeholder("Filter").press_sequentially("structures, import and identifiers")
    expect(exercise_rows).to_have_count(1)
    expect(exercise_rows.first).to_contain_text("Data structures, files and import")
    page.get_by_placeholder("Filter").fill("")
    page.get_by_placeholder("Filter").press_sequentially("decisions, loops, functions and tests")
    expect(exercise_rows).to_have_count(1)
    expect(exercise_rows.first).to_contain_text("Control flow, functions, iteration and testing")
    page.get_by_placeholder("Filter").fill("")
    page.get_by_placeholder("Filter").press_sequentially("tidy tables, groups, pivots and joins")
    expect(exercise_rows).to_have_count(1)
    expect(exercise_rows.first).to_contain_text("Tidy data and the tidyverse")
    page.get_by_placeholder("Filter").fill("")
    page.get_by_placeholder("Filter").press_sequentially("base graphics and ggplot2")
    expect(exercise_rows).to_have_count(1)
    expect(exercise_rows.first).to_contain_text("Scientific graphics")
    page.get_by_placeholder("Filter").fill("")
    page.get_by_placeholder("Filter").press_sequentially("checking an agent")
    expect(exercise_rows).to_have_count(1)
    expect(exercise_rows.first).to_contain_text("Working with coding agents")


def check_module_parts(page, base, module, title, section, output, timeout=WEBR_TIMEOUT):
    """The hub links every part, previous/next follow the parts in order, and Concepts examples run on load."""
    hub = page.url
    parts = page.locator(".module-parts a")
    models = Path("website/lessons") / module / "mental-models.qmd"   # the seventh part, being piloted
    expect(parts).to_have_count(7 if models.exists() else 6)
    if models.exists():
        page.goto(base + f"lessons/{module}/mental-models.html")
        expect(page.locator("h1.title")).to_contain_text("Mental models")
        expect(page.locator(".trk-pager .trk-prev")).to_contain_text("Case study")
    page.goto(base + f"lessons/{module}/concepts.html")
    expect(page.locator(".trk-pager .trk-prev")).to_contain_text("Overview")
    expect(page.locator(".trk-pager .trk-next")).to_contain_text("Practice")
    assert title in page.locator(".trk-tabs .trk-up").get_attribute("title"), page.url
    first_example = page.locator(f"section#{section}")
    expect(first_example).to_contain_text(output, timeout=timeout)
    page.goto(hub)


def download_starter(page, base, archive_name):
    """Download a starter from its project page, verify the checksum and return the archive path."""
    with page.expect_download() as download:
        page.get_by_role("link", name="Download the starter", exact=False).click()
    assert download.value.suggested_filename == archive_name
    expected_archive = Path("website/downloads") / archive_name
    downloaded = download.value.path()
    digest = hashlib.sha256(downloaded.read_bytes()).hexdigest()
    assert digest == hashlib.sha256(expected_archive.read_bytes()).hexdigest()
    checksum = page.request.get(base + "downloads/" + archive_name + ".sha256")
    assert checksum.ok and checksum.text().split() == [digest, archive_name]
    return downloaded


def check_lesson_navigation(page, base):
    page.goto(base + "lessons/08-statistics-reporting.html")
    context = page.locator("#lesson-context")
    expect(context).to_contain_text("Module 8")
    expect(context.get_by_role("heading", name="Learning objectives")).to_be_visible()
    prerequisite = context.get_by_role("link", name="Scientific graphics")
    assert prerequisite.evaluate("(link) => link.href") == base + "lessons/05-visualization.html"
    expect(page.locator(".trk-pager .trk-prev")).to_contain_text("Module 7 · Summary")
    page.locator(".trk-pager .trk-next").click()
    expect(page).to_have_url(base + "lessons/08-statistics-reporting/concepts.html")
    for old in ("08-statistics-several-variables.html", "09-complex-analysis.html"):
        assert "08-statistics-reporting.html" in page.request.get(base + "lessons/" + old).text()
    redirected = page.request.get(base + "lessons/07-sequence-analysis.html").text()
    assert "09-sequence-analysis.html" in redirected


def check_narrow_layout(browser, base):
    page = browser.new_page(viewport={"width": 320, "height": 720})
    for path in ("", "start-here.html", "projects/", "lessons/", "setup/", "reference/glossary.html",
                 "lessons/01-r-fundamentals.html", "lessons/01-r-fundamentals/summary.html",
                 "lessons/02-data-structures.html", "lessons/02-data-structures/summary.html",
                 "lessons/03-functions-testing.html", "lessons/03-functions-testing/case-study.html",
                 "lessons/04-data-wrangling.html", "lessons/04-data-wrangling/case-study.html",
                 "lessons/05-visualization.html", "lessons/05-visualization/case-study.html",
                 "lessons/06-reproducible-projects.html",
                 "lessons/06-reproducible-projects/case-study.html",
                 "lessons/07-agentic-development.html",
                 "lessons/07-agentic-development/case-study.html",
                 "lessons/08-statistics-reporting.html",
                 "lessons/08-statistics-reporting/case-study.html",
                 "lessons/09-sequence-analysis.html",
                 "lessons/10-genomic-ranges.html",
                 "lessons/09-sequence-analysis/summary.html"):
        page.goto(base + path)
        page.evaluate("document.fonts.ready")
        assert page.evaluate("document.documentElement.scrollWidth") == 320, page.url
    page.close()


def check_workshop_download(page, base):
    page.goto(base + "lessons/11-r-packages.html")
    with page.expect_download() as downloaded:
        page.get_by_role("link", name="assembly workshop", exact=True).click()
    archive = downloaded.value
    filename = "assembly-workshop-0.1.1.zip"
    assert archive.suggested_filename == filename
    digest = hashlib.sha256(archive.path().read_bytes()).hexdigest()
    checksum = page.request.get(base + "downloads/" + filename + ".sha256")
    assert checksum.ok and checksum.text().split() == [digest, filename]
    with tempfile.TemporaryDirectory(prefix="assembly workshop ") as workspace:
        with ZipFile(archive.path()) as bundle:
            bundle.extractall(workspace)
        subprocess.run(["Rscript", "--vanilla", "check_setup.R"],
                       cwd=Path(workspace) / "assembly-workshop", check=True)


def check_browser(engine, base):
    browser = engine.launch()
    page = browser.new_page()
    page.on("pageerror", lambda error: print(f"{engine.name}: {error}", flush=True))
    page.on("requestfailed", lambda req: print(f"{engine.name}: {req.url} {req.failure}", flush=True))
    page.goto(base + "lessons/")
    rows = page.locator("tbody.list tr")
    expect(rows).to_have_count(12)
    expect(rows.first).to_contain_text("Module 1 practice: objects, vectors and indexing")
    page.goto(base)
    page.locator(".trk-hero").get_by_role("link", name="Start here", exact=True).click()
    expect(page).to_have_url(base + "start-here.html")
    expect(page.get_by_role("heading", name="Your first steps")).to_be_visible()
    page.get_by_role("link", name="Start module 1", exact=True).click()
    expect(page).to_have_url(base + "lessons/01-r-fundamentals.html")
    context = page.locator("#lesson-context")
    expect(context).to_contain_text("Module 1")
    expect(context).not_to_contain_text("First draft")
    check_module_parts(page, base, "01-r-fundamentals", "R, objects and vectors",
                       "expressions-evaluation-and-printing", "[1] 10")
    page.locator(".module-parts").get_by_role("link", name="Practice").click()
    expect(page).to_have_url(base + "exercises/growth-vectors.html")
    exercises = [
        ("assign-a-sampling-time", "interval <- 15\ninterval", "Store the numeric duration in interval, then return it.",
         "interval <- 30\ninterval", "The interval is 30 minutes."),
        ("subtract-the-blank", "c(0.12, 0.18, 0.27)", "Check the subtraction and return one corrected value per reading.",
         "c(0.12, 0.18, 0.27) - 0.02", "All three readings are corrected."),
        ("select-observation-times", "c(30, 60)", "Check the boundary at 0.20 and return time in minutes.",
         "60", "Only the last measurement exceeds 0.20."),
        ("first-observed-time-with-a-missing-reading",
         "minutes <- c(0, 30, 60, 90, 120)\nod <- c(0.05, 0.09, NA, 0.29, 0.45)\nminutes[od > 0.2][1]",
         "The NA came from the missing reading. Use which() to skip it.",
         "minutes <- c(0, 30, 60, 90, 120)\nod <- c(0.05, 0.09, NA, 0.29, 0.45)\nminutes[which(od > 0.2)[1]]",
         "90 minutes is the first observed time. Because the 60-minute reading is missing, "
         "the culture crossed somewhere between 30 and 90 minutes."),
    ]
    check_exercises(page, exercises)
    page.reload()
    expect(page.locator("section#select-observation-times .cm-content")).to_contain_text(
        "______", timeout=WEBR_TIMEOUT)
    page.get_by_role("link", name="module overview").click()
    page.locator(".module-parts").get_by_role("link", name="Assignment").click()
    page.locator("main").get_by_role("link", name="Compare two growth curves").click()
    downloaded = download_starter(page, base, "bacterial-growth-0.1.4.zip")
    with tempfile.TemporaryDirectory(prefix="student project ") as workspace:
        with ZipFile(downloaded) as bundle:
            bundle.extractall(workspace)
        project = Path(workspace) / "bacterial-growth"
        for script in ("scripts/check_setup.R", "scripts/explore.R"):
            subprocess.run(["Rscript", "--vanilla", script], cwd=project, check=True)
        subprocess.run(["git", "init", "--quiet"], cwd=project, check=True)
        subprocess.run(["git", "add", "."], cwd=project, check=True)
        subprocess.run(["git", "-c", "user.name=Course pilot", "-c",
                        "user.email=pilot@example.invalid", "commit", "--quiet",
                        "-m", "Start growth analysis"], cwd=project, check=True)
    success = "Your result matches the hand check."
    page.goto(base + "lessons/")
    page.locator("tbody.list tr").nth(1).get_by_role("link").first.click()
    expect(page).to_have_url(base + "lessons/02-data-structures.html")
    context = page.locator("#lesson-context")
    expect(context).to_contain_text("Module 2")
    expect(context).not_to_contain_text("First draft")
    check_module_parts(page, base, "02-data-structures", "Data structures, files and import",
                       "factors-categories-with-levels", "Levels: ABA control")
    page.locator(".module-parts").get_by_role("link", name="Practice").click()
    expect(page).to_have_url(base + "exercises/data-checks.html")
    check_exercises(page, [
        ("count-the-missing-readings", "od <- c(0.1, NA, 0.3)\nlength(od)",
         "Use is.na() to obtain one logical value per reading.",
         "od <- c(0.1, NA, 0.3)\nsum(is.na(od))", success),
        ("find-a-duplicated-identifier", 'id <- c("A", "B", "A")\nid[2]',
         "duplicated() marks later occurrences of a key.",
         'id <- c("A", "B", "A")\nid[duplicated(id)]', success),
        ("select-complete-observations", 'x <- data.frame(id = c("A", "B"), od = c(NA, 0.3))\nx$id[is.na(x$od)]',
         "Negate the missing-value test before indexing.",
         'x <- data.frame(id = c("A", "B"), od = c(NA, 0.3))\nx$id[!is.na(x$od)]', success),
        ("restore-the-leading-zeros", 'number <- c(1, 7, 12)\nas.character(number)',
         "Expect 001, 007 and 012.",
         'number <- c(1, 7, 12)\nsprintf("%03d", number)', "The IDs have three characters again."),
    ])
    page.get_by_role("link", name="module overview").click()
    page.locator(".module-parts").get_by_role("link", name="Assignment").click()
    page.locator("main").get_by_role("link", name="Genotyping T-DNA mutant families").click()
    downloaded = download_starter(page, base, "tdna-genotyping-0.1.2.zip")
    with tempfile.TemporaryDirectory(prefix="student project ") as workspace:
        with ZipFile(downloaded) as bundle:
            bundle.extractall(workspace)
        subprocess.run(["Rscript", "--vanilla", "scripts/check_setup.R"],
                       cwd=Path(workspace) / "tdna-genotyping", check=True)
    page.goto(base + "lessons/")
    page.locator("tbody.list tr").nth(2).get_by_role("link").first.click()
    expect(page).to_have_url(base + "lessons/03-functions-testing.html")
    context = page.locator("#lesson-context")
    expect(context).to_contain_text("Module 3")
    expect(context).not_to_contain_text("First draft")
    check_module_parts(page, base, "03-functions-testing", "Control flow, functions, iteration and testing",
                       "making-a-decision-if-else-if-and-else", "above threshold")
    page.locator(".module-parts").get_by_role("link", name="Practice").click()
    expect(page).to_have_url(base + "exercises/function-checks.html")
    check_exercises(page, [
        ("count-values-strictly-above-two", "x <- c(1, 2, 3)\nsum(x >= 2)",
         "Use a strict comparison so the boundary value is excluded.",
         "x <- c(1, 2, 3)\nsum(x > 2)", success),
        ("predict-the-count-for-a-vector-of-length-zero", "x <- numeric(0)\nsum(TRUE)",
         "The condition should return one logical per input value.",
         "x <- numeric(0)\nsum(x > 2)", success),
        ("count-readings-above-two-in-each-culture",
         "cultures <- list(c(2, 3), c(3, 4))\nvapply(cultures, function(x) sum(x >= 2), integer(1))",
         "Return one count per culture. Check the first result manually.",
         "cultures <- list(c(2, 3), c(3, 4))\nvapply(cultures, function(x) sum(x > 2), integer(1))", success),
        ("find-the-test-that-can-fail",
         "right <- function(x) sum(x >= 10) >= 3\nwrong <- function(x) sum(x > 10) >= 3\nx <- c(50, 80, 120, 0)\nright(x) != wrong(x)",
         "The two versions still agree. Use counts of exactly 10, for example c(10, 10, 10, 0).",
         "right <- function(x) sum(x >= 10) >= 3\nwrong <- function(x) sum(x > 10) >= 3\nx <- c(10, 10, 10, 0)\nright(x) != wrong(x)",
         "Correct: only a value at the boundary tells the two versions apart."),
    ])
    page.get_by_role("link", name="module overview").click()
    page.locator(".module-parts").get_by_role("link", name="Assignment").click()
    page.locator("main").get_by_role("link", name="CpG islands in a genomic contig").click()
    downloaded = download_starter(page, base, "cpg-islands-0.1.3.zip")
    with tempfile.TemporaryDirectory(prefix="student project ") as workspace:
        with ZipFile(downloaded) as bundle:
            bundle.extractall(workspace)
        subprocess.run(["Rscript", "--vanilla", "scripts/check_setup.R"],
                       cwd=Path(workspace) / "cpg-islands", check=True)
    page.goto(base + "lessons/")
    page.locator("tbody.list tr").nth(3).get_by_role("link").first.click()
    expect(page).to_have_url(base + "lessons/04-data-wrangling.html")
    context = page.locator("#lesson-context")
    expect(context).to_contain_text("Module 4")
    expect(context).not_to_contain_text("First draft")
    check_module_parts(page, base, "04-data-wrangling", "Tidy data and the tidyverse",
                       "tidy-data-one-row-per-observation", "A tibble: 8")
    page.locator(".module-parts").get_by_role("link", name="Practice").click()
    expect(page).to_have_url(base + "exercises/wrangling-checks.html")
    na_field = 'field <- tibble(plant = c("P1", "P2", "P3", "P4", "P5"),\n                d21 = c(41, 29, NA, 19, 18))\n'
    sizes = 'field <- tibble(plant = c("P1", "P2", "P3"), d21 = c(41, 29, 19))\nfield |>\n  mutate(size = case_when(\n'
    visits = ('visits <- tibble(plant = c("A", "A", "B", "B", "C", "C"), day = c(7, 14, 7, 14, 7, 14))\n'
              'sheet <- tibble(plant = c("A", "B", "B", "C"), genotype = c("Col-0", "aba2", "aba2", "Col-0"))\n')
    trays = ('field <- tibble(plant = c("P1", "P2", "P3", "P4"), d21 = c(41, 29, 44, 31))\n'
             'trays <- tibble(plant = c("P1", "P2", "P4", "P5"), tray = c("T1", "T1", "T2", "T2"))\n')
    check_exercises(page, [
        ("predict-the-rows-that-filter-keeps", na_field + "predicted <- 4\npredicted",
         "NA < 30 is NA, not TRUE, so filter() drops that row.",
         na_field + "predicted <- 3\npredicted",
         "Correct: P2, P4 and P5. The missing value is dropped, because NA < 30 is not TRUE."),
        ("fix-the-order-of-case_when",
         sizes + '    d21 >= 25 ~ "medium",\n    d21 >= 40 ~ "large",\n    .default = "small"\n  )) |>\n  pull(size)',
         "P1 should be large. Which condition does 41 meet first?",
         sizes + '    d21 >= 40 ~ "large",\n    d21 >= 25 ~ "medium",\n    .default = "small"\n  )) |>\n  pull(size)',
         "Correct: with the large class first, 41 mm no longer stops at the medium condition."),
        ("predict-the-rows-after-a-join", visits + "predicted <- 6\npredicted",
         "A join does not keep the row count when a key is duplicated. Count the matches of each visit.",
         visits + "predicted <- 8\npredicted",
         "Correct: 8 rows. Both visits of B were duplicated, and the join warns about a many-to-many relationship."),
        ("find-the-plant-without-a-tray", trays + 'left_join(field, trays, by = "plant")',
         "Expect one row, P3, and no tray column: anti_join() keeps the unmatched rows of the first table.",
         trays + 'anti_join(field, trays, by = "plant")', "Correct: P3 was measured but has no tray."),
    ])
    page.get_by_role("link", name="module overview").click()
    page.locator(".module-parts").get_by_role("link", name="Assignment").click()
    page.locator("main").get_by_role("link", name="Cold response in an expression array").click()
    downloaded = download_starter(page, base, "cold-expression-0.1.2.zip")
    with tempfile.TemporaryDirectory(prefix="student project ") as workspace:
        with ZipFile(downloaded) as bundle:
            bundle.extractall(workspace)
        subprocess.run(["Rscript", "--vanilla", "scripts/check_setup.R"],
                       cwd=Path(workspace) / "cold-expression", check=True)
    page.goto(base + "lessons/")
    page.locator("tbody.list tr").nth(4).get_by_role("link").first.click()
    expect(page).to_have_url(base + "lessons/05-visualization.html")
    context = page.locator("#lesson-context")
    expect(context).to_contain_text("Module 5")
    expect(context).not_to_contain_text("First draft")
    check_module_parts(page, base, "05-visualization", "Scientific graphics",
                       "the-grammar-of-graphics", "236")
    page.locator(".module-parts").get_by_role("link", name="Practice").click()
    expect(page).to_have_url(base + "exercises/graphics-checks.html")
    seedlings = ('d <- tibble(seedling = c("R1", "R2", "R3", "R4"),\n'
                 '            genotype = c("Col-0", "Col-0", "atm", "atm"),\n'
                 '            gh2ax = c(520, 480, 310, 270))\n')
    lines = ('d <- tibble(culture = rep(c("C1", "C2", "C3"), each = 3), hour = rep(c(0, 6, 12), 3),\n'
             '            od = c(0.10, 0.75, 5.6, 0.11, 0.62, 3.9, 0.09, 0.28, 0.85))\n')
    boxes = ('d <- tibble(genotype = rep(c("Col-0", "atm"), each = 6),\n'
             '            gh2ax = c(420, 480, 510, 560, 640, 700, 150, 190, 240, 280, 310, 350))\n'
             'ggplot(d, aes(genotype, gh2ax)) +\n  geom_boxplot() +\n')
    nuclei = ('set.seed(3)\n'
              'nuclei <- tibble(seedling = rep(c("R1", "R2", "R3"), each = 10),\n'
              '                 gh2ax = round(rnorm(30, rep(c(220, 260, 290), each = 10), 45), 1))\n'
              'seedling_means <- nuclei |> summarise(gh2ax = mean(gh2ax), .by = seedling)\n')
    se = " |> summarise(mean = mean(gh2ax), se = sd(gh2ax) / sqrt(n()))"
    check_exercises(page, [
        ("map-the-columns-to-the-axes", seedlings + "ggplot(d, aes(x = genotype, y = genotype)) +\n  geom_point()",
         "Map y to the column gh2ax, and keep geom_point().",
         seedlings + "ggplot(d, aes(x = genotype, y = gh2ax)) +\n  geom_point()",
         "Correct: four rows, four points."),
        ("one-line-per-culture", lines + "ggplot(d, aes(hour, od)) +\n  geom_line() +\n  geom_point()",
         "Expect three lines. Add group = culture inside aes().",
         lines + "ggplot(d, aes(hour, od, group = culture)) +\n  geom_line() +\n  geom_point()",
         "Correct: three lines, one for each culture."),
        ("zoom-without-removing-data", boxes + "  scale_y_continuous(limits = c(200, 600))",
         "The medians should be 260 and 535 a.u., computed from every seedling. Replace the scale limits with coord_cartesian().",
         boxes + "  coord_cartesian(ylim = c(200, 600))",
         "Correct: the medians are computed from all 12 seedlings."),
        ("the-standard-error-from-the-real-replicates", nuclei + "nuclei" + se,
         "The standard error should come from the three seedling means, n = 3.",
         nuclei + "seedling_means" + se,
         "Correct: n is 3 seedlings, and the standard error is about twice as large as from 30 nuclei."),
    ])
    page.get_by_role("link", name="module overview").click()
    page.locator(".module-parts").get_by_role("link", name="Assignment").click()
    page.locator("main").get_by_role("link", name="DNA extraction and a nanopore run").click()
    downloaded = download_starter(page, base, "nanopore-run-0.1.3.zip")
    with tempfile.TemporaryDirectory(prefix="student project ") as workspace:
        with ZipFile(downloaded) as bundle:
            bundle.extractall(workspace)
        subprocess.run(["Rscript", "--vanilla", "scripts/check_setup.R"],
                       cwd=Path(workspace) / "nanopore-run", check=True)

    page.goto(base + "lessons/")
    page.locator("tbody.list tr").nth(5).get_by_role("link").first.click()
    expect(page).to_have_url(base + "lessons/06-reproducible-projects.html")
    context = page.locator("#lesson-context")
    expect(context).to_contain_text("Module 6")
    expect(context).not_to_contain_text("First draft")
    check_module_parts(page, base, "06-reproducible-projects", "Projects, Git, the command line and reports",
                       "paths-in-r-and-the-working-directory", "data/raw/samples.csv")
    # Slides do not add a history entry per slide: one Back returns to the module page.
    page.locator(".module-parts").get_by_role("link", name="Slides").click()
    page.wait_for_function("window.Reveal && Reveal.isReady()")
    length = page.evaluate("history.length")
    page.evaluate("for (let i = 0; i < 4; i++) Reveal.next()")
    expect(page).to_have_url(re.compile(r"slides\.html#/."))
    assert page.evaluate("history.length") == length
    page.go_back()
    expect(page).to_have_url(base + "lessons/06-reproducible-projects.html")
    page.locator(".module-parts").get_by_role("link", name="Practice").click()
    expect(page).to_have_url(base + "exercises/project-checks.html")
    files = 'files <- c("fig1.png", "copies_by_age.png", "samples.csv", "figure.R")\n'
    check_exercises(page, [
        ("build-a-path-relative-to-the-project", 'path <- file.path("data", "samples.csv")\npath',
         "You built data/samples.csv - the file is data/raw/samples.csv.",
         'path <- file.path("data", "raw", "samples.csv")\npath',
         "Correct: data/raw/samples.csv works on every computer that has the project."),
        ("ignore-every-png", 'pattern <- "png"\n' + files + "grepl(glob2rx(pattern), files)",
         "The pattern should match the two .png files and neither of the others.",
         'pattern <- "*.png"\n' + files + "grepl(glob2rx(pattern), files)",
         "Correct: *.png matches both figures and nothing else."),
    ])
    page.get_by_role("link", name="module overview").click()
    page.locator(".module-parts").get_by_role("link", name="Assignment").click()
    page.locator("main").get_by_role("link", name="Plastid DNA copy number in ageing leaves").click()
    downloaded = download_starter(page, base, "plastid-ddpcr-0.1.2.zip")
    with tempfile.TemporaryDirectory(prefix="student project ") as workspace:
        with ZipFile(downloaded) as bundle:
            bundle.extractall(workspace)
        subprocess.run(["Rscript", "--vanilla", "scripts/check_setup.R"],
                       cwd=Path(workspace) / "plastid-ddpcr", check=True)

    page.goto(base + "lessons/")
    page.locator("tbody.list tr").nth(6).get_by_role("link").first.click()
    expect(page).to_have_url(base + "lessons/07-agentic-development.html")
    context = page.locator("#lesson-context")
    expect(context).to_contain_text("Module 7")
    expect(context).not_to_contain_text("First draft")
    check_module_parts(page, base, "07-agentic-development", "Working with coding agents",
                       "what-the-agent-can-see-context", "approx_tokens")
    page.locator(".module-parts").get_by_role("link", name="Case study").click()
    expect(page.locator("section#step-5-the-success-criteria-catch-what-the-test-could-not")).to_contain_text(
        "41.1", timeout=WEBR_TIMEOUT)
    page.go_back()
    page.locator(".module-parts").get_by_role("link", name="Practice").click()
    expect(page).to_have_url(base + "exercises/agent-checks.html")
    check_exercises(page, [
        ("the-expected-value-by-hand", "expected <- 8\nexpected",
         "Not quite. Treated ΔCt is 4, control ΔCt is 6; ΔΔCt is their difference, and the fold change is 2^(-ΔΔCt).",
         "expected <- 4\nexpected",
         "Correct: ΔΔCt = 4 - 6 = -2, so the fold change is 2^2 = 4. This number now goes into the test, before any code exists."),
        ("what-do-the-permission-rules-allow",
         'decisions <- c(push = "ask", diff = "allow", rscript = "ask")\ndecisions',
         "Start from ask for everything; git diff matches a later allow rule, git push a later deny rule.",
         'decisions <- c(push = "deny", diff = "allow", rscript = "ask")\ndecisions',
         "Correct: pushes are refused, read-only Git runs freely, and everything else waits for your approval, which protects you only if you read it."),
    ])
    page.get_by_role("link", name="module overview").click()
    page.locator(".module-parts").get_by_role("link", name="Assignment").click()
    page.locator("main").get_by_role("link", name="CRISPR editing efficiency").click()
    downloaded = download_starter(page, base, "crispr-editing-0.2.3.zip")
    with tempfile.TemporaryDirectory(prefix="student project ") as workspace:
        with ZipFile(downloaded) as bundle:
            bundle.extractall(workspace)
        subprocess.run(["Rscript", "--vanilla", "scripts/check_setup.R"],
                       cwd=Path(workspace) / "crispr-editing", check=True)

    page.goto(base + "lessons/")
    page.locator("tbody.list tr").nth(7).get_by_role("link").first.click()
    expect(page).to_have_url(base + "lessons/08-statistics-reporting.html")
    context = page.locator("#lesson-context")
    expect(context).to_contain_text("Module 8")
    expect(context).not_to_contain_text("First draft")
    check_module_parts(page, base, "08-statistics-reporting", "Statistics and exploratory multivariate analysis",
                       "the-experimental-unit", "0.1588409")
    page.locator(".module-parts").get_by_role("link", name="Case study").click()
    expect(page.locator("section#step-3-a-pca-coloured-by-treatment")).to_contain_text(
        "42.9", timeout=WEBR_TIMEOUT)
    page.go_back()
    page.locator(".module-parts").get_by_role("link", name="Practice").click()
    expect(page).to_have_url(base + "exercises/statistics-checks.html")
    levels_code = (
        'd <- data.frame(genotype = rep(c("abi1-1", "Col-0"), each = 4),\n'
        '                log2_lum = c(10.5, 10.2, 10.8, 10.4, 10.1, 9.9, 10.3, 10.0))\n'
        'd$genotype <- factor(d$genotype, levels = LEVELS)\n'
        'round(coef(lm(log2_lum ~ genotype, data = d)), 3)')
    check_exercises(page, [
        ("how-many-replicates", "n_per_genotype <- 90\nn_per_genotype",
         "Not quite. Which thing received the genotype independently: the nucleus or the seedling?",
         "n_per_genotype <- 3\nn_per_genotype",
         "Correct: 3 seedlings per genotype. Summarise each seedling first, then compare the 6 seedling values."),
        ("choose-the-reference-level", levels_code.replace("LEVELS", 'c("abi1-1", "Col-0")'),
         "Put Col-0 first in levels; expect coefficients (Intercept) and genotypeabi1-1.",
         levels_code.replace("LEVELS", 'c("Col-0", "abi1-1")'),
         "Correct: the intercept is the Col-0 mean, 10.075, and abi1-1 is 0.4 log2 units higher."),
    ])
    page.get_by_role("link", name="module overview").click()
    page.locator(".module-parts").get_by_role("link", name="Assignment").click()
    page.locator("main").get_by_role("link", name="Cell types in the Arabidopsis root tip").click()
    downloaded = download_starter(page, base, "root-cells-0.1.4.zip")
    with tempfile.TemporaryDirectory(prefix="student project ") as workspace:
        with ZipFile(downloaded) as bundle:
            bundle.extractall(workspace)
        subprocess.run(["Rscript", "--vanilla", "scripts/check_setup.R"],
                       cwd=Path(workspace) / "root-cells", check=True)

    # Module 9: Bioconductor and biological sequences. Biostrings is downloaded and
    # compiled in the browser, so the first result needs a longer wait than usual.
    page.goto(base + "lessons/")
    page.locator("tbody.list tr").nth(8).get_by_role("link").first.click()
    expect(page).to_have_url(base + "lessons/09-sequence-analysis.html")
    context = page.locator("#lesson-context")
    expect(context).to_contain_text("Module 9")
    expect(context).not_to_contain_text("First draft")
    check_module_parts(page, base, "09-sequence-analysis", "Bioconductor and biological sequences",
                       "a-sequence-is-an-object-not-a-string", "29-letter DNAString object",
                       timeout=WEBR_TIMEOUT)
    page.locator(".module-parts").get_by_role("link", name="Case study").click()
    expect(page.locator("section#step-4-gc-content-in-a-sliding-window")).to_contain_text(
        "552", timeout=WEBR_TIMEOUT)
    page.go_back()
    page.locator(".module-parts").get_by_role("link", name="Practice").click()
    expect(page).to_have_url(base + "exercises/sequence-checks.html")
    reads = ('library(Biostrings)\n'
             'reads <- DNAStringSet(c(r1 = "ACGTACGT", r2 = "TTGCA", r3 = "GGGCCCAAATTT"))\n')
    check_exercises(page, [
        ("bases-or-sequences", reads + "n_bases <- length(reads)\nn_bases",
         "Not quite: 5 is the answer. length() counts sequences in a set; width() counts bases in each.",
         reads + "n_bases <- width(reads)[2]\nn_bases",
         "Correct: width(reads)[2] is 5. length(reads) would have given 3, the number of sequences."),
        ("the-other-strand", 'library(Biostrings)\nprimer <- DNAString("ATGGCTTCA")\n'
         'rc <- as.character(reverse(primer))\nrc',
         "Not quite: the answer is TGAAGCCAT. Complement each base and read it backwards, "
         "which reverseComplement() does in one step.",
         'library(Biostrings)\nprimer <- DNAString("ATGGCTTCA")\n'
         'rc <- as.character(reverseComplement(primer))\nrc',
         "Correct: TGAAGCCAT. reverse() alone would have given ACTTCGGTA, which is not DNA anyone can use."),
    ])
    page.get_by_role("link", name="module overview").click()
    page.locator(".module-parts").get_by_role("link", name="Assignment").click()
    page.locator("main").get_by_role("link", name="Design guide RNAs for PDS3").click()
    downloaded = download_starter(page, base, "guide-design-0.1.4.zip")
    with tempfile.TemporaryDirectory(prefix="student project ") as workspace:
        with ZipFile(downloaded) as bundle:
            bundle.extractall(workspace)
        subprocess.run(["Rscript", "--vanilla", "scripts/check_setup.R"],
                       cwd=Path(workspace) / "guide-design", check=True)

    page.goto(base + "lessons/")
    page.locator("tbody.list tr").nth(9).get_by_role("link").first.click()
    expect(page).to_have_url(base + "lessons/10-genomic-ranges.html")
    context = page.locator("#lesson-context")
    expect(context).to_contain_text("Module 10")
    expect(context).not_to_contain_text("First draft")
    check_module_parts(page, base, "10-genomic-ranges", "Genomic intervals and annotation",
                       "a-granges-holds-the-chromosome-the-interval-and-the-strand",
                       "GRanges object with 3 ranges", timeout=WEBR_TIMEOUT)
    page.locator(".module-parts").get_by_role("link", name="Case study").click()
    expect(page.locator("section#step-3-the-two-files-do-not-agree-on-chromosome-names"))\
        .to_contain_text("151", timeout=WEBR_TIMEOUT)
    page.go_back()
    page.locator(".module-parts").get_by_role("link", name="Practice").click()
    expect(page).to_have_url(base + "exercises/interval-checks.html")
    bed = "bed_start <- 999\nbed_end <- 2400\ngr_start <- bed_start + 1\n"
    tail = "c(start = gr_start, width = bp)"
    genes = (
        'library(GenomicRanges)\ngenes <- GRanges("Chr1", IRanges(c(1000, 5000), c(2000, 6000)),\n'
        '                 strand = c("+", "-"))\n')
    starts = "\nstarts <- start(tss)\nstarts"
    check_exercises(page, [
        ("from-bed-to-one-based",
         bed + "bp <- bed_end - bed_start + 1\n" + tail,
         "Not quite: the start is 1000 and the width is 1401. Add one to the start only, "
         "and take the width straight from the file.",
         bed + "bp <- bed_end - bed_start\n" + tail,
         "Correct: start 1000, width 1401. The end stays at 2400."),
        ("the-first-base-of-a-gene",
         genes + 'tss <- resize(genes, width = 1, fix = "end")' + starts,
         "Not quite: the answer is 1000 and 6000. Use resize(genes, 1, fix = 'start'), "
         "which is strand-aware; start(genes) is not.",
         genes + 'tss <- resize(genes, width = 1, fix = "start")' + starts,
         "Correct: 1000 and 6000. For the minus-strand gene the start is the right-hand end."),
    ])
    page.get_by_role("link", name="module overview").click()
    page.locator(".module-parts").get_by_role("link", name="Assignment").click()
    page.locator("main").get_by_role("link", name="Annotate the EMS variants").click()
    downloaded = download_starter(page, base, "variant-annotation-0.1.3.zip")
    with tempfile.TemporaryDirectory(prefix="student project ") as workspace:
        with ZipFile(downloaded) as bundle:
            bundle.extractall(workspace)
        subprocess.run(["Rscript", "--vanilla", "scripts/check_setup.R"],
                       cwd=Path(workspace) / "variant-annotation", check=True)

    page.goto(base + "lessons/")
    page.locator("tbody.list tr").nth(10).get_by_role("link").first.click()
    expect(page).to_have_url(base + "lessons/11-r-packages.html")
    context = page.locator("#lesson-context")
    expect(context).to_contain_text("Module 11")
    expect(context).not_to_contain_text("First draft")
    check_module_parts(page, base, "11-r-packages", "R packages",
                       "description-the-packages-identity-card",
                       "Package: asmqc", timeout=WEBR_TIMEOUT)
    page.locator(".module-parts").get_by_role("link", name="Case study").click()
    # The package ranks the scaffolded assembly first, on gaps counted as sequence.
    expect(page.locator("section#step-1-the-ranking"))\
        .to_contain_text("24722", timeout=WEBR_TIMEOUT)
    page.go_back()
    page.locator(".module-parts").get_by_role("link", name="Practice").click()
    expect(page).to_have_url(base + "exercises/package-checks.html")
    n50 = ("lengths <- c(9, 8, 5, 3, 3, 2)\n"
           "ordered <- sort(lengths, decreasing = TRUE)\n")
    n50_tail = ("half <- sum(lengths) / 2\n"
                "position <- which(running >= half)[1]\n"
                "c(n50 = ordered[position], l50 = position)")
    gaps = 'scaffold <- paste0("ACGTACGTAC", strrep("N", 15), "ACGTNACGTACGT")\n'
    gaps_tail = "\nnchar(pieces[nchar(pieces) > 0])"
    check_exercises(page, [
        ("n50-by-hand",
         n50 + "running <- cumsum(sort(lengths))\n" + n50_tail,
         "Not quite: the answer is N50 8, L50 2. Use cumsum() on the sorted lengths "
         "and compare with sum(lengths) / 2.",
         n50 + "running <- cumsum(ordered)\n" + n50_tail,
         "Correct: N50 is 8 kb and L50 is 2. The total is 30, half is 15, and 9 + 8 = 17 "
         "is the first running total to reach it."),
        ("a-scaffold-is-not-a-contig",
         gaps + 'pieces <- unlist(strsplit(scaffold, "N"))' + gaps_tail,
         "Not quite: the answer is 10 and 13. Split on a run of at least ten N, "
         "written [Nn]{10,}, so the single N survives.",
         gaps + 'pieces <- unlist(strsplit(scaffold, "[Nn]{10,}"))' + gaps_tail,
         "Correct: 10 and 13. The ambiguous base stays inside the second contig, so the "
         "two contigs account for all 23 determined bases."),
    ])
    page.get_by_role("link", name="module overview").click()
    page.locator(".module-parts").get_by_role("link", name="Assignment").click()
    page.locator("main").get_by_role("link", name="Compare four draft assemblies").click()
    downloaded = download_starter(page, base, "contig-stats-0.1.4.zip")
    with tempfile.TemporaryDirectory(prefix="student project ") as workspace:
        with ZipFile(downloaded) as bundle:
            bundle.extractall(workspace)
        subprocess.run(["Rscript", "--vanilla", "scripts/check_setup.R"],
                       cwd=Path(workspace) / "contig-stats", check=True)

    page.goto(base + "lessons/")
    page.locator("tbody.list tr").nth(11).get_by_role("link").first.click()
    expect(page).to_have_url(base + "lessons/12-shiny.html")
    context = page.locator("#lesson-context")
    expect(context).to_contain_text("Module 12")
    expect(context).not_to_contain_text("First draft")
    check_module_parts(page, base, "12-shiny", "Interactive applications with Shiny",
                       "what-a-shiny-app-is", "shiny.appobj")
    page.locator(".module-parts").get_by_role("link", name="Case study").click()
    # Kim's map pairs counts with cells by position: right total, wrong cells.
    expect(page.locator("section#step-2-pin-both-outputs-with-testserver"))\
        .to_contain_text("Expressing cells on the map: 187", timeout=WEBR_TIMEOUT)
    expect(page.locator("section#the-repaired-server"))\
        .to_contain_text(re.compile(r"endodermis\s+216\s+81\.9"), timeout=WEBR_TIMEOUT)
    page.go_back()
    page.locator(".module-parts").get_by_role("link", name="Practice").click()
    expect(page).to_have_url(base + "exercises/shiny-checks.html")
    renders = 'for_text <- "{}"\nfor_table <- "renderTable"\nfor_plot <- "renderPlot"\nc(for_text, for_table, for_plot)'
    reads = ('reads <- data.frame(sample = c("root_1", "root_2", "leaf_1"),\n'
             '                    reads = c(41200, 38900, 12050))\n'
             'server <- function(input, output, session) {{\n'
             '  output${} <- renderTable(reads[reads$reads >= input$min_reads, ])\n'
             '}}\n'
             'shown <- NULL\n'
             'testServer(server, {{\n'
             '  session$setInputs(min_reads = 20000)\n'
             '  shown <<- tryCatch(output$summary, error = function(e) conditionMessage(e))\n'
             '}})\n'
             'shown')
    check_exercises(page, [
        ("which-render-function", renders.format("renderPrint"),
         "Not quite: textOutput pairs with renderText, tableOutput with renderTable and "
         "plotOutput with renderPlot. Write the three names as strings.",
         renders.format("renderText"),
         "Correct. The output function reserves an empty place on the page; the render "
         "function in the server fills it, and the ID in quotes links the two."),
        ("the-output-nobody-displays", reads.format("sumary"),
         "Not quite: the server must assign to output$summary, spelt exactly as in "
         "tableOutput('summary'). The table should show root_1 and root_2.",
         reads.format("summary"),
         "Correct. The table now reaches output$summary and shows the two root samples. Any "
         "other name creates an output that the page never displays, and Shiny does not warn you."),
    ])
    page.get_by_role("link", name="module overview").click()
    page.locator(".module-parts").get_by_role("link", name="Assignment").click()
    page.locator("main").get_by_role("link", name="Root-tip cell explorer").click()
    downloaded = download_starter(page, base, "cell-explorer-0.1.4.zip")
    with tempfile.TemporaryDirectory(prefix="student project ") as workspace:
        with ZipFile(downloaded) as bundle:
            bundle.extractall(workspace)
        subprocess.run(["Rscript", "--vanilla", "scripts/check_setup.R"],
                       cwd=Path(workspace) / "cell-explorer", check=True)

    check_catalogues(page, base)
    check_lesson_navigation(page, base)
    check_workshop_download(page, base)

    page.close()
    fallback = browser.new_page(java_script_enabled=False)
    fallback.goto(base + "exercises/growth-vectors.html")
    expect(fallback.get_by_role("heading", name="Local practice")).to_be_visible()
    check_narrow_layout(browser, base)
    browser.close()


def check_browsers(base, engines=("chromium", "firefox")):
    with sync_playwright() as pw:
        for name in engines:
            engine = getattr(pw, name)
            check_browser(engine, base)
            print(f"{engine.name}: verified student journey at {base}", flush=True)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--base-url", help="Test a published site instead of the local render")
    parser.add_argument("--engine", choices=["chromium", "firefox", "both"], default="both",
                        help="Browser to run the journey in (default: both, one after the other)")
    args = parser.parse_args()
    engines = ("chromium", "firefox") if args.engine == "both" else (args.engine,)
    if args.base_url:
        check_browsers(args.base_url.rstrip("/") + "/", engines)
        raise SystemExit(0)

    with tempfile.TemporaryDirectory() as root:
        os.symlink(Path("website/_site").resolve(), Path(root) / "r_for_biologists")
        handler = partial(SimpleHTTPRequestHandler, directory=root)
        with ThreadingHTTPServer(("127.0.0.1", 0), handler) as server:
            Thread(target=server.serve_forever, daemon=True).start()
            base = f"http://127.0.0.1:{server.server_port}/r_for_biologists/"
            check_browsers(base, engines)
            server.shutdown()
