# ============================================================================
# MERGE SORT - Thuật toán sắp xếp trộn (Sắp xếp trộn)
# ============================================================================
# Merge Sort là một thuật toán sắp xếp dựa trên chiến lược "Chia để trị" 
# (Divide and Conquer)
# ============================================================================

def merge_sort(arr):
    """
    Thuật toán sắp xếp trộn - Merge Sort
    
    Ý tưởng chính:
    1. CHIA (Divide): Chia mảng thành 2 nửa cho đến khi mỗi phần tử là một mảng 
    2. TRỊ (Conquer): Gộp các mảng con lại với nhau theo thứ tự sắp xếp
    
    Đặc điểm:
    - Độ phức tạp: O(n log n) - ổn định, không phụ thuộc vào dữ liệu
    - Không gian: O(n) - cần thêm bộ nhớ
    - Ổn định: Giữ nguyên thứ tự các phần tử bằng nhau
    
    Parameters:
        arr (list): Mảng cần sắp xếp
    
    Returns:
        list: Mảng đã sắp xếp
    """
    
    # Bước cơ sở (Base case): Nếu mảng có 1 phần tử hoặc rỗng, đã sắp xếp rồi
    if len(arr) <= 1:
        return arr
    
    # Bước 1: CHIA - Tìm điểm giữa của mảng
    mid = len(arr) // 2
    
    # Bước 2: CHIA - Chia mảng thành 2 nửa
    left_half = arr[:mid]        # Nửa trái
    right_half = arr[mid:]       # Nửa phải
    
    # Bước 3: CHIA - Đệ quy sắp xếp cả 2 nửa
    left_sorted = merge_sort(left_half)    # Sắp xếp nửa trái
    right_sorted = merge_sort(right_half)  # Sắp xếp nửa phải
    
    # Bước 4: TRỘN - Gộp 2 mảng con đã sắp xếp thành 1 mảng sắp xếp
    return merge(left_sorted, right_sorted)


def merge(left, right):
    """
    Hàm trộn 2 mảng đã sắp xếp thành 1 mảng sắp xếp
    
    Cách hoạt động:
    - So sánh phần tử đầu của 2 mảng
    - Lấy phần tử nhỏ hơn thêm vào mảng kết quả
    - Tiếp tục cho đến khi một mảng hết
    - Thêm phần tử còn lại vào
    
    Parameters:
        left (list): Mảng con trái đã sắp xếp
        right (list): Mảng con phải đã sắp xếp
    
    Returns:
        list: Mảng hợp nhất đã sắp xếp
    """
    
    result = []      # Mảng kết quả chứa các phần tử từ left và right
    i = 0            # Con trỏ của mảng left
    j = 0            # Con trỏ của mảng right
    
    # Bước 1: So sánh và trộn
    # Lặp cho đến khi một trong 2 mảng hết
    while i < len(left) and j < len(right):
        # Nếu phần tử left nhỏ hơn hoặc bằng phần tử right
        if left[i] <= right[j]:
            result.append(left[i])  # Thêm phần tử từ left
            i += 1                   # Tăng con trỏ left
        else:
            result.append(right[j])  # Thêm phần tử từ right
            j += 1                   # Tăng con trỏ right
    
    # Bước 2: Thêm các phần tử còn lại từ left (nếu có)
    while i < len(left):
        result.append(left[i])
        i += 1
    
    # Bước 3: Thêm các phần tử còn lại từ right (nếu có)
    while j < len(right):
        result.append(right[j])
        j += 1
    
    return result


# ============================================================================
# VÍ DỤ VÀ TEST
# ============================================================================

def print_merge_sort_steps(arr):
    """
    Hàm in ra từng bước của quá trình sắp xếp merge sort
    """
    print("\n" + "="*60)
    print(f"Mảng ban đầu: {arr}")
    print("="*60)
    
    def merge_sort_with_steps(arr, depth=0):
        indent = "  " * depth
        
        if len(arr) <= 1:
            print(f"{indent}↓ Base case: {arr}")
            return arr
        
        mid = len(arr) // 2
        left_half = arr[:mid]
        right_half = arr[mid:]
        
        print(f"{indent}✓ CHIA: {arr} → {left_half} + {right_half}")
        
        left_sorted = merge_sort_with_steps(left_half, depth + 1)
        right_sorted = merge_sort_with_steps(right_half, depth + 1)
        
        result = merge(left_sorted, right_sorted)
        print(f"{indent}✓ TRỘN: {left_sorted} + {right_sorted} → {result}")
        
        return result
    
    sorted_arr = merge_sort_with_steps(arr)
    
    print("="*60)
    print(f"Mảng sau khi sắp xếp: {sorted_arr}")
    print("="*60 + "\n")
    
    return sorted_arr


