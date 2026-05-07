# ============================================================
# Exploratory Data Analysis – HR Attrition Dataset
# ALY6040: Data Mining - Group Project
# ============================================================

# Load the necessary libraries ──────────
library(tidyverse)   
library(skimr)        
library(ggcorrplot)  
library(scales)    
library(janitor)
library(zoo)
library(patchwork)

# Load the dataset ──────────
data <- read_csv("HR-Employee-Attrition.csv")

# Initial data exploration ──────────
dim(data)
names(data)
glimpse(data)
skim(data)

head(data)

# Data cleaning and preprocessing ==============================================
# Standardize column names
data_clean <- data %>% clean_names()

# Check for missing values
colSums(is.na(data_clean))

# Check for Duplicates
sum(duplicated(data_clean))

# Constant columns check
constant_cols <- data_clean %>%
    summarise(across(everything(), n_distinct)) %>%
    pivot_longer(everything(), names_to = "column", values_to = "unique_values") %>%
    filter(unique_values == 1)

print(constant_cols)

# Remove constant columns
data_clean <- data_clean %>% select(-employee_count, -over18, -standard_hours)

# Convert categorical variables to factors with meaningful labels
data_clean <- data_clean %>%
    mutate(
        education = factor(as.integer(education), levels = 1:5,
                           labels = c("Below College","College","Bachelor","Master","Doctor")),
        
        environment_satisfaction = factor(as.integer(environment_satisfaction), levels = 1:4,
                                          labels = c("Low","Medium","High","Very High")),
        
        job_involvement = factor(as.integer(job_involvement), levels = 1:4,
                                 labels = c("Low","Medium","High","Very High")),
        
        job_satisfaction = factor(as.integer(job_satisfaction), levels = 1:4,
                                  labels = c("Low","Medium","High","Very High")),
        
        performance_rating = factor(as.integer(performance_rating), levels = 1:4,
                                    labels = c("Low","Good","Excellent","Outstanding")),
        
        relationship_satisfaction = factor(as.integer(relationship_satisfaction), levels = 1:4,
                                           labels = c("Low","Medium","High","Very High")),
        
        work_life_balance = factor(as.integer(work_life_balance), levels = 1:4,
                                   labels = c("Bad","Good","Better","Best")),
        
        attrition       = factor(attrition),
        gender          = factor(gender),
        over_time       = factor(over_time),
        department      = factor(department),
        job_role        = factor(job_role),
        marital_status  = factor(marital_status),
        business_travel = factor(business_travel)
    )

# Post Cleaning data exploration ──────────
dim(data_clean)
names(data_clean)
glimpse(data_clean)

head(data_clean)

# Summary statistics for numeric variables =====================================
numeric_cols <- data_clean %>% select(where(is.numeric))
categorical_cols <- data_clean %>% select(where(is.factor))

num_summary <- numeric_cols %>%
    pivot_longer(everything(), names_to = "variable", values_to = "value") %>%
    group_by(variable) %>%
    summarise(
        n  = sum(!is.na(value)),
        na = sum(is.na(value)),
        mean    = round(mean(value, na.rm = TRUE), 2),
        median  = round(median(value, na.rm = TRUE), 2),
        sd      = round(sd(value, na.rm = TRUE), 2),
        min     = round(min(value, na.rm = TRUE), 2),
        q1      = round(quantile(value, 0.25, na.rm = TRUE), 2),
        q3      = round(quantile(value, 0.75, na.rm = TRUE), 2),
        max     = round(max(value, na.rm = TRUE), 2),
        outliers = sum(value < (quantile(value,0.25,na.rm=T) - 1.5*IQR(value,na.rm=T)) |
                           value > (quantile(value,0.75,na.rm=T) + 1.5*IQR(value,na.rm=T)), na.rm=T)
    )


# Numeric variables Distribution
numeric_cols %>%
    pivot_longer(
        cols = everything(),
        names_to  = "variable",
        values_to = "value"
    ) %>%
    ggplot(aes(x = value)) +
    geom_histogram(bins = 30, fill = "steelblue", color = "white", na.rm = TRUE) +
    facet_wrap(~ variable, scales = "free", ncol = 3) +
    labs(title = "Distribution of Numeric Variables", x = NULL, y = "Count") +
    theme_minimal()

