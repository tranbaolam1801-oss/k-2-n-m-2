#Giai phuong trinh bac 2:
a = int(input("Nhap a:"))
b = int(input("Nhap b:"))
c = int(input("Nhap c:"))
if a==0:
    if b==0:
        if c==0:
            print("Phuong trinh vo so nghiem")
        else:
            print("Phuong trinh vo nghiem")
    else:
        x = -c/b
        print(f"Phuong trinh tro thanh bac 1, co nghiem duy nhat: x = {x}")
else: 
    delta = b**2 - 4*a*c
    if delta<0:
        print("Phuong trinh co vo nghiem")
    elif delta==0:
        x = -b/(2*a)
        print(f"Phuong trinh co nghiem kha nang duy nhat: x1=x2={x}")
    else:
        x1 = (-b + delta**0.5) / (2*a)
        x2 = (-b - delta**0.5) / (2*a)
        print(f"Phuong trinh co 2 nghiem phan biet: x1={x1}, x2={x2}")
