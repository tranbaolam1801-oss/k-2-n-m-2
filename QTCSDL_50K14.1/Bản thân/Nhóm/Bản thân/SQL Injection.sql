CREATE TABLE TAIKHOAN
(
    USERNAME VARCHAR(50) PRIMARY KEY,
    PASSWORD_HASH VARBINARY(64) NOT NULL,
    MANV CHAR(6) NULL,
    ROLE_NAME VARCHAR(50) NOT NULL,
    IS_ACTIVE BIT DEFAULT 1,

    CONSTRAINT FK_TAIKHOAN_NV 
    FOREIGN KEY (MANV) REFERENCES NHANVIEN(MANV)
)
-- 1. Khởi tạo Role dành riêng cho các nghiệp vụ ứng dụng
CREATE ROLE App_Sales_Role;
GO
-- 2. Thực thi phương pháp 4 & 6: Vô hiệu hóa quyền thao tác trực tiếp trên các bảng nhạy cảm
-- Đảm bảo tin tặc không thể sử dụng lệnh SELECT/DELETE/UPDATE trực tiếp trên bảng
DENY SELECT, INSERT, UPDATE, DELETE ON NHANVIEN TO App_Sales_Role
DENY SELECT, INSERT, UPDATE, DELETE ON KHACHHANG TO App_Sales_Role
DENY SELECT, INSERT, UPDATE, DELETE ON BANGGIA TO App_Sales_Role
----
CREATE PROCEDURE sp_SecureLogin
    @Username NVARCHAR(50),
    @Password NVARCHAR(50)
AS
BEGIN
    SET NOCOUNT ON

    -- Kiểm soát độ dài đầu vào để chặn Buffer Overflow/Injection dài
    IF LEN(@Username) > 50 OR LEN(@Password) > 50
    BEGIN
        RAISERROR(N'Dữ liệu vượt quá độ dài cho phép!', 16, 1)
        RETURN;
    END

    BEGIN TRY
        -- Xác thực bằng cách băm mật khẩu đầu vào và so sánh với giá trị trong DB
        -- Lưu ý: Trong thực tế, có thể kết hợp thêm SALT để tăng cường tính chống phá mã.
        SELECT TK.USERNAME, TK.ROLE_NAME, NV.TEN_NV
        FROM TAIKHOAN TK
        LEFT JOIN NHANVIEN NV ON TK.MANV = NV.MANV
        WHERE TK.USERNAME = @Username
          AND TK.PASSWORD_HASH = HASHBYTES('SHA2_256', @Password)
          AND TK.IS_ACTIVE = 1
    END TRY
    BEGIN CATCH
        -- Che giấu lỗi hệ thống để tránh bị khai thác Error-Based SQLi
        PRINT N'Hệ thống hiện đang bận, vui lòng thử lại sau.'
    END CATCH
END
GO
GO
----
CREATE PROCEDURE sp_SearchNhanVien @TenNV NVARCHAR(50)
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @sql NVARCHAR(MAX)

    -- Sử dụng tham số @Ten để truyền dữ liệu an toàn
    -- Tránh việc cộng chuỗi trực tiếp khiến câu lệnh bị thay đổi cấu trúc
    SET @sql = N'
        SELECT MANV, TEN_NV, SDT_NV
        FROM NHANVIEN
        WHERE TEN_NV LIKE @Ten'

    EXEC sp_executesql @sql,
        N'@Ten NVARCHAR(50)', 
        @Ten = N'%' + @TenNV + '%'
END
GO
GO
---
-- Cấp quyền thực thi các Procedure, ứng dụng vẫn không thể nhìn thấy dữ liệu trong bảng
GRANT EXECUTE ON sp_SecureLogin TO App_Sales_Role;
GRANT EXECUTE ON sp_SearchNhanVien TO App_Sales_Role;
