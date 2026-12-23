"""Draw the module 4 mental-model figures as SVG (Herbarium colours).

Run: python3 scripts/figures/mental_models_04.py website/lessons/04-data-wrangling/figures
"""
from pathlib import Path
import sys

from svgkit import LEAF, LEAF2, SAGE, SAGE2, MARI, INK, GROUP, MONO, svg, text, table, arrow, grid, glyph, rows_of, chip



def verbs_figure():
    abc, abcd = ["a", "b", "c"], ["a", "b", "c", "d"]
    panels = [
        ("select(a, c)", (abcd, rows_of(abcd, 4)), (["a", "c"], rows_of("ac", 4)), "columns: fewer · rows: unchanged"),
        ("filter(a > 2)", (abc, [["a:3", "b", "c"], ["-", "-", "-"], ["a:5", "b", "c"], ["-", "-", "-"]]),
         (abc, [["a:3", "b", "c"], ["a:5", "b", "c"]]), "rows: same or fewer · columns: unchanged"),
        ("arrange(a)", (abc, [["a:3", "b", "c"], ["a:1", "b", "c"], ["a:4", "b", "c"], ["a:2", "b", "c"]]),
         (abc, [["a:1", "b", "c"], ["a:2", "b", "c"], ["a:3", "b", "c"], ["a:4", "b", "c"]]), "only the order changes"),
        ("mutate(n = …)", (abc, rows_of(abc, 4)), (abc + ["n"], rows_of(abc + ["n"], 4)),
         "columns: one more · rows: never change"),
        ("summarise(n = mean(b))", (abc, rows_of(abc, 4)), (["n"], [["n"]]), "one row"),
        ("summarise(n = mean(b), .by = a)", (["a", "b"], [["g0", "b"], ["g1", "b"], ["g0", "b"], ["g2", "b"], ["g1", "b"], ["g2", "b"]]),
         (["a", "n"], [["g0", "n"], ["g1", "n"], ["g2", "n"]]), "one row per group"),
        ("pivot_longer(b:d)", (["a", "b:b", "c:c", "d:d"], [["a:1", "b", "c", "d"], ["a:2", "b", "c", "d"]]),
         (["a", "k:name", "k:value"], [["a:1", "b:b", "b"], ["a:1", "c:c", "c"], ["a:1", "d:d", "d"],
                                        ["a:2", "b:b", "b"], ["a:2", "c:c", "c"], ["a:2", "d:d", "d"]]),
         "rows × 3 gathered columns · columns: fewer"),
        ("pivot_wider(names_from = name)", (["a", "k:name", "k:value"], [["a:1", "b:b", "b"], ["a:1", "c:c", "c"], ["a:1", "d:d", "d"],
                                                                         ["a:2", "b:b", "b"], ["a:2", "c:c", "c"], ["a:2", "d:d", "d"]]),
         (["a", "b:b", "c:c", "d:d"], [["a:1", "b", "c", "d"], ["a:2", "b", "c", "d"]]), "one row per remaining key"),
    ]
    b, y = [], 10
    for i in range(0, len(panels), 2):
        heights = []
        for k, panel in enumerate(panels[i:i + 2]):
            body, h = glyph(20 + k * 400, y, *panel)
            b += body
            heights.append(h)
        y += max(heights) + 18
    return svg(800, y, b, "Eight dplyr and tidyr verbs drawn as an input grid and an output grid: select keeps columns, filter keeps rows, arrange reorders rows, mutate adds a column, summarise gives one row or one row per group, and the two pivots move columns into rows and back")


