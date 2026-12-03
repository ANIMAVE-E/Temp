# Longest Increasing Subsequence II

Difficulty: **Advanced** · Level 3 · 12 min read · Tags: segment-tree, dynamic-programming · Category: Segment Tree

> Brute force to optimized: the classic O(n squared) LIS DP versus a value-indexed segment tree answering the range-max transition in O(log maxValue).

Solution page: https://algorithmxlr8.io/dsa-topic/problem/longest-increasing-subsequence-ii  
Code editor: https://algorithmxlr8.io/solve-dsa/longest-increasing-subsequence-ii

## 1. Problem Statement

**Problem Summary:** Given an integer array nums and an integer k, return the length of the longest subsequence of nums that is strictly increasing, and where any two consecutive elements in that subsequence differ by at most k.

![](../images/longest-increasing-subsequence-ii/1785408700334-650034141.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | nums, k |
| Output | The length of the longest valid subsequence |
| Goal | Find this efficiently, since a plain O(n squared) LIS DP is too slow for the given constraints |
| Constraints | 1 <= nums.length <= 10000; 1 <= nums[i], k <= 100000 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| This is Longest Increasing Subsequence, but with an added "gap at most k" constraint | A DP indexed by VALUE (not just position), where dp[v] is the best subsequence ending in value v |
| The DP transition needs the max over a VALUE RANGE, [num-k, num-1] | A segment tree over values, supporting fast range-max queries and point updates |

---

## 3. Understand the Problem

Find the longest strictly increasing subsequence of nums where, additionally, any two consecutive chosen elements differ by no more than k.

> **Analogy: Climbing Stepping Stones That Can't Be Too Far Apart**
> 
> Picture crossing a river on stepping stones, where each stone shows a number, and needing the longest path of strictly increasing numbers, with the added rule that any two consecutive stones stepped on cannot differ in value by more than k, limiting how big a jump is allowed.

![](../images/longest-increasing-subsequence-ii/1785408701973-50584731.png)

*dp indexed by value: dp[num] = 1 + the best dp value in [num-k, num-1]*

---

## 4. Understand with Examples

### Example: nums = [4, 2, 1, 4, 3, 4, 5, 8, 15], k = 3

The subsequence 1, 3, 4, 5, 8 (or similar) is strictly increasing with every consecutive gap at most 3, giving a length of 5.

---

## 5. How Should We Think?

Before applying the classic O(n squared) LIS dynamic programming directly, notice that indexing the DP by VALUE, rather than array position, turns the transition into a range-max query, answerable efficiently with a segment tree.

> 💡 **Building the Intuition**
> 
> Observation 1: Define dp[v] as the length of the best valid subsequence that ends with the value v.  
>   
> Observation 2: For the current number, num, its dp value is 1 plus the maximum dp value among all values in the range [num minus k, num minus 1], since any of those could be the previous element in the subsequence.  
>   
> Observation 3: A plain array scan for this range-max would still cost O(k) or O(n) per element, giving O(n squared) overall, no better than the classic LIS DP.  
>   
> Observation 4: A segment tree over the VALUE range (indexed by value, not array position) supports both this range-max query and updating dp[num] after processing it, both in O(log maxValue).

This leads to a value-indexed segment tree: for each num in nums, query the maximum dp value in [num minus k, num minus 1], set dp[num] to 1 plus that, and update the segment tree at position num.

---

## 6. Brute Force Solution

Use the classic O(n squared) LIS dynamic programming, adapted to also check the "gap at most k" condition.

### Step by step algorithm

- For each index i, consider every earlier index j.
- If nums[j] is less than nums[i] and nums[i] minus nums[j] is at most k, dp[i] can be dp[j] plus 1.
- Take the maximum dp[i] over all valid j, and the overall answer is the maximum dp value across all i.

**python**

```python
def length_of_lis(nums, k):
    n = len(nums)
    dp = [1] * n
    for i in range(n):
        for j in range(i):                              # scan every earlier element directly
            if nums[j] < nums[i] and nums[i] - nums[j] <= k:
                dp[i] = max(dp[i], dp[j] + 1)
    return max(dp)
```

**java**

```java
public class Main {
    static int lengthOfLIS(int[] nums, int k) {
        int n = nums.length;
        int[] dp = new int[n];
        Arrays.fill(dp, 1);
        int best = 1;
        for (int i = 0; i < n; i++) {
            for (int j = 0; j < i; j++) {                    // scan every earlier element directly
                if (nums[j] < nums[i] && nums[i] - nums[j] <= k) {
                    dp[i] = Math.max(dp[i], dp[j] + 1);
                }
            }
            best = Math.max(best, dp[i]);
        }
        return best;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int lengthOfLIS(vector<int>& nums, int k) {
    int n = nums.size();
    vector<int> dp(n, 1);
    int best = 1;
    for (int i = 0; i < n; i++) {
        for (int j = 0; j < i; j++) {                        // scan every earlier element directly
            if (nums[j] < nums[i] && nums[i] - nums[j] <= k) {
                dp[i] = max(dp[i], dp[j] + 1);
            }
        }
        best = max(best, dp[i]);
    }
    return best;
}
```

### Why the code is written this way

- Every earlier index is checked directly for every current index, exactly the classic O(n squared) LIS DP, with an extra gap condition.
- This does not use the fact that only VALUES within k of the current one are ever relevant, checking all earlier indices regardless of their value.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(n squared), the classic LIS DP complexity.  
> **Space:** O(n) for the dp array.

**Limitation:** with n up to 10000, O(n squared) is 100 million operations, likely too slow; the DP transition should be reformulated to use a fast range query instead of scanning every earlier element.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why scanning every earlier element is wasteful: only elements with VALUES in [num minus k, num minus 1] are ever relevant to extending a subsequence ending at num, not every earlier array position regardless of value.  
>   
> What structure supports fast value-range queries: a segment tree indexed by VALUE (not array position), storing the best dp value achieved so far for each value, supporting range-max queries and point updates.  
>   
> How the DP transition becomes a query: for the current num, query the segment tree for the maximum dp value in [num minus k, num minus 1]; the current element's dp value is 1 plus that (or just 1 if the range is empty).  
>   
> The core idea: process nums left to right, querying and then updating a value-indexed segment tree, giving O(log maxValue) per element.

Build a segment tree over the range of possible values. For each num in nums, in order, query the segment tree for the maximum stored value in [num minus k, num minus 1] (clamped to valid bounds); set the current subsequence length to 1 plus that query result, track the overall best length, and update the segment tree at position num with this length (if it improves the stored value there).

---

## 9. Optimized Solution

![](../images/longest-increasing-subsequence-ii/1785408705196-167437762.png)

*Optimized flow: value-indexed segment tree, range-max query then point update per element*

**python**

```python
class SegTree:
    def __init__(self, size):
        self.n = size
        self.tree = [0] * (4 * (size + 1))

    def update(self, node, start, end, idx, val):
        if start == end:
            self.tree[node] = max(self.tree[node], val)
            return
        mid = (start + end) // 2
        if idx <= mid:
            self.update(2 * node + 1, start, mid, idx, val)
        else:
            self.update(2 * node + 2, mid + 1, end, idx, val)
        self.tree[node] = max(self.tree[2 * node + 1], self.tree[2 * node + 2])

    def query(self, node, start, end, l, r):
        if r < start or end < l or l > r:
            return 0
        if l <= start and end <= r:
            return self.tree[node]
        mid = (start + end) // 2
        return max(self.query(2 * node + 1, start, mid, l, r),
                   self.query(2 * node + 2, mid + 1, end, l, r))


def length_of_lis(nums, k):
    max_val = max(nums)
    seg = SegTree(max_val)
    best = 0
    for num in nums:
        lo, hi = max(0, num - k), num - 1
        prev_best = seg.query(0, 0, max_val, lo, hi) if hi >= lo else 0   # range-max query, O(log maxVal)
        length = prev_best + 1
        best = max(best, length)
        seg.update(0, 0, max_val, num, length)                            # point update, O(log maxVal)
    return best
```

**java**

```java
public class Main {
    static int[] tree;

    static void update(int node, int start, int end, int idx, int val) {
        if (start == end) { tree[node] = Math.max(tree[node], val); return; }
        int mid = (start + end) / 2;
        if (idx <= mid) update(2 * node + 1, start, mid, idx, val);
        else update(2 * node + 2, mid + 1, end, idx, val);
        tree[node] = Math.max(tree[2 * node + 1], tree[2 * node + 2]);
    }

    static int query(int node, int start, int end, int l, int r) {
        if (r < start || end < l || l > r) return 0;
        if (l <= start && end <= r) return tree[node];
        int mid = (start + end) / 2;
        return Math.max(query(2 * node + 1, start, mid, l, r), query(2 * node + 2, mid + 1, end, l, r));
    }

    static int lengthOfLIS(int[] nums, int k) {
        int maxVal = 0;
        for (int x : nums) maxVal = Math.max(maxVal, x);
        tree = new int[4 * (maxVal + 1)];
        int best = 0;
        for (int num : nums) {
            int lo = Math.max(0, num - k), hi = num - 1;
            int prevBest = hi >= lo ? query(0, 0, maxVal, lo, hi) : 0;   // range-max query
            int length = prevBest + 1;
            best = Math.max(best, length);
            update(0, 0, maxVal, num, length);                             // point update
        }
        return best;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<int> tree;

void update(int node, int start, int end, int idx, int val) {
    if (start == end) { tree[node] = max(tree[node], val); return; }
    int mid = (start + end) / 2;
    if (idx <= mid) update(2 * node + 1, start, mid, idx, val);
    else update(2 * node + 2, mid + 1, end, idx, val);
    tree[node] = max(tree[2 * node + 1], tree[2 * node + 2]);
}

int query(int node, int start, int end, int l, int r) {
    if (r < start || end < l || l > r) return 0;
    if (l <= start && end <= r) return tree[node];
    int mid = (start + end) / 2;
    return max(query(2 * node + 1, start, mid, l, r), query(2 * node + 2, mid + 1, end, l, r));
}

int lengthOfLIS(vector<int>& nums, int k) {
    int maxVal = *max_element(nums.begin(), nums.end());
    tree.assign(4 * (maxVal + 1), 0);
    int best = 0;
    for (int num : nums) {
        int lo = max(0, num - k), hi = num - 1;
        int prevBest = hi >= lo ? query(0, 0, maxVal, lo, hi) : 0;   // range-max query
        int length = prevBest + 1;
        best = max(best, length);
        update(0, 0, maxVal, num, length);                              // point update
    }
    return best;
}
```

### Why This Works

Indexing the DP by value, rather than array position, means "the best subsequence length ending in a value within k of num" is exactly a range-max query over [num minus k, num minus 1] in this value-indexed structure. A segment tree supports both this range-max query and the point update (recording the newly computed length at position num) in O(log maxValue), replacing the O(n) or O(k) scan the naive DP would need.

> **Time and Space Complexity**
> 
> **Time:** O(n log maxValue), one query and one update per element.  
> **Space:** O(maxValue) for the segment tree.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (classic O(n squared) LIS DP) | O(n squared) | O(n) | Correct, but too slow for n up to 10000. |
| Optimized (value-indexed segment tree) | O(n log maxValue) | O(maxValue) | The expected answer, a genuine complexity class improvement. |

---

## 11. Key Takeaways

Longest Increasing Subsequence II shows how indexing a DP by VALUE instead of array position can turn an O(n) or O(k) scan into an O(log maxValue) segment tree range query, a powerful and reusable technique whenever a DP transition depends on a range of values rather than a range of positions.

### Common Mistakes

- Indexing the segment tree by array position instead of by VALUE, which would not correctly support the "value within k" range query.
- Forgetting to clamp the query range to valid bounds (not going below 0) when num is smaller than k.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| k is very large (larger than the value range) | Behaves like plain LIS with no gap restriction. |
| All values strictly increasing already, with small gaps | The whole array can be one subsequence. |

### Interview Tips

Explaining why the DP is indexed by VALUE rather than position, and how that transforms the transition into a segment tree range-max query, demonstrates a strong understanding of this less common but powerful technique.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"n squared is too slow here"**, think: index the DP by value instead of position, and use a segment tree for the range-max transition.

### Interview Follow-up Questions

- How would you reconstruct the actual subsequence, not just its length?
- How does this value-indexed segment tree technique generalize to other DP problems with range-based transitions?

### Pattern Connections

- Longest Increasing Subsequence, the base problem this extends with the added gap constraint.
- Any DP problem where indexing by value (with a segment tree) replaces indexing by position (with a plain array scan).

> **Complexity Summary**
> 
> The brute force runs in O(n squared) time; the optimized value-indexed segment tree approach runs in O(n log maxValue) time. Space is O(n) for the brute force and O(maxValue) for the optimized approach.

---

## 12. Final Summary

- **Pattern:** a DP indexed by value, using a segment tree for range-max transitions instead of a plain array scan.
- **Core Idea:** maintain the best subsequence length ending in each value, in a segment tree indexed by value; for each num, query the max in [num-k, num-1], add 1, and update the tree at num.
- **Time:** O(n squared) for the brute force, O(n log maxValue) for the optimized approach.
- **Space:** O(n) for the brute force, O(maxValue) for the optimized approach.
- **Most Important Observation:** indexing the DP by value, not array position, turns the transition into a value-range query, answerable with a segment tree.
- **Interview Difficulty:** a strong signal problem for recognizing value-indexed DP with segment tree acceleration.
- **One line memory trick:** DP indexed by value, segment tree range-max for the transition.

---

# Practice in the code editor

## Problem

You are given an integer array nums and an integer k.

Find the longest subsequence of nums that meets the following requirements:
- The subsequence is strictly increasing and
- The difference between adjacent elements in the subsequence is at most k.

Return the length of the longest subsequence that meets the requirements.

A subsequence is an array that can be derived from another array by deleting some or no elements without changing the order of the remaining elements. A single element is always a valid subsequence, so the answer is at least 1.

Input format: The first line contains two integers n and k, where n is the length of nums. The second line contains the n integers of nums separated by spaces.

Output format: Print a single integer, the length of the longest valid subsequence.

## Examples

**Example 1**

```
Input:  nums = [4,2,1,4,3,4,5,8,15], k = 3
Output: 5
```

The longest subsequence that meets the requirements is [1,3,4,5,8]. The subsequence has a length of 5, so we return 5. Note that the subsequence [1,3,4,5,8,15] does not meet the requirements because 15 - 8 = 7 is larger than 3.
**Example 2**

```
Input:  nums = [1,5], k = 1
Output: 1
```

The longest subsequence that meets the requirements is [1] (or [5]). 5 - 1 = 4 is larger than k = 1, so both elements cannot be used together.

## Constraints

- `1 <= nums.length <= 10^5`
- `1 <= nums[i], k <= 10^5`

## Hints

<details><summary>Hint 1</summary>

Define dp[v] as the best subsequence length ending in value v.

</details>

<details><summary>Hint 2</summary>

dp[num] = 1 + the maximum dp value in the range [num-k, num-1].

</details>

<details><summary>Hint 3</summary>

Use a segment tree indexed by VALUE to answer this range-max query and update it efficiently.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n, k;
    cin >> n >> k;
    vector<int> nums(n);
    for (int i = 0; i < n; i++) cin >> nums[i];

    // Write your solution here.
    // Print the length of the longest valid subsequence.

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int n = sc.nextInt(), k = sc.nextInt();
        int[] nums = new int[n];
        for (int i = 0; i < n; i++) nums[i] = sc.nextInt();

        // Write your solution here.
        // Print the length of the longest valid subsequence.
    }
}

```

**python**

```python
def main():
    n, k = map(int, input().split())
    nums = list(map(int, input().split()))

    # Write your solution here.
    # Print the length of the longest valid subsequence.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const [n, k] = data[0].split(/\s+/).map(Number);
const nums = data[1].split(/\s+/).map(Number);

// Write your solution here.
// Print the length of the longest valid subsequence.

```

## Sample test cases

**Test 1**

Input:

```
9 3
4 2 1 4 3 4 5 8 15
```

Expected output:

```
5
```

