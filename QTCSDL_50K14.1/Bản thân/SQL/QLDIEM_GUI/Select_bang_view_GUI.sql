-- 1.	Hiển thị tất cả thông tin trong bảng SINHVIEN
CREATE VIEW V_SINHVIEN
AS
SELECT *
FROM SINHVIEN
-- 2.	Hiển thị các học phần có số tín chỉ lớn hơn 3 gồm các thông tin: mahocphan đặt bí danh (Alias) là Mã học phần. tenhocphan đặt bí danh là Tên học phần
CREATE VIEW V_HOCPHAN_TREN_3_TC
AS
SELECT 
    MAHOCPHAN AS N'Mã học phần',
    TENHOCPHAN AS N'Tên học phần'
FROM HOCPHAN
WHERE TINCHI > 3
-- 3.	Hiển thị danh sách sinh viên nữ của trường gồm các thông tin: masv, hodem, ten, ngaysinh, gioitinh. Kết quả trả về sắp xếp giảm dần theo tên sinh viên
SELECT TOP (100) PERCENT MASV, HODEM, TEN, NGAYSINH, GIOITINH
FROM   dbo.SINHVIEN
WHERE (GIOITINH = 0)
ORDER BY TEN DESC
-- 4.	Hiển thị bảng điểm lần 1 của học phần có mã là tindc gồm các thông tin sau: masv, ho va ten (ghép giữa hai cột hodem và ten), diem.
CREATE VIEW V_DIEM_TINDC_LAN1
AS
SELECT 
    SV.MASV,
    SV.HODEM + ' ' + SV.TEN AS HOTEN,
    DT.DIEM
FROM DIEMTHI DT JOIN SINHVIEN SV ON DT.MASV = SV.MASV
WHERE DT.MAHOCPHAN = 'tindc' AND DT.LANTHI = 1
-- 5.	Hiển thị danh sách sinh viên của khoa Khoa học Máy tính gồm các thông tin: masv, hodem, ten, tenlop, namnhaphoc.
CREATE VIEW V_SV_KHMT
AS
SELECT 
    SV.MASV,
    SV.HODEM,
    SV.TEN,
    L.TENLOP,
    L.NAMNHAPHOC
FROM SINHVIEN SV
                JOIN LOP L ON SV.MALOP = L.MALOP
                JOIN KHOA K ON L.MAKHOA = K.MAKHOA
WHERE K.TENKHOA = N'Khoa học Máy tính'
-- 6.	Hiển thị danh sách sinh viên nữ thi lại học lần tên SQL Server gồm các bảng thông tin sau: masv, hodem, ten, tenlop.
CREATE VIEW V_SV_NU_THILAI_SQL
AS
SELECT DISTINCT
    SV.MASV,
    SV.HODEM,
    SV.TEN,
    L.TENLOP
FROM SINHVIEN SV
JOIN LOP L       ON SV.MALOP = L.MALOP
JOIN DIEMTHI DT  ON SV.MASV = DT.MASV
JOIN HOCPHAN HP  ON DT.MAHOCPHAN = HP.MAHOCPHAN
WHERE SV.GIOITINH = N'Nữ'
  AND DT.LANTHI > 1
  AND HP.TENHOCPHAN = N'SQL Server'
-- 7.	Hiển thị những sinh viên khóa 1 có điểm thi lần 1 từ 8 đến 9 gồm các thông tin sau: masv, hodem, ten, tenlop, tenmonhoc, diem, tenkhoa.
CREATE VIEW V_SV_KHOA1_DIEM_8_9
AS
SELECT 
    SV.MASV,
    SV.HODEM,
    SV.TEN,
    L.TENLOP,
    HP.TENHOCPHAN AS TENMONHOC,
    DT.DIEM,
    K.TENKHOA
FROM SINHVIEN SV
                JOIN LOP L ON SV.MALOP = L.MALOP
                JOIN KHOA K ON L.MAKHOA = K.MAKHOA
                JOIN DIEMTHI DT ON SV.MASV = DT.MASV
                JOIN HOCPHAN HP ON DT.MAHOCPHAN = HP.MAHOCPHAN
WHERE L.KHOAHOC = 1
  AND DT.LANTHI = 1
  AND DT.DIEM BETWEEN 8 AND 9;
-- 8.	Hiển thị masv, hodem, ten, trung bình điểm lần 1 của từng sinh viên.
CREATE VIEW V_DIEM_TB_LAN1
AS
SELECT 
    SV.MASV,
    SV.HODEM,
    SV.TEN,
    AVG(DT.DIEM) AS DIEM_TRUNGBINH
FROM SINHVIEN SV JOIN DIEMTHI DT ON SV.MASV = DT.MASV
WHERE DT.LANTHI = 1
GROUP BY SV.MASV, SV.HODEM, SV.TEN;

