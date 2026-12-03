# Search in Rotated Sorted Array

Difficulty: **Intermediate** · Level 3 · 9 min read · Tags: binary-search, array · Category: Binary Search

> Brute force to optimized: a linear scan versus a modified binary search that identifies the genuinely sorted half at every midpoint.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/search-in-rotated-sorted-array  
Code editor: https://algorithmxlr8.io/solve-dsa/search-in-rotated-sorted-array

## 1. Problem Statement

**Problem Summary:** Given a sorted array of distinct integers that has been rotated at an unknown pivot, and a target value, return the index of target if it exists in the array, or -1 if not, in O(log n) time.

![](../images/search-in-rotated-sorted-array/1785419406402-245587336.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | nums (rotated sorted, distinct integers), target |
| Output | The index of target, or -1 |
| Goal | Achieve O(log n) despite the rotation breaking a simple sorted-order assumption |
| Constraints | 1 <= nums.length <= 5000, all values distinct |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Sorted array, but rotated at an unknown point" plus "O(log n) required" | Modified binary search: at every midpoint, one of the two halves is always genuinely sorted |
| Needing to decide which half to search despite the rotation | Check whether target falls within the SORTED half's value range to decide |

---

## 3. Understand the Problem

Even though the array is rotated, at any midpoint, AT LEAST ONE of the two halves [lo, mid] or [mid, hi] is still fully sorted (the rotation point can only be in one of them). Recognizing which half is sorted, and whether target falls within its range, lets binary search proceed despite the rotation.

> **Analogy: A Deck of Cards Cut and Restacked**
> 
> Picture a sorted deck of cards that has been cut at some point and the two halves swapped (the bottom half placed on top). Looking at any middle card, one side of it is still guaranteed to be in perfect ascending order, even though the deck as a whole is not; you can use that sorted side to decide where to look next.

![](../images/search-in-rotated-sorted-array/1785419408065-309246544.png)

*At every midpoint, one half is always fully sorted; check if target falls within that half's range*

---

## 4. Understand with Examples

### Example: nums = [4, 5, 6, 7, 0, 1, 2], target = 0

Result: index 4. The array is sorted [0,1,2,4,5,6,7] rotated to start at index 4.

---

## 5. How Should We Think?

Before treating the rotation as an obstacle to binary search, notice that at any midpoint, comparing nums[lo] to nums[mid] reveals which half is genuinely sorted, and checking whether target falls within that sorted half's value range tells you definitively whether to search there or the other half.

> 💡 **Building the Intuition**
> 
> Observation 1: If nums[lo]  nums[mid], the right half [mid, hi] is fully sorted instead, and the same range-check logic applies in reverse.  
>   
> Observation 4: Regardless of which half is sorted, exactly one comparison (checking target against the sorted half's bounds) is enough to decide which half to keep searching, preserving O(log n) overall.

This leads to a modified binary search: at each midpoint, determine which half is sorted (by comparing nums[lo] to nums[mid]), check if target falls within that sorted half's range, and narrow the search accordingly.

---

## 6. Brute Force Solution

Scan the array from left to right, comparing each element to target directly, ignoring the sorted (rotated) structure entirely.

### Step by step algorithm

- Iterate over every index i from 0 to n-1.
- If nums[i] equals target, return i.
- If the loop completes without a match, return -1.

**python**

```python
def search_brute(nums, target):
    for i in range(len(nums)):                # scan every element
        if nums[i] == target:
            return i
    return -1
```

**java**

```java
public class Main {
    static int searchBrute(int[] nums, int target) {
        for (int i = 0; i < nums.length; i++) {      // scan every element
            if (nums[i] == target) return i;
        }
        return -1;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int searchBrute(vector<int>& nums, int target) {
    for (int i = 0; i < (int)nums.size(); i++) {     // scan every element
        if (nums[i] == target) return i;
    }
    return -1;
}
```

### Why the code is written this way

- A linear scan works regardless of rotation, correct but ignoring the array's underlying sorted structure entirely.
- This costs O(n), even though the rotated-sorted structure allows O(log n).

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(n).  
> **Space:** O(1).

**Limitation:** the rotated array still has a genuinely sorted half at every midpoint; exploiting this via a modified binary search achieves O(log n).

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why plain binary search does not directly apply: the rotation means nums[mid] is not simply "greater or less than everything on one side," so a naive comparison to target alone is insufficient.  
>   
> The key structural fact: at any midpoint, exactly one of [lo, mid] or [mid, hi] is guaranteed to be a genuinely sorted (non-rotated) subarray, since the single rotation point can only fall within one of them.  
>   
> Deciding which half to search: first identify which half is sorted (compare nums[lo] to nums[mid]); then check whether target's value falls within that sorted half's range; if so, search there, otherwise search the other (rotated) half.  
>   
> The core idea: a modified binary search that first identifies the sorted half at each step, then uses a range check to decide where target could be.

At each midpoint, determine whether the left half or right half is sorted. Check if target falls within the sorted half's value range; if so, narrow to that half, otherwise narrow to the other half.

---

## 9. Optimized Solution

### Dry run for nums = [4, 5, 6, 7, 0, 1, 2], target = 0

| lo | hi | mid | Sorted half | target in that range? | Action |
|---|---|---|---|---|---|
| 0 | 6 | 3 | left [4,5,6,7] sorted | 0 not in [4,7) | search right, lo=4 |
| 4 | 6 | 5 | left [0,1] sorted (single-element ranges trivially sorted) | 0 in [0,1) | search left, hi=4 |
| 4 | 4 | - | - | - | found at index 4 |

![](../images/search-in-rotated-sorted-array/1785419410987-984560374.png)

*Identify the sorted half at each midpoint, then check if target falls within its range*

**python**

```python
def search(nums, target):
    lo, hi = 0, len(nums) - 1
    while lo <= hi:
        mid = (lo + hi) // 2
        if nums[mid] == target:
            return mid
        if nums[lo] <= nums[mid]:                        # left half is sorted
            if nums[lo] <= target < nums[mid]:
                hi = mid - 1                               # target in sorted left half
            else:
                lo = mid + 1
        else:                                                # right half is sorted
            if nums[mid] < target <= nums[hi]:
                lo = mid + 1                                # target in sorted right half
            else:
                hi = mid - 1
    return -1
```

**java**

```java
public class Main {
    static int search(int[] nums, int target) {
        int lo = 0, hi = nums.length - 1;
        while (lo <= hi) {
            int mid = (lo + hi) / 2;
            if (nums[mid] == target) return mid;
            if (nums[lo] <= nums[mid]) {                     // left half is sorted
                if (nums[lo] <= target && target < nums[mid]) hi = mid - 1;
                else lo = mid + 1;
            } else {                                            // right half is sorted
                if (nums[mid] < target && target <= nums[hi]) lo = mid + 1;
                else hi = mid - 1;
            }
        }
        return -1;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int search(vector<int>& nums, int target) {
    int lo = 0, hi = nums.size() - 1;
    while (lo <= hi) {
        int mid = (lo + hi) / 2;
        if (nums[mid] == target) return mid;
        if (nums[lo] <= nums[mid]) {                          // left half is sorted
            if (nums[lo] <= target && target < nums[mid]) hi = mid - 1;
            else lo = mid + 1;
        } else {                                                 // right half is sorted
            if (nums[mid] < target && target <= nums[hi]) lo = mid + 1;
            else hi = mid - 1;
        }
    }
    return -1;
}
```

### Why This Works

At every midpoint, comparing nums[lo] to nums[mid] correctly identifies which half is genuinely sorted, since the rotation point can only exist in one of the two halves. Once the sorted half is known, checking whether target falls within its value range definitively determines whether target could be there (search that half) or must be in the other, rotated half (search there instead), preserving the O(log n) halving behavior of standard binary search despite the rotation.

> **Time and Space Complexity**
> 
> **Time:** O(log n).  
> **Space:** O(1).

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Linear scan | O(n) | O(1) | Correct, but does not exploit the rotated-sorted structure. |
| Modified binary search (identify sorted half) | O(log n) | O(1) | The expected, standard solution. |

---

## 11. Key Takeaways

Search in Rotated Sorted Array is the canonical "modified binary search" problem, showing that binary search still applies even when the array is not fully sorted, as long as SOME exploitable structure (a sorted half) remains at every step.

### Common Mistakes

- Using strict inequalities incorrectly in the range checks, mishandling the boundary values nums[lo] or nums[hi] themselves.
- Forgetting the "<=" in nums[lo] <= nums[mid], which matters when the search range has shrunk to a single or two-element span.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| The array is not rotated at all (fully sorted) | The algorithm still works correctly, since one half is always trivially sorted. |
| target is the pivot element itself (the array's minimum) | Still found correctly by the range-check logic. |

### Interview Tips

Explicitly stating "one half is always sorted, so identify it and check if target falls in its range" is the key insight to state clearly before coding.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"sorted array but rotated at an unknown point"**, think: at every midpoint, one half is genuinely sorted, use a range check on that half to decide where to search.

### Interview Follow-up Questions

- How would you adapt this if the array could contain duplicate values (Search in Rotated Sorted Array II)?
- How would you first find the rotation index/pivot directly, then apply plain binary search on the correct segment?

### Pattern Connections

- Find Minimum in Rotated Sorted Array, a closely related problem finding just the pivot point.
- Any "binary search despite a structural twist" problem, where identifying a locally sorted region replaces a global sorted assumption.

> **Complexity Summary**
> 
> The linear scan runs in O(n) time; the modified binary search runs in O(log n) time, both using O(1) space.

---

## 12. Final Summary

- **Pattern:** modified binary search, identifying the genuinely sorted half at each midpoint despite the rotation.
- **Core Idea:** compare nums[lo] to nums[mid] to find the sorted half; check if target falls within that half's range to decide where to search.
- **Time:** O(n) for the linear scan, O(log n) for the modified binary search.
- **Space:** O(1) for both.
- **Most Important Observation:** at every midpoint of a rotated sorted array, at least one half is still genuinely sorted.
- **Interview Difficulty:** a very well-known, frequently asked modified binary search problem.
- **One line memory trick:** find the sorted half, check if target is in its range, search accordingly.

---

# Practice in the code editor

## Problem

There is an integer array nums sorted in ascending order (with distinct values).

Prior to being passed to your function, nums is possibly rotated at an unknown pivot index k (1 <= k < nums.length) such that the resulting array is [nums[k], nums[k+1], ..., nums[n-1], nums[0], nums[1], ..., nums[k-1]] (0-indexed). For example, [0,1,2,4,5,6,7] might be rotated at pivot index 3 and become [4,5,6,7,0,1,2].

Given the array nums after the possible rotation and an integer target, return the index of target if it is in nums, or -1 if it is not in nums.

You must write an algorithm with O(log n) runtime complexity.

The array may also not be rotated at all. In a binary search step, at least one of the two halves around the middle is sorted; check whether target lies inside that sorted half to decide which half to keep. Indices are 0-based and refer to positions in the given (rotated) array.

Input format: the first line contains an integer n, the length of nums. The second line contains the n integers of nums separated by spaces. The third line contains target.

Output format: print the index of target in nums, or -1 if it is not present.

## Examples

**Example 1**

```
Input:  nums = [4,5,6,7,0,1,2], target = 0
Output: 4
```

0 is at index 4 of the rotated array.
**Example 2**

```
Input:  nums = [4,5,6,7,0,1,2], target = 3
Output: -1
```

3 does not appear in nums, so the answer is -1.

## Constraints

- `1 <= nums.length <= 5000`
- `-10^4 <= nums[i] <= 10^4`
- `All values of nums are unique`
- `nums is an ascending array that is possibly rotated`
- `-10^4 <= target <= 10^4`

## Hints

<details><summary>Hint 1</summary>

At every midpoint, at least one half [lo,mid] or [mid,hi] is genuinely sorted.

</details>

<details><summary>Hint 2</summary>

Identify which half is sorted by comparing nums[lo] to nums[mid].

</details>

<details><summary>Hint 3</summary>

Check if target falls within that sorted half's range to decide which half to search.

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
    int target;
    cin >> target;

    // Write your solution here.
    // Print the index, or -1.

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
        int target = sc.nextInt();

        // Write your solution here.
        // Print the index, or -1.
    }
}

```

**python**

```python
def main():
    n = int(input())
    nums = list(map(int, input().split()))
    target = int(input())

    # Write your solution here.
    # Print the index, or -1.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(data[0]);
const nums = data[1].split(/\s+/).map(Number);
const target = parseInt(data[2]);

// Write your solution here.
// Print the index, or -1.

```

## Sample test cases

**Test 1**

Input:

```
7
4 5 6 7 0 1 2
0
```

Expected output:

```
4
```

