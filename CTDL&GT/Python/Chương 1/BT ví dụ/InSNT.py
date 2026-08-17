import math
import time
def Sang_NguyenTo(n):
    is_SNT = [True] * (n + 1)
    is_SNT[0] = is_SNT[1] = False
    for i in range(2, int(math.sqrt(n)) + 1):
        if is_SNT:
            for j in range(i ** 2, n + 1, i):
                is_SNT[j] = False
    return is_SNT

def InKQ(Sang_SNT, n):
    for i in range(2, n + 1):
        if Sang_SNT[i]:
            print(i, end = " ")
n = int(input("Nhap n = "))
bd = time.time()
Sang_SNT = Sang_NguyenTo(n)
InKQ(Sang_SNT, n)
kt = time.time()
print()
print(f"Thời gian thực thi: {kt - bd}")