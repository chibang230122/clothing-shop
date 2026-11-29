-- Safe additive migration; SQL Server. Backup first. No demo users/orders or invented historical values.
USE [ClothingShopDB];
GO
SET NOCOUNT ON;
SET XACT_ABORT ON;
BEGIN TRY
IF DB_NAME() <> N'ClothingShopDB' THROW 51000,N'Wrong database',1;
BEGIN TRANSACTION;
EXEC sys.sp_executesql N'IF OBJECT_ID(N''dbo.Roles'',N''U'') IS NULL CREATE TABLE dbo.Roles (
                       RoleId INT IDENTITY(1,1) PRIMARY KEY,
                       RoleName NVARCHAR(30) NOT NULL UNIQUE);';
EXEC sys.sp_executesql N'IF COL_LENGTH(N''dbo.Roles'',N''RoleId'') IS NULL BEGIN ALTER TABLE dbo.[Roles] ADD [RoleId] INT IDENTITY(1,1) NOT NULL PRIMARY KEY; END;';
EXEC sys.sp_executesql N'IF COL_LENGTH(N''dbo.Roles'',N''RoleName'') IS NULL BEGIN IF EXISTS (SELECT 1 FROM dbo.[Roles]) THROW 51001, N''Missing required column Roles.RoleName: source values needed; no invented data.'', 1; ALTER TABLE dbo.[Roles] ADD [RoleName] NVARCHAR(30) NOT NULL; END;';
EXEC sys.sp_executesql N'IF EXISTS (SELECT 1 FROM dbo.[Roles] WHERE [RoleName] IS NULL) THROW 51002, N''NULL in required column Roles.RoleName: source values needed.'', 1;';
EXEC sys.sp_executesql N'IF OBJECT_ID(N''dbo.Users'',N''U'') IS NULL CREATE TABLE dbo.Users (
                       UserId INT IDENTITY(1,1) PRIMARY KEY,
                       RoleId INT NOT NULL,
                       FullName NVARCHAR(100) NOT NULL,
                       Email NVARCHAR(150) NOT NULL UNIQUE,
                       Phone VARCHAR(20) NULL,
                       GoogleSubject VARCHAR(255) NULL,
                       PasswordHash NVARCHAR(255) NOT NULL,
                       Address NVARCHAR(300) NULL,
                       IsActive BIT NOT NULL DEFAULT 1,
                       CreatedAt DATETIME2(0) NOT NULL DEFAULT SYSDATETIME(),
                       CONSTRAINT FK_Users_Roles FOREIGN KEY (RoleId) REFERENCES Roles(RoleId));';
EXEC sys.sp_executesql N'IF COL_LENGTH(N''dbo.Users'',N''UserId'') IS NULL BEGIN ALTER TABLE dbo.[Users] ADD [UserId] INT IDENTITY(1,1) NOT NULL PRIMARY KEY; END;';
EXEC sys.sp_executesql N'IF COL_LENGTH(N''dbo.Users'',N''RoleId'') IS NULL BEGIN IF EXISTS (SELECT 1 FROM dbo.[Users]) THROW 51001, N''Missing required column Users.RoleId: source values needed; no invented data.'', 1; ALTER TABLE dbo.[Users] ADD [RoleId] INT NOT NULL; END;';
EXEC sys.sp_executesql N'IF EXISTS (SELECT 1 FROM dbo.[Users] WHERE [RoleId] IS NULL) THROW 51002, N''NULL in required column Users.RoleId: source values needed.'', 1;';
EXEC sys.sp_executesql N'IF COL_LENGTH(N''dbo.Users'',N''FullName'') IS NULL BEGIN IF EXISTS (SELECT 1 FROM dbo.[Users]) THROW 51001, N''Missing required column Users.FullName: source values needed; no invented data.'', 1; ALTER TABLE dbo.[Users] ADD [FullName] NVARCHAR(100) NOT NULL; END;';
EXEC sys.sp_executesql N'IF EXISTS (SELECT 1 FROM dbo.[Users] WHERE [FullName] IS NULL) THROW 51002, N''NULL in required column Users.FullName: source values needed.'', 1;';
EXEC sys.sp_executesql N'IF COL_LENGTH(N''dbo.Users'',N''Email'') IS NULL BEGIN IF EXISTS (SELECT 1 FROM dbo.[Users]) THROW 51001, N''Missing required column Users.Email: source values needed; no invented data.'', 1; ALTER TABLE dbo.[Users] ADD [Email] NVARCHAR(150) NOT NULL; END;';
EXEC sys.sp_executesql N'IF EXISTS (SELECT 1 FROM dbo.[Users] WHERE [Email] IS NULL) THROW 51002, N''NULL in required column Users.Email: source values needed.'', 1;';
EXEC sys.sp_executesql N'IF COL_LENGTH(N''dbo.Users'',N''Phone'') IS NULL BEGIN ALTER TABLE dbo.[Users] ADD [Phone] VARCHAR(20) NULL; END;';
EXEC sys.sp_executesql N'IF COL_LENGTH(N''dbo.Users'',N''GoogleSubject'') IS NULL BEGIN ALTER TABLE dbo.[Users] ADD [GoogleSubject] VARCHAR(255) NULL; END;';
EXEC sys.sp_executesql N'IF COL_LENGTH(N''dbo.Users'',N''PasswordHash'') IS NULL BEGIN IF EXISTS (SELECT 1 FROM dbo.[Users]) THROW 51001, N''Missing required column Users.PasswordHash: source values needed; no invented data.'', 1; ALTER TABLE dbo.[Users] ADD [PasswordHash] NVARCHAR(255) NOT NULL; END;';
EXEC sys.sp_executesql N'IF EXISTS (SELECT 1 FROM dbo.[Users] WHERE [PasswordHash] IS NULL) THROW 51002, N''NULL in required column Users.PasswordHash: source values needed.'', 1;';
EXEC sys.sp_executesql N'IF COL_LENGTH(N''dbo.Users'',N''Address'') IS NULL BEGIN ALTER TABLE dbo.[Users] ADD [Address] NVARCHAR(300) NULL; END;';
EXEC sys.sp_executesql N'IF COL_LENGTH(N''dbo.Users'',N''IsActive'') IS NULL BEGIN ALTER TABLE dbo.[Users] ADD [IsActive] BIT NOT NULL DEFAULT 1 WITH VALUES; END;';
EXEC sys.sp_executesql N'UPDATE dbo.[Users] SET [IsActive] = 1 WHERE [IsActive] IS NULL;';
EXEC sys.sp_executesql N'IF EXISTS (SELECT 1 FROM dbo.[Users] WHERE [IsActive] IS NULL) THROW 51002, N''NULL in required column Users.IsActive: source values needed.'', 1;';
EXEC sys.sp_executesql N'IF COL_LENGTH(N''dbo.Users'',N''CreatedAt'') IS NULL BEGIN ALTER TABLE dbo.[Users] ADD [CreatedAt] DATETIME2(0) NOT NULL DEFAULT SYSDATETIME() WITH VALUES; END;';
EXEC sys.sp_executesql N'UPDATE dbo.[Users] SET [CreatedAt] = SYSDATETIME() WHERE [CreatedAt] IS NULL;';
EXEC sys.sp_executesql N'IF EXISTS (SELECT 1 FROM dbo.[Users] WHERE [CreatedAt] IS NULL) THROW 51002, N''NULL in required column Users.CreatedAt: source values needed.'', 1;';
EXEC sys.sp_executesql N'IF OBJECT_ID(N''dbo.Categories'',N''U'') IS NULL CREATE TABLE dbo.Categories (
                            CategoryId INT IDENTITY(1,1) PRIMARY KEY,
                            CategoryName NVARCHAR(100) NOT NULL UNIQUE,
                            Description NVARCHAR(500) NULL,
                            IsActive BIT NOT NULL DEFAULT 1);';
EXEC sys.sp_executesql N'IF COL_LENGTH(N''dbo.Categories'',N''CategoryId'') IS NULL BEGIN ALTER TABLE dbo.[Categories] ADD [CategoryId] INT IDENTITY(1,1) NOT NULL PRIMARY KEY; END;';
EXEC sys.sp_executesql N'IF COL_LENGTH(N''dbo.Categories'',N''CategoryName'') IS NULL BEGIN IF EXISTS (SELECT 1 FROM dbo.[Categories]) THROW 51001, N''Missing required column Categories.CategoryName: source values needed; no invented data.'', 1; ALTER TABLE dbo.[Categories] ADD [CategoryName] NVARCHAR(100) NOT NULL; END;';
EXEC sys.sp_executesql N'IF EXISTS (SELECT 1 FROM dbo.[Categories] WHERE [CategoryName] IS NULL) THROW 51002, N''NULL in required column Categories.CategoryName: source values needed.'', 1;';
EXEC sys.sp_executesql N'IF COL_LENGTH(N''dbo.Categories'',N''Description'') IS NULL BEGIN ALTER TABLE dbo.[Categories] ADD [Description] NVARCHAR(500) NULL; END;';
EXEC sys.sp_executesql N'IF COL_LENGTH(N''dbo.Categories'',N''IsActive'') IS NULL BEGIN ALTER TABLE dbo.[Categories] ADD [IsActive] BIT NOT NULL DEFAULT 1 WITH VALUES; END;';
EXEC sys.sp_executesql N'UPDATE dbo.[Categories] SET [IsActive] = 1 WHERE [IsActive] IS NULL;';
EXEC sys.sp_executesql N'IF EXISTS (SELECT 1 FROM dbo.[Categories] WHERE [IsActive] IS NULL) THROW 51002, N''NULL in required column Categories.IsActive: source values needed.'', 1;';
EXEC sys.sp_executesql N'IF OBJECT_ID(N''dbo.Products'',N''U'') IS NULL CREATE TABLE dbo.Products (
                          ProductId INT IDENTITY(1,1) PRIMARY KEY,
                          CategoryId INT NOT NULL,
                          ProductName NVARCHAR(200) NOT NULL,
                          Description NVARCHAR(MAX) NULL,
                          BasePrice DECIMAL(18,2) NOT NULL CHECK (BasePrice >= 0),
                          ImageUrl NVARCHAR(500) NULL,
                          IsActive BIT NOT NULL DEFAULT 1,
                          CreatedAt DATETIME2(0) NOT NULL DEFAULT SYSDATETIME(),
                          CONSTRAINT FK_Products_Categories FOREIGN KEY (CategoryId) REFERENCES Categories(CategoryId),
 Version BIGINT NOT NULL DEFAULT 0);';
EXEC sys.sp_executesql N'IF COL_LENGTH(N''dbo.Products'',N''ProductId'') IS NULL BEGIN ALTER TABLE dbo.[Products] ADD [ProductId] INT IDENTITY(1,1) NOT NULL PRIMARY KEY; END;';
EXEC sys.sp_executesql N'IF COL_LENGTH(N''dbo.Products'',N''CategoryId'') IS NULL BEGIN IF EXISTS (SELECT 1 FROM dbo.[Products]) THROW 51001, N''Missing required column Products.CategoryId: source values needed; no invented data.'', 1; ALTER TABLE dbo.[Products] ADD [CategoryId] INT NOT NULL; END;';
EXEC sys.sp_executesql N'IF EXISTS (SELECT 1 FROM dbo.[Products] WHERE [CategoryId] IS NULL) THROW 51002, N''NULL in required column Products.CategoryId: source values needed.'', 1;';
EXEC sys.sp_executesql N'IF COL_LENGTH(N''dbo.Products'',N''ProductName'') IS NULL BEGIN IF EXISTS (SELECT 1 FROM dbo.[Products]) THROW 51001, N''Missing required column Products.ProductName: source values needed; no invented data.'', 1; ALTER TABLE dbo.[Products] ADD [ProductName] NVARCHAR(200) NOT NULL; END;';
EXEC sys.sp_executesql N'IF EXISTS (SELECT 1 FROM dbo.[Products] WHERE [ProductName] IS NULL) THROW 51002, N''NULL in required column Products.ProductName: source values needed.'', 1;';
EXEC sys.sp_executesql N'IF COL_LENGTH(N''dbo.Products'',N''Description'') IS NULL BEGIN ALTER TABLE dbo.[Products] ADD [Description] NVARCHAR(MAX) NULL; END;';
EXEC sys.sp_executesql N'IF COL_LENGTH(N''dbo.Products'',N''BasePrice'') IS NULL BEGIN IF EXISTS (SELECT 1 FROM dbo.[Products]) THROW 51001, N''Missing required column Products.BasePrice: source values needed; no invented data.'', 1; ALTER TABLE dbo.[Products] ADD [BasePrice] DECIMAL(18,2) NOT NULL; END;';
EXEC sys.sp_executesql N'IF EXISTS (SELECT 1 FROM dbo.[Products] WHERE [BasePrice] IS NULL) THROW 51002, N''NULL in required column Products.BasePrice: source values needed.'', 1;';
EXEC sys.sp_executesql N'IF COL_LENGTH(N''dbo.Products'',N''ImageUrl'') IS NULL BEGIN ALTER TABLE dbo.[Products] ADD [ImageUrl] NVARCHAR(500) NULL; END;';
EXEC sys.sp_executesql N'IF COL_LENGTH(N''dbo.Products'',N''IsActive'') IS NULL BEGIN ALTER TABLE dbo.[Products] ADD [IsActive] BIT NOT NULL DEFAULT 1 WITH VALUES; END;';
EXEC sys.sp_executesql N'UPDATE dbo.[Products] SET [IsActive] = 1 WHERE [IsActive] IS NULL;';
EXEC sys.sp_executesql N'IF EXISTS (SELECT 1 FROM dbo.[Products] WHERE [IsActive] IS NULL) THROW 51002, N''NULL in required column Products.IsActive: source values needed.'', 1;';
EXEC sys.sp_executesql N'IF COL_LENGTH(N''dbo.Products'',N''CreatedAt'') IS NULL BEGIN ALTER TABLE dbo.[Products] ADD [CreatedAt] DATETIME2(0) NOT NULL DEFAULT SYSDATETIME() WITH VALUES; END;';
EXEC sys.sp_executesql N'UPDATE dbo.[Products] SET [CreatedAt] = SYSDATETIME() WHERE [CreatedAt] IS NULL;';
EXEC sys.sp_executesql N'IF EXISTS (SELECT 1 FROM dbo.[Products] WHERE [CreatedAt] IS NULL) THROW 51002, N''NULL in required column Products.CreatedAt: source values needed.'', 1;';
EXEC sys.sp_executesql N'IF COL_LENGTH(N''dbo.Products'',N''Version'') IS NULL BEGIN ALTER TABLE dbo.[Products] ADD [Version] BIGINT NOT NULL DEFAULT 0 WITH VALUES; END;';
EXEC sys.sp_executesql N'UPDATE dbo.[Products] SET [Version] = 0 WHERE [Version] IS NULL;';
EXEC sys.sp_executesql N'IF EXISTS (SELECT 1 FROM dbo.[Products] WHERE [Version] IS NULL) THROW 51002, N''NULL in required column Products.Version: source values needed.'', 1;';
EXEC sys.sp_executesql N'IF OBJECT_ID(N''dbo.ProductVariants'',N''U'') IS NULL CREATE TABLE dbo.ProductVariants (
                                 VariantId INT IDENTITY(1,1) PRIMARY KEY,
                                 ProductId INT NOT NULL,
                                 SKU VARCHAR(50) NOT NULL UNIQUE,
                                 Size NVARCHAR(10) NOT NULL,
                                 Color NVARCHAR(40) NOT NULL,
                                 StockQuantity INT NOT NULL DEFAULT 0 CHECK (StockQuantity >= 0),
                                 IsActive BIT NOT NULL DEFAULT 1,
                                 CONSTRAINT UQ_ProductVariants_Product_Size_Color UNIQUE (ProductId, Size, Color),
                                 CONSTRAINT FK_ProductVariants_Products FOREIGN KEY (ProductId) REFERENCES Products(ProductId),
 Version BIGINT NOT NULL DEFAULT 0);';
EXEC sys.sp_executesql N'IF COL_LENGTH(N''dbo.ProductVariants'',N''VariantId'') IS NULL BEGIN ALTER TABLE dbo.[ProductVariants] ADD [VariantId] INT IDENTITY(1,1) NOT NULL PRIMARY KEY; END;';
EXEC sys.sp_executesql N'IF COL_LENGTH(N''dbo.ProductVariants'',N''ProductId'') IS NULL BEGIN IF EXISTS (SELECT 1 FROM dbo.[ProductVariants]) THROW 51001, N''Missing required column ProductVariants.ProductId: source values needed; no invented data.'', 1; ALTER TABLE dbo.[ProductVariants] ADD [ProductId] INT NOT NULL; END;';
EXEC sys.sp_executesql N'IF EXISTS (SELECT 1 FROM dbo.[ProductVariants] WHERE [ProductId] IS NULL) THROW 51002, N''NULL in required column ProductVariants.ProductId: source values needed.'', 1;';
EXEC sys.sp_executesql N'IF COL_LENGTH(N''dbo.ProductVariants'',N''SKU'') IS NULL BEGIN IF EXISTS (SELECT 1 FROM dbo.[ProductVariants]) THROW 51001, N''Missing required column ProductVariants.SKU: source values needed; no invented data.'', 1; ALTER TABLE dbo.[ProductVariants] ADD [SKU] VARCHAR(50) NOT NULL; END;';
EXEC sys.sp_executesql N'IF EXISTS (SELECT 1 FROM dbo.[ProductVariants] WHERE [SKU] IS NULL) THROW 51002, N''NULL in required column ProductVariants.SKU: source values needed.'', 1;';
EXEC sys.sp_executesql N'IF COL_LENGTH(N''dbo.ProductVariants'',N''Size'') IS NULL BEGIN IF EXISTS (SELECT 1 FROM dbo.[ProductVariants]) THROW 51001, N''Missing required column ProductVariants.Size: source values needed; no invented data.'', 1; ALTER TABLE dbo.[ProductVariants] ADD [Size] NVARCHAR(10) NOT NULL; END;';
EXEC sys.sp_executesql N'IF EXISTS (SELECT 1 FROM dbo.[ProductVariants] WHERE [Size] IS NULL) THROW 51002, N''NULL in required column ProductVariants.Size: source values needed.'', 1;';
EXEC sys.sp_executesql N'IF COL_LENGTH(N''dbo.ProductVariants'',N''Color'') IS NULL BEGIN IF EXISTS (SELECT 1 FROM dbo.[ProductVariants]) THROW 51001, N''Missing required column ProductVariants.Color: source values needed; no invented data.'', 1; ALTER TABLE dbo.[ProductVariants] ADD [Color] NVARCHAR(40) NOT NULL; END;';
EXEC sys.sp_executesql N'IF EXISTS (SELECT 1 FROM dbo.[ProductVariants] WHERE [Color] IS NULL) THROW 51002, N''NULL in required column ProductVariants.Color: source values needed.'', 1;';
EXEC sys.sp_executesql N'IF COL_LENGTH(N''dbo.ProductVariants'',N''StockQuantity'') IS NULL BEGIN ALTER TABLE dbo.[ProductVariants] ADD [StockQuantity] INT NOT NULL DEFAULT 0 WITH VALUES; END;';
EXEC sys.sp_executesql N'UPDATE dbo.[ProductVariants] SET [StockQuantity] = 0 WHERE [StockQuantity] IS NULL;';
EXEC sys.sp_executesql N'IF EXISTS (SELECT 1 FROM dbo.[ProductVariants] WHERE [StockQuantity] IS NULL) THROW 51002, N''NULL in required column ProductVariants.StockQuantity: source values needed.'', 1;';
EXEC sys.sp_executesql N'IF COL_LENGTH(N''dbo.ProductVariants'',N''IsActive'') IS NULL BEGIN ALTER TABLE dbo.[ProductVariants] ADD [IsActive] BIT NOT NULL DEFAULT 1 WITH VALUES; END;';
EXEC sys.sp_executesql N'UPDATE dbo.[ProductVariants] SET [IsActive] = 1 WHERE [IsActive] IS NULL;';
EXEC sys.sp_executesql N'IF EXISTS (SELECT 1 FROM dbo.[ProductVariants] WHERE [IsActive] IS NULL) THROW 51002, N''NULL in required column ProductVariants.IsActive: source values needed.'', 1;';
EXEC sys.sp_executesql N'IF COL_LENGTH(N''dbo.ProductVariants'',N''Version'') IS NULL BEGIN ALTER TABLE dbo.[ProductVariants] ADD [Version] BIGINT NOT NULL DEFAULT 0 WITH VALUES; END;';
EXEC sys.sp_executesql N'UPDATE dbo.[ProductVariants] SET [Version] = 0 WHERE [Version] IS NULL;';
EXEC sys.sp_executesql N'IF EXISTS (SELECT 1 FROM dbo.[ProductVariants] WHERE [Version] IS NULL) THROW 51002, N''NULL in required column ProductVariants.Version: source values needed.'', 1;';
EXEC sys.sp_executesql N'IF OBJECT_ID(N''dbo.Orders'',N''U'') IS NULL CREATE TABLE dbo.Orders (
                        OrderId BIGINT IDENTITY(1,1) PRIMARY KEY,
                        UserId INT NOT NULL,
                        OrderCode VARCHAR(30) NOT NULL UNIQUE,
                        OrderDate DATETIME2(0) NOT NULL DEFAULT SYSDATETIME(),
                        RecipientName NVARCHAR(100) NOT NULL,
                        RecipientPhone VARCHAR(20) NOT NULL,
                        ShippingAddress NVARCHAR(300) NOT NULL,
                        Subtotal DECIMAL(18,2) NOT NULL CHECK (Subtotal >= 0),
                        ShippingFee DECIMAL(18,2) NOT NULL DEFAULT 0 CHECK (ShippingFee >= 0),
                        TotalAmount DECIMAL(18,2) NOT NULL,
                        OrderStatus VARCHAR(20) NOT NULL DEFAULT ''PENDING''
                            CHECK (OrderStatus IN (''PENDING'',''CONFIRMED'',''PROCESSING'',''SHIPPING'',''COMPLETED'',''CANCELLED'',''RETURN_REQUESTED'',''RETURN_RECEIVED'',''RETURNED'')),
                        PaymentMethod VARCHAR(20) NOT NULL DEFAULT ''COD''
                            CHECK (PaymentMethod IN (''COD'',''BANK_TRANSFER'',''E_WALLET'')),
                        PaymentStatus VARCHAR(20) NOT NULL DEFAULT ''UNPAID''
                            CHECK (PaymentStatus IN (''UNPAID'',''PAID'',''FAILED'',''REFUNDED'')),
                        Note NVARCHAR(500) NULL,
                        CONSTRAINT CK_Orders_TotalAmount CHECK (TotalAmount = Subtotal + ShippingFee),
                        CONSTRAINT FK_Orders_Users FOREIGN KEY (UserId) REFERENCES Users(UserId));';
