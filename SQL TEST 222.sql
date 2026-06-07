---- --Q 1
---- Q1. List top 5 customers by total order amount.
----Retrieve the top 5 customers who have spent the most across all sales orders. Show CustomerID, CustomerName, and TotalSpent.
SELECT TOP 5 C.CUSTOMERID,C.NAME,SUM (O.TOTALAMOUNT) AS TOTAL_SPENT
FROM DBO.Customer C
INNER JOIN DBO.SalesOrder  O
ON C.CUSTOMERID=O.CUSTOMERID
GROUP BY C.CUSTOMERID,C.NAME
ORDER BY TOTAL_SPENT DESC

----Q2. Find the number of products supplied by each supplier.

----Display SupplierID, SupplierName, and ProductCount. Only include suppliers that have more than 10 products.
SELECT S.SUPPLIERID,S.NAME, COUNT(P.PRODUCTID) AS PRODUCT_COUNT
FROM SUPPLIER S
INNER JOIN PURCHASEORDER O
ON
S.SupplierID=O.SupplierID
INNER JOIN PurchaseOrderDetail P
ON P.ORDERID=O.ORDERID
GROUP BY S.SUPPLIERID,S.NAME
HAVING  COUNT(P.PRODUCTID)>10





----Q3. Identify products that have been ordered but never returned.
----Show ProductID, ProductName, and total order quantity.
 SELECT P.PRODUCTID,P.NAME,SUM(S.QUANTITY) AS QUANTITY
 FROM DBO.Product P
 INNER JOIN SalesOrderDetail s
 on P.PRODUCTID=s.PRODUCTID
WHERE P.PRODUCTID NOT IN ( SELECT  PRODUCTID FROM RETURNDETAIL)
GROUP BY P.PRODUCTID,P.NAME








----Q4. For each category, find the most expensive product.
----Display CategoryID, CategoryName, ProductName, and Price. Use a subquery to get the max price per category.
SELECT 
    c.CategoryID,
    c.Name AS CategoryName,
    p.Name AS ProductName,
    p.Price
FROM category c
INNER JOIN product p
    ON c.CategoryID = p.CategoryID
WHERE p.Price = (
    SELECT MAX(p2.Price)
    FROM product p2
    WHERE p2.CategoryID = c.CategoryID
);






----Q5. List all sales orders with customer name, product name, category, and supplier.
----For each sales order, display:
----OrderID, CustomerName, ProductName, CategoryName, SupplierName, and Quantity.
SELECT 
    so.OrderID,
    c.Name AS CustomerName,
    p.Name AS ProductName,
    cat.Name AS CategoryName,
    m.Name AS SupplierName,
    sod.Quantity
FROM salesorder so
INNER JOIN customer c
    ON so.CustomerID = c.CustomerID
INNER JOIN salesorderdetail sod
    ON so.OrderID = sod.OrderID
INNER JOIN product p
    ON sod.ProductID = p.ProductID
INNER JOIN category cat
    ON p.CategoryID = cat.CategoryID
INNER JOIN manufacturer m
    ON p.ManufacturerID = m.ManufacturerID;
----Q6. Find all shipments with details of warehouse, manager, and products shipped.
----Display:
----ShipmentID, WarehouseName, ManagerName, ProductName, QuantityShipped, and TrackingNumber.
SELECT 
    s.ShipmentID, 
    loc.Name AS WarehouseName, 
    e.Name AS ManagerName, 
    p.Name AS ProductName, 
    sd.Quantity AS QuantityShipped, 
    s.TrackingNumber
FROM 
    shipment s
JOIN 
    warehouse w ON s.WarehouseID = w.WarehouseID
JOIN 
    location loc ON w.LocationID = loc.LocationID
LEFT JOIN 
    employee e ON w.ManagerID = e.EmployeeID
JOIN 
    shipmentdetail sd ON s.ShipmentID = sd.ShipmentID
JOIN 
    product p ON sd.ProductID = p.ProductID;
----Q7. Find the top 3 highest-value orders per customer using RANK(). Display CustomerID, CustomerName, OrderID, and TotalAmount.
WITH RankedOrders AS (
    SELECT 
        c.CustomerID,
        c.Name AS CustomerName,
        so.OrderID,
        so.TotalAmount,
        RANK() OVER (
            PARTITION BY c.CustomerID 
            ORDER BY so.TotalAmount DESC
        ) AS OrderRank
    FROM customer c
    JOIN salesorder so ON c.CustomerID = so.CustomerID
)
SELECT 
    CustomerID,
    CustomerName,
    OrderID,
    TotalAmount
FROM RankedOrders
WHERE OrderRank <= 3;
----Q8. For each product, show its sales history with the previous and next sales quantities (based on order date). Display ProductID, ProductName, OrderID, OrderDate, Quantity, PrevQuantity, and NextQuantity.
SELECT 
    p.ProductID,
    p.Name AS ProductName,
    so.OrderID,
    so.OrderDate,
    sod.Quantity,
    LAG(sod.Quantity, 1, 0) OVER (
        PARTITION BY p.ProductID 
        ORDER BY so.OrderDate ASC, so.OrderID ASC
    ) AS PrevQuantity,
    LEAD(sod.Quantity, 1, 0) OVER (
        PARTITION BY p.ProductID 
        ORDER BY so.OrderDate ASC, so.OrderID ASC
    ) AS NextQuantity
FROM product p
JOIN salesorderdetail sod ON p.ProductID = sod.ProductID
JOIN salesorder so ON sod.OrderID = so.OrderID;
----Q9. Create a view named vw_CustomerOrderSummary that shows for each customer:
----CustomerID, CustomerName, TotalOrders, TotalAmountSpent, and LastOrderDate.
CREATE VIEW vw_CustomerOrderSummary AS
SELECT 
    c.CustomerID,
    c.Name AS CustomerName,
    COUNT(so.OrderID) AS TotalOrders,
    COALESCE(SUM(so.TotalAmount), 0) AS TotalAmountSpent,
    MAX(so.OrderDate) AS LastOrderDate
FROM customer c
LEFT JOIN salesorder so ON c.CustomerID = so.CustomerID
GROUP BY c.CustomerID, c.Name;

select * from vw_CustomerOrderSummary
----Q10. Write a stored procedure sp_GetSupplierSales that takes a SupplierID as input and returns the total sales amount for all products supplied by that supplier.
CREATE PROCEDURE sp_GetSupplierSales
    @SupplierID INT
AS
BEGIN
    SET NOCOUNT ON;

    SELECT 
        po.SupplierID,
        SUM(pod.Quantity * pod.UnitPrice) AS TotalSalesAmount
    FROM purchaseorderdetail pod
    JOIN purchaseorder po ON pod.OrderID = po.OrderID
    WHERE po.SupplierID = @SupplierID
    GROUP BY po.SupplierID;
END;

EXEC sp_GetSupplierSales @SupplierID = 5;