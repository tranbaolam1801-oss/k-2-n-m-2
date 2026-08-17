def binary_search(a, n, x):
    i = 0
    j = n - 1

    while i <= j:
        m = (i + j) // 2
        if x == a[m]:
            return m      # Tìm thấy x tại vị trí m
        if x < a[m]:
            j = m - 1
        else:
            i = m + 1

    return -1             # Không tìm thấy x
a = [1, 3, 5, 7, 9, 11]
n = len(a)
x = 7

kq = binary_search(a, n, x)
print(kq)

