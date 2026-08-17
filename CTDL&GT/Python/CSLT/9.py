n = int(input())
D = {}
for i in range(n):
    S = input().split()
    mon = S[0]           
    diem = float(S[1])   
    D[mon] = diem
ten_mon = input()
if ten_mon in D:
    print(f"{D[ten_mon]:.1f}")
else:
    print("Khong tim thay")