# Progress update — draft, complete after running
Ray Levine and James Quintero | Professor Castillo

We investigate whether historical MLB batting statistics predict next-season wRC+, using FanGraphs data from 2018–2025. Our workflow matches players by ID in consecutive seasons and limits the sample to hitters with at least 100 plate appearances in both seasons. The training target years are 2019–2023, and the preliminary test years are 2024–2025. We compare current-season wRC+ and a training-mean baseline against linear and ridge regression. Ridge uses expanding-window validation to choose its penalty.

## Results to fill in from outputs
- Number of players and observations: see summary.csv (training sample).
- Missing values and extreme performance changes: see missing_values.csv and extreme_changes.csv.
- Describe current versus future performance, age relationship, and correlations after examining the four exploratory figures.
- Report RMSE and MAE from model_results.csv. Discuss whether ridge improves on the baselines and why.

## Next steps
Fit random forest and boosting using the same predictor set and chronological validation. Explore elastic net, which combines L1 and L2 penalties, comparing predictive errors and selected variables. Build a Shiny app with validated input fields, predictions from saved models and a comparison plot. Publish a separate Quarto website with findings and repository link.

## Limitations and questions for peer feedback
Should we normalize counting stats by plate appearances, especially for 2020? How might excluding players who do not return affect our conclusions? Would Statcast measures improve prediction beyond traditional batting statistics?

AI disclosure: ChatGPT helped draft the code and this progress template. Replace this draft with verified findings and describe actual contributions before submission.
