use swiggy_data_analysis;
show tables;
-- Data cleaning
# Customers table-- email
select * from customers;
Alter table customers
add code varchar(8);
Alter table customers
add digits int;
update customers set code=left(customer_id,5);
update customers set digits=right(customer_id,3);
select * from customers;
update customers set email=concat("user",digits,"@example.com") where email is null or email= '';
#Customers table--Phone number
select count(*) from customers;
update customers
set phone= 'unknown'
where phone is null or phone = '';
select phone from customers where phone="";
select * from customers;
alter table customers
drop column code,
drop column digits;
select * from customers;
# Orders table
# Orders table -- total_amount
select * from orders;
select count(*) from orders;
update orders set total_amount=null where total_amount='';
alter table orders modify total_amount decimal(10,2) null;
update orders set total_amount=(select round(avg(total_amount),2) from (select total_amount from orders
where total_amount is not null) as avg_table )  where total_amount is null;
alter table orders
drop column total_amount;
alter table orders add total_amount decimal(10,2) null;
UPDATE orders o
JOIN (
    SELECT order_id, SUM(line_total) AS total
    FROM order_items
    GROUP BY order_id
) oi ON o.order_id = oi.order_id
SET o.total_amount = oi.total
WHERE o.total_amount IS NULL;
delete from orders where total_amount is null;
UPDATE orders
SET order_datetime_ = STR_TO_DATE(order_datetime_, '%d-%m-%Y %H:%i:%s')
WHERE order_datetime_ IS NOT NULL;



# Order_items table -- payment_method
update orders set payment_method="Unknown" where payment_method is null or payment_method='';
select * from order_items;
update order_items set price_at_purchase=null where price_at_purchase='';
alter table order_items modify price_at_purchase decimal(10,2) null;
UPDATE order_items oi
JOIN (
    SELECT item_id, AVG(price_at_purchase) AS avg_price
    FROM order_items
    WHERE price_at_purchase IS NOT NULL 
    GROUP BY item_id
) a ON oi.item_id = a.item_id
JOIN items i ON oi.item_id = i.item_id
SET oi.price_at_purchase = IFNULL(a.avg_price, i.price)
WHERE oi.price_at_purchase IS NULL;
alter table order_items add Line_total decimal(10,2) null;
update order_items set line_total=quantity*price_at_purchase where line_total is null;

# Items table -- price
update items set category="Unknown" where category is null or category='';
select * from items;
update items set price=null where price='';
alter table items modify price decimal(10,2) null;
UPDATE items i
JOIN (
    SELECT item_id, ROUND(AVG(price_at_purchase), 2) AS avg_price
    FROM order_items
    WHERE price_at_purchase IS NOT NULL 
    GROUP BY item_id
) o ON i.item_id = o.item_id
SET i.price = o.avg_price
WHERE i.price IS NULL ;

# Delivery_Agents -- Phone
select * from delivery_agents;
update delivery_agents set phone="Missing" where phone is null or phone='';
update delivery_agents set zone="Unknown" where zone is null or phone='';

# Delivery log -- Delivery status
select * from delivery_log;
select minute(pickup_time) from delivery_log;
update delivery_log set delivery_status="Unknown" where delivery_status is null or delivery_status='';
update delivery_log set pickup_time_=null where delivery_status="failed";
update delivery_log set pickup_time_=null where delivery_status="in transit";



