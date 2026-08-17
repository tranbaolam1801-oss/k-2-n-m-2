--Nhập vào 2 số @s1,@s2. In ra câu ‘Số lớn nhất của @s1 và @s2 là max’ với @s1,@s2,max là các giá trị tương ứng.
CREATE PROC usp_SoLonNhat @a int, @b int
AS
BEGIN
	DECLARE @max int
	if @a > @b set @max = @a
	else set @max = @b
	print N'Số lớn nhất của ' + convert(nvarchar,@a) + ' và ' + convert(nvarchar, @b) + ' là ' + convert(nvarchar, @max)
END
exec usp_SoLonNhat 10, 20
--Nhập vào 2 số @s1,@s2. Xuất max của chúng ra tham so @max. Cho thực thi và in giá trị của các tham số này để kiểm tra.
create proc usp_solonnhatout @a int, @b int, @max int output
as
begin
	if @a > @b set @max = @a
	else set @max = @b
end
declare @lonnhat int
exec usp_solonnhatout 10, 20, @lonnhat output
print N'Giá trị max là: '+convert(nvarchar,@lonnhat)
--Viết thủ tục nhập dữ liệu cho bảng KHOA.
create or alter proc usp_nhaplieuKhoa @maKhoa char(10), @tenKhoa nvarchar(50), @dienThoai char(20) = null
as
begin
	if exists (select * from khoa where makhoa = @maKhoa)
	begin
		print N'Mã khoa đã tồn tại'
		return
	end
	insert into Khoa values (@maKhoa, @tenKhoa, @dienThoai)
	print N'Đã thêm Khoa thành công'
end
exec usp_nhaplieuKhoa 'tkth', N'Thống kê - Tin học'
select * from khoa
-- Viết thủ tục đưa vào 2 mã sinh viên và in ra màn hình câu thông báo:”Họ và tên sinh viên này lớn tuổi hơn (cùng tuổi hoặc nhỏ tuổi hơn) sinh viên kia dựa vào năm sinh của hai sinh viên.
create or alter proc usp_sosanhtuoi @masv1 char(10), @masv2 char(10)
as
begin
	declare @hoten1 nvarchar(60), @ngaysinh1 date, @hoten2 nvarchar(60), @ngaysinh2 date
	select @hoten1 = hodem + ' ' + ten, @ngaysinh1 = ngaysinh
	from sinhvien
	where masv = @masv1
	select @hoten2 = hodem + ' ' + ten, @ngaysinh2 = ngaysinh
	from sinhvien
	where masv = @masv2
	if year(@ngaysinh1) < year(@ngaysinh2)
		print @hoten1 + N' nhỏ tuổi hơn ' + @hoten2
	else if year(@ngaysinh1) = year(@ngaysinh2)
		print @hoten1 + N' cùng tuổi với ' + @hoten2
	else
		print @hoten1 + N' lớn tuổi hơn ' + @hoten2
end
exec usp_sosanhtuoi 'dl01-001', 'dl01-002'
--5. Viết thủ tục với tham số đưa vào là mã lớp, tham số xuất ra là số sinh viên của lớp đó.
create or alter proc usp_sosinhvien @maLop char(10), @sosinhvien int output
as
begin
	select @sosinhvien = count(masv)
	from sinhvien
	where malop = @maLop
end
declare @soluong int
exec usp_sosinhvien 'dl02', @soluong output
print @soluong
--Viết thủ tục cập nhật cho bảng DIEMTHI với tham số đưa vào là mã sinh viên, mã học phần, lần thi, điểm thi mới.
create or alter proc usp_updateDiem @masv char(10), @mahocphan char(10), @lanthi tinyint, @diemthimoi numeric(5, 2)
as
begin
	if not exists (select * from diemthi where masv = @masv and mahocphan = @mahocphan and lanthi = @lanthi)
	begin
		print N'Không tồn tại bản ghi cần cập nhật'
		return
	end
	update diemthi
	set diem = @diemthimoi
	where masv = @masv and mahocphan = @mahocphan and lanthi = @lanthi
