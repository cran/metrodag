## ----setup, include=FALSE-----------------------------------------------------
knitr::opts_chunk$set(collapse = TRUE, comment = "#>", error = FALSE,
  fig.width = 7, fig.height = 3.2, fig.align = "center",
  dev = if (requireNamespace("svglite", quietly = TRUE)) "svglite" else "png",
  fig.ext = if (requireNamespace("svglite", quietly = TRUE)) "svg" else "png",
  dev.args = list(bg = "white"))
library(metrodag)

## ----graph--------------------------------------------------------------------
edges <- data.frame(
  from = c("C", "C", "X", "X", "M"),
  to   = c("X", "Y", "M", "Y", "Y")
)
display_labels <- c(C = "Socioeconomic background", X = "Cigarettes per day",
  M = "Tar deposits", Y = "Lung cancer")
p <- metro_dag(edges, labels = display_labels,
  exposure = "X", outcome = "Y", adjusted = "C")
fixed <- attr(p, "metrodag_layout")

## ----monochrome, fig.cap="Monochrome preserves the exposure, outcome, and adjustment markers.", fig.alt="The four-node smoking DAG in black and white, with C shown as an adjusted square and X and Y shown as filled markers."----
mono <- metro_dag(fixed, labels = display_labels,
  style = "monochrome", family = "sans")
mono

## ----metro-style, fig.cap="Metro colours describe visual paths rather than causal quantities.", fig.alt="The identical graph in metro style, with coloured routes and unchanged causal arrows and role markers."----
metro_dag(fixed, labels = display_labels, style = "metro")

## ----custom-style, fig.cap="A custom style keeps the geometry and changes only colours, arrowheads and legend text.", fig.alt="The smoking DAG with green exposure and purple outcome markers, a legend on the right that reads Treatment and Response, and uniform station sizes."----
journal <- metro_style(
  exposure_fill = "#1B9E77", outcome_fill = "#7570B3",
  legend_labels = c(exposure = "Treatment", outcome = "Response"),
  legend_position = "right", station_scaling = "none", arrow_length = 1.6
)
metro_dag(fixed, labels = display_labels, style = journal)

## ----edge-style, fig.cap="Per-arrow styles mark an uncertain relationship and emphasise the pathway of interest.", fig.alt="The smoking DAG with a dotted arrow from socioeconomic background to lung cancer and a thicker arrow from cigarettes per day to tar deposits."----
metro_dag(fixed, labels = display_labels,
  edge_style = list("C->Y" = list(linetype = "dotted"),
    "X->M" = list(width = 0.8)))

## ----manual-labels, fig.cap="Manual line breaks provide consistent wording across a small figure.", fig.alt="The graph uses two-line labels for socioeconomic background, cigarettes per day, and tar deposits."----
short_labels <- c(C = "Socioeconomic\nbackground", X = "Cigarettes\nper day",
  M = "Tar\ndeposits", Y = "Lung cancer")
compact <- metro_dag(fixed, labels = short_labels, label_wrap = NULL,
  style = "monochrome")
compact

## ----nudge--------------------------------------------------------------------
nudged <- metro_dag(fixed, labels = short_labels, label_wrap = NULL,
  style = "monochrome", label_nudge = list(C = c(0, 2)))
nudge_report <- diagnose_metro_dag(nudged, width = 180, device = "svg")
nudge_report$issues

## ----title, fig.height=3.8, fig.cap="Titles and captions are part of the figure's available physical space.", fig.alt="The smoking DAG with a title describing the assumed pathways and a caption identifying it as a teaching example."----
captioned <- mono + ggplot2::labs(
  title = "Assumed pathways from cigarettes per day to lung cancer",
  caption = "Illustrative teaching model; arrows represent assumed relationships."
)
captioned

## ----orientation, fig.height=5.5, fig.cap="A downward layout can suit a taller page region.", fig.alt="The same four-variable graph laid out with causal arrows progressing downward."----
metro_dag(edges, direction = "down", labels = short_labels, label_wrap = NULL,
  exposure = "X", outcome = "Y", adjusted = "C")

## ----longitudinal-input-------------------------------------------------------
wave_edges <- data.frame(
  from = c("C", "C", "X1", "X2", "Y1", "Y2", "X1", "Y1", "X2", "Y2"),
  to   = c("X1", "Y1", "X2", "X3", "Y2", "Y3", "Y2", "X2", "Y3", "X3")
)
wave_labels <- c(C = "Background",
  X1 = "Smoking: wave 1", X2 = "Smoking: wave 2", X3 = "Smoking: wave 3",
  Y1 = "Lung function: wave 1", Y2 = "Lung function: wave 2", Y3 = "Lung function: wave 3")
wave_ranks <- c(C = 0, X1 = 1, Y1 = 1, X2 = 2, Y2 = 2, X3 = 3, Y3 = 3)

## ----longitudinal, fig.height=5.5, fig.cap="Explicit ranks order the waves; alignment keeps repeated variables on consistent rows.", fig.alt="A background variable precedes two aligned three-wave chains: smoking and lung function. Cross-lagged arrows join the chains between waves."----
longitudinal <- metro_dag(wave_edges,
  labels = wave_labels, rank = wave_ranks,
  align = list(c("X1", "X2", "X3"), c("Y1", "Y2", "Y3")),
  exposure = "X1", outcome = "Y3", adjusted = "C")
longitudinal

## ----rank-labels, fig.height=3.6, fig.cap="Rank headers name the survey waves.", fig.alt="The longitudinal DAG with bold headers Baseline, Wave 1, Wave 2 and Wave 3 above its ranks."----
metro_dag(wave_edges, labels = wave_labels, rank = wave_ranks,
  align = list(c("X1", "X2", "X3"), c("Y1", "Y2", "Y3")),
  exposure = "X1", outcome = "Y3", adjusted = "C",
  rank_labels = c("Baseline", "Wave 1", "Wave 2", "Wave 3"))

## ----final-check--------------------------------------------------------------
final_report <- diagnose_metro_dag(compact, width = 85, device = "pdf")
final_report
final_report$issues

## ----export-------------------------------------------------------------------
figure_dir <- tempdir()
save_metro_dag("smoking-column.pdf", compact,
  path = figure_dir, width = 85)
save_metro_dag("smoking-wide.svg", captioned,
  path = figure_dir, width = 180)
save_metro_dag("smoking-wide.png", captioned,
  path = figure_dir, width = 180, dpi = 300)

## ----combine, eval = FALSE----------------------------------------------------
# library(patchwork)
# combined <- wrap_elements(full = as_metro_grob(captioned)) + compact
# save_metro_dag("combined.pdf", combined, width = 180, height = 90)

## ----metrics------------------------------------------------------------------
layout_metrics(attr(longitudinal, "metrodag_layout"))

