create database pizzasales;
use pizzasales;

RENAME TABLE pizzasales TO pizzahut;


SELECT 
    *
FROM
    pizzas;
SELECT 
    *
FROM
    pizza_types;



CREATE TABLE orders (
    order_id INT NOT NULL,
    order_date DATE NOT NULL,
    order_time TIME NOT NULL,
    PRIMARY KEY (order_id)
);

SELECT 
    *
FROM
    orders;

SHOW PROCESSLIST;
SELECT 
    COUNT(*)
FROM
    orders;
DESCRIBE orders;
SHOW WARNINGS;


CREATE TABLE orders_details (
    orders_details_id INT NOT NULL,
    order_id INT NOT NULL,
    pizza_id TEXT NOT NULL,
    quantity INT NOT NULL,
    PRIMARY KEY (orders_details_id)
);


rename table orders_details to order_details;
SELECT 
    *
FROM
    order_details;

SELECT 
    COUNT(*)
FROM
    order_details;


-- qutions 1
-- Retrieve the total number of orders placed.
SELECT 
    COUNT(order_id) AS total_orders
FROM
    orders;
SELECT 
    *
FROM
    pizzas;


-- Calculate the total revenue generated from pizza sales. 
SELECT 
    ROUND(SUM(order_details.quantity * pizzas.price),
            2) AS total_sales
FROM
    order_details
        JOIN
    pizzas ON pizzas.pizza_id = order_details.pizza_id;


-- Identify the highest-priced pizza
SELECT 
    *
FROM
    pizzas;
SELECT 
    pizza_types.name, pizzas.price
FROM
    pizza_types
        JOIN
    pizzas ON pizza_types.pizza_type_id = pizzas.pizza_type_id
ORDER BY pizzas.price DESC
LIMIT 5;

-- Identify the most common pizza size ordered.
SELECT 
    pizzas.size, COUNT(order_details.orders_details_id)
FROM
    pizzas
        JOIN
    order_details ON pizzas.pizza_id = order_details.pizza_id
GROUP BY pizzas.size
ORDER BY 2 DESC
LIMIT 3;

SELECT 
    *
FROM
    order_details;
SELECT 
    *
FROM
    pizzas;

-- List the top 5 most ordered pizza types along with their quantities.
SELECT 
    pizza_types.name,
    SUM(order_details.quantity) AS total_quantity
FROM
    pizza_types
        JOIN
    pizzas ON pizza_types.pizza_type_id = pizzas.pizza_type_id
        JOIN
    order_details ON order_details.pizza_id = pizzas.pizza_id
GROUP BY pizza_types.name
ORDER BY total_quantity DESC
LIMIT 5;

--  Intermediate:
-- Join the necessary tables to find the total quantity of each pizza category ordered.
SELECT 
    pizza_types.category,
    SUM(order_details.quantity) AS quantity
FROM
    pizza_types
        JOIN
    pizzas ON pizza_types.pizza_type_id = pizzas.pizza_type_id
        JOIN
    order_details ON order_details.pizza_id = pizzas.pizza_id
GROUP BY pizza_types.category
ORDER BY quantity DESC;
--  Determine the distribution of orders by hour of the day.


SELECT 
    HOUR(order_time) AS hour, COUNT(order_id) AS order_count
FROM
    orders
GROUP BY HOUR(order_time)
ORDER BY order_count DESC
LIMIT 6;


-- Join relevant tables to find the category-wise distribution of pizzas.

SELECT 
    *
FROM
    pizza_types;
SELECT 
    *
FROM
    order_details;
SELECT 
    *
FROM
    orders;

SELECT 
    category, COUNT(name)
FROM
    pizza_types
GROUP BY category;

SELECT 
    ROUND(AVG(daily_quantity), 2) AS avg_pizzas_per_day
FROM (
    SELECT 
        o.order_date,
        SUM(od.quantity) AS daily_quantity
    FROM orders o
    JOIN order_details od
        ON o.order_id = od.order_id
    GROUP BY o.order_date
) AS daily_orders;

