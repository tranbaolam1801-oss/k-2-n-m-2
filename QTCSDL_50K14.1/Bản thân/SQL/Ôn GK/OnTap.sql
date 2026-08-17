-- Điểm vào trigger (3đ) ràng buộc cái gì đó: INSTEAD OF DELETE: thay thế 1 thap tác khác)
-- Thủ tục (3đ) câu 14,15,16,17,18... những câu cuối, dùng từ khóa output
-- Viết tất cả các câu lệnh (4đ).. xem biến bảng, hàm
-- Nam/Nữ dùng cấu trúc Case
-- Xem hết slide của cô Nhâm để ôn lại
waitfor 
	delay <'time'>|Time<'time'>
print N'Hello world'
waitfor delay '00:00:10'
print N'Tôi tên là Lâm'


--
-- Tạo database
CREATE DATABASE BankDB
CREATE TABLE Account
(
    ac_no INT PRIMARY KEY,
    Cust_id VARCHAR(10),
    Ac_balance DECIMAL(15,0)
)
CREATE TABLE Transactions 
(
    T_id INT PRIMARY KEY,
    Ac_no INT,
    T_time TIME,
    T_date DATE,
    T_type INT,
    T_amount DECIMAL(15,0),
    FOREIGN KEY (Ac_no) REFERENCES Account(ac_no)
)
INSERT INTO Account 
VALUES
	(16111,'000001',1000000),
	(16222,'000002',3000000),
	(16333,'000003',2000000)
INSERT INTO Transactions (T_id, Ac_no, T_time, T_date, T_type, T_amount)
VALUES
	(1011301,16111,'01:30','2013-01-01',1,1000000),
	(1041301,16111,'02:12','2013-01-04',0,2000000),
	(1041302,16222,'03:20','2013-01-04',0,2000000),
	(1041303,16333,'00:11','2013-01-04',1,3000000)

-- 1: nạp tiền, 0: rút tiền
CREATE OR ALTER TRIGGER trg_CapNhatSoDu
ON TRANSACTIONS
FOR INSERT, UPDATE
AS
BEGIN
	DECLARE @ac_no char(10), @soTien decimal(18, 2), @loai bit
	SELECT @ac_no = Ac_no, @soTien = T_amount, @loai = T_Type
	FROM INSERTED
	IF @loai = 0
	BEGIN
		IF @soTien < 50000
		BEGIN
			PRINT N'Số tiền tối thiểu mỗi lần rút là 50.000'
			ROLLBACK
			RETURN
		END
		DECLARE @toiDa decimal(18, 2)
		SELECT @toiDa = Ac_balance
		FROM Account
		WHERE ac_no = @ac_no
		IF @soTien > @toiDa
		BEGIN
			PRINT N'Số tiền tối đa ' + CONVERT(nvarchar(50), @toiDa)
			ROLLBACK
			RETURN
		END
		UPDATE Account
		SET AC_Balance = AC_Balance - @soTien
		WHERE AC_No = @ac_no
	END
END


--RAISERROR ('SỐ SÁCH ĐANG MƯỢN VƯỢT QUÁ 2', 16, 1)