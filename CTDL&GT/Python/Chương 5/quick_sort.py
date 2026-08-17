"""
THUẬT TOÁN QUICK SORT (SẮP XẾP NHANH)
====================================

MÔ TẢ THUẬT TOÁN:
-----------------
Quick Sort là một thuật toán sắp xếp "chia để trị" (Divide and Conquer) hiệu quả.
Ý tưởng chính: 
  1. Chọn một phần tử làm PIVOT (mốc)
  2. Chia mảng thành 3 phần:
     - Phần tử bé hơn pivot
     - Pivot
     - Phần tử lớn hơn pivot
  3. Đệ quy sắp xếp 2 phần bên trái và phải

VÍ DỤ:
-------
Mảng: [3, 7, 2, 9, 1, 5]
Bước 1: Chọn pivot = 5 (phần tử cuối)
        Chia: [3, 2, 1] | [5] | [7, 9]
Bước 2: Sắp xếp [3, 2, 1] → [1, 2, 3]
        Sắp xếp [7, 9] → [7, 9]
Kết quả: [1, 2, 3, 5, 7, 9]

ĐỘ PHỨC TẠP:
-----------
- Trường hợp tốt nhất: O(nlogn) - khi pivot luôn chia đôi mảng
- Trường hợp trung bình: O(nlogn)
- Trường hợp xấu nhất: O(n²) - khi pivot là phần tử nhỏ/lớn nhất
"""
def quick_sort_middle_pivot(arr):
    if len(arr) <= 1:
        return arr
    middle_index = len(arr) // 2
    pivot = arr[middle_index]
    left = []
    middle = []
    right = []
    for x in arr:
        if x < pivot:
            left.append(x)
        elif x == pivot:
            middle.append(x)
        else:
            right.append(x)
    return quick_sort_middle_pivot(left) + middle + quick_sort_middle_pivot(right)