--1. Viết câu lệnh SQL để tạo Tạo bảng SOLUONGSV gồm 3 cột mã lớp, tên lớp, số sinh viên của từng lớp từ bảng SINHVIEN.
select l.malop, tenlop, count(masv) 'so luong sv' into SOLUONGSV
from sinhvien sv right join lop l on sv.malop = l.malop
group by l.malop, tenlop
--trigger chạy khi?
--chạy trên bảng nào?
--điều kiện gì?
--báo lỗi: RAISERROR
--trigger làm việc với bảng nào? inserted/deleted
--CÁC BƯỚC LÀM:
--Sự kiện gì: insert/delete/update
--Bảng nào?
--Điều kiện kiểm tra?
--Nếu sai làm gì?
--Dùng inserted hay deleted
-- 2. Viết Trigger để thực hiện yêu cầu: Sau khi chèn một sinh viên vào bảng SINHVIEN thì tiến hành cập nhật tự động lại số lượng sinh viên của lớp đó.
--Sự kiện: insert
--bảng: sinhvien
--điều kiện kiểm tra: không có
--nếu sai làm gì: không có
--dùng inserted
create or alter trigger trg_ThemSinhVien
on sinhvien
for insert
as
begin
	declare @malop char(10)
	select @malop = malop
	from inserted
	update SOLUONGSV
	set [so luong sv] = [so luong sv] + 1
	where malop = @malop
end
--3. Viết Trigger để thực hiện yêu cầu: Sau khi chèn, cập nhật, xóa thông tin của một SINHVIEN trong bảng Sinh viên thì tiến hành cập nhật tự động lại số lượng sinh viên của lớp đó.
--sự kiện: insert, update, delete
--bảng: sinhvien
--inserted, delete
create or alter trigger trg_ThemSuaXoa
on sinhvien
for insert, update, delete
as
begin
	declare @malopcu char(10), @malopmoi char(10)
	select @malopcu = malop
	from deleted
	select @malopmoi = malop
	from inserted
	update SOLUONGSV
	set [so luong sv] = [so luong sv] + 1
	where malop = @malopmoi
	update SOLUONGSV
	set [so luong sv] = [so luong sv] - 1
	where malop = @malopcu
end
--4. Viết Trigger tạo ràng buộc là số sinh viên của một lớp phải <4.
--sự kiện: insert, update
--bảng: sinhvien
--điều kiện: số lượng sinhvien <4
--nếu sai: raiserror, rollback
create or alter trigger trg_soluongsvtoida
on sinhvien
for insert, update
as
begin
	if exists 
			(select malop
			from sinhvien 
			where malop in (select malop from inserted)
			group by malop
			having count(masv) >= 4)
	begin
		raiserror(N'Số lượng sinh viên phải bé hơn 4', 16, 1)
		rollback
	end
end
--5. Viết Trigger tạo ràng buộc cho bảng SINHVIEN là tuổi của SINHVIEN phải >=17 tuổi.
--sự kiện: insert,update
--bảng:sinhvien
--điều kiện: tuổi >=17
--nếu sai: raiserror, rollback
--dùng inserted
create or alter trigger trg_tuoisinhvien
on sinhvien
for insert, update
as
begin
	if exists 
			(select *
			from inserted
			where datediff(year, ngaysinh, getdate()) < 17)
	begin
		raiserror(N'Tuổi của sinh viên phải >= 17', 16, 1)
		rollback
	end
end
--6. Viết Trigger tạo ràng buộc cho bảng SINHVIEN là tuổi của SINHVIEN phải <=45 đối với nữ và <=50 đối với nam.
--sự kiện: insert, update
--bảng: sinhvien
--điều kiện: tuồi nam <= 60, tuổi nữ <= 45
--nếu sai: raiserror, rollback
--dùng inserted
create or alter trigger trg_tuoisinhviennamnu
on sinhvien
for insert, update
as
begin
	if exists 
			(select *
			from inserted
			where gioitinh = 0 and datediff(year, ngaysinh, getdate()) > 45)
	begin
		raiserror(N'Tuổi của sinh viên nữ phải <= 45', 16, 1)
		rollback
	end
	if exists 
			(select *
			from inserted
			where gioitinh = 1 and datediff(year, ngaysinh, getdate()) > 50)
	begin
		raiserror(N'Tuổi của sinh viên nam phải <= 50', 16, 1)
		rollback
	end
end
--7. Tạo Trigger có tên là Nomodify không cho phép người dùng xóa hay sửa đổi các đối tượng View trong CSDL. Thực hiện Disable Trigger này.
create or alter trigger trg_nomodify
on database
for drop_view, alter_view
as
begin
	raiserror(N'Không được xóa hay sửa đổi view trong CSDL này', 16, 1)
	rollback
end
--Hãy viết trigger cập nhật lại tự động cột Quantity (số lượng tồn kho của một
--mặt hàng) của bảng T_Product khi có sự thay đổi (insert, update, delete) trong bảng
--T_ORDER_LINE. Lưu ý: phải đảm bảo Quantity>=0
--Hướng dẫn:
--o Có thể viết một trigger cho cả ba hành động và sử dụng câu lệnh sau
--để kiểm tra hành động nào làm trigger chạy: not exists (select
--* from deleted): Hành động Insert đã thực thi.
create or alter trigger trg_tonkho
on T_order_line
for insert, delete, update
as
begin
	if not exists (select * from inserted)
	begin
		update P
		set QUANTITY = QUANTITY + ordered_quantity
		from T_PRODUCT P join deleted D on P.PRODUCT_ID = D.PRODUCT_ID
	end
	else if not exists (select * from deleted)
	begin
		update P
		set QUANTITY = QUANTITY - ORDERED_QUANTITY
		from T_PRODUCT P join inserted I on P.PRODUCT_ID = I.PRODUCT_ID
	end
	else
	begin
		update P
		set QUANTITY = QUANTITY + ordered_quantity
		from T_PRODUCT P join deleted D on P.PRODUCT_ID = D.PRODUCT_ID
		update P
		set QUANTITY = QUANTITY - ORDERED_QUANTITY
		from T_PRODUCT P join inserted I on P.PRODUCT_ID = I.PRODUCT_ID
	end
end
--