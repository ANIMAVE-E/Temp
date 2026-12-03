# Constrained Subsequence Sum

Difficulty: **Advanced** · Level 3 · 10 min read · Tags: Queue, Dynamic Programming, Monotonic Deque · Category: Queues

> Find the maximum sum subsequence where consecutive picks are at most k apart, using DP accelerated by a monotonic decreasing deque.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/constrained-subsequence-sum  
Code editor: https://algorithmxlr8.io/solve-dsa/constrained-subsequence-sum

## 1. Problem Statement

Given an integer array nums and an integer k, return the maximum sum of a non-empty subsequence such that for every two consecutive chosen elements at original indices i and j (i < j), j - i <= k. In other words, any gap between two chosen elements can be at most k - 1 unchosen elements.

![](../images/constrained-subsequence-sum/1785058693984-258358466.png)

*A monotonic deque finds the best usable previous dp value within the last k positions in O(1) amortized.*

| Field | Details |
|---|---|
| Input | nums[] (can contain negatives), k (maximum index gap between consecutive chosen elements) |
| Constraint | A chosen subsequence must have consecutive picks at most k indices apart |
| Goal | Maximize the sum of the chosen elements |
| Note | The subsequence must be non-empty, so even an all-negative array has a valid answer (the single largest element) |

---

## 2. Pattern Detection

This is structurally identical to Jump Game VI: define dp[i] as the best subsequence sum ending exactly at index i, where dp[i] depends on the maximum dp value among the last k positions. The only difference is that here, starting fresh at i (ignoring all previous elements) is always allowed, since the subsequence does not have to start at index 0.

> 💡 **Connection**
> 
> Whenever a recurrence needs "the maximum of the last k dp values," reach for a monotonic decreasing deque, exactly the Sliding Window Maximum technique.

---

## 3. Understand the Problem

Picture a hiker along a trail collecting bonus points at each marker, but any two consecutive collected bonuses must be within k markers of each other. Some bonuses are negative bad markers. The hiker wants to choose which markers to stop at to maximize total points, and can always choose to simply start over from any point if everything collected so far would only drag the total down.

![](../images/constrained-subsequence-sum/1785058695751-522252920.png)

*A fresh start beats carrying forward a negative running total.*

- dp[i] represents the best achievable subsequence sum that ends by definitely including index i.
- dp[i] = nums[i] + max(0, best dp value among indices i-k through i-1); the max with 0 represents the option to start the subsequence fresh at i.
- The final answer is the maximum dp[i] over all i, since the best subsequence can end anywhere.

---

## 4. Understand with Examples

nums = [10, 2, -10, 5, 20], k = 2.

| i | nums[i] | Best dp in window [i-k, i-1] | dp[i] | Running best |
|---|---|---|---|---|
| 0 | 10 | 0 (no window) | 10 | 10 |
| 1 | 2 | 10 | 12 | 12 |
| 2 | -10 | 12 | 2 | 12 |
| 3 | 5 | 12 (window is indices 1,2: dp=12,2) | 17 | 17 |
| 4 | 20 | 17 (window is indices 2,3: dp=2,17) | 37 | 37 |

> **Answer**
> 
> The maximum dp value is 37, achieved at i=4 by the subsequence [10, 2, 5, 20] (indices 0,1,3,4, each consecutive gap at most k=2), matching the expected output.

---

## 5. How Should We Think?

A direct DP recurrence computes dp[i] by scanning back up to k previous dp values to find the best one to extend from. This is correct but re-scans overlapping windows repeatedly.

Since the window slides forward by one each step and only the MAXIMUM matters, a monotonic decreasing deque maintains exactly the useful candidates: indices still within the last k positions, kept in decreasing order of their dp value, so the front of the deque is always the best usable predecessor. This is precisely the Sliding Window Maximum technique applied inside a DP recurrence.

---

## 6. Brute Force Solution

For each index i, scan the previous k dp values directly to find the best one to extend from, taking max(0, that best value) to allow starting fresh.

**python**

```python
def constrained_subset_sum(nums, k):
    n = len(nums)
    dp = [0] * n
    dp[0] = nums[0]
    best = dp[0]

    for i in range(1, n):
        best_prev = 0
        for j in range(max(0, i - k), i):
            best_prev = max(best_prev, dp[j])
        dp[i] = nums[i] + max(0, best_prev)
        best = max(best, dp[i])

    return best


if __name__ == "__main__":
    print(constrained_subset_sum([10, 2, -10, 5, 20], 2))
    print(constrained_subset_sum([-1, -2, -3], 1))
```

**java**

