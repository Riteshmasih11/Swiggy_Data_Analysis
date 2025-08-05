use swiggy_data_analysis;
select * from customers;
select * from orders;
select * from order_items;
select * from items;
select * from delivery_agents;
select * from delivery_log;

# Total no of customers
select count(distinct customer_id) as No_of_customers from customers;

# Total no of orders
select count(order_id) as No_of_orders from orders;

# Top 3 Customers with most no of orders placed
select customer_id,customer_name,count(distinct order_id) as tm from customers join orders
 using(customer_id) group by customer_id,customer_name order by tm desc limit 3;

# Calculate total revenue per customer
select customer_id,customer_name,round(sum(total_amount)) as total_spent from customers 
join orders using(customer_id) group by customer_id,customer_name ;

# Find top 5 most ordered items.
select item_id,item_name,sum(quantity) as total_ordered from order_items
join items using(item_id) group by item_id,item_name order by total_ordered desc limit 5;

# Find average order amount by customer city.
select address,round(avg(total_amount),2) as average_amount from customers
join orders using(customer_id) group by address order by average_amount;

# Top 3 delivery agents with their completed deliveries.
select agent_id,agent_name,count(delivery_status) as total_completed_deliveries from delivery_agents join delivery_log using(agent_id)
where delivery_status="delivered" group by agent_id,agent_name order by total_completed_deliveries desc limit 3;

# Identify customers who haven’t placed any orders.
select customer_id,customer_name from customers left join orders using(customer_id)
where order_id is null;

# Identify inactive customers percentage
with inactive_customers as (
select count(*) as inactive_count from customers left join orders using(customer_id)
where order_id is null
)
select round(inactive_count *100.0/(select count(*) FROM customers),2) AS inactive_percentage
FROM inactive_customers;

# Top 3 cities by number of orders 
with city_orders as (
select address,count(order_id) as no_of_orders from customers
join orders using(customer_id) group by address
)
select * from city_orders order by no_of_orders desc limit 3;

# find average delivery time by agent.
with average_delivery as(
select agent_id,timestampdiff(minute,pickup_time_,drop_time_) as duration
from delivery_log 
)
select agent_id,round(avg(duration),2) as avg_time
from average_delivery group by agent_id;

# Rank customers by total spend (descending).
select customer_id,total_spent,rank() over(order by total_spent desc) as rank_position
from (select customer_id,sum(total_amount) as total_spent from orders 
group by customer_id) as sub;
select customer_id, customer_name, total_spent,
       rank() over (order by total_spent desc) as rank_position
from (
  select customer_id, customer_name, round(sum(total_amount)) as total_spent
  from customers 
  join orders using(customer_id)
  group by customer_id, customer_name
) as sub;


#Calculate the month-wise running total of sales for each order, showing how the total sales amount accumulates day by day within each month
Select date_format(order_datetime_, '%Y-%m') AS sales_month,total_amount,
  sum(total_amount) over (partition by date_format(order_datetime_, '%Y-%m') order by order_datetime_) as running_total
from orders;

# Find agent’s with the fastest delivery.
select agent_id, agent_name, duration, rn
from (
  select agent_id, agent_name,
         timestampdiff(minute, pickup_time_, drop_time_) as duration,
         row_number() over (partition by agent_id order by timestampdiff(minute, pickup_time_, drop_time_)) as rn
  from delivery_agents
  join delivery_log using(agent_id)
  where pickup_time_ is not null and drop_time_ is not null
) as ranked
where rn = 1
order by duration;

# Procedure to list all orders above average order amount.
delimiter //
create procedure high_value_orders()
begin
  select * from orders
  where total_amount > (select avg(total_amount) from orders);
end //
delimiter 
CALL high_value_orders();

# Find most frequently used payment method.
select payment_method,count(*) as cnt from orders group by payment_method order by cnt desc limit 2;

# Identify items with unusually high prices (outliers).
select * from items where price>( select avg(price) + 2* std(price) from items);

# Find delivery agents who took longer than 50 mins on average.
select agent_id,agent_name, round(avg(timestampdiff(minute, pickup_time_, drop_time_))) as avg_duration
from delivery_agents join delivery_log using(agent_id) where pickup_time_ is not null and drop_time_ is not null
group by agent_id,agent_name having avg_duration>50 order by avg_duration desc;
