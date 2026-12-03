# Antenna Coverage

Difficulty: **Advanced** · Level 3 · 9 min read · Tags: dynamic-programming, graphs, two-pointers · Category: Two Pointers And Prefix Sum

> Find the minimum cost to extend antenna scopes so every position from 1 to m is covered, by modeling coverage boundaries as graph nodes and extensions as weighted edges, then running a shortest path search.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1253e-antenna-coverage-tp  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1253e-antenna-coverage-tp

## Problem Statement

There are n antennas on a street, where antenna i sits at position x_i and initially covers every integer position in the interval from x_i minus s_i to x_i plus s_i. The scope s_i of any antenna can be increased by 1, at a cost of 1 coin per increase, and this expands its covered interval symmetrically on both sides. Find the minimum total number of coins needed so that every integer position from 1 to m is covered by at least 1 antenna.

![Every antenna covers a symmetric interval around its position, and increasing its scope by 1 coin expands that interval by 1 position on both sides simultaneously.](../images/cf-1253e-antenna-coverage-tp/1786446662566-571646527.png)

*Every antenna covers a symmetric interval around its position, and increasing its scope by 1 coin expands that interval by 1 position on both sides simultaneously.*

| Field | Detail |
|---|---|
| Problem Summary | Find the minimum total cost of scope increases so every position from 1 to m is covered by at least 1 antenna. |
| Input | The number of antennas n and the target length m, followed by each antenna's position and initial scope. |
| Output | The minimum total number of coins needed. |
| Constraints | 1 <= n <= 80, n <= m <= 10^5, 1 <= x_i <= m, 0 <= s_i <= m, all antenna positions are distinct. |
| Requirements | Every integer position from 1 to m must end up covered by at least 1 antenna's, possibly extended, interval. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Shortest path over coverage boundaries, recognizing that every possible way to extend an antenna corresponds to an edge between 2 coverage states, turning the problem into finding the cheapest path across those states. |
| Difficulty | Advanced |
| Tags | Dynamic Programming, Graphs, Two Pointers |
| Interview Focus | Modeling a cost-minimization problem over intervals as a graph shortest path problem, recognizing that a state machine over coverage boundaries captures every valid combination of extensions. |

---

## Understand the Problem

Since covering position1 through m is really about stitching together a sequence of, possibly extended, antenna intervals with no gaps between them, the problem can be reframed around a running boundary, how far coverage has reached so far, and asking what the cheapest way is to push that boundary all the way from before position1 to position m. Every choice of how much to extend a given antenna corresponds to a specific jump in this boundary, at a specific cost.

> **A Simple Way to Picture This**
> 
> Picture a marker starting just before position1, and every antenna offering various priced jumps forward, some free, some costing coins, and the goal is finding the cheapest sequence of jumps that pushes the marker all the way past position m.

---

## Understand with Examples

### Example: n = 1, m = 1, antenna at position 1 with scope 1

The single antenna already covers positions0 through2, comfortably including position1, so no extension is needed at all, giving a total cost of0.

![A single already-sufficient antenna requires no extension, costing 0 coins, since its natural interval already covers every required position.](../images/cf-1253e-antenna-coverage-tp/1786446665922-133124399.png)

*A single already-sufficient antenna requires no extension, costing 0 coins, since its natural interval already covers every required position.*

### Example: n = 2, m = 50, antennas at position 20 with scope 0 and position 3 with scope 1

Neither antenna naturally covers anywhere near position50. Extending the antenna at position20 by30 coins grows its interval to cover positions negative10 through50, which comfortably covers everything from1 through50 in 1 stroke, giving a total cost of30, matching the expected answer.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: covering 1 through m means stitching together antenna intervals, possibly extended, with no gaps between consecutive pieces.  
>   
> Observation 2: define a boundary state i meaning positions1 through i are already fully covered, with the goal being to reach boundary state m starting from boundary state 0.  
>   
> Observation 3: for any antenna and any chosen extension amount, its resulting interval offers a specific jump from 1 boundary state to another, at a cost exactly equal to the extension amount used.  
>   
> Observation 4: since these jumps form a network of boundary states connected by weighted edges, finding the cheapest overall sequence of jumps from state0 to state m is exactly a shortest path problem.

