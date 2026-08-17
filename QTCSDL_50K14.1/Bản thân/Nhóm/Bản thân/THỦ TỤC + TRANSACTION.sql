CREATE OR ALTER PROC usp_THEM_CTHDB
    @MAHDB CHAR(10),
    @MASPCT CHAR(8),
    @SOLUONG INT
AS
BEGIN
    SET XACT_ABORT ON; -- Tự động Rollback nếu lỗi gián đoạn mạng hoặc Timeout
    BEGIN TRY
        BEGIN TRAN;

        IF @SOLUONG <= 0 RAISERROR(N'Số lượng phải > 0',16,1);
        IF NOT EXISTS (SELECT 1 FROM HDBAN WHERE MAHDB = @MAHDB) RAISERROR(N'Hóa đơn không tồn tại',16,1);

        -- Đặt khóa cập nhật (UPDLOCK) để ngăn chặn Lost Update
        DECLARE @TON INT;
        SELECT @TON = SL_TONKHO 
        FROM SANPHAM_CHITIET WITH (UPDLOCK) 
        WHERE MASPCT = @MASPCT;

        IF @TON IS NULL RAISERROR(N'Sản phẩm không tồn tại',16,1);
        IF @TON < @SOLUONG RAISERROR(N'Không đủ tồn kho',16,1);

        -- Chuỗi thao tác DML cần được đảm bảo tính ACID
        INSERT INTO CHITIET_HDBAN VALUES (@MAHDB, @MASPCT, @SOLUONG);

        UPDATE SANPHAM_CHITIET
        SET SL_TONKHO = SL_TONKHO - @SOLUONG
        WHERE MASPCT = @MASPCT;

        -- Tính toán và đồng bộ tổng tiền
        DECLARE @TONG DECIMAL(15,2);
        SELECT @TONG = ISNULL(SUM(CT.SOLUONG_BAN * bg.DONGIA_BAN),0)
        FROM CHITIET_HDBAN CT
        JOIN HDBAN H ON CT.MAHDB = H.MAHDB
        JOIN BANGGIA bg ON bg.MASPCT = CT.MASPCT
            AND bg.NGAY_BAT_DAU <= H.NGAYGIO
            AND (bg.NGAY_KET_THUC IS NULL OR bg.NGAY_KET_THUC >= H.NGAYGIO)
        WHERE CT.MAHDB = @MAHDB;

        UPDATE HDBAN SET TONGTIENHANG = @TONG WHERE MAHDB = @MAHDB;

        COMMIT TRAN;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRAN; -- Hoàn tác toàn bộ nếu có lỗi
        DECLARE @ErrMsg NVARCHAR(4000) = ERROR_MESSAGE();
        RAISERROR(@ErrMsg, 16, 1);
    END CATCH
END
GO
---
CREATE OR ALTER PROC usp_THANH_TOAN_HOADON_BAN
    @MAHDB CHAR(10),
    @TIENKHACHDUA DECIMAL(15,2)
AS
BEGIN
    SET XACT_ABORT ON;
    BEGIN TRY
        BEGIN TRAN;

        DECLARE @PHAITRA DECIMAL(15,2), @DIEM INT;

        -- Khóa dòng hóa đơn đang thanh toán để tránh sửa đổi từ phiên làm việc khác
        SELECT 
            @DIEM = DIEM_SUDUNG,
            @PHAITRA=TONGTIENHANG* (1 - ISNULL(CHIETKHAU,0)/100)
        FROM HDBAN WITH (UPDLOCK)
        WHERE MAHDB = @MAHDB;

        IF @DIEM NOT IN (0,5) RAISERROR(N'Chỉ được sử dụng 5 điểm hoặc không dùng',16,1);
        
        IF @DIEM = 5 SET @PHAITRA = @PHAITRA - 50000;

        IF @TIENKHACHDUA < @PHAITRA RAISERROR(N'Khách đưa chưa đủ tiền',16,1);

        UPDATE HDBAN
        SET TIENKHACHDUA = @TIENKHACHDUA
        WHERE MAHDB = @MAHDB;

        COMMIT TRAN;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRAN;
        DECLARE @ErrMsg NVARCHAR(4000) = ERROR_MESSAGE();
        RAISERROR(@ErrMsg, 16, 1);
    END CATCH
