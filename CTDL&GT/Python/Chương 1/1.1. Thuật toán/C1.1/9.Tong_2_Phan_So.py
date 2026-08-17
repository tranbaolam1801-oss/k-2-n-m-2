def UCLN(a, b):
    while b != 0:
        a, b = b, a % b
    return abs(a)
def Rut_Gon(tu, mau):
    ucln = UCLN(tu, mau)
    if mau < 0:
        tu, mau = - tu, - mau
    return tu // ucln, mau // ucln
def Tong_Phan_So(a1, b1, a2, b2):
    tu = a1 * b2 + a2 * b1
    mau = b1 * b2
    return Rut_Gon(tu, mau)
a1, b1 = map(int, input().split())
a2, b2 = map(int, input().split())
tu, mau = Tong_Phan_So(a1, b1, a2, b2)
print(f"Tổng của 2 phân số {a1}/{b1} và {a2}/{b2} là phân số: {tu}/{mau}")