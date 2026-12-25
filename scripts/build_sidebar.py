#!/usr/bin/env python3
"""Rewrite the `lessons` sidebar of website/_quarto.yml from the module pages.

    python3 scripts/build_sidebar.py

One entry per module, named "N · title" (extensions "E1 · title"), grouped as in
website/_track/course.yml, with its parts in the order of the module page's
numbered cards. Run it after changing the order, names or titles of parts.
"""
import re
from pathlib import Path
import yaml

W = Path("website")
course = yaml.safe_load((W / "_track/course.yml").read_text())

def module(stem, label):
    text = (W / "lessons" / f"{stem}.qmd").read_text()
    title = re.search(r'\ntitle: "?([^\n"]+)"?', text).group(1)
    out = [f'          - section: "{label} · {title}"', f"            href: lessons/{stem}.qmd", "            contents:"]
    for name, href in re.findall(r"\*\*\d+ · \[([^\]]+)\]\(([^)]+)\)\*\*", text):
        target = href[3:] if href.startswith("../") else f"lessons/{href}"
        out += [f"              - text: {name}", f"                href: {target}"]
    return out

lines = ["    contents:", "      - text: Modules", "        href: lessons/index.qmd"]
n = 0
for g in course["groups"]:
    lines += [f"      - section: {g['name']}", "        contents:"]
    for _ in range(g["span"]):
        m = course["modules"][n]; n += 1
        lines += module(m["stem"], str(n))
lines += ["      - section: Capstone", "        contents:",
          "          - text: The capstone project", "            href: capstone/index.qmd",
          "          - text: Capstone briefs", "            href: projects/capstones.qmd",
          "      - section: Extension modules", "        contents:"]
for e in course["extensions"]:
    lines += module(e["stem"], e["stem"].split("-")[0].upper())

q = (W / "_quarto.yml").read_text()
start = q.index("    contents:\n      - text: Modules\n")
end = q.index("  navbar:\n")
q = q[:start] + "\n".join(lines) + "\n" + q[end:]
(W / "_quarto.yml").write_text(q)
print(n, "modules,", len(course["extensions"]), "extensions")
