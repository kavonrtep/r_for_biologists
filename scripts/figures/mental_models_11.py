"""Draw the module 11 mental-model figures as SVG (Herbarium colours).

Run: python3 scripts/figures/mental_models_11.py website/lessons/11-r-packages/figures
Everything shown comes from the case study's asmqc package (website/lessons/11-r-packages/data),
built, tested, checked and installed in a scratch copy with the course R (4.5.3):
- tests as shipped: PASS 12; with the case study's test-contigs.R and no function, FAIL 1, PASS 12
  ('could not find function "contig_lengths"'); with R/contigs.R added: PASS 13;
- R CMD check as shipped (no man/): Status: 1 WARNING, undocumented code objects; after
  roxygen2::roxygenise() with contig_lengths() added: Status: OK;
- asmqc 0.1.0 as shipped installed, the source then fixed: load_all() gives 10 5 10 for the toy
  FASTA, a fresh session errors "'contig_lengths' is not an exported object";
- read_sequences() is an internal helper added for this page (contig_lengths() calls it);
  asmqc::read_sequences() errors, asmqc:::read_sequences() works;
- N50 bars: record lengths of scaffolds.fasta and contig lengths (runs of 10 or more N removed)
  of scaffolds.fasta and long_reads.fasta.
"""
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).parent))
from svgkit import (svg, text, arrow, rect, line, GREY, LEAF, LEAF2, SAGE, SAGE2,  # noqa: E402
                    MARI, INK, GROUP, MONO)

WRITTEN, GENERATED, BUILT = SAGE2, GROUP[2], "white"
RED, PALE_RED, PALE_LEAF, PALE_MARI = "#b5452f", "#f6d6cf", "#cfe3d3", "#fbe3c4"


def esc(s):
    return s.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;")


def code(x, y, s, size=12.5, fill=INK, anchor="start", weight="normal"):
    return (f'<text x="{x}" y="{y}" font-size="{size}" font-weight="{weight}" fill="{fill}" '
            f'text-anchor="{anchor}" xml:space="preserve" {MONO}>{esc(s)}</text>')


def box(x, y, w, h, fill=SAGE, stroke=SAGE2, rx=8, dash="", sw=1.5):
    d = f' stroke-dasharray="{dash}"' if dash else ""
    return (f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="{rx}" fill="{fill}" '
            f'stroke="{stroke}" stroke-width="{sw}"{d}/>')


def path_arrow(d, colour=LEAF2, dash=""):
    ds = f' stroke-dasharray="{dash}"' if dash else ""
    return f'<path d="{d}" fill="none" stroke="{colour}" stroke-width="2"{ds} marker-end="url(#arr)"/>'


# 1. Anatomy: written by you, generated, built ------------------------------------------------
def anatomy_figure():
    b = [text(20, 28, "A package: fixed places, and files you never edit", 17, "600", LEAF)]
    rows = [("asmqc/", None, ""),
            ("├── DESCRIPTION", WRITTEN, "name, version, author, Imports, Suggests"),
            ("├── R/", WRITTEN, "definitions only"),
            ("│   ├── fasta.R  stats.R", WRITTEN, ""),
            ("│   └── contigs.R", WRITTEN, "#' comments above each function"),
            ("├── tests/", WRITTEN, "testthat.R, testthat/test-*.R (3 files)"),
            ("├── NAMESPACE", GENERATED, "export(contig_lengths) and 3 more"),
            ("├── man/", GENERATED, "contig_lengths.Rd and 3 more"),
            ("└── README.md  LICENSE", WRITTEN, ""),
            ("asmqc_0.1.0.tar.gz", BUILT, "one level up: R CMD build"),
            ("asmqc.Rcheck/", BUILT, "one level up: R CMD check")]
    y0, rh = 48, 28
    for i, (name, kind, note) in enumerate(rows):
        y = y0 + i * rh + (10 if i >= 9 else 0)
        if kind == BUILT:
            b.append(box(20, y, 450, 24, "white", GREY, 4, "4 3", 1.2))
        elif kind:
            b.append(rect(20, y, 450, 24, kind, extra=' rx="4"'))
        b.append(code(28, y + 17, name, 13, INK, weight="600" if i == 0 else "normal"))
        b.append(text(222, y + 17, note, 12, fill=GREY))
    # roxygen arrow: from R/contigs.R to NAMESPACE and man/
    ya = y0 + 4 * rh + 12
    yn, ym = y0 + 6 * rh + 12, y0 + 7 * rh + 12
    b.append(path_arrow(f"M472,{ya} C540,{ya} 540,{yn} 476,{yn}"))
    b.append(path_arrow(f"M472,{ya} C566,{ya} 566,{ym} 476,{ym}"))
    b.append(code(572, ya + 52, "document()", 12.5, LEAF, weight="600"))
    b.append(text(572, ya + 70, "reads the #' comments,", 12, fill=GREY))
    b.append(text(572, ya + 86, "rewrites both files", 12, fill=GREY))
    # legend
    ly = y0 + 11 * rh + 30
    for j, (fill, lab, dash) in enumerate([(WRITTEN, "written by you; committed", ""),
                                           (GENERATED, "generated from R/; committed, never edited by hand", ""),
                                           (BUILT, "built from the folder; not committed", "4 3")]):
        y = ly + j * 22
        b.append(box(20, y, 16, 16, fill, GREY if dash else fill, 3, dash, 1.2))
        b.append(text(44, y + 13, lab, 12.5))
    b.append(text(520, ly + 13, "Only DESCRIPTION and R/", 12.5, fill=GREY, style="italic"))
    b.append(text(520, ly + 35, "are required. R knows", 12.5, fill=GREY, style="italic"))
    b.append(text(520, ly + 57, "where to look for the rest.", 12.5, fill=GREY, style="italic"))
    return svg(780, ly + 74, b, "The case study's asmqc package as an annotated folder tree after the fix: DESCRIPTION, the R folder with fasta.R, stats.R and contigs.R, tests/testthat with three test files, README and LICENSE are written by you; NAMESPACE and the four help pages in man are generated from the comments in R by document(); the bundle asmqc_0.1.0.tar.gz and the asmqc.Rcheck folder are built one level up and not committed")


