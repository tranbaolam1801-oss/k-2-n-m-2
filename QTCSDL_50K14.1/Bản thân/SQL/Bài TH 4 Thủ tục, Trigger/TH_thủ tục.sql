-- Nội dung 1: Viết thủ tục
-- CAST(biến as kiểu dữ liệu), CONVERT(kiểu dữ liệu, biến)
--1.Nhập vào 2 số @s1,@s2. In ra câu ‘Số lớn nhất của @s1 và @s2 là max’ với @s1,@s2,max là các giá trị tương ứng.
CREATE PROC usp_SoLonNhat @s1 int, @s2 int
AS
BEGIN
	DECLARE @max int
	IF @s1 > @s2 SET @max = @s1
	ELSE SET @max = @s2
	print N'Số lớn nhất của ' + CONVERT(nvarchar, @s1) + N' và ' + CONVERT(nvarchar, @s2) + N' là: ' + CONVERT(nvarchar, @max)
END
exec usp_SoLonNhat 7, 10
exec usp_SoLonNhat 12, 7

--2.Nhập vào 2 số @s1,@s2. Xuất max của chúng ra tham so @max. Cho thực thi và in giá trị của các tham số này để kiểm tra.
CREATE PROC usp_TimSoLonNhat @s1 int, @s2 int, @max int output
AS
BEGIN
	IF @s1 > @s2 SET @max = @s1
	ELSE SET @max = @s2
END

DECLARE @a int = 6, @b int = 9, @kq int
exec usp_TimSoLonNhat @s1 = @a, @s2 = @b, @max = @kq output
print N's1 = ' + CONVERT(nvarchar, @a)
print N's2 = ' + CONVERT(nvarchar, @b)
print N'max = ' + CONVERT(nvarchar, @kq)

--3.Viết thủ tục nhập dữ liệu cho bảng KHOA.
CREATE PROC usp_ThemKhoa @maKhoa nvarchar(5), @tenKhoa nvarchar(50), @dienThoai nvarchar(20) = NULL
AS
BEGIN
	IF EXISTS (SELECT * FROM KHOA WHERE MAKHOA = @maKhoa)
	BEGIN
		print N'Mã khoa đã tồn tại, vui lòng thử lại!'
		return
	END
	INSERT INTO KHOA(MAKHOA, TENKHOA, DIENTHOAI)
	VALUES (@maKhoa, @tenKhoa, @dienThoai)
	print N'Đã thêm Khoa thành công'
END 
exec usp_ThemKhoa N'tkth', N'Thống kê - Tin học', '0511-962962-281'
--
SELECT * FROM KHOA

--4.Viết thủ tục đưa vào 2 mã sinh viên và in ra màn hình câu thông báo:”Họ và tên sinh viên này lớn tuổi hơn (cùng tuổi hoặc nhỏ tuổi hơn) sinh viên kia dựa vào năm sinh của hai sinh viên.
CREATE PROC usp_SoSanhNgaySinh @maSV_A nvarchar(10), @maSV_B nvarchar(10)
AS
BEGIN
	DECLARE @ngaySinh_A smalldatetime, @hoTen_A nvarchar(60), @ngaySinh_B smalldatetime, @hoTen_B nvarchar(60)
	SELECT @ngaySinh_A = NGAYSINH, @hoTen_A = HODEM + ' ' + TEN
	FROM SINHVIEN
	WHERE MASV = @maSV_A
	SELECT @ngaySinh_B = NGAYSINH, @hoTen_B = HODEM + ' ' + TEN
	FROM SINHVIEN
	WHERE MASV = @maSV_B
	IF @ngaySinh_A > @ngaySinh_B 
		print @hoTen_A + N' lớn tuổi hơn ' + @hoTen_B
	ELSE IF @ngaySinh_A = @ngaySinh_B 
		print @hoTen_A + N' cùng tuổi ' + @hoTen_B
	ELSE 
		print @hoTen_A + N' nhỏ tuổi hơn ' + @hoTen_B
END
SELECT MASV, HODEM + ' ' + TEN 'HO VA TEN', NGAYSINH
FROM SINHVIEN
WHERE MASV = 'dl01-001' OR MASV = 'dl01-002'
exec usp_SoSanhNgaySinh 'dl01-001', 'dl01-002'

--5.Viết thủ tục với tham số đưa vào là mã lớp, tham số xuất ra là số sinh viên của lớp đó.
CREATE PROC usp_DemSinhVienTheoLop @maLop nvarchar(10), @soluongSV int output
AS
BEGIN
	SELECT @soluongSV = COUNT(MASV)
	FROM SINHVIEN
	WHERE MALOP = @maLop
