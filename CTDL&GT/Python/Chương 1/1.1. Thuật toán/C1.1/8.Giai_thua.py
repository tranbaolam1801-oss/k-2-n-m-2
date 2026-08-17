def Giai_thua(n):
    if n == 0:
        return 1
    giaithua = 1
    for i in range(2, n + 1):
        giaithua *= i
    return giaithua
n = int(input("Nhap n = "))
print(f"{n}! = {Giai_thua(n)}")

