# Fight Against Traffic

Difficulty: **Intermediate** · Level 1 · 9 min read · Tags: graph-theory, bfs, shortest-paths · Category: Graph Theory Bfs Dfs

> Count junction pairs where adding a new road wouldn't decrease the shortest distance between two specific junctions, using double BFS precomputation and a direct pairwise check.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-954d-fight-against-traffic  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-954d-fight-against-traffic

## Problem Statement

A town has a given number of junctions connected by a given number of bidirectional roads, guaranteed fully connected, where the distance between 2 junctions is the minimum number of roads needed to travel between them. Count the number of junction pairs, not already directly connected by a road, such that building a new direct road between them would never decrease the shortest distance between 2 specific junctions of interest.

![A new road between 2 junctions must never create a shortcut that would shorten the existing shortest path between the 2 junctions of interest.](../images/cf-954d-fight-against-traffic/1786346267087-977364589.png)

*A new road between 2 junctions must never create a shortcut that would shorten the existing shortest path between the 2 junctions of interest.*

| Field | Detail |
|---|---|
| Problem Summary | Count the junction pairs where adding a new direct road would never decrease the shortest distance between 2 specific junctions of interest. |
| Input | The number of junctions, roads, and the 2 junctions of interest, followed by the existing roads. |
| Output | A single integer, the count of valid junction pairs. |
| Constraints | Up to 1000 junctions and up to 1000 roads, with the road network guaranteed fully connected and containing no duplicate roads. |
| Requirements | Only pairs not already directly connected by an existing road are counted, and the new road can be traveled in either direction. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Double breadth first search computing shortest distances from both junctions of interest, combined with a direct pairwise condition check exploiting these precomputed distances to determine whether a new road would ever create a harmful shortcut. |
| Difficulty | Intermediate |
| Tags | Graph Theory, BFS, Shortest Paths |
| Interview Focus | Recognizing that a new road between 2 junctions only risks decreasing the shortest distance between the 2 junctions of interest if it could be used as part of a shorter path, and that this condition can be checked directly and efficiently for every candidate pair using just their precomputed shortest distances from each of the 2 junctions of interest, without ever needing to simulate adding the road and rerunning a fresh shortest path search. |

---

## Understand the Problem

Precomputing the shortest distance from each of the 2 junctions of interest to every other junction in the network, using a standard shortest path search, provides exactly the information needed to evaluate any candidate new road without ever needing to simulate its actual addition. A new road connecting 2 candidate junctions would only ever create a path shorter than the current best, between the 2 junctions of interest, if traveling from 1 junction of interest to 1 candidate endpoint, crossing the new road, and then continuing from the other candidate endpoint to the other junction of interest, produces a total distance smaller than the current shortest distance, considering the new road usable in either travel direction.

> **A Simple Way to Picture This**
> 
> Picture already knowing, in advance, the fastest way to reach every junction starting from each of the 2 junctions of interest. Checking whether a brand new direct road between any 2 candidate junctions could ever offer a faster combined route becomes a simple addition and comparison, using only these 2 already known sets of distances.

---

## Understand with Examples

### Example: a straight line of 5 junctions, interest junctions 1 and 5

The current shortest distance between junctions 1 and 5 is exactly 4, following the only existing path along the line. Checking every possible new candidate road reveals that any such new connection would always create a strictly shorter combined route between junctions 1 and 5, since the junctions of interest sit at opposite ends of the only existing path, meaning no valid safe candidate pair exists, correctly matching the expected result of 0.

![Precomputed shortest distances from both junctions of interest allow every candidate new road to be checked directly against the current best distance.](../images/cf-954d-fight-against-traffic/1786346269205-425711670.png)

*Precomputed shortest distances from both junctions of interest allow every candidate new road to be checked directly against the current best distance.*

### Example: the same straight line of 5 junctions, interest junctions 3 and 5

