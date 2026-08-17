def Bubble_Sort(A, n):
    for i in range(n - 1):
        for j in range(n - 1 - i):
            if A[j] > A[j + 1]:
                A[j], A[j + 1] = A[j + 1], A[j]
    return A
def Selection_Sort(A, n):
    for i in range(n):
        min_index = i
        for j in range(i, n):
            if A[min_index] > A[j]:
                min_index = j
        A[min_index], A[i] = A[i], A[min_index]
    return A
def Insertion_Sort(A, n):
    for i in range(1, n):
        key = A[i]
        j = i - 1
        while j >= 0 and A[j] > key:
            A[j + 1] = A[j]
        A[j + 1] = key
    return A
n = int(input("Nhap so luong phan tu: "))
A = list(map(int, input().split()))
# A.sort() # Dùng thư viện có sẵn
# print(A)
print(Bubble_Sort(A, n))
print(Selection_Sort(A, n))
print(Insertion_Sort(A, n))