# 2. The development loop ----------------------------------------------------------------------
def loop_figure():
    b = [text(20, 28, "The loop: each step reads some files and writes others", 17, "600", LEAF)]
    steps = [("edit", "you write", "R/*.R", "tests/*.R"),
             ("load_all()", "reads R/ and", "DESCRIPTION", "writes nothing"),
             ("test()", "reads", "tests/testthat/", "prints FAIL, PASS"),
             ("document()", "reads #' in R/", "writes", "NAMESPACE, man/"),
             ("check()", "builds, installs,", "runs examples", "and tests")]
    w, gap, x0, y0 = 132, 22, 20, 50
    for i, (h, l1, l2, l3) in enumerate(steps):
        x = x0 + i * (w + gap)
        mono = i > 0
        b.append(box(x, y0, w, 84, "white" if i == 0 else SAGE, SAGE2 if i == 0 else LEAF2))
        if mono:
            b.append(code(x + w / 2, y0 + 22, h, 13.5, LEAF, "middle", "600"))
        else:
            b.append(text(x + w / 2, y0 + 22, h, 14, "600", LEAF, "middle"))
        for k, s in enumerate((l1, l2, l3)):
            is_path = "/" in s or s.isupper()
            if is_path:
                b.append(code(x + w / 2, y0 + 44 + k * 16, s, 12, INK, "middle"))
            else:
                b.append(text(x + w / 2, y0 + 44 + k * 16, s, 12, fill=GREY, anchor="middle"))
        if i < 4:
            b += arrow(x + w + 3, y0 + 42, x + w + gap - 3, y0 + 42)
    xe = x0 + w / 2
    xc = x0 + 4 * (w + gap) + w / 2
    b.append(path_arrow(f"M{xc},{y0 + 86} C{xc},{y0 + 122} {xe},{y0 + 122} {xe},{y0 + 90}"))
    b.append(text((xe + xc) / 2, y0 + 128, "fix what failed, and go round again", 12.5, "600", LEAF, "middle"))
    # the case study's real runs
    ry = 210
    b.append(text(20, ry, "The case study, one round:", 13.5, "600"))
    runs = [("test()", "test-contigs.R written, no function yet", RED, PALE_RED,
             ["[ FAIL 1 | WARN 0 | SKIP 0 | PASS 12 ]", 'could not find function "contig_lengths"']),
            ("document()", "R/contigs.R written, with @export", LEAF2, SAGE,
             ["Writing 'NAMESPACE'", "Writing 'contig_lengths.Rd'", "... and the other 3 help pages"]),
            ("test()", "", LEAF2, PALE_LEAF, ["[ FAIL 0 | WARN 0 | SKIP 0 | PASS 13 ]"]),
            ("check()", "as shipped, before document(): 1 WARNING", LEAF2, PALE_LEAF,
             ["Status: OK"])]
    y = ry + 14
    for i, (cmd, note, colour, fill, out) in enumerate(runs):
        h = 18 + 18 * len(out)
        b.append(code(20, y + 21, cmd, 13, colour, weight="600"))
        b.append(box(120, y, 360, h, fill, fill, 6))
        for k, s in enumerate(out):
            b.append(code(132, y + 22 + k * 18, s, 12.5, INK))
        if note:
            b.append(text(494, y + 21, note, 12, fill=GREY, style="italic"))
        y += h + 8
    b.append(text(20, y + 14, "Status: OK, and compare_assemblies() still ranks the scaffolds first:",
                  12.5, "600", MARI))
    b.append(text(20, y + 32, "the loop checks how the package is built, not what its numbers mean.",
                  12.5, "600", MARI))
    return svg(800, y + 46, b, "The development loop as five boxes: edit R and test files; load_all reads R and DESCRIPTION and writes nothing; test reads tests/testthat and prints failures and passes; document reads the roxygen comments and writes NAMESPACE and man; check builds and installs the package and runs its examples and tests; then back to edit. Below, one real round from the case study: the new test fails with 1 failure and 12 passes because contig_lengths does not exist; document writes NAMESPACE and contig_lengths.Rd; the tests give 13 passes; check gives Status OK, where the package as shipped had 1 warning, and the ranking is still wrong")


