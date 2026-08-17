--NHÀ CUNG CẤP
CREATE OR ALTER PROC usp_dump_NHACUNGCAP @SODONG INT
AS
BEGIN
    DECLARE @I INT = 1
    -- bảng tên
    DECLARE @TBL_TENNCC TABLE (TENNCC NVARCHAR(100))
    INSERT INTO @TBL_TENNCC 
    VALUES 
        (N'Minh Phát'),
        (N'Hoàng Long'),
        (N'An Khang'),
        (N'Phúc Lộc'),
        (N'Thành Công'),
        (N'Đại Phát'),
        (N'Hưng Thịnh'),
        (N'Bảo Tín'),
        (N'Gia Phát'),
        (N'Tân Tiến')
    -- bảng địa chỉ
    DECLARE @TBL_DIACHI TABLE (DIACHI NVARCHAR(200))
    INSERT INTO @TBL_DIACHI
    VALUES 
        (N'Đà Nẵng'),
        (N'Hà Nội'),
        (N'Hồ Chí Minh'),
        (N'Hải Phòng'),
        (N'Cần Thơ'),
        (N'Quảng Nam'),
        (N'Huế'),
        (N'Bình Dương'),
        (N'Đồng Nai'),
        (N'Nha Trang')
    DECLARE 
        @TEN NVARCHAR(100),
        @DIACHI NVARCHAR(200),
        @SDT CHAR(10),
        @STK VARCHAR(20)
    WHILE @i <= @sodong
    BEGIN
        -- random tên + thêm index để tránh trùng UNIQUE
        SELECT TOP 1 @TEN = TENNCC FROM @TBL_TENNCC ORDER BY NEWID()
        SET @TEN = @TEN + N' ' + CAST(@I AS NVARCHAR)
        -- random địa chỉ
        SELECT TOP 1 @DIACHI = DIACHI FROM @TBL_DIACHI ORDER BY NEWID()
        -- số điện thoại hợp lệ
        SET @SDT = '0' + RIGHT('000000000' + CAST(ABS(CHECKSUM(NEWID())) % 1000000000 AS VARCHAR), 9)
        -- số tài khoản
        SET @STK = CAST(ABS(CHECKSUM(NEWID())) % 1000000000000 AS VARCHAR)
        INSERT INTO NHACUNGCAP
        VALUES (
            'NCC' + RIGHT('00000' + CAST(@I AS VARCHAR), 5),
            @ten,
            @diachi,
            @sdt,
            @stk
        )
        SET @i += 1
    END
END
GO
--LOẠI SẢN PHẨM
CREATE OR ALTER PROC usp_dump_LOAI_SANPHAM @sodong INT
AS
BEGIN
    DECLARE @i INT = 1

    DECLARE @TBL_TEN TABLE (ten NVARCHAR(100))
    INSERT INTO @TBL_TEN VALUES
    (N'Áo'), (N'Quần'), (N'Váy'), (N'Giày'),
    (N'Bộ đồ'), (N'Áo khoác'), (N'Đồ ngủ')

    DECLARE @ten NVARCHAR(100)

    WHILE @i <= @sodong
    BEGIN
        SELECT TOP 1 @ten = ten FROM @TBL_TEN ORDER BY NEWID()

        INSERT INTO LOAI_SANPHAM
        VALUES (
            'LSP' + RIGHT('000' + CAST(@i AS VARCHAR), 3),
            @ten + N' ' + CAST(@i AS NVARCHAR)
        )

        SET @i += 1
    END