![Every antenna, at every possible extension amount, offers a specific weighted jump between 2 coverage boundary states, forming a graph to search for the cheapest path through.](../images/cf-1253e-antenna-coverage-tp/1786446668014-480455693.png)

*Every antenna, at every possible extension amount, offers a specific weighted jump between 2 coverage boundary states, forming a graph to search for the cheapest path through.*

This turns the problem into building a graph of coverage boundary states connected by antenna-extension edges, then running a shortest path search across it.

---

## Brute Force Solution

A brute force approach might try every possible combination of scope increases across all n antennas directly, checking each complete combination for whether it results in every position from 1 to m being covered.

### Step by step algorithm

- For each antenna, consider every possible amount its scope could be increased by.
- Combine 1 chosen extension amount per antenna into a complete candidate solution.
- For each candidate combination, check whether every position from 1 to m ends up covered.
- Track the minimum total cost across every valid candidate combination found.
- Return the overall minimum total cost found.

![Trying every possible combination of extension amounts across all antennas creates a search space that grows exponentially with the number of antennas.](../images/cf-1253e-antenna-coverage-tp/1786446669912-465473552.png)

*Trying every possible combination of extension amounts across all antennas creates a search space that grows exponentially with the number of antennas.*

**python**

```python
def brute_force(n, m, ants):
    # Try every possible combination of scope extensions
    # across all antennas, checking each for full coverage.
    # Omitted here for brevity, since the number of possible
    # combinations grows exponentially with the antenna count.
    pass
```

**java**

```java
static int bruteForce(int n, int m, int[][] ants) {
    // Try every possible combination of scope extensions
    // across all antennas, checking each for full coverage.
    // Omitted here for brevity, mirrors the direct search shown in Python.
    return -1;
}
```

**cpp**

```cpp
int bruteForce(int n, int m, vector<pair<int,int>>& ants) {
    // Try every possible combination of scope extensions
    // across all antennas, checking each for full coverage.
    // Omitted here for brevity, mirrors the direct search shown in Python.
    return -1;
}
```

### Why the code is written this way

- Every possible extension amount per antenna is considered, matching the problem's exact allowed actions.
- Each complete combination is validated directly against the full coverage requirement.
- This approach could work in principle on tiny inputs, but the exponential number of possible combinations makes it completely infeasible once the antenna count grows.

---

## Analyze the Brute Force

Since each of the n antennas could be extended by any amount up to roughly m, the number of possible combinations grows exponentially with n, becoming completely infeasible almost immediately, especially since modeling the problem as a graph of coverage boundary states reveals a much smaller, structured search space.

> **Time and Space Complexity**
> 
> Time: exponential in the number of antennas, infeasible beyond very small inputs.  
> Space: proportional to the number of antennas, for storing each candidate combination.

This motivates building a graph over coverage boundary states directly, then applying a shortest path search instead of searching through every combination.

---

## Optimize the Solution

Build a graph with a node for every coverage boundary from 0 to m. For each antenna, and every possible extension amount starting from 0, add an edge from the boundary just before its extended interval begins to the boundary at the end of that extended interval, weighted by the extension's cost, continuing until the interval already spans the entire range. Add free edges allowing a boundary to fall back to a smaller one. Run a shortest path search from boundary 0 to boundary m.

![A graph of coverage boundary states connected by antenna-extension edges lets a shortest path search directly find the minimum total cost.](../images/cf-1253e-antenna-coverage-tp/1786446671744-914852014.png)

*A graph of coverage boundary states connected by antenna-extension edges lets a shortest path search directly find the minimum total cost.*

- Read the antenna positions and initial scopes, and the target length m.
- Create a node for every coverage boundary from 0 to m.
- For each antenna, generate edges for every extension amount, from its natural scope up until its interval spans the entire range.
- Add zero-cost edges allowing a boundary to step back to any smaller boundary.
- Run a shortest path search, such as Dijkstra's algorithm, from boundary 0 to boundary m.
- Output the shortest path length found as the minimum total cost.

---

## Optimized Solution

