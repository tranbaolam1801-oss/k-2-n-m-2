CREATE DATABASE QLDIEM
USE QLDIEM
CREATE TABLE KHOA
(
	MAKHOA NVARCHAR(5) CONSTRAINT PK_KHOA PRIMARY KEY,
	TENKHOA NVARCHAR(50) NOT NULL,
	DIENTHOAI NVARCHAR(20)
)
ALTER TABLE KHOA ADD CONSTRAINT U_TENKHOA UNIQUE(TENKHOA)

CREATE TABLE LOP
(	
	MALOP NVARCHAR(10) CONSTRAINT PK_LOP PRIMARY KEY,
	TENLOP NVARCHAR(60) NOT NULL,
	KHOAHOC TINYINT,
	HEDAOTAO NVARCHAR(25) NOT NULL CONSTRAINT D_HEDT DEFAULT N'Chính quy',
	NAMNHAPHOC SMALLINT,
	MAKHOA NVARCHAR(5) CONSTRAINT FK_KHOA_LOP FOREIGN KEY REFERENCES KHOA(MAKHOA)
)

CREATE TABLE SINHVIEN
(
	MASV NVARCHAR(10) CONSTRAINT PK_SV PRIMARY KEY,
	HODEM NVARCHAR(25) NOT NULL,
	TEN NVARCHAR(10) NOT NULL,
	NGAYSINH SMALLDATETIME NOT NULL,
	GIOITINH BIT NOT NULL,
	NOISINH NVARCHAR(100),
	MALOP NVARCHAR(10) CONSTRAINT FK_LOP_SV FOREIGN KEY REFERENCES LOP(MALOP)
)

CREATE TABLE HOCPHAN
(
	MAHOCPHAN NVARCHAR(10) CONSTRAINT PK_HP PRIMARY KEY,
	TENHOCPHAN NVARCHAR(50) NOT NULL,
	SOTINCHI TINYINT NOT NULL
)
ALTER TABLE HOCPHAN ADD CONSTRAINT CK_TINCHI CHECK(SOTINCHI >0)

CREATE TABLE DIEMTHI
(
	MAHOCPHAN NVARCHAR(10) CONSTRAINT FK_HP_DIEM FOREIGN KEY REFERENCES HOCPHAN(MAHOCPHAN),
	MASV NVARCHAR(10) CONSTRAINT FK_SV_DIEM FOREIGN KEY REFERENCES SINHVIEN(MASV),
	DIEM NUMERIC(5, 2) NOT NULL,
	LANTHI TINYINT,
	CONSTRAINT PK_DIEM PRIMARY KEY (MAHOCPHAN, MASV, LANTHI)
)
ALTER TABLE DIEMTHI ADD CONSTRAINT CK_DIEM CHECK(DIEM BETWEEN 0 AND 10),
						CONSTRAINT CK_LANTHI CHECK(LANTHI IN (1,2))

-- Nhập dữ liệu cho bảng KHOA
INSERT INTO KHOA (MAKHOA, TENKHOA, DIENTHOAI)
VALUES
	('cnud', N'Công nghệ Thông tin ứng dụng', '0511-962962-445'),
	('daic', N'Đại cương', '0511-962962-401'),
	('khmt', N'Khoa học máy tính', '0511-962962-479'),
	('tmdt', N'Thương mại điện tử', '0511-962962-414')

-- Nhập dữ liệu cho bảng LOP
INSERT INTO LOP (MALOP, TENLOP, KHOAHOC, HEDAOTAO, NAMNHAPHOC, MAKHOA)
VALUES
	('dh01', N'Đồ họa 1', 1, N'chính quy', 2007, 'cnud'),
	('dh02', N'Đồ họa 2', 2, N'Chính quy', 2008, 'cnud'),
	('dh03', N'Đồ họa 3', 3, N'Chính quy', 2009, 'cnud'),
	('dl01', N'Dữ liệu 1', 1, N'Chính quy', 2007, 'khmt'),
	('dl02', N'Dữ liệu 2', 2, N'Chính quy', 2008, 'khmt'),
	('dl03a', N'Dữ liệu 3 A', 3, N'Chính quy', 2009, 'khmt'),
	('kt01', N'Kiến trúc 1', 1, N'Chính quy', 2007, 'cnud'),
	('kt03', N'Kiến trúc 1', 3, N'Chính quy', 2009, 'cnud'),
	('lt01a', N'Lập trình 1 A', 1, N'Chính quy', 2007, 'khmt'),
	('lt01b', N'Lập trình 1 B', 1, N'Chính quy', 2007, 'khmt'),
	('lt02', N'Lập trình 2', 2, N'Chính quy', 2008, 'khmt'),
	('mm01', N'Mạng máy tính 1', 1, N'Chính quy', 2007, 'khmt'),
	('mm02', N'Mạng máy tính 2', 2, N'Chính quy', 2008, 'khmt'),
	('qc02a', N'Quảng cáo 2 A', 2, N'Chính quy', 2008, 'tmdt'),
	('tm01', N'Thương mại điện tử 1', 1, N'chính quy', 2007, 'tmdt'),
	('tm02', N'Thương mại điện tử 2', 2, N'chính quy', 2008, 'tmdt'),
	('tm03', N'Thương mại điện tử 3', 3, N'chính quy', 2009, 'tmdt')

