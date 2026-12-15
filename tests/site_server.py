"""Serve website/_site at /r_for_biologists/, as GitHub Pages does."""
import os
import tempfile
from contextlib import contextmanager
from functools import partial
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from threading import Thread


class QuietHandler(SimpleHTTPRequestHandler):
    def log_message(self, *args):
        pass


@contextmanager
def serve_site(site="website/_site"):
    with tempfile.TemporaryDirectory() as root:
        os.symlink(Path(site).resolve(), Path(root) / "r_for_biologists")
        server = ThreadingHTTPServer(("127.0.0.1", 0), partial(QuietHandler, directory=root))
        Thread(target=server.serve_forever, daemon=True).start()
        try:
            yield f"http://127.0.0.1:{server.server_port}/r_for_biologists/"
        finally:
            server.shutdown()
