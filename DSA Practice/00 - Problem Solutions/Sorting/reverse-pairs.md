# Reverse Pairs

Difficulty: **Advanced** · Level 3 · 10 min read · Tags: Sorting, Divide and Conquer, Merge Sort · Category: Sorting

> Count pairs (i, j) with i  2*nums[j], using a modified merge sort that counts cross-half pairs during the merge.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/reverse-pairs  
Code editor: https://algorithmxlr8.io/solve-dsa/reverse-pairs

## 1. Problem Statement

Given an integer array nums, return the number of "reverse pairs": pairs of indices (i, j) with i  2 * nums[j].

![](../images/reverse-pairs/1785094188539-929339875.png)

*A modified merge sort counts cross-half reverse pairs during the merge step itself.*

| Field | Details |
|---|---|
| Input | nums[] (can contain negatives) |
| Reverse pair condition | i  2 * nums[j] |
| Output | Total count of such pairs across the whole array |

---

## 2. Pattern Detection

Counting pairs with an order-and-comparison condition (i < j and a value relationship) across the WHOLE array is a classic modified-merge-sort problem: recursively split, and while both halves are still separately sorted (right before merging), count cross-half qualifying pairs in linear time using two pointers.

> 💡 **Connection**
> 
> This is the same divide-and-conquer counting technique as the classic "count inversions" problem, generalized from nums[i] > nums[j] to nums[i] > 2 * nums[j].

---

## 3. Understand the Problem

Picture recursively splitting the array in half, sorting each half, and merging them back together, just like standard merge sort. Right before merging two already-sorted halves, a two-pointer sweep can count, for every element in the left half, how many elements in the right half satisfy the reverse-pair condition, all in a single linear pass, since both halves are sorted.

![](../images/reverse-pairs/1785094190940-73876488.png)

*Both halves already sorted means the qualifying count sweep never needs to backtrack.*

- Recursively split the array in half, sorting each half via merge sort.
- Before merging, use two pointers: for each left-half value (in order), advance a right-half pointer past every value satisfying left > 2*right, and add that count.
- Merge the two halves normally, then return the accumulated count up the recursion, summing counts from every level.

---

## 4. Understand with Examples

nums = [1,3,2,3,1]. The recursion splits into [1,3] and [2,3,1], each sorted and merged bottom-up.

| Merge step | Left, Right (already sorted) | Cross-half pairs counted |
|---|---|---|
| 1 | [1] and [3] | 1 > 2*3=6? no. 0 pairs |
| 2 | [3] and [1] | 3 > 2*1=2? yes. 1 pair |
| 3 | [2] and [1,3] | 2 > 2*1=2? no (not strictly greater). 0 pairs |
| 4 (top level) | [1,3] and [1,2,3] | 3 > 2*1=2, yes, 1 pair; no other qualifying pair |

> **Answer**
> 
> Summing counts across all merge steps (0+1+0+1) gives 2 total reverse pairs, matching the expected output.

---

## 5. How Should We Think?

A direct approach checks every pair (i, j) with i < j directly, which is correct but quadratic.

Merge sort naturally divides the problem into halves and re-sorts them; the key insight is that the counting step can be inserted right before merging, since both halves are independently sorted at that point, letting a two-pointer sweep count all cross-half qualifying pairs in linear time rather than checking every pair individually.

---

## 6. Brute Force Solution

Check every pair (i, j) with i < j directly for the reverse-pair condition.

**python**

```python
def reverse_pairs(nums):
    n = len(nums)
    count = 0
    for i in range(n):
        for j in range(i + 1, n):
            if nums[i] > 2 * nums[j]:
                count += 1
    return count


if __name__ == "__main__":
    print(reverse_pairs([1, 3, 2, 3, 1]))
    print(reverse_pairs([2, 4, 3, 5, 1]))
```

**java**

```java
import java.util.*;

public class Main {
    static int reversePairs(int[] nums) {
        int n = nums.length;
        int count = 0;
        for (int i = 0; i < n; i++) {
            for (int j = i + 1; j < n; j++) {
                if ((long) nums[i] > 2L * nums[j]) count++;
            }
        }
        return count;
    }

    public static void main(String[] args) {
        System.out.println(reversePairs(new int[]{1, 3, 2, 3, 1}));
        System.out.println(reversePairs(new int[]{2, 4, 3, 5, 1}));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int reversePairs(vector<int>& nums) {
    int n = nums.size();
    int count = 0;
    for (int i = 0; i < n; i++) {
        for (int j = i + 1; j < n; j++) {
            if ((long long)nums[i] > 2LL * nums[j]) count++;
        }
    }
    return count;
}

int main() {
    vector<int> nums1 = {1, 3, 2, 3, 1};
    cout << reversePairs(nums1) << endl;
    vector<int> nums2 = {2, 4, 3, 5, 1};
    cout << reversePairs(nums2) << endl;
    return 0;
}
```