-- Nhập dữ liệu cho bảng SINHVIEN
INSERT INTO SINHVIEN (MASV, HODEM, TEN, NGAYSINH, GIOITINH, NOISINH, MALOP)
VALUES
	('dh01-005', N'Phạm Duy', N'Phương', '1986-03-15 12:00:00 AM', 1, N'Bố Trạch, Quảng Bình', 'dh01'),
	('dh02-002', N'Mai Thị', N'Kiều', '1983-02-03 12:00:00 AM', 0, N'Điện Bàn, Quảng Nam', 'dh02'),
	('dh03-001', N'Nguyễn Như', N'Vũ', '1986-07-25 12:00:00 AM', 1, N'Hải Châu, Đà Nẵng', 'dh03'),
	('dl01-001', N'Trần Tuấn', N'Anh', '1983-01-01 12:00:00 AM', 1, N'Sơn Trà, Đà Nẵng', 'dl01'),
	('dl01-002', N'Nguyễn Thị', N'Lan', '1986-03-13 12:00:00 AM', 0, N'Mộ Đức, Quảng Ngãi', 'dl01'),
	('dl01-003', N'Đào Thị', N'Cúc', '1987-11-11 12:00:00 AM', 0, N'Sơn Tịnh, Quảng Ngãi', 'dl01'),
	('dl02-007', N'Nguyễn Thị', N'Đào', '1984-03-26 12:00:00 AM', 0, N'Phú Thượng, Huế', 'dl02'),
	('lt01-001', N'Nguyễn Văn', N'Nghĩa', '1985-08-23 12:00:00 AM', 1, N'Điện Bàn, Quảng Nam', 'lt01a'),
	('lt01-002', N'Ngô Phương', N'Thảo', '1986-11-12 12:00:00 AM', 0, N'Vĩnh Linh, Quảng Trị', 'lt01b'),
	('mm01-010', N'Lê Văn', N'Bằng', '1984-07-02 12:00:00 AM', 1, N'Kỳ Anh - Hà Tĩnh', 'mm01'),
	('tm01-020', N'Hà Ngọc', N'Anh', '1982-12-12 12:00:00 AM', 1, N'Thăng Bình, Quảng Nam', 'tm01');

-- Nhập dữ liệu cho bảng HOCPHAN
INSERT INTO HOCPHAN (MAHOCPHAN, TENHOCPHAN, TINCHI)
VALUES
	('hoa', N'Hóa đại cương', 3),
	('javacb', N'Java cơ bản', 3),
	('ltc', N'Lập trình C++',3),
	('nlhdh', N'Nguyên lý hệ điều hành',3),
	('nlkt', N'Nguyên lý kế toán', 3),
	('orac', N'Oracle', 3),
	('sql', N'HQTCSDL SQL Server', 3),
	('tindc', N'Tin học Đại cương', 4),
	('tinvp', N'Tin học Văn phòng', 3),
	('tkms', N'Thiết kế màu sắc', 2),
	('triet', N'Triết học', 3),
	('trr', N'Toán rời rạc', 3)

-- Nhập dữ liệu cho bảng DIEMTHI
INSERT INTO DIEMTHI (MAHOCPHAN, MASV, LANTHI, DIEM)
VALUES
	('nlkt', 'tm01-020', 1, 9.00),
	('sql', 'dl01-001', 1, 8.00),
	('sql', 'dl01-002', 1, 5.00),
	('sql', 'dl01-003', 1, 3.00),
	('sql', 'dl01-003', 2, 7.00),
	('tindc', 'dl01-001', 1, 7.00),
	('tindc', 'dl01-002', 1, 4.00),
	('tindc', 'dl01-002', 2, 6.00),
	('tindc', 'dl01-003', 1, 9.00),
	('tindc', 'tm01-020', 1, 8.00),
	('tinvp', 'dh01-005', 1, 3.00),
	('tinvp', 'dh01-005', 2, 4.00),
	('tinvp', 'dl01-001', 1, 10.00),
	('tinvp', 'dl01-002', 1, 6.00),
	('tinvp', 'dl01-003', 1, 10.00)
