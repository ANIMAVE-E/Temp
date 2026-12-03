# Number of Zero-Filled Subarrays

Difficulty: **Intermediate** · Level 2 · 5 min read · Tags: arrays, math, counting · Category: Arrays

> Brute force to optimized: extending a run of zeros from every starting index versus one pass that adds the current run length at each zero.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/number-of-zero-filled-subarrays  
Code editor: https://algorithmxlr8.io/solve-dsa/number-of-zero-filled-subarrays

## 1. Problem Statement

**Problem Summary:** Count the contiguous subarrays of nums in which every element is 0.

| Aspect | Detail |
|---|---|
| Input | An integer array nums |
| Output | The number of all zero subarrays |
| Key Insight | A zero at the end of a run of length r ends exactly r all zero subarrays |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| Count subarrays with a property that holds on contiguous runs | Group into runs or count by right endpoint |
| Length up to 10^5 | Need a single pass |
| Answer can reach about 5 * 10^9 | Use a 64 bit counter |

---

## 3. Understand the Problem

A subarray filled with 0 cannot cross a nonzero value, so it lives inside one maximal block of consecutive zeros. A block of length k has k subarrays of length 1, k - 1 of length 2, and so on, k * (k + 1) / 2 in total. Adding this over all blocks gives the answer. An even simpler way to count: look at each subarray by its last element.

> **Analogy: Counting Train Cars**
> 
> Picture a train where empty cars are zeros. Standing at an empty car, the groups of consecutive empty cars that end right here are: just this car, this car plus the one before, and so on back to the last full car. If you are the third empty car in a row, three such groups end at you.

---

## 4. Understand with Examples

### Example: nums = [1,3,0,0,2,0,0,4]

Two blocks of 2 zeros, each giving 2 * 3 / 2 = 3 subarrays. Total 6.

### Example: nums = [0,0,0,2,0,0]

A block of 3 gives 6 and a block of 2 gives 3. Total 9.

---

## 5. How Should We Think?

> 💡 **Building the Intuition**
> 
> Observation 1: Every zero-filled subarray ends at some zero.  
>   
> Observation 2: If the zero at index i is the r-th zero of its current run, exactly r zero-filled subarrays end at index i.  
>   
> Observation 3: A nonzero value resets the run to 0.

So one pass is enough: keep the current run length, increase it at every zero and add it to the total, and reset it at every nonzero.

---

## 6. Brute Force Solution

For every starting index i, walk right while the values are zero, counting one subarray for each step. Stop at the first nonzero value or the end of the array.

**python**

```python
def zero_filled_subarray(nums):
    count = 0
    n = len(nums)
    for i in range(n):
        j = i
        while j < n and nums[j] == 0:
            count += 1
            j += 1
    return count
```

**java**

```java
class Solution {
    public long zeroFilledSubarray(int[] nums) {
        long count = 0;
        int n = nums.length;
        for (int i = 0; i < n; i++) {
            int j = i;
            while (j < n && nums[j] == 0) {
                count++;
                j++;
            }
        }
        return count;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Solution {
public:
    long long zeroFilledSubarray(vector<int>& nums) {
        long long count = 0;
        int n = nums.size();
        for (int i = 0; i < n; i++) {
            int j = i;
            while (j < n && nums[j] == 0) {
                count++;
                j++;
            }
        }
        return count;
    }
};
```

### Why the code is written this way

- Each step of the inner loop is one zero-filled subarray nums[i..j].
- The walk stops at the first nonzero, since any longer subarray from i would include it.
- Every subarray is counted once, by its starting index and its end.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(n^2) when the array is all zeros.  
> **Space:** O(1).

**Limitation:** an array of 10^5 zeros needs about 5 * 10^9 steps.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> The brute force counts each subarray by its start and walks forward, so long runs of zeros are walked again and again. Count by the end instead. Keep run, the number of consecutive zeros ending at the current index. At a zero, run grows by one and exactly run zero-filled subarrays end here, so add run to the answer. At a nonzero, set run back to 0. This is the same as adding k * (k + 1) / 2 per block, computed one step at a time.

One pass with a running count of consecutive zeros, adding it at every zero.

---

## 9. Optimized Solution

### Dry run for nums = [1,3,0,0,2,0,0,4]

| Index | Value | run | Added | Total |
|---|---|---|---|---|
| 0 | 1 | 0 | 0 | 0 |
| 1 | 3 | 0 | 0 | 0 |
| 2 | 0 | 1 | 1 | 1 |
| 3 | 0 | 2 | 2 | 3 |
| 4 | 2 | 0 | 0 | 3 |
| 5 | 0 | 1 | 1 | 4 |
| 6 | 0 | 2 | 2 | 6 |
| 7 | 4 | 0 | 0 | 6 |

**python**

```python
def zero_filled_subarray(nums):
    count = 0
    run = 0
    for x in nums:
        if x == 0:
            run += 1
            count += run
        else:
            run = 0
    return count
```

