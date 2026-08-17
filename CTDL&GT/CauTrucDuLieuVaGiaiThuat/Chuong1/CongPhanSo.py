#Thực hiện phép cộng hai phân số:
print("Phan so 1")
tuSo1 = int(input())
mauSo1 = int(input())
print("Phan so 2")
tuSo2 = int(input())
mauSo2 = int(input())
if mauSo1 == mauSo2:
    print(f"Phan so: {tuSo1 + tuSo2}/{mauSo1}")
else:
    print(f"Phan so: {tuSo1 * mauSo2 + tuSo2 * mauSo1}/{mauSo1 * mauSo2}")
