## ----setup, include=FALSE-----------------------------------------------------
knitr::opts_chunk$set(collapse = TRUE, comment = "#>", error = FALSE,
  fig.width = 7, fig.height = 3.5, fig.align = "center",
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
g <- igraph::graph_from_data_frame(edges, directed = TRUE)
fixed <- layout_metro_dag(g, direction = "right")

## ----views--------------------------------------------------------------------
crude <- metro_dag(fixed, labels = display_labels,
  exposure = "X", outcome = "Y", unadjusted = TRUE,
  estimand = "Unadjusted X-Y association")

adjusted <- metro_dag(fixed, labels = display_labels,
  exposure = "X", outcome = "Y", adjusted = "C",
  estimand = "Total effect of X on Y")

## ----comparison, fig.height=3.8, fig.cap="The assumed graph remains fixed while the adjustment annotations change.", fig.alt="Two panels show identical nodes and arrows. The unadjusted panel has no adjusted variables; the total-effect panel marks socioeconomic background as adjusted."----
comparison_labels <- display_labels
comparison_labels["C"] <- "Socioeconomic\nbackground"
comparison <- compare_metro_dags(fixed, labels = comparison_labels,
  label_wrap = NULL, views = list(
  Unadjusted = list(exposure = "X", outcome = "Y", unadjusted = TRUE,
    estimand = "Unadjusted X-Y association"),
  Adjusted = list(exposure = "X", outcome = "Y", adjusted = "C",
    estimand = "Total effect of X on Y")
))
comparison

## ----install-dagitty, eval=FALSE----------------------------------------------
# install.packages("dagitty")

## ----adjustment-check---------------------------------------------------------
if (requireNamespace("dagitty", quietly = TRUE)) {
  print(check_metro_adjustment(crude))
  print(check_metro_adjustment(adjusted))
}

## ----inheritance--------------------------------------------------------------
annotated_layout <- attr(adjusted, "metrodag_layout")
cleared <- metro_dag(annotated_layout, labels = display_labels,
  unadjusted = TRUE, estimand = "Unadjusted X-Y association")
attr(cleared, "metrodag_analysis")$adjusted

## ----groups, fig.height=5.5, fig.cap="Dashed markers describe observability; numbered categories add an independent description.", fig.alt="A six-node graph with dashed U1 and U2 nodes. Numbered groups distinguish exposure factors from mediator factors, while X and Y retain their exposure and outcome markers."----
expanded_edges <- rbind(edges, data.frame(
  from = c("U1", "U1", "U2", "U2"),
  to = c("X", "Y", "M", "Y")
))
grouped <- metro_dag(expanded_edges,
  labels = c(display_labels, U1 = "Smoking-related genes",
    U2 = "Airway clearance genes"),
  exposure = "X", outcome = "Y", unobserved = c("U1", "U2"),
  node_groups = list(
    "Exposure factors" = c("X", "U1"),
    "Mediator factors" = c("M", "U2")
  ),
  node_group_colours = c("Exposure factors" = "#006D5B",
    "Mediator factors" = "#7A5195"),
  style = "monochrome")
grouped

## ----selection-graph----------------------------------------------------------
sel_edges <- data.frame(
  from = c("C", "C", "X", "M", "X", "X", "Y"),
  to   = c("X", "Y", "M", "Y", "Y", "P", "P"))
sel_labels <- c(C = "Socioeconomic background", X = "Cigarettes per day",
  M = "Tar deposits", Y = "Lung cancer", P = "Hospital admission")

## ----selection-paths, fig.height=3.6, fig.cap="Conditioning on hospital admission opens a path through it; adjustment for C closes the confounding path.", fig.alt="A DAG with exposure X, outcome Y, adjusted C and selected admission P. Arrows on the open paths X to M to Y, X to Y and X to P from Y are drawn thicker in red; the paths through C are grey."----
if (requireNamespace("dagitty", quietly = TRUE)) {
  selected_plot <- metro_dag(sel_edges, labels = sel_labels, exposure = "X",
    outcome = "Y", adjusted = "C", selected = "P")
  highlighted <- highlight_paths(selected_plot)
  highlighted
  attr(highlighted, "metrodag_paths")[, c("path", "open")]
}

## ----edge-legend, fig.height=3.4, fig.cap="A dotted arrow marks an uncertain assumption, explained in the legend.", fig.alt="The smoking DAG with a dotted arrow from socioeconomic background to lung cancer and a legend entry reading Assumed, uncertain."----
metro_dag(sel_edges[1:5, ], labels = sel_labels[c("C", "X", "M", "Y")], exposure = "X", outcome = "Y",
  adjusted = "C", edge_style = list("C->Y" = list(linetype = "dotted")),
  edge_legend = c(dotted = "Assumed, uncertain"))

## ----dagitty-import, fig.cap="A directed DAGitty graph imported with its analysis roles.", fig.alt="DAGitty's X exposure, Y outcome, C adjustment marker, and latent U are retained in the metrodag drawing."----
if (requireNamespace("dagitty", quietly = TRUE)) {
  dag <- dagitty::dagitty("dag {
    X [exposure]; Y [outcome]; C [adjusted]; U [latent]
    C -> X; C -> Y; X -> M; M -> Y; X -> Y; U -> C
  }")
  metro_dag(dag)
}

## ----dagitty-bidirected, fig.height=3, fig.cap="A bidirected arc drawn as an unlabelled unobserved common cause.", fig.alt="X and Y joined by a direct arrow and by dashed arrows from an unlabelled dashed station, with C adjusted."----
if (requireNamespace("dagitty", quietly = TRUE)) {
  confounded <- dagitty::dagitty("dag {
    X [exposure]; Y [outcome]; C [adjusted]
    C -> X; C -> Y; X -> Y; X <-> Y
  }")
  metro_dag(confounded, bidirected = "latent")
}

