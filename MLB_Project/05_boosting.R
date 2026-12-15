library(tidyverse)
library(gbm)

set.seed(123)

d <- read_csv("data/model_data.csv")

train <- filter(d, Next_Season <= 2023)
test <- filter(d, Next_Season >= 2024)

boost <- gbm(
  Next_wRC ~ Age + PA + HR + AVG + OBP + SLG +
    BB_pct + K_pct + wRC_plus,
  data = train,
  distribution = "gaussian",
  n.trees = 500,
  interaction.depth = 2,
  shrinkage = 0.01,
  verbose = FALSE
)

train_pred <- predict(boost, train, n.trees = 500)
test_pred <- predict(boost, test, n.trees = 500)

train_rmse <- sqrt(mean((train$Next_wRC - train_pred)^2))
test_rmse <- sqrt(mean((test$Next_wRC - test_pred)^2))
test_mae <- mean(abs(test$Next_wRC - test_pred))

results <- data.frame(
  Model = "Boosting",
  Training_RMSE = train_rmse,
  Test_RMSE = test_rmse,
  MAE = test_mae
)

print(results)

summary(boost)
plot(boost, i.var = "wRC_plus")

dir.create("outputs", showWarnings = FALSE)

write_csv(results, "outputs/boost_results.csv")
saveRDS(boost, "outputs/boosting.rds")

png("outputs/boost_importance.png", width = 1200, height = 800)
summary(boost)
dev.off()

png("outputs/boost_effect.png", width = 1200, height = 800)
plot(boost, i.var = "wRC_plus")
dev.off()