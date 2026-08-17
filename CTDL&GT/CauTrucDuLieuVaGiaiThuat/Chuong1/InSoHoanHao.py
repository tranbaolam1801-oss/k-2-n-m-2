#In ra tất cả các số hoàn hảo từ 1 đến n
def is_perfect(n):
    if n < 1:
        return False
    sum = 1
    for i in range(2,n//2+1):
        if n % i == 0: 
            sum +=i
    if sum == n:
        return True
    else:
        return False

n = int(input("Nhap n: "))
import time
start_time = time.time()
print(f"Dsach tất cả số hoàn hảo từ 1 đến {n} ")
for i in range(2,n):
    if is_perfect(i):
        print(i, end=" ")
end_time = time.time()
elapsed_time = end_time - start_time
print("elapsed_time : {0}".format(elapsed_time) + "[sec]")



