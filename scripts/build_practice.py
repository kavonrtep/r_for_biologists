"""Build the Positron practice folders: each module's browser code as R scripts.

For every module hub (website/lessons/*.qmd with `module: true`) this writes a folder
with the code of its Concepts guide (concepts.R), its case study (case-study.R) and its
practice exercises (practice.R, checked by checks.R), plus the data those pages use.
The folders are zipped into website/downloads/practice/ with a manifest; the classroom
server installs them for the `course-practice` command (classroom/install-practice.sh).

  python3 scripts/build_practice.py [--out website/downloads/practice] [--keep DIR]
"""
import argparse
import hashlib
import json
import re
import shutil
import tempfile
import textwrap
from pathlib import Path
from zipfile import ZIP_DEFLATED, ZipFile, ZipInfo

from course_qmd import FENCE, OPTION, front_matter

SITE = Path("website")
BASE = "https://kavonrtep.github.io/r_for_biologists/"
BIOC = {"Biostrings", "GenomicRanges", "DESeq2", "SingleCellExperiment", "scuttle", "scran",
        "scater", "bluster", "edgeR", "ggtree", "treeio", "Gviz", "trackViewer", "rtracklayer",
        "IRanges", "BSgenome", "GenomicFeatures"}
BLANK = "______"
WIDTH = 88


def _inline(text):
    text = re.sub(r"\[([^\]]+)\]\{\.[\w-]+\}", r"\1", text)           # [Write]{.level-w}
    text = re.sub(r"\[([^\]]+)\]\([^)]+\)", r"\1", text)                 # links
    text = text.replace("**", "").replace("\\", "")
    return re.sub(r"(?<![\w*])\*([^*\n]+)\*(?!\w)", r"\1", text)      # *italic*


ITEM = re.compile(r"^(\s*)([-*+]|\d+[.)])\s+(.*)$")


def comment(text, prefix="# "):
    """Markdown to R comment lines that keep its shape: paragraphs, list items (one per
    line, with a hanging indent), headings, code blocks and tables."""
    width = WIDTH - len(prefix)
    out = []

    def wrap(words, first, rest):
        # Keep short inline code on one line: protect its spaces while wrapping.
        words = re.sub(r"`[^`]{1,40}`", lambda m: m.group(0).replace(" ", "\x00"), words)
        lines = textwrap.wrap(words, width, initial_indent=first, subsequent_indent=rest,
                              break_on_hyphens=False) or [first.rstrip()]
        return [line.replace("\x00", " ") for line in lines]

    for block in re.split(r"\n\s*\n", text.strip("\n")):
        lines = [line for line in block.splitlines() if not line.strip().startswith(":::")]
        if not any(line.strip() for line in lines):
            continue
        para = []
        if lines[0].lstrip().startswith("```"):                         # code block
            out += ["  " + line for line in lines if not line.lstrip().startswith("```")]
        elif all(line.lstrip().startswith("|") for line in lines):     # table
            out += [_inline(line) for line in lines if not re.match(r"^\s*\|[-:| ]+\|\s*$", line)]
        elif re.match(r"^#{1,6} ", lines[0]):                          # heading
            title = _inline(lines[0].lstrip("#").strip())
            out += [title, "-" * min(len(title), width)]
            para = lines[1:]
        elif any(ITEM.match(line) for line in lines):                  # list
            items, lead = [], []
            for line in lines:
                m = ITEM.match(line)
                if m:
                    items.append([m.group(1), m.group(2), m.group(3).strip()])
                elif items:
                    items[-1][2] += " " + line.strip()
                else:
                    lead.append(line.strip())
            if lead:
                out += wrap(_inline(" ".join(lead)), "", "")
            wrapped = []
            for indent, marker, body in items:
                first = indent + marker + " "
                wrapped.append(wrap(_inline(body), first, " " * len(first)))
            spaced = any(len(w) > 1 for w in wrapped)
            for i, w in enumerate(wrapped):
                if spaced and i:
                    out.append("")
                out += w
        else:
            para = lines
        if para:
            out += wrap(_inline(" ".join(line.strip() for line in para)), "", "")
        out.append("")
    while out and out[-1] == "":
        out.pop()
    return [prefix + line if line.strip() else "#" for line in out]


