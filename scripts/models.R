library(data.table)
library(forecast)
library(prophet)
library(lightgbm)

# -----------------------------
# LOAD DATA
# -----------------------------
train <- readRDS("data/train.rds")
calib <- readRDS("data/calib.rds")
test  <- readRDS("data/test.rds")

# -----------------------------
# SPEED OPTIMIZATION (IMPORTANT)
# -----------------------------
train <- train[1:10000]
calib <- calib[1:5000]
test  <- test[1:5000]

future_data <- rbind(calib, test)

# -----------------------------
# FEATURES
# -----------------------------
features <- c("hour","day","month","is_weekend","lag_1","lag_24","lag_168","roll_mean_24")

# -----------------------------
# 1. LINEAR REGRESSION
# -----------------------------
lm_model <- lm(Load ~ hour + day + month + is_weekend + lag_1 + lag_24 + lag_168 + roll_mean_24, data=train)

lm_preds <- predict(lm_model, newdata=future_data)

cat("✅ Linear Regression done\n")

# -----------------------------
# 2. ARIMA
# -----------------------------
ts_train <- ts(train$Load, frequency = 24)

arima_model <- auto.arima(
  ts_train,
  stepwise = TRUE,
  approximation = TRUE,
  seasonal = FALSE
)

arima_preds <- forecast(arima_model, h=nrow(future_data))$mean

cat("✅ ARIMA done\n")

# -----------------------------
# 3. PROPHET (OPTIMIZED)
# -----------------------------
prophet_train <- train[, .(ds = Datetime, y = Load)]

prophet_model <- prophet(
  prophet_train,
  daily.seasonality = TRUE,
  weekly.seasonality = FALSE,
  yearly.seasonality = FALSE,
  changepoint.prior.scale = 0.05
)

future_prophet <- future_data[, .(ds = Datetime)]

prophet_forecast <- predict(prophet_model, future_prophet)

prophet_preds <- prophet_forecast$yhat

cat("✅ Prophet done\n")

# -----------------------------
# 4. LIGHTGBM (FAST)
# -----------------------------
train_matrix <- as.matrix(train[, ..features])
train_label  <- train$Load

lgb_train <- lgb.Dataset(data = train_matrix, label = train_label)

params <- list(objective = "regression", metric = "rmse")

lgb_model <- lgb.train(params, lgb_train, nrounds = 20)

test_matrix <- as.matrix(future_data[, ..features])

lgb_preds <- predict(lgb_model, test_matrix)

cat("✅ LightGBM done\n")

# -----------------------------
# SAVE RESULTS
# -----------------------------
results <- data.table(
  Datetime = future_data$Datetime,
  Actual   = future_data$Load,
  LM       = lm_preds,
  ARIMA    = as.numeric(arima_preds),
  Prophet  = prophet_preds,
  LightGBM = lgb_preds
)

saveRDS(results, "outputs/predictions.rds")

cat("🎉 ALL MODELS COMPLETED SUCCESSFULLY\n")