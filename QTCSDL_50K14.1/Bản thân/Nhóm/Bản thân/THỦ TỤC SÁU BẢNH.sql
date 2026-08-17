--I. NHÓM BÁN HÀNG
--1. TẠO HÓA ĐƠN
CREATE OR ALTER PROC usp_TAO_HOADON_BAN
    @MAHDB CHAR(10),
    @MAKH CHAR(8),
    @MANV CHAR(6),
    @CHIETKHAU DECIMAL(5,2) = 0
AS
BEGIN
    IF EXISTS (SELECT 1 FROM HDBAN WHERE MAHDB = @MAHDB)
        RAISERROR(N'Mã hóa đơn đã tồn tại',16,1)

    IF NOT EXISTS (SELECT 1 FROM NHANVIEN WHERE MANV = @MANV)
        RAISERROR(N'Nhân viên không tồn tại',16,1)

    IF @MAKH IS NOT NULL AND NOT EXISTS (SELECT 1 FROM KHACHHANG WHERE MAKH = @MAKH)
        RAISERROR(N'Khách hàng không tồn tại',16,1)

    INSERT INTO HDBAN
    VALUES (@MAHDB, @MAKH, @MANV, GETDATE(), 0, @CHIETKHAU, 0, 0)
END


--2.THÊM CHI TIẾT HÓA ĐƠN
--CREATE OR ALTER PROC usp_THEM_CTHDB
--    @MAHDB CHAR(10),
--    @MASPCT CHAR(8),
--    @SOLUONG INT
--AS
--BEGIN
--    IF @SOLUONG <= 0
--        RAISERROR(N'Số lượng phải > 0',16,1)

--    IF NOT EXISTS (SELECT 1 FROM HDBAN WHERE MAHDB = @MAHDB)
--        RAISERROR(N'Hóa đơn không tồn tại',16,1)

--    IF NOT EXISTS (SELECT 1 FROM SANPHAM_CHITIET WHERE MASPCT = @MASPCT)
--        RAISERROR(N'Sản phẩm không tồn tại',16,1)

--    DECLARE @TON INT
--    SELECT @TON = SL_TONKHO FROM SANPHAM_CHITIET WHERE MASPCT = @MASPCT

--    IF @TON < @SOLUONG
--        RAISERROR(N'Không đủ tồn kho',16,1)

--    INSERT INTO CHITIET_HDBAN VALUES (@MAHDB, @MASPCT, @SOLUONG)

--    UPDATE SANPHAM_CHITIET
--    SET SL_TONKHO = SL_TONKHO - @SOLUONG
--    WHERE MASPCT = @MASPCT

--    DECLARE @TONG DECIMAL(15,2)

--    SELECT @TONG = ISNULL(SUM(CT.SOLUONG_BAN * bg.DONGIA_BAN),0)
--    FROM CHITIET_HDBAN CT
--    JOIN HDBAN H ON CT.MAHDB = H.MAHDB
--    JOIN BANGGIA bg 
--        ON bg.MASPCT = CT.MASPCT
--        AND bg.NGAY_BAT_DAU <= H.NGAYGIO
--        AND (bg.NGAY_KET_THUC IS NULL OR bg.NGAY_KET_THUC >= H.NGAYGIO)
--    WHERE CT.MAHDB = @MAHDB

--    UPDATE HDBAN SET TONGTIENHANG = @TONG WHERE MAHDB = @MAHDB
--END


---- 3. THANH TOÁN HÓA ĐƠN (Cập nhật tiền khách đưa và chốt hóa đơn) 
--CREATE OR ALTER PROC usp_THANH_TOAN_HOADON_BAN
--    @MAHDB CHAR(10),
--    @TIENKHACHDUA DECIMAL(15,2)
--AS
--BEGIN
--    DECLARE @PHAITRA DECIMAL(15,2), @DIEM INT

