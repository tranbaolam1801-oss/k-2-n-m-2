-- Lệnh RollBack
-- Giải bài toán mượn, trả sách
-- Bảng: MuonTra
-- Hành động: update/insert
-- B1: Lấy @madg -->inserted
-- B2: @dem Đếm số sách của độc giả
-- B3: Nếu @dem > 2 rollback
CREATE TRIGGER trg_MuonTra
ON MUONTRA
AFTER INSERT, UPDATE
AS
    -- Lấy MADG
	DECLARE @maDocGia char(10)
	SELECT @maDocGia = MADOCGIA
	FROM inserted
	-- Đếm số lượng sách đang mượn của @maDocGia
	DECLARE @dem tinyint
	SELECT @dem = count(*)
	FROM MUONTRA
	WHERE MADOCGIA = @maDocGia AND NGAYTRA IS NULL
	-- Kiểm tra số lượng sách đang mượn
	IF (@dem > 2)
		rollback
-- DDL Trigger
-- Tạo Trigger không cho phép tạo DATABASE
--CREATE TRIGGER SAFETY
--ON SERVER
--FOR CREATE_DATABASE
--AS
--	ROLLBACK