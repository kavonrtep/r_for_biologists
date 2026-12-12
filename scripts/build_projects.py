"""Build and smoke-test deterministic, allowlisted Pages downloads."""
import argparse
import hashlib
from pathlib import Path
import re
import shutil
import subprocess
import tempfile
from zipfile import ZIP_DEFLATED, ZipFile, ZipInfo

import yaml


def build(project, output):
    slug, version = project["id"], project["version"]
    if not re.fullmatch(r"[a-z0-9]+(?:-[a-z0-9]+)*", slug) or not re.fullmatch(r"\d+\.\d+\.\d+", version):
        raise ValueError(f"Invalid project identifier or version: {slug} {version}")
    root = Path("starters") / slug
    allowed = set(project["files"])
    entries = list(root.rglob("*"))
    actual = {p.relative_to(root).as_posix() for p in entries if p.is_file()}
    if actual != allowed or root.is_symlink() or any(p.is_symlink() for p in entries):
        raise ValueError(f"{slug}: source tree differs from the explicit file allowlist")
    filename = f"{slug}-{version}.zip"
    with tempfile.TemporaryDirectory() as tmp:
        stage = Path(tmp)
        archive = stage / filename
        with ZipFile(archive, "w") as bundle:
            for name in sorted(allowed):
                entry = ZipInfo(f"{slug}/{name}")
                entry.external_attr = 0o100644 << 16
                bundle.writestr(entry, (root / name).read_bytes(), compress_type=ZIP_DEFLATED)
        with ZipFile(archive) as bundle:
            bundle.extractall(stage)
        subprocess.run(["Rscript", "--vanilla", "scripts/check_setup.R"], cwd=stage / slug, check=True)
        digest = hashlib.sha256(archive.read_bytes()).hexdigest()
        output.mkdir(parents=True, exist_ok=True)
        shutil.copyfile(archive, output / filename)
        (output / (filename + ".sha256")).write_text(f"{digest}  {filename}\n")
        print(f"{filename}: {archive.stat().st_size} bytes, SHA-256 {digest}")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--target", choices=["pages"], required=True)
    parser.parse_args()
    for project in yaml.safe_load(Path("manifests/projects.yml").read_text())["projects"]:
        build(project, Path("website/downloads"))
