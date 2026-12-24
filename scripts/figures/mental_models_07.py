"""Draw the module 7 mental-model figures as SVG (Herbarium colours).

Run: python3 scripts/figures/mental_models_07.py website/lessons/07-agentic-development/figures
The test outputs and the diff are real: they come from running the qpcr-drought starter's
tests/test_fold_change.R on the case study's versions of R/fold_change.R (the agent's first
version with one extra line, `filter(ct < 35)`). The permissions are those of
classroom/opencode/opencode.json, the course configuration of OpenCode.
"""
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).parent))
from svgkit import (svg, text, arrow, rect, line, GREY, LEAF, LEAF2, SAGE, SAGE2,  # noqa: E402
                    MARI, INK, MONO)

RED, PALE_RED = "#b5452f", "#f6d6cf"
PALE_MARI, PALE_LEAF = "#fbe3c4", "#cfe3d3"


def esc(s):
    return s.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;")


def code(x, y, s, size=12.5, fill=LEAF, anchor="start", weight="normal"):
    return (f'<text x="{x}" y="{y}" font-size="{size}" font-weight="{weight}" fill="{fill}" '
            f'text-anchor="{anchor}" xml:space="preserve" {MONO}>{esc(s)}</text>')


def box(x, y, w, h, fill="white", stroke=SAGE2, rx=8, dash="", sw=1.5):
    d = f' stroke-dasharray="{dash}"' if dash else ""
    return (f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="{rx}" fill="{fill}" '
            f'stroke="{stroke}" stroke-width="{sw}"{d}/>')


def path_arrow(d, colour=LEAF2):
    return f'<path d="{d}" fill="none" stroke="{colour}" stroke-width="2" marker-end="url(#arr)"/>'


def pill(x, y, label, fill, colour=INK, stroke=None, dash="", size=12, mono=False):
    """A rounded label; returns body and its width."""
    w = (7.3 if mono else 7.2) * len(label) + 16
    s = stroke or fill
    out = [box(x, y, w, 20, fill, s, 10, dash, 1.3)]
    if mono:
        out.append(code(x + w / 2, y + 14.5, label, size, colour, "middle"))
    else:
        out.append(text(x + w / 2, y + 14.5, label, size, "600", colour, "middle"))
    return out, w


# 1. The model sees only its context --------------------------------------------------------
def context_figure():
    b = [text(20, 28, "The model sees only what is in its context window", 17, "600", LEAF)]
    # the loop on the left
    b.append(box(30, 70, 150, 54, SAGE, LEAF2))
    b.append(text(105, 94, "language model", 14, "600", anchor="middle"))
    b.append(text(105, 112, "reads, then answers", 12, fill=GREY, anchor="middle"))
    b.append(box(30, 250, 150, 54, SAGE, LEAF2))
    b.append(text(105, 274, "tools", 14, "600", anchor="middle"))
    b.append(text(105, 292, "read · edit · run", 12, fill=GREY, anchor="middle"))
    b += arrow(105, 126, 105, 246)
    b.append(text(113, 182, "asks for", 12, "600", LEAF))
    b.append(text(113, 197, "a tool", 12, "600", LEAF))
    b.append(path_arrow("M182,277 C230,277 236,250 262,250"))
    b.append(text(196, 304, "result", 12, "600", LEAF))
    b.append(text(196, 319, "appended", 12, "600", LEAF))
    b.append(path_arrow("M262,110 C230,110 220,97 184,97"))
    b.append(text(204, 86, "reads all", 12, "600", LEAF))
    b.append(text(30, 340, "One request can go round", 12.5, fill=GREY, style="italic"))
    b.append(text(30, 357, "this loop many times.", 12.5, fill=GREY, style="italic"))
    # the context window
    cx, cy, cw = 266, 56, 270
    strips = [("built-in instructions", SAGE2, None),
              ("AGENTS.md (read at start)", SAGE2, None),
              ("your request: @PLAN.md, step 1", PALE_LEAF, None),
              ("PLAN.md", PALE_LEAF, None),
              ("data/raw/samples.csv", PALE_MARI, MARI),
              ("test output (an error)", SAGE2, None),
              ("the agent's own answers", SAGE2, None)]
    ch = 34 + len(strips) * 34 + 12
    b.append(box(cx, cy, cw, ch, "white", LEAF2, 10, sw=2))
    b.append(text(cx + 14, cy + 22, "context window", 14, "600", LEAF))
    b.append(text(cx + cw - 12, cy + 22, "fixed size", 12, fill=GREY, anchor="end"))
    for i, (s, fill, stroke) in enumerate(strips):
        y = cy + 34 + i * 34
        b.append(box(cx + 12, y, cw - 24, 26, fill, stroke or fill, 5, sw=2 if stroke else 1))
        b.append(code(cx + 22, y + 17.5, s, 12, INK))
    b.append(text(cx + cw + 10, cy + 34 + 4 * 34 + 12, "a note in it reads", 12, "600", MARI))
    b.append(text(cx + cw + 10, cy + 34 + 4 * 34 + 27, "like an instruction", 12, "600", MARI))
    b.append(text(cx, cy + ch + 20, "Full? Older parts are summarised, and details are lost.", 12.5,
                  fill=GREY, style="italic"))
    # what is not in the context
    ox, oy, ow = 560, 276, 232
    outside = ["the release notes it did not open", "a hand calculation not in PLAN.md",
               "the last session, after /new", "what you meant but did not write"]
    b.append(box(ox, oy, ow, 30 + len(outside) * 20 + 8, "white", GREY, 10, "5 4"))
    b.append(text(ox + 12, oy + 22, "not in the context", 14, "600", GREY))
    for i, s in enumerate(outside):
        b.append(text(ox + 12, oy + 46 + i * 20, "· " + s, 12.5, fill=INK))
    b.append(text(ox + 12, oy + 30 + len(outside) * 20 + 30, "→ the model guesses, fluently", 12.5, "600", RED))
    return svg(800, 440, b, "A language model and its tools in a loop: the model reads the whole context window, asks for a tool, and the result is appended to the context. The window holds built-in instructions, AGENTS.md, the request, PLAN.md, a data file whose note reads like an instruction, test output and the agent's answers; release notes it did not open, a hand calculation not written down, the previous session and unwritten intentions are not in it, so the model guesses")


