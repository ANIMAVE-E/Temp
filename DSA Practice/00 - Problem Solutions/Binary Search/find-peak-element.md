# Find Peak Element

Difficulty: **Intermediate** · Level 2 · 10 min read · Tags: binary-search · Category: Binary Search

> Brute force to optimized: scanning every index directly versus a binary search guided by the slope between adjacent elements.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/find-peak-element  
Code editor: https://algorithmxlr8.io/solve-dsa/find-peak-element

## 1. Problem Statement

**Problem Summary:** A peak element is an element strictly greater than its neighbors. Given an integer array nums, where nums[-1] and nums[n] are treated as negative infinity, find any peak element and return its index. If the array contains multiple peaks, returning the index of any one of them is acceptable.

![](../images/find-peak-element/1785401380106-388891741.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | nums, an integer array |
| Output | The index of any peak element |
| Goal | Find a peak in logarithmic time, not by scanning every element |
| Constraints | 1 <= nums.length <= 1000; adjacent elements are never equal |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| ANY peak is acceptable, not necessarily the largest one | Binary search can be used, even though the array is not sorted |
| The comparison between two adjacent elements always points toward a guaranteed peak in one direction | A binary search that follows the "uphill" direction at every step |

---

## 3. Understand the Problem

Find any index whose value is strictly greater than both of its neighbors (treating positions before the start and after the end as negative infinity), and return that index.

> **Analogy: Finding Any Hilltop While Walking Blindfolded**
> 
> Picture walking along a bumpy trail blindfolded, only able to feel whether the ground ahead slopes up or down. Always stepping toward the uphill direction is guaranteed to eventually reach some hilltop, not necessarily the tallest one, but a genuine local peak.

![](../images/find-peak-element/1785401381882-498156498.png)

*The slope between two adjacent elements always points toward a guaranteed peak*

---

## 4. Understand with Examples

### Example: nums = [1,2,3,1]

Index 2 (value 3) is greater than both its neighbors, 2 and 1, so it is a peak.

### Example: nums = [1,2,1,3,5,6,4]

Both index 1 (value 2) and index 5 (value 6) are valid peaks; returning either is accepted.

### Edge case: a strictly increasing or decreasing array

The last element is a peak in a strictly increasing array (since the position past the end counts as negative infinity), and the first element is a peak in a strictly decreasing array.

---

## 5. How Should We Think?

Before scanning the whole array, notice that comparing just two adjacent elements always guarantees a peak exists somewhere in one specific direction.

> 💡 **Building the Intuition**
> 
> Observation 1: If nums[mid] is less than nums[mid plus 1], the sequence is rising at that point, so following it further right must eventually reach a peak (even the very last element, bounded by negative infinity past the end).  
>   
> Observation 2: If nums[mid] is greater than nums[mid plus 1], the sequence is falling, so mid itself might be a peak, or a peak exists somewhere to its left, bounded by negative infinity before the start.  
>   
> Observation 3: Either way, half of the remaining search space can be discarded at every step, exactly a binary search, just guided by slope direction instead of value comparison to a target.  
>   
> Observation 4: The search converges once the range narrows to a single index, which must be a valid peak by the same logic applied at every step.

This leads directly to a binary search that discards the "downhill" half of the array at every step, guaranteed to converge on a genuine peak.

---

## 6. Brute Force Solution

Scan every index directly, checking whether it is strictly greater than both of its neighbors.

### Step by step algorithm

- For every index i from 0 to n minus 1, treat out-of-bounds neighbors as negative infinity.
- Check whether nums[i] is greater than both its left and right neighbor.
- Return the first index that satisfies this.

![](../images/find-peak-element/1785401383314-653110949.png)

*Brute force flow: check every index directly against both neighbors*

**python**

```python
def find_peak_element(nums):
    n = len(nums)
    for i in range(n):
        left = nums[i - 1] if i > 0 else float('-inf')
        right = nums[i + 1] if i < n - 1 else float('-inf')
        if nums[i] > left and nums[i] > right:      # check every index directly
            return i
    return -1
```

**java**

```java
public class Main {
    static int findPeakElement(int[] nums) {
        int n = nums.length;
        for (int i = 0; i < n; i++) {
            long left = i > 0 ? nums[i - 1] : Long.MIN_VALUE;
            long right = i < n - 1 ? nums[i + 1] : Long.MIN_VALUE;
            if (nums[i] > left && nums[i] > right) return i;   // check every index directly
        }
        return -1;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int findPeakElement(vector<int>& nums) {
    int n = nums.size();
    for (int i = 0; i < n; i++) {
        long long left = i > 0 ? nums[i - 1] : LLONG_MIN;
        long long right = i < n - 1 ? nums[i + 1] : LLONG_MIN;
        if (nums[i] > left && nums[i] > right) return i;       // check every index directly
    }
    return -1;
}
```

### Why the code is written this way

- Out-of-bounds neighbors are treated as negative infinity, matching the problem's own boundary convention directly.
- Every index is checked independently, with no use of the fact that a peak's existence can be inferred from slope direction alone.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(n), every index may need to be checked.  
> **Space:** O(1).

**Limitation:** a full linear scan is not actually necessary, since the direction of a single comparison between two adjacent elements is enough to guarantee which half of the array a peak lies in, an opportunity for a logarithmic search that the brute force does not exploit.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why a linear scan is not required: unlike a search for a specific value, this search only needs to follow the local slope, and that slope always guarantees a peak exists in a determinable direction.  
>   
> What rule decides which half to search: comparing nums[mid] to nums[mid plus 1]; if it is rising, search the right half; if it is falling, mid could itself be the peak, so keep it in the search and move to the left half.  
>   
> The core idea: binary search using the slope between nums[mid] and nums[mid plus 1] to decide which half is guaranteed to contain a peak, converging on a single valid index.

Binary search with two pointers. At each step, compare nums[mid] to nums[mid plus 1]. If nums[mid] is smaller, a peak is guaranteed to the right, so move the left pointer past mid. Otherwise, mid could be a peak itself, so keep the search including mid and move the right pointer to mid. Stop when the two pointers meet.

---

## 9. Optimized Solution

### Dry run for nums = [1,2,1,3,5,6,4]

| lo | hi | mid | nums[mid] vs nums[mid+1] | Action |
|---|---|---|---|---|
| 0 | 6 | 3 (value 3) | 3 < 5, rising | lo = 4 |
| 4 | 6 | 5 (value 6) | 6 > 4, falling | hi = 5 |
| 4 | 5 | 4 (value 5) | 5 < 6, rising | lo = 5, loop ends |

![](../images/find-peak-element/1785401384772-558854502.png)

*Optimized flow: binary search following the slope toward a guaranteed peak*

**python**

```python
def find_peak_element(nums):
    lo, hi = 0, len(nums) - 1
    while lo < hi:
        mid = (lo + hi) // 2
        if nums[mid] > nums[mid + 1]:
            hi = mid                    # mid could be the peak, keep it in range
        else:
            lo = mid + 1                # rising, a peak is guaranteed to the right
    return lo
```

**java**

```java
public class Main {
    static int findPeakElement(int[] nums) {
        int lo = 0, hi = nums.length - 1;
        while (lo < hi) {
            int mid = (lo + hi) / 2;
            if (nums[mid] > nums[mid + 1]) {
                hi = mid;                  // mid could be the peak, keep it in range
            } else {
                lo = mid + 1;              // rising, a peak is guaranteed to the right
            }
        }
        return lo;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int findPeakElement(vector<int>& nums) {
    int lo = 0, hi = nums.size() - 1;
    while (lo < hi) {
        int mid = (lo + hi) / 2;
        if (nums[mid] > nums[mid + 1]) {
            hi = mid;                      // mid could be the peak, keep it in range
        } else {
            lo = mid + 1;                  // rising, a peak is guaranteed to the right
        }
    }
    return lo;
}
```

### Why This Works

If nums[mid] is less than nums[mid plus 1], the sequence is still climbing, so a peak is guaranteed somewhere from mid plus 1 onward, all the way to the boundary at negative infinity. If nums[mid] is greater, either mid is itself a peak, or the true peak lies further left, either way it is safe to keep mid in the search range and discard everything to its right. This invariant holds at every step, guaranteeing convergence on a genuine peak.

> **Time and Space Complexity**
> 
> **Time:** O(log n), the search range halves at every step.  
> **Space:** O(1).

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (linear scan) | O(n) | O(1) | Correct, but does not exploit the guaranteed-direction property. |
| Optimized (binary search on slope) | O(log n) | O(1) | The expected answer, a genuine complexity class improvement. |

---

## 11. Key Takeaways

Find Peak Element shows that binary search does not require a globally sorted array, only a local comparison that reliably points toward a valid answer in one direction is needed.

### Common Mistakes

- Assuming binary search requires full sorted order, missing that a directional guarantee from a local comparison is sufficient here.
- Comparing nums[mid] to nums[mid minus 1] instead of nums[mid plus 1], which flips the direction logic and can miscompute the boundary.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| A single-element array | That element is trivially a peak. |
| A strictly increasing array | The last index is the peak. |

### Interview Tips

Explaining why the slope between two adjacent elements guarantees a peak in one direction, even without full sorted order, is the key insight to state before writing any binary search code.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"the array is not sorted, how can binary search apply"**, think: a local comparison between two adjacent elements still guarantees a peak exists in a specific direction.

### Interview Follow-up Questions

- How would this generalize to a 2D grid, finding a peak greater than all four neighbors?
- Why does this technique not require the array to have a unique peak?

### Pattern Connections

- Any "search on a monotonic property, not a sorted array" binary search variant.

> **Complexity Summary**
> 
> The brute force runs in O(n) time; the optimized binary search runs in O(log n) time. Both use O(1) space.

---

## 12. Final Summary

- **Pattern:** binary search guided by local slope direction, not a globally sorted order.
- **Core Idea:** comparing nums[mid] to nums[mid plus 1] always guarantees a peak exists in one determinable direction, letting half the search space be discarded every step.
- **Time:** O(n) for the brute force, O(log n) for the optimized binary search.
- **Space:** O(1) for both.
- **Most Important Observation:** binary search only requires a directional guarantee from a local comparison, not full sorted order.
- **Interview Difficulty:** straightforward once it is recognized that binary search applies here at all.
- **One line memory trick:** follow the uphill slope; it always leads to some peak.

---

# Practice in the code editor

## Problem

A peak element is an element that is strictly greater than its neighbors.

Given a 0-indexed integer array nums, find a peak element and return its index. If the array contains multiple peaks, return the index of any of the peaks.

You may imagine that nums[-1] = nums[n] = -infinity. In other words, an element is always considered to be strictly greater than a neighbor that is outside the array. So the first element is a peak when it is greater than the second one, the last element is a peak when it is greater than the one before it, and in an array of length 1 the only element is a peak.

Adjacent elements are never equal (nums[i] != nums[i + 1] for every valid i), so at least one peak always exists.

You must write an algorithm that runs in O(log n) time.

Note for this judge: your output is compared exactly with the expected index. Every test case on this page has exactly one peak, so the expected index is unique and any correct way of finding a peak prints it.

Input format: the first line contains n, the length of nums. The second line contains the n integers of nums separated by spaces.

Output format: print a single integer, the 0-based index of the peak element.

## Examples

**Example 1**

```
Input:  nums = [1,2,3,1]
Output: 2
```

3 is a peak element because 3 > 2 and 3 > 1, and its index is 2. No other element is a peak: nums[0] = 1 < 2, nums[1] = 2 < 3 and nums[3] = 1 < 3.
**Example 2**

```
Input:  nums = [1,2,3,4]
Output: 3
```

The array is strictly increasing. The last element 4 is greater than 3, and its right neighbor nums[4] is treated as -infinity, so index 3 is the only peak.
**Example 3**

```
Input:  nums = [1]
Output: 0
```

A single element has -infinity on both sides, so it is a peak at index 0.

## Constraints

- `1 <= nums.length <= 1000`
- `-2^31 <= nums[i] <= 2^31 - 1`
- `nums[i] != nums[i + 1] for all valid i`

## Hints

<details><summary>Hint 1</summary>

Compare nums[mid] to nums[mid + 1]; if it is rising, a peak is guaranteed to the right.

</details>

<details><summary>Hint 2</summary>

If it is falling, mid itself could be the peak, so keep it in the search range.

</details>

<details><summary>Hint 3</summary>

Binary search converges on a single valid peak index.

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
    // Print the index of any peak element.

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
        // Print the index of any peak element.
    }
}

```

**python**

```python
def main():
    n = int(input())
    nums = list(map(int, input().split()))

    # Write your solution here.
    # Print the index of any peak element.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(data[0]);
const nums = data[1].split(/\s+/).map(Number);

// Write your solution here.
// Print the index of any peak element.

```

## Sample test cases

**Test 1**

Input:

```
4
1 2 3 1
```

Expected output:

```
2
```

