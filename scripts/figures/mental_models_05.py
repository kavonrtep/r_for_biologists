"""Draw the module 5 mental-model figures as SVG (Herbarium colours).

Run: python3 scripts/figures/mental_models_05.py website/lessons/05-visualization/figures
The points in the summary and zoom figures are the case study's nuclei (data/nuclei.csv).
"""
from pathlib import Path
import csv
import random
import statistics
import sys

sys.path.insert(0, str(Path(__file__).parent))
from svgkit import (svg, text, arrow, rect, line, table, grid, GREY, LEAF, LEAF2, SAGE, SAGE2,  # noqa: E402
                    MARI, INK, GROUP, MONO)

DATA = Path(__file__).resolve().parents[2] / "website/lessons/05-visualization/data/nuclei.csv"
BLUE, ORANGE = "#0072B2", "#E69F00"   # Okabe-Ito, as in the case study


def dot(x, y, r=3.5, fill=LEAF2, stroke="none", opacity=1.0, sw=1.2):
    return (f'<circle cx="{x:.1f}" cy="{y:.1f}" r="{r}" fill="{fill}" stroke="{stroke}" '
            f'stroke-width="{sw}" opacity="{opacity}"/>')


def code(x, y, s, size=12.5, fill=LEAF, anchor="start"):
    s = s.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;")
    return f'<text x="{x}" y="{y}" font-size="{size}" fill="{fill}" text-anchor="{anchor}" {MONO}>{s}</text>'


def box(x, y, w, h, fill="white", stroke=SAGE2, rx=8):
    return f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="{rx}" fill="{fill}" stroke="{stroke}" stroke-width="1.5"/>'


def frame(x, y, w, h, lo, hi, ticks=(), label=None):
    """Axes for a small plot; returns body and a function value -> y position."""
    def Y(v):
        return y + h - (v - lo) / (hi - lo) * h
    out = [rect(x, y, w, h, "white", SAGE2), line(x, y, x, y + h, INK, 1.2), line(x, y + h, x + w, y + h, INK, 1.2)]
    for t in ticks:
        out += [line(x - 4, Y(t), x, Y(t), INK, 1), text(x - 7, Y(t) + 4, str(t), 12, anchor="end", fill=GREY)]
    if label:
        out.append(f'<text x="{x - 40}" y="{y + h / 2}" font-size="12" fill="{GREY}" text-anchor="middle" '
                   f'transform="rotate(-90 {x - 40} {y + h / 2})">{label}</text>')
    return out, Y


def quartiles(v):
    """Quantiles of type 7, as R's quantile() and geom_boxplot() use."""
    s = sorted(v)

    def q(p):
        h = (len(s) - 1) * p
        lo = int(h)
        return s[lo] + (h - lo) * (s[min(lo + 1, len(s) - 1)] - s[lo])
    return q(0), q(0.25), q(0.5), q(0.75), q(1)


def boxplot(cx, Y, v, w=34, colour=INK, fill="white"):
    mn, q1, med, q3, mx = quartiles(v)
    iqr = q3 - q1
    lo = min(x for x in v if x >= q1 - 1.5 * iqr)
    hi = max(x for x in v if x <= q3 + 1.5 * iqr)
    out = [line(cx, Y(hi), cx, Y(q3), colour, 1.4), line(cx, Y(q1), cx, Y(lo), colour, 1.4),
           rect(cx - w / 2, Y(q3), w, Y(q1) - Y(q3), fill, colour, ' stroke-width="1.4"'),
           line(cx - w / 2, Y(med), cx + w / 2, Y(med), colour, 2.6)]
    out += [dot(cx, Y(x), 2.2, "none", colour, 1, 1) for x in v if x < lo or x > hi]
    return out


def read_nuclei():
    with open(DATA, newline="") as f:
        return list(csv.DictReader(f))


