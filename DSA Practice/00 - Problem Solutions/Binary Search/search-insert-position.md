# Search Insert Position

Difficulty: **Beginner** · Level 4 · 8 min read · Tags: binary-search · Category: Binary Search

> Brute force to optimized: a linear scan for the first qualifying index versus a binary search that finds it directly.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/search-insert-position  
Code editor: https://algorithmxlr8.io/solve-dsa/search-insert-position

## 1. Problem Statement

**Problem Summary:** Given a sorted array of distinct integers nums and a target value, return the index of target if it is found. If not, return the index where it would be inserted to keep the array sorted.

![](../images/search-insert-position/1785402068723-240536316.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | nums (sorted, distinct integers), target |
| Output | The index of target, or where it would be inserted |
| Goal | Find this in logarithmic time, since the array is already sorted |
| Constraints | 1 <= nums.length <= 10000; nums is sorted in strictly increasing order |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| The array is already sorted | Binary search is immediately applicable |
| The answer is really "the first position where nums[i] is at least target" | A binary search for the first index satisfying a boolean condition, not a search for an exact match only |

---

## 3. Understand the Problem

Find the first index in the sorted array whose value is greater than or equal to target. If target itself is present, that index is exactly where it is found; if not, it is exactly where target should be inserted.

> **Analogy: Finding Where to Insert a New Book on an Alphabetized Shelf**
> 
> Picture a shelf of books already sorted alphabetically, and needing to find exactly where a new book should slide in, or where an existing one already sits, without checking every book one by one.

---

## 4. Understand with Examples

### Example: nums = [1,3,5,6], target = 5

5 is found at index 2.

### Example: nums = [1,3,5,6], target = 2

2 is not present; it would be inserted at index 1, between 1 and 3.

### Edge case: target is smaller than every element, or larger than every element

If target is smaller than nums[0], the answer is 0; if larger than every element, the answer is nums.length.

---

## 5. How Should We Think?

Before scanning left to right, notice the array's sorted order makes this exactly the kind of "find the first position satisfying a condition" problem binary search is built for.

> 💡 **Building the Intuition**
> 
> Observation 1: The target index is always "the first position where nums[i] is at least target," whether or not target itself is actually present.  
>   
> Observation 2: Since nums is sorted, this condition, nums[i] is at least target, is false for a prefix of indices and true for the rest, a single flip point.  
>   
> Observation 3: Binary search finds that flip point directly, narrowing the range in half at every step instead of scanning linearly.  
>   
> Observation 4: The search converges once the range narrows to a single index, which is exactly the answer.

This leads directly to a binary search for the first index where nums[i] is at least target.

---

## 6. Brute Force Solution

Scan the array left to right, returning the first index whose value is at least target.

### Step by step algorithm

- For every index i from 0 to n minus 1, check if nums[i] is at least target.
- Return the first such index.
- If none is found, return n (target belongs at the very end).

![](../images/search-insert-position/1785402070503-798906754.png)

*Brute force flow: scan left to right for the first value at least target*

**python**

```python
def search_insert(nums, target):
    for i in range(len(nums)):
        if nums[i] >= target:              # scan left to right
            return i
    return len(nums)
```

**java**

```java
public class Main {
    static int searchInsert(int[] nums, int target) {
        for (int i = 0; i < nums.length; i++) {
            if (nums[i] >= target) return i;    // scan left to right
        }
        return nums.length;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int searchInsert(vector<int>& nums, int target) {
    for (int i = 0; i < (int)nums.size(); i++) {
        if (nums[i] >= target) return i;        // scan left to right
    }
    return nums.size();
}
```

### Why the code is written this way

- Every index is checked in order, stopping at the first one satisfying the condition.
- The sorted order of nums is never actually used to skip any comparisons.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(n), scanning up to the entire array.  
> **Space:** O(1).

**Limitation:** the array's sorted order guarantees the condition "nums[i] is at least target" flips at most once across the whole array, a fact the linear scan does not exploit.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why a linear scan wastes the sorted order: once nums[i] is at least target for some i, it remains true for every later i too, since the array is sorted, meaning a single binary search can find that flip point directly.  
>   
> What the binary search narrows toward: the smallest index where nums[mid] is at least target, discarding the left half whenever nums[mid] is still too small.  
>   
> The core idea: standard binary search for the first index satisfying a monotonic condition.

Binary search with lo starting at 0 and hi starting at nums.length. At each step, if nums[mid] is less than target, the answer must be to the right, so move lo past mid; otherwise, mid could be the answer, so keep it in range and move hi to mid. Stop when lo and hi meet.

---

## 9. Optimized Solution

### Dry run for nums = [1,3,5,6], target = 5

| lo | hi | mid | nums[mid] vs target | Action |
|---|---|---|---|---|
| 0 | 4 | 2 (value 5) | 5 >= 5 | hi = 2 |
| 0 | 2 | 1 (value 3) | 3 < 5 | lo = 2, loop ends |

![](../images/search-insert-position/1785402071911-32689449.png)

*Optimized flow: binary search for the first index at least target*

**python**

```python
def search_insert(nums, target):
    lo, hi = 0, len(nums)
    while lo < hi:
        mid = (lo + hi) // 2
        if nums[mid] < target:
            lo = mid + 1               # answer is further right
        else:
            hi = mid                    # mid could be the answer
    return lo
```

**java**

```java
public class Main {
    static int searchInsert(int[] nums, int target) {
        int lo = 0, hi = nums.length;
        while (lo < hi) {
            int mid = (lo + hi) / 2;
            if (nums[mid] < target) {
                lo = mid + 1;             // answer is further right
            } else {
                hi = mid;                  // mid could be the answer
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

int searchInsert(vector<int>& nums, int target) {
    int lo = 0, hi = nums.size();
    while (lo < hi) {
        int mid = (lo + hi) / 2;
        if (nums[mid] < target) {
            lo = mid + 1;                  // answer is further right
        } else {
            hi = mid;                       // mid could be the answer
        }
    }
    return lo;
}
```

### Why This Works

Since nums is sorted, "nums[i] is at least target" is false for every index before some point and true from that point onward. Binary search narrows in on exactly that boundary, discarding half the remaining range at every step, and converges on the first qualifying index.

> **Time and Space Complexity**
> 
> **Time:** O(log n).  
> **Space:** O(1).

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (linear scan) | O(n) | O(1) | Correct, but ignores the sorted order. |
| Optimized (binary search) | O(log n) | O(1) | The expected answer. |

---

## 11. Key Takeaways

This problem is a direct introduction to binary searching for "the first index satisfying a condition," rather than only searching for an exact match, a pattern that generalizes to many other binary search problems.

### Common Mistakes

- Only handling the case where target is found, forgetting the array could need target inserted anywhere from index 0 to nums.length.
- Using hi = nums.length minus 1 instead of nums.length, which can make it awkward to represent "insert at the very end."

### Edge Cases

| Case | Expected Behavior |
|---|---|
| target smaller than every element | Returns 0. |
| target larger than every element | Returns nums.length. |

### Interview Tips

Framing the problem as "find the first index where nums[i] is at least target" up front, rather than treating found and not-found as separate cases, leads to a cleaner binary search.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"what if the target is not in the array"**, think: the answer is still just the first index where nums[i] is at least target.

### Interview Follow-up Questions

- How would this change if nums allowed duplicate values?
- How does this same "first index satisfying a condition" binary search generalize to other problems?

### Pattern Connections

- Any "binary search for the boundary of a condition" problem, a very common binary search variant.

> **Complexity Summary**
> 
> The brute force runs in O(n) time; the optimized binary search runs in O(log n) time. Both use O(1) space.

---

## 12. Final Summary

- **Pattern:** binary search for the first index satisfying a monotonic condition.
- **Core Idea:** the insertion point is always the first index where nums[i] is at least target, found directly with binary search.
- **Time:** O(n) for the brute force, O(log n) for the optimized binary search.
- **Space:** O(1) for both.
- **Most Important Observation:** found and not-found cases do not need separate handling; both reduce to the same "first index at least target" search.
- **Interview Difficulty:** a foundational binary search problem.
- **One line memory trick:** binary search for the first index at least target.

---

# Practice in the code editor

## Problem

Given a sorted array of distinct integers nums and a target value target, return the index if the target is found. If not, return the index where it would be if it were inserted in order.

Indices are 0-based and nums is sorted in strictly increasing order. If target equals an element of nums, return the index of that element (it is unique because all values are distinct). Otherwise return the position at which target would have to be inserted so that the array stays sorted, which is the number of elements smaller than target. In particular, if target is smaller than every element the answer is 0, and if it is larger than every element the answer is nums.length, the position just after the last element.

You must write an algorithm with O(log n) runtime complexity.

Input format: The first line contains two integers n and target separated by a space, where n is the length of nums. The second line contains the n elements of nums in increasing order, separated by single spaces.

Output format: Print a single integer: the index of target in nums if it is present, otherwise the index where target would be inserted to keep nums sorted.

## Examples

**Example 1**

```
Input:  nums = [1,3,5,6], target = 5
Output: 2
```

5 is present in nums at index 2, so the answer is 2.
**Example 2**

```
Input:  nums = [1,3,5,6], target = 2
Output: 1
```

2 is not present. It is larger than 1 and smaller than 3, so it would be inserted between them, at index 1.
**Example 3**

```
Input:  nums = [1,3,5,6], target = 7
Output: 4
```

7 is larger than every element, so it would be inserted after the last element, at index 4 (the length of the array).

## Constraints

- `1 <= nums.length <= 10^4`
- `-10^4 <= nums[i] <= 10^4`
- `nums contains distinct values sorted in ascending order`
- `-10^4 <= target <= 10^4`

## Hints

<details><summary>Hint 1</summary>

The answer is always the first index where nums[i] is at least target.

</details>

<details><summary>Hint 2</summary>

Binary search for that boundary directly.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n, target;
    cin >> n >> target;
    vector<int> nums(n);
    for (int i = 0; i < n; i++) cin >> nums[i];

    // Write your solution here.
    // Print the index of target, or where it would be inserted.

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int n = sc.nextInt(), target = sc.nextInt();
        int[] nums = new int[n];
        for (int i = 0; i < n; i++) nums[i] = sc.nextInt();

        // Write your solution here.
        // Print the index of target, or where it would be inserted.
    }
}

```

**python**

```python
def main():
    n, target = map(int, input().split())
    nums = list(map(int, input().split()))

    # Write your solution here.
    # Print the index of target, or where it would be inserted.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const [n, target] = data[0].split(/\s+/).map(Number);
const nums = data[1].split(/\s+/).map(Number);

// Write your solution here.
// Print the index of target, or where it would be inserted.

```

## Sample test cases

**Test 1**

Input:

```
4 5
1 3 5 6
```

Expected output:

```
2
```
**Test 2**

Input:

```
4 2
1 3 5 6
```

Expected output:

```
1
```

