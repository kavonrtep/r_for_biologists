"""Draw the module 3 mental-model figures as SVG (Herbarium colours).

Run: python3 scripts/figures/mental_models_03.py website/lessons/03-functions-testing/figures
Numbers come from the case study (data/salt_counts.csv): gene142 has 10 10 10 4 3 2 5 1 reads,
293 of 300 genes pass the filter, and the genes per number of samples with at least 10 reads
are 5, 2, 0, 1, 1, 3, 5, 7, 276 for 0 to 8 samples.
"""
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).parent))
from svgkit import (svg, text, arrow, rect, line, GREY, LEAF, LEAF2, SAGE, SAGE2, MARI, INK,  # noqa: E402
                    GROUP, MONO, COL)

OUT = Path(sys.argv[1])
OUT.mkdir(parents=True, exist_ok=True)

NUM = COL["a"][1]          # a number
TRUE_, FALSE_ = "#bfe0c4", "#eeeeee"
TXT = {"ok": GROUP[0], "low": GROUP[1], "expressed": GROUP[0], "dropped": GROUP[1]}


def code(x, y, s, size=13, fill=INK, anchor="start", weight="normal"):
    s = s.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;")
    return (f'<text x="{x}" y="{y}" font-size="{size}" fill="{fill}" text-anchor="{anchor}" '
            f'font-weight="{weight}" {MONO}>{s}</text>')


def cells(x, y, values, w=34, h=24):
    """A row of cells, coloured by what the value is."""
    out = []
    for i, v in enumerate(values):
        fill = TRUE_ if v == "TRUE" else FALSE_ if v == "FALSE" else GROUP[1] if v.startswith('"') else TXT.get(v, NUM)
        out.append(rect(x + i * w, y, w, h, fill, "white"))
        size = 12 if len(v) < 5 else 11.5
        out.append(text(x + i * w + w / 2, y + 16.5, v if w >= 40 else v[0] if v in ("TRUE", "FALSE") else v,
                        size, "600", INK, "middle"))
    return out


def box(x, y, w, h, fill=SAGE, stroke=SAGE2, r=8, extra=""):
    return f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="{r}" fill="{fill}" stroke="{stroke}"{extra}/>'


# 1. A function is a contract ------------------------------------------------------------
b = [text(20, 28, "A function is a box with a contract", 17, "600", LEAF)]
# inputs
b.append(text(20, 64, "Arguments: everything it needs", 13, "600", GREY))
b.append(code(20, 90, "x", 13, LEAF, weight="600"))
b.append(text(36, 90, "one gene's 8 counts", 12, fill=GREY))
b += cells(20, 98, ["10", "10", "10", "4", "3", "2", "5", "1"], w=24, h=20)
b.append(code(20, 150, "min_reads = 10", 13, LEAF, weight="600"))
b.append(code(20, 180, "min_samples = 3", 13, LEAF, weight="600"))
b.append(text(20, 198, "defaults, can be changed", 12, fill=GREY))
for yy in (108, 146, 176):
    b += arrow(222, yy, 268, yy)
