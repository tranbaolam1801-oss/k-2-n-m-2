USE QL_BAN_HANG
GO

-- ============================================================
-- FILE: QL_BANHANG_Modules.sql
-- MÔ TẢ: Stored Procedures, Triggers, Views
--         cho CSDL Quản Lý Nhập Hàng & Bán Hàng
--         Cửa hàng thời trang trẻ em VNXK Sáu Bảnh Shop
-- NHÓM: 05 - Lớp 50K14 - ĐH Kinh Tế Đà Nẵng
-- ============================================================


-- ============================================================
--                        VIEWS
-- ============================================================

-- ---------------------------------------------------------------
-- VIEW 1: V_SANPHAM_TONKHO
-- Xem thông tin chi tiết tồn kho từng biến thể sản phẩm
-- ---------------------------------------------------------------
CREATE OR ALTER VIEW V_SANPHAM_TONKHO AS
SELECT
    spct.MASPCT,
    sp.MASP,
    sp.TENSP,
    sp.DVT,
    lsp.TENLOAISP,
    m.TEN_MAU,
    sz.TEN_SIZE,
    spct.SL_TONKHO,
    bg.DONGIA_BAN,
    bg.DONGIA_NHAP,
    bg.NGAY_BAT_DAU   AS GIA_TU_NGAY,
    bg.NGAY_KET_THUC  AS GIA_DEN_NGAY
FROM SANPHAM_CHITIET spct
JOIN SANPHAM          sp   ON sp.MASP     = spct.MASP
JOIN LOAI_SANPHAM     lsp  ON lsp.MALOAISP = sp.MALOAISP
JOIN DANHMUC_MAU      m    ON m.MA_MAU    = spct.MA_MAU
JOIN DANHMUC_SIZE     sz   ON sz.MA_SIZE  = spct.MA_SIZE
LEFT JOIN BANGGIA     bg   ON bg.MASPCT   = spct.MASPCT
                          AND bg.NGAY_BAT_DAU = (
                              SELECT MAX(b2.NGAY_BAT_DAU)
                              FROM BANGGIA b2
                              WHERE b2.MASPCT = spct.MASPCT
                                AND b2.NGAY_BAT_DAU <= CAST(GETDATE() AS DATE)
                          );
GO

-- ---------------------------------------------------------------
-- VIEW 2: V_HOADON_BAN_CHITIET
-- Xem toàn bộ chi tiết hóa đơn bán hàng (header + line items)
-- ---------------------------------------------------------------
CREATE OR ALTER VIEW V_HOADON_BAN_CHITIET AS
SELECT
    hdb.MAHDB,
    hdb.NGAYGIO,
    kh.MAKH,
    kh.TENKH,
    kh.SDT        AS SDT_KH,
    nv.MANV,
    nv.TEN_NV,
    sp.TENSP,
    m.TEN_MAU,
    sz.TEN_SIZE,
    sp.DVT,
    cthdb.SOLUONG_BAN,
    bg.DONGIA_BAN,
    cthdb.SOLUONG_BAN * bg.DONGIA_BAN  AS THANHTIEN,
    hdb.TONGTIENHANG,
    hdb.CHIETKHAU,
    hdb.DIEM_SUDUNG,
    hdb.TIENKHACHDUA,
    -- Tính tổng tiền phải trả thực tế
    hdb.TONGTIENHANG
        * (1 - hdb.CHIETKHAU / 100.0)
        - (hdb.DIEM_SUDUNG / 5.0) * 50000    AS TONG_PHAI_TRA,
    hdb.TIENKHACHDUA
        - (hdb.TONGTIENHANG * (1 - hdb.CHIETKHAU / 100.0)
           - (hdb.DIEM_SUDUNG / 5.0) * 50000) AS TIEN_THUA
FROM HDBAN hdb
LEFT JOIN KHACHHANG       kh    ON kh.MAKH      = hdb.MAKH
JOIN      NHANVIEN        nv    ON nv.MANV       = hdb.MANV
JOIN      CHITIET_HDBAN   cthdb ON cthdb.MAHDB   = hdb.MAHDB
JOIN      SANPHAM_CHITIET spct  ON spct.MASPCT   = cthdb.MASPCT
JOIN      SANPHAM         sp    ON sp.MASP        = spct.MASP
JOIN      DANHMUC_MAU     m     ON m.MA_MAU       = spct.MA_MAU
JOIN      DANHMUC_SIZE    sz    ON sz.MA_SIZE      = spct.MA_SIZE
LEFT JOIN BANGGIA         bg    ON bg.MASPCT      = spct.MASPCT
                               AND bg.NGAY_BAT_DAU = (
                                   SELECT MAX(b2.NGAY_BAT_DAU)
                                   FROM BANGGIA b2
                                   WHERE b2.MASPCT = spct.MASPCT
                                     AND b2.NGAY_BAT_DAU <= CAST(hdb.NGAYGIO AS DATE)
                               );
GO

-- ---------------------------------------------------------------
-- VIEW 3: V_HOADON_NHAP_CHITIET
-- Xem toàn bộ chi tiết hóa đơn nhập hàng
-- ---------------------------------------------------------------
CREATE OR ALTER VIEW V_HOADON_NHAP_CHITIET AS
SELECT
    hdn.MAHDN,
    hdn.NGAYGIO_NK,
    ncc.MA_NCC,
    ncc.TENNCC,
    ncc.SDT_NCC,
    nv.MANV,
    nv.TEN_NV,
    sp.TENSP,
    m.TEN_MAU,
    sz.TEN_SIZE,
    sp.DVT,
    cthdn.SOLUONG_NHAP,
    bg.DONGIA_NHAP,
    cthdn.SOLUONG_NHAP * bg.DONGIA_NHAP  AS THANHTIEN,
    hdn.CHIETKHAU,
    hdn.TONGTIEN,
    tt.NGAYTHANHTOAN,
    tt.SOTIENTRA,
    -- Công nợ còn lại
    hdn.TONGTIEN - ISNULL(
        (SELECT SUM(t2.SOTIENTRA) FROM THANHTOAN t2 WHERE t2.MAHDN = hdn.MAHDN), 0
    ) AS CONG_NO_CON_LAI
