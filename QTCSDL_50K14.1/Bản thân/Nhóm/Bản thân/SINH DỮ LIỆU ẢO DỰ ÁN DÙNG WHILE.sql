SET NOCOUNT ON;
GO

-- =============================================
-- 1. NHACUNGCAP
-- =============================================
CREATE OR ALTER PROC usp_dump_NHACUNGCAP @sodong INT
AS
BEGIN
    DECLARE @i INT = 1
    DECLARE @offset INT = ISNULL((SELECT MAX(CAST(RIGHT(MA_NCC, 5) AS INT)) FROM NHACUNGCAP), 0)
    
    DECLARE @TBL_TENNCC TABLE (TENNCC NVARCHAR(100))
    INSERT INTO @TBL_TENNCC VALUES 
    (N'Minh Phát'), (N'Hoàng Long'), (N'An Khang'), (N'Phúc Lộc'), (N'Thành Công'),
    (N'Đại Phát'), (N'Hưng Thịnh'), (N'Bảo Tín'), (N'Gia Phát'), (N'Tân Tiến'),
    (N'Thịnh Vượng'), (N'An Phú'), (N'Triều Phát'), (N'Ngọc Hà'), (N'Kim Long')

    DECLARE @TBL_DIACHI TABLE (DIACHI NVARCHAR(200))
    INSERT INTO @TBL_DIACHI VALUES 
    (N'Đà Nẵng'), (N'Hà Nội'), (N'Hồ Chí Minh'), (N'Hải Phòng'), (N'Cần Thơ'),
    (N'Quảng Nam'), (N'Huế'), (N'Bình Dương'), (N'Đồng Nai'), (N'Nha Trang')

    DECLARE @ten NVARCHAR(100), @diachi NVARCHAR(200), @sdt CHAR(10), @stk VARCHAR(20)

    WHILE @i <= @sodong
    BEGIN
        SELECT TOP 1 @ten = TENNCC FROM @TBL_TENNCC ORDER BY NEWID()
        SET @ten = @ten + N' ' + CAST((@offset + @i) AS NVARCHAR)
        
        SELECT TOP 1 @diachi = DIACHI FROM @TBL_DIACHI ORDER BY NEWID()
        
        SET @sdt = '0' + RIGHT('000000000' + CAST(ABS(CHECKSUM(NEWID())) % 1000000000 AS VARCHAR), 9)
        SET @stk = CAST(ABS(CHECKSUM(NEWID())) % 1000000000000 AS VARCHAR)

        INSERT INTO NHACUNGCAP (MA_NCC, TENNCC, DIACHI_NCC, SDT_NCC, STK_NCC)
        VALUES (
            'NCC' + RIGHT('00000' + CAST((@offset + @i) AS VARCHAR), 5),
            @ten, @diachi, @sdt, @stk
        )
        SET @i += 1
    END
END
GO

-- =============================================
-- 2. LOAI_SANPHAM
-- =============================================
CREATE OR ALTER PROC usp_dump_LOAI_SANPHAM @sodong INT
AS
BEGIN
    DECLARE @i INT = 1
    DECLARE @offset INT = ISNULL((SELECT MAX(CAST(RIGHT(MALOAISP, 3) AS INT)) FROM LOAI_SANPHAM), 0)

    DECLARE @TBL_TEN TABLE (ten NVARCHAR(100))
    INSERT INTO @TBL_TEN VALUES
    (N'Áo thun'), (N'Áo sơ mi'), (N'Áo khoác'), (N'Quần jean'), (N'Quần tây'),
    (N'Chân váy'), (N'Đầm'), (N'Giày thể thao'), (N'Giày công sở'), (N'Đồ bộ'),
    (N'Đồ ngủ'), (N'Phụ kiện')

    DECLARE @ten NVARCHAR(100)

    WHILE @i <= @sodong
    BEGIN
        SELECT TOP 1 @ten = ten FROM @TBL_TEN ORDER BY NEWID()

        INSERT INTO LOAI_SANPHAM (MALOAISP, TENLOAISP)
        VALUES (
            'LSP' + RIGHT('000' + CAST((@offset + @i) AS VARCHAR), 3),
            @ten + N' ' + CAST((@offset + @i) AS NVARCHAR)
        )
        SET @i += 1
    END
END
GO