END

DECLARE @slSinhVien int
exec usp_DemSinhVienTheoLop 'dl01', @soluongSV = @slSinhVien output
print N'Số lượng sinh viên của lớp là: ' + CONVERT(nvarchar, @slSinhVien)

--6.Viết thủ tục cập nhật cho bảng DIEMTHI với tham số đưa vào là mã sinh viên, mã học phần, lần thi, điểm thi mới.
CREATE PROC usp_UpDateDiemThi @MASV nvarchar(10), @MAHOCPHAN nvarchar(10), @LANTHI tinyint, @DIEMTHIMOI decimal(5, 2)
AS
BEGIN
	IF NOT EXISTS 
			(SELECT *
			FROM DIEMTHI
			WHERE MASV = @MASV AND MAHOCPHAN = @MAHOCPHAN AND LANTHI = @LANTHI)
	BEGIN 
		PRINT N'Không tồn tại bản ghi cần cập nhật'
		RETURN
	END
	UPDATE DIEMTHI
	SET DIEM = @DIEMTHIMOI
	WHERE MASV = @MASV AND LANTHI = @LANTHI AND MAHOCPHAN = @MAHOCPHAN
END

SELECT *
FROM DIEMTHI
WHERE MASV = 'dl01-002' AND MAHOCPHAN = 'sql' AND LANTHI = 1
exec usp_UpDateDiemThi 'dl01-002', 'sql', 1, 7.5

--7.Viết thủ tục hiển thị các thông tin về sinh viên sinh nhật ngày hôm nay gồm các thông tin: họ và tên, năm sinh, giới tính (hiển thị nam, nữ), tên lớp.
CREATE PROC usp_SinhVienSinhNhatHomNay 
AS
BEGIN
	SELECT HODEM + ' ' + TEN N'HỌ VÀ TÊN', YEAR(NGAYSINH) N'NĂM SINH', CASE WHEN GIOITINH = 1 THEN N'NAM' ELSE N'NỮ' END N'GIỚI TÍNH',TENLOP N'TÊN LỚP'
	FROM SINHVIEN SV JOIN LOP L ON SV.MALOP = L.MALOP
	WHERE DAY(NGAYSINH) = DAY(GETDATE()) AND MONTH(NGAYSINH) = MONTH(GETDATE())
END
exec  usp_SinhVienSinhNhatHomNay 

--8.Viết thủ tục xóa tất cả thông tin về sinh viên trong CSDL có mã sinh viên là tham số đưa vào.
CREATE PROC usp_XoaSinhVien @MASV nvarchar(10)
AS
BEGIN
	IF NOT EXISTS 
				(SELECT * FROM SINHVIEN WHERE MASV = @MASV)
	BEGIN 
		PRINT N'SINH VIÊN KHÔNG TỒN TẠI'
		RETURN
	END
	DELETE FROM DIEMTHI
	WHERE MASV = @MASV
	DELETE FROM SINHVIEN
	WHERE MASV = @MASV
END

SELECT * FROM DIEMTHI WHERE MASV = 'cslt-01'
SELECT * FROM SINHVIEN WHERE MASV = 'cslt-01'
exec usp_XoaSinhVien 'cslt-01'

--9.Viết thủ tục với tham số đưa vào là mã sinh viên, tham số xuất ra điểm trung bình lần 1 và số lần thi của sinh viên đó.
CREATE PROC usp_DiemTrungBinhhVaLanThi @MASV nvarchar(10), @DIEMTB_1 decimal(5, 2) output, @SOLANTHI int output
AS
BEGIN
	SELECT @DIEMTB_1 = AVG(DIEM)
	FROM DIEMTHI
	WHERE LANTHI = 1 AND MASV = @MASV
	SELECT @SOLANTHI = COUNT(*)
	FROM DIEMTHI
	WHERE MASV = @MASV
END
SELECT * FROM DIEMTHI WHERE MASV = 'dl01-001'
DECLARE @DTB_1 decimal(5, 2), @SLTHI int
exec usp_DiemTrungBinhhVaLanThi 'dl01-001', @DTB_1 output, @SLTHI output
SELECT @DTB_1 N'ĐIỂM TRUNG BÌNH LẦN 1', @SLTHI N'SỐ LẦN THI'