# 1. data + mapping + geom = plot ----------------------------------------------------------
def grammar_figure():
    rows = [("C1", "control", 5.6), ("C2", "control", 6.1), ("C3", "control", 5.4),
            ("C4", "MMS", 2.7), ("C5", "MMS", 3.2), ("C6", "MMS", 2.9)]
    b = [text(20, 28, "data + mapping + geom = plot", 17, "600", LEAF)]
    b.append(text(20, 60, "data", 14, "600"))
    b += table(20, 70, ["culture", "treatment", "od600"], [[c, t, str(v)] for c, t, v in rows],
               cw=[56, 76, 52], fills=[GROUP[0]] * 3 + [GROUP[1]] * 3)
    b.append(text(20, 244, "one row = one culture", 12.5, fill=GREY, style="italic"))
    b.append(text(212, 160, "+", 26, "600", LEAF2, "middle"))

    def mapping(x, y):
        out = [box(x, y, 168, 70, SAGE), text(x + 10, y + 18, "mapping", 13, "600")]
        out += [code(x + 10, y + 40, "x = treatment"), code(x + 10, y + 58, "y = od600")]
        return out

    def geom(x, y, name, kind):
        out = [box(x, y, 130, 70, SAGE), text(x + 10, y + 18, "geom", 13, "600"), code(x + 10, y + 58, name)]
        if kind == "point":
            out += [dot(x + 96, y + 14, 3.5), dot(x + 106, y + 24, 3.5), dot(x + 114, y + 12, 3.5)]
        else:
            out += [line(x + 104, y + 6, x + 104, y + 34, INK, 1.2), rect(x + 94, y + 12, 20, 14, "white", INK),
                    line(x + 94, y + 19, x + 114, y + 19, INK, 2)]
        return out

    def plot(x, y, kind):
        out, Y = frame(x + 34, y, 130, 92, 2, 7, ticks=(2, 4, 6))
        xs = {"control": x + 34 + 38, "MMS": x + 34 + 94}
        out += [text(xs["control"], y + 108, "control", 12, anchor="middle", fill=GREY),
                text(xs["MMS"], y + 108, "MMS", 12, anchor="middle", fill=GREY)]
        if kind == "point":
            jit = {"C1": -6, "C2": 0, "C3": 6, "C4": -6, "C5": 0, "C6": 6}
            out += [dot(xs[t] + jit[c], Y(v), 4) for c, t, v in rows]
        else:
            for t in xs:
                out += boxplot(xs[t], Y, [v for _, tt, v in rows if tt == t])
        return out

    for k, (name, kind, note) in enumerate([("geom_point()", "point", "6 rows → 6 points: one mark per row"),
                                            ("geom_boxplot()", "box", "6 rows → 2 boxes: one mark per group")]):
        y = 60 + k * 150
        b += mapping(232, y + 12) + [text(418, y + 54, "+", 26, "600", LEAF2, "middle")]
        b += geom(438, y + 12, name, kind) + [text(588, y + 54, "=", 26, "600", LEAF2, "middle")]
        b += plot(598, y - 4, kind)
        b.append(text(232, y + 104, note, 13, "600", MARI))
    b.append(text(232, 360, "Other channels a column can be mapped to:", 13, fill=GREY))
    cx = 232
    for ch in ["colour", "shape", "size", "alpha", "group", "facet"]:
        w = 7.4 * len(ch) + 16
        b += [f'<rect x="{cx}" y="{370}" width="{w}" height="20" rx="4" fill="{SAGE2}"/>', code(cx + w / 2, 384, ch, 12, INK, "middle")]
        cx += w + 8
    return svg(780, 404, b, "A table of six cultures, plus a mapping of treatment to x and od600 to y, plus a geom, gives a plot: geom_point draws six points, one per row, and geom_boxplot draws two boxes, one per group")