# 3. Exports: the door --------------------------------------------------------------------------
def door_figure():
    b = [text(20, 28, "Exports are the door; everything else stays inside", 17, "600", LEAF)]
    nx, ny, nw, nh = 330, 50, 450, 250
    b.append(box(nx, ny, nw, nh, SAGE, LEAF2, 12, sw=2))
    b.append(text(nx + 16, ny + 24, "namespace:asmqc", 14, "600", LEAF))
    dx, dw = nx + 14, 196
    b.append(box(dx, ny + 40, dw, 130, "white", LEAF2, 6, sw=1.5))
    b.append(text(dx + 10, ny + 58, "exported (NAMESPACE)", 12.5, "600", LEAF))
    for i, name in enumerate(["assembly_summary()", "compare_assemblies()", "contig_lengths()",
                              "fasta_lengths()"]):
        b.append(code(dx + 10, ny + 82 + i * 22, name, 12.5, INK))
    ix, iw = dx + dw + 22, 196
    b.append(box(ix, ny + 40, iw, 112, "white", GREY, 6, "4 3", 1.2))
    b.append(text(ix + 10, ny + 58, "internal (no @export)", 12.5, "600", GREY))
    b.append(code(ix + 10, ny + 82, "read_sequences()", 12.5, INK))
    b.append(text(ix + 10, ny + 102, "one string per record;", 12, fill=GREY, style="italic"))
    b.append(text(ix + 10, ny + 118, "contig_lengths() calls it", 12, fill=GREY, style="italic"))
    b.append(text(ix + 10, ny + 140, "(added for this page)", 12, fill=GREY, style="italic"))
    b += arrow(dx + dw - 28, ny + 120, ix - 4, ny + 86)
    b.append(text(nx + 16, ny + 200, "Exported: a promise. Change an argument", 12.5, "600", INK))
    b.append(text(nx + 16, ny + 218, "and every caller breaks (a major version).", 12.5, "600", INK))
    b.append(text(nx + 16, ny + 238, "Internal: yours to rename or rewrite.", 12.5, fill=GREY))
    # callers outside
    y = ny + 60
    b.append(code(20, y, "library(asmqc)", 12.5, INK, weight="600"))
    b.append(text(20, y + 18, "attaches the 4 exports", 12, "600", LEAF2))
    b += arrow(140, y - 4, dx - 6, ny + 64)
    y = ny + 116
    b.append(code(20, y, "asmqc::contig_lengths(toy)", 12.5, INK, weight="600"))
    b.append(code(20, y + 18, "[1] 10  5 10", 12, LEAF2))
    b += arrow(222, y - 4, dx - 6, ny + 122)
    y = ny + 176
    b.append(code(20, y, "asmqc::read_sequences(toy)", 12.5, INK, weight="600"))
    b.append(code(20, y + 18, "Error: 'read_sequences' is not an", 12, RED))
    b.append(code(20, y + 34, "exported object from 'namespace:asmqc'", 12, RED))
    b.append(path_arrow(f"M222,{y - 4} L{nx - 10},{y - 4}", RED))
    b.append(f'<path d="M{nx - 5},{y - 13} l9,9 M{nx + 4},{y - 13} l-9,9" stroke="{RED}" stroke-width="2.6"/>')
    y = ny + 282
    b.append(code(20, y, "asmqc:::read_sequences(toy)", 12.5, INK, weight="600"))
    b.append(text(20, y + 18, "three colons reach in: works, but nothing is promised", 12, "600", MARI))
    hx = ix + iw - 30
    b.append(path_arrow(f"M232,{y - 4} L{hx},{y - 4} L{hx},{ny + 156}", MARI, "5 4"))
    return svg(800, ny + nh + 60, b, "The asmqc namespace as a box: four exported functions listed in NAMESPACE form its door, and an internal helper, read_sequences, sits behind it and is called by contig_lengths. From outside, library(asmqc) attaches the four exports and asmqc::contig_lengths(toy) returns 10 5 10; asmqc::read_sequences(toy) fails because it is not an exported object; asmqc:::read_sequences(toy) reaches in with three colons, which works but promises nothing")


