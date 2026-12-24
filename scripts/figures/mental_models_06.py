"""Draw the module 6 mental-model figures as SVG (Herbarium colours).

Run: python3 scripts/figures/mental_models_06.py website/lessons/06-reproducible-projects/figures
Everything shown comes from the case-study project (starters/variant-report), run in a scratch
copy: prepare.R reports 22 of 28 calls; the wrong path stops it with exit status 1; the sequenced
EMS lines M01, M02 and M03 carry 7, 6 and 8 variants (mean 7); after the slip that renames m03
to m01 they carry 15, 6 and 0, and the report says 2 lines with 10.5 variants on average.
The git status lines were printed by git in that copy; commit hashes differ on every computer.
"""
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).parent))
from svgkit import (svg, text, arrow, rect, line, GREY, LEAF, LEAF2, SAGE, SAGE2, MARI, INK,  # noqa: E402
                    GROUP, MONO)

OUT = Path(sys.argv[1])
OUT.mkdir(parents=True, exist_ok=True)

INPUT, CODE, OUTPUT = GROUP[1], SAGE2, GROUP[2]
OK_C, BAD_C = LEAF2, MARI


def code(x, y, s, size=13, fill=INK, anchor="start", weight="normal"):
    s = s.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;")
    return (f'<text x="{x}" y="{y}" font-size="{size}" fill="{fill}" text-anchor="{anchor}" '
            f'font-weight="{weight}" xml:space="preserve" {MONO}>{s}</text>')


def box(x, y, w, h, fill=SAGE, stroke=SAGE2, r=8, extra=""):
    return f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="{r}" fill="{fill}" stroke="{stroke}"{extra}/>'


def mark(x, y, good):
    """A tick or a cross, centred on x, y."""
    if good:
        return f'<path d="M{x - 6},{y} l4,5 l9,-11" fill="none" stroke="{OK_C}" stroke-width="2.6"/>'
    return (f'<path d="M{x - 5},{y - 5} l10,10 M{x + 5},{y - 5} l-10,10" fill="none" '
            f'stroke="{BAD_C}" stroke-width="2.6"/>')


# 1. Data flow one way -------------------------------------------------------------------
b = [text(20, 28, "A project: the data flow one way", 17, "600", LEAF)]
rows = [("variant-report/", None, ""),
        ("├── README.md", CODE, "the commands, in order"),
        ("├── .gitignore", CODE, "what Git skips"),
        ("├── data/", None, ""),
        ("│   ├── raw/", INPUT, "calls.tsv, samples.tsv"),
        ("│   └── derived/", OUTPUT, "variants.csv"),
        ("├── scripts/", CODE, "check_setup.R, prepare.R, figure.R"),
        ("├── results/", OUTPUT, "variants.png"),
        ("├── report.qmd", CODE, "text with inline R code"),
        ("└── report.html", OUTPUT, "the rendered report")]
for i, (name, kind, note) in enumerate(rows):
    y = 48 + i * 26
    if kind:
        b.append(rect(20, y, 370, 24, kind, extra=' rx="4"'))
    b.append(code(28, y + 17, name, 13, INK, weight="600" if i == 0 else "normal"))
    b.append(text(180, y + 17, note, 12, fill=GREY))
for j, (fill, lab) in enumerate([(INPUT, "input: as it arrived; never edited; committed"),
                                 (CODE, "code and text: written by you; committed"),
                                 (OUTPUT, "output: rebuilt by the scripts; ignored")]):
    y = 324 + j * 22
    b.append(rect(20, y, 16, 16, fill, extra=' rx="3"'))
    b.append(text(44, y + 13, lab, 12.5))
# the flow
fx, fw = 440, 220
steps = [(INPUT, "data/raw/", "calls.tsv, samples.tsv", "prepare.R"),
         (OUTPUT, "data/derived/variants.csv", "22 of 28 calls passed", "figure.R"),
         (OUTPUT, "results/variants.png", "22 variants in 4 samples", "quarto render report.qmd"),
         (OUTPUT, "report.html", "numbers computed from the data", None)]
for i, (fill, name, note, nxt) in enumerate(steps):
    y = 48 + i * 82
    b.append(box(fx, y, fw, 46, fill, "white", 6))
    b.append(code(fx + 12, y + 20, name, 12.5, INK, weight="600"))
    b.append(text(fx + 12, y + 38, note, 12, fill=GREY))
    if nxt:
        b += arrow(fx + 30, y + 48, fx + 30, y + 80)
        b.append(code(fx + 44, y + 69, nxt, 12, LEAF, weight="600"))