---

## 7. Analyze the Brute Force

| Metric | Value | Why |
|---|---|---|
| Time | O(n^2) | Every pair is checked directly |
| Space | O(1) | No extra storage beyond the counter |

> **Bottleneck**
> 
> For large n, checking every pair individually is far more work than necessary once merge sort's divide-and-conquer structure can count cross-half pairs in bulk.

---

## 8. Optimize the Solution

Perform merge sort, but right before merging two sorted halves, count cross-half reverse pairs with a two-pointer sweep: for each left-half element (already in sorted order), advance the right-half pointer past every element satisfying the reverse-pair condition, adding that count. Since the right pointer only ever moves forward across the whole sweep, this counting step is linear.

- Recursively sort both halves via merge sort.
- Before merging, two-pointer sweep counts cross-half reverse pairs in O(left.length + right.length).
- Merge normally, then return the count, accumulated across every recursive call.

---

## 9. Optimized Solution

**python**

```python
def reverse_pairs(nums):
    count = 0

    def merge_sort(arr):
        nonlocal count
        if len(arr) <= 1:
            return arr

        mid = len(arr) // 2
        left = merge_sort(arr[:mid])
        right = merge_sort(arr[mid:])

        j = 0
        for i in range(len(left)):
            while j < len(right) and left[i] > 2 * right[j]:
                j += 1
            count += j

        merged = []
        li = ri = 0
        while li < len(left) and ri < len(right):
            if left[li] <= right[ri]:
                merged.append(left[li])
                li += 1
            else:
                merged.append(right[ri])
                ri += 1
        merged.extend(left[li:])
        merged.extend(right[ri:])
        return merged

    merge_sort(nums)
    return count


if __name__ == "__main__":
    print(reverse_pairs([1, 3, 2, 3, 1]))
    print(reverse_pairs([2, 4, 3, 5, 1]))
```

**java**

```java
import java.util.*;

public class Main {
    static int count;

    static int[] mergeSort(int[] arr) {
        if (arr.length <= 1) return arr;

        int mid = arr.length / 2;
        int[] left = mergeSort(Arrays.copyOfRange(arr, 0, mid));
        int[] right = mergeSort(Arrays.copyOfRange(arr, mid, arr.length));

        int j = 0;
        for (int i = 0; i < left.length; i++) {
            while (j < right.length && (long) left[i] > 2L * right[j]) j++;
            count += j;
        }

        int[] merged = new int[arr.length];
        int li = 0, ri = 0, idx = 0;
        while (li < left.length && ri < right.length) {
            merged[idx++] = left[li] <= right[ri] ? left[li++] : right[ri++];
        }
        while (li < left.length) merged[idx++] = left[li++];
        while (ri < right.length) merged[idx++] = right[ri++];
        return merged;
    }

    static int reversePairs(int[] nums) {
        count = 0;
        mergeSort(nums);
        return count;
    }

    public static void main(String[] args) {
        System.out.println(reversePairs(new int[]{1, 3, 2, 3, 1}));
        System.out.println(reversePairs(new int[]{2, 4, 3, 5, 1}));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int countPairs;

vector<int> mergeSort(vector<int>& arr) {
    if (arr.size() <= 1) return arr;

    int mid = arr.size() / 2;
    vector<int> leftHalf(arr.begin(), arr.begin() + mid);
    vector<int> rightHalf(arr.begin() + mid, arr.end());
    vector<int> left = mergeSort(leftHalf);
    vector<int> right = mergeSort(rightHalf);

    int j = 0;
    for (int i = 0; i < (int)left.size(); i++) {
        while (j < (int)right.size() && (long long)left[i] > 2LL * right[j]) j++;
        countPairs += j;
    }

    vector<int> merged;
    int li = 0, ri = 0;
    while (li < (int)left.size() && ri < (int)right.size()) {
        if (left[li] <= right[ri]) merged.push_back(left[li++]);
        else merged.push_back(right[ri++]);
    }
    while (li < (int)left.size()) merged.push_back(left[li++]);
    while (ri < (int)right.size()) merged.push_back(right[ri++]);
    return merged;
}

int reversePairs(vector<int>& nums) {
    countPairs = 0;
    mergeSort(nums);
    return countPairs;
}

int main() {
    vector<int> nums1 = {1, 3, 2, 3, 1};
    cout << reversePairs(nums1) << endl;
    vector<int> nums2 = {2, 4, 3, 5, 1};
    cout << reversePairs(nums2) << endl;
    return 0;
}
```

