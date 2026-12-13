"""Exercise the rendered student journey on a server mounted at the project path."""
import argparse
import hashlib
import os
import subprocess
from zipfile import ZipFile
from pathlib import Path
import tempfile
from functools import partial
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
from threading import Thread

from playwright.sync_api import expect, sync_playwright


def check_browser(engine, base):
    browser = engine.launch()
    page = browser.new_page()
    page.on("pageerror", lambda error: print(f"{engine.name}: {error}", flush=True))
    page.on("requestfailed", lambda req: print(f"{engine.name}: {req.url} {req.failure}", flush=True))
    page.goto(base)
    page.get_by_role("link", name="explore the learning path").click()
    rows = page.locator("tbody.list tr")
    expect(rows).to_have_count(12)
    expect(rows.first).to_contain_text("Practise assignment, arithmetic, and indexing")
    rows.first.get_by_role("link", name="Read a growth curve in R").click()
    page.get_by_role("link", name="three R exercises").click()
    exercises = [
        ("assign-a-sampling-time", "interval <- 15\ninterval", "Store the numeric duration in interval, then return it.",
         "interval <- 30\ninterval", "The interval is 30 minutes."),
        ("subtract-the-blank", "c(0.12, 0.18, 0.27)", "Check the subtraction and return one corrected value per reading.",
         "c(0.12, 0.18, 0.27) - 0.02", "All three readings are corrected."),
        ("select-observation-times", "c(30, 60)", "Check the boundary at 0.20 and return time in minutes.",
         "60", "Only the last measurement exceeds 0.20."),
    ]
    for section_id, wrong, hint, right, success in exercises:
        section = page.locator(f"section#{section_id}")
        editor = section.locator(".cm-content")
        expect(editor).to_be_visible(timeout=120_000)
        for code, feedback in ((wrong, hint), (right, success)):
            editor.click()
            editor.press("Control+a")
            page.keyboard.insert_text(code)
            editor.press("Control+Enter")
            try:
                expect(section.get_by_text(feedback, exact=True)).to_be_visible(timeout=60_000)
            except AssertionError:
                print(f"{engine.name}, {section_id}: {section.inner_text()}", flush=True)
                raise
    page.reload()
    expect(page.locator("section#select-observation-times .cm-content")).to_contain_text(
        "______", timeout=120_000)
    page.get_by_role("link", name="module 1 to interpret the threshold", exact=False).click()
    page.get_by_role("link", name="two-culture starter").click()
    with page.expect_download() as download:
        page.get_by_role("link", name="Download the starter", exact=False).click()
    archive_name = download.value.suggested_filename
    assert archive_name == "bacterial-growth-0.1.1.zip"
    expected_archive = Path("website/downloads") / archive_name
    downloaded = download.value.path()
    digest = hashlib.sha256(downloaded.read_bytes()).hexdigest()
    assert digest == hashlib.sha256(expected_archive.read_bytes()).hexdigest()
    checksum = page.request.get(base + "downloads/" + archive_name + ".sha256")
    assert checksum.ok and checksum.text().split() == [digest, archive_name]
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
    page.close()
    fallback = browser.new_page(java_script_enabled=False)
    fallback.goto(base + "exercises/growth-vectors.html")
    expect(fallback.get_by_role("heading", name="Local practice")).to_be_visible()
    browser.close()


def check_browsers(base):
    with sync_playwright() as pw:
        for engine in (pw.chromium, pw.firefox):
            check_browser(engine, base)
            print(f"{engine.name}: verified student journey at {base}", flush=True)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--base-url", help="Test a published site instead of the local render")
    args = parser.parse_args()
    if args.base_url:
        check_browsers(args.base_url.rstrip("/") + "/")
        raise SystemExit(0)

    with tempfile.TemporaryDirectory() as root:
        os.symlink(Path("website/_site").resolve(), Path(root) / "r_for_biologists")
        handler = partial(SimpleHTTPRequestHandler, directory=root)
        with ThreadingHTTPServer(("127.0.0.1", 0), handler) as server:
            Thread(target=server.serve_forever, daemon=True).start()
            base = f"http://127.0.0.1:{server.server_port}/r_for_biologists/"
            check_browsers(base)
            server.shutdown()