EXEC sys.sp_executesql N'IF COL_LENGTH(N''dbo.Orders'',N''OrderId'') IS NULL BEGIN ALTER TABLE dbo.[Orders] ADD [OrderId] BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY; END;';
EXEC sys.sp_executesql N'IF COL_LENGTH(N''dbo.Orders'',N''UserId'') IS NULL BEGIN IF EXISTS (SELECT 1 FROM dbo.[Orders]) THROW 51001, N''Missing required column Orders.UserId: source values needed; no invented data.'', 1; ALTER TABLE dbo.[Orders] ADD [UserId] INT NOT NULL; END;';
EXEC sys.sp_executesql N'IF EXISTS (SELECT 1 FROM dbo.[Orders] WHERE [UserId] IS NULL) THROW 51002, N''NULL in required column Orders.UserId: source values needed.'', 1;';
EXEC sys.sp_executesql N'IF COL_LENGTH(N''dbo.Orders'',N''OrderCode'') IS NULL BEGIN IF EXISTS (SELECT 1 FROM dbo.[Orders]) THROW 51001, N''Missing required column Orders.OrderCode: source values needed; no invented data.'', 1; ALTER TABLE dbo.[Orders] ADD [OrderCode] VARCHAR(30) NOT NULL; END;';
EXEC sys.sp_executesql N'IF EXISTS (SELECT 1 FROM dbo.[Orders] WHERE [OrderCode] IS NULL) THROW 51002, N''NULL in required column Orders.OrderCode: source values needed.'', 1;';
EXEC sys.sp_executesql N'IF COL_LENGTH(N''dbo.Orders'',N''OrderDate'') IS NULL BEGIN ALTER TABLE dbo.[Orders] ADD [OrderDate] DATETIME2(0) NOT NULL DEFAULT SYSDATETIME() WITH VALUES; END;';
EXEC sys.sp_executesql N'UPDATE dbo.[Orders] SET [OrderDate] = SYSDATETIME() WHERE [OrderDate] IS NULL;';
EXEC sys.sp_executesql N'IF EXISTS (SELECT 1 FROM dbo.[Orders] WHERE [OrderDate] IS NULL) THROW 51002, N''NULL in required column Orders.OrderDate: source values needed.'', 1;';
EXEC sys.sp_executesql N'IF COL_LENGTH(N''dbo.Orders'',N''RecipientName'') IS NULL BEGIN IF EXISTS (SELECT 1 FROM dbo.[Orders]) THROW 51001, N''Missing required column Orders.RecipientName: source values needed; no invented data.'', 1; ALTER TABLE dbo.[Orders] ADD [RecipientName] NVARCHAR(100) NOT NULL; END;';
EXEC sys.sp_executesql N'IF EXISTS (SELECT 1 FROM dbo.[Orders] WHERE [RecipientName] IS NULL) THROW 51002, N''NULL in required column Orders.RecipientName: source values needed.'', 1;';
EXEC sys.sp_executesql N'IF COL_LENGTH(N''dbo.Orders'',N''RecipientPhone'') IS NULL BEGIN IF EXISTS (SELECT 1 FROM dbo.[Orders]) THROW 51001, N''Missing required column Orders.RecipientPhone: source values needed; no invented data.'', 1; ALTER TABLE dbo.[Orders] ADD [RecipientPhone] VARCHAR(20) NOT NULL; END;';
EXEC sys.sp_executesql N'IF EXISTS (SELECT 1 FROM dbo.[Orders] WHERE [RecipientPhone] IS NULL) THROW 51002, N''NULL in required column Orders.RecipientPhone: source values needed.'', 1;';
EXEC sys.sp_executesql N'IF COL_LENGTH(N''dbo.Orders'',N''ShippingAddress'') IS NULL BEGIN IF EXISTS (SELECT 1 FROM dbo.[Orders]) THROW 51001, N''Missing required column Orders.ShippingAddress: source values needed; no invented data.'', 1; ALTER TABLE dbo.[Orders] ADD [ShippingAddress] NVARCHAR(300) NOT NULL; END;';
EXEC sys.sp_executesql N'IF EXISTS (SELECT 1 FROM dbo.[Orders] WHERE [ShippingAddress] IS NULL) THROW 51002, N''NULL in required column Orders.ShippingAddress: source values needed.'', 1;';
EXEC sys.sp_executesql N'IF COL_LENGTH(N''dbo.Orders'',N''Subtotal'') IS NULL BEGIN IF EXISTS (SELECT 1 FROM dbo.[Orders]) THROW 51001, N''Missing required column Orders.Subtotal: source values needed; no invented data.'', 1; ALTER TABLE dbo.[Orders] ADD [Subtotal] DECIMAL(18,2) NOT NULL; END;';
EXEC sys.sp_executesql N'IF EXISTS (SELECT 1 FROM dbo.[Orders] WHERE [Subtotal] IS NULL) THROW 51002, N''NULL in required column Orders.Subtotal: source values needed.'', 1;';
EXEC sys.sp_executesql N'IF COL_LENGTH(N''dbo.Orders'',N''ShippingFee'') IS NULL BEGIN ALTER TABLE dbo.[Orders] ADD [ShippingFee] DECIMAL(18,2) NOT NULL DEFAULT 0 WITH VALUES; END;';
EXEC sys.sp_executesql N'UPDATE dbo.[Orders] SET [ShippingFee] = 0 WHERE [ShippingFee] IS NULL;';
EXEC sys.sp_executesql N'IF EXISTS (SELECT 1 FROM dbo.[Orders] WHERE [ShippingFee] IS NULL) THROW 51002, N''NULL in required column Orders.ShippingFee: source values needed.'', 1;';
EXEC sys.sp_executesql N'IF COL_LENGTH(N''dbo.Orders'',N''TotalAmount'') IS NULL BEGIN IF EXISTS (SELECT 1 FROM dbo.[Orders]) THROW 51001, N''Missing required column Orders.TotalAmount: source values needed; no invented data.'', 1; ALTER TABLE dbo.[Orders] ADD [TotalAmount] DECIMAL(18,2) NOT NULL; END;';
EXEC sys.sp_executesql N'IF EXISTS (SELECT 1 FROM dbo.[Orders] WHERE [TotalAmount] IS NULL) THROW 51002, N''NULL in required column Orders.TotalAmount: source values needed.'', 1;';
EXEC sys.sp_executesql N'IF COL_LENGTH(N''dbo.Orders'',N''OrderStatus'') IS NULL BEGIN ALTER TABLE dbo.[Orders] ADD [OrderStatus] VARCHAR(20) NOT NULL DEFAULT ''PENDING'' WITH VALUES; END;';
EXEC sys.sp_executesql N'UPDATE dbo.[Orders] SET [OrderStatus] = ''PENDING'' WHERE [OrderStatus] IS NULL;';
EXEC sys.sp_executesql N'IF EXISTS (SELECT 1 FROM dbo.[Orders] WHERE [OrderStatus] IS NULL) THROW 51002, N''NULL in required column Orders.OrderStatus: source values needed.'', 1;';
EXEC sys.sp_executesql N'IF COL_LENGTH(N''dbo.Orders'',N''PaymentMethod'') IS NULL BEGIN ALTER TABLE dbo.[Orders] ADD [PaymentMethod] VARCHAR(20) NOT NULL DEFAULT ''COD'' WITH VALUES; END;';
EXEC sys.sp_executesql N'UPDATE dbo.[Orders] SET [PaymentMethod] = ''COD'' WHERE [PaymentMethod] IS NULL;';
EXEC sys.sp_executesql N'IF EXISTS (SELECT 1 FROM dbo.[Orders] WHERE [PaymentMethod] IS NULL) THROW 51002, N''NULL in required column Orders.PaymentMethod: source values needed.'', 1;';
EXEC sys.sp_executesql N'IF COL_LENGTH(N''dbo.Orders'',N''PaymentStatus'') IS NULL BEGIN ALTER TABLE dbo.[Orders] ADD [PaymentStatus] VARCHAR(20) NOT NULL DEFAULT ''UNPAID'' WITH VALUES; END;';
EXEC sys.sp_executesql N'UPDATE dbo.[Orders] SET [PaymentStatus] = ''UNPAID'' WHERE [PaymentStatus] IS NULL;';
EXEC sys.sp_executesql N'IF EXISTS (SELECT 1 FROM dbo.[Orders] WHERE [PaymentStatus] IS NULL) THROW 51002, N''NULL in required column Orders.PaymentStatus: source values needed.'', 1;';
EXEC sys.sp_executesql N'IF COL_LENGTH(N''dbo.Orders'',N''Note'') IS NULL BEGIN ALTER TABLE dbo.[Orders] ADD [Note] NVARCHAR(500) NULL; END;';
EXEC sys.sp_executesql N'IF OBJECT_ID(N''dbo.OrderItems'',N''U'') IS NULL CREATE TABLE dbo.OrderItems (
                            OrderItemId BIGINT IDENTITY(1,1) PRIMARY KEY,
                            OrderId BIGINT NOT NULL,
                            VariantId INT NOT NULL,
                            Quantity INT NOT NULL CHECK (Quantity > 0),
                            UnitPrice DECIMAL(18,2) NOT NULL CHECK (UnitPrice >= 0),
                            LineTotal DECIMAL(18,2) NOT NULL,
                            CONSTRAINT CK_OrderItems_LineTotal CHECK (LineTotal = Quantity * UnitPrice),
                            CONSTRAINT FK_OrderItems_Orders FOREIGN KEY (OrderId) REFERENCES Orders(OrderId),
                            CONSTRAINT FK_OrderItems_ProductVariants FOREIGN KEY (VariantId) REFERENCES ProductVariants(VariantId));';
EXEC sys.sp_executesql N'IF COL_LENGTH(N''dbo.OrderItems'',N''OrderItemId'') IS NULL BEGIN ALTER TABLE dbo.[OrderItems] ADD [OrderItemId] BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY; END;';
EXEC sys.sp_executesql N'IF COL_LENGTH(N''dbo.OrderItems'',N''OrderId'') IS NULL BEGIN IF EXISTS (SELECT 1 FROM dbo.[OrderItems]) THROW 51001, N''Missing required column OrderItems.OrderId: source values needed; no invented data.'', 1; ALTER TABLE dbo.[OrderItems] ADD [OrderId] BIGINT NOT NULL; END;';
EXEC sys.sp_executesql N'IF EXISTS (SELECT 1 FROM dbo.[OrderItems] WHERE [OrderId] IS NULL) THROW 51002, N''NULL in required column OrderItems.OrderId: source values needed.'', 1;';
EXEC sys.sp_executesql N'IF COL_LENGTH(N''dbo.OrderItems'',N''VariantId'') IS NULL BEGIN IF EXISTS (SELECT 1 FROM dbo.[OrderItems]) THROW 51001, N''Missing required column OrderItems.VariantId: source values needed; no invented data.'', 1; ALTER TABLE dbo.[OrderItems] ADD [VariantId] INT NOT NULL; END;';
EXEC sys.sp_executesql N'IF EXISTS (SELECT 1 FROM dbo.[OrderItems] WHERE [VariantId] IS NULL) THROW 51002, N''NULL in required column OrderItems.VariantId: source values needed.'', 1;';
EXEC sys.sp_executesql N'IF COL_LENGTH(N''dbo.OrderItems'',N''Quantity'') IS NULL BEGIN IF EXISTS (SELECT 1 FROM dbo.[OrderItems]) THROW 51001, N''Missing required column OrderItems.Quantity: source values needed; no invented data.'', 1; ALTER TABLE dbo.[OrderItems] ADD [Quantity] INT NOT NULL; END;';
EXEC sys.sp_executesql N'IF EXISTS (SELECT 1 FROM dbo.[OrderItems] WHERE [Quantity] IS NULL) THROW 51002, N''NULL in required column OrderItems.Quantity: source values needed.'', 1;';
EXEC sys.sp_executesql N'IF COL_LENGTH(N''dbo.OrderItems'',N''UnitPrice'') IS NULL BEGIN IF EXISTS (SELECT 1 FROM dbo.[OrderItems]) THROW 51001, N''Missing required column OrderItems.UnitPrice: source values needed; no invented data.'', 1; ALTER TABLE dbo.[OrderItems] ADD [UnitPrice] DECIMAL(18,2) NOT NULL; END;';
EXEC sys.sp_executesql N'IF EXISTS (SELECT 1 FROM dbo.[OrderItems] WHERE [UnitPrice] IS NULL) THROW 51002, N''NULL in required column OrderItems.UnitPrice: source values needed.'', 1;';
EXEC sys.sp_executesql N'IF COL_LENGTH(N''dbo.OrderItems'',N''LineTotal'') IS NULL BEGIN IF EXISTS (SELECT 1 FROM dbo.[OrderItems]) THROW 51001, N''Missing required column OrderItems.LineTotal: source values needed; no invented data.'', 1; ALTER TABLE dbo.[OrderItems] ADD [LineTotal] DECIMAL(18,2) NOT NULL; END;';
EXEC sys.sp_executesql N'IF EXISTS (SELECT 1 FROM dbo.[OrderItems] WHERE [LineTotal] IS NULL) THROW 51002, N''NULL in required column OrderItems.LineTotal: source values needed.'', 1;';
EXEC sys.sp_executesql N'IF OBJECT_ID(N''dbo.Carts'',N''U'') IS NULL CREATE TABLE dbo.Carts (
                       CartId BIGINT IDENTITY(1,1) PRIMARY KEY,
                       UserId INT NOT NULL UNIQUE,
                       UpdatedAt DATETIME2(0) NOT NULL DEFAULT SYSDATETIME(),
                       CONSTRAINT FK_Carts_Users FOREIGN KEY (UserId) REFERENCES Users(UserId));';
EXEC sys.sp_executesql N'IF COL_LENGTH(N''dbo.Carts'',N''CartId'') IS NULL BEGIN ALTER TABLE dbo.[Carts] ADD [CartId] BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY; END;';
EXEC sys.sp_executesql N'IF COL_LENGTH(N''dbo.Carts'',N''UserId'') IS NULL BEGIN IF EXISTS (SELECT 1 FROM dbo.[Carts]) THROW 51001, N''Missing required column Carts.UserId: source values needed; no invented data.'', 1; ALTER TABLE dbo.[Carts] ADD [UserId] INT NOT NULL; END;';
EXEC sys.sp_executesql N'IF EXISTS (SELECT 1 FROM dbo.[Carts] WHERE [UserId] IS NULL) THROW 51002, N''NULL in required column Carts.UserId: source values needed.'', 1;';
EXEC sys.sp_executesql N'IF COL_LENGTH(N''dbo.Carts'',N''UpdatedAt'') IS NULL BEGIN ALTER TABLE dbo.[Carts] ADD [UpdatedAt] DATETIME2(0) NOT NULL DEFAULT SYSDATETIME() WITH VALUES; END;';
EXEC sys.sp_executesql N'UPDATE dbo.[Carts] SET [UpdatedAt] = SYSDATETIME() WHERE [UpdatedAt] IS NULL;';
EXEC sys.sp_executesql N'IF EXISTS (SELECT 1 FROM dbo.[Carts] WHERE [UpdatedAt] IS NULL) THROW 51002, N''NULL in required column Carts.UpdatedAt: source values needed.'', 1;';
EXEC sys.sp_executesql N'IF OBJECT_ID(N''dbo.CartItems'',N''U'') IS NULL CREATE TABLE dbo.CartItems (
                           CartItemId BIGINT IDENTITY(1,1) PRIMARY KEY,
                           CartId BIGINT NOT NULL,
                           VariantId INT NOT NULL,
                           Quantity INT NOT NULL CHECK (Quantity > 0),
                           CONSTRAINT UQ_CartItems_Cart_Variant UNIQUE (CartId, VariantId),
                           CONSTRAINT FK_CartItems_Carts FOREIGN KEY (CartId) REFERENCES Carts(CartId),
                           CONSTRAINT FK_CartItems_ProductVariants FOREIGN KEY (VariantId) REFERENCES ProductVariants(VariantId));';
EXEC sys.sp_executesql N'IF COL_LENGTH(N''dbo.CartItems'',N''CartItemId'') IS NULL BEGIN ALTER TABLE dbo.[CartItems] ADD [CartItemId] BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY; END;';
EXEC sys.sp_executesql N'IF COL_LENGTH(N''dbo.CartItems'',N''CartId'') IS NULL BEGIN IF EXISTS (SELECT 1 FROM dbo.[CartItems]) THROW 51001, N''Missing required column CartItems.CartId: source values needed; no invented data.'', 1; ALTER TABLE dbo.[CartItems] ADD [CartId] BIGINT NOT NULL; END;';
EXEC sys.sp_executesql N'IF EXISTS (SELECT 1 FROM dbo.[CartItems] WHERE [CartId] IS NULL) THROW 51002, N''NULL in required column CartItems.CartId: source values needed.'', 1;';
EXEC sys.sp_executesql N'IF COL_LENGTH(N''dbo.CartItems'',N''VariantId'') IS NULL BEGIN IF EXISTS (SELECT 1 FROM dbo.[CartItems]) THROW 51001, N''Missing required column CartItems.VariantId: source values needed; no invented data.'', 1; ALTER TABLE dbo.[CartItems] ADD [VariantId] INT NOT NULL; END;';
EXEC sys.sp_executesql N'IF EXISTS (SELECT 1 FROM dbo.[CartItems] WHERE [VariantId] IS NULL) THROW 51002, N''NULL in required column CartItems.VariantId: source values needed.'', 1;';
EXEC sys.sp_executesql N'IF COL_LENGTH(N''dbo.CartItems'',N''Quantity'') IS NULL BEGIN IF EXISTS (SELECT 1 FROM dbo.[CartItems]) THROW 51001, N''Missing required column CartItems.Quantity: source values needed; no invented data.'', 1; ALTER TABLE dbo.[CartItems] ADD [Quantity] INT NOT NULL; END;';
EXEC sys.sp_executesql N'IF EXISTS (SELECT 1 FROM dbo.[CartItems] WHERE [Quantity] IS NULL) THROW 51002, N''NULL in required column CartItems.Quantity: source values needed.'', 1;';
EXEC sys.sp_executesql N'IF OBJECT_ID(N''dbo.ImportReceipts'',N''U'') IS NULL CREATE TABLE dbo.ImportReceipts (
                                ImportReceiptId INT IDENTITY(1,1) PRIMARY KEY,
                                ImportDate DATETIME2(0) NOT NULL
        DEFAULT SYSDATETIME(),
                                TotalAmount DECIMAL(18,2) NOT NULL
                                    DEFAULT 0 CHECK (TotalAmount >= 0),
                                Note NVARCHAR(500) NULL,
                                CreatedBy INT NOT NULL,

                                CONSTRAINT FK_ImportReceipts_Users
                                    FOREIGN KEY (CreatedBy)
                                        REFERENCES Users(UserId));';
EXEC sys.sp_executesql N'IF COL_LENGTH(N''dbo.ImportReceipts'',N''ImportReceiptId'') IS NULL BEGIN ALTER TABLE dbo.[ImportReceipts] ADD [ImportReceiptId] INT IDENTITY(1,1) NOT NULL PRIMARY KEY; END;';
EXEC sys.sp_executesql N'IF COL_LENGTH(N''dbo.ImportReceipts'',N''ImportDate'') IS NULL BEGIN ALTER TABLE dbo.[ImportReceipts] ADD [ImportDate] DATETIME2(0) NOT NULL DEFAULT SYSDATETIME() WITH VALUES; END;';
EXEC sys.sp_executesql N'UPDATE dbo.[ImportReceipts] SET [ImportDate] = SYSDATETIME() WHERE [ImportDate] IS NULL;';
EXEC sys.sp_executesql N'IF EXISTS (SELECT 1 FROM dbo.[ImportReceipts] WHERE [ImportDate] IS NULL) THROW 51002, N''NULL in required column ImportReceipts.ImportDate: source values needed.'', 1;';
EXEC sys.sp_executesql N'IF COL_LENGTH(N''dbo.ImportReceipts'',N''TotalAmount'') IS NULL BEGIN ALTER TABLE dbo.[ImportReceipts] ADD [TotalAmount] DECIMAL(18,2) NOT NULL DEFAULT 0 WITH VALUES; END;';
EXEC sys.sp_executesql N'UPDATE dbo.[ImportReceipts] SET [TotalAmount] = 0 WHERE [TotalAmount] IS NULL;';
EXEC sys.sp_executesql N'IF EXISTS (SELECT 1 FROM dbo.[ImportReceipts] WHERE [TotalAmount] IS NULL) THROW 51002, N''NULL in required column ImportReceipts.TotalAmount: source values needed.'', 1;';
EXEC sys.sp_executesql N'IF COL_LENGTH(N''dbo.ImportReceipts'',N''Note'') IS NULL BEGIN ALTER TABLE dbo.[ImportReceipts] ADD [Note] NVARCHAR(500) NULL; END;';
EXEC sys.sp_executesql N'IF COL_LENGTH(N''dbo.ImportReceipts'',N''CreatedBy'') IS NULL BEGIN IF EXISTS (SELECT 1 FROM dbo.[ImportReceipts]) THROW 51001, N''Missing required column ImportReceipts.CreatedBy: source values needed; no invented data.'', 1; ALTER TABLE dbo.[ImportReceipts] ADD [CreatedBy] INT NOT NULL; END;';
EXEC sys.sp_executesql N'IF EXISTS (SELECT 1 FROM dbo.[ImportReceipts] WHERE [CreatedBy] IS NULL) THROW 51002, N''NULL in required column ImportReceipts.CreatedBy: source values needed.'', 1;';
EXEC sys.sp_executesql N'IF OBJECT_ID(N''dbo.ImportReceiptDetails'',N''U'') IS NULL CREATE TABLE dbo.ImportReceiptDetails (
                                      ImportDetailId INT IDENTITY(1,1) PRIMARY KEY,
                                      ImportReceiptId INT NOT NULL,
                                      VariantId INT NOT NULL,
                                      Quantity INT NOT NULL CHECK (Quantity > 0),
                                      ImportPrice DECIMAL(18,2) NOT NULL
                                          CHECK (ImportPrice >= 0),
                                      Subtotal DECIMAL(18,2) NOT NULL
                                          CHECK (Subtotal >= 0),

                                      CONSTRAINT CK_ImportReceiptDetails_Subtotal
                                          CHECK (Subtotal = Quantity * ImportPrice),

                                      CONSTRAINT FK_ImportReceiptDetails_Receipts
                                          FOREIGN KEY (ImportReceiptId)
                                              REFERENCES ImportReceipts(ImportReceiptId),

                                      CONSTRAINT FK_ImportReceiptDetails_Variants
                                          FOREIGN KEY (VariantId)
                                              REFERENCES ProductVariants(VariantId));';
