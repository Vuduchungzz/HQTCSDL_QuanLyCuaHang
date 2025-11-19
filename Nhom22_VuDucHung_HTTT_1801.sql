--   CHƯƠNG 4 – TẠO DATABASE + BẢNG + DỮ LIỆU MẪU

-- Tạo database chính của hệ thống quản lý chuỗi cửa hàng
CREATE DATABASE ChainStoreManagement;
GO
USE ChainStoreManagement;
GO


-- 4.1 Tạo bảng: Khởi tạo cấu trúc bảng của toàn bộ hệ thống


-- Bảng Cửa hàng
CREATE TABLE Store (
    StoreID INT IDENTITY(1,1) PRIMARY KEY,        -- Khóa chính tự tăng
    StoreName NVARCHAR(100) NOT NULL,             -- Tên cửa hàng
    Address NVARCHAR(200) NOT NULL                -- Địa chỉ cửa hàng
);

-- Bảng Nhân viên
CREATE TABLE Employee (
    EmployeeID INT IDENTITY(1,1) PRIMARY KEY,     -- Khóa chính
    EmployeeName NVARCHAR(100) NOT NULL,          -- Tên nhân viên
    Position NVARCHAR(100) NOT NULL,              -- Chức vụ
    StoreID INT NOT NULL,                         -- FK liên kết tới Store
    FOREIGN KEY (StoreID) REFERENCES Store(StoreID)
);

-- Bảng Sản phẩm
CREATE TABLE Product (
    ProductID INT IDENTITY(1,1) PRIMARY KEY,      -- Khóa chính
    ProductName NVARCHAR(150) NOT NULL,           -- Tên sản phẩm
    UnitPrice DECIMAL(12,2) NOT NULL CHECK (UnitPrice > 0),   -- Đơn giá
    Stock INT NOT NULL CHECK (Stock >= 0)         -- Tồn kho
);

-- Bảng Khách hàng
CREATE TABLE Customer (
    CustomerID INT IDENTITY(1,1) PRIMARY KEY,     -- Khóa chính
    CustomerName NVARCHAR(100) NOT NULL,          -- Tên khách hàng
    Address NVARCHAR(200)                         -- Địa chỉ
);

-- Bảng Đơn hàng
CREATE TABLE Orders (
    OrderID INT IDENTITY(1,1) PRIMARY KEY,        -- Khóa chính
    StoreID INT NOT NULL,                         -- FK cửa hàng
    CustomerID INT NOT NULL,                      -- FK khách hàng
    OrderDate DATE NOT NULL DEFAULT GETDATE(),    -- Ngày đặt hàng
    FOREIGN KEY (StoreID) REFERENCES Store(StoreID),
    FOREIGN KEY (CustomerID) REFERENCES Customer(CustomerID)
);

-- Bảng Chi tiết đơn hàng
CREATE TABLE OrderDetail (
    OrderDetailID INT IDENTITY(1,1) PRIMARY KEY,  -- Khóa chính
    OrderID INT NOT NULL,                         -- FK đơn hàng
    ProductID INT NOT NULL,                       -- FK sản phẩm
    Quantity INT NOT NULL CHECK (Quantity > 0),   -- Số lượng
    Price DECIMAL(12,2) NOT NULL CHECK (Price > 0), -- Giá tại thời điểm bán
    FOREIGN KEY (OrderID) REFERENCES Orders(OrderID),
    FOREIGN KEY (ProductID) REFERENCES Product(ProductID)
);

-- Bảng Doanh thu
CREATE TABLE Revenue (
    RevenueID INT IDENTITY(1,1) PRIMARY KEY,      -- Khóa chính
    StoreID INT NOT NULL,                         -- FK cửa hàng
    SaleDate DATE NOT NULL,                       -- Ngày doanh thu
    Amount DECIMAL(12,2) NOT NULL CHECK (Amount >= 0), -- Số tiền doanh thu
    FOREIGN KEY (StoreID) REFERENCES Store(StoreID)
);


-- 4.1 Chèn dữ liệu mẫu vào các bảng để phục vụ test hệ thống

INSERT INTO Store (StoreName, Address) VALUES
(N'Cửa hàng 1', N'Hà Nội'),
(N'Cửa hàng 2', N'Hồ Chí Minh'),
(N'Cửa hàng 3', N'Đà Nẵng'),
(N'Cửa hàng 4', N'Hải Phòng'),
(N'Cửa hàng 5', N'Cần Thơ');

INSERT INTO Employee (EmployeeName, Position, StoreID) VALUES
(N'Nguyễn Văn A', N'Quản lý', 1),
(N'Trần Thị B', N'Bán hàng', 1),
(N'Lê Văn C', N'Nhân viên', 2),
(N'Phạm Thị D', N'Thu ngân', 3),
(N'Hoàng Văn E', N'Bảo vệ', 2);

