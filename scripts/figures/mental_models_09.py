"""Draw the module 9 mental-model figures as SVG (Herbarium colours).

Run: python3 scripts/figures/mental_models_09.py website/lessons/09-sequence-analysis/figures
"""
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).parent))
from svgkit import svg, text, arrow, rect, line, GREY, LEAF, LEAF2, SAGE, SAGE2, MARI, INK, GROUP, MONO  # noqa: E402

OUT = Path(sys.argv[1])
OUT.mkdir(parents=True, exist_ok=True)

CDS = "ATGGCTTCAGGTGTTTAA"
PAIR = {"A": "T", "T": "A", "C": "G", "G": "C"}
comp = lambda s: "".join(PAIR[c] for c in s)
PALE = "#fbd9b0"


def letter(x, y, s, size=15, weight="600", fill=INK):
    return f'<text x="{x}" y="{y}" font-size="{size}" font-weight="{weight}" fill="{fill}" text-anchor="middle" {MONO}>{s}</text>'


def strip(x, y, seq, cw, h=26, fills=None, numbers=False, size=15):
    out = []
    for i, c in enumerate(seq):
        f = (fills or {}).get(i + 1, SAGE)
        out.append(rect(x + i * cw, y, cw, h, f, "white"))
        out.append(letter(x + i * cw + cw / 2, y + h / 2 + 5, c, size))
        if numbers:
            out.append(text(x + i * cw + cw / 2, y + h + 15, str(i + 1), 12, fill=GREY, anchor="middle"))
    return out


def outline(x, y, w, h, colour=MARI):
    return f'<rect x="{x}" y="{y}" width="{w}" height="{h}" fill="none" stroke="{colour}" stroke-width="2.6" rx="3"/>'


# 1. One sequence or a set
b = [text(20, 28, "A sequence is numbered letters; a set is a list of them", 17, "600", LEAF)]
x0, cw = 120, 28
b.append(text(20, 79, "cds", 14, "600"))
b.append(text(20, 95, "DNAString", 12, fill=GREY))
b += strip(x0, 62, CDS, cw, fills={i: GROUP[1] for i in range(4, 10)}, numbers=True)
b.append(outline(x0 + 3 * cw, 62, 6 * cw, 26))
b.append(text(x0 + 3 * cw, 54, "subseq(cds, 4, 9) → GCTTCA", 13, "600", MARI))
b.append(text(x0 + 18 * cw + 14, 80, "length(cds) = 18 bases", 13, "600"))
genes = [("FRK1", "ATGGCTTCAGGTGTTTAA"), ("WRKY", "ATGAAACCGGTTTAG"), ("PR1", "ATGTCTAACGTGGCAAGCTAA")]
y = 150
b.append(text(20, y - 14, "genes: a DNAStringSet", 14, "600"))
cw2 = 22
for k, (name, seq) in enumerate(genes):
    yy = y + k * 30
    b.append(text(x0 - 10, yy + 18, name, 13, "600", anchor="end"))
    b += strip(x0, yy, seq, cw2, h=24, size=13)
    b.append(text(x0 + len(seq) * cw2 + 10, yy + 17, f"width {len(seq)}", 13, "600", LEAF))
bx = x0 + 21 * cw2 + 80
b.append(line(bx, y, bx, y + 84, MARI, 2))
b.append(text(bx + 10, y + 38, "length(genes) = 3", 13, "600", MARI))
b.append(text(bx + 10, y + 56, "sequences, not bases", 12, fill=GREY))
b.append(text(20, y + 116, "genes[2] is still a set of one; genes[[2]] is the DNAString itself. Positions start at 1 and include both ends.",
              12.5, fill=GREY, style="italic"))
(OUT / "sequence-or-set.svg").write_text(svg(820, 282, b, "The 18-base coding sequence drawn as numbered cells with positions 4 to 9 outlined as subseq(cds, 4, 9), GCTTCA; below, a set of three sequences of widths 18, 15 and 21, whose length is 3"))

# 2. Reverse complement is two steps
b = [text(20, 28, "The other strand: complement, then reverse", 17, "600", LEAF)]
x0, cw = 200, 30
rows = [("cds", "5′ → 3′", CDS, LEAF), ("complement()", "3′ → 5′", comp(CDS), GREY),
        ("reverseComplement()", "5′ → 3′", comp(CDS)[::-1], LEAF)]
ys = [56, 136, 216]
for (name, direction, seq, colour), yy in zip(rows, ys):
    b.append(text(20, yy + 13, name, 13, "600"))
    b.append(text(20, yy + 30, direction, 12, "600", colour))
    b += strip(x0, yy, seq, cw)
