# CES Beamer template

The presentation theme of the [Center for Electoral Studies (CES)](https://ces.uw.edu.pl/) team at the University of Warsaw.

A Quarto format for Beamer slides. It uses the [moloch](https://moloch.ink) theme, the [Inter](https://fonts.google.com/specimen/Inter) font, a palette built on the CES navy `#0F4277` and a 4:3 page. You write ordinary Markdown; no LaTeX needed.

## Start a new presentation

Create a new folder with the format and the example slides:

```bash
quarto use template <github-user>/ces_beamer
```

Or add the format to an existing project and set `format: ces-beamer` in your `.qmd`:

```bash
quarto add <github-user>/ces_beamer
```

Or clone this repository, rename and edit `template.qmd` (keep `_extensions/`), then render:

```bash
quarto render template.qmd
```

Requirements: Quarto ≥ 1.4, a TeX distribution with XeLaTeX and the moloch theme (TeX Live), and, for charts, R with `ggplot2` and `ragg`.

## Cheat sheet

| You write | You get |
|---|---|
| `# Section` | Section divider slide |
| `## Title` | New slide |
| `:::: {.columns}` + `::: {.column width="50%"}` | Columns |
| `![Caption](images/x.jpg){width=60%}` | Image; a grey placeholder until the file exists |
| `### Title` / `### Title {.alert}` / `### Title {.example}` | Block, warning block, example block |
| `::: {.key}` | Key-idea box |
| `::: {.activity minutes="15" title="Pair work"}` | "YOUR TURN • 15 min" header with a title |
| `::: {.big}` | Large bold statement |
| `::: {.center}` | Centred content |
| `::: {.small}` (also `.tiny`, `.footnotesize`, `.large`) | Smaller or larger text |
| `::: {.incremental}` around a list | Bullets appear one by one |
| `. . .` on its own line | Pause |
| `::: notes` | Speaker notes (hidden; `speaker-notes: true` in YAML shows them on a second screen) |
| `## {.standout}` | Full-colour slide (e.g. "Questions?") |

## Title and closing slides (YAML header)

```yaml
title: "Presentation title"
subtitle: "Subtitle"
author:
  - name: Jan Kowalski                 # first author: email shown on the title slide
    email: jan.kowalski@uw.edu.pl
    affiliations:
      - Center for Electoral Studies, University of Warsaw
      - Faculty of Sociology, University of Warsaw
  - name: Anna Nowak
    affiliations:
      - Faculty of Sociology, University of Warsaw
event: "Conference name, City"        # shown with the date above the title
date: today
logo: logo.png                        # bottom right of the title slide
funding: "Funded by the National Science Centre, Poland (grant no. ...)."

closing:                              # or `closing: true` for defaults only
  takeaway: "The one sentence people should remember."
  message: "Thank you!"
  website: ces.uw.edu.pl
  orcid: 0000-0000-0000-0000
  paper: https://doi.org/...
  slides: https://...
```

Authors are stacked on the title slide. Affiliations are numbered in order of first appearance, and the numbers are dropped when everyone shares one affiliation. Plain names (`author: Jan Kowalski`) together with `institute:` also work.

The closing slide has the main takeaway at the top, and contact details and links at the bottom.

Every field is optional; leave one out and its line disappears. The closing slide goes at the end, or where you write `## {.closing}`.

## Charts (R / ggplot2)

`_extensions/ces/theme_ces.R` gives ggplot2 the same look as the slides. The design follows [cleanplots](https://github.com/tdmize/cleanplots):
- white background, light axis lines, dotted gridlines, a frameless legend on the right;
- colours derived from `#0F4277`, alternating dark and light so groups stay distinct in greyscale;
- the Inter font.

```r
source("_extensions/ces/theme_ces.R")   # the setup chunk at the top of template.qmd
ces_defaults()                           # theme + palettes for every plot
```

Chart chunks show only the chart: the format hides code, warnings and messages. The example charts use simulated data from `example-data.R`; delete that file and its `source()` line when you use your own data.

| Function | What it does |
|---|---|
| `ces_theme()` (alias `theme_ces()`) | The theme on its own |
| `scale_colour_ces()` | Main palette (points, lines) |
| `scale_fill_ces()` | Softer bar palette; `palette = "main"` for full colours |
| `scale_shape_ces()` | Hollow markers for dark colours, solid for light |
| `scale_linetype_ces()` | Paired line patterns |
| `scale_fill_ces_c()` / `scale_colour_ces_c()` | Continuous navy scales |
| `ces_colors()` | Hex codes, e.g. `ces_colors("navy", "amber")` |
| `ces_save("fig.png")` | Saves at slide size, 300 dpi |

To use the same look outside the slides (any R script, R Markdown, Quarto document), copy [`extras/ces_theme.R`](extras/ces_theme.R) into your project and `source("ces_theme.R")`. It is the same file as `_extensions/ces/theme_ces.R`; keep the two identical. It needs `ggplot2`, `systemfonts` and `ragg`.

Charts are drawn with `ragg` (set by the format), which is needed for Inter. Default chart size is 4.2 × 2.6 in: charts span the page with 0.5 cm side margins (text keeps 1.15 cm) and fill the slide under its title; change it per chunk with `#| fig-height: 2`.

## Other options

```yaml
format:
  ces-beamer:
    aspectratio: 169     # widescreen instead of 4:3
    fontsize: 11pt       # default is 12pt (the page is also scaled so text appears 10% larger)
    keep-tex: true       # keep the .tex file
```

## Files

- `template.qmd`: example slides; `example-data.R`: simulated data for the example charts
- `_extensions/ces/_extension.yml`: format defaults (theme, 4:3, fonts, chart size, hidden code)
- `_extensions/ces/ces-header.tex`: palette, moloch colours, box styles
- `_extensions/ces/ces.lua`: turns the `:::` blocks and YAML fields above into LaTeX
- `_extensions/ces/theme_ces.R`: ggplot2 theme and palettes
- `extras/ces_theme.R`: standalone copy of the ggplot2 theme
- `extras/`: a one-page A4 handout format in the same style (see [extras/README.md](extras/README.md))

Typography: Inter (from TeX Live, package `inter`; Fira Sans if missing) with slightly wider word spacing, ragged-right text without hyphenation, maths letters and digits in Inter, and code in Fira Code (ligatures off). Amber is darkened for text (`cesAmberText`) to keep 4.5:1 contrast. The palette is derived from `cesNavy` in `ces-header.tex`: change that one HTML value and every other colour follows.
