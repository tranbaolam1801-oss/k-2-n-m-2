import math
def SNT(x):
    if x < 2:
        return False
    for i in range(2, int(math.sqrt(x)) + 1):
        if x % i == 0:
            return False
    return True
n = int(input("Nhap n = "))
for i in range(1, n):
    if SNT(i):
        print(i, end = " ")