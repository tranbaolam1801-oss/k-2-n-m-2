--4.2.1 Read Uncommitted 
set transaction isolation level read uncommitted 
select * from transactions where t_id ='T000000011' 
--4.2.2 Read Commited
set transaction isolation level read committed 
select * from transactions where t_id ='T000000011'
--4.2.3 Repeatable read 
update transactions set t_amount = 200 where t_id ='T000000010' 
select * from transactions where t_id ='T000000010'
--4.2.4 Serializable 
insert into bank values ('B003','Vietinbank','124 Tran Phu') 
select * from bank 
--4.2.5 Snapshot 
ALTER DATABASE BANKING
SET ALLOW_SNAPSHOT_ISOLATION ON 
--4.1 Các vấn đề thường gặp khi có tương tranh
--4.1.1 Lost updates
BEGIN TRANSACTION
SELECT AC_Balance FROM ACCOUNT WHERE AC_No = '1000000001'
UPDATE ACCOUNT
SET AC_Balance = AC_Balance - 5000000
WHERE AC_No = '1000000001'

COMMIT TRANSACTION
--4.1.2 Dữ liệu bẩn (Dirty reads)
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
SELECT AC_Balance FROM ACCOUNT WHERE AC_No = '1000000002'
--4.1.3 Dữ liệu đọc không lặp lại (Non-Repeatable Reads)
UPDATE ACCOUNT
SET AC_Balance = AC_Balance + 5000000
WHERE AC_No = '1000000003'
--4.1.4 Dữ liệu ảo (Phantom)
INSERT INTO ACCOUNT
VALUES ('1000000012', 40000000, N'Saving', '000001')