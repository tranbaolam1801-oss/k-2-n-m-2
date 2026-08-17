# def bubble_sort(A):
#     for i in range(len(A) - 1):
#         for j in range(len(A) - 1, 0, -1):
#             if A[j] < A[j - 1]:
#                 A[j], A[j - 1] = A[j - 1], A[j]
#     return A

def bubble_sort(A, n):
    for i in range(n - 1):
        for j in range(n - 1, i, -1):
            if A[j - 1] > A[j]:
                A[j - 1], A[j] = A[j], A[j-1]
    return A
A = [4, 1, 6, 5, 15, 2, 12, 8]
print(bubble_sort(A, 8))