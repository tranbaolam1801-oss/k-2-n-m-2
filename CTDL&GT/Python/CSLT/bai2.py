import math

def Nhap():
    n = int(input("n="))
    return n
def SNT(i):
    if i < 2:
        return False
    for j in range(2, int(math.sqrt(i)) + 1):
        if i % j == 0:
            return False
    return True
def Inkq(n):
    dem = 0
    i = 2
    while dem < n:
        if SNT(i):
            print(i, end = ', ')
            dem += 1
        i += 1
n = Nhap()
Inkq(n)