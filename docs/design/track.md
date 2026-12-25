# The Track design

A second design for the website, layered over the original one ("Herbarium", `website/course.css`). The original stays complete and is the default until the switch is set.

## Switch

Put these lines at the top of `website/_quarto.yml` to turn it on. Delete them to go back.

```yaml
profile:
  default: track
```

Render the whole site after either change. To look at it without switching: `quarto preview website --profile track`.

## The idea

The course is drawn the way a genome browser draws a gene, and one gesture repeats at each level: click a block to zoom in.

| Page | Position and width | Height | Built from |
|---|---|---|---|
| Home | week of the course | | `course.yml`, the module pages |
| Module | minutes of the week | thin: setup check, discussion | `course.yml`, `.module-parts` |
| Concepts guide | words in the section | tall Write, short Read, outlined Aware | `##` headings and their `[Write]{.level-w}` label |
| Practice | one exercise | tall Core, short extra | `##` headings and the `**Core**` mark |

Magenta (`--trk-here`) always means "you are here". Blue is a block. Ink is text and the capstone. Do not use magenta for decoration.

## Files

| File | Purpose |
|---|---|
| `website/_quarto-track.yml` | The profile. Adds the filter and nothing else. |
| `website/_track/track.lua` | Builds the tracks at render time and links the style and script |
| `website/_track/track.css` | The look. Colours and fonts are variables at the top. |
| `website/_track/track.js` | Opens panels, follows the reading position, remembers solved exercises |
| `website/_track/course.yml` | Short labels, home page questions, minutes of each week |
| `tests/check_track.py` | Checks all of the above without webR |

## When you edit the course

- **A page's sections, exercises, parts or titles:** nothing to do. The tracks follow the page.
- **Minutes in a "Your week" table:** change `course.yml` too. The render stops if a class does not add up to 90 minutes or the time after class to 120, and `check_track.py` compares the numbers with the table.
- **A new module or a new kind of part in the week:** add it to `course.yml`, and a new kind also to `KIND` in `track.lua`.
- **A module page must open with its question or claim in bold.** The filter shows that sentence under the title.
- **Home page:** the design replaces the introduction, "Start here" and the course map of `index.qmd`, and keeps "Why R?" and "Projects you will build". Text changed in the replaced sections must also be changed in `home()` in `track.lua`.
- **Rendering single pages** (`check_all.sh --resume`) does not refresh the home page or the part tabs of other pages. Render the whole site before publishing.

Class slides keep the original design.
