library(data.table)
library(ggplot2)

# Load CP results
df <- readRDS("outputs/cp_results.rds")

# -----------------------------
# METRICS FUNCTION
# -----------------------------
evaluate_model <- function(data) {
  
  coverage <- mean(data$Actual >= data$Lower & data$Actual <= data$Upper)
  width <- mean(data$Upper - data$Lower)
  
  return(list(coverage = coverage, width = width))
}

# -----------------------------
# APPLY TO EACH MODEL
# -----------------------------
models <- unique(df$Model)

results <- lapply(models, function(m) {
  
  temp <- df[Model == m]
  
  metrics <- evaluate_model(temp)
  
  data.table(
    Model = m,
    Coverage = metrics$coverage,
    Avg_Width = metrics$width
  )
})

results_table <- rbindlist(results)

# Save results
fwrite(results_table, "outputs/metrics.csv")

print(results_table)

# -----------------------------
# PLOT (INTERVAL VISUALIZATION)
# -----------------------------
sample_plot <- df[Model == "LightGBM"][1:200]

p <- ggplot(sample_plot, aes(x = Datetime)) +
  geom_line(aes(y = Actual), color = "black") +
  geom_line(aes(y = Lower), color = "blue") +
  geom_line(aes(y = Upper), color = "blue") +
  ggtitle("Prediction Intervals (LightGBM)")

ggsave("outputs/interval_plot.png", p, width = 8, height = 4)

cat("✅ Evaluation complete\n")