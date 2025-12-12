-- Monday_Coffee_Sales_Analysis

SELECT * FROM city;
SELECT * FROM products;
SELECT * FROM customers;
SELECT * FROM sales;

-- Reports & Data Analysis
--  customers count based on city 
SELECT 
  city_name,
  Round(
  (population * 0.25)/100000,2) as coffee_consumers,
  city_rank
FROM city
ORDER BY 2 DESC;

-- total coffee revenue across all cities in the last quater 2023

SELECT 
  ci.city_name,
  SUM(total) AS total_revenue
FROM sales as s
JOIN customers as c
ON s.customer_id = c.customer_id
JOIN city as ci
ON ci.city_id = c.city_id
WHERE 
   EXTRACT(YEAR FROM sale_date)= 2023
   AND
   EXTRACT(quarter FROM sale_date)=4
GROUP BY 1
ORDER BY 2 DESC;

--  Sales count for each product

SELECT 
   p.product_id,
   p.product_name,
   COUNT(s.total)AS total_sales
FROM sales AS s
JOIN products as p
ON s.product_id = p.product_id
GROUP BY 1 ,2
ORDER BY 3 DESC;

-- Avg sales amount per city and per customer
SELECT 
  ci.city_name,
  COUNT(DISTINCT s.customer_id) as per_customer,
  SUM(s.total) as total_sale,
  ROUND(SUM(s.total)::numeric/COUNT(DISTINCT s.customer_id)::numeric,2) as avg_sale_per_cst
FROM sales AS s
JOIN customers as c
ON s.customer_id = c.customer_id
JOIN city AS ci
ON ci.city_id = c.city_id
GROUP BY 1
ORDER BY 4 DESC;
-- ORDER BY 3 DESC;

-- City population and coffee consumer
SELECT 
   ci.city_name,
   SUM(ci.population)AS city_population,
   COUNT(c.customer_id) AS coffee_cosumer
FROM city as ci
JOIN customers AS c
ON ci.city_id = c.city_id 
GROUP BY 1;

-- Top 3 selling products by each city based on sales
WITH cte
AS
(
SELECT 
   p.product_name,
   ci.city_name,
   ci.city_rank,
   count(s.sale_id),
   RANK() OVER(PARTITION BY ci.city_name ORDER BY  count(s.sale_id)DESC )AS rank
FROM sales as s
JOIN products as p
ON s.product_id=p.product_id
JOIN customers AS c
ON s.customer_id = c.customer_id
JOIN city as ci
ON c.city_id = ci.city_id
GROUP BY 1,2,3
)
SELECT * FROM cte
WHERE rank <=3;

-- Customer Segmentation by City
-- unique customer are there in each city who have purchased coffee product

SELECT 
   count(distinct c.customer_id)AS unique_customer,
   count(p.product_name)AS coffee_consume,
   ci.city_name
FROM customers AS c
JOIN city AS ci
ON c.city_id=ci.city_id
JOIN sales as s
ON s.customer_id = c.customer_id
JOIN products as p 
ON s.product_id = p.product_id
GROUP BY 3;

-- each city and their avg sale per customer and avg rent per customer
WITH avg_sale 
as
(
SELECT 
  ci.city_name,
  COUNT(DISTINCT s.customer_id) as per_customer,
  SUM(s.total) as total_sale,
  ROUND(SUM(s.total)::numeric/COUNT(DISTINCT s.customer_id)::numeric,2) as avg_sale_per_cst
  -- ROUND(ci.estimated_rent::numeric/COUNT(DISTINCT s.customer_id)::numeric,2) as avg_per_cus_rent
FROM sales AS s
JOIN customers as c
ON s.customer_id = c.customer_id
JOIN city AS ci
ON ci.city_id = c.city_id
GROUP BY 1
ORDER BY 4 DESC
),avg_rent
AS(

SELECT 
   city_name,
   estimated_rent
   -- ci.estimated_rent::numeric/avg_s.per_customer
FROM city
)
SELECT 
   avgr.city_name,
   avgr.estimated_rent,
   avgs.per_customer,
   avgs.avg_sale_per_cst,
   ROUND(avgr.estimated_rent::numeric/avgs.per_customer::numeric,2)as avg_rent_per_cx
FROM avg_rent as avgr
JOIN avg_sale as avgs
ON avgr.city_name = avgs.city_name
ORDER BY 4 DESC;

-- Monthly sales growth by each city
WITH monthly_sale
AS
(
SELECT 
   ci.city_name,
   EXTRACT(MONTH from sale_date)as month,
   EXTRACT(YEAR from sale_date) as year,
   SUM(s.total)as sale 
FROM sales as s
JOIN customers as c
ON s.customer_id = c.customer_id
JOIN city as ci
ON c.city_id = ci.city_id
GROUP BY 1,2,3
ORDER BY 1, 3,2 
),growth_sale
as(

   SELECT 
       city_name,
       month,
       year,
       sale as cr_sale,
       LAG(sale,1) OVER(PARTITION BY city_name order by year ,month)as last_month_sale
   FROM monthly_sale
)
SELECT  
    city_name,
    month,
    year,
	cr_sale,
	last_month_sale,
	ROUND((cr_sale-last_month_sale)::numeric/ last_month_sale::numeric *100,2) as ratio
FROM growth_sale

-- top 3 city based on highest sales
-- return city name ,total sale, total rent, total customer and estimated coffee consumer
WITH highest_city_sale
AS
(SELECT 
   ci.city_name,
   sum(s.total)as highest_sales,
   ci.estimated_rent,
   count(distinct c.customer_id)as total_customer,
   Round(
   (ci.population * 0.25)/100000,2) as coffee_consumers,
   rank() over( order by sum(s.total) desc)as top_rank
FROM sales as s 
JOIN customers as c 
ON s.customer_id = c.customer_id
JOIN city as ci
ON c.city_id = ci.city_id
GROUP BY 1,3,5
)
SELECT * FROM highest_city_sale
WHERE top_rank<=3
-- ORDER BY 2 DESC













