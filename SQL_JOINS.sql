
-- JOINS

-- 1.INNER JOIN

-- order_ID, Customer_name, city and sales
SELECT
    orders.order_id,
    customers.Customer_Name,
    orders.Sales
    FROM orders
    INNER JOIN customers
    ON orders.Customer_ID = customers.Customer_ID;

-- customer_name, Region, sales and profit
SELECT
    customers.Customer_name,
    customers.Region,
    orders.Sales,
    orders.profit
    FROM customers
    INNER JOIN orders
    ON orders.Customer_ID = customers.Customer_ID;

-- 2. LEFT JOIN

-- order_ID, Customer_ID, Customer_Name, City and Sales
SELECT
    orders.Order_ID,
    customers.Customer_ID,
    customers.City,
    orders.Sales
    FROM orders
    LEFT JOIN customers
    on orders.Customer_ID = customers.Customer_ID;

-- Finding a problem with a left join

-- Which order have the invalid customers
SELECT
    orders.order_ID,
    orders.customer_ID,
    orders.Sales
    FROM orders
    LEFT JOIN customers
    on customers.customer_ID = orders.Customer_ID
    WHERE customers.Customer_Name IS NULL;


-- 3. RIGHT JOIN

-- Order_ID, Custoer_ID, Customer_Name, City and Sales.
SELECT
    orders.order_ID,
    customers.Customer_ID,
    customers.Customer_Name,
    customers.City,
    orders.Sales
    FROM orders
    RIGHT JOIN customers
    ON orders.Customer_ID = customers.Customer_ID;

-- Finding a inactive customers

-- Which customer has never ordered anything
SELECT
    customers.Customer_Name,
    customers.Customer_Id,
    customers.City,
    customers.Segment
    FROM orders
    RIGHT JOIN customers
    ON orders.Customer_ID = customers.Customer_ID
    WHERE orders.Order_ID IS NULL;