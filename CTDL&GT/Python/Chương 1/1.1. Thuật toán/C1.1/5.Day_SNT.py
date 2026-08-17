import math

def SNT(i):
    if i < 2:
        return False
    for j in range(2, int(math.sqrt(i)) + 1):
        if i % j == 0:
            return False
    return True

n = int(input("Nhap so nguyen n: "))          
for i in range(2, n + 1):
    if SNT(i):
        print(i, end = " ")