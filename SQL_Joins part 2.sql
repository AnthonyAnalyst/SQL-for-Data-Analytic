
-- FULL OUTER JOIN

SELECT
	Products.Product_ID,
	Products.Product_Name,
	Orders.Order_ID,
	Orders.Sales
	FROM Orders
	LEFT JOIN Products
	ON Orders.Product_ID = Products.Product_ID
UNION
SELECT
	Products.Product_ID,
	Products.Product_Name,
	Orders.Order_ID,
	Orders.Sales
	FROM Orders
	RIGHT JOIN Products
	ON Orders.Product_ID = Products.Product_ID;
    
-- CROSS JOIN

SELECT
	Customers.Customer_ID,
	Customers.Customer_Name,
	Products.Product_ID,
	Products.Product_Name,
	Products.Price
	FROM Customers
	CROSS JOIN Products;

-- If we convince every customer to buy every product category, what's our potential revenue

SELECT
	Customers.Region,
	Products.Category,
	COUNT(*) AS Possible_Sales,
	SUM(Products.Price) AS Potential_Revenue
	FROM Customers
	CROSS JOIN Products
	GROUP BY Customers.Region, Products.Category
	ORDER BY Potential_Revenue DESC;

-- Finding Gaps with CROSS JOIN

-- "Which customer-product combinations have NEVER resulted in a sale?"

SELECT
Customers.Customer_Name,
Products.Product_Name,
Products.Category
FROM Customers
CROSS JOIN Products
WHERE NOT EXISTS (
SELECT 1
	FROM Orders
	WHERE Orders.Customer_ID = Customers.Customer_ID
	AND Orders.Product_ID = Products.Product_ID
	)
	ORDER BY Customers.Customer_Name, Products.Category;
    
-- Create a list of all possible customer-product combinations for the Furniture category only,showing potential revenue.

SELECT
Customers.Customer_Name,
Products.Product_Name,
Products.Price
FROM Customers
CROSS JOIN Products
WHERE Products.Category = 'Furniture'
ORDER BY Customers.Customer_Name;


-- SELF-JOIN

SELECT
C1.Customer_Name AS Customer_1,
C2.Customer_Name AS Customer_2,
C1.City
FROM Customers C1
INNER JOIN Customers C2
ON C1.City = C2.City
AND C1.Customer_ID < C2.Customer_ID
ORDER BY C1.City;

-- Which products are priced within $100 of each other? (For bundle recommendations)

SELECT
P1.Product_Name AS Product_1,
P1.Price AS Price_1,
P2.Product_Name AS Product_2,
P2.Price AS Price_2,
ABS(P1.Price - P2.Price) AS Price_Difference
FROM Products P1
INNER JOIN Products P2
ON P1.Category = P2.Category
AND P1.Product_ID < P2.Product_ID
AND ABS(P1.Price - P2.Price) <= 100
ORDER BY Price_Difference;

-- Which orders were placed on the same day by different customers?

SELECT
O1.Order_ID AS Order_1,
O1.Customer_ID AS Customer_1,
O2.Order_ID AS Order_2,
O2.Customer_ID AS Customer_2,
O1.Order_Date
FROM Orders O1
INNER JOIN Orders O2
ON O1.Order_Date = O2.Order_Date
AND O1.Customer_ID <> O2.Customer_ID
AND O1.Order_ID < O2.Order_ID
ORDER BY O1.Order_Date;

-- Find all pairs of customers from the same region who have different segments (e.g.,Consumer and Corporate from the same region).

SELECT
C1.Customer_Name AS Customer_1,
C1.Segment AS Segment_1,
C2.Customer_Name AS Customer_2,
C2.Segment AS Segment_2,
C1.Region
FROM Customers C1
INNER JOIN Customers C2
ON C1.Region = C2.Region
AND C1.Segment <> C2.Segment
AND C1.Customer_ID < C2.Customer_ID
ORDER BY C1.Region;