# never back
b.append(f'<path d="M {fx + fw + 2} 153 C {fx + fw + 44} 150, {fx + fw + 44} 74, {fx + fw + 6} 71" fill="none" '
         f'stroke="{BAD_C}" stroke-width="1.8" stroke-dasharray="5 4" marker-end="url(#arr)"/>')
b.append(mark(fx + fw + 34, 112, False))
for k, s in enumerate(["never", "written", "back"]):
    b.append(text(fx + fw + 50, 102 + k * 15, s, 12, "600", BAD_C))
b.append(text(fx, 386, "The test: delete every output, run the README commands,", 12.5, fill=GREY, style="italic"))
b.append(text(fx, 404, "and the same 22 of 28 come back.", 12.5, fill=GREY, style="italic"))
(OUT / "project-flow.svg").write_text(svg(800, 418, b, "The variant-report project as an annotated folder tree, coloured as input, code and output, beside its flow: data/raw is read by prepare.R, which writes data/derived/variants.csv with 22 of 28 calls; figure.R writes results/variants.png; quarto render turns report.qmd into report.html; nothing is written back into data/raw"))

# 2. A relative path starts where you stand -----------------------------------------------
b = [text(20, 28, "A relative path starts where you stand", 17, "600", LEAF)]
tree = ["/", "└── home/", "    └── jana/", "        └── variant-report/", "            ├── data/",
        "            │   └── raw/", "            │       └── calls.tsv", "            └── scripts/",
        "                └── prepare.R"]
for i, s in enumerate(tree):
    y = 70 + i * 26
    if i == 6:
        b.append(rect(16 + 24 * 7.8, y - 17, 9 * 7.8 + 8, 23, INPUT, extra=' rx="3"'))
    b.append(code(20, y, s, 13))


def pin(x, y, letter, colour):
    return [f'<circle cx="{x}" cy="{y}" r="11" fill="{colour}"/>',
            text(x, y + 5, letter, 13, "600", "white", "middle")]


b += pin(262, 148 - 4, "A", OK_C)
b.append(text(280, 148, "you are here", 12, "600", OK_C))
b += pin(232, 252 - 4, "B", BAD_C)
b.append(text(250, 252, "or here?", 12, "600", BAD_C))
b.append(text(20, 330, "The same text, data/raw/calls.tsv, is added", 12.5, fill=GREY, style="italic"))
b.append(text(20, 348, "to the folder you stand in (pwd, getwd()).", 12.5, fill=GREY, style="italic"))
# cases
cx = 372
cases = [("A", OK_C, "Standing in variant-report/", "data/raw/calls.tsv",
          "/home/jana/variant-report/data/raw/calls.tsv", True, "found"),
         ("B", BAD_C, "Standing in scripts/", "data/raw/calls.tsv",
          "/home/jana/variant-report/scripts/data/raw/calls.tsv", False,
          "does not exist in current working directory"),
         ]
y = 56
for letter, colour, head, rel, full, good, note in cases:
    b += pin(cx + 11, y + 10, letter, colour)
    b.append(text(cx + 30, y + 15, head, 13.5, "600"))
    b.append(code(cx + 30, y + 40, rel, 12.5, LEAF, weight="600"))
    b.append(code(cx + 30, y + 62, "→ " + full, 11.5, INK))
    b.append(mark(cx + 40, y + 82, good))
    b.append(text(cx + 54, y + 87, note, 12, "600", colour))
    y += 118
b.append(line(cx, y - 14, 790, y - 14, SAGE2, 1))
b.append(text(cx, y + 8, "Another computer: the project is /home/eva/variant-report/", 13.5, "600"))
b.append(code(cx + 30, y + 34, "data/raw/calls.tsv", 12.5, LEAF, weight="600"))
b.append(mark(cx + 196, y + 30, True))
b.append(text(cx + 212, y + 35, "still works", 12, "600", OK_C))
b.append(code(cx + 30, y + 58, "/home/jana/variant-report/...", 12.5, MARI, weight="600"))
b.append(mark(cx + 262, y + 54, False))
b.append(text(cx + 276, y + 59, "no such folder", 12, "600", BAD_C))
(OUT / "paths.svg").write_text(svg(800, y + 76, b, "A folder tree from the root down to variant-report with data/raw/calls.tsv and scripts/prepare.R. Standing in variant-report, the relative path data/raw/calls.tsv finds the file; standing in scripts, the same text points to scripts/data/raw/calls.tsv, which does not exist. On another computer the relative path still works and an absolute path to /home/jana does not"))

