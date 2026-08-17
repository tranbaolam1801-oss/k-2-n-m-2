def nhap():
    n = int(input("n="))
    return n
def giaithua(n):
    if n == 0:
        return 1
    gt = 1
    for i in range(1, n + 1):
        gt *= i
    return gt
def inkq(n, X):
    print(f"{n}!={X}")
n = nhap()
X = giaithua(n)
inkq(n, X)