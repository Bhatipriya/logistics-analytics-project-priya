Logistics Analytics Project

1.Introduction
This project demonstrates how I analyzed logistics data using SQL, Python, and Power BI to uncover insights about delivery speed, revenue, and driver utilization.
The goal: showcase end‑to‑end analytics skills — from raw data to actionable dashboards.

2.Database Schema
The project starts with a MySQL database containing three core tables:
a.orders_clean → order_id, order_date, delivery_date, cost, weight, region, driver_id
b.drivers → driver_id, driver_name, experience_level
c.routes → route_id, region, distance_km

3.Relationships:
a.Orders link to Drivers via driver_id.
b.Orders link to Routes via route_id.

4.SQL Analysis
a.I began with SQL queries to explore the data:
-- Total revenue by region
SELECT region, SUM(cost) AS total_revenue
FROM orders_clean
GROUP BY region;
 b.Intermediate queries:
 -- Average delivery days per driver
SELECT driver_id, AVG(DATEDIFF(delivery_date, order_date)) AS avg_days
FROM orders_clean
GROUP BY driver_id;
c.Advanced queries with window functions:
-- Rank drivers by total orders
SELECT driver_id, COUNT(order_id) AS total_orders,
       RANK() OVER (ORDER BY COUNT(order_id) DESC) AS driver_rank
FROM orders_clean
GROUP BY driver_id;


5.Python Analytics
a.Using pandas, numpy, matplotlib, seaborn, I cleaned and analyzed the data:
import pandas as pd

orders = pd.read_csv("data/orders.csv")
orders['DeliveryDays'] = (pd.to_datetime(orders['delivery_date']) -
                          pd.to_datetime(orders['order_date'])).dt.days

print("Average Delivery Days:", orders['DeliveryDays'].mean())
b.Visualization example:
import matplotlib.pyplot as plt

orders['DeliveryDays'].hist(bins=20)
plt.title("Distribution of Delivery Days")
plt.xlabel("Days")
plt.ylabel("Frequency")
plt.show()

6.Power BI Dashboard
-- Average delivery days
AverageDeliveryDays = AVERAGE(orders_clean[DeliveryDays])

-- On-time delivery %
OnTimeDeliveryPct = DIVIDE(
    COUNTROWS(FILTER(orders_clean, orders_clean[DeliveryDays] <= 3)),
    COUNTROWS(orders_clean),
    0
)

Dashboard layout:

Top row (KPIs): Avg Delivery Days, On‑Time %, Total Revenue, P90 Days
Middle row (Trends): Revenue trend, Delivery speed trend
Bottom row (Utilization): Driver utilization, Revenue by region

7.Insights
North region has highest revenue but slower deliveries.
Driver workload is uneven.
Delivery speed is improving, but outliers remain high.
Recommendation: Balance driver assignments and optimize routes to reduce delays.

8.Project Files
sql/ → schema + queries (basic, intermediate, advanced)
python/ → cleaning, analysis, visualization scripts
powerbi/ → dashboard file + screenshots
data/ → sample datasets

9.How to Run
Import schema.sql into MySQL.
Run queries from queries_basic.sql → queries_advanced.sql.
Use Python scripts for cleaning and analysis.
Open dashboard.pbix in Power BI to explore visuals.

Conclusion--
This project demonstrates my ability to:
Design and query relational databases (SQL).
Perform data cleaning and analysis (Python).
Build interactive dashboards (Power BI).
Tell a clear story with data for business decision‑making.


