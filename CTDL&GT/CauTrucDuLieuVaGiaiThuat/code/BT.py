from Linked_list import * 

def main():
    ll = Linked_list()
    ll.display_LinkedList()
    # a - them
    print('a: them ----------------')
    number = 12
    print(f'them: {number}')
    ll.input(number)
    ll.display_LinkedList()
    
    number = 10
    print(f'them: {number}')
    ll.input(number)
    ll.display_LinkedList()
    
    # b - chen
    print('b: chen-----------')
    number = 8
    vitri = 0
    print(f'them: {number} vao  vi tri {vitri}')
    ll.insert(vitri, number)
    ll.display_LinkedList()
    
    number = 15
    vitri = 1
    print(f'them: {number} vao  vi tri {vitri}')
    ll.insert(vitri, number)
    ll.display_LinkedList()
    
    number = 0
    vitri = 3
    print(f'them: {number} vao  vi tri {vitri}')
    ll.insert(vitri, number)
    ll.display_LinkedList()
    
    # c - tim
    
    # d - xoa
    
    # e - cap nhat
    
    # f - xoa het
    
if __name__ == "__main__":
    main()
