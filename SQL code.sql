SELECT * FROM swiggy_data;

--======================================================================
-- Data Validation & Cleaning
--======================================================================

-- 1. Check Null values in each column.

SELECT
	SUM(CASE WHEN state IS NULL THEN 1 ELSE 0 END) AS null_stateV,
	SUM(CASE WHEN city IS NULL THEN 1 ELSE 0 END) AS null_city,
	SUM(CASE WHEN Order_Date IS NULL THEN 1 ELSE 0 END) AS null_order_date,
	SUM(CASE WHEN Restaurant_Name IS NULL THEN 1 ELSE 0 END) AS null_restaurent,
	SUM(CASE WHEN Location IS NULL THEN 1 ELSE 0 END) AS null_location,
	SUM(CASE WHEN category IS NULL THEN 1 ELSE 0 END) AS null_category,
	SUM(CASE WHEN Dish_Name IS NULL THEN 1 ELSE 0 END) AS null_dish_name,
	SUM(CASE WHEN Price_INR IS NULL THEN 1 ELSE 0 END) AS null_price,
	SUM(CASE WHEN Rating IS NULL THEN 1 ELSE 0 END) AS null_rating,
	SUM(CASE WHEN Rating_Count IS NULL THEN 1 ELSE 0 END) AS null_rating_count
FROM swiggy_data;

-- 2. Check Blank and Empty Strings

SELECT *
FROM swiggy_data
WHERE
state = '' OR City = '' OR Order_Date = '' OR	Restaurant_Name = '' OR Location = ''
OR Category = '' OR	Dish_Name = '' 	

-- 3. Duplicate Detection

SELECT
    State, 
    City,
    Order_Date,
    Restaurant_Name,
    Location,
    Category,
    Dish_Name,
    Price_INR,
    Rating,
    Rating_Count,
    COUNT(*) AS CNT
FROM swiggy_data
GROUP BY 
    State, 
    City,
    Order_Date,
    Restaurant_Name,
    Location,
    Category,
    Dish_Name,
    Price_INR,
    Rating,
    Rating_Count
HAVING COUNT(*) > 1

-- 4. Delete Duplicates
WITH CTE AS(
SELECT 
    *,
    ROW_NUMBER() OVER(
    PARTITION BY
    State, 
    City,
    Order_Date,
    Restaurant_Name,
    Location,
    Category,
    Dish_Name,
    Price_INR,
    Rating,
    Rating_Count
    ORDER BY (SELECT NULL)
    ) AS nr
FROM swiggy_data
)
DELETE FROM CTE WHERE nr > 1;

--================================================================
-- Dimensional Modelling (Star Schema)
--================================================================

-- 1.  CREATE DIMENTION TABLES

-- 1. dim_date
CREATE TABLE dim_date(
    Date_id INT IDENTITY(1,1) PRIMARY KEY,
    Full_Date DATE,
    Year INT,
    Month INT,
    Month_Name VARCHAR(50),
    Quarter INT,
    Day INT,
    Week INT
);


-- 2. dim_location
CREATE TABLE dim_location(
   Location_id INT IDENTITY(1,1) PRIMARY KEY,
   State VARCHAR(100),
   City VARCHAR(100),
   Location VARCHAR(200)
);

-- 3. dim_restaurant
CREATE TABLE dim_restaurant(
    Restaurant_id INT IDENTITY(1,1) PRIMARY KEY,
    Restaurant_Name VARCHAR(200)
);

-- 4. dim_category
CREATE TABLE dim_category(
    Category_id INT IDENTITY(1,1) PRIMARY KEY,
    Category VARCHAR(200)
);

-- 5. dim_dish
CREATE TABLE dim_dish(
    Dish_id INT IDENTITY(1,1) PRIMARY KEY,
    Dish_Name VARCHAR(200)
);


-- 2. CREATE FACT TABLE

-- fack_swiggy_orders
CREATE TABLE fact_swiggy_orders(
    Order_id INT IDENTITY(1,1) PRIMARY KEY,

    Date_id INT,
    Price_INR DECIMAL(10,2),
    Rating DECIMAL(10,2),
    Rating_Count INT,

    Location_id INT,
    Restaurant_id INT,
    Category_id INT,
    Dish_id INT,

    FOREIGN KEY (Date_id) REFERENCES dim_date(Date_id),
    FOREIGN KEY (Location_id) REFERENCES dim_location(Location_id),
    FOREIGN KEY (Restaurant_id) REFERENCES dim_restaurant(Restaurant_id),
    FOREIGN KEY (Category_id) REFERENCES dim_category(Category_id),
    FOREIGN KEY (Dish_id) REFERENCES dim_dish(Dish_id),

);

