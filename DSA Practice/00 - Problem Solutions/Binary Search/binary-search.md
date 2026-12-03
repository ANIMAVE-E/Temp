# Binary Search

Difficulty: **Beginner** · Level 4 · 8 min read · Tags: binary-search, array · Category: Binary Search

> Brute force to optimized: a linear scan versus the classic binary search template, halving the range every step.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/binary-search  
Code editor: https://algorithmxlr8.io/solve-dsa/binary-search

## 1. Problem Statement

**Problem Summary:** Given an array nums sorted in ascending order and a target integer, return the index of target if it exists in nums, or -1 if it does not, in O(log n) time.

![](../images/binary-search/1785419067143-68297336.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | nums (sorted ascending, distinct integers), target |
| Output | The index of target, or -1 if absent |
| Goal | Find target in O(log n) time by exploiting the sorted order |
| Constraints | 1 <= nums.length <= 10^4, nums sorted ascending, all distinct |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Sorted array" plus "O(log n) required" | Classic binary search: repeatedly halve the search range |
| A single exact-match target lookup | Standard binary search with a direct equality check at each midpoint |

---

## 3. Understand the Problem

Since nums is sorted, comparing target to the middle element immediately reveals which half of the array could possibly contain it: if target is smaller, it can only be in the left half; if larger, only in the right half.

> **Analogy: Looking Up a Word in a Physical Dictionary**
> 
> Picture flipping open a dictionary to roughly its middle. If the word you want comes alphabetically before what you see, you know to search only the earlier pages; if it comes after, only the later pages. Repeating this halves the remaining pages to check every time.

![](../images/binary-search/1785419069672-209001348.png)

*Comparing target to the middle element discards half the remaining search range every step*

---

## 4. Understand with Examples

### Example: nums = [-1, 0, 3, 5, 9, 12], target = 9

Result: index 4 (value 9).

---

## 5. How Should We Think?

Before scanning linearly, notice the sorted property lets a single comparison at the midpoint eliminate half the remaining candidates, which is the defining signal for binary search.

> 💡 **Building the Intuition**
> 
> Observation 1: If nums[mid] equals target, the answer is found immediately.  
>   
> Observation 2: If nums[mid] is less than target, since the array is sorted ascending, every index = mid is too large.  
>   
> Observation 4: Repeating this halves the search range every step, converging on the target's position (or exhausting the range) in O(log n) steps.

This leads to standard binary search: maintain lo and hi bounds, compare nums[mid] to target, and narrow the range accordingly until found or the range is exhausted.

---

## 6. Brute Force Solution

Scan the array from left to right, comparing each element to target directly.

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

- A linear scan directly checks every element, correct regardless of whether the array is sorted.
- It does not exploit the sorted property at all, costing O(n) even though O(log n) is achievable.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(n).  
> **Space:** O(1).

**Limitation:** the sorted property is never used; binary search exploits it to eliminate half the remaining candidates every step, achieving O(log n).

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why scanning is unnecessary: a single comparison at the midpoint tells you definitively which half of a SORTED array could contain the target, making the other half provably irrelevant.  
>   
> How the search narrows: maintain lo and hi; compute mid; if nums[mid] equals target, done; if less, move lo to mid+1; if greater, move hi to mid-1.  
>   
> Termination: the search ends either by finding the target, or when lo exceeds hi (target absent).  
>   
> The core idea: repeatedly halve the search range using the sorted order, the textbook binary search algorithm.

Maintain lo=0, hi=n-1. Compute mid, compare nums[mid] to target, and narrow the range accordingly until found or the range is exhausted.

---

## 9. Optimized Solution

### Dry run for nums = [-1, 0, 3, 5, 9, 12], target = 9

| lo | hi | mid | nums[mid] | Action |
|---|---|---|---|---|
| 0 | 5 | 2 | 3 | 3 < 9, lo = 3 |
| 3 | 5 | 4 | 9 | found at index 4 |

![](../images/binary-search/1785419073272-806103229.png)

*Binary search halves the range every step using the sorted order*

**python**

```python
def search(nums, target):
    lo, hi = 0, len(nums) - 1
    while lo <= hi:
        mid = (lo + hi) // 2
        if nums[mid] == target:
            return mid
        if nums[mid] < target:
            lo = mid + 1                # too small, search right
        else:
            hi = mid - 1                 # too large, search left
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
            if (nums[mid] < target) lo = mid + 1;    // too small, search right
            else hi = mid - 1;                          // too large, search left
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
        if (nums[mid] < target) lo = mid + 1;         // too small, search right
        else hi = mid - 1;                              // too large, search left
    }
    return -1;
}
```

### Why This Works

Since nums is sorted ascending, nums[mid] correctly partitions the array: everything before mid is smaller, everything after is larger. Comparing target against nums[mid] therefore reliably determines which half to keep searching, and discarding the other half never loses the target if it exists, guaranteeing correctness while halving the search space every step.

> **Time and Space Complexity**
> 
> **Time:** O(log n).  
> **Space:** O(1).

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Linear scan | O(n) | O(1) | Correct, but does not meet the required O(log n). |
| Binary search | O(log n) | O(1) | The expected, required solution. |

---

## 11. Key Takeaways

Binary Search is the foundational template every other binary-search-based problem builds on: exploit sorted order to halve the search range every step.

### Common Mistakes

- Using mid = (lo + hi) / 2 without considering integer overflow in languages with fixed-width integers (mitigated via lo + (hi-lo)/2).
- Off-by-one errors in the loop condition (lo <= hi) or the range updates (mid+1, mid-1).

### Edge Cases

| Case | Expected Behavior |
|---|---|
| target smaller than every element | Returns -1. |
| nums has a single element | Correctly checked directly (lo == hi == 0). |

### Interview Tips

Stating the loop invariant clearly ("target, if present, is always within [lo, hi]") helps avoid subtle off-by-one bugs.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"sorted array, find in O(log n)"**, think: binary search, halve the range using the midpoint comparison.

### Interview Follow-up Questions

- How would you handle duplicate values, finding the first or last occurrence?
- How would you adapt this for a rotated sorted array?

### Pattern Connections

- Search in Rotated Sorted Array, First Bad Version, and countless other binary-search-based problems all build on this exact template.

> **Complexity Summary**
> 
> The linear scan runs in O(n) time; binary search runs in O(log n) time, both using O(1) space.

---

## 12. Final Summary

- **Pattern:** the foundational binary search template.
- **Core Idea:** compare target to the middle element; discard the half that cannot contain it; repeat.
- **Time:** O(n) for linear scan, O(log n) for binary search.
- **Space:** O(1) for both.
- **Most Important Observation:** sorted order lets a single comparison eliminate half the remaining search space.
- **Interview Difficulty:** the essential building block for every other binary search problem.
- **One line memory trick:** compare to the middle, discard the wrong half, repeat.

---

# Practice in the code editor

## Problem

Given an array of integers nums which is sorted in ascending order, and an integer target, write a function to search target in nums. If target exists, then return its index. Otherwise, return -1.

You must write an algorithm with O(log n) runtime complexity.

Indices are 0-based. All the integers in nums are unique, so when target is present its index is unique. Compare target with the middle element of the current search range and discard the half that cannot contain it, until the range is empty.

Input format: the first line contains an integer n, the length of nums. The second line contains the n integers of nums in ascending order, separated by spaces. The third line contains the integer target.

Output format: print the index of target in nums, or -1 if target does not exist in nums.

## Examples

**Example 1**

```
Input:  nums = [-1,0,3,5,9,12], target = 9
Output: 4
```

9 exists in nums and its index is 4.
**Example 2**

```
Input:  nums = [-1,0,3,5,9,12], target = 2
Output: -1
```

2 does not exist in nums so return -1.

## Constraints

- `1 <= nums.length <= 10^4`
- `-10^4 < nums[i], target < 10^4`
- `All the integers in nums are unique`
- `nums is sorted in ascending order`

## Hints

<details><summary>Hint 1</summary>

Maintain lo=0, hi=n-1.

</details>

<details><summary>Hint 2</summary>

Compare nums[mid] to target, narrowing the range accordingly.

</details>

<details><summary>Hint 3</summary>

Stop when found, or when lo exceeds hi (return -1).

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
6
-1 0 3 5 9 12
9
```

Expected output:

```
4
```

