nums = list(map(int, input().split()))
target = int(input())
index_target = []
for i in range(len(nums)):
    for j in range(i + 1, len(nums)):
        if nums[i] + nums[j] == target:
            index_target.append(i)
            index_target.append(j)
            break
print(*index_target)