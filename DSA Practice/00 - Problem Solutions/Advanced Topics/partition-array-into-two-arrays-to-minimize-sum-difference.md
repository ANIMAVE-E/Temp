# Partition Array Into Two Arrays to Minimize Sum Difference

Difficulty: **Advanced** · Level 3 · 11 min read · Tags: meet in the middle, binary search, sorting, bit manipulation, subsets · Category: Advanced Topics

> Brute force to optimized: choosing n of the 2n elements directly versus meet in the middle grouped by element count.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/partition-array-into-two-arrays-to-minimize-sum-difference  
Code editor: https://algorithmxlr8.io/solve-dsa/partition-array-into-two-arrays-to-minimize-sum-difference

## 1. Problem Statement

**Problem Summary:** Split the 2n numbers of nums into two arrays of exactly n elements each so that the absolute difference of their sums is as small as possible, and return that difference.

| Aspect | Detail |
|---|---|
| Input | An array nums of 2 * n integers with 1 <= n <= 15, negatives allowed |
| Output | The minimum of abs(sum(A) - sum(B)) over all splits into two arrays of n elements |
| Key Insight | If the first array takes k elements from the left half, it takes exactly n - k from the right half; group half sums by count and binary search |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| 2n <= 30 | 2^30 is too big, 2^15 per half is small: meet in the middle |
| Both arrays must have exactly n elements | Group the subset sums of each half by how many elements they use |
| Minimize abs(total - 2 * sum(A)) | Look for sum(A) closest to total / 2 with sorting and binary search |

---

## 3. Understand the Problem

Once we pick the n elements of the first array A, the second array B is simply everything else, so sum(B) = total - sum(A) and the difference is abs(total - 2 * sum(A)). The task is therefore: pick exactly n of the 2n elements so that their sum is as close as possible to total / 2. There are C(30, 15), about 1.5 * 10^8, ways to pick, which is too many, and the values are too large and can be negative, so a DP over sums is out. Meet in the middle helps: split nums into a left half and a right half of n elements each. If A takes k elements from the left half, it must take n - k elements from the right half. So for every k we only match left sums that use k elements with right sums that use n - k elements.

> **Analogy: Picking a Team from Two Classes**
> 
> You need a team of exactly n players whose total skill is as close as possible to half of everyone's skill. The players come from two classes of n students each. If you take k players from class one you must take n - k from class two. So for each k you list the possible totals of class one with k players and of class two with n - k players, sort the second list, and for every total in the first list you look up the partner that lands nearest to the target.

---

## 4. Understand with Examples

### Example: nums = [3,9,7,3]

n = 2 and total = 22, so we want two elements with a sum close to 11. Left half [3,9], right half [7,3]. k = 0: 0 + (7 + 3) = 10. k = 1: 3 + 7 = 10, 3 + 3 = 6, 9 + 3 = 12, 9 + 7 = 16. k = 2: 12 + 0 = 12. The sums 10 and 12 both give a difference of 2, so the answer is 2.

### Example: nums = [2,-1,0,4,-2,-9]

n = 3 and total = -6, so we want three elements with sum -3. Left half [2,-1,0], right half [4,-2,-9]. With k = 1 the left sums are {2, -1, 0} and the right sums with 2 elements, sorted, are [-11, -5, 2]. The left sum 2 plus the right sum -5 gives exactly -3, which is A = [2,4,-9], so the answer is 0.

---

## 5. How Should We Think?

> 💡 **Building the Intuition**
> 
> Observation 1: sum(B) = total - sum(A), so the difference is abs(total - 2 * sum(A)). Only the choice of A matters.  
>   
> Observation 2: A takes some k elements from the left half and exactly n - k from the right half, so the subset sums of each half can be grouped by their element count.  
>   
> Observation 3: For a fixed left sum a with count k, the best right sum b with count n - k is the one nearest to total / 2 - a. Sort each right group once and binary search it.

Each half has 2^n subsets, at most 2^15 = 32768, so all the groups together stay small and the whole search is fast.

---

## 6. Brute Force Solution