INSERT INTO Product (ProductName, UnitPrice, Stock) VALUES
(N'Cà phê gói', 50000, 120),
(N'Bánh quy', 35000, 80),
(N'Nước suối', 10000, 300),
(N'Kẹo dẻo', 25000, 200),
(N'Sữa hộp', 22000, 150);

INSERT INTO Customer (CustomerName, Address) VALUES
(N'Nguyễn An', N'Hà Nội'),
(N'Trần Hùng', N'HCM'),
(N'Lê Thu', N'Đà Nẵng'),
(N'Phạm Minh', N'Hải Phòng'),
(N'Hoàng Hải', N'Cần Thơ');

INSERT INTO Orders (StoreID, CustomerID, OrderDate) VALUES
(1, 1, '2025-11-01'),
(1, 2, '2025-11-02'),
(2, 3, '2025-11-01'),
(3, 4, '2025-11-03'),
(4, 5, '2025-11-01');

INSERT INTO OrderDetail (OrderID, ProductID, Quantity, Price) VALUES
(1, 1, 2, 50000),
(1, 2, 1, 35000),
(2, 3, 5, 10000),
(3, 4, 2, 25000),
(4, 5, 3, 22000);

INSERT INTO Revenue (StoreID, SaleDate, Amount) VALUES
(1, '2025-11-01', 5000000),
(1, '2025-11-02', 3500000),
(2, '2025-11-01', 4200000),
(3, '2025-11-01', 2800000),
(4, '2025-11-01', 3100000);



--   CHƯƠNG 5 – OBJECTS: INDEX + VIEW + SP + FUNCTION + TRIGGER
--   Tạo các đối tượng nâng cao trong CSDL


-- 5.1 INDEXES (tối ưu tốc độ truy vấn)

CREATE INDEX IDX_ProductName ON Product(ProductName);           -- Index tìm sản phẩm theo tên
CREATE INDEX IDX_Revenue_SaleDate ON Revenue(SaleDate);         -- Index lọc doanh thu theo ngày
CREATE INDEX IDX_Order_StoreID ON Orders(StoreID);              -- Index lọc hóa đơn theo cửa hàng

-- Truy vấn test Index
SELECT * FROM Product WHERE ProductName LIKE N'%cà%';
SELECT * FROM Revenue WHERE SaleDate = '2025-11-01';
SELECT * FROM Orders WHERE StoreID = 1;



-- 5.2 VIEW (bảng ảo dùng để tổng hợp dữ liệu phức tạp)

-- View tổng doanh thu từng cửa hàng
CREATE VIEW vw_TotalRevenueByStore AS
SELECT S.StoreID, S.StoreName, SUM(R.Amount) AS TotalRevenue
FROM Store S
LEFT JOIN Revenue R ON S.StoreID = R.StoreID
GROUP BY S.StoreID, S.StoreName;

SELECT * FROM vw_TotalRevenueByStore;     -- Truy vấn view

-- View thông tin hóa đơn đầy đủ
CREATE VIEW vw_OrderFullInfo AS
SELECT O.OrderID, C.CustomerName, S.StoreName,
       OD.ProductID, P.ProductName, OD.Quantity, OD.Price, O.OrderDate
FROM Orders O
JOIN Customer C ON O.CustomerID = C.CustomerID
JOIN Store S ON O.StoreID = S.StoreID
JOIN OrderDetail OD ON O.OrderID = OD.OrderID
JOIN Product P ON P.ProductID = OD.ProductID;

SELECT * FROM vw_OrderFullInfo;



-- 5.3 STORED PROCEDURES (các thủ tục thực thi nhiều lần)

-- SP lọc hóa đơn theo khoảng thời gian
CREATE PROCEDURE sp_GetOrdersByDate
    @FromDate DATE,
    @ToDate DATE
AS
BEGIN
    SELECT * FROM Orders
    WHERE OrderDate BETWEEN @FromDate AND @ToDate;
END;

EXEC sp_GetOrdersByDate '2025-11-01', '2025-11-03';  -- Gọi SP


-- SP tính tổng tiền đơn hàng
CREATE PROCEDURE sp_OrderAmount
    @OrderID INT
AS
BEGIN
    SELECT SUM(Quantity * Price) AS TotalAmount
    FROM OrderDetail
    WHERE OrderID = @OrderID;
END;

EXEC sp_OrderAmount 1;    -- Test SP



-- 5.4 FUNCTIONS (hàm tự định nghĩa dùng trong SELECT)

