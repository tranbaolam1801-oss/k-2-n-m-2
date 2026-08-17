/*SELECT <TÊN CÁC CỘT>//HÀM/BIỂU THỨC
FROM BẢNG/VIEW
WHERE ĐIỀU KIỆN
GROUP BY
HAVING
ORDER BY*/
USE QLDIEM1

SELECT MASV N'MÃ SINH VIÊN', HODEM + ' ' + TEN N'HỌ VÀ TÊN'
FROM SINHVIEN
WHERE GIOITINH = 0


--HIỂN THỊ MASV ĐÃ THAM GIA THI
SELECT DISTINCT MASV
FROM DIEMTHI

SELECT MAHOCPHAN, TENHOCPHAN, TINCHI * 15
FROM HOCPHAN
--Hiển thi masv thi lần 1 môn có mã là tindc hoăc tinvp
select  distinct MASV
from diemthi
where lanthi = 1 and mahocphan in ('tindc', 'tinvp')
--Hiển thi masv thi lần 1 môn có mã là tindc và tinvp
select  distinct MASV
from diemthi
where lanthi = 1 and mahocphan in ('tindc', 'tinvp')
group by masv
having count(mahocphan) = 2
--Hiển thi masv thi lần 1 môn có mã là tindc và tinvp
select MASV
from diemthi
where lanthi = 1 and mahocphan = 'tindc'
intersect
select MASV
from diemthi
where lanthi = 1 and mahocphan = 'tinvp'
-- hiển thị masv chưa thi học phần nào
-- cách 1
select masv
from sinhvien
where masv not in
				(select distinct masv
				from diemthi)
-- cách 2
select sv.masv
from sinhvien sv left join diemthi dt on sv.masv = dt.masv
where mahocphan is null
-- cách 3
select masv
from sinhvien
except
select distinct masv
from diemthi
-- khi dùng percent là làm tròn lên
select TOP 10 percent * 
from sinhvien
-- order by
select *
from sinhvien
order by ten, hodem desc
-- with ties phân tần nếu có nhiều bạn bằng nhau
select TOP 1 with ties *
from diemthi
order by diem desc


--Hiển thị thông tin về sinh viên có nơi sinh ở quảng nam
select *
from sinhvien
where noisinh like N'%Quảng Nam%'
order by ten
-- [] đại diện cho 1 kí tự ở trong đó,nếu có ^ là phủ định, có thể viết A-E
select *
from sinhvien
where ten like N'[A, B, C, D, E]%'
order by ten
-- Hiển thị masv, ten, hodem, malop, tenlop của những sv nữ
select sv.MASV, HODEM, TEN, sv.MALOP, TENLOP
from sinhvien sv join lop l on sv.malop = l.malop
where gioitinh = 0

-- left joi là lấy phần bên trái và giữa
-- right join là lấy bên phải và giữa
-- full join là lấy hết
SELECT SUM(DISTINCT DIEM)
FROM DIEMTHI
WHERE MAHOCPHAN = 'SQL'
--Hiển thị số sinh viên đã tham gia thi --> SỐ MẤY
SELECT MASV, COUNT(DISTINCT MASV)
FROM DIEMTHI

--WHERE VÀ HAVING: ĐỀU LÀ ĐIỀU KIỆN, KHÁC NHAU TRÊN PHẠM VI, WHERE LÀ ĐIỀU KIỆN TRÊN TOÀN BẢNG, HAVING LÀ ĐIỀU KIỆN TRÊN NHÓM
SELECT MASV, AVG(DIEM) 'DIEM TRUNG BINH'
FROM DIEMTHI
GROUP BY MASV
HAVING AVG(DIEM) > 6

--HIỂN THỊ MÃ KHOA, TENKHOA CÓ NHIỀU HƠN 5 LỚP
SELECT K.MAKHOA, TENKHOA, COUNT(MALOP)
FROM KHOA K JOIN LOP L ON K.MAKHOA = L.MAKHOA
GROUP BY K.MAKHOA, TENKHOA
HAVING COUNT(MALOP) > 5
--HIỂN THỊ SỐ LỚP CỦA CÁC KHOA
SELECT K.MAKHOA, TENKHOA, COUNT(MALOP) 'SO LOP'
FROM KHOA K LEFT JOIN LOP L ON K.MAKHOA = L.MAKHOA
GROUP BY K.MAKHOA, TENKHOA
--
SELECT SV.MASV, HODEM, TEN, TENLOP 
FROM SINHVIEN SV JOIN LOP L ON SV.MALOP = L.MALOP
WHERE SV.MASV NOT IN 
					(SELECT DISTINCT MASV
					FROM DIEMTHI)
--HIỂN THỊ MASV, HODEM, TEN, THI HỌC PHẦN CÓ MÃ TINVP CAO ĐIỂM NHẤT (ALL TẤT CẢ, ANY LÀ BẤT KÌ)
SELECT SV.MASV, HODEM, TEN
FROM DIEMTHI DT JOIN SINHVIEN SV ON DT.MASV = SV.MASV
WHERE MAHOCPHAN = 'TINVP' AND DIEM >= ALL
									(SELECT DIEM
									FROM DIEMTHI
									WHERE MAHOCPHAN = 'TINVP')
SELECT SV.MASV, HODEM, TEN
FROM DIEMTHI DT JOIN SINHVIEN SV ON DT.MASV = SV.MASV
WHERE MAHOCPHAN = 'TINVP' AND DIEM = 
									(SELECT MAX(DIEM)
									FROM DIEMTHI
									WHERE MAHOCPHAN = 'TINVP')

SELECT TOP 1 WITH TIES SV.MASV, HODEM, TEN
FROM DIEMTHI DT JOIN SINHVIEN SV ON DT.MASV = SV.MASV
WHERE MAHOCPHAN = 'TINVP'
ORDER BY DIEM DESC

--EXISTS: TỒN TẠI
SELECT *
FROM SINHVIEN
WHERE EXISTS
			(SELECT *
			FROM SINHVIEN
			WHERE MASV = 'DL01-001')
-- HÀNG ỨNG VIÊN: ĐƯỢC CHỌN HAY KHÔNG CHỌN DỰA VÀO ĐIỀU KIỆN
-- GIÁ TRỊ CỦA HÀNG ỨNG VIÊN
--HIỂN THỊ MASV, HODEM, TEN CỦA NHỮNG SINH VIÊN ĐÃ THAM GIA THI, DÙNG TRUY VẤN TƯƠNG QUAN 
SELECT MASV, HODEM, TEN
FROM SINHVIEN SV
WHERE EXISTS 
			(SELECT *
			FROM DIEMTHI DT
			WHERE DT.MASV = SV.MASV)
-- GIÁ TRỊ CỦA 'DH01-005'
SELECT *
FROM DIEMTHI DT
WHERE DT.MASV = 'DH02-002'
--Hiển thị MASV, HODEM, TEN, DIEM CỦA NHỮNG SINH VIÊN CÓ ĐIỂM THI LỚN NHẤT ỨNG VỚI TỪNG HỌC PHẦN
SELECT  SV.MASV, HODEM, TEN, DIEM, MAHOCPHAN
FROM DIEMTHI DT JOIN SINHVIEN SV ON DT.MASV = SV.MASV
WHERE DIEM = 
			(SELECT MAX(DIEM)
			FROM DIEMTHI
			WHERE DT.MAHOCPHAN = MAHOCPHAN)


