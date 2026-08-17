--1. Viết thủ tục đưa vào 2 tham số ngày (@fromdate, @todate) hiển thị tất cả thông tin các đơn hàng trong bảng ORDER có ORDER_DATE nằm trong khoảng từ ngày đến ngày; nếu không truyền tham số @todate thì hiển thị các đơn hàng có ORDER_DATE ≥ @fromdate, nếu không truyền tham số @fromdate thì hiển thị các đơn hàng có ORDER_DATE ≤ @todate, nếu cả hai tham số đều không truyền thì hiển thị tất cả các đơn hàng.
--input: @fromdate, @todate
--process: so sánh
--output: 
create or alter proc usp_hienthidonhang @fromdate date = null, @todate date = null
as
begin
	if @fromdate is null and @todate is null
		select * from T_ORDER
	else if @fromdate is null
		select * from T_ORDER where ORDER_DATE <= @todate
	else if @todate is null
		select * from T_ORDER where ORDER_DATE >= @fromdate
	else
		select * from T_ORDER where ORDER_DATE >= @fromdate and ORDER_DATE <= @todate
end
--2. Viết thủ tục đưa vào mã khách hàng (CUSTOMER_ID) và in ra màn hình câu thông báo: Khách X có Y đơn hàng và đã mua Z sản phẩm, trong đó X là tên khách hàng, Y là số đơn hàng và Z là tổng số lượng sản phẩm đã mua.
--input: @customer_id
--process: @customer_name, @order_total, @product_total
--output:
create or alter proc usp_soluonghang @customer_id int
as
begin
	if not exists (select * from T_CUSTOMER where CUSTOMER_ID = @customer_id)
	begin
		print N'Khách hàng không tồn tại'
		return
	end
	declare @customer_name varchar(30), @order_total int, @product_total int
	select @customer_name = customer_name, @order_total = count(distinct order_id), @product_toltal = sum(ordered_quantity)
	from T_CUSTOMER C left join T_ORDER O on C.CUSTOMER_ID = O.CUSTOMER_ID
					  left join T_ORDER_LINE OL on O.ORDER_ID = OL.ORDER_ID
	where C.CUSTOMER_ID = @customer_id
	group by customer_name
end