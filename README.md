# HR Employee Attrition – Decision Tree Classification
### ALY6040: Data Mining | Northeastern University Vancouver

## Overview
This project applies a decision tree classification model to the IBM HR Analytics 
Employee Attrition dataset to identify the strongest predictors of voluntary employee 
attrition and flag at-risk employees. The analysis was completed as an individual 
technique assignment for ALY6040: Data Mining.

The project consists of two parts:
1. **Exploratory Data Analysis (EDA)** — initial exploration and cleaning of the dataset
2. **Decision Tree Classification** — building, evaluating, and pruning a classification model

---

## Dataset
- **Source:** IBM HR Analytics Employee Attrition & Performance (Kaggle)
- **Records:** 1,470 employees | 32 variables after cleaning
- **Target Variable:** `Attrition` (Yes/No)
- **Class Distribution:** 84% No (Stayed), 16% Yes (Left)
- **Excluded Variables:** `EmployeeCount`, `Over18`, `StandardHours` (zero variance), `employee_number` (identifier), `job_role` (9-level factor causing visualization issues)

---

## Repository Structure
<img width="853" height="328" alt="image" src="https://github.com/user-attachments/assets/56d7b53b-fdfe-4be0-a2bd-5928e0e5e4dd" />

---

## How to Run

### Prerequisites
Make sure you have R and RStudio installed. Then install the required packages:

```r
install.packages(c(
  "tidyverse",
  "janitor",
  "rpart",
  "rpart.plot",
  "caret",
  "pROC",
  "knitr",
  "kableExtra",
  "svgPanZoom",
  "svglite"
))
```

### Step 1 — Run the EDA Script
Open and run `Script.R` in RStudio. This will:
- Load the raw `HR-Employee-Attrition.csv`
- Clean column names using `janitor::clean_names()`
- Remove constant columns
- Convert ordinal and categorical variables to labeled factors
- Save the cleaned dataset as `data_clean.rds`

```r
source("Script.R")
```

### Step 2 — Knit the EDA Report
Open `Report.Rmd` in RStudio and click **Knit** to generate `Report.html`.
This produces the full exploratory data analysis including:
- Dataset overview and structure
- Missing value and duplicate checks
- Univariate and bivariate visualizations
- Attrition distribution across key variables

### Step 3 — Knit the Classification Report
Open `Classification.Rmd` in RStudio and click **Knit** to generate `Classification.html`.

> ⚠️ Make sure `data_clean.rds` exists in the project folder before knitting.
> Run `Script.R` first if it doesn't.

This produces the full decision tree analysis including:
- Train/test split (70/30 stratified)
- Decision tree model with loss matrix
- Tree visualization
- Complexity parameter (CP) table
- Confusion matrix and performance metrics
- ROC curve and AUC
- Feature importance table and plot
- Pruning with optimal CP selection
- Original vs pruned model comparison

---

## Methodology

### Data Preparation
The raw dataset is cleaned in `Script.R` and saved as `data_clean.rds` to ensure
consistency between the EDA and classification scripts.

### Class Imbalance Handling
The dataset has a significant class imbalance (84% No, 16% Yes). A **loss matrix** 
is applied to penalize false negatives (missed attrition cases) 6x more heavily 
than false positives:

```r
parms = list(loss = matrix(c(0, 6, 1, 0), nrow = 2))
```

### Model Parameters
```r
rpart.control(
  minsplit  = 20,    # minimum records to attempt a split
  minbucket = 7,     # minimum records in a leaf node
  maxdepth  = 5,     # maximum tree depth
  cp        = 0.001  # complexity parameter threshold
)
```

### Pruning Strategy
The optimal CP is selected programmatically:
1. Filter CP table to rows with `nsplit > 0` (exclude root node)
2. Find row with minimum cross-validation error
3. Select CP from one row above (simpler tree, better generalization)

---

## Results

| Metric | Original Model | Pruned Model |
|--------|---------------|--------------|
| Accuracy | 0.7114 | 0.7636 |
| Sensitivity | 0.6056 | 0.6479 |
| Specificity | 0.7317 | 0.7859 |
| Precision | 0.3028 | 0.3680 |
| F1 Score | 0.4038 | 0.4694 |
| AUC | 0.7345 | 0.7618 |

### Top 5 Predictors
| Rank | Variable | Importance Score |
|------|----------|-----------------|
| 1 | over_time | 44.22 |
| 2 | monthly_income | 38.13 |
| 3 | total_working_years | 34.09 |
| 4 | environment_satisfaction | 25.35 |
| 5 | job_level | 21.81 |

---

## Key Findings
- **Overtime** is the single strongest predictor of attrition
- Employees working overtime and earning **below $3,745/month** face 54–57% attrition probability — the highest risk group
- Employees with **3+ years of experience**, stock options, and medium-to-high job satisfaction are the most stable segment (4–6% attrition probability)
- The pruned model (AUC = 0.7618) outperforms the original across all metrics, confirming that simpler trees generalize better to unseen data

---

## Tools & Libraries
| Tool/Library | Purpose |
|-------------|---------|
| R / RStudio | Analysis environment |
| `rpart` | Decision tree model construction |
| `rpart.plot` | Tree visualization |
| `caret` | Train/test split and model evaluation |
| `pROC` | ROC curve and AUC computation |
| `tidyverse` | Data manipulation and visualization |
| `janitor` | Column name cleaning |
| `kableExtra` | Formatted report tables |

---

## Author
**Isuri Nawodya Herath**  
Master of Professional Studies in Analytics  
Northeastern University Vancouver  
[GitHub](https://github.com/Ishu201)

---

## References
- IBM HR Analytics Employee Attrition & Performance. Kaggle. https://www.kaggle.com/datasets/itssuru/hr-employee-attrition
- Therneau, T., & Atkinson, B. (2023). rpart: Recursive Partitioning and Regression Trees. https://CRAN.R-project.org/package=rpart
- Milborrow, S. (2024). rpart.plot: Plot 'rpart' models. https://CRAN.R-project.org/package=rpart.plot
- Kuhn, M. (2023). caret: Classification and Regression Training. https://CRAN.R-project.org/package=caret
- Robin, X., et al. (2011). pROC: An open-source package for R and S+. BMC Bioinformatics, 12, 77.

