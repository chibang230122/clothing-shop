# Data Dictionary - ClothingShopDB

## 1. Tổng quan

Nguồn cấu trúc là [database/Final.sql](database/Final.sql). Khi tạo mới trong schema `dbo`, script định nghĩa 20 bảng, 142 cột và 23 khóa ngoại. Với database đã có bảng, kiểm tra các ràng buộc thực tế sau migration.

## 2. Danh sách bảng

| STT | Bảng | Mục đích |
|---|---|---|
| 1 | `Roles` | Vai trò truy cập |
| 2 | `Users` | Tài khoản khách hàng và nhân sự |
| 3 | `Categories` | Danh mục hàng hóa |
| 4 | `Products` | Thông tin chung và giá niêm yết |
| 5 | `ProductVariants` | Biến thể theo SKU, kích cỡ và màu sắc |
| 6 | `Orders` | Thông tin giao nhận, số tiền và trạng thái đơn |
| 7 | `OrderItems` | Số lượng và đơn giá tại thời điểm mua |
| 8 | `Carts` | Giỏ của từng tài khoản |
| 9 | `CartItems` | Các biến thể trong giỏ |
| 10 | `ImportReceipts` | Chứng từ nhập kho và người lập |
| 11 | `ImportReceiptDetails` | Các dòng hàng trong phiếu nhập |
| 12 | `Vouchers` | Điều kiện, thời hạn và giá trị mã giảm giá |
| 13 | `ProductReviews` | Điểm và nhận xét của khách về sản phẩm |
| 14 | `StockTransactions` | Biến động số lượng theo nghiệp vụ kho |
| 15 | `ChatConversations` | Hội thoại và người phụ trách |
| 16 | `ChatParticipants` | Thành viên và vị trí đọc trong hội thoại |
| 17 | `ChatMessages` | Nội dung tin nhắn trước và sau khi lọc |
| 18 | `BannedWords` | Từ khóa và hình thức xử lý |
| 19 | `ChatViolations` | Sự kiện vi phạm bộ lọc chat |
| 20 | `StockAdjustmentLogs` | Lịch sử điều chỉnh kho từ phân hệ thời gian thực |

## 3. Quy ước

- PK: Khóa chính (Primary Key).
- FK: Khóa ngoại (Foreign Key).
- UNIQUE: Giá trị không được trùng lặp.
- NOT NULL: Không được để trống.
- IDENTITY: SQL Server tự tăng giá trị.

## 4. Chi tiết cấu trúc các bảng

### 4.1. Bảng Roles

Vai trò truy cập.

| Cột | Kiểu SQL | Điều kiện cột | Ý nghĩa |
|---|---|---|---|
| `RoleId` | `INT` | `IDENTITY(1,1) PRIMARY KEY` | Mã vai trò |
| `RoleName` | `NVARCHAR(30)` | `NOT NULL UNIQUE` | Tên vai trò |

### 4.2. Bảng Users

Tài khoản khách hàng và nhân sự.

| Cột | Kiểu SQL | Điều kiện cột | Ý nghĩa |
|---|---|---|---|
| `UserId` | `INT` | `IDENTITY(1,1) PRIMARY KEY` | Mã người dùng |
| `RoleId` | `INT` | `NOT NULL` | Vai trò của người dùng |
| `FullName` | `NVARCHAR(100)` | `NOT NULL` | Họ và tên |
| `Email` | `NVARCHAR(150)` | `NOT NULL UNIQUE` | Email đăng nhập |
| `Phone` | `VARCHAR(20)` | `NULL` | Số điện thoại |
| `GoogleSubject` | `VARCHAR(255)` | `NULL` | Định danh tài khoản Google |
| `PasswordHash` | `NVARCHAR(255)` | `NOT NULL` | Mật khẩu đã băm |
| `Address` | `NVARCHAR(300)` | `NULL` | Địa chỉ |
| `IsActive` | `BIT` | `NOT NULL DEFAULT 1` | Trạng thái hoạt động |
| `CreatedAt` | `DATETIME2(0)` | `NOT NULL DEFAULT SYSDATETIME()` | Thời điểm tạo tài khoản |