# 3. A program: arguments in, three things out ---------------------------------------------
b = [text(20, 28, "A program: arguments in; output, messages and a status out", 17, "600", LEAF)]
cw = 9.6
b.append(code(20, 74, "$ Rscript --vanilla scripts/prepare.R", 16, INK, weight="600"))
for a, z, lab in ((2, 9, "program"), (10, 19, "option"), (20, 37, "argument")):
    x1, x2 = 20 + a * cw + 1, 20 + z * cw - 3
    b.append(f'<path d="M{x1},84 v6 H{x2} v-6" fill="none" stroke="{GREY}" stroke-width="1.3"/>')
    b.append(text((x1 + x2) / 2, 108, lab, 12.5, "600", GREY, "middle"))
b.append(text(20, 132, "It reads data/raw/calls.tsv and data/raw/samples.tsv.", 12.5, fill=GREY, style="italic"))
# box and channels
b.append(box(430, 48, 120, 84, "white", LEAF2, 8, ' stroke-width="2"'))
b.append(code(490, 86, "prepare.R", 13, LEAF, "middle", "600"))
b.append(text(490, 106, "running in R", 12, fill=GREY, anchor="middle"))
for k, (lab, red) in enumerate([("standard output", "> file"), ("standard error", "2> file"),
                                ("exit status", "echo $?")]):
    yy = 60 + k * 30
    b += arrow(552, yy, 594, yy)
    b.append(text(600, yy + 5, lab, 13, "600"))
    b.append(code(718, yy + 5, red, 12, GREY))
# the table
tx, ty = 20, 160
colw = [200, 285, 285]
heads = ["", "As received: wrong path", "Path fixed"]
cxs = [tx, tx + colw[0], tx + colw[0] + colw[1]]
for j, h in enumerate(heads):
    if h:
        b.append(rect(cxs[j], ty, colw[j], 26, LEAF))
        b.append(text(cxs[j] + 12, ty + 18, h, 13, "600", "white"))
trows = [("standard output", "cat(): results", [["(nothing)"], ["(nothing)"]], 44, [GREY, GREY]),
         ("standard error", "message(), errors",
          [["Error:", "! 'data/calls.tsv' does not exist in", "current working directory: '…'"],
           ["Wrote data/derived/variants.csv:", "22 of 28 calls passed the filters."]], 64, [BAD_C, INK]),
         ("exit status", "echo $?", [["1   a pipeline stops here"], ["0"]], 44, [BAD_C, OK_C]),
         ("files written", "", [["none"], ["data/derived/variants.csv"]], 44, [GREY, INK])]
y = ty + 26
for i, (lab, sub, cells, h, colours) in enumerate(trows):
    fill = SAGE if i % 2 == 0 else "white"
    b.append(rect(tx, y, sum(colw), h, fill, SAGE2))
    b.append(text(tx + 12, y + 20, lab, 13, "600"))
    if sub:
        b.append(code(tx + 12, y + 37, sub, 11.5, GREY))
    for j, lines_ in enumerate(cells):
        for k, s in enumerate(lines_):
            b.append(code(cxs[j + 1] + 12, y + 20 + k * 17, s, 11.5, colours[j]))
    y += h
b.append(text(20, y + 24, "An error that stops an R script gives exit status 1, so a pipeline, Make or a test runner "
              "knows the step failed.", 12.5, fill=GREY, style="italic"))
(OUT / "program.svg").write_text(svg(800, y + 40, b, "The command Rscript --vanilla scripts/prepare.R split into program, option and argument; the running script has three outputs: standard output, standard error and an exit status. As received, with the wrong path, it writes nothing, prints an error that data/calls.tsv does not exist, and exits with status 1; with the path fixed it prints that 22 of 28 calls passed, writes data/derived/variants.csv and exits with 0"))

# 4. Git moves snapshots between four places ----------------------------------------------
b = [text(20, 28, "Git: four places, and the commands that move work between them", 17, "600", LEAF)]
places = [("Working folder", "the files you edit"), ("Staging area", "the next commit"),
          ("History", "commits on your computer"), ("Remote: origin", "a copy elsewhere")]
