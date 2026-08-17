-- Thi giữa kỳ
-- Tạo bảng, các ràng buộc (check, khóa chính, khóa ngoại,unique)
-- select, delete
-- Truy vấn con, truy vấn tương quan
-- Viết 1 thủ tục (3), viết 1 trigger (3)

-- BÀI THỰC HÀNH 1
-- Nội dung 1
CREATE DATABASE QL_DIEM
USE QL_DIEM
CREATE TABLE KHOA
(
	MAKHOA NVARCHAR(5) PRIMARY KEY,
	TENKHOA NVARCHAR(50) NOT NULL,
	DIENTHOAI NVARCHAR(20)
)
CREATE TABLE LOP
(
	MALOP NVARCHAR(10) PRIMARY KEY,
	TENLOP NVARCHAR(60) NOT NULL,
	KHOAHOC TINYINT,
	HEDAOTAO NVARCHAR(25),
	NAMNHAPHOC SMALLINT,
	MAKHOA NVARCHAR(5) NOT NULL
)
ALTER TABLE LOP ALTER COLUMN HEDAOTAO NVARCHAR(25) NOT NULL
ALTER TABLE LOP ADD CONSTRAINT D_HEDAOTAO DEFAULT N'Chính quy' FOR HEDAOTAO
CREATE TABLE SINHVIEN
(
	MASV NVARCHAR(10) PRIMARY KEY,
	HODEM NVARCHAR(25) NOT NULL,
	TEN NVARCHAR(10) NOT NULL,
	GIOITINH BIT NOT NULL,
	NGAYSINH SMALLDATETIME NOT NULL,
	NOISINH NVARCHAR(100),
	MALOP NVARCHAR(10) NOT NULL
)
CREATE TABLE HOCPHAN
(
	MAHOCPHAN NVARCHAR(10) PRIMARY KEY,
	TENHOCPHAN NVARCHAR(50) NOT NULL,
	SOTINCHI TINYINT NOT NULL
)
CREATE TABLE DIEMTHI
(
	MAHOCPHAN NVARCHAR(10),
	MASV NVARCHAR(10),
	LANTHI TINYINT,
	DIEM NUMERIC(5, 2) NOT NULL,
	PRIMARY KEY (MAHOCPHAN, MASV, LANTHI)
)
-- Nội dung 2
ALTER TABLE LOP ADD CONSTRAINT FK_KHOA_LOP FOREIGN KEY (MAKHOA) REFERENCES KHOA(MAKHOA)
ALTER TABLE SINHVIEN ADD CONSTRAINT FK_SV_LOP FOREIGN KEY (MALOP) REFERENCES LOP(MALOP)
ALTER TABLE DIEMTHI ADD CONSTRAINT FK_HP_DT FOREIGN KEY (MAHOCPHAN) REFERENCES HOCPHAN(MAHOCPHAN), CONSTRAINT FK_SV_DT FOREIGN KEY (MASV) REFERENCES SINHVIEN(MASV)
-- Nội dung 3
ALTER TABLE HOCPHAN ADD CONSTRAINT CK_SOTINCHI CHECK(SOTINCHI > 0)
ALTER TABLE DIEMTHI ADD CONSTRAINT CK_DIEM CHECK(DIEM BETWEEN 0 AND 10), CONSTRAINT CK_LANTHI CHECK(LANTHI IN (1,2))
-- Nội dung 4
ALTER TABLE KHOA ADD CONSTRAINT U_TENKHOA UNIQUE(TENKHOA)
-- Nội dung 5
INSERT INTO KHOA
VALUES 
	('cnud', N'Công nghệ Thông tin ứng dụng', '0511-962962-445'),
	('daic', N'Đại cương', '0511-962962-401'),
	('khmt', N'Khoa học Máy tính', '0511-962962-479'),
	('tmdt', N'Thương mại Điện tử', '0511-962962-414')
