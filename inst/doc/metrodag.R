## ----setup, include=FALSE-----------------------------------------------------
knitr::opts_chunk$set(collapse = TRUE, comment = "#>", error = FALSE,
  fig.width = 7, fig.height = 3, fig.align = "center",
  dev = if (requireNamespace("svglite", quietly = TRUE)) "svglite" else "png",
  fig.ext = if (requireNamespace("svglite", quietly = TRUE)) "svg" else "png",
  dev.args = list(bg = "white"))

## ----installation, eval=FALSE-------------------------------------------------
# install.packages("remotes") # Once, if needed
# remotes::install_github("hdbt/metrodag")
# 
# # Optional: install with locally browsable guides
# # install.packages(c("knitr", "rmarkdown"))
# # remotes::install_github("hdbt/metrodag", build_vignettes = TRUE)

## ----load---------------------------------------------------------------------
library(metrodag)

## ----edges--------------------------------------------------------------------
edges <- data.frame(
  from = c("C", "C", "X", "X", "M"),
  to   = c("X", "Y", "M", "Y", "Y")
)
edges

## ----first-dag, fig.cap="The assumed graph, initially drawn using its short variable identifiers.", fig.alt="Four-node DAG: C points to X and Y; X points to M and Y; M points to Y."----
p <- metro_dag(edges)
p

## ----labelled-dag, fig.cap="The same graph with readable labels and an explicit exposure and outcome.", fig.alt="The graph labels C as socioeconomic background, X as cigarettes per day, M as tar deposits, and Y as lung cancer. X and Y have filled role markers."----
display_labels <- c(
  C = "Socioeconomic background",
  X = "Cigarettes per day",
  M = "Tar deposits",
  Y = "Lung cancer"
)

p <- metro_dag(
  edges,
  labels = display_labels,
  exposure = "X",
  outcome = "Y"
)
p

## ----diagnose-----------------------------------------------------------------
report <- diagnose_metro_dag(p, width = 180, device = "pdf")
report
report$issues

## ----export-------------------------------------------------------------------
figure_dir <- tempdir()
save_metro_dag("smoking.pdf", p, path = figure_dir, width = 180)
save_metro_dag("smoking.svg", p, path = figure_dir, width = 180)
save_metro_dag("smoking.png", p, path = figure_dir, width = 180, dpi = 300)

## ----project-export, eval=FALSE-----------------------------------------------
# dir.create("figures", showWarnings = FALSE)
# save_metro_dag("smoking.pdf", p, path = "figures", width = 180)

## ----igraph-input-------------------------------------------------------------
g <- igraph::graph_from_data_frame(edges, directed = TRUE)
from_igraph <- metro_dag(g, labels = display_labels,
  exposure = "X", outcome = "Y")

## ----node-table---------------------------------------------------------------
nodes <- data.frame(
  name = c("C", "X", "M", "Y", "I"),
  label = c(unname(display_labels[c("C", "X", "M", "Y")]), "Isolated variable")
)
with_isolate <- metro_graph(nodes, edges)

