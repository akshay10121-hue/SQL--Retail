CREATE DATABASE IF NOT EXISTS project2;
USE project2;
SET GLOBAL local_infile = 1;

CREATE TABLE product_category (
    product_category_name VARCHAR(100),
    product_category_name_english VARCHAR(100) primary key
);

CREATE TABLE customers (
    customer_id VARCHAR(50) PRIMARY KEY,
    customer_unique_id VARCHAR(50),
    customer_zip_code_prefix INT,
    customer_city VARCHAR(100),
    customer_state CHAR(2)
);

CREATE TABLE geolocation (
    geolocation_zip_code_prefix INT,
    geolocation_lat DOUBLE,
    geolocation_lng DOUBLE,
    geolocation_city VARCHAR(100),
    geolocation_state CHAR(2)
);

CREATE TABLE sellers (
    seller_id VARCHAR(50) PRIMARY KEY,
    seller_zip_code_prefix INT,
    seller_city VARCHAR(100),
    seller_state CHAR(2)
);

CREATE TABLE products (
    product_id VARCHAR(50) PRIMARY KEY,
    product_category_name VARCHAR(100),
    product_name_lenght INT,
    product_description_lenght INT,
    product_photos_qty INT,
    product_weight_g INT,
    product_length_cm INT,
    product_height_cm INT,
    product_width_cm INT
);

CREATE TABLE orders (
    order_id VARCHAR(50) PRIMARY KEY,
    customer_id VARCHAR(50),
    order_status VARCHAR(20),
    order_purchase_timestamp DATETIME,
    order_approved_at DATETIME,
    order_delivered_carrier_date DATETIME,
    order_delivered_customer_date DATETIME,
    order_estimated_delivery_date DATETIME
);

CREATE TABLE order_items (
    order_id VARCHAR(50),
    order_item_id INT,
    product_id VARCHAR(50),
    seller_id VARCHAR(50),
    shipping_limit_date DATE,
    shipping_limit_time TIME,
    price DECIMAL(10,2),
    freight_value DECIMAL(10,2),
    PRIMARY KEY (order_id, order_item_id)
);

CREATE TABLE order_payments (
    order_id VARCHAR(50),
    payment_sequential INT,
    payment_type VARCHAR(30),
    payment_installments INT,
    payment_value DECIMAL(10,2),
    PRIMARY KEY (order_id, payment_sequential)
);

CREATE TABLE order_reviews (
    review_id VARCHAR(50),
    order_id VARCHAR(50),
    review_score INT,
    review_comment_title VARCHAR(255),
    review_comment_message TEXT,
    review_creation_date DATETIME,
    review_answer_timestamp DATETIME,
    PRIMARY KEY (review_id, order_id)
);

LOAD DATA LOCAL INFILE 'D:/SQL Project/archive/product_category_name_translation.csv'
INTO TABLE product_category
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES;

LOAD DATA LOCAL INFILE 'D:/SQL Project/archive/olist_customers_dataset.csv'
INTO TABLE customers
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES;

LOAD DATA LOCAL INFILE 'D:/SQL Project/archive/olist_geolocation_dataset.csv'
INTO TABLE geolocation
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES;

LOAD DATA LOCAL INFILE 'D:/SQL Project/archive/olist_sellers_dataset.csv'
INTO TABLE sellers
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES;

LOAD DATA LOCAL INFILE 'D:/SQL Project/archive/olist_products_dataset.csv'
INTO TABLE products
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(product_id, @a, @b, @c, @d, @e, @f, @g, @h)
SET product_category_name = NULLIF(@a, ''),
    product_name_lenght = NULLIF(@b, ''),
    product_description_lenght = NULLIF(@c, ''),
    product_photos_qty = NULLIF(@d, ''),
    product_weight_g = NULLIF(@e, ''),
    product_length_cm = NULLIF(@f, ''),
    product_height_cm = NULLIF(@g, ''),
    product_width_cm = NULLIF(@h, '');

