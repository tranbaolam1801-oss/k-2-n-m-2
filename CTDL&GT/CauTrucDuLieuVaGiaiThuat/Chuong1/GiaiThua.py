#Tính n! với 0!=1, n!=n*(n-1)*(n-2)…1
import time
start_time = time.time()
def Tinh_GiaThua(n):
    if n == 0:
        return 1
    else:
        return n * Tinh_GiaThua(n-1)
n = int(input("nhap n:"))
print(f"Tinh Giai Thua: {Tinh_GiaThua(n)}")
# n = int(input())
# kq = 1
# if n <= 1:
#     print(kq)
# else:
#     for i in range(2, n + 1):
#         kq *= i
#     print(kq)
end_time = time.time()
elapsed_time = end_time - start_time
print("elapsed_time : {0}".format(elapsed_time) + "[sec]")