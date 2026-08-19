## LSE Data Analytics Online Career Accelerator 
# DA301:  Advanced Analytics for Organisational Impact

###############################################################################

# Assignment 5 

###############################################################################

# Import necessary packages. 

library(readr)
library(tidyverse)
library(DataExplorer)
library(dplyr)
library(tidyr)
library(skimr)
library(ggplot2)
library(corrplot)
library(car)

# Load data set. 
reviews <- read.csv("reviews.csv", header = TRUE)

# Explore the data. 
head(reviews)
summary(reviews)
dim(reviews)
# 2000 rows and 9 columns.

# View data frame. 
View(reviews)
glimpse(reviews)
as_tibble(reviews)

# Check for null values. 
reviews[is.na(reviews)]

# No null values. 

# Create data profiling report.
DataExplorer::create_report(reviews)

"Correlation analysis indicates possible positive correlation between 
loyalty points and spending score, and loyalty points and income."

# Keep only necessary columns. 
reviews_fin <- select(reviews, age, income, spending_score, loyalty_points)

# View data frame. 
head(reviews_fin)

###############################################################################

# Compute descriptive statistics of loyalty points.

# Range = Max - Min.
max(reviews_fin$loyalty_points)- min(reviews_fin$loyalty_points) 

# Calculate Q1 and Q3.
quantile(reviews_fin$loyalty_points, 0.25)  
quantile(reviews_fin$loyalty_points, 0.75)

# Use summary function. 
summary(reviews_fin$loyalty_points) 
"Min value 25, max value 6847, mean 1578."

# Determine variance. 
var(reviews_fin$loyalty_points) 

# Determine standard deviation. 
sd(reviews_fin$loyalty_points) 
# Standard deviation of 1283.24 from the mean.

# Visualise distribution using boxplot. 
boxplot(reviews_fin$loyalty_points) 
# Boxplot shows outliers as seen previously.

# Visualise distribution using histogram. 
hist(reviews_fin$loyalty_points) 

###############################################################################

# Visualising data. 

# Explore variables by plotting histograms. 
ggplot(reviews_fin, aes(x=age)) + 
  geom_histogram()
"Right skewed distribution with peak around 30-40. Suggests most customers are 
younger and middle aged, less customers over age of 50."

ggplot(reviews_fin, aes(x=income)) + 
  geom_histogram()
"Right skewed distribution suggests most customers have an annual income of 
70k or less."

ggplot(reviews_fin, aes(x=spending_score)) + 
  geom_histogram()
"Distributions seems spread across the whole range, suggesting customers are
evenly spread between low spenders, average and high spenders."

ggplot(reviews_fin, aes(x=loyalty_points)) + 
  geom_histogram()
"Right skewed distribution with long tail - suggests most customers have under 
2000 loyalty points, but there are a few with a much higher number of points."

###############################################################################

# Explore relationship between variables with scatterplots. 

ggplot(reviews_fin, aes(x=income, y=loyalty_points))+
  geom_point(alpha=0.5) +
  geom_smooth(method = lm) +
  labs(title = "Customer Income vs. Loyalty Points",
       x = "Income",
       y = "Loyalty Points") +
  theme_classic()
"Positive correlation between customer income and loyalty points."

ggplot(reviews_fin, aes(x=spending_score, y=loyalty_points))+
  geom_point(alpha=0.5) +
  geom_smooth(method = lm) +
  labs(title = "Spending Score vs. Loyalty Points",
       x = "Spending Score",
       y = "Loyalty Points") +
  theme_classic()
"Positive correlation between customer spending score and loyalty points."

ggplot(reviews_fin, aes(x=age, y=loyalty_points))+
  geom_point(alpha=0.5) +
  geom_smooth(method = lm) +
  labs(title = "Age vs. Loyalty Points",
       x = "Age",
       y = "Loyalty Points") +
  theme_classic()
"No correlation between customer age and loyalty points."

###############################################################################

# Boxplots. 

# Create new data frame with binned loyalty groups.
# This divides loyalty points into 4 equal segments.
loyalty <- reviews_fin %>%
  mutate(loyalty_group = cut(loyalty_points, 
                             breaks = 4, 
                             labels = c("Low", "Medium-Low", "Medium-High", "High")))