-- =============================================
-- 3. DANHMUC_MAU
-- =============================================
CREATE OR ALTER PROC usp_dump_MAU @sodong INT
AS
BEGIN
    DECLARE @i INT = 1
    DECLARE @offset INT = ISNULL((SELECT MAX(CAST(RIGHT(MA_MAU, 3) AS INT)) FROM DANHMUC_MAU), 0)

    DECLARE @TBL TABLE (ten NVARCHAR(50))
    INSERT INTO @TBL VALUES
    (N'Đỏ'), (N'Xanh'), (N'Vàng'), (N'Trắng'), (N'Đen'), (N'Hồng'), 
    (N'Tím'), (N'Nâu'), (N'Xám'), (N'Be'), (N'Cam'), (N'Xanh navy')

    DECLARE @ten NVARCHAR(50)

    WHILE @i <= @sodong
    BEGIN
        SELECT TOP 1 @ten = ten FROM @TBL ORDER BY NEWID()

        INSERT INTO DANHMUC_MAU (MA_MAU, TEN_MAU)
        VALUES (
            'M' + RIGHT('000' + CAST((@offset + @i) AS VARCHAR), 3),
            @ten + N' ' + CAST((@offset + @i) AS NVARCHAR)
        )
        SET @i += 1
    END
END
GO

-- =============================================
-- 4. DANHMUC_SIZE
-- =============================================
CREATE OR ALTER PROC usp_dump_SIZE @sodong INT
AS
BEGIN
    DECLARE @i INT = 1
    DECLARE @offset INT = ISNULL((SELECT MAX(CAST(RIGHT(MA_SIZE, 3) AS INT)) FROM DANHMUC_SIZE), 0)
    
    DECLARE @TBL TABLE (ten NVARCHAR(10))
    INSERT INTO @TBL VALUES (N'XS'), (N'S'), (N'M'), (N'L'), (N'XL'), (N'XXL'), (N'28'), (N'29'), (N'30'), (N'31')
    
    DECLARE @ten NVARCHAR(10)

    WHILE @i <= @sodong
    BEGIN
        SELECT TOP 1 @ten = ten FROM @TBL ORDER BY NEWID()

        INSERT INTO DANHMUC_SIZE (MA_SIZE, TEN_SIZE)
        VALUES (
            'S' + RIGHT('000' + CAST((@offset + @i) AS VARCHAR), 3),
            @ten + N' - ' + CAST((@offset + @i) AS VARCHAR)
        )
        SET @i += 1
    END
END
GO

-- =============================================
-- 5. NHANVIEN
-- =============================================
CREATE OR ALTER PROC usp_dump_NHANVIEN @sodong INT
AS
BEGIN
    DECLARE @i INT = 1
    DECLARE @offset INT = ISNULL((SELECT MAX(CAST(RIGHT(MANV, 4) AS INT)) FROM NHANVIEN), 0)

    DECLARE @TBL_TEN TABLE (ten NVARCHAR(100))
    INSERT INTO @TBL_TEN VALUES
    (N'Nguyễn Văn A'), (N'Trần Văn B'), (N'Lê Văn C'), (N'Phạm Văn D'), (N'Võ Văn E'),
    (N'Đặng Văn F'), (N'Nguyễn Thị G'), (N'Trần Thị H'), (N'Lê Thị I'), (N'Phạm Thị K')

    DECLARE @ten NVARCHAR(100), @sdt CHAR(10)

    WHILE @i <= @sodong
    BEGIN
        SELECT TOP 1 @ten = ten FROM @TBL_TEN ORDER BY NEWID()
        SET @sdt = '0' + RIGHT('000000000' + CAST(ABS(CHECKSUM(NEWID())) % 1000000000 AS VARCHAR), 9)

        INSERT INTO NHANVIEN (MANV, TEN_NV, SDT_NV, DIACHINV)
        VALUES (
            'NV' + RIGHT('0000' + CAST((@offset + @i) AS VARCHAR), 4),
            @ten + N' ' + CAST((@offset + @i) AS NVARCHAR),
            @sdt,
            CASE WHEN @i % 4 = 0 THEN NULL ELSE N'Địa chỉ NV ' + CAST((@offset + @i) AS NVARCHAR) END
        )
        SET @i += 1
    END
END
GO

