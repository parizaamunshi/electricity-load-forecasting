library(shiny)
library(data.table)
library(ggplot2)

# Load results
cp_data <- readRDS("outputs/cp_results.rds")

# UI
ui <- fluidPage(
  titlePanel("Electricity Load Forecasting with Conformal Prediction"),
  
  sidebarLayout(
    sidebarPanel(
      selectInput("model", "Select Model:",
                  choices = unique(cp_data$Model),
                  selected = "LightGBM")
    ),
    
    mainPanel(
      plotOutput("plot")
    )
  )
)

# SERVER
server <- function(input, output) {
  
  output$plot <- renderPlot({
    
    df <- cp_data[Model == input$model][1:300]
    
    ggplot(df, aes(x = Datetime)) +
      geom_line(aes(y = Actual), color = "black") +
      geom_line(aes(y = Lower), color = "blue") +
      geom_line(aes(y = Upper), color = "blue") +
      ggtitle(paste("Prediction Intervals -", input$model))
    
  })
}

# RUN APP
shinyApp(ui = ui, server = server)