bx, bw, by, bh = [20, 220, 420, 620], 160, 96, 108
for i, (name, sub) in enumerate(places):
    fill = GROUP[0] if i < 2 else (SAGE if i == 2 else GROUP[2])
    b.append(box(bx[i], by, bw, bh, fill, "white", 8))
    b.append(text(bx[i] + bw / 2, by + 22, name, 14, "600", INK, "middle"))
    b.append(text(bx[i] + bw / 2, by + 40, sub, 12, fill=GREY, anchor="middle"))
b.append(code(100, by + 74, "prepare.R", 12.5, INK, "middle", "600"))
b.append(text(100, by + 92, "edited", 12, fill=MARI, anchor="middle"))
b.append(code(300, by + 74, "prepare.R", 12.5, INK, "middle", "600"))
b.append(text(300, by + 92, "as it was at git add", 12, fill=GREY, anchor="middle"))
for k, (h, msg, new) in enumerate([("0824ed4", "Read the…", True), ("3220437", "Add the…", False)]):
    yy = by + 52 + k * 24
    b.append(rect(434, yy, 132, 20, "#fbd9b0" if new else "white", SAGE2, ' rx="3"'))
    b.append(code(440, yy + 14, f"{h} {msg}", 11.5))
b.append(rect(634, by + 76, 132, 20, "white", SAGE2, ' rx="3"'))
b.append(code(640, by + 90, "3220437 Add the…", 11.5))
# arcs above
for i, lab in enumerate(["git add", "git commit", "git push"]):
    x1, x2 = bx[i] + bw / 2 + 20, bx[i + 1] + bw / 2 - 20
    b.append(f'<path d="M {x1} {by - 2} C {x1 + 30} {by - 40}, {x2 - 30} {by - 40}, {x2} {by - 4}" fill="none" '
             f'stroke="{LEAF2}" stroke-width="2" marker-end="url(#arr)"/>')
    b.append(code((x1 + x2) / 2, by - 38, lab, 13, LEAF, "middle", "600"))
# arcs below
yb = by + bh
b.append(f'<path d="M 500 {yb + 2} C 470 {yb + 58}, 130 {yb + 58}, 100 {yb + 6}" fill="none" '
         f'stroke="{MARI}" stroke-width="2" marker-end="url(#arr)"/>')
b.append(code(300, yb + 62, "git restore FILE", 13, MARI, "middle", "600"))
b.append(f'<path d="M 700 {yb + 2} C 680 {yb + 40}, 520 {yb + 40}, 520 {yb + 6}" fill="none" '
         f'stroke="{LEAF2}" stroke-width="2" marker-end="url(#arr)"/>')
b.append(code(610, yb + 48, "git pull, git clone", 13, LEAF, "middle", "600"))
b.append(text(610, yb + 66, "and update the working folder", 11.5, "400", GREY, "middle"))
# the status table
ty = yb + 92
b.append(text(20, ty, "What git status -sb prints after each step (the case-study fix of prepare.R)", 13.5, "600"))
b.append(text(174, ty + 24, "code", 11.5, "600", GREY, "middle"))
b.append(text(212, ty + 24, "output", 11.5, "600", GREY))
b.append(text(462, ty + 24, "meaning", 11.5, "600", GREY))
srows = [("edit the file", ("", "M"), "scripts/prepare.R", "changed in the folder, not staged"),
         ("git add", ("M", ""), "scripts/prepare.R", "staged: will go into the next commit"),
         ("git commit", None, "## main...origin/main [ahead 1]", "one commit the remote does not have yet"),
         ("git push", None, "## main...origin/main", "your history and the remote agree"),
         ("run the scripts", ("?", "?"), "results/", "untracked: in no box; list it in .gitignore")]
y = ty + 32
for i, (step, xy, out, meaning) in enumerate(srows):
    b.append(rect(20, y, 770, 28, SAGE if i % 2 == 0 else "white"))
    b.append(code(28, y + 19, step, 12.5, LEAF, weight="600"))
    if xy:
        for k, ch in enumerate(xy):
            b.append(rect(148 + k * 26, y + 4, 24, 20, "#fbd9b0" if ch else "white", SAGE2, ' rx="3"'))
            b.append(code(160 + k * 26, y + 19, ch, 13, INK, "middle", "600"))
        b.append(code(212, y + 19, out, 12.5))
    else:
        b.append(code(212, y + 19, out, 12.5))
    b.append(text(462, y + 19, meaning, 12.5, fill=GREY))
    y += 28
b.append(text(20, y + 22, "Only commits travel: push sends history, never the edits still in your folder.",
              12.5, fill=GREY, style="italic"))