# the box
bx, by, bw, bh = 272, 70, 330, 150
b.append(box(bx, by, bw, bh, "white", LEAF2, 10, ' stroke-width="2"'))
b.append(code(bx + bw / 2, by - 8, "is_expressed()", 14, LEAF, "middle", "600"))
b.append(rect(bx, by, 16, bh, MARI, extra=' rx="3"'))
b.append(text(bx + 28, by + 26, "1. Checks at the door", 13, "600", MARI))
b.append(code(bx + 28, by + 46, "stopifnot(is.numeric(x))", 12.5))
b.append(text(bx + 28, by + 84, "2. Body", 13, "600", LEAF))
b.append(code(bx + 28, by + 104, "sum(x >= min_reads) >=", 12.5))
b.append(code(bx + 28, by + 122, "  min_samples", 12.5))
# output
b += arrow(bx + bw, by + 75, bx + bw + 50, by + 75)
b += cells(bx + bw + 58, by + 63, ["TRUE"], w=44)
b.append(text(bx + bw + 58, by + 108, "3. One output:", 13, "600", LEAF))
b.append(text(bx + bw + 58, by + 126, "TRUE or FALSE", 13, fill=INK))
# rejected input
b.append(text(20, 246, "Wrong input:", 13, "600", MARI))
b += cells(20, 256, ['"10"', '"10"', '" 4"'], w=36, h=22)
b.append(text(134, 272, "text, not numbers", 12, fill=GREY))
b += arrow(150, 252, 268, 214, colour=MARI)
b.append(text(bx + 30, 246, "stopped at the door, with a message:", 12.5, fill=GREY))
b.append(code(bx + 30, 266, "Error: is.numeric(x) is not TRUE", 12.5, MARI))
# the workspace
b.append(box(630, 262, 160, 54, "white", "#bbbbbb", 8, ' stroke-dasharray="4 3"'))
b.append(text(710, 283, "the workspace", 12.5, "600", GREY, "middle"))
b.append(code(710, 303, "counts, group", 12, GREY, "middle"))
b.append(line(660, 260, 606, 206, "#bbbbbb", 1.5, "4 3"))
b.append(line(625, 225, 641, 241, MARI, 2))
b.append(line(641, 225, 625, 241, MARI, 2))
b.append(text(710, 336, "not read: inputs come", 12, fill=GREY, anchor="middle", style="italic"))
b.append(text(710, 352, "through the arguments", 12, fill=GREY, anchor="middle", style="italic"))
(OUT / "function-contract.svg").write_text(svg(800, 366, b, "The function is_expressed drawn as a box: one gene's counts and two arguments with defaults go in, a check at the door refuses text, the body counts samples with enough reads, and one TRUE or FALSE comes out; the workspace outside is not read"))

# 2. One answer, or one per element ------------------------------------------------------
x8 = ["10", "10", "10", "4", "3", "2", "5", "1"]
lg8 = ["TRUE"] * 3 + ["FALSE"] * 5
rows = [
    ("x >= 10", "vectorised: 8 in, 8 out", x8, lg8, 34),
    ("sum(x >= 10)", "summary: 8 in, one value out", lg8, ["3"], 34),
    ('ifelse(x >= 10, "ok", "low")', "one decision per element: 8 in, 8 out", x8,
     ["ok"] * 3 + ["low"] * 5, 40),
]
b = [text(20, 28, "One answer, or one per element", 17, "600", LEAF),
     text(20, 50, "x holds gene142's eight counts from the case study", 13, fill=GREY, style="italic")]
y = 82
for c, cap, inp, outp, ow in rows:
    b.append(code(20, y, c, 13.5, LEAF, weight="600"))
    b += cells(20, y + 10, inp)
    b += arrow(20 + 8 * 34 + 12, y + 22, 20 + 8 * 34 + 70, y + 22)
    b += cells(20 + 8 * 34 + 80, y + 10, outp, w=ow)
    b.append(text(20, y + 54, cap, 12.5, fill=GREY, style="italic"))
    y += 82
# if
b.append(line(20, y - 14, 780, y - 14, SAGE2, 1))
b.append(code(20, y + 8, 'if (sum(x >= 10) >= 3) "expressed" else "dropped"', 13.5, LEAF, weight="600"))
b += cells(20, y + 18, ["TRUE"], w=44)
b += arrow(76, y + 30, 134, y + 30)
b += cells(144, y + 18, ["expressed"], w=84)
b.append(text(250, y + 34, "if: one TRUE or FALSE picks which code runs", 12.5, fill=GREY, style="italic"))
b.append(code(20, y + 72, "if (x >= 10) ...", 13.5, MARI, weight="600"))
b += cells(160, y + 58, lg8, w=20)
b.append(text(330, y + 66, "8 values where one is needed:", 12.5, fill=GREY))
b.append(code(330, y + 84, "Error: the condition has length > 1", 12.5, MARI))
(OUT / "one-or-many.svg").write_text(svg(800, y + 102, b, "Gene142's eight counts through four expressions: x >= 10 gives eight TRUE or FALSE values, sum gives one number, ifelse gives eight labels, and if takes one TRUE or FALSE to choose a branch but stops with an error when given eight"))

# 3. The same function for each piece -----------------------------------------------------
genes = [("gene001", ["204", "237", "93", "169", "214", "291", "188", "181"], "TRUE"),
         ("gene142", x8, "TRUE"),
         ("gene150", ["0"] * 8, "FALSE"),
         ("RD29A", ["36", "49", "27", "41", "480", "499", "304", "652"], "TRUE")]
