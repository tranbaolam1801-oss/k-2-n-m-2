def Bubble_sort(A, n):
    for i in range(n-1):
        for j in range(n, i, -1):
            if A[j-1] > A[j]:
                A[j-1], A[j] = A[j], A[j-1]
    return A
def Selection_sort(A, n):
    for i in range(n-1):
        min = i
        for j in range(i+1, n):
            if A(j) < A[min]:
                min = j
        if min != i:
            A[i], A[j] = A[j], A[min]
    return A
def Interchange_sort(A, n):
    for i in range(n-1):
        for j in range(i+1, n):
            if A[i] > A[j]:
                A[i], A[j] = A[j], A[i]
    return A
def Insertion_sort(A, n):
    for i in range(n-1):
        pos = i
        key = A[i+1]
        while pos >= 0 and A[pos] >  key:
            A[pos+1] = A[pos]
            pos -= 1
        A[pos+1] = key
    return A
def quick_sort(A):
    if len(A) <= 1:
        return A
    mid_index = len(A) // 2
    pivot = A[mid_index]
    left = [x for x in A if x < pivot]
    mid = [x for x in A if x == pivot]
    right = [x for x in A if x > pivot]
    return quick_sort(left) + mid + quick_sort(right)