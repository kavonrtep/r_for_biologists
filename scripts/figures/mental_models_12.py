"""Draw the module 12 mental-model figures as SVG (Herbarium colours).

Run: python3 scripts/figures/mental_models_12.py website/lessons/12-shiny/figures
Everything shown comes from the module's own app and data (website/lessons/12-shiny/data),
checked with the course's Rscript in a scratch copy:
- ui-server: the ids of the assignment's explorer (starters/cell-explorer/app.R and its tasks).
- reactive-graph: the Concepts guide's explorer server, with a cat() in every reactive and
  output, run with testServer(): moving max_mito from 20 to 5 reran selected(), summary_table(),
  umap, kept and summary once each; selected() ran once although three readers asked for it;
  the download's content ran only when output$download was read. The timeline is the Concepts
  guide's delta_ct example: 5.5, cached 5.5, 3.5 after ct_target(22), cached 3.5 after plate_note().
- one-selection: the case study's flawed_server (after the cells were aligned) at max_mito = 5:
  the slider reran map_data() and umap only; map 1,871 cells, table and download 1,980.
  The repaired server: selected() 1,871 rows, and the table and the download sum to 1,871.
- thin-app: the starter's folder; the Concepts guide's hand-worked test (3 cells: log1p(20) =
  3.045, 66.7%, mean 2.030) and the assignment's server test (1,871 cells, 216 endodermis, 81.9%).
"""
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).parent))
from svgkit import (svg, text, arrow, rect, line, GREY, LEAF, LEAF2, SAGE, SAGE2,  # noqa: E402
                    MARI, INK, GROUP, MONO)

RAN = "#fbd9b0"     # a node that reran
CHANGED = MARI


def esc(s):
    return s.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;")


def code(x, y, s, size=12.5, fill=INK, anchor="start", weight="normal"):
    return (f'<text x="{x}" y="{y}" font-size="{size}" fill="{fill}" text-anchor="{anchor}" '
            f'font-weight="{weight}" xml:space="preserve" {MONO}>{esc(s)}</text>')


def code_parts(x, y, parts, size=12.5):
    """Monospace text in pieces: parts are (string, colour, weight)."""
    spans = "".join(f'<tspan fill="{c}" font-weight="{w}">{esc(s)}</tspan>' for s, c, w in parts)
    return f'<text x="{x}" y="{y}" font-size="{size}" xml:space="preserve" {MONO}>{spans}</text>'


def box(x, y, w, h, fill=SAGE, stroke=SAGE2, r=8, extra=""):
    return f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="{r}" fill="{fill}" stroke="{stroke}"{extra}/>'


def node(x, y, w, label, kind, h=30, note=None):
    """A node of a reactive graph, centred vertically on y. kind: input, changed, ran, wait, still."""
    fill, stroke, extra = {"input": (SAGE, SAGE2, ""), "changed": (RAN, CHANGED, ' stroke-width="2"'),
                           "ran": (RAN, CHANGED, ' stroke-width="1.5"'),
                           "wait": ("white", LEAF2, ' stroke-width="1.5" stroke-dasharray="5 3"'),
                           "still": ("#f2f2f2", "#bbbbbb", "")}[kind]
    out = [box(x, y - h / 2, w, h, fill, stroke, 6, extra),
           code(x + w / 2, y + 4.5, label, 12.5, "#888" if kind == "still" else INK, "middle", "600")]
    if note:
        out.append(text(x + w + 8, y + 4.5, note, 12, fill=GREY, style="italic"))
    return out


def edge(x1, y1, x2, y2, colour=LEAF2, dash=""):
    """A curved arrow from the right edge of one node to the left edge of another."""
    mx = (x1 + x2) / 2
    d = f' stroke-dasharray="{dash}"' if dash else ""
    return [f'<path d="M{x1},{y1} C{mx},{y1} {mx},{y2} {x2 - 2},{y2}" fill="none" stroke="{colour}" '
            f'stroke-width="1.8"{d} marker-end="url(#arr)"/>']


