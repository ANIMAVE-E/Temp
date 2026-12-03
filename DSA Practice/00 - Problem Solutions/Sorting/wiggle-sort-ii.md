# Wiggle Sort II

Difficulty: **Advanced** · Level 3 · 9 min read · Tags: Sorting, Array · Category: Sorting

> Rearrange an array into an alternating less-than/greater-than pattern, using a sort-then-reverse-interleave strategy that safely handles duplicates.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/wiggle-sort-ii  
Code editor: https://algorithmxlr8.io/solve-dsa/wiggle-sort-ii

## 1. Problem Statement

Given an integer array nums, reorder it in place so that nums[0]  nums[2]  ... (alternating strictly less-than, greater-than). The array may contain duplicate values; multiple valid arrangements can exist, so this document uses one specific deterministic algorithm and shows its exact output.

![](../images/wiggle-sort-ii/1785095682444-637804979.png)

*Splitting the sorted array into a smaller half and larger half, then interleaving from each half's tail, produces a safe wiggle arrangement even with duplicates.*

| Field | Details |
|---|---|
| Input | nums[] (can contain duplicate values) |
| Output | A rearrangement satisfying nums[0]  nums[2]  ... |
| Note | Any valid arrangement is accepted by the original problem; this document verifies one specific algorithm's deterministic result |

---

## 2. Pattern Detection

Sorting first, then splitting into a "smaller half" and "larger half," guarantees that any value from the larger half is strictly greater than any value from the smaller half (as long as there are no values straddling the split with ties handled carefully). Interleaving even positions from one half and odd positions from the other, in REVERSE order within each half, avoids placing two equal or adjacent-in-sorted-order values next to each other.

> 💡 **Connection**
> 
> The reverse-interleave trick (filling from the END of each half rather than the start) is specifically what prevents duplicate values from ending up adjacent, which would violate the strict less-than/greater-than requirement.

---

## 3. Understand the Problem

Picture a sorted deck of cards split into a weaker half and a stronger half. Seats alternate even and odd. Even seats are filled from the weaker half, strongest card of that half first; odd seats are filled from the stronger half, strongest card of that half first. Filling from the STRONGEST end of each half downward (rather than the weakest end upward) is what keeps duplicate values from landing next to each other.

![](../images/wiggle-sort-ii/1785095684632-699385637.png)

*Filling from the strongest end of each half downward avoids placing duplicates adjacently.*

- Sort the array first, then split it into a smaller (lower) half and a larger (upper) half.
- Fill EVEN positions (0, 2, 4, ...) with the smaller half, taken from its LARGEST value downward.
- Fill ODD positions (1, 3, 5, ...) with the larger half, taken from its LARGEST value downward.

---

## 4. Understand with Examples

nums = [1,5,1,1,6,4]. Sorted: [1,1,1,4,5,6]. n=6, mid=(6+1)/2=3 (integer division), so the smaller half is indices 0..2 ([1,1,1]) and the larger half is indices 3..5 ([4,5,6]).

| Position | Half used | Value taken (largest-remaining-first within that half) | Result so far |
|---|---|---|---|
| 0 (even) | smaller half | sorted[2] = 1 | [1] |
| 1 (odd) | larger half | sorted[5] = 6 | [1, 6] |
| 2 (even) | smaller half | sorted[1] = 1 | [1, 6, 1] |
| 3 (odd) | larger half | sorted[4] = 5 | [1, 6, 1, 5] |
| 4 (even) | smaller half | sorted[0] = 1 | [1, 6, 1, 5, 1] |
| 5 (odd) | larger half | sorted[3] = 4 | [1, 6, 1, 5, 1, 4] |

> **Answer**
> 
> The final arrangement is [1, 6, 1, 5, 1, 4], which satisfies 111<4, and matches a valid expected output for this exact input.

---

## 5. How Should We Think?

A direct split-and-interleave (filling each half from its SMALLEST end upward) works for arrays without duplicates, but can place two equal or adjacent values next to each other when duplicates are spread across the middle of the sorted array, violating the strict inequality requirement.

Filling from the LARGEST end of each half DOWNWARD instead spreads any duplicate values as far apart as possible in the final arrangement, since duplicates that were adjacent in sorted order end up on opposite "ends" of their half's fill order, landing far apart in the final interleaved result.

---

## 6. Brute Force Solution

Sort the array, then fill each half from its smallest end upward (a simpler interleave that works correctly when there are no problematic duplicate placements).

**python**

```python
def wiggle_sort(nums):
    n = len(nums)
    sorted_nums = sorted(nums)
    result = [0] * n

    for i in range(n):
        if i % 2 == 0:
            result[i] = sorted_nums[i // 2]
        else:
            result[i] = sorted_nums[n // 2 + i // 2]

    return result


if __name__ == "__main__":
    print(wiggle_sort([1, 5, 1, 1, 6, 4]))
    print(wiggle_sort([1, 3, 2, 2, 3, 1]))
```

