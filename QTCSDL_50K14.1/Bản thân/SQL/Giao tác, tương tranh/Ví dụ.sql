-- GIAO TÁC
-- Hàm sinh ID tự động
create or alter function fGetNewTranID()
returns char(10)
as
begin
    declare @newid int
    declare @result char(10)
    select @newid = isnull(max(cast(substring(t_id, 2, 9) as int)), 0) + 1
    from transactions
    set @result = 'T' + right('000000000' + cast(@newid as varchar), 9)
    return @result
end
--
create or  alter proc spRutTien 
    @t_date date,
    @t_time time,
    @t_amount money,
    @ac_no varchar(10)
as
begin
    begin transaction

    insert into transactions (t_id, t_date, t_time, t_amount, t_type, ac_no)
    values (dbo.fGetNewTranID(), @t_date, @t_time, @t_amount, 0, @ac_no)

    if @@ROWCOUNT <= 0
    begin
        rollback transaction
        return
    end

    update account set ac_balance = ac_balance - @t_amount
    where ac_no = @ac_no

    if @@ROWCOUNT <= 0
    begin
        rollback transaction
    end
    else
    begin
        commit transaction
    end
end
--
select * from account where ac_no = '1000000011'

select * 
from transactions 
where ac_no = '1000000011'

exec spRutTien @t_date = '2026-01-01',
               @t_time = '14:00',
               @t_amount = 1100000,
               @ac_no = '1000000011'


--TƯƠNG TRANH
--4.1.1, 4.1.2
begin transaction 
update transactions set t_amount = 100 where t_id ='T000000011' 
waitfor delay '00:00:10'  --chờ 10 giây 
rollback
--4.2.3 Repeatable read 
set transaction isolation level repeatable read 
begin transaction 
select * from transactions where t_id ='T000000010' 
waitfor delay '00:00:15' 
select * from transactions where t_id ='T000000010' 
commit 
--4.2.4 Serializable 
set transaction isolation level serializable  
begin tran 
select * from bank  
waitfor delay '00:00:10' 
select * from bank 
commit 
--4.1 Các vấn đề thường gặp khi có tương tranh
--4.1.1 Lost updates
BEGIN TRANSACTION
SELECT AC_Balance FROM ACCOUNT WHERE AC_No = '1000000001'
WAITFOR DELAY '00:00:15'
UPDATE ACCOUNT
SET AC_Balance = AC_Balance - 10000000
WHERE AC_No = '1000000001'

COMMIT TRANSACTION
--4.1.2 Dữ liệu bẩn (Dirty reads)
BEGIN TRANSACTION
UPDATE ACCOUNT
SET AC_Balance = AC_Balance - 10000000
WHERE AC_No = '1000000002'
WAITFOR DELAY '00:00:15'
ROLLBACK
--4.1.3 Dữ liệu đọc không lặp lại (Non-Repeatable Reads)
BEGIN TRANSACTION
SELECT AC_Balance FROM ACCOUNT WHERE AC_No = '1000000003'
WAITFOR DELAY '00:00:15'
SELECT AC_Balance FROM ACCOUNT WHERE AC_No = '1000000003'
COMMIT TRANSACTION
--4.1.4 Dữ liệu ảo (Phantom)
BEGIN TRANSACTION
SELECT * FROM ACCOUNT WHERE AC_Balance > 30000000
WAITFOR DELAY '00:00:10'
SELECT * FROM ACCOUNT WHERE AC_Balance > 30000000
COMMIT TRANSACTION
