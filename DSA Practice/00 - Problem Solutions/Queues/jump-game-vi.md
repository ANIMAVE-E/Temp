# Jump Game VI

Difficulty: **Intermediate** · Level 2 · 8 min read · Tags: queues · Category: Queues

> Brute force to optimized: rescanning the last k dp values every step versus combining DP with a monotonic decreasing deque.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/jump-game-vi  
Code editor: https://algorithmxlr8.io/solve-dsa/jump-game-vi

## 1. Problem Statement

You start at index 0 of a 0-indexed integer array nums, with an integer k. From index i, you may jump to any index in [i+1, min(n-1, i+k)]. Your score is the SUM of nums[j] for every index j you visit (including the start and end). Return the MAXIMUM score achievable reaching the last index.

![](../images/jump-game-vi/1785056809371-790736951.png)

*Dynamic programming (best score reaching each index) combined with a monotonic deque (for the max of the last k dp values) solves this in O(n)*

| Aspect | Detail |
|---|---|
| Input | An array of integers nums, and an integer k (the max jump distance) |
| Output | The maximum possible sum of visited values reaching the last index |
| Goal | Compute this maximum in a single linear pass, avoiding an O(n*k) rescanning approach |
| Constraints | 1 <= nums.length, k <= 10^5; -10^4 <= nums[i] <= 10^4 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Maximum score reaching each position," building on PREVIOUS positions' best scores | Dynamic programming: dp[i] = the best score achievable reaching index i |
| dp[i] depends on the MAXIMUM of dp values within the last k positions | A sliding window MAXIMUM query, efficiently answered by a monotonic decreasing deque, exactly as in Sliding Window Maximum |

---

## 3. Understand the Problem

The best score reaching index i is nums[i] PLUS the best score reaching any of the k positions immediately before it (since a jump of UP TO k steps can land on i from any of those); finding that best "immediately before" score is exactly a sliding window maximum query over the dp array itself.

> **Analogy: Finding the Best Total Score on a Path With a Maximum Jump Distance**
> 
> Imagine hopping across stepping stones, each worth some number of points (possibly negative), where each hop can cover UP TO k stones at once. The best possible total score upon reaching any given stone is that stone's own value, PLUS whatever the best possible score was among all the stones within jumping range BEHIND it, since you could have arrived there from any one of them.

![](../images/jump-game-vi/1785056811228-235547214.png)

*dp[i] needs the maximum dp value among the last k positions; a monotonic decreasing deque tracks this maximum incrementally as the window slides forward*

---

## 4. Understand with Examples

### Example: nums = [1,-1,-2,4,-7,3], k = 2

| Index | dp value | Why |
|---|---|---|
| 0 | 1 | The starting score, just nums[0] |
| 1 | 0 | nums[1] + max(dp[0]) = -1 + 1 = 0 (only index 0 is within k=2 reach) |
| 2 | -1 | nums[2] + max(dp[0],dp[1]) = -2 + max(1,0) = -1 |
| 3 | 4 | nums[3] + max(dp[1],dp[2]) = 4 + max(0,-1) = 4 |
| 4 | -3 | nums[4] + max(dp[2],dp[3]) = -7 + max(-1,4) = -3 |
| 5 | 7 | nums[5] + max(dp[3],dp[4]) = 3 + max(4,-3) = 7 |

> **Answer**
> 
> 7 (dp[5], the last index), matching the expected result

---

## 5. How Should We Think?

Before rescanning up to k previous dp values for EVERY position (an O(n*k) approach), notice that this "max of the last k values" query is EXACTLY the sliding window maximum problem, solvable with a monotonic decreasing deque in O(n) total.

> 💡 **Building the Intuition**
> 
> Observation 1: dp[i] (the best score reaching index i) equals nums[i] PLUS the maximum dp value among the k positions immediately before i, since a single jump of up to k steps can arrive at i from any of them.  
>   
> Observation 2: As i increases by 1, the "window" of relevant previous dp values (the last k positions) also slides forward by 1, making this structurally IDENTICAL to a sliding window maximum problem, just applied to the dp array being built incrementally rather than a fixed input array.  
>   
> Observation 3: A monotonic decreasing deque of indices (by dp VALUE) directly answers "what is the max dp value in the current window" in O(1), by simply reading its front.  
>   
> Observation 4: As each new dp[i] is computed, it must ALSO be inserted into the deque (maintaining the decreasing order, popping any smaller values it now dominates from the back), making it available for FUTURE positions' window-maximum queries.

