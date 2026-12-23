# DoorDash Delivery Time Prediction & Operational Analysis

**Technology Stack:** Python | SQL Server | Pandas | NumPy | Scikit-learn | XGBoost | Machine Learning

## 1. Project Overview

This project focuses on predicting food delivery duration and identifying the key operational factors influencing delivery time.

Using historical food delivery data, the project combines SQL-based data profiling, Python-based exploratory data analysis, feature engineering, and machine learning to develop a predictive model capable of estimating delivery time for unseen orders.

The analysis explores how delivery distance, restaurant preparation time, courier experience, weather conditions, and order characteristics influence delivery duration.

Multiple regression algorithms are evaluated to identify the best-performing model, with XGBoost achieving the strongest validation performance.

The primary objective is to support more accurate delivery time estimation and provide actionable insights into food delivery operations.

## 2. Business Objectives

- Predict food delivery duration using historical order and operational data.
- Identify the most influential factors affecting delivery time.
- Analyse the relationship between delivery distance and delivery duration.
- Understand how restaurant preparation time influences delivery performance.
- Evaluate the impact of weather conditions and courier vehicle types.
- Compare multiple machine learning regression algorithms.
- Generate delivery time predictions for previously unseen orders.
- Support operational planning through data-driven insights.

## 3. Dataset Overview

The project uses two datasets containing historical food delivery order information.

| Dataset | Records | Columns |
|---|---:|---:|
| Training Dataset | 8,000 | 13 |
| Testing Dataset | 2,000 | 12 |
| Total | 10,000 | |

The training dataset contains the target variable `delivery_minutes`, whereas the test dataset contains the input features required for final predictions.

### Dataset Features

| Column | Description |
|---|---|
| order_id | Unique order identifier |
| order_placed_at | Date and time when the order was placed |
| restaurant_id | Unique restaurant identifier |
| cuisine | Restaurant cuisine category |
| restaurant_avg_prep_minutes | Average restaurant preparation time |
| city_zone | Delivery location zone |
| distance_km | Distance between restaurant and delivery destination |
| items_count | Number of items in the order |
| order_subtotal | Total order subtotal |
| courier_vehicle | Vehicle used by the delivery courier |
| courier_trips_completed | Number of trips previously completed by the courier |
| weather | Weather conditions during delivery |
| delivery_minutes | Actual delivery duration (target variable) |

## 4. Tools and Technologies

**Database and Querying**
- Microsoft SQL Server
- SQL

**Programming and Data Analysis**
- Python
- Pandas
- NumPy

**Data Visualization**
- Matplotlib
- Seaborn

**Machine Learning**
- Scikit-learn
- XGBoost
- Linear Regression
- Random Forest Regression
- Gradient Boosting

**Model Persistence**
- Joblib
- Scikit-learn Pipeline

## 5. Project Workflow

### 5.1 SQL Data Profiling and Quality Assessment

Performed initial data quality assessment using Microsoft SQL Server.

Key activities:

- Validated training and testing dataset row counts.
- Checked duplicate order IDs.
- Verified train-test ID overlap.
- Identified missing values across dataset columns.
- Analysed missing weather and courier information.
- Investigated missing-value patterns across restaurants and city zones.
- Examined numerical feature distributions and extreme observations.
- Validated numerical business rules.
- Preserved original records without unnecessary deletion.

**Data Quality Findings**

| Data Quality Check | Result |
|---|---:|
| Training Records | 8,000 |
| Testing Records | 2,000 |
| Missing Weather (Training) | 228 |
| Missing Courier Trips (Training) | 329 |
| Both Attributes Missing | 16 |
| Duplicate Order IDs | 0 |
| Train-Test ID Overlap | 0 |

The SQL analysis identified missing values and unusual observations without modifying the original datasets.

### 5.2 Exploratory Data Analysis

Performed exploratory data analysis using Python to understand delivery-time patterns and relationships between operational variables.

Key analysis areas:

- Distribution of delivery duration.
- Delivery distance versus delivery time.
- Restaurant preparation time versus delivery time.
- Order size and subtotal relationships.
- Delivery performance across different cuisines.
- Delivery time across city zones.
- Courier vehicle comparisons.
- Weather-related delivery patterns.

Matplotlib and Seaborn were used to visualize distributions, identify patterns, and investigate relationships between variables.

### 5.3 Feature Engineering

Created additional features to improve the predictive capability of the machine learning models.

| Engineered Feature | Description |
|---|---|
| order_hour | Hour extracted from order placement timestamp |
| order_day | Day of the week extracted from order date |
| is_weekend | Identifies weekend orders |
| weather_missing | Indicates missing weather information |
| courier_missing | Indicates missing courier trip information |
| courier_trips_log | Log-transformed courier experience |

The original order ID and raw timestamp were excluded from model inputs.

### 5.4 Data Preprocessing

Implemented a Scikit-learn preprocessing pipeline to ensure consistent data preparation.

**Numerical Features**
- Missing-value imputation using median values.
- StandardScaler for feature scaling.

**Categorical Features**
- Missing-value imputation using the most frequent category.
- One-hot encoding using OneHotEncoder.
- Handling previously unseen categories using `handle_unknown="ignore"`.

Preprocessing steps were integrated into machine learning pipelines to ensure consistent transformations between training and validation datasets.

### 5.5 Machine Learning Model Development

Developed and compared four regression models to predict food delivery duration.

**Models Evaluated**

1. Mean Baseline Regression
2. Linear Regression
3. Random Forest Regressor
4. XGBoost Regressor

