--Tạo bảng Delete điểm thi
SELECT * INTO ThungRac_DIEMTHI
FROM DIEMTHI
WHERE 1 = 0
-- Viết Trigger đưa các hàng dữ liệu bị xóa ở bảng DIEMTHI Vào bảng ThungRac_DIEMTHI
CREATE TRIGGER trg_ThungRacDiemThi
ON DIEMTHI
AFTER DELETE
AS
	INSERT INTO ThungRac_DIEMTHI
	SELECT * FROM DELETED

--