end
exec usp_updateDiem 'dl01-001', 'sql', 1, 9.5
--7. Viết thủ tục hiển thị các thông tin về sinh viên sinh nhật ngày hôm nay gồm các thông tin: họ và tên, năm sinh, giới tính (hiển thị nam, nữ), tên lớp.
create or alter proc usp_dsSVsinhnhathomnay
as
begin
	select hodem + ' ' + ten N'Họ và tên', year(ngaysinh) N'Năm sinh', case when gioitinh = 0 then N'Nữ' when gioitinh = 1 then N'nam' end N'Giới tính', tenlop N'Tên lớp'
	from sinhvien sv join lop l on sv.malop = l.malop
	where day(ngaysinh) = day(getdate()) and month(ngaysinh) = month(getdate())
end
exec usp_dsSVsinhnhathomnay
--8. Viết thủ tục xóa tất cả thông tin về sinh viên trong CSDL có mã sinh viên là tham số đưa vào.
create or alter proc usp_xoasinhvien @masv char(10)
as
begin
	if not exists (select * from sinhvien where masv = @masv)
	begin
		print N'Sinh viên không tồn tại'
		return
	end
	delete from diemthi where masv = @masv
	delete from sinhvien where masv = @masv
end
exec usp_xoasinhvien 'dl01-001'
--9. Viết thủ tục với tham số đưa vào là mã sinh viên, tham số xuất ra điểm trung bình lần 1 và số lần thi của sinh viên đó.
create or alter proc usp_diemTBLan1 @masv char(10), @diemTB numeric(5, 2) output, @solanthi int output
as
begin
	select @diemTB = avg(diem)
	from diemthi
	where masv = @masv and lanthi = 1
	select @solanthi = count(*)
	from diemthi
	where masv = @masv
end
declare @dtb numeric(5, 2), @solt int
exec usp_diemTBLan1 'dl01-002', @dtb output, @solt output
print convert(nvarchar, @dtb) + convert(nvarchar, @solt)
--10.Viết thủ tục giải phương trình bậc nhất (ax + b = 0) gồm hai tham số vào là: a và b.
create or alter proc usp_ptbac1 @a int, @b int
as
begin
	if @a = 0
	begin
		if @b = 0
			print N'Phương trình có vô số nghiệm'
		else 
			print N'Phương trình vô nghiệm'
	end
	else
		print N'phương trình có nghiệm duy nhất là: ' + convert(nvarchar,-@b/@a)
end
exec usp_ptbac1 5, 10
--11.Viết thủ tục giải phương trình bậc hai (ax2 + bx+c = 0) gồm ba tham số vào là: a,b,c. Yêu cầu phải giải phương trình cho cả hai trường hợp a=0 hoặc a khác 0.
create or alter proc usp_ptbac2 @a int, @b int, @c int
as
begin
	if @a = 0
	begin
		if @b = 0
		begin
			if @c = 0
				print N'Phương trình có vô số nghiệm'
			else
				print N'Phương trình vô nghiệm'
		end
		else
			print N'Phương trình có nghiệm duy nhất: ' + convert(nvarchar, -@c/@b)
	end
	else
	begin
		declare @denta float
		set @denta = @b * @b - 4 * @a * @c
		if @denta < 0
			print N'Phương trình vô nghiệm'
		else if @denta = 0
			print N'Phương trình có nghiệm kép x1 = x2 = ' + convert(nvarchar, -@b / (2 * @a))
		else
			print N'Phương trình có 2 nghiệm phân biệt x1 = ' + convert(nvarchar, (-@b + sqrt(@denta)) / (2 * @a)) 
	end
end
--12.Viết thủ tục đưa vào mã khoa, thủ tục trả về số sinh viên của khoa đó
create or alter proc usp_soluongsvKhoa @makhoa char(10)
as
begin
	declare @soluongsv int, @tenkhoa nvarchar(60)
	select @tenkhoa = tenkhoa, @soluongsv = count(masv)
	from khoa k join lop l on k.makhoa = l.makhoa
				join sinhvien sv on sv.malop = l.malop
	where k.makhoa = @makhoa
	group by tenkhoa
	print N'Khoa ' + @tenkhoa + N' có ' + convert(nvarchar, @soluongsv) + N' sinh viên' 
