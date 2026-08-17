import math
def SNT(n):
    is_SNT = [True] * (n + 1)
    is_SNT[0] = is_SNT[1] = False
    for i in range(2, int(math.sqrt(n)) + 1):
        if is_SNT:
            for j in range(i ** 2, n + 1, i):
                is_SNT[j] = False
    return is_SNT
def InKQ(Sang_NT, n):
    for i in range(2, n):
        if Sang_NT[i]:
            print(i, end = ' ')
n = int(input("Nhap n = "))
Sang_NT = SNT(n)
InKQ(Sang_NT, n)
        