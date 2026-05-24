packages <- c("rmarkdown", "haven", "dplyr", "tidyr", "ggplot2", "broom", "survey", "readr", "scales")
for (p in packages) {
  if (!requireNamespace(p, quietly = TRUE)) install.packages(p, repos = "https://cloud.r-project.org")
}