FROM HDNHAP hdn
JOIN NHACUNGCAP       ncc   ON ncc.MA_NCC    = hdn.MA_NCC
JOIN NHANVIEN         nv    ON nv.MANV        = hdn.MANV
JOIN CHITIET_HDNHAP   cthdn ON cthdn.MAHDN   = hdn.MAHDN
JOIN SANPHAM_CHITIET  spct  ON spct.MASPCT   = cthdn.MASPCT
JOIN SANPHAM          sp    ON sp.MASP        = spct.MASP
JOIN DANHMUC_MAU      m     ON m.MA_MAU       = spct.MA_MAU
JOIN DANHMUC_SIZE     sz    ON sz.MA_SIZE      = spct.MA_SIZE
LEFT JOIN BANGGIA     bg    ON bg.MASPCT      = spct.MASPCT
                           AND bg.NGAY_BAT_DAU = (
                               SELECT MAX(b2.NGAY_BAT_DAU)
                               FROM BANGGIA b2
                               WHERE b2.MASPCT = spct.MASPCT
                                 AND b2.NGAY_BAT_DAU <= CAST(hdn.NGAYGIO_NK AS DATE)
                           )
LEFT JOIN THANHTOAN   tt    ON tt.MAHDN       = hdn.MAHDN;
GO

-- ---------------------------------------------------------------
-- VIEW 4: V_DIEM_KHACHHANG
-- Xem tổng điểm tích lũy hiện tại của từng khách hàng
-- ---------------------------------------------------------------
CREATE OR ALTER VIEW V_DIEM_KHACHHANG AS
SELECT
    kh.MAKH,
    kh.TENKH,
    kh.SDT,
    kh.DIACHIKH,
    ISNULL(SUM(dtl.DIEM_THAYDOI), 0) AS TONG_DIEM_HIEN_TAI,
    COUNT(DISTINCT hdb.MAHDB)         AS TONG_HOA_DON
FROM KHACHHANG kh
LEFT JOIN DIEMTICHLUY dtl ON dtl.MAKH  = kh.MAKH
LEFT JOIN HDBAN       hdb ON hdb.MAKH  = kh.MAKH
GROUP BY kh.MAKH, kh.TENKH, kh.SDT, kh.DIACHIKH;
GO

-- ---------------------------------------------------------------
-- VIEW 5: V_DOANH_THU_THEO_THANG
-- Báo cáo doanh thu, lợi nhuận theo tháng
-- ---------------------------------------------------------------
CREATE OR ALTER VIEW V_DOANH_THU_THEO_THANG AS
SELECT
    YEAR(hdb.NGAYGIO)   AS NAM,
    MONTH(hdb.NGAYGIO)  AS THANG,
    COUNT(DISTINCT hdb.MAHDB)                               AS SO_HOA_DON,
    SUM(hdb.TONGTIENHANG)                                   AS TONG_DOANH_THU,
    SUM(hdb.TONGTIENHANG * hdb.CHIETKHAU / 100.0)           AS TONG_CHIET_KHAU,
    SUM(hdb.TONGTIENHANG * (1 - hdb.CHIETKHAU / 100.0))    AS DOANH_THU_THUC
FROM HDBAN hdb
GROUP BY YEAR(hdb.NGAYGIO), MONTH(hdb.NGAYGIO);
GO

-- ---------------------------------------------------------------
-- VIEW 6: V_TOP_SANPHAM_BAN_CHAY
-- Top sản phẩm bán chạy (tổng số lượng đã bán)
-- ---------------------------------------------------------------
CREATE OR ALTER VIEW V_TOP_SANPHAM_BAN_CHAY AS
SELECT
    sp.MASP,
    sp.TENSP,
    lsp.TENLOAISP,
    m.TEN_MAU,
    sz.TEN_SIZE,
    SUM(cthdb.SOLUONG_BAN)  AS TONG_SL_BAN,
    spct.SL_TONKHO
FROM CHITIET_HDBAN   cthdb
JOIN SANPHAM_CHITIET spct ON spct.MASPCT  = cthdb.MASPCT
JOIN SANPHAM         sp   ON sp.MASP      = spct.MASP
JOIN LOAI_SANPHAM    lsp  ON lsp.MALOAISP = sp.MALOAISP
JOIN DANHMUC_MAU     m    ON m.MA_MAU     = spct.MA_MAU
JOIN DANHMUC_SIZE    sz   ON sz.MA_SIZE   = spct.MA_SIZE
GROUP BY sp.MASP, sp.TENSP, lsp.TENLOAISP,
         m.TEN_MAU, sz.TEN_SIZE, spct.SL_TONKHO;
GO

-- ---------------------------------------------------------------
-- VIEW 7: V_CONG_NO_NHA_CUNG_CAP
-- Xem công nợ còn lại với từng nhà cung cấp
-- ---------------------------------------------------------------
CREATE OR ALTER VIEW V_CONG_NO_NHA_CUNG_CAP AS
SELECT
    ncc.MA_NCC,
    ncc.TENNCC,
    ncc.SDT_NCC,
    ncc.STK_NCC,
    COUNT(DISTINCT hdn.MAHDN)                              AS SO_HOA_DON_NHAP,
    SUM(hdn.TONGTIEN)                                      AS TONG_NO_PHAT_SINH,
    ISNULL(SUM(tt.SOTIENTRA), 0)                           AS DA_THANH_TOAN,
    SUM(hdn.TONGTIEN) - ISNULL(SUM(tt.SOTIENTRA), 0)      AS CONG_NO_CON_LAI
FROM NHACUNGCAP ncc
JOIN  HDNHAP    hdn ON hdn.MA_NCC = ncc.MA_NCC
LEFT JOIN THANHTOAN tt ON tt.MAHDN  = hdn.MAHDN
GROUP BY ncc.MA_NCC, ncc.TENNCC, ncc.SDT_NCC, ncc.STK_NCC;
GO

-- ---------------------------------------------------------------
-- VIEW 8: V_NHANVIEN_DOANH_SO
-- Doanh số của từng nhân viên
-- ---------------------------------------------------------------
CREATE OR ALTER VIEW V_NHANVIEN_DOANH_SO AS
SELECT
    nv.MANV,
    nv.TEN_NV,
    nv.SDT_NV,
    COUNT(DISTINCT hdb.MAHDB)                               AS SO_HOA_DON,
    ISNULL(SUM(hdb.TONGTIENHANG), 0)                       AS TONG_DOANH_THU,
    ISNULL(SUM(hdb.TONGTIENHANG*(1-hdb.CHIETKHAU/100.0)),0) AS DOANH_THU_THUC
FROM NHANVIEN nv
LEFT JOIN HDBAN hdb ON hdb.MANV = nv.MANV
GROUP BY nv.MANV, nv.TEN_NV, nv.SDT_NV;
GO

CREATE OR ALTER VIEW V_KHACHHANG_VIP AS
SELECT
    kh.MAKH,
    kh.TENKH,
    SUM(h.TONGTIENHANG) AS TONG_CHI_TIEU,
    COUNT(h.MAHDB) AS SO_LAN_MUA,
    CASE 
        WHEN SUM(h.TONGTIENHANG) >= 5000000 THEN N'VIP'
        WHEN SUM(h.TONGTIENHANG) >= 2000000 THEN N'Thân thiết'
        ELSE N'Bình thường'
    END AS PHAN_LOAI