INSERT INTO LOP (MALOP, TENLOP, KHOAHOC, HEDAOTAO, NAMNHAPHOC, MAKHOA)
VALUES
	('dh01', N'Đồ họa 1', 1, N'Chính quy', 2007, 'cnud'),
	('dh02', N'Đồ họa 2', 2, N'Chính quy', 2008, 'cnud'),
	('dh03', N'Đồ họa 3', 3, N'Chính quy', 2009, 'cnud'),
	('dl01', N'Dữ liệu 1', 1, N'Chính quy', 2007, 'khmt'),
	('dl02', N'Dữ liệu 2', 2, N'Chính quy', 2008, 'khmt'),
	('dl03a', N'Dữ liệu 3 A', 3, N'Chính quy', 2009, 'khmt'),
	('kt01', N'Kiến trúc 1', 1, N'Chính quy', 2007, 'cnud'),
	('kt03', N'Kiến trúc 3', 3, N'Chính quy', 2009, 'cnud'),
	('lt01a', N'Lập trình 1 A', 1, N'Chính quy', 2007, 'khmt'),
	('lt01b', N'Lập trình 1 B', 1, N'Chính quy', 2007, 'khmt'),
	('mm01', N'Mạng máy tính 1', 1, N'Chính quy', 2007, 'khmt'),
	('mm02', N'Mạng máy tính 2', 2, N'Chính quy', 2008, 'khmt'),
	('qc02a', N'Quảng cáo 2 A', 2, N'Chính quy', 2008, 'tmdt'),
	('tm01', N'Thương mại điện tử 1', 1, N'Chính quy', 2007, 'tmdt'),
	('tmdt2', N'Thương mại điệnt tử 2', 2, N'Chính quy', 2008, 'tmdt'),
	('tmdt3', N'Thương mại điện tử 3', 3, N'Chính quy', 2009, 'tmdt')
INSERT INTO SINHVIEN (MASV, HODEM, TEN, NGAYSINH, GIOITINH, NOISINH, MALOP) VALUES
	('dh01-005', N'Phạm Duy', N'Phương', '1986-03-15', 1, N'Bố Trạch, Quảng Bình', 'dh01'),
	('dh02-002', N'Mai Thị', N'Kiều', '1983-02-03', 0, N'Điện Bàn, Quảng Nam', 'dh02'),
	('dh03-001', N'Nguyễn Như', N'Vũ', '1986-07-25', 1, N'Hải Châu, Đà Nẵng', 'dh03'),
	('dl01-001', N'Trần Tuấn', N'Anh', '1983-01-01', 1, N'Sơn Trà, Đà Nẵng', 'dl01'),
	('dl01-002', N'Nguyễn Thị', N'Lan', '1986-03-13', 0, N'Mộ Đức, Quảng Ngãi', 'dl01'),
	('dl01-003', N'Đào Thị', N'Cúc', '1987-11-11', 0, N'Sơn Tịnh, Quảng Ngãi', 'dl01'),
	('dl02-007', N'Nguyễn Thị', N'Đào', '1984-03-26', 0, N'Phú Thượng, Huế', 'dl02'),
	('lt01-001', N'Nguyễn Văn', N'Nghĩa', '1985-08-23', 1, N'Điện Bàn, Quảng Nam', 'lt01a'),
	('lt01-002', N'Ngô Phương', N'Thảo', '1986-11-12', 0, N'Vĩnh Linh, Quảng Trị', 'lt01b'),
	('mm01-010', N'Lê Văn', N'Bằng', '1984-07-02', 1, N'Kỳ Anh - Hà Tĩnh', 'mm01'),
	('tm01-020', N'Hà Ngọc', N'Anh', '1982-12-12', 1, N'Thăng Bình, Quảng Nam', 'tm01')
