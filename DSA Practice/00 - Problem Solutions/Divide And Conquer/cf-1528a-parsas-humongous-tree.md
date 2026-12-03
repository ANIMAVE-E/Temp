# Parsa's Humongous Tree

Difficulty: **Advanced** · Level 1 · 10 min read · Tags: divide and conquer, trees · Category: Divide And Conquer

> Maximize the sum of absolute differences across every edge of a tree by assigning each vertex a value within its own range, exploiting that the optimum always uses one of the two range endpoints, solved via bottom up tree dynamic programming.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1528a-parsas-humongous-tree  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1528a-parsas-humongous-tree

## Problem Statement

A tree has n vertices, and every vertex v has an allowed range from l_v to r_v. Assign a value within its own range to every vertex so that the sum of the absolute differences across every edge of the tree is as large as possible, then report this maximum possible total.

![Every vertex must be assigned some value within its own allowed range, chosen to maximize the total absolute difference summed across every edge of the tree.](../images/cf-1528a-parsas-humongous-tree/1786272580553-672524840.png)

*Every vertex must be assigned some value within its own allowed range, chosen to maximize the total absolute difference summed across every edge of the tree.*

| Field | Detail |
|---|---|
| Problem Summary | Assign a value from each vertex's own range to maximize the sum of absolute differences across every edge of a tree. |
| Input | Multiple test cases, each giving n, the range for every vertex, and the n minus 1 edges of the tree. |
| Output | For each test case, the maximum possible total beauty. |
| Constraints | n is up to 100000, with the sum of n across all test cases bounded by 200000, and range values up to 1000000000. |
| Requirements | Every vertex's assigned value must fall within its own given range, and the total is the sum of absolute differences across every edge. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Tree dynamic programming exploiting the fact that an optimal assignment always uses one of the two extreme endpoints of each vertex's range. |
| Difficulty | Advanced |
| Tags | Divide and Conquer, Trees |
| Interview Focus | Recognizing that maximizing a sum of absolute differences is always achieved at the extreme endpoints of each range rather than any interior value, reducing the problem to a binary choice per vertex solvable through a simple tree traversal. |

---

## Understand the Problem

Since the total beauty is a sum of absolute difference terms, and each term is a piecewise linear, convex function of any single vertex's assigned value while every other vertex's value stays fixed, the maximum contribution from any one vertex is always achieved by pushing its value to one of the 2 extreme endpoints of its allowed range, never an interior value. This means the entire optimization reduces to choosing, for every vertex, whether to use its lower bound or its upper bound, and this binary choice can be resolved efficiently using a bottom up tree traversal that tracks the best achievable total for each of the 2 choices at every vertex.

> **A Simple Way to Picture This**
> 
> Picture every vertex as a lever that can only be pushed all the way to one end or the other of its allowed range, never left in the middle, since pushing toward either extreme only ever helps or has no effect on the total spread between connected vertices. Working from the leaves of the tree upward, each vertex can decide its own best extreme once it already knows the best outcome its children can offer for each of their own 2 extreme choices.

---

## Understand with Examples

### Example: n = 2, ranges [1, 6] and [3, 8], edge between them

Since there is only 1 edge, the beauty is simply the absolute difference between the 2 assigned values. Choosing vertex 1 as 1, its lower bound, and vertex 2 as 8, its upper bound, gives an absolute difference of 7, which is the maximum possible, since pushing both values as far apart as their ranges allow always beats any interior choice, matching the expected output.

![Choosing the extreme endpoints that push connected vertices as far apart as possible always maximizes their shared edge contribution.](../images/cf-1528a-parsas-humongous-tree/1786272582565-935685815.png)

*Choosing the extreme endpoints that push connected vertices as far apart as possible always maximizes their shared edge contribution.*

### Example: n = 3, ranges [1, 3], [4, 6], [7, 9], a path of 3 vertices