# Summary statistics for categorical variables ──────────
cat_summary <- categorical_cols %>%
    pivot_longer(everything(), names_to = "variable", values_to = "value") %>%
    group_by(variable, value) %>%
    summarise(count = n()) %>%
    group_by(variable) %>%
    mutate(percent = round(count / sum(count) * 100, 2))

for (col in unique(cat_summary$variable)) { 
    cat("\n===", col, "===\n")
    
    cat_summary %>%
        filter(variable == col) %>%
        arrange(desc(count)) %>%
        print()
}

# Target Attribute Distribution
attrition_summary <- data_clean %>%
    count(attrition) %>%
    mutate(percentage = round(n / sum(n) * 100, 1))

print(attrition_summary)


# Visualizations ===============================================================
# Target variable Distribution
ggplot(data_clean, aes(x = attrition, fill = attrition)) +
    geom_bar() +
    geom_text(stat = "count", aes(label = after_stat(count)), vjust = -0.5) +
    scale_fill_manual(values = c("No" = "#B3CDE0", "Yes" = "#005B96")) +
    labs(title = "Employee Attrition Distribution",
         x = "Attrition", y = "Count") +
    theme_minimal() +
    theme(legend.position = "none")

# Age distribution
ggplot(data_clean, aes(x = age)) +
    geom_histogram(binwidth = 2, fill = "#B3CDE0", color = "white") +
    geom_vline(aes(xintercept = mean(age)), color = "red", linetype = "dashed") +
    labs(title = "Age Distribution of Employees",
         subtitle = paste("Mean Age:", round(mean(data_clean$age), 1)),
         x = "Age", y = "Count") +
    theme_minimal()

# Monthly income distribution 
ggplot(data_clean, aes(x = monthly_income)) +
    geom_histogram(binwidth = 500, fill = "#B3CDE0", color = "white") +
    geom_vline(aes(xintercept = median(monthly_income)), color = "red", linetype = "dashed") +
    scale_x_continuous(labels = comma) +
    labs(title = "Monthly Income Distribution",
         subtitle = paste("Median Income:", comma(median(data_clean$monthly_income))),
         x = "Monthly Income", y = "Count") +
    theme_minimal()

# Years at company 
ggplot(data_clean, aes(x = years_at_company)) +
    geom_histogram(binwidth = 1, fill = "#B3CDE0", color = "white") +
    labs(title = "Distribution of Years at Company",
         x = "Years at Company", y = "Count") +
    theme_minimal()

# Categorical variables - Department, Job Role, Job Satisfaction, Business Travel, work life balance 
p1 <- ggplot(data_clean, aes(x = fct_infreq(department))) +
    geom_bar(fill="#5494DA") +
    labs(title = "Employees by Department", x = NULL, y = "Count") +
    theme_minimal() +
    theme(legend.position = "none")

p2 <- ggplot(data_clean, aes(x = fct_infreq(job_role))) +
    geom_bar(fill="#5494DA") +
    coord_flip() +
    labs(title = "Employees by Job Role", x = NULL, y = "Count") +
    theme_minimal() +
    theme(legend.position = "none")

p3 <- ggplot(data_clean, aes(x = job_satisfaction)) +
    geom_bar(fill="#5494DA") +
    labs(title = "Job Satisfaction Levels", x = NULL, y = "Count") +
    theme_minimal() +
    theme(legend.position = "none")

p4 <- ggplot(data_clean, aes(x = business_travel)) +
    geom_bar(fill="#5494DA") +
    labs(title = "Business Travel Frequency", x = NULL, y = "Count") +
    theme_minimal() +
    theme(legend.position = "none")

p5 <- ggplot(data_clean, aes(x = work_life_balance)) +
    geom_bar(fill="#5494DA") +
    labs(title = "Work-Life Balance Ratings", x = NULL, y = "Count") +
    theme_minimal() +
    theme(legend.position = "none")

# 3x2 grid
(p1 | p2 | p3) /
    (p4 | p5 | plot_spacer())


