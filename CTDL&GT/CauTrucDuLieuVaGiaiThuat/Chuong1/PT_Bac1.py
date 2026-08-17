#Giai phuong trinh bac 1:
a = int(input("Nhap a:"))
b = int(input("Nhap b:"))
if a==0:
    if b==0:
        print("Phuong trinh vo so nghiem")
    else:
        print("Phuong trinh vo nghiem")
else:
    x = -b/a
    print(f"Nghiem cua phuong trinh x = {x}")
    