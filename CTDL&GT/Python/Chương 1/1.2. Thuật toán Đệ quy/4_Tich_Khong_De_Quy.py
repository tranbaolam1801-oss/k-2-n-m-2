import time
def Tich(n):
    P = 1
    for i in range(2, n + 1):
        P *= i
    return P
n = int(input("Nhap n = "))
bd = time.time()
tich = Tich(n)
kt = time.time()
print(f"Tich P = {tich}")
print(f"Thời gian thực hiện: {kt-bd}")