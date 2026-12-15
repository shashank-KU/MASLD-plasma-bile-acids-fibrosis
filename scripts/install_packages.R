# Installs the R packages used by analysis/MASLD_bile_acid_fibrosis_analysis.Rmd
cran <- c("tidyverse", "readxl", "data.table", "vegan", "ggrepel", "patchwork", "broom", "glmnet", "pROC",
          "car", "openxlsx", "scales", "nlme", "MASS", "metafor", "survival", "logistf", "coxphf",
          "systemfonts", "ragg", "rmarkdown", "knitr")
bioc <- c("limma")
need <- setdiff(cran, rownames(installed.packages()))
if (length(need)) install.packages(need)
if (!requireNamespace("BiocManager", quietly = TRUE)) install.packages("BiocManager")
need_b <- setdiff(bioc, rownames(installed.packages()))
if (length(need_b)) BiocManager::install(need_b, update = FALSE)
message("All packages installed.")