- `FK_Users_Roles FOREIGN KEY (RoleId) REFERENCES Roles(RoleId)`

- Chỉ mục `UX_Users_GoogleSubject` • `(GoogleSubject) WHERE GoogleSubject IS NOT NULL` (duy nhất)

- Chỉ mục `IX_Users_RoleId` • `(RoleId)`

### 4.3. Bảng Categories

Danh mục hàng hóa.

| Cột | Kiểu SQL | Điều kiện cột | Ý nghĩa |
|---|---|---|---|
| `CategoryId` | `INT` | `IDENTITY(1,1) PRIMARY KEY` | Mã danh mục |
| `CategoryName` | `NVARCHAR(100)` | `NOT NULL UNIQUE` | Tên danh mục |
| `Description` | `NVARCHAR(500)` | `NULL` | Mô tả danh mục |
| `IsActive` | `BIT` | `NOT NULL DEFAULT 1` | Trạng thái hoạt động |

### 4.4. Bảng Products

Thông tin chung và giá niêm yết.

| Cột | Kiểu SQL | Điều kiện cột | Ý nghĩa |
|---|---|---|---|
| `ProductId` | `INT` | `IDENTITY(1,1) PRIMARY KEY` | Mã sản phẩm |
| `CategoryId` | `INT` | `NOT NULL` | Danh mục sản phẩm |
| `ProductName` | `NVARCHAR(200)` | `NOT NULL` | Tên sản phẩm |
| `Description` | `NVARCHAR(MAX)` | `NULL` | Mô tả sản phẩm |
| `BasePrice` | `DECIMAL(18,2)` | `NOT NULL CHECK (BasePrice >= 0)` | Giá cơ bản |
| `ImageUrl` | `NVARCHAR(500)` | `NULL` | Đường dẫn hình ảnh |
| `IsActive` | `BIT` | `NOT NULL DEFAULT 1` | Trạng thái sản phẩm |
| `CreatedAt` | `DATETIME2(0)` | `NOT NULL DEFAULT SYSDATETIME()` | Thời điểm tạo sản phẩm |
| `Version` | `BIGINT` | `NOT NULL DEFAULT 0` | Phiên bản bản ghi khi cập nhật đồng thời |

- `FK_Products_Categories FOREIGN KEY (CategoryId) REFERENCES Categories(CategoryId)`

- Chỉ mục `IX_Products_CategoryId_IsActive` • `(CategoryId, IsActive)`

- Chỉ mục `IX_Products_ProductName` • `(ProductName)`

- Chỉ mục `IX_Products_BasePrice` • `(BasePrice)`

### 4.5. Bảng ProductVariants

Biến thể theo SKU, kích cỡ và màu sắc.

| Cột | Kiểu SQL | Điều kiện cột | Ý nghĩa |
|---|---|---|---|
| `VariantId` | `INT` | `IDENTITY(1,1) PRIMARY KEY` | Mã phiên bản |
| `ProductId` | `INT` | `NOT NULL` | Sản phẩm tương ứng |
| `SKU` | `VARCHAR(50)` | `NOT NULL UNIQUE` | Mã định danh phiên bản |
| `Size` | `NVARCHAR(10)` | `NOT NULL` | Kích cỡ |
| `Color` | `NVARCHAR(40)` | `NOT NULL` | Màu sắc |
| `StockQuantity` | `INT` | `NOT NULL DEFAULT 0 CHECK (StockQuantity >= 0)` | Số lượng tồn kho |
| `IsActive` | `BIT` | `NOT NULL DEFAULT 1` | Trạng thái phiên bản |
| `Version` | `BIGINT` | `NOT NULL DEFAULT 0` | Phiên bản bản ghi khi cập nhật đồng thời |