END
GO
--DANHMUC_MAU
CREATE OR ALTER PROC usp_dump_MAU @sodong INT
AS
BEGIN
    DECLARE @i INT = 1

    DECLARE @TBL TABLE (ten NVARCHAR(50))
    INSERT INTO @TBL VALUES
    (N'Đỏ'), (N'Xanh'), (N'Vàng'), (N'Trắng'),
    (N'Đen'), (N'Hồng'), (N'Tím')

    DECLARE @ten NVARCHAR(50)

    WHILE @i <= @sodong
    BEGIN
        SELECT TOP 1 @ten = ten FROM @TBL ORDER BY NEWID()

        INSERT INTO DANHMUC_MAU
        VALUES (
            'M' + RIGHT('000' + CAST(@i AS VARCHAR), 3),
            @ten + N' ' + CAST(@i AS NVARCHAR)
        )

        SET @i += 1
    END
END
GO
--DANHMUC_SIZE
CREATE OR ALTER PROC usp_dump_SIZE @sodong INT
AS
BEGIN
    DECLARE @i INT = 1

    WHILE @i <= @sodong
    BEGIN
        INSERT INTO DANHMUC_SIZE
        VALUES (
            'S' + RIGHT('000' + CAST(@i AS VARCHAR), 3),
            CAST(@i AS VARCHAR)
        )

        SET @i += 1
    END
END
GO
--NHANVIEN
CREATE OR ALTER PROC usp_dump_NHANVIEN @sodong INT
AS
BEGIN
    DECLARE @i INT = 1

    DECLARE @TBL_TEN TABLE (ten NVARCHAR(100))
    INSERT INTO @TBL_TEN VALUES
    (N'Nguyễn Văn A'), (N'Trần Văn B'),
    (N'Lê Văn C'), (N'Phạm Văn D')

    DECLARE @ten NVARCHAR(100), @sdt CHAR(10)

    WHILE @i <= @sodong
    BEGIN
        SELECT TOP 1 @ten = ten FROM @TBL_TEN ORDER BY NEWID()

        SET @sdt = '0' + RIGHT('000000000' + CAST(ABS(CHECKSUM(NEWID())) % 1000000000 AS VARCHAR), 9)

        INSERT INTO NHANVIEN
        VALUES (
            'NV' + RIGHT('0000' + CAST(@i AS VARCHAR), 4),
            @ten + N' ' + CAST(@i AS NVARCHAR),
            @sdt,
            N'Địa chỉ NV ' + CAST(@i AS NVARCHAR)
        )

        SET @i += 1
    END
END
GO
--KHACHHANG
CREATE OR ALTER PROC usp_dump_KHACHHANG @sodong INT
AS
BEGIN
    DECLARE @i INT = 1

    DECLARE @ten NVARCHAR(100), @sdt CHAR(10)

    WHILE @i <= @sodong
    BEGIN
        SET @ten = N'Khách ' + CAST(@i AS NVARCHAR)

        SET @sdt = '0' + RIGHT('000000000' + CAST(ABS(CHECKSUM(NEWID())) % 1000000000 AS VARCHAR), 9)

        INSERT INTO KHACHHANG
        VALUES (
            'KH' + RIGHT('000000' + CAST(@i AS VARCHAR), 6),
            @ten,
            @sdt,
            N'Địa chỉ KH ' + CAST(@i AS NVARCHAR)
        )

        SET @i += 1
    END
END
GO
--SAPHAM
CREATE OR ALTER PROC usp_dump_SANPHAM @sodong INT
AS
BEGIN
    DECLARE @i INT = 1

    DECLARE @ten NVARCHAR(200)

    WHILE @i <= @sodong
    BEGIN
        SET @ten = N'Sản phẩm ' + CAST(@i AS NVARCHAR)

        INSERT INTO SANPHAM
        VALUES (
            'SP' + RIGHT('000000' + CAST(@i AS VARCHAR), 6),
            @ten,
            N'Cái',
            (SELECT TOP 1 MALOAISP FROM LOAI_SANPHAM ORDER BY NEWID())
        )

        SET @i += 1
    END