def blocks(text):
    """Yield ('heading', level, title), ('prose', text) and ('cell', cell) in page order."""
    lines = text.split("\n")
    _, body = front_matter(text)
    i, prose = body - 1, []

    def flush():
        if prose and "".join(prose).strip():
            yield ("prose", "\n".join(prose))
        prose.clear()

    while i < len(lines):
        line = lines[i]
        heading = re.match(r"^(#{2,3}) (.+?)\s*(\{.*\})?$", line)
        if FENCE.match(line):
            yield from flush()
            engine = FENCE.match(line).group(1)
            j, options = i + 1, {}
            while j < len(lines) and OPTION.match(lines[j]):
                key, value = OPTION.match(lines[j]).groups()
                options[key] = value
                j += 1
            start = j
            while j < len(lines) and lines[j] != "```":
                j += 1
            yield ("cell", {"engine": engine, "options": options, "code": "\n".join(lines[start:j])})
            i = j + 1
            continue
        if line.startswith("```"):                     # other code blocks: skip
            yield from flush()
            j = i + 1
            while j < len(lines) and not lines[j].startswith("```"):
                j += 1
            i = j + 1
            continue
        if heading:
            yield from flush()
            yield ("heading", len(heading.group(1)), heading.group(2))
        elif line.startswith(":::") or line.startswith("{{<"):
            yield from flush()
            prose.append(line)
            yield from flush()
        else:
            prose.append(line)
        i += 1
    yield from flush()


class Data:
    """Collects the data files a module's pages use, and rewrites paths that leave the page."""

    def __init__(self):
        self.files = {}

    def resource(self, page_dir, name):
        source = (page_dir / name).resolve()
        if source.is_file():
            self.files[name] = source

    def rewrite(self, code, page_dir):
        def fix(match):
            path = match.group(2)
            source = (page_dir / path).resolve()
            if not source.is_file() or path.endswith(".R") and "_R/" in path:
                return match.group(0)
            name = "data/" + source.name
            self.files[name] = source
            return f'{match.group(1)}{name}{match.group(1)}'
        return re.sub(r'(["\'])(\.\./[^"\']+)\1', fix, code)


def parses(code):
    """True if R can parse the code (R is on the PATH wherever the site is built)."""
    import subprocess
    run = subprocess.run(["Rscript", "--vanilla", "-e", "invisible(parse(file('stdin')))"],
                         input=code, capture_output=True, text=True)
    return run.returncode == 0


def page_script(page, data, title, url):
    text = page.read_text(encoding="utf-8")
    meta, _ = front_matter(text)
    for name in meta.get("resources") or []:
        data.resource(page.parent, name)
    out = [f"# {title}", f"# {meta.get('title', '')}", "# The page:", f"#   {url}", "#",
           "# Run the code section by section (Ctrl+Enter runs the current line or selection)",
           "# and read the page alongside. Paths are relative to this folder: open the folder",
           "# in Positron with File > Open Folder, or setwd() to it.", ""]
    packages = (meta.get("webr") or {}).get("packages") or []
    if packages:
        out += [f"library({p})" for p in packages] + [""]
    for kind, *rest in blocks(text):
        if kind == "heading":
            level, heading = rest
            if len(heading) > 60 or heading.startswith("Check yourself"):
                out += [""] + comment(heading) + [""]          # a question, not a section
            else:
                out += ["", ("# " if level == 2 else "## ") + heading + " ----", ""]
        elif kind == "prose":
            para = rest[0].strip()
            if re.match(r"^\*\*(Predict|Check yourself)", para):
                out += comment(para) + [""]
        else:
            cell = rest[0]
            opts, code = cell["options"], cell["code"]
            if "exercise" in opts or opts.get("output") == "asis" or "data_preview" in code:
                continue
            if not code.strip():
                continue
            code = data.rewrite(code, page.parent)
            if opts.get("eval") == "false":
                out += ["# Shown on the page but not run there:"] + ["# " + l if l else "#" for l in code.split("\n")]
            else:
                if opts.get("error") == "true" and not parses(code):
                    out.append("# A syntax error on purpose. Remove the # signs to try it.")
                    out += ["# " + l if l else "#" for l in code.split("\n")]
                else:
                    if opts.get("error") == "true":
                        out.append("# This example stops with an error on purpose.")
                    out += code.split("\n")
            out.append("")
    return "\n".join(out).rstrip() + "\n", text


