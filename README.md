# SQL Sales & Inventory Project

A small sample database for a fictional online electronics shop, with 10 SQL queries that answer common business questions. All data is fake and made up for demonstration.

**Skills shown:** filtering and sorting, joins (INNER and LEFT), aggregation (GROUP BY, HAVING), subqueries, CTEs, window functions (RANK, running totals), CASE expressions.

## Database structure

| Table | Purpose | Key columns |
|---|---|---|
| `customers` | Who buys | `customer_id`, `name`, `city`, `joined_date` |
| `products` | What is sold | `product_id`, `name`, `category`, `unit_price`, `stock_qty` |
| `orders` | One row per order | `order_id`, `customer_id`, `order_date`, `status` |
| `order_items` | Products inside each order | `order_item_id`, `order_id`, `product_id`, `quantity` |

**Relationships:**
- `orders.customer_id` links to `customers.customer_id`
- `order_items.order_id` links to `orders.order_id`
- `order_items.product_id` links to `products.product_id`

Order status is one of `Completed`, `Cancelled` or `Pending`. Revenue queries count completed orders only.

## Queries

| # | Business question | Technique |
|---|---|---|
| 1 | Which products cost more than RM100, priciest first? | `WHERE`, `ORDER BY` |
| 2 | Which completed orders were placed, and by whom? | `INNER JOIN` |
| 3 | What is the line total for each item in each order? | Multi-table join, calculated column |
| 4 | How much revenue does each product category bring in? | `GROUP BY`, `SUM` |
| 5 | Which customers spent more than RM500 in total? | `GROUP BY`, `HAVING` |
| 6 | Which customers have never placed an order? | `LEFT JOIN`, `IS NULL` |
| 7 | Which products are priced above the average? | Subquery |
| 8 | How do customers rank by total spend? | CTE, `RANK() OVER` |
| 9 | What is the running total of revenue over time? | CTE, `SUM() OVER` |
| 10 | Which products are out of stock or running low? | `CASE` |

## How to run

1. Open any SQL client for MySQL 8+, PostgreSQL, or SQLite (for example DB Browser for SQLite, DBeaver, or MySQL Workbench).
2. Open `project1_sales_inventory.sql` and run the schema and sample data sections first.
3. Run the queries one at a time to see each result.

The script uses standard SQL. Dates are stored as text in `YYYY-MM-DD` format so it runs everywhere; in MySQL or PostgreSQL you can change those columns to the `DATE` type.

## Sample results

```
Total Revenue Per Product.


<img width="198" height="120" alt="image" src="https://github.com/user-attachments/assets/6f0660d5-02f4-4102-b794-a68ff8aaafc5" />.


Customer Ranking By Total Spend


<img width="307" height="145" alt="image" src="https://github.com/user-attachments/assets/37eb2e52-d318-45b6-8fcf-8afe02d58245" />.

```

## Testing

All 10 queries were run and checked in SQLite. If you use MySQL or PostgreSQL and find a syntax difference, please open an issue.

## Author

Nur Munawwarah | Computer Engineering graduate with database engineering internship experience | nmunawwarah3@gmail.com