# 1. The UI declares, the server fills ----------------------------------------------------
def ui_server_figure():
    b = [text(20, 28, "The UI declares places; the server fills them, by id", 17, "600", LEAF),
         text(20, 50, "The explorer of the assignment: seven ids join the two halves of app.R", 13, fill=GREY)]
    top, rh = 66, 30
    ui_rows = [("selectizeInput(", "gene", ", …)"), ("checkboxGroupInput(", "lineages", ", …)"),
               ("sliderInput(", "max_mito", ", …)"), ("plotOutput(", "umap", ")"),
               ("textOutput(", "kept", ")"), ("tableOutput(", "summary", ")"),
               ("downloadButton(", "download", ", …)")]
    sv_rows = [("input$", "gene", ""), ("input$", "lineages", ""), ("input$", "max_mito", ""),
               ("output$", "umap", " <- renderPlot(…)"), ("output$", "kept", " <- renderText(…)"),
               ("output$", "summary", " <- renderTable(…)"), ("output$", "download", " <- downloadHandler(…)")]
    h = 44 + 7 * rh + 14
    for x, title, note in [(20, "ui", "built once: a web page with empty places"),
                           (450, "server", "runs for each user, piece by piece")]:
        b.append(box(x, top, 330, h, SAGE, LEAF2, 10))
        b.append(code(x + 14, top + 24, title, 15, LEAF, weight="600"))
        b.append(text(x + 14 + 9.2 * len(title) + 10, top + 24, note, 12.5, fill=GREY, style="italic"))
    for i in range(7):
        y = top + 54 + i * rh + (8 if i >= 3 else 0)
        pre, ident, post = ui_rows[i]
        b.append(code_parts(34, y, [(pre, INK, "normal"), ('"' + ident + '"', MARI, "600"), (post, INK, "normal")]))
        pre, ident, post = sv_rows[i]
        b.append(code_parts(464, y, [(pre, INK, "normal"), (ident, MARI, "600"), (post, INK, "normal")]))
        if i < 3:
            b += arrow(356, y - 4, 444, y - 4)
        else:
            b += arrow(444, y - 4, 356, y - 4)
    b.append(text(400, top + 36, "values", 12, "600", LEAF, "middle"))
    b.append(text(400, top + 54 + 3 * rh - 6, "results", 12, "600", LEAF, "middle"))
    b.append(line(34, top + 54 + 2 * rh + 15, 336, top + 54 + 2 * rh + 15, SAGE2, 1.2, "4 3"))
    b.append(line(464, top + 54 + 2 * rh + 15, 766, top + 54 + 2 * rh + 15, SAGE2, 1.2, "4 3"))
    # the mismatch
    y = top + h + 16
    b.append(box(20, y, 760, 60, "white", MARI, 8, ' stroke-width="1.4"'))
    b.append(text(34, y + 23, "A case mismatch:", 13, "600", MARI))
    b.append(code_parts(150, y + 23, [('plotOutput("', INK, "normal"), ("umap", MARI, "600"), ('")', INK, "normal")]))
    b.append(text(310, y + 23, "and", 13))
    b.append(code_parts(344, y + 23, [("output$", INK, "normal"), ("UMAP", MARI, "600"),
                                      (" <- renderPlot(…)", INK, "normal")]))
    b.append(text(34, y + 46, "An empty space where the map should be, and no error. Ids are case-sensitive, "
                  "and testServer() sees only the server's.", 12.5, fill=INK))
    return svg(800, y + 72, b, "The UI of the cell explorer lists three inputs and four outputs by id; the server reads input$gene, input$lineages and input$max_mito and fills output$umap, output$kept, output$summary and output$download with render functions; an output called umap in the UI and UMAP in the server leaves an empty space and no error")


