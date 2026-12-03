# Closest Subsequence Sum

Difficulty: **Advanced** · Level 3 · 10 min read · Tags: meet in the middle, binary search, sorting, subsets · Category: Advanced Topics

> Brute force to optimized: enumerating all 2^n subsequences versus meet in the middle with binary search.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/closest-subsequence-sum  
Code editor: https://algorithmxlr8.io/solve-dsa/closest-subsequence-sum

## 1. Problem Statement

**Problem Summary:** Choose any subsequence of nums (it may be empty or the whole array) so that its sum is as close as possible to goal, and return the smallest possible value of abs(sum - goal).

| Aspect | Detail |
|---|---|
| Input | An integer array nums with up to 40 values (negatives allowed) and an integer goal |
| Output | The minimum of abs(sum - goal) over all subsequences |
| Key Insight | Split nums into two halves of about 20 elements, list all subset sums of each half, sort one list and binary search it for every sum of the other |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| n <= 40 | 2^40 is too big but 2^20 is about a million: meet in the middle |
| Values up to 10^7 in absolute value, negatives allowed | A DP over sums is impossible, the range of sums is huge |
| "Closest to goal" | Sort one side and binary search for goal - a |

---

## 3. Understand the Problem

A subsequence here is just a subset of the elements, because the order does not change the sum. So the question is: among all 2^n subset sums of nums, which one is nearest to goal? With n up to 40 there are about 10^12 subsets, far too many to list. The values are also large and can be negative, so a DP over possible sums does not work either. The trick is that every subset of nums is a subset of the left half joined with a subset of the right half, and its sum is a + b where a is a left subset sum and b is a right subset sum. Each half has at most 2^20 subsets, so we can list both and then search for the best pair.

> **Analogy: Two Shelves of Weights**
> 
> You need weights that total as close to goal as possible, and the weights sit on two shelves. Instead of trying every combination of all the weights at once, you write down every total you can make from shelf one, and every total you can make from shelf two in sorted order. Then for each shelf one total you look up, in the sorted shelf two list, the total that fills the remaining gap best.

---

## 4. Understand with Examples

### Example: nums = [5,-7,3,5], goal = 6

The left half [5,-7] gives sums {0, 5, -7, -2}. The right half [3,5] gives sorted sums [0, 3, 5, 8]. For the left sum -2 we need 8 on the right, and 8 is there, so the total is exactly 6 and the answer is 0. That pair is the whole array.

### Example: nums = [7,-9,15,-2], goal = -5

The left half [7,-9] gives {0, 7, -9, -2}. The right half [15,-2] gives sorted [-2, 0, 13, 15]. For the left sum -2 we want -3 on the right; the nearest values are -2 (total -4) and 0 (total -2). The total -4 is off by 1, and no pair reaches -5 exactly, so the answer is 1.

---

## 5. How Should We Think?

> 💡 **Building the Intuition**
> 
> Observation 1: Every subset of nums splits uniquely into a subset of the left half and a subset of the right half, and its sum is a + b.  
>   
> Observation 2: For a fixed left sum a, the best partner b is the one closest to goal - a. In a sorted list that is either the first value >= goal - a or the value just before it.  
>   
> Observation 3: Each half has at most 20 elements, so each list has at most 2^20 (about 10^6) sums. Sorting one list and binary searching it for every value of the other costs about 2^20 * 20 steps.

This is meet in the middle: instead of one search over 2^n subsets we do two searches over 2^(n/2) subsets each and combine them with sorting and binary search.

---

## 6. Brute Force Solution

Try every subsequence. Recurse over the elements and at each element either take it or skip it. When every element has been decided, compare the running sum with goal and keep the smallest absolute difference.

**python**

```python
def min_abs_difference(nums, goal):
    n = len(nums)
    best = abs(goal)

    def dfs(i, total):
        nonlocal best
        if i == n:
            best = min(best, abs(total - goal))
            return
        dfs(i + 1, total + nums[i])
        dfs(i + 1, total)

    dfs(0, 0)
    return best
```

**java**

```java
class Solution {
    private long best;

    public int minAbsDifference(int[] nums, int goal) {
        best = Math.abs((long) goal);
        dfs(nums, 0, 0L, goal);
        return (int) best;
    }

    private void dfs(int[] nums, int i, long total, int goal) {
        if (i == nums.length) {
            best = Math.min(best, Math.abs(total - goal));
            return;
        }
        dfs(nums, i + 1, total + nums[i], goal);
        dfs(nums, i + 1, total, goal);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Solution {
    long long best;

    void dfs(const vector<int>& nums, int i, long long total, int goal) {
        if (i == (int)nums.size()) {
            best = min(best, llabs(total - goal));
            return;
        }
        dfs(nums, i + 1, total + nums[i], goal);
        dfs(nums, i + 1, total, goal);
    }

public:
    int minAbsDifference(vector<int>& nums, int goal) {
        best = llabs((long long)goal);
        dfs(nums, 0, 0, goal);
        return (int)best;
    }
};
```

