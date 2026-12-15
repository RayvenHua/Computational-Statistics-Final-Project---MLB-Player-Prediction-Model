packages <- c("baseballr", "tidyverse", "glmnet","randomForest", "gbm", "shiny")
missing <- packages[!sapply(packages, requireNamespace, quietly = TRUE)]
if(length(missing)) {install.packages(missing, repos = "https://cloud.r-project.org")}
source("01_data.R")
source("02_explore.R")
source("03_models.R")
source("04_random_forest.R")
source("05_boosting.R")
source("06_elastic_net.R")
source("07_comparison.R")