- `UQ_ProductVariants_Product_Size_Color UNIQUE (ProductId, Size, Color)`

- `FK_ProductVariants_Products FOREIGN KEY (ProductId) REFERENCES Products(ProductId)`

- Chỉ mục `IX_ProductVariants_ProductId` • `(ProductId)`

- Chỉ mục `IX_ProductVariants_StockQuantity` • `(StockQuantity)`

### 4.6. Bảng Orders

Thông tin giao nhận, số tiền và trạng thái đơn.

| Cột | Kiểu SQL | Điều kiện cột | Ý nghĩa |
|---|---|---|---|
| `OrderId` | `BIGINT` | `IDENTITY(1,1) PRIMARY KEY` | Mã đơn hàng |
| `UserId` | `INT` | `NOT NULL` | Người đặt hàng |
| `OrderCode` | `VARCHAR(30)` | `NOT NULL UNIQUE` | Mã đơn hàng hiển thị |
| `OrderDate` | `DATETIME2(0)` | `NOT NULL DEFAULT SYSDATETIME()` | Ngày đặt hàng |
| `RecipientName` | `NVARCHAR(100)` | `NOT NULL` | Tên người nhận |
| `RecipientPhone` | `VARCHAR(20)` | `NOT NULL` | Điện thoại người nhận |
| `ShippingAddress` | `NVARCHAR(300)` | `NOT NULL` | Địa chỉ giao hàng |
| `Subtotal` | `DECIMAL(18,2)` | `NOT NULL CHECK (Subtotal >= 0)` | Tiền hàng trước phí giao |
| `ShippingFee` | `DECIMAL(18,2)` | `NOT NULL DEFAULT 0 CHECK (ShippingFee >= 0)` | Phí giao hàng |
| `TotalAmount` | `DECIMAL(18,2)` | `NOT NULL` | Tổng tiền đơn hàng |
| `OrderStatus` | `VARCHAR(20)` | `NOT NULL DEFAULT 'PENDING' CHECK (OrderStatus IN ('PENDING','CONFIRMED','PROCESSING','SHIPPING','COMPLETED','CANCELLED','RETURN_REQUESTED','RETURN_RECEIVED','RETURNED'))` | Trạng thái đơn hàng |
| `PaymentMethod` | `VARCHAR(20)` | `NOT NULL DEFAULT 'COD' CHECK (PaymentMethod IN ('COD','BANK_TRANSFER','E_WALLET'))` | Phương thức thanh toán |
| `PaymentStatus` | `VARCHAR(20)` | `NOT NULL DEFAULT 'UNPAID' CHECK (PaymentStatus IN ('UNPAID','PAID','FAILED','REFUNDED'))` | Trạng thái thanh toán |
| `Note` | `NVARCHAR(500)` | `NULL` | Ghi chú đơn hàng |

- `CK_Orders_TotalAmount CHECK (TotalAmount = Subtotal + ShippingFee)`

- `FK_Orders_Users FOREIGN KEY (UserId) REFERENCES Users(UserId)`

- Chỉ mục `IX_Orders_UserId_OrderDate` • `(UserId, OrderDate DESC)`

- Chỉ mục `IX_Orders_OrderStatus_OrderDate` • `(OrderStatus, OrderDate DESC)`

### 4.7. Bảng OrderItems

Số lượng và đơn giá tại thời điểm mua.

| Cột | Kiểu SQL | Điều kiện cột | Ý nghĩa |
|---|---|---|---|
| `OrderItemId` | `BIGINT` | `IDENTITY(1,1) PRIMARY KEY` | Mã dòng chi tiết |
| `OrderId` | `BIGINT` | `NOT NULL` | Đơn hàng tương ứng |
| `VariantId` | `INT` | `NOT NULL` | Phiên bản sản phẩm |
| `Quantity` | `INT` | `NOT NULL CHECK (Quantity > 0)` | Số lượng mua |
| `UnitPrice` | `DECIMAL(18,2)` | `NOT NULL CHECK (UnitPrice >= 0)` | Đơn giá tại thời điểm mua |
| `LineTotal` | `DECIMAL(18,2)` | `NOT NULL` | Thành tiền dòng chi tiết |

