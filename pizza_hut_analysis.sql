-- 1) Retrieve the total number of orders place.
select count(order_id) as total_orders from orders;

-- 2) Calculate the total revenue generated from pizza sales.
SELECT 
round(SUM(order_details.quantity * pizza.price),2) as total_sales
from order_details join pizza
ON order_details.pizza_id = pizza.pizza_id;

-- 2)Identify the highest-priced pizza.
SELECT MAX(price)
FROM pizza;
SELECT pizza_types.name, pizza.price
from pizza_types join pizza
on pizza_types.pizza_type_id = pizza.pizza_type_id
order by pizza.price desc limit 1;

-- 3)Identify the most common pizza size ordered.
select quantity, count(order_details_id)
from order_details group by quantity
order by count(order_details_id) desc limit 1;

-- 4)Identify the most common pizza size ordered.
select pizza.size, count(order_details.order_details_id) as order_count
from pizza join order_details 
on pizza.pizza_id = order_details.pizza_id
group by pizza.size order by order_count desc;

-- 5)List the top 5 most ordered pizza types along with their quantities.
select pizza_types.name,sum(order_details.quantity) as suma
from pizza_types join pizza
on pizza_types.pizza_type_id = pizza.pizza_type_id
join order_details
on order_details.pizza_id = pizza.pizza_id
group by pizza_types.name
order by suma desc limit 5;

-- 6)Join the necessary tables to find the total quantity of 
-- each pizza category ordered.
select pizza_types.category,
sum(order_details.quantity) as quantity
from pizza_types join pizza
on pizza_types.pizza_type_id = pizza.pizza_type_id
join order_details
on order_details.pizza_id = pizza.pizza_id
group by pizza_types.category
order by quantity desc;

-- Determine the distribution of orders by hour of the day.
use pizzahut;
select hour(order_time), count(order_id) from orders
group by hour(order_time);
-- Join relevant tables to find the category-wise distribution of pizzas.
select category , count(name) from pizza_types
group by category;
-- Group the orders by date and calculate the average number of pizzas ordered per day.
select avg(suma) from 
(select orders.order_date, sum(order_details.quantity) as suma
from orders join order_details
on orders.order_id = order_details.order_id
group by orders.order_date ) as order_quantity ;

-- Determine the top 3 most ordered pizza types based on revenue.

select pizza_types.name,
sum(order_details.quantity * pizza.price) as revenue
from pizza_types join pizza
on pizza_types.pizza_type_id = pizza.pizza_type_id
join order_details
on order_details.pizza_id = pizza.pizza_id
group by pizza_types.name 
order by  revenue desc limit 3;

-- calculate the percentage contibution of each pizza type to total revenue.

select pizza_types.category,
round(sum(order_details.quantity * pizza.price) / (SELECT 
round(SUM(order_details.quantity * pizza.price),2) as total_sales
from order_details join pizza
ON order_details.pizza_id = pizza.pizza_id) *100,0) as revenue
from pizza_types join pizza
on pizza_types.pizza_type_id = pizza.pizza_type_id
join order_details 
on pizza.pizza_id = order_details.pizza_id
group by pizza_types.category 
order by revenue desc;

-- analyse the cumulative revenue generated over time

select order_date, sum(revenue) 
over (order by order_date) as cum_revenue
from
(select orders.order_date ,
sum(order_details.quantity * pizza.price) as revenue 
from order_details join pizza
on order_details.pizza_id =pizza.pizza_id
join orders
on orders.order_id = order_details.order_id
group by orders.order_date) as sales;

-- determine the top 3 most orered pizza types 
select category, name, revenue,
rank() over(partition by category order by revenue desc) as rn
from
(select pizza_types.category,pizza_types.name,
sum((order_details.quantity) * pizza.price) as revenue
from pizza_types join pizza
on pizza_types.pizza_type_id = pizza.pizza_type_id
join order_details
on order_details.pizza_id = pizza.pizza_id
group by  pizza_types.category,pizza_types.name) as a;



