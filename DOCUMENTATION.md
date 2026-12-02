# Retail Sales Analysis: Project Documentation

This document explains the project in detail: the data, how to set it up, and the logic behind every query.

---

## 1. Introduction

The project analyzes retail transaction data with SQL (PostgreSQL). It covers the full beginner-to-intermediate workflow: creating a database, cleaning the data, exploring it, and answering business questions.

**Goals**

- Build a clean, analysis-ready `retail_sales` table.
- Understand the data: size, customers, categories.
- Answer 10 business questions about sales, customers, categories and time patterns.

## 2. Tools and Environment

| Item | Details |
|---|---|
| Database | PostgreSQL |
| Client | pgAdmin or psql |
| Language | SQL |
| Version control | Git and GitHub |

> The script uses PostgreSQL-specific functions (`TO_CHAR`, `EXTRACT`, `LIMIT`). In MySQL or SQL Server, some of them need to be rewritten.

## 3. Data Dictionary

| Column | Type | Description | Notes |
|---|---|---|---|
| `transaction_id` | INT | Unique transaction ID | Primary key |
| `sale_date` | DATE | Date of sale | Used for date and month analysis |
| `sale_time` | TIME | Time of sale | Used for shift analysis |
| `customer_id` | INT | Customer ID | A customer can have many transactions |
| `gender` | VARCHAR(15) | Customer gender | |
| `age` | INT | Customer age | |
| `category` | VARCHAR(15) | Product category | e.g. Beauty, Clothing |
| `quantity` | INT | Units sold | |
| `price_per_unit` | FLOAT | Price per unit | |
| `cogs` | FLOAT | Cost of goods sold | |
| `total_sale` | FLOAT | Total sale amount | Revenue of the transaction |

## 4. Setup Instructions

1. **Create the database**
   ```sql
   CREATE DATABASE Retail_Sales_Analysis;
   ```
   Then connect to it (in pgAdmin, open a Query Tool on this database).
2. **Create the table** using the `CREATE TABLE` statement in `Retail_sales_analysis.sql`.
3. **Import the data**: in pgAdmin right-click `retail_sales`, choose **Import/Export Data**, select the CSV file, set the format to CSV and turn on **Header**.
4. **Verify the import**
   ```sql
   SELECT * FROM retail_sales LIMIT 10;
   SELECT COUNT(*) FROM retail_sales;
   ```

## 5. Data Cleaning

Rows with a NULL in any column are removed so that aggregates are not distorted.

1. Check for NULLs one column at a time, then with a combined `OR` condition (see the script).
2. Review the rows returned.
3. Run the `DELETE` with the same `WHERE` condition.

Tip: always run the `SELECT` first and only then the `DELETE`, so you know what will be removed.

## 6. Data Exploration

| Question | Query |
|---|---|
| How many sales are there? | `SELECT COUNT(*) FROM retail_sales;` |
| How many unique customers? | `SELECT COUNT(DISTINCT customer_id) FROM retail_sales;` |
| Which categories exist? | `SELECT DISTINCT category FROM retail_sales;` |

Note: `COUNT(customer_id)` counts rows, not customers. Use `COUNT(DISTINCT customer_id)` for unique customers.

## 7. Query-by-Query Explanation

### Q1. Retrieve all sales made on a specific date

```sql
SELECT *
FROM retail_sales
WHERE sale_date = '2022-11-05';
```

**How it works:** Returns every column for sales on 5 November 2022.

**Business use:** Use it to inspect all activity on a single day, for example for daily reporting or auditing.

**Concepts:** Filters rows with `WHERE` on `sale_date`.

### Q2. Clothing transactions with quantity of 4 or more in November 2022

```sql
SELECT *
FROM retail_sales
WHERE category = 'Clothing'
  AND TO_CHAR(sale_date, 'YYYY-MM') = '2022-11'
  AND quantity >= 4;
```

**How it works:** Keeps only rows in the `Clothing` category, sold in 2022-11, with `quantity` of at least 4. `TO_CHAR(sale_date, 'YYYY-MM')` converts the date to text so it can be matched to a month.

**Business use:** Shows bulk clothing purchases in a month. Category values are case-sensitive in PostgreSQL, so use `'Clothing'` exactly as it is stored.

**Concepts:** Combines three conditions with `AND`; `TO_CHAR` turns the date into a `YYYY-MM` string.

### Q3. Total sales and order count for each category

```sql
SELECT
    category,
    SUM(total_sale) AS net_sale,
    COUNT(*)        AS total_orders
FROM retail_sales
GROUP BY 1;
```

**How it works:** Groups rows by `category`, then adds up `total_sale` and counts the orders in each group. `GROUP BY 1` means group by the first selected column.

**Business use:** Shows which categories earn the most revenue and which get the most orders.

**Concepts:** `SUM` and `COUNT` with `GROUP BY`.

### Q4. Average age of customers who bought from the Beauty category

```sql
SELECT
    ROUND(AVG(age), 2) AS avg_age
FROM retail_sales
WHERE category = 'Beauty';
```

**How it works:** Filters to the `Beauty` category and calculates the mean `age`, rounded to 2 decimals.