-- 9.	Hiển thị makhoa, tenkhoa, số sinh viên của mỗi khoa.
CREATE VIEW V_SL_SV_KHOA
AS
SELECT 
    K.MAKHOA,
    K.TENKHOA,
    COUNT(SV.MASV) AS SOSINHVIEN
FROM KHOA K
            JOIN LOP L ON K.MAKHOA = L.MAKHOA
            JOIN SINHVIEN SV ON L.MALOP = SV.MALOP
GROUP BY K.MAKHOA, K.TENKHOA;

-- 10.	 Hiển thị mã lớp, tên lớp có nhiều hơn 2 sinh viên.
CREATE VIEW V_LOP_TREN_2_SV
AS
SELECT 
    L.MALOP,
    L.TENLOP
FROM LOP L JOIN SINHVIEN SV ON L.MALOP = SV.MALOP
GROUP BY L.MALOP, L.TENLOP
HAVING COUNT(SV.MASV) > 2;

-- 11.	Hiển thị mã sinh viên, họ và tên, tên lớp có điểm trung bình lần 1 lớn hơn 7.
CREATE VIEW V_SV_TB_GT7
AS
SELECT 
    SV.MASV,
    SV.HODEM + ' ' + SV.TEN AS HOTEN,
    L.TENLOP
FROM SINHVIEN SV
                JOIN LOP L ON SV.MALOP = L.MALOP
                JOIN DIEMTHI DT ON SV.MASV = DT.MASV
WHERE DT.LANTHI = 1
GROUP BY SV.MASV, SV.HODEM, SV.TEN, L.TENLOP
HAVING AVG(DT.DIEM) > 7;

-- 12.	Hiển thị mã sinh viên, họ và tên, tên lớp, tên khoa của những sinh viên từ 23 đến 30 tuổi, kết quả trả về sắp xếp giảm dần theo tên.
CREATE VIEW V_SV_23_30_TUOI
AS
SELECT 
    sv.MASV AS N'Mã sinh viên',
    sv.HODEM + N' ' + sv.TEN AS N'Họ và tên',
    l.TENLOP AS N'Lớp',
    k.TENKHOA AS N'Khoa'
FROM SINHVIEN sv
                JOIN LOP l ON sv.MALOP = l.MALOP
                JOIN KHOA k ON l.MAKHOA = k.MAKHOA
WHERE
    DATEDIFF(YEAR, sv.NGAYSINH, GETDATE())
    - CASE 
        WHEN DATEADD(YEAR, DATEDIFF(YEAR, sv.NGAYSINH, GETDATE()), sv.NGAYSINH) > GETDATE()
        THEN 1 ELSE 0 
      END
    BETWEEN 23 AND 30
ORDER BY sv.TEN DESC;


-- 13.	Hiển thị masv, ho va ten, diem của những sinh viên thi lần 1 học phần có mã là SQL Server cao điểm nhất (HDL sử dụng View trung gian).
-- truy vấn 
select sv.masv, hodem + ' ' + ten 'ho va ten', diem
from sinhvien sv join diemthi dt on dt.masv = sv.masv   
                 join hocphan hp on dt.MAHOCPHAN = hp.mahocphan
where lanthi = 1 and tenhocphan = 'sql server' and diem >= all
                (select diem
                from diemthi dt join hocphan hp on dt.mahocphan = hp.mahocphan
                where lanthi = 1 and tenhocphan = 'sql server' )
-- view
-- view trung gian
CREATE VIEW VW_Diem_Lan1_SQLServer
AS
SELECT
    dt.MASV,
    dt.DIEM
FROM DIEMTHI dt JOIN HOCPHAN hp ON dt.MAHOCPHAN = hp.MAHOCPHAN
WHERE dt.LANTHI = 1 AND hp.TENHOCPHAN = 'sql server';

-- view chính
CREATE VIEW V_SV_DiemCaoNhat_SQLServer
AS
SELECT
    MASV,
    HODEM + ' ' + TEN AS [Ho va ten],
    DIEM
FROM VW_Lan1_SQLServer
WHERE DIEM = (
    SELECT MAX(DIEM)
    FROM VW_Lan1_SQLServer
)
select sv.masv, hodem + ' ' + ten 'Ho va ten', diem
from sinhvien sv join diemthi dt on sv.masv = dt.masv
where lanthi = 1 and mahocphan = 'sql' and diem >= all
                (select diem
                from diemthi
                where lanthi = 1 and mahocphan = 'sql')
-- view trung gian 
CREATE VIEW V_DIEM_SQL_L1
AS
SELECT 
    DIEM
FROM DIEMTHI
WHERE MAHOCPHAN = 'SQL'
  AND LANTHI = 1;
-- view chính
SELECT 
    SV.MASV,
    SV.HODEM,
    SV.TEN,
    V.DIEM
FROM V_DIEM_SQL_L1 V
JOIN SINHVIEN SV ON SV.MASV = V.MASV
WHERE V.DIEM =
    SELECT MAX(DIEM)
    FROM V_DIEM_SQL_L1
);
