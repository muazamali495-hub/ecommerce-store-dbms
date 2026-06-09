-- ============================================================================
--  ONLINE STORE / E-COMMERCE  - DATABASE MANAGEMENT SYSTEM PROJECT
--  Course      : Database Systems (BSCS)
--  Engine      : MySQL 8.0
--  Description : Complete schema, sample data, and SQL for 10 functional
--                features. Demonstrates DDL, DML, and DCL commands.
--
--  HOW TO RUN  : Open this file in MySQL Workbench (or run
--                `mysql -u root -p < ecommerce_store.sql`) and execute
--                top to bottom. Sections are ordered so each runs cleanly.
-- ============================================================================


-- ============================================================================
--  SECTION 0 : DATABASE CREATION  (DDL)
-- ============================================================================
DROP DATABASE IF EXISTS ecommerce_store;
CREATE DATABASE ecommerce_store;
USE ecommerce_store;


-- ============================================================================
--  SECTION 1 : TABLE CREATION  (DDL - CREATE TABLE, PRIMARY/FOREIGN KEYS)
--  Normalized to 3NF. Relationships:
--    Categories 1---* Products            (one category, many products)
--    Customers  1---* Orders              (one customer, many orders)
--    Orders     1---* OrderItems          (one order, many line items)
--    Products   *---* Orders   via OrderItems       (many-to-many)
--    Products   *---* Suppliers via ProductSuppliers (many-to-many)
--    Orders     1---1 Payments            (one order, one payment)
--    Customers/Products 1---* Reviews
-- ============================================================================

-- ---- Categories -----------------------------------------------------------
CREATE TABLE Categories (
    CategoryID   INT AUTO_INCREMENT PRIMARY KEY,
    CategoryName VARCHAR(60)  NOT NULL UNIQUE,
    Description  VARCHAR(255)
);

-- ---- Suppliers ------------------------------------------------------------
CREATE TABLE Suppliers (
    SupplierID   INT AUTO_INCREMENT PRIMARY KEY,
    SupplierName VARCHAR(100) NOT NULL,
    ContactEmail VARCHAR(120) UNIQUE,
    Phone        VARCHAR(20)
);

-- ---- Customers ------------------------------------------------------------
CREATE TABLE Customers (
    CustomerID       INT AUTO_INCREMENT PRIMARY KEY,
    FullName         VARCHAR(100) NOT NULL,
    Email            VARCHAR(120) NOT NULL UNIQUE,
    Phone            VARCHAR(20),
    City             VARCHAR(50),
    RegistrationDate DATE NOT NULL DEFAULT (CURRENT_DATE)
);

-- ---- Products -------------------------------------------------------------
CREATE TABLE Products (
    ProductID     INT AUTO_INCREMENT PRIMARY KEY,
    ProductName   VARCHAR(120) NOT NULL,
    CategoryID    INT,
    Price         DECIMAL(10,2) NOT NULL CHECK (Price >= 0),
    StockQuantity INT NOT NULL DEFAULT 0 CHECK (StockQuantity >= 0),
    Description   VARCHAR(255),
    CONSTRAINT fk_product_category
        FOREIGN KEY (CategoryID) REFERENCES Categories(CategoryID)
        ON UPDATE CASCADE ON DELETE SET NULL
);

-- ---- ProductSuppliers (junction: Products <-> Suppliers, many-to-many) ----
CREATE TABLE ProductSuppliers (
    ProductID  INT NOT NULL,
    SupplierID INT NOT NULL,
    PRIMARY KEY (ProductID, SupplierID),
    CONSTRAINT fk_ps_product
        FOREIGN KEY (ProductID)  REFERENCES Products(ProductID)  ON DELETE CASCADE,
    CONSTRAINT fk_ps_supplier
        FOREIGN KEY (SupplierID) REFERENCES Suppliers(SupplierID) ON DELETE CASCADE
);