END
GO
---
CREATE OR ALTER PROC usp_THEM_CTHDN
    @MAHDN CHAR(10),
    @MASPCT CHAR(8),
    @SOLUONG INT
AS
BEGIN
    SET XACT_ABORT ON;
    BEGIN TRY
        BEGIN TRAN;

        IF @SOLUONG <= 0 RAISERROR(N'Số lượng nhập phải > 0',16,1);
        IF NOT EXISTS (SELECT 1 FROM HDNHAP WHERE MAHDN = @MAHDN) RAISERROR(N'Hóa đơn nhập không tồn tại',16,1);
        
        -- Khóa dòng sản phẩm để tính toán cộng dồn tồn kho
        DECLARE @ID_SPCT CHAR(8);
        SELECT @ID_SPCT = MASPCT FROM SANPHAM_CHITIET WITH (UPDLOCK) WHERE MASPCT = @MASPCT;
        IF @ID_SPCT IS NULL RAISERROR(N'Sản phẩm không tồn tại',16,1);

        INSERT INTO CHITIET_HDNHAP VALUES (@MAHDN, @MASPCT, @SOLUONG);

        UPDATE SANPHAM_CHITIET
        SET SL_TONKHO = SL_TONKHO + @SOLUONG
        WHERE MASPCT = @MASPCT;

        DECLARE @TONG DECIMAL(15,2);
        SELECT @TONG = ISNULL(SUM(CT.SOLUONG_NHAP * bg.DONGIA_NHAP),0)
        FROM CHITIET_HDNHAP CT
        JOIN HDNHAP H ON CT.MAHDN = H.MAHDN
        JOIN BANGGIA bg ON bg.MASPCT = CT.MASPCT 
            AND bg.NGAY_BAT_DAU <= H.NGAYGIO_NK
            AND (bg.NGAY_KET_THUC IS NULL OR bg.NGAY_KET_THUC >= H.NGAYGIO_NK)
        WHERE CT.MAHDN = @MAHDN;

        UPDATE HDNHAP SET TONGTIEN = @TONG WHERE MAHDN = @MAHDN;

        COMMIT TRAN;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRAN;
        DECLARE @ErrMsg NVARCHAR(4000) = ERROR_MESSAGE();
        RAISERROR(@ErrMsg, 16, 1);
    END CATCH
END
GO
---
CREATE OR ALTER PROC usp_THANH_TOAN_HDN
    @MATT CHAR(8),
    @MAHDN CHAR(10),
    @SOTIENTRA DECIMAL(15,2)
AS
BEGIN
    SET XACT_ABORT ON;
    BEGIN TRY
        BEGIN TRAN;

        IF @SOTIENTRA <= 0 RAISERROR(N'Số tiền thanh toán phải lớn hơn 0!', 16, 1);

        -- Đặt khóa lên hóa đơn nhập để tính nợ
        DECLARE @TONGTIEN DECIMAL(15,2), @DATRA DECIMAL(15,2);
        
        SELECT @TONGTIEN = TONGTIEN FROM HDNHAP WITH (UPDLOCK) WHERE MAHDN = @MAHDN;
        IF @TONGTIEN IS NULL RAISERROR(N'Hóa đơn nhập không tồn tại!', 16, 1);

        SELECT @DATRA = ISNULL(SUM(SOTIENTRA), 0) FROM THANHTOAN WHERE MAHDN = @MAHDN;

        IF (@DATRA + @SOTIENTRA) > @TONGTIEN
            RAISERROR(N'Số tiền thanh toán vượt quá số nợ còn lại của hóa đơn!', 16, 1);

        INSERT INTO THANHTOAN (MATT, MAHDN, NGAYTHANHTOAN, SOTIENTRA)
        VALUES (@MATT, @MAHDN, GETDATE(), @SOTIENTRA);

        COMMIT TRAN;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRAN;
        DECLARE @ErrMsg NVARCHAR(4000) = ERROR_MESSAGE();
        RAISERROR(@ErrMsg, 16, 1);
    END CATCH
