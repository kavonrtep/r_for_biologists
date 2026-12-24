"""Draw the module 8 mental-model figures as SVG (Herbarium colours).

Run: python3 scripts/figures/mental_models_08.py website/lessons/08-statistics-reporting/figures
Every number comes from R (the course's Rscript), using the module's own examples:
- units: the qPCR example of the hub and the Concepts guide (set.seed(7)); t.test() on 24 wells
  gives t = 3.18, p = 0.0056, on the 8 plant means t = 1.69, p = 0.159.
- signal-noise: the Concepts guide's simulation (set.seed(3); 1,000 means of 4 and of 16 plants,
  binned by 0.1 from 5 to 7; sd of the means 0.249 and 0.125) and the FRK1 example (set.seed(21)):
  unpaired t.test() gives difference -0.49, SE 0.786, t -0.62, p 0.55; paired SE 0.094, t -5.20, p 0.0035.
- design-matrix: model.matrix(~ batch + treatment) of the case study's data/samples.csv.
- many-tests: the Concepts guide's simulation (set.seed(1); 2,000 genes, the first 100 changed);
  p < 0.05 calls 182 (82 false), BH 85 (4 false), Bonferroni 16 (0 false). The gene indices
  below are which(...) of that simulation.
- gene-space: the case study's data/expression.csv: HSP101 and gene1191 (batch effect 1.84,
  heat effect -0.01 in lm(~ batch + treatment)), and prcomp(t(m)) scores (PC1 42.9%, PC2 20.6%).
"""
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).parent))
from svgkit import (svg, text, arrow, rect, line, table, GREY, LEAF, LEAF2, SAGE, SAGE2,  # noqa: E402
                    MARI, INK, GROUP, MONO, COL)

HEAT, CTRL = "#D55E00", "#7f7f7f"   # as in the case study's plots


def code(x, y, s, size=12.5, fill=LEAF, anchor="start", weight="normal"):
    s = s.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;")
    return (f'<text x="{x}" y="{y}" font-size="{size}" fill="{fill}" text-anchor="{anchor}" '
            f'font-weight="{weight}" {MONO}>{s}</text>')


def box(x, y, w, h, fill="white", stroke=SAGE2, rx=8, sw=1.5):
    return f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="{rx}" fill="{fill}" stroke="{stroke}" stroke-width="{sw}"/>'


def dot(x, y, r=3.5, fill=LEAF2, stroke="none", sw=1.2):
    return f'<circle cx="{x:.1f}" cy="{y:.1f}" r="{r}" fill="{fill}" stroke="{stroke}" stroke-width="{sw}"/>'


def frame(x, y, w, h, xlo, xhi, ylo, yhi, xticks=(), yticks=(), xlabel=None, ylabel=None):
    """Axes for a small plot; returns body and the functions value -> position."""
    def X(v):
        return x + (v - xlo) / (xhi - xlo) * w

    def Y(v):
        return y + h - (v - ylo) / (yhi - ylo) * h
    out = [rect(x, y, w, h, "white", SAGE2), line(x, y, x, y + h, INK, 1.2), line(x, y + h, x + w, y + h, INK, 1.2)]
    for t in xticks:
        out += [line(X(t), y + h, X(t), y + h + 4, INK, 1), text(X(t), y + h + 17, f"{t:g}".replace("-", "−"), 12, anchor="middle", fill=GREY)]
    for t in yticks:
        out += [line(x - 4, Y(t), x, Y(t), INK, 1), text(x - 7, Y(t) + 4, f"{t:g}".replace("-", "−"), 12, anchor="end", fill=GREY)]
    if xlabel:
        out.append(text(x + w / 2, y + h + 36, xlabel, 12.5, anchor="middle", fill=INK))
    if ylabel:
        out.append(f'<text x="{x - 36}" y="{y + h / 2}" font-size="12.5" fill="{INK}" text-anchor="middle" '
                   f'transform="rotate(-90 {x - 36} {y + h / 2})">{ylabel}</text>')
    return out, X, Y