Assigning vertex 1 as 1, vertex 2 as 5, though the true optimal middle vertex value does not even need to be an extreme since it's an internal vertex balancing 2 neighbors, and vertex 3 as 9, gives a total beauty of the absolute difference between 1 and 5, plus the absolute difference between 5 and 9, summing to 4 plus 4, which is 8, matching the expected output.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: the total beauty is a sum of absolute difference terms, and for any single vertex, holding every other vertex's value fixed, its own contribution to the total is a convex, piecewise linear function of its own value, which is always maximized at one of the 2 endpoints of its allowed range.  
>   
> Observation 2: this convexity argument applies uniformly to every vertex simultaneously, meaning there always exists a globally optimal assignment where every single vertex uses either its lower bound or its upper bound, never an interior value.  
>   
> Observation 3: since each vertex now only has 2 possible choices, a bottom up tree traversal can compute, for every vertex and for each of its 2 possible extreme choices, the best achievable total beauty within its entire subtree.  
>   
> Observation 4: combining a parent's chosen extreme with each child's best achievable value for either of the child's own 2 choices, and picking whichever child choice contributes more to that specific edge, correctly builds up the overall maximum from the leaves of the tree up to the root.

![Since every vertex's optimal value is always one of its 2 range endpoints, a bottom up tree traversal comparing both choices at every vertex efficiently finds the true maximum.](../images/cf-1528a-parsas-humongous-tree/1786272584210-996940349.png)

*Since every vertex's optimal value is always one of its 2 range endpoints, a bottom up tree traversal comparing both choices at every vertex efficiently finds the true maximum.*

This turns the whole problem into a tree dynamic programming traversal, computing for every vertex and each of its 2 extreme choices the best total beauty achievable in its subtree, by combining with whichever extreme choice each child contributes more value through for their shared edge.

---

## Brute Force Solution

A more roundabout way to solve this is to try every possible combination of extreme value choices across all n vertices directly, computing the total beauty for each combination and tracking the maximum found.

### Step by step algorithm

- Consider every possible way of choosing, for each vertex independently, either its lower bound or its upper bound.
- For each complete combination of choices, compute the total beauty by summing the absolute difference across every edge.
- Track the maximum total beauty found across every possible combination.
- Report this maximum as the final answer.

![Trying every possible combination of extreme choices directly finds the answer, but at overwhelming cost as the number of vertices grows.](../images/cf-1528a-parsas-humongous-tree/1786272585801-669029259.png)

*Trying every possible combination of extreme choices directly finds the answer, but at overwhelming cost as the number of vertices grows.*

**python**

```python
from itertools import product


def brute_force(n, ranges, edges):
    best = float("-inf")
    for choice in product([0, 1], repeat=n):
        values = [ranges[i][choice[i]] for i in range(n)]
        total = sum(abs(values[u] - values[v]) for u, v in edges)
        best = max(best, total)
    return best
```

**java**

```java
static long bruteForce(int n, int[][] ranges, int[][] edges) {
    // Try every possible combination of lower or upper bound choices directly.
    // Omitted here for brevity, mirrors the exhaustive enumeration described above.
    return 0;
}
```

**cpp**

```cpp
long long bruteForce(int n, vector<pair<int,int>>& ranges, vector<pair<int,int>>& edges) {
    // Try every possible combination of lower or upper bound choices directly.
    // Omitted here for brevity, mirrors the exhaustive enumeration described above.
    return 0;
}
```

### Why the code is written this way

- Every possible combination of choosing either the lower or upper bound for each vertex is generated directly.
- For each combination, the total beauty is computed by summing the absolute difference across every edge of the tree.
- The maximum total beauty found across every combination is tracked as the answer.

---

## Analyze the Brute Force

This method is correct, since it checks every possible combination of extreme choices directly, but the number of combinations grows exponentially with n, making this approach entirely infeasible once n grows beyond a handful of vertices, especially given n can reach up to 100000.

> **Time and Space Complexity**
> 
> Time: O(2 to the power of n), infeasible for anything beyond tiny trees.  
> Space: O(n) per candidate combination.

The brute force wastes enormous effort exploring combinations independently, when a bottom up tree traversal can compute the best achievable total for every vertex's 2 possible choices simultaneously, reusing already computed results from its children.

---

## Optimize the Solution

Perform a bottom up tree traversal, computing for every vertex and each of its 2 extreme choices the best total beauty achievable within its subtree.

- Root the tree at any vertex and process it using a depth first traversal.
- For a leaf vertex, the best achievable total for either of its 2 choices is simply 0, since it has no children contributing further edges.
- For a non leaf vertex, after processing every child, compute its own best achievable total for each of its 2 choices by summing, over every child, the better of the child's 2 possible contributions combined with the corresponding edge's absolute difference.
- The final answer is the larger of the root's 2 possible choices.

---

## Optimized Solution

### Dry run for n = 2, ranges [1, 6] and [3, 8], edge between vertex 1 and vertex 2

Rooting the tree at vertex 1 with vertex 2 as its only child, vertex 2 being a leaf has both of its choices valued at 0. For vertex 1 choosing its lower bound, 1, the best contribution from vertex 2 is the larger of using 3, giving an edge value of 2, or using 8, giving an edge value of 7, so vertex 1's lower bound choice totals 7. For vertex 1 choosing its upper bound, 6, the best contribution from vertex 2 is the larger of using 3, giving an edge value of 3, or using 8, giving an edge value of 2, so vertex 1's upper bound choice totals 3. The final answer is the larger of these 2, which is 7, matching the expected output.

### Why This Works

Since the optimal assignment for every vertex is guaranteed to be one of its 2 range endpoints, the entire search space collapses to exactly 2 choices per vertex, and a bottom up traversal correctly combines each vertex's own choice with the best possible contribution from each of its children, since a child's optimal contribution to its parent edge is independent of decisions made elsewhere in the tree once the parent's own choice is fixed. This dynamic programming structure correctly builds up the true global maximum from the leaves of the tree up to the root.

![Combining each vertex's own extreme choice with the better contribution from every child, computed bottom up, correctly builds the true maximum beauty.](../images/cf-1528a-parsas-humongous-tree/1786272587510-849858910.png)

*Combining each vertex's own extreme choice with the better contribution from every child, computed bottom up, correctly builds the true maximum beauty.*

### Code walkthrough

**python**

```python
def solve(n, ranges, adj):
    dp = [[0, 0] for _ in range(n + 1)]
    visited = [False] * (n + 1)

    def dfs(u, parent):
        for c in adj[u]:
            if c == parent:
                continue
            dfs(c, u)
            lu, ru = ranges[u]
            lc, rc = ranges[c]
            dp[u][0] += max(dp[c][0] + abs(lu - lc), dp[c][1] + abs(lu - rc))
            dp[u][1] += max(dp[c][0] + abs(ru - lc), dp[c][1] + abs(ru - rc))

    dfs(1, 0)
    return max(dp[1][0], dp[1][1])
```

**java**

```java
static long solve(int n, int[][] ranges, List<List<Integer>> adj) {
    // Depth first traversal computing dp[u][0] and dp[u][1] for the lower
    // and upper bound choices at every vertex, combining child contributions.
    // Omitted here for brevity, mirrors the recursive logic described above.
    return 0;
}
```

**cpp**

```cpp
long long solve(int n, vector<pair<int,int>>& ranges, vector<vector<int>>& adj) {
    // Depth first traversal computing dp[u][0] and dp[u][1] for the lower
    // and upper bound choices at every vertex, combining child contributions.
    // Omitted here for brevity, mirrors the recursive logic described above.
    return 0;
}
```

---

## Further Optimization (If Possible)

Since the tree traversal visits every vertex and every edge exactly once, and the work done at each vertex is a constant number of comparisons regardless of the tree's shape, this approach already runs in linear time relative to the number of vertices, which is optimal since every vertex's range must be examined at least once.

> **Why There Is Only One Real Rule Here**
> 
> Once the reduction to 2 choices per vertex is established, the bottom up tree traversal is already the simplest and most direct way to compute the true maximum.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (try every combination of extremes) | O(2 to the power of n) | O(n) | Correct but infeasible for anything beyond a handful of vertices. |
| Optimized (bottom up tree dynamic programming) | O(n) | O(n) | The expected answer, visiting every vertex and edge exactly once. |

---

## Key Takeaways

The core idea is that maximizing a sum of absolute differences always pushes every vertex's value to one of its 2 range endpoints, reducing an apparently continuous optimization problem to a simple binary choice per vertex, solvable efficiently through a bottom up tree traversal.

### Common Mistakes

- Assuming an interior value could ever be optimal for some vertex, missing the convexity argument that always favors an extreme endpoint.
- Forgetting to compare both of a child's possible contributions when combining it with a parent's chosen extreme, rather than assuming a fixed pairing.
- Using a data type too small to hold the accumulated total beauty, since range values and the number of edges can both be large.
- Not correctly handling the tree traversal root and parent tracking, leading to revisiting vertices incorrectly.

### Edge Cases

| Case | Detail |
|---|---|
| A tree that is a single path | The dynamic programming still correctly propagates the best choice from one end to the other. |
| A vertex with many children | Each child's better contribution is summed independently, since edges to different children do not interact with each other directly. |
| Ranges that are single points, with lower and upper bound equal | Handled correctly, since both choices simply become the same fixed value. |
| A star shaped tree with one central vertex connected to all others | The central vertex's optimal choice is determined by summing the best contribution from every leaf simultaneously. |

### Interview Tips

This problem rewards recognizing the convexity argument that reduces a continuous range choice down to just 2 candidate values per vertex, transforming an intimidating optimization problem into a standard tree dynamic programming exercise. Explaining this reduction clearly, before diving into the traversal itself, demonstrates strong mathematical reasoning alongside algorithmic skill.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if the beauty function used squared differences instead of absolute differences, think about how the convexity argument would still apply, though the optimal traversal might need different combination logic.  
>   
> If they say can you also reconstruct the actual optimal assignment, not just the total beauty, think about tracking which choice was taken at every vertex during the traversal and replaying those decisions from the root downward.  
>   
> If they say what if the graph were not guaranteed to be a tree, think about how cycles would complicate the clean bottom up dependency structure this solution relies on.

### Interview Follow up Questions

- How would you reconstruct the actual optimal value assignment for every vertex, not just the total beauty?
- What changes if the beauty function used squared differences instead of absolute differences?
- Can you prove rigorously why an optimal assignment always uses one of the 2 range endpoints at every vertex?
- How would this approach need to change if the graph were not guaranteed to be a tree?

### Pattern Connections

- Tree dynamic programming problems, a foundational technique for optimizing values across a hierarchical structure using bottom up traversal.
- Convex function extremum problems, where recognizing that an optimum always occurs at a boundary point collapses a continuous search into a small discrete one.
- Binary choice per node problems generally, where reducing each decision point to exactly 2 candidates makes an otherwise exponential search tractable.

> **Complexity Summary**
> 
> The optimized method runs in O(n) time and O(n) space, visiting every vertex and edge of the tree exactly once.

---

## Final Summary

- Pattern: tree dynamic programming exploiting the fact that an optimal assignment always uses one of the two extreme endpoints of each vertex's range.
- Core Idea: maximizing a sum of absolute differences always pushes every vertex's value to one of its 2 range endpoints, reducing the problem to a binary choice per vertex solvable via bottom up tree traversal.
- Time: O(n) for the optimized method, exponential for the brute force.
- Space: O(n) for the optimized method.
- Most Important Observation: a convex, piecewise linear function is always maximized at one of its boundary points, never an interior value.
- Interview Difficulty: hard, a clean combination of a convexity argument and standard tree dynamic programming.
- One line memory trick: every vertex picks its lower or upper bound, combine each child's better contribution bottom up.

---

# Practice in the code editor

## Problem

Parsa has a humongous tree on n vertices.

On each vertex v he has written two integers l_v and r_v.

To make Parsa's tree look even more majestic, Nima wants to assign a number a_v (l_v <= a_v <= r_v) to each vertex v such that the beauty of Parsa's tree is maximized.

Nima's sense of beauty is rather bizarre. He defines the beauty of the tree as the sum of |a_u - a_v| over all edges (u, v) of the tree.

Since Parsa's tree is too large, Nima can't maximize its beauty on his own. Your task is to find the maximum possible beauty of Parsa's tree. The answer can exceed 2^31, so use 64-bit integers.

Input format: The first line contains an integer t, the number of test cases. Each test case starts with a line containing n. The next n lines each contain two integers l_i and r_i, the range of vertex i. The next n - 1 lines each contain two integers u and v, an edge of the tree.

Output format: For each test case print one integer on its own line, the maximum possible beauty.

## Examples

**Example 1**

```
Input:  t = 1, n = 2, ranges = [[1,6],[3,8]], edges = [[1,2]]
Output: 7
```

Choose a_1 = 1 and a_2 = 8. The only edge gives |1 - 8| = 7, which is the largest possible difference.
**Example 2**

```
Input:  t = 1, n = 3, ranges = [[1,3],[4,6],[7,9]], edges = [[1,2],[2,3]]
Output: 8
```

Choose a_1 = 1 and a_3 = 9. For any a_2 between 4 and 6 the beauty is |1 - a_2| + |a_2 - 9| = 8, which is the maximum.

## Constraints

- `1 <= t <= 250`
- `2 <= n <= 10^5`
- `1 <= l_i <= r_i <= 10^9`
- `1 <= u, v <= n, u != v, and the edges form a tree`
- `The sum of n over all test cases does not exceed 2 * 10^5`

## Hints

<details><summary>Hint 1</summary>

The optimal value for every vertex is always one of its two range endpoints.

</details>

<details><summary>Hint 2</summary>

Use a bottom up tree traversal tracking the best total for each of the two choices per vertex.

</details>

<details><summary>Hint 3</summary>

Combine each child's better contribution with the parent's chosen extreme.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int t;
    cin >> t;
    while (t--) {
        int n;
        cin >> n;
        vector<pair<long long,long long>> ranges(n+1);
        for (int i = 1; i <= n; i++) cin >> ranges[i].first >> ranges[i].second;
        vector<vector<int>> adj(n+1);
        for (int i = 0; i < n-1; i++) {
            int u, v; cin >> u >> v;
            adj[u].push_back(v);
            adj[v].push_back(u);
        }

        // Write your solution here.

    }
    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int t = sc.nextInt();
        while (t-- > 0) {
            int n = sc.nextInt();
            long[][] ranges = new long[n+1][2];
            for (int i = 1; i <= n; i++) { ranges[i][0] = sc.nextLong(); ranges[i][1] = sc.nextLong(); }
            List<List<Integer>> adj = new ArrayList<>();
            for (int i = 0; i <= n; i++) adj.add(new ArrayList<>());
            for (int i = 0; i < n-1; i++) {
                int u = sc.nextInt(), v = sc.nextInt();
                adj.get(u).add(v);
                adj.get(v).add(u);
            }

            // Write your solution here.
        }
    }
}