This is dynamic programming (dp[i] = best score reaching i) combined with a monotonic decreasing deque, which efficiently answers the "max dp value in the last k positions" query needed at every step.

---

## 6. Brute Force Solution

Compute dp[i] directly by scanning back up to k previous positions and taking the maximum dp value among them, repeated for every index.

### Step by step algorithm

- Initialize dp[0] = nums[0].
- For each subsequent index i, scan the up-to-k previous positions [max(0, i-k), i-1], taking the maximum dp value among them, and set dp[i] = that maximum plus nums[i].

**python**

```python
def max_result(nums, k):
    n = len(nums)
    dp = [float('-inf')] * n
    dp[0] = nums[0]
    for i in range(1, n):
        for j in range(max(0, i - k), i):                                  # rescan up to k previous positions every single step
            dp[i] = max(dp[i], dp[j] + nums[i])
    return dp[n - 1]


if __name__ == "__main__":
    print(max_result([1, -1, -2, 4, -7, 3], 2))
```

**java**

```java
import java.util.*;

public class Main {
    int maxResult(int[] nums, int k) {
        int n = nums.length;
        int[] dp = new int[n];
        Arrays.fill(dp, Integer.MIN_VALUE);
        dp[0] = nums[0];
        for (int i = 1; i < n; i++) {
            for (int j = Math.max(0, i - k); j < i; j++) {                            // rescan up to k previous positions every single step
                dp[i] = Math.max(dp[i], dp[j] + nums[i]);
            }
        }
        return dp[n - 1];
    }

    public static void main(String[] args) {
        Main solution = new Main();
        int[] nums = {1, -1, -2, 4, -7, 3};
        System.out.println(solution.maxResult(nums, 2));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int maxResult(vector<int>& nums, int k) {
    int n = nums.size();
    vector<int> dp(n, INT_MIN);
    dp[0] = nums[0];
    for (int i = 1; i < n; i++) {
        for (int j = max(0, i - k); j < i; j++) {                                    // rescan up to k previous positions every single step
            dp[i] = max(dp[i], dp[j] + nums[i]);
        }
    }
    return dp[n - 1];
}

int main() {
    vector<int> nums = {1, -1, -2, 4, -7, 3};
    cout << maxResult(nums, 2) << endl;
    return 0;
}
```

### Why the code is written this way

- Directly scanning the last k dp values for each position implements the recurrence exactly as defined, without any additional structure.
- This correctly handles the "min(0, i-k)" boundary, since the window shrinks near the start of the array.

---

## 7. Analyze the Brute Force

Correctly computes the maximum score, since it directly applies the recurrence at every step, considering all valid previous positions.

> **Time and Space Complexity**
> 
> **Time:** O(n*k), since each of the n positions rescans up to k previous dp values.  
> **Space:** O(n), for the dp array.

**Limitation:** O(n*k) does not scale when both n and k can be up to 10^5; a monotonic deque reduces the "max of the last k values" query to O(1) amortized, achieving O(n) total.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> The brute force rescans up to k dp values for every position. Instead, maintain a monotonic decreasing deque of indices (ordered by their dp VALUES), exactly as in Sliding Window Maximum. Before computing dp[i], evict any deque entries that have fallen outside the k-window (index < i - k). The deque's front then directly gives the maximum dp value needed. After computing dp[i], insert it into the deque, popping any now-dominated (smaller-or-equal) entries from the back first.

Initialize dp[0] = nums[0] and a deque containing index 0. For i from 1 to n-1: evict deque entries with index < i - k from the front; set dp[i] = dp[deque.front] + nums[i]; then pop entries from the deque's back while their dp value is <= dp[i], and push i. Return dp[n-1].

---

## 9. Optimized Solution

Combine dynamic programming with a monotonic decreasing deque, efficiently tracking the maximum dp value within the last k positions.

