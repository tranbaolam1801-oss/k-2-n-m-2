-- =============================================
-- SCRIPT_DULIEU_THEO_RANG_BUOC_FINAL.sql
-- Mục tiêu:
-- 1) Sinh dữ liệu phù hợp các ràng buộc trong file "ràng buộc.docx"
-- 2) Sửa các proc để tránh trùng PK / UNIQUE / FK
-- 3) BANGGIA có nhiều đợt giá, NGAY_KET_THUC hợp lý
-- 4) HDBAN / HDNHAP / bảng chi tiết / điểm / thanh toán bám theo ràng buộc
-- 5) Đồng bộ MASPCT = CHAR(10) trong toàn bộ script
-- =============================================

SET NOCOUNT ON;
GO

IF OBJECT_ID('tempdb..##Tally') IS NOT NULL DROP TABLE ##Tally;
GO

WITH
E1 AS (SELECT 1 AS n UNION ALL SELECT 1),
E2 AS (SELECT 1 AS n FROM E1 a CROSS JOIN E1 b),
E4 AS (SELECT 1 AS n FROM E2 a CROSS JOIN E2 b),
E8 AS (SELECT 1 AS n FROM E4 a CROSS JOIN E4 b),
E16 AS (SELECT 1 AS n FROM E8 a CROSS JOIN E8 b),
E20 AS (SELECT 1 AS n FROM E16 a CROSS JOIN E4 b)
SELECT TOP (1000000)
    ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS n
INTO ##Tally
FROM E20;
GO

CREATE UNIQUE CLUSTERED INDEX IX_Tally_n ON ##Tally(n);
GO