-- =============================================
-- 6. KHACHHANG
-- =============================================
CREATE OR ALTER PROC usp_dump_KHACHHANG @sodong INT
AS
BEGIN
    DECLARE @i INT = 1
    DECLARE @offset INT = ISNULL((SELECT MAX(CAST(RIGHT(MAKH, 6) AS INT)) FROM KHACHHANG), 0)
    DECLARE @ten NVARCHAR(100), @sdt CHAR(10)

    WHILE @i <= @sodong
    BEGIN
        SET @ten = N'Khách hàng ' + CAST((@offset + @i) AS NVARCHAR)
        SET @sdt = '0' + RIGHT('000000000' + CAST(ABS(CHECKSUM(NEWID())) % 1000000000 AS VARCHAR), 9)

        INSERT INTO KHACHHANG (MAKH, TENKH, SDT, DIACHIKH)
        VALUES (
            'KH' + RIGHT('000000' + CAST((@offset + @i) AS VARCHAR), 6),
            @ten,
            @sdt,
            CASE WHEN @i % 5 = 0 THEN NULL ELSE N'Địa chỉ KH ' + CAST((@offset + @i) AS NVARCHAR) END
        )
        SET @i += 1
    END
END
GO

-- =============================================
-- 7. SANPHAM
-- =============================================
CREATE OR ALTER PROC usp_dump_SANPHAM @sodong INT
AS
BEGIN
    DECLARE @i INT = 1
    DECLARE @offset INT = ISNULL((SELECT MAX(CAST(RIGHT(MASP, 6) AS INT)) FROM SANPHAM), 0)
    DECLARE @ten NVARCHAR(200)

    WHILE @i <= @sodong
    BEGIN
        SET @ten = N'Sản phẩm ' + CAST((@offset + @i) AS NVARCHAR)

        INSERT INTO SANPHAM (MASP, TENSP, DVT, MALOAISP)
        VALUES (
            'SP' + RIGHT('000000' + CAST((@offset + @i) AS VARCHAR), 6),
            @ten,
            N'Cái',
            (SELECT TOP 1 MALOAISP FROM LOAI_SANPHAM ORDER BY NEWID())
        )
        SET @i += 1
    END
END
GO

-- =============================================
-- 8. SANPHAM_CHITIET (Fixed Infinite Loop)
-- =============================================
CREATE OR ALTER PROC usp_dump_SPCT @sodong INT
AS
BEGIN
    DECLARE @i INT = 1
    DECLARE @offset INT = ISNULL((SELECT MAX(CAST(RIGHT(MASPCT, 8) AS INT)) FROM SANPHAM_CHITIET), 0)
    DECLARE @masp CHAR(8), @mamau CHAR(4), @masize CHAR(4)
    DECLARE @fail_count INT = 0 -- Tránh bị treo máy nếu tổ hợp trùng lặp liên tục

    WHILE @i <= @sodong
    BEGIN
        SELECT TOP 1 @masp = MASP FROM SANPHAM ORDER BY NEWID()
        SELECT TOP 1 @mamau = MA_MAU FROM DANHMUC_MAU ORDER BY NEWID()
        SELECT TOP 1 @masize = MA_SIZE FROM DANHMUC_SIZE ORDER BY NEWID()

        IF NOT EXISTS (SELECT 1 FROM SANPHAM_CHITIET WHERE MASP = @masp AND MA_MAU = @mamau AND MA_SIZE = @masize)
        BEGIN
            INSERT INTO SANPHAM_CHITIET (MASPCT, MASP, MA_MAU, MA_SIZE, SL_TONKHO)
            VALUES (
                'CT' + RIGHT('00000000' + CAST((@offset + @i) AS VARCHAR), 8),
                @masp, @mamau, @masize,
                ABS(CHECKSUM(NEWID())) % 150
            )
            SET @i += 1
            SET @fail_count = 0
        END
        ELSE
        BEGIN
            SET @fail_count += 1
            IF @fail_count > 50 BREAK; -- Thoát vòng lặp an toàn
        END
    END
END
GO

-- =============================================
-- 9. BANGGIA (Fixed Bán > Nhập)
-- =============================================
CREATE OR ALTER PROC usp_dump_BANGGIA @sodong INT
AS
BEGIN
    DECLARE @i INT = 1
    DECLARE @offset INT = ISNULL((SELECT MAX(CAST(RIGHT(MAGIA, 7) AS INT)) FROM BANGGIA), 0)
    DECLARE @nhap DECIMAL(15,2), @ban DECIMAL(15,2)

    WHILE @i <= @sodong
    BEGIN
        -- Đảm bảo logic: Giá nhập < Giá Bán
        SET @nhap = ABS(CHECKSUM(NEWID())) % 80000 + 10000
        SET @ban = @nhap + (ABS(CHECKSUM(NEWID())) % 50000 + 20000)

        INSERT INTO BANGGIA (MAGIA, MASPCT, DONGIA_BAN, DONGIA_NHAP, NGAY_BAT_DAU, NGAY_KET_THUC)
        VALUES (
            'G' + RIGHT('0000000' + CAST((@offset + @i) AS VARCHAR), 7),
            (SELECT TOP 1 MASPCT FROM SANPHAM_CHITIET ORDER BY NEWID()),
            @ban,
            @nhap,
            DATEADD(DAY, -ABS(CHECKSUM(NEWID())) % 1000, GETDATE()),
            NULL
        )
        SET @i += 1
    END
