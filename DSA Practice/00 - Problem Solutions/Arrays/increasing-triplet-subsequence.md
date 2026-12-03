# Increasing Triplet Subsequence

Difficulty: **Intermediate** · Level 2 · 7 min read · Tags: arrays, greedy · Category: Arrays

> Brute force to optimized: checking every triple of indices versus a greedy scan that keeps the two smallest useful values.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/increasing-triplet-subsequence  
Code editor: https://algorithmxlr8.io/solve-dsa/increasing-triplet-subsequence

## 1. Problem Statement

**Problem Summary:** Return true if the array contains three indices i < j < k with nums[i] < nums[j] < nums[k], and false otherwise.

| Aspect | Detail |
|---|---|
| Input | An integer array nums |
| Output | true if a strictly increasing subsequence of length 3 exists, else false |
| Key Insight | Keep the smallest possible end of an increasing run of length 1 and of length 2 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Increasing subsequence" of a fixed small length | Greedy smallest tails, like patience sorting |
| Indices must be in order, values strictly increasing | Left to right scan |
| Follow up asks for O(1) space | Only a constant number of variables can be kept |

---

## 3. Understand the Problem

We do not need to find the triplet, only to know whether one exists. Scan from left to right and think about what makes a future value useful. A value completes a triplet if there is already an increasing pair before it whose larger element is smaller than this value. So we want the smallest possible second element of an increasing pair seen so far, and to keep that small we also want the smallest value seen so far as a possible first element.

> **Analogy: Climbing Three Steps**
> 
> You need to find three steps, each higher than the last, while walking forward. You remember the lowest step you have stood on, and the lowest step you have climbed onto from something lower. The lower these two remembered steps are, the easier it is for any later step to be the third one.

---

## 4. Understand with Examples

### Example: nums = [2,1,5,0,4,6]

first becomes 2, then 1. 5 is larger, so second = 5. 0 replaces first. 4 is above first but not above second, so second = 4. 6 is above second, so a triplet exists.

### Example: nums = [5,4,3,2,1]

Every value is smaller than all before it, so only first keeps shrinking and second is never set. The answer is false.

---

## 5. How Should We Think?

> 💡 **Building the Intuition**
> 
> Observation 1: A value larger than second always completes a triplet, because second was set when some smaller value came before it.  
>   
> Observation 2: Lowering second can only help, since any value larger than the old second is also larger than the new one.  
>   
> Observation 3: Lowering first after second is set does not break the evidence: second still has its older, smaller partner before it.

This means two variables carry all the information we need, which meets the O(n) time and O(1) space follow up.

---

## 6. Brute Force Solution

Try every triple of indices i < j < k and check whether nums[i] < nums[j] < nums[k]. Return true at the first one found.

**python**

```python
def increasing_triplet(nums):
    n = len(nums)
    for i in range(n):
        for j in range(i + 1, n):
            if nums[j] <= nums[i]:
                continue
            for k in range(j + 1, n):
                if nums[k] > nums[j]:
                    return True
    return False
```

**java**

```java
class Solution {
    public boolean increasingTriplet(int[] nums) {
        int n = nums.length;
        for (int i = 0; i < n; i++) {
            for (int j = i + 1; j < n; j++) {
                if (nums[j] <= nums[i]) continue;
                for (int k = j + 1; k < n; k++) {
                    if (nums[k] > nums[j]) return true;
                }
            }
        }
        return false;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Solution {
public:
    bool increasingTriplet(vector<int>& nums) {
        int n = nums.size();
        for (int i = 0; i < n; i++) {
            for (int j = i + 1; j < n; j++) {
                if (nums[j] <= nums[i]) continue;
                for (int k = j + 1; k < n; k++) {
                    if (nums[k] > nums[j]) return true;
                }
            }
        }
        return false;
    }
};
```

### Why the code is written this way

- Three nested loops enumerate every ordered triple of indices exactly once.
- Skipping j when nums[j] <= nums[i] avoids useless inner loops but does not change the worst case.
- Strict comparisons make equal values fail, as the problem requires.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(n^3) in the worst case.  
> **Space:** O(1).

**Limitation:** with 5 * 10^5 numbers, n^3 is far beyond any time limit, and even the O(n^2) version that fixes the middle index is too slow.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Fix the middle index j. A triplet through j exists if the minimum of nums[0..j - 1] is smaller than nums[j] and the maximum of nums[j + 1..n - 1] is larger. Prefix minimum and suffix maximum arrays answer this for every j in O(n) time but O(n) space. To remove the arrays, scan once and keep two values: first, the smallest value seen so far, and second, the smallest value seen so far that has a smaller value before it. For each x: if x <= first, it becomes the new first; else if x <= second, it becomes the new second; else x is larger than second and completes a triplet.

From O(n^3) enumeration, to O(n) with prefix and suffix arrays, to O(n) time and O(1) space with two greedy variables.

---

## 9. Optimized Solution

### Dry run for nums = [2,1,5,0,4,6]

| Value | Comparison | first | second |
|---|---|---|---|
| 2 | 2 <= first (inf) | 2 | inf |
| 1 | 1 <= first (2) | 1 | inf |
| 5 | 5 > first, 5 <= second (inf) | 1 | 5 |
| 0 | 0 <= first (1) | 0 | 5 |
| 4 | 4 > first, 4 <= second (5) | 0 | 4 |
| 6 | 6 > second (4), triplet found | 0 | 4 |