- `CK_OrderItems_LineTotal CHECK (LineTotal = Quantity * UnitPrice)`

- `FK_OrderItems_Orders FOREIGN KEY (OrderId) REFERENCES Orders(OrderId)`

- `FK_OrderItems_ProductVariants FOREIGN KEY (VariantId) REFERENCES ProductVariants(VariantId)`

- Chỉ mục `IX_OrderItems_OrderId` • `(OrderId)`

- Chỉ mục `IX_OrderItems_VariantId` • `(VariantId)`

### 4.8. Bảng Carts

Giỏ của từng tài khoản.

| Cột | Kiểu SQL | Điều kiện cột | Ý nghĩa |
|---|---|---|---|
| `CartId` | `BIGINT` | `IDENTITY(1,1) PRIMARY KEY` | Mã giỏ hàng |
| `UserId` | `INT` | `NOT NULL UNIQUE` | Người sở hữu giỏ hàng |
| `UpdatedAt` | `DATETIME2(0)` | `NOT NULL DEFAULT SYSDATETIME()` | Thời điểm cập nhật |

- `FK_Carts_Users FOREIGN KEY (UserId) REFERENCES Users(UserId)`

### 4.9. Bảng CartItems

Các biến thể trong giỏ.

| Cột | Kiểu SQL | Điều kiện cột | Ý nghĩa |
|---|---|---|---|
| `CartItemId` | `BIGINT` | `IDENTITY(1,1) PRIMARY KEY` | Mã dòng giỏ hàng |
| `CartId` | `BIGINT` | `NOT NULL` | Giỏ hàng tương ứng |
| `VariantId` | `INT` | `NOT NULL` | Phiên bản sản phẩm |
| `Quantity` | `INT` | `NOT NULL CHECK (Quantity > 0)` | Số lượng trong giỏ |

- `UQ_CartItems_Cart_Variant UNIQUE (CartId, VariantId)`

- `FK_CartItems_Carts FOREIGN KEY (CartId) REFERENCES Carts(CartId)`

- `FK_CartItems_ProductVariants FOREIGN KEY (VariantId) REFERENCES ProductVariants(VariantId)`

- Chỉ mục `IX_CartItems_VariantId` • `(VariantId)`

### 4.10. Bảng ImportReceipts

Chứng từ nhập kho và người lập.

| Cột | Kiểu SQL | Điều kiện cột | Ý nghĩa |
|---|---|---|---|
| `ImportReceiptId` | `INT` | `IDENTITY(1,1) PRIMARY KEY` | Mã phiếu nhập |
| `ImportDate` | `DATETIME2(0)` | `NOT NULL DEFAULT SYSDATETIME()` | Ngày nhập kho |
| `TotalAmount` | `DECIMAL(18,2)` | `NOT NULL DEFAULT 0 CHECK (TotalAmount >= 0)` | Tổng tiền |
| `Note` | `NVARCHAR(500)` | `NULL` | Ghi chú |
| `CreatedBy` | `INT` | `NOT NULL` | Mã người lập |

- `FK_ImportReceipts_Users FOREIGN KEY (CreatedBy) REFERENCES Users(UserId)`

- Chỉ mục `IX_ImportReceipts_ImportDate` • `(ImportDate)`

### 4.11. Bảng ImportReceiptDetails

Các dòng hàng trong phiếu nhập.

