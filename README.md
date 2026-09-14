# Turtle Games — Predicting Customer Loyalty

Can loyalty point accumulation be predicted from customer attributes, and can review text be turned into marketing intelligence? Regression, clustering, and sentiment analysis across Python and R.

## Problem

Turtle Games, a global retailer of books, board games, video games, and toys, could report on sales but could not anticipate them. A 5 Whys analysis traced underperforming sales to a root cause: no analytical framework linking measurable customer attributes to loyalty outcomes, and no structured use of the review data the business was already collecting.

That produced three lines of work:

1. Regression modelling to predict loyalty point accumulation
2. K-means clustering to identify behavioural segments
3. Sentiment analysis of product reviews

## Approach

Split deliberately across two languages by strength. **Python** for cleaning, EDA, clustering, and NLP: pandas for manipulation, matplotlib and seaborn for visualisation, simple linear regression and a decision tree regressor to test for non-linear structure, k-means for segmentation, and sentiment scoring for polarity and subjectivity. **R** for statistical inference: multiple regression via `lm()`, model fit assessed on adjusted R² and residual diagnostics, `ggplot2` for distributions.

## Modelling and what the diagnostics showed

Simple linear regression on loyalty points against spending score produced heteroscedastic, non-normal residuals: a funnel in the residual plot and clear curvature in the Q-Q plot. Income showed the same pattern. Shapiro-Wilk confirmed non-normality.

A log transformation was applied. It improved the spending score model and made the income model worse. The residuals after transformation still show an S-curve, which is not a fixable modelling problem — spending score is bounded and discrete, so normally distributed residuals may not be attainable from it within a simple linear framework at all. **The diagnostics were the finding: they said the single-predictor approach was the constraint, not the fit.**

Moving to multiple regression, the chosen model (income + spending score + age) reached an adjusted R² of 0.8397, with strong significance and VIF values near 1 confirming no multicollinearity. Log-transforming this model *reduced* explanatory power to 0.7986, so the untransformed version was kept. RMSE of ±513 loyalty points sits within a genuine observed range of 25–6,847 and reflects real distributional spread rather than a broken model.

266 high-tier outliers were identified by boxplot and **retained**. These are VIP customers; excluding them would have produced a tidier model that could not predict the segment the business most wants to predict.

## Findings

**The model has a hard floor.** It predicts negative loyalty points for the lowest-value customers, which is impossible. This is an extrapolation failure at the bottom of the range and it means the model is trustworthy for middle and upper tiers only. Age showed no correlation with loyalty at all.

**Five behavioural segments** emerged from k-means, from casual low-income shoppers to high-income VIP advocates. The largest cluster is average income with average spending score.

**74% positive sentiment** across reviews, with the majority balanced and subjective — enough to treat review data as a reliable satisfaction signal. Negative sentiment attaches specifically to game difficulty, which makes it a product design input rather than only a marketing one.

## Recommendations

Concentrate retention spend on the high income / high spending score segment, which produces the most predictable loyalty return. Use the VIP outlier group's own review content for advocacy and product development.

The clearest gap the model exposes: high-income customers sitting in the low-loyalty tier. They can afford to engage and are not doing so. A targeted activation campaign based around giving bonus points on first purchase, category incentives etc., addresses a segment that aggregate reporting would never have isolated.

Segment marketing by sentiment rather than demographics alone: advocates into reward and user-generated content campaigns, neutral customers into targeted incentives, negative-sentiment customers flagged early for churn intervention and steered toward less complex products.

## Limitations

Linear regression assumes a linear relationship that customer behaviour does not obey at the extremes. The negative-prediction problem at the low end is the clearest symptom. A non-linear model (gradient boosting, or the decision tree approach extended properly) is the obvious next step for the under-engaged segment specifically.

## Files

| File | Contents |
|---|---|
| `Turtle_Games_Notebook.ipynb` | Python — cleaning, EDA, clustering, sentiment analysis |
| `Turtle_Games_Notebook.R` | R — multiple regression and diagnostics |
| `Turtle_Games_Assignment_Report.pdf` | Written report with figures |

## Stack

Python (pandas, matplotlib, seaborn, scikit-learn) · R (`lm()`, ggplot2)

---

*Completed as part of the LSE Data Analytics Career Accelerator, 2026. Final grade: 86%.*