### Dry run for n = 2, m = 50, antennas at position 20 scope 0, position 3 scope 1

The antenna at position20 offers edges for every extension amount, and at extension30, its interval covers negative10 through50, giving an edge from boundary0 straight to boundary50, weighted30. The antenna at position3 offers smaller, less useful jumps for reaching boundary50 directly. The shortest path search correctly identifies the single edge from the position20 antenna, extended by30, as the cheapest way to reach boundary50 from boundary0, matching the expected answer of30.

### Why This Works

Every valid way of extending the antennas to achieve full coverage corresponds exactly to some path through this graph, since covering1 through m always amounts to some sequence of, possibly extended, antenna intervals placed with no gaps between them, and each such placement is represented by exactly the kind of edge constructed here. Since edge weights directly equal real coin costs, and the graph captures every possible valid combination of extensions through its full set of edges across every antenna and every extension amount, the shortest path from boundary0 to boundary m exactly equals the true minimum total cost.

### Code walkthrough

**python**

```python
import heapq

def solve(n, m, ants):
    adj = [[] for _ in range(m + 1)]
    for (x, s) in ants:
        cost = 0
        radius = s
        while True:
            left = x - radius
            right = x + radius
            boundary_from = max(0, left - 1)
            boundary_to = min(m, right)
            adj[boundary_from].append((boundary_to, cost))
            if left <= 1 and right >= m:
                break
            radius += 1
            cost += 1
    for i in range(1, m + 1):
        adj[i].append((i - 1, 0))

    dist = [float('inf')] * (m + 1)
    dist[0] = 0
    pq = [(0, 0)]
    while pq:
        d, u = heapq.heappop(pq)
        if d > dist[u]:
            continue
        for v, w in adj[u]:
            if d + w < dist[v]:
                dist[v] = d + w
                heapq.heappush(pq, (dist[v], v))
    return dist[m]
```

**java**

```java
static int solve(int n, int m, int[][] ants) {
    List<List<int[]>> adj = new ArrayList<>();
    for (int i = 0; i <= m; i++) adj.add(new ArrayList<>());
    for (int[] ant : ants) {
        int x = ant[0], s = ant[1];
        int cost = 0, radius = s;
        while (true) {
            int left = x - radius, right = x + radius;
            int from = Math.max(0, left - 1);
            int to = Math.min(m, right);
            adj.get(from).add(new int[]{to, cost});
            if (left <= 1 && right >= m) break;
            radius++; cost++;
        }
    }
    for (int i = 1; i <= m; i++) adj.get(i).add(new int[]{i - 1, 0});

    int[] dist = new int[m + 1];
    Arrays.fill(dist, Integer.MAX_VALUE);
    dist[0] = 0;
    PriorityQueue<int[]> pq = new PriorityQueue<>((a, b) -> a[0] - b[0]);
    pq.add(new int[]{0, 0});
    while (!pq.isEmpty()) {
        int[] cur = pq.poll();
        int d = cur[0], u = cur[1];
        if (d > dist[u]) continue;
        for (int[] edge : adj.get(u)) {
            int v = edge[0], w = edge[1];
            if (d + w < dist[v]) {
                dist[v] = d + w;
                pq.add(new int[]{dist[v], v});
            }
        }
    }
    return dist[m];
}
```

**cpp**

```cpp
int solve(int n, int m, vector<pair<int,int>>& ants) {
    vector<vector<pair<int,int>>> adj(m + 1);
    for (auto& [x, s] : ants) {
        int cost = 0, radius = s;
        while (true) {
            int left = x - radius, right = x + radius;
            int from = max(0, left - 1);
            int to = min(m, right);
            adj[from].push_back({to, cost});
            if (left <= 1 && right >= m) break;
            radius++; cost++;
        }
    }
    for (int i = 1; i <= m; i++) adj[i].push_back({i - 1, 0});

    vector<int> dist(m + 1, INT_MAX);
    dist[0] = 0;
    priority_queue<pair<int,int>, vector<pair<int,int>>, greater<>> pq;
    pq.push({0, 0});
    while (!pq.empty()) {
        auto [d, u] = pq.top(); pq.pop();
        if (d > dist[u]) continue;
        for (auto& [v, w] : adj[u]) {
            if (d + w < dist[v]) {
                dist[v] = d + w;
                pq.push({dist[v], v});
            }
        }
    }
    return dist[m];
}
```