LOAD DATA LOCAL INFILE 'D:/SQL Project/archive/olist_orders_dataset.csv'
INTO TABLE orders
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(order_id, customer_id, order_status, @a, @b, @c, @d, @e)
SET order_purchase_timestamp = STR_TO_DATE(NULLIF(@a, ''), '%d-%m-%Y %H:%i'),
    order_approved_at = STR_TO_DATE(NULLIF(@b, ''), '%d-%m-%Y %H:%i'),
    order_delivered_carrier_date = STR_TO_DATE(NULLIF(@c, ''), '%d-%m-%Y %H:%i'),
    order_delivered_customer_date = STR_TO_DATE(NULLIF(@d, ''), '%d-%m-%Y %H:%i'),
    order_estimated_delivery_date = STR_TO_DATE(NULLIF(@e, ''), '%d-%m-%Y %H:%i');

LOAD DATA LOCAL INFILE 'D:/SQL Project/archive/olist_order_items_dataset.csv'
INTO TABLE order_items
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(order_id, order_item_id, product_id, seller_id, @a, @b, price, freight_value)
SET shipping_limit_date = STR_TO_DATE(@a, '%d-%m-%Y'),
    shipping_limit_time = STR_TO_DATE(@b, '%H:%i');

LOAD DATA LOCAL INFILE 'D:/SQL Project/archive/olist_order_payments_dataset.csv'
INTO TABLE order_payments
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES;

LOAD DATA LOCAL INFILE 'D:/SQL Project/archive/olist_order_reviews_dataset.csv'
INTO TABLE order_reviews
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' ESCAPED BY ''
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(review_id, order_id, review_score, @a, @b, @c, @d)
SET review_comment_title = NULLIF(@a, ''),
    review_comment_message = NULLIF(@b, ''),
    review_creation_date = STR_TO_DATE(@c, '%d-%m-%Y %H:%i'),
    review_answer_timestamp = STR_TO_DATE(@d, '%d-%m-%Y %H:%i');
    
ALTER TABLE orders
    ADD FOREIGN KEY (customer_id) REFERENCES customers(customer_id);

ALTER TABLE order_items
    ADD FOREIGN KEY (order_id)   REFERENCES orders(order_id),
    ADD FOREIGN KEY (product_id) REFERENCES products(product_id),
    ADD FOREIGN KEY (seller_id)  REFERENCES sellers(seller_id);

ALTER TABLE order_payments
    ADD FOREIGN KEY (order_id) REFERENCES orders(order_id);

ALTER TABLE order_reviews
    ADD FOREIGN KEY (order_id) REFERENCES orders(order_id);
    
ALTER TABLE product_category
    ADD FOREIGN KEY (product_category_name)
    REFERENCES product(product_category_name);

select * from order_payments;


-------------- null values ------------------------------

select * from orders;

select * from orders
	where order_id is null
    or customer_id is null
    or order_status is null
    or order_purchase_timestamp is null
    or order_approved_at is null
    or order_delivered_carrier_date is null;

----------------------------------------------------------------

select extract(year from order_purchase_timestamp) as year, count(order_id) from orders
group by year;

-----------------------------------------------------------------

SELECT customer_id,
       MIN(TIMESTAMPDIFF(HOUR, order_purchase_timestamp, order_delivered_customer_date)) AS min_hours,
       MAX(TIMESTAMPDIFF(HOUR, order_purchase_timestamp, order_delivered_customer_date)) AS max_hours
FROM orders
WHERE order_delivered_customer_date IS NOT NULL
GROUP BY customer_id;

--------------------------------------------------------------------

-- How many orders are in each order_status?

select order_status, count(order_status) from orders
group by order_status;

-- How many orders were placed in each year and month? (Order by year, then month.)

select extract(year from order_purchase_timestamp) as year, 
	extract(month from order_purchase_timestamp) as month, count(order_purchase_timestamp) 
    from orders
    group by year, month
    order by year, month;

-- How many customers are there in each state? Show the top 5 states.

select customer_state, count(customer_state) from customers
group by customer_state
order by count(customer_state)  desc
limit 5;

-- What are the average, minimum and maximum price in order_items?

