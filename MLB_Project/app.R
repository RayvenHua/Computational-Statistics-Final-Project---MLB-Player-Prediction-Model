library(shiny)
library(tidyverse)
library(glmnet)
library(randomForest)
library(gbm)

d <- read_csv("data/model_data.csv")
train <- filter(d, Next_Season <= 2023)

f <- Next_wRC ~ Age + PA + HR + AVG + OBP + SLG +
  BB_pct + K_pct + wRC_plus

linear <- lm(f, data = train)

x <- model.matrix(f, train)[, -1]

tuning <- read_csv("outputs/ridge_validation.csv")
best_lambda <- tuning$lambda[which.min(tuning$validation_RMSE)]

ridge <- glmnet(x, train$Next_wRC, alpha = 0,
                lambda = tuning$lambda)

rf <- readRDS("outputs/random_forest.rds")
boost <- readRDS("outputs/boosting.rds")
elastic <- readRDS("outputs/elastic_net.rds")

ui <- fluidPage(
  titlePanel("MLB Player Performance Predictor"),
  
  sidebarLayout(
    sidebarPanel(
      numericInput("age", "Age", 27),
      numericInput("pa", "Plate Appearances", 500),
      numericInput("hr", "Home Runs", 20),
      numericInput("avg", "Batting Average", 0.270),
      numericInput("obp", "On-Base Percentage", 0.340),
      numericInput("slg", "Slugging Percentage", 0.450),
      numericInput("bb", "Walk Percentage", 9),
      numericInput("k", "Strikeout Percentage", 20),
      numericInput("wrc", "Current wRC+", 115)
    ),
    
    mainPanel(
      tabsetPanel(
        tabPanel("Predictions",
                 tableOutput("predictions"),
                 plotOutput("prediction_plot")),
        tabPanel("Model Performance",
                 tableOutput("comparison")),
        tabPanel("Variable Importance",
                 plotOutput("importance"))
      )
    )
  )
)

server <- function(input, output) {
  
  predictions <- reactive({
    
    player <- data.frame(
      Age = input$age,
      PA = input$pa,
      HR = input$hr,
      AVG = input$avg,
      OBP = input$obp,
      SLG = input$slg,
      BB_pct = input$bb / 100,
      K_pct = input$k / 100,
      wRC_plus = input$wrc
    )
    
    new_x <- as.matrix(player)
    
    data.frame(
      Model = c("Linear Regression", "Ridge Regression",
                "Random Forest", "Boosting", "Elastic Net"),
      
      Prediction = round(c(
        predict(linear, player),
        predict(ridge, new_x, s = best_lambda),
        predict(rf, player),
        predict(boost, player, n.trees = 500),
        predict(elastic$model, new_x, s = elastic$lambda)
      ), 2)
    )
  })
  
  output$predictions <- renderTable(predictions())
  
  output$prediction_plot <- renderPlot({
    ggplot(predictions(), aes(Model, Prediction)) +
      geom_col(fill = "steelblue") +
      geom_hline(yintercept = 100, linetype = "dashed") +
      coord_flip() +
      labs(title = "Predicted Next-Season Performance",
           y = "Predicted wRC+", x = NULL) +
      theme_minimal()
  })
  
  output$comparison <- renderTable({
    read_csv("outputs/final_comparison.csv")
  })
  
  output$importance <- renderPlot({
    varImpPlot(rf, main = "Random Forest Variable Importance")
  })
}

shinyApp(ui = ui, server = server)