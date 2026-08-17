class Node:
    def __init__(self, data):
        self.data = data
        self.next = None        
#Class    
class Linked_list:
    def __init__(self):
        self.head = None
        self.tail = None
    #in linkedlist:
    def display_LinkedList(self):
        stt = 0
        p = self.head
        result = 'List['
        while p != None:
            stt += 1
            if stt ==1: #node dau tien:
                result += ' ' + str(p.data)
            else:
                result += '->' + str(p.data)
            p = p.next
        result += ']'
        print(result)
        
                

        
    #them 
    def input(self, data):
        node = Node(data)
        #them node dau tien
        if self.head == None:
            self.head = node
            self.tail = node
        else: #them node cuoi ds:
            self.tail.next = node
            self.tail = node #cap nhat node cuoi
            
   
    #chen
    def insert(self, index, data):
        node = Node(data)
        truoc = None
        p = self.head
        i = 0
        while i < index and p != None:
            i += 1
            truoc = p
            p = p.next
        if truoc == None: # chen vao dau ds:
            node.next = self.head
            self.head = node #cap nhat con tro dau
            if self.tail == None: 
                self.tail = node
        else: #truoc no laf nudo cu the nao do:
            if p == None:
                self.tail.next = node
                self.tail = node
            else: #them vao giua ds:
                truoc.next = node
                node.next = p

        

        
    #tim
    def find(self, data): 
        pass  
    #xoa
    def delete(self, data):
        pass
    #cap nhat
    def update(self, index, data):
        pass
    #xoa het
    def delete_all(self):
        pass
    