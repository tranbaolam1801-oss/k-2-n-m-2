import random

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
n = int(input("Nhập n: "))
st = Stack()
for i in range(n):
    x = random.randint(0, 100)
    st.push(x)
print("Stack ban đầu: ", st.stack)
print("Lấy ra từ stack và nhân đôi:")
while not st.is_empty():
    x = st.pop()
    print(x * 2, end=" ")
