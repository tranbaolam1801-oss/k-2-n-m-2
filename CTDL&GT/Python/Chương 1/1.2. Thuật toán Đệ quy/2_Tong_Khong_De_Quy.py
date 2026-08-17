import time
def Tong(n):
    S = 0
    for i in range(1, n + 1):
        S += i
    return S
n = int(input("Nhap n: "))
bd = time.time()
tong = Tong(n)
kt = time.time()
print(f"Tong {n} so hang dau tien la: {tong}")
print(f"Thời gian thực hiện: {kt-bd}")