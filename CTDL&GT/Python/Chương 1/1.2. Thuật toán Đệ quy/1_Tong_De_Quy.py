import time
def Tong(n):
    if n == 0:
        return 0
    else:
        return n + Tong(n-1)
n = int(input("Nhap n: "))
bd = time.time()
tong = Tong(n)
kt = time.time()
print(f"Tong {n} so hang dau tien la: {tong}")
print(f"Thời gian chạy chương trình: {kt-bd}")