FROM KHACHHANG kh
LEFT JOIN HDBAN h ON h.MAKH = kh.MAKH
GROUP BY kh.MAKH, kh.TENKH

-- ============================================================
--                   STORED PROCEDURES
-- ============================================================

-- ---------------------------------------------------------------
-- SP 1: SP_LAP_HOADON_BAN
-- Lập hóa đơn bán hàng (header + chi tiết)
-- Tự động:
--   - Tính TONGTIENHANG
--   - Kiểm tra tồn kho
--   - Tích điểm / trừ điểm khách hàng
-- ---------------------------------------------------------------
CREATE OR ALTER PROCEDURE SP_LAP_HOADON_BAN
    @MAHDB          CHAR(8),
    @MAKH           CHAR(8)   = NULL,   -- NULL = khách lẻ
    @MANV           CHAR(6),
    @NGAYGIO        DATETIME,
    @CHIETKHAU      DECIMAL(5,2)  = 0,
    @DIEM_SUDUNG    INT           = 0,
    @TIENKHACHDUA   DECIMAL(15,2),
    -- Chi tiết: truyền dạng chuỗi CSV "MASPCT1:SL1,MASPCT2:SL2,..."
    @CHI_TIET       NVARCHAR(MAX)
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRANSACTION;
    BEGIN TRY

        -- 1. Kiểm tra nhân viên tồn tại
        IF NOT EXISTS (SELECT 1 FROM NHANVIEN WHERE MANV = @MANV)
            THROW 50001, N'Nhân viên không tồn tại.', 1;

        -- 2. Kiểm tra khách hàng (nếu có)
        IF @MAKH IS NOT NULL AND NOT EXISTS (SELECT 1 FROM KHACHHANG WHERE MAKH = @MAKH)
            THROW 50002, N'Khách hàng không tồn tại.', 1;

        -- 3. Kiểm tra điểm sử dụng hợp lệ
        IF @DIEM_SUDUNG > 0 AND @MAKH IS NULL
            THROW 50003, N'Không thể sử dụng điểm khi không có mã khách hàng.', 1;

        IF @DIEM_SUDUNG > 0
        BEGIN
            DECLARE @DIEM_HIEN_TAI INT;
            SELECT @DIEM_HIEN_TAI = ISNULL(SUM(DIEM_THAYDOI), 0)
            FROM DIEMTICHLUY WHERE MAKH = @MAKH;

            IF @DIEM_SUDUNG > @DIEM_HIEN_TAI
                THROW 50004, N'Điểm tích lũy không đủ để sử dụng.', 1;
        END

        -- 4. Parse chi tiết và kiểm tra tồn kho
        DECLARE @TempCT TABLE (MASPCT CHAR(8), SOLUONG_BAN INT);

        -- Tách chuỗi CSV đơn giản
        DECLARE @item   NVARCHAR(100);
        DECLARE @pos    INT = 1;
        DECLARE @next   INT;
        DECLARE @csv    NVARCHAR(MAX) = @CHI_TIET + ',';

        WHILE @pos <= LEN(@csv)
        BEGIN
            SET @next = CHARINDEX(',', @csv, @pos);
            IF @next = 0 BREAK;
            SET @item = SUBSTRING(@csv, @pos, @next - @pos);
            SET @pos  = @next + 1;
            IF LEN(LTRIM(RTRIM(@item))) = 0 CONTINUE;

            DECLARE @colon INT = CHARINDEX(':', @item);
            DECLARE @maspct_val CHAR(8)  = LTRIM(RTRIM(SUBSTRING(@item, 1, @colon - 1)));
            DECLARE @sl_val     INT      = CAST(LTRIM(RTRIM(SUBSTRING(@item, @colon + 1, LEN(@item)))) AS INT);

            INSERT INTO @TempCT VALUES (@maspct_val, @sl_val);
        END

        -- Kiểm tra tồn kho từng dòng
        IF EXISTS (
            SELECT 1
            FROM @TempCT t
            JOIN SANPHAM_CHITIET spct ON spct.MASPCT = t.MASPCT
            WHERE spct.SL_TONKHO < t.SOLUONG_BAN
        )
        THROW 50005, N'Một hoặc nhiều sản phẩm không đủ tồn kho.', 1;

        -- 5. Tính tổng tiền hàng (lấy giá hiện hành)
        DECLARE @TONGTIENHANG DECIMAL(15,2);
        SELECT @TONGTIENHANG = SUM(
            t.SOLUONG_BAN *
            (SELECT TOP 1 bg.DONGIA_BAN
             FROM BANGGIA bg
             WHERE bg.MASPCT = t.MASPCT
               AND bg.NGAY_BAT_DAU <= CAST(@NGAYGIO AS DATE)
             ORDER BY bg.NGAY_BAT_DAU DESC)
        )
        FROM @TempCT t;

        -- 6. Chèn header hóa đơn bán
        INSERT INTO HDBAN (MAHDB, MAKH, MANV, NGAYGIO, TONGTIENHANG,
                           CHIETKHAU, DIEM_SUDUNG, TIENKHACHDUA)
        VALUES (@MAHDB, @MAKH, @MANV, @NGAYGIO, @TONGTIENHANG,
                @CHIETKHAU, @DIEM_SUDUNG, @TIENKHACHDUA);

        -- 7. Chèn chi tiết + trừ tồn kho
        INSERT INTO CHITIET_HDBAN (MAHDB, MASPCT, SOLUONG_BAN)
        SELECT @MAHDB, MASPCT, SOLUONG_BAN FROM @TempCT;

        UPDATE SANPHAM_CHITIET
        SET SL_TONKHO = SL_TONKHO - t.SOLUONG_BAN
        FROM SANPHAM_CHITIET spct
        JOIN @TempCT t ON t.MASPCT = spct.MASPCT;

        -- 8. Ghi điểm tích lũy (nếu có khách hàng)
        IF @MAKH IS NOT NULL
        BEGIN
            -- Tích điểm: mỗi 250.000 VNĐ → +1 điểm
            DECLARE @ID_DIEM   CHAR(8) = LEFT(NEWID(), 8);
            DECLARE @DIEM_CONG INT     = FLOOR(@TONGTIENHANG / 250000);

            IF @DIEM_CONG > 0
            BEGIN
                INSERT INTO DIEMTICHLUY (ID, MAKH, MAHDB, DIEM_THAYDOI)
                VALUES (@ID_DIEM, @MAKH, @MAHDB, @DIEM_CONG);
            END

            -- Trừ điểm đã dùng
            IF @DIEM_SUDUNG > 0
            BEGIN
                DECLARE @ID_TRUD CHAR(8) = LEFT(NEWID(), 8);
                INSERT INTO DIEMTICHLUY (ID, MAKH, MAHDB, DIEM_THAYDOI)
                VALUES (@ID_TRUD, @MAKH, @MAHDB, -@DIEM_SUDUNG);
            END
        END

        COMMIT TRANSACTION;
        SELECT N'Lập hóa đơn bán thành công.' AS THONG_BAO, @MAHDB AS MA_HD;

    END TRY
    BEGIN CATCH
        ROLLBACK TRANSACTION;
        DECLARE @msg NVARCHAR(500) = ERROR_MESSAGE();
        RAISERROR(@msg, 16, 1);
    END CATCH