--10. Viết thủ tục giải phương trình bậc nhất (ax + b = 0) gồm hai tham số vào là: a và b.
CREATE PROC usp_GiaiPhuongTrinhBacNhat @a float, @b float
AS
BEGIN
	IF @a = 0
		BEGIN
			IF @b = 0
				print N'Phương trình có vô số nghiệm'
			ELSE
				print N'Phương trình vô nghiệm'
		END
	ELSE
		BEGIN
			DECLARE @x float
			SET @x = -@b/@a
			print N'Nghiệm của phương trình là x = ' + CONVERT(nvarchar, @x)
		END
END
exec usp_GiaiPhuongTrinhBacNhat 5, 10
exec usp_GiaiPhuongTrinhBacNhat 0, 3
exec usp_GiaiPhuongTrinhBacNhat 0, 0

--11.Viết thủ tục giải phương trình bậc hai (ax2 + bx+c = 0) gồm ba tham số vào là: a,b,c. Yêu cầu phải giải phương trình cho cả hai trường hợp a=0 hoặc a khác 0.
CREATE PROC usp_GiaiPhuongTrinhBacHai @a float, @b float, @c float
AS
BEGIN
	IF @a = 0
		BEGIN
			IF @b = 0
				BEGIN
					IF @c = 0
						print N'Phương trình có vô số nghiệm'
					ELSE
						print N'Phương trình vô nghiệm'
				END
			ELSE
				print N'Nghiệm của phương trình là: ' + CONVERT(nvarchar, -@c/@b)
		END
	ELSE
		BEGIN
			DECLARE @denta float
			SET @denta = @b * @b - 4 * @a * @c
			IF @denta < 0
				print N'Phương trình vô nghiệm'
			ELSE IF @denta = 0
				print N'Phương trình có nghiệm kép là: ' + CONVERT(nvarchar, -@b/(2*@a))
			ELSE
				BEGIN
					print N'Phương trình có 2 nghiệm phân biệt: '
					print N'x1 = ' + CONVERT(nvarchar, (-@b + SQRT(@denta))/ (2 * @a))
					print N'x2 = ' + CONVERT(nvarchar, (-@b - SQRT(@denta))/( 2 * @a))
				END
		END
END
exec usp_GiaiPhuongTrinhBacHai 0, 0 , 0
exec usp_GiaiPhuongTrinhBacHai 0, 0 , 5
exec usp_GiaiPhuongTrinhBacHai 2, 3, 5
exec usp_GiaiPhuongTrinhBacHai 2, -5, 3

--12.Viết thủ tục đưa vào mã khoa, thủ tục trả về số sinh viên của khoa đó
CREATE PROC usp_SoLuongSinhVienCuaKhoa @MAKHOA nvarchar(5), @SOLUONGSV INT output
AS
BEGIN
	SELECT @SOLUONGSV = COUNT(MASV)
	FROM SINHVIEN SV JOIN LOP L ON SV.MALOP = L.MALOP
	WHERE MAKHOA = @MAKHOA
END

DECLARE @SLSV int
exec usp_SoLuongSinhVienCuaKhoa 'khmt', @SLSV output
print N'Số sinh viên của khoa Khoa học Máy tính là: ' + CONVERT(nvarchar, @SLSV)

--13.Viết thủ tục với tham số đưa vào là mã sinh viên, mã học phần, lần thi và hiển thị ra câu thông báo ‘K học lớp L thi học phần X lần Y và đạt loại Z. Với K là tên học sinh, L là tên lớp, X là tên học phần, Y là lần thi và Z là loại (A, B, C, D, F).
CREATE PROC usp_KetQuaThi @MASV nvarchar(10), @MAHOCPHAN nvarchar(10), @LANTHI TINYINT
AS
BEGIN
	DECLARE @HOTEN nvarchar(60), @TENLOP nvarchar(60), @TENHP nvarchar(50), @XEPLOAI CHAR(5)
	SELECT @HOTEN = HODEM + ' ' + TEN, @TENLOP = TENLOP, @TENHP = TENHOCPHAN, @XEPLOAI = CASE
					WHEN DIEM >= 8.5 THEN 'A'
					WHEN DIEM >= 7 THEN 'B'
					WHEN DIEM >= 5.5 THEN 'C'
					WHEN DIEM >= 4 THEN 'D'
					ELSE 'F'
				END
	FROM SINHVIEN SV JOIN DIEMTHI DT ON SV.MASV = DT.MASV
					 JOIN LOP L ON L.MALOP = SV.MALOP
					 JOIN HOCPHAN HP ON HP.MAHOCPHAN = DT.MAHOCPHAN
	WHERE DT.MASV = @MASV AND DT.MAHOCPHAN = @MAHOCPHAN AND LANTHI = @LANTHI
	PRINT @HOTEN + N' học lớp ' + @TENLOP + N' thi học phần ' + @TENHP + N' lần thi ' + CONVERT(nvarchar,@LANTHI) + N' và đạt loại ' + @XEPLOAI
