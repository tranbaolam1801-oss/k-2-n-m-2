#Tìm phần tử lớn nhất của một dãy gồm n số nguyên
n = int(input("Nhap day so nguyen n:"))
arr=[]
#nhap cac phan tu:
for i in range (n):
    ptu = int(input(f"nhap phan tu thu {i+1}: "))
    arr.append(ptu)
#kiem tra phan tu lon nhat:
ptu_max = arr[0]
for i in arr:
    if i > ptu_max:
        ptu_max = i
print(f"Phan tu lon nhat la: {ptu_max}")


    