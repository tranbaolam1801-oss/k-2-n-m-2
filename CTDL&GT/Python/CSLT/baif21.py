s = input()
L = s.split(',')
D = {}
for x in L:
    key, value = x.split('=')
    D[key] = int(value)
max_val = max(D.values())
min_val = min(D.values())
max_keys = []
min_keys = []
for k in D:
    if D[k] == max_val:
        max_keys.append(k)
    if D[k] == min_val:
        min_keys.append(k)
max_key = sorted(max_keys)[0]
min_key = sorted(min_keys)[0]
print(f"Max: {max_key}")
print(f"Min: {min_key}")