-- ---- Orders ---------------------------------------------------------------
CREATE TABLE Orders (
    OrderID     INT AUTO_INCREMENT PRIMARY KEY,
    CustomerID  INT NOT NULL,
    OrderDate   DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    Status      ENUM('Pending','Paid','Shipped','Delivered','Cancelled')
                NOT NULL DEFAULT 'Pending',
    TotalAmount DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    CONSTRAINT fk_order_customer
        FOREIGN KEY (CustomerID) REFERENCES Customers(CustomerID)
        ON DELETE CASCADE
);

-- ---- OrderItems (junction: Orders <-> Products, many-to-many) -------------
CREATE TABLE OrderItems (
    OrderItemID INT AUTO_INCREMENT PRIMARY KEY,
    OrderID     INT NOT NULL,
    ProductID   INT NOT NULL,
    Quantity    INT NOT NULL CHECK (Quantity > 0),
    UnitPrice   DECIMAL(10,2) NOT NULL,
    CONSTRAINT fk_item_order
        FOREIGN KEY (OrderID)   REFERENCES Orders(OrderID)   ON DELETE CASCADE,
    CONSTRAINT fk_item_product
        FOREIGN KEY (ProductID) REFERENCES Products(ProductID),
    CONSTRAINT uq_order_product UNIQUE (OrderID, ProductID)
);

-- ---- Payments (one-to-one with Orders) ------------------------------------
CREATE TABLE Payments (
    PaymentID     INT AUTO_INCREMENT PRIMARY KEY,
    OrderID       INT NOT NULL UNIQUE,            -- UNIQUE enforces 1-to-1
    PaymentMethod ENUM('Card','COD','Wallet','BankTransfer') NOT NULL,
    Amount        DECIMAL(10,2) NOT NULL,
    PaymentDate   DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PaymentStatus ENUM('Completed','Failed','Refunded') NOT NULL DEFAULT 'Completed',
    CONSTRAINT fk_payment_order
        FOREIGN KEY (OrderID) REFERENCES Orders(OrderID) ON DELETE CASCADE
);

-- ---- Reviews --------------------------------------------------------------
CREATE TABLE Reviews (
    ReviewID   INT AUTO_INCREMENT PRIMARY KEY,
    ProductID  INT NOT NULL,
    CustomerID INT NOT NULL,
    Rating     INT NOT NULL CHECK (Rating BETWEEN 1 AND 5),
    Comment    VARCHAR(255),
    ReviewDate DATE NOT NULL DEFAULT (CURRENT_DATE),
    CONSTRAINT fk_review_product
        FOREIGN KEY (ProductID)  REFERENCES Products(ProductID)  ON DELETE CASCADE,
    CONSTRAINT fk_review_customer
        FOREIGN KEY (CustomerID) REFERENCES Customers(CustomerID) ON DELETE CASCADE
);


-- ============================================================================
--  SECTION 2 : ALTER TABLE EXAMPLES  (DDL)
--  Shows schema can evolve after creation.
-- ============================================================================
-- Add a loyalty-points column to Customers
ALTER TABLE Customers ADD COLUMN LoyaltyPoints INT NOT NULL DEFAULT 0;

-- Add an index to speed up product searches by name
CREATE INDEX idx_product_name ON Products(ProductName);


-- ============================================================================
--  SECTION 3 : SAMPLE DATA  (DML - INSERT)
-- ============================================================================

-- Categories
INSERT INTO Categories (CategoryName, Description) VALUES
('Electronics', 'Phones, laptops, and gadgets'),
('Books',       'Printed and digital books'),
('Clothing',    'Men and women apparel'),
('Home',        'Home and kitchen essentials'),
('Sports',      'Sports and fitness gear');

-- Suppliers
INSERT INTO Suppliers (SupplierName, ContactEmail, Phone) VALUES
('TechWorld Distributors', 'sales@techworld.com', '042-111-222'),
('PagePalace Books',       'orders@pagepalace.com', '042-333-444'),
('UrbanThreads Apparel',   'hello@urbanthreads.com', '042-555-666'),
('HomeNeeds Supply',       'info@homeneeds.com', '042-777-888');

