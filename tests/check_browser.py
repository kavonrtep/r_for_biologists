"""Exercise the rendered student journey on a server mounted at the project path."""
import os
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
    page.get_by_role("link", name="first lesson", exact=True).click()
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
    page.get_by_role("link", name="growth project", exact=True).click()
    with page.expect_download() as download:
        page.get_by_role("link", name="Download the starter", exact=False).click()
    assert download.value.suggested_filename == "bacterial-growth-0.1.0.zip"
    page.close()
    fallback = browser.new_page(java_script_enabled=False)
    fallback.goto(base + "exercises/growth-vectors.html")
    expect(fallback.get_by_role("heading", name="Local practice")).to_be_visible()
    browser.close()


if __name__ == "__main__":
    with tempfile.TemporaryDirectory() as root:
        os.symlink(Path("website/_site").resolve(), Path(root) / "r_for_biologists")
        handler = partial(SimpleHTTPRequestHandler, directory=root)
        with ThreadingHTTPServer(("127.0.0.1", 0), handler) as server:
            Thread(target=server.serve_forever, daemon=True).start()
            base = f"http://127.0.0.1:{server.server_port}/r_for_biologists/"
            with sync_playwright() as pw:
                for engine in (pw.chromium, pw.firefox):
                    check_browser(engine, base)
            server.shutdown()
