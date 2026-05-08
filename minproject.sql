-- Khởi tạo Database
CREATE DATABASE SalesManagement_DB;
USE SalesManagement_DB;

-- Bảng Danh mục (Category)
CREATE TABLE Category (
    CategoryID INT AUTO_INCREMENT PRIMARY KEY,
    CategoryName NVARCHAR(100) NOT NULL UNIQUE
);

-- Bảng Sản phẩm (Product)
CREATE TABLE Product (
    ProductID INT AUTO_INCREMENT PRIMARY KEY,
    ProductName NVARCHAR(200) NOT NULL,
    Price DECIMAL(18, 2) NOT NULL CHECK (Price > 0),
    CategoryID INT,
    FOREIGN KEY (CategoryID) REFERENCES Category(CategoryID)
);

-- Bảng Khách hàng (Customer)
CREATE TABLE Customer (
    CustomerID INT AUTO_INCREMENT PRIMARY KEY,
    FullName NVARCHAR(150) NOT NULL,
    Email VARCHAR(100) UNIQUE NOT NULL,
    Gender TINYINT COMMENT '0: Nữ, 1: Nam',
    BirthDate DATE
);

-- Bảng Đơn hàng (Orders)
CREATE TABLE Orders (
    OrderID INT AUTO_INCREMENT PRIMARY KEY,
    CustomerID INT,
    OrderDate DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (CustomerID) REFERENCES Customer(CustomerID)
);

-- Bảng Chi tiết đơn hàng (Order_Detail)
CREATE TABLE Order_Detail (
    OrderID INT,
    ProductID INT,
    Quantity INT NOT NULL CHECK (Quantity > 0),
    UnitPrice DECIMAL(18, 2) NOT NULL,
    PRIMARY KEY (OrderID, ProductID),
    FOREIGN KEY (OrderID) REFERENCES Orders(OrderID),
    FOREIGN KEY (ProductID) REFERENCES Product(ProductID)
);


-- Nhập Danh mục
INSERT INTO Category (CategoryName) VALUES 
('Điện tử'), ('Gia dụng'), ('Thời trang'), ('Thực phẩm'), ('Sách');

-- Nhập Sản phẩm
INSERT INTO Product (ProductName, Price, CategoryID) VALUES 
('iPhone 15', 25000000, 1), 
('Tủ lạnh Samsung', 12000000, 2), 
('Áo sơ mi', 500000, 3), 
('Sữa tươi', 30000, 4), 
('SQL Nâng cao', 150000, 5),
('Laptop Dell', 20000000, 1); -- Thêm 1 sp điện tử để test

-- Nhập Khách hàng
INSERT INTO Customer (FullName, Email, Gender, BirthDate) VALUES 
('Nguyễn Văn A', 'a@gmail.com', 1, '2000-05-15'),
('Trần Thị B', 'b@gmail.com', 0, '1995-10-20'),
('Lê Văn C', 'c@gmail.com', 1, '2005-02-10'),
('Phạm Minh D', 'd@gmail.com', 1, '1990-12-30'),
('Hoàng Anh E', 'e@gmail.com', 0, '2002-08-05');

-- Nhập Đơn hàng
INSERT INTO Orders (CustomerID, OrderDate) VALUES 
(1, '2023-10-01'), (2, '2023-10-05'), (1, '2023-10-10'), (4, '2023-10-15'), (3, '2023-10-20');

-- Nhập Chi tiết đơn hàng
INSERT INTO Order_Detail (OrderID, ProductID, Quantity, UnitPrice) VALUES 
(1, 1, 1, 25000000), 
(2, 2, 1, 12000000), 
(3, 3, 2, 500000), 
(4, 4, 10, 30000), 
(5, 5, 1, 150000);

-- Cập nhật & Xóa
UPDATE Product SET Price = 24500000 WHERE ProductID = 1;
UPDATE Customer SET Email = 'nguyenvana_new@gmail.com' WHERE CustomerID = 1;
DELETE FROM Order_Detail WHERE OrderID = 5 AND ProductID = 5;

-- 1. Hiển thị giới tính bằng CASE
SELECT FullName, Email, 
       CASE WHEN Gender = 1 THEN 'Nam' ELSE 'Nữ' END AS GioiTinhText
FROM Customer;

-- 2. 3 khách hàng trẻ tuổi nhất
SELECT FullName, (YEAR(CURDATE()) - YEAR(BirthDate)) AS Age
FROM Customer
ORDER BY BirthDate DESC
LIMIT 3;

-- 3. JOIN lấy tên khách và đơn hàng
SELECT O.OrderID, O.OrderDate, C.FullName
FROM Orders O
INNER JOIN Customer C ON O.CustomerID = C.CustomerID;

-- 4. Thống kê sản phẩm theo danh mục (>= 2 SP)
SELECT C.CategoryName, COUNT(P.ProductID) AS TotalProduct
FROM Category C
JOIN Product P ON C.CategoryID = P.CategoryID
GROUP BY C.CategoryName
HAVING TotalProduct >= 2;

-- 5. SP có giá > giá trung bình (Scalar Subquery)
SELECT ProductName, Price
FROM Product
WHERE Price > (SELECT AVG(Price) FROM Product);

-- 6. Khách chưa từng mua hàng (Column Subquery)
-- Lưu ý: Khách hàng số 5 trong dữ liệu mẫu chưa có đơn hàng
SELECT * FROM Customer
WHERE CustomerID NOT IN (SELECT DISTINCT CustomerID FROM Orders);

-- 7. Doanh thu danh mục > 120% trung bình
SELECT CategoryID, SUM(Quantity * UnitPrice) as Revenue
FROM Order_Detail od
JOIN Product p ON od.ProductID = p.ProductID
GROUP BY CategoryID
HAVING Revenue > (
    SELECT AVG(TotalRev) * 1.2 
    FROM (SELECT SUM(Quantity * UnitPrice) as TotalRev 
          FROM Order_Detail od2 
          JOIN Product p2 ON od2.ProductID = p2.ProductID 
          GROUP BY CategoryID) as Sub
);

-- 8. Sản phẩm đắt nhất mỗi danh mục (Correlated Subquery)
SELECT ProductName, Price, CategoryID
FROM Product p1
WHERE Price = (
    SELECT MAX(Price) FROM Product p2 
    WHERE p2.CategoryID = p1.CategoryID
);

-- 9. Khách hàng mua 'Điện tử' (Subquery 4 cấp)
SELECT FullName FROM Customer
WHERE CustomerID IN (
    SELECT CustomerID FROM Orders WHERE OrderID IN (
        SELECT OrderID FROM Order_Detail WHERE ProductID IN (
            SELECT ProductID FROM Product WHERE CategoryID IN (
                SELECT CategoryID FROM Category WHERE CategoryName = 'Điện tử'
            )
        )
    )
);