EXEC sys.sp_executesql N'IF COL_LENGTH(N''dbo.ImportReceiptDetails'',N''ImportDetailId'') IS NULL BEGIN ALTER TABLE dbo.[ImportReceiptDetails] ADD [ImportDetailId] INT IDENTITY(1,1) NOT NULL PRIMARY KEY; END;';
EXEC sys.sp_executesql N'IF COL_LENGTH(N''dbo.ImportReceiptDetails'',N''ImportReceiptId'') IS NULL BEGIN IF EXISTS (SELECT 1 FROM dbo.[ImportReceiptDetails]) THROW 51001, N''Missing required column ImportReceiptDetails.ImportReceiptId: source values needed; no invented data.'', 1; ALTER TABLE dbo.[ImportReceiptDetails] ADD [ImportReceiptId] INT NOT NULL; END;';
EXEC sys.sp_executesql N'IF EXISTS (SELECT 1 FROM dbo.[ImportReceiptDetails] WHERE [ImportReceiptId] IS NULL) THROW 51002, N''NULL in required column ImportReceiptDetails.ImportReceiptId: source values needed.'', 1;';
EXEC sys.sp_executesql N'IF COL_LENGTH(N''dbo.ImportReceiptDetails'',N''VariantId'') IS NULL BEGIN IF EXISTS (SELECT 1 FROM dbo.[ImportReceiptDetails]) THROW 51001, N''Missing required column ImportReceiptDetails.VariantId: source values needed; no invented data.'', 1; ALTER TABLE dbo.[ImportReceiptDetails] ADD [VariantId] INT NOT NULL; END;';
EXEC sys.sp_executesql N'IF EXISTS (SELECT 1 FROM dbo.[ImportReceiptDetails] WHERE [VariantId] IS NULL) THROW 51002, N''NULL in required column ImportReceiptDetails.VariantId: source values needed.'', 1;';
EXEC sys.sp_executesql N'IF COL_LENGTH(N''dbo.ImportReceiptDetails'',N''Quantity'') IS NULL BEGIN IF EXISTS (SELECT 1 FROM dbo.[ImportReceiptDetails]) THROW 51001, N''Missing required column ImportReceiptDetails.Quantity: source values needed; no invented data.'', 1; ALTER TABLE dbo.[ImportReceiptDetails] ADD [Quantity] INT NOT NULL; END;';
EXEC sys.sp_executesql N'IF EXISTS (SELECT 1 FROM dbo.[ImportReceiptDetails] WHERE [Quantity] IS NULL) THROW 51002, N''NULL in required column ImportReceiptDetails.Quantity: source values needed.'', 1;';
EXEC sys.sp_executesql N'IF COL_LENGTH(N''dbo.ImportReceiptDetails'',N''ImportPrice'') IS NULL BEGIN IF EXISTS (SELECT 1 FROM dbo.[ImportReceiptDetails]) THROW 51001, N''Missing required column ImportReceiptDetails.ImportPrice: source values needed; no invented data.'', 1; ALTER TABLE dbo.[ImportReceiptDetails] ADD [ImportPrice] DECIMAL(18,2) NOT NULL; END;';
EXEC sys.sp_executesql N'IF EXISTS (SELECT 1 FROM dbo.[ImportReceiptDetails] WHERE [ImportPrice] IS NULL) THROW 51002, N''NULL in required column ImportReceiptDetails.ImportPrice: source values needed.'', 1;';
EXEC sys.sp_executesql N'IF COL_LENGTH(N''dbo.ImportReceiptDetails'',N''Subtotal'') IS NULL BEGIN IF EXISTS (SELECT 1 FROM dbo.[ImportReceiptDetails]) THROW 51001, N''Missing required column ImportReceiptDetails.Subtotal: source values needed; no invented data.'', 1; ALTER TABLE dbo.[ImportReceiptDetails] ADD [Subtotal] DECIMAL(18,2) NOT NULL; END;';
EXEC sys.sp_executesql N'IF EXISTS (SELECT 1 FROM dbo.[ImportReceiptDetails] WHERE [Subtotal] IS NULL) THROW 51002, N''NULL in required column ImportReceiptDetails.Subtotal: source values needed.'', 1;';
EXEC sys.sp_executesql N'IF OBJECT_ID(N''dbo.Vouchers'',N''U'') IS NULL CREATE TABLE dbo.Vouchers (
        VoucherId INT IDENTITY(1,1) PRIMARY KEY,
        Code VARCHAR(50) NOT NULL UNIQUE,
        Description NVARCHAR(255) NULL,
        DiscountType VARCHAR(20) NOT NULL CHECK (DiscountType IN (''PERCENT'', ''FIXED'')),
        DiscountValue DECIMAL(18,2) NOT NULL CHECK (DiscountValue > 0),
        MinOrderAmount DECIMAL(18,2) NOT NULL DEFAULT 0 CHECK (MinOrderAmount >= 0),
        MaxDiscountAmount DECIMAL(18,2) NULL,
        Quantity INT NOT NULL DEFAULT 0 CHECK (Quantity >= 0),
        StartDate DATETIME2(0) NOT NULL,
        EndDate DATETIME2(0) NOT NULL,
        IsActive BIT NOT NULL DEFAULT 1);';
EXEC sys.sp_executesql N'IF COL_LENGTH(N''dbo.Vouchers'',N''VoucherId'') IS NULL BEGIN ALTER TABLE dbo.[Vouchers] ADD [VoucherId] INT IDENTITY(1,1) NOT NULL PRIMARY KEY; END;';
EXEC sys.sp_executesql N'IF COL_LENGTH(N''dbo.Vouchers'',N''Code'') IS NULL BEGIN IF EXISTS (SELECT 1 FROM dbo.[Vouchers]) THROW 51001, N''Missing required column Vouchers.Code: source values needed; no invented data.'', 1; ALTER TABLE dbo.[Vouchers] ADD [Code] VARCHAR(50) NOT NULL; END;';
EXEC sys.sp_executesql N'IF EXISTS (SELECT 1 FROM dbo.[Vouchers] WHERE [Code] IS NULL) THROW 51002, N''NULL in required column Vouchers.Code: source values needed.'', 1;';
EXEC sys.sp_executesql N'IF COL_LENGTH(N''dbo.Vouchers'',N''Description'') IS NULL BEGIN ALTER TABLE dbo.[Vouchers] ADD [Description] NVARCHAR(255) NULL; END;';
EXEC sys.sp_executesql N'IF COL_LENGTH(N''dbo.Vouchers'',N''DiscountType'') IS NULL BEGIN IF EXISTS (SELECT 1 FROM dbo.[Vouchers]) THROW 51001, N''Missing required column Vouchers.DiscountType: source values needed; no invented data.'', 1; ALTER TABLE dbo.[Vouchers] ADD [DiscountType] VARCHAR(20) NOT NULL; END;';
EXEC sys.sp_executesql N'IF EXISTS (SELECT 1 FROM dbo.[Vouchers] WHERE [DiscountType] IS NULL) THROW 51002, N''NULL in required column Vouchers.DiscountType: source values needed.'', 1;';
EXEC sys.sp_executesql N'IF COL_LENGTH(N''dbo.Vouchers'',N''DiscountValue'') IS NULL BEGIN IF EXISTS (SELECT 1 FROM dbo.[Vouchers]) THROW 51001, N''Missing required column Vouchers.DiscountValue: source values needed; no invented data.'', 1; ALTER TABLE dbo.[Vouchers] ADD [DiscountValue] DECIMAL(18,2) NOT NULL; END;';
EXEC sys.sp_executesql N'IF EXISTS (SELECT 1 FROM dbo.[Vouchers] WHERE [DiscountValue] IS NULL) THROW 51002, N''NULL in required column Vouchers.DiscountValue: source values needed.'', 1;';
EXEC sys.sp_executesql N'IF COL_LENGTH(N''dbo.Vouchers'',N''MinOrderAmount'') IS NULL BEGIN ALTER TABLE dbo.[Vouchers] ADD [MinOrderAmount] DECIMAL(18,2) NOT NULL DEFAULT 0 WITH VALUES; END;';
EXEC sys.sp_executesql N'UPDATE dbo.[Vouchers] SET [MinOrderAmount] = 0 WHERE [MinOrderAmount] IS NULL;';
EXEC sys.sp_executesql N'IF EXISTS (SELECT 1 FROM dbo.[Vouchers] WHERE [MinOrderAmount] IS NULL) THROW 51002, N''NULL in required column Vouchers.MinOrderAmount: source values needed.'', 1;';
EXEC sys.sp_executesql N'IF COL_LENGTH(N''dbo.Vouchers'',N''MaxDiscountAmount'') IS NULL BEGIN ALTER TABLE dbo.[Vouchers] ADD [MaxDiscountAmount] DECIMAL(18,2) NULL; END;';
EXEC sys.sp_executesql N'IF COL_LENGTH(N''dbo.Vouchers'',N''Quantity'') IS NULL BEGIN ALTER TABLE dbo.[Vouchers] ADD [Quantity] INT NOT NULL DEFAULT 0 WITH VALUES; END;';
EXEC sys.sp_executesql N'UPDATE dbo.[Vouchers] SET [Quantity] = 0 WHERE [Quantity] IS NULL;';
EXEC sys.sp_executesql N'IF EXISTS (SELECT 1 FROM dbo.[Vouchers] WHERE [Quantity] IS NULL) THROW 51002, N''NULL in required column Vouchers.Quantity: source values needed.'', 1;';
EXEC sys.sp_executesql N'IF COL_LENGTH(N''dbo.Vouchers'',N''StartDate'') IS NULL BEGIN IF EXISTS (SELECT 1 FROM dbo.[Vouchers]) THROW 51001, N''Missing required column Vouchers.StartDate: source values needed; no invented data.'', 1; ALTER TABLE dbo.[Vouchers] ADD [StartDate] DATETIME2(0) NOT NULL; END;';
EXEC sys.sp_executesql N'IF EXISTS (SELECT 1 FROM dbo.[Vouchers] WHERE [StartDate] IS NULL) THROW 51002, N''NULL in required column Vouchers.StartDate: source values needed.'', 1;';
EXEC sys.sp_executesql N'IF COL_LENGTH(N''dbo.Vouchers'',N''EndDate'') IS NULL BEGIN IF EXISTS (SELECT 1 FROM dbo.[Vouchers]) THROW 51001, N''Missing required column Vouchers.EndDate: source values needed; no invented data.'', 1; ALTER TABLE dbo.[Vouchers] ADD [EndDate] DATETIME2(0) NOT NULL; END;';
EXEC sys.sp_executesql N'IF EXISTS (SELECT 1 FROM dbo.[Vouchers] WHERE [EndDate] IS NULL) THROW 51002, N''NULL in required column Vouchers.EndDate: source values needed.'', 1;';
EXEC sys.sp_executesql N'IF COL_LENGTH(N''dbo.Vouchers'',N''IsActive'') IS NULL BEGIN ALTER TABLE dbo.[Vouchers] ADD [IsActive] BIT NOT NULL DEFAULT 1 WITH VALUES; END;';
EXEC sys.sp_executesql N'UPDATE dbo.[Vouchers] SET [IsActive] = 1 WHERE [IsActive] IS NULL;';
EXEC sys.sp_executesql N'IF EXISTS (SELECT 1 FROM dbo.[Vouchers] WHERE [IsActive] IS NULL) THROW 51002, N''NULL in required column Vouchers.IsActive: source values needed.'', 1;';
EXEC sys.sp_executesql N'IF OBJECT_ID(N''dbo.ProductReviews'',N''U'') IS NULL CREATE TABLE dbo.ProductReviews (
        ReviewId INT IDENTITY(1,1) PRIMARY KEY,
        ProductId INT NOT NULL,
        UserId INT NOT NULL,
        Rating INT NOT NULL CHECK (Rating BETWEEN 1 AND 5),
        Comment NVARCHAR(1000) NULL,
        CreatedAt DATETIME2(0) NOT NULL DEFAULT SYSDATETIME(),
        CONSTRAINT FK_ProductReviews_Products FOREIGN KEY (ProductId) REFERENCES dbo.Products(ProductId),
        CONSTRAINT FK_ProductReviews_Users FOREIGN KEY (UserId) REFERENCES dbo.Users(UserId));';
EXEC sys.sp_executesql N'IF COL_LENGTH(N''dbo.ProductReviews'',N''ReviewId'') IS NULL BEGIN ALTER TABLE dbo.[ProductReviews] ADD [ReviewId] INT IDENTITY(1,1) NOT NULL PRIMARY KEY; END;';
EXEC sys.sp_executesql N'IF COL_LENGTH(N''dbo.ProductReviews'',N''ProductId'') IS NULL BEGIN IF EXISTS (SELECT 1 FROM dbo.[ProductReviews]) THROW 51001, N''Missing required column ProductReviews.ProductId: source values needed; no invented data.'', 1; ALTER TABLE dbo.[ProductReviews] ADD [ProductId] INT NOT NULL; END;';
EXEC sys.sp_executesql N'IF EXISTS (SELECT 1 FROM dbo.[ProductReviews] WHERE [ProductId] IS NULL) THROW 51002, N''NULL in required column ProductReviews.ProductId: source values needed.'', 1;';
EXEC sys.sp_executesql N'IF COL_LENGTH(N''dbo.ProductReviews'',N''UserId'') IS NULL BEGIN IF EXISTS (SELECT 1 FROM dbo.[ProductReviews]) THROW 51001, N''Missing required column ProductReviews.UserId: source values needed; no invented data.'', 1; ALTER TABLE dbo.[ProductReviews] ADD [UserId] INT NOT NULL; END;';
EXEC sys.sp_executesql N'IF EXISTS (SELECT 1 FROM dbo.[ProductReviews] WHERE [UserId] IS NULL) THROW 51002, N''NULL in required column ProductReviews.UserId: source values needed.'', 1;';
EXEC sys.sp_executesql N'IF COL_LENGTH(N''dbo.ProductReviews'',N''Rating'') IS NULL BEGIN IF EXISTS (SELECT 1 FROM dbo.[ProductReviews]) THROW 51001, N''Missing required column ProductReviews.Rating: source values needed; no invented data.'', 1; ALTER TABLE dbo.[ProductReviews] ADD [Rating] INT NOT NULL; END;';
EXEC sys.sp_executesql N'IF EXISTS (SELECT 1 FROM dbo.[ProductReviews] WHERE [Rating] IS NULL) THROW 51002, N''NULL in required column ProductReviews.Rating: source values needed.'', 1;';
EXEC sys.sp_executesql N'IF COL_LENGTH(N''dbo.ProductReviews'',N''Comment'') IS NULL BEGIN ALTER TABLE dbo.[ProductReviews] ADD [Comment] NVARCHAR(1000) NULL; END;';
EXEC sys.sp_executesql N'IF COL_LENGTH(N''dbo.ProductReviews'',N''CreatedAt'') IS NULL BEGIN ALTER TABLE dbo.[ProductReviews] ADD [CreatedAt] DATETIME2(0) NOT NULL DEFAULT SYSDATETIME() WITH VALUES; END;';
EXEC sys.sp_executesql N'UPDATE dbo.[ProductReviews] SET [CreatedAt] = SYSDATETIME() WHERE [CreatedAt] IS NULL;';
EXEC sys.sp_executesql N'IF EXISTS (SELECT 1 FROM dbo.[ProductReviews] WHERE [CreatedAt] IS NULL) THROW 51002, N''NULL in required column ProductReviews.CreatedAt: source values needed.'', 1;';
EXEC sys.sp_executesql N'IF OBJECT_ID(N''dbo.StockTransactions'',N''U'') IS NULL CREATE TABLE dbo.StockTransactions (
        TransactionId BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY,
        VariantId INT NOT NULL,
        TransactionType VARCHAR(20) NOT NULL,
        QuantityChange INT NOT NULL,
        StockBefore INT NOT NULL,
        StockAfter INT NOT NULL,
        ReferenceCode VARCHAR(50) NULL,
        Note NVARCHAR(500) NULL,
        CreatedBy INT NOT NULL,
        CreatedAt DATETIME2(0) NOT NULL CONSTRAINT DF_StockTransactions_CreatedAt DEFAULT SYSDATETIME(),
        CONSTRAINT FK_StockTransactions_ProductVariants FOREIGN KEY (VariantId) REFERENCES dbo.ProductVariants(VariantId),
        CONSTRAINT FK_StockTransactions_Users FOREIGN KEY (CreatedBy) REFERENCES dbo.Users(UserId),
        CONSTRAINT CK_StockTransactions_Type CHECK (TransactionType IN (''IMPORT'',''SALE'',''RETURN'',''ADJUSTMENT'')),
        CONSTRAINT CK_StockTransactions_Quantity CHECK (QuantityChange <> 0),
        CONSTRAINT CK_StockTransactions_Stock CHECK (StockBefore >= 0 AND StockAfter >= 0));';
EXEC sys.sp_executesql N'IF COL_LENGTH(N''dbo.StockTransactions'',N''TransactionId'') IS NULL BEGIN ALTER TABLE dbo.[StockTransactions] ADD [TransactionId] BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY; END;';
EXEC sys.sp_executesql N'IF COL_LENGTH(N''dbo.StockTransactions'',N''VariantId'') IS NULL BEGIN IF EXISTS (SELECT 1 FROM dbo.[StockTransactions]) THROW 51001, N''Missing required column StockTransactions.VariantId: source values needed; no invented data.'', 1; ALTER TABLE dbo.[StockTransactions] ADD [VariantId] INT NOT NULL; END;';
EXEC sys.sp_executesql N'IF EXISTS (SELECT 1 FROM dbo.[StockTransactions] WHERE [VariantId] IS NULL) THROW 51002, N''NULL in required column StockTransactions.VariantId: source values needed.'', 1;';
EXEC sys.sp_executesql N'IF COL_LENGTH(N''dbo.StockTransactions'',N''TransactionType'') IS NULL BEGIN IF EXISTS (SELECT 1 FROM dbo.[StockTransactions]) THROW 51001, N''Missing required column StockTransactions.TransactionType: source values needed; no invented data.'', 1; ALTER TABLE dbo.[StockTransactions] ADD [TransactionType] VARCHAR(20) NOT NULL; END;';
EXEC sys.sp_executesql N'IF EXISTS (SELECT 1 FROM dbo.[StockTransactions] WHERE [TransactionType] IS NULL) THROW 51002, N''NULL in required column StockTransactions.TransactionType: source values needed.'', 1;';
EXEC sys.sp_executesql N'IF COL_LENGTH(N''dbo.StockTransactions'',N''QuantityChange'') IS NULL BEGIN IF EXISTS (SELECT 1 FROM dbo.[StockTransactions]) THROW 51001, N''Missing required column StockTransactions.QuantityChange: source values needed; no invented data.'', 1; ALTER TABLE dbo.[StockTransactions] ADD [QuantityChange] INT NOT NULL; END;';
EXEC sys.sp_executesql N'IF EXISTS (SELECT 1 FROM dbo.[StockTransactions] WHERE [QuantityChange] IS NULL) THROW 51002, N''NULL in required column StockTransactions.QuantityChange: source values needed.'', 1;';
EXEC sys.sp_executesql N'IF COL_LENGTH(N''dbo.StockTransactions'',N''StockBefore'') IS NULL BEGIN IF EXISTS (SELECT 1 FROM dbo.[StockTransactions]) THROW 51001, N''Missing required column StockTransactions.StockBefore: source values needed; no invented data.'', 1; ALTER TABLE dbo.[StockTransactions] ADD [StockBefore] INT NOT NULL; END;';
EXEC sys.sp_executesql N'IF EXISTS (SELECT 1 FROM dbo.[StockTransactions] WHERE [StockBefore] IS NULL) THROW 51002, N''NULL in required column StockTransactions.StockBefore: source values needed.'', 1;';
EXEC sys.sp_executesql N'IF COL_LENGTH(N''dbo.StockTransactions'',N''StockAfter'') IS NULL BEGIN IF EXISTS (SELECT 1 FROM dbo.[StockTransactions]) THROW 51001, N''Missing required column StockTransactions.StockAfter: source values needed; no invented data.'', 1; ALTER TABLE dbo.[StockTransactions] ADD [StockAfter] INT NOT NULL; END;';
EXEC sys.sp_executesql N'IF EXISTS (SELECT 1 FROM dbo.[StockTransactions] WHERE [StockAfter] IS NULL) THROW 51002, N''NULL in required column StockTransactions.StockAfter: source values needed.'', 1;';
EXEC sys.sp_executesql N'IF COL_LENGTH(N''dbo.StockTransactions'',N''ReferenceCode'') IS NULL BEGIN ALTER TABLE dbo.[StockTransactions] ADD [ReferenceCode] VARCHAR(50) NULL; END;';
EXEC sys.sp_executesql N'IF COL_LENGTH(N''dbo.StockTransactions'',N''Note'') IS NULL BEGIN ALTER TABLE dbo.[StockTransactions] ADD [Note] NVARCHAR(500) NULL; END;';
EXEC sys.sp_executesql N'IF COL_LENGTH(N''dbo.StockTransactions'',N''CreatedBy'') IS NULL BEGIN IF EXISTS (SELECT 1 FROM dbo.[StockTransactions]) THROW 51001, N''Missing required column StockTransactions.CreatedBy: source values needed; no invented data.'', 1; ALTER TABLE dbo.[StockTransactions] ADD [CreatedBy] INT NOT NULL; END;';
EXEC sys.sp_executesql N'IF EXISTS (SELECT 1 FROM dbo.[StockTransactions] WHERE [CreatedBy] IS NULL) THROW 51002, N''NULL in required column StockTransactions.CreatedBy: source values needed.'', 1;';
EXEC sys.sp_executesql N'IF COL_LENGTH(N''dbo.StockTransactions'',N''CreatedAt'') IS NULL BEGIN ALTER TABLE dbo.[StockTransactions] ADD [CreatedAt] DATETIME2(0) NOT NULL DEFAULT SYSDATETIME() WITH VALUES; END;';
EXEC sys.sp_executesql N'UPDATE dbo.[StockTransactions] SET [CreatedAt] = SYSDATETIME() WHERE [CreatedAt] IS NULL;';
EXEC sys.sp_executesql N'IF EXISTS (SELECT 1 FROM dbo.[StockTransactions] WHERE [CreatedAt] IS NULL) THROW 51002, N''NULL in required column StockTransactions.CreatedAt: source values needed.'', 1;';
EXEC sys.sp_executesql N'IF OBJECT_ID(N''dbo.ChatConversations'',N''U'') IS NULL CREATE TABLE dbo.ChatConversations (
    ConversationId BIGINT IDENTITY(1,1) PRIMARY KEY,
    CustomerId INT NOT NULL,
    AssignedStaffId INT NULL,
    Title NVARCHAR(150) NOT NULL,
    Status VARCHAR(20) NOT NULL DEFAULT ''OPEN'', 
    CreatedAt DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
    UpdatedAt DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
    CONSTRAINT FK_ChatConv_Customer FOREIGN KEY (CustomerId) REFERENCES Users(UserId),
    CONSTRAINT FK_ChatConv_Staff FOREIGN KEY (AssignedStaffId) REFERENCES Users(UserId));';