-- Group the orders by date and calculate the average number of pizzas ordered per day.
SELECT round(AVG(daily_quantity), 2) AS avg_pizzas_per_day
 
FROM (
    SELECT  o.order_date ,SUM(od.quantity) AS daily_quantity)
    








-- Determine the top 3 most ordered pizza types based on revenue.
SELECT 
    pizza_types.name,
    SUM(order_details.quantity * pizzas.price) AS revenue
FROM
    pizza_types
        JOIN
    pizzas ON pizzas.pizza_type_id = pizza_types.pizza_type_id
        JOIN
    order_details ON order_details.pizza_id = pizzas.pizza_id
GROUP BY pizza_types.name
ORDER BY revenue DESC
LIMIT 3;

-- advanced
-- Calculate the percentage contribution of each pizza type to total revenue. 
drop database pizzasales;

drop table orders;
drop table pizzas;



-- Analyze the cumulative revenue generated over time.
select order_date,
sum(revenue) over( order by order_date )as cum_revenue
from 
(select orders.order_date,
sum(order_details.quantity * pizzas.price) as revenue
from order_details join pizzas
on  order_details.pizza_id = pizzas.pizza_id
join orders
on orders.order_id =order_details.order_id
group by orders.order_date)as sales;

-- Determine the top 3 most ordered pizza types based on revenue for each pizza category. 
select name,revenue from
(select category,name,revenue,
rank() over (partition by category order by revenue desc ) as rn
from
(select pizza_types.category,pizza_types.name,
sum((order_details.quantity)* pizzas.price) as revenue
from pizza_types join pizzas 
on pizza_types.pizza_type_id = pizzas.pizza_type_id
join  order_details
on order_details.pizza_id =pizzas.pizza_id
group by pizza_types.category, pizza_types.name) as a) as b
where rn<= 3
limit 3;


--  joins
-- Display pizza name, category, size, and price 

SELECT 
    pt.name, pt.category, p.size, p.price
FROM
    pizzas p
        JOIN
    pizza_types pt ON p.pizza_type_id = pt.pizza_type_id;

-- Show all orders with pizza names and quantities
SELECT 
    o.order_id, pt.name, od.quantity
FROM
    orders o
        JOIN
    order_details od ON o.order_id = od.order_id
        JOIN
    pizzas p ON od.pizza_id = p.pizza_id
        JOIN
    pizza_types pt ON p.pizza_type_id = pt.pizza_type_id;

-- Display order date, pizza name, quantity, and price
SELECT 
    o.order_date, pt.name, od.quantity, p.price
FROM
    orders o
        JOIN
    order_details od ON o.order_id = od.order_id
        JOIN
    pizzas p ON od.pizza_id = p.pizza_id
        JOIN
    pizza_types pt ON p.pizza_type_id = pt.pizza_type_id;

-- AGGREGATE FUNCTIONS 
--  total revenue
SELECT 
    SUM(od.quantity * p.price) AS total_revenue
FROM
    order_details od
        JOIN
    pizzas p ON od.pizza_id = p.pizza_id;

-- Avg Pizza Price  
SELECT 
    AVG(price) AS avg_price
FROM
    pizzas;
-- Highest Pizza Price 
SELECT 
    MAX(price) AS highest_price
FROM
    pizzas;
-- lowest 
SELECT 
    MIN(price) AS lowest_price
FROM
    pizzas;

--  GROUP BY
-- Total Revenue by Category
SELECT 
    pt.category, SUM(od.quantity * p.price) AS revenue
FROM
    pizza_types pt
        JOIN
    pizzas p ON pt.pizza_type_id = p.pizza_type_id
        JOIN
    order_details od ON p.pizza_id = od.pizza_id
GROUP BY pt.category;

--  Total Quantity Sold by Category

SELECT 
    pt.category, SUM(od.quantity) AS quantity_sold
FROM
    pizza_types pt
        JOIN
    pizzas p ON pt.pizza_type_id = p.pizza_type_id
        JOIN
    order_details od ON p.pizza_id = od.pizza_id
GROUP BY pt.category;

-- Average Price by Category 
SELECT 
    pt.category, AVG(p.price) AS avg_price
