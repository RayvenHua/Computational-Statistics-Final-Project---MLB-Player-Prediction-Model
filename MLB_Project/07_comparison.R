library(tidyverse)

original <- read_csv("outputs/model_results.csv")

rf <- read_csv("outputs/rf_results.csv")
boost <- read_csv("outputs/boost_results.csv")
elastic <- read_csv("outputs/elastic_results.csv")

new_models <- bind_rows(rf, boost, elastic) %>%
  select(Model, RMSE = Test_RMSE, MAE)

comparison <- bind_rows(original, new_models) %>%
  arrange(RMSE)

print(as.data.frame(comparison))

write_csv(comparison, "outputs/final_comparison.csv")

p1 <- ggplot(comparison,
             aes(reorder(Model, -RMSE), RMSE)) +
  geom_col(fill = "steelblue") +
  geom_text(aes(label = round(RMSE, 2)), hjust = -0.1) +
  coord_flip() +
  ylim(0, 35) +
  labs(title = "Model Comparison: RMSE",
       x = NULL, y = "Test RMSE") +
  theme_minimal()

print(p1)

ggsave("outputs/final_rmse.png", p1,
       width = 8, height = 5)

p2 <- ggplot(comparison,
             aes(reorder(Model, -MAE), MAE)) +
  geom_col(fill = "darkseagreen4") +
  geom_text(aes(label = round(MAE, 2)), hjust = -0.1) +
  coord_flip() +
  ylim(0, 28) +
  labs(title = "Model Comparison: MAE",
       x = NULL, y = "Test MAE") +
  theme_minimal()

print(p2)

ggsave("outputs/final_mae.png", p2,
       width = 8, height = 5)