# Olist E-Commerce Analysis: Delivery Performance & Customer Satisfaction

End-to-end analysis with **SQL Server (T-SQL)** and **Power BI** on the public Olist dataset (about 100K orders, 9 tables, 1.55M rows in total).

![Dashboard](dashboard_charts.png)

## Business question
Where does Olist lose customer satisfaction, and what can it do about it?

## Key findings
- **Growth:** delivered orders grew about 8x between Jan 2017 (750) and Aug 2018 (6,351).
- **Late deliveries:** 6.77% of delivered orders arrive after the estimated date, but the rate is 21.4% in Alagoas (AL), 17.4% in Maranhao (MA) and 15.2% in Sergipe (SE). All three are in Brazil's northeast.
- **Impact on reviews:** late orders average a review score of 2.27, versus 4.29 for on-time orders.
- **Retention:** only 3.0% of customers (2,801 of 93,358) order a second time, so the first delivery experience matters a lot.
- **Revenue mix:** the top categories are health_beauty, watches_gifts and bed_bath_table. The top 10 sellers account for only about 13% of revenue, so there is no heavy dependence on a few sellers. The lowest-rated large category is office_furniture (3.51).

## Metric definitions
- **Revenue:** sum of item prices of delivered orders (freight excluded).
- **Late:** the delivery day is later than the estimated delivery day, among delivered orders that have a delivery date (calendar-day comparison).
- **Review score per order:** the average of the order's reviews (some orders have more than one).
- **Repeat customer:** a unique customer (`customer_unique_id`) with 2 or more delivered orders.

## How it was built
Raw CSV -> `staging` (raw text) -> `clean` (typed, cleaned views) -> `model` (star schema views) -> Power BI (Import mode)

| Script | Purpose |
|---|---|
| `01_create_database.sql` | Create the database |
| `02_create_staging_tables.sql` | Raw staging tables |
| `03_load_staging_data.sql` | BULK INSERT of the 9 CSV files, with row-count reconciliation |
| `04_profile_staging.sql` | Data profiling checks |
| `05_create_clean_views.sql` | Typed and cleaned views |
| `06_create_model_views.sql` | Star schema: 2 fact views and 4 dimension views |
| `07_answer_business_questions.sql` | SQL answers to the business questions |

![Data model](dashboard_modeling.png)

## Data quality findings
- Row counts of all 9 files were reconciled after loading.
- 99,224 review rows cover 98,673 orders, so some orders have several reviews (averaged per order).
- 775 orders have no items (mostly unavailable or canceled).
- 8 delivered orders have no delivery date, and 6 orders not marked as delivered have one.
- 610 products have no category (labelled "unknown").
- The geolocation table (1M rows) contains many exact duplicates and is not used in the model.

## Limitations
- The link between late delivery and low review scores is an association, not proof of cause.
- Olist's estimated delivery dates are padded (about 23.7 days promised on average versus 12.6 days actual), so "on time" does not mean "fast".
- Some states have few orders (for example RR with 41), so their rates are less reliable.

## How to reproduce
1. Download the dataset from Kaggle ("Brazilian E-Commerce Public Dataset by Olist") and put the CSV files in `C:\olist_data`.
2. Run scripts `01` to `07` in order in SQL Server Management Studio.
3. Open `olist_dashboard.pbix` in Power BI Desktop and point it to your server.

## Tools
SQL Server 2025 Developer, SSMS, T-SQL (BULK INSERT, views, joins, aggregation, CASE, TRY_CAST), Power BI Desktop.

Data source: Olist public dataset on Kaggle (CC BY-NC-SA 4.0).