select * from order_items;
select avg(price), max(price), min(price) from order_items;

-- How many sellers are there in each state?

select seller_state, count(distinct seller_id) from sellers
group by seller_state;

-- How many products have no category (NULL)?

select count(product_id) from products
where product_category_name is null;


-- 7. What are the top 10 product categories by number of items sold? (Show the English name.)

SELECT product_category.product_category_name_english, COUNT(*) AS items_sold
FROM order_items
JOIN products
  ON order_items.product_id = products.product_id
JOIN product_category
  ON products.product_category_name = product_category.product_category_name
GROUP BY product_category.product_category_name_english
ORDER BY items_sold DESC
LIMIT 10;

-- 8. What is the total revenue (price) per seller? Show the top 10 sellers.

select * from order_payments;

select seller_id, sum(price) as total from order_items
group by seller_id
order by total desc
limit 10;

-- 9. What is the total payment value for each payment_type?

select payment_type, sum(payment_value) as total from order_payments
group by payment_type;

-- 10. Which 5 customer cities placed the most orders?

select customers.customer_city, count(orders.order_id) as orders_numbers from customers
join orders
on customers.customer_id = orders.customer_id
group by customers.customer_city
order by orders_numbers desc
limit 5;

-- 11. What is the average review score for each product category?

select * from order_reviews;

select product_category.product_category_name, avg(order_reviews.review_score) as average from order_reviews
join order_items
on order_reviews.order_id = order_items.order_id
join products
on order_items.product_id = products.product_id
join product_category
on products.product_category_name = product_category.product_category_name
 group by product_category.product_category_name
	order by average desc;
	
-- 12. How many orders were delivered later than their order_estimated_delivery_date?

select * from orders;

Select count(order_id) as late_orders from orders
where order_delivered_customer_date > order_estimated_delivery_date;

-- 13. What is the average delivery time in days (purchase to delivered to customer)?

select avg(timestampdiff(hour,order_purchase_timestamp , order_delivered_customer_date)/24) from orders
where order_delivered_customer_date is not null;

select avg(datediff(order_purchase_timestamp,order_delivered_customer_date)) as diff from orders
where order_delivered_customer_date is not null;

-- 14. What is the average delivery time in days per customer state?

select customers.customer_state, avg(timestampdiff(hour, orders.order_delivered_customer_date, orders.order_purchase_timestamp)) as avg_time from customers
join orders
	on customers.customer_id = orders.customer_id
    where orders.order_delivered_customer_date is not null
    group by customers.customer_state
    order by avg_time;
    
-- 15. Which month of which year had the highest total sales?

select extract(year from orders.order_purchase_timestamp) as year, extract(month from orders.order_purchase_timestamp) as month, 
	sum(order_items.price) as total from orders
    join order_items
    on orders.order_id = order_items.order_id
group by year, month
order by total desc
limit 1;

-- 16. How many orders are placed on each day of the week? (Use DAYNAME().)

select dayname(order_purchase_timestamp) as day, count(order_id) from orders
group by day
order by count(order_id) desc;

-- 17. At which hour of the day are the most orders placed?

select extract(hour from order_purchase_timestamp) as hour, count(order_id) as No_of_orders from orders
group by hour
order by No_of_orders desc
limit 1;

-- 18. Which customers (customer_unique_id) placed more than one order? How many of them are there?

use project2;
select * from orders;

select count(*) from
(
select customers.customer_unique_id, count(orders.order_id) from customers
join orders
on customers.customer_id = orders.customer_id
group by customers.customer_unique_id
having count(orders.order_id) > 1
) as repeat_customers;

-- 19. What percentage of orders were paid in installments (payment_installments > 1)?

select * from order_payments;

select count(distinct case when payment_installments > 1 then order_id end) as installment_orders,
	count(distinct order_id) as total_payments,
    round(count(distinct case when payment_installments > 1 then order_id end) * 100 / count(distinct order_id),2) as percentage
    from order_payments;
                     
                     -- or --
                     