b = [text(20, 28, "apply(): the same function for each row", 17, "600", LEAF),
     text(20, 52, "counts: 300 genes × 8 samples", 13, "600", GREY),
     text(560, 52, "keep: 300 answers", 13, "600", GREY)]
y = 66
for g, vals, res in genes:
    b.append(code(20, y + 17, g, 12.5, INK, weight="600"))
    b += cells(90, y, vals, w=32)
    b += arrow(90 + 8 * 32 + 6, y + 12, 400, y + 12)
    b.append(box(404, y - 1, 112, 26, GROUP[2], "#9aa0c8", 6))
    b.append(code(460, y + 17, "is_expressed", 12, INK, "middle"))
    b += arrow(518, y + 12, 556, y + 12)
    b += cells(560, y, [res], w=40)
    b.append(code(608, y + 17, g, 12, GREY))
    y += 38
b.append(text(90, y + 8, "… 296 more rows", 12.5, fill=GREY, style="italic"))
b.append(text(560, y + 8, "293 TRUE, 7 FALSE", 12.5, "600", LEAF))
y += 40
b.append(line(20, y - 12, 780, y - 12, SAGE2, 1))
b.append(text(20, y + 10, "One line:", 13, "600"))
b.append(code(120, y + 10, "keep <- apply(counts, 1, is_expressed)", 13))
b.append(text(20, y + 38, "A loop:", 13, "600"))
b.append(code(120, y + 38, "keep <- logical(nrow(counts))", 13))
b.append(code(120, y + 56, "for (i in seq_len(nrow(counts))) keep[i] <- is_expressed(counts[i, ])", 12.5))
b.append(text(20, y + 84, "Same picture, same result; the loop makes you prepare the result and fill it by position.",
              12.5, fill=GREY, style="italic"))
(OUT / "apply-each.svg").write_text(svg(800, y + 100, b, "Four rows of the count matrix, each passed separately to is_expressed, giving one TRUE or FALSE per gene; the same result written as one apply call and as a for loop that fills a prepared vector"))

# 4. Test at the edges ---------------------------------------------------------------------
b = [text(20, 28, "Test at the edges, where the rule changes its answer", 17, "600", LEAF)]


def number_line(y, lo, hi, edge, label, x0=110, x1=740):
    px = lambda v: x0 + (v - lo) / (hi - lo) * (x1 - x0)
    half = (x1 - x0) / (hi - lo) / 2
    out = [text(20, y - 34, label, 14, "600")]
    out.append(rect(px(edge) - half, y - 12, px(hi) - px(edge) + half + 10, 24, GROUP[0], extra=' rx="4"'))
    out.append(line(x0 - 10, y, x1 + 10, y, INK, 1.5))
    for v in range(lo, hi + 1):
        out.append(line(px(v), y - 5, px(v), y + 5, INK, 1.2))
        out.append(text(px(v), y + 22, str(v), 13, "600", INK, "middle"))
    out.append(line(px(edge) - half, y - 18, px(edge) - half, y + 30, MARI, 2.5))
    return out, px


def point(x, y, filled):
    return f'<circle cx="{x}" cy="{y}" r="7" fill="{MARI if filled else "white"}" stroke="{MARI}" stroke-width="2"/>'


body, px = number_line(94, 6, 14, 10, "Reads in one sample: kept from 10 (min_reads)")
b += body
for v, lab in ((9, "9: dropped"), (10, "10: kept")):
    b.append(point(px(v), 94, v == 10))
    b.append(text(px(v), 140, lab, 12.5, "600", MARI, "middle"))
b.append(text(px(14) + 10, 140, "x >= 10 and x > 10 differ only at 10", 12.5, fill=GREY, anchor="end", style="italic"))

L2 = 220
body, px2 = number_line(L2, 0, 8, 3, "Samples with at least 10 reads: kept from 3 (min_samples)")
b += body
b.append(text(20, L2 - 16, "genes", 12.5, "600", GREY))
for v, n in enumerate([5, 2, 0, 1, 1, 3, 5, 7, 276]):
    b.append(text(px2(v), L2 - 16, str(n), 13, "600" if v == 3 else "normal", MARI if v == 3 else GREY, "middle"))
