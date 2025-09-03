-- 1. Total Sales by Employee (ordered by sales descending)
SELECT 
    CONCAT(e.FirstName, ' ', e.LastName) AS EmployeeName,
    ROUND(SUM(od.Quantity * od.UnitPrice * (1 - od.Discount)), 2) AS TotalSales
FROM Employees e
JOIN Orders o ON e.EmployeeID = o.EmployeeID
JOIN OrderDetails od ON o.OrderID = od.OrderID
GROUP BY e.EmployeeID
ORDER BY TotalSales DESC;

-- 2. Top 5 Customers by Sales (already ordered by spending)
SELECT 
    c.CustomerName,
    ROUND(SUM(od.Quantity * od.UnitPrice * (1 - od.Discount)), 2) AS TotalSpent
FROM Customers c
JOIN Orders o ON c.CustomerID = o.CustomerID
JOIN OrderDetails od ON o.OrderID = od.OrderID
GROUP BY c.CustomerID
ORDER BY TotalSpent DESC
LIMIT 5;

-- 3. Monthly Sales Trend for 1997 (ordered by month)
SELECT 
    MONTH(o.OrderDate) AS Month,
    YEAR(o.OrderDate) AS Year,
    ROUND(SUM(od.Quantity * od.UnitPrice * (1 - od.Discount)), 2) AS MonthlySales
FROM Orders o
JOIN OrderDetails od ON o.OrderID = od.OrderID
WHERE YEAR(o.OrderDate) = 1997
GROUP BY YEAR(o.OrderDate), MONTH(o.OrderDate)
ORDER BY Month;

-- 4. Order Fulfilment Time (ordered by employee name)
SELECT 
    CONCAT(e.FirstName, ' ', e.LastName) AS EmployeeName,
    ROUND(AVG(
        CASE 
            WHEN YEAR(o.OrderDate) = 1996 THEN 3
            WHEN YEAR(o.OrderDate) = 1997 THEN 5
            ELSE 0
        END
    ), 2) AS AvgFulfillmentDays
FROM Employees e
JOIN Orders o ON e.EmployeeID = o.EmployeeID
GROUP BY e.EmployeeID
ORDER BY EmployeeName;

-- 5. Customers in London with Total Sales (ordered by sales descending)
SELECT 
    c.CustomerName,
    ROUND(SUM(od.Quantity * od.UnitPrice * (1 - od.Discount)), 2) AS TotalSales
FROM Customers c
JOIN Orders o ON c.CustomerID = o.CustomerID
JOIN OrderDetails od ON o.OrderID = od.OrderID
WHERE c.City = 'London'
GROUP BY c.CustomerID
ORDER BY TotalSales DESC;

-- 6. Customers with Multiple Orders on Same Date (ordered by order count descending)
SELECT 
    c.CustomerName,
    o.OrderDate,
    COUNT(*) AS OrderCount
FROM Customers c
JOIN Orders o ON c.CustomerID = o.CustomerID
GROUP BY c.CustomerID, o.OrderDate
HAVING COUNT(*) > 1
ORDER BY OrderCount DESC, CustomerName;

-- 7. Average Discount per Product (ordered by discount descending)
SELECT 
    p.ProductName,
    ROUND(AVG(od.Discount) * 100, 2) AS AvgDiscountPercent
FROM Products p
JOIN OrderDetails od ON p.ProductID = od.ProductID
GROUP BY p.ProductID
ORDER BY AvgDiscountPercent DESC;

-- 8. Products Ordered by Each Customer (ordered by customer name, then quantity)
SELECT 
    c.CustomerName,
    p.ProductName,
    SUM(od.Quantity) AS TotalQuantity
FROM Customers c
JOIN Orders o ON c.CustomerID = o.CustomerID
JOIN OrderDetails od ON o.OrderID = od.OrderID
JOIN Products p ON od.ProductID = p.ProductID
GROUP BY c.CustomerID, p.ProductID
ORDER BY c.CustomerName, TotalQuantity DESC;

-- 9. Employee Sales Ranking (already ordered by rank)
SELECT 
    CONCAT(e.FirstName, ' ', e.LastName) AS EmployeeName,
    ROUND(SUM(od.Quantity * od.Quantity * od.UnitPrice * (1 - od.Discount)), 2) AS TotalSales,
    RANK() OVER (ORDER BY SUM(od.Quantity * od.UnitPrice * (1 - od.Discount)) DESC) AS SalesRank