b += arrow(x0 + 9 * cw, ys[0] + 30, x0 + 9 * cw, ys[1] - 4)
b.append(text(x0 + 9 * cw + 12, ys[0] + 52, "pair each base: A↔T, C↔G", 13, "600", LEAF))
for i in (0, 5, 12, 17):   # crossing lines show the order reversing
    b.append(line(x0 + i * cw + cw / 2, ys[1] + 30, x0 + (17 - i) * cw + cw / 2, ys[2] - 4, LEAF2, 1.2, "4 3"))
b.append(text(20, ys[1] + 60, "then read it backwards", 13, "600", LEAF))
yy = 290
b.append(text(20, yy + 13, "reverse() alone", 13, "600", MARI))
b.append(text(20, yy + 30, "no strand at all", 12, "600", MARI))
b += strip(x0, yy, CDS[::-1], cw, fills={i: "white" for i in range(1, 19)})
b.append(f'<rect x="{x0}" y="{yy}" width="{18 * cw}" height="26" fill="none" stroke="{MARI}" stroke-width="1.6" stroke-dasharray="5 4"/>')
(OUT / "reverse-complement.svg").write_text(svg(800, 336, b, "ATGGCTTCAGGTGTTTAA complemented to TACCGAAGTCCACAAATT, read three to five prime, then reversed to TTAAACACCTGAAGCCAT, the other strand read five to three prime; reverse alone gives AATTTGTGGACTTCGGTA, which is no strand"))

# 3. Six reading frames
b = [text(20, 28, "Six reading frames, one protein", 17, "600", LEAF)]
x0, cw = 130, 30
fwd = [("+1", 1, "MASGV*"), ("+2", 2, "WLQVF"), ("+3", 3, "GFRCL")]
rev = [("−1", 18, "LNT*SH"), ("−2", 17, "*TPEA"), ("−3", 16, "KHLKP")]


def codons(y, start, aa, forward):
    out = []
    for k, a in enumerate(aa):
        first = start + 3 * k if forward else start - 3 * k - 2   # leftmost position of the codon
        xs = x0 + (first - 1) * cw
        stop = a == "*"
        out.append(rect(xs + 1, y, 3 * cw - 2, 22, PALE if stop else GROUP[0], MARI if stop else LEAF2, ' rx="4"'))
        out.append(letter(xs + 1.5 * cw, y + 16, a, 14, fill=MARI if stop else LEAF))
    return out


for k, (label, s, aa) in enumerate(fwd):
    y = 50 + k * 28
    b.append(text(20, y + 16, f"frame {label}", 13, "600"))
    b += codons(y, s, aa, True)
b.append(text(x0 + 18 * cw + 10, 66, "ATG … stop:", 13, "600", LEAF))
b.append(text(x0 + 18 * cw + 10, 82, "the protein", 13, "600", LEAF))
ys = 144
b.append(text(20, ys + 18, "+ strand 5′→3′", 12, "600"))
b += strip(x0, ys, CDS, cw, numbers=False)
b.append(text(20, ys + 46, "− strand 3′←5′", 12, "600"))
b += strip(x0, ys + 28, comp(CDS), cw, fills={i: SAGE2 for i in range(1, 19)})
for i in range(18):
    b.append(text(x0 + i * cw + cw / 2, ys + 70, str(i + 1), 11, fill=GREY, anchor="middle"))
for k, (label, s, aa) in enumerate(rev):
    y = ys + 92 + k * 28
    b.append(text(20, y + 16, f"frame {label}", 13, "600"))
    b += codons(y, s, aa, False)
b += arrow(x0 + 18 * cw + 60, ys + 104, x0 + 18 * cw + 10, ys + 104)
b.append(text(x0 + 18 * cw + 10, ys + 126, "read right", 13, "600", LEAF))
b.append(text(x0 + 18 * cw + 10, ys + 142, "to left", 13, "600", LEAF))
b.append(text(20, ys + 196, "Shift the start by one base and every codon changes; the wrong frames run, and stop codons (orange) give them away.",
              12.5, fill=GREY, style="italic"))
(OUT / "six-frames.svg").write_text(svg(800, ys + 212, b, "The 18-base coding sequence and its complement with the codons of six reading frames drawn as boxes: frame +1 gives MASGV and a stop, frames +2 and +3 give WLQVF and GFRCL, and the three frames of the other strand give LNT*SH, *TPEA and KHLKP"))