| Cột | Kiểu SQL | Điều kiện cột | Ý nghĩa |
|---|---|---|---|
| `ImportDetailId` | `INT` | `IDENTITY(1,1) PRIMARY KEY` | Mã dòng phiếu nhập |
| `ImportReceiptId` | `INT` | `NOT NULL` | Mã phiếu nhập |
| `VariantId` | `INT` | `NOT NULL` | Mã biến thể |
| `Quantity` | `INT` | `NOT NULL CHECK (Quantity > 0)` | Số lượng |
| `ImportPrice` | `DECIMAL(18,2)` | `NOT NULL CHECK (ImportPrice >= 0)` | Đơn giá nhập |
| `Subtotal` | `DECIMAL(18,2)` | `NOT NULL CHECK (Subtotal >= 0)` | Thành tiền |

- `CK_ImportReceiptDetails_Subtotal CHECK (Subtotal = Quantity * ImportPrice)`

- `FK_ImportReceiptDetails_Receipts FOREIGN KEY (ImportReceiptId) REFERENCES ImportReceipts(ImportReceiptId)`

- `FK_ImportReceiptDetails_Variants FOREIGN KEY (VariantId) REFERENCES ProductVariants(VariantId)`

- Chỉ mục `IX_ImportReceiptDetails_ReceiptId` • `(ImportReceiptId)`

- Chỉ mục `IX_ImportReceiptDetails_VariantId` • `(VariantId)`

### 4.12. Bảng Vouchers

Điều kiện, thời hạn và giá trị mã giảm giá.

| Cột | Kiểu SQL | Điều kiện cột | Ý nghĩa |
|---|---|---|---|
| `VoucherId` | `INT` | `IDENTITY(1,1) PRIMARY KEY` | Mã định danh voucher |
| `Code` | `VARCHAR(50)` | `NOT NULL UNIQUE` | Mã giảm giá |
| `Description` | `NVARCHAR(255)` | `NULL` | Mô tả |
| `DiscountType` | `VARCHAR(20)` | `NOT NULL CHECK (DiscountType IN ('PERCENT', 'FIXED'))` | Kiểu giảm giá |
| `DiscountValue` | `DECIMAL(18,2)` | `NOT NULL CHECK (DiscountValue > 0)` | Giá trị giảm |
| `MinOrderAmount` | `DECIMAL(18,2)` | `NOT NULL DEFAULT 0 CHECK (MinOrderAmount >= 0)` | Giá trị đơn tối thiểu |
| `MaxDiscountAmount` | `DECIMAL(18,2)` | `NULL` | Mức giảm tối đa |
| `Quantity` | `INT` | `NOT NULL DEFAULT 0 CHECK (Quantity >= 0)` | Số lượng |
| `StartDate` | `DATETIME2(0)` | `NOT NULL` | Bắt đầu hiệu lực |
| `EndDate` | `DATETIME2(0)` | `NOT NULL` | Kết thúc hiệu lực |
| `IsActive` | `BIT` | `NOT NULL DEFAULT 1` | Trạng thái hoạt động |

### 4.13. Bảng ProductReviews

Điểm và nhận xét của khách về sản phẩm.

| Cột | Kiểu SQL | Điều kiện cột | Ý nghĩa |
|---|---|---|---|
| `ReviewId` | `INT` | `IDENTITY(1,1) PRIMARY KEY` | Mã đánh giá |
| `ProductId` | `INT` | `NOT NULL` | Mã sản phẩm |
| `UserId` | `INT` | `NOT NULL` | Mã người dùng |
| `Rating` | `INT` | `NOT NULL CHECK (Rating BETWEEN 1 AND 5)` | Số sao |
| `Comment` | `NVARCHAR(1000)` | `NULL` | Nội dung nhận xét |
| `CreatedAt` | `DATETIME2(0)` | `NOT NULL DEFAULT SYSDATETIME()` | Thời điểm tạo |

- `FK_ProductReviews_Products FOREIGN KEY (ProductId) REFERENCES dbo.Products(ProductId)`

- `FK_ProductReviews_Users FOREIGN KEY (UserId) REFERENCES dbo.Users(UserId)`

### 4.14. Bảng StockTransactions

Biến động số lượng theo nghiệp vụ kho.