END
GO

-- =============================================
-- 10. HDBAN
-- =============================================
CREATE OR ALTER PROC usp_dump_HDBAN @sodong INT
AS
BEGIN
    DECLARE @i INT = 1
    DECLARE @offset INT = ISNULL((SELECT MAX(CAST(RIGHT(MAHDB, 7) AS INT)) FROM HDBAN), 0)
    DECLARE @tong DECIMAL(15,2), @ck DECIMAL(5,2), @diem INT, @tienkhach DECIMAL(15,2)

    WHILE @i <= @sodong
    BEGIN
        SET @tong = ABS(CHECKSUM(NEWID())) % 1900000 + 100000
        SET @ck = ABS(CHECKSUM(NEWID())) % 20
        SET @diem = CASE WHEN @tong >= 250000 THEN 1 ELSE 0 END
        SET @tienkhach = @tong + (ABS(CHECKSUM(NEWID())) % 200000)

        INSERT INTO HDBAN (MAHDB, MAKH, MANV, NGAYGIO, TONGTIENHANG, CHIETKHAU, DIEM_SUDUNG, TIENKHACHDUA)
        VALUES (
            'HDB' + RIGHT('0000000' + CAST((@offset + @i) AS VARCHAR), 7),
            (SELECT TOP 1 MAKH FROM KHACHHANG ORDER BY NEWID()),
            (SELECT TOP 1 MANV FROM NHANVIEN ORDER BY NEWID()),
            DATEADD(MINUTE, -ABS(CHECKSUM(NEWID())) % 500000, GETDATE()),
            @tong, @ck, @diem, @tienkhach
        )
        SET @i += 1
    END
END
GO

-- =============================================
-- 11. CHITIET_HDBAN (Fixed Infinite Loop)
-- =============================================
CREATE OR ALTER PROC usp_dump_CTHDBAN @sodong INT
AS
BEGIN
    DECLARE @i INT = 1
    DECLARE @mahd CHAR(10), @maspct CHAR(10), @sl INT
    DECLARE @fail_count INT = 0

    WHILE @i <= @sodong
    BEGIN
        SELECT TOP 1 @mahd = MAHDB FROM HDBAN ORDER BY NEWID()
        SELECT TOP 1 @maspct = MASPCT FROM SANPHAM_CHITIET ORDER BY NEWID()
        SET @sl = ABS(CHECKSUM(NEWID())) % 5 + 1

        IF NOT EXISTS (SELECT 1 FROM CHITIET_HDBAN WHERE MAHDB = @mahd AND MASPCT = @maspct)
        BEGIN
            INSERT INTO CHITIET_HDBAN (MAHDB, MASPCT, SOLUONG_BAN)
            VALUES (@mahd, @maspct, @sl)
            
            SET @i += 1
            SET @fail_count = 0
        END
        ELSE
        BEGIN
            SET @fail_count += 1
            IF @fail_count > 50 BREAK;
        END
    END
END
GO

-- =============================================
-- 12. HDNHAP
-- =============================================
CREATE OR ALTER PROC usp_dump_HDNHAP @sodong INT
AS
BEGIN
    DECLARE @i INT = 1
    DECLARE @offset INT = ISNULL((SELECT MAX(CAST(RIGHT(MAHDN, 7) AS INT)) FROM HDNHAP), 0)
    DECLARE @tong DECIMAL(15,2), @ck DECIMAL(5,2)

    WHILE @i <= @sodong
    BEGIN
        SET @tong = ABS(CHECKSUM(NEWID())) % 5000000 + 500000
        SET @ck = ABS(CHECKSUM(NEWID())) % 15

        INSERT INTO HDNHAP (MAHDN, MA_NCC, MANV, NGAYGIO_NK, CHIETKHAU, TONGTIEN)
        VALUES (
            'HDN' + RIGHT('0000000' + CAST((@offset + @i) AS VARCHAR), 7),
            (SELECT TOP 1 MA_NCC FROM NHACUNGCAP ORDER BY NEWID()),
            (SELECT TOP 1 MANV FROM NHANVIEN ORDER BY NEWID()),
            DATEADD(MINUTE, -ABS(CHECKSUM(NEWID())) % 500000, GETDATE()),
            @ck, @tong
        )
        SET @i += 1
    END
END
GO

