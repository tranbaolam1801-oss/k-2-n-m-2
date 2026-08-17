def GT(n):
    if n == 0:
        return 1
    else:
        return n * GT(n - 1)
n = int(input())
print(GT(n))
