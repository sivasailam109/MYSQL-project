create database e_commerce;
drop database e_commerce;
use e_commerce;
select * from orders;
select * from payments;
select * from products;
select * from shipping;
select * from customers;

-- task 1--
-- Update loyalty points for customers based on age.
-- Hint : age <25 then add 10 loyalty points
-- age between 25 and 40 then add 20  loyalty points
-- otherwise add 5 loyalty points.

update customers
set loyalty_points = loyalty_points +
case
    when age <25 then 10
    when age between 25 and 40 then 20
    else 5
end;
select * from customers;

-- task 2 -- 
-- Get total order value per country and classify sales category.
-- •	Hint: (Sales category Criteria)
-- sum(order_value) >100000 then "High"
-- sum(order_Value) between 50000 and 100000 then "medium"
-- other wise Low

SELECT
    c.country,
    SUM(o.order_value) AS total_order_value,
    CASE
        WHEN SUM(o.order_value) > 100000 THEN 'High'
        WHEN SUM(o.order_value) BETWEEN 50000 AND 100000 THEN 'Medium'
        ELSE 'Low'
    END AS sales_category
FROM orders o 
join customers c
on o.customer_id = c.customer_id
GROUP BY c.country;

-- tack 3
-- Pivot total order quantity per payment method.
-- •	Hint:Payment_method = 'credit card" then add qty(Group) as Credit_card_qty
-- payment_method = 'paypal' then  add qty(Group) as pay_pal_qty
-- payment_method = 'cash' then add qty (group) as cash_qty.

select
sum(case when payment_method = 'credit card' then quantity else 0 end) as credit_card_qty,
sum(case when payment_method = 'paypal' then quantity else 0 end) as pay_pal_qty,
sum(case when payment_method = 'bank transfer' then quantity else 0 end) as bank_transfer_qty
from orders;

-- tack 4

select customer_id, total_order_value
from(
select
     customer_id,
     sum(order_value) as total_order_value,
	 rank() over (order by sum(order_value) desc) as rnk
	from orders
    group by customer_id
    ) ranked_customers
    where rnk <=3;
    
    -- task 5
select 
product_id,
sum(quantity) as total_quantity
from orders
group by product_id
having sum(quantity) >(select avg(quantity) from orders);

-- task 6

DELIMITER $$
CREATE PROCEDURE get_orders_by_customer_v2 (
    IN p_customer_id INT
)
BEGIN
    SELECT *
    FROM orders
    WHERE customer_id = p_customer_id;
END $$
DELIMITER ;
call get_orders_by_customer_v2(101);

-- task 7

drop procedure if exists get_customer_total_spending;
DELIMITER $$

CREATE PROCEDURE get_customer_total_spending (
    IN p_customer_id INT,
    OUT p_total_spending DECIMAL(10,2)
)
BEGIN
    SELECT coalesce(sum(order_value),0)
    INTO p_total_spending
    FROM orders
    WHERE customer_id = p_customer_id;
END $$

DELIMITER ;
SET @total_spending = 0;
CALL get_customer_total_spending(1, @total_spending);
SELECT @total_spending AS total_spending;


-- task 8

DROP TRIGGER IF EXISTS before_insert_loyalty_points;

DELIMITER $$

CREATE TRIGGER before_insert_loyalty_points
BEFORE INSERT ON customers
FOR EACH ROW
BEGIN
    IF NEW.loyalty_points IS NULL THEN
        SET NEW.loyalty_points = 0;
    END IF;
END $$

DELIMITER ;
INSERT INTO customers (customer_id, customer_name, age, loyalty_points)
VALUES (101, 'Arun', 28, NULL);
SELECT customer_id, customer_name, age, loyalty_points
FROM customers
WHERE customer_id = 101;

-- task 9

DROP TRIGGER IF EXISTS after_insert_update_stock;
DELIMITER $$

CREATE TRIGGER after_insert_update_stock
AFTER INSERT ON orders
FOR EACH ROW
BEGIN
    UPDATE products
    SET available_quantity = available_quantity - NEW.quantity
    WHERE product_id = NEW.product_id;
END $$

DELIMITER ;
SELECT product_id, product_name, available_quantity
FROM products;












