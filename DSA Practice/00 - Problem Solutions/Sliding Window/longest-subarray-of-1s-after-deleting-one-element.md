# Longest Subarray of 1's After Deleting One Element

Difficulty: **Intermediate** · Level 2 · 9 min read · Tags: sliding-window, array · Category: Sliding Window

> Brute force to optimized: checking every subarray's zero count directly versus a variable-size sliding window that allows at most one zero.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/longest-subarray-of-1s-after-deleting-one-element  
Code editor: https://algorithmxlr8.io/solve-dsa/longest-subarray-of-1s-after-deleting-one-element

## 1. Problem Statement

**Problem Summary:** Given a binary array nums, delete exactly one element from it, and return the size of the longest contiguous subarray containing only 1s in the result. If no such subarray exists after the deletion, return 0.

![](../images/longest-subarray-of-1s-after-deleting-one-element/1785400473729-71234823.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | nums, a binary array |
| Output | The length of the longest run of 1s achievable after deleting exactly one element |
| Goal | Find the best deletion without literally trying every possible one |
| Constraints | 1 <= nums.length <= 100000; nums[i] is 0 or 1 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| A window is allowed at most one "bad" element (a 0), since it will be deleted | A variable-size sliding window allowing at most one zero |
| Exactly one element must always be deleted, even if the window is already all 1s | The answer is always window length minus 1, never the raw window length |

---

## 3. Understand the Problem

Find a contiguous window of nums that contains at most one 0. Deleting that one 0 (or, if the window is already all 1s, deleting any one of its 1s, since exactly one deletion is required) leaves a run of all 1s whose length is the window's length minus 1. Maximize that value over every possible window.

> **Analogy: Removing One Weak Link From the Longest Possible Chain**
> 
> Picture a chain of links, some strong (1) and some weak (0), and being required to remove exactly one link. The best result comes from finding the longest stretch of chain containing at most one weak link, removing that single weak link (or any link, if the stretch is already all strong), and keeping the rest.

![](../images/longest-subarray-of-1s-after-deleting-one-element/1785400475525-458276479.png)

*A window with at most one zero; deleting it leaves window length minus 1 ones*

---

## 4. Understand with Examples

### Example: nums = [1,1,0,1]

Deleting the single 0 leaves [1,1,1], a run of length 3.

### Example: nums = [0,1,1,1,0,1,1,0,1]

Deleting the 0 at index 4 leaves the subarray [1,1,1,_,1,1] effectively joining into a run of length 5 around it.

### Edge case: nums = [1,1,1] (no zeros at all)

Even though the whole array is already 1s, exactly one element must still be deleted, leaving a run of length 2, not 3.

---

## 5. How Should We Think?

Before checking every possible subarray directly, notice this is exactly a "longest window with at most one bad element" problem, with one extra twist at the end.

> 💡 **Building the Intuition**
> 
> Observation 1: Any window containing at most one 0 can be turned into an all-1s run by deleting that one 0.  
>   
> Observation 2: If a window contains zero 0s already, exactly one deletion is still required by the problem, so one of its 1s must go, leaving window length minus 1.  
>   
> Observation 3: A window with more than one 0 cannot be fixed with only one deletion, so any valid window must expand while keeping its zero count at 1 or fewer.  
>   
> Observation 4: A classic two-pointer sliding window, expanding the right edge and shrinking the left edge whenever the zero count exceeds 1, finds the longest such window in one pass.

This leads to a variable-size sliding window allowing at most one zero, with the final answer always being the best window length found, minus 1, to account for the mandatory single deletion.

---

## 6. Brute Force Solution

Check every possible subarray directly, and among those containing at most one 0, track the maximum length minus 1.

### Step by step algorithm

- For every starting index i and ending index j (i at most j), count the zeros in nums[i..j] directly.
- If that count is 0 or 1, the subarray can become all 1s after one deletion, so consider its length minus 1.
- Track the maximum such value across every subarray.

![](../images/longest-subarray-of-1s-after-deleting-one-element/1785400477077-810561378.png)

*Brute force flow: check every subarray directly for its zero count*

**python**

```python
def longest_subarray(nums):
    n = len(nums)
    best = 0
    for i in range(n):
        zeros = 0
        for j in range(i, n):
            if nums[j] == 0:
                zeros += 1
            if zeros <= 1:                          # recheck the whole subarray's zero count
                best = max(best, j - i + 1 - 1)
    return best
```

**java**

```java
public class Main {
    static int longestSubarray(int[] nums) {
        int n = nums.length, best = 0;
        for (int i = 0; i < n; i++) {
            int zeros = 0;
            for (int j = i; j < n; j++) {
                if (nums[j] == 0) zeros++;
                if (zeros <= 1) best = Math.max(best, j - i + 1 - 1);  // recheck the whole subarray
            }
        }
        return best;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int longestSubarray(vector<int>& nums) {
    int n = nums.size(), best = 0;
    for (int i = 0; i < n; i++) {
        int zeros = 0;
        for (int j = i; j < n; j++) {
            if (nums[j] == 0) zeros++;
            if (zeros <= 1) best = max(best, j - i + 1 - 1);       // recheck the whole subarray
        }
    }
    return best;
}
```

### Why the code is written this way

- Every starting index restarts its own zero count and extends j outward, re-deriving the zero count for every ending position from that start.
- The moment the zero count exceeds 1 for a given start, no larger j from that same start needs checking, but every start is still tried independently.

---

## 7. Analyze the Brute Force

### Dry run for nums = [1,1,0,1]

| Start i | Best j found | Length minus 1 |
|---|---|---|
| 0 | 3 (zeros = 1 across [1,1,0,1]) | 3 |
| 1 | 3 (zeros = 1 across [1,0,1]) | 2 |

> **Time and Space Complexity**
> 
> **Time:** O(n squared), every pair of start and end indices is examined.  
> **Space:** O(1).

**Limitation:** restarting the zero count from every possible starting index repeats work that a single expanding-and-shrinking window could share across all starting points.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why restarting from every index is wasteful: as the window's right edge grows, only the left edge needs to move forward when the zero count becomes too large, it never needs to jump backward.  
>   
> What is the shrinking rule: whenever the window holds more than one zero, move the left edge forward, decrementing the zero count whenever the element leaving the window was itself a zero, until the count is back to at most 1.  
>   
> The core idea: expand the right edge one step at a time, shrink the left edge only when needed to maintain at most one zero, and track window length minus 1 at every step.

Expand a right pointer across the array, incrementing a zero counter whenever a 0 is included. Whenever that counter exceeds 1, advance a left pointer, decrementing the counter whenever the element leaving is a 0, until the counter is back to at most 1. At every step, record the current window length minus 1 as a candidate answer.

---

## 9. Optimized Solution

### Dry run for nums = [0,1,1,1,0,1,1,0,1]

| right | Zero count | Action | Best so far (length minus 1) |
|---|---|---|---|
| 0 (value 0) | 1 | window is [0] | 0 |
| 1..3 (values 1,1,1) | 1 | window grows to [0,1,1,1] | 3 |
| 4 (value 0) | 2 | shrink left past the first 0 | 3 (window now [1,1,1,0]) |
| 5..6 (values 1,1) | 1 | window grows to [1,1,1,0,1,1] | 5 |

![](../images/longest-subarray-of-1s-after-deleting-one-element/1785400478673-299964423.png)

*Optimized flow: expand right, shrink left only when the zero count exceeds one*

**python**

```python
def longest_subarray(nums):
    left, zeros, best = 0, 0, 0
    for right in range(len(nums)):
        if nums[right] == 0:
            zeros += 1
        while zeros > 1:                      # shrink until at most one zero remains
            if nums[left] == 0:
                zeros -= 1
            left += 1
        best = max(best, right - left + 1 - 1)  # minus 1 for the mandatory deletion
    return best
```

**java**

```java
public class Main {
    static int longestSubarray(int[] nums) {
        int left = 0, zeros = 0, best = 0;
        for (int right = 0; right < nums.length; right++) {
            if (nums[right] == 0) zeros++;
            while (zeros > 1) {                    // shrink until at most one zero remains
                if (nums[left] == 0) zeros--;
                left++;
            }
            best = Math.max(best, right - left + 1 - 1);  // minus 1 for the mandatory deletion
        }
        return best;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int longestSubarray(vector<int>& nums) {
    int left = 0, zeros = 0, best = 0;
    for (int right = 0; right < (int)nums.size(); right++) {
        if (nums[right] == 0) zeros++;
        while (zeros > 1) {                        // shrink until at most one zero remains
            if (nums[left] == 0) zeros--;
            left++;
        }
        best = max(best, right - left + 1 - 1);      // minus 1 for the mandatory deletion
    }
    return best;
}
```

### Why This Works

Both the left and right pointers only ever move forward, never backward, so the window is adjusted in amortized O(1) per step. Since the window always holds at most one zero by the time its length is recorded, that single zero (or a single 1, if the window has none) accounts for exactly the one mandatory deletion, making window length minus 1 the correct candidate at every step.

> **Time and Space Complexity**
> 
> **Time:** O(n), since both pointers together traverse the array at most twice.  
> **Space:** O(1).

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (every subarray, zero count from scratch) | O(n squared) | O(1) | Correct, but repeats overlapping work across starting points. |
| Optimized (variable-size sliding window, at most one zero) | O(n) | O(1) | The expected answer, a genuine complexity class improvement. |

---

## 11. Key Takeaways

This is the classic "longest subarray with at most one bad element" sliding window, with one small twist: the answer is always window length minus 1, since exactly one deletion is mandatory even when the window is already all 1s.

### Common Mistakes

- Forgetting to subtract 1 from the window length, since a deletion is always mandatory, even for an all-1s window.
- Shrinking the window as soon as any zero is seen, instead of only when the zero count exceeds 1.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| nums is all 1s | The answer is nums.length minus 1, since one 1 must still be deleted. |
| nums is all 0s | The answer is 0, no run of 1s survives. |

### Interview Tips

Explicitly stating the "minus 1 for the mandatory deletion" rule up front, and confirming it applies even to an all-1s window, heads off the most common bug in this problem.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"what if the array has no zeros at all"**, think: exactly one deletion is still required, so the answer is window length minus 1, not the raw length.

### Interview Follow-up Questions

- How would this generalize to allowing up to k deletions instead of exactly one?
- Why do both pointers only ever need to move forward, never backward, across the whole pass?

### Pattern Connections

- The "longest subarray with at most k bad elements" family of sliding window problems.
- Minimum Swaps to Group All 1's Together, which uses a related but fixed-size window instead of a variable one.

> **Complexity Summary**
> 
> The brute force runs in O(n squared) time; the optimized sliding window runs in O(n) time. Both use O(1) space.

---

## 12. Final Summary

- **Pattern:** variable-size sliding window allowing at most one "bad" element (a zero).
- **Core Idea:** expand the window while at most one zero is present, shrink from the left only when a second zero appears, and the answer is always window length minus 1.
- **Time:** O(n squared) for the brute force, O(n) for the optimized sliding window.
- **Space:** O(1) for both.
- **Most Important Observation:** exactly one deletion is mandatory, so the answer is never the raw window length, always length minus 1.
- **Interview Difficulty:** a standard sliding window, made slightly trickier by the mandatory-deletion edge case.
- **One line memory trick:** longest window with at most one zero, minus one for the deletion you must always make.

---

# Practice in the code editor

## Problem

Given a binary array nums, you should delete one element from it.

Return the size of the longest non-empty subarray containing only 1's in the resulting array. Return 0 if there is no such subarray.

Deleting exactly one element is mandatory, even if the array has no 0 at all. So an array made only of 1's of length n gives n - 1. Deleting a 0 that sits between two blocks of 1's joins them into one block.

Input format: The first line contains n, the length of nums. The second line contains the n values of nums (each 0 or 1) separated by spaces.

Output format: Print a single integer, the size of the longest subarray of 1's after deleting one element.

## Examples

**Example 1**

```
Input:  nums = [1,1,0,1,1,1]
Output: 5
```

After deleting the number in position 2, [1,1,1,1,1] contains 5 numbers with value of 1's.
**Example 2**

```
Input:  nums = [0,1,1,1,0,1,1,0,1]
Output: 5
```

After deleting the number in position 4, [0,1,1,1,1,1,0,1] has a longest subarray of 1's of length 5, namely [1,1,1,1,1].
**Example 3**

```
Input:  nums = [1,1,1]
Output: 2
```

You must delete one element, so only two 1's can remain together.

## Constraints

- `1 <= nums.length <= 10^5`
- `nums[i] is either 0 or 1`

## Hints

<details><summary>Hint 1</summary>

This is nearly identical to Max Consecutive Ones III with a flip budget of k=1, except the deletion must actually happen, even if the window is entirely 1s.

</details>

<details><summary>Hint 2</summary>

Grow a window from the right, tolerating at most 1 zero; whenever a second zero appears, shrink from the left until at most 1 remains.

</details>

<details><summary>Hint 3</summary>

The achievable run length after deletion is always (window length - 1), so track the maximum of (right - left) directly.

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
    // Print the length of the longest run of consecutive 1s achievable
    // after deleting exactly one element from nums.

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
        // Print the length of the longest run of consecutive 1s achievable
        // after deleting exactly one element from nums.
    }
}

```

**python**

```python
def main():
    n = int(input())
    nums = list(map(int, input().split()))

    # Write your solution here.
    # Print the length of the longest run of consecutive 1s achievable
    # after deleting exactly one element from nums.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(data[0]);
const nums = data[1].split(' ').map(Number);

// Write your solution here.
// Print the length of the longest run of consecutive 1s achievable
// after deleting exactly one element from nums.

```

## Sample test cases

**Test 1**

Input:

```
6
1 1 0 1 1 1
```

Expected output:

```
5
```
**Test 2**

Input:

```
9
0 1 1 1 0 1 1 0 1
```

Expected output:

```
5
```
**Test 3**

Input:

```
3
1 1 1
```

Expected output:

```
2
```

