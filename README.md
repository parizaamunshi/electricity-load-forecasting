# ⚡ Electricity Load Forecasting with Conformal Prediction

## 📌 Overview

This project implements **short-term electricity load forecasting with uncertainty quantification** using **Conformal Prediction** in R.

Unlike traditional forecasting methods that provide only point estimates, this system generates **prediction intervals with statistical coverage guarantees**, making it more reliable for real-world energy applications.

---

## 🚀 Features

* 📊 Time series forecasting using:

  * Linear Regression
  * ARIMA
  * Prophet
  * LightGBM

* 📏 Uncertainty Quantification:

  * Split Conformal Prediction
  * 90% prediction intervals

* 📈 Evaluation Metrics:

  * Coverage (interval reliability)
  * Average interval width (sharpness)

* 🌐 Interactive Dashboard:

  * Built with React
  * Model comparison
  * Live visualization of prediction intervals

---

## 🧠 Methodology

### 1. Data Processing

* Hourly electricity load dataset (PJM)
* Missing value handling
* Time-based feature extraction

### 2. Feature Engineering

* Hour, day, month, weekend indicator
* Lag features (1, 24, 168 hours)
* Rolling mean (24-hour)

### 3. Model Training

Four models are trained on historical data:

* Linear Regression (baseline)
* ARIMA (statistical model)
* Prophet (seasonality-aware model)
* LightGBM (machine learning model)

### 4. Conformal Prediction

Prediction intervals are generated using calibration residuals:

Lower = prediction − q
Upper = prediction + q

Where `q` is the (1 − α) quantile of residuals.

---

## 📊 Results

* Achieved ~90% coverage across models
* LightGBM produced tighter intervals
* Trade-off observed between coverage and interval width

---

## 📁 Project Structure

```bash
electricity-load-forecasting/
├── scripts/
│   ├── data_pipeline.R
│   ├── models.R
│   ├── conformal.R
│   ├── evaluation.R
├── frontend/          
├── main.R
├── README.md
```

---

## ⚙️ Setup Instructions

### 1. Clone Repository

```bash
git clone https://github.com/YOUR_USERNAME/electricity-load-forecasting.git
cd electricity-load-forecasting
```

---

### 2. Install R Dependencies

```r
install.packages(c(
  "data.table",
  "lubridate",
  "forecast",
  "prophet",
  "lightgbm",
  "ggplot2",
  "jsonlite"
))
```

---

### 3. Add Dataset

Download PJM dataset and place it in:

```bash
data/pjm.csv
```

---

### 4. Run Full Pipeline

```r
source("main.R")
```

---

## 🌐 Frontend (React Dashboard)

```bash
cd frontend
npm install
npm start
```

---

## 📦 Output

* Prediction intervals
* Evaluation metrics
* Interactive visualization dashboard


## 📌 Notes

* Dataset is not included due to size constraints
* Results can be reproduced by following setup instructions