### Dry run for nums = [1,-1,-2,4,-7,3], k = 2

| i | Deque before eviction | After eviction | dp[i] | Deque after insertion |
|---|---|---|---|---|
| 1 | [0] | [0] (0 >= 1-2=-1) | 0+nums[1]=1-1=0 | [0,1] (dp[1]=0 does not exceed dp[0]=1) |
| 2 | [0,1] | [0,1] (0>=0) | 1+nums[2]=1-2=-1 | [0,1,2] (dp[2]=-1 does not exceed dp[1]=0) |
| 3 | [0,1,2] | [1,2] (0<3-2=1, evicted) | 0+nums[3]=0+4=4 | [3] (dp[3]=4 dominates both dp[1]=0 and dp[2]=-1, both popped) |
| 4 | [3] | [3] (3>=4-2=2) | 4+nums[4]=4-7=-3 | [3,4] (dp[4]=-3 does not exceed dp[3]=4) |
| 5 | [3,4] | [3,4] (3>=5-2=3) | 4+nums[5]=4+3=7 | [5] (dp[5]=7 dominates both, both popped) |

> **Final answer**
> 
> dp[5] = 7, matching the expected result.

**python**

```python
from collections import deque

def max_result(nums, k):
    n = len(nums)
    dp = [0] * n
    dp[0] = nums[0]
    window = deque([0])                                                    # monotonic DECREASING deque of indices, by dp value

    for i in range(1, n):
        while window and window[0] < i - k:                                # evict indices that have fallen OUT of the k-window
            window.popleft()
        dp[i] = dp[window[0]] + nums[i]                                    # the deque's front holds the best reachable score so far
        while window and dp[window[-1]] <= dp[i]:                          # maintain decreasing order: pop anything dp[i] now dominates
            window.pop()
        window.append(i)

    return dp[n - 1]


if __name__ == "__main__":
    print(max_result([1, -1, -2, 4, -7, 3], 2))
```

**java**

```java
import java.util.*;

public class Main {
    int maxResult(int[] nums, int k) {
        int n = nums.length;
        int[] dp = new int[n];
        dp[0] = nums[0];
        Deque<Integer> window = new ArrayDeque<>();                                  // monotonic DECREASING deque of indices, by dp value
        window.addLast(0);

        for (int i = 1; i < n; i++) {
            while (!window.isEmpty() && window.peekFirst() < i - k) {                   // evict indices that have fallen OUT of the k-window
                window.pollFirst();
            }
            dp[i] = dp[window.peekFirst()] + nums[i];                                   // the deque's front holds the best reachable score so far
            while (!window.isEmpty() && dp[window.peekLast()] <= dp[i]) {               // maintain decreasing order: pop anything dp[i] now dominates
                window.pollLast();
            }
            window.addLast(i);
        }

        return dp[n - 1];
    }

    public static void main(String[] args) {
        Main solution = new Main();
        int[] nums = {1, -1, -2, 4, -7, 3};
        System.out.println(solution.maxResult(nums, 2));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int maxResult(vector<int>& nums, int k) {
    int n = nums.size();
    vector<int> dp(n);
    dp[0] = nums[0];
    deque<int> window;                                                                    // monotonic DECREASING deque of indices, by dp value
    window.push_back(0);

    for (int i = 1; i < n; i++) {
        while (!window.empty() && window.front() < i - k) {                                   // evict indices that have fallen OUT of the k-window
            window.pop_front();
        }
        dp[i] = dp[window.front()] + nums[i];                                                  // the deque's front holds the best reachable score so far
        while (!window.empty() && dp[window.back()] <= dp[i]) {                                // maintain decreasing order: pop anything dp[i] now dominates
            window.pop_back();
        }
        window.push_back(i);
    }

    return dp[n - 1];
}

int main() {
    vector<int> nums = {1, -1, -2, 4, -7, 3};
    cout << maxResult(nums, 2) << endl;
    return 0;
}
```

> **Time and Space Complexity**
> 
> **Time:** O(n): each index is pushed onto the deque exactly once and popped at most once (from either end) across the entire algorithm.  
> **Space:** O(k), for the deque (which never holds more than k+1 entries at once).

### Why This Works

