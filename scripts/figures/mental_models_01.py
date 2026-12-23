"""Draw the module 1 mental-model figures as SVG (Herbarium colours).

Run: python3 scripts/figures/mental_models_01.py website/lessons/01-r-fundamentals/figures
All values come from the module's case study (blank-corrected OD of the WT and dnaA cultures)
and its Concepts guide.
"""
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).parent))
from svgkit import (svg, text, arrow, rect, line, chip, GREY, LEAF, LEAF2, SAGE, SAGE2, MARI, INK,  # noqa: E402
                    COL, MONO)

# One fill per type, as in a cheatsheet: the colour says what R stores.
TYPE = {"lgl": COL["d"][1], "int": COL["b"][1], "dbl": COL["a"][1], "chr": COL["c"][1]}
TYPE_DARK = {"lgl": COL["d"][0], "int": COL["b"][0], "dbl": COL["a"][0], "chr": COL["c"][0]}
CELL_W, CELL_H = 46, 24


def esc(s):
    return s.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;")


def code(x, y, s, size=13, fill=LEAF, anchor="start"):
    return f'<text x="{x}" y="{y}" font-size="{size}" fill="{fill}" text-anchor="{anchor}" {MONO}>{esc(s)}</text>'


def cells(x, y, values, kind="dbl", w=CELL_W, ghost=(), hot=(), faded=(), na_hot=False):
    """A vector as a row of cells. kind is one type or a list of types; ghost cells are dashed
    (recycled copies), hot cells get a marigold outline, faded cells are greyed out."""
    out = []
    kinds = kind if isinstance(kind, list) else [kind] * len(values)
    for i, v in enumerate(values):
        cx = x + i * w
        if v == "NA":
            fill, colour = "white", "#888"
        else:
            fill, colour = TYPE[kinds[i]], INK
        extra = ""
        stroke = "white"
        if i in ghost:
            fill, extra, stroke = "white", ' stroke-dasharray="4 3"', TYPE_DARK[kinds[i]]
        if i in faded:
            fill, colour, stroke = "#f2f2f2", "#b0b0b0", "#e2e2e2"
        out.append(rect(cx, y, w, CELL_H, fill, stroke, extra + ' stroke-width="1.5"'))
        if i in hot or (na_hot and v == "NA"):
            out.append(rect(cx + 1.5, y + 1.5, w - 3, CELL_H - 3, "none", MARI, ' stroke-width="2.5"'))
        out.append(code(cx + w / 2, y + 17, v, 12.5, colour if i not in ghost else GREY, "middle"))
    return out


def name_tag(x, y, name):
    """A name drawn as a tag; returns body and the x where its arrow starts."""
    body, w = chip(x, y, name, "keep")
    return body, x + w