END
GO

--
CREATE OR ALTER PROCEDURE SP_LAP_HOADON_BAN_V2
    @MAHDB CHAR(8),
    @MAKH CHAR(8) = NULL,
    @MANV CHAR(6),
    @NGAYGIO DATETIME,
    @CHIETKHAU DECIMAL(5,2) = 0,
    @SU_DUNG_DIEM BIT = 0, -- 1: có dùng điểm, 0: không
    @TIENKHACHDUA DECIMAL(15,2),
    @CHI_TIET NVARCHAR(MAX)
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRANSACTION;

    BEGIN TRY

        -- =============================
        -- 1. Lấy điểm hiện tại (TRƯỚC hóa đơn)
        -- =============================
        DECLARE @DIEM_HIEN_TAI INT = 0;

        IF @MAKH IS NOT NULL
        BEGIN
            SELECT @DIEM_HIEN_TAI = ISNULL(SUM(DIEM_THAYDOI),0)
            FROM DIEMTICHLUY
            WHERE MAKH = @MAKH;
        END

        -- =============================
        -- 2. Kiểm tra sử dụng điểm
        -- =============================
        DECLARE @GIAM_GIA DECIMAL(15,2) = 0;

        IF @SU_DUNG_DIEM = 1
        BEGIN
            IF @MAKH IS NULL
                THROW 50001, N'Không có khách hàng thì không dùng được điểm', 1;

            IF @DIEM_HIEN_TAI < 5
                THROW 50002, N'Không đủ 5 điểm để sử dụng', 1;

            SET @GIAM_GIA = 50000;
        END

        -- =============================
        -- 3. Parse chi tiết
        -- =============================
        DECLARE @TempCT TABLE (MASPCT CHAR(8), SOLUONG INT);

        DECLARE @item NVARCHAR(100), @pos INT = 1, @next INT;
        DECLARE @csv NVARCHAR(MAX) = @CHI_TIET + ',';

        WHILE @pos <= LEN(@csv)
        BEGIN
            SET @next = CHARINDEX(',', @csv, @pos);
            IF @next = 0 BREAK;

            SET @item = SUBSTRING(@csv, @pos, @next - @pos);
            SET @pos = @next + 1;

            IF LEN(LTRIM(RTRIM(@item))) = 0 CONTINUE;

            DECLARE @colon INT = CHARINDEX(':', @item);

            INSERT INTO @TempCT
            VALUES (
                LTRIM(RTRIM(SUBSTRING(@item,1,@colon-1))),
                CAST(SUBSTRING(@item,@colon+1,LEN(@item)) AS INT)
            );
        END

        -- =============================
        -- 4. Kiểm tra tồn kho
        -- =============================
        IF EXISTS (
            SELECT 1
            FROM @TempCT t
            JOIN SANPHAM_CHITIET sp ON sp.MASPCT = t.MASPCT
            WHERE sp.SL_TONKHO < t.SOLUONG
        )
        THROW 50003, N'Không đủ tồn kho', 1;

        -- =============================
        -- 5. Tính tổng tiền hàng
        -- =============================
        DECLARE @TONGTIENHANG DECIMAL(15,2);

        SELECT @TONGTIENHANG = SUM(
            t.SOLUONG *
            (SELECT TOP 1 DONGIA_BAN
             FROM BANGGIA bg
             WHERE bg.MASPCT = t.MASPCT
             ORDER BY NGAY_BAT_DAU DESC)
        )
        FROM @TempCT t;

        -- =============================
        -- 6. Áp dụng giảm giá điểm
        -- =============================
        DECLARE @TONG_THANH_TOAN DECIMAL(15,2);

        SET @TONG_THANH_TOAN =
            @TONGTIENHANG * (1 - @CHIETKHAU/100.0) - @GIAM_GIA;

        -- =============================
        -- 7. Lưu hóa đơn
        -- =============================
        INSERT INTO HDBAN(MAHDB, MAKH, MANV, NGAYGIO,
                          TONGTIENHANG, CHIETKHAU,
                          DIEM_SUDUNG, TIENKHACHDUA)
        VALUES (@MAHDB, @MAKH, @MANV, @NGAYGIO,
                @TONGTIENHANG, @CHIETKHAU,
                CASE WHEN @SU_DUNG_DIEM = 1 THEN 5 ELSE 0 END,
                @TIENKHACHDUA);

        -- =============================
        -- 8. Chi tiết + trừ tồn kho
        -- =============================
        INSERT INTO CHITIET_HDBAN(MAHDB, MASPCT, SOLUONG_BAN)
        SELECT @MAHDB, MASPCT, SOLUONG FROM @TempCT;

        UPDATE sp
        SET SL_TONKHO = SL_TONKHO - t.SOLUONG
        FROM SANPHAM_CHITIET sp
        JOIN @TempCT t ON t.MASPCT = sp.MASPCT;

        -- =============================
        -- 9. XỬ LÝ ĐIỂM (QUAN TRỌNG)
        -- =============================

        IF @MAKH IS NOT NULL
        BEGIN
            -- 9.1 Trừ điểm (nếu có dùng)
            IF @SU_DUNG_DIEM = 1
            BEGIN
                INSERT INTO DIEMTICHLUY(ID, MAKH, MAHDB, DIEM_THAYDOI)
                VALUES (LEFT(NEWID(),8), @MAKH, @MAHDB, -5);
            END

            -- 9.2 Cộng điểm (SAU CÙNG)
            DECLARE @DIEM_CONG INT = FLOOR(@TONGTIENHANG / 250000);

            IF @DIEM_CONG > 0
            BEGIN
                INSERT INTO DIEMTICHLUY(ID, MAKH, MAHDB, DIEM_THAYDOI)
                VALUES (LEFT(NEWID(),8), @MAKH, @MAHDB, @DIEM_CONG);
            END
        END

        COMMIT TRANSACTION;

        SELECT N'Tạo hóa đơn thành công' AS MSG, @TONG_THANH_TOAN AS TONG_THANH_TOAN;

    END TRY
    BEGIN CATCH
        ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END
