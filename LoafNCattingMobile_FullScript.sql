USE [master];
GO

IF DB_ID(N'LoafNCattingMobile') IS NOT NULL
BEGIN
    ALTER DATABASE [LoafNCattingMobile] SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE [LoafNCattingMobile];
END;
GO

CREATE DATABASE [LoafNCattingMobile];
GO

USE [LoafNCattingMobile];
GO

-- =========================
-- 1. User / Authorization
-- =========================

CREATE TABLE [Role] (
    RoleId INT PRIMARY KEY IDENTITY(1,1),
    RoleName NVARCHAR(100) UNIQUE NOT NULL,
    Description NVARCHAR(MAX) NULL
);
GO

CREATE TABLE [User] (
    UserId INT PRIMARY KEY IDENTITY(1,1),
    Name NVARCHAR(255) NOT NULL,
    Email NVARCHAR(255) UNIQUE NOT NULL,
    Password NVARCHAR(255) NOT NULL,
    PhoneNumber NVARCHAR(20) UNIQUE NOT NULL,
    Address NVARCHAR(MAX) NULL,
    AvatarUrl NVARCHAR(MAX) NULL,
    RoleId INT NOT NULL,
    IsActive BIT NOT NULL DEFAULT 1,
    CreatedAt DATETIME NOT NULL DEFAULT GETDATE(),
    UpdatedAt DATETIME NULL,
    CONSTRAINT FK_User_Role FOREIGN KEY (RoleId) REFERENCES [Role](RoleId)
);
GO

-- =========================
-- 2. Tables / Reservation
-- =========================

CREATE TABLE TableStatus (
    TableStatusId INT PRIMARY KEY IDENTITY(1,1),
    StatusName NVARCHAR(100) UNIQUE NOT NULL,
    Description NVARCHAR(MAX) NULL
);
GO

CREATE TABLE RestaurantTables (
    TableId INT PRIMARY KEY IDENTITY(1,1),
    TableName NVARCHAR(255) NOT NULL,
    Capacity INT NOT NULL DEFAULT 2,
    Area NVARCHAR(100) NULL,
    Description NVARCHAR(MAX) NULL,
    TableStatusId INT NOT NULL,
    CONSTRAINT FK_RestaurantTables_TableStatus FOREIGN KEY (TableStatusId) REFERENCES TableStatus(TableStatusId),
    CONSTRAINT CK_RestaurantTables_Capacity_Positive CHECK (Capacity > 0)
);
GO

CREATE TABLE ReservationStatus (
    StatusId INT PRIMARY KEY IDENTITY(1,1),
    StatusName NVARCHAR(50) UNIQUE NOT NULL,
    Description NVARCHAR(MAX) NULL
);
GO

CREATE TABLE Reservation (
    ReservationId INT PRIMARY KEY IDENTITY(1,1),
    UserId INT NULL,
    [Date] DATE NOT NULL,
    [Time] TIME NOT NULL,
    GuestName NVARCHAR(255) NOT NULL,
    GuestPhoneNumber NVARCHAR(20) NOT NULL,
    NumberOfGuests INT NOT NULL DEFAULT 1,
    Note NVARCHAR(MAX) NULL,
    StatusId INT NOT NULL,
    TableId INT NOT NULL,
    CreatedAt DATETIME NOT NULL DEFAULT GETDATE(),
    UpdatedAt DATETIME NULL,
    CONSTRAINT FK_Reservation_User FOREIGN KEY (UserId) REFERENCES [User](UserId),
    CONSTRAINT FK_Reservation_Status FOREIGN KEY (StatusId) REFERENCES ReservationStatus(StatusId),
    CONSTRAINT FK_Reservation_Table FOREIGN KEY (TableId) REFERENCES RestaurantTables(TableId),
    CONSTRAINT CK_Reservation_NumberOfGuests_Positive CHECK (NumberOfGuests > 0)
);
GO

-- =========================
-- 3. Cat Gallery
-- =========================

CREATE TABLE Gender (
    GenderId INT PRIMARY KEY IDENTITY(1,1),
    GenderName NVARCHAR(50) UNIQUE NOT NULL,
    Description NVARCHAR(MAX) NULL
);
GO