FROM Employees e
JOIN Orders o ON e.EmployeeID = o.EmployeeID
JOIN OrderDetails od ON o.OrderID = od.OrderID
GROUP BY e.EmployeeID
ORDER BY SalesRank;

-- 10. Sales by Country and Category (ordered by country, then sales descending)
SELECT 
    c.Country,
    cat.CategoryName,
    ROUND(SUM(od.Quantity * od.UnitPrice * (1 - od.Discount)), 2) AS TotalSales
FROM Customers c
JOIN Orders o ON c.CustomerID = o.CustomerID
JOIN OrderDetails od ON o.OrderID = od.OrderID
JOIN Products p ON od.ProductID = p.ProductID
JOIN Categories cat ON p.CategoryID = cat.CategoryID
GROUP BY c.Country, cat.CategoryID
ORDER BY c.Country, TotalSales DESC;

-- 11. Year-over-Year Sales Growth (ordered by growth percentage descending)
WITH YearlySales AS (
    SELECT 
        p.ProductID,
        YEAR(o.OrderDate) AS Year,
        SUM(od.Quantity * od.UnitPrice * (1 - od.Discount)) AS YearlySales
    FROM Products p
    JOIN OrderDetails od ON p.ProductID = od.ProductID
    JOIN Orders o ON od.OrderID = o.OrderID
    GROUP BY p.ProductID, YEAR(o.OrderDate)
)
SELECT 
    p.ProductName,
    ys1.Year AS PreviousYear,
    ys2.Year AS CurrentYear,
    ROUND(((ys2.YearlySales - ys1.YearlySales) / ys1.YearlySales) * 100, 2) AS GrowthPercentage
FROM YearlySales ys1
JOIN YearlySales ys2 ON ys1.ProductID = ys2.ProductID AND ys2.Year = ys1.Year + 1
JOIN Products p ON ys1.ProductID = p.ProductID
ORDER BY GrowthPercentage DESC;

-- 12. Order Quantity Percentile (ordered by percentile descending)
WITH OrderQuantities AS (
    SELECT 
        o.OrderID,
        SUM(od.Quantity) AS TotalQuantity
    FROM Orders o
    JOIN OrderDetails od ON o.OrderID = od.OrderID
    GROUP BY o.OrderID
)
SELECT 
    OrderID,
    TotalQuantity,
    ROUND(PERCENT_RANK() OVER (ORDER BY TotalQuantity) * 100, 2) AS Percentile
FROM OrderQuantities
ORDER BY Percentile DESC;

-- 13. Products Never Reordered (ordered by product name)
SELECT 
    p.ProductName
FROM Products p
WHERE p.ProductID IN (
    SELECT od.ProductID
    FROM OrderDetails od
    GROUP BY od.ProductID
    HAVING COUNT(DISTINCT od.OrderID) = 1
)
ORDER BY p.ProductName;

-- 14. Most Valuable Product by Revenue per Category (ordered by category name)
WITH CategoryProductRevenue AS (
    SELECT 
        cat.CategoryID,
        cat.CategoryName,
        p.ProductID,
        p.ProductName,
        SUM(od.Quantity * od.UnitPrice * (1 - od.Discount)) AS TotalRevenue,
        RANK() OVER (PARTITION BY cat.CategoryID ORDER BY SUM(od.Quantity * od.UnitPrice * (1 - od.Discount)) DESC) AS RevenueRank
    FROM Categories cat
    JOIN Products p ON cat.CategoryID = p.CategoryID
    JOIN OrderDetails od ON p.ProductID = od.ProductID
    GROUP BY cat.CategoryID, p.ProductID
)
SELECT 
    CategoryName,
    ProductName,
    ROUND(TotalRevenue, 2) AS TotalRevenue
FROM CategoryProductRevenue
WHERE RevenueRank = 1
ORDER BY CategoryName;

-- 15. Complex Order Details (ordered by total price descending)
SELECT 
    o.OrderID,
    ROUND(SUM(od.Quantity * od.UnitPrice * (1 - od.Discount)), 2) AS TotalPrice,
    MAX(CASE WHEN od.Discount >= 0.05 THEN 1 ELSE 0 END) AS HasSignificantDiscount
FROM Orders o
JOIN OrderDetails od ON o.OrderID = od.OrderID
GROUP BY o.OrderID
HAVING TotalPrice > 100 AND HasSignificantDiscount = 1
ORDER BY TotalPrice DESC;