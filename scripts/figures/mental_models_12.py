"""Draw the module 12 mental-model figures as SVG (Herbarium colours).

Run: python3 scripts/figures/mental_models_12.py website/lessons/12-shiny/figures
Everything shown comes from the module's own app and data (website/lessons/12-shiny/data),
checked with the course's Rscript in a scratch copy:
- event-loop and where-code-runs: schematics; the bands follow the starter's app.R
  (starters/cell-explorer: load_explorer_data at the top, updateSelectizeInput in the server).
- when-or-what: the Concepts guide's fold-change server with a reactive() twin, run with
  testServer() through five events (Ct 24/23, go = 1, treated 21, treated 20, go = 2): reactive
  2, 2, 8, 16, 16; eventReactive blank, 2, 2, 2, 16; observeEvent printed at the two clicks only.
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


# 0a. A script runs once; an app waits for events -----------------------------------------
def event_loop_figure():
    b = [text(20, 28, "A script runs once, top to bottom; an app waits for events", 17, "600", LEAF)]
    # left: a script
    b.append(text(20, 62, "A script", 14, "600"))
    b.append(text(20, 80, "you choose the order", 12, fill=GREY, style="italic"))
    lines = ["counts <- read…", "cells <- filter…", "tab <- summarise…", "ggplot(…)", "write.csv(…)"]
    y = 96
    for i, l in enumerate(lines):
        b.append(box(20, y, 190, 26, SAGE, SAGE2, 5))
        b.append(code(32, y + 17.5, f"{i + 1}  {l}", 12))
        if i < len(lines) - 1:
            b += (arrow(115, y + 27, 115, y + 43))
        y += 44
    b.append(box(20, y, 190, 28, "white", GREY, 5, ' stroke-dasharray="4 3"'))
    b.append(text(115, y + 18.5, "end: R stops", 12.5, "600", GREY, "middle"))
    # divider
    b.append(line(240, 52, 240, 350, SAGE2, 1.5))
    # right: the event loop
    b.append(text(262, 62, "An app", 14, "600"))
    b.append(text(262, 80, "the user chooses the order", 12, fill=GREY, style="italic"))
    cx, cy = 560, 215
    b.append(box(262, 98, 150, 44, SAGE, SAGE2, 8))
    b.append(text(337, 116, "start", 13, "600", anchor="middle"))
    b.append(text(337, 133, "build the page", 12, fill=GREY, anchor="middle"))
    b += (arrow(413, 120, 478, 168))
    # wait
    b.append(box(480, 150, 160, 56, "white", LEAF2, 28, ' stroke-width="2"'))
    b.append(text(560, 174, "wait", 15, "700", LEAF, "middle"))
    b.append(text(560, 193, "nothing runs", 12, fill=GREY, anchor="middle"))
    # event
    b.append(box(674, 236, 110, 44, RAN, CHANGED, 8, ' stroke-width="1.5"'))
    b.append(text(729, 254, "an event", 13, "600", anchor="middle"))
    b.append(text(729, 271, "arrives", 12, fill=GREY, anchor="middle"))
    # handler
    b.append(box(480, 300, 160, 44, SAGE, SAGE2, 8))
    b.append(text(560, 318, "run only the code", 12.5, "600", anchor="middle"))
    b.append(text(560, 335, "that depends on it", 12, fill=GREY, anchor="middle"))
    # update
    b.append(box(300, 236, 130, 44, SAGE, SAGE2, 8))
    b.append(text(365, 254, "update", 13, "600", anchor="middle"))
    b.append(text(365, 271, "the page", 12, fill=GREY, anchor="middle"))
    # loop arrows (clockwise: wait -> event -> handler -> update -> wait)
    for d in [f"M641,186 C675,190 690,205 694,234", f"M710,281 C700,310 680,322 643,322",
              f"M478,322 C420,322 380,305 370,283", f"M372,235 C380,195 420,180 477,178"]:
        b.append(f'<path d="{d}" fill="none" stroke="{LEAF2}" stroke-width="2" marker-end="url(#arr)"/>')
    # events feeding in
    evs = ["slider moved", "box ticked", "button clicked", "Download clicked"]
    b.append(text(664, 100, "events, in any order", 12, "600", GREY))
    for i, e in enumerate(evs):
        xx, yy = 664, 108 + i * 22
        b.append(box(xx, yy, 120, 18, "#fdf0e0", "#f0c48f", 9))
        b.append(text(xx + 60, yy + 13, e, 11.5, anchor="middle"))
    b += (arrow(752, 200, 752, 234))
    # bottom strip
    y0 = 376
    b.append(box(20, y0, 764, 64, SAGE, SAGE2, 8))
    b.append(text(36, y0 + 24, "The same model elsewhere:", 13, "600", LEAF))
    b.append(code_parts(220, y0 + 24, [("button.addEventListener(\"click\", f)", INK, "normal"),
                                       ("  JavaScript in every web page", GREY, "normal")], 12))
    b.append(text(220, y0 + 48, "Shiny for Python, a desktop program, a spreadsheet, an instrument waiting for a start signal",
                  12.5, fill=INK))
    b.append(text(20, y0 + 92, "Consequence: every order of events must work. You cannot assume the user sets the gene before the slider.",
                  13, "600", MARI))
    return svg(800, y0 + 108, b, "A script runs its lines once in the order written, then stops. An app starts, builds its page and waits; an event such as a moved slider, a ticked box or a clicked button arrives, only the code that depends on it runs, the page is updated, and the app waits again. The same model drives JavaScript in web pages, Shiny for Python, desktop programs and spreadsheets; every order of events must work.")


# 0b. Where the code sits decides when it runs --------------------------------------------
def where_code_runs_figure():
    b = [text(20, 28, "Where a line sits in app.R decides when it runs", 17, "600", LEAF),
         text(20, 50, "The assignment's app.R, shortened", 13, fill=GREY)]
    bands = [
        ("#e4ecf4", "#b9c9dc", [("library(shiny)", 0), ("explorer <- load_explorer_data(\"data\")", 0),
                                ("ui <- page_sidebar(…)", 0)],
         "once, when the app starts", "data read once, shared by every visitor"),
        (SAGE, SAGE2, [("server <- function(input, output, session) {", 0),
                       ("updateSelectizeInput(session, \"gene\", …)", 1)],
         "once per visitor", "each visitor gets their own server"),
        (RAN, "#f0c48f", [("selected <- reactive({ … })", 1), ("output$umap <- renderPlot({ … })", 1),
                          ("output$download <- downloadHandler(…)", 1)],
         "again and again", "when an input it reads changes, or on a click"),
    ]
    y = 66
    lh = 24
    for fill, stroke, rows, head, sub in bands:
        h = len(rows) * lh + 18
        b.append(box(20, y, 500, h, fill, stroke, 6))
        for j, (r, ind) in enumerate(rows):
            b.append(code(34 + ind * 22, y + 22 + j * lh, r, 12.5))
        b.append(line(530, y + 4, 530, y + h - 4, LEAF2, 2))
        b.append(text(546, y + h / 2 - 3, head, 14, "700", LEAF))
        b.append(text(546, y + h / 2 + 16, sub, 12, fill=GREY))
        y += h + 10
    b.append(code(34, y + 4, "}", 12.5))
    b.append(code(20, y + 28, "shinyApp(ui, server)", 12.5))
    b.append(text(20, y + 60, "Slow work at the top runs once; the same line inside renderPlot() runs on every change.",
                  13, "600", MARI))
    return svg(800, y + 76, b, "The assignment's app.R in three bands: library(shiny), load_explorer_data and the ui run once when the app starts and are shared by every visitor; the server function runs once per visitor, filling the gene picker; reactive(), renderPlot() and downloadHandler() run again and again, when an input they read changes or on a click.")


# 0c. Say when, or say what depends on what -----------------------------------------------
def when_or_what_figure():
    b = [text(20, 28, "Two ways to react: say what depends on what, or say when", 17, "600", LEAF),
         text(20, 50, "The Concepts guide's fold-change app, run with testServer(): five events in a row", 13, fill=GREY)]
    events = [("Ct 24, 23", "set both Cts"), ("click", "go = 1"), ("treated 21", "Ct changed"),
              ("treated 20", "Ct changed"), ("click", "go = 2")]
    x0, cw = 250, 106
    y = 72
    for i, (e, sub) in enumerate(events):
        x = x0 + i * cw
        click = e == "click"
        b.append(box(x, y, cw - 8, 40, RAN if click else SAGE, CHANGED if click else SAGE2, 6))
        b.append(text(x + (cw - 8) / 2, y + 17, e, 12.5, "600", anchor="middle"))
        b.append(text(x + (cw - 8) / 2, y + 33, sub, 11.5, fill=GREY, anchor="middle"))
    b += (arrow(x0, y + 52, x0 + 5 * cw - 8, y + 52))
    b.append(text(x0 + 5 * cw - 8, y + 68, "time", 11.5, fill=GREY, anchor="end"))
    rows = [
        ("reactive()", "what depends on what", ["2", "2", "8", "16", "16"], [1, 0, 1, 1, 0]),
        ("eventReactive(input$go)", "when: only on a click", ["blank", "2", "2", "2", "16"], [0, 1, 0, 0, 1]),
        ("observeEvent(input$go)", "when, for an action", ["", "clicked 1", "", "", "clicked 2"], [0, 1, 0, 0, 1]),
    ]
    y = 160
    for name, sub, vals, ran in rows:
        b.append(code(20, y + 16, name, 12.5, LEAF, weight="600"))
        b.append(text(20, y + 34, sub, 12, fill=GREY, style="italic"))
        for i, (v, r) in enumerate(zip(vals, ran)):
            x = x0 + i * cw
            if v == "":
                b.append(text(x + (cw - 8) / 2, y + 26, "·", 14, fill="#bbb", anchor="middle"))
                continue
            fill = RAN if r else ("white" if v == "blank" else SAGE)
            stroke = CHANGED if r else SAGE2
            extra = ' stroke-dasharray="4 3"' if v == "blank" else ""
            b.append(box(x + 6, y + 4, cw - 20, 32, fill, stroke, 5, extra))
            b.append(code(x + (cw - 8) / 2, y + 25, v, 12.5, GREY if v == "blank" else INK, "middle", "600"))
        y += 52
    # legend
    b.append(box(250, y + 4, 22, 16, RAN, CHANGED, 4))
    b.append(text(280, y + 17, "ran at this event", 12))
    b.append(box(420, y + 4, 22, 16, SAGE, SAGE2, 4))
    b.append(text(450, y + 17, "shows the value it already had", 12))
    y += 40
    b.append(box(20, y, 380, 74, SAGE, SAGE2, 8))
    b.append(text(34, y + 22, "Declarative: “the result depends on the Cts”", 13, "600", LEAF))
    b.append(text(34, y + 44, "the system works out when; like a spreadsheet", 12, fill=GREY))
    b.append(text(34, y + 62, "reactive(): the default for every value", 12, fill=GREY))
    b.append(box(410, y, 374, 74, "#fdf0e0", "#f0c48f", 8))
    b.append(text(424, y + 22, "Callback: “when the button is clicked, do this”", 13, "600", MARI))
    b.append(text(424, y + 44, "you name the event; as in JavaScript", 12, fill=GREY))
    b.append(text(424, y + 62, "for slow work, or an action such as writing a file", 12, fill=GREY))
    return svg(800, y + 88, b, "Five events in a row: both Cts set to 24 and 23, a click, the treated Ct changed to 21, then 20, and a second click. A reactive() fold change follows every change: 2, 2, 8, 16, 16. An eventReactive on the button is blank until the first click, then shows 2 until the second click, which gives 16. An observeEvent prints a line only at the two clicks. Declarative code says what depends on what; a callback says when.")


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
    (out / "event-loop.svg").write_text(event_loop_figure())
    (out / "where-code-runs.svg").write_text(where_code_runs_figure())
    (out / "when-or-what.svg").write_text(when_or_what_figure())
    (out / "ui-server.svg").write_text(ui_server_figure())
    (out / "reactive-graph.svg").write_text(reactive_graph_figure())
    (out / "one-selection.svg").write_text(one_selection_figure())
    (out / "thin-app.svg").write_text(thin_app_figure())
    print("written to", out)


if __name__ == "__main__":
    main(Path(sys.argv[1]))
