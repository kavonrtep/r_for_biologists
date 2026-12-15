#!/usr/bin/env bash
# Create the browser-test environment in .venv-test (ignored by Git) and install the browsers.
set -euo pipefail
cd "$(dirname "$0")/.."
python3 -m venv .venv-test
.venv-test/bin/pip install -q -r tests/requirements.txt
.venv-test/bin/python -m playwright install chromium firefox
echo "Browser-test environment ready: .venv-test"