Try every way to choose the n elements of the first array. Loop over all bit masks of 2n bits, keep those with exactly n set bits, compute the sum of the chosen elements and update the best abs(total - 2 * sum).

**python**

```python
def minimum_difference(nums):
    m = len(nums)
    n = m // 2
    total = sum(nums)
    best = float("inf")
    for mask in range(1 << m):
        if bin(mask).count("1") != n:
            continue
        s = sum(nums[i] for i in range(m) if mask >> i & 1)
        best = min(best, abs(total - 2 * s))
    return best
```

**java**

```java
class Solution {
    public int minimumDifference(int[] nums) {
        int m = nums.length, n = m / 2;
        long total = 0;
        for (int x : nums) total += x;
        long best = Long.MAX_VALUE;
        for (int mask = 0; mask < (1 << m); mask++) {
            if (Integer.bitCount(mask) != n) continue;
            long s = 0;
            for (int i = 0; i < m; i++) {
                if ((mask >> i & 1) == 1) s += nums[i];
            }
            best = Math.min(best, Math.abs(total - 2 * s));
        }
        return (int) best;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Solution {
public:
    int minimumDifference(vector<int>& nums) {
        int m = nums.size(), n = m / 2;
        long long total = accumulate(nums.begin(), nums.end(), 0LL);
        long long best = LLONG_MAX;
        for (int mask = 0; mask < (1 << m); mask++) {
            if (__builtin_popcount(mask) != n) continue;
            long long s = 0;
            for (int i = 0; i < m; i++) {
                if (mask >> i & 1) s += nums[i];
            }
            best = min(best, llabs(total - 2 * s));
        }
        return (int)best;
    }
};
```

### Why the code is written this way

- A mask with exactly n set bits is one way to choose the first array; every other element goes to the second array.
- The difference is computed as abs(total - 2 * s), so the second sum never has to be built separately.
- Masks with the wrong number of set bits are skipped before any summing is done.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(2^(2n) + C(2n, n) * n). For n = 15 that is about 10^9 masks.  
> **Space:** O(1).

**Limitation:** 2^30 masks is about 10^9, which is too slow. Each half on its own has only 2^15 = 32768 subsets.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Split nums into left = nums[0 .. n) and right = nums[n .. 2n). For each half, enumerate all 2^n masks and store the subset sum in a bucket indexed by the number of chosen elements, so left[k] holds every sum that uses k left elements. Sort every right bucket. For k = 0 .. n, the first array takes k elements from the left and n - k from the right. For each a in left[k], let t = total - 2a; we want b in right[n - k] with 2b as close as possible to t. Binary search right[n - k] for the first b with 2b > t and also check the value just before it. The answer is the smallest abs(t - 2b) found.

Grouping by count keeps the size rule exact, and sorting plus binary search makes each match O(n), giving O(2^n * n) overall.

---

## 9. Optimized Solution

### Dry run for nums = [3,9,7,3]

| k | a (left sum with k elements) | Right bucket n - k (sorted) | Nearest b to (22 - 2a) / 2 | abs(22 - 2(a + b)) |
|---|---|---|---|---|
| 0 | 0 | [10] | 10 | 2 |
| 1 | 3 | [3, 7] | 7 | 2 |
| 1 | 9 | [3, 7] | 3 | 2 |
| 2 | 12 | [0] | 0 | 2 |
| done | - | - | - | answer 2 |

**python**

```python
from bisect import bisect_right


def minimum_difference(nums):
    n = len(nums) // 2
    total = sum(nums)

    def buckets(arr):
        groups = [[] for _ in range(n + 1)]
        for mask in range(1 << n):
            s = 0
            for i in range(n):
                if mask >> i & 1:
                    s += arr[i]
            groups[bin(mask).count("1")].append(s)
        return groups

    left = buckets(nums[:n])
    right = buckets(nums[n:])
    for group in right:
        group.sort()
    best = float("inf")
    for k in range(n + 1):
        group = right[n - k]
        for a in left[k]:
            t = total - 2 * a
            i = bisect_right(group, t // 2)
            if i < len(group):
                best = min(best, abs(t - 2 * group[i]))
            if i > 0:
                best = min(best, abs(t - 2 * group[i - 1]))
    return best
```