# ============================================================================
# CÁC BÀI TEST
# ============================================================================

print("╔════════════════════════════════════════════════════════════╗")
print("║         THUẬT TOÁN MERGE SORT - GIẢI THÍCH CHI TIẾT       ║")
print("╚════════════════════════════════════════════════════════════╝")

# Test 1: Mảng nhỏ - Xem chi tiết các bước
print("\n[TEST 1] Mảng nhỏ - Xem chi tiết quá trình chia và trộn:")
arr1 = [38, 27, 43, 3]
print_merge_sort_steps(arr1)

# Test 2: Mảng đã sắp xếp
print("[TEST 2] Mảng đã sắp xếp:")
arr2 = [1, 2, 3, 4, 5]
result2 = merge_sort(arr2)
print(f"Mảng ban đầu:     {arr2}")
print(f"Mảng sau sắp xếp: {result2}")

# Test 3: Mảng ngược
print("\n[TEST 3] Mảng sắp xếp ngược:")
arr3 = [5, 4, 3, 2, 1]
result3 = merge_sort(arr3)
print(f"Mảng ban đầu:     {arr3}")
print(f"Mảng sau sắp xếp: {result3}")

# Test 4: Mảng có phần tử trùng
print("\n[TEST 4] Mảng có phần tử trùng:")
arr4 = [3, 1, 4, 1, 5, 9, 2, 6]
result4 = merge_sort(arr4)
print(f"Mảng ban đầu:     {arr4}")
print(f"Mảng sau sắp xếp: {result4}")

# Test 5: Mảng số âm
print("\n[TEST 5] Mảng chứa số âm:")
arr5 = [-5, 3, -1, 8, 0, -10, 2]
result5 = merge_sort(arr5)
print(f"Mảng ban đầu:     {arr5}")
print(f"Mảng sau sắp xếp: {result5}")

# Test 6: Mảng lớn để kiểm tra hiệu suất
print("\n[TEST 6] Mảng có 20 phần tử:")
import random
arr6 = [random.randint(1, 100) for _ in range(20)]
result6 = merge_sort(arr6)
print(f"Mảng ban đầu:     {arr6}")
print(f"Mảng sau sắp xếp: {result6}")
print(f"Kết quả đúng?     {result6 == sorted(arr6)}")

# Test 7: Mảng rỗng và mảng 1 phần tử
print("\n[TEST 7] Trường hợp đặc biệt:")
arr7_empty = []
arr7_one = [42]
print(f"Mảng rỗng:        {merge_sort(arr7_empty)}")
print(f"Mảng 1 phần tử:    {merge_sort(arr7_one)}")


# ============================================================================
# GIẢI THÍCH CHI TIẾT - MERGE SORT
# ============================================================================

print("\n╔════════════════════════════════════════════════════════════╗")
print("║                 GIẢI THÍCH CHI TIẾT THUẬT TOÁN            ║")
print("╚════════════════════════════════════════════════════════════╝")

