
n = int(input())
san_pham = {}
for i in range(n):
    chuoi = input().split()
    ten_sp = chuoi[0]              
    so_luong = int(chuoi[1])       
    san_pham[ten_sp] = so_luong
sapxep = sorted(san_pham.keys())
tong = 0
for ten in sapxep:
    print(f"{ten}: {san_pham[ten]}")
    tong += san_pham[ten]
print(f"Tong: {tong}")