def practice_scripts(page, data, title, url):
    """practice.R with each exercise inside check("id", { ... }), and checks.R."""
    text = page.read_text(encoding="utf-8")
    meta, _ = front_matter(text)
    for name in meta.get("resources") or []:
        data.resource(page.parent, name)
    packages = (meta.get("webr") or {}).get("packages") or []
    head = [f"# {title}", f"# {meta.get('title', '')}", "# The page:", f"#   {url}", "#",
            "# Replace each `______` and run the whole check(\"id\", { ... }) call: select it, or put",
            "# the cursor on its first line and press Ctrl+Enter. check() runs your code, prints the",
            "# result and says whether it is correct. The solutions are on the page, hidden.", "",
            'source("checks.R")'] + [f"library({p})" for p in packages] + [""]
    out, checks = head, []
    exercises, hints, order = {}, {}, []
    current, prose_after_heading = None, []
    hint_open = None
    for kind, *rest in blocks(text):
        if kind == "heading":
            current = rest[1]
            out += ["", *comment(current + " ----"), ""]
            prose_after_heading = []
        elif kind == "prose":
            para = rest[0]
            m = re.match(r'^::: *\{\.hint exercise="([^"]+)"\}', para.strip())
            if m:
                hint_open = m.group(1)
                continue
            if para.strip().startswith(":::"):
                hint_open = None
                continue
            if hint_open:
                hints[hint_open] = para
                continue
            if current and not any(e for e in order if exercises[e].get("heading") == current):
                out += comment(para) + [""]
        else:
            cell = rest[0]
            opts, code = cell["options"], data.rewrite(cell["code"], page.parent)
            eid = opts.get("exercise")
            if not eid:
                if code.strip():
                    out += code.split("\n") + [""]
                continue
            entry = exercises.setdefault(eid, {"heading": current})
            if eid not in order:
                order.append(eid)
                out.append(f"@@EXERCISE {eid}@@")
            role = next((r for r in ("check", "solution", "setup") if opts.get(r) == "true"), "code")
            entry[role] = code
    lines = []
    for line in out:
        m = re.match(r"^@@EXERCISE (.+)@@$", line)
        if not m:
            lines.append(line)
            continue
        eid = m.group(1)
        entry = exercises[eid]
        body = re.sub(r"""(?<![`\w"'])_{3,}(?![`\w"'])""", "`" + BLANK + "`", entry.get("code", ""))
        if parses(body):
            lines.append(f'check("{eid}", {{')
            lines += ["  " + l if l else "" for l in body.split("\n")]
            lines.append("})")
        else:
            lines += ["# This code cannot run as it is: fixing it is the exercise. Edit it inside the",
                      "# quotes, then run the whole check() call."]
            lines.append(f'check("{eid}", r"---(')
            lines += body.split("\n")
            lines.append(')---")')
        if eid in hints:
            lines += comment("Hint: " + hints[eid])
        lines.append("")
        checks.append((eid, entry.get("setup"), entry["check"]))
    practice = "\n".join(lines).rstrip() + "\n"
    check_lines = [
        f"# Checks for {title}: the same checks as the page. Sourced by practice.R.",
        "",
        "check <- function(id, code) {",
        "  user <- substitute(code)",
        "  spec <- .checks[[id]]",
        "  if (is.null(spec)) stop(\"There is no exercise called \", id, call. = FALSE)",
        "  env <- new.env(parent = globalenv())",
        "  if (!is.null(spec$setup)) eval(spec$setup, env)",
        "  if (is.character(user)) {",
        "    user <- tryCatch(parse(text = user), error = function(e) e)",
        "    if (inherits(user, \"error\")) {",
        "      cat(\"Not yet. R cannot read the code: \", conditionMessage(user), \"\\n\", sep = \"\")",
        "      return(invisible(FALSE))",
        "    }",
        "    user <- as.call(c(as.name(\"{\"), as.list(user)))",
        "  }",
        "  result <- tryCatch(eval(user, env), error = function(e) e)",
        "  if (inherits(result, \"error\")) {",
        "    message <- conditionMessage(result)",
        f"    if (grepl(\"{BLANK}\", message, fixed = TRUE)) message <- \"replace every {BLANK} first\"",
        "    cat(\"Not yet. The code stopped with an error: \", message, \"\\n\", sep = \"\")",
        "    return(invisible(FALSE))",
        "  }",
        "  print(result)",
        "  graded <- new.env(parent = globalenv())",
        "  assign(\".result\", result, graded)",
        "  assign(\".envir_result\", env, graded)",
        "  assign(\".user_code\", paste(deparse(user), collapse = \"\\n\"), graded)",
        "  verdict <- eval(spec$check, graded)",
        "  cat(if (isTRUE(verdict$correct)) \"Correct. \" else \"Not yet. \", verdict$message, \"\\n\", sep = \"\")",
        "  invisible(isTRUE(verdict$correct))",
        "}",
        "",
        ".checks <- list(",
    ]
    items = []
    for eid, setup, check in checks:
        setup_q = "NULL" if not setup else "quote({\n" + indent(setup, 4) + "\n  })"
        items.append(f"  `{eid}` = list(\n    setup = {setup_q},\n    check = quote({{\n"
                     + indent(check, 4) + "\n    })\n  )")
    check_lines.append(",\n".join(items))
    check_lines.append(")")
    solutions = [(eid, exercises[eid]["solution"]) for eid in order if "solution" in exercises[eid]]
    return practice, "\n".join(check_lines) + "\n", solutions, packages