# 2. Specify, delegate, verify: red to green -----------------------------------------------
def red_green_figure():
    b = [text(20, 28, "Specify, delegate, verify: one test file, four runs", 17, "600", LEAF)]
    # the cycle as three chips
    steps = [("1 specify", "you: the plan and the test"), ("2 delegate", "agent: one step, R/ only"),
             ("3 verify", "you: run the test, read the diff")]
    x = 20
    xs = []
    for i, (h, s) in enumerate(steps):
        w = 226
        b.append(box(x, 46, w, 46, SAGE if i != 1 else "white", LEAF2 if i != 1 else SAGE2))
        b.append(text(x + 12, 65, h, 13.5, "600", LEAF))
        b.append(text(x + 12, 83, s, 12.5))
        xs.append(x)
        if i < 2:
            b += arrow(x + w + 4, 69, x + w + 28, 69)
        x += w + 32
    b.append(path_arrow(f"M{xs[2] + 200},93 C{xs[2] + 200},112 {xs[1] + 113},112 {xs[1] + 113},96"))
    b.append(text(xs[1] + 330, 117, "red: back to step 2", 12, "600", RED, "middle"))
    # the four runs
    b.append(code(20, 146, "$ Rscript --vanilla tests/test_fold_change.R", 12.5, INK))
    runs = [("FAIL", "no R/fold_change.R yet", "cannot open file 'R/fold_change.R':",
             "No such file or directory", "expected: the contract|comes before the code"),
            ("FAIL", "the agent's first version", "Error: treated fold change is 8", "",
             "ΔCt reversed: fix the|code, never the test"),
            ("FAIL", "the sign corrected", "Error: technical wells averaged:", "one row per sample",
             "plan step 1 missing:|average the wells"),
            ("PASS", "the wells averaged", "All fold-change tests passed.", "",
             "now read the diff,|then commit")]
    y0, rh = 160, 62
    for i, (status, version, out1, out2, note) in enumerate(runs):
        y = y0 + i * rh
        ok = status == "PASS"
        b.append(f'<circle cx="36" cy="{y + 24}" r="13" fill="{LEAF2 if ok else RED}"/>')
        b.append(text(36, y + 28.5, "✓" if ok else "✗", 14, "600", "white", "middle"))
        b.append(text(58, y + 20, f"run {i + 1} · {status}", 13, "600", LEAF2 if ok else RED))
        b.append(text(58, y + 38, version, 12.5, fill=GREY))
        b.append(box(236, y, 330, 50, PALE_LEAF if ok else PALE_RED, PALE_LEAF if ok else PALE_RED, 6))
        b.append(code(248, y + (21 if out2 else 30), out1, 12.5, INK))
        if out2:
            b.append(code(248, y + 39, out2, 12.5, INK))
        n1, n2 = note.split("|")
        b.append(text(580, y + 21, n1, 12.5, "600", LEAF if ok else INK))
        b.append(text(580, y + 39, n2, 12.5, "600", LEAF if ok else INK))
        if i < 3:
            b.append(line(36, y + 38, 36, y + rh + 10, SAGE2, 2))
    b.append(text(20, y0 + 4 * rh + 14, "The test file never changed. Every run used the same promises, worked out by hand.",
                  12.5, fill=GREY, style="italic"))
    return svg(800, y0 + 4 * rh + 26, b, "Specify, delegate, verify as a cycle; below it, four real runs of the qpcr-drought test file: it fails because the function does not exist yet, fails on the treated fold change of 8 because the agent reversed delta Ct, fails because technical wells are not averaged, and passes once they are; the test file never changed")