-- ---------------------------------------------------------------
-- SP 2: SP_LAP_HOADON_NHAP
-- Lập hóa đơn nhập hàng + cập nhật tồn kho + bảng giá
-- ---------------------------------------------------------------
CREATE OR ALTER PROCEDURE SP_LAP_HOADON_NHAP
    @MAHDN        CHAR(8),
    @MA_NCC       CHAR(8),
    @MANV         CHAR(6),
    @NGAYGIO_NK   DATETIME,
    @CHIETKHAU    DECIMAL(5,2)  = 0,
    -- Chi tiết: "MASPCT1:SL1:GIANHAP1, MASPCT2:SL2:GIANHAP2, ..."
    @CHI_TIET     NVARCHAR(MAX)
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRANSACTION;
    BEGIN TRY

        IF NOT EXISTS (SELECT 1 FROM NHACUNGCAP WHERE MA_NCC = @MA_NCC)
            THROW 50010, N'Nhà cung cấp không tồn tại.', 1;

        IF NOT EXISTS (SELECT 1 FROM NHANVIEN WHERE MANV = @MANV)
            THROW 50011, N'Nhân viên không tồn tại.', 1;

        -- Parse chi tiết "MASPCT:SL:GIANHAP"
        DECLARE @TempCT2 TABLE (MASPCT CHAR(8), SOLUONG_NHAP INT, DONGIA_NHAP DECIMAL(15,2));

        DECLARE @item2  NVARCHAR(200);
        DECLARE @pos2   INT = 1;
        DECLARE @next2  INT;
        DECLARE @csv2   NVARCHAR(MAX) = @CHI_TIET + ',';

        WHILE @pos2 <= LEN(@csv2)
        BEGIN
            SET @next2 = CHARINDEX(',', @csv2, @pos2);
            IF @next2 = 0 BREAK;
            SET @item2 = LTRIM(RTRIM(SUBSTRING(@csv2, @pos2, @next2 - @pos2)));
            SET @pos2  = @next2 + 1;
            IF LEN(@item2) = 0 CONTINUE;

            DECLARE @c1   INT = CHARINDEX(':', @item2);
            DECLARE @c2   INT = CHARINDEX(':', @item2, @c1 + 1);
            DECLARE @msp2 CHAR(8)         = LTRIM(RTRIM(SUBSTRING(@item2, 1, @c1-1)));
            DECLARE @sl2  INT             = CAST(LTRIM(RTRIM(SUBSTRING(@item2, @c1+1, @c2-@c1-1))) AS INT);
            DECLARE @gia2 DECIMAL(15,2)   = CAST(LTRIM(RTRIM(SUBSTRING(@item2, @c2+1, LEN(@item2)))) AS DECIMAL(15,2));

            IF NOT EXISTS (SELECT 1 FROM SANPHAM_CHITIET WHERE MASPCT = @msp2)
                THROW 50012, N'Mã sản phẩm chi tiết không tồn tại.', 1;

            INSERT INTO @TempCT2 VALUES (@msp2, @sl2, @gia2);
        END

        -- Tính tổng tiền
        DECLARE @TONGTIEN2 DECIMAL(15,2);
        SELECT @TONGTIEN2 = SUM(SOLUONG_NHAP * DONGIA_NHAP) * (1 - @CHIETKHAU / 100.0)
        FROM @TempCT2;

        -- Chèn header nhập
        INSERT INTO HDNHAP (MAHDN, MA_NCC, MANV, NGAYGIO_NK, CHIETKHAU, TONGTIEN)
        VALUES (@MAHDN, @MA_NCC, @MANV, @NGAYGIO_NK, @CHIETKHAU, @TONGTIEN2);

        -- Chèn chi tiết nhập + cộng tồn kho
        INSERT INTO CHITIET_HDNHAP (MAHDN, MASPCT, SOLUONG_NHAP)
        SELECT @MAHDN, MASPCT, SOLUONG_NHAP FROM @TempCT2;

        UPDATE SANPHAM_CHITIET
        SET SL_TONKHO = SL_TONKHO + t.SOLUONG_NHAP
        FROM SANPHAM_CHITIET spct
        JOIN @TempCT2 t ON t.MASPCT = spct.MASPCT;

        -- Cập nhật bảng giá nhập (thêm bản ghi giá mới nếu thay đổi)
        DECLARE @today DATE = CAST(@NGAYGIO_NK AS DATE);
        UPDATE @TempCT2
        SET DONGIA_NHAP = DONGIA_NHAP; -- placeholder để dùng cursor bên dưới

        DECLARE cur CURSOR FOR
            SELECT MASPCT, DONGIA_NHAP FROM @TempCT2;
        DECLARE @cur_mspct CHAR(8), @cur_gia DECIMAL(15,2);
        OPEN cur;
        FETCH NEXT FROM cur INTO @cur_mspct, @cur_gia;
        WHILE @@FETCH_STATUS = 0
        BEGIN
            -- Đóng bản ghi giá hiện tại nếu khác giá nhập mới
            UPDATE BANGGIA
            SET NGAY_KET_THUC = DATEADD(DAY, -1, @today)
            WHERE MASPCT = @cur_mspct
              AND NGAY_KET_THUC IS NULL
              AND DONGIA_NHAP <> @cur_gia;

            -- Chèn bản ghi giá mới nếu chưa có cho ngày này
            IF NOT EXISTS (
                SELECT 1 FROM BANGGIA
                WHERE MASPCT = @cur_mspct AND NGAY_BAT_DAU = @today
            )
            BEGIN
                DECLARE @magia_new CHAR(8) = LEFT(REPLACE(NEWID(),'-',''), 8);
                DECLARE @cur_giaban DECIMAL(15,2);
                SELECT TOP 1 @cur_giaban = DONGIA_BAN
                FROM BANGGIA
                WHERE MASPCT = @cur_mspct
                ORDER BY NGAY_BAT_DAU DESC;

                INSERT INTO BANGGIA (MAGIA, MASPCT, DONGIA_BAN, DONGIA_NHAP,
                                     NGAY_BAT_DAU, NGAY_KET_THUC)
                VALUES (@magia_new, @cur_mspct,
                        ISNULL(@cur_giaban, @cur_gia * 1.3), -- giá bán mặc định = nhập * 1.3
                        @cur_gia, @today, NULL);
            END

            FETCH NEXT FROM cur INTO @cur_mspct, @cur_gia;
        END
        CLOSE cur;
        DEALLOCATE cur;

        COMMIT TRANSACTION;
        SELECT N'Lập hóa đơn nhập thành công.' AS THONG_BAO, @MAHDN AS MA_HDN;

    END TRY
    BEGIN CATCH
        ROLLBACK TRANSACTION;
        RAISERROR(N'Lỗi khi lập hóa đơn nhập: %s', 16, 1, ERROR_MESSAGE());
    END CATCH
