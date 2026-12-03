# Max Dot Product of Two Subsequences

Difficulty: **Advanced** · Level 3 · 10 min read · Tags: kadane-s-algorithm · Category: Kadane S Algorithm

> Brute force to optimized: enumerating every equal-length subsequence pair versus a 2D DP table combining Kadane's diagonal recurrence with skip transitions.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/max-dot-product-of-two-subsequences  
Code editor: https://algorithmxlr8.io/solve-dsa/max-dot-product-of-two-subsequences

## 1. Problem Statement

Given two integer arrays **nums1** and **nums2**, return the maximum dot product achievable between a non-empty subsequence of nums1 and a non-empty subsequence of nums2 of the SAME length (a subsequence may skip elements, but must preserve their original relative order).

![](../images/max-dot-product-of-two-subsequences/1785011888538-16761819.png)

*A 2D DP table pairs up elements from both arrays, extending, restarting, or skipping as needed*

| Aspect | Detail |
|---|---|
| Input | Two integer arrays nums1 and nums2 |
| Output | The maximum dot product between equal-length, non-empty subsequences of nums1 and nums2 |
| Goal | Find this without enumerating every possible pair of equal-length subsequences directly |
| Constraints | 1 <= nums1.length, nums2.length <= 500; -1000 <= nums1[i], nums2[i] <= 1000 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| Looking for the best pairing between two SUBSEQUENCES (order preserved, gaps allowed) | A 2D DP table over positions in both arrays, similar in shape to Maximum Length of Repeated Subarray, but allowing SKIPS |
| Pairing two elements only helps if it extends a currently-positive running product streak | Kadane's "extend if positive, else restart fresh" idea, applied along the DP table's diagonal |
| Either array's current element could simply be skipped, not just matched | Unlike Maximum Length of Repeated Subarray's hard reset on a mismatch, this DP also considers dp[i-1][j] and dp[i][j-1] (skipping one element entirely) |

---

## 3. Understand the Problem

Given nums1 and nums2, choose a non-empty subsequence from each, of the same length, pairing them up in order, to maximize the sum of the pairwise products (the dot product).

> **Analogy: Best Matching Investments Across Two Timelines**
> 
> Like having two timelines of possible investment returns (some positive, some negative), and being allowed to pick any number of matching investment PAIRS (one from each timeline, in the same relative order, though not necessarily adjacent), multiplying each matched pair's returns together and summing the results. A pair is only worth including if the running total it would extend is positive; otherwise, it's better to start counting fresh from that pair, or skip one side's element entirely and look elsewhere.

![](../images/max-dot-product-of-two-subsequences/1785011890339-734194399.png)

*Every cell either extends a positive diagonal streak, restarts fresh, or inherits from skipping one element*

---

## 4. Understand with Examples

### Example: nums1 = [2,1,-2,5], nums2 = [3,0,-6]

| Step | Result | Why |
|---|---|---|
| Choosing nums1 = [2,-2] (indices 0,2) and nums2 = [3,-6] (indices 0,2): dot product = 2*3 + (-2)*(-6) = 6 + 12 = 18 | Dot product: 18 | This pairing, skipping index 1 in both arrays, achieves the maximum |
| Answer | 18 | No other pairing of equal-length subsequences achieves a higher dot product |

### Example: nums1 = [-1,-1], nums2 = [1,1]

| Step | Result | Why |
|---|---|---|
| Every possible pairing gives a negative product (since one array is all negative, the other all positive) | Best single-pair dot product: -1 | Since a non-empty subsequence is required, the least-bad single pairing must be chosen |
| Answer | -1 | No pairing can achieve a non-negative result here, so the smallest-magnitude negative product is the best achievable |

---

## 5. How Should We Think?

Before enumerating every possible pair of equal-length subsequences, notice this closely resembles Maximum Length of Repeated Subarray's 2D table, but with two key differences: elements are multiplied (not just matched), and skipping an element (not just a hard reset) is always an option.

