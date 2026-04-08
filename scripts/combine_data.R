library(data.table)

files <- list.files("data", pattern = "*.csv", full.names = TRUE)

df_list <- lapply(files, function(f) {
  temp <- fread(f)
  
  # Keep only first 2 columns
  temp <- temp[, 1:2, with = FALSE]
  
  # Rename safely
  setnames(temp, c("Datetime", "Load"))
  
  return(temp)
})

df <- rbindlist(df_list)

# Convert datetime
df[, Datetime := as.POSIXct(Datetime)]

# Sort
setorder(df, Datetime)

# Save
fwrite(df, "data/pjm.csv")

cat("✅ Combined dataset created\n")
