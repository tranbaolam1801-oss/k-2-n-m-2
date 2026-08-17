import math
import time
def InCacSoNT(n):
    if n == 2:
        print(n)
    else:
        kt = True
        if n < 2:
            kt = False
        for j in range(2, int(math.sqrt(n)) + 1):
            if n % j == 0:
                kt = False
                break
        if kt:
            print(n, end = " ")
        InCacSoNT(n - 1)
n = int(input("Nhap n = "))
bd = time.time()
InCacSoNT(n - 1)
kt = time.time()
print(f"Thời gian thực hiện: {kt-bd}")
# def InSNT(i, n):
#     if i == n:
#         return
#     else:
#         kt = True
#         for j in range(2, int(math.sqrt(i)) + 1):
#             if i % j == 0:
#                 kt = False
#                 break
#         if kt:
#             print(i, end = " ")
#         InSNT(i + 1, n)
# n = int(input("Nhap n = "))
# InSNT(2, n)         