def nhap():
    n=int(input("n="))
    return n

def inkq(n):
    for i in range(2,n+1,2):
        print(i,end=' ')
    print()
    
while True:
    n=nhap()
    inkq(n)
    m=input("Tiep tuc khong?")
    if m=='k' or m=='K':
        break
    
        