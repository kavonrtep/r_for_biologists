"""Shared drawing helpers for the Mental models figures (Herbarium colours).

Each module's script (mental_models_NN.py) imports these and writes its SVG files:
    python3 scripts/figures/mental_models_NN.py website/lessons/NN-topic/figures
Primitives: svg() wraps a figure; text(), rect(), line(), arrow() draw; table() draws a small
table with values; grid() and glyph() draw cheatsheet-style grids coloured by column (see
cell_fill() for the cell codes); chip() draws a column name as a labelled chip.
"""
from pathlib import Path
import sys

LEAF, LEAF2, SAGE, SAGE2, MARI, INK = "#1e4d33", "#2f6b48", "#eef3ec", "#dfe8dc", "#d9822b", "#1d2420"
GROUP = ["#cfe3d3", "#f6dcc0", "#d9dcef"]   # light fills for three groups
FONT = 'font-family="Source Sans 3, Source Sans Pro, Helvetica, Arial, sans-serif"'


def svg(w, h, body, title):
    return (f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {w} {h}" width="{w}" height="{h}" '
            f'role="img" aria-label="{title}" {FONT}>\n<title>{title}</title>\n'
            f'<defs><marker id="arr" viewBox="0 0 10 10" refX="9" refY="5" markerWidth="7" markerHeight="7" '
            f'orient="auto-start-reverse"><path d="M0,0 L10,5 L0,10 z" fill="{LEAF2}"/></marker></defs>\n'
            + "\n".join(body) + "\n</svg>\n")


def text(x, y, s, size=14, weight="normal", fill=INK, anchor="start", style=""):
    s = s.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;")
    st = f' font-style="{style}"' if style else ""
    return f'<text x="{x}" y="{y}" font-size="{size}" font-weight="{weight}" fill="{fill}" text-anchor="{anchor}"{st}>{s}</text>'


def table(x, y, header, rows, cw=52, rh=22, fills=None):
    """A small table; fills gives one fill colour per row (or None)."""
    out = []
    widths = cw if isinstance(cw, list) else [cw] * len(header)
    cx = x
    for j, h in enumerate(header):
        out.append(f'<rect x="{cx}" y="{y}" width="{widths[j]}" height="{rh}" fill="{LEAF}" stroke="white"/>')
        out.append(text(cx + widths[j] / 2, y + 15, h, 13, "600", "white", "middle"))
        cx += widths[j]
    for i, row in enumerate(rows):
        cx = x
        fill = (fills[i] if fills else None) or (SAGE if i % 2 == 0 else "white")
        for j, v in enumerate(row):
            out.append(f'<rect x="{cx}" y="{y + rh * (i + 1)}" width="{widths[j]}" height="{rh}" fill="{fill}" stroke="{SAGE2}"/>')
            out.append(text(cx + widths[j] / 2, y + rh * (i + 1) + 15, v, 13, anchor="middle"))
            cx += widths[j]
    return out


def arrow(x1, y1, x2, y2, label=None, lx=None, ly=None, colour=LEAF2):
    out = [f'<line x1="{x1}" y1="{y1}" x2="{x2}" y2="{y2}" stroke="{colour}" stroke-width="2" marker-end="url(#arr)"/>']
    if label:
        out.append(text(lx if lx is not None else (x1 + x2) / 2, ly if ly is not None else (y1 + y2) / 2 - 6,
                        label, 13, "600", LEAF, "middle"))
    return out


# Cheatsheet-style glyphs: a table is a grid of cells coloured by column.
COL = {"a": ("#2f6b48", "#a8cdb0"), "b": ("#4a5f9e", "#bcc6e6"), "c": ("#9a5a1c", "#f0caa3"),
       "d": ("#7a4f8c", "#d8c3e0"), "k": ("#55605a", "#d5dad6"), "n": ("#b8661a", "#f6ad62")}
CW, RH = 22, 16


