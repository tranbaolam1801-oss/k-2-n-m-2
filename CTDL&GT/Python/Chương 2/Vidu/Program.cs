int x, y;
int *px;
float z;
x = 10; y = 5;
px = &x;
y = *px;
Console.WriteLine(y, x, *px, px);