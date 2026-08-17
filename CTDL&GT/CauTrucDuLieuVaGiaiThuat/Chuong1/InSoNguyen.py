#In ra tất cả các số nguyên tố từ 1 đến n

def is_prime(n):
    if n < 2:
        return False
    for i in range(2, int(n**0.5) + 1):
        if n % i == 0:
            return False
    return True

n = int(input("Nhap n: "))
import time
start_time = time.time()
for i in range(1, n + 1):
    if is_prime(i):
        print(i, end=" ")
end_time = time.time()
elapsed_time = end_time - start_time
print("elapsed_time : {0}".format(elapsed_time) + "[sec]")
print()