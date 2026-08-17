# class Node:
#     def __init__(self, data):
#         self.data = data
#         self.next = None
# class LinkedList:
#     def __init__(self):
#         self.head = None
#         self.last = None
#     def add_last(self, data):
#         new_node = Node(data)
#         if self.head is None:
#             self.head = self.last = new_node
#         else:
#             self.last.next = new_node
#             self.last = new_node
#     def sum_list(self):
#         total = 0
#         temp = self.head
#         while temp:
#             total += temp.data
#             temp = temp.next
#         return total
# L = list(map(int, input().split()))
# ll = LinkedList()
# for x in L:
#     ll.add_last(x)
# print(ll.sum_list())

# class Node:
#     def __init__(self, data):
#         self.data = data
#         self.next = None
# class LinkedList:
#     def __init__(self):
#         self.head = None
#     def add_last(self, data):
#         new_node = Node(data)
#         if self.head is None:
#             self.head = new_node
#         else:
#             temp = self.head
#             while temp.next:
#                 temp = temp.next
#             temp.next = new_node
#     def sum_list(self):
#         total = 0
#         temp = self.head
#         while temp:
#             total += temp.data
#             temp = temp.next
#         return total

# Trộn mảng
# def Tron_mang(A, B):
#     i = 0
#     j = 0
#     L = []
#     while i < len(A) and j < len(B):
#         if A[i] < B[j]:
#             L.append(A[i])
#             i += 1
#         else:
#             L.append(B[j])
#             j += 1
#     while i < len(A):
#         L.append(A[i])
#         i += 1
#     while j < len(B):
#         L.append(B[j])
#         j += 1
#     return L
# A = [1, 2, 7]
# B = [1, 2, 4]
# print(Tron_mang(A, B))

# Tổng các số nguyên
# class Node:
#     def __init__(self, data):
#         self.data = data
#         self.next = None
# class LinkedList:
#     def __init__(self):
#         self.head = None
#         self.last = None
#     def add_num(self, data):
#         new_node = Node(data)
#         if self.head is None:
#             self.head = self.last = new_node
#         else:
#             self.last.next = new_node
#             self.last = new_node
#     def sum_list(self):
#         total = 0
#         temp = self.head
#         while temp:
#             total += temp.data
#             temp = temp.next
#         return total

# Nối 2 danh sách liên kết
class Node:
    def __init__(self, data):
        self.data = data
        self.next = None
class LinkedList:
    def __init__(self):
        self.head = None
        self.last = None
    def add_num(self, data):
        new_node = Node(data)
        if self.head is None:
            self.head = self.last = new_node
        else:
            self.last.next = new_node
            self.last = new_node
    def concat(self, other):
        if self.head is None:
            self.head = other.head
            self.last = other.last
            return
        if other.head is None:
            return
        self.last.next = other.head
        self.last = other.last