SELECT ROUND(SUM(payment_installments > 1) * 100 / COUNT(*), 2) AS percentage
FROM order_payments;

-- 20. For each seller, what is the average review score of their orders? Show only sellers with at least 50 orders.

select order_items.seller_id, avg(order_reviews.review_score) as avg_score, count(distinct order_items.order_id) from order_items
join order_reviews
on order_items.order_id = order_reviews.order_id 
group by order_items.seller_id
having count(distinct order_items.order_id) >= 50
order by avg_score desc
;

-- 21. Which orders have more than one item, and what is the average number of items per order?

select * from order_items;

select sum(total_items>1) as multi_items,
	avg(total_items) as avg_items
    from 
    (
select order_id, count(*) as total_items from order_items
group by order_id
	) as list;

-- 22. What is the average freight value as a percentage of price, per product category?

select products.product_category_name, round(avg(order_items.freight_value * 100 / order_items.price),2) as avg from order_items
join products
on order_items.product_id = products.product_id
group by products.product_category_name;

-- 23. Rank the product categories by revenue within each year. (Use RANK() or DENSE_RANK() with PARTITION BY.)

select year(orders.order_purchase_timestamp) as year, products.product_category_name, sum(order_items.price) as Revenue, 
	rank() over (partition by year(order_purchase_timestamp) order by sum(order_items.price) desc) as category_rank 
    from products
    join order_items
    on products.product_id = order_items.product_id
    join orders
    on order_items.order_id = orders.order_id
    group by year(orders.order_purchase_timestamp), products.product_category_name
    ORDER BY year, category_rank;
    
-- 24. Show a running total of monthly revenue. (Use SUM() OVER (ORDER BY ...).)

select year(orders.order_purchase_timestamp) as year, month(orders.order_purchase_timestamp) as month, 
sum(order_items.price) as revenue,
	sum(sum(order_items.price)) over (order by year(orders.order_purchase_timestamp), 
								month(orders.order_purchase_timestamp)) as running_total
    from orders
    join order_items
    on orders.order_id = order_items.order_id
    group by year(orders.order_purchase_timestamp), month(orders.order_purchase_timestamp)
    order by year, month;

-- 25. For each month, show the revenue and the percentage change from the previous month. (Use LAG().)

select year(orders.order_purchase_timestamp) as year, 
			month(orders.order_purchase_timestamp) as month, 
				sum(order_items.price) as revenue, 
				Round((sum(order_items.price) - lag(sum(order_items.price)) over (order by year(orders.order_purchase_timestamp), 
				month(orders.order_purchase_timestamp))) * 100 / lag(sum(order_items.price)) over (order by year(orders.order_purchase_timestamp), 
				month(orders.order_purchase_timestamp)),2)
				as percentage_change
from orders
join order_items
on orders.order_id = order_items.order_id
group by year(orders.order_purchase_timestamp), month(orders.order_purchase_timestamp)
order by year, month;

-- 26. Find the top 3 sellers in each state by revenue.

select state, seller, revenue, seller_Rank
from (
select sellers.seller_state as state, sellers.seller_id as seller, sum(order_items.price) as revenue, 
	rank() over (partition by sellers.seller_state order by sum(order_items.price) desc) as seller_Rank 
from sellers
join order_items
on sellers.seller_id = order_items.seller_id
group by sellers.seller_state, sellers.seller_id
) as ranked_sellers
where seller_rank <=3
order by state, seller_rank;

use project2;

-- Level 6: Subqueries and CTEs

-- 27. Which sellers have total revenue above the average seller revenue?

select * from order_items;

select seller_id, sum(price) as total_revenue from order_items
group by seller_id
having total_revenue > (select avg(seller_total)
	from(
		select sum(price) as seller_total 
		from order_items
        group by seller_id
        ) as seller_total
	)
order by total_revenue desc;
    
-- 28. Find all orders whose total value (items + freight) is above the average order value. How many are there?

select count(*) as orders_above_average from
(
select order_id, sum(price + freight_value) as total_value from order_items
group by order_id
) as order_totals
where total_value > (
				select avg(order_value) from (select sum(price + freight_value) as order_value from order_items
						group by order_id
                        ) as orders_total_again);