---

## 10. Complexity Comparison

| Approach | Time | Space |
|---|---|---|
| Brute Force, all-pairs check | O(n^2) | O(1) |
| Optimized, modified merge sort | O(n log n) | O(n) |

---

## 11. Key Takeaways

- Counting cross-index pairs with an ordering condition across a whole array is a classic modified-merge-sort technique.
- The counting step must happen BEFORE merging, while both halves are still separately (not jointly) sorted, since that is what makes the two-pointer sweep linear.
- This generalizes the classic "count inversions" pattern to any comparison condition between elements, not just simple greater-than.

---

## 12. Final Summary

Reverse Pairs is solved with a modified merge sort: right before merging two already-sorted halves, a two-pointer sweep counts cross-half reverse pairs in linear time, since both halves are sorted at that point. Summing this count across every level of the recursion gives the total in O(n log n) time.

---

# Practice in the code editor

## Problem

Given an integer array nums, return the number of reverse pairs in the array.

A reverse pair is a pair (i, j) where:
- 0  2 * nums[j].

Each pair of indices is counted once, and the condition is a strict inequality: nums[i] equal to 2 * nums[j] does not count. Values can be negative, and 2 * nums[j] can be outside the 32-bit range, so do the comparison with 64-bit integers.

A brute force check of all pairs is O(n^2), which is too slow for n up to 5 * 10^4. A modified merge sort counts, for each element of the left half, how many elements of the right half satisfy the condition before merging, giving O(n log n). A Fenwick tree over compressed values also works.

Input format: the first line contains an integer n, the length of nums. The second line contains the n integers of nums, separated by spaces.

Output format: print a single integer, the number of reverse pairs.

## Examples

**Example 1**

```
Input:  nums = [1,3,2,3,1]
Output: 2
```

The reverse pairs are (1, 4): nums[1] = 3 > 2 * nums[4] = 2, and (3, 4): nums[3] = 3 > 2 * nums[4] = 2.
**Example 2**

```
Input:  nums = [2,4,3,5,1]
Output: 3
```

The reverse pairs are (1, 4): 4 > 2 * 1, (2, 4): 3 > 2 * 1, and (3, 4): 5 > 2 * 1. No other pair qualifies, for example (0, 4) gives 2 > 2, which is false.

## Constraints

- `1 <= nums.length <= 5 * 10^4`
- `-2^31 <= nums[i] <= 2^31 - 1`

## Hints

<details><summary>Hint 1</summary>

Checking every pair directly is O(n^2); use a modified merge sort instead.

</details>

<details><summary>Hint 2</summary>

Right before merging two already-sorted halves, use two pointers to count cross-half pairs satisfying left > 2*right, in linear time.

</details>

<details><summary>Hint 3</summary>

Sum this count across every level of the merge sort recursion for the final answer.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;
    vector<int> nums(n);
    for (int i = 0; i < n; i++) cin >> nums[i];

    // Write your solution here.
    // Modified merge sort: recursively sort both halves, then before
    // merging, use two pointers to count cross-half pairs where a
    // left value exceeds 2 times a right value. Merge normally, sum
    // counts across all levels. Print the total count.

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int n = sc.nextInt();
        int[] nums = new int[n];
        for (int i = 0; i < n; i++) nums[i] = sc.nextInt();

        // Write your solution here.
        // Modified merge sort: recursively sort both halves, then before
        // merging, use two pointers to count cross-half pairs where a
        // left value exceeds 2 times a right value. Merge normally, sum
        // counts across all levels. Print the total count.
    }
}

```

**python**

```python
def main():
    n = int(input())
    nums = list(map(int, input().split()))

    # Write your solution here.
    # Modified merge sort: recursively sort both halves, then before
    # merging, use two pointers to count cross-half pairs where a
    # left value exceeds 2 times a right value. Merge normally, sum
    # counts across all levels. Print the total count.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(data[0]);
const nums = data[1].split(' ').map(Number);

// Write your solution here.
// Modified merge sort: recursively sort both halves, then before
// merging, use two pointers to count cross-half pairs where a
// left value exceeds 2 times a right value. Merge normally, sum
// counts across all levels. Print the total count.

```

## Sample test cases

**Test 1**

Input:

```
5
1 3 2 3 1
```

Expected output:

```
2
```
**Test 2**

Input:

```
5
2 4 3 5 1
```

Expected output:

```
3
```

