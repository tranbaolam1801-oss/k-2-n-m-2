# Cách 1: 
import time
def Tich(n):
    if n == 1:
        return 1
    else:
        return n * Tich(n - 1)
n = int(input("Nhap n = "))
bd = time.time()
tich = Tich(n)
kt = time.time()
print(f"Tich P = {tich}")
print(f"Thời gian thực hiện: {kt-bd}")

# Cách 2:
# def Tich(i, n):
#     if i == n:
#         return n
#     else:
#         return i * Tich(i + 1, n)
# n = int(input("Nhap n = "))
# print(f"Tich P = {Tich(1, n)}")