# 1. Count the units, not the measurements ------------------------------------------------
QPCR = {"P1": [7.16, 7.41, 7.19], "P2": [5.73, 5.68, 5.44], "P3": [5.88, 5.71, 5.55], "P4": [5.76, 5.79, 5.91],
        "P5": [5.12, 5.10, 5.17], "P6": [4.86, 5.18, 5.05], "P7": [5.96, 5.95, 5.76], "P8": [5.41, 5.34, 5.53]}


def units_figure():
    b = [text(20, 28, "Count the units, not the measurements", 17, "600", LEAF),
         text(20, 50, "Heat was applied to plants; each plant's RNA was measured in 3 qPCR wells (ΔCt).", 13, fill=GREY)]
    for k, (treat, plants, fill) in enumerate([("control", ["P1", "P2", "P3", "P4"], GROUP[0]),
                                               ("heat", ["P5", "P6", "P7", "P8"], GROUP[1])]):
        x0, y0, w0, h0 = 20 + k * 390, 64, 370, 196
        b.append(box(x0, y0, w0, h0, SAGE, LEAF2, 10, 1.5))
        b.append(text(x0 + 12, y0 + 20, f"{treat}: 4 plants", 14, "600", LEAF))
        pw = (w0 - 2 * 10 - 3 * 8) / 4
        for j, p in enumerate(plants):
            px, py = x0 + 10 + j * (pw + 8), y0 + 30
            b.append(box(px, py, pw, 156, "white", LEAF2, 7, 1.2))
            b.append(text(px + pw / 2, py + 18, p, 13, "600", INK, "middle"))
            for i, v in enumerate(QPCR[p]):
                b.append(rect(px + 12, py + 26 + i * 22, pw - 24, 22, fill, "white"))
                b.append(text(px + pw / 2, py + 41 + i * 22, f"{v:.2f}", 12, anchor="middle"))
            mean = sum(QPCR[p]) / 3
            b.append(text(px + pw / 2, py + 108, "mean", 12, fill=GREY, anchor="middle", style="italic"))
            b.append(rect(px + 8, py + 116, pw - 16, 26, "white", LEAF, ' stroke-width="1.6" rx="4"'))
            b.append(text(px + pw / 2, py + 134, f"{mean:.2f}", 13, "600", LEAF, "middle"))
    b.append(text(20, 284, "wells", 13, "600", MARI))
    b.append(text(64, 284, "= technical replicates: they share one plant's RNA, so they are not independent.", 13))
    b.append(text(20, 304, "plants", 13, "600", LEAF))
    b.append(text(70, 304, "= experimental units: the treatment was applied to each one independently.", 13))
    rows = [("24 wells as n", "t = 3.18, p = 0.006", "pseudoreplication: a p-value far too small", MARI),
            ("8 plant means as n", "t = 1.69, p = 0.16", "the honest answer: the evidence is weak", LEAF)]
    for i, (n, res, note, col) in enumerate(rows):
        y = 342 + i * 30
        b.append(rect(20, y - 18, 760, 26, "white", col, ' rx="5" stroke-width="1.4"'))
        b.append(text(32, y, n, 13.5, "600", col))
        b.append(code(200, y, res, 13, INK))
        b.append(text(400, y, note, 13, fill=col, style="italic"))
    return svg(800, 390, b, "Four control and four heat plants, each drawn as a box with its three qPCR well values and their mean; a t-test that treats the 24 wells as independent gives p = 0.006, and a t-test on the 8 plant means gives p = 0.16")


# 2. A test is signal over noise -----------------------------------------------------------
H4 = [0, 0, 2, 7, 12, 29, 65, 121, 121, 147, 158, 141, 77, 62, 36, 15, 6, 1, 0, 0]
H16 = [0, 0, 0, 0, 0, 0, 7, 59, 163, 291, 291, 138, 47, 4, 0, 0, 0, 0, 0, 0]
FRK1 = [("P1", 7.56, 7.01), ("P2", 7.39, 6.87), ("P3", 9.11, 8.44), ("P4", 5.47, 5.05), ("P5", 9.07, 9.00), ("P6", 7.71, 7.00)]