def joins_figure():
    x = (["k", "a"], [["k:A", "a"], ["k:B", "a"], ["k:C", "a"]])
    y_ = (["k", "b"], [["k:A", "b"], ["k:B", "b"], ["k:D", "b"]])
    b = [text(20, 22, "x", 15, "600", LEAF), text(100, 22, "y", 15, "600", LEAF)]
    b += grid(20, 32, *x)[0] + grid(100, 32, *y_)[0]
    b.append(text(20, 120, "key column k; A and B match, C is only in x, D only in y", 12.5, fill="#555", style="italic"))
    results = [
        ("left_join(x, y)", (["k", "a", "b"], [["k:A", "a", "b"], ["k:B", "a", "b"], ["k:C", "a", "NA"]]), "every row of x"),
        ("inner_join(x, y)", (["k", "a", "b"], [["k:A", "a", "b"], ["k:B", "a", "b"]]), "matches only"),
        ("full_join(x, y)", (["k", "a", "b"], [["k:A", "a", "b"], ["k:B", "a", "b"], ["k:C", "a", "NA"], ["k:D", "NA", "b"]]), "every row of both"),
        ("semi_join(x, y)", (["k", "a"], [["k:A", "a"], ["k:B", "a"]]), "rows of x with a match"),
        ("anti_join(x, y)", (["k", "a"], [["k:C", "a"]]), "rows of x without one"),
    ]
    for i, (verb, spec, cap) in enumerate(results):
        x0 = 20 + i * 128
        b.append(text(x0, 160, verb, 13.5, "600", LEAF))
        b += grid(x0, 170, *spec)[0]
        b.append(text(x0, 270, cap, 12.5, fill="#555", style="italic"))
    return svg(660, 284, b, "Two tables x and y with keys A, B, C and A, B, D, and the results of left, inner, full, semi and anti joins drawn as grids, with NA where a key has no partner")


def pipeline_figure():
    K, N, G, M = "keep", "new", "gone", "many"
    steps = [
        ('calls <- read_csv("snp_calls.csv")',
         [("accession", K), ("snp_Chr4_268809", K), ("… 4 more snp_ columns", M), ("notes", K)],
         48, 7, "48 accessions, one row each", None),
        ('pivot_longer(starts_with("snp_"), names_to = c("chrom", "pos"), values_to = "call")',
         [("accession", K), ("notes", K), ("5 snp_ columns", G), ("chrom", N), ("pos", N), ("call", N)],
         240, 5, "48 accessions × 5 SNPs = 240", None),
        ('left_join(accessions, by = "accession", relationship = "many-to-one")',
         [("5 as before", M), ("region", N), ("cypt_log2", N)],
         240, 7, "many-to-one: rows unchanged", None),
        ('left_join(snp_info, by = c("chrom", "pos"), relationship = "many-to-one")',
         [("7 as before", M), ("ref", N), ("alt", N), ("gene", N), ("region (SNP)", N)],
         240, 11, "many-to-one: rows unchanged", "with the raw snps table: 288 = 240 + 48, one SNP listed twice"),
        ('mutate(allele = case_when(…), status = case_when(…))',
         [("11 as before", M), ("allele", N), ("status", N)],
         240, 13, "mutate() never changes rows", None),
        ('filter(!is.na(allele))',
         [("13 as before", M)],
         235, 13, "240 − 4 missing − 1 heterozygous = 235", None),
        ('summarise(accessions = n(), mean_log2 = mean(cypt_log2), .by = c(pos, gene, allele))',
         [("pos", K), ("gene", K), ("allele", K), ("accessions", N), ("mean_log2", N)],
         10, 5, "5 SNPs × 2 alleles = 10 groups", None),
        ('select(pos, gene, allele, mean_log2)',
         [("pos", K), ("gene", K), ("allele", K), ("accessions", G), ("mean_log2", K)],
         10, 4, "select() never changes rows", None),
        ('pivot_wider(names_from = allele, values_from = mean_log2) |> mutate(alt_minus_ref = alt - ref)',
         [("pos", K), ("gene", K), ("allele", G), ("mean_log2", G), ("alt", N), ("ref", N), ("alt_minus_ref", N)],
         5, 5, "10 rows / 2 alleles = one row per SNP", None),
    ]
    b = [text(20, 26, "The case study, step by step: columns, rows and why", 17, "600", LEAF),
         chip(470, 12, "new column", "new")[0][0], chip(470, 12, "new column", "new")[0][1],
         *chip(570, 12, "removed", "gone")[0], *chip(650, 12, "kept", "keep")[0]]
    y, bar_x, bar_w = 52, 740, 150
    for i, (code, chips, rows, cols, why, warn) in enumerate(steps):
        h = 74 if warn else 60
        if i % 2 == 0:
            b.append(f'<rect x="10" y="{y - 4}" width="{bar_x + bar_w + 140}" height="{h}" fill="{SAGE}" opacity="0.55"/>')
        b.append(f'<circle cx="28" cy="{y + 10}" r="10" fill="{LEAF}"/>')
        b.append(text(28, y + 14, str(i + 1), 12, "600", "white", "middle"))
        shown = code if len(code) <= 96 else code[:93] + "…"
        shown = shown.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;")
        b.append(f'<text x="48" y="{y + 14}" font-size="12" fill="{LEAF}" {MONO}>{shown}</text>')
        cx = 48
        for name, kind in chips:
            body, w = chip(cx, y + 24, name, kind)
            b += body
            cx += w + 6
        length = max(3, bar_w * rows / 288)
        b.append(f'<rect x="{bar_x}" y="{y + 26}" width="{length}" height="14" fill="{LEAF2}"/>')
        label_x = bar_x + (bar_w if warn else length) + 6
        b.append(text(label_x, y + 37, f"{rows} × {cols}", 13, "600"))
        b.append(text(bar_x, y + 56, why, 11.5, fill="#555", style="italic"))
        if warn:
            b.append(text(48, y + 64, warn, 11.5, "600", MARI))
            b.append(f'<rect x="{bar_x}" y="{y + 26}" width="{bar_w}" height="14" fill="none" stroke="{MARI}" stroke-dasharray="4 3"/>')
        y += h + 8
    b.append(text(bar_x, 44, "rows × columns", 12, "600", fill="#555"))
    return svg(bar_x + bar_w + 160, y + 4, b, "The nine steps of the case-study pipeline, each with its code, the names of its columns with new and removed ones marked, a bar for the number of rows, and the arithmetic that predicts that number")