# 1. Names point to values ------------------------------------------------------------------
def names_figure():
    b = [text(20, 28, "A name points to a value; it is not a formula", 17, "600", LEAF)]
    # Row A: assignment computes once.
    b.append(code(20, 60, "dish_g <- 6"))
    b.append(code(20, 77, "loaded_g <- 14"))
    b.append(code(20, 94, "leaves_g <- loaded_g - dish_g"))
    names = [("dish_g", "6"), ("loaded_g", "14"), ("leaves_g", "8")]
    for i, (n, v) in enumerate(names):
        y = 116 + i * 30
        body, end = name_tag(20, y, n)
        b += body
        b += arrow(end + 4, y + 9, 140, y + 9)
        b += cells(142, y - 3, [v], w=40)
    b.append(line(275, 44, 275, 210, SAGE2, 2, "4 4"))
    b.append(code(295, 60, "dish_g <- 7"))
    b.append(text(295, 80, "the name moves to a new value", 12.5, fill=GREY, style="italic"))
    for i, (n, v) in enumerate(names):
        y = 116 + i * 30
        body, end = name_tag(295, y, n)
        b += body
        if n == "dish_g":
            b += arrow(end + 4, y + 9, 415, y + 9)
            b += cells(417, y - 3, ["7"], w=40)
            b += cells(478, y - 3, ["6"], w=40, faded=(0,))
            b.append(text(498, y - 8, "no name", 12, fill="#999", anchor="middle"))
        else:
            b += arrow(end + 4, y + 9, 415, y + 9)
            b += cells(417, y - 3, [v], w=40, hot=(0,) if n == "leaves_g" else ())
    b.append(text(467, 189, "still 8", 12.5, "600", MARI))
    b.append(line(545, 44, 545, 210, SAGE2, 2, "4 4"))
    # Spreadsheet, for contrast.
    b.append(text(565, 60, "A spreadsheet is different", 14, "600"))
    sx, sy = 565, 74
    rows = [("", "A", "B"), ("1", "dish", "7"), ("2", "loaded", "14"), ("3", "leaves", "=B2-B1")]
    ws = [26, 70, 96]
    for r, row in enumerate(rows):
        cx = sx
        for c, val in enumerate(row):
            head = r == 0 or c == 0
            b.append(rect(cx, sy + r * 24, ws[c], 24, SAGE2 if head else "white", "#c9d3c6"))
            b.append(text(cx + ws[c] / 2, sy + r * 24 + 17, val, 12.5, "600" if head else "normal",
                          GREY if head else INK, "middle"))
            cx += ws[c]
    b.append(text(565, 192, "B3 shows 7: a formula recomputes,", 12.5, fill=GREY, style="italic"))
    b.append(text(565, 208, "an R value never does", 12.5, fill=GREY, style="italic"))

    # Row B: copy on change.
    y0 = 250
    b.append(text(20, y0, "Two names can share a value; changing one makes a copy", 15, "600", LEAF))
    od = ["0.05", "0.09", "0.17", "0.29", "0.45"]
    b.append(code(20, y0 + 30, "od_fixed <- od"))
    for i, n in enumerate(["od", "od_fixed"]):
        body, end = name_tag(20, y0 + 50 + i * 34, n)
        b += body
        b += arrow(end + 4, y0 + 59 + i * 34, 122, y0 + 76)
    b += cells(124, y0 + 64, od, w=44)
    b.append(text(124, y0 + 112, "one vector, two names", 12.5, fill=GREY, style="italic"))
    b.append(line(375, y0 + 16, 375, y0 + 150, SAGE2, 2, "4 4"))
    b.append(code(395, y0 + 30, "od_fixed[3] <- 0.18"))
    body, end = name_tag(395, y0 + 50, "od")
    b += body + arrow(end + 4, y0 + 59, 497, y0 + 59)
    b += cells(499, y0 + 47, od, w=44)
    body, end = name_tag(395, y0 + 96, "od_fixed")
    b += body + arrow(end + 4, y0 + 105, 497, y0 + 105)
    b += cells(499, y0 + 93, ["0.05", "0.09", "0.18", "0.29", "0.45"], w=44, hot=(2,))
    b.append(text(499, y0 + 140, "od_fixed gets its own copy; od is unchanged", 12.5, fill=GREY, style="italic"))
    return svg(800, y0 + 156, b, "Three names pointing to the values 6, 14 and 8; after dish_g is set to 7 its arrow moves to a new value while leaves_g still points to 8, unlike a spreadsheet formula. Below, od_fixed and od share one vector until od_fixed is changed, when it gets its own copy")