| Cột | Kiểu SQL | Điều kiện cột | Ý nghĩa |
|---|---|---|---|
| `TransactionId` | `BIGINT` | `IDENTITY(1,1) NOT NULL PRIMARY KEY` | Mã giao dịch kho |
| `VariantId` | `INT` | `NOT NULL` | Mã biến thể |
| `TransactionType` | `VARCHAR(20)` | `NOT NULL` | Loại biến động |
| `QuantityChange` | `INT` | `NOT NULL` | Số lượng thay đổi có dấu |
| `StockBefore` | `INT` | `NOT NULL` | Tồn trước giao dịch |
| `StockAfter` | `INT` | `NOT NULL` | Tồn sau giao dịch |
| `ReferenceCode` | `VARCHAR(50)` | `NULL` | Mã chứng từ tham chiếu |
| `Note` | `NVARCHAR(500)` | `NULL` | Ghi chú |
| `CreatedBy` | `INT` | `NOT NULL` | Mã người lập |
| `CreatedAt` | `DATETIME2(0)` | `NOT NULL CONSTRAINT DF_StockTransactions_CreatedAt DEFAULT SYSDATETIME()` | Thời điểm tạo |

- `FK_StockTransactions_ProductVariants FOREIGN KEY (VariantId) REFERENCES dbo.ProductVariants(VariantId)`

- `FK_StockTransactions_Users FOREIGN KEY (CreatedBy) REFERENCES dbo.Users(UserId)`

- `CK_StockTransactions_Type CHECK (TransactionType IN ('IMPORT','SALE','RETURN','ADJUSTMENT'))`

- `CK_StockTransactions_Quantity CHECK (QuantityChange <> 0)`

- `CK_StockTransactions_Stock CHECK (StockBefore >= 0 AND StockAfter >= 0)`

- Chỉ mục `IX_StockTransactions_CreatedAt` • `(CreatedAt DESC)`

- Chỉ mục `IX_StockTransactions_VariantId` • `(VariantId, CreatedAt DESC)`

### 4.15. Bảng ChatConversations

Hội thoại và người phụ trách.

| Cột | Kiểu SQL | Điều kiện cột | Ý nghĩa |
|---|---|---|---|
| `ConversationId` | `BIGINT` | `IDENTITY(1,1) PRIMARY KEY` | Mã hội thoại |
| `CustomerId` | `INT` | `NOT NULL` | Mã tài khoản mở hội thoại |
| `AssignedStaffId` | `INT` | `NULL` | Mã nhân viên được giao |
| `Title` | `NVARCHAR(150)` | `NOT NULL` | Tiêu đề |
| `Status` | `VARCHAR(20)` | `NOT NULL DEFAULT 'OPEN'` | Trạng thái hội thoại |
| `CreatedAt` | `DATETIME2` | `NOT NULL DEFAULT SYSDATETIME()` | Thời điểm tạo |
| `UpdatedAt` | `DATETIME2` | `NOT NULL DEFAULT SYSDATETIME()` | Thời điểm cập nhật |

- `FK_ChatConv_Customer FOREIGN KEY (CustomerId) REFERENCES Users(UserId)`

- `FK_ChatConv_Staff FOREIGN KEY (AssignedStaffId) REFERENCES Users(UserId)`

### 4.16. Bảng ChatParticipants

Thành viên và vị trí đọc trong hội thoại.

| Cột | Kiểu SQL | Điều kiện cột | Ý nghĩa |
|---|---|---|---|
| `ParticipantId` | `BIGINT` | `IDENTITY(1,1) PRIMARY KEY` | Mã bản ghi thành viên |
| `ConversationId` | `BIGINT` | `NOT NULL` | Mã hội thoại |
| `UserId` | `INT` | `NOT NULL` | Mã người dùng |
| `RoleInChat` | `VARCHAR(20)` | `NOT NULL` | Vai trò trong hội thoại |
| `JoinedAt` | `DATETIME2` | `NOT NULL DEFAULT SYSDATETIME()` | Thời điểm tham gia |
| `LastReadMessageId` | `BIGINT` | `NULL` | Mốc tin nhắn đã đọc |