CREATE TABLE CatStatus (
    StatusId INT PRIMARY KEY IDENTITY(1,1),
    StatusName NVARCHAR(50) UNIQUE NOT NULL,
    Description NVARCHAR(MAX) NULL
);
GO

CREATE TABLE Cat (
    CatId INT PRIMARY KEY IDENTITY(1,1),
    Name NVARCHAR(255) NOT NULL,
    Age INT NULL,
    GenderId INT NULL,
    Breed NVARCHAR(255) NULL,
    Picture NVARCHAR(MAX) NULL,
    Description NVARCHAR(MAX) NULL,
    FriendlinessRating INT NULL,
    CutenessRating INT NULL,
    PlayfulnessRating INT NULL,
    StatusId INT NOT NULL,
    CreatedAt DATETIME NOT NULL DEFAULT GETDATE(),
    UpdatedAt DATETIME NULL,
    CONSTRAINT FK_Cat_Gender FOREIGN KEY (GenderId) REFERENCES Gender(GenderId),
    CONSTRAINT FK_Cat_Status FOREIGN KEY (StatusId) REFERENCES CatStatus(StatusId),
    CONSTRAINT CK_Cat_Age_NonNegative CHECK (Age IS NULL OR Age >= 0),
    CONSTRAINT CK_Cat_FriendlinessRating CHECK (FriendlinessRating IS NULL OR FriendlinessRating BETWEEN 1 AND 5),
    CONSTRAINT CK_Cat_CutenessRating CHECK (CutenessRating IS NULL OR CutenessRating BETWEEN 1 AND 5),
    CONSTRAINT CK_Cat_PlayfulnessRating CHECK (PlayfulnessRating IS NULL OR PlayfulnessRating BETWEEN 1 AND 5)
);
GO

-- =========================
-- 4. Menu / Product
-- =========================

CREATE TABLE Category (
    CategoryId INT PRIMARY KEY IDENTITY(1,1),
    Name NVARCHAR(255) NOT NULL,
    Description NVARCHAR(MAX) NULL
);
GO

CREATE TABLE Product (
    ProductId INT PRIMARY KEY IDENTITY(1,1),
    Name NVARCHAR(255) NOT NULL,
    Description NVARCHAR(MAX) NULL,
    Price DECIMAL(10, 2) NOT NULL,
    DiscountPrice DECIMAL(10, 2) NULL,
    UnitInStock INT NOT NULL DEFAULT 0,
    Picture NVARCHAR(MAX) NULL,
    CategoryId INT NOT NULL,
    IsAvailable BIT NOT NULL DEFAULT 1,
    CreatedAt DATETIME NOT NULL DEFAULT GETDATE(),
    UpdatedAt DATETIME NULL,
    CONSTRAINT FK_Product_Category FOREIGN KEY (CategoryId) REFERENCES Category(CategoryId),
    CONSTRAINT CK_Product_Price_NonNegative CHECK (Price >= 0),
    CONSTRAINT CK_Product_DiscountPrice_NonNegative CHECK (DiscountPrice IS NULL OR DiscountPrice >= 0),
    CONSTRAINT CK_Product_UnitInStock_NonNegative CHECK (UnitInStock >= 0)
);
GO

-- =========================
-- 5. Cart
-- =========================

CREATE TABLE Cart (
    CartId INT PRIMARY KEY IDENTITY(1,1),
    UserId INT NOT NULL,
    CreatedAt DATETIME NOT NULL DEFAULT GETDATE(),
    UpdatedAt DATETIME NULL,
    CONSTRAINT FK_Cart_User FOREIGN KEY (UserId) REFERENCES [User](UserId)
);
GO

CREATE TABLE CartItem (
    CartItemId INT PRIMARY KEY IDENTITY(1,1),
    CartId INT NOT NULL,
    ProductId INT NOT NULL,
    Quantity INT NOT NULL,
    UnitPrice DECIMAL(10, 2) NOT NULL,
    CreatedAt DATETIME NOT NULL DEFAULT GETDATE(),
    UpdatedAt DATETIME NULL,
    CONSTRAINT FK_CartItem_Cart FOREIGN KEY (CartId) REFERENCES Cart(CartId),
    CONSTRAINT FK_CartItem_Product FOREIGN KEY (ProductId) REFERENCES Product(ProductId),
    CONSTRAINT CK_CartItem_Quantity_Positive CHECK (Quantity > 0),
    CONSTRAINT CK_CartItem_UnitPrice_NonNegative CHECK (UnitPrice >= 0)
);
GO