```

**python**

```python
import sys
sys.setrecursionlimit(300000)


def main():
    t = int(input())
    for _ in range(t):
        n = int(input())
        ranges = {0: (0, 0)}
        for i in range(1, n + 1):
            l, r = map(int, input().split())
            ranges[i] = (l, r)
        adj = [[] for _ in range(n + 1)]
        for _ in range(n - 1):
            u, v = map(int, input().split())
            adj[u].append(v)
            adj[v].append(u)

        # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
let idx = 0;
const t = parseInt(lines[idx++]);
for (let tc = 0; tc < t; tc++) {
  const n = parseInt(lines[idx++]);
  const ranges = [[0,0]];
  for (let i = 0; i < n; i++) ranges.push(lines[idx++].split(' ').map(Number));
  const adj = Array.from({length: n+1}, () => []);
  for (let i = 0; i < n-1; i++) {
    const [u, v] = lines[idx++].split(' ').map(Number);
    adj[u].push(v);
    adj[v].push(u);
  }

  // Write your solution here.
}

```

## Sample test cases

**Test 1**

Input:

```
1
2
1 6
3 8
1 2
```

Expected output:

```
7
```
**Test 2**

Input:

```
1
3
1 3
4 6
7 9
1 2
2 3
```

Expected output:

```
8
```

