library(data.table)

# Load predictions
df <- readRDS("outputs/predictions.rds")

# Split again (calibration vs test)
n <- nrow(df)

calib <- df[1:floor(0.5*n)]
test  <- df[(floor(0.5*n)+1):n]

alpha <- 0.1  # 90% interval

# -----------------------------
# SPLIT CONFORMAL
# -----------------------------
split_cp <- function(actual, pred_calib, pred_test, alpha=0.1) {
  
  # residuals
  res <- abs(actual - pred_calib)
  
  # quantile
  q <- quantile(res, 1 - alpha)
  
  lower <- pred_test - q
  upper <- pred_test + q
  
  return(list(lower=lower, upper=upper))
}

# -----------------------------
# APPLY TO ALL MODELS
# -----------------------------
models <- c("LM","ARIMA","Prophet","LightGBM")

results_list <- list()

for (m in models) {
  
  cp <- split_cp(
    actual = calib$Actual,
    pred_calib = calib[[m]],
    pred_test = test[[m]],
    alpha = alpha
  )
  
  temp <- data.table(
    Datetime = test$Datetime,
    Actual = test$Actual,
    Model = m,
    Lower = cp$lower,
    Upper = cp$upper
  )
  
  results_list[[m]] <- temp
}

final_cp <- rbindlist(results_list)

saveRDS(final_cp, "outputs/cp_results.rds")

cat("✅ Split Conformal completed\n")