--    SELECT 
--        @DIEM = DIEM_SUDUNG,
--        @PHAITRA = TONGTIENHANG * (1 - ISNULL(CHIETKHAU,0)/100)
--    FROM HDBAN 
--    WHERE MAHDB = @MAHDB

--    -- Nếu dùng điểm thì phải đúng 5 điểm
--    IF @DIEM NOT IN (0,5)
--        RAISERROR(N'Chỉ được sử dụng 5 điểm hoặc không dùng',16,1)

--    IF @DIEM = 5
--        SET @PHAITRA = @PHAITRA - 50000

--    IF @TIENKHACHDUA < @PHAITRA
--        RAISERROR(N'Khách đưa chưa đủ tiền',16,1)

--    UPDATE HDBAN
--    SET TIENKHACHDUA = @TIENKHACHDUA
--    WHERE MAHDB = @MAHDB
--END
GO


--II. NHÓM NHẬP HÀNG
--4. TẠO HÓA ĐƠN NHẬP
CREATE OR ALTER PROC usp_TAO_HOADON_NHAP
    @MAHDN CHAR(10),
    @MA_NCC CHAR(8),
    @MANV CHAR(6)
AS
BEGIN
    -- Kiểm tra trùng mã hóa đơn nhập
    IF EXISTS (SELECT 1 FROM HDNHAP WHERE MAHDN = @MAHDN)
        RAISERROR(N'Mã hóa đơn nhập đã tồn tại!', 16, 1)

    -- Kiểm tra tồn tại Nhà cung cấp
    IF NOT EXISTS (SELECT 1 FROM NHACUNGCAP WHERE MA_NCC = @MA_NCC)
        RAISERROR(N'Nhà cung cấp không tồn tại!', 16, 1)

    -- Kiểm tra tồn tại Nhân viên
    IF NOT EXISTS (SELECT 1 FROM NHANVIEN WHERE MANV = @MANV)
        RAISERROR(N'Nhân viên không tồn tại!', 16, 1)

    INSERT INTO HDNHAP (MAHDN, MA_NCC, MANV, NGAYGIO_NK, CHIETKHAU, TONGTIEN)
    VALUES (@MAHDN, @MA_NCC, @MANV, GETDATE(), 0, 0)
END
GO


----5. THÊM CHI TIẾT NHẬP
--CREATE OR ALTER PROC usp_THEM_CTHDN
--    @MAHDN CHAR(10),
--    @MASPCT CHAR(8),
--    @SOLUONG INT
--AS
--BEGIN
--    IF @SOLUONG <= 0
--        RAISERROR(N'Số lượng nhập phải > 0',16,1)

--    IF NOT EXISTS (SELECT 1 FROM HDNHAP WHERE MAHDN = @MAHDN)
--        RAISERROR(N'Hóa đơn nhập không tồn tại',16,1)

--    IF NOT EXISTS (SELECT 1 FROM SANPHAM_CHITIET WHERE MASPCT = @MASPCT)
--        RAISERROR(N'Sản phẩm không tồn tại',16,1)

--    INSERT INTO CHITIET_HDNHAP VALUES (@MAHDN, @MASPCT, @SOLUONG)

--    UPDATE SANPHAM_CHITIET
--    SET SL_TONKHO = SL_TONKHO + @SOLUONG
--    WHERE MASPCT = @MASPCT

--    DECLARE @TONG DECIMAL(15,2)

--    SELECT @TONG = ISNULL(SUM(CT.SOLUONG_NHAP * bg.DONGIA_NHAP),0)
--    FROM CHITIET_HDNHAP CT
--    JOIN HDNHAP H ON CT.MAHDN = H.MAHDN
--    JOIN BANGGIA bg  ON bg.MASPCT = CT.MASPCT AND bg.NGAY_BAT_DAU <= H.NGAYGIO_NK
--    AND (bg.NGAY_KET_THUC IS NULL OR bg.NGAY_KET_THUC >= H.NGAYGIO_NK)
--    WHERE CT.MAHDN = @MAHDN

