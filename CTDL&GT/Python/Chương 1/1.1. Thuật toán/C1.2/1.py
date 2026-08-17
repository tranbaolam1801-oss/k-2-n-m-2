def kiemtraTonTai(A, x):
    vi_tri_list = []
    for i in range(0, len(A)):
        if A[i] == x:
            vi_tri_list.append(i)
    if len(vi_tri_list) > 0:
        print("Vi tri cua x trong A la: ",*vi_tri_list)
    else:
        print("x khong ton tai trong A")   
n = int(input("Nhap so luong phan tu: "))
A = list(map(int, input("Nhap cac phan tu cua mang A: ").split()))
x = int(input("Nhap so nguyen x: "))
kiemtraTonTai(A, x)
# if x in A:
#     pos = A.index(x)
#     print(f"Phần tử {x} tồn tại trong mảng tại vị trí {pos}")
# else:
#     print(f"Phần tử {x} không tồn tại trong mảng")
kiemtraTonTai(A, x)
