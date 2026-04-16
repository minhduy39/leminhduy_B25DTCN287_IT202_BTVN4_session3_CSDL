-- BTVN4
/*
1. Phân tích và đưa ra giải pháp
- Giải pháp 1: Soft Delete (Xóa mềm):
Sử dụng cột IsDeleted đã có sẵn trong cấu trúc bảng. Thay vì xóa dòng, chúng ta chỉ cập nhật trạng thái IsDeleted = 1
- Giải pháp 2: Data Archiving (Lưu trữ lịch sử - Đề xuất ưu tiên):
Di chuyển toàn bộ các đơn hàng đã bị hủy (Canceled) sang một bảng lưu trữ riêng (ví dụ: ORDERS_HISTORY hoặc ORDERS_ARCHIVE). Sau đó xóa chúng khỏi bảng ORDERS chính.

2. So sánh và lựa chọn
- Giải phóng ổ cứng: Giải pháp Soft Delete thì không giải phóng ổ cứng, dữ liệu vẫn nằm nguyên trong bảng chính còn 
giải pháp Data Archiving thì có và làm cho bảng chính nhẹ hơn, giảm dung lượng file DB
- Tốc độ truy vấn: Soft Delete cải thiện ít còn Data Archiving được cải thiện tối đa 
- Tính toàn vẹn kế toán: Cả 2 đều rất tốt dữ liệu nằm tập trung hoặc cấp vào kho riêng
- Độ phức tạp: Soft Delete có độ phức tạp thấp hơn khi chỉ cần UPDATE còn Data Archiving cần INSERT INTO ... SELECT rồi DELETE

Chốt giải pháp: Với bối cảnh siêu thị có hàng trăm ngàn đơn hàng hủy gây chậm hệ thống, ta nên chọn Giải pháp 2: Data Archiving.
Phương pháp này giúp bảng ORDERS vận hành cực nhanh cho việc bán hàng hằng ngày, trong khi kế toán vẫn có thể đối soát ở bảng Archive khi cần.
*/

-- 1. Tạo bảng lưu trữ
CREATE TABLE ORDERS_ARCHIVE (
    OrderID INT PRIMARY KEY, 
    CustomerName VARCHAR(100),
    OrderDate DATETIME,
    TotalAmount DECIMAL(18, 2),
    Status VARCHAR(20),
    IsDeleted BIT DEFAULT 0
);

-- 2. Chuyển dữ liệu rác sang kho lưu trữ
INSERT INTO ORDERS_ARCHIVE (OrderID, CustomerName, OrderDate, TotalAmount, Status, IsDeleted)
SELECT 
    OrderID, 
    CustomerName, 
    OrderDate, 
    TotalAmount, 
    Status, 
    IsDeleted
FROM ORDERS
WHERE Status = 'Canceled';

-- 3. Xóa dữ liệu tại bảng chính
DELETE FROM ORDERS 
WHERE Status = 'Canceled';