---

## Further Optimization (If Possible)

Since each antenna generates at most O(m) edges as its extension amount grows, and there are n antennas, the graph has O(nm) edges, and a shortest path search over this graph already runs efficiently within the given constraints, leaving no meaningful further optimization necessary.

> **Why There Is Only One Real Rule Here**
> 
> Every antenna must be considered at every meaningfully different extension amount to guarantee the true minimum is found, so the graph size itself sets the lower bound on work needed.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (try every combination of extensions) | Exponential in the number of antennas | Proportional to the antenna count | Completely infeasible beyond tiny inputs. |
| Shortest path over coverage boundary states | O(nm log(nm)) | O(nm), for the graph's edges | The expected and correct approach, modeling extensions as weighted graph edges directly. |

---

## Key Takeaways

The core idea is that a cost-minimization problem over intervals can often be reframed as a shortest path problem over a carefully chosen set of states, here coverage boundaries, letting every possible combination of decisions be captured naturally through the graph's edges.

### Common Mistakes

- Forgetting to stop generating edges once an antenna's interval already spans the entire required range, wasting time on redundant extensions.
- Omitting the zero-cost backward edges, which are needed to correctly align overshoot from 1 antenna with the exact requirement of another.
- Confusing the boundary state definition, mixing up whether a node represents positions covered up to and including it, or only before it.
- Using a plain queue instead of a priority queue, producing an incorrect shortest path when edge weights are not uniform.

### Edge Cases

| Case | Detail |
|---|---|
| A single antenna already covering the entire range | Correctly handled, since the shortest path finds the zero-cost edge from boundary 0 straight to boundary m. |
| Antennas positioned very close together with overlapping natural coverage | Correctly handled, since the graph naturally captures free transitions through already-overlapping regions. |
| The minimum possible antenna count of 1 | Correctly handled, since the shortest path search works identically regardless of how many antennas exist. |
| A very large target length m relative to antenna scopes | Correctly handled, since the graph construction bounds edge generation per antenna by the point where further extension stops helping. |

### Interview Tips

This problem rewards recognizing that not every optimization problem needs a hand-crafted recurrence, sometimes reframing it as a graph shortest path problem is the cleanest, most reliable path to a correct solution. Clearly explaining why coverage boundaries make a natural state space, and why antenna extensions map directly to weighted edges, demonstrates strong problem modeling skills.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if antennas could also shrink their scope for a refund, think about how that would introduce entirely new, potentially beneficial edges into the same graph model.  
>   
> If they say what if multiple different costs applied to different antennas per unit of extension, think about how the edge weights would simply need to reflect each antenna's own specific cost rate.  
>   
> If they say can you reduce the graph size, think about whether some antennas' edges are always dominated by others and could be pruned early.

### Interview Follow up Questions

- How would you reduce the number of edges generated if many antennas have very similar positions and scopes?
- How would this approach change if extending different antennas cost different amounts per unit?
- What would change if antennas could also be allowed to shrink their scope for some benefit?
- How would you adapt this approach if coverage were required over a 2-dimensional area instead of a 1-dimensional street?

### Pattern Connections

- Shortest path modeling of cost-minimization problems, a recurring technique whenever a sequence of priced decisions can be represented as weighted graph edges between states.
- Interval extension problems, a widely useful category whenever growing or shrinking intervals at some cost must satisfy a global coverage requirement.
- State space design for graph algorithms, a common theme whenever choosing the right notion of state, here coverage boundaries, is what makes an otherwise complex problem tractable.

> **Complexity Summary**
> 
> The shortest path over coverage boundary states approach runs in O(nm log(nm)) time, using O(nm) space for the graph's edges.

---

## Final Summary