-- 3. INSERT DATA IN TABLES

-- dim_date
INSERT INTO dim_date (Full_Date, Year, Month, Month_Name, Quarter, Day, Week)
SELECT DISTINCT 
    Order_Date,
    YEAR(Order_Date),
    MONTH(Order_Date),
    DATENAME(MONTH, Order_Date),
    DATEPART(QUARTER , Order_Date),
    DAY(Order_Date),
    DATEPART(WEEK, Order_Date)
FROM swiggy_data
WHERE Order_Date IS NOT NULL;


-- dim_location
INSERT INTO dim_location(State, City, Location)
SELECT DISTINCT
    state,
    city,
    location
FROM swiggy_data;


-- dim_restaurent
INSERT INTO dim_restaurant (Restaurant_Name)
SELECT DISTINCT
    Restaurant_Name
FROM swiggy_data;


-- dim_category
INSERT INTO dim_category (Category)
SELECT DISTINCT
    Category
FROM swiggy_data;

-- dim_dish
INSERT INTO dim_dish (Dish_Name)
SELECT DISTINCT
    Dish_name
FROM swiggy_data;

-- fact_swiggy_orders(fact table)
INSERT INTO fact_swiggy_orders
(
    Date_id,
    Price_INR,
    Rating,
    Rating_Count ,
    Location_id ,
    Restaurant_id ,
    Category_id,
    Dish_id
)
SELECT
    dd.Date_id,
    s.Price_INR,
    s.Rating,
    s.Rating_Count ,
    dl.Location_id ,
    dr.Restaurant_id ,
    dc.Category_id,
    dsh.Dish_id
FROM swiggy_data s

JOIN dim_date dd
    ON dd.Full_Date = s.Order_Date

JOIN dim_location dl
    ON dl.State = s.State
    AND dl.City = s.City
    AND dl.Location = s.Location

JOIN dim_restaurant dr
    ON dr.Restaurant_Name = s.Restaurant_Name

JOIN dim_category dc
    ON dc.Category = s.Category

JOIN dim_dish dsh
    ON dsh.Dish_Name = s.Dish_Name;
    
SELECT * FROM fact_swiggy_orders;

-- see all tables by joining

SELECT *
FROM fact_swiggy_orders f
JOIN dim_date d 
    ON f.date_id = d.date_id
JOIN dim_location l 
    ON f.location_id = l.location_id
JOIN dim_restaurant r 
    ON f.restaurant_id = r.restaurant_id
JOIN dim_category c 
    ON f.category_id = c.category_id
JOIN dim_dish di 
    ON f.dish_id = di.dish_id;

--=================================================================
-- KPI's
--=================================================================

-- 1. Total Orders
SELECT
    COUNT(*) AS Total_Orders
FROM fact_swiggy_orders;

-- 2. Total Revenue (INR Million)
SELECT
    FORMAT(SUM(CONVERT(FLOAT, price_INR)) / 1000000, 'N2') + ' INR Million' AS Total_Revenue
FROM fact_swiggy_orders;

-- 3. Average Dish price
SELECT
    FORMAT(SUM(CONVERT(FLOAT, price_INR)), 'N2') + ' INR' AS Avg_Dish_Price
FROM fact_swiggy_orders;

--4. Average Rating
SELECT
    AVG(Rating) AS Avg_Rating
FROM fact_swiggy_orders;

--====================================================
--Deep-Dive Business Analysis
--======================================================

-- 1. Date-Based Analysis

-- • Monthly order trends
SELECT
    d.Year,
    d.Month,
    d.Month_Name,
    COUNT(*) AS Total_Orders
FROM fact_swiggy_orders f
JOIN dim_date d
ON d.Date_id = f.Date_id
GROUP BY  d.Year,
          d.Month,
          d.Month_Name
ORDER BY COUNT(*) DESC;

-- • Quarterly order trends
SELECT
    d.Year,
    d.Quarter,
    COUNT(*) AS Total_Orders