FROM
    pizza_types pt
        JOIN
    pizzas p ON pt.pizza_type_id = p.pizza_type_id
GROUP BY pt.category;

-- ORDER BY
-- Pizzas by Price Ascending

SELECT 
    pizza_id, price
FROM
    pizzas
ORDER BY price ASC;
-- Pizzas by Price Descending 
SELECT 
    pizza_id, price
FROM
    pizzas
ORDER BY price DESC;

-- Top 5 Expensive Pizzas 
SELECT 
    *
FROM
    pizzas
ORDER BY price DESC
LIMIT 5;

-- Categories by Revenue
SELECT 
    pt.category, SUM(od.quantity * p.price) AS revenue
FROM
    pizza_types pt
        JOIN
    pizzas p ON pt.pizza_type_id = p.pizza_type_id
        JOIN
    order_details od ON p.pizza_id = od.pizza_id
GROUP BY pt.category
ORDER BY revenue DESC;

--  SUBQUERIES
-- Pizzas Priced Above Average 
SELECT 
    pizza_id, price
FROM
    pizzas
WHERE
    price > (SELECT 
            AVG(price)
        FROM
            pizzas);
		
-- Most Expensive Pizza

SELECT 
    *
FROM
    pizzas
WHERE
    price = (SELECT 
            MAX(price)
        FROM
            pizzas);
		
-- Categories Generating Above Average Revenue

SELECT 
    category, revenue
FROM
    (SELECT 
        pt.category, SUM(od.quantity * p.price) revenue
    FROM
        pizza_types pt
    JOIN pizzas p ON pt.pizza_type_id = p.pizza_type_id
    JOIN order_details od ON p.pizza_id = od.pizza_id
    GROUP BY pt.category) t
WHERE
    revenue > (SELECT 
            AVG(revenue)
        FROM
            (SELECT 
                SUM(od.quantity * p.price) revenue
            FROM
                pizza_types pt
            JOIN pizzas p ON pt.pizza_type_id = p.pizza_type_id
            JOIN order_details od ON p.pizza_id = od.pizza_id
            GROUP BY pt.category) x);
		
-- SET OPERATIONS
-- UNION 
SELECT 
    category
FROM
    pizza_types 
UNION SELECT 
    size
FROM
    pizzas;

-- UNION ALL 
SELECT 
    category
FROM
    pizza_types 
UNION ALL SELECT 
    size
FROM
    pizzas;

-- WINDOW FUNCTIONS-- 
--     Rank Pizzas by Revenue
SELECT category,name,revenue,
   RANK() OVER(PARTITION BY category ORDER BY revenue DESC) AS rn
FROM(
SELECT pt.category,
   pt.name,
   SUM(od.quantity*p.price) revenue
FROM pizza_types pt
JOIN pizzas p
ON pt.pizza_type_id=p.pizza_type_id
JOIN order_details od
ON p.pizza_id=od.pizza_id
GROUP BY pt.category,pt.name
) t;

-- Top 3 Pizzas in Each Category

SELECT *FROM(SELECT pt.category,
   pt.name,
   SUM(od.quantity*p.price) revenue,
   RANK() OVER
   (
   PARTITION BY pt.category
   ORDER BY SUM(od.quantity*p.price) DESC
   ) rn
FROM pizza_types pt
JOIN pizzas p
ON pt.pizza_type_id=p.pizza_type_id
JOIN order_details od
ON p.pizza_id=od.pizza_id
GROUP BY pt.category,pt.name
) t WHERE rn <= 3;
-- Top 5 Revenue Generating Pizzas
SELECT 
    pt.name, SUM(od.quantity * p.price) revenue
FROM
    pizza_types pt
        JOIN
    pizzas p ON pt.pizza_type_id = p.pizza_type_id
        JOIN
    order_details od ON p.pizza_id = od.pizza_id
GROUP BY pt.name
ORDER BY revenue DESC
LIMIT 5;
select * from order_details;
select count(orders_details_id) from order_details;


SELECT * FROM pizzasales.pizzas;
alter table orders add  column into sell;