- Pattern: shortest path search over a graph of coverage boundary states.
- Core Idea: every possible antenna extension corresponds to a weighted edge between 2 coverage boundaries, turning the problem into finding the cheapest path from boundary 0 to boundary m.
- Time: O(nm log(nm)), from building the graph and running a shortest path search over it.
- Space: O(nm), for storing the graph's edges.
- Most Important Observation: covering 1 through m always corresponds to some path through this graph, since coverage is always built from a sequence of gapless intervals.
- Interview Difficulty: advanced, a strong example of reframing an optimization problem as a graph shortest path search.
- One line memory trick: model antenna extensions as weighted edges between coverage boundaries, then run a shortest path search.

---

# Practice in the code editor

## Problem

The mayor of the Central Town wants to modernize Central Street, represented in this problem by the Ox axis.

On this street there are n antennas, numbered from 1 to n. The i-th antenna lies at position x_i and has an initial scope s_i: it covers all integer positions inside the interval [x_i - s_i, x_i + s_i].

It is possible to increment the scope of any antenna by 1, and this operation costs 1 coin. You can apply this operation as many times as you want, including several times to the same antenna.

To modernize the street, every integer position from 1 to m inclusive must be covered by at least one antenna. It is allowed to cover positions outside [1, m] as well, even though that is not required.

What is the minimum number of coins needed to achieve this?

Input format: the first line contains two integers n and m, the number of antennas and the length of the street that must be covered. Each of the next n lines contains two integers x_i and s_i, the position and the initial scope of the i-th antenna. All positions x_i are distinct.

Output format: print a single integer, the minimum number of coins needed to cover every integer position from 1 to m.

## Examples

**Example 1**

```
Input:  m = 595, antennas = [[43,2],[300,4],[554,10]]
Output: 281
```

Increase the first scope by 40 to 42, so it covers [1, 85]. Increase the second scope by 210 to 214, so it covers [86, 514]. Increase the third scope by 31 to 41, so it covers [513, 595]. Every position from 1 to 595 is now covered and the cost is 40 + 210 + 31 = 281, which is the minimum.
**Example 2**

```
Input:  m = 50, antennas = [[20,0],[3,1]]
Output: 30
```

Increasing the scope of the antenna at position 20 by 30 makes it cover [-10, 50], which contains all of [1, 50]. Any plan that also extends the antenna at position 3 still needs the antenna at 20 to reach position 50, so it costs more.
**Example 3**

```
Input:  m = 1, antennas = [[1,1]]
Output: 0
```

The antenna already covers [0, 2], which contains position 1, so nothing has to be paid.

## Constraints

- `1 <= n <= 80`
- `n <= m <= 100000`
- `1 <= x_i <= m`
- `0 <= s_i <= m`
- `All x_i are distinct`

## Hints

<details><summary>Hint 1</summary>

Model coverage boundaries (positions 1..i covered) as nodes 0..m.

</details>

<details><summary>Hint 2</summary>

Each antenna, at each possible extension amount, offers a weighted edge between 2 boundary nodes.

</details>

<details><summary>Hint 3</summary>

Run a shortest path search (Dijkstra) from boundary 0 to boundary m.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n, m;
    cin >> n >> m;
    vector<pair<int,int>> ants(n);
    for (auto &[x, s] : ants) cin >> x >> s;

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
        int n = sc.nextInt();
        int m = sc.nextInt();
        int[][] ants = new int[n][2];
        for (int i = 0; i < n; i++) {
            ants[i][0] = sc.nextInt();
            ants[i][1] = sc.nextInt();
        }

        // Write your solution here.
    }
}

```

**python**

```python
def main():
    n, m = map(int, input().split())
    ants = [tuple(map(int, input().split())) for _ in range(n)]

    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const [n, m] = lines[0].split(' ').map(Number);
const ants = [];
for (let i = 0; i < n; i++) {
  ants.push(lines[1 + i].split(' ').map(Number));
}

// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
3 595
43 2
300 4
554 10
```

Expected output:

```
281
```
**Test 2**

Input:

```
1 1
1 1
```

Expected output:

```
0
```
**Test 3**

Input:

```
2 50
20 0
3 1
```

Expected output:

```
30
```
**Test 4**

Input:

```
5 240
13 0
50 25
60 5
155 70
165 70
```

Expected output:

```
26
```