--    UPDATE HDNHAP SET TONGTIEN = @TONG WHERE MAHDN = @MAHDN
--END

---- 6. THANH TOÁN NHẬP 
--CREATE OR ALTER PROC usp_THANH_TOAN_HDN
--    @MATT CHAR(8),
--    @MAHDN CHAR(10),
--    @SOTIENTRA DECIMAL(15,2)
--AS
--BEGIN
--    -- Kiểm tra số tiền hợp lệ
--    IF @SOTIENTRA <= 0
--        RAISERROR(N'Số tiền thanh toán phải lớn hơn 0!', 16, 1)

--    -- Kiểm tra tồn tại hóa đơn
--    IF NOT EXISTS (SELECT 1 FROM HDNHAP WHERE MAHDN = @MAHDN)
--        RAISERROR(N'Hóa đơn nhập không tồn tại!', 16, 1)

--    -- Tính toán công nợ còn lại
--    DECLARE @TONGTIEN DECIMAL(15,2), @DATRA DECIMAL(15,2)
    
--    SELECT @TONGTIEN = TONGTIEN FROM HDNHAP WHERE MAHDN = @MAHDN
--    SELECT @DATRA = ISNULL(SUM(SOTIENTRA), 0) FROM THANHTOAN WHERE MAHDN = @MAHDN

--    -- Chống trả lố
--    IF (@DATRA + @SOTIENTRA) > @TONGTIEN
--        RAISERROR(N'Số tiền thanh toán vượt quá số nợ còn lại của hóa đơn!', 16, 1)

--    INSERT INTO THANHTOAN (MATT, MAHDN, NGAYTHANHTOAN, SOTIENTRA)
--    VALUES (@MATT, @MAHDN, GETDATE(), @SOTIENTRA)
--END
GO


--III. NHÓM ĐIỂM
-- 7. TÍCH ĐIỂM (Chạy SAU KHI hóa đơn đã thanh toán để dùng cho lần sau) 
CREATE OR ALTER PROC usp_TICH_DIEM
    @ID CHAR(10),
    @MAKH CHAR(8),
    @MAHDB CHAR(10)
AS
BEGIN
    IF @MAKH IS NULL 
        RETURN;
    -- Kiểm tra xem hóa đơn này đã được tích điểm chưa
    IF EXISTS (
        SELECT 1 FROM DIEMTICHLUY 
        WHERE MAHDB = @MAHDB AND DIEM_THAYDOI > 0
    ) RETURN

    DECLARE @DOANHTHU DECIMAL(15,2)
    DECLARE @DIEMSUDUNG INT

    -- Lấy tổng tiền (sau chiết khấu) và số điểm đã dùng
    SELECT 
        @DOANHTHU = TONGTIENHANG * (1 - ISNULL(CHIETKHAU,0)/100),
        @DIEMSUDUNG = DIEM_SUDUNG
    FROM HDBAN 
    WHERE MAHDB = @MAHDB

    -- Trừ đi tiền quy đổi nếu khách có dùng điểm (5 điểm = 50.000)
    IF @DIEMSUDUNG = 5
        SET @DOANHTHU = @DOANHTHU - 50000

    -- Tích 1 điểm nếu doanh thu thực trả >= 250.000
    IF @DOANHTHU >= 250000
        INSERT INTO DIEMTICHLUY VALUES (@ID, @MAKH, @MAHDB, 1)
END
GO


