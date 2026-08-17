# Chương trình tìm kiếm nhị phân (Binary Search)
# Độ phức tạp: O(log n)

# 1. Tìm kiếm nhị phân - Phiên bản lặp (Iterative)
def binary_search_iterative(arr, target):
    """
    Tìm kiếm nhị phân - phiên bản lặp
    Tham số:
        arr: mảng sắp xếp
        target: phần tử cần tìm
    Kết quả:
        Trả về vị trí của phần tử nếu tìm thấy, ngược lại trả về -1
    """
    left = 0
    right = len(arr) - 1
    
    while left <= right:
        mid = (left + right) // 2
        
        if arr[mid] == target:
            return mid
        elif arr[mid] < target:
            left = mid + 1
        else:
            right = mid - 1
    
    return -1


# 2. Tìm kiếm nhị phân - Phiên bản đệ quy (Recursive)
def binary_search_recursive(arr, target, left, right):
    """
    Tìm kiếm nhị phân - phiên bản đệ quy
    Tham số:
        arr: mảng sắp xếp
        target: phần tử cần tìm
        left: vị trí bắt đầu
        right: vị trí kết thúc
    Kết quả:
        Trả về vị trí của phần tử nếu tìm thấy, ngược lại trả về -1
    """
    if left > right:
        return -1
    
    mid = (left + right) // 2
    
    if arr[mid] == target:
        return mid
    elif arr[mid] < target:
        return binary_search_recursive(arr, target, mid + 1, right)
    else:
        return binary_search_recursive(arr, target, left, mid - 1)


# 3. Ví dụ sử dụng
if __name__ == "__main__":
    # Tạo mảng sắp xếp
    numbers = [1, 3, 5, 7, 9, 11, 13, 15, 17, 19, 21]
    
    # Các phần tử cần tìm
    search_values = [7, 15, 25, 1, 21]
    
    print("=" * 50)
    print("CHƯƠNG TRÌNH TÌM KIẾM NHỊ PHÂN")
    print("=" * 50)
    print(f"\nMảng: {numbers}")
    print(f"Số lượng phần tử: {len(numbers)}")
    
    # Tìm kiếm phiên bản lặp
    print("\n" + "-" * 50)
    print("1. TÌM KIẾM NHỊ PHÂN - PHIÊN BẢN LẶP")
    print("-" * 50)
    for value in search_values:
        result = binary_search_iterative(numbers, value)
        if result != -1:
            print(f"Tìm {value}: Tìm thấy tại vị trí {result} (phần tử thứ {result + 1})")
        else:
            print(f"Tìm {value}: Không tìm thấy")
    
    # Tìm kiếm phiên bản đệ quy
    print("\n" + "-" * 50)
    print("2. TÌM KIẾM NHỊ PHÂN - PHIÊN BẢN ĐỆ QUY")
    print("-" * 50)
    for value in search_values:
        result = binary_search_recursive(numbers, value, 0, len(numbers) - 1)
        if result != -1:
            print(f"Tìm {value}: Tìm thấy tại vị trí {result} (phần tử thứ {result + 1})")
        else:
            print(f"Tìm {value}: Không tìm thấy")
    
    # So sánh độ phức tạp
    print("\n" + "=" * 50)
    print("ĐỘ PHỨC TẠP THUẬT TOÁN")
    print("=" * 50)
    print("- Độ phức tạp thời gian: O(log n)")
    print("- Độ phức tạp không gian: O(1) - lặp, O(log n) - đệ quy")
    print("\nVí dụ: Với mảng 1,000,000 phần tử:")
    print(f"  - Tìm kiếm tuyến tính: tối đa 1,000,000 lần so sánh")
    print(f"  - Tìm kiếm nhị phân: tối đa {len(bin(1000000)) - 2} lần so sánh")