END
exec usp_KetQuaThi 'dl01-003', 'sql', 2

--14.Xây dựng thủ tục hiển thị tất cả thông tin của các sinh viên ở bảng SINHVIEN có ngày sinh Từ ngày và Đến ngày (2 tham số vào).
--a. Nếu không truyền vào tham số Đến ngày thì hiển thị thông tin có Ngaysinh >= Từ ngày 
--b. Nếu không truyền vào tham số Từ ngày thì hiển thị thông tin có
--Ngaysinh <= Đến ngày
--c. Nếu cả hai tham số đều không truyền vào thì hiển thị tất cả
CREATE PROC usp_ThongTinSinhVienTheoNgay @TUNGAY DATETIME = NULL, @DENNGAY DATETIME = NULL
AS
BEGIN
	IF @TUNGAY IS NULL AND @DENNGAY IS NULL
		SELECT *
		FROM SINHVIEN
	ELSE IF @DENNGAY IS NULL 
		SELECT *
		FROM SINHVIEN
		WHERE NGAYSINH >= @TUNGAY
	ELSE IF @TUNGAY IS NULL
		SELECT *
		FROM SINHVIEN
		WHERE NGAYSINH <= @DENNGAY
	ELSE 
		SELECT * 
		FROM SINHVIEN
		WHERE @TUNGAY <= NGAYSINH AND NGAYSINH <= @DENNGAY
END
exec usp_ThongTinSinhVienTheoNgay '1986-01-01', NULL
exec usp_ThongTinSinhVienTheoNgay NULL, '1985-12-31'

--15.Viết thủ tục đưa vào mã khoa và in ra màn hình câu thông báo Khoa X có Y lớp và có Z sinh viên. Với X là tên khoa, Y là số lớp và Z là số sinh viên.
CREATE PROC usp_KhoaLopSinhVien @MAKHOA nvarchar(5)
AS
BEGIN
	DECLARE @TENKHOA nvarchar(60), @SOLOP INT, @SOSINHVIEN INT
	SELECT @TENKHOA = TENKHOA, @SOLOP = COUNT(DISTINCT L.MALOP), @SOSINHVIEN = COUNT(MASV)
	FROM KHOA K JOIN LOP L ON K.MAKHOA = L.MAKHOA
				JOIN SINHVIEN SV ON SV.MALOP = L.MALOP
	WHERE K.MAKHOA = @MAKHOA
	GROUP BY TENKHOA
	PRINT N'Khoa ' + @TENKHOA + N' có ' + CONVERT(nvarchar, @SOLOP) + N' lớp và có ' + CONVERT(nvarchar, @SOSINHVIEN) + N' sinh viên'
END
exec usp_KhoaLopSinhVien 'cnud'

--16.Viết thủ tục đưa vào 2 mã lớp và in ra màn hình lớp X có ít hơn (nhiều hơn hoặc bằng) sinh viên hơn lớp Y. Với X, Y là tên lớp.
CREATE PROC usp_SoSanhSoLuongSinhVien @MALOP_X nvarchar(10), @MALOP_Y nvarchar(10)
AS
BEGIN
	DECLARE @SOLUONG_X INT, @TENLOP_X nvarchar(60), @SOLUONG_Y INT, @TENLOP_Y nvarchar(60)
	SELECT @TENLOP_X = TENLOP, @SOLUONG_X = COUNT(MASV)
	FROM SINHVIEN SV RIGHT JOIN LOP L ON SV.MALOP = L.MALOP
	WHERE L.MALOP = @MALOP_X
	GROUP BY TENLOP
	SELECT @TENLOP_Y = TENLOP, @SOLUONG_Y = COUNT(MASV)
	FROM SINHVIEN SV RIGHT JOIN LOP L ON SV.MALOP = L.MALOP
	WHERE L.MALOP = @MALOP_Y
	GROUP BY TENLOP
	IF @SOLUONG_X > @SOLUONG_Y
		PRINT N'Lớp ' + @TENLOP_X + N' có nhiều sinh viên hơn lớp ' + @TENLOP_Y
	ELSE IF @SOLUONG_X = @SOLUONG_Y
		PRINT N'Lớp ' + @TENLOP_X + N' có sinh viên bằng lớp ' + @TENLOP_Y
	ELSE
		PRINT N'Lớp ' + @TENLOP_X + N' có ít sinh viên hơn lớp ' + @TENLOP_Y
