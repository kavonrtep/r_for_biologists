"""Run each lesson's worked R blocks in a fresh session with temporary outputs."""

from pathlib import Path
import re
import subprocess
import tempfile

for page in sorted(Path("website/lessons").glob("[0-9]*.qmd")):
    blocks = re.findall(r"^```r\n(.*?)^```$", page.read_text(), re.M | re.S)
    if not blocks:
        raise ValueError(f"{page}: no worked R example")
    with tempfile.TemporaryDirectory() as tmp:
        subprocess.run(["Rscript", "--vanilla", "-"], input="\n".join(blocks),
                       text=True, cwd=tmp, check=True)
    print(f"Checked {page.name}")
