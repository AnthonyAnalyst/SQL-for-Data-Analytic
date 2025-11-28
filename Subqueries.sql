-- SUBQUERIES

-- 1. Which products cost more than the average price?

-- Step 1: Calculate average price (inner query)
-- Step 2: Find products above that average (outer query)

SELECT
    Product_Name,
    category,
    price
    FROM products
    WHERE Price > (SELECT AVG(Price)
    FROM products
    )
    ORDER BY Price DESC;



-- 2. Which orders had sales greater than the average order value?

SELECT
    Order_ID,
    Customer_ID,
    Sales
    FROM orders
    WHERE Sales >(SELECT AVG(Sales)
    FROM orders
    )
    ORDER BY Sales DESC;


-- Show customers from regions that have above-average total sales.

SELECT
Customer_Name,
City,
Region
FROM Customers
WHERE Region IN (
SELECT Region
FROM Orders
INNER JOIN Customers
ON Orders.Customer_ID = Customers.Customer_ID
GROUP BY Region
HAVING SUM(Sales) > (
SELECT AVG(Regional_Sales)
FROM (
SELECT SUM(Sales) AS Regional_Sales
FROM Orders
INNER JOIN Customers ON Orders.Customer_ID = Customers.Customer_ID
GROUP BY Region
) AS RegionTotals
)
);

-- For each product, show how much more expensive it is than the average.

-- Price Comparison to Average

SELECT
Product_Name,
Category,
Price,
(SELECT AVG(Price) FROM Products) AS Avg_Price,
Price - (SELECT AVG(Price) FROM Products) AS Price_Difference
FROM Products
ORDER BY Price_Difference DESC;

-- Customer Sales vs. Average Customer

SELECT
Customers.Customer_Name,
SUM(Orders.Sales) AS Total_Sales,
(SELECT AVG(Customer_Total)
FROM (SELECT SUM(Sales) AS Customer_Total
FROM Orders
GROUP BY Customer_ID) AS CustomerTotals
) AS Avg_Customer_Sales,
SUM(Orders.Sales) -
(SELECT AVG(Customer_Total)
FROM (SELECT SUM(Sales) AS Customer_Total
FROM Orders
GROUP BY Customer_ID) AS CustomerTotals
) AS Difference_From_Avg
FROM Orders
INNER JOIN Customers
ON Orders.Customer_ID = Customers.Customer_ID
GROUP BY Customers.Customer_ID, Customers.Customer_Name
ORDER BY Difference_From_Avg DESC;

-- FROM Clause Subqueries

-- "Who are our top 3 customers by sales, and what's their average order size?"
SELECT
Customer_Name,
Total_Sales,
Order_Count,
ROUND(Total_Sales / Order_Count, 2) AS Avg_Order_Size
FROM (
SELECT
Customers.Customer_Name,
SUM(Orders.Sales) AS Total_Sales,
COUNT(Orders.Order_ID) AS Order_Count
FROM Orders
INNER JOIN Customers
ON Orders.Customer_ID = Customers.Customer_ID
GROUP BY Customers.Customer_ID, Customers.Customer_Name
ORDER BY Total_Sales DESC
LIMIT 3
) AS TopCustomers;

-- Show me category-level statistics that I can then filter and sort.
SELECT
Category,
Total_Revenue,
Total_Profit,
ROUND((Total_Profit / Total_Revenue) * 100, 2) AS Profit_Margin_Percent
FROM (
SELECT
Products.Category,
SUM(Orders.Sales) AS Total_Revenue,
SUM(Orders.Profit) AS Total_Profit
FROM Orders
INNER JOIN Products
ON Orders.Product_ID = Products.Product_ID
GROUP BY Products.Category
) AS CategoryStats
WHERE Total_Profit > 100
ORDER BY Profit_Margin_Percent DESC;
-- Identifies your most profitable categories by margin percentage, not just absolute profit.


-- Find customers who have ordered products from multiple categories AND whose total spending is above average.
SELECT
Customers.Customer_Name,
COUNT(DISTINCT Products.Category) AS Categories_Purchased,
SUM(Orders.Sales) AS Total_Spending
FROM Orders
INNER JOIN Customers
ON Orders.Customer_ID = Customers.Customer_ID
INNER JOIN Products
ON Orders.Product_ID = Products.Product_ID
GROUP BY Customers.Customer_ID, Customers.Customer_Name
HAVING COUNT(DISTINCT Products.Category) >= 2
AND SUM(Orders.Sales) > (
SELECT AVG(Customer_Total)
FROM (
SELECT SUM(Sales) AS Customer_Total
FROM Orders
GROUP BY Customer_ID
) AS CustomerTotals
)
ORDER BY Total_Spending DESC;


-- Find all products that cost less than the average price in their category.
SELECT
P1.Product_Name,
P1.Category,
P1.Price
FROM Products P1
WHERE P1.Price < (
SELECT AVG(P2.Price)
FROM Products P2
WHERE P2.Category = P1.Category
)
ORDER BY P1.Category, P1.Price;

-- Show each customer's total sales alongside the overall average sales per customer.
SELECT
Customers.Customer_Name,
SUM(Orders.Sales) AS Customer_Total_Sales,
(SELECT AVG(Customer_Total)
FROM (SELECT SUM(Sales) AS Customer_Total
FROM Orders
GROUP BY Customer_ID) AS Totals
) AS Average_Sales_Per_Customer
FROM Orders
INNER JOIN Customers
ON Orders.Customer_ID = Customers.Customer_ID
GROUP BY Customers.Customer_ID, Customers.Customer_Name
ORDER BY Customer_Total_Sales DESC;

-- Create a potential revenue report showing every customer-category combination, but only include categories that have average prices above $100.

SELECT
Customers.Customer_Name,
CategoryAvg.Category,
CategoryAvg.Avg_Price
FROM Customers
CROSS JOIN (
SELECT
Category,
AVG(Price) AS Avg_Price
FROM Products
GROUP BY Category
HAVING AVG(Price) > 100
) AS CategoryAvg
ORDER BY Customers.Customer_Name, CategoryAvg.Avg_Price DESC;
