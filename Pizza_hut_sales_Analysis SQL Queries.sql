--1. Retrieve the total number of orders placed.
SELECT
    COUNT(DISTINCT order_id) AS Total_Orders
FROM
    orders;


--2. Calculate the total revenue generated from pizza sales.
SELECT
    SUM(od.quantity * p.price) AS Total_Revenue
FROM
    order_details od
JOIN
    pizzas p ON od.pizza_id = p.pizza_id;


--3. Identify the highest-priced pizza.
SELECT TOP 1
    pt.name,
    p.price
FROM
    pizzas p
JOIN
    pizza_types pt ON p.pizza_type_id = pt.pizza_type_id
ORDER BY
    p.price DESC;


--4. Identify the most common pizza size ordered.
SELECT TOP 1
    p.size,
    SUM(od.quantity) AS Total_Quantity
FROM
    order_details od
JOIN
    pizzas p ON od.pizza_id = p.pizza_id
GROUP BY
    p.size
ORDER BY
    Total_Quantity DESC;


--5. List the top 5 most ordered pizza types along with their quantities.
SELECT TOP 5
    pt.name,
    SUM(od.quantity) AS Total_Quantity_Ordered
FROM
    order_details od
JOIN
    pizzas p ON od.pizza_id = p.pizza_id
JOIN
    pizza_types pt ON p.pizza_type_id = pt.pizza_type_id
GROUP BY
    pt.name
ORDER BY
    Total_Quantity_Ordered DESC;


--6. Join the necessary tables to find the total quantity of each pizza category ordered.
SELECT
    pt.category,
    SUM(od.quantity) AS Total_Quantity_Ordered
FROM
    order_details od
JOIN
    pizzas p ON od.pizza_id = p.pizza_id
JOIN
    pizza_types pt ON p.pizza_type_id = pt.pizza_type_id
GROUP BY
    pt.category
ORDER BY
    Total_Quantity_Ordered DESC;


--7. Determine the distribution of orders by hour of the day.
SELECT
    DATEPART(HOUR, o.time) AS Order_Hour,
    COUNT(o.order_id) AS Total_Orders
FROM
    orders o
GROUP BY
    DATEPART(HOUR, o.time)
ORDER BY
    Order_Hour;


--8. Join relevant tables to find the category-wise distribution of pizzas.
SELECT
    pt.category,
    COUNT(pt.pizza_type_id) AS Number_of_Pizza_Types
FROM
    pizza_types pt
GROUP BY
    pt.category
ORDER BY
    Number_of_Pizza_Types DESC;


--9. Group the orders by date and calculate the average number of pizzas ordered per day.
WITH DailyPizzas AS (
    SELECT
        -- Use the correct column name 'date' from the orders table
        o.date AS order_date, 
        SUM(od.quantity) AS Pizzas_Ordered_Today
    FROM
        orders o
    JOIN
        order_details od ON o.order_id = od.order_id
    GROUP BY
        -- Group by the correct column name 'date'
        o.date
)
SELECT
    -- Calculate the average of the daily pizza totals
    AVG(Pizzas_Ordered_Today) AS Average_Pizzas_Per_Day
FROM
    DailyPizzas;


 -- 10. Determine the top 3 most ordered pizza types based on revenue. (Uses TOP 3)
SELECT TOP 3
    pt.Name,
    ROUND(SUM(od.quantity * p.price), 2) AS Total_Revenue
FROM
    order_details od
JOIN
    pizzas p ON p.pizza_id = od.pizza_id
JOIN
    pizza_types pt ON pt.pizza_type_id = p.pizza_type_id
GROUP BY
    pt.Name
ORDER BY
    Total_Revenue DESC;
    
    
-- 11. Calculate the percentage contribution of each pizza type to total revenue.
SELECT
    pt.category,
    ROUND(SUM(od.quantity * p.price) * 100.0 / 
    ( 
        SELECT SUM(od.quantity * p.price) FROM order_details od JOIN pizzas p ON p.pizza_id = od.pizza_id
    ), 2) AS revenue_percentage
FROM
    order_details od
JOIN
    pizzas p ON p.pizza_id = od.pizza_id
JOIN
    pizza_types pt ON pt.pizza_type_id = p.pizza_type_id
GROUP BY
    pt.category
ORDER BY
    revenue_percentage DESC;


-- 12. Analyze the cumulative revenue generated over time.
WITH DailyRevenue AS (
    SELECT
        o.date,
        SUM(od.quantity * p.price) AS daily_revenue
    FROM
        orders o
    JOIN
        order_details od ON o.order_id = od.order_id
    JOIN
        pizzas p ON p.pizza_id = od.pizza_id
    GROUP BY
        o.date
)
SELECT
    date,
    daily_revenue,
    SUM(daily_revenue) OVER (ORDER BY date) AS cumulative_revenue -- Window function for running total
FROM
    DailyRevenue
ORDER BY
    date;


-- 13. Determine the top 3 most ordered pizza types based on revenue for each pizza category.
WITH PizzaRevenue AS (
    SELECT
        pt.category,
        pt.name,
        SUM(od.quantity * p.price) AS total_revenue
    FROM
        order_details od
    JOIN
        pizzas p ON p.pizza_id = od.pizza_id
    JOIN
        pizza_types pt ON pt.pizza_type_id = p.pizza_type_id
    GROUP BY
        pt.category, pt.name
),
RankedRevenue AS (
    SELECT
        category,
        name,
        total_revenue,
        -- RANK() works perfectly in SQL Server for ranking within groups
        RANK() OVER (PARTITION BY category ORDER BY total_revenue DESC) AS category_rank
    FROM
        PizzaRevenue
)
SELECT
    category,
    name,
    total_revenue
FROM
    RankedRevenue
WHERE
    category_rank <= 3
ORDER BY
    category, total_revenue DESC;