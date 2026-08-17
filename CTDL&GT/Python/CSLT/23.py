# Bài 23: Sắp xếp danh sách
# Mục đích: Nhập danh sách và sắp xếp tăng dần hoặc giảm dần

# Nhập số lượng phần tử
n = int(input())

# Khai báo danh sách
A = []

# Nhập các phần tử vào danh sách
for i in range(n):
    x = int(input())
    A.append(x)

# Nhập yêu cầu sắp xếp (1 = tăng dần, 2 = giảm dần)
yeu_cau = int(input())

# Sắp xếp
if yeu_cau == 1:
    # Sắp xếp tăng dần
    for i in range(n):
        for j in range(i + 1, n):
            if A[i] > A[j]:
                # Hoán đổi
                temp = A[i]
                A[i] = A[j]
                A[j] = temp
else:
    # Sắp xếp giảm dần
    for i in range(n):
        for j in range(i + 1, n):
            if A[i] < A[j]:
                # Hoán đổi
                temp = A[i]
                A[i] = A[j]
                A[j] = temp

# In danh sách sau khi sắp xếp
print(*A)