# 4. A search sees one strand, letter by letter
DNA = "GGATCCAAAGAATTCTTTGGATCC"
b = [text(20, 28, "A search reads one strand, and reads N as a letter", 17, "600", LEAF)]
x0, cw = 110, 26
yt = 90
b.append(text(20, yt + 17, "+ 5′→3′", 13, "600"))
b.append(text(20, yt + 45, "− 3′←5′", 13, "600"))
b += strip(x0, yt, DNA, cw, size=14)
b += strip(x0, yt + 28, comp(DNA), cw, fills={i: SAGE2 for i in range(1, 25)}, size=14)
for i in range(0, 24, 1):
    if (i + 1) in (1, 5, 10, 15, 18, 20, 24):
        b.append(text(x0 + i * cw + cw / 2, yt + 72, str(i + 1), 11, fill=GREY, anchor="middle"))
b.append(outline(x0 + 17 * cw, yt, 3 * cw, 26))
b += arrow(x0 + 17 * cw, yt - 14, x0 + 20 * cw, yt - 14, colour=MARI)
b.append(text(x0 + 17 * cw, yt - 22, "TGG at 18: NGG on the + strand", 13, "600", MARI))
b.append(outline(x0 + 4 * cw, yt + 28, 3 * cw, 26))
b += arrow(x0 + 7 * cw, yt + 88, x0 + 4 * cw, yt + 88, colour=MARI)
b.append(text(x0 + 4 * cw, yt + 106, "TGG read leftwards: NGG on the − strand,", 13, "600", MARI))
b.append(text(x0 + 4 * cw, yt + 122, "seen on the + strand as CCA at 5 (CCN)", 13, "600", MARI))
rows = [('countPattern("NGG", dna)', "0", "N is a letter, and dna has none"),
        ('countPattern("NGG", dna, fixed = FALSE)', "1", "the + strand only"),
        ('… reverseComplement(dna), fixed = FALSE)', "1", "the − strand site"), ]
ty = yt + 150
for k, (code, n, note) in enumerate(rows):
    yy = ty + k * 24
    b.append(f'<text x="20" y="{yy}" font-size="12.5" fill="{INK}" {MONO}>{code.replace("&", "&amp;")}</text>')
    b.append(text(400, yy, n, 14, "600", LEAF, "middle"))
    b.append(text(430, yy, note, 13, fill=GREY))
(OUT / "both-strands.svg").write_text(svg(780, ty + 72, b, "A 24-base sequence and its complement; TGG at positions 18 to 20 is an NGG site on the plus strand, and CCA at positions 5 to 7 is an NGG site on the minus strand read leftwards; NGG with fixed letters finds 0, with ambiguity codes 1 on the plus strand, and 1 more on the reverse complement"))

# 5. Sliding windows
b = [text(20, 28, "A sliding window: n − w + 1 values, each labelled by its start", 17, "600", LEAF)]
x0, cw = 120, 30
gc = [3, 3, 4, 3, 3, 3, 3, 4, 3, 3, 2, 1, 1]   # letterFrequencyInSlidingView(cds, 6, "GC")
b.append(text(20, 67, "cds", 14, "600"))
b += strip(x0, 50, CDS, cw, fills={i + 1: GROUP[1] for i, c in enumerate(CDS) if c in "GC"}, numbers=True)
y0 = 98
b.append(text(20, y0 + 10, "windows", 13, "600"))
b.append(text(20, y0 + 26, "of 6 bases", 13, fill=GREY))
for i, g in enumerate(gc):
    yy = y0 + i * 15
    b.append(rect(x0 + i * cw + 2, yy, 6 * cw - 4, 11, LEAF2 if i else MARI, extra=' rx="3"'))
    b.append(f'<circle cx="{x0 + i * cw + 6}" cy="{yy + 5.5}" r="3" fill="white"/>')
    b.append(text(x0 + (i + 6) * cw + 8, yy + 10, f"{g}", 12, "600", LEAF))
b.append(text(x0 + 19 * cw - 6, y0 + 10, "G+C", 12, "600", LEAF))
b.append(text(x0 + 19 * cw - 6, y0 + 26, "in each", 12, fill=GREY))
ty = y0 + 13 * 15 + 26
b += [text(20, ty, "18 bases, windows of 6: 18 − 6 + 1 = 13 values. Value 1 covers positions 1–6, so its centre is 3.5, not 1.", 13.5),
      text(20, ty + 22, "Case study: 601-base windows, a 50-base view → 552 values; add 25, half the view, to each start.", 13.5),
      text(20, ty + 44, "The white dot marks the position R reports for each window: its start.", 12.5, fill=GREY, style="italic")]
(OUT / "sliding-window.svg").write_text(svg(800, ty + 60, b, "The 18-base coding sequence with its G and C highlighted and thirteen windows of six bases stacked below it, each with its G plus C count; 18 minus 6 plus 1 gives 13 values, each labelled by its start position"))
print("written to", OUT)