(OUT / "git-places.svg").write_text(svg(800, y + 38, b, "Four boxes: working folder, staging area, history and the remote origin. git add moves an edited file into the staging area, git commit records it in the history, git push sends commits to the remote; git restore brings a file back from the history, and git pull or clone bring commits from the remote and update the working folder. Below, the git status output after each step: M in the second column after editing, in the first column after git add, ahead 1 after the commit, in step after the push, and ?? for untracked results"))

# 5. A report computes its numbers ----------------------------------------------------------
b = [text(20, 28, "A report computes its numbers when it is rendered", 17, "600", LEAF)]


def bars(x, y, counts, label, colour):
    out = [text(x, y, label, 13, "600", colour), text(x, y + 18, "variants per EMS line", 12, fill=GREY, style="italic")]
    base = y + 122
    out.append(line(x, base, x + 170, base, INK, 1.2))
    for k, (s, n) in enumerate(counts):
        xx = x + 12 + k * 54
        h = n * 4.8
        if n:
            out.append(rect(xx, base - h, 36, h, COL_BAR))
        out.append(text(xx + 18, base - h - 5, str(n), 12.5, "600", INK, "middle"))
        out.append(code(xx + 18, base + 16, s, 12, GREY, "middle"))
    return out


COL_BAR = "#a8cdb0"
rowA, rowB = 56, 236
b += bars(20, rowA, [("M01", 7), ("M02", 6), ("M03", 8)], "calls.tsv as committed", LEAF)
b += bars(20, rowB, [("M01", 15), ("M02", 6), ("M03", 0)], "after a slip: m03 → m01", MARI)
# the source
sx, sy = 252, 132
b.append(text(sx, sy - 10, "report.qmd: the same line for both", 12.5, "600", GREY))
b.append(box(sx, sy, 250, 104, "white", LEAF2, 6, ' stroke-width="1.5"'))
src = ["The `r n_distinct(mutants$sample)`", "sequenced EMS lines carry", "`r mean(table(mutants$sample))`",
       "variants on average."]
for k, s in enumerate(src):
    b.append(code(sx + 10, sy + 24 + k * 22, s, 11.5, LEAF if s.startswith("`") or "`r" in s else INK))
b += arrow(200, rowA + 60, sx - 6, sy + 30)
b += arrow(200, rowB + 60, sx - 6, sy + 76)
# rendered
rx = 556


def rendered(y, n, mean, colour):
    out = [box(rx, y, 234, 58, "white", colour, 6, ' stroke-width="1.5"')]
    out.append(f'<text x="{rx + 12}" y="{y + 24}" font-size="13.5" fill="{INK}">The <tspan font-weight="700" '
               f'fill="{colour}">{n}</tspan> sequenced EMS lines</text>')
    out.append(f'<text x="{rx + 12}" y="{y + 44}" font-size="13.5" fill="{INK}">carry <tspan font-weight="700" '
               f'fill="{colour}">{mean}</tspan> variants on average.</text>')
    return out


b += arrow(sx + 254, sy + 30, rx - 4, rowA + 54)
b += arrow(sx + 254, sy + 76, rx - 4, rowB + 54)
b.append(text(rx, rowA + 10, "quarto render", 12.5, "600", LEAF))
b += rendered(rowA + 24, 3, 7, LEAF)
b.append(text(rx, rowB + 10, "quarto render", 12.5, "600", MARI))
b += rendered(rowB + 24, 2, 10.5, MARI)
b.append(text(rx, rowB + 104, "disagrees with the README's 7:", 12.5, "600", MARI))
b.append(text(rx, rowB + 122, "the slip is visible", 12.5, "600", MARI))
y = rowB + 162
b.append(line(20, y, 790, y, SAGE2, 1))
b.append(text(20, y + 26, "Typed by hand:", 13, "600"))
b.append(text(118, y + 26, "“The 3 sequenced EMS lines carry 7 variants on average.”", 13))
b.append(text(20, y + 46, "says 7 for both tables: it never follows the data, neither for a new line nor for a damaged file.",
              12.5, fill=GREY, style="italic"))
(OUT / "report-computes.svg").write_text(svg(800, y + 60, b, "Two versions of the variant table as small bar charts: as committed, the EMS lines M01, M02 and M03 carry 7, 6 and 8 variants; after a find-and-replace slip, 15, 6 and 0. The same line of report.qmd with inline R code renders as 3 lines with 7 variants on average, and as 2 lines with 10.5, which disagrees with the README. A sentence typed by hand would say 7 for both"))
print("written to", OUT)
