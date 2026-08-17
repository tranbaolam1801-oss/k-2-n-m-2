import math
a, b, c = map(int, input().split())
if a == 0:
    if b == 0:
        if c == 0:
            print("Phuong trinh co vo so nghiem")
        else:
            print("Phuong trinh vo nghiem")
    else:
        print(f"Phuong trinh co nghiem duy nhat la: {- c/ b:.2f}")
else:
    denta = b ** 2 - 4 * a * c
    if denta < 0:
        print("Phuong trinh vo nghiem")
    elif denta == 0:
        print(f"Phuong trinh có nghiem kep la: {- b / (2 * a):.2f}")
    else:
        can_denta = math.sqrt(denta)
        x1 = (- b - can_denta) / (2 * a)
        x2 = (- b + can_denta) / (2 * a)
        print(f"Phuong trinh co 2 nghiem phan biet: \n{x1:.2f}\n{x2:.2f}")