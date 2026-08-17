import math

n = int(input("Nhap n = "))
if n < 2:
    print(f"{n} không phải là số nguyên tố")
kiem_tra = True
for i in range(2, int(math.sqrt(n)) + 1):
    if n % i == 0:
        kiem_tra = False
        break
if kiem_tra:
    print(f"{n} là số nguyên tố")
else:
    print(f"{n} khong phải là số nguyên tố")