VERIFY = r"""
source("checks.R")
results <- character()
for (item in solutions) {
  out <- utils::capture.output(ok <- eval(call("check", item$id, item$code)))
  if (!isTRUE(ok)) results <- c(results, paste0(item$id, ": ", paste(out, collapse = " | ")))
}
for (f in list.files(".", pattern = "[.]R$")) parse(f)
if (length(results)) { cat(results, sep = "\n"); quit(status = 1) }
cat(length(solutions), "solutions pass their checks\n")
"""


def verify(folder, solutions, packages):
    """Run every hidden solution through the generated check(); parse every script."""
    import subprocess
    items = ",\n".join(f'list(id = "{eid}", code = quote({{\n{code}\n}}))' for eid, code in solutions)
    script = ("pdf(NULL)\n" + "".join(f"suppressPackageStartupMessages(library({p}))\n" for p in packages)
              + f"solutions <- list({items})\n" + VERIFY)
    runner = folder.parent / f"verify-{folder.name}.R"
    runner.write_text(script, encoding="utf-8")
    run = subprocess.run(["Rscript", "--vanilla", str(runner)], cwd=folder, capture_output=True, text=True)
    runner.unlink()
    print(f"  {folder.name}: {(run.stdout.strip().splitlines() or [''])[-1]}")
    if run.returncode != 0:
        raise SystemExit(f"{folder.name}: practice checks failed\n{run.stdout}\n{run.stderr}")


def indent(code, n):
    return "\n".join((" " * n + l) if l.strip() else "" for l in code.split("\n"))


def modules():
    for hub in sorted((SITE / "lessons").glob("*.qmd")):
        meta, _ = front_matter(hub.read_text(encoding="utf-8"))
        if meta.get("module"):
            yield hub, meta


def practice_page(lesson_id):
    for page in sorted((SITE / "exercises").glob("*.qmd")):
        meta, _ = front_matter(page.read_text(encoding="utf-8"))
        if meta.get("lesson_id") == lesson_id:
            return page
    return None


