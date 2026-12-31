CREATE DATABASE OnlineShoppingDB;
GO

USE OnlineShoppingDB;
GO




                    -- Check the data in the tables

SELECT *FROM Customers;
SELECT *FROM Order_items;
SELECT *FROM Orders;
SELECT *FROM Products;
SELECT *FROM Payments;

                    -- Answers of the questions 

-- Amswer 1:  Already import the CSV file data and now creating the Relationships between the tables

-- Linking Orders table to Customers
ALTER TABLE Orders
ADD CONSTRAINT fk_orders_customers
FOREIGN KEY (customer_id) REFERENCES Customers(customer_id);

-- Linking Order_items table to Orders
ALTER TABLE Order_items
ADD CONSTRAINT fk_orderitems_orders
FOREIGN KEY (order_id) REFERENCES Orders(order_id);

-- Linking Order_items table to Products
ALTER TABLE Order_items
ADD CONSTRAINT fk_orderitems_products
FOREIGN KEY (product_id) REFERENCES Products(product_id);

-- Linking Payments table to Orders
ALTER TABLE Payments
ADD CONSTRAINT fk_payments_orders
FOREIGN KEY (order_id) REFERENCES Orders(order_id);


-- Answer 2:  Query to get names and countries of customers with orders totaling between £500 and £1000
SELECT c.name, c.country
FROM Customers c
WHERE EXISTS (
    SELECT * FROM Orders o
    JOIN Order_items oi ON o.order_id = oi.order_id
    WHERE o.customer_id = c.customer_id
    AND oi.Total_amount BETWEEN 500 AND 1000
)
ORDER BY c.name;


-- Answer 3:  Query to get the total amount paid by customers from the UK who bought more than three products in an order

SELECT c.customer_id, c.name, SUM(p.Amount_paid) AS customer_total_paid
FROM Payments p
JOIN Orders o ON p.order_id = o.order_id
JOIN Customers c ON o.customer_id = c.customer_id
WHERE 
    c.country = 'UK'
    AND o.order_id IN (
        SELECT order_id 
        FROM Order_items 
        GROUP BY order_id 
		-- Three Products in an order so i considered more then three unique products in an order

        HAVING COUNT(DISTINCT product_id) > 3
    )
GROUP BY c.customer_id, c.name;



-- Answer 4:  Query to get the highest and second highest amount_paid from UK or Australia after applying 12.2% VAT

-- Before checking amount_paid "VAT" I am going to check amount_paid with country_name and the name

SELECT c.name AS customer_name, c.country, p.amount_paid
FROM Payments p
JOIN Orders o ON p.order_id = o.order_id
JOIN Customers c ON o.customer_id = c.customer_id
ORDER BY p.amount_paid DESC;

-- Now i am going to check amount_paid from UK or Australia after applying 12.2% VAT
SELECT TOP 2 c.name AS customer_name, c.country,
    ROUND(p.amount_paid * 1.122, 0) AS rounded_amount_with_vat
FROM Payments p
JOIN Orders o ON p.order_id = o.order_id
JOIN Customers c ON o.customer_id = c.customer_id
WHERE c.country IN ('UK', 'Australia')
ORDER BY rounded_amount_with_vat DESC;



-- Answer 5:  Query to get distinct product names and total quantity purchased for each product

SELECT p.product_name, SUM(oi.quantity) AS total_quantity
FROM Products p
JOIN Order_items oi ON p.product_id = oi.product_id
GROUP BY p.product_name
ORDER BY total_quantity DESC;


-- Answer 6:  Stored Procedure to update amount_paid for customers who purchased Laptop or Smartphone and amount_paid >= £17000

SELECT * FROM Payments WHERE Amount_paid >= 17000;


CREATE PROCEDURE ApplyHighValueDiscount
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE p
    SET p.Amount_paid = p.Amount_paid * 0.95
    FROM Payments p
    INNER JOIN Orders o ON p.order_id = o.order_id
    INNER JOIN Order_items oi ON o.order_id = oi.order_id
    INNER JOIN Products pr ON oi.product_id= pr.product_id
    WHERE (pr.product_name = 'Laptop' OR pr.product_name = 'Smartphone')
      AND p.amount_paid >= 17000;

    -- Print number of affected rows
    PRINT CAST(@@ROWCOUNT AS VARCHAR) + ' row(s) affected by discount update.';
END;

EXECUTE ApplyHighValueDiscount;

SELECT * FROM Payments WHERE Amount_paid >= 15000;




-- Answer 7 (a) Part 1:  Query to Find Customers Who Have Made Payments but Haven't Ordered a Product (Nested Query with EXISTS)
SELECT c.name, c.email
FROM Customers c
WHERE EXISTS (
    SELECT 1
    FROM Payments p
    JOIN Orders o ON p.order_id = o.order_id
    WHERE o.customer_id = c.customer_id
)
AND NOT EXISTS (
    SELECT 1
    FROM Order_items oi
    JOIN Orders o ON oi.order_id = o.order_id
    WHERE o.customer_id = c.customer_id
);


-- Answer 7 (a) Part 2:  Query to Get the Payment Details of Customers Who Bought a Specific Category (Using IN)

SELECT p.payment_id, c.name AS customer_name, p.payment_method, p.Amount_paid
FROM Payments p
JOIN Orders o ON p.order_id = o.order_id
JOIN Customers c ON o.customer_id = c.customer_id
WHERE o.order_id IN (
    SELECT oi.order_id
    FROM Order_items oi
    JOIN Products pr ON oi.product_id = pr.product_id
    WHERE pr.category = 'Electronics'
);


-- Answer 7 (b):  Query to List All Customers and Their Total Order Count (Using Joins)

SELECT c.name, o.order_id, p.product_name, oi.quantity
FROM Customers c
JOIN Orders o ON c.customer_id = o.customer_id
JOIN Order_items oi ON o.order_id = oi.order_id
JOIN Products p ON oi.product_id = p.product_id;

-- Answer 7 (c):  Query to Retrieve the Top 3 Most Expensive Orders (Using System Functions)

SELECT TOP 3 o.order_id, c.name AS customer_name, 
    SUM(oi.Total_price) AS total_order_value
FROM Orders o
JOIN Customers c ON o.customer_id = c.customer_id
JOIN Order_items oi ON o.order_id = oi.order_id
GROUP BY o.order_id, c.name
ORDER BY total_order_value DESC;

-- Answer 7 (d):  Query to Get Products Purchased More Than 10 Times and Their Total Revenue (Using GROUP BY, HAVING, and ORDER BY)

SELECT p.product_name, SUM(oi.quantity) AS total_quantity_sold, SUM(oi.Total_price) AS total_revenue
FROM Order_items oi
JOIN Products p ON oi.product_id = p.product_id
GROUP BY p.product_name
HAVING SUM(oi.quantity) > 10
ORDER BY total_revenue DESC;