END
GO
---
CREATE OR ALTER PROC usp_SUDUNG_DIEM
    @ID CHAR(10),
    @MAKH CHAR(8),
    @MAHDB CHAR(10)
AS
BEGIN
    SET XACT_ABORT ON;
    BEGIN TRY
        BEGIN TRAN;

        IF EXISTS (SELECT 1 FROM DIEMTICHLUY WHERE MAHDB = @MAHDB AND DIEM_THAYDOI < 0)
            RAISERROR(N'Hóa đơn này đã áp dụng sử dụng điểm, không thể dùng thêm!', 16, 1);

        -- Đặt mức cô lập Serialization (hoặc UPDLOCK) để đóng băng quỹ điểm hiện hành
        DECLARE @DIEM INT;
        SELECT @DIEM = ISNULL(SUM(DIEM_THAYDOI),0)
        FROM DIEMTICHLUY WITH (UPDLOCK)
        WHERE MAKH = @MAKH AND MAHDB <> @MAHDB;

        IF @DIEM < 5 RAISERROR(N'Khách hàng không đủ 5 điểm để sử dụng!', 16, 1);

        INSERT INTO DIEMTICHLUY VALUES (@ID, @MAKH, @MAHDB, -5);
        UPDATE HDBAN SET DIEM_SUDUNG = 5 WHERE MAHDB = @MAHDB;

        COMMIT TRAN;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRAN;
        DECLARE @ErrMsg NVARCHAR(4000) = ERROR_MESSAGE();
        RAISERROR(@ErrMsg, 16, 1);
    END CATCH
END
GO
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
GO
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
GO-- 7. TÍCH ĐIỂM (Chạy SAU KHI hóa đơn đã thanh toán để dùng cho lần sau) 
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
GO--9. THÊM KHÁCH HÀNG
CREATE OR ALTER PROC usp_THEM_KHACHHANG
    @MAKH CHAR(8),
    @TENKH NVARCHAR(100),
    @SDT CHAR(10)
AS
BEGIN
    INSERT INTO KHACHHANG VALUES (@MAKH, @TENKH, @SDT, NULL)
END
GO--10. CÔNG NỢ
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
GO-- BỔ SUNG LÀ GIAO DIỆN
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
-- đăng nhập
CREATE OR ALTER PROCEDURE dbo.usp_DANG_NHAP
    @username NVARCHAR(100),
    @password NVARCHAR(100)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    -- Kiểm tra dữ liệu đầu vào
    IF @username IS NULL OR @password IS NULL
       OR LTRIM(RTRIM(@username)) = ''
       OR LTRIM(RTRIM(@password)) = ''
    BEGIN
        RAISERROR(N'Tên đăng nhập và mật khẩu không được để trống!', 16, 1);
        RETURN;
    END

    IF LEN(@username) > 50 OR LEN(@password) > 100
    BEGIN
        RAISERROR(N'Dữ liệu vượt quá độ dài cho phép!', 16, 1);
        RETURN;
    END

    BEGIN TRY
        BEGIN TRANSACTION;

        SELECT TOP 1
            TK.USERNAME AS username,
            TK.ROLE_NAME AS role_raw,
            TK.ROLE_NAME AS role,
            TK.MANV AS manv,
            NV.TEN_NV AS full_name
        FROM dbo.TAIKHOAN TK
        LEFT JOIN dbo.NHANVIEN NV
            ON TK.MANV = NV.MANV
        WHERE TK.USERNAME = @username
          AND TK.PASSWORD_HASH = HASHBYTES('SHA2_256', @password)
          AND TK.IS_ACTIVE = 1;

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0
            ROLLBACK TRANSACTION;

        RAISERROR(N'Hệ thống hiện đang bận, vui lòng thử lại sau.', 16, 1);
        RETURN;
    END CATCH
