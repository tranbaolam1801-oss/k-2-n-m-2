--1.Viết trigger chặn xóa nhà cung cấp nếu đã phát sinh nhập hàng
CREATE OR ALTER TRIGGER TRG_KHONG_XOA_NCC
ON NHACUNGCAP
INSTEAD OF DELETE
AS
BEGIN
    	-- Không cho xóa nhà cung cấp đã phát sinh hóa đơn nhập
	IF EXISTS (
    	SELECT 1
    	FROM deleted d
    	JOIN HDNHAP h ON h.MA_NCC = d.MA_NCC
	)
	BEGIN
    	RAISERROR(N'Không thể xóa nhà cung cấp đã phát sinh nhập hàng!',16,1);
    	RETURN;
	END;
 
	-- Chỉ xóa các nhà cung cấp chưa từng được dùng
	DELETE FROM NHACUNGCAP
	WHERE MA_NCC IN (SELECT MA_NCC FROM deleted);
END
GO

--2. Viết trigger để kiểm tra giá và không trùng thời gian
CREATE OR ALTER TRIGGER TRG_CHECK_GIA
ON BANGGIA
AFTER INSERT, UPDATE
AS
BEGIN
	-- Giá không âm
	IF EXISTS (
    	SELECT 1 FROM inserted
    	WHERE DONGIA_BAN < 0 OR DONGIA_NHAP < 0
	)
	BEGIN
    	RAISERROR(N'Giá không hợp lệ!',16,1)
    	ROLLBACK TRAN
	END
 
	-- Không cho trùng khoảng thời gian
	IF EXISTS (
    	SELECT 1
    	FROM BANGGIA b
    	JOIN inserted i ON b.MASPCT = i.MASPCT
    	WHERE b.MAGIA <> i.MAGIA
    	AND (
        	(i.NGAY_KET_THUC IS NULL OR b.NGAY_BAT_DAU <= i.NGAY_KET_THUC)
        	AND (b.NGAY_KET_THUC IS NULL OR i.NGAY_BAT_DAU <= b.NGAY_KET_THUC)
    	)
	)
	BEGIN
    	RAISERROR(N'Khoảng thời gian giá bị trùng!',16,1)
    	ROLLBACK TRAN
	END
END
GO
 
--3. Viết trigger không cho phép xóa sản phẩm phát sinh đã bán hàng 
CREATE OR ALTER TRIGGER TRG_KHONG_XOA_SANPHAM
ON SANPHAM
INSTEAD OF DELETE
AS
BEGIN
	IF EXISTS (
    	SELECT 1
    	FROM deleted d
    	JOIN SANPHAM_CHITIET spct ON spct.MASP = d.MASP
    	JOIN CHITIET_HDBAN ct ON ct.MASPCT = spct.MASPCT
	)
	BEGIN
    	RAISERROR(N'Không thể xóa sản phẩm đã phát sinh bán hàng!',16,1)
    	RETURN
	END
 
	DELETE FROM SANPHAM
	WHERE MASP IN (SELECT MASP FROM deleted)
END
GO
 
--4. Viết trigger chặn thanh toán nhập vượt công nợ 
CREATE OR ALTER TRIGGER TRG_THANHTOAN_CHECK_CONGNO
ON THANHTOAN
AFTER INSERT, UPDATE
AS
BEGIN
	
	IF EXISTS (
    	SELECT 1
    	FROM HDNHAP h
    	JOIN (
        	SELECT MAHDN, SUM(SOTIENTRA) AS TONGTRA
        	FROM THANHTOAN
        	GROUP BY MAHDN
    	) t ON h.MAHDN = t.MAHDN
    	WHERE t.TONGTRA > h.TONGTIEN
	)
	BEGIN
    	RAISERROR(N'Thanh toán vượt quá số tiền phải trả!',16,1);
    	ROLLBACK TRAN;
    	RETURN;
	END
END
GO

 
--5. Viết trigger không cho sửa, xóa hóa đơn đã thanh toán
CREATE OR ALTER TRIGGER TRG_KHONG_SUA_HOADON_CU
ON HDBAN
AFTER UPDATE, DELETE
AS
BEGIN
	--Chặn sửa hóa đơn đã thanh toán
	IF EXISTS (SELECT 1 FROM inserted)
	BEGIN
    	IF EXISTS (
        	SELECT 1
        	FROM deleted d
        	JOIN inserted i ON d.MAHDB = i.MAHDB
        	WHERE d.TIENKHACHDUA > 0
          	AND (
                	ISNULL(d.MAKH,'') <> ISNULL(i.MAKH,'')
             	OR d.MANV <> i.MANV
             	OR d.NGAYGIO <> i.NGAYGIO
             	OR ISNULL(d.CHIETKHAU,0) <> ISNULL(i.CHIETKHAU,0)
             	OR ISNULL(d.DIEM_SUDUNG,0) <> ISNULL(i.DIEM_SUDUNG,0)
          	)
    	)
    	BEGIN
        	RAISERROR(N'Hóa đơn đã thanh toán, không được sửa thông tin chính!',16,1);
        	ROLLBACK TRAN;
        	RETURN;
    	END
	END
 
	--Chặn xóa hóa đơn đã thanh toán
	IF NOT EXISTS (SELECT 1 FROM inserted)
	BEGIN
    	IF EXISTS (
        	SELECT 1
        	FROM deleted d
        	WHERE d.TIENKHACHDUA > 0
    	)
    	BEGIN
        	RAISERROR(N'Hóa đơn đã thanh toán, không được xóa!',16,1);
        	ROLLBACK TRAN;
        	RETURN;
    	END
	END
END
GO
