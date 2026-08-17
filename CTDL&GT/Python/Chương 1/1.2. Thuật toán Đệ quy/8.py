# In xâu đảo ngược không đệ quy tà đạo
# S = list(input("Nhap chuoi muon dao nguoc: "))
# print(S[::-1])
def XauDaoNguoc(S):
    S1 = ""
    for i in range(len(S) - 1, -1, -1):
        S1 += S[i]
    print(S1)
S = input("Nhap chuoi S: ")
XauDaoNguoc(S)

# def XauDaoNguoc(S):
#     for i in range(len(S) - 1, -1, -1):
#         print(S1)
# S = input("Nhap chuoi S: ")
# XauDaoNguoc(S)

# In xâu đảo ngược dùng Đệ Quy
def DaoNguoc(S):
    if S != "":
        print(S[-1], end = "")
        S = S[0:len(S) - 1]
        DaoNguoc(S)
DaoNguoc(S)