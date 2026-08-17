CREATE DATABASE BANKING
USE BANKING
CREATE TABLE BANK
(
	B_Id char(10) PRIMARY KEY,
	B_Name NVARCHAR(100) NOT NULL,
	B_Ad NVARCHAR(250) NOT NULL
)
CREATE TABLE BRANCH
(
	BR_Id CHAR(10) PRIMARY KEY,
	BR_Name NVARCHAR(100) NOT NULL,
	BR_Ad NVARCHAR(250) NOT NULL,
	B_Id CHAR(10) FOREIGN KEY REFERENCES BANK(B_ID)
)
CREATE TABLE CUSTOMER
(
	Cust_Id CHAR(10) PRIMARY KEY,
	Cust_Name NVARCHAR(100) NOT NULL,
	Cust_Phone CHAR(11) NOT NULL CHECK(Cust_Phone NOT LIKE '%[^0-9]%'),
	Cust_Ad NVARCHAR(250) NOT NULL,
	BR_Id CHAR(10) FOREIGN KEY REFERENCES BRANCH(BR_Id)
)
CREATE TABLE ACCOUNT
(
	AC_No CHAR(10) PRIMARY KEY,
	AC_Balance DECIMAL(18,2) NOT NULL,
	AC_Type NVARCHAR(100) NOT NULL,
	Cust_Id CHAR(10) FOREIGN KEY REFERENCES CUSTOMER(Cust_Id)
)
CREATE TABLE TRANSACTIONS
(
	T_Id CHAR(12) PRIMARY KEY,
	T_Type NVARCHAR(100) NOT NULL,
	T_Amount DECIMAL(18,2) NOT NULL,
	T_Time DATETIME NOT NULL,
	AC_No CHAR(10) FOREIGN KEY REFERENCES ACCOUNT(AC_No)
)

INSERT INTO BANK 
VALUES
	('B001', N'Ngân hàng A', N'Hà Nội'),
	('B002', N'Ngân hàng B', N'Hồ Chí Minh'),
	('B003', N'Ngân hàng C', N'Đà Nẵng'),
	('B004', N'Ngân hàng D', N'Cần Thơ'),
	('B005', N'Ngân hàng E', N'Hải Phòng'),
	('B006', N'Ngân hàng F', N'Nha Trang'),
	('B007', N'Ngân hàng G', N'Huế'),
	('B008', N'Ngân hàng H', N'Bình Dương'),
	('B009', N'Ngân hàng I', N'Đồng Nai'),
	('B010', N'Ngân hàng J', N'Vũng Tàu'),
	('B011', N'Ngân hàng K', N'Long An'),
	('B012', N'Ngân hàng L', N'An Giang'),
	('B013', N'Ngân hàng M', N'Kiên Giang'),
	('B014', N'Ngân hàng N', N'Bạc Liêu'),
	('B015', N'Ngân hàng O', N'Cà Mau'),
	('B016', N'Ngân hàng P', N'Quảng Ninh'),
	('B017', N'Ngân hàng Q', N'Bắc Ninh'),
	('B018', N'Ngân hàng R', N'Thanh Hóa'),
	('B019', N'Ngân hàng S', N'Nghệ An'),
	('B020', N'Ngân hàng T', N'Hà Tĩnh');

INSERT INTO BRANCH 
VALUES
	('BR001', N'Chi nhánh 1', N'Hà Nội', 'B001'),
	('BR002', N'Chi nhánh 2', N'HCM', 'B002'),
	('BR003', N'Chi nhánh 3', N'Đà Nẵng', 'B003'),
	('BR004', N'Chi nhánh 4', N'Cần Thơ', 'B004'),
	('BR005', N'Chi nhánh 5', N'Hải Phòng', 'B005'),
	('BR006', N'Chi nhánh 6', N'Nha Trang', 'B006'),
	('BR007', N'Chi nhánh 7', N'Huế', 'B007'),
	('BR008', N'Chi nhánh 8', N'Bình Dương', 'B008'),
	('BR009', N'Chi nhánh 9', N'Đồng Nai', 'B009'),
	('BR010', N'Chi nhánh 10', N'Vũng Tàu', 'B010'),
	('BR011', N'Chi nhánh 11', N'Long An', 'B011'),
	('BR012', N'Chi nhánh 12', N'An Giang', 'B012'),
	('BR013', N'Chi nhánh 13', N'Kiên Giang', 'B013'),
	('BR014', N'Chi nhánh 14', N'Bạc Liêu', 'B014'),
	('BR015', N'Chi nhánh 15', N'Cà Mau', 'B015'),
	('BR016', N'Chi nhánh 16', N'Quảng Ninh', 'B016'),
	('BR017', N'Chi nhánh 17', N'Bắc Ninh', 'B017'),
	('BR018', N'Chi nhánh 18', N'Thanh Hóa', 'B018'),
	('BR019', N'Chi nhánh 19', N'Nghệ An', 'B019'),
	('BR020', N'Chi nhánh 20', N'Hà Tĩnh', 'B020');

