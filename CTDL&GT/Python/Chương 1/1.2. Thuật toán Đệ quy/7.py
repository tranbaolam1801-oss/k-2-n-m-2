def Fibonacci(n):
    x = 1
    y = 1
    for i in range(n):
        print(x, end = " ")
        x, y = y, x + y
n = int(input("Nhap n = "))
Fibonacci(n)

def F(n):
    if n == 1 or n == 2:
        return 1
    else:
        return F(n-1) + F(n-2)
n = int(input("Nhap n = "))
print(F(n))