def cell_fill(spec):
    """'a' light column colour, 'a:3' with a label, 'g0' group colour, '-' dropped row, 'NA' missing."""
    key, _, label = spec.partition(":")
    if key == "-":
        return "#f4f4f4", "", "#e4e4e4"
    if key == "NA":
        return "white", "NA", SAGE2
    if key.startswith("g"):
        return GROUP[int(key[1])], label, "white"
    return COL[key][1], label, "white"


def widths(header):
    """A header with a label longer than one letter gets a wider column."""
    return [CW if len(h.partition(":")[2]) <= 1 else 7 * len(h.partition(":")[2]) + 10 for h in header]


def grid(x, y, header, rows):
    """header: column keys (drawn dark); rows: lists of cell specs. Returns body and the grid height."""
    out, ws = [], widths(header)
    xs = [x + sum(ws[:j]) for j in range(len(ws))]
    for j, h in enumerate(header):
        key, _, label = h.partition(":")
        out.append(f'<rect x="{xs[j]}" y="{y}" width="{ws[j]}" height="{RH}" fill="{COL[key][0]}" stroke="white"/>')
        if label:
            out.append(text(xs[j] + ws[j] / 2, y + 12, label, 10, "600", "white", "middle"))
    for i, row in enumerate(rows):
        for j, spec in enumerate(row):
            fill, label, stroke = cell_fill(spec)
            yy = y + RH * (i + 1)
            out.append(f'<rect x="{xs[j]}" y="{yy}" width="{ws[j]}" height="{RH}" fill="{fill}" stroke="{stroke}"/>')
            if label:
                out.append(text(xs[j] + ws[j] / 2, yy + 12, label, 10, "600" if label != "NA" else "normal",
                                INK if label != "NA" else "#888", "middle"))
    return out, RH * (len(rows) + 1)


def glyph(x, y, verb, left, right, caption, gap=110):
    """Input grid, the verb on an arrow, output grid, and the shape rule underneath."""
    lb, lh = grid(x, y + 22, *left)
    lw = sum(widths(left[0]))
    rb, rh = grid(x + lw + gap, y + 22, *right)
    mid = y + 22 + min(lh, rh) / 2
    out = [text(x, y + 12, verb, 14, "600", LEAF)] + lb + rb
    out += arrow(x + lw + 12, mid, x + lw + gap - 12, mid)
    out.append(text(x, y + 22 + max(lh, rh) + 18, caption, 12.5, fill="#555", style="italic"))
    return out, 22 + max(lh, rh) + 26


def rows_of(keys, n):
    return [list(keys) for _ in range(n)]



GREY = "#555"


def rect(x, y, w, h, fill, stroke=None, extra=""):
    s = f' stroke="{stroke}"' if stroke else ""
    return f'<rect x="{x}" y="{y}" width="{w}" height="{h}" fill="{fill}"{s}{extra}/>'


def line(x1, y1, x2, y2, colour=INK, width=1.5, dash=""):
    d = f' stroke-dasharray="{dash}"' if dash else ""
    return f'<line x1="{x1}" y1="{y1}" x2="{x2}" y2="{y2}" stroke="{colour}" stroke-width="{width}"{d}/>'


MONO = 'font-family="Source Code Pro, DejaVu Sans Mono, Menlo, Consolas, monospace"'


def chip(x, y, name, kind):
    """A column name: kept, new (highlighted), gone (struck through) or a summary of kept columns."""
    w = 6.6 * len(name) + 12
    fill, stroke, colour = {"keep": (SAGE2, SAGE2, INK), "new": ("#fbd9b0", MARI, INK),
                            "gone": ("white", "#cccccc", "#aaaaaa"), "many": ("white", SAGE2, "#555")}[kind]
    out = [f'<rect x="{x}" y="{y}" width="{w}" height="18" rx="4" fill="{fill}" stroke="{stroke}"/>',
           f'<text x="{x + w / 2}" y="{y + 13}" font-size="11.5" fill="{colour}" text-anchor="middle" {MONO}>{name}</text>']
    if kind == "gone":
        out.append(f'<line x1="{x + 4}" y1="{y + 9}" x2="{x + w - 4}" y2="{y + 9}" stroke="#aaaaaa" stroke-width="1.2"/>')
    return out, w