```java
import java.util.*;

public class Main {
    static int constrainedSubsetSum(int[] nums, int k) {
        int n = nums.length;
        int[] dp = new int[n];
        dp[0] = nums[0];
        int best = dp[0];

        for (int i = 1; i < n; i++) {
            int bestPrev = 0;
            for (int j = Math.max(0, i - k); j < i; j++) {
                bestPrev = Math.max(bestPrev, dp[j]);
            }
            dp[i] = nums[i] + Math.max(0, bestPrev);
            best = Math.max(best, dp[i]);
        }
        return best;
    }

    public static void main(String[] args) {
        System.out.println(constrainedSubsetSum(new int[]{10, 2, -10, 5, 20}, 2));
        System.out.println(constrainedSubsetSum(new int[]{-1, -2, -3}, 1));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int constrainedSubsetSum(vector<int>& nums, int k) {
    int n = nums.size();
    vector<int> dp(n);
    dp[0] = nums[0];
    int best = dp[0];

    for (int i = 1; i < n; i++) {
        int bestPrev = 0;
        for (int j = max(0, i - k); j < i; j++) {
            bestPrev = max(bestPrev, dp[j]);
        }
        dp[i] = nums[i] + max(0, bestPrev);
        best = max(best, dp[i]);
    }
    return best;
}

int main() {
    vector<int> nums1 = {10, 2, -10, 5, 20};
    cout << constrainedSubsetSum(nums1, 2) << endl;
    vector<int> nums2 = {-1, -2, -3};
    cout << constrainedSubsetSum(nums2, 1) << endl;
    return 0;
}
```

---

## 7. Analyze the Brute Force

| Metric | Value | Why |
|---|---|---|
| Time | O(n * k) | Each of n positions scans up to k previous dp values |
| Space | O(n) | The dp array |

> **Bottleneck**
> 
> When k is large (up to 10^5), rescanning the same window repeatedly as it slides forward by one each step is wasted work, since most of the window is shared between consecutive steps.

---

## 8. Optimize the Solution

Maintain a monotonic decreasing deque of indices whose dp values are in decreasing order. Before computing dp[i], evict indices that have fallen outside the k-window from the front. The front of the deque is then the best usable predecessor, giving dp[i] in O(1). After computing dp[i], evict any indices from the back whose dp value is dominated (less than or equal to dp[i]), since they can never be the best choice again while i remains in range, then push i.