EXEC sys.sp_executesql N'IF COL_LENGTH(N''dbo.ChatConversations'',N''ConversationId'') IS NULL BEGIN ALTER TABLE dbo.[ChatConversations] ADD [ConversationId] BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY; END;';
EXEC sys.sp_executesql N'IF COL_LENGTH(N''dbo.ChatConversations'',N''CustomerId'') IS NULL BEGIN IF EXISTS (SELECT 1 FROM dbo.[ChatConversations]) THROW 51001, N''Missing required column ChatConversations.CustomerId: source values needed; no invented data.'', 1; ALTER TABLE dbo.[ChatConversations] ADD [CustomerId] INT NOT NULL; END;';
EXEC sys.sp_executesql N'IF EXISTS (SELECT 1 FROM dbo.[ChatConversations] WHERE [CustomerId] IS NULL) THROW 51002, N''NULL in required column ChatConversations.CustomerId: source values needed.'', 1;';
EXEC sys.sp_executesql N'IF COL_LENGTH(N''dbo.ChatConversations'',N''AssignedStaffId'') IS NULL BEGIN ALTER TABLE dbo.[ChatConversations] ADD [AssignedStaffId] INT NULL; END;';
EXEC sys.sp_executesql N'IF COL_LENGTH(N''dbo.ChatConversations'',N''Title'') IS NULL BEGIN IF EXISTS (SELECT 1 FROM dbo.[ChatConversations]) THROW 51001, N''Missing required column ChatConversations.Title: source values needed; no invented data.'', 1; ALTER TABLE dbo.[ChatConversations] ADD [Title] NVARCHAR(150) NOT NULL; END;';
EXEC sys.sp_executesql N'IF EXISTS (SELECT 1 FROM dbo.[ChatConversations] WHERE [Title] IS NULL) THROW 51002, N''NULL in required column ChatConversations.Title: source values needed.'', 1;';
EXEC sys.sp_executesql N'IF COL_LENGTH(N''dbo.ChatConversations'',N''Status'') IS NULL BEGIN ALTER TABLE dbo.[ChatConversations] ADD [Status] VARCHAR(20) NOT NULL DEFAULT ''OPEN'' WITH VALUES; END;';
EXEC sys.sp_executesql N'UPDATE dbo.[ChatConversations] SET [Status] = ''OPEN'' WHERE [Status] IS NULL;';
EXEC sys.sp_executesql N'IF EXISTS (SELECT 1 FROM dbo.[ChatConversations] WHERE [Status] IS NULL) THROW 51002, N''NULL in required column ChatConversations.Status: source values needed.'', 1;';
EXEC sys.sp_executesql N'IF COL_LENGTH(N''dbo.ChatConversations'',N''CreatedAt'') IS NULL BEGIN ALTER TABLE dbo.[ChatConversations] ADD [CreatedAt] DATETIME2 NOT NULL DEFAULT SYSDATETIME() WITH VALUES; END;';
EXEC sys.sp_executesql N'UPDATE dbo.[ChatConversations] SET [CreatedAt] = SYSDATETIME() WHERE [CreatedAt] IS NULL;';
EXEC sys.sp_executesql N'IF EXISTS (SELECT 1 FROM dbo.[ChatConversations] WHERE [CreatedAt] IS NULL) THROW 51002, N''NULL in required column ChatConversations.CreatedAt: source values needed.'', 1;';
EXEC sys.sp_executesql N'IF COL_LENGTH(N''dbo.ChatConversations'',N''UpdatedAt'') IS NULL BEGIN ALTER TABLE dbo.[ChatConversations] ADD [UpdatedAt] DATETIME2 NOT NULL DEFAULT SYSDATETIME() WITH VALUES; END;';
EXEC sys.sp_executesql N'UPDATE dbo.[ChatConversations] SET [UpdatedAt] = SYSDATETIME() WHERE [UpdatedAt] IS NULL;';
EXEC sys.sp_executesql N'IF EXISTS (SELECT 1 FROM dbo.[ChatConversations] WHERE [UpdatedAt] IS NULL) THROW 51002, N''NULL in required column ChatConversations.UpdatedAt: source values needed.'', 1;';
EXEC sys.sp_executesql N'IF OBJECT_ID(N''dbo.ChatParticipants'',N''U'') IS NULL CREATE TABLE dbo.ChatParticipants (
    ParticipantId BIGINT IDENTITY(1,1) PRIMARY KEY,
    ConversationId BIGINT NOT NULL,
    UserId INT NOT NULL,
    RoleInChat VARCHAR(20) NOT NULL, 
    JoinedAt DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
    LastReadMessageId BIGINT NULL,
    CONSTRAINT UQ_ChatPart_Conv_User UNIQUE (ConversationId, UserId),
    CONSTRAINT FK_ChatPart_Conv FOREIGN KEY (ConversationId) REFERENCES ChatConversations(ConversationId) ON DELETE CASCADE,
    CONSTRAINT FK_ChatPart_User FOREIGN KEY (UserId) REFERENCES Users(UserId));';
EXEC sys.sp_executesql N'IF COL_LENGTH(N''dbo.ChatParticipants'',N''ParticipantId'') IS NULL BEGIN ALTER TABLE dbo.[ChatParticipants] ADD [ParticipantId] BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY; END;';
EXEC sys.sp_executesql N'IF COL_LENGTH(N''dbo.ChatParticipants'',N''ConversationId'') IS NULL BEGIN IF EXISTS (SELECT 1 FROM dbo.[ChatParticipants]) THROW 51001, N''Missing required column ChatParticipants.ConversationId: source values needed; no invented data.'', 1; ALTER TABLE dbo.[ChatParticipants] ADD [ConversationId] BIGINT NOT NULL; END;';
EXEC sys.sp_executesql N'IF EXISTS (SELECT 1 FROM dbo.[ChatParticipants] WHERE [ConversationId] IS NULL) THROW 51002, N''NULL in required column ChatParticipants.ConversationId: source values needed.'', 1;';
EXEC sys.sp_executesql N'IF COL_LENGTH(N''dbo.ChatParticipants'',N''UserId'') IS NULL BEGIN IF EXISTS (SELECT 1 FROM dbo.[ChatParticipants]) THROW 51001, N''Missing required column ChatParticipants.UserId: source values needed; no invented data.'', 1; ALTER TABLE dbo.[ChatParticipants] ADD [UserId] INT NOT NULL; END;';
EXEC sys.sp_executesql N'IF EXISTS (SELECT 1 FROM dbo.[ChatParticipants] WHERE [UserId] IS NULL) THROW 51002, N''NULL in required column ChatParticipants.UserId: source values needed.'', 1;';
EXEC sys.sp_executesql N'IF COL_LENGTH(N''dbo.ChatParticipants'',N''RoleInChat'') IS NULL BEGIN IF EXISTS (SELECT 1 FROM dbo.[ChatParticipants]) THROW 51001, N''Missing required column ChatParticipants.RoleInChat: source values needed; no invented data.'', 1; ALTER TABLE dbo.[ChatParticipants] ADD [RoleInChat] VARCHAR(20) NOT NULL; END;';
EXEC sys.sp_executesql N'IF EXISTS (SELECT 1 FROM dbo.[ChatParticipants] WHERE [RoleInChat] IS NULL) THROW 51002, N''NULL in required column ChatParticipants.RoleInChat: source values needed.'', 1;';
EXEC sys.sp_executesql N'IF COL_LENGTH(N''dbo.ChatParticipants'',N''JoinedAt'') IS NULL BEGIN ALTER TABLE dbo.[ChatParticipants] ADD [JoinedAt] DATETIME2 NOT NULL DEFAULT SYSDATETIME() WITH VALUES; END;';
EXEC sys.sp_executesql N'UPDATE dbo.[ChatParticipants] SET [JoinedAt] = SYSDATETIME() WHERE [JoinedAt] IS NULL;';
EXEC sys.sp_executesql N'IF EXISTS (SELECT 1 FROM dbo.[ChatParticipants] WHERE [JoinedAt] IS NULL) THROW 51002, N''NULL in required column ChatParticipants.JoinedAt: source values needed.'', 1;';
EXEC sys.sp_executesql N'IF COL_LENGTH(N''dbo.ChatParticipants'',N''LastReadMessageId'') IS NULL BEGIN ALTER TABLE dbo.[ChatParticipants] ADD [LastReadMessageId] BIGINT NULL; END;';
EXEC sys.sp_executesql N'IF OBJECT_ID(N''dbo.ChatMessages'',N''U'') IS NULL CREATE TABLE dbo.ChatMessages (
    MessageId BIGINT IDENTITY(1,1) PRIMARY KEY,
    ConversationId BIGINT NOT NULL,
    SenderId INT NOT NULL,
    OriginalContent NVARCHAR(2000) NOT NULL,
    FilteredContent NVARCHAR(2000) NOT NULL,
    IsMasked BIT NOT NULL DEFAULT 0,
    CreatedAt DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
    CONSTRAINT FK_ChatMsg_Conv FOREIGN KEY (ConversationId) REFERENCES ChatConversations(ConversationId) ON DELETE CASCADE,
    CONSTRAINT FK_ChatMsg_Sender FOREIGN KEY (SenderId) REFERENCES Users(UserId));';
EXEC sys.sp_executesql N'IF COL_LENGTH(N''dbo.ChatMessages'',N''MessageId'') IS NULL BEGIN ALTER TABLE dbo.[ChatMessages] ADD [MessageId] BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY; END;';
EXEC sys.sp_executesql N'IF COL_LENGTH(N''dbo.ChatMessages'',N''ConversationId'') IS NULL BEGIN IF EXISTS (SELECT 1 FROM dbo.[ChatMessages]) THROW 51001, N''Missing required column ChatMessages.ConversationId: source values needed; no invented data.'', 1; ALTER TABLE dbo.[ChatMessages] ADD [ConversationId] BIGINT NOT NULL; END;';
EXEC sys.sp_executesql N'IF EXISTS (SELECT 1 FROM dbo.[ChatMessages] WHERE [ConversationId] IS NULL) THROW 51002, N''NULL in required column ChatMessages.ConversationId: source values needed.'', 1;';
EXEC sys.sp_executesql N'IF COL_LENGTH(N''dbo.ChatMessages'',N''SenderId'') IS NULL BEGIN IF EXISTS (SELECT 1 FROM dbo.[ChatMessages]) THROW 51001, N''Missing required column ChatMessages.SenderId: source values needed; no invented data.'', 1; ALTER TABLE dbo.[ChatMessages] ADD [SenderId] INT NOT NULL; END;';
EXEC sys.sp_executesql N'IF EXISTS (SELECT 1 FROM dbo.[ChatMessages] WHERE [SenderId] IS NULL) THROW 51002, N''NULL in required column ChatMessages.SenderId: source values needed.'', 1;';
EXEC sys.sp_executesql N'IF COL_LENGTH(N''dbo.ChatMessages'',N''OriginalContent'') IS NULL BEGIN IF EXISTS (SELECT 1 FROM dbo.[ChatMessages]) THROW 51001, N''Missing required column ChatMessages.OriginalContent: source values needed; no invented data.'', 1; ALTER TABLE dbo.[ChatMessages] ADD [OriginalContent] NVARCHAR(2000) NOT NULL; END;';
EXEC sys.sp_executesql N'IF EXISTS (SELECT 1 FROM dbo.[ChatMessages] WHERE [OriginalContent] IS NULL) THROW 51002, N''NULL in required column ChatMessages.OriginalContent: source values needed.'', 1;';
EXEC sys.sp_executesql N'IF COL_LENGTH(N''dbo.ChatMessages'',N''FilteredContent'') IS NULL BEGIN IF EXISTS (SELECT 1 FROM dbo.[ChatMessages]) THROW 51001, N''Missing required column ChatMessages.FilteredContent: source values needed; no invented data.'', 1; ALTER TABLE dbo.[ChatMessages] ADD [FilteredContent] NVARCHAR(2000) NOT NULL; END;';
EXEC sys.sp_executesql N'IF EXISTS (SELECT 1 FROM dbo.[ChatMessages] WHERE [FilteredContent] IS NULL) THROW 51002, N''NULL in required column ChatMessages.FilteredContent: source values needed.'', 1;';
EXEC sys.sp_executesql N'IF COL_LENGTH(N''dbo.ChatMessages'',N''IsMasked'') IS NULL BEGIN ALTER TABLE dbo.[ChatMessages] ADD [IsMasked] BIT NOT NULL DEFAULT 0 WITH VALUES; END;';
EXEC sys.sp_executesql N'UPDATE dbo.[ChatMessages] SET [IsMasked] = 0 WHERE [IsMasked] IS NULL;';
EXEC sys.sp_executesql N'IF EXISTS (SELECT 1 FROM dbo.[ChatMessages] WHERE [IsMasked] IS NULL) THROW 51002, N''NULL in required column ChatMessages.IsMasked: source values needed.'', 1;';
EXEC sys.sp_executesql N'IF COL_LENGTH(N''dbo.ChatMessages'',N''CreatedAt'') IS NULL BEGIN ALTER TABLE dbo.[ChatMessages] ADD [CreatedAt] DATETIME2 NOT NULL DEFAULT SYSDATETIME() WITH VALUES; END;';
EXEC sys.sp_executesql N'UPDATE dbo.[ChatMessages] SET [CreatedAt] = SYSDATETIME() WHERE [CreatedAt] IS NULL;';
EXEC sys.sp_executesql N'IF EXISTS (SELECT 1 FROM dbo.[ChatMessages] WHERE [CreatedAt] IS NULL) THROW 51002, N''NULL in required column ChatMessages.CreatedAt: source values needed.'', 1;';
EXEC sys.sp_executesql N'IF OBJECT_ID(N''dbo.BannedWords'',N''U'') IS NULL CREATE TABLE dbo.BannedWords (
    WordId INT IDENTITY(1,1) PRIMARY KEY,
    Word NVARCHAR(100) NOT NULL,
    NormalizedWord VARCHAR(100) NOT NULL,
    Action VARCHAR(10) NOT NULL DEFAULT ''MASK'', 
    Severity VARCHAR(15) NOT NULL DEFAULT ''MEDIUM'',
    IsActive BIT NOT NULL DEFAULT 1,
    CreatedBy INT NULL,
    CreatedAt DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
    CONSTRAINT UQ_BannedWords_Norm UNIQUE (NormalizedWord));';
EXEC sys.sp_executesql N'IF COL_LENGTH(N''dbo.BannedWords'',N''WordId'') IS NULL BEGIN ALTER TABLE dbo.[BannedWords] ADD [WordId] INT IDENTITY(1,1) NOT NULL PRIMARY KEY; END;';
EXEC sys.sp_executesql N'IF COL_LENGTH(N''dbo.BannedWords'',N''Word'') IS NULL BEGIN IF EXISTS (SELECT 1 FROM dbo.[BannedWords]) THROW 51001, N''Missing required column BannedWords.Word: source values needed; no invented data.'', 1; ALTER TABLE dbo.[BannedWords] ADD [Word] NVARCHAR(100) NOT NULL; END;';
EXEC sys.sp_executesql N'IF EXISTS (SELECT 1 FROM dbo.[BannedWords] WHERE [Word] IS NULL) THROW 51002, N''NULL in required column BannedWords.Word: source values needed.'', 1;';
EXEC sys.sp_executesql N'IF COL_LENGTH(N''dbo.BannedWords'',N''NormalizedWord'') IS NULL BEGIN IF EXISTS (SELECT 1 FROM dbo.[BannedWords]) THROW 51001, N''Missing required column BannedWords.NormalizedWord: source values needed; no invented data.'', 1; ALTER TABLE dbo.[BannedWords] ADD [NormalizedWord] VARCHAR(100) NOT NULL; END;';
EXEC sys.sp_executesql N'IF EXISTS (SELECT 1 FROM dbo.[BannedWords] WHERE [NormalizedWord] IS NULL) THROW 51002, N''NULL in required column BannedWords.NormalizedWord: source values needed.'', 1;';
EXEC sys.sp_executesql N'IF COL_LENGTH(N''dbo.BannedWords'',N''Action'') IS NULL BEGIN ALTER TABLE dbo.[BannedWords] ADD [Action] VARCHAR(10) NOT NULL DEFAULT ''MASK'' WITH VALUES; END;';
EXEC sys.sp_executesql N'UPDATE dbo.[BannedWords] SET [Action] = ''MASK'' WHERE [Action] IS NULL;';
EXEC sys.sp_executesql N'IF EXISTS (SELECT 1 FROM dbo.[BannedWords] WHERE [Action] IS NULL) THROW 51002, N''NULL in required column BannedWords.Action: source values needed.'', 1;';
EXEC sys.sp_executesql N'IF COL_LENGTH(N''dbo.BannedWords'',N''Severity'') IS NULL BEGIN ALTER TABLE dbo.[BannedWords] ADD [Severity] VARCHAR(15) NOT NULL DEFAULT ''MEDIUM'' WITH VALUES; END;';
EXEC sys.sp_executesql N'UPDATE dbo.[BannedWords] SET [Severity] = ''MEDIUM'' WHERE [Severity] IS NULL;';
EXEC sys.sp_executesql N'IF EXISTS (SELECT 1 FROM dbo.[BannedWords] WHERE [Severity] IS NULL) THROW 51002, N''NULL in required column BannedWords.Severity: source values needed.'', 1;';
EXEC sys.sp_executesql N'IF COL_LENGTH(N''dbo.BannedWords'',N''IsActive'') IS NULL BEGIN ALTER TABLE dbo.[BannedWords] ADD [IsActive] BIT NOT NULL DEFAULT 1 WITH VALUES; END;';
EXEC sys.sp_executesql N'UPDATE dbo.[BannedWords] SET [IsActive] = 1 WHERE [IsActive] IS NULL;';
EXEC sys.sp_executesql N'IF EXISTS (SELECT 1 FROM dbo.[BannedWords] WHERE [IsActive] IS NULL) THROW 51002, N''NULL in required column BannedWords.IsActive: source values needed.'', 1;';
EXEC sys.sp_executesql N'IF COL_LENGTH(N''dbo.BannedWords'',N''CreatedBy'') IS NULL BEGIN ALTER TABLE dbo.[BannedWords] ADD [CreatedBy] INT NULL; END;';
EXEC sys.sp_executesql N'IF COL_LENGTH(N''dbo.BannedWords'',N''CreatedAt'') IS NULL BEGIN ALTER TABLE dbo.[BannedWords] ADD [CreatedAt] DATETIME2 NOT NULL DEFAULT SYSDATETIME() WITH VALUES; END;';
EXEC sys.sp_executesql N'UPDATE dbo.[BannedWords] SET [CreatedAt] = SYSDATETIME() WHERE [CreatedAt] IS NULL;';
EXEC sys.sp_executesql N'IF EXISTS (SELECT 1 FROM dbo.[BannedWords] WHERE [CreatedAt] IS NULL) THROW 51002, N''NULL in required column BannedWords.CreatedAt: source values needed.'', 1;';
EXEC sys.sp_executesql N'IF OBJECT_ID(N''dbo.ChatViolations'',N''U'') IS NULL CREATE TABLE dbo.ChatViolations (
    ViolationId BIGINT IDENTITY(1,1) PRIMARY KEY,
    UserId INT NOT NULL,
    ConversationId BIGINT NULL,
    RawContent NVARCHAR(2000) NOT NULL,
    MatchedWord NVARCHAR(100) NOT NULL,
    ActionTaken VARCHAR(10) NOT NULL, 
    CreatedAt DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
    CONSTRAINT FK_ChatViol_User FOREIGN KEY (UserId) REFERENCES Users(UserId));';
EXEC sys.sp_executesql N'IF COL_LENGTH(N''dbo.ChatViolations'',N''ViolationId'') IS NULL BEGIN ALTER TABLE dbo.[ChatViolations] ADD [ViolationId] BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY; END;';
EXEC sys.sp_executesql N'IF COL_LENGTH(N''dbo.ChatViolations'',N''UserId'') IS NULL BEGIN IF EXISTS (SELECT 1 FROM dbo.[ChatViolations]) THROW 51001, N''Missing required column ChatViolations.UserId: source values needed; no invented data.'', 1; ALTER TABLE dbo.[ChatViolations] ADD [UserId] INT NOT NULL; END;';
EXEC sys.sp_executesql N'IF EXISTS (SELECT 1 FROM dbo.[ChatViolations] WHERE [UserId] IS NULL) THROW 51002, N''NULL in required column ChatViolations.UserId: source values needed.'', 1;';
EXEC sys.sp_executesql N'IF COL_LENGTH(N''dbo.ChatViolations'',N''ConversationId'') IS NULL BEGIN ALTER TABLE dbo.[ChatViolations] ADD [ConversationId] BIGINT NULL; END;';
EXEC sys.sp_executesql N'IF COL_LENGTH(N''dbo.ChatViolations'',N''RawContent'') IS NULL BEGIN IF EXISTS (SELECT 1 FROM dbo.[ChatViolations]) THROW 51001, N''Missing required column ChatViolations.RawContent: source values needed; no invented data.'', 1; ALTER TABLE dbo.[ChatViolations] ADD [RawContent] NVARCHAR(2000) NOT NULL; END;';
EXEC sys.sp_executesql N'IF EXISTS (SELECT 1 FROM dbo.[ChatViolations] WHERE [RawContent] IS NULL) THROW 51002, N''NULL in required column ChatViolations.RawContent: source values needed.'', 1;';
EXEC sys.sp_executesql N'IF COL_LENGTH(N''dbo.ChatViolations'',N''MatchedWord'') IS NULL BEGIN IF EXISTS (SELECT 1 FROM dbo.[ChatViolations]) THROW 51001, N''Missing required column ChatViolations.MatchedWord: source values needed; no invented data.'', 1; ALTER TABLE dbo.[ChatViolations] ADD [MatchedWord] NVARCHAR(100) NOT NULL; END;';
EXEC sys.sp_executesql N'IF EXISTS (SELECT 1 FROM dbo.[ChatViolations] WHERE [MatchedWord] IS NULL) THROW 51002, N''NULL in required column ChatViolations.MatchedWord: source values needed.'', 1;';
EXEC sys.sp_executesql N'IF COL_LENGTH(N''dbo.ChatViolations'',N''ActionTaken'') IS NULL BEGIN IF EXISTS (SELECT 1 FROM dbo.[ChatViolations]) THROW 51001, N''Missing required column ChatViolations.ActionTaken: source values needed; no invented data.'', 1; ALTER TABLE dbo.[ChatViolations] ADD [ActionTaken] VARCHAR(10) NOT NULL; END;';
EXEC sys.sp_executesql N'IF EXISTS (SELECT 1 FROM dbo.[ChatViolations] WHERE [ActionTaken] IS NULL) THROW 51002, N''NULL in required column ChatViolations.ActionTaken: source values needed.'', 1;';
EXEC sys.sp_executesql N'IF COL_LENGTH(N''dbo.ChatViolations'',N''CreatedAt'') IS NULL BEGIN ALTER TABLE dbo.[ChatViolations] ADD [CreatedAt] DATETIME2 NOT NULL DEFAULT SYSDATETIME() WITH VALUES; END;';
EXEC sys.sp_executesql N'UPDATE dbo.[ChatViolations] SET [CreatedAt] = SYSDATETIME() WHERE [CreatedAt] IS NULL;';
EXEC sys.sp_executesql N'IF EXISTS (SELECT 1 FROM dbo.[ChatViolations] WHERE [CreatedAt] IS NULL) THROW 51002, N''NULL in required column ChatViolations.CreatedAt: source values needed.'', 1;';
EXEC sys.sp_executesql N'IF OBJECT_ID(N''dbo.StockAdjustmentLogs'',N''U'') IS NULL CREATE TABLE dbo.StockAdjustmentLogs (
        LogId INT IDENTITY(1,1) PRIMARY KEY,
        VariantId INT NOT NULL,
        Sku NVARCHAR(100) NOT NULL,
        PreviousStock INT NOT NULL,
        DeltaStock INT NOT NULL,
        NewStock INT NOT NULL,
        Reason NVARCHAR(500) NULL,
        AdjustedBy NVARCHAR(150) NULL,
        AdjustedAt DATETIME2 NOT NULL DEFAULT GETDATE());';