-- Hàm tính tổng doanh thu cửa hàng
CREATE FUNCTION fn_StoreRevenue(@StoreID INT)
RETURNS DECIMAL(12,2)
AS
BEGIN
    DECLARE @Total DECIMAL(12,2);
    SELECT @Total = SUM(Amount) FROM Revenue WHERE StoreID = @StoreID;
    RETURN @Total;
END;

SELECT dbo.fn_StoreRevenue(1);     -- Gọi hàm


-- Hàm đếm số lượng sản phẩm trong đơn
CREATE FUNCTION fn_OrderItemCount(@OrderID INT)
RETURNS INT
AS
BEGIN
    DECLARE @Count INT;
    SELECT @Count = SUM(Quantity) FROM OrderDetail WHERE OrderID = @OrderID;
    RETURN @Count;
END;

SELECT dbo.fn_OrderItemCount(1);   -- Gọi hàm



-- 5.5 TRIGGERS (tự động kiểm soát dữ liệu khi INSERT/UPDATE/DELETE)

-- Trigger ngăn doanh thu âm
CREATE TRIGGER trg_Revenue_NoNegative
ON Revenue
FOR INSERT
AS
BEGIN
    IF EXISTS (SELECT * FROM inserted WHERE Amount < 0)
    BEGIN
        RAISERROR ('Doanh thu không được âm!', 16, 1);
        ROLLBACK TRANSACTION;
    END
END;

INSERT INTO Revenue (StoreID, SaleDate, Amount)
VALUES (1, '2025-11-05', 3000000);     -- Test Trigger hợp lệ


-- Trigger tự trừ tồn kho khi bán hàng
CREATE TRIGGER trg_UpdateStock_AfterOrder
ON OrderDetail
FOR INSERT
AS
BEGIN
    UPDATE Product
    SET Stock = Stock - i.Quantity
    FROM Product P
    JOIN inserted i ON P.ProductID = i.ProductID;

    IF EXISTS (SELECT * FROM Product WHERE Stock < 0)
    BEGIN
        RAISERROR ('Không đủ hàng trong kho!', 16, 1);
        ROLLBACK TRANSACTION;
    END
END;

INSERT INTO OrderDetail (OrderID, ProductID, Quantity, Price)
VALUES (1, 1, 5, 50000);     -- Test Trigger trừ kho

SELECT * FROM Product WHERE ProductID = 1;   -- Kiểm tra tồn kho cập nhật đúng chưa



--   CHƯƠNG 6 – BẢO MẬT & QUẢN TRỊ CSDL
--   Bao gồm phân quyền, tạo user, backup dữ liệu, tối ưu hiệu suất


-- 6.1 QUẢN LÝ NGƯỜI DÙNG & PHÂN QUYỀN

CREATE LOGIN user_viewer WITH PASSWORD = 'Password123!';  -- Tạo login server
CREATE USER user_viewer FOR LOGIN user_viewer;            -- Tạo user trong DB

GRANT SELECT ON Store TO user_viewer;                     -- Cho phép đọc bảng Store
GRANT SELECT ON Product TO user_viewer;                   -- Cho phép đọc bảng Product

CREATE ROLE data_editor;                                  -- Tạo role nhóm quyền
GRANT SELECT, INSERT ON Product TO data_editor;           -- Quyền cho role
ALTER ROLE data_editor ADD MEMBER user_viewer;            -- Thêm user vào role

REVOKE SELECT ON Product FROM user_viewer;                -- Thu hồi quyền


-- 6.2 BẢO MẬT CSDL – Tạo view ẩn thông tin nhạy cảm

CREATE VIEW vw_CustomerBasic AS
SELECT CustomerID, CustomerName
FROM Customer;        -- Không hiển thị Address (dữ liệu nhạy cảm)

SELECT * FROM vw_CustomerBasic;


-- 6.3 BACKUP & RESTORE – Sao lưu database vào thư mục máy

BACKUP DATABASE ChainStoreManagement
TO DISK = 'D:\SQL_sever\ChainStore_FULL.bak';            -- Backup full

BACKUP DATABASE ChainStoreManagement
TO DISK = 'D:\SQL_sever\ChainStore_DIFF.bak'
WITH DIFFERENTIAL;                                      -- Backup khác biệt


-- 6.4 TỐI ƯU HIỆU SUẤT

SELECT ProductName, UnitPrice FROM Product;               -- Tránh SELECT *
SELECT * FROM Revenue WHERE SaleDate = '2025-11-01';      -- Tối ưu nhờ Index

SELECT O.OrderID, C.CustomerName                         -- Tối ưu JOIN
FROM Orders O
JOIN Customer C ON O.CustomerID = C.CustomerID;

SELECT * FROM sys.dm_exec_query_stats;                   -- Xem truy vấn chậm