INSERT INTO CUSTOMER 
VALUES
	('C001', N'Nguyễn Văn A', '09123456701', N'Hà Nội', 'BR001'),
	('C002', N'Trần Thị B', '09123456702', N'HCM', 'BR002'),
	('C003', N'Lê Văn C', '09123456703', N'Đà Nẵng', 'BR003'),
	('C004', N'Phạm Thị D', '09123456704', N'Cần Thơ', 'BR004'),
	('C005', N'Hoàng Văn E', '09123456705', N'Hải Phòng', 'BR005'),
	('C006', N'Đỗ Thị F', '09123456706', N'Nha Trang', 'BR006'),
	('C007', N'Bùi Văn G', '09123456707', N'Huế', 'BR007'),
	('C008', N'Vũ Thị H', '09123456708', N'Bình Dương', 'BR008'),
	('C009', N'Phan Văn I', '09123456709', N'Đồng Nai', 'BR009'),
	('C010', N'Ngô Thị J', '09123456710', N'Vũng Tàu', 'BR010'),
	('C011', N'Dương Văn K', '09123456711', N'Long An', 'BR011'),
	('C012', N'Tạ Thị L', '09123456712', N'An Giang', 'BR012'),
	('C013', N'Đinh Văn M', '09123456713', N'Kiên Giang', 'BR013'),
	('C014', N'Lý Thị N', '09123456714', N'Bạc Liêu', 'BR014'),
	('C015', N'Hà Văn O', '09123456715', N'Cà Mau', 'BR015'),
	('C016', N'Nguyễn Thị P', '09123456716', N'Quảng Ninh', 'BR016'),
	('C017', N'Trịnh Văn Q', '09123456717', N'Bắc Ninh', 'BR017'),
	('C018', N'Võ Thị R', '09123456718', N'Thanh Hóa', 'BR018'),
	('C019', N'Chu Văn S', '09123456719', N'Nghệ An', 'BR019'),
	('C020', N'Phùng Thị T', '09123456720', N'Hà Tĩnh', 'BR020');

INSERT INTO ACCOUNT 
VALUES
	('AC001', 5000000, N'Tiết kiệm', 'C001'),
	('AC002', 8000000, N'Thanh toán', 'C002'),
	('AC003', 12000000, N'Tiết kiệm', 'C003'),
	('AC004', 3000000, N'Thanh toán', 'C004'),
	('AC005', 15000000, N'Tiết kiệm', 'C005'),
	('AC006', 6000000, N'Thanh toán', 'C006'),
	('AC007', 7000000, N'Tiết kiệm', 'C007'),
	('AC008', 9000000, N'Thanh toán', 'C008'),
	('AC009', 11000000, N'Tiết kiệm', 'C009'),
	('AC010', 4000000, N'Thanh toán', 'C010'),
	('AC011', 13000000, N'Tiết kiệm', 'C011'),
	('AC012', 2000000, N'Thanh toán', 'C012'),
	('AC013', 14000000, N'Tiết kiệm', 'C013'),
	('AC014', 5000000, N'Thanh toán', 'C014'),
	('AC015', 16000000, N'Tiết kiệm', 'C015'),
	('AC016', 7000000, N'Thanh toán', 'C016'),
	('AC017', 10000000, N'Tiết kiệm', 'C017'),
	('AC018', 3500000, N'Thanh toán', 'C018'),
	('AC019', 18000000, N'Tiết kiệm', 'C019'),
	('AC020', 4500000, N'Thanh toán', 'C020');

INSERT INTO TRANSACTIONS 
VALUES
	('T001', N'Nạp tiền', 2000000, GETDATE(), 'AC001'),
	('T002', N'Rút tiền', 1000000, GETDATE(), 'AC002'),
	('T003', N'Nạp tiền', 3000000, GETDATE(), 'AC003'),
	('T004', N'Chuyển khoản', 1500000, GETDATE(), 'AC004'),
	('T005', N'Nạp tiền', 2500000, GETDATE(), 'AC005'),
	('T006', N'Rút tiền', 500000, GETDATE(), 'AC006'),
	('T007', N'Nạp tiền', 1000000, GETDATE(), 'AC007'),
	('T008', N'Chuyển khoản', 2000000, GETDATE(), 'AC008'),
	('T009', N'Nạp tiền', 3500000, GETDATE(), 'AC009'),
	('T010', N'Rút tiền', 800000, GETDATE(), 'AC010'),
	('T011', N'Nạp tiền', 4000000, GETDATE(), 'AC011'),
	('T012', N'Chuyển khoản', 600000, GETDATE(), 'AC012'),
	('T013', N'Nạp tiền', 5000000, GETDATE(), 'AC013'),
	('T014', N'Rút tiền', 1200000, GETDATE(), 'AC014'),
	('T015', N'Nạp tiền', 4500000, GETDATE(), 'AC015'),
	('T016', N'Chuyển khoản', 700000, GETDATE(), 'AC016'),
	('T017', N'Nạp tiền', 3200000, GETDATE(), 'AC017'),
	('T018', N'Rút tiền', 900000, GETDATE(), 'AC018'),
	('T019', N'Nạp tiền', 5500000, GETDATE(), 'AC019'),
	('T020', N'Chuyển khoản', 1100000, GETDATE(), 'AC020');

select * from ACCOUNT