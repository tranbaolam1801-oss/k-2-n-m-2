# 19
# s = input()
# L = s.split(',')
# D = {}
# for x in L:
#     key, value = x.split('=')
#     D[key] = value
# D2 = {}
# for key in D:
#     value = D[key]
#     D2[value] = key
# for k in sorted(D2):
#     print(f"{k}: {D2[k]}")
n = int(input()) 
D = {} 
for i in range(n): 
    s = input().split() 
    key = s[0] 
    value = int(s[1]) 
    D[key] = value
Q = int(input())
for i in range(Q):
    s1 = input().split()
    if s1[0] == "THEM":
        k = s1[1]
        v = int(s1[2])  
        D[k] = v
    elif s1[0] == "XOA":
        k = s1[1]
        if k in D:
            del D[k]
    elif s1[0] == "IN":
        for k in sorted(D):
            print(f"{k}: {D[k]}")