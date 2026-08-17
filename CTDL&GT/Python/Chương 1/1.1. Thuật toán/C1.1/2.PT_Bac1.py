a, b = map(int, input().split())
if a == 0:
    if b == 0:
        print("Phuong trinh co vo so nghiem")
    if b != 0:
        print("Phuong trinh vo nghiem")
else:
    print(f"Nghiem cua phuong trinh la: {-b / a:.2f}")