# View data frame. 
head(loyalty)

# Boxplot: Loyalty Groups vs. Spending Score.
ggplot(loyalty, aes(x = loyalty_group, y = spending_score, fill = loyalty_group)) +
  geom_boxplot() +
  labs(title = "Distribution of Spending Score by Loyalty Tier",
       x = "Loyalty Points (Binned)",
       y = "Spending Score") +
  theme_minimal() +
  scale_fill_brewer(palette = "Pastel1")
"Boxplots show strong positive relationship — higher loyalty tiers are 
associated with higher spending scores, high variability in low loyalty group - 
some customers are high spenders but some don't spend much."


# Boxplot: Loyalty Groups vs. Income.
ggplot(loyalty, aes(x = loyalty_group, y = income, fill = loyalty_group)) +
  geom_boxplot() +
  labs(title = "Distribution of Income by Loyalty Tier",
       x = "Loyalty Points (Binned)",
       y = "Income") +
  theme_minimal() +
  scale_fill_brewer(palette = "Pastel2")
"This box plot shows a clear positive relationship between loyalty points and 
income — higher earners tend to accumulate more loyalty points. High variability
and several high-income outliers (up to ~97k) in the low loyalty group, 
suggesting some wealthy customers still have low engagement"

###############################################################################
###############################################################################


## Assignment 6: Making recommendations to the business.

################################################################################

# Determine correlation between variables. 
# Create a dataframe with only numeric columns.
numeric_cols <- reviews %>% select_if(is.numeric)

cor(numeric_cols)

# Visualise correlation matrix. 

# Calculate correlations.
cor_matrix <- cor(numeric_cols, use = "complete.obs")

# Plot heatmap to show which variables are strongly correlated.
corrplot(cor_matrix, method = "color", type = "upper", 
         addCoef.col = "black", 
         tl.col = "black",     
         number.cex = 0.7)      

"The plot indicates that the strongest correlation is between loyalty points and
spending score, followed by loyalty points and income. A weak negative correlation
is observed betweem age and spending score. The remaining variables show 
very weak to no correlation."

# Create a new object and 
# specify the lm function and the variables.
modela = lm(loyalty_points~spending_score+income, data=numeric_cols)

# Print the summary statistics.
summary(modela)
"Adjusted R squared value of 0.8267: spending score and income—collectively 
explain over 82% of the variance in customer loyalty points. The extremely low  
p-value (< 2.2e-16) confirms that the model is statistically significant."

# Extract the residuals from the model.
modela_residuals <- residuals(modela)

# Perform the Shapiro-Wilk test.
shapiro_testa_result <- shapiro.test(modela_residuals)

# View the result.
print(shapiro_testa_result)
"p-value (2.391e-09) is effectively zero, suggesting model is unreliable."

# Apply the log transformation to the loyalty points.
modela_log <- lm(log(loyalty_points) ~ spending_score + income, data=numeric_cols)

# Check the new summary
summary(modela_log)
"Adjusted R squared value has decreased to 0.7986, p value has also decresed 
to < 2.2e-16."

# Re-test the residuals
residuals_log <- residuals(modela_log)
shapiro.test(residuals_log)
"p-value of 2.2e-16 suggests residuals are more non-normal than in original model."

################################################################################

# Adjust model by adding a variable.
modelb = lm(loyalty_points ~ spending_score + income + age, data=numeric_cols)

# Print the summary statistics.
summary(modelb)
"Adjusted R squared value of 0.8397 - this is a slight increase from the 
original model, spending score, customer age and income collectively 
explain almost 84% of the variance in customer loyalty points. The   
p-value remains extremely low (< 2.2e-16) suggesting model is 
statistically significant."

# Extract the residuals from the model.
modelb_residuals <- residuals(modelb)

# Perform the Shapiro-Wilk test.
shapiro_testb_result <- shapiro.test(modelb_residuals)

# View the result.
print(shapiro_testb_result)
"W statistic is close to 1 but p value is highly statistic and null hypothesis
must be rejected - perhaps explained by sensitivity of test to outliers."