# Attrition by Department ──────────
data_clean %>%
    count(department, attrition) %>%
    group_by(department) %>%
    mutate(pct = round(n / sum(n) * 100, 1)) %>%
    ggplot(aes(x = department, y = pct, fill = attrition)) +
    geom_col(position = "dodge") +
    geom_text(aes(label = paste0(pct, "%")), 
              position = position_dodge(0.9), vjust = -0.4, size = 3) +
    scale_fill_manual(values = c("No" = "#B3CDE0", "Yes" = "#005B96")) +
    labs(title = "Attrition Rate by Department",
         x = "Department", y = "Percentage (%)") +
    theme_minimal()

# Attrition by Overtime ──────────
data_clean %>%
    count(over_time, attrition) %>%
    group_by(over_time) %>%
    mutate(pct = round(n / sum(n) * 100, 1)) %>%
    ggplot(aes(x = over_time, y = pct, fill = attrition)) +
    geom_col(position = "dodge") +
    geom_text(aes(label = paste0(pct, "%")),
              position = position_dodge(0.9), vjust = -0.4, size = 3) +
    scale_fill_manual(values = c("No" = "#B3CDE0", "Yes" = "#005B96")) +
    labs(title = "Attrition Rate by Overtime",
         x = "Overtime", y = "Percentage (%)") +
    theme_minimal()

# Monthly Income vs Attrition ──────────
ggplot(data_clean, aes(x = attrition, y = monthly_income, fill = attrition)) +
    geom_boxplot(alpha = 0.7) +
    scale_fill_manual(values = c("No" = "#B3CDE0", "Yes" = "#005B96")) +
    scale_y_continuous(labels = comma) +
    labs(title = "Monthly Income by Attrition",
         x = "Attrition", y = "Monthly Income") +
    theme_minimal() +
    theme(legend.position = "none")

# Age vs Attrition ──────────
ggplot(data_clean, aes(x = attrition, y = age, fill = attrition)) +
    geom_violin(alpha = 0.7) +
    geom_boxplot(width = 0.1, fill = "white") +
    scale_fill_manual(values = c("No" = "#B3CDE0", "Yes" = "#005B96")) +
    labs(title = "Age Distribution by Attrition",
         x = "Attrition", y = "Age") +
    theme_minimal() +
    theme(legend.position = "none")

# Job Satisfaction vs Attrition ──────────
data_clean %>%
    count(job_satisfaction, attrition) %>%
    group_by(job_satisfaction) %>%
    mutate(pct = round(n / sum(n) * 100, 1)) %>%
    ggplot(aes(x = job_satisfaction, y = pct, fill = attrition)) +
    geom_col(position = "dodge") +
    scale_fill_manual(values = c("No" = "#B3CDE0", "Yes" = "#005B96")) +
    labs(title = "Attrition by Job Satisfaction Level",
         x = "Job Satisfaction", y = "Percentage (%)") +
    theme_minimal()

# Job Level vs Attrition ──────────
data_clean %>%
    count(job_level, attrition) %>%
    group_by(job_level) %>%
    mutate(pct = round(n / sum(n) * 100, 1)) %>%
    ggplot(aes(x = factor(job_level), y = pct, fill = attrition)) +
    geom_col(position = "dodge") +
    scale_fill_manual(values = c("No" = "#B3CDE0", "Yes" = "#005B96")) +
    labs(title = "Attrition by Job Level",
         x = "Job Level", y = "Percentage (%)") +
    theme_minimal()

# Attrition Heatmap: Job Role × Overtime ──────────
data_clean %>%
    group_by(job_role, over_time) %>%
    summarise(attrition_rate = mean(attrition == "Yes") * 100, .groups = "drop") %>%
    ggplot(aes(x = over_time, y = job_role, fill = attrition_rate)) +
    geom_tile(color = "white") +
    scale_fill_gradient(low = "#DFEBF7", high = "#005B96") +
    labs(title = "Attrition Rate Heatmap: Job Role × Overtime",
         fill = "Attrition %") +
    theme_minimal()