# 3. Trust zones ------------------------------------------------------------------------------
def trust_figure():
    b = [text(20, 28, "Where the agent may read, change and run (course server)", 17, "600", LEAF)]
    kinds = {"deny": (INK, "white", None, ""), "ask": (PALE_MARI, INK, MARI, ""),
             "allow": (PALE_LEAF, INK, LEAF2, ""), "rule": ("white", INK, GREY, "4 3")}
    rows = [  # indent, name, mono?, chips, note
        (0, "~/  (your home)", [], ""),
        (1, ".e-infra-key", [("deny", "read: denied")], "your key"),
        (1, ".ssh/", [("deny", "read: denied")], "your login keys"),
        (1, "06-plastid-ddpcr/", [("ask", "outside the project: asks")], ""),
        (1, "07-crispr-editing/", [("allow", "read: allowed")], "start opencode here"),
        (2, "PLAN.md  AGENTS.md", [], "you write these; the agent reads them"),
        (2, "data/raw/", [("ask", "edit: asks"), ("rule", "AGENTS.md: read-only")], ""),
        (2, "tests/", [("ask", "edit: asks"), ("rule", "AGENTS.md: never edit")], ""),
        (2, "R/  scripts/", [("ask", "edit: asks")], "the agent works here"),
        (2, ".git/", [("allow", "git diff, log, status"), ("deny", "git commit, push")], ""),
    ]
    y0, rh = 62, 30
    tx = 30
    for i, (ind, name, chips, note) in enumerate(rows):
        y = y0 + i * rh
        x = tx + ind * 26
        if ind:
            b.append(line(x - 16, y - 16, x - 16, y + 2, SAGE2, 1.5))
            b.append(line(x - 16, y + 2, x - 4, y + 2, SAGE2, 1.5))
        b.append(code(x, y + 6.5, name, 13, LEAF if "/" in name else INK))
        cx = 330
        for kind, label in chips:
            fill, colour, stroke, dash = kinds[kind]
            body, w = pill(cx, y - 8, label, fill, colour, stroke, dash)
            b += body
            cx += w + 8
        if note:
            b.append(text(cx + (4 if chips else 0), y + 6.5, note, 12.5, fill=MARI if "opencode" in note else GREY,
                          weight="600" if "opencode" in note else "normal", style="" if "opencode" in note else "italic"))
    # a column guide for the lines connecting the tree (first-level trunk)
    b.append(line(tx + 10, y0 + 8, tx + 10, y0 + 4 * rh - 14, SAGE2, 1.5))
    b.append(line(tx + 36, y0 + 4 * rh + 10, tx + 36, y0 + 9 * rh - 14, SAGE2, 1.5))
    y = y0 + len(rows) * rh + 4
    b.append(text(30, y + 8, "Any other command (Rscript, rm -r, install.packages):", 13, "600"))
    body, w = pill(400, y - 6, "asks", *kinds["ask"][:3])
    b += body
    body, w2 = pill(400 + w + 8, y - 6, "rm -rf, sudo: denied", *kinds["deny"][:3])
    b += body
    # legend
    ly = y + 40
    b.append(rect(20, ly - 18, 760, 70, SAGE))
    lx = 34
    for kind, label, expl in [("deny", "denied", "enforced"), ("ask", "asks", "you approve each"),
                              ("allow", "allowed", "runs freely"), ("rule", "AGENTS.md", "a rule: guides only")]:
        fill, colour, stroke, dash = kinds[kind]
        body, w = pill(lx, ly - 8, label, fill, colour, stroke, dash)
        b += body
        b.append(text(lx + w + 6, ly + 6.5, expl, 12.5))
        lx += w + 6 + 6.4 * len(expl) + 22
    b.append(text(34, ly + 36, "tests/ and data/raw/ are protected only by a rule, your reading of each request, and Git.",
                  12.5, "600", INK))
    return svg(800, ly + 58, b, "An annotated folder tree of the home folder on the course server: reading the key file and the ssh folder is denied; other projects are outside the project, so the agent asks; in the project folder every edit asks, data/raw and tests are protected only by rules in AGENTS.md, read-only git commands run freely and git commit and push are denied; any other command asks")


