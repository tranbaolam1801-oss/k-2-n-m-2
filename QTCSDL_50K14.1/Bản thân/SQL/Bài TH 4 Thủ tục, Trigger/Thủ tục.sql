-- Thêm một dòng dữ liệu vào bảng học phần
--INSERT INTO HOCPHAN
--VALUES ('M1', N'QT CƠ SỞ DỮ LIỆU', 3)
-- Viết thủ tục nhập dữ liệu cho bảng HOCPHAN
-- Input: cái đã cho, giả thiết
-- Process: các bước, công việc cần làm
-- Output: cái đạt được, cần làm
-- input: tham số đầu vào là @mahocphan, @tenhocphan, @sotinchi
CREATE PROCEDURE usp_NhapHocPhan(@mahocphan char(10), @tenhocphan nvarchar(40), @sotinchi tinyint)
AS
--process: thêm 1 dòng vào database với các giá trị đưa vào
INSERT INTO HOCPHAN
VALUES (@mahocphan, @tenhocphan, @sotinchi)
-- output: không có

-- Chạy thủ tục:
exec usp_NhapHocPhan 'M2', N'Lớp học online', 5
exec usp_NhapHocPhan 'M3', N'Lớp học online 111', 5
-- Khai báo biến

-- Ví dụ 1: Viết thủ tục đưa vào masv. Nếu sv đó là Nam thì hiện ra câu thông báo "Sinh viên có mã đưa vào là nam", ngược lại "Sinh viên có mã đưa vào là nữ".
--input: tham số đầu vào là @masv
-- process: -- tính @gioitinh --> dựa vào @masv
			-- in ra thông báo dựa vào @gioitinh
-- output: in ra một trong 2 câu: "Sinh viên có mã đưa vào là nam", "Sinh viên có mã đưa vào là nữ"
CREATE PROC usp_InTheoGioiTinh(@maSV char(10))
AS
	DECLARE @gioitinh bit;
	SELECT @gioitinh = GIOITINH 
	FROM SINHVIEN
	WHERE MASV = @maSV
	IF @gioitinh = 0
		print N'Sinh viên có mã đưa vào là nữ'
	ELSE
		print N'Sinh viên có mã đưa vào là nam'
exec usp_InTheoGioiTinh 'dl01-001'
--Ví dụ 2: Viết thủ tục yêu cầu đưa vào hai mã sinh viên và in ra màn hình thông báo:”A sinh trước (sau hoặc bằng) B. Với A, B là họ tên sinh viên
--input: @maSV_A, @maSV_B
--process:
		-- Lấy họ tên, ngày sinh của sinh viên A thông qua @maSV_A
		-- Lấy họ tên, ngày sinh của sinh viên B thông qua @maSV_B
		-- So sánh ngaysinh của A và ngày sinh của B
--output: in ra màn hình A sinh trước (sau hoặc bằng) B.
CREATE PROC usp_SoSanhNgaySinh(@maSV_A char(10), @maSV_B char(10))
AS
BEGIN
	DECLARE @ngaysinh_A datetime, @ngaysinh_B datetime, @hoten_A nvarchar(50), @hoten_B nvarchar(50)
	SELECT @ngaysinh_A = NGAYSINH, @hoten_A = HODEM + ' ' + TEN
	FROM SINHVIEN
	WHERE MASV = @maSV_A
	SELECT @ngaysinh_B = NGAYSINH, @hoten_B = HODEM + ' ' + TEN
	FROM SINHVIEN
	WHERE MASV = @maSV_B
	IF @ngaysinh_A < @ngaysinh_B
		print @hoten_A + N' sinh trước ' + @hoten_B
	ELSE IF @ngaysinh_A > @ngaysinh_B
		print @hoten_A + N' sinh sau ' + @hoten_B
	ELSE
		print @hoten_A + N' sinh bằng ' + @hoten_B
END

exec usp_SoSanhNgaySinh 'dl01-001', 'dl01-003'