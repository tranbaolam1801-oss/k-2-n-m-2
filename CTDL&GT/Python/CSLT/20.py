n = int(input())
phan_loai = {
    "Gioi": [],
    "Kha": [],
    "Trung_binh": [],
    "Yeu": []
}
for i in range(n):
    line = input().split()
    ten = line[0]
    diem = float(line[1])
    if diem > 8.0:
        phan_loai["Gioi"].append(ten)
    elif diem >= 6.5:
        phan_loai["Kha"].append(ten)
    elif diem >= 5.0:
        phan_loai["Trung_binh"].append(ten)
    else:
        phan_loai["Yeu"].append(ten)
for loai in phan_loai:
    if phan_loai[loai]:
        print(f"{loai}: {', '.join(phan_loai[loai])}")
