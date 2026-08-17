--Liệt kê những khách hàng họ Phạm
select *
from CUSTOMER
where Cust_Name Like N'Phạm%'

--Liệt kê những giao dịch diễn ra trong quý IV năm 2016
select *
from TRANSACTIONS
where year(T_Time) = 2016 and datepart(quarter, T_Time) = 4

--Liệt kê những giao dịch rút tiền diễn ra vào khoảng từ 0-3h sáng
select *
from TRANSACTIONS
where T_Type = N'Rút tiền' and datepart(hour, T_Time) between 0 and 3

--Liệt kê những tài khoản loại VIP (type = 1)
select *
from ACCOUNT
where AC_Type = 1

--Liệt kê những chi nhánh chưa có địa chỉ
select *
from BRANCH
where BR_Ad is null

--Liệt kê khách hàng sống ở Đà nẵng thuộc chi nhánh VB001
select *
from CUSTOMER 
where Cust_Ad Like N'%Đà Nẵng%' and BR_Id = 'VB001'

--Liệt kê khách hàng ở Quảng Nam họ Trần
select *
from CUSTOMER
where Cust_Ad Like N'%Quảng Nam%' and Cust_Name Like N'Trần%'

/*Liệt kê khách hàng chưa cập nhật số điện thoại ở khu vực miền trung
	Chưa cập nhật: số điện thoại có 01 ở đầu	
	Khu vực miền trung: mã chi nhánh bắt đầu bằng VT*/
select C.*
from CUSTOMER C join BRANCH B on C.BR_Id = B.BR_Id
where Cust_Phone Like '01%' and C.BR_Id Like 'VT%'