---- 8. SỬ DỤNG ĐIỂM (Phải gọi TRƯỚC khi thanh toán hóa đơn hiện tại) 
--CREATE OR ALTER PROC usp_SUDUNG_DIEM
--    @ID CHAR(10),
--    @MAKH CHAR(8),
--    @MAHDB CHAR(10)
--AS
--BEGIN
--    -- Chống spam: Kiểm tra hóa đơn này đã trừ điểm chưa
--    IF EXISTS (SELECT 1 FROM DIEMTICHLUY WHERE MAHDB = @MAHDB AND DIEM_THAYDOI < 0)
--        RAISERROR(N'Hóa đơn này đã áp dụng sử dụng điểm, không thể dùng thêm!', 16, 1)

--    DECLARE @DIEM INT

--    SELECT @DIEM = ISNULL(SUM(DIEM_THAYDOI),0)
--    FROM DIEMTICHLUY 
--    WHERE MAKH = @MAKH AND MAHDB <> @MAHDB

--    IF @DIEM < 5
--        RAISERROR(N'Khách hàng không đủ 5 điểm để sử dụng!', 16, 1)

--    INSERT INTO DIEMTICHLUY VALUES (@ID, @MAKH, @MAHDB, -5)

--    UPDATE HDBAN SET DIEM_SUDUNG = 5 WHERE MAHDB = @MAHDB
--END
GO


--IV. CRUD & BÁO CÁO
--9. THÊM KHÁCH HÀNG
CREATE OR ALTER PROC usp_THEM_KHACHHANG
    @MAKH CHAR(8),
    @TENKH NVARCHAR(100),
    @SDT CHAR(10),
    @DIACHI NVARCHAR(255)
AS
BEGIN
    INSERT INTO KHACHHANG VALUES (@MAKH, @TENKH, @SDT, @DIACHI)
END
GO

--10. CÔNG NỢ
CREATE OR ALTER PROC usp_BAOCAO_CONGNO
AS
BEGIN
    SELECT * FROM V_CONGNO_HOADON WHERE CON_NO > 0
END
GO
--11. TOP SẢN PHẨM
CREATE OR ALTER PROC usp_TOP_SANPHAM @TOP_N INT = 10
AS
BEGIN
    SET NOCOUNT ON
    SELECT TOP (@TOP_N) MASP, TENSP, TONG_BAN
    FROM V_TOP_SANPHAM_BAN_CHAY
    ORDER BY TONG_BAN DESC
END
GO

-- BỔ SUNG LÀ GIAO DIỆN
--Stored Procedure kiểm tra tồn kho
CREATE OR ALTER PROCEDURE usp_KiemTraTonKho
    @MASPCT CHAR(8),
    @SoLuong INT
AS
BEGIN
    SET NOCOUNT ON

    DECLARE @TonKho INT

    SELECT @TonKho = SL_TONKHO
    FROM SANPHAM_CHITIET
    WHERE MASPCT = @MASPCT

    IF @TonKho IS NULL
    BEGIN
        RAISERROR(N'Sản phẩm không tồn tại', 16, 1)
        RETURN
    END

    IF @TonKho < @SoLuong
    BEGIN
        RAISERROR(N'Không đủ tồn kho', 16, 1)
        RETURN
    END