### Why the code is written this way

- Each element has two choices, take or skip, so the recursion tree has exactly 2^n leaves, one for every subsequence.
- best starts at abs(goal), which is the empty subsequence with sum 0.
- Sums and differences are kept in 64 bit integers in Java and C++ so total - goal never comes near the int limit.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(2^n).  
> **Space:** O(n) for the recursion stack.

**Limitation:** with n = 40 there are about 1.1 * 10^12 subsequences, which is far too slow. The left and right halves on their own have only about 10^6 subsets each.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Split nums into left = nums[0 .. n/2) and right = nums[n/2 .. n). Generate all subset sums of each half by doubling a list: start with [0], and for each element x append s + x for every s already in the list. Sort the right list. Now any subsequence sum is a + b with a from the left list and b from the right list. For each a, binary search the right list for goal - a. The first value at or after that position and the value just before it are the only candidates that can be closest. Track the smallest abs(a + b - goal) and stop early as soon as it reaches 0.

Meet in the middle turns 2^n work into about 2^(n/2) * n work, which is fast for n = 40.

---

## 9. Optimized Solution

### Dry run for nums = [5,-7,3,5], goal = 6

| Left sum a | Target goal - a | Position in [0,3,5,8] | Candidates b | Best abs(a + b - goal) |
|---|---|---|---|---|
| start | - | - | - | 6 (empty subsequence) |
| 0 | 6 | 3 | 8 and 5 | min(2, 1) = 1 |
| 5 | 1 | 1 | 3 and 0 | 1 |
| -7 | 13 | 4 (end of list) | 8 | 1 |
| -2 | 8 | 3 | 8 and 5 | 0, stop |

**python**

```python
from bisect import bisect_left


def min_abs_difference(nums, goal):
    def subset_sums(arr):
        sums = [0]
        for x in arr:
            sums += [s + x for s in sums]
        return sums

    half = len(nums) // 2
    left = subset_sums(nums[:half])
    right = sorted(subset_sums(nums[half:]))
    best = abs(goal)
    for a in left:
        i = bisect_left(right, goal - a)
        if i < len(right):
            best = min(best, abs(a + right[i] - goal))
        if i > 0:
            best = min(best, abs(a + right[i - 1] - goal))
        if best == 0:
            return 0
    return best
```

**java**

```java
import java.util.*;

class Solution {
    public int minAbsDifference(int[] nums, int goal) {
        int n = nums.length, half = n / 2;
        int[] left = subsetSums(nums, 0, half);
        int[] right = subsetSums(nums, half, n);
        Arrays.sort(right);
        long best = Math.abs((long) goal);
        for (int a : left) {
            long target = (long) goal - a;
            int lo = 0, hi = right.length;
            while (lo < hi) {
                int mid = (lo + hi) >>> 1;
                if (right[mid] < target) lo = mid + 1;
                else hi = mid;
            }
            if (lo < right.length) best = Math.min(best, Math.abs((long) a + right[lo] - goal));
            if (lo > 0) best = Math.min(best, Math.abs((long) a + right[lo - 1] - goal));
            if (best == 0) return 0;
        }
        return (int) best;
    }

    private int[] subsetSums(int[] nums, int from, int to) {
        int m = to - from;
        int[] sums = new int[1 << m];
        for (int i = 0; i < m; i++) {
            int x = nums[from + i], size = 1 << i;
            for (int j = 0; j < size; j++) sums[size + j] = sums[j] + x;
        }
        return sums;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Solution {
    vector<int> subsetSums(const vector<int>& nums, int from, int to) {
        int m = to - from;
        vector<int> sums(1 << m, 0);
        for (int i = 0; i < m; i++) {
            int x = nums[from + i], size = 1 << i;
            for (int j = 0; j < size; j++) sums[size + j] = sums[j] + x;
        }
        return sums;
    }

public:
    int minAbsDifference(vector<int>& nums, int goal) {
        int n = nums.size(), half = n / 2;
        vector<int> left = subsetSums(nums, 0, half);
        vector<int> right = subsetSums(nums, half, n);
        sort(right.begin(), right.end());
        long long best = llabs((long long)goal);
        for (int a : left) {
            long long target = (long long)goal - a;
            auto it = lower_bound(right.begin(), right.end(), target);
            if (it != right.end()) best = min(best, llabs((long long)a + *it - goal));
            if (it != right.begin()) best = min(best, llabs((long long)a + *prev(it) - goal));
            if (best == 0) return 0;
        }
        return (int)best;
    }
};
```

### Why This Works

Every subsequence is one subset of the left half joined with one subset of the right half, so the set of all subsequence sums is exactly the set of pairs a + b. For a fixed a, abs(a + b - goal) = abs(b - (goal - a)) is smallest for the b in the sorted right list that is nearest to goal - a, and the nearest value to a target in a sorted list is always either the first element >= target or the last element < target. Checking those two for every a therefore checks the best pair overall.