END
GO

-- ---------------------------------------------------------------
-- SP 3: SP_THANH_TOAN_CONG_NO
-- Ghi nhận thanh toán công nợ cho nhà cung cấp
-- ---------------------------------------------------------------
CREATE OR ALTER PROCEDURE SP_THANH_TOAN_CONG_NO
    @MATT           CHAR(5),
    @MAHDN          CHAR(8),
    @NGAYTHANHTOAN  DATETIME,
    @SOTIENTRA      DECIMAL(15,2)
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRANSACTION;
    BEGIN TRY

        IF NOT EXISTS (SELECT 1 FROM HDNHAP WHERE MAHDN = @MAHDN)
            THROW 50020, N'Hóa đơn nhập không tồn tại.', 1;

        -- Kiểm tra không trả quá công nợ
        DECLARE @CONG_NO_CON DECIMAL(15,2);
        SELECT @CONG_NO_CON =
            hdn.TONGTIEN - ISNULL(SUM(tt.SOTIENTRA), 0)
        FROM HDNHAP hdn
        LEFT JOIN THANHTOAN tt ON tt.MAHDN = hdn.MAHDN
        WHERE hdn.MAHDN = @MAHDN
        GROUP BY hdn.TONGTIEN;

        IF @SOTIENTRA > @CONG_NO_CON
            THROW 50021, N'Số tiền thanh toán vượt quá công nợ còn lại.', 1;

        INSERT INTO THANHTOAN (MATT, MAHDN, NGAYTHANHTOAN, SOTIENTRA)
        VALUES (@MATT, @MAHDN, @NGAYTHANHTOAN, @SOTIENTRA);

        COMMIT TRANSACTION;
        SELECT N'Ghi nhận thanh toán thành công.' AS THONG_BAO,
               @CONG_NO_CON - @SOTIENTRA          AS CONG_NO_CON_LAI;

    END TRY
    BEGIN CATCH
        ROLLBACK TRANSACTION;
        RAISERROR(N'Lỗi thanh toán: %s', 16, 1, ERROR_MESSAGE());
    END CATCH
END
GO

-- ---------------------------------------------------------------
-- SP 4: SP_CAP_NHAT_GIA
-- Cập nhật giá bán / giá nhập cho sản phẩm chi tiết
-- ---------------------------------------------------------------
CREATE OR ALTER PROCEDURE SP_CAP_NHAT_GIA
    @MAGIA_MOI      CHAR(8),
    @MASPCT         CHAR(8),
    @DONGIA_BAN_MOI DECIMAL(15,2),
    @DONGIA_NHAP_MOI DECIMAL(15,2),
    @NGAY_AP_DUNG   DATE
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRANSACTION;
    BEGIN TRY

        IF NOT EXISTS (SELECT 1 FROM SANPHAM_CHITIET WHERE MASPCT = @MASPCT)
            THROW 50030, N'Mã sản phẩm chi tiết không tồn tại.', 1;

        IF @DONGIA_BAN_MOI < @DONGIA_NHAP_MOI
            THROW 50031, N'Giá bán không được nhỏ hơn giá nhập.', 1;

        -- Đóng bản ghi giá cũ
        UPDATE BANGGIA
        SET NGAY_KET_THUC = DATEADD(DAY, -1, @NGAY_AP_DUNG)
        WHERE MASPCT = @MASPCT AND NGAY_KET_THUC IS NULL;

        -- Chèn bản ghi giá mới
        INSERT INTO BANGGIA (MAGIA, MASPCT, DONGIA_BAN, DONGIA_NHAP,
                             NGAY_BAT_DAU, NGAY_KET_THUC)
        VALUES (@MAGIA_MOI, @MASPCT, @DONGIA_BAN_MOI, @DONGIA_NHAP_MOI,
                @NGAY_AP_DUNG, NULL);

        COMMIT TRANSACTION;
        SELECT N'Cập nhật giá thành công.' AS THONG_BAO;

    END TRY
    BEGIN CATCH
        ROLLBACK TRANSACTION;
        RAISERROR(N'Lỗi cập nhật giá: %s', 16, 1, ERROR_MESSAGE());
    END CATCH
END
GO

-- ---------------------------------------------------------------
-- SP 5: SP_TIM_KIEM_SANPHAM
-- Tìm kiếm sản phẩm theo tên, loại, màu, size
-- ---------------------------------------------------------------
CREATE OR ALTER PROCEDURE SP_TIM_KIEM_SANPHAM
    @TU_KHOA    NVARCHAR(200) = NULL,
    @MALOAISP   CHAR(6)       = NULL,
    @TEN_MAU    NVARCHAR(50)  = NULL,
    @TEN_SIZE   NVARCHAR(10)  = NULL,
    @CHI_CO_HANG BIT          = 0    -- 1: chỉ hiện SP còn hàng
AS
BEGIN
    SET NOCOUNT ON;
    SELECT
        spct.MASPCT,
        sp.TENSP,
        lsp.TENLOAISP,
        m.TEN_MAU,
        sz.TEN_SIZE,
        sp.DVT,
        spct.SL_TONKHO,
        bg.DONGIA_BAN,
        bg.DONGIA_NHAP
    FROM SANPHAM_CHITIET spct
    JOIN SANPHAM       sp   ON sp.MASP     = spct.MASP
    JOIN LOAI_SANPHAM  lsp  ON lsp.MALOAISP = sp.MALOAISP
    JOIN DANHMUC_MAU   m    ON m.MA_MAU    = spct.MA_MAU
    JOIN DANHMUC_SIZE  sz   ON sz.MA_SIZE  = spct.MA_SIZE
    LEFT JOIN BANGGIA  bg   ON bg.MASPCT   = spct.MASPCT
                           AND bg.NGAY_BAT_DAU = (
                               SELECT MAX(b2.NGAY_BAT_DAU)
                               FROM BANGGIA b2
                               WHERE b2.MASPCT = spct.MASPCT
                                 AND b2.NGAY_BAT_DAU <= CAST(GETDATE() AS DATE)
                           )
    WHERE (@TU_KHOA   IS NULL OR sp.TENSP      LIKE N'%' + @TU_KHOA + '%')
      AND (@MALOAISP  IS NULL OR sp.MALOAISP   = @MALOAISP)
      AND (@TEN_MAU   IS NULL OR m.TEN_MAU     LIKE N'%' + @TEN_MAU + '%')
      AND (@TEN_SIZE  IS NULL OR sz.TEN_SIZE   LIKE N'%' + @TEN_SIZE + '%')
      AND (@CHI_CO_HANG = 0   OR spct.SL_TONKHO > 0)
    ORDER BY sp.TENSP, m.TEN_MAU, sz.TEN_SIZE;