-- Customers
INSERT INTO Customers (FullName, Email, Phone, City, RegistrationDate) VALUES
('Ali Raza',     'ali.raza@example.com',   '0300-1112233', 'Lahore',    '2025-01-10'),
('Sara Khan',    'sara.khan@example.com',  '0301-2223344', 'Karachi',   '2025-02-05'),
('Bilal Ahmed',  'bilal.a@example.com',    '0302-3334455', 'Islamabad', '2025-02-20'),
('Hina Tariq',   'hina.t@example.com',     '0303-4445566', 'Lahore',    '2025-03-12'),
('Usman Javed',  'usman.j@example.com',    '0304-5556677', 'Faisalabad','2025-04-01');

-- Products
INSERT INTO Products (ProductName, CategoryID, Price, StockQuantity, Description) VALUES
('Wireless Mouse',        1,  1500.00, 50, 'Ergonomic 2.4GHz wireless mouse'),
('Mechanical Keyboard',   1,  6500.00, 30, 'RGB backlit mechanical keyboard'),
('Laptop Backpack',       1,  3200.00, 40, 'Water-resistant 15.6\" backpack'),
('Database Systems Book', 2,  2800.00, 25, 'University-level DBMS textbook'),
('Cotton T-Shirt',        3,   900.00, 100,'Premium combed-cotton t-shirt'),
('Running Shoes',         5,  7800.00, 20, 'Lightweight road running shoes'),
('Ceramic Mug Set',       4,  1800.00, 60, 'Set of 4 ceramic coffee mugs'),
('Bluetooth Speaker',     1,  4500.00, 35, 'Portable waterproof speaker');

-- ProductSuppliers (many-to-many)
INSERT INTO ProductSuppliers (ProductID, SupplierID) VALUES
(1,1),(2,1),(3,1),(8,1),   -- TechWorld supplies electronics
(4,2),                     -- PagePalace supplies the book
(5,3),                     -- UrbanThreads supplies clothing
(6,3),(7,4);               -- shoes + mugs

-- Orders
INSERT INTO Orders (CustomerID, OrderDate, Status, TotalAmount) VALUES
(1, '2025-05-01 10:15:00', 'Delivered', 8000.00),
(2, '2025-05-03 14:40:00', 'Paid',      2800.00),
(1, '2025-05-10 09:05:00', 'Pending',   4500.00),
(3, '2025-05-12 16:20:00', 'Shipped',  10600.00);

-- OrderItems
INSERT INTO OrderItems (OrderID, ProductID, Quantity, UnitPrice) VALUES
(1, 1, 1, 1500.00),
(1, 2, 1, 6500.00),
(2, 4, 1, 2800.00),
(3, 8, 1, 4500.00),
(4, 6, 1, 7800.00),
(4, 3, 1, 3200.00);

-- Payments (1-1 with orders that are paid/delivered/shipped)
INSERT INTO Payments (OrderID, PaymentMethod, Amount, PaymentStatus) VALUES
(1, 'Card', 8000.00,  'Completed'),
(2, 'COD',  2800.00,  'Completed'),
(4, 'Wallet', 10600.00,'Completed');

-- Reviews
INSERT INTO Reviews (ProductID, CustomerID, Rating, Comment, ReviewDate) VALUES
(1, 1, 5, 'Smooth and reliable.',       '2025-05-05'),
(2, 1, 4, 'Great keys, a bit loud.',    '2025-05-06'),
(4, 2, 5, 'Best DBMS book I have read.','2025-05-08'),
(6, 3, 4, 'Comfortable for daily runs.', '2025-05-15');


-- ============================================================================
--  SECTION 4 : THE 10 FEATURES
--  Each feature is a real store operation implemented with SQL.
-- ============================================================================