INSERT INTO HOCPHAN (MAHOCPHAN, TENHOCPHAN, SOTINCHI) VALUES
	('hoa',   N'Hóa đại cương',              3),
	('javacb',N'Java cơ bản',                3),
	('ltc',   N'Lập trình C++',              3),
	('nlhdh', N'Nguyên lý hệ điều hành',     3),
	('nlkt',  N'Nguyên lý kế toán',          3),
	('orac',  N'Oracle',                    3),
	('sql',   N'HQT CSDL SQL Server',        3),
	('tindc', N'Tin học đại cương',          4),
	('tinvp', N'Tin học văn phòng',          3),
	('tkms',  N'Thiết kế màu sắc',           2),
	('triet', N'Triết học',                  3),
	('trr',   N'Toán rời rạc',               3);
INSERT INTO DIEMTHI (MAHOCPHAN, MASV, LANTHI, DIEM) VALUES
	('nlkt', 'tm01-020', 1, 9.00),
	('sql',  'dl01-001', 1, 8.00),
	('sql',  'dl01-002', 1, 5.00),
	('sql',  'dl01-003', 1, 3.00),
	('sql',  'dl01-003', 2, 7.00),
	('tindc','dl01-001', 1, 7.00),
	('tindc','dl01-002', 1, 4.00),
	('tindc','dl01-002', 2, 6.00),
	('tindc','dl01-003', 1, 9.00),
	('tindc','tm01-020', 1, 8.00),
	('tinvp','dh01-005', 1, 3.00),
	('tinvp','dh01-005', 2, 4.00),
	('tinvp','dl01-001', 1, 10.00),
	('tinvp','dl01-002', 1, 6.00),
	('tinvp','dl01-003', 1, 10.00);
--- BÀI THỰC HÀNH 2: TRUY VẤN
-- Nội dung 1
--1. HIỂN THỊ TẤT CẢ THÔNG TIN TRONG BẢNG SINHVIEN
SELECT * FROM SINHVIEN
--2. Hiển thị các học phần có số tín chỉ lớn hơn 3 gồm các thông tin: mahocphan đặt bí danh (Alias) là Mã học phần, tenhocphan đặt bí danh là Tên học phần
SELECT MAHOCPHAN N'Mã học phần', TENHOCPHAN N'Tên học phần'
FROM HOCPHAN
WHERE SOTINCHI > 3
--3. Hiển thị danh sách sinh viên nữ của trường gồm các thông tin: masv, hodem, ten, ngay sinh, gioitinh. Kết quả trả về sắp xếp giảm dần theo tên sinh viên
SELECT MASV, HODEM, TEN, NGAYSINH, GIOITINH
FROM SINHVIEN
ORDER BY TEN DESC
--4.Hiển thị bảng điểm lần 1 có học phần có mã là ‘SQL’ gồm các thông tin sau: masv, hodem, ten, diem.
SELECT SV.MASV, HODEM, TEN, DIEM
FROM SINHVIEN SV JOIN DIEMTHI DT ON SV.MASV = DT.MASV
WHERE LANTHI = 1 AND MAHOCPHAN = 'sql'
--5. Hiển thị những sinh viên nữ thi lại học phần có tên là HQTCSDL SQL Server gồm các thông tin sau: masv, hodem, ten, tenlop.
SELECT SV.MASV, HODEM, TEN, TENLOP
FROM SINHVIEN SV JOIN LOP L ON SV.MALOP = L.MALOP
				 JOIN DIEMTHI DT ON SV.MASV = DT.MASV
				 JOIN HOCPHAN HP ON DT.MAHOCPHAN = HP.MAHOCPHAN