-- 29. find the customer states whose average delivery time is above the overall average delivery time.

select * from orders;

select customers.customer_state as state_name, 
	Round(avg(timestampdiff(hour,orders.order_purchase_timestamp, orders.order_delivered_customer_date)) /24,2) as avg_delivery_time
        from orders
        join customers
		on orders.customer_id = customers.customer_id
        where orders.order_purchase_timestamp is not null
        group by customers.customer_state
        having avg(timestampdiff(hour,orders.order_purchase_timestamp, orders.order_delivered_customer_date) /24) > (
					SELECT AVG(TIMESTAMPDIFF(HOUR, order_purchase_timestamp, order_delivered_customer_date)) / 24
    FROM orders
    WHERE order_delivered_customer_date IS NOT NULL
)
ORDER BY avg_delivery_time;

-- 30. Which product categories have an average review score below the overall average review score?

use project2;

select products.product_category_name as category, avg(order_reviews.review_score) as avg_score from order_reviews
	join order_items
	on  order_reviews.order_id = order_items.order_id
	join products
	on order_items.product_id = products.product_id
		where order_reviews.review_score is not null
        group by products.product_category_name
	having avg_score < (select avg(order_reviews.review_score) from order_reviews
    where order_reviews.review_score is not null
    );

-- 31. List the customers (customer_unique_id) whose total spend is in the top 1% of all customers.

select customer, top_1
from (
select customers.customer_unique_id as customer, sum(order_items.price) as top_1, 
	ntile(100) over (order by sum(order_items.price) desc) as spent_group from customers
     join orders
	 on customers.customer_id = orders.customer_id
     join order_items
	 on orders.order_id = order_items.order_id
	 group by customers.customer_unique_id
	 ) as ranked_customers
     where spent_group = 1
     order by top_1 desc
     ;
 
-- Level 7: Advanced window functions

-- 32. For each month, show revenue and the 3-month moving average of revenue (AVG() OVER (ROWS BETWEEN ...)).

select * from order_payments;

select year(orders.order_purchase_timestamp) as year, 
		month(orders.order_purchase_timestamp) as month,
			sum(order_payments.payment_value) as revenue,
				round(avg(sum(order_payments.payment_value)) over (order by year(orders.order_purchase_timestamp), month(orders.order_purchase_timestamp)
							rows between 2 preceding and current row), 2) as moving_avg_3m
	from orders
    join order_payments
    on orders.order_id = order_payments.order_id
    group by year(orders.order_purchase_timestamp), month(orders.order_purchase_timestamp)
    order by year, month;


-- 33. For each seller, show their orders by purchase date with the number of days since their previous order (LAG()).

select seller, orders, purchase_date,
		datediff(purchase_date, lag(purchase_date) over (partition by seller order by purchase_date, orders))
			as days_since_previous_order
from(
select distinct order_items.seller_id as seller, order_items.order_id as orders, 
			                date(orders.order_purchase_timestamp) as purchase_date from orders
			join order_items
			on orders.order_id = order_items.order_id
            ) as sellers_orders
order by seller, orders, purchase_date;

-- 34. Split customers into 4 spending groups (quartiles) with NTILE(4), and show the number of customers and average spend in each group.

select spent_group,count(*) as customers, avg(total_spent) as avg
from
	(
select customers.customer_unique_id as customer, sum(order_items.price) as total_spent,
		ntile(4) over (order by sum(order_items.price) desc) as spent_group from order_items
	join orders
    on order_items.order_id = orders.order_id
    join customers
    on orders.customer_id = customers.customer_id
    group by customers.customer_unique_id
    ) as avg_spent_per_grp
    group by spent_group
    order by spent_group;
    
-- 35. For each product category, find the single best-selling month by revenue (rank inside a CTE, then keep rank 1).