/* =========================================================
   1. NHACUNGCAP
   - MA_NCC CHAR(8): NCC00001
   - TENNCC UNIQUE
   - STK_NCC numeric 8-20, UNIQUE
   - SDT_NCC 10 số, UNIQUE
========================================================= */
CREATE OR ALTER PROC usp_dump_NHACUNGCAP @sodong INT
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @Ten TABLE (rn INT IDENTITY(1,1), val NVARCHAR(50));
    INSERT INTO @Ten(val) VALUES
    (N'Minh Phát'),(N'Hoàng Long'),(N'An Khang'),(N'Phúc Lộc'),(N'Thành Công'),
    (N'Đại Phát'),(N'Hưng Thịnh'),(N'Bảo Tín'),(N'Gia Phát'),(N'Tân Tiến'),
    (N'Thịnh Vượng'),(N'An Phú'),(N'Triều Phát'),(N'Ngọc Hà'),(N'Kim Long');

    DECLARE @DiaChi TABLE (rn INT IDENTITY(1,1), val NVARCHAR(100));
    INSERT INTO @DiaChi(val) VALUES
    (N'Hà Nội'),(N'Hồ Chí Minh'),(N'Đà Nẵng'),(N'Hải Phòng'),(N'Cần Thơ'),
    (N'Bình Dương'),(N'Đồng Nai'),(N'Khánh Hòa'),(N'Huế'),(N'Quảng Nam');

    DECLARE @offset INT = ISNULL((SELECT MAX(CAST(RIGHT(MA_NCC, 5) AS INT)) FROM NHACUNGCAP), 0);

    INSERT INTO NHACUNGCAP (MA_NCC, TENNCC, DIACHI_NCC, STK_NCC, SDT_NCC)
    SELECT
        'NCC' + RIGHT('00000' + CAST(@offset + t.n AS VARCHAR(5)), 5),
        ten.val + N' ' + CAST(@offset + t.n AS NVARCHAR(10)),
        dc.val,
        CAST(70000000 + @offset + t.n AS VARCHAR(20)),
        '0' + RIGHT('000000000' + CAST(100000000 + @offset + t.n AS VARCHAR(9)), 9)
    FROM (SELECT TOP (@sodong) n FROM ##Tally ORDER BY n) t
    JOIN @Ten ten   ON ten.rn = ((t.n - 1) % (SELECT COUNT(*) FROM @Ten)) + 1
    JOIN @DiaChi dc ON dc.rn  = ((t.n - 1) % (SELECT COUNT(*) FROM @DiaChi)) + 1
    WHERE NOT EXISTS (
        SELECT 1
        FROM NHACUNGCAP x
        WHERE x.MA_NCC = 'NCC' + RIGHT('00000' + CAST(@offset + t.n AS VARCHAR(5)), 5)
           OR x.TENNCC = ten.val + N' ' + CAST(@offset + t.n AS NVARCHAR(10))
           OR x.STK_NCC = CAST(70000000 + @offset + t.n AS VARCHAR(20))
           OR x.SDT_NCC = '0' + RIGHT('000000000' + CAST(100000000 + @offset + t.n AS VARCHAR(9)), 9)
    );

    RAISERROR(N'✔ NHACUNGCAP: %d dòng', 0, 1, @sodong) WITH NOWAIT;
END
GO

/* =========================================================
   2. LOAI_SANPHAM
   - MALOAISP CHAR(6): LSP001
   - TENLOAISP UNIQUE
========================================================= */
CREATE OR ALTER PROC usp_dump_LOAI_SANPHAM @sodong INT
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @Ten TABLE (rn INT IDENTITY(1,1), val NVARCHAR(150));
    INSERT INTO @Ten(val) VALUES
    (N'Áo thun'),(N'Áo sơ mi'),(N'Áo khoác'),(N'Quần jean'),(N'Quần tây'),
    (N'Chân váy'),(N'Đầm'),(N'Giày thể thao'),(N'Giày công sở'),(N'Đồ bộ'),
    (N'Đồ ngủ'),(N'Phụ kiện');

    DECLARE @offset INT = ISNULL((SELECT MAX(CAST(RIGHT(MALOAISP, 3) AS INT)) FROM LOAI_SANPHAM), 0);

    INSERT INTO LOAI_SANPHAM (MALOAISP, TENLOAISP)
    SELECT
        'LSP' + RIGHT('000' + CAST(@offset + t.n AS VARCHAR(3)), 3),
        ten.val + N' ' + CAST(@offset + t.n AS NVARCHAR(10))
    FROM (SELECT TOP (@sodong) n FROM ##Tally ORDER BY n) t
    JOIN @Ten ten ON ten.rn = ((t.n - 1) % (SELECT COUNT(*) FROM @Ten)) + 1
    WHERE NOT EXISTS (
        SELECT 1
        FROM LOAI_SANPHAM x
        WHERE x.MALOAISP = 'LSP' + RIGHT('000' + CAST(@offset + t.n AS VARCHAR(3)), 3)
           OR x.TENLOAISP = ten.val + N' ' + CAST(@offset + t.n AS NVARCHAR(10))
    );

    RAISERROR(N'✔ LOAI_SANPHAM: %d dòng', 0, 1, @sodong) WITH NOWAIT;
END
GO

/* =========================================================
   3. DANHMUC_MAU
   - MA_MAU CHAR(4): M001
   - TEN_MAU UNIQUE
========================================================= */
CREATE OR ALTER PROC usp_dump_MAU @sodong INT
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @Ten TABLE (rn INT IDENTITY(1,1), val NVARCHAR(50));
    INSERT INTO @Ten(val) VALUES
    (N'Đỏ'),(N'Xanh'),(N'Vàng'),(N'Trắng'),(N'Đen'),(N'Hồng'),
    (N'Tím'),(N'Nâu'),(N'Xám'),(N'Be'),(N'Cam'),(N'Xanh navy');

    DECLARE @offset INT = ISNULL((SELECT MAX(CAST(RIGHT(MA_MAU, 3) AS INT)) FROM DANHMUC_MAU), 0);

    INSERT INTO DANHMUC_MAU (MA_MAU, TEN_MAU)
    SELECT
        'M' + RIGHT('000' + CAST(@offset + t.n AS VARCHAR(3)), 3),
        ten.val + N' ' + CAST(@offset + t.n AS NVARCHAR(10))
    FROM (SELECT TOP (@sodong) n FROM ##Tally ORDER BY n) t
    JOIN @Ten ten ON ten.rn = ((t.n - 1) % (SELECT COUNT(*) FROM @Ten)) + 1
    WHERE NOT EXISTS (
        SELECT 1
        FROM DANHMUC_MAU x
        WHERE x.MA_MAU = 'M' + RIGHT('000' + CAST(@offset + t.n AS VARCHAR(3)), 3)
           OR x.TEN_MAU = ten.val + N' ' + CAST(@offset + t.n AS NVARCHAR(10))
    );

    RAISERROR(N'✔ DANHMUC_MAU: %d dòng', 0, 1, @sodong) WITH NOWAIT;
END
GO

/* =========================================================
   4. DANHMUC_SIZE
   - MA_SIZE CHAR(4): S001
   - TEN_SIZE UNIQUE
========================================================= */
CREATE OR ALTER PROC usp_dump_SIZE @sodong INT
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @Ten TABLE (rn INT IDENTITY(1,1), val NVARCHAR(10));
    INSERT INTO @Ten(val) VALUES
    (N'XS'),(N'S'),(N'M'),(N'L'),(N'XL'),(N'XXL'),(N'28'),(N'29'),(N'30'),(N'31');

    DECLARE @offset INT = ISNULL((SELECT MAX(CAST(RIGHT(MA_SIZE, 3) AS INT)) FROM DANHMUC_SIZE), 0);

    INSERT INTO DANHMUC_SIZE (MA_SIZE, TEN_SIZE)
    SELECT
        'S' + RIGHT('000' + CAST(@offset + t.n AS VARCHAR(3)), 3),
        ten.val + CASE WHEN t.n > (SELECT COUNT(*) FROM @Ten)
                       THEN CAST(@offset + t.n AS NVARCHAR(10))
                       ELSE N'' END
    FROM (SELECT TOP (@sodong) n FROM ##Tally ORDER BY n) t
    JOIN @Ten ten ON ten.rn = ((t.n - 1) % (SELECT COUNT(*) FROM @Ten)) + 1
    WHERE NOT EXISTS (
        SELECT 1
        FROM DANHMUC_SIZE x
        WHERE x.MA_SIZE = 'S' + RIGHT('000' + CAST(@offset + t.n AS VARCHAR(3)), 3)
           OR x.TEN_SIZE = ten.val + CASE WHEN t.n > (SELECT COUNT(*) FROM @Ten)
                                          THEN CAST(@offset + t.n AS NVARCHAR(10))
                                          ELSE N'' END
    );

    RAISERROR(N'✔ DANHMUC_SIZE: %d dòng', 0, 1, @sodong) WITH NOWAIT;
END
GO

/* =========================================================
   5. NHANVIEN
   - MANV CHAR(6): NV0001
   - SDT_NV 10 số, bắt đầu 0, UNIQUE
========================================================= */
CREATE OR ALTER PROC usp_dump_NHANVIEN @sodong INT
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @Ten TABLE (rn INT IDENTITY(1,1), val NVARCHAR(50));
    INSERT INTO @Ten(val) VALUES
    (N'Nguyễn Văn A'),(N'Trần Văn B'),(N'Lê Văn C'),(N'Phạm Văn D'),
    (N'Võ Văn E'),(N'Đặng Văn F'),(N'Nguyễn Thị G'),(N'Trần Thị H'),
    (N'Lê Thị I'),(N'Phạm Thị K');

    DECLARE @offset INT = ISNULL((SELECT MAX(CAST(RIGHT(MANV, 4) AS INT)) FROM NHANVIEN), 0);

    INSERT INTO NHANVIEN (MANV, TEN_NV, SDT_NV, DIACHINV)
    SELECT
        'NV' + RIGHT('0000' + CAST(@offset + t.n AS VARCHAR(4)), 4),
        ten.val + N' ' + CAST(@offset + t.n AS NVARCHAR(10)),
        '0' + RIGHT('000000000' + CAST(200000000 + @offset + t.n AS VARCHAR(9)), 9),
        CASE WHEN t.n % 4 = 0 THEN NULL ELSE N'Địa chỉ NV ' + CAST(@offset + t.n AS NVARCHAR(10)) END
    FROM (SELECT TOP (@sodong) n FROM ##Tally ORDER BY n) t
    JOIN @Ten ten ON ten.rn = ((t.n - 1) % (SELECT COUNT(*) FROM @Ten)) + 1
    WHERE NOT EXISTS (
        SELECT 1
        FROM NHANVIEN x
        WHERE x.MANV = 'NV' + RIGHT('0000' + CAST(@offset + t.n AS VARCHAR(4)), 4)
           OR x.SDT_NV = '0' + RIGHT('000000000' + CAST(200000000 + @offset + t.n AS VARCHAR(9)), 9)
    );

    RAISERROR(N'✔ NHANVIEN: %d dòng', 0, 1, @sodong) WITH NOWAIT;
END
GO

/* =========================================================
   6. KHACHHANG
   - MAKH CHAR(8): KH000001
   - SDT 10 số, bắt đầu 0, UNIQUE
========================================================= */
CREATE OR ALTER PROC usp_dump_KHACHHANG @sodong INT
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @offset INT = ISNULL((SELECT MAX(CAST(RIGHT(MAKH, 6) AS INT)) FROM KHACHHANG), 0);

    INSERT INTO KHACHHANG (MAKH, TENKH, SDT, DIACHIKH)
    SELECT
        'KH' + RIGHT('000000' + CAST(@offset + t.n AS VARCHAR(6)), 6),
        N'Khách hàng ' + CAST(@offset + t.n AS NVARCHAR(10)),
        '0' + RIGHT('000000000' + CAST(300000000 + @offset + t.n AS VARCHAR(9)), 9),
        CASE WHEN t.n % 5 = 0 THEN NULL ELSE N'Địa chỉ KH ' + CAST(@offset + t.n AS NVARCHAR(10)) END
    FROM (SELECT TOP (@sodong) n FROM ##Tally ORDER BY n) t
    WHERE NOT EXISTS (
        SELECT 1
        FROM KHACHHANG x
        WHERE x.MAKH = 'KH' + RIGHT('000000' + CAST(@offset + t.n AS VARCHAR(6)), 6)
           OR x.SDT = '0' + RIGHT('000000000' + CAST(300000000 + @offset + t.n AS VARCHAR(9)), 9)
    );

    RAISERROR(N'✔ KHACHHANG: %d dòng', 0, 1, @sodong) WITH NOWAIT;
END
GO

/* =========================================================
   7. SANPHAM
   - MASP CHAR(8): SP000001
   - DVT NOT NULL, mặc định N'Cái'
   - FK MALOAISP
========================================================= */
CREATE OR ALTER PROC usp_dump_SANPHAM @sodong INT
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @Loai TABLE (MALOAISP CHAR(6), rn INT PRIMARY KEY);
    INSERT INTO @Loai
    SELECT MALOAISP, ROW_NUMBER() OVER (ORDER BY MALOAISP)
    FROM LOAI_SANPHAM;

    DECLARE @cnt_loai INT = (SELECT COUNT(*) FROM @Loai);
    IF @cnt_loai = 0
    BEGIN
        RAISERROR(N'❌ LOAI_SANPHAM đang rỗng.', 16, 1);
        RETURN;
    END;

    DECLARE @offset INT = ISNULL((SELECT MAX(CAST(RIGHT(MASP, 6) AS INT)) FROM SANPHAM), 0);

    INSERT INTO SANPHAM (MASP, TENSP, DVT, MALOAISP)
    SELECT
        'SP' + RIGHT('000000' + CAST(@offset + t.n AS VARCHAR(6)), 6),
        N'Sản phẩm ' + CAST(@offset + t.n AS NVARCHAR(10)),
        N'Cái',
        l.MALOAISP
    FROM (SELECT TOP (@sodong) n FROM ##Tally ORDER BY n) t
    JOIN @Loai l ON l.rn = ((t.n - 1) % @cnt_loai) + 1
    WHERE NOT EXISTS (
        SELECT 1
        FROM SANPHAM x
        WHERE x.MASP = 'SP' + RIGHT('000000' + CAST(@offset + t.n AS VARCHAR(6)), 6)
    );

    RAISERROR(N'✔ SANPHAM: %d dòng', 0, 1, @sodong) WITH NOWAIT;
END
GO

/* =========================================================
   8. SANPHAM_CHITIET
   - MASPCT CHAR(10): CT00000001
   - UNIQUE(MASP, MA_MAU, MA_SIZE)
   - SL_TONKHO >= 0
========================================================= */
CREATE OR ALTER PROC usp_dump_SPCT @sodong INT
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @SP TABLE (MASP CHAR(8), rn INT PRIMARY KEY);
    DECLARE @MAU TABLE (MA_MAU CHAR(4), rn INT PRIMARY KEY);
    DECLARE @SIZE TABLE (MA_SIZE CHAR(4), rn INT PRIMARY KEY);

    INSERT INTO @SP   SELECT MASP, ROW_NUMBER() OVER (ORDER BY MASP) FROM SANPHAM;
    INSERT INTO @MAU  SELECT MA_MAU, ROW_NUMBER() OVER (ORDER BY MA_MAU) FROM DANHMUC_MAU;
    INSERT INTO @SIZE SELECT MA_SIZE, ROW_NUMBER() OVER (ORDER BY MA_SIZE) FROM DANHMUC_SIZE;

    DECLARE @cnt_sp INT = (SELECT COUNT(*) FROM @SP);
    DECLARE @cnt_mau INT = (SELECT COUNT(*) FROM @MAU);
    DECLARE @cnt_size INT = (SELECT COUNT(*) FROM @SIZE);

    IF @cnt_sp = 0 OR @cnt_mau = 0 OR @cnt_size = 0
    BEGIN
        RAISERROR(N'❌ SANPHAM / DANHMUC_MAU / DANHMUC_SIZE đang rỗng.', 16, 1);
        RETURN;
    END;

    DECLARE @max_unique INT = @cnt_sp * @cnt_mau * @cnt_size;
    IF @sodong > @max_unique SET @sodong = @max_unique;

    DECLARE @offset INT = ISNULL((SELECT MAX(CAST(RIGHT(MASPCT, 8) AS INT)) FROM SANPHAM_CHITIET), 0);
    DECLARE @base INT = @cnt_mau * @cnt_size;

    INSERT INTO SANPHAM_CHITIET (MASPCT, MASP, MA_MAU, MA_SIZE, SL_TONKHO)
    SELECT
        'CT' + RIGHT('00000000' + CAST(@offset + ROW_NUMBER() OVER (ORDER BY t.n) AS VARCHAR(8)), 8),
        sp.MASP,
        mau.MA_MAU,
        sz.MA_SIZE,
        ((t.n * 11) % 150)
    FROM (SELECT TOP (@sodong) n FROM ##Tally ORDER BY n) t
    JOIN @SP sp    ON sp.rn  = ((t.n - 1) / @base) % @cnt_sp + 1
    JOIN @MAU mau  ON mau.rn = ((t.n - 1) / @cnt_size) % @cnt_mau + 1
    JOIN @SIZE sz  ON sz.rn  = ((t.n - 1) % @cnt_size) + 1
    WHERE NOT EXISTS (
        SELECT 1
        FROM SANPHAM_CHITIET x
        WHERE x.MASP = sp.MASP AND x.MA_MAU = mau.MA_MAU AND x.MA_SIZE = sz.MA_SIZE
    );

    RAISERROR(N'✔ SANPHAM_CHITIET: %d dòng', 0, 1, @sodong) WITH NOWAIT;
END
GO

/* =========================================================
   9. BANGGIA
   - MAGIA CHAR(8): G0000001
   - MASPCT CHAR(10)
   - UNIQUE(MASPCT, NGAY_BAT_DAU)
   - NGAY_KET_THUC >= NGAY_BAT_DAU hoặc NULL
   - DONGIA_BAN / DONGIA_NHAP >= 0
========================================================= */
CREATE OR ALTER PROC usp_dump_BANGGIA @sodong INT
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @SPCT TABLE (MASPCT CHAR(10), rn INT PRIMARY KEY);
    INSERT INTO @SPCT
    SELECT MASPCT, ROW_NUMBER() OVER (ORDER BY MASPCT)
    FROM SANPHAM_CHITIET;

    DECLARE @cnt_spct INT = (SELECT COUNT(*) FROM @SPCT);
    IF @cnt_spct = 0
    BEGIN
        RAISERROR(N'❌ SANPHAM_CHITIET đang rỗng.', 16, 1);
        RETURN;
    END;

    DECLARE @offset INT = ISNULL((SELECT MAX(CAST(RIGHT(MAGIA, 7) AS INT)) FROM BANGGIA), 0);

    ;WITH Gen AS (
        SELECT
            s.MASPCT,
            s.rn AS rn_spct,
            ((t.n - 1) / @cnt_spct) + 1 AS dot_gia,
            t.n AS seq
        FROM ##Tally t
        JOIN @SPCT s ON s.rn = ((t.n - 1) % @cnt_spct) + 1
        WHERE t.n <= @sodong
    ),
    PriceSeed AS (
        SELECT
            MASPCT,
            rn_spct,
            dot_gia,
            seq,
            DATEADD(DAY, (dot_gia - 1) * 120 + (rn_spct % 19), CAST('2019-01-01' AS DATE)) AS NGAY_BAT_DAU,
            CAST(50000 + ((rn_spct * 137 + dot_gia * 211) % 250000) AS DECIMAL(15,2)) AS BAN_RAW,
            CAST(30000 + ((rn_spct * 101 + dot_gia * 151) % 150000) AS DECIMAL(15,2)) AS NHAP_RAW
        FROM Gen
    ),
    FinalData AS (
        SELECT
            MASPCT,
            dot_gia,
            seq,
            NGAY_BAT_DAU,
            LEAD(NGAY_BAT_DAU) OVER (PARTITION BY MASPCT ORDER BY dot_gia) AS NEXT_START,
            CASE WHEN BAN_RAW > NHAP_RAW THEN BAN_RAW ELSE NHAP_RAW + 10000 END AS DONGIA_BAN,
            CASE WHEN NHAP_RAW < BAN_RAW THEN NHAP_RAW ELSE BAN_RAW - 10000 END AS DONGIA_NHAP
        FROM PriceSeed
    )
    INSERT INTO BANGGIA (MAGIA, MASPCT, DONGIA_BAN, DONGIA_NHAP, NGAY_BAT_DAU, NGAY_KET_THUC)
    SELECT
        'G' + RIGHT('0000000' + CAST(@offset + ROW_NUMBER() OVER (ORDER BY seq) AS VARCHAR(7)), 7),
        MASPCT,
        DONGIA_BAN,
        DONGIA_NHAP,
        NGAY_BAT_DAU,
        CASE WHEN NEXT_START IS NULL THEN NULL ELSE DATEADD(DAY, -1, NEXT_START) END
    FROM FinalData f
    WHERE NOT EXISTS (
        SELECT 1
        FROM BANGGIA x
        WHERE x.MASPCT = f.MASPCT
          AND x.NGAY_BAT_DAU = f.NGAY_BAT_DAU
    );

    RAISERROR(N'✔ BANGGIA: %d dòng', 0, 1, @sodong) WITH NOWAIT;
END
GO

/* =========================================================
   10. HDBAN
   - MAHDB CHAR(10): HDB0000001
   - MAKH có thể NULL
   - MANV NOT NULL
   - NGAYGIO <= GETDATE()
   - CHIETKHAU 0..100
   - DIEM_SUDUNG >= 0
   - TIENKHACHDUA >= 0
========================================================= */
CREATE OR ALTER PROC usp_dump_HDBAN @sodong INT
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @KH TABLE (MAKH CHAR(8), rn INT PRIMARY KEY);
    DECLARE @NV TABLE (MANV CHAR(6), rn INT PRIMARY KEY);

    INSERT INTO @KH SELECT MAKH, ROW_NUMBER() OVER (ORDER BY MAKH) FROM KHACHHANG;
    INSERT INTO @NV SELECT MANV, ROW_NUMBER() OVER (ORDER BY MANV) FROM NHANVIEN;

    DECLARE @cnt_kh INT = (SELECT COUNT(*) FROM @KH);
    DECLARE @cnt_nv INT = (SELECT COUNT(*) FROM @NV);

    IF @cnt_nv = 0
    BEGIN
        RAISERROR(N'❌ NHANVIEN đang rỗng.', 16, 1);
        RETURN;
    END;

    DECLARE @offset INT = ISNULL((SELECT MAX(CAST(RIGHT(MAHDB, 7) AS INT)) FROM HDBAN), 0);

    INSERT INTO HDBAN (MAHDB, MAKH, MANV, NGAYGIO, TONGTIENHANG, CHIETKHAU, DIEM_SUDUNG, TIENKHACHDUA)
    SELECT
        'HDB' + RIGHT('0000000' + CAST(@offset + t.n AS VARCHAR(7)), 7),
        CASE WHEN @cnt_kh = 0 OR t.n % 9 = 0 THEN NULL ELSE kh.MAKH END,
        nv.MANV,
        DATEADD(MINUTE, -((t.n * 17) % 525600), GETDATE()),
        CAST(0 AS DECIMAL(15,2)),
        CAST(CASE WHEN t.n % 10 = 0 THEN 10 ELSE 0 END AS DECIMAL(5,2)),
        CASE WHEN t.n % 13 = 0 THEN 5 ELSE 0 END,
        CAST(0 AS DECIMAL(15,2))
    FROM (SELECT TOP (@sodong) n FROM ##Tally ORDER BY n) t
    LEFT JOIN @KH kh ON @cnt_kh > 0 AND kh.rn = ((t.n - 1) % @cnt_kh) + 1
    JOIN @NV nv ON nv.rn = ((t.n - 1) % @cnt_nv) + 1
    WHERE NOT EXISTS (
        SELECT 1
        FROM HDBAN x
        WHERE x.MAHDB = 'HDB' + RIGHT('0000000' + CAST(@offset + t.n AS VARCHAR(7)), 7)
    );

    RAISERROR(N'✔ HDBAN: %d dòng', 0, 1, @sodong) WITH NOWAIT;
END
GO

/* =========================================================
   11. CHITIET_HDBAN
   - PK(MAHDB, MASPCT)
   - MASPCT CHAR(10)
   - SOLUONG_BAN > 0
========================================================= */
CREATE OR ALTER PROC usp_dump_CTHDBAN @sodong INT
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @HD TABLE (MAHDB CHAR(10), rn INT PRIMARY KEY);
    DECLARE @SPCT TABLE (MASPCT CHAR(10), rn INT PRIMARY KEY);

    INSERT INTO @HD SELECT MAHDB, ROW_NUMBER() OVER (ORDER BY MAHDB) FROM HDBAN;
    INSERT INTO @SPCT SELECT MASPCT, ROW_NUMBER() OVER (ORDER BY MASPCT) FROM SANPHAM_CHITIET;

    DECLARE @cnt_hd INT = (SELECT COUNT(*) FROM @HD);
    DECLARE @cnt_spct INT = (SELECT COUNT(*) FROM @SPCT);

    IF @cnt_hd = 0 OR @cnt_spct = 0
    BEGIN
        RAISERROR(N'❌ HDBAN hoặc SANPHAM_CHITIET đang rỗng.', 16, 1);
        RETURN;
    END;

    DECLARE @max_unique BIGINT = CAST(@cnt_hd AS BIGINT) * CAST(@cnt_spct AS BIGINT);
    IF @sodong > @max_unique SET @sodong = CAST(@max_unique AS INT);

    INSERT INTO CHITIET_HDBAN (MAHDB, MASPCT, SOLUONG_BAN)
    SELECT
        hd.MAHDB,
        sp.MASPCT,
        ((t.n * 3) % 5) + 1
    FROM (SELECT TOP (@sodong) n FROM ##Tally ORDER BY n) t
    JOIN @HD hd   ON hd.rn = ((t.n - 1) / @cnt_spct) % @cnt_hd + 1
    JOIN @SPCT sp ON sp.rn = ((t.n - 1) % @cnt_spct) + 1
    WHERE NOT EXISTS (
        SELECT 1
        FROM CHITIET_HDBAN x
        WHERE x.MAHDB = hd.MAHDB AND x.MASPCT = sp.MASPCT
    );

    RAISERROR(N'✔ CHITIET_HDBAN: %d dòng', 0, 1, @sodong) WITH NOWAIT;
END
GO

/* =========================================================
   12. HDNHAP
   Dùng cột: MAHDN, MA_NCC, MANV, NGAYGIO_NK, CHIETKHAU, TONGTIEN
========================================================= */
CREATE OR ALTER PROC usp_dump_HDNHAP @sodong INT
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @NCC TABLE (MA_NCC CHAR(8), rn INT PRIMARY KEY);
    DECLARE @NV TABLE (MANV CHAR(6), rn INT PRIMARY KEY);

    INSERT INTO @NCC SELECT MA_NCC, ROW_NUMBER() OVER (ORDER BY MA_NCC) FROM NHACUNGCAP;
    INSERT INTO @NV  SELECT MANV, ROW_NUMBER() OVER (ORDER BY MANV) FROM NHANVIEN;

    DECLARE @cnt_ncc INT = (SELECT COUNT(*) FROM @NCC);
    DECLARE @cnt_nv INT = (SELECT COUNT(*) FROM @NV);

    IF @cnt_ncc = 0 OR @cnt_nv = 0
    BEGIN
        RAISERROR(N'❌ NHACUNGCAP hoặc NHANVIEN đang rỗng.', 16, 1);
        RETURN;
    END;

    DECLARE @offset INT = ISNULL((SELECT MAX(CAST(RIGHT(MAHDN, 7) AS INT)) FROM HDNHAP), 0);

    INSERT INTO HDNHAP (MAHDN, MA_NCC, MANV, NGAYGIO_NK, CHIETKHAU, TONGTIEN)
    SELECT
        'HDN' + RIGHT('0000000' + CAST(@offset + t.n AS VARCHAR(7)), 7),
        ncc.MA_NCC,
        nv.MANV,
        DATEADD(MINUTE, -((t.n * 29) % 525600), GETDATE()),
        CAST(CASE WHEN t.n % 8 = 0 THEN 5 ELSE 0 END AS DECIMAL(5,2)),
        CAST(0 AS DECIMAL(15,2))
    FROM (SELECT TOP (@sodong) n FROM ##Tally ORDER BY n) t
    JOIN @NCC ncc ON ncc.rn = ((t.n - 1) % @cnt_ncc) + 1
    JOIN @NV  nv  ON nv.rn  = ((t.n - 1) % @cnt_nv) + 1
    WHERE NOT EXISTS (
        SELECT 1
        FROM HDNHAP x
        WHERE x.MAHDN = 'HDN' + RIGHT('0000000' + CAST(@offset + t.n AS VARCHAR(7)), 7)
    );

    RAISERROR(N'✔ HDNHAP: %d dòng', 0, 1, @sodong) WITH NOWAIT;
END
GO

/* =========================================================
   13. CHITIET_HDNHAP
   - PK(MAHDN, MASPCT)
   - MASPCT CHAR(10)
   - SOLUONG_NHAP > 0
========================================================= */
CREATE OR ALTER PROC usp_dump_CTHDNHAP @sodong INT
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @HD TABLE (MAHDN CHAR(10), rn INT PRIMARY KEY);
    DECLARE @SPCT TABLE (MASPCT CHAR(10), rn INT PRIMARY KEY);

    INSERT INTO @HD SELECT MAHDN, ROW_NUMBER() OVER (ORDER BY MAHDN) FROM HDNHAP;
    INSERT INTO @SPCT SELECT MASPCT, ROW_NUMBER() OVER (ORDER BY MASPCT) FROM SANPHAM_CHITIET;

    DECLARE @cnt_hd INT = (SELECT COUNT(*) FROM @HD);
    DECLARE @cnt_spct INT = (SELECT COUNT(*) FROM @SPCT);

    IF @cnt_hd = 0 OR @cnt_spct = 0
    BEGIN
        RAISERROR(N'❌ HDNHAP hoặc SANPHAM_CHITIET đang rỗng.', 16, 1);
        RETURN;
    END;

    DECLARE @max_unique BIGINT = CAST(@cnt_hd AS BIGINT) * CAST(@cnt_spct AS BIGINT);
    IF @sodong > @max_unique SET @sodong = CAST(@max_unique AS INT);

    INSERT INTO CHITIET_HDNHAP (MAHDN, MASPCT, SOLUONG_NHAP)
    SELECT
        hd.MAHDN,
        sp.MASPCT,
        ((t.n * 7) % 20) + 1
    FROM (SELECT TOP (@sodong) n FROM ##Tally ORDER BY n) t
    JOIN @HD hd   ON hd.rn = ((t.n - 1) / @cnt_spct) % @cnt_hd + 1
    JOIN @SPCT sp ON sp.rn = ((t.n - 1) % @cnt_spct) + 1
    WHERE NOT EXISTS (
        SELECT 1
        FROM CHITIET_HDNHAP x
        WHERE x.MAHDN = hd.MAHDN AND x.MASPCT = sp.MASPCT
    );

    RAISERROR(N'✔ CHITIET_HDNHAP: %d dòng', 0, 1, @sodong) WITH NOWAIT;
END
GO

/* =========================================================
   14. THANHTOAN
   - MATT CHAR(5): T0001
   - FK MAHDN
   - NGAYTHANHTOAN <= GETDATE()
   - SOTIENTRA > 0
========================================================= */
-- =============================================
-- 15. THANH TOÁN (FIXED)
-- =============================================
CREATE OR ALTER PROC usp_dump_THANHTOAN @sodong INT
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @offset INT = ISNULL(
        (SELECT MAX(CAST(SUBSTRING(MATT, 3, 8) AS INT)) FROM THANHTOAN),
        0
    );

    INSERT INTO THANHTOAN (MATT, MAHDN, NGAYTHANHTOAN, SOTIENTRA)
    SELECT
        'TT' + RIGHT('00000000' + CAST(@offset + t.n AS CHAR(10)), 8),
        hd.MAHDN,
        DATEADD(DAY, -(t.n % 365), GETDATE()),
        CAST(ABS(CHECKSUM(NEWID())) % 3000000 + 100000 AS DECIMAL(15,2))
    FROM (SELECT TOP (@sodong) n FROM ##Tally) t
    CROSS APPLY (SELECT TOP 1 MAHDN FROM HDNHAP ORDER BY NEWID()) hd;

    RAISERROR(N'✔ DONE: THANHTOAN (%d dòng)', 0, 1, @sodong) WITH NOWAIT;
END
GO


/* =========================================================
   15. DIEMTICHLUY
   - ID CHAR(10): TL00000001
   - FK MAKH, MAHDB
   - DIEM_THAYDOI <> 0
========================================================= */
CREATE OR ALTER PROC usp_dump_DIEM @sodong INT
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @offset INT = ISNULL((SELECT MAX(CAST(RIGHT(ID, 8) AS INT)) FROM DIEMTICHLUY), 0);

    ;WITH Src AS (
        SELECT TOP (@sodong)
            h.MAHDB,
            h.MAKH,
            h.TONGTIENHANG,
            h.DIEM_SUDUNG,
            ROW_NUMBER() OVER (ORDER BY h.MAHDB) AS rn
        FROM HDBAN h
        WHERE h.MAKH IS NOT NULL
          AND NOT EXISTS (SELECT 1 FROM DIEMTICHLUY d WHERE d.MAHDB = h.MAHDB)
        ORDER BY h.MAHDB
    )
    INSERT INTO DIEMTICHLUY (ID, MAKH, MAHDB, DIEM_THAYDOI)
    SELECT
        'TL' + RIGHT('00000000' + CAST(@offset + rn AS VARCHAR(8)), 8),
        MAKH,
        MAHDB,
        CASE
            WHEN DIEM_SUDUNG = 5 THEN -5
            WHEN TONGTIENHANG >= 250000 THEN 1
            ELSE 1
        END
    FROM Src
    WHERE CASE
            WHEN DIEM_SUDUNG = 5 THEN -5
            WHEN TONGTIENHANG >= 250000 THEN 1
            ELSE 1
          END <> 0;

    RAISERROR(N'✔ DIEMTICHLUY: tối đa %d dòng', 0, 1, @sodong) WITH NOWAIT;
END
GO

/* =========================================================
   16. Đồng bộ tổng tiền HDBAN từ chi tiết + giá hiện hành
========================================================= */
CREATE OR ALTER PROC usp_sync_HDBAN_TONGTIEN
AS
BEGIN
    SET NOCOUNT ON;

    ;WITH GiaHienHanh AS (
        SELECT
            bg.MASPCT,
            bg.DONGIA_BAN,
            ROW_NUMBER() OVER (
                PARTITION BY bg.MASPCT
                ORDER BY bg.NGAY_BAT_DAU DESC, bg.MAGIA DESC
            ) AS rn
        FROM BANGGIA bg
    ),
    TienHang AS (
        SELECT
            ct.MAHDB,
            SUM(CAST(ct.SOLUONG_BAN * gh.DONGIA_BAN AS DECIMAL(15,2))) AS TONGTIENHANG
        FROM CHITIET_HDBAN ct
        JOIN GiaHienHanh gh ON gh.MASPCT = ct.MASPCT AND gh.rn = 1
        GROUP BY ct.MAHDB
    )
    UPDATE h
    SET
        h.TONGTIENHANG = ISNULL(t.TONGTIENHANG, 0),
        h.TIENKHACHDUA = CASE
                            WHEN ISNULL(t.TONGTIENHANG, 0) = 0 THEN 0
                            ELSE CAST(
                                ISNULL(t.TONGTIENHANG, 0)
                                - (ISNULL(t.TONGTIENHANG, 0) * h.CHIETKHAU / 100.0)
                                - CASE WHEN h.DIEM_SUDUNG = 5 THEN 50000 ELSE 0 END
                                + 10000
                              AS DECIMAL(15,2))
                         END
    FROM HDBAN h
    LEFT JOIN TienHang t ON t.MAHDB = h.MAHDB;

    UPDATE HDBAN
    SET TIENKHACHDUA = 0
    WHERE TIENKHACHDUA < 0;

    RAISERROR(N'✔ Đồng bộ HDBAN thành công', 0, 1) WITH NOWAIT;
END
GO

/* =========================================================
   17. Đồng bộ tổng tiền HDNHAP từ chi tiết + giá nhập hiện hành
========================================================= */
CREATE OR ALTER PROC usp_sync_HDNHAP_TONGTIEN
AS
BEGIN
    SET NOCOUNT ON;

    ;WITH GiaHienHanh AS (
        SELECT
            bg.MASPCT,
            bg.DONGIA_NHAP,
            ROW_NUMBER() OVER (
                PARTITION BY bg.MASPCT
                ORDER BY bg.NGAY_BAT_DAU DESC, bg.MAGIA DESC
            ) AS rn
        FROM BANGGIA bg
    ),
    TienNhap AS (
        SELECT
            ct.MAHDN,
            SUM(CAST(ct.SOLUONG_NHAP * gh.DONGIA_NHAP AS DECIMAL(15,2))) AS TONGTIEN
        FROM CHITIET_HDNHAP ct
        JOIN GiaHienHanh gh ON gh.MASPCT = ct.MASPCT AND gh.rn = 1
        GROUP BY ct.MAHDN
    )
    UPDATE h
    SET h.TONGTIEN = CAST(
        CASE
            WHEN ISNULL(t.TONGTIEN, 0) = 0 THEN 0
            ELSE ISNULL(t.TONGTIEN, 0) - (ISNULL(t.TONGTIEN, 0) * h.CHIETKHAU / 100.0)
        END
        AS DECIMAL(15,2))
    FROM HDNHAP h
    LEFT JOIN TienNhap t ON t.MAHDN = h.MAHDN;

    RAISERROR(N'✔ Đồng bộ HDNHAP thành công', 0, 1) WITH NOWAIT;
END
GO

/* =========================================================
   18. Ví dụ chạy thử
========================================================= */
-- Master
EXEC usp_dump_NHACUNGCAP    10;
EXEC usp_dump_LOAI_SANPHAM  10;
EXEC usp_dump_MAU           10;
EXEC usp_dump_SIZE          10;
EXEC usp_dump_NHANVIEN      100;
EXEC usp_dump_KHACHHANG     1000;

EXEC usp_dump_SANPHAM       1000;
EXEC usp_dump_SPCT          1000;
EXEC usp_dump_BANGGIA       10000;

EXEC usp_dump_HDBAN         1000000;
EXEC usp_dump_CTHDBAN       1000000;
EXEC usp_dump_DIEM          1000000;

EXEC usp_dump_HDNHAP        1000000;
EXEC usp_dump_CTHDNHAP      1000000;
EXEC usp_dump_THANHTOAN     1000000;
GO