END
GO
-- Tìm kiếm sản phẩm
CREATE OR ALTER PROCEDURE usp_TIMKIEM_SANPHAM
    @keyword NVARCHAR(200) = NULL,
    @status NVARCHAR(50) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    SET @keyword = LTRIM(RTRIM(ISNULL(@keyword, N'')));
    SET @status = LTRIM(RTRIM(ISNULL(@status, N'all')));

    SELECT
        v.MASPCT,
        spct.MASP,
        v.TENSP,
        v.TEN_MAU,
        v.TEN_SIZE,
        v.SL_TONKHO,
        v.DONGIA_BAN,
        ISNULL(bg_now.DONGIA_NHAP, 0) AS DONGIA_NHAP,
        CASE
            WHEN v.SL_TONKHO <= 0 THEN N'Hết hàng'
            WHEN v.SL_TONKHO <= 10 THEN N'Sắp hết'
            ELSE N'Còn hàng'
        END AS TRANG_THAI
    FROM V_SANPHAM_BAN v
    LEFT JOIN SANPHAM_CHITIET spct
        ON v.MASPCT = spct.MASPCT
    OUTER APPLY (
        SELECT TOP 1
            bg.DONGIA_NHAP
        FROM BANGGIA bg
        WHERE bg.MASPCT = v.MASPCT
          AND bg.NGAY_BAT_DAU <= CAST(GETDATE() AS DATE)
          AND (
                bg.NGAY_KET_THUC IS NULL
                OR bg.NGAY_KET_THUC >= CAST(GETDATE() AS DATE)
          )
        ORDER BY bg.NGAY_BAT_DAU DESC
    ) bg_now
    WHERE
        (
            @keyword = N''
            OR v.MASPCT COLLATE Latin1_General_CI_AI LIKE N'%' + @keyword + N'%'
            OR spct.MASP COLLATE Latin1_General_CI_AI LIKE N'%' + @keyword + N'%'
            OR v.TENSP COLLATE Latin1_General_CI_AI LIKE N'%' + @keyword + N'%'
            OR v.TEN_MAU COLLATE Latin1_General_CI_AI LIKE N'%' + @keyword + N'%'
            OR v.TEN_SIZE COLLATE Latin1_General_CI_AI LIKE N'%' + @keyword + N'%'
        )
        AND
        (
            @status = N''
            OR @status = N'all'
            OR (
                @status = N'available'
                AND v.SL_TONKHO > 10
            )
            OR (
                @status = N'low'
                AND v.SL_TONKHO > 0
                AND v.SL_TONKHO <= 10
            )
            OR (
                @status = N'out'
                AND v.SL_TONKHO <= 0
            )
        )
    ORDER BY v.TENSP, v.MASPCT;
END;
GO

EXEC dbo.usp_TIMKIEM_SANPHAM @keyword = N'Áo thun', @status = N'all';
EXEC dbo.usp_TIMKIEM_SANPHAM @keyword = N'ao thun', @status = N'all';
EXEC dbo.usp_TIMKIEM_SANPHAM @keyword = N'thun', @status = N'all';
EXEC dbo.usp_TIMKIEM_SANPHAM @keyword = N'CT000001', @status = N'all';
EXEC dbo.usp_TIMKIEM_SANPHAM @keyword = N'Đỏ', @status = N'all';
EXEC dbo.usp_TIMKIEM_SANPHAM @keyword = N'M', @status = N'all';
USE QL_BAN_HANG_SAUBANH;
GO

CREATE OR ALTER PROCEDURE usp_LAY_DANH_SACH_NHACUNGCAP
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        MA_NCC,
        TENNCC,
        DIACHI_NCC,
        SDT_NCC,
        STK_NCC
    FROM dbo.NHACUNGCAP
    ORDER BY TENNCC;
END;
GO
--
CREATE OR ALTER PROCEDURE dbo.usp_DANG_NHAP
    @username NVARCHAR(50),
    @password NVARCHAR(100)
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        tk.USERNAME AS username,
        tk.ROLE_NAME AS role_raw,
        tk.MANV AS manv,
        nv.TEN_NV AS full_name
    FROM dbo.TAIKHOAN tk
    LEFT JOIN dbo.NHANVIEN nv
        ON tk.MANV = nv.MANV
    WHERE
        tk.USERNAME = @username
        AND tk.PASSWORD_HASH = HASHBYTES('SHA2_256', @password)
        AND tk.IS_ACTIVE = 1;
END;

SELECT *
FROM HDBAN
WHERE MAHDB IN ('HDB2605011', 'HDB2605012');
SELECT COUNT(*) AS SoHoaDon
FROM HDBAN;
SELECT DB_NAME() AS DatabaseDangDung, @@SERVERNAME AS ServerName;
SELECT *
FROM HDBAN
WHERE MAHDB = 'HDB2605012';