-- =========================
-- 6. Order / Payment
-- =========================

CREATE TABLE OrderStatus (
    OrderStatusId INT PRIMARY KEY IDENTITY(1,1),
    OrderStatusName NVARCHAR(100) UNIQUE NOT NULL,
    Description NVARCHAR(MAX) NULL
);
GO

CREATE TABLE [Order] (
    OrderId INT PRIMARY KEY IDENTITY(1,1),
    OrderDate DATETIME NOT NULL DEFAULT GETDATE(),
    TotalPrice DECIMAL(10, 2) NOT NULL,
    CustomerUserId INT NULL,
    StaffUserId INT NULL,
    TableId INT NULL,
    ReservationId INT NULL,
    OrderType NVARCHAR(50) NULL,
    Note NVARCHAR(MAX) NULL,
    OrderStatusId INT NOT NULL,
    CreatedAt DATETIME NOT NULL DEFAULT GETDATE(),
    UpdatedAt DATETIME NULL,
    CONSTRAINT FK_Order_CustomerUser FOREIGN KEY (CustomerUserId) REFERENCES [User](UserId),
    CONSTRAINT FK_Order_StaffUser FOREIGN KEY (StaffUserId) REFERENCES [User](UserId),
    CONSTRAINT FK_Order_Table FOREIGN KEY (TableId) REFERENCES RestaurantTables(TableId),
    CONSTRAINT FK_Order_Reservation FOREIGN KEY (ReservationId) REFERENCES Reservation(ReservationId),
    CONSTRAINT FK_Order_OrderStatus FOREIGN KEY (OrderStatusId) REFERENCES OrderStatus(OrderStatusId),
    CONSTRAINT CK_Order_TotalPrice_NonNegative CHECK (TotalPrice >= 0)
);
GO

CREATE TABLE OrderDetail (
    OrderDetailId INT PRIMARY KEY IDENTITY(1,1),
    OrderId INT NOT NULL,
    ProductId INT NOT NULL,
    Quantity INT NOT NULL,
    UnitPrice DECIMAL(10, 2) NOT NULL,
    Subtotal DECIMAL(10, 2) NOT NULL,
    CONSTRAINT FK_OrderDetail_Order FOREIGN KEY (OrderId) REFERENCES [Order](OrderId),
    CONSTRAINT FK_OrderDetail_Product FOREIGN KEY (ProductId) REFERENCES Product(ProductId),
    CONSTRAINT CK_OrderDetail_Quantity_Positive CHECK (Quantity > 0),
    CONSTRAINT CK_OrderDetail_UnitPrice_NonNegative CHECK (UnitPrice >= 0),
    CONSTRAINT CK_OrderDetail_Subtotal_NonNegative CHECK (Subtotal >= 0)
);
GO

CREATE TABLE PaymentMethod (
    MethodId INT PRIMARY KEY IDENTITY(1,1),
    MethodName NVARCHAR(50) UNIQUE NOT NULL,
    Description NVARCHAR(MAX) NULL
);
GO

CREATE TABLE Payment (
    PaymentId INT PRIMARY KEY IDENTITY(1,1),
    PaymentAmount DECIMAL(10, 2) NOT NULL,
    MethodId INT NOT NULL,
    PaymentStatus NVARCHAR(50) NOT NULL DEFAULT N'Đang chờ',
    TransactionCode NVARCHAR(255) NULL,
    PaymentDate DATETIME NOT NULL DEFAULT GETDATE(),
    PaidAt DATETIME NULL,
    OrderId INT NOT NULL,
    CONSTRAINT FK_Payment_Method FOREIGN KEY (MethodId) REFERENCES PaymentMethod(MethodId),
    CONSTRAINT FK_Payment_Order FOREIGN KEY (OrderId) REFERENCES [Order](OrderId),
    CONSTRAINT CK_Payment_Amount_NonNegative CHECK (PaymentAmount >= 0)
);
GO

