# Predicting MLB Player Performance

Ray Levine and James Quintero  
Computational Statistics | Professor Castillo

## Project Overview

Our project uses MLB batting statistics from 2018–2025 to predict a player's next-season wRC+. We compare different statistical learning methods to determine which models predict future offensive performance most accurately and which statistics are the most useful predictors.

## How to Run

Open MLB_Project.Rproj in RStudio, open RUN_ME.R, and click Source. The script installs any missing packages and runs the statistical analysis. All results and graphs are saved in the outputs folder.

## Project Files

- `01_data.R`: Data collection and cleaning.
- `02_explore.R`: Exploratory analysis and visualizations.
- `03_models.R`: Baseline, linear and ridge regression models.
- `04_random_forest.R`: Random forest and variable importance.
- `05_boosting.R`: Boosting model.
- `06_elastic_net.R`: Elastic Net regression and parameter tuning.
- `07_comparison.R`: Final model comparisons using RMSE and MAE.
- `data/`: Raw and cleaned MLB datasets.
- `outputs/`: Model results, graphs and saved models.

## Shiny Application

To launch the interactive MLB player prediction application, open `app.R` in RStudio and click Run App after completing the statistical analysis using RUN_ME.R. Users can enter player statistics, compare predictions across five models, view model performance, and explore variable importance.

## Results

| Model | RMSE | MAE |
|---|---:|---:|
| Boosting | 24.856 | 19.182 |
| Linear Regression | 24.884 | 19.242 |
| Elastic Net | 24.891 | 19.248 |
| Ridge Regression | 24.892 | 19.240 |
| Random Forest | 25.091 | 19.302 |
| Training Mean | 28.459 | 22.215 |
| Current wRC+ | 30.022 | 23.027 |

Boosting had the lowest testing error, but linear regression performed nearly as well. Current-season wRC+, slugging percentage and home runs were the most important predictors according to random forest.

## Limitations

Our dataset only includes players with at least 100 plate appearances in consecutive seasons. The shortened 2020 season may also affect some batting statistics. Ridge and Elastic Net were tuned using chronological validation, while random forest and boosting used fixed parameters. Player injuries, changes in playing time and other factors may affect prediction accuracy.

## Sources

- FanGraphs: https://www.fangraphs.com/leaders/major-league
- wRC+: https://library.fangraphs.com/offense/wrc/
- baseballr: https://billpetti.github.io/baseballr/
- tidyverse: https://www.tidyverse.org/
- glmnet: https://glmnet.stanford.edu/
- randomForest: https://cran.r-project.org/package=randomForest
- gbm: https://cran.r-project.org/package=gbm
- R: https://www.r-project.org/
- Shiny: https://shiny.posit.co/

## AI Disclosure

## Generative AI Disclosure

ChatGPT was used as a supplementary tool throughout this project to assist with understanding statistical methods, programming and debugging in R, interpreting model results, reviewing project requirements, and organizing project documentation. All AI-assisted work was reviewed by the group, and the group takes responsibility for the accuracy of the analysis, implementation, and conclusions.