# 2. The type ladder ------------------------------------------------------------------------
def types_figure():
    b = [text(20, 28, "One vector, one type: mixing moves everything up the ladder", 17, "600", LEAF)]
    steps = [("lgl", "logical", "TRUE"), ("int", "integer", "1L"), ("dbl", "double", "1.5"), ("chr", "character", '"a"')]
    bx, bw, gap, by = 20, 150, 46, 74
    for i, (k, name, ex) in enumerate(steps):
        x = bx + i * (bw + gap)
        b.append(rect(x, by, bw, 52, TYPE[k], TYPE_DARK[k], ' stroke-width="2" rx="6"'))
        b.append(text(x + bw / 2, by + 22, name, 15, "600", TYPE_DARK[k], "middle"))
        b.append(code(x + bw / 2, by + 42, ex, 13, INK, "middle"))
        if i < 3:
            b += arrow(x + bw + 6, by + 26, x + bw + gap - 6, by + 26)
    b.append(text(20, 60, "c() converts upwards, silently", 13, "600", LEAF))
    b.append(text(20, by + 76, "as.numeric(), as.logical() go downwards, and can fail: NA and a warning", 13, "600", MARI))
    rows = [
        ("c(…)", ["1.5", "TRUE", "FALSE"], ["dbl", "lgl", "lgl"], ["1.5", "1", "0"], "dbl", None),
        ("c(…)", ["1", '"a"', "TRUE"], ["dbl", "chr", "lgl"], ['"1"', '"a"', '"TRUE"'], "chr", None),
        ("sum(…)", ["TRUE", "FALSE", "TRUE", "TRUE"], "lgl", ["3"], "int", "TRUE counts as 1"),
        ("as.numeric(…)", ['"0.25"', '"0,31"', '"n.d."', '" 0.4 "'], "chr", ["0.25", "NA", "NA", "0.4"], "dbl",
         "Warning: NAs introduced by coercion"),
    ]
    y = 172
    for fn, inp, ik, outv, ok, note in rows:
        b.append(code(20, y + 17, fn, 13.5))
        b += cells(150, y, inp, ik, w=60)
        x_end = 150 + 60 * len(inp)
        b += arrow(x_end + 10, y + 12, 430, y + 12)
        b += cells(440, y, outv, ok, w=60, na_hot=True)
        if note and "Warning" in note:
            b.append(text(440, y + 42, note, 12.5, "600", MARI))
        elif note:
            b.append(text(440 + 60 * len(outv) + 12, y + 17, note, 12.5, fill=GREY, style="italic"))
        y += 40
    return svg(800, y + 16, b, "The four types as a ladder from logical through integer and double to character. Combining 1.5, TRUE and FALSE gives the doubles 1.5, 1 and 0; combining 1, a and TRUE gives three character values; sum of four logicals gives 3; as.numeric of four text values gives 0.25, NA, NA and 0.4 with a warning")


# 3. How long is the result? ----------------------------------------------------------------
WT_RAW = ["0.09", "0.09", "0.13", "0.21", "0.33", "0.49"]
WT = ["0.05", "0.05", "0.09", "0.17", "0.29", "0.45"]