> **Time and Space Complexity**
> 
> **Time:** O(2^(n/2) * n). Building and sorting each list of 2^(n/2) sums costs O(2^(n/2) * n), and each of the 2^(n/2) binary searches costs O(n).  
> **Space:** O(2^(n/2)) for the two lists of subset sums.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Try every subsequence | O(2^n) | O(n) | Only for n up to about 25. |
| Meet in the middle + binary search | O(2^(n/2) * n) | O(2^(n/2)) | Recommended. |
| Meet in the middle + two pointers on both sorted lists | O(2^(n/2) * n) | O(2^(n/2)) | Equally good: sort both lists and walk them from opposite ends. |

---

## 11. Key Takeaways

When n is around 40 and the values are too large for a DP over sums, split the array in half. Two lists of 2^20 sums can be combined with sorting plus binary search or two pointers, which is the heart of meet in the middle.

### Common Mistakes

- Forgetting the empty subsequence: the sum 0 is always allowed, so the answer is at most abs(goal).
- Checking only the element found by binary search and not its left neighbour; the closest value can be on either side of goal - a.
- Trying a DP over sums: with values up to 10^7 and negatives, the range of sums is far too wide.
- Generating subset sums with a recursion that copies lists at every step, which is much slower than the doubling loop.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| n = 1 | The only candidates are 0 and nums[0]. |
| goal far outside every reachable sum | The answer is the distance to the smallest or the largest subset sum. |
| An exact match exists | Return 0 immediately. |
| All values negative and goal positive | The empty subsequence (sum 0) is best, so the answer is goal. |

### Interview Tips

Say the numbers out loud: 2^40 is about 10^12, which is too many, and 2^20 is about 10^6, which is fine. That one sentence tells the interviewer you know why meet in the middle is the right tool here.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"the values are small, say |nums[i]| <= 100"**, think: the reachable sums fit in a range of about 8000, so a boolean DP (or a bitset) over sums is simpler than meet in the middle.

### Interview Follow-up Questions

- How would you replace the binary search with two pointers over both sorted lists?
- How would you return the subsequence itself, not just the difference?
- What changes if the subsequence must be non-empty?

### Pattern Connections

- Partition Array Into Two Arrays to Minimize Sum Difference (meet in the middle grouped by count).
- Split Array With Same Average (meet in the middle on shifted values).
- 4Sum II (split four arrays into two pairs and match their sums).

> **Complexity Summary**
> 
> Trying every subsequence is O(2^n). Meet in the middle builds two lists of 2^(n/2) sums and matches them in O(2^(n/2) * n) time with O(2^(n/2)) space.

---

## 12. Final Summary

- **Pattern:** meet in the middle.
- **Step 1:** list all subset sums of each half.
- **Step 2:** sort the right list and binary search goal - a for every left sum a.
- **Time:** O(2^(n/2) * n); **Space:** O(2^(n/2)).

---

# Practice in the code editor

## Problem

You are given an integer array nums and an integer goal.

You want to choose a subsequence of nums such that the sum of its elements is the closest possible to goal. That is, if the sum of the subsequence's elements is sum, then you want to minimize the absolute difference abs(sum - goal).

Return the minimum possible value of abs(sum - goal).

Note that a subsequence of an array is an array formed by removing some elements (possibly all or none) of the original array.

Input format: the first line is n. The second line has the n values of nums. The third line is goal.

Output format: a single integer, the minimum possible value of abs(sum - goal).

## Examples

**Example 1**

```
Input:  nums = [5,-7,3,5], goal = 6
Output: 0
```

Choose the whole array as a subsequence, with a sum of 6. This is equal to the goal, so the absolute difference is 0.
**Example 2**

```
Input:  nums = [7,-9,15,-2], goal = -5
Output: 1
```

Choose the subsequence [7,-9,-2], with a sum of -4. The absolute difference is abs(-4 - (-5)) = abs(1) = 1, which is the minimum.
**Example 3**

```
Input:  nums = [1,2,3], goal = -7
Output: 7
```

Every subsequence has a sum of at least 0, so the best choice is the empty subsequence with sum 0. The absolute difference is abs(0 - (-7)) = 7.

## Constraints

- `1 <= nums.length <= 40`
- `-10^7 <= nums[i] <= 10^7`
- `-10^9 <= goal <= 10^9`

## Hints

<details><summary>Hint 1</summary>

There can be 2^40 subsequences, which is far too many, but 2^20 is only about one million.

</details>

<details><summary>Hint 2</summary>

Split the array into two halves and list every subset sum of each half separately. Any subsequence sum is one sum from the left list plus one sum from the right list.

</details>

<details><summary>Hint 3</summary>

Sort the right list. For each left sum a, binary search the right list for goal - a and check the values on both sides of that position.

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
4
5 -7 3 5
6
```

Expected output:

```
0
```
**Test 2**

Input:

```
4
7 -9 15 -2
-5
```

Expected output:

```
1
```
**Test 3**

Input:

```
3
1 2 3
-7
```

Expected output:

```
7
```

