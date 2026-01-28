-- Task 8: SQL Window Functions

-- 1. Total sales per customer
SELECT 
    `Customer ID`,
    `Customer Name`,
    `Region`,
    SUM(`Sales`) AS total_sales
FROM `global_superstore2.xlsx - sheet1`
GROUP BY `Customer ID`, `Customer Name`, `Region`;


-- 2. Row number ranking per region
SELECT *,
ROW_NUMBER() OVER (PARTITION BY Region ORDER BY total_sales DESC) AS row_num
FROM (
    SELECT 
        `Customer ID`,
        `Customer Name`,
        `Region`,
        SUM(`Sales`) AS total_sales
    FROM `global_superstore2.xlsx - sheet1`
    GROUP BY `Customer ID`, `Customer Name`, `Region`
) t;


-- 3. Rank vs Dense Rank
SELECT *,
RANK() OVER (PARTITION BY Region ORDER BY total_sales DESC) AS rank_sales,
DENSE_RANK() OVER (PARTITION BY Region ORDER BY total_sales DESC) AS dense_rank_sales
FROM (
    SELECT 
        `Customer ID`,
        `Customer Name`,
        `Region`,
        SUM(`Sales`) AS total_sales
    FROM `global_superstore2.xlsx - sheet1`
    GROUP BY `Customer ID`, `Customer Name`, `Region`
) t;


-- 4. Running total by date
SELECT 
    `Order Date`,
    SUM(`Sales`) AS daily_sales,
    SUM(SUM(`Sales`)) OVER (ORDER BY `Order Date`) AS running_total
FROM `global_superstore2.xlsx - sheet1`
GROUP BY `Order Date`
ORDER BY `Order Date`;


-- 5. Monthly sales with MoM growth
WITH monthly_sales AS (
    SELECT 
        DATE_FORMAT(`Order Date`, '%Y-%m-01') AS month,
        SUM(`Sales`) AS total_sales
    FROM `global_superstore2.xlsx - sheet1`
    GROUP BY month
)
SELECT 
    month,
    total_sales,
    LAG(total_sales) OVER (ORDER BY month) AS prev_month_sales,
    ROUND(
        ((total_sales - LAG(total_sales) OVER (ORDER BY month)) 
        / LAG(total_sales) OVER (ORDER BY month)) * 100, 2
    ) AS mom_growth_percent
FROM monthly_sales
ORDER BY month;


-- 6. Top 3 products per category
WITH product_sales AS (
    SELECT 
        `Category`,
        `Product Name`,
        SUM(`Sales`) AS total_sales
    FROM `global_superstore2.xlsx - sheet1`
    GROUP BY `Category`, `Product Name`
),
ranked_products AS (
    SELECT *,
    DENSE_RANK() OVER (PARTITION BY Category ORDER BY total_sales DESC) AS rnk
    FROM product_sales
)
SELECT *
FROM ranked_products
WHERE rnk <= 3
ORDER BY Category, rnk;