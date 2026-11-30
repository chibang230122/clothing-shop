# ERD - ClothingShopDB

Sơ đồ mô tả 20 bảng và 23 khóa ngoại trong [database/Final.sql](database/Final.sql). Mỗi đường nối ghi tên cột khóa ngoại ở bảng con. Trong mỗi bảng, sơ đồ hiển thị khóa chính và các khóa ngoại để dễ theo dõi liên kết.

```mermaid
erDiagram
    Roles {
        INT RoleId PK
    }
    Users {
        INT UserId PK
        INT RoleId FK
    }
    Categories {
        INT CategoryId PK
    }
    Products {
        INT ProductId PK
        INT CategoryId FK
    }
    ProductVariants {
        INT VariantId PK
        INT ProductId FK
    }
    Orders {
        BIGINT OrderId PK
        INT UserId FK
    }
    OrderItems {
        BIGINT OrderItemId PK
        BIGINT OrderId FK
        INT VariantId FK
    }
    Carts {
        BIGINT CartId PK
        INT UserId FK, UK
    }
    CartItems {
        BIGINT CartItemId PK
        BIGINT CartId FK
        INT VariantId FK
    }
    ImportReceipts {
        INT ImportReceiptId PK
        INT CreatedBy FK
    }
    ImportReceiptDetails {
        INT ImportDetailId PK
        INT ImportReceiptId FK
        INT VariantId FK
    }
    Vouchers {
        INT VoucherId PK
    }
    ProductReviews {
        INT ReviewId PK
        INT ProductId FK
        INT UserId FK
    }
    StockTransactions {
        BIGINT TransactionId PK
        INT VariantId FK
        INT CreatedBy FK
    }
    ChatConversations {
        BIGINT ConversationId PK
        INT CustomerId FK
        INT AssignedStaffId FK
    }
    ChatParticipants {
        BIGINT ParticipantId PK
        BIGINT ConversationId FK
        INT UserId FK
    }
    ChatMessages {
        BIGINT MessageId PK
        BIGINT ConversationId FK
        INT SenderId FK
    }
    BannedWords {
        INT WordId PK
    }
    ChatViolations {
        BIGINT ViolationId PK
        INT UserId FK
    }
    StockAdjustmentLogs {
        INT LogId PK
    }
    Roles ||..o{ Users : "RoleId"
    Categories ||..o{ Products : "CategoryId"
    Products ||..o{ ProductVariants : "ProductId"
    Users ||..o{ Orders : "UserId"
    Orders ||..o{ OrderItems : "OrderId"
    ProductVariants ||..o{ OrderItems : "VariantId"
    Users ||..o| Carts : "UserId"
    Carts ||..o{ CartItems : "CartId"
    ProductVariants ||..o{ CartItems : "VariantId"
    Users ||..o{ ImportReceipts : "CreatedBy"
    ImportReceipts ||..o{ ImportReceiptDetails : "ImportReceiptId"
    ProductVariants ||..o{ ImportReceiptDetails : "VariantId"
    Products ||..o{ ProductReviews : "ProductId"
    Users ||..o{ ProductReviews : "UserId"
    ProductVariants ||..o{ StockTransactions : "VariantId"
    Users ||..o{ StockTransactions : "CreatedBy"
    Users ||..o{ ChatConversations : "CustomerId"
    Users |o..o{ ChatConversations : "AssignedStaffId"
    ChatConversations ||..o{ ChatParticipants : "ConversationId"
    Users ||..o{ ChatParticipants : "UserId"
    ChatConversations ||..o{ ChatMessages : "ConversationId"
    Users ||..o{ ChatMessages : "SenderId"
    Users ||..o{ ChatViolations : "UserId"
```

## Mô tả quan hệ

| Khóa ngoại ở bảng con | Khóa chính được tham chiếu | Số bản ghi con cho một bản ghi cha |
|---|---|---|
| `Users.RoleId` | `Roles.RoleId` | 0 đến nhiều |
| `Products.CategoryId` | `Categories.CategoryId` | 0 đến nhiều |
| `ProductVariants.ProductId` | `Products.ProductId` | 0 đến nhiều |
| `Orders.UserId` | `Users.UserId` | 0 đến nhiều |
| `OrderItems.OrderId` | `Orders.OrderId` | 0 đến nhiều |
| `OrderItems.VariantId` | `ProductVariants.VariantId` | 0 đến nhiều |
| `Carts.UserId` | `Users.UserId` | 0 hoặc 1 |
| `CartItems.CartId` | `Carts.CartId` | 0 đến nhiều |
| `CartItems.VariantId` | `ProductVariants.VariantId` | 0 đến nhiều |
| `ImportReceipts.CreatedBy` | `Users.UserId` | 0 đến nhiều |
| `ImportReceiptDetails.ImportReceiptId` | `ImportReceipts.ImportReceiptId` | 0 đến nhiều |
| `ImportReceiptDetails.VariantId` | `ProductVariants.VariantId` | 0 đến nhiều |
| `ProductReviews.ProductId` | `Products.ProductId` | 0 đến nhiều |
| `ProductReviews.UserId` | `Users.UserId` | 0 đến nhiều |
| `StockTransactions.VariantId` | `ProductVariants.VariantId` | 0 đến nhiều |
| `StockTransactions.CreatedBy` | `Users.UserId` | 0 đến nhiều |
| `ChatConversations.CustomerId` | `Users.UserId` | 0 đến nhiều |
| `ChatConversations.AssignedStaffId` | `Users.UserId` | 0 đến nhiều |
| `ChatParticipants.ConversationId` | `ChatConversations.ConversationId` | 0 đến nhiều |
| `ChatParticipants.UserId` | `Users.UserId` | 0 đến nhiều |
| `ChatMessages.ConversationId` | `ChatConversations.ConversationId` | 0 đến nhiều |
| `ChatMessages.SenderId` | `Users.UserId` | 0 đến nhiều |
| `ChatViolations.UserId` | `Users.UserId` | 0 đến nhiều |

Mỗi dòng con tham chiếu đúng một dòng cha qua từng FK bắt buộc. Riêng `ChatConversations.AssignedStaffId` cho phép NULL vì hội thoại có thể đang chờ phân công. Một đơn hàng có thể chưa có dòng chi tiết xét theo ràng buộc SQL. Khi xóa hội thoại, SQL Server xóa các dòng liên quan trong `ChatParticipants` và `ChatMessages` theo `ON DELETE CASCADE`.

## Các bảng đứng riêng

- `Vouchers` lưu điều kiện và giá trị giảm giá. Bảng `Orders` chưa có cột tham chiếu voucher.
- `BannedWords` lưu từ khóa kiểm duyệt. Cột `CreatedBy` không có ràng buộc FK.
- `StockAdjustmentLogs` ghi lịch sử điều chỉnh tồn. Cột `VariantId` không có ràng buộc FK.

Hai cột `ChatParticipants.LastReadMessageId` và `ChatViolations.ConversationId` cũng không được khai báo là khóa ngoại trong script.
