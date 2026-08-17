def NhiPhan(k, n, s):
    for i in range(2):
        s[k] = i
        if k == n - 1:
            print(*s, sep = "")
        else:
            NhiPhan(k + 1, n, s)
n = int(input())
s = [0] * n
NhiPhan(0, n, s)

# def Tim(i,k,x): 
#     for j in range (2):
#         x[i] = j
#         if i == k - 1:
#             print (x)
#         else:
#             Tim(i+1,k,x)
 
# k=int(input())
# x=[0] * k
# Tim(0, k, x)