end
exec usp_soluongsvKhoa 'khmt'
--13.Viết thủ tục với tham số đưa vào là mã sinh viên, mã học phần, lần thi và hiển thị ra câu thông báo ‘K học lớp L thi học phần X lần Y và đạt loại Z. Với K là tên học sinh, L là tên lớp, X là tên học phần, Y là lần thi và Z là loại (A, B, C, D, F).
-- input: @masv, @mahocphan, @lanthi
--output: K(sinh viên) học lớp L(tên lớp) thi học phần X(tên học phần) và đạt loại Z(A,B,C,D,F)
create or alter proc usp_ketquathi @masv char(10), @mahocphan char(10), @lanthi tinyint
as
begin
	declare @tensv nvarchar(60), @tenlop nvarchar(60), @tenhocphan nvarchar(60), @xeploai char(15)
	select @tensv = hodem + ' ' + ten, @tenlop = tenlop,@tenhocphan = tenhocphan, @xeploai = case when diem >= 8.5 then 'A' when diem >= 7 then 'B' when diem >= 5 then 'C' when diem >= 4 then 'D' else 'F' end
	from lop l join sinhvien sv on sv.malop = l.malop
			   join diemthi dt on sv.masv = dt.masv
			   join hocphan hp on dt.mahocphan = hp.mahocphan
	where dt.masv = @masv and lanthi = @lanthi and dt.mahocphan = @mahocphan
	print @tensv + N' học lớp ' + @tenlop + N' thi học phần ' + @tenhocphan + N' lần ' + convert(nvarchar, @lanthi) + N' và đạt loại ' + @xeploai
end
exec usp_ketquathi 'dl01-002', 'tindc', 1
--14.Xây dựng thủ tục hiển thị tất cả thông tin của các sinh viên ở bảng SINHVIEN có ngày sinh Từ ngày và Đến ngày (2 tham số vào).
--a. Nếu không truyền vào tham số Đến ngày thì hiển thị thông tin có Ngaysinh >= Từ ngày 
--b. Nếu không truyền vào tham số Từ ngày thì hiển thị thông tin có
--Ngaysinh <= Đến ngày
--c. Nếu cả hai tham số đều không truyền vào thì hiển thị tất cả
--input: @tungay, @denngay
--ouput:
--if @denngay = null --> hiển thị thông tin sv có ngày sinh >= @tungay
--if @tungay = null --> hiển thị thông tin sv có ngaysinh <= @denngay
-- if @tungay = null and @denngay = null --> hiển thị thông tin tất cả sinh viên
--if cả 2 đều không null thì hiển thị thông tin sinhvien có ngày sinh @tungay <= ngaysinh and ngaysinh <= @denngay
create or alter proc usp_thongtinsvthongaysinh @tungay date = null, @denngay date = null
as
begin
	if @tungay is null and @denngay is null 
		select * from sinhvien
	else if @tungay is null
		select * from sinhvien 
		where ngaysinh <= @denngay
	else if @denngay is null
		select * from sinhvien
		where ngaysinh >= @tungay
	else
		select * from sinhvien
		where ngaysinh >= @tungay and ngaysinh <= @denngay
end
exec usp_thongtinsvthongaysinh '1985-12-31', '1986-09-01'
--15.Viết thủ tục đưa và mã khoa và in ra màn hình câu thông báo Khoa X có Y lớp và có Z sinh viên. Với X là tên khoa, Y là số lớp và Z là số sinh viên.
--input: @makhoa
--output: Khoa X(tên khoa) có Y(số lớp) lớp và có Z(số sinh viên) sinh viên
create or alter proc usp_soluongsvKhoa @makhoa char(10)
as
begin
	declare @tenkhoa nvarchar(60), @solop int, @soluongsv int
	select @tenkhoa = tenkhoa, @solop = count(distinct l.malop), @soluongsv = count(distinct masv)
	from sinhvien sv join lop l on sv.malop = l.malop
					 join khoa k on l.makhoa = k.makhoa
	where k.makhoa = @makhoa
	group by tenkhoa
	print N'Khoa ' + @tenkhoa + N' có ' + convert(nvarchar, @solop) + N' lớp và có ' + convert(nvarchar, @soluongsv) + N' sinh viên'