- `UQ_ChatPart_Conv_User UNIQUE (ConversationId, UserId)`

- `FK_ChatPart_Conv FOREIGN KEY (ConversationId) REFERENCES ChatConversations(ConversationId) ON DELETE CASCADE`

- `FK_ChatPart_User FOREIGN KEY (UserId) REFERENCES Users(UserId)`

### 4.17. Bảng ChatMessages

Nội dung tin nhắn trước và sau khi lọc.

| Cột | Kiểu SQL | Điều kiện cột | Ý nghĩa |
|---|---|---|---|
| `MessageId` | `BIGINT` | `IDENTITY(1,1) PRIMARY KEY` | Mã tin nhắn |
| `ConversationId` | `BIGINT` | `NOT NULL` | Mã hội thoại |
| `SenderId` | `INT` | `NOT NULL` | Mã người gửi |
| `OriginalContent` | `NVARCHAR(2000)` | `NOT NULL` | Nội dung gốc |
| `FilteredContent` | `NVARCHAR(2000)` | `NOT NULL` | Nội dung sau lọc |
| `IsMasked` | `BIT` | `NOT NULL DEFAULT 0` | Đã che từ vi phạm |
| `CreatedAt` | `DATETIME2` | `NOT NULL DEFAULT SYSDATETIME()` | Thời điểm tạo |

- `FK_ChatMsg_Conv FOREIGN KEY (ConversationId) REFERENCES ChatConversations(ConversationId) ON DELETE CASCADE`

- `FK_ChatMsg_Sender FOREIGN KEY (SenderId) REFERENCES Users(UserId)`

### 4.18. Bảng BannedWords

Từ khóa và hình thức xử lý.

| Cột | Kiểu SQL | Điều kiện cột | Ý nghĩa |
|---|---|---|---|
| `WordId` | `INT` | `IDENTITY(1,1) PRIMARY KEY` | Mã từ khóa |
| `Word` | `NVARCHAR(100)` | `NOT NULL` | Từ khóa gốc |
| `NormalizedWord` | `VARCHAR(100)` | `NOT NULL` | Từ khóa chuẩn hóa |
| `Action` | `VARCHAR(10)` | `NOT NULL DEFAULT 'MASK'` | Cách xử lý |
| `Severity` | `VARCHAR(15)` | `NOT NULL DEFAULT 'MEDIUM'` | Mức độ vi phạm |
| `IsActive` | `BIT` | `NOT NULL DEFAULT 1` | Trạng thái hoạt động |
| `CreatedBy` | `INT` | `NULL` | Mã người lập |
| `CreatedAt` | `DATETIME2` | `NOT NULL DEFAULT SYSDATETIME()` | Thời điểm tạo |

- `UQ_BannedWords_Norm UNIQUE (NormalizedWord)`

### 4.19. Bảng ChatViolations

Sự kiện vi phạm bộ lọc chat.

| Cột | Kiểu SQL | Điều kiện cột | Ý nghĩa |
|---|---|---|---|
| `ViolationId` | `BIGINT` | `IDENTITY(1,1) PRIMARY KEY` | Mã vi phạm |
| `UserId` | `INT` | `NOT NULL` | Mã người dùng |
| `ConversationId` | `BIGINT` | `NULL` | Mã hội thoại |
| `RawContent` | `NVARCHAR(2000)` | `NOT NULL` | Nội dung bị kiểm tra |
| `MatchedWord` | `NVARCHAR(100)` | `NOT NULL` | Từ khớp bộ lọc |
| `ActionTaken` | `VARCHAR(10)` | `NOT NULL` | Biện pháp đã áp dụng |
| `CreatedAt` | `DATETIME2` | `NOT NULL DEFAULT SYSDATETIME()` | Thời điểm tạo |

- `FK_ChatViol_User FOREIGN KEY (UserId) REFERENCES Users(UserId)`