def length_figure():
    b = [text(20, 28, "How long is the result? Four shapes", 17, "600", LEAF),
         text(20, 48, "wt: the first six blank-corrected wild-type readings of the case study (0–150 min)", 12.5,
              fill=GREY, style="italic")]
    cx, lx = 305, 222   # cells start, row labels

    def strip(y, h, title, rule, shade):
        out = []
        if shade:
            out.append(rect(10, y - 10, 780, h, SAGE, extra=' opacity="0.6"'))
        out += [text(20, y + 10, title, 14.5, "600", LEAF), text(20, y + 30, rule, 13, "600", MARI)]
        return out

    # Element by element
    y = 74
    b += strip(y, 110, "Element by element", "n in → n out", True)
    b.append(text(20, y + 52, "arithmetic, comparisons,", 12.5, fill=GREY))
    b.append(text(20, y + 68, "log2(), round(), is.na()", 12.5, fill=GREY))
    b += [code(lx, y + 13, "wt_raw"), *cells(cx, y - 4, WT_RAW)]
    b += [code(lx, y + 43, "- blank"), *cells(cx, y + 26, ["0.04"] * 6, ghost=(1, 2, 3, 4, 5))]
    b.append(text(cx + 6 * CELL_W + 12, y + 43, "one value, recycled", 12.5, fill=GREY, style="italic"))
    b += [code(lx, y + 73, "= wt"), *cells(cx, y + 56, WT)]
    # Summary
    y = 200
    b += strip(y, 84, "Summary", "n in → one value out", False)
    b.append(text(20, y + 52, "sum(), mean(), max()", 12.5, fill=GREY))
    b += [code(lx, y + 13, "wt"), *cells(cx, y - 4, WT)]
    b += arrow(cx + 6 * CELL_W + 10, y + 8, cx + 6 * CELL_W + 50, y + 8)
    b += cells(cx + 6 * CELL_W + 56, y - 4, ["0.45"])
    b.append(code(cx + 6 * CELL_W + 112, y + 13, "max(wt)", 12.5, GREY))
    b += [code(lx, y + 45, "wt > 0.2"), *cells(cx, y + 28, ["FALSE"] * 4 + ["TRUE"] * 2, "lgl")]
    b += arrow(cx + 6 * CELL_W + 10, y + 40, cx + 6 * CELL_W + 50, y + 40)
    b += cells(cx + 6 * CELL_W + 56, y + 28, ["2"], "int")
    b.append(code(cx + 6 * CELL_W + 112, y + 45, "sum(wt > 0.2)", 12.5, GREY))
    # Neighbours
    y = 300
    b += strip(y, 84, "Between neighbours", "n in → n − 1 out", True)
    b.append(text(20, y + 52, "diff()", 12.5, fill=GREY))
    b += [code(lx, y + 13, "wt"), *cells(cx, y - 4, WT)]
    diffs = ["0.00", "0.04", "0.08", "0.12", "0.16"]
    for i in range(5):
        b.append(line(cx + i * CELL_W + CELL_W / 2, y + 20, cx + (i + 0.5) * CELL_W + CELL_W / 2 - 4, y + 30, LEAF2, 1.2))
        b.append(line(cx + (i + 1) * CELL_W + CELL_W / 2, y + 20, cx + (i + 0.5) * CELL_W + CELL_W / 2 + 4, y + 30, LEAF2, 1.2))
    b += [code(lx, y + 49, "diff(wt)"), *cells(cx + CELL_W / 2, y + 32, diffs)]
    # Recycling trap
    y = 400
    b += strip(y, 110, "Recycling a longer vector", "uneven lengths: a warning", False)
    b.append(text(20, y + 52, "usually two vectors that", 12.5, fill=GREY))
    b.append(text(20, y + 68, "should match do not", 12.5, fill=GREY))
    b += [code(lx, y + 13, "x"), *cells(cx, y - 4, ["1", "2", "3", "4", "5"])]
    b += [code(lx, y + 43, "+ c(1, 10)"), *cells(cx, y + 26, ["1", "10", "1", "10", "1"], ghost=(2, 3, 4), hot=(4,))]
    b.append(text(cx + 5 * CELL_W + 12, y + 43, "5 is not a multiple of 2", 12.5, "600", MARI))
    b += [code(lx, y + 73, "="), *cells(cx, y + 56, ["2", "12", "4", "14", "6"])]
    return svg(800, 506, b, "Four shapes of result. Element by element: six raw readings minus a recycled blank give six corrected readings. Summary: max of six readings is one value, 0.45, and the sum of six comparisons is 2. Between neighbours: diff of six readings gives five differences. Recycling: a vector of five plus a vector of two gives five values and a warning")


# 4. Selecting ------------------------------------------------------------------------------
OD = ["0.05", "0.09", "0.17", "0.29", "0.45"]