**java**

```java
import java.util.*;

class Solution {
    public int minimumDifference(int[] nums) {
        int n = nums.length / 2;
        long total = 0;
        for (int x : nums) total += x;
        List<List<Long>> left = buckets(nums, 0, n);
        List<List<Long>> right = buckets(nums, n, n);
        for (List<Long> g : right) Collections.sort(g);
        long best = Long.MAX_VALUE;
        for (int k = 0; k <= n; k++) {
            List<Long> group = right.get(n - k);
            for (long a : left.get(k)) {
                long t = total - 2 * a;
                int lo = 0, hi = group.size();
                while (lo < hi) {
                    int mid = (lo + hi) >>> 1;
                    if (2 * group.get(mid) <= t) lo = mid + 1;
                    else hi = mid;
                }
                if (lo < group.size()) best = Math.min(best, Math.abs(t - 2 * group.get(lo)));
                if (lo > 0) best = Math.min(best, Math.abs(t - 2 * group.get(lo - 1)));
            }
        }
        return (int) best;
    }

    private List<List<Long>> buckets(int[] nums, int from, int n) {
        List<List<Long>> groups = new ArrayList<>();
        for (int k = 0; k <= n; k++) groups.add(new ArrayList<>());
        for (int mask = 0; mask < (1 << n); mask++) {
            long s = 0;
            for (int i = 0; i < n; i++) {
                if ((mask >> i & 1) == 1) s += nums[from + i];
            }
            groups.get(Integer.bitCount(mask)).add(s);
        }
        return groups;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Solution {
    vector<vector<long long>> buckets(const vector<int>& nums, int from, int n) {
        vector<vector<long long>> groups(n + 1);
        for (int mask = 0; mask < (1 << n); mask++) {
            long long s = 0;
            for (int i = 0; i < n; i++) {
                if (mask >> i & 1) s += nums[from + i];
            }
            groups[__builtin_popcount(mask)].push_back(s);
        }
        return groups;
    }

public:
    int minimumDifference(vector<int>& nums) {
        int n = nums.size() / 2;
        long long total = accumulate(nums.begin(), nums.end(), 0LL);
        auto left = buckets(nums, 0, n);
        auto right = buckets(nums, n, n);
        for (auto& g : right) sort(g.begin(), g.end());
        long long best = LLONG_MAX;
        for (int k = 0; k <= n; k++) {
            const auto& group = right[n - k];
            for (long long a : left[k]) {
                long long t = total - 2 * a;
                auto it = upper_bound(group.begin(), group.end(), t, [](long long v, long long b) { return v < 2 * b; });
                if (it != group.end()) best = min(best, llabs(t - 2 * *it));
                if (it != group.begin()) best = min(best, llabs(t - 2 * *prev(it)));
            }
        }
        return (int)best;
    }
};
```

### Why This Works

Any valid first array A is a subset of the left half of some size k joined with a subset of the right half of size n - k, so trying every k and every left sum in bucket k covers every possible A. For a fixed a, the difference is abs(total - 2(a + b)) = abs(t - 2b) with t = total - 2a, which is smallest for the b nearest to t / 2. In the sorted bucket that b is either the first value with 2b > t or the value just before it, so checking those two never misses the best partner.

> **Time and Space Complexity**
> 
> **Time:** O(2^n * n). Each half has 2^n masks summed in O(n) each, sorting the buckets is O(2^n * n), and each of the 2^n left sums does one binary search of O(n).  
> **Space:** O(2^n) for the buckets.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Try every choice of n elements | O(2^(2n) + C(2n, n) * n) | O(1) | Only for very small n. |
| Meet in the middle grouped by count | O(2^n * n) | O(2^n) | Recommended. |

---

## 11. Key Takeaways

When a meet in the middle problem also fixes how many elements you pick, store the half sums in buckets by count. The size rule then becomes a simple pairing rule: bucket k on the left matches bucket n - k on the right.

### Common Mistakes

