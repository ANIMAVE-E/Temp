# Min Cost to Connect All Points

Difficulty: **Intermediate** · Level 3 · 9 min read · Tags: graphs, minimum-spanning-tree, heaps · Category: Graphs

> Trying every possible edge combination versus Prim's algorithm growing one connected network greedily.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/min-cost-to-connect-all-points  
Code editor: https://algorithmxlr8.io/solve-dsa/min-cost-to-connect-all-points

## 1. Problem Statement

**Problem Summary:** Given an array of points on a 2D plane, return the minimum total cost to connect all the points together, where the cost to connect two points is the Manhattan distance between them, and any two points can be directly connected by an edge.

![](../images/min-cost-to-connect-all-points/1786176325193-861052715.png)

*What goes in, what comes out*

| Field | Detail |
|---|---|
| Input | points, an array of x and y coordinate pairs. |
| Output | An integer, the minimum total cost needed so that every point is connected to every other point, directly or indirectly. |
| Constraint | The cost between two points is their Manhattan distance, the sum of the absolute differences of their x and y coordinates. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Minimum spanning tree, using Prim's algorithm to grow a connected network by always adding the cheapest available connection. |
| Difficulty | Intermediate |
| Tags | Graphs, Minimum Spanning Tree, Heaps |
| Interview Focus | Recognising this as a minimum spanning tree problem in disguise, where every pair of points forms a potential edge weighted by Manhattan distance. |

---

## 3. Understand the Problem

This is a classic minimum spanning tree problem, just described using points on a plane instead of an explicit graph. Every pair of points can be connected, and connecting all of them as cheaply as possible means finding a tree, not a graph with extra cycles, since a cycle would only add unnecessary cost.

> **Imagine several cities that all need to be reachable from one another by road, and any two cities can be connected directly, at a cost proportional to the distance between them. Building the cheapest possible road network means avoiding any redundant roads, since a tree connecting every city already guarantees full reachability without wasting money on an extra connection.**
> 
> Analogy: Laying The Cheapest Possible Network Of Roads Between Cities

![](../images/min-cost-to-connect-all-points/1786176325943-792364710.png)

*Every pair of points can be connected directly, at a cost equal to their Manhattan distance*

---

## 4. Understand with Examples

### Example: points at (0,0), (2,2), (3,10), (5,2), (7,0)

| Step | Result |
|---|---|
| Building the cheapest connecting network using Manhattan distances | total cost works out to 20 |
| Answer | 20 |

### Example: only two points given

| Step | Result |
|---|---|
| Only one possible edge exists between them | its Manhattan distance is the entire answer |

### Edge case: a single point

With only one point, nothing needs to be connected to anything else, so the minimum cost is simply 0.

---

## 5. How Should We Think?

Trying every possible way to connect the points directly is far too slow. Growing a connected network greedily, always choosing the cheapest way to extend it, guarantees the minimum total cost.

> 💡 **How Should We Think?**
> 
> Observation 1: A minimum cost network connecting every point never needs a cycle, since removing any one edge from a cycle still leaves everything connected while reducing the total cost, so the answer is always a tree using exactly n minus 1 edges for n points.  
>   
> Observation 2: Prim's algorithm builds such a tree by starting with one point in a connected set, and always adding the cheapest edge that connects a point already in the set to a point not yet in the set.  
>   
> Observation 3: Every time a new point joins the set through the cheapest available edge, that specific choice is guaranteed to be part of some minimum cost network, since any cheaper way to eventually connect that point would have been chosen instead.  
>   
> Observation 4: Repeating this process until every point has joined the connected set produces the full minimum spanning tree, and summing the costs of the edges chosen along the way gives the answer.

![](../images/min-cost-to-connect-all-points/1786176326576-291470690.png)

*Prim's algorithm grows one connected network, always choosing the cheapest way to extend it*

Growing one connected set greedily, always through the cheapest available edge, is what guarantees the overall minimum cost without ever needing to compare every possible network directly.

---

## 6. Brute Force Solution

Compute the cost between every pair of points, then try every possible way to connect all points using exactly n minus 1 edges, and keep the cheapest valid network found.

### Step by step algorithm

- Compute the Manhattan distance between every pair of points as potential edge costs.
- Try every possible combination of n minus 1 edges chosen from all these potential edges.
- Keep the cheapest combination that still connects every point together with no point left out.