END;
GO
go
--
CREATE OR ALTER PROC usp_THEM_NHACUNGCAP
    @MA_NCC CHAR(8),
    @TENNCC NVARCHAR(100),
    @SDT_NCC CHAR(10) = NULL,
    @DIACHI_NCC NVARCHAR(200) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY
        BEGIN TRAN;

        SET @MA_NCC = LTRIM(RTRIM(@MA_NCC));
        SET @TENNCC = LTRIM(RTRIM(@TENNCC));
        SET @SDT_NCC = NULLIF(LTRIM(RTRIM(@SDT_NCC)), '');
        SET @DIACHI_NCC = NULLIF(LTRIM(RTRIM(@DIACHI_NCC)), '');

        IF @MA_NCC IS NULL OR LEN(@MA_NCC) <> 8
            RAISERROR(N'Mã nhà cung cấp phải có đúng 8 ký tự. Ví dụ: NCC00018', 16, 1);

        IF @TENNCC IS NULL OR @TENNCC = N''
            RAISERROR(N'Tên nhà cung cấp không được để trống.', 16, 1);

        IF @SDT_NCC IS NOT NULL
           AND (
                LEN(@SDT_NCC) <> 10
                OR @SDT_NCC NOT LIKE '0%'
                OR @SDT_NCC LIKE '%[^0-9]%'
           )
            RAISERROR(N'Số điện thoại nhà cung cấp phải gồm 10 số và bắt đầu bằng 0.', 16, 1);

        IF EXISTS (
            SELECT 1 
            FROM dbo.NHACUNGCAP 
            WHERE MA_NCC = @MA_NCC
        )
            RAISERROR(N'Mã nhà cung cấp đã tồn tại.', 16, 1);

        IF EXISTS (
            SELECT 1 
            FROM dbo.NHACUNGCAP 
            WHERE TENNCC = @TENNCC
        )
            RAISERROR(N'Tên nhà cung cấp đã tồn tại.', 16, 1);

        IF @SDT_NCC IS NOT NULL
           AND EXISTS (
                SELECT 1 
                FROM dbo.NHACUNGCAP 
                WHERE SDT_NCC = @SDT_NCC
           )
            RAISERROR(N'Số điện thoại nhà cung cấp đã tồn tại.', 16, 1);

        INSERT INTO dbo.NHACUNGCAP
        (
            MA_NCC,
            TENNCC,
            SDT_NCC,
            DIACHI_NCC
        )
        VALUES
        (
            @MA_NCC,
            @TENNCC,
            @SDT_NCC,
            @DIACHI_NCC
        );

        COMMIT TRAN;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRAN;

        DECLARE @ErrMsg NVARCHAR(4000) = ERROR_MESSAGE();
        RAISERROR(@ErrMsg, 16, 1);
    END CATCH