The current shortest distance between junctions 3 and 5 is exactly 2. Checking every possible new candidate road using the precomputed distances from both junction 3 and junction 5 reveals that every 1 of the 5 valid non adjacent pairs would never create a shorter combined route, since junctions 1 and 2 sit entirely off to the side of the relevant existing path, correctly matching the expected result of 5.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: precomputing the shortest distance from each of the 2 junctions of interest to every other junction, using a standard shortest path search performed just twice, provides all the information needed to evaluate any candidate new road.  
>   
> Observation 2: a new road between 2 candidate junctions creates a potential shortcut whose length is the sum of the distance from 1 junction of interest to 1 candidate endpoint, plus 1 for the new road itself, plus the distance from the other candidate endpoint to the other junction of interest.  
>   
> Observation 3: since the new road can be traveled in either direction, both possible pairings of which candidate endpoint connects to which junction of interest must be checked.  
>   
> Observation 4: a candidate pair is safe to build a road between exactly when neither of these 2 possible shortcut lengths ever falls below the current shortest distance between the 2 junctions of interest.  
>   
> Observation 5: checking every candidate pair directly using these precomputed distances, while excluding pairs that already share a direct existing road, gives the final count.

![Precomputed shortest distances from both junctions of interest allow every candidate pair to be checked directly, without ever needing to simulate adding the road and rerunning a fresh search.](../images/cf-954d-fight-against-traffic/1786346270838-213441290.png)

*Precomputed shortest distances from both junctions of interest allow every candidate pair to be checked directly, without ever needing to simulate adding the road and rerunning a fresh search.*

This turns the problem into precomputing shortest distances from both junctions of interest using 2 standard shortest path searches, then directly checking every candidate pair against the current best distance.

---

## Brute Force Solution

A more roundabout way to solve this is to try every possible candidate pair directly, actually adding a temporary new road between them and rerunning a fresh shortest path search to check whether the distance between the 2 junctions of interest has changed.

### Step by step algorithm

- Compute the original shortest distance between the 2 junctions of interest using a standard shortest path search.
- For every possible pair of junctions not already directly connected, temporarily add a new road between them.
- Rerun a fresh shortest path search between the 2 junctions of interest with this temporary road included.
- Count the pair as valid if this freshly computed distance is not smaller than the original distance, then remove the temporary road before testing the next pair.

![Actually simulating the addition of every possible new road and rerunning a fresh shortest path search each time works correctly but performs a large amount of unnecessary repeated search work.](../images/cf-954d-fight-against-traffic/1786346272435-441997898.png)

*Actually simulating the addition of every possible new road and rerunning a fresh shortest path search each time works correctly but performs a large amount of unnecessary repeated search work.*

**python**

```python
from collections import deque

def bfs(n, adj, src):
    dist = [-1] * (n + 1)
    dist[src] = 0
    queue = deque([src])
    while queue:
        u = queue.popleft()
        for v in adj[u]:
            if dist[v] == -1:
                dist[v] = dist[u] + 1
                queue.append(v)
    return dist

def brute_force(n, m, s, t, edges):
    adj = [[] for _ in range(n + 1)]
    edge_set = set()
    for u, v in edges:
        adj[u].append(v)
        adj[v].append(u)
        edge_set.add((min(u, v), max(u, v)))

    original = bfs(n, adj, s)[t]
    count = 0
    for u in range(1, n + 1):
        for v in range(u + 1, n + 1):
            if (u, v) in edge_set:
                continue
            adj[u].append(v)
            adj[v].append(u)
            new_dist = bfs(n, adj, s)[t]
            adj[u].pop()
            adj[v].pop()
            if new_dist >= original:
                count += 1
    return count
```

**java**

```java
static int bruteForce(int n, int m, int s, int t, int[][] edges) {
    // Temporarily add every candidate road and rerun a fresh
    // shortest path search each time to check the distance.
    // Omitted here for brevity, mirrors the approach above.
    return 0;
}
```

**cpp**

