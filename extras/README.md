# One-page handout (`handout.qmd`)

A second format, `ces-handout-pdf`, makes A4 one-pagers: session handouts, outlines, summaries. The layout follows Jean-luc Doumont's one-page summaries ([principiae.be](https://principiae.be/X0100.php)):
- each `#` heading becomes a label in a narrow left column, level with the first line of its section;
- the content runs in a wide right column;
- plenty of white space, almost no rules;
- the message of each section comes first.

It uses the same font, colours and chart theme as the slides. It loads the chart theme from `../_extensions/ces/theme_ces.R`, so keep it inside this repository or fix that path.

```bash
quarto render handout.qmd
```

```yaml
kicker: "Course name · Meeting 7"     # small line above the title
title: "Chance makes patterns"
subtitle: "One line that states the point"
author: Jan Kowalski
date: today
footer: "Center for Electoral Studies · ces.uw.edu.pl"
format: ces-handout-pdf
```

| You write | You get |
|---|---|
| `# Label` | Section with its label in the left column |
| `## Heading` | Bold heading inside the text column |
| `::: {.key}` | The section's message, in bold navy |
| `::: {.aside}` | Secondary note, small and grey |
| `::: {.checklist}` around a list | Items with empty boxes |
| `::: {.wide}` | Content across both columns (label goes above it) |
| R chunk | Chart at text-column width, styled by `theme_ces()` |

Charts and tables stay where you write them. If the handout runs onto a second page, shorten the text first; the format will not shrink anything for you.

## Files

- `ces_theme.R`: standalone ggplot2 theme and palettes (see the main README, "Charts")
- `handout.qmd`: example one-page handout
- `_extensions/ces-handout/`: the format (`handout.tex` layout, `handout.lua` labels and blocks)
