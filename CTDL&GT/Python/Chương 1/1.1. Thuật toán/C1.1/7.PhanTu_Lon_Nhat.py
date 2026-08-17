n = int(input("Nhap so luong phan tu: "))
A = list(map(int, input("Nhap day so: ").split()))
max = A[0]
for i in range(1, n):
    if A[i] > max:
        max = A[i]
print(max)