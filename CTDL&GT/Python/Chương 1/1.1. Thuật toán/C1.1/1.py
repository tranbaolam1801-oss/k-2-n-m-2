a, b = map(int, input().split())
print("Tong 2 so nguyen a va b la: ", a + b)
print("Hieu 2 so nguyen a va b la: ", a - b)
print("Tich 2 so nguyen a va b la: ", a * b)
if b != 0:
    print("Thuong 2 so nguyen a va b la: ", round(a / b, 2))
else:
    print("Khong the chia cho 0")