END
GO
--SANPHAMCHITIET
CREATE OR ALTER PROC usp_dump_SPCT @sodong INT
AS
BEGIN
    DECLARE @i INT = 1

    WHILE @i <= @sodong
    BEGIN
        INSERT INTO SANPHAM_CHITIET
        VALUES (
            'CT' + RIGHT('000000' + CAST(@i AS VARCHAR), 6),
            (SELECT TOP 1 MASP FROM SANPHAM ORDER BY NEWID()),
            (SELECT TOP 1 MA_MAU FROM DANHMUC_MAU ORDER BY NEWID()),
            (SELECT TOP 1 MA_SIZE FROM DANHMUC_SIZE ORDER BY NEWID()),
            ABS(CHECKSUM(NEWID())) % 100
        )

        SET @i += 1
    END
END
GO
--BANGGIA
CREATE OR ALTER PROC usp_dump_BANGGIA @sodong INT
AS
BEGIN
    DECLARE @i INT = 1

    WHILE @i <= @sodong
    BEGIN
        INSERT INTO BANGGIA
        VALUES (
            'G' + RIGHT('0000000' + CAST(@i AS VARCHAR), 7),
            (SELECT TOP 1 MASPCT FROM SANPHAM_CHITIET ORDER BY NEWID()),
            ABS(CHECKSUM(NEWID())) % 100000 + 20000,
            ABS(CHECKSUM(NEWID())) % 80000 + 10000,
            GETDATE(),
            NULL
        )

        SET @i += 1
    END
END
GO
--HOADONBAN
CREATE OR ALTER PROC usp_dump_HDBAN @sodong INT
AS
BEGIN
    DECLARE @i INT = 1

    DECLARE 
        @tong DECIMAL(15,2),
        @ck DECIMAL(5,2),
        @diem INT,
        @tienkhach DECIMAL(15,2)

    WHILE @i <= @sodong
    BEGIN
        SET @tong = ABS(CHECKSUM(NEWID())) % 1900000 + 100000
        SET @ck = ABS(CHECKSUM(NEWID())) % 20

        IF @tong >= 250000 
            SET @diem = 1
        ELSE 
            SET @diem = 0

        SET @tienkhach = @tong + (ABS(CHECKSUM(NEWID())) % 200000)

        INSERT INTO HDBAN
        VALUES (
            'HDB' + RIGHT('0000000' + CAST(@i AS VARCHAR), 7),
            (SELECT TOP 1 MAKH FROM KHACHHANG ORDER BY NEWID()),
            (SELECT TOP 1 MANV FROM NHANVIEN ORDER BY NEWID()),
            DATEADD(DAY, -ABS(CHECKSUM(NEWID())) % 365, GETDATE()),
            @tong,
            @ck,
            @diem,
            @tienkhach
        )

        SET @i += 1
    END
END
GO
--CHITIET_HOANDONBAN
CREATE OR ALTER PROC usp_dump_CTHDBAN @sodong INT
AS
BEGIN
    DECLARE @i INT = 1

    DECLARE @mahd CHAR(8)
    DECLARE @maspct CHAR(8)
    DECLARE @sl INT

    WHILE @i <= @sodong
    BEGIN
        SELECT TOP 1 @mahd = MAHDB FROM HDBAN ORDER BY NEWID()
        SELECT TOP 1 @maspct = MASPCT FROM SANPHAM_CHITIET ORDER BY NEWID()

        SET @sl = ABS(CHECKSUM(NEWID())) % 5 + 1

        IF NOT EXISTS (
            SELECT 1 FROM CHITIET_HDBAN 
            WHERE MAHDB = @mahd AND MASPCT = @maspct
        )
        BEGIN
            INSERT INTO CHITIET_HDBAN
            VALUES (@mahd, @maspct, @sl)

            SET @i += 1
        END
    END