def signal_noise_figure():
    b = [text(20, 28, "A test is signal over noise", 17, "600", LEAF)]
    # A: the noise, from simulation
    b.append(text(20, 58, "A · Noise: how far a mean moves", 14, "600"))
    b.append(text(20, 78, "1,000 simulated experiments; plants: mean 6, sd 0.5", 12.5, fill=GREY, style="italic"))
    x0, w = 30, 280
    for k, (h, n, se, col) in enumerate([(H4, 4, "0.25", "#a8cdb0"), (H16, 16, "0.12", LEAF2)]):
        y0, hh = 92 + k * 104, 80
        b.append(line(x0, y0 + hh, x0 + w, y0 + hh, INK, 1.2))
        bw = w / len(h)
        for i, c in enumerate(h):
            if c:
                bh = c / 291 * hh
                b.append(rect(x0 + i * bw, y0 + hh - bh, bw, bh, col, "white"))
        b.append(text(x0 + w + 10, y0 + 40, f"{n} plants", 13, "600"))
        b.append(text(x0 + w + 10, y0 + 58, f"SE {se}", 13, "600", MARI))
    for t in (5, 5.5, 6, 6.5, 7):
        xt = x0 + (t - 5) / 2 * w
        b += [line(xt, 92 + 104 + 80, xt, 92 + 104 + 84, INK, 1), text(xt, 92 + 104 + 98, f"{t:g}", 12, anchor="middle", fill=GREY)]
    b.append(text(x0 + w / 2, 312, "mean of one experiment", 12.5, anchor="middle"))
    b.append(text(20, 340, "SE = sd / √n: 4 times the plants, half the noise.", 13, "600", LEAF))
    # B: pairing shrinks the noise
    bx = 440
    b.append(line(420, 46, 420, 350, SAGE2, 1))
    b.append(text(bx, 58, "B · Same signal, less noise: pairing", 14, "600"))
    b.append(text(bx, 78, "FRK1 ΔCt in 6 plants, one leaf mock, one leaf flg22", 12.5, fill=GREY, style="italic"))
    for k, (title, paired) in enumerate([("unpaired", False), ("paired by plant", True)]):
        px = bx + 36 + k * 172
        body, X, Y = frame(px, 116, 112, 140, 0, 1, 4.5, 9.5, yticks=(5, 7, 9) if k == 0 else (),
                           ylabel="ΔCt" if k == 0 else None)
        b += body
        b.append(text(px + 56, 108, title, 13, "600", anchor="middle"))
        xm, xf = px + 30, px + 82
        for _, mo, fl in FRK1:
            if paired:
                b.append(line(xm, Y(mo), xf, Y(fl), LEAF2, 1.2))
            b += [dot(xm, Y(mo), 3.6, CTRL), dot(xf, Y(fl), 3.6, LEAF)]
        b += [text(xm, 272, "mock", 12, anchor="middle", fill=GREY), text(xf, 272, "flg22", 12, anchor="middle", fill=GREY)]
    res = [("−0.49 / 0.79", "t = −0.62, p = 0.55"), ("−0.49 / 0.094", "t = −5.2, p = 0.003")]
    for k, (frac, tp) in enumerate(res):
        px = bx + 36 + k * 172
        b.append(code(px + 56, 294, frac, 12.5, INK, "middle"))
        b.append(text(px + 56, 312, tp, 12.5, "600", MARI if k == 0 else LEAF, "middle"))
    b.append(text(bx, 340, "The plants vary; the change within a plant does not.", 13, "600", LEAF))
    # the formula
    b.append(box(20, 360, 760, 44, SAGE, SAGE2, 8))
    b.append(text(36, 387, "t =", 15, "600", LEAF))
    b.append(text(70, 387, "signal / noise  =  difference of means / its standard error", 14, "600"))
    b.append(text(520, 387, "p: how often no effect gives a t this large", 12.5, fill=GREY, style="italic"))
    return svg(800, 416, b, "Panel A: 1,000 simulated means of 4 plants spread with a standard error of 0.25, means of 16 plants with 0.12. Panel B: FRK1 in 6 plants; the same difference of -0.49 divided by an unpaired standard error of 0.79 gives t = -0.62, p = 0.55, and divided by the paired standard error of 0.094 gives t = -5.2, p = 0.003")


