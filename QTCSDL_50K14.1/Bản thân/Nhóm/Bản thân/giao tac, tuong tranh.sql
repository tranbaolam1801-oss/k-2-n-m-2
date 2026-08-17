-- ==========================================================
-- Tên thủ tục: SP_THEM_CTHDB
-- Mục đích: Thêm chi tiết hóa đơn bán và trừ tồn kho an toàn
-- Mức cô lập: REPEATABLE READ (Chống đọc dữ liệu rác)
-- ==========================================================
CREATE OR ALTER PROCEDURE SP_THEM_CTHDB
    @MAHDB CHAR(10),
    @MASPCT CHAR(8),
    @SOLUONG INT
AS
BEGIN
    -- 1. Cấu hình an toàn tự động hoàn tác khi đứt kết nối hoặc lỗi Runtime nghiêm trọng
    SET XACT_ABORT ON; 
    SET NOCOUNT ON;
    
    -- 2. Thiết lập mức độ cô lập bảo vệ dữ liệu khi đang đọc
    SET TRANSACTION ISOLATION LEVEL REPEATABLE READ;

    BEGIN TRY
        -- 3. BẮT ĐẦU GIAO TÁC
        BEGIN TRANSACTION;

        DECLARE @TON INT;

        -- 4. Đọc dữ liệu kèm Khóa (Locking)
        -- UPDLOCK: Khóa dòng dữ liệu này lại, không cho nhân viên khác cập nhật cùng lúc
        SELECT @TON = SL_TONKHO
        FROM SANPHAM_CHITIET WITH (UPDLOCK, HOLDLOCK)
        WHERE MASPCT = @MASPCT;

        -- 5. Kiểm tra logic nghiệp vụ
        IF @TON IS NULL
            THROW 51001, N'Lỗi: Sản phẩm không tồn tại trong hệ thống.', 1;

        IF @TON < @SOLUONG
            THROW 51000, N'Lỗi nghiệp vụ: Không đủ hàng trong kho để thực hiện giao dịch.', 1;

        -- 6. Thực thi các lệnh DML (Phải cùng thành công hoặc cùng thất bại)
        -- Hành động A: Ghi nhận chi tiết hóa đơn
        INSERT INTO CHITIET_HDBAN (MAHDB, MASPCT, SOLUONG_BAN)
        VALUES (@MAHDB, @MASPCT, @SOLUONG);

        -- Hành động B: Cập nhật giảm tồn kho
        UPDATE SANPHAM_CHITIET
        SET SL_TONKHO = SL_TONKHO - @SOLUONG
        WHERE MASPCT = @MASPCT;

        -- 7. XÁC NHẬN THÀNH CÔNG VÀ LƯU DỮ LIỆU
        COMMIT TRANSACTION;
        PRINT N'Thêm chi tiết và trừ kho thành công!';

    END TRY
    BEGIN CATCH
        -- 8. XỬ LÝ LỖI VÀ HOÀN TÁC
        -- Nếu có bất kỳ lỗi nào xảy ra ở bước 6, quay ngược thời gian về trước bước 3
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        -- Bắt lỗi và thông báo ra màn hình
        DECLARE @ErrorMsg NVARCHAR(4000) = ERROR_MESSAGE();
        RAISERROR(@ErrorMsg, 16, 1);
    END CATCH;
END;
GO
-- ==========================================================
-- Mục đích: Thêm chi tiết nhập, tăng tồn kho và cộng dồn tiền
-- Mức cô lập: READ COMMITTED (Mặc định)
-- Kỹ thuật: Bắt lỗi @@ROWCOUNT để phát hiện mã sản phẩm ảo
-- ==========================================================
CREATE OR ALTER PROCEDURE SP_THEM_CTHDN
    @MAHDN CHAR(10),
    @MASPCT CHAR(8),
    @SOLUONG INT,
    @DONGIA_NHAP DECIMAL(15,2)
AS
BEGIN
    SET XACT_ABORT ON;
    SET NOCOUNT ON;

    BEGIN TRY
        BEGIN TRANSACTION;

        DECLARE @THANHTIEN DECIMAL(15,2) = @SOLUONG * @DONGIA_NHAP;

        -- 1. Thêm chi tiết nhập hàng
        INSERT INTO CHITIET_HDNHAP (MAHDN, MASPCT, SOLUONG_NHAP)
        VALUES (@MAHDN, @MASPCT, @SOLUONG);

        -- 2. Cập nhật tăng tồn kho
        UPDATE SANPHAM_CHITIET
        SET SL_TONKHO = SL_TONKHO + @SOLUONG
        WHERE MASPCT = @MASPCT;

        -- 3. Kiểm tra bảo mật: Nếu update không tác động dòng nào -> Mã SPCT sai!
        IF @@ROWCOUNT = 0
            THROW 51006, N'Lỗi hệ thống: Mã sản phẩm chi tiết không hợp lệ.', 1;

        -- 4. Cập nhật tổng tiền hóa đơn nhập
        UPDATE HDNHAP
        SET TONGTIEN = ISNULL(TONGTIEN, 0) + @THANHTIEN
        WHERE MAHDN = @MAHDN;

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 
            ROLLBACK TRANSACTION;
            
        DECLARE @ErrorMsg NVARCHAR(4000) = ERROR_MESSAGE();
        RAISERROR(@ErrorMsg, 16, 1);
    END CATCH;