- Evict stale indices (outside the k-window) from the front before reading the best value.
- Compute dp[i] = nums[i] + max(0, dp value at the deque's front).
- Evict dominated indices from the back, then push i, keeping the deque decreasing.

---

## 9. Optimized Solution

**python**

```python
from collections import deque


def constrained_subset_sum(nums, k):
    n = len(nums)
    dp = [0] * n
    dq = deque()
    best = float('-inf')

    for i in range(n):
        while dq and dq[0] < i - k:
            dq.popleft()
        best_prev = max(0, dp[dq[0]]) if dq else 0
        dp[i] = nums[i] + best_prev
        best = max(best, dp[i])
        while dq and dp[dq[-1]] <= dp[i]:
            dq.pop()
        dq.append(i)

    return best


if __name__ == "__main__":
    print(constrained_subset_sum([10, 2, -10, 5, 20], 2))
    print(constrained_subset_sum([-1, -2, -3], 1))
```

**java**

```java
import java.util.*;

public class Main {
    static int constrainedSubsetSum(int[] nums, int k) {
        int n = nums.length;
        int[] dp = new int[n];
        Deque<Integer> dq = new ArrayDeque<>();
        int best = Integer.MIN_VALUE;

        for (int i = 0; i < n; i++) {
            while (!dq.isEmpty() && dq.peekFirst() < i - k) dq.pollFirst();
            int bestPrev = dq.isEmpty() ? 0 : Math.max(0, dp[dq.peekFirst()]);
            dp[i] = nums[i] + bestPrev;
            best = Math.max(best, dp[i]);
            while (!dq.isEmpty() && dp[dq.peekLast()] <= dp[i]) dq.pollLast();
            dq.addLast(i);
        }
        return best;
    }

    public static void main(String[] args) {
        System.out.println(constrainedSubsetSum(new int[]{10, 2, -10, 5, 20}, 2));
        System.out.println(constrainedSubsetSum(new int[]{-1, -2, -3}, 1));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int constrainedSubsetSum(vector<int>& nums, int k) {
    int n = nums.size();
    vector<int> dp(n);
    deque<int> dq;
    int best = INT_MIN;

    for (int i = 0; i < n; i++) {
        while (!dq.empty() && dq.front() < i - k) dq.pop_front();
        int bestPrev = dq.empty() ? 0 : max(0, dp[dq.front()]);
        dp[i] = nums[i] + bestPrev;
        best = max(best, dp[i]);
        while (!dq.empty() && dp[dq.back()] <= dp[i]) dq.pop_back();
        dq.push_back(i);
    }
    return best;
}

int main() {
    vector<int> nums1 = {10, 2, -10, 5, 20};
    cout << constrainedSubsetSum(nums1, 2) << endl;
    vector<int> nums2 = {-1, -2, -3};
    cout << constrainedSubsetSum(nums2, 1) << endl;
    return 0;
}
```

---

## 10. Complexity Comparison

| Approach | Time | Space |
|---|---|---|
| Brute Force, rescan last k values | O(n * k) | O(n) |
| Optimized, monotonic deque | O(n) | O(n) |

---

## 11. Key Takeaways

- A DP recurrence needing "the max of the last k dp values" is a monotonic-deque sliding-window-maximum problem in disguise.
- Allowing max(0, ...) in a DP transition encodes "starting fresh is always an option," letting negative runs be discarded.
- This exact deque-accelerated DP pattern reapplies whenever a bounded lookback window feeds into a running optimum.

---

## 12. Final Summary

Constrained Subsequence Sum is solved with dp[i] = nums[i] + max(0, best dp value within the last k indices), accelerated from O(n*k) to O(n) by tracking that windowed maximum with a monotonic decreasing deque, the same technique used in Sliding Window Maximum and Jump Game VI.

---

# Practice in the code editor

## Problem

Given an integer array nums and an integer k, return the maximum sum of a non-empty subsequence of that array such that for every two consecutive integers in the subsequence, nums[i] and nums[j], where i < j, the condition j - i <= k is satisfied.

A subsequence of an array is obtained by deleting some number of elements (can be zero) from the array, leaving the remaining elements in their original order.

Notes:
- The subsequence must contain at least one element, so when every number is negative the answer is the largest single element.
- The gap rule only applies between consecutive chosen elements. The first chosen element may be anywhere in the array, and so may the last.

Input format: the first line contains two integers n and k. The second line contains the n integers of nums separated by spaces.

Output format: print a single integer, the maximum possible sum.

## Examples

**Example 1**

```
Input:  nums = [10,2,-10,5,20], k = 2
Output: 37
```

The subsequence is [10, 2, 5, 20]. Consecutive chosen indices are 0, 1, 3, 4, so no gap is larger than 2, and the sum is 37.
**Example 2**

```
Input:  nums = [-1,-2,-3], k = 1
Output: -1
```

The subsequence must be non-empty, so we choose the largest number, -1.
**Example 3**

```
Input:  nums = [10,-2,-10,-5,20], k = 2
Output: 23
```

The subsequence is [10, -2, -5, 20] at indices 0, 1, 3, 4. Skipping -2 is not possible because the gap from index 0 to index 3 would be 3, which is larger than k.

## Constraints

- `1 <= k <= nums.length <= 10^5`
- `-10^4 <= nums[i] <= 10^4`

## Hints

<details><summary>Hint 1</summary>

Define dp[i] as the best subsequence sum that ends by definitely including index i.

</details>

<details><summary>Hint 2</summary>

dp[i] = nums[i] + max(0, best dp value among indices i-k to i-1); the max with 0 allows starting a fresh subsequence at i.

</details>

<details><summary>Hint 3</summary>

Maintain a monotonic decreasing deque of indices by dp value to find that windowed maximum in O(1) amortized, exactly like Sliding Window Maximum.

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
    // dp[i] = nums[i] + max(0, best dp value among the last k indices).
    // Use a monotonic decreasing deque (Sliding Window Maximum style)
    // to find that best value in O(1) amortized. Print the max dp[i].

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
        int k = sc.nextInt();
        int[] nums = new int[n];
        for (int i = 0; i < n; i++) nums[i] = sc.nextInt();

        // Write your solution here.
        // dp[i] = nums[i] + max(0, best dp value among the last k indices).
        // Use a monotonic decreasing deque (Sliding Window Maximum style)
        // to find that best value in O(1) amortized. Print the max dp[i].
    }
}

```

**python**

```python
def main():
    n, k = map(int, input().split())
    nums = list(map(int, input().split()))

    # Write your solution here.
    # dp[i] = nums[i] + max(0, best dp value among the last k indices).
    # Use a monotonic decreasing deque (Sliding Window Maximum style)
    # to find that best value in O(1) amortized. Print the max dp[i].


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const [n, k] = data[0].split(' ').map(Number);
const nums = data[1].split(' ').map(Number);

// Write your solution here.
// dp[i] = nums[i] + max(0, best dp value among the last k indices).
// Use a monotonic decreasing deque (Sliding Window Maximum style)
// to find that best value in O(1) amortized. Print the max dp[i].

```

## Sample test cases

**Test 1**

Input:

```
5 2
10 2 -10 5 20
```

Expected output:

```
37
```
**Test 2**

Input:

```
3 1
-1 -2 -3
```

Expected output:

```
-1
```
**Test 3**

Input:

```
5 2
10 -2 -10 -5 20
```

Expected output:

```
23
```