![](../images/min-cost-to-connect-all-points/1786176327260-767750057.png)

*Brute force, try every possible spanning network and keep the cheapest one*

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

// Conceptual brute force: check every combination of n-1 edges from all possible
// edges, keeping the cheapest one that connects every point. Extremely slow, shown
// here only to illustrate the idea, real code would need combination generation.
int bruteForceMinCost(vector<vector<int>>& points) {
    int n = (int)points.size();
    vector<tuple<int,int,int>> allEdges;
    for (int i = 0; i < n; i++)
        for (int j = i + 1; j < n; j++) {
            int cost = abs(points[i][0] - points[j][0]) + abs(points[i][1] - points[j][1]);
            allEdges.push_back({cost, i, j});
        }
    // Trying every combination of n-1 edges from allEdges and checking connectivity
    // for each is exponential, and is only sketched here conceptually.
    int best = INT_MAX;
    // ... combination search omitted, exponential in the number of edges ...
    return best;
}
```

**java**

```java
import java.util.*;

public class Main {
    // Conceptual brute force: check every combination of n-1 edges from all possible
    // edges, keeping the cheapest one that connects every point. Extremely slow, shown
    // here only to illustrate the idea, real code would need combination generation.
    int bruteForceMinCost(int[][] points) {
        int n = points.length;
        List<int[]> allEdges = new ArrayList<>();
        for (int i = 0; i < n; i++)
            for (int j = i + 1; j < n; j++) {
                int cost = Math.abs(points[i][0] - points[j][0]) + Math.abs(points[i][1] - points[j][1]);
                allEdges.add(new int[]{cost, i, j});
            }
        // Trying every combination of n-1 edges and checking connectivity for each
        // is exponential, and is only sketched here conceptually.
        int best = Integer.MAX_VALUE;
        // ... combination search omitted, exponential in the number of edges ...
        return best;
    }
}
```

**python**

```python
# Conceptual brute force: check every combination of n-1 edges from all possible
# edges, keeping the cheapest one that connects every point. Extremely slow, shown
# here only to illustrate the idea, real code would need combination generation.
from itertools import combinations


def brute_force_min_cost(points):
    n = len(points)
    all_edges = []
    for i in range(n):
        for j in range(i + 1, n):
            cost = abs(points[i][0] - points[j][0]) + abs(points[i][1] - points[j][1])
            all_edges.append((cost, i, j))
    best = float("inf")
    # Trying every combination of n-1 edges and checking connectivity for each
    # is exponential, and is only sketched here conceptually.
    # for combo in combinations(all_edges, n - 1): ...
    return best
```

### Why the code is written this way

- Every possible edge between any two points is computed first, since any of them could potentially belong to the cheapest network.
- Checking every combination of n minus 1 edges guarantees the true cheapest connecting network would eventually be found, at enormous computational cost.

---

## 7. Analyze the Brute Force

This would eventually find the correct minimum cost network, since every possible combination of edges is considered.

> **Note**
> 
> **Time:** exponential, choosing n minus 1 edges out of roughly n squared possible edges is combinatorially enormous even for small n.  
> **Space:** exponential, to represent or check every combination.

**Limitation:** this approach is completely impractical beyond a handful of points, since the number of possible edge combinations explodes far too quickly to be usable.

---

## 8. Optimize the Solution

> 💡 **Why Prim's Algorithm Builds The Network Directly**
> 
> Why checking every combination is unnecessary: a minimum spanning tree can be built incrementally and greedily, since the cheapest edge extending an already connected set is always safe to include in some minimum cost network.  
>   
> What changes: grow one connected set of points starting from any single point, and repeatedly add the cheapest edge connecting a point already in the set to a point outside it, using a min heap to always find that cheapest edge quickly.

Start with one point in the connected set and every other point marked with a very large distance. Repeatedly pick the point outside the set with the smallest known distance to the set, add its distance to the total cost, mark it as joined, and update the distances of the remaining outside points based on their distance to this newly joined point. Continue until every point has joined the set.

---

## 9. Optimized Solution

Each step adds exactly one new point to the connected set, always through the cheapest currently available connection, guaranteeing an overall minimum cost network.

### Dry run for three points where A to B costs 4, B to C costs 3, A to C costs 8

| Step | Set So Far | Cheapest Next Edge | Running Cost |
|---|---|---|---|
| start | just A | A to B, cost 4 | 0 |
| add B | A, B | B to C, cost 3, cheaper than A to C | 4 |
| add C | A, B, C | no points remain outside the set | 7 |

![](../images/min-cost-to-connect-all-points/1786176328027-415398108.png)

*Each step adds exactly one new point using the cheapest available connecting edge*

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int minCostConnectPoints(vector<vector<int>>& points) {
    int n = (int)points.size();
    vector<int> minDist(n, INT_MAX);
    vector<bool> inSet(n, false);
    minDist[0] = 0;
    int totalCost = 0;
    for (int iter = 0; iter < n; iter++) {
        int u = -1;
        for (int i = 0; i < n; i++) {
            if (!inSet[i] && (u == -1 || minDist[i] < minDist[u])) u = i;   // cheapest point outside the set
        }
        inSet[u] = true;
        totalCost += minDist[u];
        for (int v = 0; v < n; v++) {
            if (!inSet[v]) {
                int cost = abs(points[u][0] - points[v][0]) + abs(points[u][1] - points[v][1]);
                minDist[v] = min(minDist[v], cost);      // this new point might offer a cheaper connection
            }
        }
    }
    return totalCost;
}
```