# 4. Four forms of one package -------------------------------------------------------------------
def copies_figure():
    b = [text(20, 28, "Which copy runs? Source, bundle, installed, loaded", 17, "600", LEAF)]
    forms = [("source", "asmqc/", "the folder you edit"),
             ("bundle", "asmqc_0.1.0.tar.gz", "one file to send"),
             ("installed", "~/R/…-library/4.5/asmqc/", "in a library"),
             ("loaded", "in one R session", "in memory")]
    ws = [130, 166, 198, 132]
    gap = 44
    xs = [20 + sum(ws[:i]) + i * gap for i in range(4)]
    cmds = ["R CMD build", "R CMD INSTALL", "library(asmqc)"]
    subs = ["", "devtools::install()", "or asmqc::fun()"]
    y0 = 92
    for i, (h, path, note) in enumerate(forms):
        x, w = xs[i], ws[i]
        b.append(box(x, y0, w, 70, SAGE if i != 3 else PALE_LEAF, LEAF2))
        b.append(text(x + 12, y0 + 22, h, 14, "600", LEAF))
        if "/" in path or "." in path:
            b.append(code(x + 12, y0 + 42, path, 12, INK))
        else:
            b.append(text(x + 12, y0 + 42, path, 12, fill=INK))
        b.append(text(x + 12, y0 + 60, note, 12, fill=GREY, style="italic"))
        if i < 3:
            x1, x2 = x + w + 4, xs[i + 1] - 4
            b += arrow(x1, y0 + 35, x2, y0 + 35)
            b.append(code((x1 + x2) / 2, y0 + 92, cmds[i], 12, LEAF, "middle", "600"))
            if subs[i]:
                b.append(code((x1 + x2) / 2, y0 + 108, subs[i], 12, LEAF, "middle", "600"))
    # the load_all shortcut above
    b.append(path_arrow(f"M{xs[0] + 68},{y0 - 2} C{xs[0] + 68},{y0 - 46} {xs[3] + 68},{y0 - 46} {xs[3] + 68},{y0 - 4}", MARI))
    b.append(code(399, y0 - 40, "load_all(): straight from the source, nothing installed", 12, MARI, "middle", "600"))
    # the trap, from real runs
    ty = 236
    b.append(text(20, ty, "asmqc 0.1.0 installed, then contig_lengths() added to the source, not reinstalled:", 13.5, "600"))
    panes = [("in asmqc/, after load_all()", "contig_lengths(toy)", ["[1] 10  5 10"], PALE_LEAF),
             ("a fresh session in ~ (the installed copy)", "asmqc::contig_lengths(toy)",
              ["Error: 'contig_lengths' is not an exported", "object from 'namespace:asmqc'"], PALE_RED)]
    for i, (head, call, out, fill) in enumerate(panes):
        x = 20 + i * 390
        w = 370
        b.append(text(x, ty + 26, head, 12.5, fill=GREY, style="italic"))
        b.append(box(x, ty + 36, w, 30 + 18 * len(out), fill, fill, 6))
        b.append(code(x + 12, ty + 56, "> " + call, 12.5, INK))
        for k, s in enumerate(out):
            b.append(code(x + 12, ty + 74 + k * 18, s, 12.5, RED if fill == PALE_RED else INK))
    b.append(text(20, ty + 136, "Your own session sees the source; a colleague's sees the installed copy. Reinstall, then",
                  12.5, "600", INK))
    b.append(text(20, ty + 154, "test from a fresh session outside the project, as a colleague would.", 12.5, "600", INK))
    return svg(800, ty + 168, b, "One package in four forms: the source folder asmqc, the bundle asmqc_0.1.0.tar.gz made by R CMD build, the installed copy in a library made by R CMD INSTALL or devtools::install, and the package loaded in a session by library or ::. load_all goes straight from the source to the session. Below, a real run: asmqc 0.1.0 was installed, then contig_lengths was added to the source without reinstalling; after load_all it returns 10 5 10, but a fresh session using the installed copy fails because contig_lengths is not an exported object")


