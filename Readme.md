# Supply Chain & Operations Analysis

**Python · SQL Server · Power BI**

An end-to-end analysis of delivery performance and profitability across **180,519 order lines** (2015–2018). This project investigates delivery delays, their relationship with shipping modes and promised delivery windows, and the concentration of financial losses across products.

**Headline findings:** 57.31% of shipped orders arrive late, with lateness primarily following the promised delivery window of each shipping mode rather than market or time. Separately, 18.69% of shipped line items are loss-making, while dollar losses are heavily concentrated in a small number of high-volume, high-priced products.

---

## Business Questions

1. How often are orders delivered late, and what drives delays across shipping modes, markets, and time?
2. Do late orders generate less profit than on-time orders?
3. How common are loss-making items, and where are financial losses concentrated?

## Dataset

[DataCo Smart Supply Chain for Big Data Analysis](https://www.kaggle.com/datasets/shashwatwork/dataco-smart-supply-chain-for-big-data-analysis) — Kaggle.

| Metric | Value |
|---|---:|
| Order lines | 180,519 |
| Orders | 65,752 |
| Customers | 20,652 |
| Period | Jan 2015 – Jan 2018 |
| Shipped orders (excluding canceled shipments) | 62,897 |
| Shipped line items | 172,765 |

## Key Findings

### 1. Delivery performance: 57.31% of shipped orders were late

- **36,048 out of 62,897 shipped orders** were delivered late.
- First Class and Second Class represent approximately 35% of shipped orders but account for approximately 54% of all late orders.

| Shipping Mode | Shipped Orders | Late Orders | Late Rate |
|---|---:|---:|---:|
| First Class | 9,602 | 9,602 | 100% |
| Second Class | 12,256 | 9,803 | 79.99% |
| Same Day | 3,407 | 1,648 | 48.37% |
| Standard Class | 37,632 | 14,995 | 39.85% |

**The promised delivery window is the main pattern behind lateness:**

- First Class promises delivery within 1 day, while every observed order takes 2 days.
- Second Class promises 2 days, while actual delivery time ranges from 2 to 6 days.
- Standard Class promises 4 days, while actual delivery time also ranges from 2 to 6 days.

**What-if scenario:** Increasing the Second Class promised delivery window from 2 to 4 days would reduce late orders from 9,803 (79.99%) to 4,908 (40.05%) based on historical delivery data. This is a historical simulation, not an experiment.

**Market and time are not meaningful explanations for the overall delay pattern:**

- Within each shipping mode, late rates are nearly identical across the five markets, with more variation in Same Day.
- Monthly late rates remain between 55.0% and 59.9% over 37 months, with no clear trend or seasonality.
- Order volume increased by approximately 20% from October 2017 without a corresponding increase in the late rate.

### 2. Delivery delays are associated with lower profitability

Late orders generate lower average profit than on-time orders within the same shipping mode.

| Shipping Mode | Avg. Profit per Order (On-Time) | Avg. Profit per Order (Late) | Margin (On-Time) | Margin (Late) |
|---|---:|---:|---:|---:|
| Same Day | $62.48 | $51.14 | 12.50% | 10.71% |
| Second Class | $64.54 | $57.59 | 12.74% | 11.48% |
| Standard Class | $61.76 | $58.33 | 12.22% | 11.64% |

- First Class has no on-time orders, so a comparison is not possible.
- Discount rates are nearly identical between late and on-time orders (approximately 10.1%–10.2% of sales).
- Average order revenue is also similar ($501.62 vs. $505.13).
- A rough upper-bound estimate of the profit gap is approximately **$138K**, equivalent to around 3.6% of total profit.

The results indicate an association between late delivery and lower profitability, not proof that delays directly cause profit reductions.

### 3. Profitability and losses: losses are concentrated in a small number of products

- Net profit across shipped line items is approximately **$3.81M**, consisting of $7.51M in gains and $3.71M in losses.
- **32,295 of 172,765 line items (18.69%)** are loss-making.
- Total losses represent approximately 49% of total gains.

**Loss frequency is remarkably consistent across business dimensions:**

- Loss-making item rates remain around 18%–19% across major product categories.
- The loss rate is 18.57% even when no discount is applied.
- Rates remain between 18.2% and 18.9% across customer segment, market, payment type, quantity, and shipping mode.

**Loss amounts tell a different story:**

- Just 10 products out of approximately 118 account for **90.35% of total losses** and 86.9% of line items.
- The Field & Stream Sportsman 16 Gun Fire Safe alone contributes approximately **$693K**, or 18.69% of total losses.
- Other high-impact products include bikes and laptops.

The concentration is driven primarily by sales volume and product price, rather than a higher frequency of loss-making items.

**Discounts reduce profit per item but do not materially change loss frequency:**

- Average profit declines from $26.41 with no discount to approximately $19.65 at discounts of 16% and above.
- However, the share of loss-making items remains relatively stable across discount bands.

## Recommendations

1. **Review promised delivery windows:** Reassess First Class and Second Class delivery commitments, since late delivery patterns closely follow the difference between promised and actual delivery times.
2. **Investigate high-impact loss-making products:** Prioritize pricing and cost reviews for the products responsible for the largest share of financial losses.
3. **Introduce cost data:** Integrate actual product cost information to identify the underlying reasons for negative item-level profitability.
4. **Monitor delivery and profitability together:** Track late delivery rates and average profit by shipping mode to identify operational and financial performance gaps.

These recommendations are hypotheses based on observed patterns and require further validation.

## Dashboard

The Power BI report contains three interactive pages designed to monitor delivery performance and profitability.

| Dashboard Page | Business Purpose |
|---|---|
| **Executive Summary** | Headline KPIs, monthly late-rate trends, and delivery performance by shipping mode |
| **Delivery Performance** | Scheduled vs. actual delivery days, delivery distributions, market and shipping-mode comparisons, and what-if analysis |
| **Profitability & Losses** | Product-level loss concentration, loss rates by discount band, and profit comparison between late and on-time orders |

### Executive Summary

![Executive Summary Dashboard](C:\Users\Seifm\Downloads\Supply chain and operations analysis project\Dashboard as images/1.png)

### Delivery Performance

![Delivery Performance Dashboard](images/delivery_performance.png)

### Profitability & Losses

![Profitability and Losses Dashboard](images/profitability_losses.png)

## Methods & Technical Implementation

**Python — Data Cleaning & Preparation**

- Used pandas for data cleaning and validation.
- Removed sensitive and unusable columns.
- Converted order and shipping dates into datetime format.
- Engineered delivery delay, late-order, and canceled-shipment features.
- Investigated duplicate columns and validated financial field consistency.
- Prepared the cleaned dataset for SQL Server analysis and Power BI reporting.

**SQL Server — Data Analysis**

- Created an order-level view to analyze delivery performance at the correct grain.
- Used CTEs, window functions, conditional aggregation, and grouping.
- Analyzed delivery performance by shipping mode, market, and time.
- Compared profitability between late and on-time orders.
- Investigated loss-making items and product-level loss concentration.
- Validated order-level consistency before aggregating delivery metrics.

**Power BI — Data Modeling & Visualization**

- Built a star schema consisting of one fact table and three dimensions.
- Created `Fact_OrderItems`, `Dim_Customers`, `Dim_Products`, and `Dim_Date`.
- Configured one-to-many relationships with single-direction filtering.
- Developed DAX measures and interactive visualizations.
- Built a three-page dashboard for executive reporting, delivery analysis, and profitability analysis.

Headline KPIs were cross-checked across Python, SQL Server, and Power BI.

## Data Quality & Validation

Several validation steps were performed to ensure reliable analysis:

- Removed personal information, including customer emails, names, passwords, addresses, and other unusable columns.
- Identified duplicate columns under different names, including customer, category, and product identifiers.
- Verified that `sales_per_customer` equals `order_item_total`, and `benefit_per_order` equals `order_profit_per_order`.
- Confirmed that delivery status, shipping mode, market, region, order date, customer, and delivery days remain consistent within each order.
- Validated that `sales` represents the amount before discount, while `order_item_total` represents the amount after discount.
- Confirmed that 7,754 canceled-shipment lines correspond exactly to CANCELED (3,692) and SUSPECTED_FRAUD (4,062) order statuses.

## Repository Structure

```text
├── notebooks/        # Python cleaning and preparation notebook
├── sql/              # SQL scripts for import, views, and analysis
├── powerbi/          # Power BI report (.pbix)
├── images/           # Dashboard screenshots
└── README.md
```

## How to Reproduce

1. Download the original dataset from Kaggle.
2. Place the dataset in the project directory.
3. Run the Python notebook to clean and prepare the data.
4. Create a SQL Server database and import the cleaned CSV using BULK INSERT.
5. Execute the SQL scripts to create the order-level view and perform the analysis.
6. Open the Power BI report and configure its data source to point to your local SQL Server instance or cleaned CSV.

## Limitations

- The dataset does not include actual product cost data, so the underlying reasons for individual losses cannot be fully investigated.
- Actual shipping days are almost uniformly distributed between 2 and 6 days, suggesting the dataset may be simulated. Findings describe patterns in this dataset, not necessarily a real company's operations.
- From October 2017, order volume increased by approximately 20%, and around 99% of customers during that period had not ordered previously. The reason is unknown, so repeat-purchase and retention analysis was avoided.
- Loss rates are nearly identical across the tested dimensions, limiting the ability to explain why individual items lose money.
- Delivery and profitability findings show correlations and associations, not proven causal relationships.
- The what-if delivery scenario is based on historical data and does not establish how customers or operations would respond to changed promises.

## Author

**Karim Hesham** · Junior Data Analyst

[LinkedIn](https://linkedin.com/in/karim-hesham-847963300) · [GitHub](https://github.com/1karimhesham1)
