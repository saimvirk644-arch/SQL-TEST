Q1. List top 5 customers by total order amount.
Retrieve the top 5 customers who have spent the most across all sales orders. Show CustomerID, CustomerName, and TotalSpent.
SELECT TOP 5
	cust.CustomerID,
	Name,
	SUM(TotalAmount) TotalSpent
FROM Customer cust
JOIN SalesOrder ord
ON cust.CustomerID = ord.CustomerID
GROUP BY cust.CustomerID,Name
ORDER BY TotalSpent DESC;





Q2. Find the number of products supplied by each supplier.
Display SupplierID, SupplierName, and ProductCount. Only include suppliers that have more than 10 products.
SELECT 
	sup.SupplierID,
	Name,
	COUNT(Quantity) Product_Count
FROM Supplier sup
JOIN PurchaseOrder pur_order
ON sup.SupplierID = pur_order.SupplierID
JOIN SalesOrderDetail ord_detail
ON pur_order.OrderID = ord_detail.OrderID
GROUP BY sup.SupplierID,Name
HAVING COUNT(Quantity) > 10;
Q3. Identify products that have been ordered but never returned.
Show ProductID, ProductName, and total order quantity.
SELECT
    p.ProductID,
    p.Name AS ProductName,
    SUM(sod.Quantity) AS TotalOrderQuantity
FROM Product p
JOIN SalesOrderDetail sod
    ON p.ProductID = sod.ProductID
WHERE NOT EXISTS
(
    SELECT 1
    FROM ReturnDetail rd
    WHERE rd.ProductID = p.ProductID
)
GROUP BY
    p.ProductID,
    p.Name;

Q4. For each category, find the most expensive product.
Display CategoryID, CategoryName, ProductName, and Price. Use a subquery to get the max price per category.

SELECT
    c.CategoryID,
    c.Name AS CategoryName,
    p.Name AS ProductName,
    p.Price
FROM Category c
JOIN Product p
    ON c.CategoryID = p.CategoryID
WHERE p.Price =
(
    SELECT MAX(p2.Price)
    FROM Product p2
    WHERE p2.CategoryID = p.CategoryID
)
ORDER BY c.CategoryID;

Q5. List all sales orders with customer name, product name, category, and supplier.
For each sales order, display:
OrderID, CustomerName, ProductName, CategoryName, SupplierName, and Quantity.

SELECT
    so.OrderID,
    c.Name AS CustomerName,
    p.Name AS ProductName,
    cat.Name AS CategoryName,
    s.Name AS SupplierName,
    sod.Quantity
FROM SalesOrder so
JOIN Customer c
    ON so.CustomerID = c.CustomerID
JOIN SalesOrderDetail sod
    ON so.OrderID = sod.OrderID
JOIN Product p
    ON sod.ProductID = p.ProductID
JOIN Category cat
    ON p.CategoryID = cat.CategoryID
JOIN PurchaseOrderDetail pod
    ON p.ProductID = pod.ProductID
JOIN PurchaseOrder po
    ON pod.OrderID = po.OrderID
JOIN Supplier s
    ON po.SupplierID = s.SupplierID
ORDER BY so.OrderID;
Q6. Find all shipments with details of warehouse, manager, and products shipped.
Display:
ShipmentID, WarehouseName, ManagerName, ProductName, QuantityShipped, and TrackingNumber.
SELECT
    s.ShipmentID,
    w.WarehouseID AS WarehouseName,
    e.Name AS ManagerName,
    p.Name AS ProductName,
    sd.Quantity AS QuantityShipped,
    s.TrackingNumber
FROM Shipment s
JOIN Warehouse w
    ON s.WarehouseID = w.WarehouseID
JOIN Employee e
    ON w.ManagerID = e.EmployeeID
JOIN ShipmentDetail sd
    ON s.ShipmentID = sd.ShipmentID
JOIN Product p
    ON sd.ProductID = p.ProductID
ORDER BY s.ShipmentID;
Q7. Find the top 3 highest-value orders per customer using RANK(). Display CustomerID, CustomerName, OrderID, and TotalAmount.
SELECT
    CustomerID,
    CustomerName,
    OrderID,
    TotalAmount
FROM (
    SELECT
        c.CustomerID,
        c.Name AS CustomerName,
        so.OrderID,
        so.TotalAmount,
        RANK() OVER (
            PARTITION BY c.CustomerID
            ORDER BY so.TotalAmount DESC
        ) AS rnk
    FROM dbo.Customer c
    JOIN dbo.SalesOrder so ON c.CustomerID = so.CustomerID
) AS RankedOrders
WHERE rnk <= 3
ORDER BY CustomerID, rnk;

Q8. For each product, show its sales history with the previous and next sales quantities (based on order date). Display ProductID, ProductName, OrderID, OrderDate, Quantity, PrevQuantity, and NextQuantity.

SELECT
    p.ProductID,
    p.Name AS ProductName,
    so.OrderID,
    so.OrderDate,
    sod.Quantity,
    LAG(sod.Quantity) OVER (
        PARTITION BY p.ProductID
        ORDER BY so.OrderDate
    ) AS PrevQuantity,
    LEAD(sod.Quantity) OVER (
        PARTITION BY p.ProductID
        ORDER BY so.OrderDate
    ) AS NextQuantity
FROM dbo.Product p
JOIN dbo.SalesOrderDetail sod ON p.ProductID = sod.ProductID
JOIN dbo.SalesOrder so ON sod.OrderID = so.OrderID
ORDER BY p.ProductID, so.OrderDate;
Q9. Create a view named vw_CustomerOrderSummary that shows for each customer:
CustomerID, CustomerName, TotalOrders, TotalAmountSpent, and LastOrderDate.
CREATE OR ALTER VIEW dbo.vw_CustomerOrderSummary AS
SELECT
    c.CustomerID,
    c.Name AS CustomerName,
    COUNT(so.OrderID) AS TotalOrders,
    SUM(so.TotalAmount) AS TotalAmountSpent,
    MAX(so.OrderDate) AS LastOrderDate
FROM dbo.Customer c
JOIN dbo.SalesOrder so ON c.CustomerID = so.CustomerID
GROUP BY c.CustomerID, c.Name;
GO
 
SELECT * FROM dbo.vw_CustomerOrderSummary ORDER BY TotalAmountSpent DESC;
 
 
Q10. Write a stored procedure sp_GetSupplierSales that takes a SupplierID as input and returns the total sales amount for all products supplied by that supplier.

CREATE OR ALTER PROCEDURE dbo.sp_GetSupplierSales
    @SupplierID INT
AS
BEGIN
    SELECT
        sup.SupplierID,
        sup.Name AS SupplierName,
        SUM(sod.TotalAmount) AS TotalSalesAmount
    FROM dbo.Supplier sup
    JOIN dbo.PurchaseOrder po ON sup.SupplierID = po.SupplierID
    JOIN dbo.PurchaseOrderDetail pod ON po.OrderID = pod.OrderID
    JOIN dbo.Product p ON pod.ProductID = p.ProductID
    JOIN dbo.SalesOrderDetail sod ON p.ProductID = sod.ProductID
    WHERE sup.SupplierID = @SupplierID
    GROUP BY sup.SupplierID, sup.Name;
END;
GO
 
EXEC dbo.sp_GetSupplierSales @SupplierID = 1;