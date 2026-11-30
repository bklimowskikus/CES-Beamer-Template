# ces_theme(): ggplot2 theme and scales matching the CES Beamer template.
# Design follows cleanplots (https://github.com/tdmize/cleanplots): white background,
# no border, light axis lines, dotted gridlines, frameless legend on the right,
# a main palette that alternates dark and light (readable in greyscale) and a
# softer palette for bars and areas. Colours are derived from the CES navy #0F4277,
# exactly as in ces-header.tex; the font is Inter (falls back to "sans" if missing).
#
# Needs: ggplot2, systemfonts, ragg. Works in plain R scripts, R Markdown and Quarto.
#
# Usage (once, at the top of a document or script):
#   source("ces_theme.R")               # in a Quarto deck: source("_extensions/ces/theme_ces.R")
#   ces_defaults()                      # theme + palettes for every plot
#
# Or per plot: + ces_theme() + scale_colour_ces() + scale_fill_ces()
#
# This file exists twice: _extensions/ces/theme_ces.R (used by the slides) and
# extras/ces_theme.R (standalone copy). Keep them identical.

# ---- font: Inter from TeX Live, registered for ragg ------------------------------
# Registered under its own name ("CES Inter"): a plain "Inter" lookup is answered by
# fontconfig's fallback (Noto/Nimbus) before the registry is consulted. Charts must be
# drawn with ragg (ces_defaults() sets this for Quarto; ces_save() uses it for files).
.ces_font <- local({
  if (!requireNamespace("systemfonts", quietly = TRUE)) return("sans")
  reg <- tryCatch(suppressWarnings(system2("kpsewhich", "Inter-Regular.otf", stdout = TRUE)),
                  error = function(e) character(0))
  if (length(reg) == 1 && nzchar(reg) && file.exists(reg)) {
    f <- function(style) sub("Regular", style, reg)
    systemfonts::register_font("CES Inter", plain = reg, bold = f("SemiBold"),
                               italic = f("Italic"), bolditalic = f("SemiBoldItalic"))
    "CES Inter"
  } else if ("Inter" %in% systemfonts::system_fonts()$family) {
    "Inter"
  } else {
    "sans"
  }
})

library(ggplot2)

# ---- palette (same mixes as ces-header.tex) ---------------------------------
.ces_mix <- function(col, p, with = "#FFFFFF") {
  # p * col + (1 - p) * with, like xcolor's col!p!with ("gray" = xcolor's 50% grey, 127.5)
  a <- grDevices::col2rgb(col)
  b <- if (identical(with, "gray")) matrix(127.5, 3, 1) else grDevices::col2rgb(with)
  grDevices::rgb(t(round(p * a + (1 - p) * b)), maxColorValue = 255)
}

ces_base <- c(
  navy  = "#0F4277",                          # base colour
  ink   = .ces_mix("#0F4277", 0.35, "#000000"),
  slate = .ces_mix("#0F4277", 0.75, "gray"),
  sky   = .ces_mix("#0F4277", 0.75),
  line  = .ces_mix("#0F4277", 0.25),
  paper = .ces_mix("#0F4277", 0.06),
  grey  = .ces_mix("#0F4277", 0.20, "gray"),
  amber = "#D9842B"                           # complementary hue of the base
)

# Main palette: alternates dark and light, so the first groups differ by lightness
# alone (greyscale prints) and there is no red-green pair.
ces_palette_main <- c(
  navy      = "#0F4277",
  ltblue    = .ces_mix("#0F4277", 0.35),
  amber     = "#D9842B",
  ltgrey    = .ces_mix("#0F4277", 0.25),
  ink       = .ces_mix("#0F4277", 0.35, "#000000"),
  ltamber   = .ces_mix("#D9842B", 0.40),
  slate     = .ces_mix("#0F4277", 0.75, "gray"),
  grey      = .ces_mix("#0F4277", 0.20, "gray")
)

# Bar/area palette: the main colours at 70% strength (bars use far more ink than points)
ces_palette_bars <- vapply(ces_palette_main, .ces_mix, character(1), p = 0.70)

#' Hex codes of the CES colours, e.g. ces_colors("navy", "amber") or ces_colors(bars = TRUE)
ces_colors <- function(..., bars = FALSE) {
  pal <- if (bars) ces_palette_bars else ces_palette_main
  sel <- c(...)
  if (length(sel)) pal[sel] else pal
}