**XGBoost Hyperparameters**

```python
XGBRegressor(
    n_estimators=300,
    max_depth=4,
    learning_rate=0.05,
    objective="reg:squarederror",
    random_state=42,
    n_jobs=-1
)
```

The training dataset was divided into training and validation subsets using an 80:20 split.

- Training samples: 6,400
- Validation samples: 1,600

The separate test dataset was reserved for generating final predictions.

### 5.6 Model Evaluation

Evaluated model performance using three regression metrics:

- **MAE (Mean Absolute Error):** Measures the average absolute difference between actual and predicted delivery times.
- **RMSE (Root Mean Squared Error):** Penalizes larger prediction errors.
- **R² Score:** Measures the proportion of variation in delivery time explained by the model.

**Model Performance Comparison**

| Model | MAE | RMSE | R² Score |
|---|---:|---:|---:|
| Mean Baseline | 7.63 | 10.61 | 0.00 |
| Linear Regression | 3.80 | 7.07 | 0.56 |
| Random Forest | 3.81 | 7.29 | 0.53 |
| **XGBoost** | **3.36** | **6.84** | **0.58** |

**Best Performing Model: XGBoost Regressor**

XGBoost achieved the lowest validation MAE of approximately 3.36 minutes, outperforming the other evaluated regression models.

The model explains approximately 58% of the variation in delivery time on the validation dataset.

### 5.7 Feature Importance Analysis

Applied permutation importance to understand which input features contributed most to the predictive performance of the selected XGBoost model.

**Top Predictive Features**

| Feature | Importance |
|---|---:|
| Distance (km) | 5.063 |
| Restaurant Average Preparation Time | 3.241 |
| Courier Vehicle | 0.839 |
| Order Hour | 0.511 |
| Weather | 0.358 |
| Items Count | 0.195 |

**Key Observations**

- Delivery distance is the most influential predictive feature.
- Restaurant preparation time is another major contributor to delivery time estimation.
- Courier vehicle type and order placement hour provide additional predictive information.
- Weather and order characteristics contribute additional information to the model.

Permutation importance measures predictive usefulness and does not establish causal relationships.

### 5.8 Model Diagnostics

Performed additional model diagnostics to evaluate prediction quality.

- Actual versus predicted delivery time comparison.
- Residual distribution analysis.
- Residuals versus predicted delivery time.
- Identification of potential prediction errors and patterns.

These diagnostic checks help evaluate whether the model systematically overestimates or underestimates delivery duration.

### 5.9 Final Prediction and Model Saving

After identifying XGBoost as the best-performing model:

- Retrained the selected model using all 8,000 labelled training records.
- Generated predictions for all 2,000 unseen test records.
- Prevented negative delivery-time predictions.
- Exported predictions into a CSV file.
- Saved the complete preprocessing and modelling pipeline using Joblib.

**Generated Outputs**

- `doordash_predictions.csv`
- `doordash_delivery_model.pkl`

## 6. Business Insights and Recommendations

### Delivery Distance Optimization

Distance is the strongest predictive feature. Delivery operations can benefit from efficient courier allocation and improved delivery-zone planning.

### Restaurant Preparation Efficiency

Restaurant preparation time has a substantial relationship with predicted delivery duration. Monitoring preparation performance can help identify operational bottlenecks.

### Courier Allocation

Courier vehicle type provides additional predictive information. Courier assignment strategies can consider delivery distance and vehicle suitability.

### Peak-Hour Planning

Order placement hour contributes to prediction performance. Historical delivery patterns can support better operational planning during busy periods.

### Weather Monitoring

Weather conditions provide useful contextual information when estimating delivery duration. Weather-related information should be monitored alongside other operational factors.

These recommendations are based on predictive associations and should be validated through operational testing before implementation.

## 7. Repository Structure

```text
DoorDash-Delivery-Time-Prediction/
│
├── data/
│   ├── deliveries_train.csv
│   └── deliveries_test.csv
│
├── sql/
│   └── DoorDash_SQL_Analysis.sql
│
├── notebooks/
│   └── 03_DoorDash_Delivery_Time_Prediction.ipynb
│
├── outputs/
│   ├── doordash_predictions.csv
│   └── doordash_delivery_model.pkl
│
├── images/
│   ├── eda_visualizations.png
│   ├── model_comparison.png
│   └── feature_importance.png
│
├── README.md
└── requirements.txt
```

## 8. Future Improvements

- Perform hyperparameter tuning using GridSearchCV or RandomizedSearchCV.
- Implement cross-validation for more robust model evaluation.
- Explore time-based validation to evaluate performance on future orders.
- Apply SHAP for more detailed model explainability.
- Build an interactive Power BI dashboard for delivery performance monitoring.
- Develop a real-time delivery-time prediction application using FastAPI.

## 9. Project Outcome

This project demonstrates an end-to-end predictive analytics workflow, combining SQL-based data quality assessment, Python-based exploratory analysis, feature engineering, and machine learning.

By comparing multiple regression algorithms and applying permutation importance, XGBoost was identified as the best-performing model for estimating food delivery duration.

The final model achieved a validation MAE of approximately 3.36 minutes and generated delivery-time predictions for 2,000 unseen orders.

The project highlights the practical application of machine learning in delivery operations, predictive analytics, and data-driven business decision-making.

## 10. Author

**Souhardya Sarkar**

Data Analyst | SQL | Python | Power BI | Machine Learning

LinkedIn: https://www.linkedin.com/in/souhardya-sarkar-/

GitHub: https://github.com/Souhardya-Sarkar1999
