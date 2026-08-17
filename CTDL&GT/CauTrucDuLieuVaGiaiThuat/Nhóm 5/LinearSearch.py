#input: dãy A, K 
#output: vị trí của K, nếu phần tử không tồn tại
# thì trả về -1
def LinerSearch(A, K):
    n = len(A)
    found = 0
    for i in range(n):
        if A[i] == K:
            print("Đã tìm thấy:", K, "tại vị trí:", i)
            found = 1
    if found == 0:
        print("Không tìm thấy:", K)
        

A = [1, 99, 3, 42, 56, 3, 8, 17]
K = int(input("Nhập số cần tìm kiếm: "))
LinerSearch(A, K)

while True:
    yn = input("bạn có muốn tiếp tục tìm kiếm không? (y/n) : ")
    if yn == "y":
        K = int(input("Nhập số cần tìm kiếm: "))
        LinerSearch(A, K)
    else:
        break
    print("đã kết thúc tìm kiếm")
    
    