### 4.20. Bảng StockAdjustmentLogs

Lịch sử điều chỉnh kho từ phân hệ thời gian thực.

| Cột | Kiểu SQL | Điều kiện cột | Ý nghĩa |
|---|---|---|---|
| `LogId` | `INT` | `IDENTITY(1,1) PRIMARY KEY` | Mã nhật ký |
| `VariantId` | `INT` | `NOT NULL` | Mã biến thể |
| `Sku` | `NVARCHAR(100)` | `NOT NULL` | Mã biến thể |
| `PreviousStock` | `INT` | `NOT NULL` | Tồn trước điều chỉnh |
| `DeltaStock` | `INT` | `NOT NULL` | Mức điều chỉnh có dấu |
| `NewStock` | `INT` | `NOT NULL` | Tồn sau điều chỉnh |
| `Reason` | `NVARCHAR(500)` | `NULL` | Lý do điều chỉnh |
| `AdjustedBy` | `NVARCHAR(150)` | `NULL` | Người thực hiện |
| `AdjustedAt` | `DATETIME2` | `NOT NULL DEFAULT GETDATE()` | Thời điểm điều chỉnh |

- Chỉ mục `IX_StockAdjustmentLogs_AdjustedAt` • `(AdjustedAt DESC)`

## 5. Quan hệ giữa các bảng

| Bảng con và FK | Khóa được tham chiếu |
|---|---|
| `Users.RoleId` | `Roles.RoleId` |
| `Products.CategoryId` | `Categories.CategoryId` |
| `ProductVariants.ProductId` | `Products.ProductId` |
| `Orders.UserId` | `Users.UserId` |
| `OrderItems.OrderId` | `Orders.OrderId` |
| `OrderItems.VariantId` | `ProductVariants.VariantId` |
| `Carts.UserId` | `Users.UserId` |
| `CartItems.CartId` | `Carts.CartId` |
| `CartItems.VariantId` | `ProductVariants.VariantId` |
| `ImportReceipts.CreatedBy` | `Users.UserId` |
| `ImportReceiptDetails.ImportReceiptId` | `ImportReceipts.ImportReceiptId` |
| `ImportReceiptDetails.VariantId` | `ProductVariants.VariantId` |
| `ProductReviews.ProductId` | `Products.ProductId` |
| `ProductReviews.UserId` | `Users.UserId` |
| `StockTransactions.VariantId` | `ProductVariants.VariantId` |
| `StockTransactions.CreatedBy` | `Users.UserId` |
| `ChatConversations.CustomerId` | `Users.UserId` |
| `ChatConversations.AssignedStaffId` | `Users.UserId` |
| `ChatParticipants.ConversationId` | `ChatConversations.ConversationId` |
| `ChatParticipants.UserId` | `Users.UserId` |
| `ChatMessages.ConversationId` | `ChatConversations.ConversationId` |
| `ChatMessages.SenderId` | `Users.UserId` |
| `ChatViolations.UserId` | `Users.UserId` |

Mỗi tài khoản có tối đa một giỏ do Carts.UserId là duy nhất. ChatConversations.AssignedStaffId cho phép NULL để lưu hội thoại đang chờ phân công.

## 6. Quy tắc toàn vẹn dữ liệu

- Các khóa ngoại đảm bảo bản ghi liên quan phải tồn tại.
- Các khóa UNIQUE ngăn dữ liệu định danh bị trùng.
- Các CHECK constraint giới hạn giá trị hợp lệ của giá, số lượng và trạng thái.
- Các cột IDENTITY tự sinh mã định danh.
- Các DEFAULT constraint tự cung cấp giá trị mặc định cho những cột được quy định.

## 7. Lưu ý

Vouchers, BannedWords và StockAdjustmentLogs đứng riêng trong [sơ đồ ERD](ERD.md). Final.sql cũng không khai báo khóa ngoại cho ChatParticipants.LastReadMessageId và ChatViolations.ConversationId.
