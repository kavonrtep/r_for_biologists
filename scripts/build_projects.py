"""Build and smoke-test deterministic, allowlisted Pages downloads."""
import argparse
import hashlib
import json
from pathlib import Path
import re
import shutil
import subprocess
import tempfile
from zipfile import ZIP_DEFLATED, ZipFile, ZipInfo

import yaml


def archive_path(name):
    parts = name.split("/")
    return name in {".gitignore", ".vscode/settings.json"} or all(
        re.fullmatch(r"[a-zA-Z0-9_-][a-zA-Z0-9._-]*", part)
        and part.lower() not in {"solutions", "private", "cache", "library", "__pycache__"}
        for part in parts
    )


def starter_sources(slug, files):
    root = Path("starters") / slug
    allowed = set(files)
    required = {"README.md", "TASKS.md", "AGENTS.md", ".gitignore", "scripts/check_setup.R"}
    if not required.issubset(allowed) or len(allowed) != len(files):
        raise ValueError(f"{slug}: missing required files or duplicate manifest entry")
    entries = list(root.rglob("*"))
    actual = {p.relative_to(root).as_posix() for p in entries if p.is_file()}
    if actual != allowed or root.is_symlink() or any(p.is_symlink() for p in entries):
        raise ValueError(f"{slug}: source tree differs from the explicit file allowlist")
    return {name: root / name for name in allowed}


def example_sources(files):
    root = Path("examples").resolve()
    sources = {}
    for destination, source_name in files.items():
        source = root / source_name
        if not archive_path(source_name) or source.resolve() != source or not source.is_file():
            raise ValueError(f"Invalid source in worked example: {source_name}")
        sources[destination] = source
    if not {"README.md", "check_setup.R"}.issubset(sources):
        raise ValueError("Worked examples require a README and a setup check")
    return sources


def build(project, output):
    slug, version = project["id"], project["version"]
    if not re.fullmatch(r"[a-z0-9]+(?:-[a-z0-9]+)*", slug) or not re.fullmatch(r"\d+\.\d+\.\d+", version):
        raise ValueError(f"Invalid project identifier or version: {slug} {version}")
    if "example_files" in project:
        sources = example_sources(project["example_files"])
        setup_check = "check_setup.R"
    else:
        sources = starter_sources(slug, project["files"])
        setup_check = "scripts/check_setup.R"
    for name in sources:
        if not archive_path(name):
            raise ValueError(f"{slug}: disallowed archive path {name}")
    filename = f"{slug}-{version}.zip"
    with tempfile.TemporaryDirectory() as tmp:
        stage = Path(tmp)
        archive = stage / filename
        for name in ("LICENSE.md", "LICENSES/MIT.txt", "LICENSES/CC-BY-4.0.txt"):
            if name in sources:
                raise ValueError(f"{slug}: reserved shared license path {name}")
            sources[name] = Path(name)
        with ZipFile(archive, "w") as bundle:
            for name, source in sorted(sources.items()):
                entry = ZipInfo(f"{slug}/{name}")
                entry.external_attr = 0o100644 << 16
                bundle.writestr(entry, source.read_bytes(), compress_type=ZIP_DEFLATED)
        with ZipFile(archive) as bundle:
            bundle.extractall(stage)
        subprocess.run(["Rscript", "--vanilla", setup_check], cwd=stage / slug, check=True)
        digest = hashlib.sha256(archive.read_bytes()).hexdigest()
        output.mkdir(parents=True, exist_ok=True)
        shutil.copyfile(archive, output / filename)
        (output / (filename + ".sha256")).write_text(f"{digest}  {filename}\n")
        size = archive.stat().st_size
        print(f"{filename}: {size} bytes, SHA-256 {digest}")
        return {"id": slug, "version": version, "filename": filename, "bytes": size, "sha256": digest}


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--target", choices=["pages"], required=True)
    parser.parse_args()
    projects = yaml.safe_load(Path("manifests/projects.yml").read_text())["projects"]
    if len({project["id"] for project in projects}) != len(projects):
        raise ValueError("Duplicate project IDs")
    output = Path("website/downloads")
    with tempfile.TemporaryDirectory() as tmp:
        stage = Path(tmp)
        manifest = [build(project, stage) for project in projects]
        (stage / "manifest.json").write_text(json.dumps(manifest, indent=2) + "\n")
        output.mkdir(parents=True, exist_ok=True)
        for artifact in stage.iterdir():
            shutil.copyfile(artifact, output / artifact.name)
    # Remove archives of earlier versions, so that only the current ones are published.
    current = {record["filename"] for record in manifest}
    for old in output.glob("*.zip*"):
        if old.name.removesuffix(".sha256") not in current:
            old.unlink()