-- =========================
-- 7. Notification
-- =========================

CREATE TABLE [Notification] (
    NotificationId INT PRIMARY KEY IDENTITY(1,1),
    UserId INT NULL,
    Title NVARCHAR(255) NOT NULL,
    Content NVARCHAR(MAX) NOT NULL,
    Type NVARCHAR(100) NULL,
    IsRead BIT NOT NULL DEFAULT 0,
    CreatedAt DATETIME NOT NULL DEFAULT GETDATE(),
    CONSTRAINT FK_Notification_User FOREIGN KEY (UserId) REFERENCES [User](UserId)
);
GO

-- =========================
-- 8. Store Location / Map
-- =========================

CREATE TABLE StoreLocation (
    StoreLocationId INT PRIMARY KEY IDENTITY(1,1),
    StoreName NVARCHAR(255) NOT NULL,
    Address NVARCHAR(MAX) NOT NULL,
    PhoneNumber NVARCHAR(20) NULL,
    OpeningHours NVARCHAR(255) NULL,
    Latitude FLOAT NOT NULL,
    Longitude FLOAT NOT NULL
);
GO

-- =========================
-- 9. Chat
-- =========================

CREATE TABLE [Conversation] (
    ConversationId INT PRIMARY KEY IDENTITY(1,1),
    CustomerUserId INT NOT NULL,
    StaffUserId INT NULL,
    CreatedAt DATETIME NOT NULL DEFAULT GETDATE(),
    UpdatedAt DATETIME NULL,
    CONSTRAINT FK_Conversation_Customer FOREIGN KEY (CustomerUserId) REFERENCES [User](UserId),
    CONSTRAINT FK_Conversation_Staff FOREIGN KEY (StaffUserId) REFERENCES [User](UserId)
);
GO

CREATE TABLE [Message] (
    MessageId INT PRIMARY KEY IDENTITY(1,1),
    ConversationId INT NOT NULL,
    SenderUserId INT NOT NULL,
    Content NVARCHAR(MAX) NOT NULL,
    SentAt DATETIME NOT NULL DEFAULT GETDATE(),
    IsRead BIT NOT NULL DEFAULT 0,
    CONSTRAINT FK_Message_Conversation FOREIGN KEY (ConversationId) REFERENCES [Conversation](ConversationId),
    CONSTRAINT FK_Message_Sender FOREIGN KEY (SenderUserId) REFERENCES [User](UserId)
);
GO

-- =========================
-- 10. Seed Data
-- =========================

INSERT INTO [Role] (RoleName, Description) VALUES
(N'Admin', N'Quản trị viên hệ thống'),
(N'Staff', N'Nhân viên quán'),
(N'Customer', N'Khách hàng dùng ứng dụng mobile');
GO

INSERT INTO TableStatus (StatusName, Description) VALUES
(N'Trống', N'Bàn đang trống và có thể đặt'),
(N'Đã đặt', N'Bàn đã được đặt trước'),
(N'Đang sử dụng', N'Bàn đang có khách sử dụng'),
(N'Bảo trì', N'Bàn tạm ngưng sử dụng');
GO

INSERT INTO ReservationStatus (StatusName, Description) VALUES
(N'Đang chờ', N'Đặt chỗ đang chờ xác nhận'),
(N'Đã xác nhận', N'Đặt chỗ đã được xác nhận'),
(N'Đã hủy', N'Đặt chỗ đã bị hủy'),
(N'Hoàn thành', N'Khách đã đến và hoàn tất đặt chỗ'),
(N'Không đến', N'Khách không đến theo lịch đặt');
GO

INSERT INTO OrderStatus (OrderStatusName, Description) VALUES
(N'Đang chờ', N'Đơn hàng mới tạo, đang chờ xử lý'),
(N'Đang chuẩn bị', N'Đơn hàng đang được chuẩn bị'),
(N'Hoàn thành', N'Đơn hàng đã hoàn thành'),
(N'Đã hủy', N'Đơn hàng đã bị hủy');
GO