def select_figure():
    b = [text(20, 28, "Four ways to say which elements you want", 17, "600", LEAF)]
    x0 = 230
    for i in range(5):
        b.append(text(x0 + i * CELL_W + CELL_W / 2, 56, str(i + 1), 12.5, "600", MARI, "middle"))
    b.append(text(x0 - 12, 56, "position", 12.5, "600", MARI, "end"))
    rows = [
        ("by position", "od[c(1, 3)]", OD, (1, 3, 4), ["0.05", "0.17"], "dbl", None),
        ("by exclusion", "od[-1]", OD, (0,), ["0.09", "0.17", "0.29", "0.45"], "dbl", None),
        ("by condition", "od[od > 0.2]", OD, (0, 1, 2), ["0.29", "0.45"], "dbl", ["FALSE", "FALSE", "FALSE", "TRUE", "TRUE"]),
    ]
    y = 66
    for title, expr, vals, fade, res, k, mask in rows:
        b.append(text(20, y + 10, title, 14, "600"))
        b.append(code(20, y + 28, expr, 13))
        if mask:
            b += cells(x0, y, mask, "lgl")
            b.append(code(x0 + 5 * CELL_W + 8, y + 17, "od > 0.2", 12.5, GREY))
            y += 30
        b += cells(x0, y, vals, faded=fade)
        b += arrow(x0 + 5 * CELL_W + 14, y + 12, 560, y + 12)
        b += cells(570, y, res, k)
        y += 50
    # By name
    b.append(text(20, y + 10, "by name", 14, "600"))
    b.append(code(20, y + 28, 'doubling_min["dnaA"]', 13))
    for i, n in enumerate(["WT", "dnaA"]):
        b.append(text(x0 + i * 56 + 28, y - 4, n, 12.5, "600", MARI, "middle"))
    b += cells(x0, y, ["36", "50"], w=56, faded=(0,))
    b += arrow(x0 + 2 * 56 + 14, y + 12, 560, y + 12)
    b.append(text(598, y - 4, "dnaA", 12.5, "600", MARI, "middle"))
    b += cells(570, y, ["50"], w=56)
    b.append(text(20, y + 56, "Positions start at 1. A position past the end gives NA, not an error: od[7] is NA.", 12.5,
                  fill=GREY, style="italic"))
    return svg(800, y + 68, b, "The vector od of five readings, with positions 1 to 5. od[c(1, 3)] keeps 0.05 and 0.17; od[-1] drops the first; od[od > 0.2] keeps the readings where the comparison is TRUE, 0.29 and 0.45; doubling_min with the name dnaA selects 50")


def parallel_figure():
    b = [text(20, 28, "Parallel vectors: a condition on one selects from the other", 17, "600", LEAF),
         text(20, 48, "the dnaA mutant from 120 to 240 minutes (positions 5–9); the 180-minute reading is missing", 12.5,
              fill=GREY, style="italic")]
    x0, w = 210, 56
    mins = ["120", "150", "180", "210", "240"]
    od = ["0.08", "0.13", "NA", "0.28", "0.39"]
    mask = ["FALSE", "FALSE", "NA", "TRUE", "TRUE"]
    for i in range(5):
        b.append(text(x0 + i * w + w / 2, 74, str(i + 5), 12.5, "600", MARI, "middle"))
    b.append(text(x0 - 12, 74, "position", 12.5, "600", MARI, "end"))
    b += [code(20, 101, "minutes"), *cells(x0, 84, mins, w=w)]
    b += [code(20, 131, "dnaA"), *cells(x0, 114, od, w=w)]
    b += [code(20, 161, "dnaA > 0.2"), *cells(x0, 144, mask, ["lgl", "lgl", "dbl", "lgl", "lgl"], w=w, na_hot=True)]
    b.append(text(x0 + 5 * w + 14, 131, "same position = same reading", 12.5, fill=GREY, style="italic"))
    b.append(text(x0 + 5 * w + 14, 161, "unknown compared with 0.2 is unknown", 12.5, fill=GREY, style="italic"))
    # Results
    b.append(code(20, 215, "minutes[dnaA > 0.2]"))
    rx = 270
    b += cells(rx, 198, ["NA", "210", "240"], w=w, na_hot=True)
    b.append(text(rx + 3 * w + 14, 215, "an NA that is not a time", 12.5, "600", MARI))
    b.append(code(20, 255, "minutes[which(dnaA > 0.2)]"))
    b += cells(rx, 238, ["210", "240"], w=w)
    b.append(text(rx + 3 * w + 14, 255, "which() keeps only TRUE: positions 8, 9", 12.5, fill=GREY, style="italic"))
    return svg(800, 280, b, "Parallel vectors of minutes 120 to 240 and dnaA readings with the 180-minute reading missing. The comparison dnaA > 0.2 gives FALSE, FALSE, NA, TRUE, TRUE. Indexing minutes with it returns NA, 210, 240; indexing with which() returns 210 and 240")