# 2. The reactive graph decides what reruns ----------------------------------------------
def reactive_graph_figure():
    b = [text(20, 28, "The reactive graph decides what reruns", 17, "600", LEAF),
         text(20, 50, "The explorer's server, run with testServer(); the user moves the slider from 20 to 5",
              13, fill=GREY)]
    ix, iw = 20, 136
    sx, sw = 236, 108
    tx, tw = 420, 148
    ox, ow = 618, 150
    yi = {"gene": 100, "lineages": 150, "max_mito": 200}
    ys, yt = 150, 236
    yo = {"umap": 92, "kept": 150, "summary": 222, "download": 270}
    for k, y in yi.items():
        b += edge(ix + iw, y, sx, ys, MARI if k == "max_mito" else LEAF2)
    for k in ("umap", "kept"):
        b += edge(sx + sw, ys, ox, yo[k], MARI)
    b += edge(sx + sw, ys, tx, yt, MARI)
    b += edge(tx + tw, yt, ox, yo["summary"], MARI)
    b += edge(tx + tw, yt, ox, yo["download"], LEAF2, "5 3")
    for k, y in yi.items():
        b += node(ix, y, iw, "input$" + k, "changed" if k == "max_mito" else "input")
    b.append(text(ix + iw / 2, yi["max_mito"] + 32, "changed: 20 → 5", 12.5, "600", MARI, "middle"))
    b += node(sx, ys, sw, "selected()", "ran")
    b.append(text(sx + sw / 2, ys - 24, "the selection", 12, fill=GREY, anchor="middle", style="italic"))
    b += node(tx, yt, tw, "summary_table()", "ran")
    for k in ("umap", "kept", "summary"):
        b += node(ox, yo[k], ow, "output$" + k, "ran")
    b += node(ox, yo["download"], ow, "output$download", "wait")
    b.append(text(ox, yo["download"] + 30, "waits: runs when clicked", 12, fill=GREY, style="italic"))
    # the cache
    b.append(text(sx + sw / 2 - 4, ys + 34, "read by three,", 12.5, "600", LEAF, "middle"))
    b.append(text(sx + sw / 2 - 4, ys + 51, "ran once", 12.5, "600", LEAF, "middle"))
    # legend
    ly = 326
    leg = [(RAN, MARI, "", "reran once"), (SAGE, SAGE2, "", "did not change"),
           ("white", LEAF2, ' stroke-dasharray="5 3"', "lazy: not asked for yet")]
    x = 20
    for fill, stroke, dash, s in leg:
        b.append(box(x, ly - 12, 26, 16, fill, stroke, 4, ' stroke-width="1.5"' + dash))
        b.append(text(x + 34, ly + 1, s, 12.5))
        x += 34 + 7 * len(s) + 34
    # lazy and cached, step by step
    y0 = 352
    b.append(line(20, y0, 780, y0, SAGE2, 1))
    b.append(text(20, y0 + 26, "Lazy and cached, step by step:", 14, "600"))
    b.append(code(246, y0 + 26, "delta_ct <- reactive(ct_target() - ct_reference())", 12.5, LEAF))
    steps = [("define it", "nothing runs", "still"), ("delta_ct()", "runs → 5.5", "ran"),
             ("delta_ct() again", "cached → 5.5", "input"), ("ct_target 24 → 22", "runs → 3.5", "ran"),
             ("plate_note changes", "not read: 3.5", "input")]
    bw = 146
    for i, (act, res, kind) in enumerate(steps):
        x = 20 + i * (bw + 7.5)
        fill, stroke = {"still": ("white", SAGE2), "ran": (RAN, MARI), "input": (SAGE, SAGE2)}[kind]
        b.append(box(x, y0 + 40, bw, 50, fill, stroke, 6))
        b.append(text(x + bw / 2, y0 + 60, act, 12.5, "600", INK, "middle"))
        b.append(text(x + bw / 2, y0 + 80, res, 12.5, fill=MARI if kind == "ran" else GREY, anchor="middle"))
    b.append(text(20, y0 + 116, "Like a spreadsheet: change one cell, and only the formulas that depend on it "
                  "recalculate.", 13, fill=INK))
    return svg(800, y0 + 128, b, "The explorer's reactive graph: input gene, lineages and max_mito feed selected(), which feeds output umap, output kept and summary_table(), which feeds output summary and output download. Moving max_mito from 20 to 5 reran selected(), summary_table() and three outputs once each; the download waits until it is clicked. Below, the delta_ct example: defined, nothing runs; first call runs and gives 5.5; second call returns the cached 5.5; after ct_target changes from 24 to 22 it runs and gives 3.5; after plate_note changes it stays cached at 3.5")