def build_module(hub, meta, stage):
    slug = hub.stem
    code = slug.split("-")[0].upper() if slug[0] == "e" else str(int(slug.split("-")[0]))
    folder = stage / slug
    (folder / "data").mkdir(parents=True)
    data = Data()
    label = f"Module {code}" if code[0].isdigit() else f"Extension {code}"
    texts = []
    made = []
    for part, name in (("concepts", "concepts.R"), ("case-study", "case-study.R")):
        page = SITE / "lessons" / slug / f"{part}.qmd"
        if page.is_file():
            script, text = page_script(page, data, label, f"{BASE}lessons/{slug}/{part}.html")
            (folder / name).write_text(script, encoding="utf-8")
            texts.append(text)
            made.append(name)
    exercise_page = practice_page(meta.get("lesson_id"))
    if exercise_page:
        practice, checks, solutions, packages = practice_scripts(exercise_page, data, label,
                                            f"{BASE}exercises/{exercise_page.stem}.html")
        (folder / "practice.R").write_text(practice, encoding="utf-8")
        (folder / "checks.R").write_text(checks, encoding="utf-8")
        texts.append(exercise_page.read_text(encoding="utf-8"))
        made.append("practice.R")
        folder_solutions = (solutions, packages)
    else:
        folder_solutions = None
    for name, source in sorted(data.files.items()):
        target = folder / name
        target.parent.mkdir(parents=True, exist_ok=True)
        shutil.copyfile(source, target)
    if not any((folder / "data").iterdir()):
        (folder / "data").rmdir()
    used = set(re.findall(r"library\((\w+)\)", "\n".join(texts)))
    env = "r-course-bioc" if used & BIOC else "r-course"
    readme = [f"# {label}: {meta['title']}", "",
              f"The code of this module's web pages, to run in Positron on the course server.",
              f"Environment: `{env}`. Positron starts it when you open this folder on the course server",
              "(`.vscode/settings.json`); in a terminal, `conda activate " + env + "`.", "",
              "| File | From the page |", "|---|---|"]
    names = {"concepts.R": "Concepts guide", "case-study.R": "Case study", "practice.R": "Practice exercises (with `checks.R`)"}
    readme += [f"| `{m}` | {names[m]} |" for m in made]
    readme += ["", "Open this folder in Positron (File > Open Folder), open a script and run it section",
               "by section with Ctrl+Enter, reading the page alongside. Nothing here is handed in;",
               "change the code as much as you like. To get a fresh copy, rename this folder and run",
               f"`course-practice {code.lower()}` again.", "",
               f"Module page: {BASE}lessons/{slug}.html", ""]
    (folder / "README.md").write_text("\n".join(readme), encoding="utf-8")
    # Positron starts this R when the folder is opened on the course server.
    (folder / ".vscode").mkdir()
    (folder / ".vscode" / "settings.json").write_text(json.dumps(
        {"positron.r.interpreters.default": f"/opt/miniforge/envs/{env}/bin/R"}, indent=2) + "\n")
    return slug, folder_solutions


def zip_folder(folder, archive):
    with ZipFile(archive, "w") as bundle:
        for path in sorted(p for p in folder.rglob("*") if p.is_file()):
            entry = ZipInfo(path.relative_to(folder.parent).as_posix())
            entry.external_attr = 0o100644 << 16
            bundle.writestr(entry, path.read_bytes(), compress_type=ZIP_DEFLATED)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--out", default="website/downloads/practice")
    parser.add_argument("--keep", help="also copy the unzipped folders here")
    parser.add_argument("--verify", action="store_true",
                        help="run each hidden solution through the generated checks (needs R)")
    args = parser.parse_args()
    out = Path(args.out)
    with tempfile.TemporaryDirectory() as tmp:
        stage = Path(tmp)
        manifest = []
        for hub, meta in modules():
            slug, solutions = build_module(hub, meta, stage)
            if args.verify and solutions:
                verify(stage / slug, *solutions)
            archive = stage / f"{slug}.zip"
            zip_folder(stage / slug, archive)
            digest = hashlib.sha256(archive.read_bytes()).hexdigest()
            manifest.append({"module": slug, "filename": archive.name, "sha256": digest,
                             "bytes": archive.stat().st_size})
            print(f"{archive.name}: {archive.stat().st_size} bytes")
        if out.exists():
            shutil.rmtree(out)
        out.mkdir(parents=True)
        for record in manifest:
            shutil.copyfile(stage / record["filename"], out / record["filename"])
        (out / "manifest.json").write_text(json.dumps(manifest, indent=2) + "\n")
        if args.keep:
            keep = Path(args.keep)
            for record in manifest:
                if (keep / record["module"]).exists():
                    shutil.rmtree(keep / record["module"])
                shutil.copytree(stage / record["module"], keep / record["module"])
