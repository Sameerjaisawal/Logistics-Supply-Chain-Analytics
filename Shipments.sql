SHOW TABLES;

SELECT
    'shipments_stage' AS Table_Name, COUNT(*) AS Total_Records FROM shipments_stage
UNION ALL
SELECT 'customers', COUNT(*) FROM customers
UNION ALL
SELECT 'warehouse', COUNT(*) FROM warehouse
UNION ALL
SELECT 'carriers', COUNT(*) FROM carriers;

DESCRIBE customers;

DESCRIBE shipments_stage;

SELECT
    c.Customer_Name,
    s.Customer_ID,
    COUNT(*) AS Total_Shipments
FROM shipments_stage s
JOIN customers c
    ON s.Customer_ID = c.`ï»¿Customer_ID`
GROUP BY c.Customer_Name, s.Customer_ID
ORDER BY Total_Shipments DESC
LIMIT 1;

DESCRIBE carriers;

SELECT
    c.Carrier_Name,
    COUNT(*) AS Total_Shipments,
    ROUND(AVG(CAST(s.Delivery_Days AS DECIMAL(10,2))), 2) AS Avg_Delivery_Days
FROM shipments_stage s
JOIN carriers c
    ON s.Carrier_ID = c.`ï»¿Carrier_ID`
WHERE s.Delivery_Status = 'Delivered'
  AND TRIM(s.Delivery_Days) <> ''
GROUP BY c.Carrier_Name
HAVING COUNT(*) > 500
ORDER BY Avg_Delivery_Days;

SELECT Carrier_ID, COUNT(*) AS Total_Shipments
FROM shipments_stage
GROUP BY Carrier_ID
ORDER BY Total_Shipments DESC;

SELECT
    c.Carrier_Name,
    COUNT(*) AS Total_Shipments,
    ROUND(AVG(CAST(s.Delivery_Days AS DECIMAL(10,2))), 2) AS Avg_Delivery_Days
FROM shipments_stage s
JOIN carriers c
    ON s.Carrier_ID = c.`ï»¿Carrier_ID`
WHERE s.Delivery_Status = 'Delivered'
  AND TRIM(s.Delivery_Days) <> ''
GROUP BY c.Carrier_Name
ORDER BY Avg_Delivery_Days;

DESCRIBE warehouse;

SELECT
    w.Warehouse_Name,
    s.Warehouse_ID,
    COUNT(*) AS Delayed_Shipments
FROM shipments_stage s
JOIN warehouse w
    ON s.Warehouse_ID = w.`ï»¿Warehouse_ID`
WHERE s.Delivery_Status = 'Delayed'
GROUP BY w.Warehouse_Name, s.Warehouse_ID
ORDER BY Delayed_Shipments DESC
LIMIT 1;

SELECT
    Delivery_Mode,
    COUNT(*) AS Total_Shipments,
    SUM(CASE WHEN Is_Returned = 'TRUE' THEN 1 ELSE 0 END) AS Total_Returns,
    ROUND(
        SUM(CASE WHEN Is_Returned = 'TRUE' THEN 1 ELSE 0 END) * 100.0
        / COUNT(*), 2
    ) AS Return_Rate_Percent
FROM shipments_stage
GROUP BY Delivery_Mode
ORDER BY Return_Rate_Percent DESC;

SELECT
    Warehouse_Region,
    ROUND(SUM(Cost_Incurred), 2) AS Total_Shipping_Cost,
    ROUND(AVG(Product_Weight_kg), 2) AS Avg_Shipment_Weight
FROM shipments_stage
GROUP BY Warehouse_Region
ORDER BY Total_Shipping_Cost DESC;

SELECT
    `ï»¿Shipment_ID` AS Shipment_ID,
    Delivery_Days,
    Delivery_Status
FROM shipments_stage
WHERE Delivery_Status = 'Delivered'
  AND TRIM(Delivery_Days) <> ''
ORDER BY CAST(Delivery_Days AS UNSIGNED) DESC
LIMIT 3;

SELECT
    Customer_ID,
    MIN(STR_TO_DATE(Order_Date, '%Y-%m-%d')) AS First_Shipment_Date
FROM shipments_stage
GROUP BY Customer_ID
ORDER BY First_Shipment_Date;
SELECT Order_Date
FROM shipments_stage
LIMIT 10;

SELECT
    Customer_ID,
    MIN(STR_TO_DATE(Order_Date, '%d-%m-%Y')) AS First_Shipment_Date
FROM shipments_stage
GROUP BY Customer_ID
ORDER BY First_Shipment_Date;

SELECT
    w.Warehouse_Name,
    s.Warehouse_ID,
    ROUND(SUM(s.Cost_Incurred), 2) AS Total_Shipping_Cost,
    RANK() OVER (
        ORDER BY SUM(s.Cost_Incurred) DESC
    ) AS Warehouse_Rank
FROM shipments_stage s
JOIN warehouse w
    ON s.Warehouse_ID = w.`ï»¿Warehouse_ID`
GROUP BY w.Warehouse_Name, s.Warehouse_ID
ORDER BY Warehouse_Rank;

SELECT
    `ï»¿Shipment_ID` AS Shipment_ID,
    Delivery_Mode,
    Delivery_Distance_km,
    Product_Weight_kg,
    Cost_Incurred,
    ROUND(Cost_Incurred / NULLIF(Delivery_Distance_km, 0), 2)
        AS Cost_Per_KM
FROM shipments_stage
WHERE Delivery_Distance_km > 0
ORDER BY Cost_Per_KM DESC
LIMIT 1;