tests = [(0, "numeric(0)", "empty", 0), (2, "c(9, 10, 10, 0, …)", "one short", 1),
         (3, "c(10, 10, 10, 0, …)", "exactly at the edge", 0), (8, "a typical gene", "far inside", 0)]
for v, inp, lab, row in tests:
    b.append(point(px2(v), L2, v >= 3))
    ty = L2 + 50 + row * 44
    if row:
        b.append(line(px2(v), L2 + 28, px2(v), ty - 14, MARI, 1, "2 2"))
    anchor = "end" if v == 8 else "middle"
    xx = px2(v) + 10 if v == 8 else px2(v)
    b.append(code(xx, ty, inp, 12, INK, anchor))
    b.append(text(xx, ty + 18, lab, 12.5, "600", MARI, anchor))
b.append(text(20, L2 + 144, "gene142 sits on both edges: exactly 10 reads in exactly 3 samples. "
              "It is the only gene at 3, and > drops it.", 12.5, fill=GREY, style="italic"))
(OUT / "test-boundaries.svg").write_text(svg(800, L2 + 160, b, "Two number lines for the filter rule: reads per sample with the edge at 10, and samples with enough reads with the edge at 3; test inputs sit at 0, 2, 3 and 8 samples, and the case-study genes per position are 5, 2, 0, 1, 1, 3, 5, 7 and 276"))

# 5. Debugging -----------------------------------------------------------------------------
b = [text(20, 28, "Debugging: a guess, then a look", 17, "600", LEAF)]
nodes = {"read": (20, 56, "Read the message"), "shrink": (20, 126, "Shrink the input"),
         "guess": (20, 196, "Guess one cause"), "look": (200, 196, "Look inside"),
         "fix": (200, 56, "Fix, add a test")}
W, H = 150, 40
for k, (x, y, s) in nodes.items():
    fill = GROUP[1] if k == "guess" or k == "look" else SAGE
    b.append(box(x, y, W, H, fill, SAGE2))
    b.append(text(x + W / 2, y + 25, s, 13.5, "600", INK, "middle"))
b += arrow(95, 96, 95, 124)
b += arrow(95, 166, 95, 194)
b += arrow(170, 210, 198, 210)
b.append(f'<path d="M 215 238 C 215 290, 95 290, 95 240" fill="none" stroke="{MARI}" stroke-width="2" marker-end="url(#arr)"/>')
b.append(text(155, 302, "wrong: a new guess", 12.5, "600", MARI, "middle"))
b += arrow(275, 194, 275, 98)
b.append(text(282, 150, "right", 12.5, "600", LEAF))
b.append(code(238, 256, "print(), browser()", 12, GREY))
# call stack
sx = 380
b.append(text(sx, 56, "traceback(): the calls that led to the error", 13, "600", GREY))
stack = [("4", "stop(...)", "the error is raised here", MARI),
         ("3", "stopifnot(is.numeric(x))", "the check at the door", INK),
         ("2", "FUN(newX[, i], ...)", "is_expressed, called by apply", INK),
         ("1", "apply(counts_df, 1, is_expressed)", "what you typed", INK)]
for i, (n, c, note, colour) in enumerate(stack):
    yy = 68 + i * 50
    b.append(box(sx, yy, 400, 42, "white" if i else "#fdebd6", SAGE2, 6))
    b.append(text(sx + 14, yy + 27, n, 14, "600", GREY))
    b.append(code(sx + 36, yy + 19, c, 12.5, colour, weight="600"))
    b.append(text(sx + 36, yy + 36, note, 12, fill=GREY, style="italic"))
b.append(text(sx, 290, "Read from the bottom: your call, then deeper.", 12.5, fill=GREY, style="italic"))
b.append(text(sx, 308, "The cause is often in your call, not where it stopped.", 12.5, fill=GREY, style="italic"))
(OUT / "debug-loop.svg").write_text(svg(800, 322, b, "A debugging loop: read the message, shrink the input, guess one cause, look inside, and either guess again or fix and add a test; beside it the four calls traceback lists for apply on a data frame, from apply down to the stop raised by the input check"))
print("written to", OUT)
