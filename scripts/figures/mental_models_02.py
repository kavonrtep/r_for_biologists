"""Draw the module 2 mental-model figures as SVG (Herbarium colours).

Run: python3 scripts/figures/mental_models_02.py website/lessons/02-data-structures/figures
Every value comes from the module's own examples (Concepts guide and case study).
"""
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).parent))
from svgkit import (svg, text, arrow, rect, line, GREY, LEAF, LEAF2, SAGE, SAGE2, MARI, INK,  # noqa: E402
                    COL, MONO)

OUT = Path(sys.argv[1])
OUT.mkdir(parents=True, exist_ok=True)
BAD = "#fbd9b0"   # light marigold: a value that went wrong


def esc(s):
    return s.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;").replace('"', "&quot;")


def code(x, y, s, size=12.5, fill=INK, anchor="start", weight="normal"):
    return (f'<text x="{x}" y="{y}" font-size="{size}" font-weight="{weight}" fill="{fill}" '
            f'text-anchor="{anchor}" {MONO}>{esc(s)}</text>')


def cell(x, y, w, h, fill, label="", stroke="white", mono=True, size=12, colour=INK):
    out = [rect(x, y, w, h, fill, stroke)]
    if label:
        if mono:
            out.append(code(x + w / 2, y + h / 2 + 4, label, size, colour, "middle"))
        else:
            out.append(text(x + w / 2, y + h / 2 + 4, label, size, anchor="middle", fill=colour))
    return out


def column(x, y, labels, w, fill, h=20, header=None, hfill=LEAF, stroke="white"):
    """A vertical vector of cells, optionally with a dark header cell."""
    out, yy = [], y
    if header is not None:
        out += [rect(x, yy, w, h, hfill, "white"), text(x + w / 2, yy + 14, header, 12, "600", "white", "middle")]
        yy += h
    for lab in labels:
        f = fill(lab) if callable(fill) else fill
        out += cell(x, yy, w, h, f, lab, stroke)
        yy += h
    return out


def row(x, y, labels, w, fill, h=20):
    out = []
    for i, lab in enumerate(labels):
        f = fill(lab) if callable(fill) else fill
        out += cell(x + i * w, y, w, h, f, lab)
    return out


def box(x, y, w, h, colour=LEAF2, dash=""):
    d = f' stroke-dasharray="{dash}"' if dash else ""
    return f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="8" fill="none" stroke="{colour}" stroke-width="1.6"{d}/>'


A, B, C, D = (COL[k][1] for k in "abcd")
AD, BD, CD, DD = (COL[k][0] for k in "abcd")

# 1. Shape decides the structure ------------------------------------------------------------
b = [text(20, 28, "Same type throughout? Rows and columns?", 17, "600", LEAF)]
top = 56
# vector
b.append(text(20, top + 12, "vector", 15, "600", LEAF))
for i in range(5):
    b.append(rect(40, top + 26 + i * 20, 26, 20, A, "white"))
b += [text(20, top + 160, "one dimension,", 12.5), text(20, top + 176, "one type", 12.5),
      text(20, top + 196, "the ratios of a group", 12, fill=GREY, style="italic")]
# matrix
mx = 205
b.append(text(mx, top + 12, "matrix", 15, "600", LEAF))
for i in range(5):
    for j in range(3):
        b.append(rect(mx + 20 + j * 26, top + 26 + i * 20, 26, 20, B, "white"))
b += [text(mx, top + 160, "rows × columns,", 12.5), text(mx, top + 176, "one type", 12.5),
      text(mx, top + 196, "read counts: genes × samples", 12, fill=GREY, style="italic")]
# list
lx = 410
b.append(text(lx, top + 12, "list", 15, "600", LEAF))
b.append(box(lx, top + 22, 150, 110))
b += cell(lx + 10, top + 32, 100, 18, C, "text", mono=False)
b += row(lx + 10, top + 58, ["", ""], 22, A, 18)
b += cell(lx + 10, top + 84, 22, 18, D)
for i in range(2):
    for j in range(3):
        b.append(rect(lx + 60 + j * 18, top + 84 + i * 16, 18, 16, B, "white"))
b += [text(lx, top + 160, "anything together,", 12.5), text(lx, top + 176, "any lengths", 12.5),
      text(lx, top + 196, "an experiment's settings and data", 12, fill=GREY, style="italic")]