# 5. A reading brackets the event ------------------------------------------------------------
def crossing_figure():
    wt = [0.05, 0.05, 0.09, 0.17, 0.29, 0.45]                       # 0..150 min
    dnaA = [0.05, 0.05, 0.05, 0.05, 0.08, 0.13, None, 0.28, 0.39]   # 0..240 min
    X = lambda m: 70 + m * 2.2
    Y = lambda od: 280 - od * 420
    b = [text(20, 28, "A reading every 30 minutes brackets the crossing; it does not time it", 17, "600", LEAF)]
    # Bands
    b.append(rect(X(90), Y(0.5), X(120) - X(90), Y(0) - Y(0.5), "#cfe3d3", extra=' opacity="0.8"'))
    b.append(rect(X(150), Y(0.5), X(210) - X(150), Y(0) - Y(0.5), "#f6dcc0", extra=' opacity="0.8"'))
    # Axes
    b.append(line(X(0), Y(0), X(240), Y(0), INK, 1.2))
    b.append(line(X(0), Y(0), X(0), Y(0.5), INK, 1.2))
    for m in range(0, 241, 30):
        b.append(line(X(m), Y(0), X(m), Y(0) + 5, INK, 1))
        b.append(text(X(m), Y(0) + 20, str(m), 12.5, anchor="middle", fill=GREY))
    b.append(text(X(120), Y(0) + 40, "minutes", 13, anchor="middle", fill=GREY))
    for od in (0, 0.1, 0.2, 0.3, 0.4, 0.5):
        b.append(text(X(0) - 8, Y(od) + 4, f"{od:.1f}", 12.5, anchor="end", fill=GREY))
    b.append(text(X(0) - 40, Y(0.5) - 12, "OD600 (blank-corrected)", 12.5, fill=GREY))
    b.append(line(X(0), Y(0.2), X(240), Y(0.2), INK, 1.2, "6 4"))
    b.append(text(X(0) + 6, Y(0.2) - 6, "threshold 0.2", 12.5, fill=GREY))
    # Points
    for i, v in enumerate(dnaA):
        if v is None:
            b.append(text(X(i * 30), Y(0.2) + 22, "NA", 13, "600", MARI, "middle"))
            continue
        b.append(f'<rect x="{X(i * 30) - 6}" y="{Y(v) - 6}" width="12" height="12" fill="{MARI}"/>')
    for i, v in enumerate(wt):
        b.append(f'<circle cx="{X(i * 30)}" cy="{Y(v)}" r="5" stroke="white" stroke-width="1.5" fill="{LEAF2}"/>')
    b.append(text(X(150) + 10, Y(0.45) + 4, "WT", 13, "600", LEAF))
    b.append(text(X(240) - 8, Y(0.39) - 10, "dnaA", 13, "600", MARI, "end"))
    # Labels for the bands, above the plot
    b.append(text(X(105), Y(0.5) - 8, "WT: 90–120", 12.5, "600", LEAF, "middle"))
    b.append(text(X(180), Y(0.5) - 8, "dnaA: 150–210", 12.5, "600", MARI, "middle"))
    # Right-hand panel
    rx = 620
    lines_ = [("First seen above 0.2", "600", INK), ("WT 120, dnaA 210 min", "normal", INK),
              ("90 min apart?", "normal", GREY), ("", "", INK),
              ("Crossed between", "600", INK), ("WT 90 and 120 min", "normal", INK),
              ("dnaA 150 and 210 min", "normal", INK), ("(the NA widens it)", "normal", GREY), ("", "", INK),
              ("So dnaA was", "600", INK), ("30 to 120 min later", "600", MARI)]
    y = 90
    for s, wgt, col in lines_:
        if s:
            b.append(text(rx, y, s, 13, wgt or "normal", col))
        y += 19
    return svg(800, 340, b, "Blank-corrected OD of the wild type and the dnaA mutant every 30 minutes with a dashed threshold at 0.2. The wild type crossed somewhere between 90 and 120 minutes; the mutant, whose 180-minute reading is missing, between 150 and 210 minutes, so it was 30 to 120 minutes later")


def main(out):
    out.mkdir(parents=True, exist_ok=True)
    (out / "names-and-values.svg").write_text(names_figure())
    (out / "type-ladder.svg").write_text(types_figure())
    (out / "result-length.svg").write_text(length_figure())
    (out / "select.svg").write_text(select_figure())
    (out / "parallel-vectors.svg").write_text(parallel_figure())
    (out / "crossing-interval.svg").write_text(crossing_figure())
    print("written to", out)


if __name__ == "__main__":
    main(Path(sys.argv[1]))
