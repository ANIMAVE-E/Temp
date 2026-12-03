# Partition to K Equal Sum Subsets

Difficulty: **Advanced** · Level 2 · 11 min read · Tags: backtracking, array, recursion · Category: Recursion And Backtracking

> Brute force to optimized: assigning elements to buckets independently versus sort-descending, fill-one-bucket-at-a-time backtracking with strong pruning.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/partition-to-k-equal-sum-subsets  
Code editor: https://algorithmxlr8.io/solve-dsa/partition-to-k-equal-sum-subsets

## 1. Problem Statement

**Problem Summary:** Given an integer array nums and an integer k, return true if it is possible to divide this array into k non-empty subsets whose sums are all equal, using every element exactly once across all subsets.

![](../images/partition-to-k-equal-sum-subsets/1785416415530-908281834.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | nums (array of positive integers), k (number of equal-sum subsets required) |
| Output | true if such a partition exists, false otherwise |
| Goal | Determine feasibility of splitting into k groups of equal sum, using backtracking with strong pruning |
| Constraints | 1 <= k <= nums.length <= 16 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Partition into k groups with equal sum" | First compute the required target sum per group (total / k); then backtrack, filling one group at a time |
| Small n (up to 16), NP-hard-flavored partitioning | Backtracking with aggressive pruning (skip overflowing sums, skip duplicate failed attempts, sort descending first) |

---

## 3. Understand the Problem

Before attempting any partition, the total sum of nums must be evenly divisible by k; otherwise no equal-sum partition can exist. If it is divisible, the target sum for each of the k subsets is total/k, and the challenge becomes finding whether the elements can actually be grouped to hit that target exactly, k times.

> **Analogy: Splitting a Group of Friends' Expenses Evenly**
> 
> Picture k friends who each paid for different items, and wanting to regroup the ITEMS (not the friends) into k bags so each bag totals the exact same amount. This problem asks whether such an equal regrouping is even possible.

![](../images/partition-to-k-equal-sum-subsets/1785416418499-237142647.png)

*First check total mod k, then compute the required per-subset target sum*

---

## 4. Understand with Examples

### Example: nums = [4, 3, 2, 3, 5, 2, 1], k = 4

Result: true. Total is 20, target per subset is 5: {4,1}, {3,2}, {2,3}, {5} all sum to 5, so 4 equal subsets exist.

---

## 5. How Should We Think?

Before trying every possible assignment of elements to k labeled buckets, notice that sorting elements DESCENDING first (so large, hard-to-place elements are handled early) and filling one bucket completely before starting the next, with aggressive pruning, dramatically reduces the search space compared to a naive bucket-by-bucket assignment.

> 💡 **Building the Intuition**
> 
> Observation 1: If total sum is not evenly divisible by k, or the single largest element exceeds the target sum, the answer is immediately false, no search needed.  
>   
> Observation 2: Filling ONE bucket completely (reaching exactly the target sum) before moving on to start the next bucket, rather than deciding bucket assignments for all elements simultaneously, keeps the recursive state small (just "which elements are used" and "current bucket's running sum").  
>   
> Observation 3: Sorting elements in DESCENDING order before starting means large elements are placed first, when the most bucket space is available, failing fast if a large element cannot fit anywhere, a much stronger and earlier-triggered pruning signal.  
>   
> Observation 4: When trying candidates for the current bucket, if adding a candidate would overflow the target sum, skip it (prune); additionally, if the CURRENT bucket is still empty and a candidate fails to lead to a solution, there is no point trying an identical-value candidate afterward (it would fail the exact same way), so that branch can be pruned immediately (implemented as a "break" when currentSum is 0, since a failing first element makes the whole partition impossible from this state, given elements are tried in a fixed order without needing to try alternate identical values).

This leads to computing the target sum per bucket, sorting nums descending, and backtracking by filling one bucket at a time, using multiple pruning rules (overflow skip, largest-element-first, empty-bucket-fail-fast) to keep the search efficient.

---

## 6. Brute Force Solution

Assign every element to one of k buckets (using k-ary choices per element), then check whether all k bucket sums come out equal to total/k.

### Step by step algorithm

- Assign every element in nums to one of k buckets (k choices per element).
- After all assignments are made, compute each bucket's sum.
- Return true if every bucket has an equal sum (and none are empty), for any assignment.

**python**

```python
def can_partition_k_subsets_brute(nums, k):
    total = sum(nums)
    if total % k != 0:
        return False
    target = total // k
    buckets = [0] * k
    n = len(nums)

    def assign(i):
        if i == n:
            return all(b == target for b in buckets)          # check ALL buckets at the end
        for j in range(k):
            buckets[j] += nums[i]
            if buckets[j] <= target and assign(i + 1):
                return True
            buckets[j] -= nums[i]
        return False

    return assign(0)
```

**java**

```java
public class Main {
    static int[] buckets;
    static int target, n;

    static boolean canPartitionKSubsetsBrute(int[] nums, int k) {
        int total = 0;
        for (int x : nums) total += x;
        if (total % k != 0) return false;
        target = total / k;
        buckets = new int[k];
        n = nums.length;
        return assign(nums, 0);
    }

    static boolean assign(int[] nums, int i) {
        if (i == nums.length) {
            for (int b : buckets) if (b != target) return false;   // check ALL buckets at the end
            return true;
        }
        for (int j = 0; j < buckets.length; j++) {
            buckets[j] += nums[i];
            if (buckets[j] <= target && assign(nums, i + 1)) return true;
            buckets[j] -= nums[i];
        }
        return false;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<int> buckets;
int target;

bool assignFn(vector<int>& nums, int i) {
    if (i == (int)nums.size()) {
        for (int b : buckets) if (b != target) return false;      // check ALL buckets at the end
        return true;
    }
    for (int j = 0; j < (int)buckets.size(); j++) {
        buckets[j] += nums[i];
        if (buckets[j] <= target && assignFn(nums, i + 1)) return true;
        buckets[j] -= nums[i];
    }
    return false;
}

bool canPartitionKSubsetsBrute(vector<int>& nums, int k) {
    int total = accumulate(nums.begin(), nums.end(), 0);
    if (total % k != 0) return false;
    target = total / k;
    buckets.assign(k, 0);
    return assignFn(nums, 0);
}
```

### Why the code is written this way

- Trying every element against every bucket independently explores k^n possible assignments in the worst case, without the stronger structural pruning available.
- It still prunes bucket overflow, but misses the much more effective "fill one bucket completely, in descending order" strategy.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(k^n) worst case, n elements each with k bucket choices.  
> **Space:** O(n) recursion depth, O(k) for the bucket sums.

**Limitation:** assigning elements to buckets independently, without a fixed fill-order or descending-sort strategy, misses opportunities to fail fast on large elements and prune symmetric/duplicate attempts early.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why sorting descending matters: large elements are the hardest to place (fewest buckets can accommodate them without overflowing), so placing them FIRST causes infeasible branches to fail immediately, rather than after many small elements have already been placed.  
>   
> Why filling one bucket completely (instead of juggling all k buckets' partial sums at once) helps: it reduces the branching decision at each step to "which remaining element goes into the CURRENT bucket," reusing the same recursive call structure once a bucket fills up and the next one starts fresh.  
>   
> Why the "empty bucket, first candidate fails" pruning rule is valid: if starting a fresh bucket with the very first (largest remaining) candidate cannot lead to a solution, no other arrangement of the remaining elements into this fresh bucket can succeed either, given the fixed processing order, since every other combination for this bucket would have been reachable via a permutation of these same failed attempts.  
>   
> The core idea: precompute the target, sort descending, then backtrack by filling buckets one at a time with strong pruning rules.

Sort nums descending. Backtrack: fill the current bucket by trying remaining unused elements (skipping any that would overflow the target); once a bucket reaches exactly the target sum, start a fresh bucket; succeed once k buckets are completed.

---

## 9. Optimized Solution

### Dry run for nums = [4, 3, 2, 3, 5, 2, 1] sorted descending = [5,4,3,3,2,2,1], k=4, target=5

| Bucket being filled | Elements chosen | Sum reached |
|---|---|---|
| Bucket 1 | 5 | 5 (done) |
| Bucket 2 | 4, 1 | 5 (done) |
| Bucket 3 | 3, 2 | 5 (done) |
| Bucket 4 | 3, 2 | 5 (done) -> all 4 buckets filled, return true |

![](../images/partition-to-k-equal-sum-subsets/1785416421610-332693045.png)

*Sort descending, fill one bucket at a time, prune overflowing or redundant empty-bucket attempts*

**python**

```python
def can_partition_k_subsets(nums, k):
    total = sum(nums)
    if total % k != 0:
        return False
    target = total // k
    nums.sort(reverse=True)                          # largest first: fail fast
    if nums[0] > target:
        return False
    n = len(nums)
    used = [False] * n

    def backtrack(start_idx, current_sum, groups_formed):
        if groups_formed == k:
            return True
        if current_sum == target:
            return backtrack(0, 0, groups_formed + 1)   # start a fresh bucket
        for i in range(start_idx, n):
            if used[i] or current_sum + nums[i] > target:
                continue                                  # overflow pruning
            used[i] = True
            if backtrack(i + 1, current_sum + nums[i], groups_formed):
                return True
            used[i] = False
            if current_sum == 0:
                break                                       # empty-bucket fail-fast pruning
        return False

    return backtrack(0, 0, 0)
```

**java**

```java
import java.util.*;

public class Main {
    static boolean[] used;
    static int target, n;

    static boolean canPartitionKSubsets(int[] numsIn, int k) {
        int[] nums = numsIn.clone();
        int total = 0;
        for (int x : nums) total += x;
        if (total % k != 0) return false;
        target = total / k;
        Arrays.sort(nums);
        for (int i = 0, j = nums.length - 1; i < j; i++, j--) { int t = nums[i]; nums[i] = nums[j]; nums[j] = t; }  // descending
        if (nums[0] > target) return false;
        n = nums.length;
        used = new boolean[n];
        return backtrack(nums, 0, 0, 0, k);
    }

    static boolean backtrack(int[] nums, int startIdx, int currentSum, int groupsFormed, int k) {
        if (groupsFormed == k) return true;
        if (currentSum == target) return backtrack(nums, 0, 0, groupsFormed + 1, k);   // fresh bucket
        for (int i = startIdx; i < n; i++) {
            if (used[i] || currentSum + nums[i] > target) continue;    // overflow pruning
            used[i] = true;
            if (backtrack(nums, i + 1, currentSum + nums[i], groupsFormed, k)) return true;
            used[i] = false;
            if (currentSum == 0) break;                                  // empty-bucket fail-fast
        }
        return false;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<bool> used;
int target, n;

bool backtrack(vector<int>& nums, int startIdx, int currentSum, int groupsFormed, int k) {
    if (groupsFormed == k) return true;
    if (currentSum == target) return backtrack(nums, 0, 0, groupsFormed + 1, k);   // fresh bucket
    for (int i = startIdx; i < n; i++) {
        if (used[i] || currentSum + nums[i] > target) continue;        // overflow pruning
        used[i] = true;
        if (backtrack(nums, i + 1, currentSum + nums[i], groupsFormed, k)) return true;
        used[i] = false;
        if (currentSum == 0) break;                                      // empty-bucket fail-fast
    }
    return false;
}

bool canPartitionKSubsets(vector<int> nums, int k) {
    int total = accumulate(nums.begin(), nums.end(), 0);
    if (total % k != 0) return false;
    target = total / k;
    sort(nums.rbegin(), nums.rend());                                   // descending
    if (nums[0] > target) return false;
    n = nums.size();
    used.assign(n, false);
    return backtrack(nums, 0, 0, 0, k);
}
```

### Why This Works

Filling one bucket completely before starting the next correctly explores every distinct way to partition the elements into k equal-sum groups, since the order in which buckets are filled does not affect whether a valid partition exists. Sorting descending ensures the hardest-to-place (largest) elements are considered first, so infeasible branches fail as early as possible. The empty-bucket pruning rule is valid because, given a fixed processing order, if the very first (largest available) candidate cannot lead anywhere from an empty bucket, no other choice for that position can either, since all such choices are symmetric attempts to start the bucket fresh.

> **Time and Space Complexity**
> 
> **Time:** O(k^n) worst case in theory, but the pruning rules make this dramatically faster in practice for the given constraints (n up to 16).  
> **Space:** O(n) for the used array and recursion depth.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Assign each element to any of k buckets independently | O(k^n) worst case, weak pruning | O(n + k) | Correct, but far slower in practice without descending sort and fail-fast rules. |
| Sort descending, fill one bucket at a time with strong pruning | O(k^n) worst case, fast in practice | O(n) | The expected, standard, and practically efficient solution. |

---

## 11. Key Takeaways

Partition to K Equal Sum Subsets is a strong example of how backtracking's worst-case complexity can remain unchanged in theory, while multiple well-chosen pruning rules (descending sort, overflow skip, empty-bucket fail-fast) make it dramatically faster in practice for realistic inputs.

### Common Mistakes

- Forgetting the early exit when total is not divisible by k, or when the largest single element exceeds the target.
- Missing the empty-bucket fail-fast pruning, which is often the single most impactful optimization for this problem.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| k equals nums.length | Every element must be its own subset; only possible if all elements are equal. |
| k = 1 | Trivially true, the entire array is the one required subset. |

### Interview Tips

Explicitly stating the three key pruning rules (divisibility/largest-element check, descending sort, empty-bucket fail-fast) up front shows a strong command of backtracking optimization technique, beyond just correctness.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"partition into groups with equal sum"**, think: compute the target sum first, sort descending, then backtrack filling one bucket completely at a time.

### Interview Follow-up Questions

- How would you extend this to also return one valid partition, not just true/false?
- How would a bitmask dynamic programming approach (over subsets of used elements) compare in complexity for larger n?

### Pattern Connections

- Partition Equal Subset Sum, the k=2 special case of this same problem.
- Matchsticks to Square, a nearly identical problem (partition into exactly 4 equal-length sides).

> **Complexity Summary**
> 
> Both approaches share the same theoretical worst-case bound, but the descending-sort-plus-fail-fast-pruning version is dramatically faster in practice, which is what actually makes this problem tractable within the given constraints.

---

## 12. Final Summary

- **Pattern:** backtracking with strong pruning, filling one equal-sum bucket at a time.
- **Core Idea:** compute target = total/k, sort descending, fill buckets one at a time, prune overflowing additions and redundant empty-bucket first attempts.
- **Time:** O(k^n) worst case in theory for both, but pruning makes the optimized version fast in practice.
- **Space:** O(n) for the used array and recursion depth.
- **Most Important Observation:** descending sort plus empty-bucket fail-fast pruning is what makes this backtracking problem practically tractable.
- **Interview Difficulty:** a well-known, moderately hard backtracking problem prized for its pruning techniques.
- **One line memory trick:** target = total/k; sort big to small; fill one bucket fully before starting the next.

---

# Practice in the code editor

## Problem

Given an integer array nums and an integer k, return true if it is possible to divide this array into k non-empty subsets whose sums are all equal.

Every element must be placed in exactly one subset. If the total sum of nums is S, each subset must sum to exactly S / k, so the answer is false whenever S is not divisible by k or some element is larger than S / k. With k = 1 the answer is always true, since the whole array is one subset.

Input format: The first line contains two integers n and k, where n is the length of nums. The second line contains n space-separated integers, the elements of nums.

Output format: Print true if such a division exists, otherwise print false.

## Examples

**Example 1**

```
Input:  nums = [4,3,2,3,5,2,1], k = 4
Output: true
```

The total is 20, so each subset must sum to 5. It is possible to divide it into 4 subsets (5), (1, 4), (2, 3), (2, 3) with equal sums.
**Example 2**

```
Input:  nums = [1,2,3,4], k = 3
Output: false
```

The total is 10, which is not divisible by 3, so three equal sums are impossible.

## Constraints

- `1 <= k <= nums.length <= 16`
- `1 <= nums[i] <= 10^4`
- `The frequency of each element is in the range [1, 4]`

## Hints

<details><summary>Hint 1</summary>

If total sum is not divisible by k, or the largest element exceeds total/k, it is immediately impossible.

</details>

<details><summary>Hint 2</summary>

Sort nums descending so large elements are placed first, failing fast.

</details>

<details><summary>Hint 3</summary>

Backtrack, filling one bucket completely before starting the next; prune overflowing additions.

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
    // Print "true" or "false".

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
        // Print "true" or "false".
    }
}

```

**python**

```python
def main():
    n, k = map(int, input().split())
    nums = list(map(int, input().split()))

    # Write your solution here.
    # Print "true" or "false".


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const [n, k] = data[0].split(' ').map(Number);
const nums = data[1].split(/\s+/).map(Number);

// Write your solution here.
// Print "true" or "false".

```

## Sample test cases

**Test 1**

Input:

```
7 4
4 3 2 3 5 2 1
```

Expected output:

```
true
```

