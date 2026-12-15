library(tidyverse)
library(glmnet)

set.seed(123)

d <- read_csv("data/model_data.csv")

train <- filter(d, Next_Season <= 2023)
test <- filter(d, Next_Season >= 2024)

f <- Next_wRC ~ Age + PA + HR + AVG + OBP + SLG +
  BB_pct + K_pct + wRC_plus

x <- function(d) model.matrix(f, d)[, -1, drop = FALSE]

alphas <- c(0.25, 0.5, 0.75)
lambdas <- exp(seq(log(100), log(0.001), length.out = 100))

tuning <- map_dfr(alphas, function(a) {
  
  errors <- sapply(2021:2023, function(year) {
    
    tr <- filter(train, Next_Season < year)
    val <- filter(train, Next_Season == year)
    
    fit <- glmnet(x(tr), tr$Next_wRC,
                  alpha = a, lambda = lambdas)
    
    pred <- predict(fit, newx = x(val), s = lambdas)
    
    colMeans((val$Next_wRC - pred)^2)
  })
  
  tibble(
    alpha = a,
    lambda = lambdas,
    RMSE = sqrt(rowMeans(errors))
  )
})

best <- tuning %>% slice_min(RMSE, n = 1, with_ties = FALSE)

print(best)

elastic <- glmnet(
  x(train), train$Next_wRC,
  alpha = best$alpha,
  lambda = lambdas
)

train_pred <- predict(elastic, x(train), s = best$lambda)
test_pred <- predict(elastic, x(test), s = best$lambda)

train_rmse <- sqrt(mean((train$Next_wRC - train_pred)^2))
test_rmse <- sqrt(mean((test$Next_wRC - test_pred)^2))
test_mae <- mean(abs(test$Next_wRC - test_pred))

results <- data.frame(
  Model = "Elastic Net",
  Training_RMSE = train_rmse,
  Test_RMSE = test_rmse,
  MAE = test_mae
)

print(results)

coef(elastic, s = best$lambda)

p <- ggplot(tuning, aes(lambda, RMSE, color = factor(alpha))) +
  geom_line() +
  scale_x_log10() +
  labs(title = "Elastic Net Tuning",
       x = "Lambda",
       y = "Validation RMSE",
       color = "Alpha") +
  theme_minimal()

print(p)

write_csv(results, "outputs/elastic_results.csv")
write_csv(tuning, "outputs/elastic_tuning.csv")

ggsave("outputs/elastic_tuning.png", p,
       width = 8, height = 5)

saveRDS(list(model = elastic, alpha = best$alpha,
             lambda = best$lambda),
        "outputs/elastic_net.rds")

writeLines(capture.output(coef(elastic, s = best$lambda)),
           "outputs/elastic_coefficients.txt") 