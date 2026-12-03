# Linova and Kingdom

Difficulty: **Intermediate** · Level 2 · 8 min read · Tags: trees, greedy, dfs-recursion · Category: Trees

> Choose exactly k cities to be industrial to maximize total envoy happiness, using a greedy score per city combining depth and descendant count.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1336a-linova-and-kingdom  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1336a-linova-and-kingdom

## Problem Statement

A kingdom of n cities forms a tree rooted at the capital, city 1. Choose exactly k cities to develop industry, leaving the remaining cities to develop tourism, with the capital itself allowed to be either. Every industrial city sends an envoy to the capital, and that envoy's happiness equals the number of tourism cities lying on its path to the capital. Find the maximum possible sum of every envoy's happiness.

![Each industrial city's envoy gains happiness equal to how many tourism cities sit along its path to the capital, and the goal is to maximize the total happiness across all envoys.](../images/cf-1336a-linova-and-kingdom/1786434855700-801626656.png)

*Each industrial city's envoy gains happiness equal to how many tourism cities sit along its path to the capital, and the goal is to maximize the total happiness across all envoys.*

| Field | Detail |
|---|---|
| Problem Summary | Choose exactly k cities to be industrial to maximize the total happiness of envoys counting tourism cities along their path to the capital. |
| Input | The number of cities, the number to make industrial, and the tree's edges. |
| Output | The maximum possible total happiness. |
| Constraints | The tree can be large enough that trying every possible choice of k industrial cities directly is far too slow. |
| Requirements | An envoy's happiness only counts tourism cities on its path, never industrial ones, including the capital itself if it happens to be tourism. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Greedy ranking by a per vertex score, recognizing that a city's value as an industrial choice depends on 2 competing factors, how deep it sits and how many descendants it has, combined into a single sortable metric. |
| Difficulty | Intermediate |
| Tags | Trees, Greedy, DFS/Recursion |
| Interview Focus | Recognizing that an optimization problem over a tree, with a fixed number of choices to make, often reduces to computing an independent score per node and greedily picking the best ones, once the right scoring formula is identified. |

---

## Understand the Problem

Since an envoy's happiness counts every tourism city on its path back to the capital, a city sitting deep in the tree has a naturally higher ceiling on happiness, simply because more cities separate it from the capital. At the same time, choosing a city to be industrial removes it from being countable by any of its own descendants, so a city with a large subtree beneath it, if made industrial, blocks many potential future counts from ever crediting it back to those descendants. This tension between depth, which helps, and subtree size, which hurts, is exactly what needs to be balanced when deciding which cities to choose.

> **A Simple Way to Picture This**
> 
> Picture a deep, lonely city far from the capital with no cities beneath it, an excellent candidate for industry, since it can freely count everyone above it without ever blocking anyone below it.

---

## Understand with Examples

### Example: a small kingdom of 7 cities

With the capital connected to 3 cities, 2 of which each have 2 further cities beneath them, choosing the deepest 4 cities, 1 at depth 1 with no children and 3 at depth 2, as industrial gives happiness values of 1, 2, 2, and 2, since each counts every tourism city on its own path up to the capital, summing to 7, the maximum achievable with exactly 4 industrial cities here.

![Ranking every city by how deep it sits minus how many descendants it has, and picking the top k by this ranking, directly identifies the best cities to make industrial.](../images/cf-1336a-linova-and-kingdom/1786434857867-875695398.png)

*Ranking every city by how deep it sits minus how many descendants it has, and picking the top k by this ranking, directly identifies the best cities to make industrial.*

### Example: why a city with many descendants is a poor choice

A city sitting near the capital with a large subtree beneath it, if made industrial, only gains a small amount of happiness itself, since it is not very deep, while permanently preventing every 1 of its many descendants from ever counting it as a tourism city on their own paths, making it a poor use of 1 of the limited industrial choices compared to a deeper, more isolated city.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: an industrial city's own happiness is at most its depth, the number of cities separating it from the capital.  
>   
> Observation 2: choosing a city as industrial also removes it from being countable by any of its own descendants, effectively costing 1 potential happiness point for every descendant it has.  
>   
> Observation 3: combining these 2 effects, a city's true value as an industrial choice can be captured by its depth minus its number of descendants.  
>   
> Observation 4: computing this combined score for every city once, using a single traversal to find both depth and subtree size, lets every city be ranked directly.  
>   
> Observation 5: choosing the k cities with the highest combined score, and summing their scores together, gives the maximum possible total happiness.

![Combining depth and descendant count into 1 score per city, computed with a single traversal, lets the best k cities be chosen directly by sorting.](../images/cf-1336a-linova-and-kingdom/1786434859552-976621626.png)

*Combining depth and descendant count into 1 score per city, computed with a single traversal, lets the best k cities be chosen directly by sorting.*

This turns the problem into 1 traversal computing scores, followed by sorting and summing the top k.

---

## Brute Force Solution

A brute force approach might try every possible way of choosing exactly k cities to be industrial, computing the total happiness for each choice directly, and tracking the largest total found.

### Step by step algorithm

- Consider every possible combination of exactly k cities chosen to be industrial.
- For each combination, walk from every industrial city back to the capital, counting how many tourism cities appear along that path.
- Sum these counts together to get this combination's total happiness.
- Compare this total against the largest found so far.
- Report the largest total happiness found across every possible combination.

![Testing every possible combination of industrial cities repeats work that a single scoring and sorting pass would avoid entirely.](../images/cf-1336a-linova-and-kingdom/1786434861323-976600421.png)

*Testing every possible combination of industrial cities repeats work that a single scoring and sorting pass would avoid entirely.*

**python**

```python
def brute_force(n, edges, k):
    from itertools import combinations
    from collections import defaultdict

    adj = defaultdict(list)
    for a, b in edges:
        adj[a].append(b)
        adj[b].append(a)

    parent = {1: -1}
    stack, visited = [1], {1}
    while stack:
        u = stack.pop()
        for v in adj[u]:
            if v not in visited:
                visited.add(v)
                parent[v] = u
                stack.append(v)

    def happiness(chosen):
        total = 0
        for u in chosen:
            cur = parent[u]
            while cur != -1:
                if cur not in chosen:
                    total += 1
                cur = parent[cur]
        return total

    best = 0
    for combo in combinations(range(1, n + 1), k):
        best = max(best, happiness(set(combo)))
    return best
```

**java**

```java
static long bruteForce(int n, int[][] edges, int k) {
    // Try every possible combination of industrial cities directly,
    // far too slow once the tree grows large.
    // Omitted here for brevity, mirrors the direct search shown in Python.
    return 0L;
}
```

**cpp**

```cpp
long long bruteForce(int n, vector<pair<int,int>>& edges, int k) {
    // Try every possible combination of industrial cities directly,
    // far too slow once the tree grows large.
    // Omitted here for brevity, mirrors the direct search shown in Python.
    return 0;
}
```

### Why the code is written this way

- Every possible combination of industrial cities is tried directly, guaranteeing correctness by exhaustive search.
- Walking each industrial city's path to the capital matches the problem's own happiness definition exactly.
- This approach works correctly on tiny trees, but the number of possible combinations grows explosively as the tree grows.

---

## Analyze the Brute Force

Trying every possible combination of k industrial cities means the total number of combinations grows combinatorially with the number of cities, which becomes utterly impractical well before the given limits are reached, especially since a city's true value can already be captured by a simple, independent score computable in a single traversal.

> **Time and Space Complexity**
> 
> Time: exponential in the number of cities, from checking every combination.  
> Space: O(number of cities), for tracking a chosen combination.

This motivates computing a single score per city and greedily picking the best k instead of testing every combination.

---

## Optimize the Solution

Compute every city's depth and subtree size with a single traversal from the capital. Score each city as its depth minus the number of its descendants, sort every city by this score in descending order, and sum the scores of the top k cities to get the maximum possible total happiness.

![Computing 1 score per city and summing the top k scores replaces testing every possible combination of industrial cities.](../images/cf-1336a-linova-and-kingdom/1786434863119-123484194.png)

*Computing 1 score per city and summing the top k scores replaces testing every possible combination of industrial cities.*

- Traverse the tree once from the capital, recording each city's depth along the way.
- Compute each city's subtree size, the count of itself plus every descendant, using the same traversal.
- Score each city as its depth minus its number of descendants, which is its subtree size minus 1.
- Sort every city by this score in descending order.
- Sum the scores of the top k cities in this sorted order, and report this sum as the final answer.

---

## Optimized Solution

### Dry run for the earlier 7 city example

Computing depth and descendant count for every city gives the deepest, most isolated cities the highest scores, specifically the cities at depth 1 and 2 with no children of their own. Selecting the top 4 by this score and summing them gives 1 plus 2 plus 2 plus 2, totaling 7, matching the earlier walkthrough exactly.

### Why This Works

Since an industrial city's own contribution to total happiness is bounded by its depth, and choosing it as industrial simultaneously removes 1 potential happiness point from every 1 of its descendants who might have otherwise counted it, the combined score of depth minus descendant count exactly captures a city's true net value as an industrial choice, and since these individual contributions do not interact once the top scoring cities are fixed, greedily summing the k highest scores correctly gives the true maximum achievable total happiness.

### Code walkthrough

**python**

```python
from collections import defaultdict

def solve(n, edges, k):
    adj = defaultdict(list)
    for a, b in edges:
        adj[a].append(b)
        adj[b].append(a)

    parent = {1: -1}
    depth = {1: 0}
    order = [1]
    stack, visited = [1], {1}
    while stack:
        u = stack.pop()
        for v in adj[u]:
            if v not in visited:
                visited.add(v)
                parent[v] = u
                depth[v] = depth[u] + 1
                order.append(v)
                stack.append(v)

    subtree_size = {v: 1 for v in range(1, n + 1)}
    for v in reversed(order):
        if parent[v] != -1:
            subtree_size[parent[v]] += subtree_size[v]

    scores = [depth[v] - (subtree_size[v] - 1) for v in range(1, n + 1)]
    scores.sort(reverse=True)
    return sum(scores[:k])
```

**java**

```java
static long solve(int n, int[][] edges, int k) {
    List<List<Integer>> adj = new ArrayList<>();
    for (int i = 0; i <= n; i++) adj.add(new ArrayList<>());
    for (int[] e : edges) {
        adj.get(e[0]).add(e[1]);
        adj.get(e[1]).add(e[0]);
    }

    int[] parent = new int[n + 1];
    int[] depth = new int[n + 1];
    int[] order = new int[n];
    Arrays.fill(parent, -2);
    parent[1] = -1;
    boolean[] visited = new boolean[n + 1];
    visited[1] = true;
    Deque<Integer> stack = new ArrayDeque<>();
    stack.push(1);
    int idx = 0;
    while (!stack.isEmpty()) {
        int u = stack.pop();
        order[idx++] = u;
        for (int v : adj.get(u)) {
            if (!visited[v]) {
                visited[v] = true;
                parent[v] = u;
                depth[v] = depth[u] + 1;
                stack.push(v);
            }
        }
    }

    int[] subtreeSize = new int[n + 1];
    Arrays.fill(subtreeSize, 1);
    for (int i = idx - 1; i >= 0; i--) {
        int v = order[i];
        if (parent[v] != -1) subtreeSize[parent[v]] += subtreeSize[v];
    }

    long[] scores = new long[n];
    for (int v = 1; v <= n; v++) scores[v - 1] = depth[v] - (subtreeSize[v] - 1);
    Arrays.sort(scores);
    long total = 0;
    for (int i = 0; i < k; i++) total += scores[n - 1 - i];
    return total;
}
```

**cpp**

```cpp
long long solve(int n, vector<pair<int,int>>& edges, int k) {
    vector<vector<int>> adj(n + 1);
    for (auto& [a, b] : edges) {
        adj[a].push_back(b);
        adj[b].push_back(a);
    }

    vector<int> parent(n + 1, -2), depth(n + 1, 0);
    vector<int> order;
    vector<bool> visited(n + 1, false);
    parent[1] = -1;
    visited[1] = true;
    vector<int> stack = {1};
    while (!stack.empty()) {
        int u = stack.back(); stack.pop_back();
        order.push_back(u);
        for (int v : adj[u]) {
            if (!visited[v]) {
                visited[v] = true;
                parent[v] = u;
                depth[v] = depth[u] + 1;
                stack.push_back(v);
            }
        }
    }

    vector<int> subtreeSize(n + 1, 1);
    for (int i = (int)order.size() - 1; i >= 0; i--) {
        int v = order[i];
        if (parent[v] != -1) subtreeSize[parent[v]] += subtreeSize[v];
    }

    vector<long long> scores(n);
    for (int v = 1; v <= n; v++) scores[v - 1] = depth[v] - (subtreeSize[v] - 1);
    sort(scores.rbegin(), scores.rend());

    long long total = 0;
    for (int i = 0; i < k; i++) total += scores[i];
    return total;
}
```

---

## Further Optimization (If Possible)

Since computing every city's depth and subtree size already takes only linear time, and sorting the scores takes time proportional to the number of cities times its logarithm, this approach already runs close to optimal, dominated only by the unavoidable cost of the sort.

> **Why There Is Only One Real Rule Here**
> 
> Every city must be examined at least once to compute its own score, so no approach can do better than 1 full traversal of the tree.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (every combination of k cities) | Exponential in the number of cities | O(number of cities) | Correct only on tiny trees, utterly infeasible otherwise. |
| Score, sort, and sum the top k | O(number of cities times its logarithm) | O(number of cities), for storing scores | The expected and correct approach, exploiting the independent per city scoring formula. |

---

## Key Takeaways

The core idea is that a city's true value as an industrial choice combines 2 competing effects, its own depth and its number of descendants, into a single independent score, letting a greedy top k selection replace an otherwise exponential search over combinations.

### Common Mistakes

- Ranking cities by depth alone, ignoring that a large subtree beneath a city significantly reduces its true value.
- Ranking cities by subtree size alone, ignoring that depth is what actually generates happiness in the first place.
- Forgetting that the capital itself can be either industrial or tourism, and mishandling its depth of 0 as a special case.
- Miscounting a city's descendants by forgetting to subtract 1 from its own subtree size, which includes the city itself.

### Edge Cases

| Case | Detail |
|---|---|
| k equal to the total number of cities minus 1 | Correctly handled, since nearly every city becomes industrial, leaving only 1 tourism city. |
| A tree that is just a single long chain | Correctly favors the deepest cities first, since they have the fewest descendants and the greatest depth. |
| A star shaped tree with 1 capital and many direct cities | Correctly treats every non capital city identically, since they all share the same depth and descendant count. |
| k equal to 1 | Correctly reduces to simply picking the single city with the highest individual score. |

### Interview Tips

This problem rewards recognizing that a seemingly interactive optimization, where choices could interfere with each other, actually decomposes into an independent per element score once the right formula is found. Clearly explaining why depth minus descendant count exactly captures a city's net contribution demonstrates a strong grasp of translating a combinatorial tree optimization into a simple greedy selection.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if happiness instead counted industrial cities passed through rather than tourism ones, think about how the entire scoring formula would need to be rederived from a different perspective.  
>   
> If they say what if k could range over every possible value and you needed an answer for each, think about how sorting the scores once and taking prefix sums would answer every value of k efficiently.  
>   
> If they say can you also report which cities to choose, not just the total happiness, think about how the same sorted list of scores already identifies them directly.

### Interview Follow up Questions

- How would you efficiently answer this question for every possible value of k from 1 to n minus 1?
- How would you also report the actual set of cities chosen to achieve the maximum happiness?
- What would change if happiness instead counted industrial cities passed through, rather than tourism ones?
- How would you adapt this approach if the tree could have cities added dynamically over time?

### Pattern Connections

- Greedy ranking by a per element score, a foundational technique whenever a fixed number of choices needs to be made to maximize a sum, and each choice's value can be computed independently.
- Depth and subtree size computation, a common building block across many tree based dynamic programming and greedy problems.
- Trading off 2 competing quantities into a single combined score, a recurring idea whenever an optimization balances a benefit against a cost tied to the same choice.

> **Complexity Summary**
> 
> The score, sort, and sum the top k approach runs in O(number of cities times its logarithm) time, using O(number of cities) space for storing scores.

---

## Final Summary

- Pattern: greedy ranking by a per city score combining depth and descendant count.
- Core Idea: a city's true value as an industrial choice is its depth minus its number of descendants.
- Time: O(number of cities times its logarithm), from 1 traversal and 1 sort.
- Space: O(number of cities), for storing scores.
- Most Important Observation: choosing a city as industrial costs 1 potential happiness point for every 1 of its own descendants.
- Interview Difficulty: intermediate, a clean introduction to decomposing a tree optimization into independent per node scores.
- One line memory trick: score each city as depth minus descendants, then sum the top k scores.

---

# Practice in the code editor

## Problem

There are n cities and n - 1 two-way roads connecting pairs of cities in the kingdom. From any city you can reach any other city by walking through some roads. The cities are numbered from 1 to n, and city 1 is the capital of the kingdom. So the kingdom has a tree structure.

The queen plans to choose exactly k cities to develop industry, while the other cities will develop tourism. The capital can also be either an industrial or a tourism city.

A meeting is held in the capital once a year. To attend it, each industrial city sends an envoy. Every envoy follows the shortest path from the departure city to the capital, which is unique. For each envoy, his happiness is equal to the number of tourism cities on his path, counting the capital if it is a tourism city.

Choose the k industrial cities so that the sum of happiness of all envoys is as large as possible, and print this maximum sum.

Input format: the first line contains two integers n and k. Each of the next n - 1 lines contains two integers u and v, meaning there is a road between cities u and v.

Output format: print a single integer, the maximum possible sum of happiness of all envoys.

## Examples

**Example 1**

```
Input:  n = 7, k = 4, roads = [[1,2],[1,3],[1,4],[3,5],[3,6],[4,7]]
Output: 7
```

Make cities 2, 5, 6 and 7 industrial. The envoy from 2 passes the tourism city 1 (happiness 1). The envoys from 5 and 6 pass 3 and 1 (happiness 2 each), and the envoy from 7 passes 4 and 1 (happiness 2). The total is 1 + 2 + 2 + 2 = 7.
**Example 2**

```
Input:  n = 4, k = 2, roads = [[1,2],[1,3],[1,4]]
Output: 2
```

Make two of the leaves industrial, for example 2 and 3. Each envoy passes only the tourism capital, so the total is 1 + 1 = 2.

## Constraints

- `2 <= n <= 2 * 10^5`
- `1 <= k < n`
- `1 <= u, v <= n`
- `The roads form a tree`

## Hints

<details><summary>Hint 1</summary>

A city's value as an industrial choice is its depth minus its number of descendants.

</details>

<details><summary>Hint 2</summary>

Compute every city's depth and subtree size with a single traversal.

</details>

<details><summary>Hint 3</summary>

Sort cities by this score and sum the top k.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n, k;
    cin >> n >> k;
    vector<pair<int,int>> edges(n - 1);
    for (auto &[a, b] : edges) cin >> a >> b;

    // Write your solution here.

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
        int[][] edges = new int[n - 1][2];
        for (int i = 0; i < n - 1; i++) {
            edges[i][0] = sc.nextInt();
            edges[i][1] = sc.nextInt();
        }

        // Write your solution here.
    }
}

```

**python**

```python
def main():
    n, k = map(int, input().split())
    edges = [tuple(map(int, input().split())) for _ in range(n - 1)]

    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const [n, k] = lines[0].split(' ').map(Number);
const edges = [];
for (let i = 1; i <= n - 1; i++) edges.push(lines[i].split(' ').map(Number));

// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
7 4
1 2
1 3
1 4
3 5
3 6
4 7
```

Expected output:

```
7
```