# data frame
fx = 620
b.append(text(fx, top + 12, "data frame", 15, "600", LEAF))
b.append(box(fx, top + 22, 160, 128, LEAF2, "5 4"))
for j, (dark, light) in enumerate([(CD, C), (DD, D), (AD, A)]):
    x = fx + 14 + j * 46
    b.append(rect(x, top + 30, 40, 16, dark, "white"))
    for i in range(5):
        b.append(rect(x, top + 46 + i * 18, 40, 18, light, "white"))
b += [text(fx, top + 160 + 8, "a list of columns,", 12.5), text(fx, top + 176 + 8, "all the same length", 12.5),
      text(fx, top + 196 + 8, "the reporter table", 12, fill=GREY, style="italic")]
b.append(text(20, top + 236, "All numbers in a grid: matrix. One type per column, one row per observation: data frame. "
              "A mixed bag: list.", 13, fill=GREY))
(OUT / "structures.svg").write_text(svg(800, top + 252, b, "Four structures drawn as cells: a vector is one column of one colour, a matrix a grid of one colour, a list a box holding a text, a vector, a number and a small matrix, and a data frame a dashed list box holding columns of different colours and the same length"))

# 2. A smaller box, or what is inside ----------------------------------------------------------
b = [text(20, 28, "Single brackets keep the box; double brackets take out what is inside", 17, "600", LEAF)]
# list experiment
y0 = 60
b.append(code(20, y0, "experiment", 13, LEAF, weight="600"))
b.append(box(20, y0 + 10, 250, 92))
strips = [("name", [('"ABA induction, …"', 150)], C), ("genotypes", [('"Ler"', 60), ('"abi1-1"', 72)], A),
          ("aba_uM", [("10", 40)], D)]
for k, (nm, vals, fill) in enumerate(strips):
    yy = y0 + 20 + k * 26
    b.append(code(30, yy + 14, nm, 12, GREY))
    xx = 112
    for v, w in vals:
        b += cell(xx, yy, w, 20, fill, v, size=11.5)
        xx += w
b += arrow(282, y0 + 56, 352, y0 + 56)
b.append(code(370, y0, 'experiment["aba_uM"]', 12.5, LEAF, weight="600"))
b.append(box(370, y0 + 10, 160, 40))
b.append(code(380, y0 + 34, "aba_uM", 12, GREY))
b += cell(450, y0 + 20, 40, 20, D, "10")
b.append(text(370, y0 + 70, "a list of one: × 2 is an error", 12.5, fill=MARI, weight="600"))
b.append(code(580, y0, 'experiment[["aba_uM"]]', 12.5, LEAF, weight="600"))
b.append(code(580, y0 + 18, "experiment$aba_uM", 12.5, LEAF, weight="600"))
b += cell(580, y0 + 28, 40, 20, D, "10")
b.append(text(580, y0 + 70, "the number: × 2 gives 20", 12.5, fill=LEAF, weight="600"))
# data frame luc
y1 = 210
b.append(code(20, y1, "luc", 13, LEAF, weight="600"))
b.append(box(20, y1 + 10, 250, 116, LEAF2, "5 4"))
luc = [("sample_id", ["007", "008", "019", "020"], C, CD, 78), ("genotype", ["Ler", "Ler", "abi1-1", "abi1-1"], A, AD, 78),
       ("luc_ren", ["4.12", "3.64", "0.52", "0.61"], D, DD, 74)]
xx = 30
for nm, vals, fill, dark, w in luc:
    b += column(xx, y1 + 18, vals, w, fill, h=20, header=nm, hfill=dark)
    xx += w
b += arrow(282, y1 + 68, 352, y1 + 68)
b.append(code(370, y1, 'luc["luc_ren"]', 12.5, LEAF, weight="600"))
b.append(box(370, y1 + 10, 94, 116, LEAF2, "5 4"))
b += column(380, y1 + 18, ["4.12", "3.64", "0.52", "0.61"], 74, D, header="luc_ren", hfill=DD)
b.append(text(370, y1 + 146, "a data frame of one column:", 12.5, fill=MARI, weight="600"))
b.append(text(370, y1 + 162, "mean() warns and returns NA", 12.5, fill=MARI, weight="600"))
b.append(code(580, y1, 'luc[["luc_ren"]]', 12.5, LEAF, weight="600"))
b.append(code(580, y1 + 18, "luc$luc_ren", 12.5, LEAF, weight="600"))
b += row(580, y1 + 38, ["4.12", "3.64", "0.52", "0.61"], 44, D)
b.append(text(580, y1 + 146, "the vector itself:", 12.5, fill=LEAF, weight="600"))
b.append(text(580, y1 + 162, "mean() works", 12.5, fill=LEAF, weight="600"))
(OUT / "box-or-contents.svg").write_text(svg(800, y1 + 178, b, "A list called experiment with three elements, and a data frame called luc with three columns. Single brackets return a smaller list or a one-column data frame, still in its box; double brackets and the dollar sign return the number 10 or the vector of four ratios"))

