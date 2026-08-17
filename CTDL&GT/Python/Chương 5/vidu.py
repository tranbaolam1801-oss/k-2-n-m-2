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


# ===== THUẬT TOÁN TÌM KIẾM NHỊ PHÂN (BINARY SEARCH) =====

# 1. TÌM KIẾM NHỊ PHÂN KHÔNG ĐỆ QUY (ITERATIVE)
def binary_search_iterative(arr, target):
    """
    Tìm kiếm nhị phân không đệ quy
    Args:
        arr: danh sách đã được sắp xếp
        target: giá trị cần tìm
    Return:
        vị trí của phần tử (index), hoặc -1 nếu không tìm thấy
    Độ phức tạp: O(log n)
    """
    left = 0
    right = len(arr) - 1
    
    while left <= right:
        mid = (left + right) // 2
        
        if arr[mid] == target:
            return mid  # Tìm thấy
        elif arr[mid] < target:
            left = mid + 1  # Tìm ở phần phải
        else:
            right = mid - 1  # Tìm ở phần trái
    
    return -1  # Không tìm thấy


# 2. TÌM KIẾM NHỊ PHÂN ĐỆ QUY (RECURSIVE)
def binary_search_recursive(arr, target, left=0, right=None):
    """
    Tìm kiếm nhị phân đệ quy
    Args:
        arr: danh sách đã được sắp xếp
        target: giá trị cần tìm
        left: chỉ số trái
        right: chỉ số phải
    Return:
        vị trí của phần tử (index), hoặc -1 nếu không tìm thấy
    Độ phức tạp: O(log n)
    """
    if right is None:
        right = len(arr) - 1
    
    if left > right:
        return -1  # Không tìm thấy
    
    mid = (left + right) // 2
    
    if arr[mid] == target:
        return mid  # Tìm thấy
    elif arr[mid] < target:
        return binary_search_recursive(arr, target, mid + 1, right)
    else:
        return binary_search_recursive(arr, target, left, mid - 1)


# 3. TÌM KIẾM VỊ TRÍ ĐẦU TIÊN
def binary_search_first(arr, target):
    """
    Tìm vị trí đầu tiên của phần tử target
    """
    left = 0
    right = len(arr) - 1
    result = -1
    
    while left <= right:
        mid = (left + right) // 2
        
        if arr[mid] == target:
            result = mid
            right = mid - 1  # Tiếp tục tìm bên trái
        elif arr[mid] < target:
            left = mid + 1
        else:
            right = mid - 1
    
    return result

# 4. TÌM KIẾM VỊ TRÍ CUỐI CÙNG
def binary_search_last(arr, target):
    """
    Tìm vị trí cuối cùng của phần tử target
    """
    left = 0
    right = len(arr) - 1
    result = -1
    
    while left <= right:
        mid = (left + right) // 2
        
        if arr[mid] == target:
            result = mid
            left = mid + 1  # Tiếp tục tìm bên phải
        elif arr[mid] < target:
            left = mid + 1
        else:
            right = mid - 1
    
    return result


# ===== TEST CASES =====
if __name__ == "__main__":
    # Dữ liệu test
    arr = [1, 3, 5, 7, 9, 11, 13, 15, 17, 19]
    target = 13
    
    print("Mảng:", arr)
    print("Tìm kiếm:", target)
    print()
    
    # Test tìm kiếm nhị phân không đệ quy
    print("1. Tìm kiếm nhị phân không đệ quy:")
    result = binary_search_iterative(arr, target)
    print(f"   Kết quả: {result}")
    print(f"   Phần tử tại vị trí {result} là: {arr[result] if result != -1 else 'Không tìm thấy'}")
    print()
    
    # Test tìm kiếm nhị phân đệ quy
    print("2. Tìm kiếm nhị phân đệ quy:")
    result = binary_search_recursive(arr, target)
    print(f"   Kết quả: {result}")
    print(f"   Phần tử tại vị trí {result} là: {arr[result] if result != -1 else 'Không tìm thấy'}")
    print()
    
    # Test với phần tử không tồn tại
    print("3. Test tìm kiếm phần tử không tồn tại (target = 10):")
    result = binary_search_iterative(arr, 10)
    print(f"   Kết quả: {result}")
    print()
    
    # Test với mảng có phần tử trùng lặp
    arr_dup = [1, 3, 5, 5, 5, 7, 9, 11, 13, 15]
    target_dup = 5
    print("4. Test với mảng có phần tử trùng lặp:")
    print(f"   Mảng: {arr_dup}")
    print(f"   Tìm kiếm: {target_dup}")
    print(f"   Vị trí bất kỳ: {binary_search_iterative(arr_dup, target_dup)}")
    print(f"   Vị trí đầu tiên: {binary_search_first(arr_dup, target_dup)}")
    print(f"   Vị trí cuối cùng: {binary_search_last(arr_dup, target_dup)}")