END
GO
--HOADONNHAP
CREATE OR ALTER PROC usp_dump_HDNHAP @sodong INT
AS
BEGIN
    DECLARE @i INT = 1

    DECLARE @tong DECIMAL(15,2)
    DECLARE @ck DECIMAL(5,2)

    WHILE @i <= @sodong
    BEGIN
        SET @tong = ABS(CHECKSUM(NEWID())) % 5000000 + 500000
        SET @ck = ABS(CHECKSUM(NEWID())) % 15

        INSERT INTO HDNHAP
        VALUES (
            'HDN' + RIGHT('0000000' + CAST(@i AS VARCHAR), 7),
            (SELECT TOP 1 MA_NCC FROM NHACUNGCAP ORDER BY NEWID()),
            (SELECT TOP 1 MANV FROM NHANVIEN ORDER BY NEWID()),
            DATEADD(DAY, -ABS(CHECKSUM(NEWID())) % 365, GETDATE()),
            @ck,
            @tong
        )

        SET @i += 1
    END
END
GO
--CHITIET_HOADONNHAP
CREATE OR ALTER PROC usp_dump_CTHDNHAP @sodong INT
AS
BEGIN
    DECLARE @i INT = 1

    DECLARE @mahdn CHAR(8)
    DECLARE @maspct CHAR(8)
    DECLARE @sl INT

    WHILE @i <= @sodong
    BEGIN
        SELECT TOP 1 @mahdn = MAHDN FROM HDNHAP ORDER BY NEWID()
        SELECT TOP 1 @maspct = MASPCT FROM SANPHAM_CHITIET ORDER BY NEWID()

        SET @sl = ABS(CHECKSUM(NEWID())) % 10 + 1

        IF NOT EXISTS (
            SELECT 1 FROM CHITIET_HDNHAP
            WHERE MAHDN = @mahdn AND MASPCT = @maspct
        )
        BEGIN
            INSERT INTO CHITIET_HDNHAP
            VALUES (@mahdn, @maspct, @sl)

            SET @i += 1
        END
    END
END
GO
--THANHTOAN
CREATE OR ALTER PROC usp_dump_THANHTOAN @sodong INT
AS
BEGIN
    DECLARE @i INT = 1

    DECLARE @mahdn CHAR(8)
    DECLARE @sotien DECIMAL(15,2)

    WHILE @i <= @sodong
    BEGIN
        SELECT TOP 1 @mahdn = MAHDN FROM HDNHAP ORDER BY NEWID()

        SET @sotien = ABS(CHECKSUM(NEWID())) % 3000000 + 100000

        INSERT INTO THANHTOAN
        VALUES (
            'TT' + RIGHT('00000000' + CAST(@i AS VARCHAR), 8),
            @mahdn,
            DATEADD(DAY, 1, GETDATE()),
            @sotien
        )

        SET @i += 1
    END
END
GO
--DIEMTICHLUY
CREATE OR ALTER PROC usp_dump_DIEM @sodong INT
AS
BEGIN
    DECLARE @i INT = 1

    DECLARE @mahd CHAR(8)
    DECLARE @makh CHAR(8)
    DECLARE @diem INT

    WHILE @i <= @sodong
    BEGIN
        SELECT TOP 1 
            @mahd = MAHDB,
            @makh = MAKH
        FROM HDBAN
        WHERE MAKH IS NOT NULL
        ORDER BY NEWID()

        SET @diem = CASE 
                        WHEN ABS(CHECKSUM(NEWID())) % 2 = 0 THEN 1 
                        ELSE -1 
                    END

        INSERT INTO DIEMTICHLUY
        VALUES (
            'TL' + RIGHT('00000000' + CAST(@i AS VARCHAR), 8),
            @makh,
            @mahd,
            @diem
        )

        SET @i += 1
    END
END
GO
--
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
EXEC usp_dump_HDBAN 500000
GO
EXEC usp_dump_CTHDBAN 1000000
GO
EXEC usp_dump_HDNHAP 500000
GO
EXEC usp_dump_CTHDNHAP 1000000
GO
EXEC usp_dump_THANHTOAN 1000000
GO
EXEC usp_dump_DIEM 1000000
GO
