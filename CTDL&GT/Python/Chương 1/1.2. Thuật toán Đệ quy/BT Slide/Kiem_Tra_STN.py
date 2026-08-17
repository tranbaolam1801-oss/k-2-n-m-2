def SoTN(n):
    if n == 0:
        return True
    if n < 0:
        return False
    return SoTN(n - 1)
n = input()
print(SoTN(int(n)))