FROM fact_swiggy_orders f
JOIN dim_date d
ON d.Date_id = f.Date_id
GROUP BY  d.Year,
          d.Quarter
ORDER BY COUNT(*) DESC;

-- • Year-wise growth
SELECT
    d.Year,
    COUNT(*) AS Total_Orders
FROM fact_swiggy_orders f
JOIN dim_date d
ON d.Date_id = f.Date_id
GROUP BY  d.Year
ORDER BY COUNT(*) DESC;

-- • Day-of-week patterns
SELECT
    DATENAME(WEEKDAY , d.full_date) as Day_Name,
    COUNT(*) AS Total_orders
FROM fact_swiggy_orders f
JOIN dim_date d
ON d.Date_id = f.Date_id
GROUP BY DATENAME(WEEKDAY , d.full_date),
         DATEPART(WEEKDAY, d.full_date)
ORDER BY DATEPART(WEEKDAY, d.full_date);

-- 2. Location-Based Analysis

-- • Top 10 cities by order volume
SELECT TOP 10
    l.city,
    SUM(F.price_INT) as Total_revenue
FROM fact_swiggy_orders f
JOIN dim_location l
ON l.Location_id =f.Location_id
GROUP BY l.city
ORDER BY SUM(F.price_INT)

-- • Revenue contribution by states
SELECT
    l.State,
    SUM(F.price_INT) as Total_revenue
FROM fact_swiggy_orders f
JOIN dim_location l
ON l.Location_id =f.Location_id
GROUP BY l.State
ORDER BY SUM(F.price_INT)

--- 3. Food Performance

--•	Top 10 restaurants by orders
SELECT TOP 10
    r.Restaurant_Name,
    SUM(F.price_INT) as Total_revenue
FROM fact_swiggy_orders f
JOIN dim_restaurant r
ON r.Restaurant_id=f.Restaurant_id
GROUP BY r.Restaurant_Name
ORDER BY SUM(F.price_INT)

--•	Top categories (Indian, Chinese, etc.)
SELECT
    c.category,
    COUNT(*) as Total_Orders
FROM fact_swiggy_orders f
JOIN dim_category c
ON c.Category_id=f.Category_id
GROUP BY c.Category
ORDER BY Total_Orders DESC;

--•	Most ordered dishes
SELECT TOP 10
    d.dish_name,
    COUNT(*) as Orders_Count
FROM fact_swiggy_orders f
JOIN dim_dish d
ON d.Dish_id=f.Dish_id
GROUP BY d.Dish_name
ORDER BY Orders_Count DESC;

--•	Cuisine performance → Orders + Avg Rating
SELECT
    c.category,
    COUNT(*) as Total_Orders,
    AVG(f.rating) AS avg_rating
FROM fact_swiggy_orders f
JOIN dim_category c
ON c.Category_id=f.Category_id
GROUP BY c.Category
ORDER BY Total_Orders DESC;

-- 5 . ustomer Spending Insights

/*Buckets of customer spend:
•	Under 100
•	100–199
•	200–299
•	300–499
•	500+
With total order distribution across these ranges.*/

SELECT
    CASE
        WHEN CONVERT(FLOAT, Price_INR) BETWEEN 0 AND 199 THEN '0-199'
        WHEN CONVERT(FLOAT, Price_INR) BETWEEN 200 AND 299 THEN '200-299'
        WHEN CONVERT(FLOAT, Price_INR) BETWEEN 300 AND 499 THEN '300-499'
        ELSE '500+'
    END AS price_range,

    COUNT(*) AS total_orders

FROM fact_swiggy_orders

GROUP BY
    CASE
        WHEN CONVERT(FLOAT, Price_INR) BETWEEN 0 AND 199 THEN '0-199'
        WHEN CONVERT(FLOAT, Price_INR) BETWEEN 200 AND 299 THEN '200-299'
        WHEN CONVERT(FLOAT, Price_INR) BETWEEN 300 AND 499 THEN '300-499'
        ELSE '500+'
    END
ORDER BY total_orders DESC;

-- 6. Ratings Analysis

--Distribution of dish ratings from 1–5.
SELECT
   Rating,
   COUNT(*) AS rating_count
FROM fact_swiggy_orders
GROUP BY Rating
ORDER BY COUNT(*) DESC; 


-- END