# 3. One selection behind every output ----------------------------------------------------
def one_selection_figure():
    b = [text(20, 28, "One selection behind every output", 17, "600", LEAF),
         text(20, 50, "MYB36, with the slider moved from 20 to 5: how many cells does each output describe?",
              13, fill=GREY)]
    # left: Kim's server
    b.append(text(20, 84, "Two copies of the selection (the case study)", 14, "600", MARI))
    iw, rx, rw, ox, ow = 92, 160, 120, 316, 90
    ys, yx = 132, 196
    ym, yd = 118, 216
    b += edge(20 + iw, ys, rx, ym, LEAF2)
    b += edge(20 + iw, yx, rx, ym, MARI)
    b += edge(20 + iw, ys, rx, yd, LEAF2)
    b += edge(rx + rw, ym, ox, ym, MARI)
    b += edge(rx + rw, yd, ox, yd - 22, "#bbbbbb")
    b += edge(rx + rw, yd, ox, yd + 22, "#bbbbbb")
    for k, y in (("symbol", ys), ("max_mito", yx)):
        b += node(20, y, iw, k, "changed" if k == "max_mito" else "input")
    b += node(rx, ym, rw, "map_data()", "ran")
    b += node(rx, yd, rw, "summary_data()", "still")
    b += node(ox, ym, ow, "umap", "ran")
    b += node(ox, yd - 22, ow, "summary", "still")
    b += node(ox, yd + 22, ow, "download", "still")
    b.append(text(ox + ow / 2, ym + 32, "1,871 cells", 13, "600", MARI, "middle"))
    b.append(text(ox + ow / 2, yd + 58, "1,980 cells", 13, "600", "#888", "middle"))
    b.append(text(rx + rw / 2, yd + 32, "no slider here", 12, fill=GREY, anchor="middle", style="italic"))
    b.append(text(20, 296, "The map and the table sit side by side and", 13))
    b.append(text(20, 314, "describe different cells. No error.", 13, "600", MARI))
    b.append(line(420, 70, 420, 320, SAGE2, 1))
    # right: one reactive
    b.append(text(440, 84, "One selection (the repaired server)", 14, "600", LEAF))
    ix2, iw2, sx, sw, ox2, ow2 = 440, 90, 572, 98, 702, 80
    yin = {"gene": 118, "lineages": 164, "max_mito": 210}
    ysel = 164
    yo = {"umap": 112, "kept": 150, "summary": 188, "download": 226}
    for k, y in yin.items():
        b += edge(ix2 + iw2, y, sx, ysel, MARI if k == "max_mito" else LEAF2)
    for k, y in yo.items():
        b += edge(sx + sw, ysel, ox2, y, MARI if k != "download" else LEAF2, "" if k != "download" else "5 3")
    for k, y in yin.items():
        b += node(ix2, y, iw2, k, "changed" if k == "max_mito" else "input")
    b += node(sx, ysel, sw, "selected()", "ran")
    for k, y in yo.items():
        b += node(ox2, y, ow2, k, "ran" if k != "download" else "wait", h=28)
    b.append(text(ox2 + ow2 / 2, 266, "1,871 cells", 13, "600", LEAF, "middle"))
    b.append(text(ox2 + ow2 / 2, 282, "in every output", 12, fill=GREY, anchor="middle"))
    b.append(text(440, 296, "The filter is written once; the map, the count,", 13))
    b.append(text(440, 314, "the table and the file are computed from it.", 13, "600", LEAF))
    # copies drift
    b.append(box(20, 336, 760, 46, SAGE, SAGE2, 8))
    b.append(text(34, 364, "Copies drift:", 13, "600", LEAF))
    b.append(text(124, 364, "a filter added to one copy and not the other, <= in one and < in the other. "
                  "Compute once, use many.", 13))
    return svg(800, 394, b, "Left: the case study's server has two separate reactives; the slider feeds only map_data(), so after moving it to 5 the map shows 1,871 cells while the table and the download still describe 1,980. Right: the repaired server has gene, lineages and max_mito feeding one selected(), from which the map, the cell count, the table and the download are all computed, so every output describes the same 1,871 cells")


