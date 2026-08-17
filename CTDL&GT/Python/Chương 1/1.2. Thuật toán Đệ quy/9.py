def ThapHaNoi(n, A, B, C):
    if n == 1:
        print(A, "-->", C)
    else:
        ThapHaNoi(n - 1, A, C, B)
        ThapHaNoi(1, A, B, C)
        ThapHaNoi(n - 1, B, A, C)
A = "A"; B = "B"; C = "C"
n = int(input("Nhap so luong dia: "))
ThapHaNoi(n, A, B, C)