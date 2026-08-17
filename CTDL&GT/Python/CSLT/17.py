
n = int(input())
L = []
for i in range(n):
    x = int(input())
    L.append(x)
x = int(input())
y = int(input())
L.append(x)
L.remove(y)
print(*L)