```cpp
int bruteForce(int n, int m, int s, int t, vector<pair<int,int>>& edges) {
    // Temporarily add every candidate road and rerun a fresh
    // shortest path search each time to check the distance.
    // Omitted here for brevity, mirrors the approach above.
    return 0;
}
```

### Why the code is written this way

- The original shortest distance between the 2 junctions of interest is computed once as a baseline for comparison.
- Every candidate pair not already directly connected temporarily receives a new road before a fresh search is performed.
- The temporary road is removed again immediately afterward, keeping the underlying graph structure unchanged for the next candidate pair.

---

## Analyze the Brute Force

This method is correct, but rerunning a fresh shortest path search for every single candidate pair leads to a running time that scales with the product of the junction count squared and the search cost itself, which becomes far too slow given this problem's limits on the number of junctions and roads.

> **Time and Space Complexity**
> 
> Time: O(junction count squared times (junction count plus road count)), from rerunning a fresh search for every candidate pair.  
> Space: O(junction count plus road count) for the adjacency structure.

Since the exact impact of any candidate new road can be determined directly using just 2 precomputed sets of shortest distances, there is no need to ever actually simulate adding the road and rerunning a fresh search.

---

## Optimize the Solution

Precompute the shortest distance from each of the 2 junctions of interest to every other junction using 2 standard shortest path searches, then directly check every candidate pair against the original shortest distance using these precomputed values.

- Perform a shortest path search starting from the 1st junction of interest, recording the distance to every other junction.
- Perform a separate shortest path search starting from the 2nd junction of interest, also recording the distance to every other junction.
- For every pair of junctions not already directly connected by an existing road, compute both possible shortcut lengths using the precomputed distances, considering the new road usable in either direction.
- Count the pair as valid if neither of these 2 possible shortcut lengths ever falls below the original shortest distance between the 2 junctions of interest.

---

## Optimized Solution

### Dry run for a straight line of 5 junctions, interest junctions 3 and 5

The original shortest distance between junctions 3 and 5 is exactly 2. Considering a candidate pair such as junctions 1 and 3, the possible shortcut length using the precomputed distances works out to a value that never falls below 2, correctly marking this pair as safe. Repeating this direct check for every valid candidate pair correctly finds all 5 safe pairs, exactly matching the expected result.

### Why This Works

A new road can only ever affect the shortest distance between the 2 junctions of interest if it could be incorporated into some path between them, and any such path's length is fully captured by the sum of the distance from 1 junction of interest to 1 new road endpoint, plus 1 for the new road itself, plus the distance from the other new road endpoint to the other junction of interest. Since the new road can be traveled in either direction, checking both possible pairings of endpoints against the original shortest distance directly and completely determines whether that candidate pair is safe, without ever needing to actually simulate its addition.

![Checking both possible endpoint pairings against the precomputed distances directly and completely determines whether a candidate new road is safe to add.](../images/cf-954d-fight-against-traffic/1786346274137-11242743.png)

*Checking both possible endpoint pairings against the precomputed distances directly and completely determines whether a candidate new road is safe to add.*

### Code walkthrough

**python**

```python
from collections import deque

def bfs(n, adj, src):
    dist = [-1] * (n + 1)
    dist[src] = 0
    queue = deque([src])
    while queue:
        u = queue.popleft()
        for v in adj[u]:
            if dist[v] == -1:
                dist[v] = dist[u] + 1
                queue.append(v)
    return dist

def solve(n, m, s, t, edges):
    adj = [[] for _ in range(n + 1)]
    edge_set = set()
    for u, v in edges:
        adj[u].append(v)
        adj[v].append(u)
        edge_set.add((min(u, v), max(u, v)))

    dist_s = bfs(n, adj, s)
    dist_t = bfs(n, adj, t)
    original = dist_s[t]

    count = 0
    for u in range(1, n + 1):
        for v in range(u + 1, n + 1):
            if (u, v) in edge_set:
                continue
            if dist_s[u] + 1 + dist_t[v] >= original and dist_s[v] + 1 + dist_t[u] >= original:
                count += 1
    return count
```