WHERE GIOITINH = 0 AND LANTHI > 1 AND TENHOCPHAN = N'HQT CSDL SQL Server'
--6. Hiển thị malop, tenlop của các lớp thuộc khoa có mã là KHMT. Yêu cầuđặt lại tiêu đề bằng tiếng Việt cho các cột tương ứng.
SELECT MALOP N'Mã lớp', TENLOP N'Tên lớp'
FROM LOP
WHERE MAKHOA = 'KHMT'
--7. Hiển thị danh sách sinh viên của khoa Thương mại Điện tử gồm các thông tin masv, hodem, ten, tenlop, namnhaphoc.
SELECT MASV, HODEM, TEN, TENLOP, NAMNHAPHOC
FROM SINHVIEN SV JOIN LOP L ON SV.MALOP = L.MALOP
				 JOIN KHOA K ON K.MAKHOA = L.MAKHOA
WHERE TENKHOA = N'Thương mại Điện tử'
--8. Hiển thị tên và số tiết của các học phần.
SELECT TENHOCPHAN, SOTINCHI*15 'SOTIET'
FROM HOCPHAN
--9. Hiển thị masv, hodem, ten của sinh viên thi lại học phần có mã là sql và tinvp.
SELECT SV.MASV, HODEM, TEN
FROM SINHVIEN SV JOIN DIEMTHI DT ON SV.MASV = DT.MASV
WHERE LANTHI > 1 AND MAHOCPHAN = 'sql'
INTERSECT
SELECT SV.MASV, HODEM, TEN
FROM SINHVIEN SV JOIN DIEMTHI DT ON SV.MASV = DT.MASV
WHERE LANTHI > 1 AND MAHOCPHAN = 'tinvp'
--10. Hiển thị masv, hodem, ten, diem của 2 sinh viên có điểm thi lần 1 học phần có tên là HQTCSDL SQL Server cao điểm nhất
SELECT TOP 2 SV.MASV, HODEM, TEN, DIEM
FROM SINHVIEN SV JOIN DIEMTHI DT ON SV.MASV = DT.MASV
				 JOIN HOCPHAN HP ON DT.MAHOCPHAN = HP.MAHOCPHAN
WHERE LANTHI = 1 AND TENHOCPHAN = 'HQT CSDL SQL Server'
ORDER BY DIEM DESC
--11.Hiển thị masv, hodem, ten, diem của sinh viên có điểm thi lần 1 học phần có tên là Tin học văn phòng từ 5 đến 7 điểm.
SELECT SV.MASV, HODEM, TEN, DIEM
FROM SINHVIEN SV JOIN DIEMTHI DT ON SV.MASV = DT.MASV
				 JOIN HOCPHAN HP ON DT.MAHOCPHAN = HP.MAHOCPHAN
WHERE LANTHI = 1 AND TENHOCPHAN = N'Tin học văn phòng' AND DIEM BETWEEN 5 AND 7
--12.Hiển thị masv, hodem, ten, diem, tenlop của sinh viên có điểm thi lần 1 học phần có tên là Tin học Đại cương có điểm là 4 hoặc 6 hoặc 8.
SELECT SV.MASV, HODEM, TEN, DIEM, TENLOP
FROM SINHVIEN SV JOIN LOP L ON SV.MALOP = L.MALOP
				 JOIN DIEMTHI DT ON SV.MASV = DT.MASV
				 JOIN HOCPHAN HP ON DT.MAHOCPHAN = HP.MAHOCPHAN
WHERE LANTHI = 1 AND TENHOCPHAN = N'Tin học Đại cương' AND DIEM IN (4, 6, 8)
--13.Cho biết masv, hodem, ten của các sinh viên nữ có họ là Ngô và có kết quả trả về sắp xếp giảm dần theo tên.
SELECT MASV, HODEM, TEN
FROM SINHVIEN
WHERE GIOITINH = 0 AND HODEM LIKE N'Ngô%'
ORDER BY TEN DESC
--14.Hiển thị những sinh viên khóa 1 có điểm thi lần 1 từ 8 đến 9 gồm các thông tin sau: masv, hodem, ten, tenlop, tenmonhoc, diem, tenkhoa
SELECT SV.MASV, HODEM, TEN, TENLOP, TENHOCPHAN, DIEM, TENKHOA
FROM LOP L JOIN SINHVIEN SV ON L.MALOP = SV.MALOP
		   JOIN DIEMTHI DT ON SV.MASV = DT.MASV
		   JOIN HOCPHAN HP ON DT.MAHOCPHAN = HP.MAHOCPHAN
		   JOIN KHOA K ON K.MAKHOA = L.MAKHOA
