library(data.table)
library(lubridate)

# Load data
df <- fread("data/pjm.csv")

# Rename columns if needed
setnames(df, c("Datetime", "Load"))

# Convert datetime
df[, Datetime := ymd_hms(Datetime)]

# Sort
setorder(df, Datetime)

# Handle missing
df <- na.omit(df)

# -------- FEATURE ENGINEERING --------

df[, hour := hour(Datetime)]
df[, day := wday(Datetime)]
df[, month := month(Datetime)]
df[, is_weekend := ifelse(day %in% c(1,7), 1, 0)]

df[, lag_1 := shift(Load, 1)]
df[, lag_24 := shift(Load, 24)]
df[, lag_168 := shift(Load, 168)]

df[, roll_mean_24 := frollmean(Load, 24)]

df <- na.omit(df)

# -------- SPLIT --------

n <- nrow(df)

train_end <- floor(0.7 * n)
calib_end <- floor(0.85 * n)

train <- df[1:train_end]
calib <- df[(train_end+1):calib_end]
test  <- df[(calib_end+1):n]

# Save
saveRDS(train, "data/train.rds")
saveRDS(calib, "data/calib.rds")
saveRDS(test, "data/test.rds")

cat("Data pipeline complete\n")