# Respiratory Disease ICU Admissions – Predictive Analytics

## Project Overview

This project analyzes weekly Intensive Care Unit (ICU) admissions associated with COVID-19, Influenza, and Respiratory Syncytial Virus (RSV) in Chicago, Illinois.

The project applies exploratory data analysis, statistical modeling, machine learning, and ensemble learning techniques to identify seasonal trends, demographic patterns, and factors associated with ICU admissions.

Multiple predictive models were developed and evaluated using SAS to determine their effectiveness in predicting weekly ICU admission counts and supporting healthcare resource planning.

**Course:** MIS 5560 – Introduction to Data Science  
**University:** Oakland University  
**Semester:** Fall 2026  
**Project Type:** Academic Group Project  

---

## Project Objectives

- Analyze historical ICU admission patterns across respiratory diseases.
- Identify seasonal trends and demographic differences.
- Evaluate the relationship between epidemiological weeks and ICU admissions.
- Develop and compare statistical and machine learning models.
- Identify the most influential predictors of ICU admissions.
- Evaluate model generalization using chronological training and testing datasets.
- Generate actionable insights for healthcare resource allocation and capacity planning.

---

## Dataset

The project uses publicly available respiratory disease ICU admission data for Chicago, Illinois, obtained from Data.gov.

**Data Source:** [Data.gov](https://data.gov/)

### Dataset Characteristics

| Attribute | Description |
|---|---|
| Original observations | 10,569 |
| Original variables | 15 |
| Geographic coverage | Chicago, Illinois |
| Data frequency | Weekly |
| Diseases | COVID-19, Influenza, RSV |
| Reporting categories | All Cases, Age Group, Race/Ethnicity |
| Final modeling observations | 333 |
| Target variable | Weekly ICU admission count |

### Disease Distribution

| Disease | Observations | Percentage |
|---|---:|---:|
| Influenza | 7,657 | 72.45% |
| COVID-19 | 1,456 | 13.78% |
| RSV | 1,456 | 13.78% |
| Total | 10,569 | 100% |

The All Cases reporting category was selected for predictive modeling to prevent double-counting observations from demographic breakdowns.

---

## Technologies and Tools

- SAS
- SAS Programming
- SAS Statistical Procedures
- Exploratory Data Analysis (EDA)
- Statistical Regression
- Machine Learning
- Ensemble Learning
- Data Visualization
- Predictive Analytics

### SAS Procedures

| Procedure | Purpose |
|---|---|
| PROC CONTENTS | Dataset structure and metadata analysis |
| PROC PRINT | Data inspection |
| PROC FREQ | Frequency distribution analysis |
| PROC MEANS | Descriptive statistics and performance evaluation |
| PROC REG | Multiple linear regression |
| PROC HPSPLIT | Decision tree regression |
| PROC HPFOREST | Random forest regression |
| PROC HP4SCORE | Random forest model scoring |

---

## Project Workflow

```mermaid
flowchart TD
    A[Public Healthcare Dataset] --> B[Data Exploration]
    B --> C[Data Cleaning and Preprocessing]
    C --> D[Feature Engineering]
    D --> E[Chronological Data Partitioning]
    E --> F[Training Dataset]
    E --> G[Testing Dataset]
    F --> H[Linear Regression]
    F --> I[Decision Tree Regression]
    F --> J[Random Forest Regression]
    F --> K[Bagging Ensemble]
    H --> L[Model Evaluation]
    I --> L
    J --> L
    K --> L
    G --> L
    L --> M[Model Comparison]
    M --> N[Healthcare Business Insights]
```

---

## Data Preprocessing

The following preprocessing activities were performed to improve data quality and ensure consistency across predictive models:

- Inspected dataset structure and variable types.
- Converted character-based numerical fields using the SAS INPUT function.
- Checked for duplicate observations.
- Identified missing ICU admission counts.
- Excluded records with missing target values.
- Validated epidemiological week values.
- Retained valid zero-admission observations.
- Retained valid Week 53 observations.
- Filtered the All Cases reporting category.
- Excluded cumulative counts, percentages, and rates from predictors to prevent data leakage.
- Created binary indicators for disease categories.
- Generated a sequential chronological time index.
- Restricted modeling data to a common reporting period across all three diseases.

---

## Feature Engineering

### Target Variable

| Variable | Description |
|---|---|
| count_num | Weekly ICU admission count |

### Independent Variables

| Variable | Description |
|---|---|
| disease_influenza | Binary indicator for Influenza |
| disease_rsv | Binary indicator for RSV |
| week_num | Epidemiological week, ranging from 1 to 53 |
| t | Sequential chronological time index |

COVID-19 was used as the reference disease category. When both disease indicators equal zero, the observation represents COVID-19.

---

## Exploratory Data Analysis

Exploratory analysis was conducted to understand disease-specific admission patterns, demographic differences, and seasonal fluctuations.

### Seasonal Analysis

- ICU admissions exhibited seasonal variations across respiratory diseases.
- Epidemiological week was consistently identified as an important predictor.
- Higher admission counts were associated with certain winter weeks.
- Respiratory disease admission patterns differed across diseases.
- Historical Influenza admissions were examined before and after the COVID-19 period.

The pre- and post-COVID-19 comparison was descriptive and was not intended to establish a causal relationship.

### Age Group Analysis

- RSV ICU admissions were highest among children aged 0–4 years.
- Influenza and COVID-19 ICU admissions were highest among adults aged 65 years and older.
- Children aged 5–17 years generally exhibited lower average ICU admission counts.

### Race and Ethnicity Analysis

- Black Non-Latinx individuals recorded the highest average weekly ICU admissions across the three diseases, particularly Influenza.
- Latinx individuals also exhibited relatively high average RSV admissions.
- Asian Non-Latinx and Other Non-Latinx groups generally recorded lower average admission counts.

These demographic comparisons were based on admission counts and were not adjusted for population size. Therefore, they should not be interpreted as population-level disease risk estimates.

---

## Training and Testing Strategy

The modeling dataset was partitioned chronologically using an approximately 80:20 training-to-testing ratio.

| Dataset | Observations | Percentage | Date Range |
|---|---:|---:|---|
| Training | 267 | 80% | September 29, 2024 – June 7, 2026 |
| Testing | 66 | 20% | June 14, 2026 – November 8, 2026 |
| Total | 333 | 100% | September 2024 – November 2026 |

Chronological partitioning was selected instead of random sampling to preserve temporal ordering and simulate the prediction of future ICU admissions.

The same training and testing datasets were used across all predictive models to ensure consistent evaluation.

---

## Predictive Models

Four predictive modeling approaches were implemented.

### 1. Multiple Linear Regression

Multiple linear regression was implemented using SAS PROC REG as an interpretable statistical baseline.

The model estimates weekly ICU admissions as a linear function of disease type, epidemiological week, and chronological time.

#### Model Equation

```text
ICU Admissions = β0
               + β1(Disease_Influenza)
               + β2(Disease_RSV)
               + β3(Week_Number)
               + β4(Time_Index)
               + ε
```

#### Key Findings

- Training R-squared: 0.1121.
- The model explained approximately 11.21% of training variation.
- Influenza had a statistically significant positive association with ICU admissions compared with COVID-19.
- Epidemiological week and chronological time had significant negative coefficients.
- RSV was not statistically significant.
- Residual diagnostics indicated departures from normality.
- Some testing predictions were negative, which is not meaningful for admission counts.
- The model demonstrated limited ability to capture nonlinear and seasonal patterns.

---

### 2. Decision Tree Regression

Decision tree regression was implemented using SAS PROC HPSPLIT.

The model recursively partitions observations into homogeneous groups using variance reduction as the splitting criterion.

Three configurations were evaluated:

- Unpruned decision tree with maximum depth 4.
- Unpruned decision tree with maximum depth 8.
- Cost-complexity pruned decision tree.

#### Decision Tree Performance

| Configuration | Leaves | MAE | RMSE | R-squared |
|---|---:|---:|---:|---:|
| Unpruned – Depth 4 | 16 | 1.5324 | 1.7034 | -0.1416 |
| Unpruned – Depth 8 | 101 | 1.2355 | 1.6983 | -0.1347 |
| Pruned – Depth 8 | 6 | 1.5324 | 1.7034 | -0.1416 |

#### Key Findings

- Epidemiological week was the most influential predictor in the unpruned tree.
- The depth-8 unpruned tree achieved the lowest MAE and RMSE among the decision tree configurations.
- Cost-complexity pruning reduced the number of terminal leaves from 101 to 6.
- Pruning achieved approximately a 94% reduction in terminal leaves with minimal change in RMSE.
- The pruned model retained epidemiological week and Influenza as predictors.
- The pruned decision tree was preferred for its simplicity and interpretability.
- Negative testing R-squared values indicated limited generalization.

---

### 3. Random Forest Regression

Random forest regression was implemented using SAS PROC HPFOREST.

The model combines multiple decision trees trained using different data samples and subsets of predictors to reduce model variance and improve predictive stability.

#### Model Configuration

| Parameter | Value |
|---|---|
| Number of trees | 100 |
| Variables considered per split | 2 |
| Maximum tree depth | 20 |
| In-bag fraction | 0.6 |
| Splitting criterion | Variance |
| Training observations | 267 |
| Testing observations | 66 |
| Scoring procedure | PROC HP4SCORE |

#### Model Performance

| Metric | Value |
|---|---:|
| MAE | 1.4773 |
| MSE | 2.7470 |
| RMSE | 1.6574 |
| R-squared | -0.0807 |

#### Variable Importance

The predictors were ranked in the following order:

1. Epidemiological week
2. Chronological time index
3. Influenza indicator
4. RSV indicator

#### Key Findings

- Random forest achieved a lower RMSE than the individual decision tree models.
- It demonstrated improved predictive performance compared with the individual decision trees based on RMSE and R-squared.
- Epidemiological week and chronological time were the leading predictors.
- The negative testing R-squared indicated that the model still performed below the testing-set mean benchmark.

---

### 4. Bagging Ensemble Model

Bootstrap Aggregating (Bagging) was implemented to improve prediction stability by combining multiple regression trees.

The approach generated 20 bootstrap samples from the training dataset, trained a regression tree on each sample, and averaged their predictions.

#### Ensemble Architecture

```mermaid
flowchart TD
    A[Training Dataset] --> B[Bootstrap Sample 1]
    A --> C[Bootstrap Sample 2]
    A --> D[Bootstrap Sample 3]
    A --> E[Bootstrap Sample 20]
    B --> F[Regression Tree 1]
    C --> G[Regression Tree 2]
    D --> H[Regression Tree 3]
    E --> I[Regression Tree 20]
    F --> J[Average Predictions]
    G --> J
    H --> J
    I --> J
    J --> K[Predicted ICU Admissions]
```

#### Model Configuration

| Parameter | Value |
|---|---|
| Ensemble technique | Bootstrap Aggregating |
| Bootstrap samples | 20 |
| Base estimator | Regression Tree |
| Aggregation method | Mean prediction |
| Training observations | 267 |
| Testing observations | 66 |

#### Model Performance

| Metric | Value |
|---|---:|
| MAE | 0.9670 |
| MSE | 1.9810 |
| RMSE | 1.4075 |
| R-squared | 0.0261 |

#### Key Findings

- Achieved the lowest reported MAE and RMSE among the evaluated models.
- Was the only model with a positive reported testing R-squared.
- Produced smoother predictions by averaging individual regression tree outputs.
- Identified epidemiological week as the most influential predictor.
- Underestimated some larger increases in ICU admissions.
- Demonstrated the strongest reported predictive performance, although overall explanatory power remained limited.

---

## Model Evaluation Metrics

The predictive models were evaluated using multiple performance metrics.

| Metric | Description | Preferred Value |
|---|---|---|
| MAE | Mean Absolute Error | Lower |
| MSE | Mean Squared Error | Lower |
| RMSE | Root Mean Squared Error | Lower |
| R-squared | Coefficient of Determination | Higher |

### Mean Absolute Error (MAE)

Measures the average absolute difference between actual and predicted ICU admissions.

### Mean Squared Error (MSE)

Measures the average squared prediction error and penalizes larger errors.

### Root Mean Squared Error (RMSE)

Represents prediction error in the original unit of the target variable.

### R-squared

Measures predictive performance relative to a mean-value benchmark.

A negative testing R-squared indicates that the model performs worse than predicting the mean of the testing observations.

---

## Model Performance Comparison

| Model | MAE | RMSE | R-squared |
|---|---:|---:|---:|
| Linear Regression | N/A | N/A | N/A |
| Decision Tree – Depth 4 | 1.5324 | 1.7034 | -0.1416 |
| Decision Tree – Depth 8 | 1.2355 | 1.6983 | -0.1347 |
| Decision Tree – Pruned | 1.5324 | 1.7034 | -0.1416 |
| Random Forest | 1.4773 | 1.6574 | -0.0807 |
| **Bagging Ensemble** | **0.9670** | **1.4075** | **0.0261** |

Comparable testing metrics for linear regression were not included in the final project report.

### RMSE Comparison

```text
Decision Tree - Pruned    1.7034  █████████████████
Decision Tree - Depth 4   1.7034  █████████████████
Decision Tree - Depth 8   1.6983  █████████████████
Random Forest             1.6574  ████████████████
Bagging Ensemble          1.4075  ██████████████
```

Lower RMSE indicates better predictive accuracy.

### Best Performing Model: Bagging Ensemble

Based on the reported testing results, the Bagging Ensemble achieved:

- Approximately 34.5% lower MAE than Random Forest.
- Approximately 15.1% lower RMSE than Random Forest.
- Approximately 17.4% lower RMSE than the pruned Decision Tree.
- The only positive reported testing R-squared among the evaluated models.

Despite these improvements, the Bagging Ensemble explained only approximately 2.61% of testing-set variation.

The model requires further improvement before it can be considered a dependable operational forecasting solution.

---

## Key Project Findings

- Seasonal timing is an important factor in respiratory disease ICU admissions.
- Epidemiological week was consistently identified as an influential predictor across tree-based and ensemble models.
- Admission patterns differed considerably across disease types and age groups.
- Traditional linear regression struggled to capture nonlinear and seasonal admission patterns.
- Decision tree pruning substantially reduced model complexity with minimal change in RMSE.
- Random forest improved RMSE compared with individual decision trees.
- Bagging achieved the strongest reported testing performance.
- Historical disease type and time-based predictors alone were insufficient to accurately predict all fluctuations in ICU admissions.
- Multiple evaluation metrics are necessary to assess predictive performance and generalization.

---

## Business and Healthcare Applications

The findings provide exploratory insights that may support healthcare administrators, hospital management teams, and public health organizations.

### ICU Capacity Planning

- Identify periods historically associated with increased ICU admissions.
- Support seasonal ICU bed capacity assessments.
- Improve preparedness for respiratory disease surges.

### Healthcare Workforce Management

- Support seasonal staffing assessments.
- Identify periods that may require additional healthcare personnel.
- Improve resource allocation planning.

### Public Health Surveillance

- Monitor respiratory disease admission trends.
- Identify demographic groups with historically higher admission counts.
- Support disease-specific surveillance and prevention initiatives.

### Financial and Operational Planning

- Support seasonal healthcare budgeting.
- Improve medical equipment and supply planning.
- Assist in evaluating potential changes in healthcare resource demand.

The current models should not be used independently for clinical or operational decision-making without further validation.

---

## Project Limitations

- The final modeling dataset contained only 333 observations.
- The testing dataset contained only 66 observations.
- The testing period did not cover the full winter respiratory disease season.
- Most models produced negative testing R-squared values.
- The Bagging Ensemble achieved only a small positive R-squared.
- Demographic comparisons were not adjusted for population size.
- Only four predictors were included in the predictive models.
- External factors such as weather, vaccination rates, disease prevalence, and population characteristics were not incorporated.
- The models were limited in their ability to predict sudden increases in ICU admissions.
- Findings from Chicago may not directly generalize to other geographic regions.

---

## Future Enhancements

Potential improvements include:

- Incorporating additional historical ICU admission data.
- Extending the testing period to include complete respiratory disease seasons.
- Implementing rolling-window and expanding-window time-series cross-validation.
- Engineering lagged ICU admission features.
- Creating rolling-average and moving-standard-deviation features.
- Applying cyclical encoding to epidemiological weeks using sine and cosine transformations.
- Incorporating temperature, humidity, and other environmental variables.
- Integrating vaccination rates and community-level disease surveillance data.
- Evaluating Poisson and Negative Binomial regression models for count-based predictions.
- Comparing predictions against seasonal naive forecasting benchmarks.
- Implementing advanced forecasting models such as SARIMA and SARIMAX.
- Evaluating gradient boosting algorithms such as XGBoost and LightGBM.
- Developing prediction intervals to quantify forecasting uncertainty.
- Building an interactive healthcare analytics dashboard.
- Automating data ingestion and periodic model retraining.

---

## Suggested Repository Structure

```text
respiratory-disease-icu-admissions/
│
├── README.md
│
├── data/
│   ├── raw/
│   └── processed/
│
├── sas/
│   ├── 01_data_exploration.sas
│   ├── 02_data_preprocessing.sas
│   ├── 03_feature_engineering.sas
│   ├── 04_linear_regression.sas
│   ├── 05_decision_tree.sas
│   ├── 06_random_forest.sas
│   ├── 07_bagging_ensemble.sas
│   └── 08_model_evaluation.sas
│
├── visualizations/
│   ├── seasonal_trends/
│   ├── demographic_analysis/
│   ├── variable_importance/
│   └── model_predictions/
│
├── results/
│   ├── model_comparison/
│   └── sas_outputs/
│
└── reports/
    └── Group1_ICU_Admissions_Final_Report.docx
```

The directory structure above is a proposed organization for the project files.

---

## Reproducing the Analysis

### Prerequisites

- SAS Studio or a compatible SAS environment.
- Access to the required SAS statistical and machine learning procedures.
- Original respiratory disease ICU admissions dataset.

### Execution Steps

1. Obtain the original dataset from Data.gov.
2. Import the dataset into SAS.
3. Perform exploratory data analysis.
4. Execute data cleaning and preprocessing.
5. Create disease indicators and chronological features.
6. Partition the data chronologically into training and testing datasets.
7. Train the linear regression model.
8. Train and evaluate decision tree configurations.
9. Train and score the random forest model.
10. Generate bootstrap samples and train the bagging ensemble.
11. Calculate MAE, MSE, RMSE, and R-squared.
12. Compare model performance and generate visualizations.

---

## Lessons Learned

- Data quality and preprocessing are essential for reliable predictive analytics.
- Selecting appropriate reporting categories prevents double-counting and misleading results.
- Chronological partitioning provides a more realistic evaluation of future-period predictions.
- Traditional regression models may struggle with nonlinear and seasonal relationships.
- Decision tree pruning helps balance model complexity and interpretability.
- Ensemble learning can improve predictive performance by combining multiple models.
- Variable importance helps identify influential predictors.
- Model accuracy must be evaluated using multiple performance metrics.
- Statistical associations should not automatically be interpreted as causal relationships.
- Predictive models require continuous validation before operational deployment.

---

## Conclusion

This project demonstrates the application of statistical analysis, machine learning, and ensemble learning techniques to healthcare predictive analytics.

The analysis identified meaningful seasonal and demographic patterns in respiratory disease ICU admissions. Epidemiological week emerged as a consistently influential predictor across tree-based and ensemble models.

Among the evaluated models, the Bagging Ensemble achieved the strongest reported testing performance, with an MAE of 0.9670 and an RMSE of 1.4075.

However, its limited testing R-squared highlights the complexity of predicting healthcare demand using historical admission counts and a small set of time-based and disease-specific predictors.

Future work should focus on incorporating additional explanatory variables, improving seasonal feature engineering, and implementing more robust time-series validation techniques.

---

## References

- [Data.gov – United States Government Open Data](https://data.gov/)
- [SAS Documentation](https://documentation.sas.com/)
- Group 1. (2026). *Analysis of Respiratory Disease ICU Admissions: Seasonal Trends, Demographic Patterns, and Predictive Modeling*. MIS 5560 – Introduction to Data Science, Oakland University.

---

## Acknowledgments

This project was completed as part of the MIS 5560 – Introduction to Data Science course at Oakland University under the guidance of Professor Hongyu Gao.

---

## Disclaimer

This project was developed for academic and research purposes. The predictive models are exploratory and have not been clinically or operationally validated. They should not be used as standalone tools for medical decision-making or hospital resource allocation.

---

## Keywords

Healthcare Analytics | ICU Admissions | Predictive Analytics |
Machine Learning | SAS | Linear Regression | Decision Tree |
Random Forest | Bagging | Ensemble Learning | Seasonal Analysis |
COVID-19 | Influenza | RSV | Data Science
