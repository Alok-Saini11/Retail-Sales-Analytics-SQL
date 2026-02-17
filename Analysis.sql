use sales_analytics;

-- PRODUCT & INVENTORY
-- 01.Show all products with their category name.
select
p.product_id,
p.product_name,
c.category_name from products p
join categories c
on p.category_id = c.category_id;

-- 02.Show store-wise total available stock
select s.store_name,
i.stock_quantity from stores s
join inventory i
on i.store_id = s.store_id;

-- 03.Find products whose stock is less than 10 in any store.
select p.product_name,
i.stock_quantity from products p
join inventory i
on p.product_id = i.product_id
where i.stock_quantity < 10;

-- 04.Find top 5 most expensive products in each category. (use window function)
SELECT
    category_name,
    product_id,
    product_name,
    price
FROM (
    SELECT
        c.category_name,
        p.product_id,
        p.product_name,
        p.price,
        DENSE_RANK() OVER (
            PARTITION BY p.category_id
            ORDER BY p.price DESC
        ) AS rnk
    FROM products p
    JOIN categories c
        ON p.category_id = c.category_id
) ranked_products
WHERE rnk <= 5
ORDER BY category_name, price DESC;

-- SALES & ORDERS
-- 05.Show total number of orders per store.
select s.store_name,
count(order_id) as total_orders
from stores s
join orders o
on s.store_id = o.store_id
group by s.store_id,s.store_name;

-- 06.Show total revenue per store.
select store_name, sum(quantity * unit_price) as total_revenue from stores
       join orders o
       on stores.store_id = o.store_id
       JOIN order_items oi
       ON o.order_id = oi.order_id
       GROUP BY stores.store_id, stores.store_name
       ORDER BY
       total_revenue DESC;
       
--- 7. Find total items sold for each product.
       select product_name, sum(o.quantity)
       from products
       join order_items o
       on products.product_id = o.product_id
       group by product_name
       
--- 8. Find customers who have placed more than 5 orders
       select customer_name, count(order_id)
       from customers
       join orders
       on customers.customer_id = orders.customer_id
       group by customer_name
       having count(order_id) > 5;
       

--- Analytics (Intermediate level)
--- 9. Show monthly sales amount for each store.
SELECT 
    o.store_id,
    YEAR(o.order_date) AS year,
    MONTH(o.order_date) AS month,
    SUM(oi.quantity * oi.price) AS monthly_sales_amount
FROM orders o
JOIN order_items oi
    ON o.order_id = oi.order_id
GROUP BY 
    o.store_id,
    YEAR(o.order_date),
    MONTH(o.order_date)
ORDER BY 
    o.store_id, year, month;
       
--- 10. Find the best-selling product in each store. (window function required)
SELECT 
    store_id,
    product_id,
    total_quantity
FROM (
    SELECT 
        o.store_id,
        oi.product_id,
        SUM(oi.quantity) AS total_quantity,
        RANK() OVER (
            PARTITION BY o.store_id
            ORDER BY SUM(oi.quantity) DESC
        ) AS rnk
    FROM orders o
    JOIN order_items oi
        ON o.order_id = oi.order_id
    GROUP BY 
        o.store_id,
        oi.product_id
) ranked_products
WHERE rnk = 1;

--- 11. Show top 3 customers by total purchase amount.
        SELECT c.customer_name,
        SUM(oi.quantity * oi.unit_price) AS total_purchase
        FROM customers c
        JOIN orders o
        ON c.customer_id = o.customer_id
        JOIN order_items oi
        ON o.order_id = oi.order_id
        GROUP BY c.customer_id,c.customer_name
        ORDER BY
        total_purchase DESC
        LIMIT 3;

--- 12. Find categories that generate more than 30% of total revenue.
		SELECT c.category_name, SUM(oi.quantity * oi.unit_price) AS category_revenue,
		ROUND(
        SUM(oi.quantity * oi.unit_price) * 100.0 /
        (SELECT SUM(quantity * unit_price) FROM order_items),
        2) AS revenue_percentage
		FROM order_items oi
		JOIN products p
        ON oi.product_id = p.product_id
        JOIN categories c
        ON p.category_id = c.category_id
        GROUP BY
        c.category_id,
        c.category_name
        HAVING revenue_percentage > 30;

    
--- Business Queries
--- 13. Find products that were never sold.
	    SELECT  p.product_name, o.product_id
        from products p
        left Join order_items o
        on p.product_id = o.product_id
        WHERE o.product_id IS NULL;
       
--- 14. Find customers who purchased from more than one store.
	SELECT c.customer_name,Count(Distinct o.store_id) 
    from customers c
    Join orders o
    on c.customer_id = o.customer_id
    group by c.customer_name
    having count(distinct o.store_id) > 1;

--- 15. Find orders where payment is missing.
	    Select * from orders o
		LEFT JOIN payments p
		ON o.order_id = p.order_id
        WHERE p.order_id IS NULL;
        
--- Performance / Ranking
--- 16. Rank products by total revenue within their category.
        SELECT 
    c.category_name,
    p.product_name,
    SUM(oi.quantity * oi.unit_price) AS total_revenue,
    RANK() OVER (
        PARTITION BY c.category_name
        ORDER BY SUM(oi.quantity * oi.unit_price) DESC
    ) AS product_rank
    FROM order_items oi
JOIN products p 
    ON oi.product_id = p.product_id
JOIN categories c
    ON p.category_id = c.category_id
GROUP BY 
    c.category_name,
    p.product_name;

--- 17. Show running total of store revenue by order date.
        SELECT
    s.store_name,
    o.order_date,
    SUM(oi.quantity * oi.unit_price) AS daily_revenue,
    SUM(SUM(oi.quantity * oi.unit_price)) 
    OVER (PARTITION BY s.store_id 
    ORDER BY o.order_date) AS running_total
    FROM orders o
    JOIN order_items oi
    ON o.order_id = oi.order_id
    JOIN stores s
    ON o.store_id = s.store_id
    GROUP BY 
    s.store_id,
    s.store_name,
    o.order_date;

--- Real-world scenario queries
--- 18. If a product is sold, reduce inventory stock accordingly. (write SQL transaction)
        START TRANSACTION;
        UPDATE inventory
        SET stock_quantity = stock_quantity - 2
        WHERE product_id = 5;
        COMMIT;

--- 19. Create a view for store daily sales summary.
		CREATE VIEW store_daily_sales AS
        SELECT s.store_id, s.store_name, o.order_date,
        SUM(oi.quantity * oi.unit_price) AS total_sales
        FROM orders o
        JOIN order_items oi
        ON o.order_id = oi.order_id
        JOIN stores s
        ON o.store_id = s.store_id
        GROUP BY s.store_id, s.store_name, o.order_date;
        SELECT * FROM store_daily_sales;

--- 20. Create an index for improving product search by name.
        CREATE INDEX idx_product_name
        ON products(product_name);