**java**

```java
import java.util.*;

public class Main {
    static int[] wiggleSort(int[] nums) {
        int n = nums.length;
        int[] sorted = nums.clone();
        Arrays.sort(sorted);
        int[] result = new int[n];

        for (int i = 0; i < n; i++) {
            if (i % 2 == 0) {
                result[i] = sorted[i / 2];
            } else {
                result[i] = sorted[n / 2 + i / 2];
            }
        }
        return result;
    }

    public static void main(String[] args) {
        System.out.println(Arrays.toString(wiggleSort(new int[]{1, 5, 1, 1, 6, 4})));
        System.out.println(Arrays.toString(wiggleSort(new int[]{1, 3, 2, 2, 3, 1})));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<int> wiggleSort(vector<int>& nums) {
    int n = nums.size();
    vector<int> sorted = nums;
    sort(sorted.begin(), sorted.end());
    vector<int> result(n);

    for (int i = 0; i < n; i++) {
        if (i % 2 == 0) {
            result[i] = sorted[i / 2];
        } else {
            result[i] = sorted[n / 2 + i / 2];
        }
    }
    return result;
}

int main() {
    vector<int> nums1 = {1, 5, 1, 1, 6, 4};
    for (int x : wiggleSort(nums1)) cout << x << " ";
    cout << endl;
    vector<int> nums2 = {1, 3, 2, 2, 3, 1};
    for (int x : wiggleSort(nums2)) cout << x << " ";
    cout << endl;
    return 0;
}
```

---

## 7. Analyze the Brute Force

| Metric | Value | Why |
|---|---|---|
| Time | O(n log n) | Sorting the array |
| Space | O(n) | The sorted copy and result array |

> **Bottleneck**
> 
> Filling each half from its smallest end can place two equal values from across the split adjacent to each other in some duplicate-heavy inputs, breaking the strict inequality requirement.

---

## 8. Optimize the Solution

Sort the array and split into a smaller half and larger half. Fill even positions from the smaller half's LARGEST value downward, and odd positions from the larger half's LARGEST value downward. This reverse-fill order keeps duplicate values maximally spread apart in the result, correctly handling inputs with repeated values.

- Sort the array, O(n log n).
- Split into a smaller half (first ceil(n/2) sorted values) and a larger half (the rest).
- Fill even positions from the smaller half's tail backward, odd positions from the larger half's tail backward.

---

## 9. Optimized Solution

**python**

```python
def wiggle_sort(nums):
    n = len(nums)
    sorted_nums = sorted(nums)
    result = [0] * n

    mid = (n + 1) // 2
    j, k = mid - 1, n - 1
    for i in range(n):
        if i % 2 == 0:
            result[i] = sorted_nums[j]
            j -= 1
        else:
            result[i] = sorted_nums[k]
            k -= 1

    return result


if __name__ == "__main__":
    print(wiggle_sort([1, 5, 1, 1, 6, 4]))
    print(wiggle_sort([1, 3, 2, 2, 3, 1]))
```

**java**

```java
import java.util.*;

public class Main {
    static int[] wiggleSort(int[] nums) {
        int n = nums.length;
        int[] sorted = nums.clone();
        Arrays.sort(sorted);
        int[] result = new int[n];

        int mid = (n + 1) / 2;
        int j = mid - 1, k = n - 1;
        for (int i = 0; i < n; i++) {
            if (i % 2 == 0) {
                result[i] = sorted[j--];
            } else {
                result[i] = sorted[k--];
            }
        }
        return result;
    }

    public static void main(String[] args) {
        System.out.println(Arrays.toString(wiggleSort(new int[]{1, 5, 1, 1, 6, 4})));
        System.out.println(Arrays.toString(wiggleSort(new int[]{1, 3, 2, 2, 3, 1})));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<int> wiggleSort(vector<int>& nums) {
    int n = nums.size();
    vector<int> sorted = nums;
    sort(sorted.begin(), sorted.end());
    vector<int> result(n);

    int mid = (n + 1) / 2;
    int j = mid - 1, k = n - 1;
    for (int i = 0; i < n; i++) {
        if (i % 2 == 0) {
            result[i] = sorted[j--];
        } else {
            result[i] = sorted[k--];
        }
    }
    return result;
}

int main() {
    vector<int> nums1 = {1, 5, 1, 1, 6, 4};
    for (int x : wiggleSort(nums1)) cout << x << " ";
    cout << endl;
    vector<int> nums2 = {1, 3, 2, 2, 3, 1};
    for (int x : wiggleSort(nums2)) cout << x << " ";
    cout << endl;
    return 0;
}
```

---

## 10. Complexity Comparison

| Approach | Time | Space |
|---|---|---|
| Brute Force, forward-fill interleave | O(n log n) | O(n) |
| Optimized, reverse-fill interleave | O(n log n) | O(n) |