**Business use:** Helps with targeting: it tells you the typical age of beauty customers.

**Concepts:** `AVG` with `ROUND` and a `WHERE` filter.

### Q5. Transactions where the total sale is greater than 1000

```sql
SELECT *
FROM retail_sales
WHERE total_sale > 1000;
```

**How it works:** Returns all transactions where `total_sale` is above 1000.

**Business use:** Identifies high-value orders.

**Concepts:** Simple numeric filter to find high-value orders.

### Q6. Number of transactions by each gender in each category

```sql
SELECT
    category,
    gender,
    COUNT(*) AS total_trans
FROM retail_sales
GROUP BY category, gender
ORDER BY 1;
```

**How it works:** Counts transactions for every (category, gender) pair.

**Business use:** Shows how purchasing differs between genders in each category.

**Concepts:** `GROUP BY` on two columns.

### Q7. Average sale for each month and the best-selling month in each year

```sql
SELECT
    year,
    month,
    avg_sale
FROM
(
    SELECT
        EXTRACT(YEAR FROM sale_date)  AS year,
        EXTRACT(MONTH FROM sale_date) AS month,
        AVG(total_sale)               AS avg_sale,
        RANK() OVER(
            PARTITION BY EXTRACT(YEAR FROM sale_date)
            ORDER BY AVG(total_sale) DESC
        ) AS rank
    FROM retail_sales
    GROUP BY 1, 2
) AS t1
WHERE rank = 1;
```

**How it works:** The inner query groups by year and month and computes the average sale. `RANK()` is applied within each year (`PARTITION BY`) and ordered by the average sale, highest first. The outer query keeps only rank 1.

**Business use:** Finds the best-selling month of each year, a classic seasonality question.

**Concepts:** Window function `RANK() OVER (PARTITION BY ...)` inside a subquery.

### Q8. Top 5 customers by total sales

```sql
SELECT
    customer_id,
    SUM(total_sale) AS total_sales
FROM retail_sales
GROUP BY 1
ORDER BY 2 DESC
LIMIT 5;
```

**How it works:** Sums `total_sale` per customer, sorts from highest to lowest and keeps the first 5 rows.

**Business use:** Identifies the most valuable customers for loyalty or targeted offers.

**Concepts:** `SUM`, `ORDER BY ... DESC` and `LIMIT`.

### Q9. Unique customers who purchased from each category

```sql
SELECT
    category,
    COUNT(DISTINCT customer_id) AS cnt_unique_cs
FROM retail_sales
GROUP BY category;
```

**How it works:** Counts distinct `customer_id` values within each category, so repeat buyers are counted once.

**Business use:** Shows the real customer reach of each category.

**Concepts:** `COUNT(DISTINCT ...)` with `GROUP BY`.

### Q10. Orders by shift (Morning, Afternoon, Evening)

```sql
WITH hourly_sale AS
(
    SELECT *,
        CASE
            WHEN EXTRACT(HOUR FROM sale_time) < 12 THEN 'Morning'
            WHEN EXTRACT(HOUR FROM sale_time) BETWEEN 12 AND 17 THEN 'Afternoon'
            ELSE 'Evening'
        END AS shift
    FROM retail_sales
)
SELECT
    shift,
    COUNT(*) AS total_orders
FROM hourly_sale
GROUP BY shift;
```

**How it works:** A CTE (`hourly_sale`) adds a `shift` column using `CASE` on the hour of `sale_time`: before 12 is Morning, 12 to 17 is Afternoon, after 17 is Evening. The main query counts orders per shift.

**Business use:** Shows when customers shop, useful for staffing and promotions.

**Concepts:** A CTE with a `CASE` expression and `EXTRACT(HOUR ...)`.

## 8. Common Errors and Fixes

| Error | Cause | Fix |
|---|---|---|
| `column "total_sales" does not exist` | Table column is named `total_sale` | Use `total_sale` everywhere |
| Query returns 0 rows for `'clothing'` | Text comparison is case-sensitive | Match the stored value, e.g. `'Clothing'` |
| `invalid input syntax for type date` during import | Date format in the CSV does not match | Use `YYYY-MM-DD` dates or set the import date style |
| `relation "retail_sales" does not exist` | Connected to the wrong database | Connect to `Retail_Sales_Analysis` first |
| Counting customers gives too many | Used `COUNT(customer_id)` | Use `COUNT(DISTINCT customer_id)` |

## 9. Assumptions and Limitations

- The dataset is treated as one table (no separate customer or product tables).
- Rows with NULLs are deleted rather than imputed.
- The Evening shift is any hour after 17 (so 17:00 to 17:59 counts as Afternoon).
- `FLOAT` is used for money columns; for production systems `NUMERIC(10,2)` is more accurate.

## 10. Future Improvements

- Add queries for profit (`total_sale - cogs`) and margin by category.
- Add month-over-month growth and running totals with window functions.
- Create views for common reports.
- Connect the cleaned data to Power BI or Tableau for dashboards.

## 11. Author

**Pallavi Boddupally** | [LinkedIn](https://linkedin.com/in/pallavi-boddupally) | [GitHub](https://github.com/boddupallipallavi6-0417)