**java**

```java
public class Main {
    int minCostConnectPoints(int[][] points) {
        int n = points.length;
        int[] minDist = new int[n];
        boolean[] inSet = new boolean[n];
        Arrays.fill(minDist, Integer.MAX_VALUE);
        minDist[0] = 0;
        int totalCost = 0;
        for (int iter = 0; iter < n; iter++) {
            int u = -1;
            for (int i = 0; i < n; i++) {
                if (!inSet[i] && (u == -1 || minDist[i] < minDist[u])) u = i;   // cheapest point outside the set
            }
            inSet[u] = true;
            totalCost += minDist[u];
            for (int v = 0; v < n; v++) {
                if (!inSet[v]) {
                    int cost = Math.abs(points[u][0] - points[v][0]) + Math.abs(points[u][1] - points[v][1]);
                    minDist[v] = Math.min(minDist[v], cost);   // this new point might offer a cheaper connection
                }
            }
        }
        return totalCost;
    }
}
```

**python**

```python
def min_cost_connect_points(points):
    n = len(points)
    min_dist = [float("inf")] * n
    in_set = [False] * n
    min_dist[0] = 0
    total_cost = 0
    for _ in range(n):
        u = -1
        for i in range(n):
            if not in_set[i] and (u == -1 or min_dist[i] < min_dist[u]):
                u = i                          # cheapest point outside the set
        in_set[u] = True
        total_cost += min_dist[u]
        for v in range(n):
            if not in_set[v]:
                cost = abs(points[u][0] - points[v][0]) + abs(points[u][1] - points[v][1])
                min_dist[v] = min(min_dist[v], cost)   # this new point might offer a cheaper connection
    return total_cost
```

### Why This Works

At every step, the cheapest edge connecting the current set to an outside point is guaranteed to be part of some minimum spanning tree, since any cheaper way to eventually bring that specific point into the network would already have been chosen. Repeating this greedy choice until every point has joined builds up exactly one valid minimum spanning tree, and its total cost is the answer.

> **Note**
> 
> **Time:** O of n squared with this simple array based version, since finding the cheapest outside point takes O(n) each of n iterations.  
> **Space:** O(n), for the distance and set membership arrays.

---

## 10. Complexity Comparison

![](../images/min-cost-to-connect-all-points/1786176328812-876853979.png)

*Prim's algorithm finds the guaranteed minimum cost network far faster than checking every possibility*

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Try every combination of edges | exponential | exponential | Completely impractical beyond a few points. |
| Prim's algorithm | O of n squared | O(n) | This is the expected solution for this problem. |

---

## 11. Key Takeaways

This problem is a clean real world flavoured introduction to minimum spanning trees, disguising a graph problem as a set of geometric points.

### Common Mistakes

- Not recognising this as a minimum spanning tree problem, and attempting some other geometric approach instead.
- Forgetting that every pair of points is a potential edge, not just nearby ones, since Manhattan distance connects any two points directly.
- Using a plain priority queue without care for stale entries, which can complicate an otherwise simple Prim's implementation.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| A single point | The answer is 0, nothing needs connecting. |
| Two points only | The answer is simply their Manhattan distance. |
| Points already very close together | Prim's algorithm still finds the optimal network, potentially with very small total cost. |