END
GO

-- ---------------------------------------------------------------
-- SP 6: SP_BCTK_DOANH_THU
-- Báo cáo thống kê doanh thu theo khoảng thời gian
-- ---------------------------------------------------------------
CREATE OR ALTER PROCEDURE SP_BCTK_DOANH_THU
    @TU_NGAY  DATE,
    @DEN_NGAY DATE
AS
BEGIN
    SET NOCOUNT ON;

    -- Tổng quan
    SELECT
        N'TỔNG QUAN DOANH THU' AS MUC,
        COUNT(DISTINCT MAHDB)                           AS SO_HOA_DON,
        SUM(TONGTIENHANG)                               AS TONG_DOANH_THU,
        SUM(TONGTIENHANG * CHIETKHAU / 100.0)           AS TONG_CHIET_KHAU,
        SUM(TONGTIENHANG * (1 - CHIETKHAU / 100.0)
            - DIEM_SUDUNG / 5.0 * 50000)                AS DOANH_THU_THUC
    FROM HDBAN
    WHERE CAST(NGAYGIO AS DATE) BETWEEN @TU_NGAY AND @DEN_NGAY;

    -- Doanh thu theo nhân viên
    SELECT
        nv.MANV,
        nv.TEN_NV,
        COUNT(DISTINCT hdb.MAHDB)                               AS SO_HD,
        SUM(hdb.TONGTIENHANG)                                   AS DOANH_THU,
        SUM(hdb.TONGTIENHANG * (1 - hdb.CHIETKHAU / 100.0))    AS DT_THUC
    FROM HDBAN hdb
    JOIN NHANVIEN nv ON nv.MANV = hdb.MANV
    WHERE CAST(hdb.NGAYGIO AS DATE) BETWEEN @TU_NGAY AND @DEN_NGAY
    GROUP BY nv.MANV, nv.TEN_NV
    ORDER BY DT_THUC DESC;

    -- Top 10 sản phẩm bán chạy trong kỳ
    SELECT TOP 10
        sp.TENSP,
        m.TEN_MAU,
        sz.TEN_SIZE,
        SUM(cthdb.SOLUONG_BAN)  AS TONG_SL
    FROM CHITIET_HDBAN cthdb
    JOIN HDBAN           hdb  ON hdb.MAHDB   = cthdb.MAHDB
    JOIN SANPHAM_CHITIET spct ON spct.MASPCT = cthdb.MASPCT
    JOIN SANPHAM         sp   ON sp.MASP     = spct.MASP
    JOIN DANHMUC_MAU     m    ON m.MA_MAU    = spct.MA_MAU
    JOIN DANHMUC_SIZE    sz   ON sz.MA_SIZE  = spct.MA_SIZE
    WHERE CAST(hdb.NGAYGIO AS DATE) BETWEEN @TU_NGAY AND @DEN_NGAY
    GROUP BY sp.TENSP, m.TEN_MAU, sz.TEN_SIZE
    ORDER BY TONG_SL DESC;
END
GO


-- ============================================================
--                        TRIGGERS
-- ============================================================

-- ---------------------------------------------------------------
-- TRIGGER 1: TRG_AFTER_INSERT_CHITIET_HDBAN
-- Sau khi thêm chi tiết bán → tự trừ tồn kho
-- (Phòng trường hợp INSERT trực tiếp không qua SP)
-- ---------------------------------------------------------------
CREATE OR ALTER TRIGGER TRG_AFTER_INSERT_CHITIET_HDBAN
ON CHITIET_HDBAN
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;

    -- Kiểm tra tồn kho đủ không
    IF EXISTS (
        SELECT 1
        FROM inserted i
        JOIN SANPHAM_CHITIET spct ON spct.MASPCT = i.MASPCT
        WHERE spct.SL_TONKHO < i.SOLUONG_BAN
    )
    BEGIN
        RAISERROR(N'Số lượng bán vượt quá tồn kho hiện có.', 16, 1);
        ROLLBACK TRANSACTION;
        RETURN;
    END

    -- Trừ tồn kho
    UPDATE SANPHAM_CHITIET
    SET SL_TONKHO = SL_TONKHO - i.SOLUONG_BAN
    FROM SANPHAM_CHITIET spct
    JOIN inserted i ON i.MASPCT = spct.MASPCT;
END
GO

-- ---------------------------------------------------------------
-- TRIGGER 2: TRG_AFTER_DELETE_CHITIET_HDBAN
-- Khi xóa chi tiết bán → hoàn lại tồn kho
-- ---------------------------------------------------------------
CREATE OR ALTER TRIGGER TRG_AFTER_DELETE_CHITIET_HDBAN
ON CHITIET_HDBAN
AFTER DELETE
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE SANPHAM_CHITIET
    SET SL_TONKHO = SL_TONKHO + d.SOLUONG_BAN
    FROM SANPHAM_CHITIET spct
    JOIN deleted d ON d.MASPCT = spct.MASPCT;
END
GO

-- ---------------------------------------------------------------
-- TRIGGER 3: TRG_AFTER_INSERT_CHITIET_HDNHAP
-- Sau khi thêm chi tiết nhập → cộng tồn kho
-- (Phòng trường hợp INSERT trực tiếp không qua SP)
-- ---------------------------------------------------------------
CREATE OR ALTER TRIGGER TRG_AFTER_INSERT_CHITIET_HDNHAP
ON CHITIET_HDNHAP
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE SANPHAM_CHITIET
    SET SL_TONKHO = SL_TONKHO + i.SOLUONG_NHAP
    FROM SANPHAM_CHITIET spct
    JOIN inserted i ON i.MASPCT = spct.MASPCT;
END
GO

-- ---------------------------------------------------------------
-- TRIGGER 4: TRG_AFTER_DELETE_CHITIET_HDNHAP
-- Khi xóa chi tiết nhập → trừ lại tồn kho
-- ---------------------------------------------------------------
CREATE OR ALTER TRIGGER TRG_AFTER_DELETE_CHITIET_HDNHAP
ON CHITIET_HDNHAP
AFTER DELETE
AS
BEGIN
    SET NOCOUNT ON;

    -- Đảm bảo không âm tồn kho
    IF EXISTS (
        SELECT 1
        FROM deleted d
        JOIN SANPHAM_CHITIET spct ON spct.MASPCT = d.MASPCT
        WHERE spct.SL_TONKHO < d.SOLUONG_NHAP
    )
    BEGIN
        RAISERROR(N'Không thể xóa: tồn kho sẽ âm sau khi hoàn tác nhập hàng.', 16, 1);
        ROLLBACK TRANSACTION;
        RETURN;
    END

    UPDATE SANPHAM_CHITIET
    SET SL_TONKHO = SL_TONKHO - d.SOLUONG_NHAP
    FROM SANPHAM_CHITIET spct
    JOIN deleted d ON d.MASPCT = spct.MASPCT;