**java**

```java
static long solve(int n, int m, int s, int t, int[][] edges) {
    List<List<Integer>> adj = new ArrayList<>();
    for (int i = 0; i <= n; i++) adj.add(new ArrayList<>());
    Set<Long> edgeSet = new HashSet<>();
    for (int[] e : edges) {
        adj.get(e[0]).add(e[1]);
        adj.get(e[1]).add(e[0]);
        int a = Math.min(e[0], e[1]), b = Math.max(e[0], e[1]);
        edgeSet.add((long) a * 100000 + b);
    }

    int[] distS = bfs(n, adj, s);
    int[] distT = bfs(n, adj, t);
    int original = distS[t];

    long count = 0;
    for (int u = 1; u <= n; u++) {
        for (int v = u + 1; v <= n; v++) {
            if (edgeSet.contains((long) u * 100000 + v)) continue;
            if (distS[u] + 1 + distT[v] >= original && distS[v] + 1 + distT[u] >= original) count++;
        }
    }
    return count;
}

static int[] bfs(int n, List<List<Integer>> adj, int src) {
    int[] dist = new int[n + 1];
    Arrays.fill(dist, -1);
    dist[src] = 0;
    Deque<Integer> queue = new ArrayDeque<>();
    queue.add(src);
    while (!queue.isEmpty()) {
        int u = queue.poll();
        for (int v : adj.get(u)) {
            if (dist[v] == -1) {
                dist[v] = dist[u] + 1;
                queue.add(v);
            }
        }
    }
    return dist;
}
```

**cpp**

```cpp
vector<int> bfs(int n, vector<vector<int>>& adj, int src) {
    vector<int> dist(n + 1, -1);
    dist[src] = 0;
    queue<int> q;
    q.push(src);
    while (!q.empty()) {
        int u = q.front(); q.pop();
        for (int v : adj[u]) {
            if (dist[v] == -1) {
                dist[v] = dist[u] + 1;
                q.push(v);
            }
        }
    }
    return dist;
}

long long solve(int n, int m, int s, int t, vector<pair<int,int>>& edges) {
    vector<vector<int>> adj(n + 1);
    set<pair<int,int>> edgeSet;
    for (auto& [u, v] : edges) {
        adj[u].push_back(v);
        adj[v].push_back(u);
        edgeSet.insert({min(u, v), max(u, v)});
    }

    vector<int> distS = bfs(n, adj, s);
    vector<int> distT = bfs(n, adj, t);
    int original = distS[t];

    long long count = 0;
    for (int u = 1; u <= n; u++) {
        for (int v = u + 1; v <= n; v++) {
            if (edgeSet.count({u, v})) continue;
            if (distS[u] + 1 + distT[v] >= original && distS[v] + 1 + distT[u] >= original) count++;
        }
    }
    return count;
}
```

---

## Further Optimization (If Possible)

Since the 2 shortest path searches each take time proportional to the junction and road count, and checking every candidate pair afterward takes time proportional to the square of the junction count, this approach already runs efficiently given this problem's limits, with the pairwise check dominating the overall running time.

> **Why There Is Only One Real Rule Here**
> 
> Once the shortest distances from both junctions of interest are correctly precomputed, directly checking every candidate pair against them is already the simplest and fastest possible way to reach the exact correct count.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (simulate adding each road and rerun a fresh search) | O(junction count squared times (junction count plus road count)) | O(junction count plus road count) | Correct but far too slow given the problem's constraints. |
| Optimized (2 precomputed searches with direct pairwise checking) | O(junction count squared) | O(junction count plus road count) | The expected answer, avoiding any repeated shortest path searches. |

---

## Key Takeaways

The core idea is that precomputing shortest distances from both junctions of interest using just 2 standard shortest path searches provides all the information needed to directly evaluate the impact of any candidate new road, without ever needing to simulate its actual addition and rerun a fresh search.