# ---- theme ---------------------------------------------------------------------
ces_theme <- function(base_size = 10, base_family = .ces_font) {
  line <- ces_base[["line"]]
  # `+` (not %+replace%) so text elements keep the base family and size
  theme_minimal(base_size = base_size, base_family = base_family) +
    theme(
      text              = element_text(colour = ces_base[["ink"]]),
      plot.background   = element_rect(fill = "white", colour = NA),
      panel.background  = element_rect(fill = "white", colour = NA),
      panel.border      = element_blank(),
      axis.line         = element_line(colour = line, linewidth = 0.4),
      axis.ticks        = element_line(colour = line, linewidth = 0.4),
      axis.ticks.length = unit(3, "pt"),
      axis.text         = element_text(colour = ces_base[["slate"]], size = rel(0.85)),
      axis.title        = element_text(colour = ces_base[["ink"]], size = rel(0.9)),
      panel.grid.major  = element_line(colour = line, linewidth = 0.35, linetype = "dotted"),
      panel.grid.minor  = element_blank(),
      legend.position   = "right",
      legend.title      = element_blank(),
      legend.background = element_blank(),
      legend.key        = element_blank(),
      legend.text       = element_text(colour = ces_base[["ink"]], size = rel(0.7)),
      legend.key.size   = unit(9, "pt"),
      legend.key.spacing.y = unit(2, "pt"),
      plot.title.position   = "plot",
      plot.caption.position = "plot",
      plot.title    = element_text(face = "bold", colour = ces_base[["navy"]], size = rel(1.15),
                                   hjust = 0, margin = margin(b = 4)),
      plot.subtitle = element_text(colour = ces_base[["grey"]], hjust = 0, margin = margin(b = 6)),
      plot.caption  = element_text(colour = ces_base[["grey"]], size = rel(0.6), hjust = 0,
                                   margin = margin(t = 6)),
      strip.background = element_rect(fill = ces_base[["paper"]], colour = ces_base[["slate"]],
                                      linewidth = 0.4),
      strip.text    = element_text(face = "bold", colour = ces_base[["navy"]], size = rel(0.85),
                                   margin = margin(3, 3, 3, 3)),
      plot.margin   = margin(4, 6, 4, 4)
    )
}

theme_ces <- ces_theme   # same function, ggplot2-style name

# ---- scales ----------------------------------------------------------------------
.ces_discrete <- function(aesthetics, palette, order = NULL, reverse = FALSE, ...) {
  pal <- unname(palette)
  if (!is.null(order)) pal <- pal[order]
  if (reverse) pal <- rev(pal)
  discrete_scale(aesthetics, palette = function(n) {
    if (n > length(pal)) warning("CES palettes have ", length(pal), " colours; ", n, " requested.")
    pal[seq_len(n)]
  }, ...)
}

#' Main palette for points, lines and intervals
scale_colour_ces <- function(..., order = NULL, reverse = FALSE)
  .ces_discrete("colour", ces_palette_main, order, reverse, ...)
scale_color_ces <- scale_colour_ces

#' Fill: softer bar palette by default; palette = "main" for full-strength colours
scale_fill_ces <- function(..., palette = c("bars", "main"), order = NULL, reverse = FALSE) {
  palette <- match.arg(palette)
  .ces_discrete("fill", if (palette == "bars") ces_palette_bars else ces_palette_main,
                order, reverse, ...)
}

#' Hollow markers for dark colours, solid for light ones (matches the main palette order)
scale_shape_ces <- function(...)
  scale_shape_manual(values = c(1, 16, 2, 17, 0, 15, 5, 18), ...)

#' Line patterns in pairs, from closest to solid to furthest
scale_linetype_ces <- function(...)
  scale_linetype_manual(values = c("solid", "solid", "longdash", "longdash",
                                   "twodash", "twodash", "dashed", "dashed"), ...)

#' Continuous colours: light navy tint to navy
scale_fill_ces_c <- function(...)
  scale_fill_gradient(low = ces_base[["paper"]], high = ces_base[["navy"]], ...)
scale_colour_ces_c <- function(...)
  scale_colour_gradient(low = ces_base[["line"]], high = ces_base[["navy"]], ...)

# ---- one-call setup ------------------------------------------------------------------
#' Set theme, palettes and larger default markers/lines for every plot;
#' inside a Quarto/knitr document also draw figures with ragg at 300 dpi (needed for Inter).
ces_defaults <- function(base_size = 10) {
  theme_set(ces_theme(base_size = base_size))
  options(ggplot2.discrete.colour = unname(ces_palette_main),
          ggplot2.discrete.fill   = unname(ces_palette_bars))
  update_geom_defaults("point", list(size = 1.8, colour = ces_base[["navy"]]))
  update_geom_defaults("line",  list(linewidth = 0.8, colour = ces_base[["navy"]]))
  update_geom_defaults("col",   list(fill = ces_palette_bars[["navy"]]))
  update_geom_defaults("bar",   list(fill = ces_palette_bars[["navy"]]))
  if (isTRUE(getOption("knitr.in.progress"))) {
    knitr::opts_chunk$set(dev = "ragg_png", dpi = 300)
  }
  invisible(NULL)
}

#' Save the last plot at slide size (default fits a 4:3 CES slide), 300 dpi, with Inter.
#' Uses ragg, so the file type is .png (also .jpeg/.tiff via the extension).
ces_save <- function(filename, plot = last_plot(), width = 4.2, height = 2.6, dpi = 300, ...) {
  dev <- switch(tolower(tools::file_ext(filename)),
                png = ragg::agg_png, jpg = , jpeg = ragg::agg_jpeg, tif = , tiff = ragg::agg_tiff,
                stop("ces_save() writes .png, .jpeg or .tiff (ragg is needed for the Inter font)"))
  ggsave(filename, plot, width = width, height = height, dpi = dpi, device = dev, ...)
}
