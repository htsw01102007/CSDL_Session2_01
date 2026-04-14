-- Vấn đề 1: Sai lệch tiền bạc (Nằm ở DECIMAL(18, 2))

-- Tại sao sai: DECIMAL(18, 2) chỉ lưu trữ 2 chữ số thập phân.
-- Điều này rất tốt cho việc hiển thị hóa đơn cuối cùng, nhưng lại
-- cực kỳ rủi ro khi lưu trữ giá gốc (Unit Price) trong cơ sở dữ liệu.

-- Lý do: Trong thương mại điện tử, giá tiền liên tục bị tác động bởi
-- các phép toán chia, nhân (ví dụ: Mua 3 tặng 1, áp mã giảm giá 15%,
-- hoặc tính thuế VAT 8%).

-- Ví dụ: Một món hàng giá $10.00, giảm giá 15% sẽ còn $8.50. Nhưng nếu
-- khách mua combo 3 cái giá $10.00? Giá mỗi cái là $3.3333... Nếu hệ
-- thống lưu DECIMAL(18, 2), nó sẽ tự động làm tròn thành $3.33.
-- Khi khách mua 3 cái, tổng tiền tính ra sẽ là $3.33 * 3 = $9.99
-- (Thất thoát 1 cent).

-- Nhân lên với nhiều đơn hàng có áp dụng thuế/mã giảm giá chéo, số tiền
-- thất thoát sẽ lên tới hàng triệu đồng.

-- Cách khắc phục: Tiêu chuẩn kế toán yêu cầu lưu trữ trung gian phải có
-- ít nhất 4 chữ số thập phân để triệt tiêu sai số làm tròn.


-- Vấn đề 2: Lãng phí tài nguyên (Nằm ở VARCHAR(255) và TEXT)

-- Tại sao sai: VARCHAR tiết kiệm dung lượng trên ổ cứng (Disk) vì nó chỉ lưu
-- độ dài thực tế. NHƯNG vấn đề nằm ở bộ nhớ RAM (Memory).

-- Lý do: Khi hệ thống thực hiện các truy vấn phức tạp
-- (như SORT, ORDER BY, GROUP BY để lọc sản phẩm), cơ sở dữ liệu (đặc biệt là MySQL)
-- thường tạo ra các bảng tạm trong bộ nhớ RAM (In-memory temporary tables).
-- Đối với các bảng tạm này, hệ thống sẽ cấp phát RAM dựa trên kích thước tối đa
-- được khai báo.

-- Nếu khai báo VARCHAR(255), dù tên sản phẩm chỉ dài 10 ký tự, RAM vẫn sẽ
-- phải chiếm đủ 255 bytes (hoặc lên tới ~1000 bytes nếu dùng bảng mã utf8mb4)
-- cho mỗi dòng. Tải 100.000 sản phẩm lên, RAM sẽ bị phình to và báo đầy ngay lập tức.

-- Thêm nữa, kiểu TEXT ở cột Description là một kiểu dữ liệu siêu lớn (LOB).
-- Việc lạm dụng TEXT khi không cần thiết cũng làm giảm hiệu suất truy vấn
-- nghiêm trọng.

CREATE TABLE PRODUCTS (
    ID INT PRIMARY KEY,
    ProductName VARCHAR(100), 
    Price DECIMAL(18, 4),     
    Description VARCHAR(1000) 
);