END;
GO
-- ==========================================================
-- Mục đích: Xóa hóa đơn bán và hoàn trả toàn bộ số lượng tồn kho
-- Mức cô lập: SERIALIZABLE (Ngăn chặn tuyệt đối các luồng xen ngang)
-- ==========================================================
CREATE OR ALTER PROCEDURE SP_HUY_HOADON_BAN
    @MAHDB CHAR(10)
AS
BEGIN
    SET XACT_ABORT ON;
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL SERIALIZABLE;

    BEGIN TRY
        BEGIN TRANSACTION;

        -- 1. Hoàn trả lại số lượng tồn kho cho các sản phẩm trong hóa đơn
        UPDATE SANPHAM_CHITIET
        SET SL_TONKHO = SL_TONKHO + ct.SOLUONG_BAN
        FROM CHITIET_HDBAN ct
        WHERE ct.MASPCT = SANPHAM_CHITIET.MASPCT
          AND ct.MAHDB = @MAHDB;

        -- 2. Xóa dữ liệu điểm tích lũy liên quan
        DELETE FROM DIEMTICHLUY
        WHERE MAHDB = @MAHDB;

        -- 3. Xóa chi tiết hóa đơn
        DELETE FROM CHITIET_HDBAN
        WHERE MAHDB = @MAHDB;

        -- 4. Xóa hóa đơn cha
        DELETE FROM HDBAN
        WHERE MAHDB = @MAHDB;

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;
            
        DECLARE @ErrorMsg NVARCHAR(4000) = ERROR_MESSAGE();
        RAISERROR(@ErrorMsg, 16, 1);
    END CATCH;
END;
GO
-- ==========================================================
-- Mục đích: Ghi nhận giao dịch trả tiền cho Nhà cung cấp
-- Mức cô lập: SERIALIZABLE (Chống Phantom Read khi SUM tiền)
-- Kỹ thuật: Khóa dữ liệu dòng công nợ bằng UPDLOCK
-- ==========================================================
CREATE OR ALTER PROCEDURE SP_THANH_TOAN_HDN
    @MATT CHAR(8),
    @MAHDN CHAR(10),
    @SOTIENTRA DECIMAL(15,2)
AS
BEGIN
    SET XACT_ABORT ON;
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL SERIALIZABLE;

    BEGIN TRY
        BEGIN TRANSACTION;

        DECLARE @TongTien DECIMAL(15,2);
        DECLARE @DaTra DECIMAL(15,2);
        
        -- 1. Khóa dòng hóa đơn nhập để lấy tổng công nợ
        SELECT @TongTien = TONGTIEN 
        FROM HDNHAP WITH (UPDLOCK) 
        WHERE MAHDN = @MAHDN;

        -- 2. Khóa dữ liệu thanh toán liên quan để tính tổng đã trả
        SELECT @DaTra = ISNULL(SUM(SOTIENTRA), 0) 
        FROM THANHTOAN WITH (UPDLOCK) 
        WHERE MAHDN = @MAHDN;

        IF (@DaTra + @SOTIENTRA) > @TongTien
            THROW 51002, N'Lỗi tài chính: Số tiền thanh toán vượt quá tổng công nợ của hóa đơn.', 1;

        -- 3. Ghi nhận chứng từ thanh toán
        INSERT INTO THANHTOAN (MATT, MAHDN, NGAYTHANHTOAN, SOTIENTRA)
        VALUES (@MATT, @MAHDN, GETDATE(), @SOTIENTRA);

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 
            ROLLBACK TRANSACTION;
            
        DECLARE @ErrorMsg NVARCHAR(4000) = ERROR_MESSAGE();
        RAISERROR(@ErrorMsg, 16, 1);
    END CATCH;
END;
GO
-- ==========================================================
-- Mục đích: Cập nhật tiền khách đưa, tính điểm sử dụng và sinh điểm mới
-- Mức cô lập: REPEATABLE READ
-- ==========================================================
CREATE OR ALTER PROCEDURE SP_THANH_TOAN_HOADON_BAN
    @MAHDB CHAR(10),
    @TIENKHACHDUA DECIMAL(15,2),
    @DIEM_SUDUNG INT