END
GO

-- ---------------------------------------------------------------
-- TRIGGER 5: TRG_AFTER_INSERT_HDBAN_DIEM
-- Sau khi lập hóa đơn bán → tự động tích điểm cho khách hàng
-- ---------------------------------------------------------------
CREATE OR ALTER TRIGGER TRG_AFTER_INSERT_HDBAN_DIEM
ON HDBAN
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;

    -- Chỉ tích điểm cho khách có mã (MAKH IS NOT NULL)
    -- và giá trị hóa đơn >= 250.000 VNĐ
    INSERT INTO DIEMTICHLUY (ID, MAKH, MAHDB, DIEM_THAYDOI)
    SELECT
        LEFT(REPLACE(NEWID(), '-', ''), 8),
        i.MAKH,
        i.MAHDB,
        FLOOR(i.TONGTIENHANG / 250000)
    FROM inserted i
    WHERE i.MAKH IS NOT NULL
      AND FLOOR(i.TONGTIENHANG / 250000) > 0;

    -- Trừ điểm đã sử dụng
    INSERT INTO DIEMTICHLUY (ID, MAKH, MAHDB, DIEM_THAYDOI)
    SELECT
        LEFT(REPLACE(NEWID(), '-', ''), 8),
        i.MAKH,
        i.MAHDB,
        -i.DIEM_SUDUNG
    FROM inserted i
    WHERE i.MAKH IS NOT NULL
      AND i.DIEM_SUDUNG > 0;
END
GO

-- ---------------------------------------------------------------
-- TRIGGER 6: TRG_BEFORE_UPDATE_BANGGIA
-- Không cho phép sửa bản ghi giá đã hết hiệu lực
-- ---------------------------------------------------------------
CREATE OR ALTER TRIGGER TRG_BEFORE_UPDATE_BANGGIA
ON BANGGIA
INSTEAD OF UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    -- Ngăn cập nhật bản ghi giá đã đóng (NGAY_KET_THUC không NULL)
    IF EXISTS (
        SELECT 1
        FROM deleted d
        WHERE d.NGAY_KET_THUC IS NOT NULL
    )
    BEGIN
        RAISERROR(N'Không thể sửa bản ghi giá đã hết hiệu lực. Hãy tạo bản ghi giá mới.', 16, 1);
        RETURN;
    END

    -- Nếu hợp lệ, thực hiện UPDATE
    UPDATE BANGGIA
    SET MASPCT         = i.MASPCT,
        DONGIA_BAN     = i.DONGIA_BAN,
        DONGIA_NHAP    = i.DONGIA_NHAP,
        NGAY_BAT_DAU   = i.NGAY_BAT_DAU,
        NGAY_KET_THUC  = i.NGAY_KET_THUC
    FROM BANGGIA bg
    JOIN inserted i ON i.MAGIA = bg.MAGIA;
END
GO

-- ---------------------------------------------------------------
-- TRIGGER 7: TRG_AFTER_UPDATE_SOLUONG_BAN
-- Khi cập nhật số lượng bán → điều chỉnh lại tồn kho
-- ---------------------------------------------------------------
CREATE OR ALTER TRIGGER TRG_AFTER_UPDATE_SOLUONG_BAN
ON CHITIET_HDBAN
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF UPDATE(SOLUONG_BAN)
    BEGIN
        -- Tính chênh lệch và cập nhật tồn kho
        UPDATE SANPHAM_CHITIET
        SET SL_TONKHO = SL_TONKHO + d.SOLUONG_BAN - i.SOLUONG_BAN
        FROM SANPHAM_CHITIET spct
        JOIN inserted i ON i.MASPCT = spct.MASPCT
        JOIN deleted  d ON d.MASPCT = spct.MASPCT;

        -- Kiểm tra không âm sau điều chỉnh
        IF EXISTS (SELECT 1 FROM SANPHAM_CHITIET WHERE SL_TONKHO < 0)
        BEGIN
            RAISERROR(N'Không thể cập nhật: tồn kho sẽ âm.', 16, 1);
            ROLLBACK TRANSACTION;
        END
    END
END
GO

-- ---------------------------------------------------------------
-- TRIGGER 8: TRG_CHECK_NGAY_HOADON_BAN
-- Kiểm tra ngày giờ hóa đơn bán không được trong tương lai
-- ---------------------------------------------------------------
CREATE OR ALTER TRIGGER TRG_CHECK_NGAY_HOADON_BAN
ON HDBAN
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (SELECT 1 FROM inserted WHERE NGAYGIO > GETDATE())
    BEGIN
        RAISERROR(N'Ngày giờ hóa đơn bán không được lớn hơn thời điểm hiện tại.', 16, 1);
        ROLLBACK TRANSACTION;
    END
END
GO

-- ---------------------------------------------------------------
-- TRIGGER 9: TRG_LOG_GIA_THAY_DOI
-- Ghi nhật ký khi giá thay đổi (đóng bản ghi cũ)
-- ---------------------------------------------------------------
CREATE OR ALTER TRIGGER TRG_LOG_GIA_THAY_DOI
ON BANGGIA
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    -- Khi bản ghi giá bị đóng (NGAY_KET_THUC được set), in thông báo log
    IF UPDATE(NGAY_KET_THUC)
    BEGIN
        -- Trong thực tế có thể ghi vào bảng LOG; ở đây dùng PRINT để mô phỏng
        DECLARE @info NVARCHAR(500);
        SELECT @info = N'Giá của MASPCT=' + i.MASPCT
            + N' đã đóng vào ' + CONVERT(NVARCHAR(20), i.NGAY_KET_THUC, 103)
        FROM inserted i
        WHERE i.NGAY_KET_THUC IS NOT NULL;
        IF @info IS NOT NULL PRINT @info;
    END
END
GO


-- ============================================================
-- KIỂM TRA NHANH
-- ============================================================
-- Hiển thị danh sách Views, SPs, Triggers đã tạo
SELECT 'VIEW'             AS LOAI, name AS TEN FROM sys.views
  WHERE name LIKE 'V_%'
UNION ALL
SELECT 'STORED PROCEDURE' AS LOAI, name AS TEN FROM sys.procedures
  WHERE name LIKE 'SP_%'
UNION ALL
SELECT 'TRIGGER'          AS LOAI, name AS TEN FROM sys.triggers
  WHERE name LIKE 'TRG_%'
ORDER BY LOAI, TEN;
GO