# 3. A factor is codes plus a level table ------------------------------------------------------
b = [text(20, 28, "A factor stores integer codes and a table of levels", 17, "600", LEAF)]
vals = ["control", "ABA", "ABA", "control", "ABA"]
vx, vy = 20, 120
b.append(code(vx, vy - 10, "x (text)", 12.5, GREY))
b += column(vx, vy, [f'"{v}"' for v in vals], 96, SAGE2)


def factor_panel(x, y, heading, codes, levels, note, note2):
    out = [code(x, y, heading, 12.5, LEAF, weight="600")]
    out.append(text(x, y + 22, "codes", 12, "600", GREY))
    out += column(x, y + 28, codes, 34, lambda c: "#fbd9b0" if c == "1" else B)
    out.append(text(x + 70, y + 22, "levels", 12, "600", GREY))
    for k, lev in enumerate(levels):
        fill = BAD if k == 0 else SAGE
        out += cell(x + 70, y + 28 + k * 20, 30, 20, fill, str(k + 1))
        out += cell(x + 100, y + 28 + k * 20, 90, 20, fill, f'"{lev}"')
    out.append(text(x + 210, y + 42, note, 13, "600", MARI))
    out.append(text(x + 210, y + 60, note2, 12.5, fill=GREY))
    return out


b += factor_panel(220, 56, "factor(x)", ["2", "1", "1", "2", "1"], ["ABA", "control"],
                  "level 1 is the reference", "alphabetical by default, and the order")
b.append(text(430, 134, "depends on the computer's locale", 12.5, fill=GREY))
b += factor_panel(220, 206, 'factor(x, levels = c("control", "ABA"))', ["1", "2", "2", "1", "2"], ["control", "ABA"],
                  "level 1 is the reference", "chosen by you: the control")
b += arrow(124, 150, 212, 110)
b += arrow(124, 190, 212, 260)
# the trap
ty = 370
b.append(text(20, ty, "The number trap", 15, "600", LEAF))
b.append(code(20, ty + 26, 'f <- factor(c("30", "37", "42", "37"))', 12.5))
b.append(code(20, ty + 56, "as.numeric(f)", 12.5))
b += row(260, ty + 42, ["1", "2", "3", "2"], 40, BAD)
b.append(text(430, ty + 56, "the codes", 13, "600", MARI))
b.append(code(20, ty + 86, "as.numeric(as.character(f))", 12.5))
b += row(260, ty + 72, ["30", "37", "42", "37"], 40, D)
b.append(text(430, ty + 86, "the labels, as numbers", 13, "600", LEAF))
(OUT / "factor-codes.svg").write_text(svg(780, ty + 102, b, "Five treatment labels stored as a factor: by default the codes are 2 1 1 2 1 with ABA as level 1; with levels set to control and ABA the codes are 1 2 2 1 2 with control as level 1. Below, as.numeric on a factor of temperatures gives the codes 1 2 3 2, and converting to text first gives 30 37 42 37"))

# 4. Text has no types: import is a contract ------------------------------------------------------
b = [text(20, 28, "Text has no types: the import settings decide them", 17, "600", LEAF)]
raw = ["# n.d. = not determined", "sample_id;genotype;luc_ren", "001;Ler;0,42", "005;Ler;n.d.", "019;abi1-1;0,52"]
ry = 70
b.append(text(20, ry - 14, "raw lines", 13, "600", GREY))
b.append(rect(20, ry - 4, 220, 112, "#f7f7f2", SAGE2, ' rx="6"'))
for k, s in enumerate(raw):
    b.append(code(30, ry + 16 + k * 20, s, 12.5, GREY if k == 0 else INK))