END
GO
CREATE OR ALTER PROC dbo.usp_THEM_NHACUNGCAP
    @MA_NCC CHAR(8),
    @TENNCC NVARCHAR(100),
    @SDT_NCC CHAR(10) = NULL,
    @DIACHI_NCC NVARCHAR(200) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY
        -- Chuẩn hóa dữ liệu đầu vào
        SET @MA_NCC = LTRIM(RTRIM(@MA_NCC));
        SET @TENNCC = LTRIM(RTRIM(@TENNCC));
        SET @SDT_NCC = NULLIF(LTRIM(RTRIM(@SDT_NCC)), '');
        SET @DIACHI_NCC = NULLIF(LTRIM(RTRIM(@DIACHI_NCC)), '');

        -- Kiểm tra mã nhà cung cấp
        IF @MA_NCC IS NULL OR LEN(@MA_NCC) <> 8
        BEGIN
            RAISERROR(N'Mã nhà cung cấp phải có đúng 8 ký tự. Ví dụ: NCC00018', 16, 1);
            RETURN;
        END

        -- Kiểm tra tên nhà cung cấp
        IF @TENNCC IS NULL OR @TENNCC = N''
        BEGIN
            RAISERROR(N'Tên nhà cung cấp không được để trống.', 16, 1);
            RETURN;
        END

        -- Kiểm tra số điện thoại
        IF @SDT_NCC IS NOT NULL
           AND (
                LEN(@SDT_NCC) <> 10
                OR @SDT_NCC NOT LIKE '0%'
                OR @SDT_NCC LIKE '%[^0-9]%'
           )
        BEGIN
            RAISERROR(N'Số điện thoại nhà cung cấp phải gồm 10 số và bắt đầu bằng 0.', 16, 1);
            RETURN;
        END

        -- Kiểm tra trùng mã nhà cung cấp
        IF EXISTS (
            SELECT 1
            FROM dbo.NHACUNGCAP
            WHERE MA_NCC = @MA_NCC
        )
        BEGIN
            RAISERROR(N'Mã nhà cung cấp đã tồn tại.', 16, 1);
            RETURN;
        END

        -- Kiểm tra trùng tên nhà cung cấp
        IF EXISTS (
            SELECT 1
            FROM dbo.NHACUNGCAP
            WHERE TENNCC = @TENNCC
        )
        BEGIN
            RAISERROR(N'Tên nhà cung cấp đã tồn tại.', 16, 1);
            RETURN;
        END

        -- Kiểm tra trùng số điện thoại
        IF @SDT_NCC IS NOT NULL
           AND EXISTS (
                SELECT 1
                FROM dbo.NHACUNGCAP
                WHERE SDT_NCC = @SDT_NCC
           )
        BEGIN
            RAISERROR(N'Số điện thoại nhà cung cấp đã tồn tại.', 16, 1);
            RETURN;
        END

        -- Thêm nhà cung cấp
        INSERT INTO dbo.NHACUNGCAP
        (
            MA_NCC,
            TENNCC,
            SDT_NCC,
            DIACHI_NCC
        )
        VALUES
        (
            @MA_NCC,
            @TENNCC,
            @SDT_NCC,
            @DIACHI_NCC
        );

    END TRY
    BEGIN CATCH
        DECLARE @ErrMsg NVARCHAR(4000);
        SET @ErrMsg = ERROR_MESSAGE();

        RAISERROR(@ErrMsg, 16, 1);
        RETURN;
    END CATCH
END;
GO
USE QL_BAN_HANG_SAUBANH;
GO