END
exec usp_SoSanhSoLuongSinhVien 'dl01', 'dl02'

--17.Viết thủ tục đưa vào mã sinh viên 1, mã sinh viên 2, mã học phần, lần thi. In ra màn hình câu thông báo: X thi học phần A có điểm có ít hơn (nhiều hơn hoặc bằng) Y. Trong đó X, Y là họ tên sinh viên và A là tên học phần.
CREATE PROC usp_SoSanhDiemThi @MASV1 nvarchar(10), @MASV2 nvarchar(10), @MAHOCPHAN nvarchar(10), @LANTHI tinyint
AS
BEGIN
	DECLARE @HOTEN1 nvarchar(60), @HOTEN2 nvarchar(60), @TENHP nvarchar(60), @DIEM1 float, @DIEM2 float
	SELECT @TENHP = TENHOCPHAN
	FROM HOCPHAN
	WHERE MAHOCPHAN = @MAHOCPHAN
	SELECT @HOTEN1 = HODEM + ' ' + TEN, @DIEM1 = DIEM
	FROM SINHVIEN SV JOIN DIEMTHI DT ON SV.MASV = DT.MASV	
	WHERE DT.MASV = @MASV1 AND DT.MAHOCPHAN = @MAHOCPHAN AND LANTHI = @LANTHI 
	SELECT @HOTEN2 = HODEM + ' ' + TEN, @DIEM2 = DIEM
	FROM SINHVIEN SV JOIN DIEMTHI DT ON SV.MASV = DT.MASV	
	WHERE DT.MASV = @MASV2 AND DT.MAHOCPHAN = @MAHOCPHAN AND LANTHI = @LANTHI 
	IF @DIEM1 IS NULL OR @DIEM2 IS NULL
    BEGIN
        PRINT N'Một trong hai sinh viên chưa thi học phần ' + @TENHP
        RETURN
    END
	IF @DIEM1 > @DIEM2
		PRINT @HOTEN1 + N' thi học phần ' + @TENHP + N' có điểm nhiều hơn ' + @HOTEN2
	ELSE IF @DIEM1 = @DIEM2
		PRINT @HOTEN1 + N' thi học phần ' + @TENHP + N' có điểm bằng ' + @HOTEN2
	ELSE
		PRINT @HOTEN1 + N' thi học phần ' + @TENHP + N' có điểm ít hơn ' + @HOTEN2
END
exec usp_SoSanhDiemThi 'dl01-001', 'dl01-002', 'sql', 1

--18.Viết thủ tục đưa vào 2 mã khoa và in ra màn hình câu X có ít hơn (nhiều hơn hoặc bằng) số lớp của Y. Với X, Y là tên khoa.
CREATE PROC usp_SoSanhSinhVienKhoa @MAKHOA1 nvarchar(5), @MAKHOA2 nvarchar(5)
AS
BEGIN
	DECLARE @TENKHOA1 nvarchar(60), @SOLOP1 int, @TENKHOA2 nvarchar(60), @SOLOP2 int
	SELECT @TENKHOA1 = TENKHOA, @SOLOP1 = COUNT(MALOP)
	FROM KHOA K LEFT JOIN LOP L ON K.MAKHOA = L.MAKHOA
	WHERE K.MAKHOA = @MAKHOA1
	GROUP BY TENKHOA
	SELECT @TENKHOA2 = TENKHOA, @SOLOP2 = COUNT(MALOP)
	FROM KHOA K LEFT JOIN LOP L ON K.MAKHOA = L.MAKHOA
	WHERE K.MAKHOA = @MAKHOA2
	GROUP BY TENKHOA
	IF @TENKHOA1 IS NULL OR @TENKHOA2 IS NULL
	BEGIN
		PRINT N'Mã khoa không tồn tại'
		RETURN
	END
	IF @SOLOP1 < @SOLOP2
		PRINT @TENKHOA1 + N' có ít hơn số lớp của ' + @TENKHOA2
	ELSE IF @SOLOP1 = @SOLOP2
		PRINT @TENKHOA1 + N' có bằng số lớp của ' + @TENKHOA2
	ELSE
		PRINT @TENKHOA1 + N' có nhiều hơn số lớp của ' + @TENKHOA2
END
exec usp_SoSanhSinhVienKhoa 'khmt', 'cnud'