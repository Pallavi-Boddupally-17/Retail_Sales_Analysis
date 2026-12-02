--CREATE A DATABASE
CREATE DATABASE Retail_Sales_Analysis;

--CREATE TABLE
CREATE TABLE retail_sales
             (
               transaction_id INT PRIMARY KEY,
			   sale_date DATE,
			   sale_time TIME,
			   customer_id INT,
			   gender VARCHAR(15),
			   age INT,
			   category VARCHAR(15),
			   quantity INT,
			   price_per_unit FLOAT,
			   cogs FLOAT,
			   total_sale FLOAT
             );


SELECT * FROM retail_sales
LIMIT 10;

SELECT COUNT(*) FROM retail_sales;

--FINDING NULL VALUES
SELECT * FROM retail_sales
WHERE transaction_id IS NULL;

SELECT * FROM retail_sales
WHERE sale_date IS NULL;

SELECT * FROM retail_sales
WHERE 
     transaction_id IS NULL
	 OR
	 sale_date IS NULL
	 OR
	 sale_time IS NULL
	 OR
	 gender IS NULL
	 OR
	 age IS NULL
	 OR
	 category IS NULL
	 OR
     quantity IS NULL
	 OR
	 cogs IS NULL
	 OR
	 total_sales IS NULL;

--DELETE THE NULL VALUES
DELETE FROM retail_sales
WHERE 
     transaction_id IS NULL
	 OR
	 sale_date IS NULL
	 OR
	 sale_time IS NULL
	 OR
	 gender IS NULL
	 OR
	 age IS NULL
	 OR
	 category IS NULL
	 OR
     quantity IS NULL
	 OR
	 cogs IS NULL
	 OR
	 total_sales IS NULL;


--DATA EXPLORATION
--HOW MANY SALES WE HAVE?
SELECT COUNT(*) as total_sales FROM retail_sales;

--HOW MANY CUSTOMERS WE HAVE?
SELECT COUNT(customer_id) as total_sales FROM retail_sales;

SELECT COUNT(DISTINCT(customer_id)) as total_sales FROM retail_sales;

SELECT DISTINCT category FROM retail_sales;


--DATA ANALYSIS/BUSINESS KEY PROBLEMS
--Q1:write sql query to retrieve all columns for sales mode on '2022-11-05'
SELECT * 
FROM retail_sales
WHERE  sale_date = '2022-11-05';

--Q2:write a sql query to retrieve  all transaction where the catergory is 'clothing'and the quantity dols is more than 10 in the month of nov-22
SELECT *
FROM retail_sales
WHERE category = 'clothing'
      AND
	  TO_CHAR(sale_date,'yyyy-mm') = '2022-11'
	  AND
	  quantity >=4;

--Q3:write a sql query to  calculate the total sales(total_sale) for each  category?
SELECT 
       category,
	   SUM(total_sales) as net_sale,
	   COUNT(*) as total_orders
FROM retail_sales
GROUP BY 1;

--Q4:write a sql query to find the average age of customer who purchase items from the 'beauty' category?
SELECT
      ROUND(AVG(age),2) as avg_age --round is used where there is big numeric values
FROM retail_sales
WHERE category ='Beauty';

--Q5:write a sql quer to find all transaction where the total_sales is greater than 1000?
SELECT * FROM retail_sales
WHERE total_sales > 1000

--Q6:write a sql query to find the total no.of transaction(transaction_id) made by each gender in each catergory
SELECT 
      category,
	  gender,
	  COUNT(*) as total_trans
FROM retail_sales
GROUP 
     BY
	 category,
	 gender
ORDER BY 1;

--Q7:write a sql to calculate the average sale for each month.find out best selling month in each year
SELECT 
       year,
	   month,
	   avg_sales
FROM 
(
SELECT 
      EXTRACT(YEAR FROM sale_date)as year,
	  EXTRACT(MONTH FROM sale_date)as month,
	  AVG(total_sales) as avg_sales,
	  RANK()OVER(PARTITION BY EXTRACT(YEAR FROM sale_date) ORDER BY AVG(total_sales)DESC)
FROM retail_sales
GROUP BY 1,2
--ORDER BY 1,3 DESC
) as t1
WHERE rank = 1;  --most frequently asked question 

--Q8:write a sql query to find the top 5 customers based on the highest total sales
SELECT 
      customer_id,
	  SUM(total_sales)as total_sales
FROM retail_sales 
GROUP BY 1
ORDER BY 2 DESC
LIMIT 5;

--Q9:write a sql  query to  find the number of unique customers who purchased items from each  category
SELECT 
      category,
	  COUNT(DISTINCT customer_id) as cnt_unique_cs
FROM retail_sales 
GROUP BY category;

--Q10:write  a sql query  to create each shift and number of orders(Example:Morning <=12,Afternoon between12,17,Evening >17)
WITH hourly_sale
AS
(
SELECT *,
     CASE
	     WHEN EXTRACT(HOUR FROM sale_time) < 12 THEN 'Morning'
		 WHEN EXTRACT(HOUR FROM sale_time)BETWEEN 12 AND 17 THEN 'Afternoon'
		 ELSE 'Evening'
	  END AS shift
FROM retail_sales
)
SELECT 
      shift,
	  COUNT(*) as total_orders
FROM hourly_sale
GROUP BY shift;
--SELECT EXTRACT(HOUR FROM CURRENT_TIME)