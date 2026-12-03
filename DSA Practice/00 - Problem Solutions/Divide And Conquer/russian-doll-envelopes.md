# Russian Doll Envelopes

Difficulty: **Advanced** · Level 2 · 11 min read · Tags: binary-search, sorting, dynamic-programming, divide-and-conquer · Category: Divide And Conquer

> Brute force to optimized: O(n squared) pairwise nesting DP versus reducing to the Longest Increasing Subsequence problem via a careful sort.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/russian-doll-envelopes  
Code editor: https://algorithmxlr8.io/solve-dsa/russian-doll-envelopes

## 1. Problem Statement

**Problem Summary:** Given a 2D array envelopes where envelopes[i] = [width, height], one envelope can fit inside another if and only if both its width and height are strictly smaller than the other's. Return the maximum number of envelopes that can be nested inside each other (like Russian dolls), forming one chain.

![](../images/russian-doll-envelopes/1785417334756-209407619.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | envelopes, an array of [width, height] pairs |
| Output | The maximum length of a nesting chain |
| Goal | Reduce this 2D nesting problem to a 1D Longest Increasing Subsequence problem |
| Constraints | 1 <= envelopes.length <= 10^5 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Nest inside each other, strictly smaller in BOTH dimensions" | Sort by one dimension to fix its order, then find the Longest Increasing Subsequence on the other dimension |
| Ties in the sorted dimension could falsely allow same-width nesting | Break ties by sorting the second dimension DESCENDING, preventing same-width envelopes from counting as a valid nesting pair |

---

## 3. Understand the Problem

A valid nesting chain requires both width and height to strictly increase from one envelope to the next in the chain. This is a 2D version of finding the longest increasing subsequence, and the key trick is reducing it to a 1D problem by sorting first.

> **Analogy: Stacking Russian Nesting Dolls by Two Measurements**
> 
> Picture a set of nesting dolls, each with a width and a height, where one doll fits inside another only if it is strictly smaller in EVERY dimension. Sorting them by width first (with a careful tie-breaking rule for same-width dolls) reduces the puzzle to finding the longest run of strictly increasing heights among them.

![](../images/russian-doll-envelopes/1785417336578-263544961.png)

*Sorting by width ascending (ties broken by height descending) reduces nesting to Longest Increasing Subsequence on heights*

---

## 4. Understand with Examples

### Example: envelopes = [[5,4],[6,4],[6,7],[2,3]]

Result: 3. The longest chain is [2,3] -> [5,4] -> [6,7], nesting 3 envelopes.

---

## 5. How Should We Think?

Before considering this a full 2D problem, notice that sorting by width first FIXES the width ordering, so only the height dimension needs to strictly increase along a valid chain, which reduces directly to the well-known Longest Increasing Subsequence problem, but the tie-breaking rule for equal widths needs care.

> 💡 **Building the Intuition**
> 
> Observation 1: If envelopes are sorted by width ascending, any chain that also has strictly increasing heights (in this sorted order) automatically has strictly increasing widths too, EXCEPT when two envelopes share the same width, which must never be allowed in a chain.  
>   
> Observation 2: To prevent same-width envelopes from being treated as a valid consecutive pair in the height-based subsequence, sort ties (equal widths) by height in DESCENDING order; this way, among same-width envelopes, only one can ever be picked into an increasing height subsequence at a time, since their heights appear in decreasing order and cannot form an increasing pair with each other.  
>   
> Observation 3: After this careful sort, the problem exactly becomes finding the Longest Increasing Subsequence (LIS) of the height values.  
>   
> Observation 4: LIS itself can be solved in O(n log n) using a "patience sorting" technique: maintain a list of the smallest possible tail values for increasing subsequences of each length, using binary search to find where each new height belongs.

This leads to sorting envelopes by width ascending (ties by height descending), then computing the Longest Increasing Subsequence of the resulting height sequence using the O(n log n) patience-sorting technique.

---

## 6. Brute Force Solution

Use O(n squared) dynamic programming directly on pairs: for each envelope, find the best chain ending there by checking all earlier envelopes that could nest inside it.

### Step by step algorithm

- Sort envelopes by width ascending (ties broken by height ascending is fine here since we check both dimensions directly in the DP).
- For each envelope i, compute dp[i] = 1 + max(dp[j]) over all j before i where envelopes[j] fits strictly inside envelopes[i] in both dimensions.
- The answer is the maximum value in dp.

**python**

```python
def max_envelopes_brute(envelopes):
    envelopes.sort(key=lambda e: (e[0], e[1]))
    n = len(envelopes)
    dp = [1] * n
    for i in range(n):
        for j in range(i):                                    # check all earlier envelopes
            if envelopes[j][0] < envelopes[i][0] and envelopes[j][1] < envelopes[i][1]:
                dp[i] = max(dp[i], dp[j] + 1)
    return max(dp) if dp else 0
```

**java**

```java
import java.util.*;

public class Main {
    static int maxEnvelopesBrute(int[][] envelopes) {
        Arrays.sort(envelopes, (a, b) -> a[0] != b[0] ? a[0] - b[0] : a[1] - b[1]);
        int n = envelopes.length;
        int[] dp = new int[n];
        Arrays.fill(dp, 1);
        int best = 0;
        for (int i = 0; i < n; i++) {
            for (int j = 0; j < i; j++) {                      // check all earlier envelopes
                if (envelopes[j][0] < envelopes[i][0] && envelopes[j][1] < envelopes[i][1]) {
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

int maxEnvelopesBrute(vector<vector<int>>& envelopes) {
    sort(envelopes.begin(), envelopes.end());
    int n = envelopes.size();
    vector<int> dp(n, 1);
    int best = 0;
    for (int i = 0; i < n; i++) {
        for (int j = 0; j < i; j++) {                           // check all earlier envelopes
            if (envelopes[j][0] < envelopes[i][0] && envelopes[j][1] < envelopes[i][1]) {
                dp[i] = max(dp[i], dp[j] + 1);
            }
        }
        best = max(best, dp[i]);
    }
    return best;
}
```

### Why the code is written this way

- Checking both dimensions directly for every pair is the most literal implementation of the nesting condition.
- This costs O(n squared), too slow for n up to 10^5.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(n squared), checking all pairs.  
> **Space:** O(n) for the dp array.

**Limitation:** the 2D nesting condition can be reduced to a 1D Longest Increasing Subsequence problem via a careful sort, solvable in O(n log n) instead of O(n squared).

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why checking both dimensions directly is unnecessary after sorting: sorting by width ascending already guarantees width strictly increases along any subsequence that skips equal-width groups correctly, so only the height dimension needs an increasing-subsequence check.  
>   
> The critical tie-breaking trick: sorting SAME-WIDTH envelopes by height DESCENDING ensures that no two same-width envelopes can ever appear as an increasing pair in the height sequence (since their heights only decrease relative to each other), correctly preventing invalid same-width "nesting."  
>   
> Reducing to LIS: after this sort, the maximum nesting chain length equals the Longest Increasing Subsequence of the height sequence, solvable via the patience-sorting technique: maintain a list of the smallest tail height for each achievable subsequence length, using binary search to place each new height.  
>   
> The core idea: a careful sort transforms a 2D nesting problem into the classical 1D Longest Increasing Subsequence problem, solvable in O(n log n).

Sort by width ascending, ties by height descending. Compute the Longest Increasing Subsequence of the resulting height sequence using binary search on a "tails" array: for each height, find its insertion point among the tails, extending or replacing accordingly.

---

## 9. Optimized Solution

### Dry run for envelopes = [[5,4],[6,4],[6,7],[2,3]]

| Step | Detail |
|---|---|
| Sorted (width asc, height desc for ties) | [2,3], [5,4], [6,7], [6,4] |
| Heights sequence | 3, 4, 7, 4 |
| LIS computation | tails: [3] -> [3,4] -> [3,4,7] -> [3,4,4] (7 replaced by 4 at its position) |
| Final tails length | 3, matching the answer |

![](../images/russian-doll-envelopes/1785417339628-810537348.png)

*After the careful sort, the answer is the Longest Increasing Subsequence length of the heights*

**python**

```python
def max_envelopes(envelopes):
    envelopes.sort(key=lambda e: (e[0], -e[1]))          # width asc, height desc for ties
    tails = []
    for _, h in envelopes:
        lo, hi = 0, len(tails)
        while lo < hi:                                     # binary search insertion point
            mid = (lo + hi) // 2
            if tails[mid] < h:
                lo = mid + 1
            else:
                hi = mid
        if lo == len(tails):
            tails.append(h)
        else:
            tails[lo] = h
    return len(tails)
```

**java**

```java
import java.util.*;

public class Main {
    static int maxEnvelopes(int[][] envelopes) {
        Arrays.sort(envelopes, (a, b) -> a[0] != b[0] ? a[0] - b[0] : b[1] - a[1]);  // width asc, height desc for ties
        List<Integer> tails = new ArrayList<>();
        for (int[] e : envelopes) {
            int h = e[1];
            int lo = 0, hi = tails.size();
            while (lo < hi) {                                    // binary search insertion point
                int mid = (lo + hi) / 2;
                if (tails.get(mid) < h) lo = mid + 1; else hi = mid;
            }
            if (lo == tails.size()) tails.add(h); else tails.set(lo, h);
        }
        return tails.size();
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int maxEnvelopes(vector<vector<int>>& envelopes) {
    sort(envelopes.begin(), envelopes.end(), [](vector<int>& a, vector<int>& b) {
        return a[0] != b[0] ? a[0] < b[0] : a[1] > b[1];        // width asc, height desc for ties
    });
    vector<int> tails;
    for (auto& e : envelopes) {
        int h = e[1];
        int lo = 0, hi = tails.size();
        while (lo < hi) {                                        // binary search insertion point
            int mid = (lo + hi) / 2;
            if (tails[mid] < h) lo = mid + 1; else hi = mid;
        }
        if (lo == (int)tails.size()) tails.push_back(h);
        else tails[lo] = h;
    }
    return tails.size();
}
```

### Why This Works

Sorting by width ascending guarantees any subsequence of the sorted order has non-decreasing widths; breaking ties by height descending guarantees that same-width envelopes can never both appear in an increasing height run (since their relative heights only decrease). This means a strictly increasing subsequence of the height sequence exactly corresponds to a valid nesting chain (strictly increasing in BOTH width and height). The patience-sorting LIS technique correctly computes the length of the longest such subsequence in O(n log n), by maintaining the smallest possible tail height for each achievable chain length.

> **Time and Space Complexity**
> 
> **Time:** O(n log n), for the sort plus the binary-search-based LIS computation.  
> **Space:** O(n) for the tails array.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| O(n squared) DP over all pairs | O(n squared) | O(n) | Correct, but too slow for n up to 10^5. |
| Sort + Longest Increasing Subsequence (binary search) | O(n log n) | O(n) | The expected, efficient solution. |

---

## 11. Key Takeaways

Russian Doll Envelopes is the canonical example of reducing a 2D nesting/dominance problem to the classical 1D Longest Increasing Subsequence problem, via a careful sort with an essential tie-breaking rule.

### Common Mistakes

- Forgetting the descending tie-break on height for equal widths, which would incorrectly allow same-width envelopes to count as nested.
- Using the O(n squared) LIS variant instead of the O(n log n) patience-sorting version, missing the intended time complexity.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| All envelopes have the same width | The answer is 1, since no two can ever nest. |
| Envelopes already in a valid nesting chain order | The full LIS naturally spans all of them. |

### Interview Tips

Explicitly explaining WHY the height-descending tie-break is necessary (to prevent same-width envelopes from forming a false increasing pair) shows a precise understanding of the reduction's correctness, not just its mechanics.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"nest objects requiring strict improvement in BOTH dimensions"**, think: sort by one dimension (careful tie-break), then Longest Increasing Subsequence on the other.

### Interview Follow-up Questions

- How would you reconstruct one actual maximum nesting chain, not just its length?
- How would this generalize to nesting in three or more dimensions?

### Pattern Connections

- Longest Increasing Subsequence itself, the core 1D technique this problem reduces to.
- Any "dominance in multiple dimensions" problem solvable via sort-then-LIS, such as certain scheduling and box-stacking problems.

> **Complexity Summary**
> 
> The O(n squared) direct DP approach is too slow for large inputs; the sort-plus-LIS approach runs in O(n log n) time and O(n) space, the standard expected solution.

---

## 12. Final Summary

- **Pattern:** reduce a 2D nesting/dominance problem to the classical 1D Longest Increasing Subsequence problem via a careful sort.
- **Core Idea:** sort by width ascending (ties by height descending), then compute the Longest Increasing Subsequence of heights using binary search.
- **Time:** O(n squared) for the direct pairwise DP, O(n log n) for the sort-plus-LIS approach.
- **Space:** O(n) for both.
- **Most Important Observation:** the descending tie-break on height is what makes the width-then-height reduction to 1D LIS actually correct.
- **Interview Difficulty:** a well-known, elegant reduction problem connecting 2D dominance to 1D LIS.
- **One line memory trick:** sort width up, height down on ties, then find the Longest Increasing Subsequence of heights.

---

# Practice in the code editor

## Problem

You are given a 2D array of integers envelopes where envelopes[i] = [wi, hi] represents the width and the height of an envelope.

One envelope can fit into another if and only if both the width and height of one envelope are greater than the other envelope's width and height.

Return the maximum number of envelopes you can Russian doll (i.e., put one inside the other).

Note: you cannot rotate an envelope.

Both comparisons are strict, so two envelopes with the same width (or the same height) can never be nested inside each other. A single envelope always counts as a chain of length 1. The usual O(n log n) solution sorts the envelopes by width ascending and, for equal widths, by height descending, and then finds the longest strictly increasing subsequence of the heights.

Input format: the first line contains an integer n, the number of envelopes. Each of the next n lines contains two integers w and h, the width and height of one envelope.

Output format: print a single integer, the maximum number of envelopes that can be nested.

## Examples

**Example 1**

```
Input:  envelopes = [[5,4],[6,4],[6,7],[2,3]]
Output: 3
```

The maximum number of envelopes you can Russian doll is 3: [2,3] => [5,4] => [6,7]. [6,4] cannot hold [5,4] because the heights are equal.
**Example 2**

```
Input:  envelopes = [[1,1],[1,1],[1,1]]
Output: 1
```

All envelopes are the same size, so none fits strictly inside another. The best chain is a single envelope.

## Constraints

- `1 <= envelopes.length <= 10^5`
- `envelopes[i].length == 2`
- `1 <= wi, hi <= 10^5`

## Hints

<details><summary>Hint 1</summary>

Sort by width ascending; for equal widths, sort by height DESCENDING.

</details>

<details><summary>Hint 2</summary>

The problem reduces to Longest Increasing Subsequence on the height sequence.

</details>

<details><summary>Hint 3</summary>

Use binary search on a "tails" array for O(n log n) LIS.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;
    vector<vector<int>> envelopes(n, vector<int>(2));
    for (int i = 0; i < n; i++) cin >> envelopes[i][0] >> envelopes[i][1];

    // Write your solution here.
    // Print the maximum nesting chain length.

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
        int[][] envelopes = new int[n][2];
        for (int i = 0; i < n; i++) { envelopes[i][0] = sc.nextInt(); envelopes[i][1] = sc.nextInt(); }

        // Write your solution here.
        // Print the maximum nesting chain length.
    }
}

```

**python**

```python
def main():
    n = int(input())
    envelopes = [list(map(int, input().split())) for _ in range(n)]

    # Write your solution here.
    # Print the maximum nesting chain length.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(data[0]);
const envelopes = [];
for (let i = 0; i < n; i++) envelopes.push(data[1 + i].split(/\s+/).map(Number));

// Write your solution here.
// Print the maximum nesting chain length.

```

## Sample test cases

**Test 1**

Input:

```
4
5 4
6 4
6 7
2 3
```

Expected output:

```
3
```

