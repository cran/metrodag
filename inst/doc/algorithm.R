## ----setup, include=FALSE-----------------------------------------------------
knitr::opts_chunk$set(collapse = TRUE, comment = "#>", fig.width = 7,
  fig.height = 5, fig.align = "center",
  dev = if (requireNamespace("svglite", quietly = TRUE)) "svglite" else "png",
  fig.ext = if (requireNamespace("svglite", quietly = TRUE)) "svg" else "png",
  dev.args = list(bg = "white"))

## ----causal-example, fig.cap="Publication defaults with explicitly supplied variable roles."----
library(metrodag)
g <- metrodag_examples("causal")
p <- metro_dag(g, exposure = "X", outcome = "Y", unobserved = "U")
p

## ----export, eval=FALSE-------------------------------------------------------
# save_metro_dag("dag.pdf", p)       # 180 mm wide; automatic height
# save_metro_dag("dag.svg", p)       # vector artwork
# save_metro_dag("dag.png", p)       # 600 dpi

## ----table-input, eval=FALSE--------------------------------------------------
# nodes <- data.frame(name = c("X", "Y", "I"),
#   label = c("Exposure", "Outcome", "Additional variable"),
#   role = c("exposure", "outcome", "observed"))
# graph <- metro_graph(nodes, data.frame(from = "X", to = "Y"))
# metro_dag(graph)

## ----diagnose-----------------------------------------------------------------
report <- diagnose_metro_dag(p, width = 180, device = "pdf")
report

## ----adjustment-views, fig.width=7, fig.height=5------------------------------
theory <- igraph::graph_from_edgelist(rbind(
  c("C", "X"), c("C", "Y"), c("X", "M"), c("M", "Y"), c("X", "Y")
), directed = TRUE)
fixed <- layout_metro_dag(theory, direction = "right")
crude <- metro_dag(fixed, exposure = "X", outcome = "Y", unadjusted = TRUE,
  estimand = "Unadjusted X-Y association")
adjusted <- metro_dag(fixed, exposure = "X", outcome = "Y", adjusted = "C",
  estimand = "Total effect of X on Y")
crude
adjusted

## ----another-target, eval=FALSE-----------------------------------------------
# metro_dag(fixed, exposure = "M", outcome = "Y", adjusted = c("C", "X"),
#   estimand = "Total effect of M on Y")

## ----node-groups, fig.width=7, fig.height=4.8---------------------------------
grouped <- metro_dag(attr(p, "metrodag_layout"),
  node_groups = list("Background factors" = c("C", "S"),
    "Unmeasured influences" = "U"),
  node_group_colours = c("Background factors" = "#006D5B"))
grouped

## ----comparison, fig.width=7, fig.height=4------------------------------------
compare_metro_dags(fixed, list(
  Unadjusted = list(exposure = "X", outcome = "Y", unadjusted = TRUE),
  Adjusted = list(exposure = "X", outcome = "Y", adjusted = "C",
    estimand = "Total effect of X on Y")
))

## ----adjustment-check, eval=FALSE---------------------------------------------
# check_metro_adjustment(adjusted) # Valid total-effect adjustment for this DAG
# check_metro_adjustment(crude)   # Invalid: C confounds X and Y

## ----causal-metrics-----------------------------------------------------------
layout_metrics(attr(p, "metrodag_layout"))

