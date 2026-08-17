class SinhVien:
    def __init__(self, MaSV, HoTen, Diem1, Diem2):
        self.MaSV = MaSV
        self.HoTen = HoTen
        self.Diem1 = Diem1
        self.Diem2 = Diem2
        self.DiemTB = 0
        self.next = None
class DanhSachSV:
    def __init__(self):
        self.head = None
        self.last = None
    def themSV(self, sv):
        if self.head is None:
            self.head = self.last = sv
        else:
            self.last.next = sv
            self.last = sv
    def nhap_DanhSach(self, n):
        for i in range(n):
            print(f"nhập sinh viên thứ {i + 1}: ")
            masv = input("Mã sinh viên: ")
            ten = input("Tên sinh viên: ")
            diem1 = float(input("Điểm 1: "))
            diem2 = float(input("Điểm 2: "))
            sv = SinhVien(masv, ten, diem1, diem2)
            self.themSV(sv)
    def tinhDiemTB(self):
        p = self.head
        while p:
            p.DiemTB = (p.Diem1 + p.Diem2) / 2
            p = p.next
    def inDanhSach(self):
        p = self.head
        while p:
            print(f"{p.MaSV} | {p.HoTen} | {p.Diem1} | {p.Diem2} | TB = {p.DiemTB}")
            p = p.next
    def xoaTheoTen(self, ten):
        if self.head is None:
            return
        if self.head.HoTen == ten:
            self.head = self.head.next
            if self.head is None:
                self.last = None
            return
        prev = self.head
        curr = self.head.next
        while curr:
            if curr.HoTen == ten:
                prev.next = curr.next
                if curr == self.last:
                    self.last = prev
                return
            prev = curr
            curr = curr.next
    def diemTBToanDS(self):
        tong = 0
        dem = 0
        p = self.head
        while p:
            tong += (p.Diem1 + p.Diem2) / 2
            dem += 1
            p = p.next
        return tong / dem if dem > 0 else 0
    def xoaTatCa(self):
        self.head = None
        self.last = None

ds = DanhSachSV()
n = int(input("Nhập số lượng sinh viên: "))
ds.nhap_DanhSach(n)
ds.tinhDiemTB()
print("\nDanh sách sinh viên:")
ds.inDanhSach()
ten_xoa = input("\nNhập tên SV cần xóa: ")
ds.xoaTheoTen(ten_xoa)
print("\nDanh sách sau khi xóa:")
ds.inDanhSach()
print("\nĐiểm TB toàn danh sách:", ds.diemTBToanDS())
ds.xoaTatCa()
print("\nĐã xóa toàn bộ danh sách.")