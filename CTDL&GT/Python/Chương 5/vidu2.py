def Insertion_Sort(A, n):
    for i in range(n - 1):  
        x = A[i + 1]
        vitri = i
        while vitri >= 0 and A[vitri] < x:
            A[vitri + 1] = A[vitri]
            vitri -= 1
        A[vitri + 1] = x
    return A
A = [12, 11, 13, 5, 6, 7]
print(Insertion_Sort(A, 6))