INSERT INTO PaymentMethod (MethodName, Description) VALUES
(N'Tiền mặt', N'Thanh toán bằng tiền mặt tại quán'),
(N'Thẻ tín dụng', N'Thanh toán bằng thẻ tín dụng'),
(N'Ví điện tử', N'Thanh toán qua ví điện tử mô phỏng'),
(N'Chuyển khoản ngân hàng', N'Thanh toán bằng chuyển khoản ngân hàng');
GO

INSERT INTO Gender (GenderName, Description) VALUES
(N'Đực', N'Giới tính đực'),
(N'Cái', N'Giới tính cái');
GO

INSERT INTO CatStatus (StatusName, Description) VALUES
(N'Đang làm việc', N'Mèo đang có sẵn để tương tác tại quán'),
(N'Bị bệnh', N'Mèo đang trong tình trạng sức khỏe không tốt'),
(N'Xin nghỉ', N'Mèo tạm thời không có sẵn để tương tác');
GO

INSERT INTO Category (Name, Description) VALUES
(N'Thức uống', N'Các loại đồ uống giải khát.'),
(N'Thức ăn cho mèo', N'Thức ăn và đồ ăn vặt dành cho mèo.');
GO

INSERT INTO RestaurantTables (TableName, Capacity, Area, Description, TableStatusId) VALUES
(N'A1', 2, N'Khu A', N'Bàn A1 gần khu mèo', 1),
(N'A2', 2, N'Khu A', N'Bàn A2 gần khu mèo', 1),
(N'A3', 2, N'Khu A', N'Bàn A3 gần khu mèo', 1),
(N'A4', 4, N'Khu A', N'Bàn A4 cho nhóm nhỏ', 1),
(N'A5', 4, N'Khu A', N'Bàn A5 cho nhóm nhỏ', 1),
(N'B1', 4, N'Khu B', N'Bàn B1 khu cửa sổ', 1),
(N'B2', 4, N'Khu B', N'Bàn B2 khu cửa sổ', 1),
(N'B3', 6, N'Khu B', N'Bàn B3 cho nhóm đông', 1),
(N'B4', 6, N'Khu B', N'Bàn B4 cho nhóm đông', 1),
(N'B5', 6, N'Khu B', N'Bàn B5 cho nhóm đông', 1);
GO

INSERT INTO StoreLocation (StoreName, Address, PhoneNumber, OpeningHours, Latitude, Longitude) VALUES
(N'Loaf''NCatting Cat Café', N'123 Nguyễn Văn Linh, Quận 7, TP. Hồ Chí Minh', N'0909 123 456', N'08:00 - 21:00', 10.729000, 106.721000);
GO

