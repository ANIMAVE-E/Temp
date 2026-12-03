# Count of Smaller Numbers After Self

Difficulty: **Advanced** · Level 3 · 10 min read · Tags: Sorting, Divide and Conquer, Merge Sort · Category: Sorting

> Count, for each index, how many smaller values appear to its right, using an index-tracking modified merge sort.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/count-of-smaller-numbers-after-self  
Code editor: https://algorithmxlr8.io/solve-dsa/count-of-smaller-numbers-after-self

## 1. Problem Statement

Given an integer array nums, return an array counts where counts[i] is the number of elements to the RIGHT of index i that are smaller than nums[i].

![](../images/count-of-smaller-numbers-after-self/1785095504017-16240016.png)

*A modified merge sort, tracking original indices, counts smaller-to-the-right values during the merge step.*

| Field | Details |
|---|---|
| Input | nums[] (can contain negatives and duplicates) |
| Output | counts[] (same length), counts[i] = number of j > i with nums[j] < nums[i] |

---

## 2. Pattern Detection

This is the index-tracking sibling of Reverse Pairs: instead of counting cross-half pairs satisfying a value condition, it counts, for EACH left element, how many right-half elements are smaller, attributing that count back to the ORIGINAL index. Merge sort naturally computes this during the merge step, since both halves are sorted by value at that point.

> 💡 **Connection**
> 
> Whenever "count smaller/larger elements after this position" is asked across a WHOLE array, modified merge sort tracking indices (not just values) is the standard technique, closely related to counting inversions.

---

## 3. Understand the Problem

Picture two lines of runners merging into one finish line, sorted by speed. As a runner from the LEFT line steps into the merged line, count how many faster (smaller value) right-line runners have ALREADY stepped in ahead of them; that count is exactly how many right-half elements are smaller than this left element.

![](../images/count-of-smaller-numbers-after-self/1785095506164-200933269.png)

*Counting right-line runners already merged in gives the smaller-to-the-right count directly.*

- Sort by INDEX-carrying values, not raw values, so each count can be attributed back to the correct original position.
- During merge, whenever a left element is placed into the merged result, add the number of right elements already placed (since they are smaller and originally to its right).
- Recursing bottom-up means the count for each index accumulates correctly across every level of the merge sort.

---

## 4. Understand with Examples

nums = [5,2,6,1]. Track indices through the merge sort.

| Merge step | Left indices (values) | Right indices (values) | Counts after this step |
|---|---|---|---|
| 1 | idx 0 (5) | idx 1 (2) | 2  [1,0,0,0] |
| 2 | idx 2 (6) | idx 3 (1) | 1  [1,0,1,0] |
| 3 (top) | idx 1, idx 0 (2, 5) | idx 3, idx 2 (1, 6) | 1  final [2,1,1,0] |

> **Answer**
> 
> Accumulating counts across all merge steps gives [2,1,1,0], matching the expected output: 5 has 2 smaller values to its right (2 and 1), 2 has 1 (just 1), 6 has 1 (just 1), and 1 has 0.

---

## 5. How Should We Think?

A direct approach checks every pair (i, j) with j > i directly, counting smaller values. This is correct but quadratic.

Modified merge sort, tracking indices through the recursion, lets the counting happen naturally during the merge step: both halves are sorted by value at that point, so a single linear merge pass can correctly attribute "how many right elements are smaller" to each left element as it is placed.

---

## 6. Brute Force Solution

Check every pair (i, j) with j > i directly for the smaller-value condition.

**python**

```python
def count_smaller(nums):
    n = len(nums)
    counts = [0] * n
    for i in range(n):
        for j in range(i + 1, n):
            if nums[j] < nums[i]:
                counts[i] += 1
    return counts


if __name__ == "__main__":
    print(count_smaller([5, 2, 6, 1]))
    print(count_smaller([-1]))
```

**java**

```java
import java.util.*;

public class Main {
    static int[] countSmaller(int[] nums) {
        int n = nums.length;
        int[] counts = new int[n];
        for (int i = 0; i < n; i++) {
            for (int j = i + 1; j < n; j++) {
                if (nums[j] < nums[i]) counts[i]++;
            }
        }
        return counts;
    }

    public static void main(String[] args) {
        System.out.println(Arrays.toString(countSmaller(new int[]{5, 2, 6, 1})));
        System.out.println(Arrays.toString(countSmaller(new int[]{-1})));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<int> countSmaller(vector<int>& nums) {
    int n = nums.size();
    vector<int> counts(n, 0);
    for (int i = 0; i < n; i++) {
        for (int j = i + 1; j < n; j++) {
            if (nums[j] < nums[i]) counts[i]++;
        }
    }
    return counts;
}

int main() {
    vector<int> nums1 = {5, 2, 6, 1};
    for (int x : countSmaller(nums1)) cout << x << " ";
    cout << endl;
    vector<int> nums2 = {-1};
    for (int x : countSmaller(nums2)) cout << x << " ";
    cout << endl;
    return 0;
}
```