WHERE KHOAHOC = 1 AND LANTHI = 1 AND DIEM BETWEEN 8 AND 9
--15.Tạo bảng lưu thông tin về kết quả thi học phần Tin học Đại cương của lớp Dữ liệu 1 gồm các thông tin sau: masv, hodem, ten, ngaysinh, lanthi, diem.
SELECT SV.MASV, HODEM, TEN, NGAYSINH, LANTHI, DIEM INTO KQ_THI_TINDC
FROM LOP L JOIN SINHVIEN SV ON SV.MALOP = L.MALOP
		   JOIN DIEMTHI DT ON SV.MASV = DT.MASV
		   JOIN HOCPHAN HP ON DT.MAHOCPHAN = HP.MAHOCPHAN
WHERE TENHOCPHAN = N'Tin học Đại cương' AND TENLOP = N'Dữ liệu 1' 
--16.Hiển thị Makhoa, tenkhoa không quản lý lớp.
SELECT K.MAKHOA, TENKHOA
FROM KHOA K LEFT JOIN LOP L ON K.MAKHOA = L.MAKHOA
WHERE MALOP IS NULL
--17.Hiển thị tên lớp, tên khoa có từ 3 sinh viên thi lại trở lên.
SELECT TENKHOA, TENLOP
FROM KHOA K JOIN LOP L ON K.MAKHOA = L.MAKHOA
			JOIN SINHVIEN SV ON SV.MALOP = L.MALOP
			JOIN DIEMTHI DT ON SV.MASV = DT.MASV