# 3. A factor becomes columns ----------------------------------------------------------------
SAMPLES = [("S01", "control", "A"), ("S02", "control", "A"), ("S03", "control", "A"), ("S04", "control", "A"),
           ("S05", "heat", "A"), ("S06", "heat", "A"), ("S07", "control", "B"), ("S08", "control", "B"),
           ("S09", "heat", "B"), ("S10", "heat", "B"), ("S11", "heat", "B"), ("S12", "heat", "B")]


def design_figure():
    b = [text(20, 28, "A model sees a factor as columns of 0 and 1", 17, "600", LEAF),
         text(20, 50, "The case study's 12 samples, and the matrix that lm(y ~ batch + treatment) actually fits", 13, fill=GREY)]
    rh, y0 = 20, 64
    b += table(20, y0, ["sample", "treatment", "batch"], [list(s) for s in SAMPLES], cw=[58, 80, 52], rh=rh,
               fills=[GROUP[0] if t == "control" else GROUP[1] for _, t, _ in SAMPLES])
    b += arrow(222, y0 + 140, 318, y0 + 140)
    b.append(code(270, y0 + 128, "model.matrix()", 12, LEAF, "middle", "600"))
    cols = [("(Intercept)", "k"), ("batchB", "b"), ("treatmentheat", "c")]
    cw, mx = 100, 330
    for j, (name, key) in enumerate(cols):
        x = mx + j * cw
        b.append(rect(x, y0, cw, rh + 2, COL[key][0], "white"))
        b.append(code(x + cw / 2, y0 + 15, name, 12, "white", "middle", "600"))
        for i, (_, t, bt) in enumerate(SAMPLES):
            v = 1 if (j == 0 or (j == 1 and bt == "B") or (j == 2 and t == "heat")) else 0
            b.append(rect(x, y0 + rh * (i + 1) + 2, cw, rh, COL[key][1] if v else "white", SAGE2))
            b.append(text(x + cw / 2, y0 + rh * (i + 1) + 17, str(v), 13, "600" if v else "normal",
                          INK if v else "#999", "middle"))
    # what each coefficient means
    kx = mx + 3 * cw + 18
    b.append(text(kx, y0 + 14, "One coefficient each:", 13, "600"))
    notes = [("(Intercept)", "k", ["control in batch A,", "the reference"]),
             ("batchB", "b", ["batch B − batch A,", "at the same treatment"]),
             ("treatmentheat", "c", ["heat − control,", "within the same batch"])]
    for i, (name, key, lines) in enumerate(notes):
        y = y0 + 34 + i * 64
        w = 7.6 * len(name) + 12
        b.append(rect(kx, y, w, 20, COL[key][1], extra=' rx="4"'))
        b.append(code(kx + 6, y + 14, name, 12, INK))
        for m, s in enumerate(lines):
            b.append(text(kx, y + 38 + m * 17, s, 12.5))
    b.append(text(kx, y0 + 248, "The reference level is", 12.5, fill=GREY, style="italic"))
    b.append(text(kx, y0 + 265, "the one with no column.", 12.5, fill=GREY, style="italic"))
    # confounding
    yc = y0 + rh * 13 + 30
    b.append(box(20, yc, 760, 50, "white", MARI, 8, 1.4))
    b.append(text(34, yc + 21, "Confounded design:", 13, "600", MARI))
    b.append(text(154, yc + 21, "if every heat sample were in batch B, the batchB and treatmentheat columns", 13))
    b.append(text(34, yc + 40, "would be identical, and no fit could split the difference between them: lm() reports NA.", 13))
    return svg(800, yc + 62, b, "The case study's sample sheet of 12 samples with treatment and batch, turned by model.matrix into three columns of ones and zeros: an intercept, batchB and treatmentheat, each with the meaning of its coefficient; if treatment and batch coincided, two columns would be identical")


# 4. Thousands of tests ----------------------------------------------------------------------
RAW_FALSE = [116, 179, 199, 218, 227, 237, 277, 329, 334, 353, 395, 415, 462, 479, 512, 522, 580, 637, 653, 656, 698,
             715, 719, 782, 790, 815, 817, 822, 832, 839, 852, 860, 868, 878, 887, 909, 923, 984, 1041, 1079, 1094,
             1108, 1123, 1141, 1147, 1159, 1195, 1281, 1282, 1296, 1312, 1344, 1354, 1361, 1377, 1453, 1492, 1522,
             1555, 1572, 1574, 1616, 1622, 1628, 1632, 1652, 1655, 1672, 1702, 1797, 1809, 1824, 1831, 1867, 1885,
             1891, 1907, 1908, 1911, 1919, 1976, 2000]