-- ----------------------------------------------------------------------------
-- FEATURE 1 : Register a new customer                              (DML INSERT)
-- ----------------------------------------------------------------------------
INSERT INTO Customers (FullName, Email, Phone, City)
VALUES ('Ayesha Noor', 'ayesha.noor@example.com', '0305-6667788', 'Multan');

-- ----------------------------------------------------------------------------
-- FEATURE 2 : Add a new product to the catalog                     (DML INSERT)
-- ----------------------------------------------------------------------------
INSERT INTO Products (ProductName, CategoryID, Price, StockQuantity, Description)
VALUES ('USB-C Charger 65W', 1, 2200.00, 45, 'Fast GaN charger');

-- ----------------------------------------------------------------------------
-- FEATURE 3 : Place a new order (header + multiple line items)     (DML INSERT)
--   Step A: create the order header
--   Step B: add line items referencing the new order
--   Step C: set the order total from its items
-- ----------------------------------------------------------------------------
INSERT INTO Orders (CustomerID, Status) VALUES (4, 'Pending');
SET @newOrder = LAST_INSERT_ID();

INSERT INTO OrderItems (OrderID, ProductID, Quantity, UnitPrice) VALUES
(@newOrder, 5, 3, 900.00),    -- 3 x Cotton T-Shirt
(@newOrder, 7, 1, 1800.00);   -- 1 x Ceramic Mug Set

UPDATE Orders
SET TotalAmount = (
    SELECT SUM(Quantity * UnitPrice)
    FROM OrderItems
    WHERE OrderID = @newOrder
)
WHERE OrderID = @newOrder;

-- ----------------------------------------------------------------------------
-- FEATURE 4 : Record a payment and mark the order as paid (DML INSERT + UPDATE)
-- ----------------------------------------------------------------------------
INSERT INTO Payments (OrderID, PaymentMethod, Amount, PaymentStatus)
VALUES (3, 'Card', 4500.00, 'Completed');

UPDATE Orders
SET Status = 'Paid'
WHERE OrderID = 3;

-- ----------------------------------------------------------------------------
-- FEATURE 5 : Update product price and restock inventory           (DML UPDATE)
-- ----------------------------------------------------------------------------
-- Increase price of the Bluetooth Speaker by 10%
UPDATE Products
SET Price = Price * 1.10
WHERE ProductName = 'Bluetooth Speaker';

-- Restock the Wireless Mouse by adding 25 units
UPDATE Products
SET StockQuantity = StockQuantity + 25
WHERE ProductName = 'Wireless Mouse';

-- ----------------------------------------------------------------------------
-- FEATURE 6 : Cancel / delete an order                             (DML DELETE)
--   A customer cancels a freshly placed order. Deleting the order row also
--   removes its OrderItems and Payment automatically (ON DELETE CASCADE).
-- ----------------------------------------------------------------------------
-- Create a demo order that is then cancelled:
INSERT INTO Orders (CustomerID, Status, TotalAmount) VALUES (5, 'Cancelled', 1500.00);
SET @cancelOrder = LAST_INSERT_ID();
INSERT INTO OrderItems (OrderID, ProductID, Quantity, UnitPrice)
VALUES (@cancelOrder, 1, 1, 1500.00);

-- Cancel it: the matching OrderItems are removed by the cascade.
DELETE FROM Orders
WHERE OrderID = @cancelOrder;

-- ----------------------------------------------------------------------------
-- FEATURE 7 : Search & filter products                  (DML SELECT + WHERE)
--   Find Electronics priced between 2000 and 7000, name contains 'er',
--   cheapest first.
-- ----------------------------------------------------------------------------
SELECT p.ProductID, p.ProductName, c.CategoryName, p.Price, p.StockQuantity
FROM Products p
JOIN Categories c ON p.CategoryID = c.CategoryID
WHERE c.CategoryName = 'Electronics'
  AND p.Price BETWEEN 2000 AND 7000
  AND p.ProductName LIKE '%er%'
ORDER BY p.Price ASC;