> 💡 **Building the Intuition**
> 
> Observation 1: Define dp[i][j] as the best dot product achievable using SOME non-empty matching between nums1[:i] and nums2[:j] (not necessarily using nums1[i-1] or nums2[j-1] at all).  
>   
> Observation 2: Pairing nums1[i-1] with nums2[j-1] contributes their product; this pairing either extends a previous positive streak ending at dp[i-1][j-1], or (if that streak wasn't positive) starts a fresh streak using just this one pair.  
>   
> Observation 3: Alternatively, this cell could simply INHERIT the best result from ignoring nums1[i-1] (dp[i-1][j]) or ignoring nums2[j-1] (dp[i][j-1]), since a subsequence is free to skip elements entirely, unlike a contiguous subarray.  
>   
> Observation 4: dp[i][j] is the maximum of these options: (max(dp[i-1][j-1], 0) + product) or dp[i-1][j] or dp[i][j-1]. The final answer is simply dp[n][m].  
>   
> Recognizing this as "Kadane's extend-or-restart logic, applied on a 2D grid, PLUS the option to skip either array's current element entirely" reuses two already-familiar ideas together.

This is a 2D DP generalization combining Kadane's Algorithm's "extend if positive, else restart" recurrence with the "skip an element from either side" option seen in classic Longest Common Subsequence-style DP.

---

## 6. Brute Force Solution

Enumerate every possible pair of equal-length subsequences (one from each array), compute each pairing's dot product directly, and track the maximum.

### Step by step algorithm

- Enumerate every possible subset (subsequence) of nums1 and every possible subset of nums2 that have matching lengths.
- For each matching-length pair of subsequences, compute their dot product by pairing corresponding positions, and track the maximum found.

**python**

```python
def max_dot_product(nums1, nums2):
    n, m = len(nums1), len(nums2)
    best = float('-inf')
    from itertools import combinations
    for r in range(1, min(n, m) + 1):
        for idx1 in combinations(range(n), r):
            for idx2 in combinations(range(m), r):
                total = sum(nums1[a] * nums2[b] for a, b in zip(idx1, idx2))   # pair up chosen positions in order, multiply and sum directly
                best = max(best, total)
    return best


if __name__ == "__main__":
    print(max_dot_product([2, 1, -2, 5], [3, 0, -6]))
```

**java**

```java
import java.util.*;

public class Main {
    int maxDotProduct(int[] nums1, int[] nums2) {
        int n = nums1.length, m = nums2.length;
        int best = Integer.MIN_VALUE;
        // Conceptually: try every pair of equal-length subsequences (one from each array)
        // and every valid pairing between their positions, computing the dot product directly.
        // (Enumerating all subsequence pairs is exponential; shown here for illustration only.)
        for (int mask1 = 1; mask1 < (1 << n); mask1++) {
            for (int mask2 = 1; mask2 < (1 << m); mask2++) {
                if (Integer.bitCount(mask1) != Integer.bitCount(mask2)) continue;   // subsequences must be the same length
                List<Integer> a = new ArrayList<>(), b = new ArrayList<>();
                for (int i = 0; i < n; i++) if ((mask1 & (1 << i)) != 0) a.add(nums1[i]);
                for (int j = 0; j < m; j++) if ((mask2 & (1 << j)) != 0) b.add(nums2[j]);
                int total = 0;
                for (int k = 0; k < a.size(); k++) total += a.get(k) * b.get(k);      // pair up chosen positions in order, multiply and sum directly
                best = Math.max(best, total);
            }
        }
        return best;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(solution.maxDotProduct(new int[]{2, 1, -2, 5}, new int[]{3, 0, -6}));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int maxDotProduct(vector<int>& nums1, vector<int>& nums2) {
    int n = (int)nums1.size(), m = (int)nums2.size();
    int best = INT_MIN;
    for (int mask1 = 1; mask1 < (1 << n); mask1++) {
        for (int mask2 = 1; mask2 < (1 << m); mask2++) {
            if (__builtin_popcount(mask1) != __builtin_popcount(mask2)) continue;   // subsequences must be the same length
            vector<int> a, b;
            for (int i = 0; i < n; i++) if (mask1 & (1 << i)) a.push_back(nums1[i]);
            for (int j = 0; j < m; j++) if (mask2 & (1 << j)) b.push_back(nums2[j]);
            int total = 0;
            for (int k = 0; k < (int)a.size(); k++) total += a[k] * b[k];             // pair up chosen positions in order, multiply and sum directly
            best = max(best, total);
        }
    }
    return best;
}

int main() {
    vector<int> nums1 = {2, 1, -2, 5};
    vector<int> nums2 = {3, 0, -6};
    cout << maxDotProduct(nums1, nums2) << endl;
    return 0;
}
```

### Why the code is written this way

- Every possible subset of each array is enumerated using bitmasks, since a subsequence corresponds exactly to some subset of positions, preserved in order.
- Only subset pairs with EQUAL sizes are considered, since the problem requires matching-length subsequences.
- The dot product is computed directly by pairing up the chosen elements in their original relative order.

---

## 7. Analyze the Brute Force

Every possible pair of equal-length subsequences is checked directly, so the correct maximum dot product is always found.

> **Time and Space Complexity**
> 
> **Time:** O(2^n * 2^m) in the worst case, from enumerating every subset of both arrays.  
> **Space:** O(n + m) for storing a single subset pair at a time.

**Limitation:** enumerating every possible subsequence pair directly ignores that the best pairing ending at any specific pair of positions depends only on a small, fixed set of neighboring DP states (the diagonal predecessor, and the two adjacent "skip" states).

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> The brute force enumerates every possible subsequence pair directly, which is exponential. Instead, build a 2D DP table where dp[i][j] represents the best dot product achievable using some non-empty matching within nums1[:i] and nums2[:j]. Fill it using three possible sources per cell: extending a positive diagonal predecessor (or starting fresh) by pairing the current elements, or inheriting from skipping either array's current element entirely. The final answer is simply dp[n][m].

Initialize a (n+1) by (m+1) table to negative infinity. For each cell (i, j) from 1 to n and 1 to m, compute the product of nums1[i-1] and nums2[j-1], then set dp[i][j] to the maximum of: (max(dp[i-1][j-1], 0) + product), dp[i-1][j], and dp[i][j-1].

---

## 9. Optimized Solution

Fill a 2D DP table where each cell extends a positive diagonal streak, restarts fresh, or inherits from skipping an element.

### Dry run for nums1 = [2,1,-2,5], nums2 = [3,0,-6]

| dp[i][j] | j=1 (nums2=3) | j=2 (nums2=0) | j=3 (nums2=-6) |
|---|---|---|---|
| i=1 (nums1=2) | 6 | 6 | 6 |
| i=2 (nums1=1) | 6 | 6 | 6 |
| i=3 (nums1=-2) | 6 | 6 | 18 |
| i=4 (nums1=5) | 15 | 15 | 18 |

> **Reading the table**
> 
> dp[3][3] reaches 18 by extending the positive streak dp[2][2]=6 with the product (-2)*(-6)=12, giving 6+12=18. dp[4][3] then inherits this same value (18) from dp[3][3], since pairing nums1[3]=5 with nums2[2]=-6 would only hurt (5*-6=-30). The final answer, dp[4][3], is 18, matching the expected result.

**python**

```python
def max_dot_product(nums1, nums2):
    n, m = len(nums1), len(nums2)
    NEG_INF = float('-inf')
    dp = [[NEG_INF] * (m + 1) for _ in range(n + 1)]                        # dp[i][j] = best dot product using a non-empty match within nums1[:i], nums2[:j]
    for i in range(1, n + 1):
        for j in range(1, m + 1):
            prod = nums1[i - 1] * nums2[j - 1]
            extend = max(dp[i - 1][j - 1], 0) + prod                       # extend a positive prior streak, or start fresh here if the prior streak wasn't worth keeping
            dp[i][j] = max(extend, dp[i - 1][j], dp[i][j - 1])             # or skip either the current nums1 or nums2 element entirely
    return dp[n][m]


if __name__ == "__main__":
    print(max_dot_product([2, 1, -2, 5], [3, 0, -6]))
```

**java**

```java
import java.util.*;

public class Main {
    int maxDotProduct(int[] nums1, int[] nums2) {
        int n = nums1.length, m = nums2.length;
        int[][] dp = new int[n + 1][m + 1];
        for (int[] row : dp) Arrays.fill(row, Integer.MIN_VALUE);                   // dp[i][j] = best dot product using a non-empty match within nums1[:i], nums2[:j]
        for (int i = 1; i <= n; i++) {
            for (int j = 1; j <= m; j++) {
                int prod = nums1[i - 1] * nums2[j - 1];
                int extend = Math.max(dp[i - 1][j - 1], 0) + prod;                  // extend a positive prior streak, or start fresh here if the prior streak wasn't worth keeping
                dp[i][j] = Math.max(extend, Math.max(dp[i - 1][j], dp[i][j - 1]));    // or skip either the current nums1 or nums2 element entirely
            }
        }
        return dp[n][m];
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(solution.maxDotProduct(new int[]{2, 1, -2, 5}, new int[]{3, 0, -6}));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int maxDotProduct(vector<int>& nums1, vector<int>& nums2) {
    int n = (int)nums1.size(), m = (int)nums2.size();
    vector<vector<int>> dp(n + 1, vector<int>(m + 1, INT_MIN));                  // dp[i][j] = best dot product using a non-empty match within nums1[:i], nums2[:j]
    for (int i = 1; i <= n; i++) {
        for (int j = 1; j <= m; j++) {
            int prod = nums1[i - 1] * nums2[j - 1];
            int extend = max(dp[i - 1][j - 1], 0) + prod;                          // extend a positive prior streak, or start fresh here if the prior streak wasn't worth keeping
            dp[i][j] = max({extend, dp[i - 1][j], dp[i][j - 1]});                    // or skip either the current nums1 or nums2 element entirely
        }
    }
    return dp[n][m];
}

int main() {
    vector<int> nums1 = {2, 1, -2, 5};
    vector<int> nums2 = {3, 0, -6};
    cout << maxDotProduct(nums1, nums2) << endl;
    return 0;
}
```

> **Time and Space Complexity**
> 
> **Time:** O(n * m), a single pass filling every cell of the table exactly once.  
> **Space:** O(n * m) for the table (reducible to O(m) using a rolling row).

### Why This Works

Every optimal matching either uses the pairing (nums1[i-1], nums2[j-1]) -- in which case it either extends a previous positive streak (dp[i-1][j-1], if beneficial) or starts a completely fresh streak using just this pair -- or it doesn't use one of these two elements at all, in which case the best result is already captured by dp[i-1][j] or dp[i][j-1]. Taking the maximum across all these possibilities at every cell guarantees the globally optimal matching is found by the time the table is complete.

| Case | What happens |
|---|---|
| dp[i-1][j-1] > 0 | Extend that positive streak by adding the current pair's product |
| dp[i-1][j-1] <= 0 (or undefined) | Start a fresh streak using just the current pair's product alone |
| Skipping nums1[i-1] or nums2[j-1] entirely is better | Inherit from dp[i-1][j] or dp[i][j-1] instead |

### Code walkthrough

- dp is initialized to negative infinity everywhere, since a "non-empty" matching hasn't been established yet at any cell before it's computed.
- max(dp[i-1][j-1], 0) is the crucial Kadane's-style adjustment: only carry forward a PRIOR streak if it was actually positive, otherwise treat it as 0 (starting fresh).
- The final answer, dp[n][m], represents the best matching using the FULL extent of both arrays (with the flexibility to have skipped any prefix elements along the way, already baked into the recurrence).

---

## 10. Complexity Comparison

| Approach | Time | Space | Notes |
|---|---|---|---|
| Brute force (enumerate every subsequence pair) | O(2^n * 2^m) | O(n + m) | Every possible equal-length subsequence pairing is checked directly |
| Optimized (2D DP table) | O(n * m) | O(n * m) | Each cell is filled exactly once, combining diagonal-extend and skip options |

---

## 11. Key Takeaways

This problem combines Kadane's "extend if positive, else restart" recurrence (applied diagonally, as in Maximum Length of Repeated Subarray) with the additional flexibility of skipping either array's current element entirely, since subsequences (unlike subarrays) allow gaps.

### Common mistakes

- Forgetting the dp[i-1][j] and dp[i][j-1] skip options, which would incorrectly force every chosen position in nums1 to align with some position in nums2 with no ability to skip.
- Forgetting to clamp the diagonal predecessor at 0 before adding the current product, which would incorrectly carry forward a harmful negative streak.
- Confusing this with Maximum Length of Repeated Subarray's hard reset-to-zero on a mismatch; here, a "mismatch" doesn't reset anything, since any product (positive or negative) can still be chosen, just weighed against skipping.

### Edge cases

| Edge case | Expected behavior |
|---|---|
| Both arrays are entirely negative and entirely positive respectively (or vice versa) | The answer is the least-negative single-pair product, since a non-empty subsequence is mandatory |
| nums1 or nums2 has only 1 element | The best matching can only ever use exactly 1 pair, whichever single pairing in the other array's elements is largest |
| Both arrays are identical and entirely positive | The answer is achieved by matching every element with itself in order, summing all squared values |

### Interview tips

- Explicitly connect this problem to both Maximum Length of Repeated Subarray (the 2D diagonal DP shape) and Kadane's Algorithm (the extend-if-positive-else-restart logic), while clearly flagging the "skip" option as the one crucial addition, since recognizing which parts are reused versus which part is new demonstrates precise understanding.

> **If The Interviewer Says This, Think This**
> 
> "Maximum dot product / matching sum between two SUBSEQUENCES (not subarrays) of possibly different signs" points toward a 2D DP table combining Kadane's extend-or-restart logic on the diagonal with explicit skip transitions from both the row above and the column to the left.

### Interview Follow-up Questions

- How would you also report the actual chosen pairs, not just the dot product? Track back-pointers at each cell indicating whether it came from extending, restarting, or one of the two skip transitions, then walk backward from dp[n][m].
- How does this differ from Maximum Length of Repeated Subarray? That problem requires elements to MATCH exactly and resets hard to 0 on any mismatch; this problem multiplies elements regardless of value and never hard-resets, since any product can be chosen or skipped as beneficial.
- What if the subsequences were required to be contiguous (subarrays) instead? This becomes a much simpler 1D sliding-window-style problem, since contiguous subarrays of the same length starting at fixed offsets could be checked with simple running products, no 2D DP needed.

### Pattern Connections

- A 2D DP combining the diagonal extend-or-reset recurrence from Maximum Length of Repeated Subarray with Kadane's Algorithm's "reset when the running value goes non-positive" philosophy, plus explicit row/column skip transitions characteristic of Longest Common Subsequence-style DP.

> **Complexity Summary**
> 
> Brute force: O(2^n * 2^m) time, O(n + m) space.  
> Optimized (2D DP table): O(n * m) time, O(n * m) space.

---

## 12. Final Summary

- **Pattern:** 2D DP table combining Kadane's "extend if positive, else restart" diagonal recurrence with explicit skip transitions
- **Core Idea:** Each cell either extends a positive diagonal streak with the current pair's product, starts fresh, or inherits from skipping either array's current element
- **Time:** O(n * m)
- **Space:** O(n * m), reducible to O(m)
- **Most Important Observation:** Unlike contiguous-subarray matching, subsequences allow skipping elements entirely, requiring explicit row/column inheritance transitions alongside the diagonal Kadane's-style recurrence
- **Interview Difficulty:** Hard
- **One-line memory trick:** dp[i][j] = max(max(dp[i-1][j-1],0) + product, dp[i-1][j], dp[i][j-1])

---

# Practice in the code editor

## Problem

Given two arrays nums1 and nums2.

Return the maximum dot product between non-empty subsequences of nums1 and nums2 with the same length.

A subsequence of an array is a new array which is formed from the original array by deleting some (can be none) of the elements without disturbing the relative positions of the remaining elements. (For example, [2,3,5] is a subsequence of [1,2,3,4,5] while [1,5,3] is not.)

The dot product of two sequences a and b of the same length L is a[0] * b[0] + a[1] * b[1] + ... + a[L-1] * b[L-1]. So you pick L elements of nums1 and L elements of nums2, each in their original order, and pair the first picked element of nums1 with the first picked element of nums2, the second with the second, and so on. Both subsequences must be non-empty, so at least one pair is always used. This means the answer can be negative when every possible pair has a negative product.

Input format: The first line contains two integers n and m, the lengths of nums1 and nums2. The second line contains the n integers of nums1. The third line contains the m integers of nums2.

Output format: Print a single integer, the maximum dot product.

## Examples

**Example 1**

```
Input:  nums1 = [2,1,-2,5], nums2 = [3,0,-6]
Output: 18
```

Take subsequence [2,-2] from nums1 and subsequence [3,-6] from nums2. Their dot product is (2*3 + (-2)*(-6)) = 18.
**Example 2**

```
Input:  nums1 = [3,-2], nums2 = [2,-6,7]
Output: 21
```

Take subsequence [3] from nums1 and subsequence [7] from nums2. Their dot product is (3*7) = 21.
**Example 3**

```
Input:  nums1 = [-1,-1], nums2 = [1,1]
Output: -1
```

Take subsequence [-1] from nums1 and subsequence [1] from nums2. Their dot product is -1. Every pair has a negative product, and the subsequences cannot be empty, so -1 is the best possible.

## Constraints

- `1 <= nums1.length, nums2.length <= 500`
- `-1000 <= nums1[i], nums2[i] <= 1000`

## Hints

<details><summary>Hint 1</summary>

Define dp[i][j] as the best dot product achievable using some non-empty matching within nums1[:i] and nums2[:j].

</details>

<details><summary>Hint 2</summary>

Pairing nums1[i-1] with nums2[j-1] either extends a positive diagonal predecessor (dp[i-1][j-1]) or starts fresh if that predecessor wasn't positive.

</details>

<details><summary>Hint 3</summary>

Also consider simply skipping nums1[i-1] (dp[i-1][j]) or nums2[j-1] (dp[i][j-1]) entirely, since subsequences allow gaps.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n, m;
    cin >> n >> m;
    vector<int> nums1(n), nums2(m);
    for (int i = 0; i < n; i++) cin >> nums1[i];
    for (int i = 0; i < m; i++) cin >> nums2[i];

    // Write your solution here.
    // Print the maximum dot product between a non-empty subsequence of
    // nums1 and a non-empty subsequence of nums2 of the same length.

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
        int m = sc.nextInt();
        int[] nums1 = new int[n];
        int[] nums2 = new int[m];
        for (int i = 0; i < n; i++) nums1[i] = sc.nextInt();
        for (int i = 0; i < m; i++) nums2[i] = sc.nextInt();

        // Write your solution here.
        // Print the maximum dot product between a non-empty subsequence of
        // nums1 and a non-empty subsequence of nums2 of the same length.
    }
}

```

**python**

```python
def main():
    n, m = map(int, input().split())
    nums1 = list(map(int, input().split()))
    nums2 = list(map(int, input().split()))

    # Write your solution here.
    # Print the maximum dot product between a non-empty subsequence of
    # nums1 and a non-empty subsequence of nums2 of the same length.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const [n, m] = data[0].split(' ').map(Number);
const nums1 = data[1].split(' ').map(Number);
const nums2 = data[2].split(' ').map(Number);

// Write your solution here.
// Print the maximum dot product between a non-empty subsequence of
// nums1 and a non-empty subsequence of nums2 of the same length.

```

## Sample test cases

**Test 1**

Input:

```
4 3
2 1 -2 5
3 0 -6
```

Expected output:

```
18
```
**Test 2**

Input:

```
2 3
3 -2
2 -6 7
```

Expected output:

```
21
```
**Test 3**

Input:

```
2 2
-1 -1
1 1
```

Expected output:

```
-1
```

