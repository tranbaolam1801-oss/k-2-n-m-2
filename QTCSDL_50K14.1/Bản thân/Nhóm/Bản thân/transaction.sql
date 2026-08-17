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