def typed_table(x, y, header, types, rows, fills):
    out = []
    ws = [86, 80, 86]
    xx = x
    for j, (h, t) in enumerate(zip(header, types)):
        tf = BAD if fills[j] == "bad" else SAGE2
        out += [rect(xx, y, ws[j], 20, LEAF, "white"), text(xx + ws[j] / 2, y + 14, h, 12, "600", "white", "middle")]
        out += cell(xx, y + 20, ws[j], 18, tf, t, size=11.5, colour=MARI if fills[j] == "bad" else LEAF)
        for i, r in enumerate(rows):
            out += cell(xx, y + 38 + i * 20, ws[j], 20, BAD if fills[j] == "bad" else "white", r[j], stroke=SAGE2)
        xx += ws[j]
    return out


gx = 548
b.append(text(gx, 52, "every setting stated", 13, "600", LEAF))
b += typed_table(gx, 60, ["sample_id", "genotype", "luc_ren"], ["chr", "chr", "num"],
                 [['"001"', '"Ler"', "0.42"], ['"005"', '"Ler"', "NA"], ['"019"', '"abi1-1"', "0.52"]], ["ok", "ok", "ok"])
settings = [('sep = ";", header = TRUE', "as below"), ('dec = ","', "0,42 → 0.42"), ('na.strings = "n.d."', "n.d. → NA"),
            ('colClasses = c(sample_id =', ""), ('"character")', "001 stays 001")]
b += arrow(250, 86, 536, 86)
for k, (s, why) in enumerate(settings):
    b.append(code(262 + (16 if k == 4 else 0), 108 + k * 17, s, 11.5, LEAF))
    if why:
        b.append(text(530, 108 + k * 17, why, 11.5, fill=GREY, anchor="end"))
by = 230
b += arrow(130, 186, 130, by + 30)
b += arrow(130, by + 30, 536, by + 30)
b.append(code(150, by + 22, 'read.table(file, sep = ";", header = TRUE)', 11.5, MARI))
b.append(text(gx, by - 8, "only the separator and header", 13, "600", MARI))
b += typed_table(gx, by, ["sample_id", "genotype", "luc_ren"], ["int", "chr", "chr"],
                 [["1", '"Ler"', '"0,42"'], ["5", '"Ler"', '"n.d."'], ["19", '"abi1-1"', '"0,52"']], ["bad", "ok", "bad"])
b.append(text(150, by + 58, "No error, no warning. Only str() shows", 13, fill=INK))
b.append(text(150, by + 76, "the zeros gone and the ratios as text.", 13, fill=INK))
(OUT / "import-contract.svg").write_text(svg(820, by + 120, b, "Five raw lines of a semicolon file. Read with the separator, decimal mark, missing-value code and column classes stated, they give sample_id as text 001, 005, 019 and luc_ren as numbers 0.42, NA, 0.52. Read with only the separator and header, sample_id becomes the integers 1, 5, 19 and luc_ren the text 0,42, n.d., 0,52, without any error"))

# 4b. The round trip ---------------------------------------------------------------------------
b = [text(20, 28, "A round trip through text loses the types; RDS keeps them", 17, "600", LEAF)]


def chips(x, y, items):
    out = []
    for k, (nm, t, bad) in enumerate(items):
        yy = y + k * 24
        out.append(code(x, yy + 14, nm, 12, INK))
        out += cell(x + 84, yy, 66, 20, BAD if bad else SAGE2, t, size=11.5, colour=MARI if bad else LEAF)
    return out


b.append(text(20, 62, "in R", 13, "600", LEAF))
b.append(box(20, 70, 170, 86))
b += chips(30, 80, [("sample_id", "chr", False), ("genotype", "factor", False), ("luc_ren", "num", False)])
b += arrow(200, 100, 280, 100, "write.csv()", ly=90)
b.append(text(290, 62, "the file: values only", 13, "600", GREY))
b.append(rect(290, 70, 210, 86, "#f7f7f2", SAGE2, ' rx="6"'))
for k, s in enumerate(['"sample_id","genotype",…', '"001","Ler",0.42', '"005","Ler",NA', '"019","abi1-1",0.52']):
    b.append(code(300, 90 + k * 18, s, 11.5))
b += arrow(510, 100, 590, 100, "read.csv()", ly=90)
b.append(text(600, 62, "read back", 13, "600", MARI))
b.append(box(600, 70, 170, 86, MARI))
b += chips(610, 80, [("sample_id", "int", True), ("genotype", "chr", True), ("luc_ren", "num", False)])
b.append(line(105, 160, 105, 200, LEAF2, 2))
b += arrow(105, 200, 600, 200)
b.append(code(240, 192, "saveRDS() → readRDS()", 12, LEAF, weight="600"))
b.append(text(610, 205, "identical(): TRUE", 13, "600", LEAF))
b.append(text(20, 240, "Reading your own CSV is an import like any other: state colClasses and the factor levels again.",
              13, fill=GREY))