- Ignoring the size rule and matching any left sum with any right sum, which can produce arrays of different lengths.
- Searching for total / 2 instead of total / 2 - a, that is, forgetting to subtract the left sum.
- Checking only one neighbour after the binary search; the closest value can be on either side.
- Using floating point total / 2; comparing 2 * b with total - 2 * a keeps everything in exact integers.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| n = 1 | The answer is abs(nums[0] - nums[1]). |
| All values equal | The answer is 0. |
| k = 0 or k = n | The first array lies entirely in one half; the bucket with the empty sum 0 handles it. |
| Large positive and negative values | Sums stay within about 3 * 10^8, but 64 bit arithmetic keeps 2 * b safe. |

### Interview Tips

Start by rewriting the goal as "choose n elements with sum closest to total / 2". Once that is on the board, the interviewer sees that only the first array matters, and the meet in the middle split with buckets by count follows naturally.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"the two arrays can have any sizes"**, think: drop the buckets and run plain meet in the middle on all subset sums, exactly like Closest Subsequence Sum with the target total / 2.

### Interview Follow-up Questions

- How would you return the actual partition, not just the difference?
- How would the approach change if the arrays could have any sizes?
- If all values were small non-negative integers, which DP would you use instead?

### Pattern Connections

- Closest Subsequence Sum (meet in the middle without a size rule).
- Split Array With Same Average (subset sums that must avoid the whole array).
- Last Stone Weight II (minimize the difference of two groups with a DP over sums).

> **Complexity Summary**
> 
> Checking every choice of n elements costs about 2^(2n) steps. Meet in the middle with buckets by count costs O(2^n * n) time and O(2^n) space.

---

## 12. Final Summary

- **Pattern:** meet in the middle with buckets by count.
- **Goal:** choose n elements with sum closest to total / 2.
- **Match:** left bucket k with sorted right bucket n - k by binary search.
- **Time:** O(2^n * n); **Space:** O(2^n).

---

# Practice in the code editor

## Problem

You are given an integer array nums of 2 * n integers. You need to partition nums into two arrays of length n to minimize the absolute difference of the sums of the arrays. To partition nums, put each element of nums into one of the two arrays.

Return the minimum possible absolute difference.

Input format: the first line is the length of nums, which is 2 * n. The second line has the values of nums.

Output format: a single integer, the minimum possible absolute difference of the sums of the two arrays.

## Examples

**Example 1**

```
Input:  nums = [3,9,7,3]
Output: 2
```

One optimal partition is: [3,9] and [7,3]. The absolute difference between the sums of the arrays is abs((3 + 9) - (7 + 3)) = 2.
**Example 2**

```
Input:  nums = [-36,36]
Output: 72
```

One optimal partition is: [-36] and [36]. The absolute difference between the sums of the arrays is abs((-36) - (36)) = 72.
**Example 3**

```
Input:  nums = [2,-1,0,4,-2,-9]
Output: 0
```

One optimal partition is: [2,4,-9] and [-1,0,-2]. The absolute difference between the sums of the arrays is abs((2 + 4 + -9) - (-1 + 0 + -2)) = 0.

## Constraints

- `1 <= n <= 15`
- `nums.length == 2 * n`
- `-10^7 <= nums[i] <= 10^7`

## Hints

<details><summary>Hint 1</summary>

With 2n up to 30 elements, trying every way to choose n of them is too slow, but each half of 15 elements has only 2^15 subsets.

</details>

<details><summary>Hint 2</summary>

Split nums into a left half and a right half of n elements each. If the first array takes k elements from the left half, it must take exactly n - k elements from the right half.

</details>

<details><summary>Hint 3</summary>

Group the subset sums of each half by how many elements they use and sort the right groups. For each left sum a with k elements, binary search the right group with n - k elements for the sum that brings a + b closest to total / 2.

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
3 9 7 3
```

Expected output:

```
2
```
**Test 2**

Input:

```
2
-36 36
```

Expected output:

```
72
```
**Test 3**

Input:

```
6
2 -1 0 4 -2 -9
```

Expected output:

```
0
```