# Salary Hike vs Attrition ──────────
ggplot(data_clean, aes(x = attrition, y = percent_salary_hike, fill = attrition)) +
    geom_boxplot(alpha = 0.7) +
    scale_fill_manual(values = c("No" = "#B3CDE0", "Yes" = "#005B96")) +
    labs(title = "Salary Hike % by Attrition",
         x = "Attrition", y = "Salary Hike (%)") +
    theme_minimal() +
    theme(legend.position = "none")

# Overtime x Work-Life Balance interaction ──────────
data_clean %>%
    count(over_time, work_life_balance, attrition) %>%
    group_by(over_time, work_life_balance) %>%
    mutate(pct = round(n / sum(n) * 100, 1)) %>%
    filter(attrition == "Yes") %>%
    ggplot(aes(x = work_life_balance, y = pct, fill = over_time)) +
    geom_col(position = "dodge") +
    scale_fill_manual(values = c("No" = "gray", "Yes" = "#5494DA")) +
    labs(title = "Attrition Rate: Overtime × Work-Life Balance",
         x = "Work-Life Balance", y = "Attrition %",
         fill = "Overtime") +
    theme_minimal()


# Outlier detection and Correlation Analysis ===================================

# Boxplots for key numeric variables 
data_clean %>%
    select(age, monthly_income, daily_rate, hourly_rate, monthly_rate,
           percent_salary_hike, total_working_years, years_at_company,
           years_since_last_promotion, num_companies_worked) %>%
    pivot_longer(everything(), names_to = "variable", values_to = "value") %>%
    ggplot(aes(x = variable, y = value)) +
    geom_boxplot(fill = "#B3CDE0", color = "#005B96", outlier.color = "red",
                 outlier.alpha = 0.5) +
    facet_wrap(~ variable, scales = "free", ncol = 5) +
    labs(title = "Outlier Detection: Key Numeric Variables",
         x = NULL, y = NULL) +
    theme_minimal() +
    theme(axis.text.x = element_blank())

# IQR-based outlier count per variable 
outlier_summary <- data_clean %>%
    select(where(is.numeric)) %>%
    pivot_longer(everything(), names_to = "variable", values_to = "value") %>%
    group_by(variable) %>%
    summarise(
        Q1      = quantile(value, 0.25),
        Q3      = quantile(value, 0.75),
        IQR     = Q3 - Q1,
        outliers = sum(value < Q1 - 1.5 * IQR | value > Q3 + 1.5 * IQR),
        pct     = round(outliers / n() * 100, 1),
        .groups = "drop"
    ) %>%
    arrange(desc(outliers))

print(outlier_summary)


# Correlation matrix for numeric variables 
cor_matrix <- data_clean %>%
    select(where(is.numeric)) %>%
    cor(use = "complete.obs")

ggcorrplot(cor_matrix,
           method    = "square",
           type      = "lower",
           lab       = TRUE,
           lab_size  = 2.5,
           tl.cex    = 8,
           colors    = c("#005B96", "white", "#ADC7D9"),
           title     = "Correlation Matrix: Numeric Variables",
           ggtheme   = theme_minimal())

# Correlation with attrition specifically 
attrition_cor <- data_clean %>%
    mutate(attrition_num = ifelse(attrition == "Yes", 1, 0)) %>%
    select(where(is.numeric), attrition_num) %>%
    cor(use = "complete.obs") %>%
    as.data.frame() %>%
    select(attrition_num) %>%
    rownames_to_column("variable") %>%
    filter(variable != "attrition_num") %>%
    arrange(desc(abs(attrition_num))) %>%
    rename(correlation = attrition_num)

print(attrition_cor)

# Plot top correlations with attrition
attrition_cor %>%
    slice_max(abs(correlation), n = 12) %>%
    ggplot(aes(x = reorder(variable, correlation), y = correlation,
               fill = correlation > 0)) +
    geom_col() +
    coord_flip() +
    scale_fill_manual(values = c("TRUE" = "#005B96", "FALSE" = "#B3CDE0"),
                      labels = c("Negative", "Positive")) +
    labs(title = "Top 12 Variables Correlated with Attrition",
         x = NULL, y = "Correlation Coefficient",
         fill = "Direction") +
    theme_minimal()

saveRDS(data_clean, "data_clean.rds")

## End of Script.R








