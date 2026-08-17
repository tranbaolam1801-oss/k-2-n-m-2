n = int(input())
A = []
for i in range(n):
    x = int(input())
    A.append(x)
k = int(input())
dem = 0
for x in A:
    if x == k:
        dem = dem + 1
if k in A:
    vi_tri = A.index(k)
else:
    vi_tri = -1
print(f"So lan xuat hien: {dem}")
print(f"Vi tri dau tien: {vi_tri}")