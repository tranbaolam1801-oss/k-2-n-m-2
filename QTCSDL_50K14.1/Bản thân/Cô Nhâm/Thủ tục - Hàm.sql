-- I. Biến
declare @ac_type int, @ret nvarchar(50)
select @ac_type = ac_type from account where ac_no = 'C01'
if @ac_type = 1
begin 
	print N'Khách VIP'
end
else if @ac_type = 0
begin
	print N'Khách thường'
end
else
begin
	print N'Không xác định'
end

declare @ac_type int, @ret nvarchar(50)
select @ac_type = ac_type from account where ac_no = '10000000001'
set @ret = 
case	
	when @ac_type = 1 then N'Khách VIP'
	when @ac_type = 0 then N'Khách thường'
	else N'Không xác định'
end
print @ret

declare @count int, @name nvarchar(100)
set @count = 0
while @count < 10
begin
    select @name = cust_name 
    from customer
    where cust_id = '00000' + cast(@count as varchar) --cast: chuyền biến số thành chuỗi để + vào
    print @name
    set @count = @count + 1
end

-- II. Thủ tục: là tập hợp các lệnh SQL được lưu trữ trong CSDL để thực hiện một công việc nào đó
/* Đặc điểm:
	- Mỗi thủ tục có một tên duy nhất
	- Có các tham số đầu vào và đầu ra
	- Có thể sử dụng lại nhiều lần */
/* Ưu điểm:
	- Động
	- Nhanh hơn Transact-SQL
	- Giảm thiểu bandwidth (băng thông)
	- Bảo mật */
/* Mỗi thủ tục gồm 3 phần:
	- Tên
	- Tham số
	- Thân (nội dung thủ tục)
CREATE PROCUDURE/PROC procedure_name [@param data_type [output],...]
AS
Begin
	[Declare variables for processing]
	{Transact-SQL statements}
End */
CREATE PROCEDURE spGetName (@cust_id varchar(6), @cust_name nvarchar(100) output) -- Đứng sau biến kiểu dữ liệu trả về
AS
Begin
	select @cust_name = cust_name
	from customer where cust_id = @cust_id
End

CREATE PROC spGetAc (@cust_id varchar(6), @ret nvarchar(50) output)
AS
Begin
	declare @temp int = 0
	select @temp = count(*) 
	from ACCOUNT where cust_id = @cust_id
	if @temp = 0
		set @ret = N'Không có tài khoản'
	else if @temp = 1
		set @ret = N'Có 1 tài khoản'
	else
		set @ret = N'Có nhiều hơn 1 tài khoản'
End
/* Chỉnh sửa thủ tục: ALTER PROC
ALTER PROCEDURE/PROC procedure_name [@param data_type input/output]
AS
Begin
	[Declare variables for processing]
	{Transact-SQL statements}
End */
-- Xóa thủ tục: DROP PROC/PROCEDURE <sproc name>[;]

/* Cú pháp dùng thủ tục:
	- Không tham số:
		EXECUTE/EXEC procudure_name
	- Có tham số:
		EXEC procedure_name Para1_value, Para2_value, ... */
DECLARE @a nvarchar(100)
exec spGetAc 'C001', @a output
print @a

/* III. Hàm:
	- Là tập hợp các lệnh SQL được biên dịch, lưu trữ trong CSDL và được sử dụng như một đơn vị độc lập
	- So sánh hàm và thủ tục: Đề là tập hợp các lệnh SQL có chức năng thực hiện một công việc nào đó
		+ Thủ tục:
			Giá trị trả về thông qua tham số
			Trả về nhiều giá trị
			Có thể thực hiện các lệnh DML
		+ Hàm:
			Trả về một giá trị cho tên hàm
			Chỉ trả về một giá trị (vô hướng/có hướng)
			Chỉ có thể dùng lệnh SELECT */
/* Định nghĩa hàm:
	- Hàm vô hướng:
		+ Giá trị trả về vô hướng
			CREATE FUNCTION function_Name ([@param data_type,...])
			RETURNS data_type
			AS
			Begin
				[Declare variables for processing]
				{Transact-SQL statements}
				RETURN ...
			End */
CREATE FUNCTION fGetComment (@cust_id varchar(10))
RETURNS NVARCHAR(100)
AS
BEGIN
	DECLARE @cust_ad nvarchar(100),
			@comment nvarchar(100)
	set @cust_ad = (select cust_ad from customer where cust_id = @cust_id)
	if @cust_ad like N'Đà Nẵng'
		set @comment = N'Khách sống ở Đà Nẵng'
	else
		set @comment = N'Khách không sống ở Đà Nẵng'

		return @comment
END
SELECT dbo.fGetComment('C001') -- Gọi hàm
/* Hàm trả về bảng
	+ Inline
		CREATE FUNCTION function_Name([@param data_type,...])
		RETURNS table
		AS query_statement
	+ Khai báo tường minh
		CREATE FUNCION funtion_Name([@param data_type,...])
		RETURN @var_name table (cole_name_1 data_type, col_name_2 data_type,..)
		AS
		BEGIN
			[Declare variables for processing]
			{Transact-SQL statement}
			RETURN...
		END */
CREATE FUNCTION fGetAcList (@cust_id varchar(10))
RETURNS table
As
RETURN (SELECT Ac_no, Ac_balance, case ac_type when 1 then 'VIP'
												when 0 then N'Thường'
												else N'Không xác định' end Ac_Type
		FROM ACCOUNT
		WHERE cust_id = @cust_id)
select * from dbo.fGetAcList('C001')

-- Khải báo tường minh
CREATE FUNCTION fGetAcList1 (@cust_id varchar(10))
RETURNS @account table (ac_no varchar(10),
						ac_balance decimal(18,2),
						ac_type nvarchar(50))
AS
BEGIN
	INSERT INTO @account
	SELECT ac_no, ac_balance, case ac_type when 1 then 'VIP'
									when 0 then N'Thường'
									else N'Không xác định' END Ac_Type
	FROM ACCOUNT
	WHERE cust_id = @cust_id
	RETURN
END
select * from dbo.fGetAcList1('C008')