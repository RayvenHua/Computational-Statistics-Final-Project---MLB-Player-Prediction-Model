library(tidyverse)
library(randomForest)

set.seed(123)

d <- read_csv("data/model_data.csv")

train <- filter(d, Next_Season <= 2023)
test <- filter(d, Next_Season >= 2024)

rf <- randomForest(
  Next_wRC ~ Age + PA + HR + AVG + OBP + SLG +
    BB_pct + K_pct + wRC_plus,
  data = train,
  ntree = 500,
  mtry = 3,
  importance = TRUE
)

print(rf)

train_pred <- predict(rf, train)
test_pred <- predict(rf, test)

train_rmse <- sqrt(mean((train$Next_wRC - train_pred)^2))
test_rmse <- sqrt(mean((test$Next_wRC - test_pred)^2))
test_mae <- mean(abs(test$Next_wRC - test_pred))
oob_rmse <- sqrt(tail(rf$mse, 1))

results <- data.frame(
  Model = "Random Forest",
  Training_RMSE = train_rmse,
  Test_RMSE = test_rmse,
  MAE = test_mae,
  OOB_RMSE = oob_rmse
)

print(results)

importance(rf)
varImpPlot(rf)
plot(rf)

dir.create("outputs", showWarnings = FALSE)
write_csv(results, "outputs/rf_results.csv")
saveRDS(rf, "outputs/random_forest.rds")

comparison <- read_csv("outputs/model_results.csv")

comparison <- bind_rows(
  comparison,
  data.frame(
    Model = "Random Forest",
    RMSE = test_rmse,
    MAE = test_mae
  )
)

ggplot(comparison, aes(x = reorder(Model, RMSE), y = RMSE)) +
  geom_col(fill = "steelblue") +
  geom_text(aes(label = round(RMSE, 2)), hjust = -0.1) +
  coord_flip() +
  ylim(0, 35) +
  labs(title = "Model Performance Comparison",
       x = NULL, y = "Test RMSE") +
  theme_minimal()

png("outputs/rf_importance.png", width = 1200, height = 800)
varImpPlot(rf)
dev.off()

png("outputs/rf_error.png", width = 1200, height = 800)
plot(rf)
dev.off()

ggsave("outputs/model_comparison_with_rf.png",
       plot = last_plot(), width = 8, height = 5)
