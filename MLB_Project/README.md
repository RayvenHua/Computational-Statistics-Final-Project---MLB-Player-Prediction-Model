  # Predicting MLB Player Performance
Ray Levine and James Quintero | Computational Statistics | Professor Castillo

## Run
Open the extracted folder as an RStudio project (MLB_Project.Rproj), open RUN_ME.R and click Source. Internet is required for first download. The script caches annual CSVs. If downloading fails, export one full-season non-pitcher batting leaderboard per year with minimum 100 PA from FanGraphs, save as data/batting_YYYY.csv with player ID and all required fields, then rerun. Do not substitute fabricated data.

## Workflow
01_data.R downloads and cleans 2018–2025 data and joins player IDs across consecutive years. 02_explore.R explores training years and saves four graphs and summaries. 03_models.R fits baseline, linear and ridge models, tunes ridge using expanding year windows, and evaluates on 2024–2025 target seasons. Outputs are saved in outputs/. Review missing values and extreme changes before drawing conclusions. Keep raw CSVs and document package versions. Both partners should commit their own work.

## Decisions and limitations
Regression target is next-season wRC+. Minimum 100 PA in both years restricts inference to returning hitters with sufficient playing time; 2020 shortened season makes counting stats less comparable. OPS is omitted from regression because it duplicates OBP + SLG. Test seasons are preliminary holdout; avoid tuning on their errors. Later use a fresh untouched season or nested temporal evaluation for final comparisons. No live download or R execution was possible in the drafting environment; verify all outputs locally.

## Sources
- FanGraphs batting data: https://www.fangraphs.com/leaders/major-league
- wRC+: https://library.fangraphs.com/offense/wrc/
- baseballr: https://billpetti.github.io/baseballr/reference/fg_batter_leaders.html
- glmnet: https://glmnet.stanford.edu/
- tidyverse: https://www.tidyverse.org/

## AI disclosure
ChatGPT assisted with drafting R scripts, workflow organization and statistical explanations. The authors must run, verify, understand and revise the analysis and accurately describe their own contributions.
