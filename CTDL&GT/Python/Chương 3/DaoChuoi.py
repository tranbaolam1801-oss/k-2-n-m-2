# def DaoChuoi(chuoi):
#     stack = []
#     dao_chuoi = ""
#     for x in chuoi:
#         stack.append(x)
#     while stack:
#         dao_chuoi += stack.pop()
#     return dao_chuoi
# chuoi = input("Nhập xâu: ")
# print(f"Xâu đảo ngược là: {DaoChuoi(chuoi)}")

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
chuoi = input("Nhập xâu: ")
st = Stack()
for x in chuoi:
    st.push(x)
dao_nguoc = ""
while not st.is_empty():
    dao_nguoc += st.pop()
print("Xâu đảo ngược:", dao_nguoc)