EXEC sys.sp_executesql N'IF COL_LENGTH(N''dbo.StockAdjustmentLogs'',N''LogId'') IS NULL BEGIN ALTER TABLE dbo.[StockAdjustmentLogs] ADD [LogId] INT IDENTITY(1,1) NOT NULL PRIMARY KEY; END;';
EXEC sys.sp_executesql N'IF COL_LENGTH(N''dbo.StockAdjustmentLogs'',N''VariantId'') IS NULL BEGIN IF EXISTS (SELECT 1 FROM dbo.[StockAdjustmentLogs]) THROW 51001, N''Missing required column StockAdjustmentLogs.VariantId: source values needed; no invented data.'', 1; ALTER TABLE dbo.[StockAdjustmentLogs] ADD [VariantId] INT NOT NULL; END;';
EXEC sys.sp_executesql N'IF EXISTS (SELECT 1 FROM dbo.[StockAdjustmentLogs] WHERE [VariantId] IS NULL) THROW 51002, N''NULL in required column StockAdjustmentLogs.VariantId: source values needed.'', 1;';
EXEC sys.sp_executesql N'IF COL_LENGTH(N''dbo.StockAdjustmentLogs'',N''Sku'') IS NULL BEGIN IF EXISTS (SELECT 1 FROM dbo.[StockAdjustmentLogs]) THROW 51001, N''Missing required column StockAdjustmentLogs.Sku: source values needed; no invented data.'', 1; ALTER TABLE dbo.[StockAdjustmentLogs] ADD [Sku] NVARCHAR(100) NOT NULL; END;';
EXEC sys.sp_executesql N'IF EXISTS (SELECT 1 FROM dbo.[StockAdjustmentLogs] WHERE [Sku] IS NULL) THROW 51002, N''NULL in required column StockAdjustmentLogs.Sku: source values needed.'', 1;';
EXEC sys.sp_executesql N'IF COL_LENGTH(N''dbo.StockAdjustmentLogs'',N''PreviousStock'') IS NULL BEGIN IF EXISTS (SELECT 1 FROM dbo.[StockAdjustmentLogs]) THROW 51001, N''Missing required column StockAdjustmentLogs.PreviousStock: source values needed; no invented data.'', 1; ALTER TABLE dbo.[StockAdjustmentLogs] ADD [PreviousStock] INT NOT NULL; END;';
EXEC sys.sp_executesql N'IF EXISTS (SELECT 1 FROM dbo.[StockAdjustmentLogs] WHERE [PreviousStock] IS NULL) THROW 51002, N''NULL in required column StockAdjustmentLogs.PreviousStock: source values needed.'', 1;';
EXEC sys.sp_executesql N'IF COL_LENGTH(N''dbo.StockAdjustmentLogs'',N''DeltaStock'') IS NULL BEGIN IF EXISTS (SELECT 1 FROM dbo.[StockAdjustmentLogs]) THROW 51001, N''Missing required column StockAdjustmentLogs.DeltaStock: source values needed; no invented data.'', 1; ALTER TABLE dbo.[StockAdjustmentLogs] ADD [DeltaStock] INT NOT NULL; END;';
EXEC sys.sp_executesql N'IF EXISTS (SELECT 1 FROM dbo.[StockAdjustmentLogs] WHERE [DeltaStock] IS NULL) THROW 51002, N''NULL in required column StockAdjustmentLogs.DeltaStock: source values needed.'', 1;';
EXEC sys.sp_executesql N'IF COL_LENGTH(N''dbo.StockAdjustmentLogs'',N''NewStock'') IS NULL BEGIN IF EXISTS (SELECT 1 FROM dbo.[StockAdjustmentLogs]) THROW 51001, N''Missing required column StockAdjustmentLogs.NewStock: source values needed; no invented data.'', 1; ALTER TABLE dbo.[StockAdjustmentLogs] ADD [NewStock] INT NOT NULL; END;';
EXEC sys.sp_executesql N'IF EXISTS (SELECT 1 FROM dbo.[StockAdjustmentLogs] WHERE [NewStock] IS NULL) THROW 51002, N''NULL in required column StockAdjustmentLogs.NewStock: source values needed.'', 1;';
EXEC sys.sp_executesql N'IF COL_LENGTH(N''dbo.StockAdjustmentLogs'',N''Reason'') IS NULL BEGIN ALTER TABLE dbo.[StockAdjustmentLogs] ADD [Reason] NVARCHAR(500) NULL; END;';
EXEC sys.sp_executesql N'IF COL_LENGTH(N''dbo.StockAdjustmentLogs'',N''AdjustedBy'') IS NULL BEGIN ALTER TABLE dbo.[StockAdjustmentLogs] ADD [AdjustedBy] NVARCHAR(150) NULL; END;';
EXEC sys.sp_executesql N'IF COL_LENGTH(N''dbo.StockAdjustmentLogs'',N''AdjustedAt'') IS NULL BEGIN ALTER TABLE dbo.[StockAdjustmentLogs] ADD [AdjustedAt] DATETIME2 NOT NULL DEFAULT GETDATE() WITH VALUES; END;';
EXEC sys.sp_executesql N'UPDATE dbo.[StockAdjustmentLogs] SET [AdjustedAt] = GETDATE() WHERE [AdjustedAt] IS NULL;';
EXEC sys.sp_executesql N'IF EXISTS (SELECT 1 FROM dbo.[StockAdjustmentLogs] WHERE [AdjustedAt] IS NULL) THROW 51002, N''NULL in required column StockAdjustmentLogs.AdjustedAt: source values needed.'', 1;';
EXEC sys.sp_executesql N'IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id=OBJECT_ID(N''dbo.Users'') AND name=N''UX_Users_GoogleSubject'') CREATE UNIQUE INDEX UX_Users_GoogleSubject ON dbo.Users(GoogleSubject) WHERE GoogleSubject IS NOT NULL;';
EXEC sys.sp_executesql N'IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id=OBJECT_ID(N''dbo.Users'') AND name=N''IX_Users_RoleId'') CREATE INDEX IX_Users_RoleId ON dbo.Users(RoleId);';
EXEC sys.sp_executesql N'IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id=OBJECT_ID(N''dbo.Products'') AND name=N''IX_Products_CategoryId_IsActive'') CREATE INDEX IX_Products_CategoryId_IsActive ON dbo.Products(CategoryId, IsActive);';
EXEC sys.sp_executesql N'IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id=OBJECT_ID(N''dbo.Products'') AND name=N''IX_Products_ProductName'') CREATE INDEX IX_Products_ProductName ON dbo.Products(ProductName);';
EXEC sys.sp_executesql N'IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id=OBJECT_ID(N''dbo.Products'') AND name=N''IX_Products_BasePrice'') CREATE INDEX IX_Products_BasePrice ON dbo.Products(BasePrice);';
EXEC sys.sp_executesql N'IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id=OBJECT_ID(N''dbo.ProductVariants'') AND name=N''IX_ProductVariants_ProductId'') CREATE INDEX IX_ProductVariants_ProductId ON dbo.ProductVariants(ProductId);';
EXEC sys.sp_executesql N'IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id=OBJECT_ID(N''dbo.ProductVariants'') AND name=N''IX_ProductVariants_StockQuantity'') CREATE INDEX IX_ProductVariants_StockQuantity ON dbo.ProductVariants(StockQuantity);';
EXEC sys.sp_executesql N'IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id=OBJECT_ID(N''dbo.Orders'') AND name=N''IX_Orders_UserId_OrderDate'') CREATE INDEX IX_Orders_UserId_OrderDate ON dbo.Orders(UserId, OrderDate DESC);';
EXEC sys.sp_executesql N'IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id=OBJECT_ID(N''dbo.Orders'') AND name=N''IX_Orders_OrderStatus_OrderDate'') CREATE INDEX IX_Orders_OrderStatus_OrderDate ON dbo.Orders(OrderStatus, OrderDate DESC);';
EXEC sys.sp_executesql N'IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id=OBJECT_ID(N''dbo.OrderItems'') AND name=N''IX_OrderItems_OrderId'') CREATE INDEX IX_OrderItems_OrderId ON dbo.OrderItems(OrderId);';
EXEC sys.sp_executesql N'IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id=OBJECT_ID(N''dbo.OrderItems'') AND name=N''IX_OrderItems_VariantId'') CREATE INDEX IX_OrderItems_VariantId ON dbo.OrderItems(VariantId);';
EXEC sys.sp_executesql N'IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id=OBJECT_ID(N''dbo.CartItems'') AND name=N''IX_CartItems_VariantId'') CREATE INDEX IX_CartItems_VariantId ON dbo.CartItems(VariantId);';
EXEC sys.sp_executesql N'IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id=OBJECT_ID(N''dbo.ImportReceipts'') AND name=N''IX_ImportReceipts_ImportDate'') CREATE INDEX IX_ImportReceipts_ImportDate ON dbo.ImportReceipts(ImportDate);';
EXEC sys.sp_executesql N'IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id=OBJECT_ID(N''dbo.ImportReceiptDetails'') AND name=N''IX_ImportReceiptDetails_ReceiptId'') CREATE INDEX IX_ImportReceiptDetails_ReceiptId ON dbo.ImportReceiptDetails(ImportReceiptId);';
EXEC sys.sp_executesql N'IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id=OBJECT_ID(N''dbo.ImportReceiptDetails'') AND name=N''IX_ImportReceiptDetails_VariantId'') CREATE INDEX IX_ImportReceiptDetails_VariantId ON dbo.ImportReceiptDetails(VariantId);';
EXEC sys.sp_executesql N'IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id=OBJECT_ID(N''dbo.StockTransactions'') AND name=N''IX_StockTransactions_CreatedAt'') CREATE INDEX IX_StockTransactions_CreatedAt ON dbo.StockTransactions(CreatedAt DESC);';
EXEC sys.sp_executesql N'IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id=OBJECT_ID(N''dbo.StockTransactions'') AND name=N''IX_StockTransactions_VariantId'') CREATE INDEX IX_StockTransactions_VariantId ON dbo.StockTransactions(VariantId, CreatedAt DESC);';
EXEC sys.sp_executesql N'IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id=OBJECT_ID(N''dbo.StockAdjustmentLogs'') AND name=N''IX_StockAdjustmentLogs_AdjustedAt'') CREATE INDEX IX_StockAdjustmentLogs_AdjustedAt ON dbo.StockAdjustmentLogs(AdjustedAt DESC);';
EXEC sys.sp_executesql N'DECLARE @statusConstraint sysname;
DECLARE @dropStatusSql nvarchar(max);
WHILE 1 = 1
BEGIN
    SET @statusConstraint = NULL;
    SELECT TOP (1) @statusConstraint = cc.name
    FROM sys.check_constraints cc
    WHERE cc.parent_object_id = OBJECT_ID(N''dbo.Orders'', N''U'')
      AND (cc.name = N''CK_Orders_OrderStatus_TV4''
           OR (cc.definition LIKE N''%OrderStatus%''
               AND cc.definition LIKE N''%PENDING%''
               AND cc.definition LIKE N''%COMPLETED%''
               AND cc.definition LIKE N''%CANCELLED%''));
    IF @statusConstraint IS NULL BREAK;
    SET @dropStatusSql = N''ALTER TABLE dbo.Orders DROP CONSTRAINT '' + QUOTENAME(@statusConstraint);
    EXEC sys.sp_executesql @dropStatusSql;
