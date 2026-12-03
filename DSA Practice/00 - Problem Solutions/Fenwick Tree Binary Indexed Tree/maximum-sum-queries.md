# Maximum Sum Queries

Difficulty: **Advanced** · Level 3 · 12 min read · Tags: fenwick-tree, monotonic-stack, binary-search, sorting · Category: Fenwick Tree Binary Indexed Tree

> Brute force to optimized: offline sorting by one threshold dimension, swept with a monotonic stack keyed by the other, answered via binary search.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/maximum-sum-queries  
Code editor: https://algorithmxlr8.io/solve-dsa/maximum-sum-queries

## 1. Problem Statement

**Problem Summary:** Given two integer arrays nums1 and nums2 of equal length n (0-indexed), and a 2D array queries where queries[i] = [x_i, y_i], for each query find the maximum value of nums1[j] + nums2[j] among all indices j such that nums1[j] >= x_i AND nums2[j] >= y_i. If no such index exists for a query, the answer for it is -1.

![](../images/maximum-sum-queries/1785415519480-445159697.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | nums1, nums2 (equal length arrays), queries (array of [x, y] pairs) |
| Output | For each query, the maximum nums1[j]+nums2[j] satisfying both conditions, or -1 |
| Goal | Answer all queries efficiently using an offline sort plus a monotonic stack |
| Constraints | 1 <= n, queries.length <= 10^5 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| A query with TWO simultaneous threshold conditions (nums1[j]>=x AND nums2[j]>=y) | Offline processing: sort both the data and the queries by one dimension, then handle the other dimension with a monotonic stack |
| "Maximum value satisfying a range condition," repeated across many queries | Answering with a monotonic stack plus binary search rather than a fresh scan per query |

---

## 3. Understand the Problem

Each query asks: among all indices where nums1 is at least x AND nums2 is at least y, what is the largest possible nums1+nums2 sum? Since both x and y constraints must hold together, and queries can repeat with different thresholds, the direct per-query scan is too slow at scale, but processing everything offline in a smart order avoids repeating work.

> **Analogy: Matching Job Candidates to Two Minimum Requirements**
> 
> Picture nums1 and nums2 as two separate skill scores for each candidate, and each query as a job needing BOTH skills above certain minimums. You want the best combined score among candidates meeting both bars, for many different jobs at once, without re-scanning every candidate for every job.

![](../images/maximum-sum-queries/1785415521442-507244128.png)

*Process queries from the largest x threshold down, adding candidates as their nums1 satisfies each query's x, then use a structure keyed by nums2*

---

## 4. Understand with Examples

### Example: nums1 = [4, 3, 1, 2], nums2 = [2, 4, 9, 5], queries = [[4,1],[1,3],[2,5]]

| Query [x,y] | Valid indices (nums1>=x and nums2>=y) | Best sum |
|---|---|---|
| [4,1] | index 0 (nums1=4,nums2=2) | 6 |
| [1,3] | indices 0,1,3 -> sums 6,7,7 | 10 |
| [2,5] | indices 1,3 -> sums 7,7 | 7 |

---

## 5. How Should We Think?

Before scanning every pair for every query, notice that sorting BOTH the array pairs and the queries by nums1/x in descending order lets a single left-to-right pass "unlock" pairs satisfying the x condition exactly once each, leaving only the y condition to handle per query, which a monotonic stack (keyed by nums2, storing the best sum) answers via binary search.

> 💡 **Building the Intuition**
> 
> Observation 1: Process queries in DESCENDING order of x. As x decreases, more and more (index) pairs become "eligible" (satisfy nums1[j] >= x), and once a pair becomes eligible, it stays eligible for all remaining (smaller-x) queries.  
>   
> Observation 2: This means each pair can be added to a shared structure EXACTLY ONCE, at the moment its nums1 value first satisfies the current query's x threshold, when pairs are also pre-sorted by nums1 descending.  
>   
> Observation 3: Once added, only the nums2 (y) condition remains to check for each query. Maintaining the added pairs as a monotonic stack keyed by nums2 (increasing), where the SUM is also kept increasing by discarding any pair whose sum is not better than one with a smaller or equal nums2, lets a binary search quickly find the best sum among all pairs with nums2 >= the query's y.  
>   
> Observation 4: The stack is monotonic in both dimensions simultaneously: since y increases going up the stack, and any pair whose sum does not exceed a later (larger-y) pair's sum is useless and discarded, the remaining sums are also increasing, making a binary search valid.

This leads to sorting pairs and queries together by nums1/x descending, adding each pair to a monotonic stack (keyed by nums2, with dominated smaller-sum entries removed) exactly once, and answering each query via a binary search on that stack for the first nums2 >= y.

---

## 6. Brute Force Solution

For each query, scan every index directly, checking both conditions and tracking the best sum.

### Step by step algorithm

- For each query [x, y], scan every index j.
- If nums1[j] >= x and nums2[j] >= y, consider nums1[j]+nums2[j] as a candidate for the best sum.
- Return -1 if no index satisfies both conditions.

**python**

```python
def maximum_sum_queries_brute(nums1, nums2, queries):
    n = len(nums1)
    res = []
    for x, y in queries:
        best = -1
        for i in range(n):                                    # scan every index, every query
            if nums1[i] >= x and nums2[i] >= y:
                best = max(best, nums1[i] + nums2[i])
        res.append(best)
    return res
```

**java**

```java
public class Main {
    static int[] maximumSumQueriesBrute(int[] nums1, int[] nums2, int[][] queries) {
        int n = nums1.length;
        int[] res = new int[queries.length];
        for (int q = 0; q < queries.length; q++) {
            int x = queries[q][0], y = queries[q][1], best = -1;
            for (int i = 0; i < n; i++)                             // scan every index, every query
                if (nums1[i] >= x && nums2[i] >= y) best = Math.max(best, nums1[i] + nums2[i]);
            res[q] = best;
        }
        return res;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<int> maximumSumQueriesBrute(vector<int>& nums1, vector<int>& nums2, vector<vector<int>>& queries) {
    int n = nums1.size();
    vector<int> res;
    for (auto& q : queries) {
        int x = q[0], y = q[1], best = -1;
        for (int i = 0; i < n; i++)                                 // scan every index, every query
            if (nums1[i] >= x && nums2[i] >= y) best = max(best, nums1[i] + nums2[i]);
        res.push_back(best);
    }
    return res;
}
```

### Why the code is written this way

- Every query independently re-scans all n indices, recomputing eligibility and the best sum from scratch.
- No information is shared or reused between different queries.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(n times queries.length).  
> **Space:** O(1) extra (excluding the output).

**Limitation:** with both n and queries.length up to 10^5, this is up to 10^10 operations, far too slow; sorting both pairs and queries, then reusing a shared monotonic stack across queries, answers all of them in O((n + queries.length) log n) total.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why per-query scanning is wasteful: the same underlying (nums1, nums2, sum) data is re-examined from scratch for every query, even though the SET of pairs satisfying a given x threshold only grows as x decreases.  
>   
> The offline trick: sort both the index pairs and the queries by their x-related value in descending order. Then, walking through queries from the largest x downward, incrementally add pairs whose nums1 now satisfies the current threshold, so each pair is added exactly once across the whole process.  
>   
> Handling the y condition efficiently: maintain the growing set of eligible pairs as a monotonic stack sorted by nums2 ascending, where before pushing a new pair, any existing top-of-stack entries with a sum less than or equal to the new pair's sum are popped (since a pair with a SMALLER nums2 but a smaller-or-equal sum can never be the best answer once a larger-nums2, larger-sum pair exists). This keeps both nums2 and sum simultaneously increasing up the stack.  
>   
> Answering a query: binary search the monotonic stack for the first nums2 >= the query's y; because sums increase alongside nums2 in the cleaned stack, that position holds the best possible sum for that query.

Sort pairs by nums1 descending, sort queries by x descending. Walk through queries in that order, adding newly-eligible pairs into a monotonic stack (keyed by nums2, sums kept increasing by discarding dominated entries), then binary search the stack for each query's y threshold.

---

## 9. Optimized Solution

### Dry run for nums1=[4,3,1,2], nums2=[2,4,9,5]

| Step | Action |
|---|---|
| Pairs sorted by nums1 desc | (4,2) sum6, (3,4) sum7, (2,5) sum7, (1,9) sum10 |
| Queries sorted by x desc | [4,1] first, then [2,5], then [1,3] |
| Process [4,1] | add (4,2) sum6 -> stack: [(y=2,sum=6)]; query y=1 -> best=6 |
| Process [2,5] | add (3,4) sum7 (pops nothing, 7>6 kept since y differs) -> stack: [(2,6),(4,7)]; add (2,5) sum7 -> pops (4,7) since 7 stack: [(2,6),(5,7)]; query y=5 -> best=7 |
| Process [1,3] | add (1,9) sum10 -> pops (5,7) since 7 stack: [(2,6),(9,10)]; query y=3 -> first y>=3 is (9,10) -> best=10 |

![](../images/maximum-sum-queries/1785415524649-737794117.png)

*The monotonic stack keeps nums2 and sum both increasing, enabling binary search per query*

**python**

```python
def maximum_sum_queries(nums1, nums2, queries):
    n = len(nums1)
    idxs = sorted(range(n), key=lambda i: -nums1[i])
    qn = len(queries)
    q_order = sorted(range(qn), key=lambda i: -queries[i][0])

    stack_y, stack_sum = [], []       # both strictly increasing bottom to top
    res = [-1] * qn
    ptr = 0
    for qi in q_order:
        x, y = queries[qi]
        while ptr < n and nums1[idxs[ptr]] >= x:
            i = idxs[ptr]
            yy, s = nums2[i], nums1[i] + nums2[i]
            while stack_sum and stack_sum[-1] <= s:      # remove dominated entries
                stack_sum.pop()
                stack_y.pop()
            stack_y.append(yy)
            stack_sum.append(s)
            ptr += 1
        # binary search for the first y-value >= query y
        lo, hi, best = 0, len(stack_y) - 1, -1
        while lo <= hi:
            mid = (lo + hi) // 2
            if stack_y[mid] >= y:
                best = stack_sum[mid]
                hi = mid - 1
            else:
                lo = mid + 1
        res[qi] = best
    return res
```

**java**

```java
import java.util.*;

public class Main {
    static int[] maximumSumQueries(int[] nums1, int[] nums2, int[][] queries) {
        int n = nums1.length;
        Integer[] idxs = new Integer[n];
        for (int i = 0; i < n; i++) idxs[i] = i;
        Arrays.sort(idxs, (a, b) -> nums1[b] - nums1[a]);
        int qn = queries.length;
        Integer[] qOrder = new Integer[qn];
        for (int i = 0; i < qn; i++) qOrder[i] = i;
        Arrays.sort(qOrder, (a, b) -> queries[b][0] - queries[a][0]);

        int[] stackY = new int[n], stackSum = new int[n];
        int top = -1;
        int[] res = new int[qn];
        Arrays.fill(res, -1);
        int ptr = 0;
        for (int qi : qOrder) {
            int x = queries[qi][0], y = queries[qi][1];
            while (ptr < n && nums1[idxs[ptr]] >= x) {
                int i = idxs[ptr];
                int yy = nums2[i], s = nums1[i] + nums2[i];
                while (top >= 0 && stackSum[top] <= s) top--;      // remove dominated entries
                stackY[++top] = yy;
                stackSum[top] = s;
                ptr++;
            }
            int lo = 0, hi = top, best = -1;
            while (lo <= hi) {
                int mid = (lo + hi) / 2;
                if (stackY[mid] >= y) { best = stackSum[mid]; hi = mid - 1; } else lo = mid + 1;
            }
            res[qi] = best;
        }
        return res;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<int> maximumSumQueries(vector<int>& nums1, vector<int>& nums2, vector<vector<int>>& queries) {
    int n = nums1.size();
    vector<int> idxs(n);
    iota(idxs.begin(), idxs.end(), 0);
    sort(idxs.begin(), idxs.end(), [&](int a, int b) { return nums1[a] > nums1[b]; });
    int qn = queries.size();
    vector<int> qOrder(qn);
    iota(qOrder.begin(), qOrder.end(), 0);
    sort(qOrder.begin(), qOrder.end(), [&](int a, int b) { return queries[a][0] > queries[b][0]; });

    vector<int> stackY, stackSum;      // both strictly increasing bottom to top
    vector<int> res(qn, -1);
    int ptr = 0;
    for (int qi : qOrder) {
        int x = queries[qi][0], y = queries[qi][1];
        while (ptr < n && nums1[idxs[ptr]] >= x) {
            int i = idxs[ptr];
            int yy = nums2[i], s = nums1[i] + nums2[i];
            while (!stackSum.empty() && stackSum.back() <= s) { stackSum.pop_back(); stackY.pop_back(); }
            stackY.push_back(yy);
            stackSum.push_back(s);
            ptr++;
        }
        int lo = 0, hi = (int)stackY.size() - 1, best = -1;
        while (lo <= hi) {
            int mid = (lo + hi) / 2;
            if (stackY[mid] >= y) { best = stackSum[mid]; hi = mid - 1; } else lo = mid + 1;
        }
        res[qi] = best;
    }
    return res;
}
```

### Why This Works

Processing queries from the largest x downward guarantees every pair is added to the shared stack exactly once, at the correct moment. Popping dominated entries (smaller or equal sum, smaller nums2) before each push guarantees the surviving stack is simultaneously increasing in both nums2 and sum, which is exactly the condition needed for a binary search on nums2 to correctly return the maximum sum among all entries with nums2 at least the query's y.

> **Time and Space Complexity**
> 
> **Time:** O((n + queries.length) log n), for the two sorts, plus O(log n) binary search per query and amortized O(1) per stack push/pop (each pair pushed and popped at most once).  
> **Space:** O(n + queries.length) for the sorted orders and the stack.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (per-query scan) | O(n times queries.length) | O(1) | Correct, but far too slow for n, queries.length up to 10^5. |
| Offline sort + monotonic stack + binary search | O((n + queries.length) log n) | O(n + queries.length) | The expected, efficient solution. |

---

## 11. Key Takeaways

Maximum Sum Queries is a strong example of the "offline queries, sort by one dimension, sweep with a monotonic stack for the other dimension" technique, turning a two-condition maximum query into an efficient batch computation.

### Common Mistakes

- Forgetting to sort queries alongside the original index order so results can be placed back at the correct output positions.
- Popping stack entries in the wrong direction (must remove entries with a SMALLER-OR-EQUAL sum before pushing, to preserve the increasing-sum invariant).

### Edge Cases

| Case | Expected Behavior |
|---|---|
| A query whose x and y both exceed every possible pair | Returns -1, since no index can satisfy both. |
| Duplicate queries | Each is processed and answered independently but shares the same underlying stack state. |

### Interview Tips

Explaining the two-step offline idea clearly, sort by x descending to control eligibility, then a monotonic stack keyed by y for the second condition, demonstrates strong command of the "offline queries" technique family.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"the query has two independent threshold conditions"**, think: sort by one dimension to process incrementally, and use a monotonic stack or Fenwick tree for the other.

### Interview Follow-up Questions

- How would you answer these queries if they arrived online (one at a time, must respond immediately)?
- How would you extend this to three simultaneous threshold conditions?

### Pattern Connections

- Any "answer many range/threshold queries offline" problem, solved by sorting queries and sweeping.
- Monotonic stack problems like Next Greater Element, reused here to maintain a "dominance-free" set of candidates.

> **Complexity Summary**
> 
> The brute force runs in O(n times queries.length) time; the offline sort plus monotonic stack approach runs in O((n + queries.length) log n) time and O(n + queries.length) space.

---

## 12. Final Summary

- **Pattern:** offline query processing, sort by one dimension (x), sweep incrementally, and use a monotonic stack for the other dimension (y).
- **Core Idea:** add each pair to the shared stack exactly once when it becomes eligible; keep the stack simultaneously increasing in y and sum by discarding dominated entries; binary search per query.
- **Time:** O(n times queries.length) for the brute force, O((n + queries.length) log n) for the optimized approach.
- **Space:** O(1) versus O(n + queries.length).
- **Most Important Observation:** sorting both pairs and queries by the same dimension turns repeated re-scanning into a single incremental sweep.
- **Interview Difficulty:** a hard problem combining offline sorting, a monotonic stack, and binary search in one solution.
- **One line memory trick:** sort by x descending, sweep pairs into a dominance-free stack keyed by y, binary search per query.

---

# Practice in the code editor

## Problem

You are given two 0-indexed integer arrays nums1 and nums2, each of length n, and a 1-indexed 2D array queries where queries[i] = [xi, yi].

For the ith query, find the maximum value of nums1[j] + nums2[j] among all indices j (0 = xi and nums2[j] >= yi, or -1 if there is no j satisfying the constraints.

Return an array answer where answer[i] is the answer to the ith query.

Both conditions must hold for the same index j. Each query is answered independently and the answers are reported in the same order as the queries are given.

Input format: the first line contains n. The second line contains the n integers of nums1. The third line contains the n integers of nums2. The fourth line contains q, the number of queries. Each of the next q lines contains two integers x and y describing one query.

Output format: print the q answers on one line, separated by single spaces, in the original query order.

## Examples

**Example 1**

```
Input:  nums1 = [4,3,1,2], nums2 = [2,4,9,5], queries = [[4,1],[1,3],[2,5]]
Output: [6,10,7]
```

For the 1st query xi = 4 and yi = 1, we can select index j = 0 since nums1[j] >= 4 and nums2[j] >= 1. The sum nums1[j] + nums2[j] is 6, and we can show that 6 is the maximum we can obtain.
For the 2nd query xi = 1 and yi = 3, we can select index j = 2 since nums1[j] >= 1 and nums2[j] >= 3. The sum nums1[j] + nums2[j] is 10, and we can show that 10 is the maximum we can obtain.
For the 3rd query xi = 2 and yi = 5, we can select index j = 3 since nums1[j] >= 2 and nums2[j] >= 5. The sum nums1[j] + nums2[j] is 7, and we can show that 7 is the maximum we can obtain.
**Example 2**

```
Input:  nums1 = [2,1], nums2 = [2,3], queries = [[3,3]]
Output: [-1]
```

There is one query with xi = 3 and yi = 3. For every index j, either nums1[j] < xi or nums2[j] < yi. Hence, there is no solution and the answer is -1.

## Constraints

- `nums1.length == nums2.length`
- `n == nums1.length`
- `1 <= n <= 10^5`
- `1 <= nums1[i], nums2[i] <= 10^9`
- `1 <= queries.length <= 10^5`
- `queries[i].length == 2`
- `1 <= xi, yi <= 10^9`

## Hints

<details><summary>Hint 1</summary>

Sort pairs by nums1 descending and queries by x descending.

</details>

<details><summary>Hint 2</summary>

Sweep queries in that order, adding pairs whose nums1 now satisfies the threshold into a monotonic stack keyed by nums2.

</details>

<details><summary>Hint 3</summary>

Keep the stack simultaneously increasing in nums2 and sum by discarding dominated entries before each push, then binary search per query.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;
    vector<int> nums1(n), nums2(n);
    for (int i = 0; i < n; i++) cin >> nums1[i];
    for (int i = 0; i < n; i++) cin >> nums2[i];
    int q;
    cin >> q;
    vector<vector<int>> queries(q, vector<int>(2));
    for (int i = 0; i < q; i++) cin >> queries[i][0] >> queries[i][1];

    // Write your solution here.
    // Print the answers space-separated, in original query order.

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
        int[] nums1 = new int[n], nums2 = new int[n];
        for (int i = 0; i < n; i++) nums1[i] = sc.nextInt();
        for (int i = 0; i < n; i++) nums2[i] = sc.nextInt();
        int q = sc.nextInt();
        int[][] queries = new int[q][2];
        for (int i = 0; i < q; i++) { queries[i][0] = sc.nextInt(); queries[i][1] = sc.nextInt(); }

        // Write your solution here.
        // Print the answers space-separated, in original query order.
    }
}

```

**python**

```python
def main():
    n = int(input())
    nums1 = list(map(int, input().split()))
    nums2 = list(map(int, input().split()))
    q = int(input())
    queries = [list(map(int, input().split())) for _ in range(q)]

    # Write your solution here.
    # Print the answers space-separated, in original query order.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
let ptr = 0;
const n = parseInt(data[ptr++]);
const nums1 = data[ptr++].split(/\s+/).map(Number);
const nums2 = data[ptr++].split(/\s+/).map(Number);
const q = parseInt(data[ptr++]);
const queries = [];
for (let i = 0; i < q; i++) queries.push(data[ptr++].split(/\s+/).map(Number));

// Write your solution here.
// Print the answers space-separated, in original query order.

```

## Sample test cases

**Test 1**

Input:

```
4
4 3 1 2
2 4 9 5
3
4 1
1 3
2 5
```

Expected output:

```
6 10 7
```