INSERT INTO Product (Name, Description, Price, DiscountPrice, UnitInStock, Picture, CategoryId, IsAvailable) VALUES
(N'Bạc Xỉu', N'Thức uống kết hợp cà phê và sữa đặc, nhiều sữa ít cà phê.', 28000.00, NULL, 80, N'/Images/Beverages/bacxiu.jpg', 1, 1),
(N'Bánh mì thịt người', N'Món ăn đặc biệt, hương vị độc đáo và gây tò mò.', 45000.00, NULL, 30, N'/Images/Beverages/banhmithinguoi.jpg', 1, 1),
(N'Cacao nóng', N'Cacao nóng đậm đà, ấm áp.', 35000.00, NULL, 70, N'/Images/Beverages/cacaonong.jpg', 1, 1),
(N'Cà phê đá', N'Cà phê đen đá truyền thống Việt Nam.', 25000.00, NULL, 90, N'/Images/Beverages/cafeda.jpg', 1, 1),
(N'Cà phê đen', N'Cà phê đen nguyên chất.', 25000.00, NULL, 100, N'/Images/Beverages/cafeden.jpg', 1, 1),
(N'Cà phê sữa', N'Cà phê truyền thống pha với sữa đặc.', 30000.00, NULL, 85, N'/Images/Beverages/cafesua.jpg', 1, 1),
(N'Hạt cà phê rang', N'Hạt cà phê rang thơm dùng để pha chế tại quán.', 55000.00, NULL, 40, N'/Images/Beverages/hatcaphe.jpg', 1, 1),
(N'Cappuccino', N'Cà phê Espresso với sữa nóng và bọt sữa dày.', 40000.00, NULL, 75, N'/Images/Beverages/cappuchino.jpg', 1, 1),
(N'Chocolate đá xay', N'Đồ uống chocolate đá xay mát lạnh.', 42000.00, NULL, 60, N'/Images/Beverages/chocolatedaxay.jpg', 1, 1),
(N'Latte', N'Cà phê pha sữa tươi, có lớp bọt sữa.', 40000.00, NULL, 80, N'/Images/Beverages/latte.jpg', 1, 1),
(N'Matcha', N'Bột trà xanh Matcha nguyên chất.', 38000.00, NULL, 70, N'/Images/Beverages/matcha.jpg', 1, 1),
(N'Matcha nguyên chất', N'Matcha xanh đậm vị, dành cho khách thích vị trà rõ hơn.', 39000.00, NULL, 70, N'/Images/Beverages/matcha.png', 1, 1),
(N'Ly Matcha đặc biệt', N'Ly matcha signature của quán, vị trà xanh béo nhẹ.', 52000.00, NULL, 50, N'/Images/Beverages/LyMatchaBanner.png', 1, 1),
(N'Matcha đá xay', N'Đồ uống trà xanh đá xay mát lạnh.', 45000.00, NULL, 65, N'/Images/Beverages/matchadaxay.jpg', 1, 1),
(N'Matcha Latte', N'Latte trà xanh thơm ngon và béo ngậy.', 40000.00, NULL, 70, N'/Images/Beverages/matchalatte.jpg', 1, 1),
(N'Nước cam', N'Nước cam tươi vắt nguyên chất.', 35000.00, NULL, 90, N'/Images/Beverages/nuoccam.jpg', 1, 1),
(N'Nước ép cà rốt', N'Nước ép cà rốt bổ dưỡng.', 35000.00, NULL, 60, N'/Images/Beverages/nuocupcarot.jpg', 1, 1),
(N'Nước ép dưa hấu', N'Nước ép dưa hấu tươi ngon, giải nhiệt.', 35000.00, NULL, 70, N'/Images/Beverages/nuocepduahau.jpg', 1, 1),
(N'Nước ép ổi', N'Nước ép ổi thanh mát, giàu vitamin.', 35000.00, NULL, 65, N'/Images/Beverages/nuocepoi.jpg', 1, 1),
(N'Nước ép thơm', N'Nước ép dứa tươi mát.', 35000.00, NULL, 70, N'/Images/Beverages/nuocepthom.jpg', 1, 1),
(N'Sinh tố bơ', N'Sinh tố bơ tươi béo ngậy.', 48000.00, NULL, 50, N'/Images/Beverages/sinhtobo.jpg', 1, 1),
(N'Sinh tố dâu', N'Sinh tố dâu tây chua ngọt.', 48000.00, NULL, 55, N'/Images/Beverages/sinhtodau.jpg', 1, 1),
(N'Sinh tố xoài', N'Sinh tố xoài tươi mát và thơm lừng.', 48000.00, NULL, 60, N'/Images/Beverages/sinhtoxoai.jpg', 1, 1),
(N'Trà chanh mật ong', N'Trà chanh kết hợp mật ong dịu ngọt.', 30000.00, NULL, 80, N'/Images/Beverages/trachanhmatong.jpg', 1, 1),
(N'Trà đào cam sả', N'Trà đào thơm mát hương cam và sả.', 38000.00, NULL, 75, N'/Images/Beverages/tradaocamsa.jpg', 1, 1),
(N'Trà hạt sen', N'Trà hạt sen bùi bùi, tốt cho sức khỏe.', 30000.00, NULL, 70, N'/Images/Beverages/trahatsen.jpg', 1, 1),
(N'Trà hoa cúc', N'Trà hoa cúc thanh nhiệt, thơm dịu.', 30000.00, NULL, 70, N'/Images/Beverages/trahoacuc.jpg', 1, 1),
(N'Trà lài', N'Trà lài thơm dịu, thanh lọc.', 30000.00, NULL, 70, N'/Images/Beverages/tralai.jpg', 1, 1),
(N'Trà ô long', N'Trà ô long đậm đà, hương vị đặc trưng.', 32000.00, NULL, 70, N'/Images/Beverages/traolong.jpg', 1, 1),
(N'Trà sen', N'Trà sen thơm ngát, thư giãn.', 32000.00, NULL, 60, N'/Images/Beverages/trasen.jpg', 1, 1),
(N'Trà sữa Matcha', N'Trà sữa hương vị trà xanh Matcha.', 45000.00, NULL, 80, N'/Images/Beverages/trasuamatcha.jpg', 1, 1),
(N'Trà sữa Thái', N'Trà sữa Thái Lan với hương vị đặc trưng.', 45000.00, NULL, 85, N'/Images/Beverages/trasuathai.jpg', 1, 1),
(N'Trà sữa trân châu', N'Trà sữa ngọt ngào với trân châu dai giòn.', 45000.00, NULL, 95, N'/Images/Beverages/trasuatrantrau.jpg', 1, 1),
(N'Trà tắc', N'Trà tắc chua ngọt giải khát.', 30000.00, NULL, 80, N'/Images/Beverages/tratac.jpg', 1, 1),
(N'Pate Royal Canin', N'Pate dinh dưỡng cho mèo.', 50000.00, NULL, 200, N'/Images/CatFood/royal-canin.jpg', 2, 1),
(N'Hạt Whiskas', N'Thức ăn hạt khô vị cá ngừ.', 120000.00, NULL, 150, N'/Images/CatFood/whiskas.jpg', 2, 1),
(N'Snack Kit Kat cho mèo', N'Snack thưởng vị gà cho mèo.', 30000.00, NULL, 300, N'/Images/CatFood/kitcat.jpg', 2, 1),
(N'Thức ăn ướt Me-O', N'Thức ăn ướt hỗn hợp cho mèo.', 45000.00, NULL, 180, N'/Images/CatFood/Me-O.jpg', 2, 1),
(N'Sữa cho mèo con', N'Sữa đặc biệt dành cho mèo con.', 60000.00, NULL, 100, N'/Images/CatFood/kitty-milk.jpg', 2, 1),
(N'Thịt gà sấy khô', N'Thịt gà sấy khô tự nhiên cho mèo.', 75000.00, NULL, 120, N'/Images/CatFood/dried-chicken.jpg', 2, 1),
(N'Cá ngừ hấp', N'Cá ngừ tươi hấp chín cho mèo.', 90000.00, NULL, 80, N'/Images/CatFood/tuna.jpg', 2, 1),
(N'Thức ăn hạt SmartHeart', N'Thức ăn hạt dành cho mèo trưởng thành.', 110000.00, NULL, 130, N'/Images/CatFood/smartheart.jpg', 2, 1),
(N'Viên dinh dưỡng Hairball', N'Viên dinh dưỡng hỗ trợ tiêu búi lông.', 85000.00, NULL, 90, N'/Images/CatFood/hairball.jpg', 2, 1),
(N'Thức ăn hạt Balance', N'Thức ăn hạt tổng hợp cao cấp cho mèo.', 150000.00, NULL, 70, N'/Images/CatFood/balance.jpg', 2, 1);
GO

