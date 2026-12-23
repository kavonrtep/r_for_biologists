"""Draw the module 10 mental-model figures as SVG (Herbarium colours).

Run: python3 scripts/figures/mental_models_10.py website/lessons/10-genomic-ranges/figures
"""
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).parent))
from mental_models_04 import svg, text, arrow, LEAF, LEAF2, SAGE, SAGE2, MARI, INK, GROUP  # noqa: E402  (the module 4 script draws only when run)

OUT = Path(sys.argv[1])
OUT.mkdir(parents=True, exist_ok=True)
GREY = "#555"


def rect(x, y, w, h, fill, stroke=None, extra=""):
    s = f' stroke="{stroke}"' if stroke else ""
    return f'<rect x="{x}" y="{y}" width="{w}" height="{h}" fill="{fill}"{s}{extra}/>'


def line(x1, y1, x2, y2, colour=INK, width=1.5, dash=""):
    d = f' stroke-dasharray="{dash}"' if dash else ""
    return f'<line x1="{x1}" y1="{y1}" x2="{x2}" y2="{y2}" stroke="{colour}" stroke-width="{width}"{d}/>'


# 1. Bases and boundaries
b = [text(20, 28, "Count the bases, or count the boundaries", 17, "600", LEAF)]
x0, cw, y = 80, 64, 80
for i in range(7):
    fill = GROUP[0] if 1 <= i <= 3 else SAGE
    b.append(rect(x0 + i * cw, y, cw, 44, fill, SAGE2))
    b.append(text(x0 + i * cw + cw / 2, y + 28, str(i + 1), 16, "600", anchor="middle"))
for i in range(8):
    b.append(line(x0 + i * cw, y - 6, x0 + i * cw, y + 56, LEAF2, 1.2))
    b.append(text(x0 + i * cw, y + 74, str(i), 15, "600", MARI, "middle"))
b += [text(20, y + 28, "bases", 14, "600", anchor="start"), text(20, y + 74, "gaps", 14, "600", MARI)]
b.append(text(x0, y - 18, "The highlighted interval covers three bases.", 14, fill=GREY))
b += [text(x0 + 7 * cw + 30, y + 22, "One-based, both ends included", 14, "600"),
      text(x0 + 7 * cw + 30, y + 40, "start 2, end 4: width = 4 − 2 + 1 = 3", 13),
      text(x0 + 7 * cw + 30, y + 56, "GFF, VCF, SAM, Bioconductor", 12, fill=GREY)]
b += [text(x0 + 7 * cw + 30, y + 88, "Zero-based, end excluded", 14, "600", MARI),
      text(x0 + 7 * cw + 30, y + 106, "start 1, end 4: width = 4 − 1 = 3", 13),
      text(x0 + 7 * cw + 30, y + 122, "BED, BAM, Python slices", 12, fill=GREY)]
(OUT / "bases-and-boundaries.svg").write_text(svg(860, 220, b, "Seven bases numbered 1 to 7 inside the cells and boundaries numbered 0 to 7 between them; the same three-base interval is 2 to 4 one-based and 1 to 4 zero-based"))

# 2. Two families of operations
scale = lambda p: 120 + p * 0.55   # genome position 0..1000 -> px
peaks = [(100, 219), (180, 299), (400, 479), (900, 949)]


def track(y, label, ivs, colour=LEAF2, note=None, h=14):
    out = [text(20, y + 11, label, 13, "600"), line(scale(0), y + h / 2, scale(1000), y + h / 2, SAGE2, 1)]
    for s, e in ivs:
        out.append(rect(scale(s), y, max(2, scale(e) - scale(s)), h, colour, extra=' rx="2"'))
    if note:
        out.append(text(scale(1000) + 16, y + 11, note, 13, fill=GREY, style="italic"))
    return out


b = [text(20, 28, "Two families: each interval alone, or the set as a whole", 17, "600", LEAF)]
b += track(50, "peaks", peaks, note="4 intervals")
b += [text(20, 98, "Intra-range: one in, one out (like mutate)", 14, "600", LEAF)]
b += track(112, "shift(+60)", [(s + 60, e + 60) for s, e in peaks], note="4 intervals, moved")
b += track(140, "resize(30)", [(s, s + 29) for s, e in peaks], note="4 intervals, 30 wide")
b += track(168, "flank(50)", [(s - 50, s - 1) for s, e in peaks], note="4 intervals, just before each")
b += [text(20, 214, "Inter-range: the set in, a new set out (like summarise)", 14, "600", MARI)]
b += track(228, "reduce()", [(100, 299), (400, 479), (900, 949)], MARI, "3 intervals: overlaps merged")
b += track(256, "gaps()", [(0, 99), (300, 399), (480, 899), (950, 1000)], MARI, "the stretches in between")
b += track(284, "disjoin()", [(100, 179), (180, 219), (220, 299), (400, 479), (900, 949)], MARI, "5 pieces, none overlapping")
for x in (scale(180), scale(219)):
    b.append(line(x, 50, x, 300, MARI, 0.8, "3 3"))
(OUT / "two-families.svg").write_text(svg(860, 316, b, "Four peaks transformed by shift, resize and flank, which keep four intervals, and by reduce, gaps and disjoin, which return a different number of intervals"))