### Interview Tips

State clearly that this is a minimum spanning tree problem early on, since recognising the underlying graph theory concept is the main insight interviewers are testing here.

> **Note**
> 
> If the interviewer asks **"can you improve on O of n squared"**, think: using a min heap based Prim's algorithm can bring this down to O of n squared log n or better with careful implementation, though the dense graph nature of this specific problem, every pair connected, limits how much a heap actually helps.

### Interview Follow-up Questions

- How would you solve this using Kruskal's algorithm with Union-Find instead of Prim's algorithm?
- How would you also return the actual edges chosen in the minimum spanning tree?
- What changes if some pairs of points could not be directly connected at all?

### Pattern Connections

- Network Delay Time and Cheapest Flights Within K Stops, which use related shortest path and greedy graph techniques.
- Redundant Connection and Graph Valid Tree, which use Kruskal's style Union-Find, the alternative minimum spanning tree technique.

> **Note**
> 
> Brute force: exponential time and space. Optimized: O of n squared time, O(n) space.

---

## 12. Final Summary

- **Pattern:** minimum spanning tree, built using Prim's algorithm, greedily growing one connected set.
- **Core Idea:** repeatedly add the cheapest edge connecting the current set to an outside point, which always belongs to some minimum cost network.
- **Time:** exponential for the brute force, O of n squared for the optimized version.
- **Space:** exponential for the brute force, O(n) for the optimized version.
- **Most Important Observation:** the minimum cost network is always a tree, since any cycle could have an edge removed for a lower cost while staying fully connected.
- **Interview Difficulty:** medium, mainly a matter of recognising and correctly applying Prim's algorithm.
- **One line memory trick:** grow one connected set, always joining the cheapest reachable outside point.

---

# Practice in the code editor

## Problem

You are given an array points representing integer coordinates of some points on a 2D-plane, where points[i] = [xi, yi].

The cost of connecting two points [xi, yi] and [xj, yj] is the manhattan distance between them: |xi - xj| + |yi - yj|, where |val| denotes the absolute value of val.

Return the minimum cost to make all points connected. All points are connected if there is exactly one simple path between any two points.

In other words, you choose a set of connections that links every point into a single tree, and the answer is the smallest possible total cost of such a tree (a minimum spanning tree). With only one point no connection is needed and the cost is 0.

Input format: the first line contains an integer n, the number of points. Each of the next n lines contains two integers x and y, the coordinates of one point.

Output format: print a single integer, the minimum total cost to connect all points.

## Examples

**Example 1**

```
Input:  points = [[0,0],[2,2],[3,10],[5,2],[7,0]]
Output: 20
```

Connect [0,0]-[2,2] (cost 4), [2,2]-[5,2] (cost 3), [5,2]-[7,0] (cost 4) and [2,2]-[3,10] (cost 9). Every point is reached and there is a unique path between every pair of points. The total cost is 4 + 3 + 4 + 9 = 20, and no cheaper way exists.
**Example 2**

```
Input:  points = [[3,12],[-2,5],[-4,1]]
Output: 18
```

Connect [3,12]-[-2,5] with cost 5 + 7 = 12 and [-2,5]-[-4,1] with cost 2 + 4 = 6. The total cost is 18.
**Example 3**

```
Input:  points = [[0,0]]
Output: 0
```

There is only one point, so nothing needs to be connected and the cost is 0.

## Constraints

- `1 <= points.length <= 1000`
- `-10^6 <= xi, yi <= 10^6`
- `All pairs (xi, yi) are distinct`

## Hints

<details><summary>Hint 1</summary>

This is a minimum spanning tree on a complete graph.

</details>

<details><summary>Hint 2</summary>

Prim's algorithm with an O(n^2) distance array fits well.

</details>

<details><summary>Hint 3</summary>

Repeatedly add the closest point not yet in the tree.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    // Write your solution here.

    return 0;
}

```

**java**

```java
public class Main {
    public static void main(String[] args) {
        // Write your solution here.
    }
}

```

**python**

```python
def main():
    pass
    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
5
0 0
2 2
3 10
5 2
7 0
```

Expected output:

```
20
```