**java**

```java
class Solution {
    public long zeroFilledSubarray(int[] nums) {
        long count = 0;
        long run = 0;
        for (int x : nums) {
            if (x == 0) {
                run++;
                count += run;
            } else {
                run = 0;
            }
        }
        return count;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Solution {
public:
    long long zeroFilledSubarray(vector<int>& nums) {
        long long count = 0, run = 0;
        for (int x : nums) {
            if (x == 0) {
                run++;
                count += run;
            } else {
                run = 0;
            }
        }
        return count;
    }
};
```

### Why This Works

Every zero-filled subarray has a unique last index, which holds a zero. If that zero ends a run of r consecutive zeros, the subarray can start at any of those r positions and at no earlier one, so exactly r zero-filled subarrays end there. The variable run is exactly r, so adding it at every zero counts every zero-filled subarray once.

> **Time and Space Complexity**
> 
> **Time:** O(n), one pass.  
> **Space:** O(1).

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Extend from every start | O(n^2) | O(1) | Simple, too slow for long zero runs. |
| Sum k * (k + 1) / 2 per block | O(n) | O(1) | Optimal; needs care to flush the last block. |
| Add the running run length at each zero | O(n) | O(1) | Recommended: no special case at the end. |

---

## 11. Key Takeaways

To count subarrays where every element has a property, count them by their right end: the number ending at i is the length of the current run of good elements.

### Common Mistakes

- Using a 32 bit int for the answer; 10^5 zeros give about 5 * 10^9 subarrays.
- With the block formula, forgetting to add the last block when the array ends in zeros.
- Counting only the number of zeros instead of all subarrays inside each block.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| Single zero | 1. |
| No zeros | 0. |
| All zeros, length n | n * (n + 1) / 2. |

### Interview Tips

Mention both views, block formula and running count, and explain why they agree. Then code the running count since it has no end of array special case.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"count subarrays whose elements are all equal"**, think: the same running length trick, resetting the run whenever the value changes instead of when it is nonzero.

### Interview Follow-up Questions

- How would you count subarrays where all elements are equal?
- How would you count subarrays with at most one nonzero value?
- What if the array arrived as a stream?

### Pattern Connections

- Arithmetic Slices (count by run length of a property).
- Count Number of Homogenous Substrings (all equal characters).
- Number of Substrings With Only 1s (same idea on a binary string).

> **Complexity Summary**
> 
> Extending from every start is O(n^2); a running count of consecutive zeros is O(n) time and O(1) space.

---

## 12. Final Summary

- **Pattern:** count subarrays by their right end.
- **Zero:** run += 1, answer += run.
- **Nonzero:** run = 0.
- **Time:** O(n); **Space:** O(1).

---

# Practice in the code editor

## Problem

Given an integer array nums, return the number of subarrays filled with 0.

A subarray is a contiguous non-empty sequence of elements within an array.

A subarray is filled with 0 when every element in it is 0. Two subarrays are counted separately when they start or end at different positions, even if they contain the same values.

Input format: the first line is n. The second line has the n values of nums.

Output format: a single integer, the number of subarrays filled with 0.

## Examples

**Example 1**

```
Input:  nums = [1,3,0,0,2,0,0,4]
Output: 6
```

There are 4 occurrences of [0] as a subarray. There are 2 occurrences of [0,0] as a subarray. There is no occurrence of a subarray with a size more than 2 filled with 0. Therefore, we return 6.
**Example 2**

```
Input:  nums = [0,0,0,2,0,0]
Output: 9
```

There are 5 occurrences of [0] as a subarray. There are 3 occurrences of [0,0] as a subarray. There is 1 occurrence of [0,0,0] as a subarray. There is no occurrence of a subarray with a size more than 3 filled with 0. Therefore, we return 9.
**Example 3**

```
Input:  nums = [2,10,2019]
Output: 0
```

There is no subarray filled with 0. Therefore, we return 0.

## Constraints

- `1 <= nums.length <= 10^5`
- `-10^9 <= nums[i] <= 10^9`

## Hints

<details><summary>Hint 1</summary>

A zero-filled subarray lies completely inside one block of consecutive zeros.

</details>

<details><summary>Hint 2</summary>

A block of k zeros contains k * (k + 1) / 2 subarrays.

</details>

<details><summary>Hint 3</summary>

Equivalently, keep the length of the current run of zeros; each zero ends exactly that many zero-filled subarrays, so add the run length at every zero.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    // Write your solution here.

    return 0;
}

```

**java**

```java
public class Main {
    public static void main(String[] args) {
        // Write your solution here.
    }
}

```

**python**

```python
def main():
    pass
    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
8
1 3 0 0 2 0 0 4
```

Expected output:

```
6
```
**Test 2**

Input:

```
6
0 0 0 2 0 0
```

Expected output:

```
9
```
**Test 3**

Input:

```
3
2 10 2019
```

Expected output:

```
0
```

