class SinhVien:
    def __init__(self, MaSV, HoTen, Diem1, Diem2):
        self.MaSV = MaSV
        self.HoTen = HoTen
        self.Diem1 = Diem1
        self.Diem2 = Diem2
        self.DiemTB = 0
        self.next = None
class QuanLySinhVien:
    def __init__(self):
        self.head = None
        self.last = None
    def ThemSV(self, sinhvien):
        if self.head is None:
            self.head = self.last = sinhvien
        else:
            self.last.next = sinhvien
            self.last = sinhvien
    def Nhap_DanhSach(self):
        n = int(input("Nhap so luong sinh vien: "))
        for i in range(n):
            print(f"Nhap sinh vien thu {i + 1}: ")
            masv = input("Ma sinh vien: ")
            hoten = input("Ho va ten: ")
            d1 = float(input("Diem 1: "))
            d2 = float(input("Diem 2: "))
            sinhvien = SinhVien(masv, hoten, d1, d2)
            self.ThemSV(sinhvien)
    def Tinh_DiemTB(self):
        temp = self.head
        while temp:
            DiemTB = (self.Diem1 + self.Diem2) / 2
            temp = temp.next
    def In_DanhSach(self):
        temp = self.head
        while temp:
            print(f"{temp.MaSV}|{temp.HoTen}|{temp.Diem1}|{temp.Diem2}|{temp.DiemTB}")
            temp = temp.next
    def Xoa_SinhVien(self, ten):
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
    def 