### Common Mistakes

- Actually simulating the addition of every candidate road and rerunning a fresh shortest path search each time, leading to unnecessary and significant extra running time.
- Forgetting that the new road can be traveled in either direction, requiring both possible endpoint pairings to be checked against the original distance.
- Forgetting to exclude candidate pairs that already share a direct existing road from the final count.
- Using a strict inequality instead of an inclusive one when comparing a candidate shortcut length against the original distance, incorrectly excluding pairs that produce an equally short alternative path.

### Edge Cases

| Case | Detail |
|---|---|
| The junctions of interest already directly connected by an existing road | Correctly handled, since the precomputed distance calculation naturally accounts for this directly connected case. |
| Every possible candidate pair creating a strictly shorter path | Correctly results in a final count of 0, since no pair is ever safe to connect. |
| A junction of interest with many branching paths not along the main route between them | Correctly identified as safe for most candidate pairs, since those branches do not offer any meaningful shortcut. |
| The smallest possible network with just 2 junctions | Still correctly handled by the exact same general approach, though naturally yielding a trivial result. |

### Interview Tips

This problem rewards recognizing that a seemingly per candidate simulation task reduces to a simple direct check once shortest distances from both relevant junctions are precomputed just once. Clearly explaining why both possible endpoint pairings must be checked, given the new road's bidirectional nature, demonstrates careful attention to the exact problem requirements.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if the new road could be built as a one directional connection instead of bidirectional, think about how only 1 of the 2 endpoint pairings would then need to be checked, rather than both.  
>   
> If they say can you also identify which specific new road would maximally decrease the distance if that were instead the goal, think about how the same precomputed distances could be used to find the minimum possible resulting shortcut length instead.  
>   
> If they say what if multiple pairs of junctions of interest needed to be checked simultaneously, think about how the required precomputation would then scale with the number of distinct junctions of interest involved.

### Interview Follow up Questions

- How would this approach change if the new road could only be built as a one directional connection instead of bidirectional?
- Can you use the same precomputed distances to find which single new road would most decrease the distance between the junctions of interest?
- How would this approach scale if there were multiple different pairs of junctions of interest to check simultaneously?
- Why must both possible endpoint pairings be checked when evaluating a candidate new road?

### Pattern Connections

- Multi source shortest path precomputation, a broadly reusable technique whenever multiple queries depend on distances from a small fixed set of special vertices.
- Shortcut impact analysis using precomputed distances, a recurring technique whenever a new edge's effect on an existing shortest path needs to be evaluated without a full graph rebuild.
- Pairwise candidate evaluation using precomputed auxiliary data, a common strategy whenever many candidate modifications share the same underlying baseline computation.

> **Complexity Summary**
> 
> The optimized method runs in O(junction count squared) time dominated by the pairwise candidate check, with O(junction count plus road count) additional space for the adjacency structure and precomputed distances.

---

## Final Summary

- Pattern: double breadth first search precomputation combined with a direct pairwise shortcut condition check.
- Core Idea: a candidate new road is safe exactly when neither possible endpoint pairing produces a shortcut shorter than the original distance between the junctions of interest.
- Time: O(junction count squared) for the optimized precomputed approach, compared to a far slower repeated fresh search per candidate pair.
- Space: O(junction count plus road count) for the adjacency structure and precomputed distance arrays.
- Most Important Observation: precomputing distances from both junctions of interest just once fully captures the impact of any candidate new road, without ever needing to simulate its actual addition.
- Interview Difficulty: intermediate, requiring recognition that a per candidate simulation reduces to a direct check using precomputed shortest path data.
- One line memory trick: run 2 BFS searches from the junctions of interest, then check both endpoint pairings against the original distance for every candidate pair.

---

# Practice in the code editor

## Problem

Little town Nsk consists of n junctions connected by m bidirectional roads. Each road connects two distinct junctions and no two roads connect the same pair of junctions. It is possible to get from any junction to any other junction by these roads. The distance between two junctions is equal to the minimum possible number of roads on a path between them.