# 3. Direction is relative to the strand
b = [text(20, 28, "Upstream depends on the strand", 17, "600", LEAF)]
pos = lambda p: 60 + p * 0.08   # 0..9000 -> px
for k, (strand, s, e) in enumerate([("+", 2000, 5000), ("−", 2000, 5000)]):
    y = 70 + k * 120
    b.append(line(pos(0), y + 10, pos(9000), y + 10, SAGE2, 1))
    b.append(rect(pos(s), y, pos(e) - pos(s), 20, LEAF2, extra=' rx="3"'))
    tss = s if strand == "+" else e
    direction = 1 if strand == "+" else -1
    b += arrow(pos(tss), y - 8, pos(tss) + direction * 60, y - 8)
    b.append(text(pos(tss), y - 16, "TSS", 12, "600", LEAF, "middle"))
    b.append(text(pos(s) + (pos(e) - pos(s)) / 2, y + 15, f"gene on {strand} strand", 13, "600", "white", "middle"))
    if strand == "+":
        b.append(rect(pos(tss - 2000), y + 30, pos(2200) - pos(0), 14, GROUP[0], LEAF2))
        b.append(text(pos(tss - 2000), y + 60, "promoters(): 2000 before the TSS, 200 into the gene", 12))
    else:
        b.append(rect(pos(tss - 199), y + 30, pos(2200) - pos(0), 14, GROUP[0], LEAF2))
        b.append(text(pos(tss - 199), y + 60, "promoters(): to the right, because the gene is read leftwards", 12))
        b.append(rect(pos(s - 2000), y + 66, pos(2200) - pos(0), 14, "white", MARI, ' stroke-dasharray="4 3"'))
        b.append(text(pos(s - 2000), y + 96, "start − 2000 by hand: the wrong side of the gene", 12, "600", MARI))
(OUT / "strand-direction.svg").write_text(svg(820, 300, b, "A gene on the plus strand with its promoter to the left, and a gene on the minus strand with its promoter to the right; a window computed from the start coordinate by hand lands on the wrong side of the minus-strand gene"))

# 4. Overlap is a join by position
b = [text(20, 28, "An overlap is a join by position: count the right thing", 17, "600", LEAF)]
px = lambda p: 140 + p * 0.6
prom = [(50, 300), (380, 560), (700, 900)]
pk = [(80, 140), (240, 420), (600, 650), (760, 820), (800, 860)]
b.append(text(20, 76, "promoters", 13, "600"))
for i, (s, e) in enumerate(prom):
    b.append(rect(px(s), 64, px(e) - px(s), 16, GROUP[0], LEAF2))
    b.append(text(px(s) + 4, 58, f"p{i + 1}", 12, "600", LEAF))
b.append(text(20, 136, "peaks", 13, "600"))
hits = []
for i, (s, e) in enumerate(pk):
    yk = 124 if i != 4 else 150   # k5 overlaps k4: give it a second lane
    b.append(rect(px(s), yk, px(e) - px(s), 16, MARI))
    b.append(text(px(e) + 6 if i == 4 else px(s) + 4, yk + 13 if i == 4 else 156, f"k{i + 1}", 12, "600", MARI))
    for j, (ps, pe) in enumerate(prom):
        if s <= pe and ps <= e:
            hits.append((i, j))
            b.append(line(px(max(s, ps)) + 4, yk, px(max(s, ps)) + 4, 80, INK, 1.2, "3 2"))
ty = 196
b += [text(20, ty, "The same overlaps, three counts:", 14, "600"),
      text(20, ty + 24, f"{len(hits)} pairs (the Hits object)", 14),
      text(260, ty + 24, f"{len({i for i, _ in hits})} of {len(pk)} peaks touch a promoter", 14),
      text(520, ty + 24, f"{len({j for _, j in hits})} of {len(prom)} promoters have a peak", 14),
      text(20, ty + 48, "k2 touches two promoters; p3 holds two peaks; k3 has none.", 13, fill=GREY, style="italic")]
(OUT / "overlap-join.svg").write_text(svg(760, 260, b, "Three promoters and five peaks with dashed lines at each overlap: five pairs, four of five peaks touching a promoter, and three of three promoters with a peak"))

# 5. Think in runs
b = [text(20, 28, "Coverage: think in runs, not in bases", 17, "600", LEAF)]
cx = lambda p: 120 + p * 0.7
reads = [(0, 300), (100, 400), (150, 350), (500, 700)]
for i, (s, e) in enumerate(reads):
    b.append(rect(cx(s), 50 + i * 18, cx(e) - cx(s), 12, LEAF2, extra=' rx="2"'))
b.append(text(20, 80, "intervals", 13, "600"))
events = sorted({p for r in reads for p in r} | {800})
depth = lambda p: sum(s <= p < e for s, e in reads)
base = 210
b.append(text(20, base - 20, "coverage", 13, "600"))
pts = []
for a, c in zip(events, events[1:]):
    d = depth(a)
    pts += [(cx(a), base - d * 20), (cx(c), base - d * 20)]
b.append('<polyline fill="none" stroke="' + MARI + '" stroke-width="2.4" points="' +
         " ".join(f"{x},{y}" for x, y in pts) + '"/>')
b.append(line(cx(0), base, cx(800), base, SAGE2, 1))
runs = []
for a, c in zip(events, events[1:]):
    runs.append((depth(a), c - a))
for a in events:
    b.append(line(cx(a), 46, cx(a), base + 6, GREY, 0.6, "2 3"))
b.append(text(20, base + 34, "runs", 13, "600"))
for (d, n), a, c in zip(runs, events, events[1:]):
    b.append(text((cx(a) + cx(c)) / 2, base + 34, f"{d}×{n}", 13, "600", LEAF, "middle"))
b.append(text(120, base + 60, f"{len(runs)} runs (value × length) describe all {events[-1]} positions; "
              "the depth changes only where an interval starts or ends.", 13, fill=GREY, style="italic"))
(OUT / "coverage-runs.svg").write_text(svg(760, base + 76, b, "Four overlapping intervals, the coverage depth drawn as a step line above the axis, and the same coverage written as a few runs of value times length"))
print("written to", OUT)
