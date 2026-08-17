def Fibonacci(n):
    if n == 1 and n == 2:
        return 1
    else:
        return Fibonacci(n - 1) + Fibonacci(n - 2)

n = int(input())
print(Fibonacci(n))