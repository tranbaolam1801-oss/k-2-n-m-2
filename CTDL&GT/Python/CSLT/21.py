n = int(input())
A = []
for i in range(n): 
    x = int(input())
    A.append(x)
for i in range(n-1, -1, -1):
    print(A[i], end=" ")