CREATE OR ALTER PROCEDURE dbo.usp_THEM_SANPHAM
    @MASPCT CHAR(8),
    @TENSP NVARCHAR(200),
    @TEN_MAU NVARCHAR(50),
    @TEN_SIZE NVARCHAR(10),
    @TENLOAISP NVARCHAR(100),
    @DONGIA_BAN DECIMAL(15,2),
    @DONGIA_NHAP DECIMAL(15,2)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY
        BEGIN TRAN;

        --------------------------------------------------
        -- 1. Chuẩn hóa dữ liệu đầu vào
        --------------------------------------------------
        SET @MASPCT = LTRIM(RTRIM(ISNULL(@MASPCT, '')));
        SET @TENSP = LTRIM(RTRIM(ISNULL(@TENSP, N'')));
        SET @TEN_MAU = LTRIM(RTRIM(ISNULL(@TEN_MAU, N'')));
        SET @TEN_SIZE = LTRIM(RTRIM(ISNULL(@TEN_SIZE, N'')));
        SET @TENLOAISP = LTRIM(RTRIM(ISNULL(@TENLOAISP, N'')));

        --------------------------------------------------
        -- 2. Validate dữ liệu
        --------------------------------------------------
        IF @MASPCT = ''
            RAISERROR(N'Mã sản phẩm chi tiết không được để trống.', 16, 1);

        IF LEN(@MASPCT) <> 8
            RAISERROR(N'Mã sản phẩm chi tiết phải có độ dài 8 ký tự.', 16, 1);

        IF @MASPCT NOT LIKE 'CT[0-9][0-9][0-9][0-9][0-9][0-9]'
            RAISERROR(N'Mã sản phẩm chi tiết không đúng định dạng CT000001.', 16, 1);

        IF EXISTS (
            SELECT 1
            FROM dbo.SANPHAM_CHITIET
            WHERE MASPCT = @MASPCT
        )
            RAISERROR(N'Mã sản phẩm chi tiết đã tồn tại, vui lòng tải lại mã mới.', 16, 1);

        IF @TENSP = N''
            RAISERROR(N'Tên sản phẩm không được để trống.', 16, 1);

        IF @TEN_MAU = N''
            RAISERROR(N'Màu sắc không được để trống.', 16, 1);

        IF @TEN_SIZE = N''
            RAISERROR(N'Size không được để trống.', 16, 1);

        IF @TENLOAISP = N''
            RAISERROR(N'Loại sản phẩm không được để trống.', 16, 1);

        IF @DONGIA_BAN IS NULL OR @DONGIA_BAN < 0
            RAISERROR(N'Giá bán không được âm.', 16, 1);

        IF @DONGIA_NHAP IS NULL OR @DONGIA_NHAP < 0
            RAISERROR(N'Giá nhập không được âm.', 16, 1);

        --------------------------------------------------
        -- 3. Khai báo biến mã
        --------------------------------------------------
        DECLARE 
            @MALOAISP CHAR(6),
            @MASP CHAR(8),
            @MA_MAU CHAR(4),
            @MA_SIZE CHAR(4),
            @MAGIA CHAR(8);

        --------------------------------------------------
        -- 4. Xử lý loại sản phẩm
        --------------------------------------------------
        SELECT TOP 1 @MALOAISP = MALOAISP
        FROM dbo.LOAI_SANPHAM
        WHERE TENLOAISP COLLATE Latin1_General_CI_AI 
              = @TENLOAISP COLLATE Latin1_General_CI_AI;

        IF @MALOAISP IS NULL
        BEGIN
            DECLARE @Loai TABLE (MALOAISP CHAR(6));

            INSERT INTO @Loai
            EXEC dbo.usp_SINH_MA_LOAI_SANPHAM;

            SELECT @MALOAISP = MALOAISP FROM @Loai;

            IF @MALOAISP IS NULL
                RAISERROR(N'Không thể sinh mã loại sản phẩm.', 16, 1);

            INSERT INTO dbo.LOAI_SANPHAM (
                MALOAISP,
                TENLOAISP
            )
            VALUES (
                @MALOAISP,
                @TENLOAISP
            );
        END

        --------------------------------------------------
        -- 5. Xử lý sản phẩm chính
        --------------------------------------------------
        SELECT TOP 1 @MASP = MASP
        FROM dbo.SANPHAM
        WHERE TENSP COLLATE Latin1_General_CI_AI 
              = @TENSP COLLATE Latin1_General_CI_AI
          AND MALOAISP = @MALOAISP;

        IF @MASP IS NULL
        BEGIN
            DECLARE @SP TABLE (MASP CHAR(8));

            INSERT INTO @SP
            EXEC dbo.usp_SINH_MA_SANPHAM;

            SELECT @MASP = MASP FROM @SP;

            IF @MASP IS NULL
                RAISERROR(N'Không thể sinh mã sản phẩm.', 16, 1);

            INSERT INTO dbo.SANPHAM (
                MASP,
                TENSP,
                MALOAISP
            )
            VALUES (
                @MASP,
                @TENSP,
                @MALOAISP
            );
        END

        --------------------------------------------------
        -- 6. Xử lý màu
        --------------------------------------------------
        SELECT TOP 1 @MA_MAU = MA_MAU
        FROM dbo.DANHMUC_MAU
        WHERE TEN_MAU COLLATE Latin1_General_CI_AI 
              = @TEN_MAU COLLATE Latin1_General_CI_AI;

        IF @MA_MAU IS NULL
        BEGIN
            DECLARE @Mau TABLE (MA_MAU CHAR(4));

            INSERT INTO @Mau
            EXEC dbo.usp_SINH_MA_MAU;

            SELECT @MA_MAU = MA_MAU FROM @Mau;

            IF @MA_MAU IS NULL
                RAISERROR(N'Không thể sinh mã màu.', 16, 1);

            INSERT INTO dbo.DANHMUC_MAU (
                MA_MAU,
                TEN_MAU
            )
            VALUES (
                @MA_MAU,
                @TEN_MAU
            );
        END

        --------------------------------------------------
        -- 7. Xử lý size
        --------------------------------------------------
        SELECT TOP 1 @MA_SIZE = MA_SIZE
        FROM dbo.DANHMUC_SIZE
        WHERE TEN_SIZE COLLATE Latin1_General_CI_AI 
              = @TEN_SIZE COLLATE Latin1_General_CI_AI;

        IF @MA_SIZE IS NULL
        BEGIN
            DECLARE @Size TABLE (MA_SIZE CHAR(4));

            INSERT INTO @Size
            EXEC dbo.usp_SINH_MA_SIZE;

            SELECT @MA_SIZE = MA_SIZE FROM @Size;

            IF @MA_SIZE IS NULL
                RAISERROR(N'Không thể sinh mã size.', 16, 1);

            INSERT INTO dbo.DANHMUC_SIZE (
                MA_SIZE,
                TEN_SIZE
            )
            VALUES (
                @MA_SIZE,
                @TEN_SIZE
            );
        END

        --------------------------------------------------
        -- 8. Kiểm tra biến thể sản phẩm đã tồn tại chưa
        --------------------------------------------------
        IF EXISTS (
            SELECT 1
            FROM dbo.SANPHAM_CHITIET
            WHERE MASP = @MASP
              AND MA_MAU = @MA_MAU
              AND MA_SIZE = @MA_SIZE
        )
            RAISERROR(N'Sản phẩm chi tiết này đã tồn tại.', 16, 1);

        --------------------------------------------------
        -- 9. Thêm sản phẩm chi tiết
        -- Tồn kho ban đầu mặc định = 0
        --------------------------------------------------
        INSERT INTO dbo.SANPHAM_CHITIET (
            MASPCT,
            MASP,
            MA_MAU,
            MA_SIZE,
            SL_TONKHO
        )
        VALUES (
            @MASPCT,
            @MASP,
            @MA_MAU,
            @MA_SIZE,
            0
        );

        --------------------------------------------------
        -- 10. Tạo bảng giá hiện hành
        --------------------------------------------------
        DECLARE @Gia TABLE (MAGIA CHAR(8));

        INSERT INTO @Gia
        EXEC dbo.usp_SINH_MA_BANGGIA;

        SELECT @MAGIA = MAGIA FROM @Gia;

        IF @MAGIA IS NULL
            RAISERROR(N'Không thể sinh mã bảng giá.', 16, 1);

        INSERT INTO dbo.BANGGIA (
            MAGIA,
            MASPCT,
            DONGIA_BAN,
            DONGIA_NHAP,
            NGAY_BAT_DAU,
            NGAY_KET_THUC
        )
        VALUES (
            @MAGIA,
            @MASPCT,
            @DONGIA_BAN,
            @DONGIA_NHAP,
            CAST(GETDATE() AS DATE),
            NULL
        );

        COMMIT TRAN;

        --------------------------------------------------
        -- 11. Trả kết quả về cho web
        --------------------------------------------------
        SELECT 
            @MASPCT AS MASPCT,
            @MASP AS MASP,
            @TENSP AS TENSP,
            @MALOAISP AS MALOAISP,
            @TENLOAISP AS TENLOAISP,
            @MA_MAU AS MA_MAU,
            @TEN_MAU AS TEN_MAU,
            @MA_SIZE AS MA_SIZE,
            @TEN_SIZE AS TEN_SIZE,
            @MAGIA AS MAGIA,
            @DONGIA_BAN AS DONGIA_BAN,
            @DONGIA_NHAP AS DONGIA_NHAP,
            0 AS SL_TONKHO,
            N'Thêm sản phẩm thành công.' AS MESSAGE;

    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRAN;

        DECLARE @ErrMsg NVARCHAR(4000) = ERROR_MESSAGE();
        RAISERROR(@ErrMsg, 16, 1);
    END CATCH
END;
GO