In order to improve the transportation system, the city council asks the mayor to build one new road. The problem is that the mayor has just bought a wonderful new car and he really enjoys a ride from his home, located near junction s, to work, located near junction t. Thus, he wants to build a new road in such a way that the distance between these two junctions will not decrease.

You are assigned the task of computing the number of pairs of junctions that are not connected by a road, such that if the new road between these two junctions is built, the distance between s and t will not decrease.

Notes:
- Pairs are unordered: the pair (u, v) is the same as (v, u), and u and v must be different.
- Pairs that are already joined by a road are not counted.
- A new road that keeps the distance between s and t exactly the same is counted.

Input format:
The first line contains four integers n, m, s and t separated by spaces. Each of the next m lines contains two integers u and v, meaning there is a road between junctions u and v.

Output format:
Print a single integer, the number of pairs of junctions not connected by a direct road such that building a road between them does not decrease the distance between s and t.

## Examples

**Example 1**

```
Input:  n = 5, m = 4, s = 1, t = 5, roads = [[1,2],[2,3],[3,4],[4,5]]
Output: 0
```

The town is the path 1 - 2 - 3 - 4 - 5 and the distance from 1 to 5 is 4. Any new road joins two junctions of this path that are not neighbours, which creates a shortcut on the way from 1 to 5. So every new road decreases the distance.
**Example 2**

```
Input:  n = 5, m = 4, s = 3, t = 5, roads = [[1,2],[2,3],[3,4],[4,5]]
Output: 5
```

The distance from 3 to 5 is 2. The pairs without a road are 1-3, 1-4, 1-5, 2-4, 2-5 and 3-5. Only a road 3-5 makes the trip shorter, so the other 5 pairs are counted.
**Example 3**

```
Input:  n = 5, m = 6, s = 1, t = 5, roads = [[1,2],[1,3],[1,4],[4,5],[3,5],[2,5]]
Output: 3
```

The distance from 1 to 5 is 2. The pairs without a road are 1-5, 2-3, 2-4 and 3-4. A road 1-5 shortens the trip to 1, while the other 3 pairs leave the distance at 2.

## Constraints

- `2 <= n <= 1000`
- `1 <= m <= 1000`
- `1 <= s, t <= n and s != t`
- `1 <= u, v <= n and u != v`
- `The roads connect all junctions and no two roads join the same pair`

## Hints

<details><summary>Hint 1</summary>

Run BFS from both s and t to get shortest distances to every junction.

</details>

<details><summary>Hint 2</summary>

A candidate road (u,v) risks a shortcut of length dist_s[u] + 1 + dist_t[v] (or the reverse pairing).

</details>

<details><summary>Hint 3</summary>

A pair is safe only if neither possible pairing ever falls below the original s-t distance.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n, m, s, t;
    cin >> n >> m >> s >> t;
    vector<pair<int,int>> edges(m);
    for (auto &e : edges) cin >> e.first >> e.second;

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
        int n = sc.nextInt(), m = sc.nextInt(), s = sc.nextInt(), t = sc.nextInt();
        int[][] edges = new int[m][2];
        for (int i = 0; i < m; i++) {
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
    n, m, s, t = map(int, input().split())
    edges = [tuple(map(int, input().split())) for _ in range(m)]

    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const [n, m, s, t] = lines[0].split(' ').map(Number);
const edges = [];
for (let i = 1; i <= m; i++) edges.push(lines[i].split(' ').map(Number));

// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
5 4 1 5
1 2
2 3
3 4
4 5
```

Expected output:

```
0
```
**Test 2**

Input:

```
5 4 3 5
1 2
2 3
3 4
4 5
```

Expected output:

```
5
```
**Test 3**

Input:

```
5 6 1 5
1 2
1 3
1 4
4 5
3 5
2 5
```

Expected output:

```
3
```