# 5. N50: half of what, in pieces of what -----------------------------------------------------------
SCAFF_RECORDS = [(31037, 2970), (24722, 2490), (20354, 2240), (18611, 1990), (16726, 1760)]
SCAFF_CONTIGS = [6368, 6129, 5207, 5012, 4831, 4396, 4395, 4217, 3981, 3905, 3878, 3700, 3344, 3100,
                 3005, 2922, 2773, 2561, 2546, 2493, 2253, 1921, 1856, 1839, 1786, 1689, 1674, 1631,
                 1468, 1454, 1222, 655, 557, 432, 400, 400]
LONG_CONTIGS = [19405, 18515, 16400, 14356, 13637, 11400, 3450, 2837]


def n50_figure():
    b = [text(20, 28, "N50: line the pieces up longest first, and find the one at half", 17, "600", LEAF)]
    x0, scale = 20, 600 / 111450
    rows = [("scaffolds.fasta, as 5 records", [L for L, _ in SCAFF_RECORDS], [n for _, n in SCAFF_RECORDS]),
            ("scaffolds.fasta, as 36 contigs", SCAFF_CONTIGS, None),
            ("long_reads.fasta, as 8 contigs", LONG_CONTIGS, None)]
    y = 70
    for title, lengths, ns in rows:
        total = sum(lengths)
        half = total / 2
        run, crossing = 0, None
        for k, L in enumerate(lengths):
            run += L
            if crossing is None and run >= half:
                crossing = k
        b.append(text(x0, y - 8, title, 13, "600"))
        cx = x0
        for k, L in enumerate(lengths):
            w = L * scale
            fill = MARI if k == crossing else (SAGE2 if k % 2 == 0 else "#b9d6bf")
            b.append(rect(round(cx, 2), y, round(w, 2), 26, fill, "white", ' stroke-width="0.8"'))
            if ns:
                nw = ns[k] * scale
                b.append(rect(round(cx + w - nw, 2), y, round(nw, 2), 26, "#9aa39d", "white",
                              ' stroke-width="0.8"'))
            cx += w
        hx = x0 + half * scale
        b.append(line(hx, y - 6, hx, y + 34, INK, 2, "4 3"))
        b.append(text(hx, y + 48, f"half: {half:,.0f}".replace(".0", ""), 12, fill=INK, anchor="middle"))
        b.append(text(x0 + total * scale + 10, y + 12, f"total {total:,}", 12, fill=GREY))
        lab = f"N50 {lengths[crossing]:,} · L50 {crossing + 1}"
        b.append(text(780, y + 46, lab, 13, "600", MARI, "end"))
        y += 92
    # the genome size mark under all rows
    gx = x0 + 100000 * scale
    b.append(line(gx, 52, gx, y - 58, LEAF2, 1.5, "2 3"))
    b.append(text(gx, y - 42, "genome: about 100,000", 12, "600", LEAF2, "middle"))
    # legend
    ly = y - 8
    b.append(rect(20, ly, 16, 16, "#9aa39d"))
    b.append(text(44, ly + 13, "N placeholders, drawn at the end of each record: counted as bases when you measure records", 12.5))
    b.append(rect(20, ly + 24, 16, 16, MARI))
    b.append(text(44, ly + 37, "the piece that carries the running total past half: its length is N50, its rank L50", 12.5))
    return svg(800, ly + 50, b, "Three rows of bars, one bar per piece, longest first, on a common scale. scaffolds.fasta as 5 records totals 111,450 bases including grey N placeholders; half is 55,725 and the second record crosses it, so N50 is 24,722 and L50 is 2. The same file as 36 contigs totals 100,000; the eleventh contig crosses 50,000, so N50 is 3,878 and L50 is 11. long_reads.fasta as 8 contigs totals 100,000; the third crosses half, so N50 is 16,400 and L50 is 3. A dotted line marks the genome size of about 100,000")


def main(out):
    out.mkdir(parents=True, exist_ok=True)
    (out / "package-anatomy.svg").write_text(anatomy_figure())
    (out / "dev-loop.svg").write_text(loop_figure())
    (out / "exports-door.svg").write_text(door_figure())
    (out / "package-copies.svg").write_text(copies_figure())
    (out / "n50-pieces.svg").write_text(n50_figure())
    print("written to", out)


if __name__ == "__main__":
    main(Path(sys.argv[1]))
