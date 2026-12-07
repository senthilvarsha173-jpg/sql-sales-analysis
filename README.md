# E-Commerce Sales Analysis using SQL

A beginner-to-intermediate SQL project that answers real business questions about an online store's sales, products and customers. It uses a relational database with four tables and 12 analysis queries, covering joins, aggregations, CTEs, subqueries and window functions.

## Business Questions Answered
- What are our total revenue, number of orders and average order value?
- Which products and categories earn the most?
- How does revenue change month over month, and what is the running total?
- Who are our best customers, and which customers never bought anything?
- How is revenue split across High / Medium / Low spend segments and across cities?

## Database Schema
| Table | Description |
|---|---|
| `customers` | customer_id, name, city, signup_date |
| `products` | product_id, name, category, price |
| `orders` | order_id, customer_id, order_date, status (Delivered / Cancelled / Returned) |
| `order_items` | order_item_id, order_id, product_id, quantity, unit_price |

A view, `v_order_revenue`, calculates revenue per order and counts **delivered orders only**.

## SQL Concepts Used
| Concept | Queries |
|---|---|
| Aggregations (SUM, AVG, COUNT) + GROUP BY / HAVING | Q1, Q3, Q4, Q8 |
| Multi-table JOINs | Q3, Q4, Q7, Q8, Q12 |
| LEFT JOIN (anti-join) | Q9 |
| CTEs (WITH) | Q5, Q6, Q7, Q10 |
| Subqueries | Q11 |
| Window functions: RANK, DENSE_RANK, NTILE, LAG, running SUM | Q2, Q5, Q6, Q7, Q10, Q12 |
| CASE WHEN, date functions, views | Q5, Q10 |

## How to Run
Requires SQLite (or any SQLite viewer such as DB Browser for SQLite).

```bash
sqlite3 sales.db < schema.sql     # create tables and view
sqlite3 sales.db < data.sql       # load sample data (25 customers, 16 products, 150 orders)
sqlite3 sales.db < queries.sql    # run all analysis queries
```

To regenerate the sample data: `python generate_data.py`

## Sample Insights (from the generated data)
- Delivered orders brought in about ₹8.25 lakh in total revenue, with an average order value of about ₹6,651.
- Electronics is the top category, with about 37% of revenue. Smart Watch is the top product.
- Revenue by month is uneven, with a dip in October and a recovery in November.
- 3 customers signed up but never placed a delivered order, which makes them candidates for a re-engagement campaign.

> The data is synthetic and generated for learning purposes, so the numbers are illustrative.

## Project Structure
```
sql-sales-analysis/
├── schema.sql          # tables, constraints, view
├── data.sql            # sample data
├── generate_data.py    # script that creates data.sql
├── queries.sql         # 12 analysis queries with comments
└── README.md
```

## Possible Extensions
- Add a `returns` table and calculate the return rate by category.
- Add indexes and compare query speed using `EXPLAIN QUERY PLAN`.
- Connect the results to Python (pandas) or Power BI for charts.

## Author
Varsha S | [GitHub](https://github.com/senthilvarsha173-jpg) | [LinkedIn](https://linkedin.com/in/varsha-senthil-3a3446364)
