import time

def So_Hoan_Hao(n):
    Tong = 0
    for i in range(1, int(n/2) + 1):
        if n % i == 0:
            Tong += i
    if Tong == n:
        return True
    else:
        return False
n = int(input())
bd = time.time()
for i in range(1, n):
    if So_Hoan_Hao(i):
        print(i, end = " ")
kt = time.time()
print(f"Thời gian thực thi: {kt-bd}")