end
exec usp_soluongsvKhoa 'khmt'
--16.Viết thủ tục đưa vào 2 mã lớp và in ra màn hình lớp X có ít hơn (nhiều hơn hoặc bằng) sinh viên hơn lớp Y. Với X, Y là tên lớp.
--input: @malop1, @malop2
--output: Lớp X(tên lớp 1) có ít hơn/nhiều hơn/ bằng sinh viên lớp Y(tên lớp 2)
create or alter proc usp_sosanhsvlop @malop1 char(10), @malop2 char(10)
as
begin
	declare @tenlop1 nvarchar(60), @tenlop2 nvarchar(60), @slsv1 int, @slsv2 int
	select @tenlop1 = tenlop, @slsv1 = count(masv)
	from sinhvien sv right join lop l on sv.malop = l.malop
	where l.malop = @malop1
	group by tenlop
	select @tenlop2 = tenlop, @slsv2 = count(masv)
	from sinhvien sv right join lop l on sv.malop = l.malop
	where l.malop = @malop2
	group by tenlop
	if @slsv1 < @slsv2
		print N'Lớp ' + @tenlop1 + N' có ít hơn sinh viên lớp ' + @tenlop2
	else if @slsv1 = @slsv2 
		print N'Lớp ' + @tenlop1 + N' có bắng sinh viên lớp ' + @tenlop2
	else
		print N'Lớp ' + @tenlop1 + N' có nhiều hơn sinh viên lớp ' + @tenlop2
end
exec usp_sosanhsvlop'tmdt3', 'dl02'
--17.Viết thủ tục đưa vào mã sinh viên 1, mã sinh viên 2, mã học phần, lần thi. In ra màn hình câu thông báo: X thi học phần A có điểm có ít hơn (nhiều hơn hoặc bằng) Y. Trong đó X, Y là họ tên sinh viên và A là tên học phần.
--input: @masv1, @masv2, @mahocphan, @lanthi
--output: X(họ tên sv1) thi học phần A(tên học phần) có điểm ít/nhiều/bằng Y(họ tên sv2)
create or alter proc usp_sosanhdiem @masv1 char(10), @masv2 char(10), @mahocphan char(10), @lanthi tinyint
as
begin
	declare @hoten1 nvarchar(60), @diem1 numeric(5, 2), @hoten2 nvarchar(60), @diem2 numeric(5, 2), @tenhocphan nvarchar(60)
	select @tenhocphan = tenhocphan
	from hocphan
	where mahocphan = @mahocphan
	select @hoten1 = hodem + ' ' + ten, @diem1 = diem
	from sinhvien sv join diemthi dt on sv.masv = dt.masv
	where dt.masv = @masv1 and mahocphan = @mahocphan and lanthi = @lanthi
	select @hoten2 = hodem + ' ' + ten, @diem2 = diem
	from sinhvien sv join diemthi dt on sv.masv = dt.masv
	where dt.masv = @masv2 and mahocphan = @mahocphan and lanthi = @lanthi
	if @diem1 is null or @diem2 is null
	begin
		print N'Có sinh viên chưa thi học phần '+ @tenhocphan
		return
	end
	if @diem1 < @diem2
		print @hoten1 + N' thi học phần ' + @tenhocphan + N' có điểm ít hơn ' + @hoten2
	else if @diem1 = @diem2
		print @hoten1 + N' thi học phần ' + @tenhocphan + N' có điểm bằng ' + @hoten2
	else
		print @hoten1 + N' thi học phần ' + @tenhocphan + N' có điểm nhiều hơn ' + @hoten2
end
--18.Viết thủ tục đưa vào 2 mã khoa và in ra màn hình câu X có ít hơn (nhiều hơn hoặc bằng) số lớp của Y. Với X, Y là tên khoa.
--input: @makhoa1, @makhoa2
--ouput: X(tên khoa 1) có ít/nhiều/bằng số lớp của Y(tên khoa 2)
create or alter proc usp_sosanhsolop @makhoa1 char(10), @makhoa2 char(10)
as
begin
	declare @tenkhoa1 nvarchar(60), @solop1 int, @tenkhoa2 nvarchar(60), @solop2 int
	select @tenkhoa1 = tenkhoa, @solop1 = count(malop)
	from khoa k left join lop l on k.makhoa = l.makhoa
	where k.makhoa = @makhoa1
	group by tenkhoa
	select @tenkhoa2 = tenkhoa, @solop2 = count(malop)
	from khoa k left join lop l on k.makhoa = l.makhoa
	where k.makhoa = @makhoa2
	group by tenkhoa
	if @tenkhoa1 is null or @tenkhoa2 is null
	begin
		print N'Mã khoa không tồn tại'
		return
	end
	if @solop1 < @solop2
		print @tenkhoa1 + N' có ít hơn số lớp của ' + @tenkhoa2
	else if @solop1 = @solop2
		print @tenkhoa1 + N' bằng số lớp của ' + @tenkhoa2
	else
		print @tenkhoa1 + N' có nhiều hơn số lớp của ' + @tenkhoa2
end
exec usp_sosanhsolop 'khmt', 'abcd'