-- ----------------------------------------------------------------------------
-- FEATURE 8 : View a customer's complete order history        (multi-table JOIN)
-- ----------------------------------------------------------------------------
SELECT  cu.FullName,
        o.OrderID,
        o.OrderDate,
        o.Status,
        p.ProductName,
        oi.Quantity,
        oi.UnitPrice,
        (oi.Quantity * oi.UnitPrice) AS LineTotal
FROM Customers  cu
JOIN Orders     o  ON cu.CustomerID = o.CustomerID
JOIN OrderItems oi ON o.OrderID     = oi.OrderID
JOIN Products   p  ON oi.ProductID  = p.ProductID
WHERE cu.FullName = 'Ali Raza'
ORDER BY o.OrderDate, o.OrderID;

-- ----------------------------------------------------------------------------
-- FEATURE 9 : Average rating per product            (JOIN + GROUP BY + AVG)
--   Includes products with no reviews via LEFT JOIN.
-- ----------------------------------------------------------------------------
SELECT  p.ProductName,
        COUNT(r.ReviewID)            AS TotalReviews,
        ROUND(AVG(r.Rating), 2)      AS AverageRating
FROM Products p
LEFT JOIN Reviews r ON p.ProductID = r.ProductID
GROUP BY p.ProductID, p.ProductName
ORDER BY AverageRating DESC;

-- ----------------------------------------------------------------------------
-- FEATURE 10 : Best-selling products & revenue report
--             (JOIN + GROUP BY + SUM + HAVING + ORDER BY)
-- ----------------------------------------------------------------------------
SELECT  p.ProductName,
        SUM(oi.Quantity)                  AS UnitsSold,
        SUM(oi.Quantity * oi.UnitPrice)   AS Revenue
FROM OrderItems oi
JOIN Products   p ON oi.ProductID = p.ProductID
GROUP BY p.ProductID, p.ProductName
HAVING UnitsSold >= 1
ORDER BY Revenue DESC;


-- ============================================================================
--  SECTION 5 : A REUSABLE VIEW  (DDL)
--  Convenient order summary joining customer + totals.
-- ============================================================================
CREATE OR REPLACE VIEW vw_OrderSummary AS
SELECT  o.OrderID,
        cu.FullName        AS Customer,
        o.OrderDate,
        o.Status,
        o.TotalAmount,
        pay.PaymentMethod,
        pay.PaymentStatus
FROM Orders o
JOIN Customers cu  ON o.CustomerID = cu.CustomerID
LEFT JOIN Payments pay ON o.OrderID = pay.OrderID;

-- Use the view:
SELECT * FROM vw_OrderSummary ORDER BY OrderID;


-- ============================================================================
--  SECTION 6 : ACCESS CONTROL  (DCL - CREATE USER, GRANT, REVOKE)
--  Two roles: a store manager (full data control) and a read-only analyst.
-- ============================================================================

-- Create database users
CREATE USER IF NOT EXISTS 'store_manager'@'localhost' IDENTIFIED BY 'Manager@123';
CREATE USER IF NOT EXISTS 'sales_analyst'@'localhost' IDENTIFIED BY 'Analyst@123';

-- GRANT : manager can read and modify all store data
GRANT SELECT, INSERT, UPDATE, DELETE
ON ecommerce_store.*
TO 'store_manager'@'localhost';

-- GRANT : analyst can only read reporting tables/views
GRANT SELECT ON ecommerce_store.vw_OrderSummary TO 'sales_analyst'@'localhost';
GRANT SELECT ON ecommerce_store.Products        TO 'sales_analyst'@'localhost';
GRANT SELECT ON ecommerce_store.OrderItems      TO 'sales_analyst'@'localhost';

-- REVOKE : remove DELETE rights from the manager (audit policy change)
REVOKE DELETE ON ecommerce_store.* FROM 'store_manager'@'localhost';

-- Apply privilege changes
FLUSH PRIVILEGES;

-- ============================================================================
--  END OF SCRIPT
-- ============================================================================