INSERT INTO Cat (Name, Age, GenderId, Breed, Picture, Description, FriendlinessRating, CutenessRating, PlayfulnessRating, StatusId) VALUES
(N'Ui Ai', 2, 1, N'Mèo UiAi', N'/Images/Cats/Uiai.jpg', N'U Uiiai Uiiai', 5, 4, 5, 1),
(N'HUH', 3, 2, N'HUH', N'/Images/Cats/Huh.jpg', N'HUH', 4, 2, 5, 1),
(N'Morgana', 1, 1, N'Persona', N'/Images/Cats/morgana.jpg', N'Wagahai wa neko de aru', 3, 3, 5, 1),
(N'Beerus', 4, 2, N'Mèo Ai Cập', N'/Images/Cats/beerus.jpg', N'Thông minh và tò mò, thích khám phá mọi ngóc ngách.', 4, 5, 3, 1),
(N'Brian', 5, 1, N'Mèo Mướp', N'/Images/Cats/cute.jpg', N'Trầm tính và thích ngủ. Một người bạn đồng hành yên tĩnh lịch lãm.', 3, 5, 2, 1),
(N'Lily', 12, 2, N'Mèo Mướp', N'/Images/Cats/Lily.jpg', N'Dễ thương nhưng cũng dễ quạu, may thì ngoan, không thì cào', 3, 4, 5, 1),
(N'Max', 5, 1, N'Mèo Mướp', N'/Images/Cats/stopit.jpg', N'Hiền loàn ngoan ngoãn nhưng nhây tuyệt đối.', 5, 2, 5, 1),
(N'Jynx', 5, 2, N'Mèo Đen', N'/Images/Cats/Jynx.jpg', N'Năng động, hoạt bát, quậy nát quán.', 2, 3, 5, 1),
(N'Tom', 10, 1, N'Mèo Hoạt Hình', N'/Images/Cats/Tom.jpg', N'Huyền thoại điện ảnh, danh tiếng khắp vùng, vẫn không bắt được con chuột Jerry.', 5, 2, 5, 1),
(N'Nala', 2, 2, N'Mèo Trắng', N'/Images/Cats/Snow.jpg', N'Dễ thương, hiền lành từ tốn, rất được xoa và ôm ấp.', 5, 5, 3, 1),
(N'Tiger', 4, 1, N'Mèo Mướp', N'/Images/Cats/Slep.jpg', N'Ngủ suốt ngày suốt đêm.', 3, 5, 1, 1),
(N'Toikhi', 3, 2, N'Mèo Mướp', N'/Images/Cats/ToiNhin.jpg', N'Tôi khi nhìn con mèo', 5, 5, 4, 1),
(N'Maxwell', 5, 1, N'Mèo Anh Lông Ngắn', N'/Images/Cats/Maxwell.jpg', N'Một quý mèo lịch lãm.', 5, 5, 5, 1),
(N'Chan', 6, 2, N'Mèo Cam', N'/Images/Cats/yourphonelinging.jpg', N'your phone linging, your phonneee linging', 2, 3, 5, 1),
(N'Charlotte', 2, 2, N'Mèo Tam Thể', N'/Images/Cats/Vineboom.jpg', N'Tính cách hiền hòa và dễ gần, bị cái nó hay đánh giá bạn.', 4, 4, 4, 1),
(N'Fresh', 1, 1, N'Mèo Mướp', N'/Images/Cats/fresh.jpg', N'Nhỏ nhắn, nhanh nhẹn và luôn tò mò với đồ chơi mới.', 4, 4, 5, 1),
(N'Look', 3, 2, N'Mèo Trắng', N'/Images/Cats/Look.jpg', N'Ánh nhìn rất có chính kiến, thích quan sát mọi người từ xa.', 3, 5, 3, 1),
(N'Lookie', 2, 1, N'Mèo Mướp', N'/Images/Cats/Look2.jpg', N'Hay nghiêng đầu nhìn khách, thân thiện khi đã quen mùi.', 4, 4, 4, 1),
(N'Me When', 4, 1, N'Mèo Biểu Cảm', N'/Images/Cats/MeWhen.jpg', N'Gương mặt nhiều cảm xúc, rất hợp để làm linh vật của quán.', 4, 5, 4, 1),
(N'Scritch', 2, 2, N'Mèo Lông Ngắn', N'/Images/Cats/Scritch.jpg', N'Cực kỳ thích được gãi cằm và nằm cạnh khách quen.', 5, 5, 3, 1),
(N'Sissi', 3, 2, N'Mèo Công Chúa', N'/Images/Cats/Sissi.jpg', N'Điềm đạm, sang chảnh nhẹ, thích chỗ ngồi ấm và yên tĩnh.', 4, 5, 2, 1),
(N'Two', 2, 1, N'Mèo Mướp', N'/Images/Cats/Two.jpg', N'Luôn xuất hiện như có hai chế độ: ngủ ngoan và chạy rất nhanh.', 4, 4, 5, 1),
(N'White', 3, 2, N'Mèo Trắng', N'/Images/Cats/White.jpg', N'Bộ lông trắng nổi bật, hiền và rất thích nằm gần cửa sổ.', 5, 5, 3, 1);
GO
