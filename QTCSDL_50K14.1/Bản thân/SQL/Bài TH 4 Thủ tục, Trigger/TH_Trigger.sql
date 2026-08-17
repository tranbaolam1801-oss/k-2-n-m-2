--1.Viết câu lệnh SQL để tạo Tạo bảng SOLUONGSV gồm 3 cột mã lớp, tên lớp, số sinh viên của từng lớp từ bảng SINHVIEN.
SELECT L.MALOP, TENLOP, COUNT(MASV) 'SOSINHVIEN' INTO SOLUONGSV
FROM LOP L LEFT JOIN SINHVIEN SV ON L.MALOP = SV.MALOP
GROUP BY L.MALOP, TENLOP
--2.Viết Trigger để thực hiện yêu cầu: Sau khi chèn một sinh viên vào bảng SINHVIEN thì tiến hành cập nhật tự động lại số lượng sinh viên của lớp đó.
CREATE TRIGGER trg_ThemSinhVien
ON SINHVIEN
FOR INSERT
AS
	DECLARE @MALOP CHAR(10)
	SELECT @MALOP = MALOP
	FROM INSERTED
	UPDATE SOLUONGSV
	SET SOSINHVIEN = SOSINHVIEN + 1
	WHERE MALOP = @MALOP
--3.Viết Trigger để thực hiện yêu cầu: Sau khi chèn, cập nhật, xóa thông tin của một SINHVIEN trong bảng Sinh viên thì tiến hành cập nhật tự động lại số lượng sinh viên của lớp đó.
CREATE TRIGGER trg_ThemSuaXoaSinhVien
ON SINHVIEN
FOR INSERT, UPDATE, DELETE
AS
	DECLARE @MALOPCU CHAR(10)
	SELECT @MALOPCU = MALOP
	FROM DELETED
	DECLARE @MALOPMOI CHAR(10)
	SELECT @MALOPMOI = MALOP
	FROM INSERTED
	UPDATE SOLUONGSV
	SET SOSINHVIEN = SOSINHVIEN + 1
	WHERE MALOP = @MALOPMOI
	UPDATE SOLUONGSV
	SET SOSINHVIEN = SOSINHVIEN - 1
	WHERE MALOP = @MALOPCU
--4.Viết Trigger tạo ràng buộc là số sinh viên của một lớp phải <4.
CREATE TRIGGER trg_GioiHanSoSinhVien
ON SINHVIEN
FOR INSERT, UPDATE
AS
	IF EXISTS 
	(
				SELECT *
				FROM SOLUONGSV
				WHERE MALOP IN (SELECT MALOP FROM INSERTED) AND SOSINHVIEN >= 4
	)
	BEGIN
		PRINT N'Số sinh viên của một lớp phải < 4'
		ROLLBACK
	END
--5.Viết Trigger tạo ràng buộc cho bảng SINHVIEN là tuổi của SINHVIEN phải >=17 tuổi.
-- Thêm hoặc sửa 1 sinh viên
CREATE TRIGGER trg_TuoiSinhVien
ON SINHVIEN
FOR INSERT, UPDATE
AS
	DECLARE @TUOI INT
	SELECT @TUOI = DATEDIFF(YEAR, NGAYSINH, GETDATE())
	FROM INSERTED
	IF @TUOI < 17
	BEGIN
		PRINT N'Tuổi của sinh viên phải >= 17 tuổi'
		ROLLBACK
	END
-- Thêm hoặc sửa nhiều sinh viên:
CREATE TRIGGER trg_TuoiSinhVien
ON SINHVIEN
FOR INSERT, UPDATE
AS
BEGIN
	IF EXISTS
	(
		SELECT *
		FROM INSERTED
		WHERE DATEDIFF(YEAR, NGAYSINH, GETDATE()) < 17
	)
	BEGIN
		PRINT N'Tuổi của sinh viên phải >= 17'
		ROLLBACK
	END
END
--6.Viết Trigger tạo ràng buộc cho bảng SINHVIEN là tuổi của SINHVIEN phải <=45 đối với nữ và <=50 đối với nam.
CREATE TRIGGER trg_TuoiSinhVienNamNu
ON SINHVIEN
FOR INSERT, UPDATE
AS
BEGIN
	IF EXISTS
		(SELECT *
		FROM INSERTED
		WHERE GIOITINH = 0 AND DATEDIFF(YEAR, NGAYSINH, GETDATE()) > 45)
	BEGIN
		PRINT N'Tuổi của sinh viên nữ phải <= 45'
		ROLLBACK
	END
	IF EXISTS
		(SELECT *
		FROM INSERTED
		WHERE GIOITINH = 1 AND DATEDIFF(YEAR, NGAYSINH, GETDATE()) > 50)
	BEGIN
		PRINT N'Tuổi của sinh viên nam phải <= 50'
		ROLLBACK
	END
END
--7.Tạo Trigger có tên là Nomodify không cho phép người dùng xóa hay sửa đổi các đối tượng View trong CSDL. Thực hiện Disable Trigger này.
CREATE TRIGGER trg_Nomodify
ON DATABASE
FOR ALTER_VIEW, DROP_VIEW
AS
	PRINT N'Không được phép xóa hay sửa đổi các đối tượng View trong CSDL'
	ROLLBACK

DROP VIEW V_DIEM_SQL_L1
--8. Hãy viết trigger cập nhật lại tự động cột Quantity (số lượng tồn kho của một
--mặt hàng) của bảng T_Product khi có sự thay đổi (insert, update, delete) trong bảng
--T_ORDER_LINE. Lưu ý: phải đảm bảo Quantity>=0
CREATE TRIGGER trg_TonKho
ON T_ORDER_LINE
FOR INSERT, UPDATE, DELETE
AS 
BEGIN
	IF NOT EXISTS (SELECT * FROM DELETED)
	BEGIN
		UPDATE P
		SET P.QUANTITY = P.QUANTITY - I.ORDERED_QUANTITY
		FROM T_PRODUCT P JOIN INSERTED I ON P.PRODUCT_ID = I.PRODUCT_ID
	END
	ELSE IF NOT EXISTS (SELECT * FROM INSERTED)
	BEGIN
		UPDATE P
		SET P.QUANTITY = P.QUANTITY + D.ORDERED_QUANTITY
		FROM T_PRODUCT P JOIN DELETED D ON P.PRODUCT_ID = D.PRODUCT_ID
	END
	ELSE
	BEGIN
		UPDATE P
		SET P.QUANTITY = P.QUANTITY + D.ORDERED_QUANTITY
		FROM T_PRODUCT P JOIN DELETED D ON P.PRODUCT_ID = D.PRODUCT_ID
		UPDATE P
		SET P.QUANTITY = P.QUANTITY - I.ORDERED_QUANTITY
		FROM T_PRODUCT P JOIN INSERTED I ON P.PRODUCT_ID = I.PRODUCT_ID
	END
	IF EXISTS 
			(SELECT * 
			FROM T_PRODUCT
			WHERE QUANTITY < 0)
	BEGIN
		PRINT N'Số lượng tồn kho phải >= 0'
		ROLLBACK
	END
END