AS
BEGIN
    SET XACT_ABORT ON;
    SET NOCOUNT ON;

    BEGIN TRY
        BEGIN TRANSACTION;

        DECLARE @MAKH CHAR(8);
        DECLARE @TONGTIENHANG DECIMAL(15,2);
        DECLARE @CHIETKHAU DECIMAL(5,2);

        -- 1. Lấy thông tin hóa đơn hiện tại (kèm khóa bảo vệ)
        SELECT 
            @MAKH = MAKH, 
            @TONGTIENHANG = ISNULL(TONGTIENHANG, 0), 
            @CHIETKHAU = ISNULL(CHIETKHAU, 0)
        FROM HDBAN WITH (UPDLOCK)
        WHERE MAHDB = @MAHDB;

        IF @@ROWCOUNT = 0
            THROW 51003, N'Lỗi truy xuất: Hóa đơn không tồn tại.', 1;

        -- 2. Cập nhật thông tin thanh toán
        UPDATE HDBAN
        SET TIENKHACHDUA = @TIENKHACHDUA,
            DIEM_SUDUNG = @DIEM_SUDUNG
        WHERE MAHDB = @MAHDB;

        -- 3. Xử lý nghiệp vụ Khách hàng thân thiết
        IF @MAKH IS NOT NULL
        BEGIN
            -- Trừ điểm nếu khách sử dụng
            IF @DIEM_SUDUNG > 0
            BEGIN
                DECLARE @DiemHienTai INT;
                
                -- Khóa dữ liệu điểm của KH để chống sử dụng 2 lần cùng lúc
                SELECT @DiemHienTai = ISNULL(SUM(DIEM_THAYDOI), 0)
                FROM DIEMTICHLUY WITH (UPDLOCK)
                WHERE MAKH = @MAKH;

                IF @DIEM_SUDUNG > @DiemHienTai
                    THROW 51007, N'Lỗi nghiệp vụ: Khách hàng không đủ điểm tích lũy khả dụng.', 1;

                INSERT INTO DIEMTICHLUY (ID, MAKH, MAHDB, DIEM_THAYDOI)
                VALUES ('TL' + RIGHT(REPLACE(NEWID(),'-',''), 8), @MAKH, @MAHDB, -@DIEM_SUDUNG);
            END

            -- Tích điểm mới cho hóa đơn đủ điều kiện
            DECLARE @TienThanhToan DECIMAL(15,2) = @TONGTIENHANG * (1 - @CHIETKHAU/100.0);
            IF @TienThanhToan >= 250000
            BEGIN
                INSERT INTO DIEMTICHLUY (ID, MAKH, MAHDB, DIEM_THAYDOI)
                VALUES ('TL' + RIGHT(REPLACE(NEWID(),'-',''), 8), @MAKH, @MAHDB, 1);
            END
        END

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 
            ROLLBACK TRANSACTION;
            
        DECLARE @ErrorMsg NVARCHAR(4000) = ERROR_MESSAGE();
        RAISERROR(@ErrorMsg, 16, 1);
    END CATCH;
END;
GO
-- ==========================================================
-- Mục đích: Ghi nhận biến động điểm (Khuyến mãi, đền bù,...)
-- Mức cô lập: READ COMMITTED
-- Kỹ thuật: Khóa độc quyền bản ghi Khách Hàng (Tài chính level)
-- ==========================================================
CREATE OR ALTER PROCEDURE SP_CAP_NHAT_DIEM_KH
    @MAKH CHAR(8),
    @DIEM_THAYDOI INT,
    @MAHDB CHAR(10) = NULL
AS
BEGIN
    SET XACT_ABORT ON;
    SET NOCOUNT ON;

    BEGIN TRY
        BEGIN TRANSACTION;

        -- 1. Khóa cứng profile khách hàng đang xét 
        IF NOT EXISTS (SELECT 1 FROM KHACHHANG WITH (UPDLOCK) WHERE MAKH = @MAKH)
            THROW 51005, N'Lỗi tra cứu: Khách hàng không tồn tại trong hệ thống.', 1;

        -- 2. Lưu biến động điểm
        DECLARE @ID CHAR(10) = 'TL' + RIGHT(REPLACE(NEWID(),'-',''), 8);

        INSERT INTO DIEMTICHLUY (ID, MAKH, MAHDB, DIEM_THAYDOI)
        VALUES (@ID, @MAKH, @MAHDB, @DIEM_THAYDOI);

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 
            ROLLBACK TRANSACTION;
            
        DECLARE @ErrorMsg NVARCHAR(4000) = ERROR_MESSAGE();
        RAISERROR(@ErrorMsg, 16, 1);
    END CATCH;
END;
GO