# 4. A thin app over tested functions -----------------------------------------------------
def thin_app_figure():
    b = [text(20, 28, "A thin app over tested functions", 17, "600", LEAF),
         text(20, 50, "The assignment's folder: where the analysis lives, and what checks each part", 13, fill=GREY)]
    APP, FUN, CHECK = GROUP[1], GROUP[0], GROUP[2]
    rows = [("cell-explorer/", None, [], None),
            ("├── app.R", APP, ["the interface: UI and server", "read inputs, call functions, fill outputs"], "thin"),
            ("├── R/", None, [], None),
            ("│   └── explorer.R", FUN, ["the analysis: plain data in, data frames out",
                                       "load_explorer_data(), gene_values(), lineage_summary(), gene_choices()"],
             "no input$, no output$"),
            ("├── data/", None, ["root_counts.rds, root_cells.csv, root_genes.csv"], None),
            ("├── tests/testthat/", None, [], None),
            ("│   ├── setup.R", None, ['source("../../R/explorer.R"): the functions, without the app'], None),
            ("│   ├── test-explorer.R", CHECK, ["checks the functions on 3 cells worked by hand:",
                                            "log1p(20) = 3.045, 66.7% expressing, mean 2.030"], "in a second"),
            ("│   └── test-server.R", CHECK, ["checks the wiring with testServer():",
                                          "1,871 cells, 216 endodermis cells, 81.9% express MYB36"], "no browser"),
            ("└── notes.md", CHECK, ["the manual test plan: what only the eye can check",
                                     "ids in the UI, the map, the layout, the downloaded file"], "by hand")]
    y = 70
    for name, fill, notes, tag in rows:
        hh = 22 if len(notes) < 2 else 40
        if fill:
            b.append(rect(20, y, 760, hh, fill, extra=' rx="4"'))
        b.append(code(28, y + 15, name, 12.5, INK, weight="600" if fill or name.endswith("/") else "normal"))
        for k, s in enumerate(notes):
            b.append(text(212, y + 15 + k * 18, s, 12.5 if k == 0 else 12, fill=INK if k == 0 else GREY))
        if tag:
            b.append(text(770, y + 15, tag, 12.5, "600", LEAF, "end"))
        y += hh + 4
    ly = y + 22
    for j, (fill, lab) in enumerate([(APP, "interface"), (FUN, "analysis"), (CHECK, "checks")]):
        x = 20 + j * 140
        b.append(rect(x, ly - 12, 16, 16, fill, extra=' rx="3"'))
        b.append(text(x + 24, ly + 1, lab, 12.5))
    b.append(text(20, ly + 30, "The same functions serve other callers with no Shiny at all: a report, a script, "
                  "a supplementary table.", 13))
    return svg(800, ly + 42, b, "The cell-explorer folder drawn as a tree: app.R is the thin interface that reads inputs, calls functions and fills outputs; R/explorer.R holds the four analysis functions; test-explorer.R checks them on three cells worked by hand (3.045, 66.7%, 2.030); test-server.R checks the wiring with testServer (1,871 cells, 216 endodermis cells, 81.9%); notes.md holds the manual test plan for what only the eye can check")


def main(out):
    out.mkdir(parents=True, exist_ok=True)
    (out / "ui-server.svg").write_text(ui_server_figure())
    (out / "reactive-graph.svg").write_text(reactive_graph_figure())
    (out / "one-selection.svg").write_text(one_selection_figure())
    (out / "thin-app.svg").write_text(thin_app_figure())
    print("written to", out)


if __name__ == "__main__":
    main(Path(sys.argv[1]))