**python**

```python
def increasing_triplet(nums):
    first = float("inf")
    second = float("inf")
    for x in nums:
        if x <= first:
            first = x
        elif x <= second:
            second = x
        else:
            return True
    return False
```

**java**

```java
class Solution {
    public boolean increasingTriplet(int[] nums) {
        int first = Integer.MAX_VALUE, second = Integer.MAX_VALUE;
        for (int x : nums) {
            if (x <= first) first = x;
            else if (x <= second) second = x;
            else return true;
        }
        return false;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Solution {
public:
    bool increasingTriplet(vector<int>& nums) {
        int first = INT_MAX, second = INT_MAX;
        for (int x : nums) {
            if (x <= first) first = x;
            else if (x <= second) second = x;
            else return true;
        }
        return false;
    }
};
```

### Why This Works

Whenever second holds a real value, some earlier value strictly smaller than it appeared before it, because second is only set when x > first. So a later x > second gives a valid triplet. Conversely, if a triplet a < b < c exists, then by the time b is read first is at most a, so b is above first and second becomes at most b; when c arrives it is larger than second and the scan returns true. Using <= in both checks keeps equal values from counting as increasing. With the integer limits, Integer.MAX_VALUE as the start value is safe: a value equal to it never passes the strict check.

> **Time and Space Complexity**
> 
> **Time:** O(n), one pass.  
> **Space:** O(1), two variables.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Check every triple | O(n^3) | O(1) | Only to explain the problem. |
| Prefix minimum and suffix maximum arrays | O(n) | O(n) | Good intermediate step. |
| Two greedy variables | O(n) | O(1) | Recommended: meets the follow up. |

---

## 11. Key Takeaways

To detect an increasing subsequence of a fixed length, keep for each length the smallest value that can end it. For length 3 that is just two variables; for general lengths it becomes the patience sorting method behind the O(n log n) longest increasing subsequence.

### Common Mistakes

- Using < instead of <= when updating first or second, which lets equal values form a "triplet" like [1,1,1].
- Thinking the algorithm is wrong because first can end up after second in the array; the check only needs second to have had a smaller value before it.
- Initialising first and second to the first element instead of infinity and mishandling short arrays.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| Fewer than 3 elements | false. |
| All values equal, [1,1,1] | false, because the order must be strict. |
| Values at the integer limits | Works with Integer.MAX_VALUE as the sentinel because comparisons use <=. |

### Interview Tips

Explain the variables as "smallest end of an increasing run of length 1" and "smallest end of an increasing run of length 2". Then the case where first is updated after second becomes easy to defend.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"return the actual indices"**, think: also remember the index of the first value that was current when second was set, or fall back to the prefix minimum and suffix maximum arrays.

### Interview Follow-up Questions

- How would you return the three indices instead of a boolean?
- How would you check for an increasing subsequence of length k in O(n log k)?
- How would you count all increasing triplets?

### Pattern Connections

- Longest Increasing Subsequence (smallest tails and binary search).
- 132 Pattern (another three element order pattern, solved with a stack).
- Count Increasing Quadruplets (counting ordered patterns).

> **Complexity Summary**
> 
> Enumerating triples is O(n^3); prefix and suffix arrays give O(n) time with O(n) space; two greedy variables give O(n) time with O(1) space.

---

## 12. Final Summary

- **Pattern:** greedy smallest tails.
- **first:** smallest value so far.
- **second:** smallest value with something smaller before it.
- **Time:** O(n); **Space:** O(1).

---

# Practice in the code editor

## Problem

Given an integer array nums, return true if there exists a triple of indices (i, j, k) such that i < j < k and nums[i] < nums[j] < nums[k]. If no such indices exists, return false.

The three values do not need to be next to each other in the array. Only the order of their indices matters, and each value must be strictly larger than the one before it.

Input format: the first line is n. The second line has the n values of nums.

Output format: print true if an increasing triplet exists, otherwise false.

Follow up: Could you implement a solution that runs in O(n) time complexity and O(1) space complexity?

## Examples

**Example 1**

```
Input:  nums = [1,2,3,4,5]
Output: true
```

Any triplet where i < j < k is valid.
**Example 2**

```
Input:  nums = [5,4,3,2,1]
Output: false
```

No triplet exists.
**Example 3**

```
Input:  nums = [2,1,5,0,4,6]
Output: true
```

The triplet (3, 4, 5) is valid because nums[3] == 0 < nums[4] == 4 < nums[5] == 6.

## Constraints

- `1 <= nums.length <= 5 * 10^5`
- `-2^31 <= nums[i] <= 2^31 - 1`

## Hints

<details><summary>Hint 1</summary>

For each middle index j, you need something smaller before it and something larger after it.

</details>

<details><summary>Hint 2</summary>

Prefix minimum and suffix maximum arrays answer that in O(n) time and O(n) space.

</details>

<details><summary>Hint 3</summary>

For O(1) space, keep only the smallest value so far (first) and the smallest value that has something smaller before it (second). Any value larger than second completes a triplet.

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
5
1 2 3 4 5
```

Expected output:

```
true
```
**Test 2**

Input:

```
5
5 4 3 2 1
```

Expected output:

```
false
```
**Test 3**

Input:

```
6
2 1 5 0 4 6
```

Expected output:

```
true
```