END;
ALTER TABLE dbo.Orders WITH CHECK ADD CONSTRAINT CK_Orders_OrderStatus_TV4
CHECK (OrderStatus IN (''PENDING'',''CONFIRMED'',''PROCESSING'',''SHIPPING'',''COMPLETED'',''CANCELLED'',''RETURN_REQUESTED'',''RETURN_RECEIVED'',''RETURNED''));';
EXEC sys.sp_executesql N'IF NOT EXISTS (SELECT 1 FROM dbo.Roles WHERE RoleName=N''ADMIN'') INSERT dbo.Roles(RoleName) VALUES(N''ADMIN'');';
EXEC sys.sp_executesql N'IF NOT EXISTS (SELECT 1 FROM dbo.Roles WHERE RoleName=N''STAFF'') INSERT dbo.Roles(RoleName) VALUES(N''STAFF'');';
EXEC sys.sp_executesql N'IF NOT EXISTS (SELECT 1 FROM dbo.Roles WHERE RoleName=N''CUSTOMER'') INSERT dbo.Roles(RoleName) VALUES(N''CUSTOMER'');';
EXEC sys.sp_executesql N'IF NOT EXISTS (SELECT 1 FROM dbo.Categories WHERE CategoryName=N''Áo thun'') INSERT dbo.Categories(CategoryName,Description) VALUES(N''Áo thun'',N''Áo thun nam nữ''); UPDATE dbo.Categories SET Description=N''Áo thun nam nữ'' WHERE CategoryName=N''Áo thun'' AND Description IS NULL;';
EXEC sys.sp_executesql N'IF NOT EXISTS (SELECT 1 FROM dbo.Categories WHERE CategoryName=N''Áo sơ mi'') INSERT dbo.Categories(CategoryName,Description) VALUES(N''Áo sơ mi'',N''Áo sơ mi công sở và thường ngày''); UPDATE dbo.Categories SET Description=N''Áo sơ mi công sở và thường ngày'' WHERE CategoryName=N''Áo sơ mi'' AND Description IS NULL;';
EXEC sys.sp_executesql N'IF NOT EXISTS (SELECT 1 FROM dbo.Categories WHERE CategoryName=N''Quần jean'') INSERT dbo.Categories(CategoryName,Description) VALUES(N''Quần jean'',N''Quần jean nhiều kiểu dáng''); UPDATE dbo.Categories SET Description=N''Quần jean nhiều kiểu dáng'' WHERE CategoryName=N''Quần jean'' AND Description IS NULL;';
EXEC sys.sp_executesql N'IF NOT EXISTS (SELECT 1 FROM dbo.Categories WHERE CategoryName=N''Áo khoác'') INSERT dbo.Categories(CategoryName,Description) VALUES(N''Áo khoác'',N''Áo khoác ngoài''); UPDATE dbo.Categories SET Description=N''Áo khoác ngoài'' WHERE CategoryName=N''Áo khoác'' AND Description IS NULL;';
EXEC sys.sp_executesql N'IF NOT EXISTS (SELECT 1 FROM dbo.Categories WHERE CategoryName=N''Quần kaki'') INSERT dbo.Categories(CategoryName,Description) VALUES(N''Quần kaki'',N''Quần kaki đi học và đi làm''); UPDATE dbo.Categories SET Description=N''Quần kaki đi học và đi làm'' WHERE CategoryName=N''Quần kaki'' AND Description IS NULL;';
EXEC sys.sp_executesql N'IF NOT EXISTS (SELECT 1 FROM dbo.Categories WHERE CategoryName=N''Đầm'') INSERT dbo.Categories(CategoryName,Description) VALUES(N''Đầm'',N''Đầm thời trang nữ''); UPDATE dbo.Categories SET Description=N''Đầm thời trang nữ'' WHERE CategoryName=N''Đầm'' AND Description IS NULL;';
EXEC sys.sp_executesql N'IF NOT EXISTS (SELECT 1 FROM dbo.Categories WHERE CategoryName=N''Áo hoodie'') INSERT dbo.Categories(CategoryName,Description) VALUES(N''Áo hoodie'',N''Áo hoodie và áo nỉ''); UPDATE dbo.Categories SET Description=N''Áo hoodie và áo nỉ'' WHERE CategoryName=N''Áo hoodie'' AND Description IS NULL;';
EXEC sys.sp_executesql N'IF NOT EXISTS (SELECT 1 FROM dbo.Categories WHERE CategoryName=N''Phụ kiện'') INSERT dbo.Categories(CategoryName,Description) VALUES(N''Phụ kiện'',N''Phụ kiện thời trang''); UPDATE dbo.Categories SET Description=N''Phụ kiện thời trang'' WHERE CategoryName=N''Phụ kiện'' AND Description IS NULL;';
EXEC sys.sp_executesql N'IF NOT EXISTS (SELECT 1 FROM dbo.Products WHERE ProductName=N''Áo thun basic trắng'') INSERT dbo.Products(CategoryId,ProductName,Description,BasePrice,ImageUrl) SELECT CategoryId,N''Áo thun basic trắng'',N''Áo thun cotton basic'',159000,N''/images/ao-thun-basic-trang.jpg'' FROM dbo.Categories WHERE CategoryName=N''Áo thun''; UPDATE dbo.Products SET Description=COALESCE(Description,N''Áo thun cotton basic''), ImageUrl=COALESCE(ImageUrl,N''/images/ao-thun-basic-trang.jpg'') WHERE ProductName=N''Áo thun basic trắng'' AND CategoryId IN (SELECT CategoryId FROM dbo.Categories WHERE CategoryName=N''Áo thun'');';
EXEC sys.sp_executesql N'IF NOT EXISTS (SELECT 1 FROM dbo.Products WHERE ProductName=N''Áo thun basic đen'') INSERT dbo.Products(CategoryId,ProductName,Description,BasePrice,ImageUrl) SELECT CategoryId,N''Áo thun basic đen'',N''Áo thun cotton màu đen'',159000,N''/images/ao-thun-basic-den.jpg'' FROM dbo.Categories WHERE CategoryName=N''Áo thun''; UPDATE dbo.Products SET Description=COALESCE(Description,N''Áo thun cotton màu đen''), ImageUrl=COALESCE(ImageUrl,N''/images/ao-thun-basic-den.jpg'') WHERE ProductName=N''Áo thun basic đen'' AND CategoryId IN (SELECT CategoryId FROM dbo.Categories WHERE CategoryName=N''Áo thun'');';
EXEC sys.sp_executesql N'IF NOT EXISTS (SELECT 1 FROM dbo.Products WHERE ProductName=N''Áo thun oversize xanh'') INSERT dbo.Products(CategoryId,ProductName,Description,BasePrice,ImageUrl) SELECT CategoryId,N''Áo thun oversize xanh'',N''Áo thun oversize'',199000,N''/images/ao-thun-oversize-xanh.jpg'' FROM dbo.Categories WHERE CategoryName=N''Áo thun''; UPDATE dbo.Products SET Description=COALESCE(Description,N''Áo thun oversize''), ImageUrl=COALESCE(ImageUrl,N''/images/ao-thun-oversize-xanh.jpg'') WHERE ProductName=N''Áo thun oversize xanh'' AND CategoryId IN (SELECT CategoryId FROM dbo.Categories WHERE CategoryName=N''Áo thun'');';
EXEC sys.sp_executesql N'IF NOT EXISTS (SELECT 1 FROM dbo.Products WHERE ProductName=N''Áo sơ mi Oxford'') INSERT dbo.Products(CategoryId,ProductName,Description,BasePrice,ImageUrl) SELECT CategoryId,N''Áo sơ mi Oxford'',N''Áo sơ mi tay dài'',329000,N''/images/so-mi-oxford.jpg'' FROM dbo.Categories WHERE CategoryName=N''Áo sơ mi''; UPDATE dbo.Products SET Description=COALESCE(Description,N''Áo sơ mi tay dài''), ImageUrl=COALESCE(ImageUrl,N''/images/so-mi-oxford.jpg'') WHERE ProductName=N''Áo sơ mi Oxford'' AND CategoryId IN (SELECT CategoryId FROM dbo.Categories WHERE CategoryName=N''Áo sơ mi'');';
EXEC sys.sp_executesql N'IF NOT EXISTS (SELECT 1 FROM dbo.Products WHERE ProductName=N''Áo sơ mi linen'') INSERT dbo.Products(CategoryId,ProductName,Description,BasePrice,ImageUrl) SELECT CategoryId,N''Áo sơ mi linen'',N''Áo sơ mi linen thoáng mát'',359000,N''/images/so-mi-linen.jpg'' FROM dbo.Categories WHERE CategoryName=N''Áo sơ mi''; UPDATE dbo.Products SET Description=COALESCE(Description,N''Áo sơ mi linen thoáng mát''), ImageUrl=COALESCE(ImageUrl,N''/images/so-mi-linen.jpg'') WHERE ProductName=N''Áo sơ mi linen'' AND CategoryId IN (SELECT CategoryId FROM dbo.Categories WHERE CategoryName=N''Áo sơ mi'');';
EXEC sys.sp_executesql N'IF NOT EXISTS (SELECT 1 FROM dbo.Products WHERE ProductName=N''Áo sơ mi caro'') INSERT dbo.Products(CategoryId,ProductName,Description,BasePrice,ImageUrl) SELECT CategoryId,N''Áo sơ mi caro'',N''Áo sơ mi họa tiết caro'',299000,N''/images/so-mi-caro.jpg'' FROM dbo.Categories WHERE CategoryName=N''Áo sơ mi''; UPDATE dbo.Products SET Description=COALESCE(Description,N''Áo sơ mi họa tiết caro''), ImageUrl=COALESCE(ImageUrl,N''/images/so-mi-caro.jpg'') WHERE ProductName=N''Áo sơ mi caro'' AND CategoryId IN (SELECT CategoryId FROM dbo.Categories WHERE CategoryName=N''Áo sơ mi'');';
EXEC sys.sp_executesql N'IF NOT EXISTS (SELECT 1 FROM dbo.Products WHERE ProductName=N''Quần jean slim fit'') INSERT dbo.Products(CategoryId,ProductName,Description,BasePrice,ImageUrl) SELECT CategoryId,N''Quần jean slim fit'',N''Quần jean dáng slim fit'',429000,N''/images/jean-slim.jpg'' FROM dbo.Categories WHERE CategoryName=N''Quần jean''; UPDATE dbo.Products SET Description=COALESCE(Description,N''Quần jean dáng slim fit''), ImageUrl=COALESCE(ImageUrl,N''/images/jean-slim.jpg'') WHERE ProductName=N''Quần jean slim fit'' AND CategoryId IN (SELECT CategoryId FROM dbo.Categories WHERE CategoryName=N''Quần jean'');';
EXEC sys.sp_executesql N'IF NOT EXISTS (SELECT 1 FROM dbo.Products WHERE ProductName=N''Quần jean straight'') INSERT dbo.Products(CategoryId,ProductName,Description,BasePrice,ImageUrl) SELECT CategoryId,N''Quần jean straight'',N''Quần jean dáng đứng'',449000,N''/images/jean-straight.jpg'' FROM dbo.Categories WHERE CategoryName=N''Quần jean''; UPDATE dbo.Products SET Description=COALESCE(Description,N''Quần jean dáng đứng''), ImageUrl=COALESCE(ImageUrl,N''/images/jean-straight.jpg'') WHERE ProductName=N''Quần jean straight'' AND CategoryId IN (SELECT CategoryId FROM dbo.Categories WHERE CategoryName=N''Quần jean'');';
EXEC sys.sp_executesql N'IF NOT EXISTS (SELECT 1 FROM dbo.Products WHERE ProductName=N''Quần jean wide leg'') INSERT dbo.Products(CategoryId,ProductName,Description,BasePrice,ImageUrl) SELECT CategoryId,N''Quần jean wide leg'',N''Quần jean ống rộng'',469000,N''/images/jean-wide.jpg'' FROM dbo.Categories WHERE CategoryName=N''Quần jean''; UPDATE dbo.Products SET Description=COALESCE(Description,N''Quần jean ống rộng''), ImageUrl=COALESCE(ImageUrl,N''/images/jean-wide.jpg'') WHERE ProductName=N''Quần jean wide leg'' AND CategoryId IN (SELECT CategoryId FROM dbo.Categories WHERE CategoryName=N''Quần jean'');';
EXEC sys.sp_executesql N'IF NOT EXISTS (SELECT 1 FROM dbo.Products WHERE ProductName=N''Áo khoác denim'') INSERT dbo.Products(CategoryId,ProductName,Description,BasePrice,ImageUrl) SELECT CategoryId,N''Áo khoác denim'',N''Áo khoác denim'',599000,N''/images/khoac-denim.jpg'' FROM dbo.Categories WHERE CategoryName=N''Áo khoác''; UPDATE dbo.Products SET Description=COALESCE(Description,N''Áo khoác denim''), ImageUrl=COALESCE(ImageUrl,N''/images/khoac-denim.jpg'') WHERE ProductName=N''Áo khoác denim'' AND CategoryId IN (SELECT CategoryId FROM dbo.Categories WHERE CategoryName=N''Áo khoác'');';
EXEC sys.sp_executesql N'IF NOT EXISTS (SELECT 1 FROM dbo.Products WHERE ProductName=N''Áo khoác gió'') INSERT dbo.Products(CategoryId,ProductName,Description,BasePrice,ImageUrl) SELECT CategoryId,N''Áo khoác gió'',N''Áo khoác gió nhẹ'',399000,N''/images/khoac-gio.jpg'' FROM dbo.Categories WHERE CategoryName=N''Áo khoác''; UPDATE dbo.Products SET Description=COALESCE(Description,N''Áo khoác gió nhẹ''), ImageUrl=COALESCE(ImageUrl,N''/images/khoac-gio.jpg'') WHERE ProductName=N''Áo khoác gió'' AND CategoryId IN (SELECT CategoryId FROM dbo.Categories WHERE CategoryName=N''Áo khoác'');';
EXEC sys.sp_executesql N'IF NOT EXISTS (SELECT 1 FROM dbo.Products WHERE ProductName=N''Áo khoác bomber'') INSERT dbo.Products(CategoryId,ProductName,Description,BasePrice,ImageUrl) SELECT CategoryId,N''Áo khoác bomber'',N''Áo khoác bomber'',649000,N''/images/khoac-bomber.jpg'' FROM dbo.Categories WHERE CategoryName=N''Áo khoác''; UPDATE dbo.Products SET Description=COALESCE(Description,N''Áo khoác bomber''), ImageUrl=COALESCE(ImageUrl,N''/images/khoac-bomber.jpg'') WHERE ProductName=N''Áo khoác bomber'' AND CategoryId IN (SELECT CategoryId FROM dbo.Categories WHERE CategoryName=N''Áo khoác'');';
EXEC sys.sp_executesql N'IF NOT EXISTS (SELECT 1 FROM dbo.Products WHERE ProductName=N''Quần kaki slim'') INSERT dbo.Products(CategoryId,ProductName,Description,BasePrice,ImageUrl) SELECT CategoryId,N''Quần kaki slim'',N''Quần kaki dáng slim'',359000,N''/images/kaki-slim.jpg'' FROM dbo.Categories WHERE CategoryName=N''Quần kaki''; UPDATE dbo.Products SET Description=COALESCE(Description,N''Quần kaki dáng slim''), ImageUrl=COALESCE(ImageUrl,N''/images/kaki-slim.jpg'') WHERE ProductName=N''Quần kaki slim'' AND CategoryId IN (SELECT CategoryId FROM dbo.Categories WHERE CategoryName=N''Quần kaki'');';
EXEC sys.sp_executesql N'IF NOT EXISTS (SELECT 1 FROM dbo.Products WHERE ProductName=N''Quần kaki straight'') INSERT dbo.Products(CategoryId,ProductName,Description,BasePrice,ImageUrl) SELECT CategoryId,N''Quần kaki straight'',N''Quần kaki dáng đứng'',379000,N''/images/kaki-straight.jpg'' FROM dbo.Categories WHERE CategoryName=N''Quần kaki''; UPDATE dbo.Products SET Description=COALESCE(Description,N''Quần kaki dáng đứng''), ImageUrl=COALESCE(ImageUrl,N''/images/kaki-straight.jpg'') WHERE ProductName=N''Quần kaki straight'' AND CategoryId IN (SELECT CategoryId FROM dbo.Categories WHERE CategoryName=N''Quần kaki'');';
EXEC sys.sp_executesql N'IF NOT EXISTS (SELECT 1 FROM dbo.Products WHERE ProductName=N''Quần short kaki'') INSERT dbo.Products(CategoryId,ProductName,Description,BasePrice,ImageUrl) SELECT CategoryId,N''Quần short kaki'',N''Quần short kaki'',259000,N''/images/short-kaki.jpg'' FROM dbo.Categories WHERE CategoryName=N''Quần kaki''; UPDATE dbo.Products SET Description=COALESCE(Description,N''Quần short kaki''), ImageUrl=COALESCE(ImageUrl,N''/images/short-kaki.jpg'') WHERE ProductName=N''Quần short kaki'' AND CategoryId IN (SELECT CategoryId FROM dbo.Categories WHERE CategoryName=N''Quần kaki'');';
EXEC sys.sp_executesql N'IF NOT EXISTS (SELECT 1 FROM dbo.Products WHERE ProductName=N''Đầm suông tối giản'') INSERT dbo.Products(CategoryId,ProductName,Description,BasePrice,ImageUrl) SELECT CategoryId,N''Đầm suông tối giản'',N''Đầm suông'',429000,N''/images/dam-suong.jpg'' FROM dbo.Categories WHERE CategoryName=N''Đầm''; UPDATE dbo.Products SET Description=COALESCE(Description,N''Đầm suông''), ImageUrl=COALESCE(ImageUrl,N''/images/dam-suong.jpg'') WHERE ProductName=N''Đầm suông tối giản'' AND CategoryId IN (SELECT CategoryId FROM dbo.Categories WHERE CategoryName=N''Đầm'');';
EXEC sys.sp_executesql N'IF NOT EXISTS (SELECT 1 FROM dbo.Products WHERE ProductName=N''Đầm hoa mùa hè'') INSERT dbo.Products(CategoryId,ProductName,Description,BasePrice,ImageUrl) SELECT CategoryId,N''Đầm hoa mùa hè'',N''Đầm hoa'',459000,N''/images/dam-hoa.jpg'' FROM dbo.Categories WHERE CategoryName=N''Đầm''; UPDATE dbo.Products SET Description=COALESCE(Description,N''Đầm hoa''), ImageUrl=COALESCE(ImageUrl,N''/images/dam-hoa.jpg'') WHERE ProductName=N''Đầm hoa mùa hè'' AND CategoryId IN (SELECT CategoryId FROM dbo.Categories WHERE CategoryName=N''Đầm'');';
EXEC sys.sp_executesql N'IF NOT EXISTS (SELECT 1 FROM dbo.Products WHERE ProductName=N''Đầm dự tiệc'') INSERT dbo.Products(CategoryId,ProductName,Description,BasePrice,ImageUrl) SELECT CategoryId,N''Đầm dự tiệc'',N''Đầm dự tiệc'',699000,N''/images/dam-du-tiec.jpg'' FROM dbo.Categories WHERE CategoryName=N''Đầm''; UPDATE dbo.Products SET Description=COALESCE(Description,N''Đầm dự tiệc''), ImageUrl=COALESCE(ImageUrl,N''/images/dam-du-tiec.jpg'') WHERE ProductName=N''Đầm dự tiệc'' AND CategoryId IN (SELECT CategoryId FROM dbo.Categories WHERE CategoryName=N''Đầm'');';
EXEC sys.sp_executesql N'IF NOT EXISTS (SELECT 1 FROM dbo.Products WHERE ProductName=N''Hoodie basic'') INSERT dbo.Products(CategoryId,ProductName,Description,BasePrice,ImageUrl) SELECT CategoryId,N''Hoodie basic'',N''Áo hoodie basic'',399000,N''/images/hoodie-basic.jpg'' FROM dbo.Categories WHERE CategoryName=N''Áo hoodie''; UPDATE dbo.Products SET Description=COALESCE(Description,N''Áo hoodie basic''), ImageUrl=COALESCE(ImageUrl,N''/images/hoodie-basic.jpg'') WHERE ProductName=N''Hoodie basic'' AND CategoryId IN (SELECT CategoryId FROM dbo.Categories WHERE CategoryName=N''Áo hoodie'');';
EXEC sys.sp_executesql N'IF NOT EXISTS (SELECT 1 FROM dbo.Products WHERE ProductName=N''Hoodie zip'') INSERT dbo.Products(CategoryId,ProductName,Description,BasePrice,ImageUrl) SELECT CategoryId,N''Hoodie zip'',N''Áo hoodie khóa kéo'',449000,N''/images/hoodie-zip.jpg'' FROM dbo.Categories WHERE CategoryName=N''Áo hoodie''; UPDATE dbo.Products SET Description=COALESCE(Description,N''Áo hoodie khóa kéo''), ImageUrl=COALESCE(ImageUrl,N''/images/hoodie-zip.jpg'') WHERE ProductName=N''Hoodie zip'' AND CategoryId IN (SELECT CategoryId FROM dbo.Categories WHERE CategoryName=N''Áo hoodie'');';
EXEC sys.sp_executesql N'IF NOT EXISTS (SELECT 1 FROM dbo.Products WHERE ProductName=N''Áo nỉ cổ tròn'') INSERT dbo.Products(CategoryId,ProductName,Description,BasePrice,ImageUrl) SELECT CategoryId,N''Áo nỉ cổ tròn'',N''Áo nỉ cổ tròn'',329000,N''/images/ao-ni.jpg'' FROM dbo.Categories WHERE CategoryName=N''Áo hoodie''; UPDATE dbo.Products SET Description=COALESCE(Description,N''Áo nỉ cổ tròn''), ImageUrl=COALESCE(ImageUrl,N''/images/ao-ni.jpg'') WHERE ProductName=N''Áo nỉ cổ tròn'' AND CategoryId IN (SELECT CategoryId FROM dbo.Categories WHERE CategoryName=N''Áo hoodie'');';
EXEC sys.sp_executesql N'IF NOT EXISTS (SELECT 1 FROM dbo.Products WHERE ProductName=N''Nón lưỡi trai'') INSERT dbo.Products(CategoryId,ProductName,Description,BasePrice,ImageUrl) SELECT CategoryId,N''Nón lưỡi trai'',N''Nón lưỡi trai basic'',129000,N''/images/non-luoi-trai.jpg'' FROM dbo.Categories WHERE CategoryName=N''Phụ kiện''; UPDATE dbo.Products SET Description=COALESCE(Description,N''Nón lưỡi trai basic''), ImageUrl=COALESCE(ImageUrl,N''/images/non-luoi-trai.jpg'') WHERE ProductName=N''Nón lưỡi trai'' AND CategoryId IN (SELECT CategoryId FROM dbo.Categories WHERE CategoryName=N''Phụ kiện'');';
EXEC sys.sp_executesql N'IF NOT EXISTS (SELECT 1 FROM dbo.Products WHERE ProductName=N''Thắt lưng da tổng hợp'') INSERT dbo.Products(CategoryId,ProductName,Description,BasePrice,ImageUrl) SELECT CategoryId,N''Thắt lưng da tổng hợp'',N''Thắt lưng thời trang'',189000,N''/images/that-lung.jpg'' FROM dbo.Categories WHERE CategoryName=N''Phụ kiện''; UPDATE dbo.Products SET Description=COALESCE(Description,N''Thắt lưng thời trang''), ImageUrl=COALESCE(ImageUrl,N''/images/that-lung.jpg'') WHERE ProductName=N''Thắt lưng da tổng hợp'' AND CategoryId IN (SELECT CategoryId FROM dbo.Categories WHERE CategoryName=N''Phụ kiện'');';
EXEC sys.sp_executesql N'IF NOT EXISTS (SELECT 1 FROM dbo.Products WHERE ProductName=N''Túi tote canvas'') INSERT dbo.Products(CategoryId,ProductName,Description,BasePrice,ImageUrl) SELECT CategoryId,N''Túi tote canvas'',N''Túi tote canvas'',149000,N''/images/tui-tote.jpg'' FROM dbo.Categories WHERE CategoryName=N''Phụ kiện''; UPDATE dbo.Products SET Description=COALESCE(Description,N''Túi tote canvas''), ImageUrl=COALESCE(ImageUrl,N''/images/tui-tote.jpg'') WHERE ProductName=N''Túi tote canvas'' AND CategoryId IN (SELECT CategoryId FROM dbo.Categories WHERE CategoryName=N''Phụ kiện'');';
EXEC sys.sp_executesql N'INSERT dbo.ProductVariants(ProductId,SKU,Size,Color,StockQuantity,IsActive) SELECT p.ProductId, CONCAT(''SKU-'',p.ProductId,''-'',s.sz,''-'',c.code),s.sz,c.color,0,1 FROM dbo.Products p CROSS JOIN (VALUES(N''S''),(N''M''),(N''L'')) s(sz) CROSS JOIN (VALUES(N''Đen'',''BLK''),(N''Trắng'',''WHT'')) c(color,code) WHERE p.ProductName=N''Áo thun basic trắng'' AND NOT EXISTS(SELECT 1 FROM dbo.ProductVariants v WHERE v.ProductId=p.ProductId AND v.Size=s.sz AND v.Color=c.color) AND NOT EXISTS(SELECT 1 FROM dbo.ProductVariants v WHERE v.SKU=CONCAT(''SKU-'',p.ProductId,''-'',s.sz,''-'',c.code));';
EXEC sys.sp_executesql N'INSERT dbo.ProductVariants(ProductId,SKU,Size,Color,StockQuantity,IsActive) SELECT p.ProductId, CONCAT(''SKU-'',p.ProductId,''-'',s.sz,''-'',c.code),s.sz,c.color,0,1 FROM dbo.Products p CROSS JOIN (VALUES(N''S''),(N''M''),(N''L'')) s(sz) CROSS JOIN (VALUES(N''Đen'',''BLK''),(N''Trắng'',''WHT'')) c(color,code) WHERE p.ProductName=N''Áo thun basic đen'' AND NOT EXISTS(SELECT 1 FROM dbo.ProductVariants v WHERE v.ProductId=p.ProductId AND v.Size=s.sz AND v.Color=c.color) AND NOT EXISTS(SELECT 1 FROM dbo.ProductVariants v WHERE v.SKU=CONCAT(''SKU-'',p.ProductId,''-'',s.sz,''-'',c.code));';
EXEC sys.sp_executesql N'INSERT dbo.ProductVariants(ProductId,SKU,Size,Color,StockQuantity,IsActive) SELECT p.ProductId, CONCAT(''SKU-'',p.ProductId,''-'',s.sz,''-'',c.code),s.sz,c.color,0,1 FROM dbo.Products p CROSS JOIN (VALUES(N''S''),(N''M''),(N''L'')) s(sz) CROSS JOIN (VALUES(N''Đen'',''BLK''),(N''Trắng'',''WHT'')) c(color,code) WHERE p.ProductName=N''Áo thun oversize xanh'' AND NOT EXISTS(SELECT 1 FROM dbo.ProductVariants v WHERE v.ProductId=p.ProductId AND v.Size=s.sz AND v.Color=c.color) AND NOT EXISTS(SELECT 1 FROM dbo.ProductVariants v WHERE v.SKU=CONCAT(''SKU-'',p.ProductId,''-'',s.sz,''-'',c.code));';
EXEC sys.sp_executesql N'INSERT dbo.ProductVariants(ProductId,SKU,Size,Color,StockQuantity,IsActive) SELECT p.ProductId, CONCAT(''SKU-'',p.ProductId,''-'',s.sz,''-'',c.code),s.sz,c.color,0,1 FROM dbo.Products p CROSS JOIN (VALUES(N''S''),(N''M''),(N''L'')) s(sz) CROSS JOIN (VALUES(N''Đen'',''BLK''),(N''Trắng'',''WHT'')) c(color,code) WHERE p.ProductName=N''Áo sơ mi Oxford'' AND NOT EXISTS(SELECT 1 FROM dbo.ProductVariants v WHERE v.ProductId=p.ProductId AND v.Size=s.sz AND v.Color=c.color) AND NOT EXISTS(SELECT 1 FROM dbo.ProductVariants v WHERE v.SKU=CONCAT(''SKU-'',p.ProductId,''-'',s.sz,''-'',c.code));';
EXEC sys.sp_executesql N'INSERT dbo.ProductVariants(ProductId,SKU,Size,Color,StockQuantity,IsActive) SELECT p.ProductId, CONCAT(''SKU-'',p.ProductId,''-'',s.sz,''-'',c.code),s.sz,c.color,0,1 FROM dbo.Products p CROSS JOIN (VALUES(N''S''),(N''M''),(N''L'')) s(sz) CROSS JOIN (VALUES(N''Đen'',''BLK''),(N''Trắng'',''WHT'')) c(color,code) WHERE p.ProductName=N''Áo sơ mi linen'' AND NOT EXISTS(SELECT 1 FROM dbo.ProductVariants v WHERE v.ProductId=p.ProductId AND v.Size=s.sz AND v.Color=c.color) AND NOT EXISTS(SELECT 1 FROM dbo.ProductVariants v WHERE v.SKU=CONCAT(''SKU-'',p.ProductId,''-'',s.sz,''-'',c.code));';
EXEC sys.sp_executesql N'INSERT dbo.ProductVariants(ProductId,SKU,Size,Color,StockQuantity,IsActive) SELECT p.ProductId, CONCAT(''SKU-'',p.ProductId,''-'',s.sz,''-'',c.code),s.sz,c.color,0,1 FROM dbo.Products p CROSS JOIN (VALUES(N''S''),(N''M''),(N''L'')) s(sz) CROSS JOIN (VALUES(N''Đen'',''BLK''),(N''Trắng'',''WHT'')) c(color,code) WHERE p.ProductName=N''Áo sơ mi caro'' AND NOT EXISTS(SELECT 1 FROM dbo.ProductVariants v WHERE v.ProductId=p.ProductId AND v.Size=s.sz AND v.Color=c.color) AND NOT EXISTS(SELECT 1 FROM dbo.ProductVariants v WHERE v.SKU=CONCAT(''SKU-'',p.ProductId,''-'',s.sz,''-'',c.code));';
EXEC sys.sp_executesql N'INSERT dbo.ProductVariants(ProductId,SKU,Size,Color,StockQuantity,IsActive) SELECT p.ProductId, CONCAT(''SKU-'',p.ProductId,''-'',s.sz,''-'',c.code),s.sz,c.color,0,1 FROM dbo.Products p CROSS JOIN (VALUES(N''S''),(N''M''),(N''L'')) s(sz) CROSS JOIN (VALUES(N''Đen'',''BLK''),(N''Trắng'',''WHT'')) c(color,code) WHERE p.ProductName=N''Quần jean slim fit'' AND NOT EXISTS(SELECT 1 FROM dbo.ProductVariants v WHERE v.ProductId=p.ProductId AND v.Size=s.sz AND v.Color=c.color) AND NOT EXISTS(SELECT 1 FROM dbo.ProductVariants v WHERE v.SKU=CONCAT(''SKU-'',p.ProductId,''-'',s.sz,''-'',c.code));';
EXEC sys.sp_executesql N'INSERT dbo.ProductVariants(ProductId,SKU,Size,Color,StockQuantity,IsActive) SELECT p.ProductId, CONCAT(''SKU-'',p.ProductId,''-'',s.sz,''-'',c.code),s.sz,c.color,0,1 FROM dbo.Products p CROSS JOIN (VALUES(N''S''),(N''M''),(N''L'')) s(sz) CROSS JOIN (VALUES(N''Đen'',''BLK''),(N''Trắng'',''WHT'')) c(color,code) WHERE p.ProductName=N''Quần jean straight'' AND NOT EXISTS(SELECT 1 FROM dbo.ProductVariants v WHERE v.ProductId=p.ProductId AND v.Size=s.sz AND v.Color=c.color) AND NOT EXISTS(SELECT 1 FROM dbo.ProductVariants v WHERE v.SKU=CONCAT(''SKU-'',p.ProductId,''-'',s.sz,''-'',c.code));';
EXEC sys.sp_executesql N'INSERT dbo.ProductVariants(ProductId,SKU,Size,Color,StockQuantity,IsActive) SELECT p.ProductId, CONCAT(''SKU-'',p.ProductId,''-'',s.sz,''-'',c.code),s.sz,c.color,0,1 FROM dbo.Products p CROSS JOIN (VALUES(N''S''),(N''M''),(N''L'')) s(sz) CROSS JOIN (VALUES(N''Đen'',''BLK''),(N''Trắng'',''WHT'')) c(color,code) WHERE p.ProductName=N''Quần jean wide leg'' AND NOT EXISTS(SELECT 1 FROM dbo.ProductVariants v WHERE v.ProductId=p.ProductId AND v.Size=s.sz AND v.Color=c.color) AND NOT EXISTS(SELECT 1 FROM dbo.ProductVariants v WHERE v.SKU=CONCAT(''SKU-'',p.ProductId,''-'',s.sz,''-'',c.code));';
EXEC sys.sp_executesql N'INSERT dbo.ProductVariants(ProductId,SKU,Size,Color,StockQuantity,IsActive) SELECT p.ProductId, CONCAT(''SKU-'',p.ProductId,''-'',s.sz,''-'',c.code),s.sz,c.color,0,1 FROM dbo.Products p CROSS JOIN (VALUES(N''S''),(N''M''),(N''L'')) s(sz) CROSS JOIN (VALUES(N''Đen'',''BLK''),(N''Trắng'',''WHT'')) c(color,code) WHERE p.ProductName=N''Áo khoác denim'' AND NOT EXISTS(SELECT 1 FROM dbo.ProductVariants v WHERE v.ProductId=p.ProductId AND v.Size=s.sz AND v.Color=c.color) AND NOT EXISTS(SELECT 1 FROM dbo.ProductVariants v WHERE v.SKU=CONCAT(''SKU-'',p.ProductId,''-'',s.sz,''-'',c.code));';
EXEC sys.sp_executesql N'INSERT dbo.ProductVariants(ProductId,SKU,Size,Color,StockQuantity,IsActive) SELECT p.ProductId, CONCAT(''SKU-'',p.ProductId,''-'',s.sz,''-'',c.code),s.sz,c.color,0,1 FROM dbo.Products p CROSS JOIN (VALUES(N''S''),(N''M''),(N''L'')) s(sz) CROSS JOIN (VALUES(N''Đen'',''BLK''),(N''Trắng'',''WHT'')) c(color,code) WHERE p.ProductName=N''Áo khoác gió'' AND NOT EXISTS(SELECT 1 FROM dbo.ProductVariants v WHERE v.ProductId=p.ProductId AND v.Size=s.sz AND v.Color=c.color) AND NOT EXISTS(SELECT 1 FROM dbo.ProductVariants v WHERE v.SKU=CONCAT(''SKU-'',p.ProductId,''-'',s.sz,''-'',c.code));';
EXEC sys.sp_executesql N'INSERT dbo.ProductVariants(ProductId,SKU,Size,Color,StockQuantity,IsActive) SELECT p.ProductId, CONCAT(''SKU-'',p.ProductId,''-'',s.sz,''-'',c.code),s.sz,c.color,0,1 FROM dbo.Products p CROSS JOIN (VALUES(N''S''),(N''M''),(N''L'')) s(sz) CROSS JOIN (VALUES(N''Đen'',''BLK''),(N''Trắng'',''WHT'')) c(color,code) WHERE p.ProductName=N''Áo khoác bomber'' AND NOT EXISTS(SELECT 1 FROM dbo.ProductVariants v WHERE v.ProductId=p.ProductId AND v.Size=s.sz AND v.Color=c.color) AND NOT EXISTS(SELECT 1 FROM dbo.ProductVariants v WHERE v.SKU=CONCAT(''SKU-'',p.ProductId,''-'',s.sz,''-'',c.code));';
EXEC sys.sp_executesql N'INSERT dbo.ProductVariants(ProductId,SKU,Size,Color,StockQuantity,IsActive) SELECT p.ProductId, CONCAT(''SKU-'',p.ProductId,''-'',s.sz,''-'',c.code),s.sz,c.color,0,1 FROM dbo.Products p CROSS JOIN (VALUES(N''S''),(N''M''),(N''L'')) s(sz) CROSS JOIN (VALUES(N''Đen'',''BLK''),(N''Trắng'',''WHT'')) c(color,code) WHERE p.ProductName=N''Quần kaki slim'' AND NOT EXISTS(SELECT 1 FROM dbo.ProductVariants v WHERE v.ProductId=p.ProductId AND v.Size=s.sz AND v.Color=c.color) AND NOT EXISTS(SELECT 1 FROM dbo.ProductVariants v WHERE v.SKU=CONCAT(''SKU-'',p.ProductId,''-'',s.sz,''-'',c.code));';
EXEC sys.sp_executesql N'INSERT dbo.ProductVariants(ProductId,SKU,Size,Color,StockQuantity,IsActive) SELECT p.ProductId, CONCAT(''SKU-'',p.ProductId,''-'',s.sz,''-'',c.code),s.sz,c.color,0,1 FROM dbo.Products p CROSS JOIN (VALUES(N''S''),(N''M''),(N''L'')) s(sz) CROSS JOIN (VALUES(N''Đen'',''BLK''),(N''Trắng'',''WHT'')) c(color,code) WHERE p.ProductName=N''Quần kaki straight'' AND NOT EXISTS(SELECT 1 FROM dbo.ProductVariants v WHERE v.ProductId=p.ProductId AND v.Size=s.sz AND v.Color=c.color) AND NOT EXISTS(SELECT 1 FROM dbo.ProductVariants v WHERE v.SKU=CONCAT(''SKU-'',p.ProductId,''-'',s.sz,''-'',c.code));';
EXEC sys.sp_executesql N'INSERT dbo.ProductVariants(ProductId,SKU,Size,Color,StockQuantity,IsActive) SELECT p.ProductId, CONCAT(''SKU-'',p.ProductId,''-'',s.sz,''-'',c.code),s.sz,c.color,0,1 FROM dbo.Products p CROSS JOIN (VALUES(N''S''),(N''M''),(N''L'')) s(sz) CROSS JOIN (VALUES(N''Đen'',''BLK''),(N''Trắng'',''WHT'')) c(color,code) WHERE p.ProductName=N''Quần short kaki'' AND NOT EXISTS(SELECT 1 FROM dbo.ProductVariants v WHERE v.ProductId=p.ProductId AND v.Size=s.sz AND v.Color=c.color) AND NOT EXISTS(SELECT 1 FROM dbo.ProductVariants v WHERE v.SKU=CONCAT(''SKU-'',p.ProductId,''-'',s.sz,''-'',c.code));';
EXEC sys.sp_executesql N'INSERT dbo.ProductVariants(ProductId,SKU,Size,Color,StockQuantity,IsActive) SELECT p.ProductId, CONCAT(''SKU-'',p.ProductId,''-'',s.sz,''-'',c.code),s.sz,c.color,0,1 FROM dbo.Products p CROSS JOIN (VALUES(N''S''),(N''M''),(N''L'')) s(sz) CROSS JOIN (VALUES(N''Đen'',''BLK''),(N''Trắng'',''WHT'')) c(color,code) WHERE p.ProductName=N''Đầm suông tối giản'' AND NOT EXISTS(SELECT 1 FROM dbo.ProductVariants v WHERE v.ProductId=p.ProductId AND v.Size=s.sz AND v.Color=c.color) AND NOT EXISTS(SELECT 1 FROM dbo.ProductVariants v WHERE v.SKU=CONCAT(''SKU-'',p.ProductId,''-'',s.sz,''-'',c.code));';
EXEC sys.sp_executesql N'INSERT dbo.ProductVariants(ProductId,SKU,Size,Color,StockQuantity,IsActive) SELECT p.ProductId, CONCAT(''SKU-'',p.ProductId,''-'',s.sz,''-'',c.code),s.sz,c.color,0,1 FROM dbo.Products p CROSS JOIN (VALUES(N''S''),(N''M''),(N''L'')) s(sz) CROSS JOIN (VALUES(N''Đen'',''BLK''),(N''Trắng'',''WHT'')) c(color,code) WHERE p.ProductName=N''Đầm hoa mùa hè'' AND NOT EXISTS(SELECT 1 FROM dbo.ProductVariants v WHERE v.ProductId=p.ProductId AND v.Size=s.sz AND v.Color=c.color) AND NOT EXISTS(SELECT 1 FROM dbo.ProductVariants v WHERE v.SKU=CONCAT(''SKU-'',p.ProductId,''-'',s.sz,''-'',c.code));';
EXEC sys.sp_executesql N'INSERT dbo.ProductVariants(ProductId,SKU,Size,Color,StockQuantity,IsActive) SELECT p.ProductId, CONCAT(''SKU-'',p.ProductId,''-'',s.sz,''-'',c.code),s.sz,c.color,0,1 FROM dbo.Products p CROSS JOIN (VALUES(N''S''),(N''M''),(N''L'')) s(sz) CROSS JOIN (VALUES(N''Đen'',''BLK''),(N''Trắng'',''WHT'')) c(color,code) WHERE p.ProductName=N''Đầm dự tiệc'' AND NOT EXISTS(SELECT 1 FROM dbo.ProductVariants v WHERE v.ProductId=p.ProductId AND v.Size=s.sz AND v.Color=c.color) AND NOT EXISTS(SELECT 1 FROM dbo.ProductVariants v WHERE v.SKU=CONCAT(''SKU-'',p.ProductId,''-'',s.sz,''-'',c.code));';
EXEC sys.sp_executesql N'INSERT dbo.ProductVariants(ProductId,SKU,Size,Color,StockQuantity,IsActive) SELECT p.ProductId, CONCAT(''SKU-'',p.ProductId,''-'',s.sz,''-'',c.code),s.sz,c.color,0,1 FROM dbo.Products p CROSS JOIN (VALUES(N''S''),(N''M''),(N''L'')) s(sz) CROSS JOIN (VALUES(N''Đen'',''BLK''),(N''Trắng'',''WHT'')) c(color,code) WHERE p.ProductName=N''Hoodie basic'' AND NOT EXISTS(SELECT 1 FROM dbo.ProductVariants v WHERE v.ProductId=p.ProductId AND v.Size=s.sz AND v.Color=c.color) AND NOT EXISTS(SELECT 1 FROM dbo.ProductVariants v WHERE v.SKU=CONCAT(''SKU-'',p.ProductId,''-'',s.sz,''-'',c.code));';
EXEC sys.sp_executesql N'INSERT dbo.ProductVariants(ProductId,SKU,Size,Color,StockQuantity,IsActive) SELECT p.ProductId, CONCAT(''SKU-'',p.ProductId,''-'',s.sz,''-'',c.code),s.sz,c.color,0,1 FROM dbo.Products p CROSS JOIN (VALUES(N''S''),(N''M''),(N''L'')) s(sz) CROSS JOIN (VALUES(N''Đen'',''BLK''),(N''Trắng'',''WHT'')) c(color,code) WHERE p.ProductName=N''Hoodie zip'' AND NOT EXISTS(SELECT 1 FROM dbo.ProductVariants v WHERE v.ProductId=p.ProductId AND v.Size=s.sz AND v.Color=c.color) AND NOT EXISTS(SELECT 1 FROM dbo.ProductVariants v WHERE v.SKU=CONCAT(''SKU-'',p.ProductId,''-'',s.sz,''-'',c.code));';
EXEC sys.sp_executesql N'INSERT dbo.ProductVariants(ProductId,SKU,Size,Color,StockQuantity,IsActive) SELECT p.ProductId, CONCAT(''SKU-'',p.ProductId,''-'',s.sz,''-'',c.code),s.sz,c.color,0,1 FROM dbo.Products p CROSS JOIN (VALUES(N''S''),(N''M''),(N''L'')) s(sz) CROSS JOIN (VALUES(N''Đen'',''BLK''),(N''Trắng'',''WHT'')) c(color,code) WHERE p.ProductName=N''Áo nỉ cổ tròn'' AND NOT EXISTS(SELECT 1 FROM dbo.ProductVariants v WHERE v.ProductId=p.ProductId AND v.Size=s.sz AND v.Color=c.color) AND NOT EXISTS(SELECT 1 FROM dbo.ProductVariants v WHERE v.SKU=CONCAT(''SKU-'',p.ProductId,''-'',s.sz,''-'',c.code));';
EXEC sys.sp_executesql N'INSERT dbo.ProductVariants(ProductId,SKU,Size,Color,StockQuantity,IsActive) SELECT p.ProductId, CONCAT(''SKU-'',p.ProductId,''-'',s.sz,''-'',c.code),s.sz,c.color,0,1 FROM dbo.Products p CROSS JOIN (VALUES(N''S''),(N''M''),(N''L'')) s(sz) CROSS JOIN (VALUES(N''Đen'',''BLK''),(N''Trắng'',''WHT'')) c(color,code) WHERE p.ProductName=N''Nón lưỡi trai'' AND NOT EXISTS(SELECT 1 FROM dbo.ProductVariants v WHERE v.ProductId=p.ProductId AND v.Size=s.sz AND v.Color=c.color) AND NOT EXISTS(SELECT 1 FROM dbo.ProductVariants v WHERE v.SKU=CONCAT(''SKU-'',p.ProductId,''-'',s.sz,''-'',c.code));';
EXEC sys.sp_executesql N'INSERT dbo.ProductVariants(ProductId,SKU,Size,Color,StockQuantity,IsActive) SELECT p.ProductId, CONCAT(''SKU-'',p.ProductId,''-'',s.sz,''-'',c.code),s.sz,c.color,0,1 FROM dbo.Products p CROSS JOIN (VALUES(N''S''),(N''M''),(N''L'')) s(sz) CROSS JOIN (VALUES(N''Đen'',''BLK''),(N''Trắng'',''WHT'')) c(color,code) WHERE p.ProductName=N''Thắt lưng da tổng hợp'' AND NOT EXISTS(SELECT 1 FROM dbo.ProductVariants v WHERE v.ProductId=p.ProductId AND v.Size=s.sz AND v.Color=c.color) AND NOT EXISTS(SELECT 1 FROM dbo.ProductVariants v WHERE v.SKU=CONCAT(''SKU-'',p.ProductId,''-'',s.sz,''-'',c.code));';
EXEC sys.sp_executesql N'INSERT dbo.ProductVariants(ProductId,SKU,Size,Color,StockQuantity,IsActive) SELECT p.ProductId, CONCAT(''SKU-'',p.ProductId,''-'',s.sz,''-'',c.code),s.sz,c.color,0,1 FROM dbo.Products p CROSS JOIN (VALUES(N''S''),(N''M''),(N''L'')) s(sz) CROSS JOIN (VALUES(N''Đen'',''BLK''),(N''Trắng'',''WHT'')) c(color,code) WHERE p.ProductName=N''Túi tote canvas'' AND NOT EXISTS(SELECT 1 FROM dbo.ProductVariants v WHERE v.ProductId=p.ProductId AND v.Size=s.sz AND v.Color=c.color) AND NOT EXISTS(SELECT 1 FROM dbo.ProductVariants v WHERE v.SKU=CONCAT(''SKU-'',p.ProductId,''-'',s.sz,''-'',c.code));';
EXEC sys.sp_executesql N'IF NOT EXISTS(SELECT 1 FROM dbo.Vouchers WHERE Code=''WELCOME10'') INSERT dbo.Vouchers(Code,Description,DiscountType,DiscountValue,MinOrderAmount,MaxDiscountAmount,Quantity,StartDate,EndDate,IsActive) VALUES (''WELCOME10'', N''Giảm 10% tối đa 50.000đ cho đơn từ 200.000đ'', ''PERCENT'', 10, 200000, 50000, 100, DATEADD(DAY, -1, SYSDATETIME()), DATEADD(DAY, 30, SYSDATETIME()), 1);';
EXEC sys.sp_executesql N'IF NOT EXISTS(SELECT 1 FROM dbo.Vouchers WHERE Code=''GIAM30K'') INSERT dbo.Vouchers(Code,Description,DiscountType,DiscountValue,MinOrderAmount,MaxDiscountAmount,Quantity,StartDate,EndDate,IsActive) VALUES (''GIAM30K'', N''Giảm trực tiếp 30.000đ cho đơn từ 300.000đ'', ''FIXED'', 30000, 300000, NULL, 50, DATEADD(DAY, -1, SYSDATETIME()), DATEADD(DAY, 30, SYSDATETIME()), 1);';
EXEC sys.sp_executesql N'IF NOT EXISTS(SELECT 1 FROM dbo.BannedWords WHERE NormalizedWord=N''do ngu'') INSERT dbo.BannedWords(Word,NormalizedWord,[Action],Severity,IsActive) VALUES(N''đồ ngu'',N''do ngu'',''MASK'',''MEDIUM'',1);';
EXEC sys.sp_executesql N'IF NOT EXISTS(SELECT 1 FROM dbo.BannedWords WHERE NormalizedWord=N''ngu ngoc'') INSERT dbo.BannedWords(Word,NormalizedWord,[Action],Severity,IsActive) VALUES(N''ngu ngốc'',N''ngu ngoc'',''MASK'',''MEDIUM'',1);';
EXEC sys.sp_executesql N'IF NOT EXISTS(SELECT 1 FROM dbo.BannedWords WHERE NormalizedWord=N''ngu si'') INSERT dbo.BannedWords(Word,NormalizedWord,[Action],Severity,IsActive) VALUES(N''ngu si'',N''ngu si'',''MASK'',''MEDIUM'',1);';
EXEC sys.sp_executesql N'IF NOT EXISTS(SELECT 1 FROM dbo.BannedWords WHERE NormalizedWord=N''ngu xuan'') INSERT dbo.BannedWords(Word,NormalizedWord,[Action],Severity,IsActive) VALUES(N''ngu xuẩn'',N''ngu xuan'',''BLOCK'',''HIGH'',1);';
EXEC sys.sp_executesql N'IF NOT EXISTS(SELECT 1 FROM dbo.BannedWords WHERE NormalizedWord=N''do ngoc'') INSERT dbo.BannedWords(Word,NormalizedWord,[Action],Severity,IsActive) VALUES(N''đồ ngốc'',N''do ngoc'',''MASK'',''MEDIUM'',1);';
EXEC sys.sp_executesql N'IF NOT EXISTS(SELECT 1 FROM dbo.BannedWords WHERE NormalizedWord=N''dan don'') INSERT dbo.BannedWords(Word,NormalizedWord,[Action],Severity,IsActive) VALUES(N''đần độn'',N''dan don'',''MASK'',''MEDIUM'',1);';
EXEC sys.sp_executesql N'IF NOT EXISTS(SELECT 1 FROM dbo.BannedWords WHERE NormalizedWord=N''oc cho'') INSERT dbo.BannedWords(Word,NormalizedWord,[Action],Severity,IsActive) VALUES(N''óc chó'',N''oc cho'',''BLOCK'',''HIGH'',1);';
EXEC sys.sp_executesql N'IF NOT EXISTS(SELECT 1 FROM dbo.BannedWords WHERE NormalizedWord=N''oc lon'') INSERT dbo.BannedWords(Word,NormalizedWord,[Action],Severity,IsActive) VALUES(N''óc lợn'',N''oc lon'',''BLOCK'',''HIGH'',1);';
EXEC sys.sp_executesql N'IF NOT EXISTS(SELECT 1 FROM dbo.BannedWords WHERE NormalizedWord=N''oc heo'') INSERT dbo.BannedWords(Word,NormalizedWord,[Action],Severity,IsActive) VALUES(N''óc heo'',N''oc heo'',''BLOCK'',''HIGH'',1);';
EXEC sys.sp_executesql N'IF NOT EXISTS(SELECT 1 FROM dbo.BannedWords WHERE NormalizedWord=N''do khon'') INSERT dbo.BannedWords(Word,NormalizedWord,[Action],Severity,IsActive) VALUES(N''đồ khốn'',N''do khon'',''BLOCK'',''HIGH'',1);';
EXEC sys.sp_executesql N'IF NOT EXISTS(SELECT 1 FROM dbo.BannedWords WHERE NormalizedWord=N''khon nan'') INSERT dbo.BannedWords(Word,NormalizedWord,[Action],Severity,IsActive) VALUES(N''khốn nạn'',N''khon nan'',''BLOCK'',''HIGH'',1);';
EXEC sys.sp_executesql N'IF NOT EXISTS(SELECT 1 FROM dbo.BannedWords WHERE NormalizedWord=N''khon kiep'') INSERT dbo.BannedWords(Word,NormalizedWord,[Action],Severity,IsActive) VALUES(N''khốn kiếp'',N''khon kiep'',''BLOCK'',''HIGH'',1);';
EXEC sys.sp_executesql N'IF NOT EXISTS(SELECT 1 FROM dbo.BannedWords WHERE NormalizedWord=N''do toi'') INSERT dbo.BannedWords(Word,NormalizedWord,[Action],Severity,IsActive) VALUES(N''đồ tồi'',N''do toi'',''MASK'',''MEDIUM'',1);';
EXEC sys.sp_executesql N'IF NOT EXISTS(SELECT 1 FROM dbo.BannedWords WHERE NormalizedWord=N''do hen'') INSERT dbo.BannedWords(Word,NormalizedWord,[Action],Severity,IsActive) VALUES(N''đồ hèn'',N''do hen'',''MASK'',''MEDIUM'',1);';
EXEC sys.sp_executesql N'IF NOT EXISTS(SELECT 1 FROM dbo.BannedWords WHERE NormalizedWord=N''do cho'') INSERT dbo.BannedWords(Word,NormalizedWord,[Action],Severity,IsActive) VALUES(N''đồ chó'',N''do cho'',''BLOCK'',''HIGH'',1);';
EXEC sys.sp_executesql N'IF NOT EXISTS(SELECT 1 FROM dbo.BannedWords WHERE NormalizedWord=N''cho chet'') INSERT dbo.BannedWords(Word,NormalizedWord,[Action],Severity,IsActive) VALUES(N''chó chết'',N''cho chet'',''BLOCK'',''HIGH'',1);';
EXEC sys.sp_executesql N'IF NOT EXISTS(SELECT 1 FROM dbo.BannedWords WHERE NormalizedWord=N''cho de'') INSERT dbo.BannedWords(Word,NormalizedWord,[Action],Severity,IsActive) VALUES(N''chó đẻ'',N''cho de'',''BLOCK'',''HIGH'',1);';
EXEC sys.sp_executesql N'IF NOT EXISTS(SELECT 1 FROM dbo.BannedWords WHERE NormalizedWord=N''con cho'') INSERT dbo.BannedWords(Word,NormalizedWord,[Action],Severity,IsActive) VALUES(N''con chó'',N''con cho'',''BLOCK'',''HIGH'',1);';
EXEC sys.sp_executesql N'IF NOT EXISTS(SELECT 1 FROM dbo.BannedWords WHERE NormalizedWord=N''thang cho'') INSERT dbo.BannedWords(Word,NormalizedWord,[Action],Severity,IsActive) VALUES(N''thằng chó'',N''thang cho'',''BLOCK'',''HIGH'',1);';
EXEC sys.sp_executesql N'IF NOT EXISTS(SELECT 1 FROM dbo.BannedWords WHERE NormalizedWord=N''con lon'') INSERT dbo.BannedWords(Word,NormalizedWord,[Action],Severity,IsActive) VALUES(N''con lợn'',N''con lon'',''MASK'',''MEDIUM'',1);';
EXEC sys.sp_executesql N'IF NOT EXISTS(SELECT 1 FROM dbo.BannedWords WHERE NormalizedWord=N''do lon'') INSERT dbo.BannedWords(Word,NormalizedWord,[Action],Severity,IsActive) VALUES(N''đồ lợn'',N''do lon'',''MASK'',''MEDIUM'',1);';
EXEC sys.sp_executesql N'IF NOT EXISTS(SELECT 1 FROM dbo.BannedWords WHERE NormalizedWord=N''do heo'') INSERT dbo.BannedWords(Word,NormalizedWord,[Action],Severity,IsActive) VALUES(N''đồ heo'',N''do heo'',''MASK'',''MEDIUM'',1);';
EXEC sys.sp_executesql N'IF NOT EXISTS(SELECT 1 FROM dbo.BannedWords WHERE NormalizedWord=N''do suc vat'') INSERT dbo.BannedWords(Word,NormalizedWord,[Action],Severity,IsActive) VALUES(N''đồ súc vật'',N''do suc vat'',''BLOCK'',''HIGH'',1);';
EXEC sys.sp_executesql N'IF NOT EXISTS(SELECT 1 FROM dbo.BannedWords WHERE NormalizedWord=N''suc sinh'') INSERT dbo.BannedWords(Word,NormalizedWord,[Action],Severity,IsActive) VALUES(N''súc sinh'',N''suc sinh'',''BLOCK'',''HIGH'',1);';
EXEC sys.sp_executesql N'IF NOT EXISTS(SELECT 1 FROM dbo.BannedWords WHERE NormalizedWord=N''cut di'') INSERT dbo.BannedWords(Word,NormalizedWord,[Action],Severity,IsActive) VALUES(N''cút đi'',N''cut di'',''MASK'',''MEDIUM'',1);';
EXEC sys.sp_executesql N'IF NOT EXISTS(SELECT 1 FROM dbo.BannedWords WHERE NormalizedWord=N''cut'') INSERT dbo.BannedWords(Word,NormalizedWord,[Action],Severity,IsActive) VALUES(N''cứt'',N''cut'',''MASK'',''MEDIUM'',1);';
EXEC sys.sp_executesql N'IF NOT EXISTS(SELECT 1 FROM dbo.BannedWords WHERE NormalizedWord=N''me may'') INSERT dbo.BannedWords(Word,NormalizedWord,[Action],Severity,IsActive) VALUES(N''mẹ mày'',N''me may'',''BLOCK'',''HIGH'',1);';
EXEC sys.sp_executesql N'IF NOT EXISTS(SELECT 1 FROM dbo.BannedWords WHERE NormalizedWord=N''dit me'') INSERT dbo.BannedWords(Word,NormalizedWord,[Action],Severity,IsActive) VALUES(N''địt mẹ'',N''dit me'',''BLOCK'',''HIGH'',1);';
EXEC sys.sp_executesql N'IF NOT EXISTS(SELECT 1 FROM dbo.BannedWords WHERE NormalizedWord=N''dit'') INSERT dbo.BannedWords(Word,NormalizedWord,[Action],Severity,IsActive) VALUES(N''địt'',N''dit'',''BLOCK'',''HIGH'',1);';
EXEC sys.sp_executesql N'IF NOT EXISTS(SELECT 1 FROM dbo.BannedWords WHERE NormalizedWord=N''du me'') INSERT dbo.BannedWords(Word,NormalizedWord,[Action],Severity,IsActive) VALUES(N''đụ mẹ'',N''du me'',''BLOCK'',''HIGH'',1);';
EXEC sys.sp_executesql N'IF NOT EXISTS(SELECT 1 FROM dbo.BannedWords WHERE NormalizedWord=N''du'') INSERT dbo.BannedWords(Word,NormalizedWord,[Action],Severity,IsActive) VALUES(N''đụ'',N''du'',''BLOCK'',''HIGH'',1);';
EXEC sys.sp_executesql N'IF NOT EXISTS(SELECT 1 FROM dbo.BannedWords WHERE NormalizedWord=N''deo'') INSERT dbo.BannedWords(Word,NormalizedWord,[Action],Severity,IsActive) VALUES(N''đéo'',N''deo'',''BLOCK'',''HIGH'',1);';
EXEC sys.sp_executesql N'IF NOT EXISTS(SELECT 1 FROM dbo.BannedWords WHERE NormalizedWord=N''vcl'') INSERT dbo.BannedWords(Word,NormalizedWord,[Action],Severity,IsActive) VALUES(N''vcl'',N''vcl'',''BLOCK'',''HIGH'',1);';
EXEC sys.sp_executesql N'IF NOT EXISTS(SELECT 1 FROM dbo.BannedWords WHERE NormalizedWord=N''vl'') INSERT dbo.BannedWords(Word,NormalizedWord,[Action],Severity,IsActive) VALUES(N''vl'',N''vl'',''MASK'',''MEDIUM'',1);';
EXEC sys.sp_executesql N'IF NOT EXISTS(SELECT 1 FROM dbo.BannedWords WHERE NormalizedWord=N''vai lon'') INSERT dbo.BannedWords(Word,NormalizedWord,[Action],Severity,IsActive) VALUES(N''vãi lồn'',N''vai lon'',''BLOCK'',''HIGH'',1);';
EXEC sys.sp_executesql N'IF NOT EXISTS(SELECT 1 FROM dbo.BannedWords WHERE NormalizedWord=N''vai dai'') INSERT dbo.BannedWords(Word,NormalizedWord,[Action],Severity,IsActive) VALUES(N''vãi đái'',N''vai dai'',''MASK'',''MEDIUM'',1);';
EXEC sys.sp_executesql N'IF NOT EXISTS(SELECT 1 FROM dbo.BannedWords WHERE NormalizedWord=N''vai cut'') INSERT dbo.BannedWords(Word,NormalizedWord,[Action],Severity,IsActive) VALUES(N''vãi cứt'',N''vai cut'',''MASK'',''MEDIUM'',1);';
EXEC sys.sp_executesql N'IF NOT EXISTS(SELECT 1 FROM dbo.BannedWords WHERE NormalizedWord=N''dai'') INSERT dbo.BannedWords(Word,NormalizedWord,[Action],Severity,IsActive) VALUES(N''đái'',N''dai'',''MASK'',''MEDIUM'',1);';
EXEC sys.sp_executesql N'IF NOT EXISTS(SELECT 1 FROM dbo.BannedWords WHERE NormalizedWord=N''lon'') INSERT dbo.BannedWords(Word,NormalizedWord,[Action],Severity,IsActive) VALUES(N''lồn'',N''lon'',''BLOCK'',''HIGH'',1);';
EXEC sys.sp_executesql N'IF NOT EXISTS(SELECT 1 FROM dbo.BannedWords WHERE NormalizedWord=N''lua dao'') INSERT dbo.BannedWords(Word,NormalizedWord,[Action],Severity,IsActive) VALUES(N''lua dao'',N''lua dao'',''BLOCK'',''HIGH'',1);';
EXEC sys.sp_executesql N'IF NOT EXISTS(SELECT 1 FROM dbo.BannedWords WHERE NormalizedWord=N''lua gat'') INSERT dbo.BannedWords(Word,NormalizedWord,[Action],Severity,IsActive) VALUES(N''lừa gạt'',N''lua gat'',''BLOCK'',''HIGH'',1);';
EXEC sys.sp_executesql N'IF NOT EXISTS(SELECT 1 FROM dbo.BannedWords WHERE NormalizedWord=N''hang gia'') INSERT dbo.BannedWords(Word,NormalizedWord,[Action],Severity,IsActive) VALUES(N''hàng giả'',N''hang gia'',''BLOCK'',''HIGH'',1);';
EXEC sys.sp_executesql N'IF NOT EXISTS(SELECT 1 FROM dbo.BannedWords WHERE NormalizedWord=N''hang nhai'') INSERT dbo.BannedWords(Word,NormalizedWord,[Action],Severity,IsActive) VALUES(N''hàng nhái'',N''hang nhai'',''BLOCK'',''HIGH'',1);';
EXEC sys.sp_executesql N'IF NOT EXISTS(SELECT 1 FROM dbo.BannedWords WHERE NormalizedWord=N''hang fake'') INSERT dbo.BannedWords(Word,NormalizedWord,[Action],Severity,IsActive) VALUES(N''hàng fake'',N''hang fake'',''BLOCK'',''HIGH'',1);';
EXEC sys.sp_executesql N'IF NOT EXISTS(SELECT 1 FROM dbo.BannedWords WHERE NormalizedWord=N''hang kem chat luong'') INSERT dbo.BannedWords(Word,NormalizedWord,[Action],Severity,IsActive) VALUES(N''hàng kém chất lượng'',N''hang kem chat luong'',''MASK'',''MEDIUM'',1);';
EXEC sys.sp_executesql N'IF NOT EXISTS(SELECT 1 FROM dbo.BannedWords WHERE NormalizedWord=N''hang nat'') INSERT dbo.BannedWords(Word,NormalizedWord,[Action],Severity,IsActive) VALUES(N''hàng nát'',N''hang nat'',''MASK'',''MEDIUM'',1);';
EXEC sys.sp_executesql N'IF NOT EXISTS(SELECT 1 FROM dbo.BannedWords WHERE NormalizedWord=N''bung hang'') INSERT dbo.BannedWords(Word,NormalizedWord,[Action],Severity,IsActive) VALUES(N''bùng hàng'',N''bung hang'',''BLOCK'',''HIGH'',1);';
EXEC sys.sp_executesql N'IF NOT EXISTS(SELECT 1 FROM dbo.BannedWords WHERE NormalizedWord=N''bom hang'') INSERT dbo.BannedWords(Word,NormalizedWord,[Action],Severity,IsActive) VALUES(N''bom hàng'',N''bom hang'',''BLOCK'',''HIGH'',1);';
EXEC sys.sp_executesql N'IF NOT EXISTS(SELECT 1 FROM dbo.BannedWords WHERE NormalizedWord=N''quyt tien'') INSERT dbo.BannedWords(Word,NormalizedWord,[Action],Severity,IsActive) VALUES(N''quỵt tiền'',N''quyt tien'',''BLOCK'',''HIGH'',1);';
EXEC sys.sp_executesql N'IF NOT EXISTS(SELECT 1 FROM dbo.BannedWords WHERE NormalizedWord=N''an chan'') INSERT dbo.BannedWords(Word,NormalizedWord,[Action],Severity,IsActive) VALUES(N''ăn chặn'',N''an chan'',''BLOCK'',''HIGH'',1);';
EXEC sys.sp_executesql N'IF NOT EXISTS(SELECT 1 FROM dbo.BannedWords WHERE NormalizedWord=N''an cap'') INSERT dbo.BannedWords(Word,NormalizedWord,[Action],Severity,IsActive) VALUES(N''ăn cắp'',N''an cap'',''BLOCK'',''HIGH'',1);';
EXEC sys.sp_executesql N'IF NOT EXISTS(SELECT 1 FROM dbo.BannedWords WHERE NormalizedWord=N''trom cap'') INSERT dbo.BannedWords(Word,NormalizedWord,[Action],Severity,IsActive) VALUES(N''trộm cắp'',N''trom cap'',''BLOCK'',''HIGH'',1);';
EXEC sys.sp_executesql N'IF NOT EXISTS(SELECT 1 FROM dbo.BannedWords WHERE NormalizedWord=N''cuop giat'') INSERT dbo.BannedWords(Word,NormalizedWord,[Action],Severity,IsActive) VALUES(N''cướp giật'',N''cuop giat'',''BLOCK'',''HIGH'',1);';
EXEC sys.sp_executesql N'IF NOT EXISTS(SELECT 1 FROM dbo.BannedWords WHERE NormalizedWord=N''co bac'') INSERT dbo.BannedWords(Word,NormalizedWord,[Action],Severity,IsActive) VALUES(N''cờ bạc'',N''co bac'',''BLOCK'',''HIGH'',1);';
EXEC sys.sp_executesql N'IF NOT EXISTS(SELECT 1 FROM dbo.BannedWords WHERE NormalizedWord=N''ca do'') INSERT dbo.BannedWords(Word,NormalizedWord,[Action],Severity,IsActive) VALUES(N''cá độ'',N''ca do'',''BLOCK'',''HIGH'',1);';
EXEC sys.sp_executesql N'IF NOT EXISTS(SELECT 1 FROM dbo.BannedWords WHERE NormalizedWord=N''vay nang lai'') INSERT dbo.BannedWords(Word,NormalizedWord,[Action],Severity,IsActive) VALUES(N''vay nặng lãi'',N''vay nang lai'',''BLOCK'',''HIGH'',1);';
EXEC sys.sp_executesql N'IF NOT EXISTS(SELECT 1 FROM dbo.BannedWords WHERE NormalizedWord=N''tin dung den'') INSERT dbo.BannedWords(Word,NormalizedWord,[Action],Severity,IsActive) VALUES(N''tín dụng đen'',N''tin dung den'',''BLOCK'',''HIGH'',1);';
EXEC sys.sp_executesql N'IF NOT EXISTS(SELECT 1 FROM dbo.BannedWords WHERE NormalizedWord=N''da cap'') INSERT dbo.BannedWords(Word,NormalizedWord,[Action],Severity,IsActive) VALUES(N''đa cấp'',N''da cap'',''MASK'',''MEDIUM'',1);';
EXEC sys.sp_executesql N'IF NOT EXISTS(SELECT 1 FROM dbo.BannedWords WHERE NormalizedWord=N''spam'') INSERT dbo.BannedWords(Word,NormalizedWord,[Action],Severity,IsActive) VALUES(N''spam'',N''spam'',''MASK'',''MEDIUM'',1);';
EXEC sys.sp_executesql N'IF NOT EXISTS(SELECT 1 FROM dbo.BannedWords WHERE NormalizedWord=N''seeding'') INSERT dbo.BannedWords(Word,NormalizedWord,[Action],Severity,IsActive) VALUES(N''seeding'',N''seeding'',''MASK'',''MEDIUM'',1);';
EXEC sys.sp_executesql N'IF NOT EXISTS(SELECT 1 FROM dbo.BannedWords WHERE NormalizedWord=N''nham nhi'') INSERT dbo.BannedWords(Word,NormalizedWord,[Action],Severity,IsActive) VALUES(N''nhảm nhí'',N''nham nhi'',''MASK'',''MEDIUM'',1);';
EXEC sys.sp_executesql N'IF NOT EXISTS(SELECT 1 FROM dbo.BannedWords WHERE NormalizedWord=N''vo hoc'') INSERT dbo.BannedWords(Word,NormalizedWord,[Action],Severity,IsActive) VALUES(N''vô học'',N''vo hoc'',''MASK'',''MEDIUM'',1);';
EXEC sys.sp_executesql N'IF NOT EXISTS(SELECT 1 FROM dbo.BannedWords WHERE NormalizedWord=N''mat day'') INSERT dbo.BannedWords(Word,NormalizedWord,[Action],Severity,IsActive) VALUES(N''mất dạy'',N''mat day'',''MASK'',''MEDIUM'',1);';
EXEC sys.sp_executesql N'IF NOT EXISTS(SELECT 1 FROM dbo.BannedWords WHERE NormalizedWord=N''fuck'') INSERT dbo.BannedWords(Word,NormalizedWord,[Action],Severity,IsActive) VALUES(N''fuck'',N''fuck'',''BLOCK'',''HIGH'',1);';
EXEC sys.sp_executesql N'IF NOT EXISTS(SELECT 1 FROM dbo.BannedWords WHERE NormalizedWord=N''fucking'') INSERT dbo.BannedWords(Word,NormalizedWord,[Action],Severity,IsActive) VALUES(N''fucking'',N''fucking'',''BLOCK'',''HIGH'',1);';
EXEC sys.sp_executesql N'IF NOT EXISTS(SELECT 1 FROM dbo.BannedWords WHERE NormalizedWord=N''fucked'') INSERT dbo.BannedWords(Word,NormalizedWord,[Action],Severity,IsActive) VALUES(N''fucked'',N''fucked'',''BLOCK'',''HIGH'',1);';
EXEC sys.sp_executesql N'IF NOT EXISTS(SELECT 1 FROM dbo.BannedWords WHERE NormalizedWord=N''motherfucker'') INSERT dbo.BannedWords(Word,NormalizedWord,[Action],Severity,IsActive) VALUES(N''motherfucker'',N''motherfucker'',''BLOCK'',''HIGH'',1);';
EXEC sys.sp_executesql N'IF NOT EXISTS(SELECT 1 FROM dbo.BannedWords WHERE NormalizedWord=N''shit'') INSERT dbo.BannedWords(Word,NormalizedWord,[Action],Severity,IsActive) VALUES(N''shit'',N''shit'',''BLOCK'',''HIGH'',1);';
EXEC sys.sp_executesql N'IF NOT EXISTS(SELECT 1 FROM dbo.BannedWords WHERE NormalizedWord=N''bullshit'') INSERT dbo.BannedWords(Word,NormalizedWord,[Action],Severity,IsActive) VALUES(N''bullshit'',N''bullshit'',''BLOCK'',''HIGH'',1);';
EXEC sys.sp_executesql N'IF NOT EXISTS(SELECT 1 FROM dbo.BannedWords WHERE NormalizedWord=N''bitch'') INSERT dbo.BannedWords(Word,NormalizedWord,[Action],Severity,IsActive) VALUES(N''bitch'',N''bitch'',''BLOCK'',''HIGH'',1);';
EXEC sys.sp_executesql N'IF NOT EXISTS(SELECT 1 FROM dbo.BannedWords WHERE NormalizedWord=N''asshole'') INSERT dbo.BannedWords(Word,NormalizedWord,[Action],Severity,IsActive) VALUES(N''asshole'',N''asshole'',''BLOCK'',''HIGH'',1);';
EXEC sys.sp_executesql N'IF NOT EXISTS(SELECT 1 FROM dbo.BannedWords WHERE NormalizedWord=N''bastard'') INSERT dbo.BannedWords(Word,NormalizedWord,[Action],Severity,IsActive) VALUES(N''bastard'',N''bastard'',''BLOCK'',''HIGH'',1);';
EXEC sys.sp_executesql N'IF NOT EXISTS(SELECT 1 FROM dbo.BannedWords WHERE NormalizedWord=N''dick'') INSERT dbo.BannedWords(Word,NormalizedWord,[Action],Severity,IsActive) VALUES(N''dick'',N''dick'',''BLOCK'',''HIGH'',1);';
EXEC sys.sp_executesql N'IF NOT EXISTS(SELECT 1 FROM dbo.BannedWords WHERE NormalizedWord=N''pussy'') INSERT dbo.BannedWords(Word,NormalizedWord,[Action],Severity,IsActive) VALUES(N''pussy'',N''pussy'',''BLOCK'',''HIGH'',1);';
EXEC sys.sp_executesql N'IF NOT EXISTS(SELECT 1 FROM dbo.BannedWords WHERE NormalizedWord=N''cock'') INSERT dbo.BannedWords(Word,NormalizedWord,[Action],Severity,IsActive) VALUES(N''cock'',N''cock'',''BLOCK'',''HIGH'',1);';
EXEC sys.sp_executesql N'IF NOT EXISTS(SELECT 1 FROM dbo.BannedWords WHERE NormalizedWord=N''whore'') INSERT dbo.BannedWords(Word,NormalizedWord,[Action],Severity,IsActive) VALUES(N''whore'',N''whore'',''BLOCK'',''HIGH'',1);';
EXEC sys.sp_executesql N'IF NOT EXISTS(SELECT 1 FROM dbo.BannedWords WHERE NormalizedWord=N''slut'') INSERT dbo.BannedWords(Word,NormalizedWord,[Action],Severity,IsActive) VALUES(N''slut'',N''slut'',''BLOCK'',''HIGH'',1);';
EXEC sys.sp_executesql N'IF NOT EXISTS(SELECT 1 FROM dbo.BannedWords WHERE NormalizedWord=N''idiot'') INSERT dbo.BannedWords(Word,NormalizedWord,[Action],Severity,IsActive) VALUES(N''idiot'',N''idiot'',''MASK'',''MEDIUM'',1);';
EXEC sys.sp_executesql N'IF NOT EXISTS(SELECT 1 FROM dbo.BannedWords WHERE NormalizedWord=N''stupid'') INSERT dbo.BannedWords(Word,NormalizedWord,[Action],Severity,IsActive) VALUES(N''stupid'',N''stupid'',''MASK'',''MEDIUM'',1);';
EXEC sys.sp_executesql N'IF NOT EXISTS(SELECT 1 FROM dbo.BannedWords WHERE NormalizedWord=N''moron'') INSERT dbo.BannedWords(Word,NormalizedWord,[Action],Severity,IsActive) VALUES(N''moron'',N''moron'',''MASK'',''MEDIUM'',1);';
EXEC sys.sp_executesql N'IF NOT EXISTS(SELECT 1 FROM dbo.BannedWords WHERE NormalizedWord=N''dumb'') INSERT dbo.BannedWords(Word,NormalizedWord,[Action],Severity,IsActive) VALUES(N''dumb'',N''dumb'',''MASK'',''MEDIUM'',1);';
EXEC sys.sp_executesql N'IF NOT EXISTS(SELECT 1 FROM dbo.BannedWords WHERE NormalizedWord=N''loser'') INSERT dbo.BannedWords(Word,NormalizedWord,[Action],Severity,IsActive) VALUES(N''loser'',N''loser'',''MASK'',''MEDIUM'',1);';
EXEC sys.sp_executesql N'IF NOT EXISTS(SELECT 1 FROM dbo.BannedWords WHERE NormalizedWord=N''trash'') INSERT dbo.BannedWords(Word,NormalizedWord,[Action],Severity,IsActive) VALUES(N''trash'',N''trash'',''MASK'',''MEDIUM'',1);';
EXEC sys.sp_executesql N'IF NOT EXISTS(SELECT 1 FROM dbo.BannedWords WHERE NormalizedWord=N''garbage'') INSERT dbo.BannedWords(Word,NormalizedWord,[Action],Severity,IsActive) VALUES(N''garbage'',N''garbage'',''MASK'',''MEDIUM'',1);';
EXEC sys.sp_executesql N'IF NOT EXISTS(SELECT 1 FROM dbo.BannedWords WHERE NormalizedWord=N''scam'') INSERT dbo.BannedWords(Word,NormalizedWord,[Action],Severity,IsActive) VALUES(N''scam'',N''scam'',''BLOCK'',''HIGH'',1);';
EXEC sys.sp_executesql N'IF NOT EXISTS(SELECT 1 FROM dbo.BannedWords WHERE NormalizedWord=N''scammer'') INSERT dbo.BannedWords(Word,NormalizedWord,[Action],Severity,IsActive) VALUES(N''scammer'',N''scammer'',''BLOCK'',''HIGH'',1);';
EXEC sys.sp_executesql N'IF NOT EXISTS(SELECT 1 FROM dbo.BannedWords WHERE NormalizedWord=N''fraud'') INSERT dbo.BannedWords(Word,NormalizedWord,[Action],Severity,IsActive) VALUES(N''fraud'',N''fraud'',''BLOCK'',''HIGH'',1);';
EXEC sys.sp_executesql N'IF NOT EXISTS(SELECT 1 FROM dbo.BannedWords WHERE NormalizedWord=N''fake'') INSERT dbo.BannedWords(Word,NormalizedWord,[Action],Severity,IsActive) VALUES(N''fake'',N''fake'',''MASK'',''MEDIUM'',1);';
EXEC sys.sp_executesql N'IF NOT EXISTS(SELECT 1 FROM dbo.BannedWords WHERE NormalizedWord=N''counterfeit'') INSERT dbo.BannedWords(Word,NormalizedWord,[Action],Severity,IsActive) VALUES(N''counterfeit'',N''counterfeit'',''BLOCK'',''HIGH'',1);';
EXEC sys.sp_executesql N'IF NOT EXISTS(SELECT 1 FROM dbo.BannedWords WHERE NormalizedWord=N''phishing'') INSERT dbo.BannedWords(Word,NormalizedWord,[Action],Severity,IsActive) VALUES(N''phishing'',N''phishing'',''BLOCK'',''HIGH'',1);';
EXEC sys.sp_executesql N'IF NOT EXISTS(SELECT 1 FROM dbo.BannedWords WHERE NormalizedWord=N''malware'') INSERT dbo.BannedWords(Word,NormalizedWord,[Action],Severity,IsActive) VALUES(N''malware'',N''malware'',''BLOCK'',''HIGH'',1);';
EXEC sys.sp_executesql N'IF NOT EXISTS(SELECT 1 FROM dbo.BannedWords WHERE NormalizedWord=N''virus'') INSERT dbo.BannedWords(Word,NormalizedWord,[Action],Severity,IsActive) VALUES(N''virus'',N''virus'',''BLOCK'',''HIGH'',1);';
EXEC sys.sp_executesql N'IF NOT EXISTS(SELECT 1 FROM dbo.BannedWords WHERE NormalizedWord=N''hack'') INSERT dbo.BannedWords(Word,NormalizedWord,[Action],Severity,IsActive) VALUES(N''hack'',N''hack'',''BLOCK'',''HIGH'',1);';
EXEC sys.sp_executesql N'IF NOT EXISTS(SELECT 1 FROM dbo.BannedWords WHERE NormalizedWord=N''hacker'') INSERT dbo.BannedWords(Word,NormalizedWord,[Action],Severity,IsActive) VALUES(N''hacker'',N''hacker'',''BLOCK'',''HIGH'',1);';
EXEC sys.sp_executesql N'IF NOT EXISTS(SELECT 1 FROM dbo.BannedWords WHERE NormalizedWord=N''porn'') INSERT dbo.BannedWords(Word,NormalizedWord,[Action],Severity,IsActive) VALUES(N''porn'',N''porn'',''BLOCK'',''HIGH'',1);';
EXEC sys.sp_executesql N'IF NOT EXISTS(SELECT 1 FROM dbo.BannedWords WHERE NormalizedWord=N''nsfw'') INSERT dbo.BannedWords(Word,NormalizedWord,[Action],Severity,IsActive) VALUES(N''nsfw'',N''nsfw'',''BLOCK'',''HIGH'',1);';
EXEC sys.sp_executesql N'IF NOT EXISTS(SELECT 1 FROM dbo.BannedWords WHERE NormalizedWord=N''kill yourself'') INSERT dbo.BannedWords(Word,NormalizedWord,[Action],Severity,IsActive) VALUES(N''kill yourself'',N''kill yourself'',''BLOCK'',''HIGH'',1);';
EXEC sys.sp_executesql N'IF NOT EXISTS(SELECT 1 FROM dbo.BannedWords WHERE NormalizedWord=N''kys'') INSERT dbo.BannedWords(Word,NormalizedWord,[Action],Severity,IsActive) VALUES(N''kys'',N''kys'',''BLOCK'',''HIGH'',1);';
EXEC sys.sp_executesql N'INSERT dbo.Carts(UserId) SELECT UserId FROM dbo.Users u WHERE NOT EXISTS(SELECT 1 FROM dbo.Carts c WHERE c.UserId=u.UserId);';
COMMIT TRANSACTION;
PRINT N'Migration completed successfully.';
END TRY
BEGIN CATCH
IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
THROW;
END CATCH;
GO
