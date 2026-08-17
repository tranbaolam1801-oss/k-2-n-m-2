def Laikep(n):
    if n == 0:
        return 10000
    else:
        return 1.11 * Laikep(n - 1)
print(Laikep(10))