WHERE LANTHI > 1
GROUP BY TENKHOA, TENLOP
HAVING COUNT(DISTINCT SV.MASV) >= 3
--18.Hiển thị masv, hodem, ten, ngaysinh, trung bình điểm thi lần 1 của sinh viên đó.
SELECT SV.MASV, HODEM, TEN, NGAYSINH, AVG(DIEM) N'DIEM TRUNG BINH'
FROM SINHVIEN SV LEFT JOIN DIEMTHI DT ON SV.MASV = DT.MASV AND LANTHI = 1
GROUP BY SV.MASV, HODEM, TEN, NGAYSINH
--19.Hiển thị hodem, ten, malop của những sinh viên thi lại cả hai học phần có mã là tinvp và tindc
SELECT HODEM, TEN, MALOP
FROM SINHVIEN SV JOIN DIEMTHI DT ON SV.MASV = DT.MASV
WHERE LANTHI > 1 AND MAHOCPHAN = 'tinvp'
INTERSECT
SELECT HODEM, TEN, MALOP
FROM SINHVIEN SV JOIN DIEMTHI DT ON SV.MASV = DT.MASV
WHERE LANTHI > 1 AND MAHOCPHAN = 'tindc'
--
SELECT HODEM, TEN, MALOP
FROM SINHVIEN SV JOIN DIEMTHI DT ON SV.MASV = DT.MASV
WHERE LANTHI > 1 AND MAHOCPHAN IN ('tinvp', 'tindc')
GROUP BY SV.MASV, HODEM, TEN, MALOP
HAVING COUNT(DISTINCT MAHOCPHAN) = 2
--20.Hiển thị tenhocphan, tổng số lượng sinh viên thi lần 1 theo từng học phần.
SELECT TENHOCPHAN, COUNT(DISTINCT MASV) 'TONG SO SINH VIEN'
FROM DIEMTHI DT RIGHT JOIN HOCPHAN HP ON DT.MAHOCPHAN = HP.MAHOCPHAN AND LANTHI = 1
GROUP BY TENHOCPHAN
--21.Hiển thị masv, hodem, ten, và trung bình điểm thi lần 1 theo từng sinh viên.
SELECT SV.MASV, HODEM, TEN, AVG(DIEM) 'DIEM TRUNG BINH'
FROM SINHVIEN SV LEFT JOIN DIEMTHI DT ON SV.MASV = DT.MASV AND LANTHI = 1
GROUP BY SV.MASV, HODEM, TEN
--22.Hiển thị malop, tên lớp và số lượng sinh viên theo từng lớp.
SELECT L.MALOP, TENLOP, COUNT(MASV) 'SO LUONG SV'
FROM LOP L LEFT JOIN SINHVIEN SV ON L.MALOP = SV.MALOP
GROUP BY L.MALOP, TENLOP
--23.Hiển thị masv, họ và tên, số lần thi lần 1 của từng sinh viên.
SELECT SV.MASV, HODEM + ' ' + TEN 'HO VA TEN', COUNT(HP.MAHOCPHAN) 'SO LAN THI'
FROM SINHVIEN SV LEFT JOIN DIEMTHI DT ON SV.MASV = DT.MASV AND LANTHI = 1
GROUP BY SV.MASV, HODEM, TEN
--24.Hiển thị malop, tenlop, số sinh viên của từng lớp. Yêu cầu phải hiển thị tất cả các lớp có trong bảng LOP (HD: sử dụng mệnh đề Left Join hoặc Right Join để kết nối bảng).
SELECT L.MALOP, TENLOP, COUNT(MASV) 'SO SINH VIEN'
FROM LOP L LEFT JOIN SINHVIEN SV ON SV.MALOP = L.MALOP
GROUP BY L.MALOP, TENLOP
--25.Hiển thị tên khoa, số sinh viên thi lại của từng khoa.
SELECT TENKHOA, COUNT(DISTINCT DT.MASV) 'SO SINH VIEN THI LAI'
FROM KHOA K LEFT JOIN LOP L ON K.MAKHOA = L.MAKHOA
			LEFT JOIN SINHVIEN SV ON SV.MALOP = L.MALOP
			LEFT JOIN DIEMTHI DT ON DT.MASV = SV.MASV AND LANTHI > 1
GROUP BY TENKHOA
--26.Hiển thị tên học phần có trung bình điểm thi lần 1 lớn hơn 6.
SELECT TENHOCPHAN
FROM HOCPHAN HP JOIN DIEMTHI DT ON HP.MAHOCPHAN = DT.MAHOCPHAN
WHERE LANTHI = 1
GROUP BY TENHOCPHAN
HAVING AVG(DIEM) > 6
--27.Hiển thị tên khoa có từ 2 sinh viên thi lại trở lên.
SELECT TENKHOA
FROM KHOA K LEFT JOIN LOP L ON K.MAKHOA = L.MAKHOA	
			LEFT JOIN SINHVIEN SV ON L.MALOP = SV.MALOP
			LEFT JOIN DIEMTHI DT ON SV.MASV = DT.MASV AND LANTHI > 1
GROUP BY TENKHOA
HAVING COUNT(DISTINCT DT.MASV) >= 2
--28.Hiển thị tên khoa có nhiều sinh viên thi lại nhất.
SELECT TOP 1 WITH TIES TENKHOA
FROM KHOA K JOIN LOP L ON K.MAKHOA = L.MAKHOA	
			JOIN SINHVIEN SV ON L.MALOP = SV.MALOP
			JOIN DIEMTHI DT ON SV.MASV = DT.MASV 