> **Note**
> 
> Both share the same asymptotic complexity; the reverse-fill version is the one that correctly handles duplicate-heavy inputs without violating the strict inequality requirement.

---

## 11. Key Takeaways

- Splitting a sorted array into two halves and interleaving them is the standard wiggle-sort technique.
- Filling from the LARGEST end of each half downward (not the smallest end upward) is what safely handles duplicate values without violating strict inequalities.
- This reverse-fill trick generalizes to any "interleave two sorted groups while avoiding adjacency ties" rearrangement problem.

---

## 12. Final Summary

Wiggle Sort II is solved by sorting the array, splitting it into a smaller half and a larger half, and interleaving even positions from the smaller half and odd positions from the larger half, filling each half from its largest remaining value downward. This reverse-fill order safely handles duplicate values, giving a valid wiggle arrangement in O(n log n) time.

---

# Practice in the code editor

## Problem

Given an integer array nums, reorder it such that nums[0]  nums[2] < nums[3]....

You may assume the input array always has a valid answer.

Many different arrangements can satisfy the wiggle rule, and LeetCode accepts any of them. This page checks one exact output, the arrangement built by the following sort and reverse interleave method, so your program must print exactly that arrangement:
- Sort a copy of nums in non-decreasing order and call it sorted. Let n be the length and m = ceil(n / 2).
- The smaller half is sorted[0..m-1] and the larger half is sorted[m..n-1].
- Fill the even positions 0, 2, 4, ... with the smaller half taken from its end backwards: sorted[m-1], sorted[m-2], ..., sorted[0].
- Fill the odd positions 1, 3, 5, ... with the larger half taken from its end backwards: sorted[n-1], sorted[n-2], ..., sorted[m].

Taking both halves in reverse keeps equal middle values as far apart as possible, which is why the result is strictly wiggling whenever an answer exists.

Input format: the first line contains the integer n, the length of nums. The second line contains the n integers of nums separated by single spaces.

Output format: print the reordered array on one line, values separated by single spaces.

Follow Up: Can you do it in O(n) time and/or in-place with O(1) extra space?

## Examples

**Example 1**

```
Input:  nums = [1,5,1,1,6,4]
Output: [1,6,1,5,1,4]
```

Sorted is [1,1,1,4,5,6] and m = 3. The smaller half [1,1,1] reversed fills positions 0, 2 and 4, and the larger half [4,5,6] reversed gives 6, 5, 4 for positions 1, 3 and 5. The result [1,6,1,5,1,4] satisfies 1  1  1 < 4.
**Example 2**

```
Input:  nums = [1,3,2,2,3,1]
Output: [2,3,1,3,1,2]
```

Sorted is [1,1,2,2,3,3] and m = 3. The smaller half [1,1,2] reversed is 2, 1, 1 for positions 0, 2 and 4, and the larger half [2,3,3] reversed is 3, 3, 2 for positions 1, 3 and 5. The result is [2,3,1,3,1,2].

## Constraints

- `1 <= nums.length <= 5 * 10^4`
- `0 <= nums[i] <= 5000`
- `It is guaranteed that there will be an answer for the given input nums`

## Hints

<details><summary>Hint 1</summary>

Sort the array, then split it into a smaller half and a larger half.

</details>

<details><summary>Hint 2</summary>

Fill even positions from the smaller half, and odd positions from the larger half.

</details>

<details><summary>Hint 3</summary>

Fill each half from its LARGEST remaining value downward (not the smallest upward), which keeps duplicate values spread apart and avoids violating the strict inequality rule.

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
    // Sort the array. Split into a smaller half (first ceil(n/2)
    // values) and larger half. Fill even positions from the smaller
    // half's largest value downward; fill odd positions from the
    // larger half's largest value downward. Print the result.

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
        // Sort the array. Split into a smaller half (first ceil(n/2)
        // values) and larger half. Fill even positions from the smaller
        // half's largest value downward; fill odd positions from the
        // larger half's largest value downward. Print the result.
    }
}

```

**python**

```python
def main():
    n = int(input())
    nums = list(map(int, input().split()))

    # Write your solution here.
    # Sort the array. Split into a smaller half (first ceil(n/2)
    # values) and larger half. Fill even positions from the smaller
    # half's largest value downward; fill odd positions from the
    # larger half's largest value downward. Print the result.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(data[0]);
const nums = data[1].split(' ').map(Number);

// Write your solution here.
// Sort the array. Split into a smaller half (first ceil(n/2)
// values) and larger half. Fill even positions from the smaller
// half's largest value downward; fill odd positions from the
// larger half's largest value downward. Print the result.

```

## Sample test cases

**Test 1**

Input:

```
6
1 5 1 1 6 4
```

Expected output:

```
1 6 1 5 1 4
```
**Test 2**

Input:

```
6
1 3 2 2 3 1
```

Expected output:

```
2 3 1 3 1 2
```