The deque, at any point, holds exactly the indices within the current k-window whose dp values could STILL possibly be the maximum for some future position (any index whose dp value is ALREADY dominated by a later index's dp value is immediately popped, since it can never again be the maximum going forward). This is exactly the same reasoning as the standard sliding window maximum technique, here applied to the dp array as it is being built, one value at a time, rather than to a fixed input array.

| Case | What happens |
|---|---|
| A deque entry falls outside the k-window (index < i-k) | Evicted from the FRONT before computing dp[i] |
| A new dp[i] value dominates existing deque entries (equal or smaller) | Those entries are popped from the BACK before inserting dp[i] |
| dp[i] is computed | Directly reads the deque's (already-evicted) front, an O(1) lookup |

### Code walkthrough

- The deque stores INDICES (not dp values directly), so checking "is this index still within the k-window" during eviction is a simple index comparison.
- Eviction happens BEFORE computing dp[i] (ensuring the window is correctly up to date), while insertion happens AFTER (since dp[i] must be fully computed before it can be added to the deque).
- The final answer is simply dp[n-1], the best score reaching the very last index.

---

## 10. Complexity Comparison

| Approach | Time | Space | Notes |
|---|---|---|---|
| Brute force (rescan up to k previous dp values each step) | O(n*k) | O(n) | Correct, but does not scale when both n and k are large |
| Optimized (DP + monotonic deque) | O(n) | O(k) | Reduces the repeated "max of last k values" query to O(1) amortized |

---

## 11. Key Takeaways

When a dynamic programming recurrence needs the MAXIMUM (or minimum) among the last k computed values, a monotonic deque, applied to the dp array as it is being built, reduces what would otherwise be an O(n*k) rescanning cost to O(n) total, exactly as in the classic Sliding Window Maximum technique.

### Common mistakes

- Evicting stale deque entries AFTER computing dp[i] instead of BEFORE, which could incorrectly include an out-of-window index in the maximum calculation.
- Forgetting that the deque must be updated with the NEWLY computed dp[i] value (not the raw nums[i] value), since future positions need the best CUMULATIVE score, not just the individual array value.
- Using a strict comparison instead of <= when popping dominated entries from the back, potentially leaving redundant entries in the deque unnecessarily.

### Edge cases

| Edge case | Expected behavior |
|---|---|
| A single-element array | dp[0] = nums[0] directly, no jumps needed |
| k equal to or larger than n-1 | Every previous position is always within range, so dp[i] effectively considers the maximum of ALL prior dp values |
| All negative values | The maximum achievable score correctly reflects the least-negative path, since the DP recurrence still finds the best available option at each step |

### Interview tips

- Explicitly connecting this to Sliding Window Maximum ("the SAME technique, applied to a dp array being built incrementally") demonstrates strong pattern transfer between array problems and DP problems.

> **If The Interviewer Says This, Think This**
> 
> "DP recurrence needing the max/min of the last k computed values" points directly to combining dynamic programming with a monotonic deque.

### Interview Follow-up Questions

- How would you also RECONSTRUCT the actual path (which indices were visited), not just the maximum score? Track, alongside each dp[i], WHICH previous index it came from (the deque's front at that time), then walk backward from n-1 using those recorded predecessors.
- How does this problem relate to Sliding Window Maximum directly? It is structurally the SAME sliding-window-maximum technique, just applied to a dynamically GROWING array (the dp array), rather than a fixed, pre-given input array.
- What would change if jumps could go BACKWARD as well as forward? The problem would become significantly more complex, since dp[i] could then depend on LATER positions too, likely requiring a completely different approach (such as a full graph shortest-path algorithm) instead of a simple left-to-right DP.

### Pattern Connections

- A direct application of the monotonic deque technique from Sliding Window Maximum, here combined with dynamic programming, applied to the dp array as it is incrementally constructed.

> **Complexity Summary**
> 
> Brute force: O(n*k) time, O(n) space.  
> Optimized (DP + monotonic deque): O(n) time, O(k) space.

---

## 12. Final Summary

- **Pattern:** Dynamic programming combined with a monotonic decreasing deque (sliding window maximum)
- **Core Idea:** dp[i] = nums[i] + max(dp value among the last k positions); a monotonic deque tracks that maximum incrementally as the dp array is built, avoiding any O(k) rescanning
- **Time:** O(n)
- **Space:** O(k)
- **Most Important Observation:** This is structurally IDENTICAL to Sliding Window Maximum, just applied to a dp array being built incrementally rather than a fixed input array
- **Interview Difficulty:** Medium
- **One-line memory trick:** dp[i] = dp[deque.front] + nums[i]; evict stale front (index<i-k); pop dominated back (dp<=dp[i]); push i

---

# Practice in the code editor

## Problem

You are given a 0-indexed integer array nums and an integer k.

You are initially standing at index 0. In one move, you can jump at most k steps forward without going outside the boundaries of the array. That is, you can jump from index i to any index in the range [i + 1, min(n - 1, i + k)] inclusive.

You want to reach the last index of the array (index n - 1). Your score is the sum of all nums[j] for each index j you visited in the array.

Return the maximum score you can get.

Notes:
- Index 0 and index n - 1 are always visited, so both always count towards the score.
- Values can be negative, and you may not be able to avoid every negative value if k is small.

Input format: the first line contains two integers n and k. The second line contains n space separated integers, the elements of nums.

Output format: print a single integer, the maximum score.

## Examples

**Example 1**

```
Input:  nums = [1,-1,-2,4,-7,3], k = 2
Output: 7
```

You can choose your jumps forming the subsequence [1,-1,4,3] (indices 0, 1, 3, 5). The sum is 7.
**Example 2**

```
Input:  nums = [10,-5,-2,4,0,3], k = 3
Output: 17
```

You can choose your jumps forming the subsequence [10,4,3] (indices 0, 3, 5). The sum is 17.

## Constraints

- `1 <= nums.length, k <= 10^5`
- `-10^4 <= nums[i] <= 10^4`

## Hints

<details><summary>Hint 1</summary>

Use DP: dp[i] = the best score reaching index i, equal to nums[i] plus the maximum dp value among the last k positions.

</details>

<details><summary>Hint 2</summary>

This 'max of the last k values' query is exactly the Sliding Window Maximum problem, solvable with a monotonic decreasing deque.

</details>

<details><summary>Hint 3</summary>

Evict deque entries outside the k-window before reading dp[i]; after computing dp[i], pop dominated entries from the back before pushing i.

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
    // Starting at index 0, jumping up to k steps forward at a time,
    // find the maximum sum of visited values reaching the last index.
    // Use DP: dp[i] = nums[i] + max(dp value among the last k
    // positions), tracked efficiently with a monotonic decreasing
    // deque (as in Sliding Window Maximum). Print dp[n-1].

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
        // Starting at index 0, jumping up to k steps forward at a time,
        // find the maximum sum of visited values reaching the last index.
        // Use DP: dp[i] = nums[i] + max(dp value among the last k
        // positions), tracked efficiently with a monotonic decreasing
        // deque (as in Sliding Window Maximum). Print dp[n-1].
    }
}

```

**python**

```python
def main():
    n, k = map(int, input().split())
    nums = list(map(int, input().split()))

    # Write your solution here.
    # Starting at index 0, jumping up to k steps forward at a time,
    # find the maximum sum of visited values reaching the last index.
    # Use DP: dp[i] = nums[i] + max(dp value among the last k
    # positions), tracked efficiently with a monotonic decreasing
    # deque (as in Sliding Window Maximum). Print dp[n-1].


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const [n, k] = data[0].split(' ').map(Number);
const nums = data[1].split(' ').map(Number);

// Write your solution here.
// Starting at index 0, jumping up to k steps forward at a time,
// find the maximum sum of visited values reaching the last index.
// Use DP: dp[i] = nums[i] + max(dp value among the last k
// positions), tracked efficiently with a monotonic decreasing
// deque (as in Sliding Window Maximum). Print dp[n-1].

```

## Sample test cases

**Test 1**

Input:

```
6 2
1 -1 -2 4 -7 3
```

Expected output:

```
7
```
**Test 2**

Input:

```
6 3
10 -5 -2 4 0 3
```

Expected output:

```
17
```