---

## 7. Analyze the Brute Force

| Metric | Value | Why |
|---|---|---|
| Time | O(n^2) | Every pair (i, j) is checked directly |
| Space | O(n) | The counts array |

> **Bottleneck**
> 
> For large n, checking every pair individually is far more work than merge sort's bulk counting during merges.

---

## 8. Optimize the Solution

Perform merge sort over an array of ORIGINAL INDICES, comparing nums[index] for ordering. During each merge, maintain a running count of right-half elements already placed; whenever a left-half element is placed (either because it is smaller, or the right half is exhausted), add that running count to counts[originalIndex].

- Recursively merge sort indices, comparing by nums[index].
- During merge, track rightCount: how many right elements have been placed so far.
- Whenever a left element is placed into the merged result, add rightCount to counts at that left element's original index.

---

## 9. Optimized Solution

**python**

```python
def count_smaller(nums):
    n = len(nums)
    counts = [0] * n

    def merge_sort(idx_arr):
        if len(idx_arr) <= 1:
            return idx_arr

        mid = len(idx_arr) // 2
        left = merge_sort(idx_arr[:mid])
        right = merge_sort(idx_arr[mid:])

        right_count = 0
        merged = []
        li = ri = 0
        while li < len(left) and ri < len(right):
            if nums[right[ri]] < nums[left[li]]:
                right_count += 1
                merged.append(right[ri])
                ri += 1
            else:
                counts[left[li]] += right_count
                merged.append(left[li])
                li += 1
        while li < len(left):
            counts[left[li]] += right_count
            merged.append(left[li])
            li += 1
        while ri < len(right):
            merged.append(right[ri])
            ri += 1
        return merged

    merge_sort(list(range(n)))
    return counts


if __name__ == "__main__":
    print(count_smaller([5, 2, 6, 1]))
    print(count_smaller([-1]))
```

**java**

```java
import java.util.*;

public class Main {
    static int[] counts;
    static int[] nums;

    static int[] mergeSort(int[] idxArr) {
        if (idxArr.length <= 1) return idxArr;

        int mid = idxArr.length / 2;
        int[] left = mergeSort(Arrays.copyOfRange(idxArr, 0, mid));
        int[] right = mergeSort(Arrays.copyOfRange(idxArr, mid, idxArr.length));

        int rightCount = 0;
        int[] merged = new int[idxArr.length];
        int li = 0, ri = 0, idx = 0;
        while (li < left.length && ri < right.length) {
            if (nums[right[ri]] < nums[left[li]]) {
                rightCount++;
                merged[idx++] = right[ri++];
            } else {
                counts[left[li]] += rightCount;
                merged[idx++] = left[li++];
            }
        }
        while (li < left.length) {
            counts[left[li]] += rightCount;
            merged[idx++] = left[li++];
        }
        while (ri < right.length) merged[idx++] = right[ri++];
        return merged;
    }

    static int[] countSmaller(int[] input) {
        nums = input;
        int n = nums.length;
        counts = new int[n];
        int[] indices = new int[n];
        for (int i = 0; i < n; i++) indices[i] = i;
        mergeSort(indices);
        return counts;
    }

    public static void main(String[] args) {
        System.out.println(Arrays.toString(countSmaller(new int[]{5, 2, 6, 1})));
        System.out.println(Arrays.toString(countSmaller(new int[]{-1})));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<int> counts;
vector<int> nums;

vector<int> mergeSort(vector<int>& idxArr) {
    if (idxArr.size() <= 1) return idxArr;

    int mid = idxArr.size() / 2;
    vector<int> leftHalf(idxArr.begin(), idxArr.begin() + mid);
    vector<int> rightHalf(idxArr.begin() + mid, idxArr.end());
    vector<int> left = mergeSort(leftHalf);
    vector<int> right = mergeSort(rightHalf);

    int rightCount = 0;
    vector<int> merged;
    int li = 0, ri = 0;
    while (li < (int)left.size() && ri < (int)right.size()) {
        if (nums[right[ri]] < nums[left[li]]) {
            rightCount++;
            merged.push_back(right[ri++]);
        } else {
            counts[left[li]] += rightCount;
            merged.push_back(left[li++]);
        }
    }
    while (li < (int)left.size()) {
        counts[left[li]] += rightCount;
        merged.push_back(left[li++]);
    }
    while (ri < (int)right.size()) merged.push_back(right[ri++]);
    return merged;
}

vector<int> countSmaller(vector<int>& input) {
    nums = input;
    int n = nums.size();
    counts.assign(n, 0);
    vector<int> indices(n);
    for (int i = 0; i < n; i++) indices[i] = i;
    mergeSort(indices);
    return counts;
}

int main() {
    vector<int> nums1 = {5, 2, 6, 1};
    for (int x : countSmaller(nums1)) cout << x << " ";
    cout << endl;
    vector<int> nums2 = {-1};
    for (int x : countSmaller(nums2)) cout << x << " ";
    cout << endl;
    return 0;
}
```

