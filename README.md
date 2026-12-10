# Contoso Retail: dbt Analytics Project
**Portfolio:** [https://m-portfolio-3b3t.onrender.com](https://YOUR-SITE.onrender.com) · **Live dashboard:** [Looker Studio report](https://datastudio.google.com/reporting/009feeb5-0e4c-41aa-a6ff-f7834075f83d)

Team project analyzing the Contoso Retail dataset with dbt, BigQuery, Python and Looker Studio. We tested business hypotheses on sales channels, promotions and customer spending, and built a model that predicts customer inactivity risk.

## Overview
- **Dataset:** [Cleaned Contoso Dataset](https://www.kaggle.com/datasets/bhanuthakurr/cleaned-contoso-dataset) on Kaggle (25 CSV tables, about 2.5 GB, CC0 license), a cleaned export of Microsoft's Contoso retail demo database with dimension and fact tables for customers, products, stores, promotions, online sales and store sales.
- **Team:** 4 contributors
- **My contribution:** dbt project setup, H3 customer spending analysis (dbt models and Looker Studio dashboard) and the customer inactivity prediction notebook (Python)

## Tools
dbt, SQL, BigQuery, Python (Jupyter, Google Colab), Looker Studio


## Hypotheses
| ID | Topic | Where to look |
|---|---|---|
| H1 | Online vs store sales | `models/h1/` |
| H2 | Promotion effects (difference-in-differences) | `models/marts/h2_*`, `h2_promotion_tests.ipynb` |
| H3 | Customer spending by occupation | `models/marts/h3_*` |
| H4 | Metric definitions and validation | `models/h4/`, `docs/` |
| ML | Customer inactivity risk prediction | `models/ml/`, `customer_purchase_prediction.ipynb` |

## Project structure
```
analyses/   ad-hoc analytical queries
docs/       metric definitions and validation notes
macros/     reusable dbt macros
models/
  staging/  cleaned source models
  marts/    analytical models (H2, H3)
  h1/       online vs store sales models
  h4/       metric models and tests
  ml/       ML-related models
seeds/      static reference data
snapshots/  slowly changing dimension snapshots
tests/      data quality tests
```

## Analysis: customer spending by occupation (H3)
- **Question:** Does customer spending differ across occupation groups?
- **Approach:** dbt models in `models/marts/` (`h3_customer_spending`, `h3_occupation_analysis`) built on the staging layer and visualized in a Looker Studio dashboard.
- **Findings:**
  - Across about 18.9K customers, median spend is 33.4K while the mean is 144K, so the distribution is strongly right-skewed. 385 customers spent over 500K.
  - Median spend differs by occupation: Management is highest (36.5K) and Manual is lowest (25.2K).
  - Clerical and Manual have the highest means (198K and 181K) but the lowest medians, so a small number of very high spenders drives their averages.
  - Occupation shows a modest difference in typical spending, but totals are dominated by a small group of high spenders.

## Machine learning: 30-day customer inactivity risk
- **Goal:** Predict which customers will make **no online purchase in the next 30 days**, so they can be targeted by a win-back campaign. About 30% of customers fall in this minority class.
- **Data:** `ml_customer_snapshots` (built with dbt in `models/ml/`): one row per customer and monthly cutoff date, 452,832 rows in total. Features use only data before the cutoff and the label uses the 30 days after it, so there is no data leakage.
- **Split:** Time-based. Train 2008-01 to 2009-06, validation 2009-07 to 2009-09, test 2009-10 to 2009-12. The decision threshold was chosen on validation and reported once on test.
- **Features:** Recency, order frequency (30/90/180 days), spend, average order value, promo share, return rate and engineered ratios such as `recency_ratio` (days since last order divided by the customer's usual order interval). Features that only measure the calendar (`tenure_days`, `orders_total`, `sales_total`) were removed because they drift over time.
- **Models compared:** Random baseline, single-rule baseline (`recency_ratio`), Logistic Regression and Random Forest.

| Model | Precision | Recall | F1 | ROC-AUC | PR-AUC |
|---|---|---|---|---|---|
| Random (class rate) | 0.304 | 1.000 | 0.467 | 0.500 | 0.304 |
| Rule: `recency_ratio` | 0.357 | 0.917 | 0.514 | 0.733 | 0.644 |
| **Logistic Regression** | **0.517** | 0.762 | **0.616** | **0.826** | **0.721** |
| Random Forest | 0.492 | 0.803 | 0.610 | 0.801 | 0.695 |

- **Result:** Logistic Regression performed best (PR-AUC 0.721 vs 0.644 for the single rule and 0.304 for random). Targeting the 20% riskiest customers finds inactive customers 2.4x more often than random selection (lift 2.36, vs 1.82 for the single rule).
- **Key driver:** `recency_ratio`, a customer's delay relative to their own ordering rhythm, was the most important predictor.
- **Outputs:** `ml_model_results.csv` (metrics) and `ml_lift_results.csv` (lift analysis). Notebook run on Google Colab with data read from BigQuery.
- **Limitations:** Contoso is synthetic (almost all customers have 50+ orders, unlike real e-commerce), and the inactivity rate drifted from about 21% in training to about 30% in testing, so the model would need regular retraining.

## How to run
1. Clone the repository
2. Install dbt and the BigQuery adapter (`pip install dbt-bigquery`)
3. Configure your `profiles.yml` with your BigQuery project
4. Load the Contoso CSV files into BigQuery
5. Run `dbt seed && dbt build`
6. Open the notebooks in Jupyter or Google Colab

## Credits
Dataset: [Cleaned Contoso Dataset](https://www.kaggle.com/datasets/bhanuthakurr/cleaned-contoso-dataset) by bhanuthakurr on Kaggle (CC0), derived from Microsoft's Contoso BI demo database.