explanation = """
┌─────────────────────────────────────────────────────────────────┐
│ 1. MERGE SORT LÀ GÌ?                                            │
└─────────────────────────────────────────────────────────────────┘

Merge Sort là thuật toán sắp xếp sử dụng chiến lược "Chia để trị":
- Chia mảng thành 2 nửa cho đến khi mỗi phần tử là một mảng
- Sau đó trộn các mảng con lại với nhau theo thứ tự sắp xếp

┌─────────────────────────────────────────────────────────────────┐
│ 2. CÁC BƯỚC CỦA THUẬT TOÁN                                      │
└─────────────────────────────────────────────────────────────────┘

Ví dụ: Sắp xếp mảng [38, 27, 43, 3]

BƯỚC 1: CHIA (Divide)
├─ [38, 27, 43, 3]
├─ ↓ Chia làm 2
├─ [38, 27] và [43, 3]
├─ ↓ Chia tiếp
├─ [38], [27], [43], [3]  (Từng phần tử là một mảng)

BƯỚC 2: TRỘN (Merge)
├─ [38] + [27] → [27, 38]
├─ [43] + [3] → [3, 43]
├─ [27, 38] + [3, 43] → [3, 27, 38, 43]
└─ Kết quả cuối cùng: [3, 27, 38, 43]

┌─────────────────────────────────────────────────────────────────┐
│ 3. CHI TIẾT BƯỚC TRỘN (MERGE)                                   │
└─────────────────────────────────────────────────────────────────┘

Trộn [27, 38] và [3, 43]:

Bước | Left  | Right | Kết quả | Giải thích
-----|-------|-------|---------|------------------------------------------
  0  | 27,38 | 3,43  | []      | Bắt đầu với mảng rỗng
  1  | 27,38 | 3,43  | [3]     | 3 < 27, lấy 3 từ right
  2  | 27,38 | 43    | [3,27]  | 27 < 43, lấy 27 từ left
  3  | 38    | 43    | [3,27,38]| 38 < 43, lấy 38 từ left
  4  | [hết] | 43    | [3,27,38,43]| Right còn 43, thêm vào

Result: [3, 27, 38, 43] ✓

┌─────────────────────────────────────────────────────────────────┐
│ 4. ĐỘ PHỨC TẠP THUẬT TOÁN                                        │
└─────────────────────────────────────────────────────────────────┘

Thời gian:
- Trường hợp tốt nhất:     O(n log n)
- Trường hợp trung bình:   O(n log n)
- Trường hợp xấu nhất:     O(n log n)
  → Ổn định, không phụ thuộc vào dữ liệu!

Không gian:
- O(n) - cần bộ nhớ phụ để lưu mảng tạm thời

┌─────────────────────────────────────────────────────────────────┐
│ 5. TÍNH CHẤT CỦA MERGE SORT                                     │
└─────────────────────────────────────────────────────────────────┘

✓ Ưu điểm:
  • Độ phức tạp O(n log n) ổn định
  • Ổn định: giữ nguyên thứ tự các phần tử bằng nhau
  • Hoạt động tốt với dữ liệu lớn
  • Thích hợp cho dữ liệu được lưu trong file/liên kết danh sách

✗ Nhược điểm:
  • Sử dụng O(n) bộ nhớ phụ
  • Chậm hơn Quick Sort vì overhead của trộn

┌─────────────────────────────────────────────────────────────────┐
│ 6. SO SÁNH VỚI CÁC THUẬT TOÁN KHÁC                               │
└─────────────────────────────────────────────────────────────────┘

Thuật toán   | Tốt nhất | Trung bình | Xấu nhất | Không gian | Ổn định
-------------|---------|-----------|---------|-----------|--------
Bubble Sort  | O(n)    | O(n²)     | O(n²)   | O(1)      | Có
Selection    | O(n²)   | O(n²)     | O(n²)   | O(1)      | Không
Insertion    | O(n)    | O(n²)     | O(n²)   | O(1)      | Có
Merge Sort   | O(nlogn)| O(nlogn)  | O(nlogn)| O(n)      | Có ✓
Quick Sort   | O(nlogn)| O(nlogn)  | O(n²)   | O(log n)  | Không

┌─────────────────────────────────────────────────────────────────┐
│ 7. TRƯỜNG HỢP SỬ DỤNG MERGE SORT                                 │
└─────────────────────────────────────────────────────────────────┘

✓ Sử dụng Merge Sort khi:
  • Cần đảm bảo độ phức tạp O(n log n)
  • Dữ liệu lớn và có đủ bộ nhớ
  • Cần sắp xếp ổn định
  • Sắp xếp liên kết danh sách (linked list)
  • Sắp xếp dữ liệu từ file/stream

✗ Không sử dụng Merge Sort khi:
  • Bộ nhớ bị giới hạn
  • Dữ liệu nhỏ (dùng Insertion Sort)
  • Cần in-place sort (không sử dụng thêm bộ nhớ)
"""

print(explanation)
