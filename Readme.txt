# Supply Chain & Operations Analysis

An end-to-end analysis of delivery performance and profitability on 180K+ order lines, using Python, SQL Server and Power BI.

**Headline finding:** 57.3% of shipped orders arrive late, and lateness is driven by the promised delivery window of each shipping mode, not by market or time. Separately, 18.7% of line items lose money at a nearly constant rate, while dollar losses concentrate in a handful of high-volume, high-price products.

---

## Business Questions

1. How often are orders delivered late, and what drives it (shipping mode, market, time)?
2. Do late orders earn less profit?
3. How common are loss-making items, and where do the losses concentrate?

## Dataset

[DataCo Smart Supply Chain for Big Data Analysis](https://www.kaggle.com/datasets/shashwatwork/dataco-smart-supply-chain-for-big-data-analysis) (Kaggle).

| | |
|---|---|
| Order lines | 180,519 |
| Orders | 65,752 |
| Customers | 20,652 |
| Period | Jan 2015 – Jan 2018 |
| Shipped orders (after excluding canceled shipments) | 62,897 |
| Shipped line items | 172,765 |

## Tools & Workflow

| Stage | Tool | What was done |
|---|---|---|
| Cleaning | Python (pandas) | Removed sensitive and empty columns, fixed date types, engineered delay features, validated the data |
| Storage & analysis | SQL Server | Loaded the cleaned data, built an order-level view, ran the delivery and profitability analysis (CTEs, window functions, conditional aggregation) |
| Modeling & reporting | Power BI (Power Query, DAX) | Built a star schema, DAX measures and a 3-page dashboard |

Headline KPIs were cross-checked across Python, SQL Server and Power BI.

## Key Definitions

- **Late order:** delivery status is "Late delivery".
- **Shipped order / line:** excludes shipments with status "Shipping canceled".
- **Grain:** delivery metrics are calculated per **order**; profit and loss metrics per **line item**.
- **Loss-making item:** a line item with negative profit.

## Data Preparation

- Removed personal and unusable columns: customer email, first name, last name, password, street, zip codes, product description and product image.
- Converted order and shipping dates to datetime.
- Engineered delay and flag features (delay days, late flag, canceled-shipment flag).
- Found duplicate columns under different names: the customer, category and product ID columns repeated across the dataset, `sales_per_customer` equals `order_item_total`, and `benefit_per_order` equals `order_profit_per_order`.
- Verified that delivery status, shipping mode, market, region, order date, customer and delivery days are constant within each order, so order-level aggregation is safe.
- Verified the financial columns: `sales` is the amount before discount, and `order_item_total` is the amount after discount. The identity holds across all rows within floating-point rounding.
- The 7,754 canceled-shipment lines match exactly the CANCELED (3,692) and SUSPECTED_FRAUD (4,062) order statuses, so they were excluded from delivery and profit analysis.

## Data Model (Power BI)

Star schema with one fact table and three dimensions:

- `Fact_OrderItems` (one row per order line)
- `Dim_Customers`, `Dim_Products`, `Dim_Date`

All relationships are one-to-many with single-direction filtering.

## Dashboard

| Page | Purpose |
|---|---|
| Executive Summary | Headline KPIs, monthly late-rate trend, late rate by shipping mode |
| Delivery Performance | Scheduled vs actual days, distribution of actual days, late rate by shipping mode and market, "what-if" scenario |
| Profitability & Losses | Loss concentration by product, loss rate by discount band, profit of late vs on-time orders |

*Screenshots:*

`![Executive Summary](images/executive_summary.png)`
`![Delivery Performance](images/delivery_performance.png)`
`![Profitability & Losses](images/profitability_losses.png)`

---

## Key Insights

### 1. Delivery performance

**57.31% of shipped orders were late** (36,048 of 62,897).

| Shipping mode | Shipped orders | Late orders | Late rate |
|---|---|---|---|
| First Class | 9,602 | 9,602 | 100% |
| Second Class | 12,256 | 9,803 | 79.99% |
| Same Day | 3,407 | 1,648 | 48.37% |
| Standard Class | 37,632 | 14,995 | 39.85% |

- First Class and Second Class make up about 35% of shipped orders but about 54% of all late orders.
- **The driver is the gap between the promised and the actual delivery window.** First Class promises 1 day and every order takes 2. Second Class promises 2 days while actual time is spread evenly from 2 to 6 days. Standard Class promises 4 days, with actual time from 2 to 6 days.
- **What-if:** if Second Class promised 4 days instead of 2, late orders would fall from 9,803 (79.99%) to 4,908 (40.05%). This is a calculation on historical data, not an experiment.

**Market does not explain lateness.** Within each shipping mode, late rates are nearly identical across the five markets: about 1 percentage point apart for Second Class and Standard Class, and 100% everywhere for First Class. Same Day varies more (45.6% to 50.8%), but its per-market samples are small.

**Time does not explain it either.** The monthly late rate stays between 55.0% and 59.9% over 37 months, with no trend and no clear seasonality. Order volume rose about 20% from October 2017 with no change in the late rate.

### 2. Delivery and profit

Late orders earn less than on-time orders **within the same shipping mode**:

| Shipping mode | Avg profit per order (on-time) | Avg profit per order (late) | Margin (on-time) | Margin (late) |
|---|---|---|---|---|
| Same Day | $62.48 | $51.14 | 12.50% | 10.71% |
| Second Class | $64.54 | $57.59 | 12.74% | 11.48% |
| Standard Class | $61.76 | $58.33 | 12.22% | 11.64% |

- First Class has no on-time orders, so it cannot be compared.
- Discount rate is almost identical for late and on-time orders (about 10.1% to 10.2% of sales), and average order revenue is similar ($501.62 vs $505.13), so neither explains the gap.
- A rough upper-bound estimate of the profit gap is about $138K, around 3.6% of total profit. This is a correlation, not proof that delay causes lower profit.

### 3. Profitability and losses

- Net profit on shipped line items: **$3.81M** ($7.51M in gains minus $3.71M in losses).
- **32,295 of 172,765 line items (18.69%) are loss-making**, and total losses equal about 49% of total gains.
- **Loss frequency is uniform.** The share of loss-making items is about 18% to 19% across all large product categories, across every discount band (including 18.57% with no discount at all), and across customer segment, market, payment type, quantity and shipping mode (all between 18.2% and 18.9%).
- **Loss dollars are concentrated.** 10 products out of about 118 account for **90.35%** of total losses and 86.9% of line items. The largest, the Field & Stream Sportsman 16 Gun Fire Safe, alone accounts for 18.69% (about $693K).
- Concentration comes from sales volume and price, not from a higher loss frequency. Higher-priced products (gun safe, bike, laptop) hold a larger share of losses than of line items, because each loss-making item costs more.
- Discounts reduce profit per item (from $26.41 with no discount to about $19.65 at 16% and above) but do not change how often an item loses money.

---

## Recommendations (hypotheses to test, not proven causes)

1. Review the promised delivery windows for First Class and Second Class, since lateness follows the promise rather than market or period.
2. Investigate pricing and cost for the top loss-making, high-priced products, since they carry most of the dollar losses.
3. Add cost data to the model. The dataset has no cost column, so the reason items lose money cannot be determined from it.

## Data Quality Notes & Limitations

- Actual shipping days are almost uniformly distributed (2 to 6 days), which suggests the dataset may be simulated. Findings describe patterns in this dataset, not a real company.
- From October 2017, order volume jumped about 20% and about 99% of customers in that period had not ordered before. The cause is unknown, so customer-level analysis (repeat purchase, retention) was avoided.
- Loss rates are flat across every dimension tested, so the data cannot explain why an individual item loses money.
- Profit and delivery comparisons are correlations, not causal claims.

## Repository Structure

```
├── notebooks/        # Python cleaning notebook
├── sql/              # SQL scripts (import, order-level view, analysis queries)
├── powerbi/          # .pbix report
├── images/           # Dashboard screenshots
└── README.md
```

## How to Reproduce

1. Download the dataset from Kaggle and place it in the project folder.
2. Run the Python notebook to clean the data and export the cleaned CSV.
3. Create a SQL Server database, create the table, and load the CSV (BULK INSERT).
4. Run the SQL scripts to create the order-level view and the analysis queries.
5. Open the Power BI report and point the data source to your SQL Server instance or the cleaned CSV.

## Author

**Karim Hesham**: [LinkedIn](https://linkedin.com/in/karim-hesham-847963300) · [GitHub](https://github.com/karimhesham11)