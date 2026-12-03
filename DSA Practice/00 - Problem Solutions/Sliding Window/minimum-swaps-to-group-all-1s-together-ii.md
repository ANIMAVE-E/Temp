# Minimum Swaps to Group All 1's Together II

Difficulty: **Advanced** · Level 3 · 10 min read · Tags: sliding-window, array · Category: Sliding Window

> Brute force to optimized: recounting zeros from scratch for every wraparound window versus a fixed-size sliding window with modulo-wrapped indices.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/minimum-swaps-to-group-all-1s-together-ii  
Code editor: https://algorithmxlr8.io/solve-dsa/minimum-swaps-to-group-all-1s-together-ii

## 1. Problem Statement

**Problem Summary:** Given a CIRCULAR binary array nums (the last element is considered adjacent to the first), return the minimum number of swaps required to group all the 1s present in the array together, in any single contiguous block, allowing that block to wrap around the end of the array.

![](../images/minimum-swaps-to-group-all-1s-together-ii/1785400553110-163922295.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | nums, a CIRCULAR binary array |
| Output | The minimum number of swaps needed to group every 1 into one contiguous (possibly wraparound) block |
| Goal | Find this while correctly accounting for windows that wrap past the end of the array |
| Constraints | 1 <= nums.length <= 100000; nums[i] is 0 or 1 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| The array is explicitly circular | A fixed-size sliding window whose indices must be taken modulo n, allowing wraparound |
| Otherwise identical to grouping 1s together in a straight line | The exact same "minimize zeros in a fixed-size window" reduction, just over a circular index space |

---

## 3. Understand the Problem

This is the same reduction as the non-circular version: count k, the total number of 1s, and find the window of size k with the fewest zeros, that zero count is the minimum swaps needed. The only difference is that a window of size k is now allowed to wrap around from the end of the array back to the start.

> **Analogy: Grouping Beads Around a Circular Necklace**
> 
> Picture beads of two colors threaded onto a circular necklace, rather than a straight strand. Grouping all the beads of one color together still means finding the best-positioned arc of a fixed length, except now that arc is allowed to pass through the point where the necklace loops back on itself.

![](../images/minimum-swaps-to-group-all-1s-together-ii/1785400554842-219513547.png)

*The array is circular: a window can wrap from the last index back to the first*

---

## 4. Understand with Examples

### Example: nums = [0,1,0,1,1,0,0]

There are 3 ones. Considering windows that may wrap around, the best one needs only 1 swap.

### Example: nums = [1,1,0,0,1]

There are 3 ones. The wraparound window covering indices 4, 0, 1 is [1,1,1], already all ones, needing 0 swaps.

### Edge case: the array is entirely 1s or entirely 0s

When there are no 1s, or every element is already 1, 0 swaps are needed, exactly as in the non-circular version.

---

## 5. How Should We Think?

Before treating this as a brand new problem, notice it is exactly the linear "group all 1s together" problem, with the array indices now wrapping using modulo arithmetic.

> 💡 **Building the Intuition**
> 
> Observation 1: The reduction from before still applies exactly: the eventual grouped block has a fixed size, k, the total count of 1s, and the swaps needed for a candidate block equal its zero count.  
>   
> Observation 2: The only change is which windows of size k are possible, a window may now start anywhere from index 0 to index n minus 1 and wrap around past index n minus 1 back to index 0.  
>   
> Observation 3: Using index modulo n for every position inside a window automatically handles the wraparound without any special-casing.  
>   
> Observation 4: The same sliding-window technique still applies, just with modulo arithmetic on the indices as the window slides.

This leads to the same fixed-size sliding window as the linear version, but with every index taken modulo n so the window can wrap around the end of the array.

---

## 6. Brute Force Solution

Count the total ones k, then for every possible window start (0 through n minus 1), count the zeros in that window directly, using modulo n to wrap indices past the end.

### Step by step algorithm

- Count k, the total number of 1s in nums.
- For every starting index i from 0 to n minus 1, examine the k positions starting at i, wrapping each index modulo n.
- Count the zeros in that window directly.
- Track the minimum zero count seen across every starting position.

![](../images/minimum-swaps-to-group-all-1s-together-ii/1785400556285-696655588.png)

*Brute force flow: recount zeros from scratch for every window, wrapping with modulo n*

**python**

```python
def min_swaps(nums):
    n = len(nums)
    k = sum(nums)
    if k == 0 or k == n:
        return 0
    best = float('inf')
    for start in range(n):
        zeros = 0
        for offset in range(k):
            if nums[(start + offset) % n] == 0:      # wrap the index using modulo n
                zeros += 1
        best = min(best, zeros)
    return best
```

**java**

```java
public class Main {
    static int minSwaps(int[] nums) {
        int n = nums.length, k = 0;
        for (int x : nums) k += x;
        if (k == 0 || k == n) return 0;
        int best = Integer.MAX_VALUE;
        for (int start = 0; start < n; start++) {
            int zeros = 0;
            for (int offset = 0; offset < k; offset++) {
                if (nums[(start + offset) % n] == 0) zeros++;   // wrap the index using modulo n
            }
            best = Math.min(best, zeros);
        }
        return best;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int minSwaps(vector<int>& nums) {
    int n = nums.size(), k = 0;
    for (int x : nums) k += x;
    if (k == 0 || k == n) return 0;
    int best = INT_MAX;
    for (int start = 0; start < n; start++) {
        int zeros = 0;
        for (int offset = 0; offset < k; offset++) {
            if (nums[(start + offset) % n] == 0) zeros++;        // wrap the index using modulo n
        }
        best = min(best, zeros);
    }
    return best;
}
```

### Why the code is written this way

- Every window position is checked independently, with the modulo operation handling wraparound directly in the index calculation.
- No memory is carried between different starting positions.

---

## 7. Analyze the Brute Force

### Dry run for nums = [1,1,0,0,1] (k = 3)

| Window start | Indices used | Zeros |
|---|---|---|
| 0 | 0,1,2 | 1 |
| 3 | 3,4,0 (wraps) | 1 |
| 4 | 4,0,1 (wraps) | 0 |

> **Time and Space Complexity**
> 
> **Time:** O(n times k), recounting k elements for each of n possible window starts.  
> **Space:** O(1).

**Limitation:** just like the linear version, neighboring windows overlap almost entirely, and the wraparound handling does not change that redundancy.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why recounting is still wasteful here: the circular structure does not change the fact that sliding the window by one position only swaps out one element for one new element.  
>   
> What changes from the linear version: the "entering" and "leaving" indices must be computed with modulo n, so they correctly wrap past the end of the array.  
>   
> The core idea: count the first window once, then slide n minus 1 more times, each time adjusting the zero count by exactly the entering and leaving elements, using modulo arithmetic for their positions.

Count the zeros in the window starting at index 0 directly. Then slide the window start forward n minus 1 more times; at each step, the index leaving the window is (start minus 1), and the index entering is (start plus k minus 1) taken modulo n. Adjust the zero count by those two elements and track the minimum.

---

## 9. Optimized Solution

### Dry run for nums = [1,1,0,0,1] (k = 3)

| Window start | Leaving index | Entering index (mod n) | Zero count |
|---|---|---|---|
| 0 (initial) | - | - | 1 (window [1,1,0]) |
| 1 | 0 (value 1, no change) | 3 (value 0, +1) | 2 |
| 2 | 1 (value 1, no change) | 4 (value 1, no change) | 2 |
| 3 | 2 (value 0, -1) | 0 (value 1, no change) | 1 |
| 4 | 3 (value 0, -1) | 1 (value 1, no change) | 0 |

![](../images/minimum-swaps-to-group-all-1s-together-ii/1785400557699-312237593.png)

*Optimized flow: same sliding window as the linear version, indices wrapped with modulo n*

**python**

```python
def min_swaps(nums):
    n = len(nums)
    k = sum(nums)
    if k == 0 or k == n:
        return 0
    zeros = sum(1 for i in range(k) if nums[i] == 0)   # first window, counted once
    best = zeros
    for start in range(1, n):
        leaving = start - 1
        entering = (start + k - 1) % n                    # wrap using modulo n
        if nums[leaving] == 0:
            zeros -= 1
        if nums[entering] == 0:
            zeros += 1
        best = min(best, zeros)
    return best
```

**java**

```java
public class Main {
    static int minSwaps(int[] nums) {
        int n = nums.length, k = 0;
        for (int x : nums) k += x;
        if (k == 0 || k == n) return 0;
        int zeros = 0;
        for (int i = 0; i < k; i++) if (nums[i] == 0) zeros++;   // first window, counted once
        int best = zeros;
        for (int start = 1; start < n; start++) {
            int leaving = start - 1;
            int entering = (start + k - 1) % n;                    // wrap using modulo n
            if (nums[leaving] == 0) zeros--;
            if (nums[entering] == 0) zeros++;
            best = Math.min(best, zeros);
        }
        return best;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int minSwaps(vector<int>& nums) {
    int n = nums.size(), k = 0;
    for (int x : nums) k += x;
    if (k == 0 || k == n) return 0;
    int zeros = 0;
    for (int i = 0; i < k; i++) if (nums[i] == 0) zeros++;    // first window, counted once
    int best = zeros;
    for (int start = 1; start < n; start++) {
        int leaving = start - 1;
        int entering = (start + k - 1) % n;                     // wrap using modulo n
        if (nums[leaving] == 0) zeros--;
        if (nums[entering] == 0) zeros++;
        best = min(best, zeros);
    }
    return best;
}
```

### Why This Works

The circular structure does not change how much a window differs from its neighbor, still exactly one leaving element and one entering element, it only changes how their positions are computed. Using modulo n for both the leaving and entering indices correctly reproduces every window, including those that wrap past the end of the array, while still adjusting the zero count in O(1) per step.

> **Time and Space Complexity**
> 
> **Time:** O(n), one pass across all n possible window starts.  
> **Space:** O(1).

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (recount every window, modulo indices) | O(n times k) | O(1) | Correct, but repeats shared work across overlapping windows. |
| Optimized (fixed-size sliding window, modulo indices) | O(n) | O(1) | The expected answer, identical technique to the linear version. |

---

## 11. Key Takeaways

This problem is the linear "group all 1s together" problem with one added twist: indices wrap around using modulo n, allowing the grouped block to straddle the end of the array. The core sliding-window technique, and its O(1) per-step update, carries over unchanged.

### Common Mistakes

- Forgetting to use modulo n when computing the entering or leaving index, which would miss valid wraparound windows.
- Treating this as a fundamentally different problem instead of recognizing it as the same reduction with circular indices.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| All zeros or all ones | 0 swaps, exactly as in the linear version. |
| The best window straddles the end of the array | Correctly found only because indices are wrapped with modulo n. |

### Interview Tips

Explicitly noting that this is the same reduction as the non-circular version, with only the index arithmetic changed to modulo n, shows the connection between the two problems has been recognized rather than solved from scratch.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"how does the circular array change your approach"**, think: the same fixed-size window and swap-equals-zero-count reduction still apply, just with indices taken modulo n.

### Interview Follow-up Questions

- How would you adapt this solution if the array were doubly circular, or represented as a circular linked structure instead of an array?
- Why does taking indices modulo n correctly reproduce every valid wraparound window without missing any?

### Pattern Connections

- Minimum Swaps to Group All 1's Together, the non-circular version of this exact problem.
- Any circular-array sliding window problem, where modulo arithmetic on indices is the standard way to handle wraparound.

> **Complexity Summary**
> 
> The brute force runs in O(n times k) time; the optimized sliding window runs in O(n) time. Both use O(1) space.

---

## 12. Final Summary

- **Pattern:** the same fixed-size sliding window as the linear version, with indices wrapped using modulo n to allow the block to straddle the end of the array.
- **Core Idea:** the minimum swap count for a candidate block still equals its zero count; only the definition of which windows are possible changes, to include wraparound ones.
- **Time:** O(n times k) for the brute force, O(n) for the optimized sliding window.
- **Space:** O(1) for both.
- **Most Important Observation:** a circular array only changes how window indices are computed (modulo n), not the underlying reduction or technique.
- **Interview Difficulty:** straightforward once the connection to the non-circular version is recognized; the modulo arithmetic is the only new detail.
- **One line memory trick:** same window, same reduction, just wrap the indices with modulo n.

---

# Practice in the code editor

## Problem

A swap is defined as taking two distinct positions in an array and swapping the values in them.

A circular array is defined as an array where we consider the first element and the last element to be adjacent.

Given a binary circular array nums, return the minimum number of swaps required to group all 1's present in the array together at any location.

The two swapped positions do not need to be adjacent. Because the array is circular, a group of 1's may wrap around from the end of the array to its start. For example, in [1,1,0,0,1] the 1's at indices 4, 0 and 1 are already together.

If the array contains k ones, the final group occupies k consecutive positions of the circle, and each 0 inside that stretch must be swapped with a 1 from outside it. The answer is therefore the smallest number of 0's in any circular window of length k. If the array has no 1's, or every element is 1, no swap is needed and the answer is 0.

Input format: The first line contains an integer n, the length of nums. The second line contains n space-separated values, each 0 or 1.

Output format: Print a single integer: the minimum number of swaps needed to group all the 1's together in the circular array.

## Examples

**Example 1**

```
Input:  nums = [0,1,0,1,1,0,0]
Output: 1
```

Here are a few of the ways to group all the 1's together: [0,0,1,1,1,0,0] using 1 swap, [0,1,1,1,0,0,0] using 1 swap, and [1,1,0,0,0,0,1] using 2 swaps (using the circular property of the array). There is no way to group all 1's together with 0 swaps, so the minimum is 1.
**Example 2**

```
Input:  nums = [0,1,1,1,0,0,1,1,0]
Output: 2
```

Here are a few of the ways to group all the 1's together: [1,1,1,0,0,0,0,1,1] using 2 swaps (using the circular property of the array) and [1,1,1,1,1,0,0,0,0] using 2 swaps. There is no way to group all 1's together with 0 or 1 swaps, so the minimum is 2.
**Example 3**

```
Input:  nums = [1,1,0,0,1]
Output: 0
```

All the 1's are already grouped together due to the circular property of the array: indices 4, 0 and 1 are consecutive on the circle. Thus no swap is needed.

## Constraints

- `1 <= nums.length <= 10^5`
- `nums[i] is either 0 or 1`

## Hints

<details><summary>Hint 1</summary>

This is exactly Minimum Swaps to Group All 1's Together, except the array is circular, so a valid grouped window could wrap from the end back to the start.

</details>

<details><summary>Hint 2</summary>

Doubling the array (nums + nums) turns every circular window into an ordinary contiguous window.

</details>

<details><summary>Hint 3</summary>

Slide a fixed-size window of size totalOnes through the doubled array's first n+1 starting positions, tracking the maximum ones count, then subtract from totalOnes.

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
    // Print the minimum number of swaps needed to group all the 1s in the
    // circular array nums together into one contiguous circular stretch.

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
        // Print the minimum number of swaps needed to group all the 1s in the
        // circular array nums together into one contiguous circular stretch.
    }
}

```

**python**

```python
def main():
    n = int(input())
    nums = list(map(int, input().split()))

    # Write your solution here.
    # Print the minimum number of swaps needed to group all the 1s in the
    # circular array nums together into one contiguous circular stretch.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data_ = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(data_[0]);
const nums = data_[1].split(' ').map(Number);

// Write your solution here.
// Print the minimum number of swaps needed to group all the 1s in the
// circular array nums together into one contiguous circular stretch.

```

## Sample test cases

**Test 1**

Input:

```
7
0 1 0 1 1 0 0
```

Expected output:

```
1
```
**Test 2**

Input:

```
9
0 1 1 1 0 0 1 1 0
```

Expected output:

```
2
```
**Test 3**

Input:

```
5
1 1 0 0 1
```

Expected output:

```
0
```

