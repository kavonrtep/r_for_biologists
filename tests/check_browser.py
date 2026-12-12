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
    section = page.locator("section#assign-a-sampling-time")
    editor = section.locator(".cm-content")
    expect(editor).to_be_visible(timeout=120_000)
    for value, feedback in [
        ("15", "Store the numeric duration in interval, then return it."),
        ("30", "The interval is 30 minutes."),
    ]:
        editor.fill(f"interval <- {value}\ninterval")
        editor.press("Control+Enter")
        expect(section.get_by_text(feedback, exact=True)).to_be_visible(timeout=120_000)
    page.reload()
    expect(editor).to_contain_text("______", timeout=120_000)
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