-- =============================================
-- 13. CHITIET_HDNHAP (Fixed Infinite Loop)
-- =============================================
CREATE OR ALTER PROC usp_dump_CTHDNHAP @sodong INT
AS
BEGIN
    DECLARE @i INT = 1
    DECLARE @mahdn CHAR(10), @maspct CHAR(10), @sl INT
    DECLARE @fail_count INT = 0

    WHILE @i <= @sodong
    BEGIN
        SELECT TOP 1 @mahdn = MAHDN FROM HDNHAP ORDER BY NEWID()
        SELECT TOP 1 @maspct = MASPCT FROM SANPHAM_CHITIET ORDER BY NEWID()
        SET @sl = ABS(CHECKSUM(NEWID())) % 10 + 1

        IF NOT EXISTS (SELECT 1 FROM CHITIET_HDNHAP WHERE MAHDN = @mahdn AND MASPCT = @maspct)
        BEGIN
            INSERT INTO CHITIET_HDNHAP (MAHDN, MASPCT, SOLUONG_NHAP)
            VALUES (@mahdn, @maspct, @sl)
            
            SET @i += 1
            SET @fail_count = 0
        END
        ELSE
        BEGIN
            SET @fail_count += 1
            IF @fail_count > 50 BREAK;
        END
    END
END
GO

-- =============================================
-- 14. THANHTOAN
-- =============================================
CREATE OR ALTER PROC usp_dump_THANHTOAN @sodong INT
AS
BEGIN
    DECLARE @i INT = 1
    DECLARE @offset INT = ISNULL((SELECT MAX(CAST(SUBSTRING(MATT, 3, 8) AS INT)) FROM THANHTOAN), 0)
    DECLARE @mahdn CHAR(10), @sotien DECIMAL(15,2)

    WHILE @i <= @sodong
    BEGIN
        SELECT TOP 1 @mahdn = MAHDN FROM HDNHAP ORDER BY NEWID()
        SET @sotien = ABS(CHECKSUM(NEWID())) % 3000000 + 100000

        INSERT INTO THANHTOAN (MATT, MAHDN, NGAYTHANHTOAN, SOTIENTRA)
        VALUES (
            'TT' + RIGHT('00000000' + CAST((@offset + @i) AS VARCHAR), 8),
            @mahdn,
            DATEADD(DAY, -(ABS(CHECKSUM(NEWID())) % 365), GETDATE()),
            @sotien
        )
        SET @i += 1
    END
END
GO

-- =============================================
-- 15. DIEMTICHLUY
-- =============================================
CREATE OR ALTER PROC usp_dump_DIEM @sodong INT
AS
BEGIN
    DECLARE @i INT = 1
    DECLARE @offset INT = ISNULL((SELECT MAX(CAST(RIGHT(ID, 8) AS INT)) FROM DIEMTICHLUY), 0)
    DECLARE @mahd CHAR(10), @makh CHAR(8), @diem INT

    WHILE @i <= @sodong
    BEGIN
        -- Chọn Hóa đơn có KH
        SELECT TOP 1 @mahd = MAHDB, @makh = MAKH 
        FROM HDBAN WHERE MAKH IS NOT NULL ORDER BY NEWID()

        SET @diem = CASE WHEN ABS(CHECKSUM(NEWID())) % 2 = 0 THEN 1 ELSE -1 END

        INSERT INTO DIEMTICHLUY (ID, MAKH, MAHDB, DIEM_THAYDOI)
        VALUES (
            'TL' + RIGHT('00000000' + CAST((@offset + @i) AS VARCHAR), 8),
            @makh, @mahd, @diem
        )
        SET @i += 1
    END
END
GO

-- =============================================
-- LỆNH THỰC THI (Ví dụ chạy thử)
-- =============================================
EXEC usp_dump_NHACUNGCAP 50
GO
EXEC usp_dump_LOAI_SANPHAM 20
GO
EXEC usp_dump_MAU 10
GO
EXEC usp_dump_SIZE 5
GO
EXEC usp_dump_NHANVIEN 20
GO
EXEC usp_dump_KHACHHANG 100
GO
EXEC usp_dump_SANPHAM 100
GO
EXEC usp_dump_SPCT 200
GO
EXEC usp_dump_BANGGIA 200
GO
EXEC usp_dump_HDBAN 500
GO
EXEC usp_dump_CTHDBAN 1000
GO
EXEC usp_dump_HDNHAP 500
GO
EXEC usp_dump_CTHDNHAP 1000
GO
EXEC usp_dump_THANHTOAN 1000
GO
EXEC usp_dump_DIEM 1000
GO