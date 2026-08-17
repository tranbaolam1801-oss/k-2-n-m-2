CREATE DATABASE QLDIEM_TAM
USE QLDIEM_TAM
--2. Tạo một bảng có tên là LOPDL01 có cấu trúc giống như bảng SINHVIEN nhưng không chứa dữ liệu (sử dụng câu lệnh Select). Chèn tất cả sinh viên lớp Dữ liệu 01 trong SINHVIEN vào bảng LOPDL01.
SELECT * INTO LOPDL01
FROM SINHVIEN
WHERE 1 = 0
INSERT INTO LOPDL01
SELECT SV.*
FROM SINHVIEN SV JOIN LOP L ON SV.MALOP = L.MALOP
WHERE TENLOP = N'Dữ liệu 1'
--Nội dung 4
--Sửa số điện thoại của khoa Khoa học Máy tính thành ‘0511-3962962-485’
UPDATE KHOA
SET DIENTHOAI = '0511-3962962-485'
WHERE TENKHOA = N'Khoa học Máy tính'
--Cập nhật ngày sinh của sinh viên có mã là dl01-001 thành 2/1/1983.
UPDATE SINHVIEN
SET NGAYSINH = '1983-01-02'
WHERE MASV = 'dl01-001'
--Tăng 1 điểm cho những học phần có số tín chỉ lớn hơn 2.
UPDATE DT
SET DIEM = 
CASE
	WHEN DIEM >= 9 THEN 10
	ELSE DIEM + 1
END
FROM DIEMTHI DT JOIN HOCPHAN HP ON DT.MAHOCPHAN = HP.MAHOCPHAN
WHERE TINCHI > 2
--Trong bảng LOPDL01, tạo thêm cột GHICHU có kiểu dữ liệu là nvarchar(50). Viết lệnh cập nhật cho cột ghi chú là Nam nếu giới tính là 1và là Nữ nếu giới tính là 0.
ALTER TABLE LOPDL01 ADD GHICHU NVARCHAR(50)
UPDATE LOPDL01
SET GHICHU =
CASE	
	WHEN GIOITINH = 1 THEN N'Nam'
	WHEN GIOITINH = 0 THEN N'Nữ'
END
--Cập nhật lại cột GHICHU bằng cột TENLOP lấy từ bảng LOP.
UPDATE DL1
SET GHICHU = TENLOP
FROM LOPDL01 DL1 JOIN LOP L ON DL1.MALOP = L.MALOP
--Cập nhật lại cột GHICHU bằng cột TENKHOA lấy từ bảng KHOA.
UPDATE DL1
SET GHICHU = TENKHOA
FROM LOPDL01 DL1 JOIN LOP L ON DL1.MALOP = L.MALOP
				 JOIN KHOA K ON L.MAKHOA = K.MAKHOA
--Tăng 1 điểm cho tất cả sinh viên lớp có mã là dh01 thi học phần có mã là tinvp. Lưu ý: những giá trị điểm >=9 sẽ được cập nhật bằng 10.
UPDATE DT
SET DIEM =
CASE
	WHEN DIEM >= 9 THEN 10
	ELSE DIEM + 1
END
FROM SINHVIEN SV JOIN DIEMTHI DT ON SV.MASV = DT.MASV
WHERE MALOP = 'dh01' AND MAHOCPHAN = 'tinvp'
--Nội dung 5:Viết câu lệnh T-SQL dùng để xóa dữ liệu theo các yêu cầu sau:
--1. Xóa tất cả điểm thi của sinh viên có mã dl01-001.
DELETE FROM DIEMTHI
WHERE MASV = 'dl01-001'
--2. Xóa điểm thi của sinh viên nữ.
DELETE DT
FROM SINHVIEN SV JOIN DIEMTHI DT ON SV.MASV = DT.MASV
WHERE GIOITINH = 0
--Xóa khỏi bảng SINHVIEN những sinh viên chưa tham gia thi.
DELETE SV
FROM SINHVIEN SV LEFT JOIN DIEMTHI DT ON SV.MASV = DT.MASV
WHERE DT.MASV IS NULL
--Xóa toàn bộ dữ liệu của bảng DIEMTHI.
DELETE FROM DIEMTHI
--Xóa toàn bộ dữ liệu của bảng SINHVIEN sử dụng lệnh Truncate. HD: Xóa tất cả các khóa ngoại tham chiếu đến bảng SINHVIEN trước khi thực hiện lệnh Truncate.
ALTER TABLE SINHVIEN DROP CONSTRAINT FK_SINHVIEN_LOP
ALTER TABLE DIEMTHI DROP CONSTRAINT FK_DIEMTHI_SINHVIEN
TRUNCATE TABLE SINHVIEN