(OUT / "round-trip.svg").write_text(svg(800, 256, b, "A table in R with sample_id as text and genotype as a factor is written with write.csv; the file holds only values; read back with read.csv, sample_id becomes integer and genotype plain text. Saved with saveRDS and read with readRDS, the table is identical"))

# 5. Every sample accounted for -----------------------------------------------------------------
b = [text(20, 28, "Every sample accounted for: keys match exactly, gaps are counted", 17, "600", LEAF)]
b.append(text(20, 60, "Keys", 15, "600", LEAF))
sheet = ["001", "002", "003", "004", "005"]
meas = ["001", "002", "␣005", "4"]
sx, mx_, ky = 40, 220, 92
b.append(code(sx, ky - 8, "sheet", 12.5, GREY))
b.append(code(mx_, ky - 8, "measured", 12.5, GREY))
b += column(sx, ky, sheet, 56, lambda v: BAD if v in ("003", "004") else C)
b += column(mx_, ky, meas, 56, lambda v: BAD if v == "4" else (SAGE2 if v.startswith("␣") else C))
for i in (0, 1):
    b.append(line(sx + 56, ky + 10 + i * 20, mx_, ky + 10 + i * 20, LEAF2, 1.6))
b.append(line(sx + 56, ky + 90, mx_, ky + 50, MARI, 1.4, "4 3"))
b.append(text(sx + 64, ky + 52, "no", 12, "600", MARI))
b.append(text(sx + 64, ky + 72, "no", 12, "600", MARI))
b.append(text(mx_ + 64, ky + 54, "a space: trimws()", 12, fill=GREY))
b.append(text(mx_ + 64, ky + 74, "zeros lost: sprintf()", 12, fill=MARI))
b.append(code(20, ky + 128, 'setdiff(measured, sheet)        "␣005" "4"', 11.5))
b.append(code(20, ky + 148, 'setdiff(sheet, trimws(measured)) "003" "004"', 11.5))
b.append(text(20, ky + 172, "Check both directions: each misses different samples.", 12.5, fill=GREY, style="italic"))
# missing values
nx = 456
b.append(line(440, 50, 440, 260, SAGE2, 1))
b.append(text(nx, 60, "Gaps", 15, "600", LEAF))
x = ["0.42", "0.38", "0.45", "0.40", "NA", "0.36"]
cw = 38
nfill = lambda v: "white" if v == "NA" else D
rows_ = [("x", x, "Ler control"), ("x * 10", ["4.2", "3.8", "4.5", "4.0", "NA", "3.6"], "NA stays in its place")]
for k, (lab, vals, note) in enumerate(rows_):
    yy = 84 + k * 44
    b.append(code(nx, yy + 15, lab, 12.5))
    for i, v in enumerate(vals):
        b += cell(nx + 70 + i * cw, yy, cw, 20, nfill(v), v, stroke=SAGE2, colour="#888" if v == "NA" else INK)
    b.append(text(nx + 70, yy + 36, note, 12, fill=GREY, style="italic"))
yy = 186
b.append(code(nx, yy + 15, "mean(x)", 12.5))
b += cell(nx + 162, yy, 50, 20, "white", "NA", stroke=MARI, colour=MARI)
b.append(text(nx + 222, yy + 15, "one NA, no answer", 12, "600", MARI))
yy = 222
b.append(code(nx, yy + 15, "mean(x, na.rm = TRUE)", 12.5))
b += cell(nx + 162, yy, 50, 20, D, "0.402")
b.append(text(nx + 222, yy + 15, "and report n = 5", 12, "600", LEAF))
(OUT / "accounted-for.svg").write_text(svg(810, 276, b, "Left: a sample sheet 001 to 005 and measured IDs 001, 002, a padded 005 and 4; two match, the padded one matches only after trimming, 4 lost its zeros, and 003 and 004 have no measurement; setdiff in both directions lists different samples. Right: six ratios with one NA; multiplying keeps the NA in place, mean returns NA, and mean with na.rm gives 0.402 from 5 values"))
print("written to", OUT)