select category, year, month, revenue, top_month
from (
select products.product_category_name as category, year(orders.order_purchase_timestamp) as year,
		month(orders.order_purchase_timestamp) as month, sum(order_items.price) as revenue, 
        rank() over (partition by products.product_category_name order by sum(order_items.price) desc) as top_month
        from order_items
	join orders
    on order_items.order_id = orders.order_id
    join products
	on order_items.product_id = products.product_id
    group by products.product_category_name, year(orders.order_purchase_timestamp), month(orders.order_purchase_timestamp)
    ) as best_selling_month
    where top_month = 1
        order by category;

-- 36. For each customer with more than one order, show the number of days between their first and second order (ROW_NUMBER() with a self-join or LAG()).

select customer, no_of_days
from (
select customers.customer_unique_id as customer, row_number() over (partition by customers.customer_unique_id order by orders.order_id, orders.order_purchase_timestamp) 
								as orders,
		datediff(orders.order_purchase_timestamp, lag(orders.order_purchase_timestamp) 
				over ( partition by customers.customer_unique_id order by orders.order_purchase_timestamp, orders.order_id)) as no_of_days
				from orders
	join customers
    on orders.customer_id = customers.customer_id
    ) as difference
    where orders > 1
    order by no_of_days desc;

-- Level 8: Business analysis

-- 37. Using CASE WHEN, group orders as “On time”, “1-7 days late”, “8-14 days late” and “15+ days late”. Show the count and percentage of each group.

use project2;

select status, count(status) as count, count(status) * 100 / (select count(*) from orders 
			where order_delivered_customer_date	is not null) as percentage
from (
select order_id as orders, 
		case
			when datediff(order_delivered_customer_date, order_estimated_delivery_date) <= 0 then 'on time'
			when datediff(order_delivered_customer_date, order_estimated_delivery_date) <= 7 then '1-7 days late'
			when datediff(order_delivered_customer_date, order_estimated_delivery_date) <= 14 then '8-14 days late'
			else '15+ days late'
		end as status
	from orders
    where order_delivered_customer_date is not null
) as group_order
group by status
order by count desc;

-- 38. What percentage of total revenue comes from the top 10% of sellers? (Pareto 80/20 check.)

select count(*) as top_sellers, sum(revenue) as total_revenue, sum(revenue) * 100 / (select sum(price) from order_items) as total_payments
from (
select seller_id as seller, sum(price) as revenue,
ntile(10) over (order by sum(price) desc) as seller_group from order_items
group by seller_id
) as ranked_group
where seller_group = 1;

-- 39. Build a repeat-purchase view: of all customers who ordered in 2017, what percentage ordered again in 2018?

use project2;

select count(*) as customer_2017, 
		sum(ordered_2018) as ordered_again_in_2018,
			sum(ordered_2018) * 100 / count(*) as percentage
from (
select customers.customer_unique_id as customer, max(year(orders.order_purchase_timestamp) = 2018) as ordered_2018 from orders
	join customers
	on orders.customer_id = customers.customer_id
 group by customers.customer_unique_id
 having max(year(orders.order_purchase_timestamp) = 2017) = 1
 ) as counted;
 
-- 40. Compare the average review score for on-time vs late orders. Does lateness affect the rating?

select order_status,count(*) as reviews, avg(review_score) as avg_score
from (
select order_reviews.review_score as review_score, 	
			case	
				when datediff(order_delivered_customer_date,order_estimated_delivery_date) <= 0 then 'on time'
                else 'late order'
			end as order_status
                from order_reviews
	join orders
    on order_reviews.order_id = orders.order_id
    )as scores
    group by order_status
    order by avg_score desc;

-- 41. For each customer state, show total revenue, number of orders, average order value, and its revenue rank among all states, in one query.

select customers.customer_state as state, sum(price) as revenue, 
		count(distinct orders.order_id) as total_orders,
        sum(order_items.price) / count(distinct orders.order_id) as avg_order_value,
			rank() over (order by sum(order_items.price)desc) as revenue_rank from customers
JOIN orders
  ON customers.customer_id = orders.customer_id
JOIN order_items
  ON orders.order_id = order_items.order_id
	group by customers.customer_state
    order by revenue_rank;
    