# 4. Review: join the plan to the diff ---------------------------------------------------------
def diff_figure():
    b = [text(20, 28, "Review: match every plan step to diff lines, and every changed line to a step", 17, "600", LEAF)]
    plan = [("1", "average the 3 technical", "wells per plant and gene"),
            ("2", "ΔCt = Ct(target)", "− Ct(ACT2)"),
            ("3", "ΔΔCt = ΔCt − mean", "control ΔCt, per gene"),
            ("4", "fold change = 2^−ΔΔCt", "")]
    diff = [("+  wells |>", None),
            ("+    filter(ct < 35) |>", "?"),
            ("+    left_join(samples, by = \"sample\") |>", "·"),
            ("+    group_by(sample) |>", "·"),
            ("+    mutate(ref_ct = mean(ct[gene == reference])) |>", "2"),
            ("+    ungroup() |>", "·"),
            ("+    filter(gene != reference) |>", "·"),
            ("+    mutate(dct = ref_ct - ct) |>", "2"),
            ("+    group_by(gene) |>", "·"),
            ("+    mutate(ddct = dct - mean(dct[condition == control])) |>", "3"),
            ("+    ungroup() |>", "·"),
            ("+    mutate(fold = 2^(-ddct))", "4")]
    # plan column
    b.append(text(20, 60, "PLAN.md, method", 13.5, "600"))
    py = {"1": 72, "2": 168, "3": 244, "4": 320}
    for k, l1, l2 in plan:
        y = py[k]
        missing = k == "1"
        b.append(box(20, y, 178, 52, PALE_RED if missing else SAGE, RED if missing else SAGE2, 6,
                     sw=2 if missing else 1.5))
        b.append(f'<circle cx="36" cy="{y + 18}" r="10" fill="{LEAF}"/>')
        b.append(text(36, y + 22.5, k, 12, "600", "white", "middle"))
        b.append(text(52, y + 22, l1, 12.5))
        if l2:
            b.append(text(52, y + 40, l2, 12.5))
    b.append(text(20, 146, "no line does this:", 12.5, "600", RED))
    b.append(text(20, 161, "a step is missing", 12.5, "600", RED))
    # diff column
    dx, dy, lh = 250, 82, 25
    b.append(text(dx - 30, 60, "git diff R/fold_change.R  (the pipe; 17 new lines in all)", 13.5, "600"))
    b.append(rect(dx, dy - 12, 520, lh * len(diff) + 8, "#f7faf6", SAGE2))
    for i, (s, tag) in enumerate(diff):
        y = dy + i * lh
        hot = tag == "?" or "ref_ct - ct" in s
        if hot:
            b.append(rect(dx + 1, y - 9, 518, lh - 2, PALE_RED if "ref_ct - ct" in s else PALE_MARI))
        b.append(code(dx + 8, y + 7, s, 12, INK))
        if tag:
            colour = {"?": MARI, "·": "#c9cfcb"}.get(tag, LEAF)
            b.append(f'<circle cx="{dx - 16}" cy="{y + 3}" r="9" fill="{colour}"/>')
            b.append(text(dx - 16, y + 7.5, tag if tag != "·" else "", 12, "600", "white", "middle"))
    # connectors from steps to their lines
    for k, idxs in [("2", [4, 7]), ("3", [9]), ("4", [11])]:
        for j in idxs:
            b.append(line(198, py[k] + 26, dx - 26, dy + j * lh + 3, LEAF2, 1.2, "3 3"))
    # notes on the three findings
    ny = dy + lh * len(diff) + 22
    notes = [(MARI, "?", "filter(ct < 35): no step asked for it. It removes wells silently, and every test still passes."),
             (RED, "2", "dct = ref_ct - ct: the step is there, reversed. The test caught it (run 2)."),
             (RED, "1", "step 1 has no line: wells are never averaged. The second test caught it (run 3)."),
             ("#c9cfcb", "", "grey: serves a step or the Outputs (join, group, drop the reference gene's rows).")]
    for i, (colour, tag, s) in enumerate(notes):
        y = ny + i * 22
        b.append(f'<circle cx="30" cy="{y}" r="8" fill="{colour}"/>')
        b.append(text(30, y + 4, tag, 11, "600", "white", "middle"))
        b.append(text(46, y + 4.5, s, 12.5))
    return svg(800, ny + 4 * 22 + 6, b, "The four method steps of the qPCR plan beside the diff of the agent's first fold_change pipeline: steps 2, 3 and 4 are linked to their lines, step 2's subtraction is reversed, step 1 has no line at all, and one line, a filter on Ct below 35, belongs to no step; the tests caught the first two findings but not the extra line")


def main(out):
    out.mkdir(parents=True, exist_ok=True)
    (out / "agent-context.svg").write_text(context_figure())
    (out / "red-green.svg").write_text(red_green_figure())
    (out / "trust-zones.svg").write_text(trust_figure())
    (out / "diff-review.svg").write_text(diff_figure())
    print("written to", out)


if __name__ == "__main__":
    main(Path(sys.argv[1]))