# 2. Choose the plot from the question ----------------------------------------------------
def choose_figure():
    b = [text(20, 28, "The question and one row choose the plot", 17, "600", LEAF)]
    steps = ["the question", "what one row holds", "the plot", "what one mark is"]
    x = 20
    for i, s in enumerate(steps):
        w = 7.2 * len(s) + 40
        b += [f'<circle cx="{x + 10}" cy="52" r="10" fill="{LEAF}"/>', text(x + 10, 56, str(i + 1), 12, "600", "white", "middle"),
              text(x + 26, 57, s, 14, "600")]
        x += w + 18
        if i < 3:
            b += arrow(x - 26, 52, x - 6, 52)
    cards = [
        ("How is one value spread?", "one number", "histogram, strip chart", "hist", "a bar = rows in a bin"),
        ("Do groups differ?", "a group and a number", "points over a box plot", "groups", "a point = one row"),
        ("Are two values related?", "two numbers", "scatter plot (+ trend line)", "scatter", "a point = one row"),
        ("How does it change over time?", "a subject, a time, a number", "one line per subject", "lines", "a line = one subject"),
        ("How many in each category?", "a category", "bars from zero", "bars", "a bar = a count"),
        ("A value over two categories?", "two categories and a number", "heatmap", "heat", "a tile = one value"),
    ]
    cw, ch = 248, 150
    for i, (q, row, plot, icon, mark) in enumerate(cards):
        x0, y0 = 20 + (i % 3) * (cw + 12), 78 + (i // 3) * (ch + 12)
        b.append(box(x0, y0, cw, ch, "white", SAGE2))
        b.append(text(x0 + 12, y0 + 22, q, 14, "600", LEAF))
        b.append(text(x0 + 12, y0 + 44, "row: " + row, 12.5, fill=GREY))
        b.append(text(x0 + 12, y0 + 120, plot, 13, "600"))
        b.append(text(x0 + 12, y0 + 139, mark, 12.5, fill=MARI, style="italic"))
        ix, iy, iw, ih = x0 + 14, y0 + 54, 84, 44     # icon area
        b += [line(ix, iy, ix, iy + ih, INK, 1), line(ix, iy + ih, ix + iw, iy + ih, INK, 1)]
        if icon == "hist":
            for k, hgt in enumerate([8, 18, 32, 40, 26, 14, 6]):
                b.append(rect(ix + 4 + k * 11, iy + ih - hgt, 10, hgt, "#a8cdb0", "white"))
        elif icon == "groups":
            for k, (c, ys) in enumerate([(GROUP[0], [26, 20, 14, 8]), (GROUP[1], [40, 34, 28, 22])]):
                gx = ix + 22 + k * 40
                b.append(rect(gx - 10, iy + ih - ys[1], 20, ys[1] - ys[2], c, INK, ' stroke-width="1"'))
                b += [dot(gx + (j % 2) * 6 - 3, iy + ih - v, 2.4) for j, v in enumerate(ys)]
        elif icon == "scatter":
            pts = [(8, 8), (18, 12), (26, 15), (36, 20), (46, 22), (56, 28), (66, 30), (74, 36)]
            b += [dot(ix + px, iy + ih - py, 2.4) for px, py in pts]
            b.append(line(ix + 4, iy + ih - 6, ix + 80, iy + ih - 37, MARI, 1.6))
        elif icon == "lines":
            for c, ys in [(LEAF2, [6, 14, 26, 38]), (MARI, [8, 12, 18, 24]), (BLUE, [5, 10, 20, 30])]:
                pts = " ".join(f"{ix + 8 + k * 22},{iy + ih - v}" for k, v in enumerate(ys))
                b.append(f'<polyline points="{pts}" fill="none" stroke="{c}" stroke-width="1.6"/>')
        elif icon == "bars":
            for k, hgt in enumerate([36, 20, 28]):
                b.append(rect(ix + 10 + k * 24, iy + ih - hgt, 16, hgt, "#bcc6e6", "white"))
        else:
            shades = ["#eef3ec", "#a8cdb0", "#2f6b48", "#cfe3d3", "#5d9471", "#a8cdb0", "#2f6b48", "#eef3ec", "#5d9471"]
            for k, s in enumerate(shades):
                b.append(rect(ix + 14 + (k % 3) * 18, iy + 2 + (k // 3) * 13, 18, 13, s, "white"))
    return svg(800, 78 + 2 * (ch + 12) + 4, b, "Six questions, each with what one row holds, the plot that answers it and what one mark represents: histogram, points over a box plot, scatter plot, one line per subject, bars for counts and a heatmap")


# 3. Facets: split, apply, combine for plots -----------------------------------------------
def facets_figure():
    seed = [("Col-0", "mock", 108.0), ("Col-0", "mock", 84.0), ("Col-0", "mock", 107.6), ("Col-0", "mock", 96.6),
            ("Col-0", "zeocin", 295.7), ("Col-0", "zeocin", 243.7), ("Col-0", "zeocin", 230.1), ("Col-0", "zeocin", 263.6),
            ("atm", "mock", 120.1), ("atm", "mock", 103.0), ("atm", "mock", 101.3), ("atm", "mock", 92.1),
            ("atm", "zeocin", 127.0), ("atm", "zeocin", 91.6), ("atm", "zeocin", 130.3), ("atm", "zeocin", 111.5)]
    gi = {"Col-0": 0, "atm": 1}
    b = [text(20, 28, "facet_wrap(~ genotype): split, apply the same plot, combine", 17, "600", LEAF)]
    b.append(text(20, 56, "16 seedling means", 13, "600"))
    hdr = ["genotype", "treatment", "γH2AX"]
    b += table(20, 64, hdr, [[g, t, f"{v:.0f}"] for g, t, v in seed], cw=[66, 72, 52], rh=18,
               fills=[GROUP[gi[g]] for g, _, _ in seed])
    b += arrow(218, 222, 262, 222, "split", ly=214)
    for k, g in enumerate(["Col-0", "atm"]):
        part = [(t, v) for gg, t, v in seed if gg == g]
        y0 = 64 + k * 184
        b.append(text(272, y0 - 6, g, 13, "600"))
        b += table(272, y0, ["treatment", "γH2AX"], [[t, f"{v:.0f}"] for t, v in part], cw=[72, 52], rh=18,
                   fills=[GROUP[gi[g]]] * 8)
    b += arrow(408, 222, 470, 222, "same plot", ly=214)
    b.append(text(439, 240, "for each", 12, fill=GREY, anchor="middle"))
    # two panels with a shared y axis
    px, py, pw, ph = 530, 84, 120, 260
    lo, hi = 50, 320
    for k, g in enumerate(["Col-0", "atm"]):
        x0 = px + k * (pw + 10)
        body, Y = frame(x0, py, pw, ph, lo, hi, ticks=(100, 200, 300) if k == 0 else (),
                        label="γH2AX (a.u.)" if k == 0 else None)
        b += body
        b.append(rect(x0, py - 22, pw, 22, SAGE2))
        b.append(text(x0 + pw / 2, py - 6, g, 13, "600", anchor="middle"))
        for j, t in enumerate(["mock", "zeocin"]):
            cx = x0 + 32 + j * 56
            vals = [v for gg, tt, v in seed if gg == g and tt == t]
            b += [dot(cx + (m - 1.5) * 5, Y(v), 3.8, BLUE if t == "mock" else ORANGE) for m, v in enumerate(vals)]
            b.append(text(cx, py + ph + 16, t, 12, anchor="middle", fill=GREY))
    b.append(text(px - 30, py + ph + 44, "one shared y axis: heights compare", 12.5, fill=GREY, style="italic"))
    b.append(text(px - 30, py + ph + 62, "across panels", 12.5, fill=GREY, style="italic"))
    return svg(800, 424, b, "Sixteen seedling means split by genotype into two tables of eight; the same plot is drawn for each, and the panels are combined side by side with one shared y axis")


# 4. A summary hides the replicates; layers bring them back -------------------------------
def summary_figure(nuclei):
    atm = [r for r in nuclei if r["genotype"] == "atm"]
    vals = {t: [float(r["gh2ax_au"]) for r in atm if r["treatment"] == t] for t in ("mock", "zeocin")}
    seeds = {}
    for r in atm:
        seeds.setdefault((r["treatment"], r["seedling"]), []).append(float(r["gh2ax_au"]))
    smeans = {t: [statistics.mean(v) for (tt, _), v in sorted(seeds.items()) if tt == t] for t in ("mock", "zeocin")}

    def se(v):
        return statistics.stdev(v) / len(v) ** 0.5
    b = [text(20, 28, "The same 200 atm nuclei, drawn two ways", 17, "600", LEAF)]
    lo, hi, py, ph = 0, 240, 84, 250
    ticks = (0, 50, 100, 150, 200)
    # panel A: bars of the mean, SE from nuclei
    b.append(text(80, 60, "A · mean bar, SE from nuclei", 14, "600"))
    body, Y = frame(80, py, 190, ph, lo, hi, ticks, "γH2AX (a.u.)")
    b += body
    for j, t in enumerate(["mock", "zeocin"]):
        cx = 80 + 52 + j * 86
        m, s = statistics.mean(vals[t]), se(vals[t])
        b.append(rect(cx - 26, Y(m), 52, Y(0) - Y(m), "#c9cfcb"))
        b += [line(cx, Y(m + s), cx, Y(m - s), INK, 1.6), line(cx - 9, Y(m + s), cx + 9, Y(m + s), INK, 1.6),
              line(cx - 9, Y(m - s), cx + 9, Y(m - s), INK, 1.6)]
        b.append(text(cx, Y(m) - 12, f"{m:.0f} ± {s:.1f}", 12, "600", anchor="middle"))
        b.append(text(cx, py + ph + 16, t, 12, anchor="middle", fill=GREY))
    b.append(text(80, py + ph + 40, "2 marks · SE as if n = 100", 13, "600", MARI))
    # panel B: every nucleus, seedling means, mean ± SE of the seedlings
    b.append(text(320, 60, "B · every level shown", 14, "600"))
    body, Y = frame(320, py, 210, ph, lo, hi, ticks)
    b += body
    rng = random.Random(5)
    for j, t in enumerate(["mock", "zeocin"]):
        cx = 320 + 58 + j * 94
        col = BLUE if t == "mock" else ORANGE
        b += [dot(cx + rng.uniform(-24, 24), Y(v), 2.2, col, opacity=0.35) for v in vals[t]]
        b += [dot(cx + (k - 1.5) * 9, Y(v), 4.6, "white", col, 1, 1.8) for k, v in enumerate(smeans[t])]
        m, s = statistics.mean(smeans[t]), se(smeans[t])
        ex = cx + 34
        b += [line(ex, Y(m + s), ex, Y(m - s), INK, 1.8), line(ex - 6, Y(m + s), ex + 6, Y(m + s), INK, 1.8),
              line(ex - 6, Y(m - s), ex + 6, Y(m - s), INK, 1.8),
              f'<path d="M{ex},{Y(m) - 6:.1f} l6,6 l-6,6 l-6,-6 z" fill="{INK}"/>']
        b.append(text(cx, py + ph + 16, t, 12, anchor="middle", fill=GREY))
    b.append(text(320, py + ph + 40, "200 + 8 + 2 marks · SE from n = 4", 13, "600", LEAF))
    # the layers of panel B, exploded
    lx, ly = 566, 80
    b.append(text(lx, 60, "B is three layers", 14, "600"))
    layers = [("geom_jitter(nuclei)", "200 atm rows · faint points"),
              ("geom_point(seedling_means)", "8 atm rows · open circles"),
              ("geom_errorbar(honest)", "2 atm rows · diamond ± SE")]
    for k, (g, rows) in enumerate(layers):
        y0 = ly + k * 72
        b.append(f'<path d="M{lx + 14},{y0} h214 l-14,50 h-214 z" fill="{SAGE if k != 1 else GROUP[0]}" '
                 f'stroke="{LEAF2}" stroke-width="1.2"/>')
        b.append(code(lx + 20, y0 + 20, g, 11.5))
        b.append(text(lx + 14, y0 + 40, rows, 12.5, fill=INK))
        if k < 2:
            b.append(text(lx + 114, y0 + 66, "+", 18, "600", LEAF2, "middle"))
    b.append(text(lx, ly + 3 * 72 + 8, "Each layer brings its own table:", 12.5, fill=GREY, style="italic"))
    b.append(text(lx, ly + 3 * 72 + 26, "nuclei, seedling means, group means.", 12.5, fill=GREY, style="italic"))
    return svg(800, py + ph + 56, b, "The atm nuclei drawn as two mean bars with tiny error bars computed from 100 nuclei, and as every nucleus with the 8 seedling means and the mean plus or minus SE of the seedlings; the second panel is three layers with 200, 8 and 2 rows")


# 5. Scale limits filter, coordinates zoom ------------------------------------------------
def zoom_figure(nuclei):
    v = [float(r["gh2ax_au"]) for r in nuclei if r["genotype"] == "Col-0" and r["treatment"] == "zeocin"]
    kept = [x for x in v if 50 <= x <= 250]
    b = [text(20, 28, "Scale limits remove rows; coordinates only zoom", 17, "600", LEAF)]
    b.append(text(20, 50, "Col-0 on zeocin, 100 nuclei; the reviewer wants to see 50–250 a.u.", 13, fill=GREY))
    rows = [("scale_y_continuous(limits = c(50, 250))", "filter, then compute", True),
            ("coord_cartesian(ylim = c(50, 250))", "compute, then look through a window", False)]
    lo, hi, ph = 100, 500, 150
    rng = random.Random(3)
    jit = [rng.uniform(-16, 16) for _ in v]
    for k, (call, idea, drop) in enumerate(rows):
        y0 = 92 + k * 222
        b.append(code(20, y0 - 12, call, 13, LEAF))
        b.append(text(20 + 7.8 * len(call) + 16, y0 - 12, idea, 13, "600", MARI if drop else LEAF2))
        # stage 1: the data
        body, Y = frame(70, y0, 110, ph, lo, hi, ticks=(100, 250, 400))
        b += body
        for x, j in zip(v, jit):
            out = drop and not (50 <= x <= 250)
            b.append(dot(125 + j, Y(x), 2.4, "#bbbbbb" if out else ORANGE, opacity=0.5 if out else 0.7))
        b.append(line(70, Y(250), 180, Y(250), MARI, 1.2, "4 3"))
        b.append(text(125, y0 + ph + 18, "49 rows removed" if drop else "all 100 rows kept", 12.5, "600",
                      MARI if drop else LEAF2, "middle"))
        b += arrow(196, y0 + ph / 2, 246, y0 + ph / 2, "box", ly=y0 + ph / 2 - 8)
        # stage 2: the box computed
        body, Y = frame(270, y0, 110, ph, lo, hi, ticks=(100, 250, 400))
        b += body
        data = kept if drop else v
        b += boxplot(325, Y, data, 40, INK, "#fbe3c4")
        med = quartiles(data)[2]
        b.append(text(390, Y(med) + 4, f"median {med:.0f}", 12.5, "600"))
        b += arrow(470, y0 + ph / 2, 520, y0 + ph / 2, "draw", ly=y0 + ph / 2 - 8)
        # stage 3: what the reader sees, axis 50-250
        wlo, whi = 50, 250
        body, Yw = frame(560, y0, 110, ph, wlo, whi, ticks=(50, 150, 250))
        b += body
        b.append(f'<clipPath id="win{k}"><rect x="560" y="{y0}" width="110" height="{ph}"/></clipPath>')
        b.append(f'<g clip-path="url(#win{k})">' + "".join(boxplot(615, Yw, data, 40, INK, "#fbe3c4")) + "</g>")
        b.append(text(615, y0 + ph + 18, "a different box" if drop else "the same box, cut by the frame", 12.5,
                      "600", MARI if drop else LEAF2, "middle"))
    return svg(800, 92 + 2 * 222 - 20, b, "The 100 Col-0 zeocin nuclei and an axis of 50 to 250: scale limits remove 49 nuclei before the box is computed and its median falls from 247 to 205; coord_cartesian computes the box from all 100 nuclei and only crops the view")


def main(out):
    out.mkdir(parents=True, exist_ok=True)
    nuclei = read_nuclei()
    (out / "grammar.svg").write_text(grammar_figure())
    (out / "choose-plot.svg").write_text(choose_figure())
    (out / "facets.svg").write_text(facets_figure())
    (out / "summary-layers.svg").write_text(summary_figure(nuclei))
    (out / "zoom.svg").write_text(zoom_figure(nuclei))
    print("written to", out)


if __name__ == "__main__":
    main(Path(sys.argv[1]))
