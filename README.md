# Retail Sales Analysis using SQL

A SQL project that sets up a retail sales database, cleans the data, explores it, and answers **10 business questions** using PostgreSQL.

![SQL](https://img.shields.io/badge/SQL-PostgreSQL-336791?logo=postgresql&logoColor=white)
![Status](https://img.shields.io/badge/Status-Completed-success)

---

## Table of Contents
- [Project Overview](#project-overview)
- [Objectives](#objectives)
- [Dataset and Schema](#dataset-and-schema)
- [Project Structure](#project-structure)
- [Project Workflow](#project-workflow)
- [Business Questions and Queries](#business-questions-and-queries)
- [SQL Concepts Used](#sql-concepts-used)
- [How to Run This Project](#how-to-run-this-project)
- [Author](#author)

---

## Project Overview

| | |
|---|---|
| **Project name** | Retail Sales Analysis |
| **Database** | `Retail_Sales_Analysis` |
| **Table** | `retail_sales` |
| **Tool** | PostgreSQL (pgAdmin / psql) |
| **Skills shown** | Data cleaning, exploration, aggregation, window functions, CTEs |

## Objectives

1. **Set up** a retail sales database and table.
2. **Clean** the data by finding and removing records with NULL values.
3. **Explore** the data: number of sales, unique customers and product categories.
4. **Analyze** the data with SQL to answer 10 business questions about sales, customers and trends.

## Dataset and Schema

The `retail_sales` table has 11 columns:

| Column | Data Type | Description |
|---|---|---|
| `transaction_id` | INT (Primary Key) | Unique ID of each transaction |
| `sale_date` | DATE | Date of the sale |
| `sale_time` | TIME | Time of the sale |
| `customer_id` | INT | Unique ID of the customer |
| `gender` | VARCHAR(15) | Gender of the customer |
| `age` | INT | Age of the customer |
| `category` | VARCHAR(15) | Product category |
| `quantity` | INT | Number of units sold |
| `price_per_unit` | FLOAT | Price of one unit |
| `cogs` | FLOAT | Cost of goods sold |
| `total_sale` | FLOAT | Total sale amount of the transaction |

## Project Structure

```
Retail-Sales-Analysis-SQL/
├── README.md                                  # Project overview and queries
├── DOCUMENTATION.md                           # Detailed documentation
├── Retail_sales_analysis.sql                  # Complete SQL script
├── Retail_Sales_Analysis_Presentation.pptx    # Project presentation
└── data/
    └── retail_sales.csv                       # Dataset (add your CSV here)
```

## Project Workflow

1. **Database setup:** create the database and the `retail_sales` table.
2. **Data import:** load the CSV file into the table.
3. **Data cleaning:** find and delete rows with NULL values.
4. **Data exploration:** count sales, unique customers and categories.
5. **Data analysis:** answer the 10 business questions.

### 1. Database and Table Setup

```sql
CREATE DATABASE Retail_Sales_Analysis;

CREATE TABLE retail_sales
(
    transaction_id  INT PRIMARY KEY,
    sale_date       DATE,
    sale_time       TIME,
    customer_id     INT,
    gender          VARCHAR(15),
    age             INT,
    category        VARCHAR(15),
    quantity        INT,
    price_per_unit  FLOAT,
    cogs            FLOAT,
    total_sale      FLOAT
);
```

### 2. Data Cleaning

Find the rows that contain NULL values:

```sql
SELECT * FROM retail_sales
WHERE transaction_id IS NULL
   OR sale_date      IS NULL
   OR sale_time      IS NULL
   OR customer_id    IS NULL
   OR gender         IS NULL
   OR age            IS NULL
   OR category       IS NULL
   OR quantity       IS NULL
   OR price_per_unit IS NULL
   OR cogs           IS NULL
   OR total_sale     IS NULL;
```

Delete them (same condition):

```sql
DELETE FROM retail_sales
WHERE transaction_id IS NULL
   OR sale_date      IS NULL
   OR sale_time      IS NULL
   OR customer_id    IS NULL
   OR gender         IS NULL
   OR age            IS NULL
   OR category       IS NULL
   OR quantity       IS NULL
   OR price_per_unit IS NULL
   OR cogs           IS NULL
   OR total_sale     IS NULL;
```

### 3. Data Exploration

```sql
-- How many sales do we have?
SELECT COUNT(*) AS total_sales FROM retail_sales;

-- How many unique customers do we have?
SELECT COUNT(DISTINCT customer_id) AS total_customers FROM retail_sales;

-- Which categories exist?
SELECT DISTINCT category FROM retail_sales;
```

---

## Business Questions and Queries

### Q1. Retrieve all sales made on a specific date

*Filters rows with `WHERE` on `sale_date`.*

```sql
SELECT *
FROM retail_sales
WHERE sale_date = '2022-11-05';
```

### Q2. Clothing transactions with quantity of 4 or more in November 2022

*Combines three conditions with `AND`; `TO_CHAR` turns the date into a `YYYY-MM` string.*

```sql
SELECT *
FROM retail_sales
WHERE category = 'Clothing'
  AND TO_CHAR(sale_date, 'YYYY-MM') = '2022-11'
  AND quantity >= 4;
```

### Q3. Total sales and order count for each category

*`SUM` and `COUNT` with `GROUP BY`.*

```sql
SELECT
    category,
    SUM(total_sale) AS net_sale,
    COUNT(*)        AS total_orders
FROM retail_sales
GROUP BY 1;
```

### Q4. Average age of customers who bought from the Beauty category

*`AVG` with `ROUND` and a `WHERE` filter.*

```sql
SELECT
    ROUND(AVG(age), 2) AS avg_age
FROM retail_sales
WHERE category = 'Beauty';
```

### Q5. Transactions where the total sale is greater than 1000

*Simple numeric filter to find high-value orders.*

```sql
SELECT *
FROM retail_sales
WHERE total_sale > 1000;
```

### Q6. Number of transactions by each gender in each category

*`GROUP BY` on two columns.*

```sql
SELECT
    category,
    gender,
    COUNT(*) AS total_trans
FROM retail_sales
GROUP BY category, gender
ORDER BY 1;
```

### Q7. Average sale for each month and the best-selling month in each year

*Window function `RANK() OVER (PARTITION BY ...)` inside a subquery.*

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

### Q8. Top 5 customers by total sales

*`SUM`, `ORDER BY ... DESC` and `LIMIT`.*

```sql
SELECT
    customer_id,
    SUM(total_sale) AS total_sales
FROM retail_sales
GROUP BY 1
ORDER BY 2 DESC
LIMIT 5;
```

### Q9. Unique customers who purchased from each category

*`COUNT(DISTINCT ...)` with `GROUP BY`.*

```sql
SELECT
    category,
    COUNT(DISTINCT customer_id) AS cnt_unique_cs
FROM retail_sales
GROUP BY category;
```

### Q10. Orders by shift (Morning, Afternoon, Evening)

*A CTE with a `CASE` expression and `EXTRACT(HOUR ...)`.*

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

---

## SQL Concepts Used

| Concept | Where it is used |
|---|---|
| Filtering (`WHERE`, `AND`) | Q1, Q2, Q4, Q5 |
| Aggregate functions (`SUM`, `AVG`, `COUNT`) | Q3, Q4, Q6, Q8, Q9, Q10 |
| Grouping (`GROUP BY`, `ORDER BY`, `LIMIT`) | Q3, Q6, Q8, Q9 |
| Date and time functions (`EXTRACT`, `TO_CHAR`) | Q2, Q7, Q10 |
| Window function (`RANK() OVER`) | Q7 |
| Subquery | Q7 |
| CTE (`WITH`) and `CASE` | Q10 |
| `DISTINCT` | Exploration, Q9 |

## How to Run This Project

1. Install [PostgreSQL](https://www.postgresql.org/download/) and pgAdmin.
2. Clone this repository:
   ```bash
   git clone https://github.com/boddupallipallavi6-0417/Retail-Sales-Analysis-SQL.git
   ```
3. Create the database `Retail_Sales_Analysis` and connect to it.
4. Run the table creation script from `Retail_sales_analysis.sql`.
5. Import the dataset into `retail_sales` (pgAdmin: right-click the table, **Import/Export Data**, choose the CSV, enable the header option).
6. Run the cleaning, exploration and analysis queries one by one.

For a step-by-step explanation of every query, see [DOCUMENTATION.md](DOCUMENTATION.md).

## Author

**Pallavi Boddupally**
Computer Science Engineering fresher | Data Science and Data Analytics

- LinkedIn: [linkedin.com/in/pallavi-boddupally](https://linkedin.com/in/pallavi-boddupally)
- GitHub: [boddupallipallavi6-0417](https://github.com/boddupallipallavi6-0417)

If you found this project useful, please give it a star.