# Apply the log transformation to the loyalty points.
modelb_log <- lm(log(loyalty_points) ~ spending_score + income + age, data=numeric_cols)

# Check the new summary
summary(modelb_log)
"Adjusted R squared value has decreased to 0.8162, p value remains the same."

# Re-test the residuals
residuals_logb <- residuals(modelb_log)
shapiro.test(residuals_logb)
"W statistic has significantly decreased - log transformation has decreased
the reliability of the model. Original model B remains most reliable."

################################################################################

# Create a visualisation to determine normality of data set - model a.
qqnorm(residuals(modela))
qqline(residuals(modela), col='red')
"The vast majority of points follow the red reference line closely and 
continuously, with no stepping, clustering, or structural breaks. Upper tail:
points drift above the line, meaning a small number of large positive residuals 
exceed what normality predicts."

# Create a visualisation to determine normality of data set - log transformed model a.
qqnorm(residuals(modela_log))
qqline(residuals(modela_log), col='red')
"Middle section is resonably close to line but both tails show strong departure
from line suggesting the model is systematically mispredicting certain 
subgroups of customers."

# Create a visualisation to determine normality of data set - model b.
qqnorm(residuals(modelb))
qqline(residuals(modelb), col='red')
"A slight improvement over Model A. The points track the red reference line with
consistency across nearly the entire range, giving strong visual 
confirmation that residuals are close to normally distributed."

# Create a visualisation to determine normality of data set - log transformed model b.
qqnorm(residuals(modelb_log))
qqline(residuals(modelb_log), col='red')
"Middle section is resonably close to line but both tails show strong departure
from line suggesting the model is systematically mispredicting certain 
subgroups of customers."

################################################################################

# Check for multicolinearity.
vif(modelb)
"VIF close to 1 sugests no correlation between variables. Spending score and age
share a VIF of ~1.05. This is negligibly small and raises no concern."

# Calculate RMSE.
# Get predictions from model b.
predictions <- predict(modelb, numeric_cols)

# Calculate the difference (errors).
errors <- numeric_cols$loyalty_points - predictions

# Calculate RMSE.
rmse <- sqrt(mean(errors^2))
print(paste("The RMSE is:", rmse))
"On average, Model B's predictions are off by approximately ±513 loyalty points.
This is a relatively large average error."

################################################################################

# Make predictions. 

# Create a dataframe with 3 different customer types.
test_customers <- data.frame(
  spending_score = c(90, 50, 10),   
  income = c(100, 50, 20),
  age = c(60, 40, 25)
)

# Predict loyalty points for these scenarios using modelb.
predicted_loyalty <- predict(modelb, newdata = test_customers)

# Bind the profiles with the predictions to display them side-by-side.
results_table <- cbind(test_customers, predicted_loyalty = predicted_loyalty)

# Print the table.
print(results_table)
"The low-value customer prediction of -904 loyalty points is impossible — 
loyalty points cannot be negative; the model extrapolates unrealistically at 
the lower end. High value prediction seems plausible and mid value prediction
will be most reliable."


# Evaluate prediction confidence.

# Confidence interval (uncertainty around the mean prediction)
predict(modelb, newdata = test_customers, interval = "confidence")
"These are very tight, which reflects the large sample size (n=2,000) giving 
the model high certainty about the average customer of each type. 
The mid-value customer has the tightest interval because their profile sits 
closest to the centre of the data where the model is most stable."

# Prediction interval (uncertainty around individual predictions)
predict(modelb, newdata = test_customers, interval = "prediction")
"These are far wider and represent realistic uncertainty for any specific customer.
All three intervals span roughly 2,000 points — consistent with the RMSE of 
513 and the wide distribution of loyalty points (25–6,847) identified earlier."

# Visualise the three customer profiles
ggplot(results_table, aes(x = factor(spending_score), 
                          y = predicted_loyalty)) +
  geom_col(fill = "steelblue") +
  labs(title = "Predicted Loyalty Points by Customer Profile",
       x = "Spending Score", y = "Predicted Loyalty Points") +
  theme_minimal()

###############################################################################
###############################################################################

