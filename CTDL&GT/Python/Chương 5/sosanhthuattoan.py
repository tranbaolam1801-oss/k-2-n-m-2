import random
import time

def Interchange_Sort(A, n):
    for i in range(n - 1):
        for j in range(i + 1, n):
            if A[i] > A[j]:
                A[i], A[j] = A[j], A[i]
    return A
def Selection_Sort(A, n):
    for i in range(n - 1):
        vitri = i
        for j in range(i + 1, n):
            if A[vitri] > A[j]:
                vitri = j
        if i != vitri:
            A[i], A[vitri] = A[vitri], A[i]
    return A
def Insertion_Sort(A, n):
    for i in range(n - 1):  
        x = A[i + 1]
        vitri = i
        while vitri >= 0 and A[vitri] > x:
            A[vitri + 1] = A[vitri]
            vitri -= 1
        A[vitri + 1] = x
    return A
def Bubble_Sort(A, n):
    for i in range(n - 1):
        for j in range(n - 1, i, -1):
            if A[j - 1] > A[j]:
                A[j - 1], A[j] = A[j], A[j-1]
    return A
def Quick_Sort(A):
    if len(A) <= 1:
        return A
    middle_index = len(A) // 2
    pivot = A[middle_index]
    left = [x for x in A if x < pivot]
    right = [x for x in A if x > pivot]
    middle = [x for x in A if x == pivot]
    return Quick_Sort(left) + middle + Quick_Sort(right)
# 
def merge_sort(arr):
    if len(arr) <= 1:
        return arr
    mid = len(arr) // 2
    left = arr[:mid]
    right = arr[mid:]
    left = merge_sort(left)
    right = merge_sort(right)
    return merge(left, right)
def merge(left, right):
    result = []
    i = j = 0
    while i < len(left) and j < len(right):
        if left[i] < right[j]:
            result.append(left[i])
            i += 1
        else:
            result.append(right[j])
            j += 1
    result.extend(left[i:])
    result.extend(right[j:])
    return result
n = 1000
A = [random.randint(1, 9999) for i in range(n)]
A_tang = sorted(A)
A_giam = sorted(A, reverse=True)

def measure_time(sort_func, arr, use_return=False):
    temp = arr.copy()
    start = time.time()

    if use_return:
        temp = sort_func(temp)
    else:
        sort_func(temp, len(temp))

    end = time.time()
    return end - start
# Interchange
inter_random = measure_time(Interchange_Sort, A)
inter_tang = measure_time(Interchange_Sort, A_tang)
inter_giam = measure_time(Interchange_Sort, A_giam)
# Selection
select_random = measure_time(Selection_Sort, A)
select_tang = measure_time(Selection_Sort, A_tang)
select_giam = measure_time(Selection_Sort, A_giam)
# Insertion
insert_random = measure_time(Insertion_Sort, A)
insert_tang = measure_time(Insertion_Sort, A_tang)
insert_giam = measure_time(Insertion_Sort, A_giam)
# Bubble
bubble_random = measure_time(Bubble_Sort, A)
bubble_tang = measure_time(Bubble_Sort, A_tang)
bubble_giam = measure_time(Bubble_Sort, A_giam)
# Quick 
quick_random = measure_time(Quick_Sort, A, True)
quick_tang = measure_time(Quick_Sort, A_tang, True)
quick_giam = measure_time(Quick_Sort, A_giam, True)
# Merge
merge_random = measure_time(merge_sort, A, True)
merge_tang = measure_time(merge_sort, A_tang, True)
merge_giam = measure_time(merge_sort, A_giam, True)


print(f"{'Algorithm':<15}{'Random':<12}{'Tang':<12}{'Giam':<12}")

print(f"{'Interchange':<15}{inter_random:<12.6f}{inter_tang:<12.6f}{inter_giam:<12.6f}")
print(f"{'Selection':<15}{select_random:<12.6f}{select_tang:<12.6f}{select_giam:<12.6f}")
print(f"{'Insertion':<15}{insert_random:<12.6f}{insert_tang:<12.6f}{insert_giam:<12.6f}")
print(f"{'Bubble':<15}{bubble_random:<12.6f}{bubble_tang:<12.6f}{bubble_giam:<12.6f}")
print(f"{'Quick':<15}{quick_random:<12.6f}{quick_tang:<12.6f}{quick_giam:<12.6f}")
print(f"{'Merge':<15}{merge_random:<12.6f}{merge_tang:<12.6f}{merge_giam:<12.6f}")