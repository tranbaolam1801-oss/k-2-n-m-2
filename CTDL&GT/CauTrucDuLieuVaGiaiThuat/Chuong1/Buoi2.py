#Cau 1

# def Tinhtong(n):
#     if (n==1):
#         return 1
#     else:
#         return n + Tinhtong(n-1)
    
# n = int(input("Nhap n = "))
# import time
# start_time = time.time()
# if n>0:
#     print(f"Tong can tim la: {Tinhtong(n)}")  
# else:
#     print("Loi!!!")  
# end_time = time.time()
# elapsed_time = end_time - start_time
# print("elapsed_time : {0}".format(elapsed_time) + "[sec]")
#Cau 2
# n=int(input("Nhap n = "))
# tong = 0
# for i in range (1,n+1):
#     tong +=i
# print(f"Tong = {tong}")

# #Cau 3
# def Tinhtich(n):
#     if (n==1):
#         return 1
#     else:
#         return n * Tinhtich(n-1)

# n =int(input("n = "))
# if (n!=0):
#     print(f"Tich can tim la: {Tinhtich(n)}")
# else:
#     print("Loi!!!")

# #Cau 4
# n = int(input("n = "))
# tich =1
# for i in range(1,n+1):
#     tich *= i
# print(f"Tong = {tich}")

#Cau 5


#Cau 6
# def  checkSNT (n):
#     for i  in range (2,n):
#         if (n%i == 0):
#             return False
#     return True

# n = int(input("Nhap n: "))
# for i in range (1,n):
#     if ( (checkSNT(i) == True) or (i==2) ) and i>=2:
#         print(i, end=" ")

#Cau 7
# n = int(input("Nhap so muon tinh giai thua: "))
# giaithua =1
# for i in range (1,n+1):
#     giaithua *= i
# print(f"Giai thua cua {n} = ",giaithua,sep="")

#Cau 8
# def fibonacci_phi_de_quy(n):
#     f0 = 0
#     f1 = 1
#     fn = 1

#     if n < 0:
#         return -1
#     elif (n == 0) or (n == 1):
#         return n
#     else:
#         for i in range(2, n):
#             f0 = f1
#             f1 = fn
#             fn = f0 + f1
#         return fn
# n = int(input('Nhap vao so nguyen duong n = '))
# print(n, ' so dau tien cua day Fibonacci la:')
# for i in range(0, n):
#     print(fibonacci_phi_de_quy(i))

#fibnacci đệ quy:
# def fibonacci_de_quy(n):
#     if n < 0:
#         return -1
#     elif (n == 0) or (n == 1):
#         return n
#     else:
#         return fibonacci_de_quy(n - 1) + fibonacci_de_quy(n - 2)
# n = int(input('Nhap vao so nguyen duong n = '))
# print(n, ' so dau tien cua day Fibonacci la:')
# for i in range(0, n):
#     print(fibonacci_de_quy(i))

# Cau 9
# nhap = input()
# listNhap = list(nhap)
# for i in range(-1,-len(nhap) -1,-1):
#     print(listNhap[i], end = "")

#viết ctrinh in xâu đảo ngược không đệ quy:

# def reverse_words(string):
#     words = string.split()  # Chia chuỗi thành danh sách các từ
#     reversed_string = " ".join(reversed(words))  # Đảo ngược danh sách và nối lại với nhau
#     return reversed_string

# input_string = input()
# reversed_string = reverse_words(input_string)
# print(reversed_string)

# def reverse_string(s):
#     # Hàm đảo ngược xâu sử dụng slicing
#     return s[::-1]

# # Nhập xâu 
# string = input("Nhập xâu cần đảo ngược: ")
# reversed_string = reverse_string(string)

# print(f"Xâu đảo ngược là: {reversed_string}")

#Cài đặt thuật toán tháp Hà nội có đệ quy (n=30)
# def tower_of_hanoi(n, source, target, auxiliary):
#     if n == 1:
#         print(f"Di chuyển đĩa 1 từ {source} đến {target}")
#         return
#     # Di chuyển n-1 đĩa từ nguồn sang cột trung gian
#     tower_of_hanoi(n - 1, source, auxiliary, target)
#     # Di chuyển đĩa cuối cùng từ nguồn sang đích
#     print(f"Di chuyển đĩa {n} từ {source} đến {target}")
#     # Di chuyển n-1 đĩa từ cột trung gian sang đích
#     tower_of_hanoi(n - 1, auxiliary, target, source)

# # Nhập số đĩa
# n = 30  # Đặt trước n = 30
# print(f"Số bước cần thiết: {2**n - 1}")
# confirm = input("Bạn có muốn hiển thị từng bước (Y/N)? ").strip().lower()

# if confirm == 'y':
#     tower_of_hanoi(n, 'A', 'C', 'B')
# else:
#     print("Để tránh quá nhiều bước, các bước không được in ra.")
import math 
print(math.ceil(-3,2))

