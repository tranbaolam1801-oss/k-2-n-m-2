# Cho 2 số nguyên a,b. Tính tổng, hiệu (a-b), tích, thương (a/b) của 2 số đó.
a = int(input("Nhap a:"))
b = int(input("Nhap b:"))
#Tinh tong:
tong = a + b
# Tinh hieu:
hieu = a - b
# Tinh tich:
tich = a * b
# Tinh thuong:
if b == 0:
    thuong = "Khong the tinh thuong voi b = 0"
else:
    thuong = a / b
#Hien thi ket qua:
print(f"Tong: {tong}, Hieu: {hieu}, Tich: {tich}, Thuong: {thuong}")