class Node:
    def __init__(self, data):
        self.data = data
        self.firstChild = None
        self.nextSibling = None
def add_child(parent, child):
    if parent.firstChild is None:
        parent.firstChild = child
    else:
        temp = parent.firstChild
        while temp.nextSibling is not None:
            temp = temp.nextSibling
        temp.nextSibling = child
def preorder(root):
    if root is None:
        return
    print(root.data, end=" ")
    preorder(root.firstChild)
    preorder(root.nextSibling)
print("Nhap 10 gia tri nut:")
values = list(map(int, input().split()))
while len(values) != 10:
    print("Phai nhap dung 10 so:")
    values = list(map(int, input().split()))
nodes = {v: Node(v) for v in values}
root = nodes[values[0]]
print("Nhap cac cap cha con (9 dong):")
for _ in range(9):
    p, c = map(int, input().split())
    add_child(nodes[p], nodes[c])
print("Danh sach cac nut (Preorder):")
preorder(root)