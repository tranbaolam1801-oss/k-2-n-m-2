class Stack:
    def __init__(self):
        self.stack = []
        self.size = 0
    def push(self, x):
        self.stack.append(x)
        self.size += 1
    def pop(self):
        if self.size > 0:
            self.size -= 1
            return self.stack.pop()
    def is_empty(self):
        return self.size == 0
def Chuyen_ki_tu(so_du):
    if so_du < 10:
        return str(so_du)
    else:
        return chr(ord('A') + so_du - 10)
def DoiCoSo(n, x):
    if n == 0:
        return "0"
    st = Stack()
    while n > 0:
        so_du = n % x
        st.push(so_du)
        n //= x
    ket_qua = ""
    while not st.is_empty():
        ket_qua += Chuyen_ki_tu(st.pop())
    return ket_qua
n = int(input("Nhập số hệ 10: "))
x = int(input("Nhập cơ số cần đổi: "))
print("Kết quả:", DoiCoSo(n, x))
