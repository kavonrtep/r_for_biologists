# Course graphics: how they were made

The icons in `website/assets/icons/` and the module illustrations in `website/assets/modules/` were drawn as hand-written SVG by Codex (codex-cli 0.177.4) on 18 December 2026, from the brief below, and reviewed on a contact sheet. The icons were then recoloured from `currentColor` to `#1e4d33` so they work as CSS background images. Where they appear is set in `website/course.css` (parts grid, lesson context, `.zip` links, course map) and `website/_lesson-context.lua` (module illustration beside the lesson context), and `website/_course-path.ejs` (lessons list).

To add a drawing in the same style, give Codex this brief with the new item, then run it non-interactively: `codex exec --skip-git-repo-check --ephemeral -C DIR -s workspace-write --json "..." < /dev/null` under `timeout`, and watch its JSON log for progress.

## Brief


You are working in this directory only. Do not ask questions; make sensible decisions and finish without waiting for input.

### Context

A website for a university course "R for Biologists" (molecular biology and genomics students). The site style is calm and botanical ("Herbarium"):

- leaf green `#1e4d33` (headings, navbar), second green `#2f6b48`
- sage background `#eef3ec`, light sage line `#dfe8dc`
- marigold accent `#d9822b` (used sparingly)
- ink `#1d2420`
- fonts: Literata (headings), Source Sans 3 (text)

### What to make

Hand-written SVG files (no raster images, no embedded fonts, no text inside the drawings).

#### 1. Part icons: `icons/`

One icon for each part of a module, 24 × 24 viewBox, line style: `stroke="currentColor"`, `stroke-width="1.75"`, round caps and joins, `fill="none"`; at most one small filled accent shape using `fill="#d9822b"`. Optical size consistent across the set, 2 px padding.

- `concepts.svg`: an open book
- `practice.svg`: a pencil with a tick or a small exercise sheet
- `case-study.svg`: a magnifying glass over a small leaf or a sample tube
- `assignment.svg`: a clipboard with a checklist
- `summary.svg`: a compact list or card
- `slides.svg`: a presentation screen on a stand
- `prerequisites.svg`: a route or two connected nodes
- `time.svg`: a clock
- `download.svg`: a box or archive with a down arrow
- `server.svg`: a terminal window with a prompt

#### 2. Module illustrations: `modules/`

One small illustration per module, 120 × 80 viewBox, same line language as the icons (stroke 2 at this size, round caps), colours limited to: leaf green stroke `#1e4d33`, sage fill `#eef3ec` or `#dfe8dc` for soft shapes, one marigold `#d9822b` accent. Simple, recognisable, scientific; no people, no faces, no logos, no text or letters (except where noted).

- `01-r-fundamentals.svg`: a row of boxes as a vector with values shown as small bars, an arrow assigning into it
- `02-data-structures.svg`: a table (data frame) next to a list of nested boxes
- `03-functions-testing.svg`: a function as a box with input and output arrows, a small tick
- `04-data-wrangling.svg`: a wide table reshaped into a long table (arrow between)
- `05-visualization.svg`: a small scatter plot with a trend line and points
- `06-reproducible-projects.svg`: a git branch graph (nodes and branches) next to a folder
- `07-agentic-development.svg`: a terminal window with a small spark/star accent and a checklist
- `08-statistics-reporting.svg`: two groups of points with means and error bars, and a small PCA-like cluster of dots
- `09-sequence-analysis.svg`: a DNA double helix segment
- `10-genomic-ranges.svg`: a chromosome line with interval blocks (genes as arrows)
- `11-r-packages.svg`: a package box (a parcel/cube) with a small gear
- `12-shiny.svg`: a browser window with a slider and a small chart

#### 3. Contact sheet

`contact-sheet.html`: a single static page that shows every icon at 24 px and 48 px (icons coloured `#1e4d33` via CSS `color`) and every module illustration at 240 px wide, on white and on `#eef3ec` backgrounds, each labelled with its file name.

### Quality bar

- Valid SVG (each file opens standalone, has `xmlns` and `viewBox`, no width/height attributes).
- Consistent stroke widths, corner radii and level of detail across the set: they must look like one family.
- Clean, minimal path data; no hidden or off-canvas shapes.
- When finished, list the files you created, in a final message.

## Second round


Work in this directory only. Do not ask questions; finish without waiting for input.

Keep exactly the same style as the other files in `modules/` (look at 05, 09, 11 and 12 first): 120 x 80 viewBox, no width/height attributes, stroke `#1e4d33` width 2, round caps and joins, sage fills `#eef3ec`/`#dfe8dc` for soft shapes, exactly one marigold `#d9822b` accent, no text or letters. The drawing should fill the canvas about as much as 09 or 12 do, and be readable at 120 px wide.

1. `modules/01-r-fundamentals.svg` (module: "R, objects and vectors"). The current one is a weak row of boxes. Draw instead: a vector as a row of 5 sage cells holding small bars of different heights (values), with one cell highlighted in marigold as if selected by an index, and a small bracket or pointer above it suggesting indexing. Optionally a small leaf or seedling at the left to tie it to biology.

2. `modules/08-statistics-reporting.svg` (module: "Statistics and exploratory multivariate analysis"). The current one is cramped. Use the full width with two clear panels: left, two groups of 5-6 dots each with a horizontal mean line and an error bar (the second group higher, its mean line marigold); right, a PCA-style scatter with three well-separated clusters of dots, each cluster inside a soft sage ellipse. Fewer, larger dots (radius 2-2.5).

Then render both to PNG with `rsvg-convert -w 480` to check them, and end with a one-line summary.