---

## 10. Complexity Comparison

| Approach | Time | Space |
|---|---|---|
| Brute Force, all-pairs check | O(n^2) | O(n) |
| Optimized, index-tracking merge sort | O(n log n) | O(n) |

---

## 11. Key Takeaways

- When a per-index result (not just a global count) is needed, merge sort must track ORIGINAL INDICES through the recursion, not just values.
- The counting happens naturally during the merge step, since both halves are already sorted by value at that point.
- This exact technique is the direct sibling of Reverse Pairs and the classic count-inversions problem, differing only in what condition is counted and how the count is attributed.

---

## 12. Final Summary

Count of Smaller Numbers After Self is solved with a modified merge sort that tracks original indices through the recursion. During each merge, a running count of already-placed right-half elements is added to each left-half element's original index whenever it is placed, giving the correct per-index count in O(n log n) time.

---

# Practice in the code editor

## Problem

Given an integer array nums, return an integer array counts where counts[i] is the number of smaller elements to the right of nums[i].

In other words, for every index i you must count the indices j such that j > i and nums[j] < nums[i]. Only elements that come strictly after position i are considered, and only values that are strictly smaller than nums[i] are counted. An element equal to nums[i] is not counted, so duplicates never add to each other's counts.

The array may contain negative numbers and repeated values. The order of nums is never changed: counts has exactly the same length as nums and counts[i] belongs to the element at index i of the original array. The last element always has a count of 0 because nothing is to its right.

Input format: the first line contains an integer n, the length of nums. The second line contains the n elements of nums in order, separated by spaces.

Output format: print the n values counts[0], counts[1], ..., counts[n - 1] on a single line, separated by single spaces.

## Examples

**Example 1**

```
Input:  nums = [5,2,6,1]
Output: [2,1,1,0]
```

To the right of 5 there are 2 smaller elements (2 and 1). To the right of 2 there is only 1 smaller element (1). To the right of 6 there is 1 smaller element (1). To the right of 1 there are 0 smaller elements.
**Example 2**

```
Input:  nums = [-1]
Output: [0]
```

A single element has nothing to its right, so its count is 0.
**Example 3**

```
Input:  nums = [-1,-1]
Output: [0,0]
```

The second -1 is equal to the first one, not smaller, so it is not counted. Both counts are 0.

## Constraints

- `1 <= nums.length <= 10^5`
- `-10^4 <= nums[i] <= 10^4`

## Hints

<details><summary>Hint 1</summary>

Checking every pair directly is O(n^2); use a modified merge sort that tracks original indices instead.

</details>

<details><summary>Hint 2</summary>

Sort an array of indices, comparing by nums[index], not the indices themselves.

</details>

<details><summary>Hint 3</summary>

During each merge, track how many right-half elements have been placed so far; whenever a left-half element is placed, add that running count to its original index's total.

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
    // Modified merge sort tracking original indices. During merge,
    // track rightCount (right elements placed so far); whenever a
    // left element is placed, add rightCount to counts at its
    // original index. Print counts, space separated.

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
        // Modified merge sort tracking original indices. During merge,
        // track rightCount (right elements placed so far); whenever a
        // left element is placed, add rightCount to counts at its
        // original index. Print counts, space separated.
    }
}

```

**python**

```python
def main():
    n = int(input())
    nums = list(map(int, input().split()))

    # Write your solution here.
    # Modified merge sort tracking original indices. During merge,
    # track right_count (right elements placed so far); whenever a
    # left element is placed, add right_count to counts at its
    # original index. Print counts, space separated.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(data[0]);
const nums = data[1].split(' ').map(Number);

// Write your solution here.
// Modified merge sort tracking original indices. During merge,
// track rightCount (right elements placed so far); whenever a
// left element is placed, add rightCount to counts at its
// original index. Print counts, space separated.

```

## Sample test cases

**Test 1**

Input:

```
4
5 2 6 1
```

Expected output:

```
2 1 1 0
```
**Test 2**

Input:

```
1
-1
```

Expected output:

```
0
```
**Test 3**

Input:

```
2
-1 -1
```

Expected output:

```
0 0
```

