import random

# Danh sách toàn bộ thành viên
members = [
    "Trịnh Thị Phương Linh",
    "Cái Thị Quỳnh Nga",
    "Trương Ngọc Ánh Tuyết",
    "Nguyễn Thị Ngọc Hạnh",
    "Nguyễn Đăng Đạt",
    "Nguyễn Thị Hoàng Na",
    "Bùi Khánh Linh",
    "Huỳnh Thuận Vũ",
    "Nguyễn Nhật Hạ",
    "Nguyễn Trường Giang",
    "Dương Văn Nhật Minh",
    "Tô Nguyễn Quốc Bảo",
    "Nguyễn Đình Kha",
    "Nguyễn Thị Ái Nhân",
    "Nguyễn Văn An",
    "Trần Linh Đan",
    "Trần Thị Thùy Trinh",
    "Võ Đình Khoa",
    "Hồ Văn Trường"
]

# Đội trưởng
captains = [
    "Huỳnh Thuận Vũ",
    "Nguyễn Nhật Hạ",
    "Nguyễn Trường Giang",
    "Trịnh Thị Phương Linh"
]

# Khởi tạo team với đội trưởng
teams = {captain: [captain] for captain in captains}

# Danh sách còn lại (loại đội trưởng ra)
remaining_members = [m for m in members if m not in captains]

# Xáo trộn ngẫu nhiên
random.shuffle(remaining_members)

# Chia vòng tròn vào các team
for i, member in enumerate(remaining_members):
    captain = captains[i % len(captains)]
    teams[captain].append(member)

# In kết quả
for captain, team in teams.items():
    print(f"\nTeam {captain}:")
    for member in team:
        print("-", member)
