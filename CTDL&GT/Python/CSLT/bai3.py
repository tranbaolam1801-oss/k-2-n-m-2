def nhap_so():
    a = float(input("a="))
    b = float(input("b="))
    return a, b
def nhap_toantu():
    return input("Toan tu: ")
def inkq(a, b, toantu):
    if toantu == '+':
        print(f"{a}+{b}={a+b}")
    elif toantu == '-':
        print(f"{a}-{b}={a-b}")
    elif toantu == '*':
        print(f"{a}*{b}={a*b}")
    elif toantu == '/':
        if b == 0:
            print("Khong the chia cho 0!")
        else:
            print(f"{a}/{b}={a/b}")
    else:
        print("Toan tu khong hop le!")
while True:
    a, b = nhap_so()
    toantu = nhap_toantu()
    inkq(a, b, toantu)
    chon = input("Tiep tuc: ")
    if chon.lower() == 't':
        break