def main(OUT):
    OUT.mkdir(parents=True, exist_ok=True)
    # 1. Three layouts of the same six measurements
    b = [text(20, 28, "The same six measurements, three layouts", 17, "600", LEAF)]
    b += table(20, 60, ["plant", "d07", "d21"], [["P1", "12", "41"], ["P2", "11", "29"], ["P3", "9", "33"]])
    b += [text(20, 50, "Wide by day", 14, "600"), text(20, 168, "one row = a plant", 13, style="italic"),
          text(20, 186, "good for typing, one plant per line", 12, fill="#555")]
    b += table(250, 60, ["plant", "day", "width"],
               [["P1", "7", "12"], ["P1", "21", "41"], ["P2", "7", "11"], ["P2", "21", "29"], ["P3", "7", "9"], ["P3", "21", "33"]],
               fills=[GROUP[0], GROUP[0], GROUP[1], GROUP[1], GROUP[2], GROUP[2]])
    b += [text(250, 50, "Long (tidy)", 14, "600"), text(250, 234, "one row = one measurement", 13, style="italic"),
          text(250, 252, "key: plant + day", 12, fill="#555")]
    b += table(480, 60, ["day", "P1", "P2", "P3"], [["7", "12", "11", "9"], ["21", "41", "29", "33"]], cw=46)
    b += [text(480, 50, "Wide by plant", 14, "600"), text(480, 146, "one row = a day", 13, style="italic"),
          text(480, 164, "a new plant means a new column", 12, fill="#555")]
    (OUT / "layouts.svg").write_text(svg(680, 270, b, "One data set of three plants measured on two days, drawn as a wide table by day, a long table with one row per measurement, and a wide table by plant"))

    (OUT / "pipeline-shape.svg").write_text(pipeline_figure())

    # 3. Split, apply, combine: collapse and keep
    rows = [["WT", "2.1"], ["mut", "0.4"], ["WT", "1.9"], ["dko", "0.2"], ["mut", "0.6"], ["dko", "0.1"]]
    gi = {"WT": 0, "mut": 1, "dko": 2}
    b = [text(20, 28, "Split, apply, combine", 17, "600", LEAF)]
    b += table(20, 60, ["genotype", "expr"], rows, cw=[70, 50], fills=[GROUP[gi[r[0]]] for r in rows])
    b.append(text(20, 50, "One row per plant", 14, "600"))
    b += arrow(150, 125, 205, 125, "split", ly=117)
    gy = 50
    groups = {"WT": ["2.1", "1.9"], "mut": ["0.4", "0.6"], "dko": ["0.2", "0.1"]}
    for g, vals in groups.items():
        b += table(215, gy, ["genotype", "expr"], [[g, v] for v in vals], cw=[70, 50], fills=[GROUP[gi[g]]] * 2)
        gy += 82
    b += arrow(345, 125, 400, 125, "mean()", ly=117)
    b += [text(372, 141, "apply to", 12, fill="#555", anchor="middle"), text(372, 155, "each group", 12, fill="#555", anchor="middle")]
    b += table(410, 80, ["genotype", "mean"], [["WT", "2.0"], ["mut", "0.5"], ["dko", "0.15"]], cw=[70, 55],
               fills=GROUP)
    b += [text(410, 70, "combine: summarise()", 14, "600"), text(410, 186, "one row per group", 13, style="italic")]
    b += table(600, 60, ["genotype", "expr", "mean"],
               [[r[0], r[1], {"WT": "2.0", "mut": "0.5", "dko": "0.15"}[r[0]]] for r in rows],
               cw=[70, 45, 50], fills=[GROUP[gi[r[0]]] for r in rows])
    b += [text(600, 50, "or keep: mutate(.by)", 14, "600"), text(600, 230, "one row per plant, as before", 13, style="italic")]
    b.append(f'<line x1="580" y1="40" x2="580" y2="285" stroke="{SAGE2}" stroke-width="2" stroke-dasharray="4 4"/>')
    (OUT / "split-apply-combine.svg").write_text(svg(790, 296, b, "A table of six plants split by genotype into three groups; a mean is computed for each group and combined either into three rows or added back to all six rows"))

    # 4. Joins: the relationship sets the row count
    def keys(x, y, title, vals, fills):
        out = [text(x, y - 8, title, 13, "600")]
        for i, v in enumerate(vals):
            out.append(f'<rect x="{x}" y="{y + i * 24}" width="46" height="22" fill="{fills[i]}" stroke="{SAGE2}"/>')
            out.append(text(x + 23, y + i * 24 + 15, v, 13, anchor="middle"))
        return out


    def link(x1, y1, x2, y2, colour=LEAF2, dash=""):
        d = f' stroke-dasharray="{dash}"' if dash else ""
        return f'<line x1="{x1}" y1="{y1}" x2="{x2}" y2="{y2}" stroke="{colour}" stroke-width="1.6"{d}/>'


    b = [text(20, 28, "Before a join, say the relationship; it predicts the rows", 17, "600", LEAF)]
    panels = [
        ("one-to-one", ["A", "B", "C"], ["A", "B", "C"], [(0, 0), (1, 1), (2, 2)], "3 rows → 3 rows"),
        ("many-to-one", ["A", "A", "B", "C"], ["A", "B", "D"], [(0, 0), (1, 0), (2, 1)], "4 rows → 4 rows; C gets NA"),
        ("many-to-many (by accident)", ["A", "A", "B"], ["A", "A", "B"], [(0, 0), (0, 1), (1, 0), (1, 1), (2, 2)], "3 rows → 5 rows"),
    ]
    for k, (name, left, right, pairs, result) in enumerate(panels):
        x0 = 20 + k * 250
        b.append(text(x0, 60, name, 15, "600", LEAF))
        lf = [GROUP[0] if v == "A" else SAGE for v in left]
        rf = [GROUP[0] if v == "A" else SAGE for v in right]
        if name.startswith("many-to-many"):
            rf = [GROUP[1], GROUP[1], SAGE]
        b += keys(x0, 92, "left table", left, lf)
        b += keys(x0 + 130, 92, "right table", right, rf)
        for i, j in pairs:
            b.append(link(x0 + 46, 92 + i * 24 + 11, x0 + 130, 92 + j * 24 + 11,
                          MARI if name.startswith("many-to-many") and left[i] == "A" else LEAF2))
        if name == "many-to-one":
            b.append(text(x0 + 52, 92 + 3 * 24 + 15, "no match", 12, fill=MARI))
        b.append(text(x0, 210, "left_join(): " + result, 13, "600"))
    b.append(text(20, 240, "A duplicated key on the right copies every matching row on the left: "
                  "that is how 240 rows became 288 in the case study.", 13, fill="#555", style="italic"))
    (OUT / "join-relationships.svg").write_text(svg(760, 256, b, "Three joins with key lines drawn between a left and a right table: one-to-one keeps three rows, many-to-one keeps four rows with one unmatched key, and a duplicated key on both sides turns three rows into five"))
    print("written to", OUT)

    (OUT / "verbs.svg").write_text(verbs_figure())
    (OUT / "joins.svg").write_text(joins_figure())


if __name__ == "__main__":
    main(Path(sys.argv[1]))