BH_FALSE = [395, 462, 868, 1797]
BH_MISSED = [4, 9, 10, 11, 13, 19, 20, 33, 35, 40, 46, 51, 55, 57, 59, 60, 61, 68, 97]
BONF_FOUND = [1, 17, 21, 23, 26, 27, 30, 41, 42, 45, 47, 64, 65, 74, 79, 83]


def many_tests_figure():
    b = [text(20, 28, "Thousands of tests: false positives come with the territory", 17, "600", LEAF),
         text(20, 50, "2,000 simulated genes, one dot each; only the first 100 (the top two rows) really change", 13, fill=GREY)]
    sp, ncol = 5, 50
    b.append(f'<defs><pattern id="nul" x="0" y="0" width="{sp}" height="{sp}" patternUnits="userSpaceOnUse">'
             f'<circle cx="{sp / 2}" cy="{sp / 2}" r="1.5" fill="#d3d8d4"/></pattern></defs>')
    panels = [("p < 0.05, no correction", "182 called: 100 true, 82 false", set(range(1, 101)), set(RAW_FALSE)),
              ("BH, FDR < 0.05", "85 called: 81 true, 4 false", set(range(1, 101)) - set(BH_MISSED), set(BH_FALSE)),
              ("Bonferroni < 0.05", "16 called: 16 true, 0 false", set(BONF_FOUND), set())]
    for k, (title, count, found, false) in enumerate(panels):
        x0, y0 = 20 + k * 260, 96
        b.append(text(x0, 82, title, 14, "600"))
        b.append(rect(x0, y0, ncol * sp, 40 * sp, "url(#nul)"))
        for g in range(1, 2001):
            cx, cy = x0 + ((g - 1) % ncol) * sp + sp / 2, y0 + ((g - 1) // ncol) * sp + sp / 2
            if g <= 100:
                b.append(dot(cx, cy, 2.1, LEAF) if g in found else dot(cx, cy, 1.7, "white", LEAF, 0.9))
            elif g in false:
                b.append(dot(cx, cy, 2.4, MARI))
        b.append(text(x0, y0 + 40 * sp + 22, count, 13, "600", MARI if k == 0 else LEAF))
    ly = 346
    leg = [(lambda x, y: dot(x, y, 4, LEAF), "real change, called"),
           (lambda x, y: dot(x, y, 3.4, "white", LEAF, 1.4), "real change, missed"),
           (lambda x, y: dot(x, y, 4, MARI), "false positive"),
           (lambda x, y: dot(x, y, 3, "#d3d8d4"), "no change, not called")]
    x = 24
    for f, s in leg:
        b += [f(x + 5, ly - 4), text(x + 16, ly, s, 12.5)]
        x += 16 + 7 * len(s) + 26
    b.append(text(24, 374, "With 2,000 tests at 0.05, about 100 false positives are expected even when nothing changes.", 13))
    b.append(text(24, 394, "BH keeps the share of false calls near 5%; Bonferroni avoids every one and misses most real changes.", 13))
    return svg(800, 408, b, "Three grids of 2,000 dots, one per simulated gene, with a real change in the first 100: without correction 182 genes are called, 82 of them false; Benjamini-Hochberg calls 85 with 4 false; Bonferroni calls 16, none false, and misses 84 real changes")


# 5. Samples are points in gene space --------------------------------------------------------
# sample, treatment, batch, HSP101, gene1191, PC1, PC2
SPACE = [("S01", "control", "A", 2.447, 8.551, -18.91, 5.26), ("S02", "control", "A", 3.559, 9.047, -19.61, 6.37),
         ("S03", "control", "A", 3.118, 8.582, -18.64, 5.20), ("S04", "control", "A", 3.146, 9.111, -19.14, 5.02),
         ("S05", "heat", "A", 9.055, 8.664, -11.49, -18.91), ("S06", "heat", "A", 9.063, 8.736, -10.58, -18.69),
         ("S07", "control", "B", 3.493, 10.886, 10.90, 18.52), ("S08", "control", "B", 2.712, 10.216, 11.16, 18.61),
         ("S09", "heat", "B", 8.831, 10.819, 18.85, -6.00), ("S10", "heat", "B", 8.918, 10.440, 18.63, -5.90),
         ("S11", "heat", "B", 8.565, 10.639, 18.79, -4.43), ("S12", "heat", "B", 8.456, 10.748, 20.04, -5.04)]


def sample_dot(x, y, treat, batch):
    col = HEAT if treat == "heat" else CTRL
    return dot(x, y, 5, col if batch == "B" else "white", col, 2)


def gene_space_figure():
    b = [text(20, 28, "Each sample is a point; each gene is an axis", 17, "600", LEAF),
         text(20, 50, "The case study's 12 samples: rows of t(m), 12 samples × 2,000 genes", 13, fill=GREY)]
    # A: two genes
    b.append(text(20, 80, "A · Two genes, two axes", 14, "600"))
    body, X, Y = frame(80, 96, 250, 190, 2, 10, 8, 11.5, xticks=(2, 4, 6, 8, 10), yticks=(8, 9, 10, 11),
                       xlabel="HSP101 (log2 CPM)", ylabel="gene1191")
    b += body
    s1, s7 = SPACE[0], SPACE[6]
    b.append(line(X(s1[3]), Y(s1[4]), X(s7[3]), Y(s7[4]), LEAF, 1.6, "5 3"))
    b.append(text((X(s1[3]) + X(s7[3])) / 2 + 12, (Y(s1[4]) + Y(s7[4])) / 2 + 4, "distance", 12.5, "600", LEAF))
    for s in SPACE:
        b.append(sample_dot(X(s[3]), Y(s[4]), s[1], s[2]))
    b.append(text(80, 344, "HSP101 separates heat; gene1191 separates batch.", 12.5))
    # B: all genes, PCA
    b.append(text(440, 80, "B · 2,000 genes: PCA finds the widest axes", 14, "600"))
    body, X, Y = frame(500, 96, 250, 190, -25, 25, -25, 25, xticks=(-20, 0, 20), yticks=(-20, 0, 20),
                       xlabel="PC1 (43%): the batch", ylabel="PC2 (21%): heat")
    b += body
    for s in SPACE:
        b.append(sample_dot(X(s[5]), Y(s[6]), s[1], s[2]))
    b.append(text(500, 344, "Colour by everything in the sample sheet.", 12.5))
    # legend and the three tools
    lx, ly = 20, 372
    for i, (t, bt, s) in enumerate([("control", "A", "control, batch A"), ("control", "B", "control, batch B"),
                                    ("heat", "A", "heat, batch A"), ("heat", "B", "heat, batch B")]):
        x = lx + i * 160
        b += [sample_dot(x + 8, ly - 4, t, bt), text(x + 20, ly, s, 12.5)]
    tools = [("dist()", "one number per pair of points"), ("hclust()", "join the nearest points first"),
             ("prcomp()", "turn the axes to the widest spread")]
    for i, (f, s) in enumerate(tools):
        x = 20 + i * 262
        b.append(code(x, 402, f, 12.5, LEAF, weight="600"))
        b.append(text(x + 8 * len(f) + 8, 402, s, 12.5))
    return svg(800, 416, b, "The case study's 12 samples as points: with two genes as axes, HSP101 separates heat from control and gene1191 separates the two batches, and a distance is the line between two points; with all 2,000 genes, PCA finds PC1 (43%), which separates the batches, and PC2 (21%), which separates heat")


def main(out):
    out.mkdir(parents=True, exist_ok=True)
    (out / "units.svg").write_text(units_figure())
    (out / "signal-noise.svg").write_text(signal_noise_figure())
    (out / "design-matrix.svg").write_text(design_figure())
    (out / "many-tests.svg").write_text(many_tests_figure())
    (out / "gene-space.svg").write_text(gene_space_figure())
    print("written to", out)


if __name__ == "__main__":
    main(Path(sys.argv[1]))