WHERE LANTHI > 1
GROUP BY TENKHOA
ORDER BY COUNT(DISTINCT DT.MASV) DESC 
--29.Hiển thị Masv, họ và tên, lớp của những sinh viên có điểm trung bình lần 1 các học phần >=7 và không có học phần nào có điểm dưới 5 điểm.
SELECT SV.MASV, HODEM + ' ' + TEN 'HO VA TEN', TENLOP
FROM SINHVIEN SV JOIN LOP L ON SV.MALOP = L.MALOP
				 JOIN DIEMTHI DT ON SV.MASV = DT.MASV
WHERE LANTHI = 1 
GROUP BY SV.MASV, HODEM, TEN, TENLOP
HAVING AVG(DIEM) >= 7 AND MIN(DIEM) >= 5
--30.Hiển thị Masv, họ và tên, lớp của những sinh viên học lớp có ít hơn 2 sinh viên
SELECT MASV, HODEM + ' ' + TEN 'HO VA TEN', TENLOP
FROM LOP L JOIN SINHVIEN SV ON SV.MALOP = L.MALOP
WHERE SV.MALOP IN 
				(SELECT MALOP
				FROM SINHVIEN
				GROUP BY MALOP
				HAVING COUNT(MASV) < 2)
--31.Hiển thị masv, hodem, ten, tenhocphan, diem của những sinh viên thi lần 1 có điểm dưới 5 nhưng chưa có điểm thi lại lần hai học phần đó.
SELECT SV.MASV, HODEM, TEN, TENHOCPHAN, DIEM
FROM SINHVIEN SV JOIN DIEMTHI DT ON SV.MASV = DT.MASV
				 JOIN HOCPHAN HP ON DT.MAHOCPHAN = HP.MAHOCPHAN
WHERE LANTHI = 1 AND DIEM < 5 AND NOT EXISTS (SELECT * FROM DIEMTHI DT2 WHERE SV.MASV = DT2.MASV AND HP.MAHOCPHAN = DT2.MAHOCPHAN AND LANTHI >1)
--32.Hiển thị tên những học phần có điểm thi cao nhất của lần 2 cao hơn điểm thi cao nhất lần 1.
SELECT HP.MAHOCPHAN, TENHOCPHAN
FROM HOCPHAN HP JOIN DIEMTHI DT ON HP.MAHOCPHAN = DT.MAHOCPHAN
WHERE LANTHI = 2
GROUP BY HP.MAHOCPHAN, TENHOCPHAN
HAVING MAX(DIEM) > (SELECT MAX(DIEM)
					FROM DIEMTHI
					WHERE MAHOCPHAN = HP.MAHOCPHAN AND LANTHI = 1)
--33.Hiển thị mã sinh viên, họ và tên của sinh viên có trung bình điểm thi lần 1 cao nhất.
SELECT SV.MASV, HODEM + ' ' + TEN 'HO VA TEN'
FROM SINHVIEN SV JOIN DIEMTHI DT ON SV.MASV = DT.MASV
WHERE LANTHI = 1 
GROUP BY SV.MASV, HODEM, TEN
HAVING AVG(DIEM) >= ALL
						(SELECT AVG(DIEM)
						FROM DIEMTHI
						WHERE LANTHI = 1
						GROUP BY MASV)
--
SELECT TOP 1 WITH TIES SV.MASV, HODEM + ' ' + TEN 'HO VA TEN'
FROM SINHVIEN SV JOIN DIEMTHI DT ON SV.MASV = DT.MASV
WHERE LANTHI = 1 
GROUP BY SV.MASV, HODEM, TEN
ORDER BY AVG(DIEM) DESC
--34.Hiển thị masv, mahocphan, diem của những sinh viên có điểm thi cao nhất ứng với từng học phần.
SELECT SV.MASV, MAHOCPHAN, DIEM
FROM SINHVIEN SV JOIN DIEMTHI DT ON SV.MASV = DT.MASV
WHERE DIEM >= ALL (SELECT DIEM
				   FROM DIEMTHI
				   WHERE MAHOCPHAN = DT.MAHOCPHAN)
