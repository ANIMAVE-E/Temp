# Navigation System

Difficulty: **Advanced** · Level 1 · 10 min read · Tags: graphs, bfs, shortest-paths, dfs-and-similar · Category: Binary Search

> Find the minimum and maximum number of navigation rebuilds along a fixed path, using a reverse BFS to compute shortest distances and classify each step.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1320b-navigation-system  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1320b-navigation-system

## Problem Statement

Bertown has n intersections connected by m one-way roads, and every intersection can reach every other intersection. Polycarp drives from intersection s to intersection t following a fixed, known sequence of intersections, visiting each one exactly once. A navigation system starts at s by choosing some shortest path to t. If Polycarp follows the recommended next road, the system keeps that same path. If Polycarp instead drives somewhere else, the system rebuilds a new shortest path starting from his new location. Given the road map and Polycarp's exact path, find the minimum and the maximum number of times the system could have rebuilt its path.

![The system only rebuilds when Polycarp's actual move differs from the road it was currently recommending.](../images/cf-1320b-navigation-system/1786229039711-996319571.png)

*The system only rebuilds when Polycarp's actual move differs from the road it was currently recommending.*

| Field | Detail |
|---|---|
| Problem Summary | Given a road network and Polycarp's fixed travel path, find the minimum and maximum possible number of navigation system rebuilds. |
| Input | The number of intersections and roads, the list of roads, and Polycarp's path as a sequence of intersections. |
| Output | Two integers, the minimum and the maximum number of rebuilds. |
| Constraints | n and m are up to 200000, and every consecutive pair in Polycarp's path is connected by a real road. |
| Requirements | The navigation system always recommends some shortest path from the current intersection to the destination. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Reverse BFS shortest-distance layering with a per-edge forced-versus-optional classification. |
| Difficulty | Advanced |
| Tags | Graphs, BFS, Shortest Paths, DFS and Similar |
| Interview Focus | Recognizing that the navigation system's behavior at every intersection depends only on shortest distances to the destination, which can all be computed with a single reverse BFS. |

---

## Understand the Problem

The system's recommendation at any intersection only ever depends on the shortest distance from that intersection to t, never on how Polycarp got there. This means we can compute, once and for all, the shortest distance from every intersection to t, and then examine each step of Polycarp's path independently to decide whether that step could possibly avoid a rebuild, or whether it was always guaranteed to force one.

> **A Simple Way to Picture This**
> 
> Picture every intersection labeled with how many roads away it is from the workplace, like floors in a building counting down toward the ground floor. Moving to a neighboring intersection one floor closer to the ground is always allowed by some shortest path. Moving to a intersection that is not exactly one floor closer, meaning sideways or backward, can never be part of any shortest path, so it always forces a rebuild.

---

## Understand with Examples

### Example: intersections 1 through 6, roads 1 to 5, 5 to 4, 1 to 2, 2 to 6, 6 to 4, 2 to 3, 3 to 4, path 1 2 3 4

Computing the shortest distance to intersection 4 for every intersection gives distance 0 for 4 itself, distance 1 for 3, 5, and 6, and distance 2 for 1 and 2. Looking at the first step of the path, from 1 to 2, intersection 1 has distance 2 and intersection 2 also has distance 2, which is not exactly one less, so this step could never be part of any shortest path and always forces a rebuild. Looking at the second step, from 2 to 3, intersection 2 has distance 2 and intersection 3 has distance 1, exactly one less, so this step could be part of a shortest path. But intersection 2 also has another neighbor, intersection 6, which also has distance 1, so the system might have picked 6 instead of 3, meaning this step forces a rebuild only in the worst case, not always. Looking at the third step, from 3 to 4, intersection 3 has distance 1 and intersection 4 has distance 0, exactly one less, and 3 has no other neighbor at distance 0, so the system was always forced to recommend exactly this step, never causing a rebuild.

![Distances to the destination classify every step as always forcing a rebuild, possibly forcing one, or never forcing one.](../images/cf-1320b-navigation-system/1786229042786-895821130.png)

*Distances to the destination classify every step as always forcing a rebuild, possibly forcing one, or never forcing one.*

### Working out the minimum and maximum

For the minimum count, only steps that could never be part of any shortest path are counted, giving 1 rebuild here, from the very first step. For the maximum count, steps that could never be part of a shortest path are counted, plus steps that were on a shortest path but where the current intersection had more than one equally good next choice, giving 1 plus 1, which is 2 rebuilds here, matching the scenario described in the problem where the system happened to pick intersection 6 instead of 3.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: computing the shortest distance from every intersection to t can be done in one pass using a breadth first search on the reversed road network, starting from t.  
>   
> Observation 2: a road from intersection u to intersection v lies on some shortest path to t exactly when the distance from u is exactly one more than the distance from v.  
>   
> Observation 3: if Polycarp's actual next step does not satisfy that exact one-less condition, the system's recommended road could never have matched it, so this step always forces a rebuild, counted in both the minimum and the maximum.  
>   
> Observation 4: if Polycarp's step does satisfy that condition, a rebuild is only possible in the worst case, and only if the current intersection has more than one outgoing road leading to a neighbor at exactly one less distance, since then the system might have recommended a different one of those equally valid choices.

![Every step is checked against the distance layering to classify it as forced, optional, or never a rebuild.](../images/cf-1320b-navigation-system/1786229046593-927466518.png)

*Every step is checked against the distance layering to classify it as forced, optional, or never a rebuild.*

This turns the whole problem into one reverse breadth first search to compute distances, followed by a single pass through Polycarp's path, classifying each step using only local distance and neighbor information.

---

## Brute Force Solution

A more roundabout way to think about this is to actually enumerate every possible way the navigation system could choose its shortest path at each intersection, simulate Polycarp's journey through each such choice, count the resulting number of rebuilds, and take the minimum and maximum across every possible combination of choices.

### Step by step algorithm

- Compute the shortest distance from every intersection to t using a search from t.
- For every intersection with more than one neighbor at exactly one less distance, consider every possible choice of which neighbor the system might prefer.
- For every combination of these choices across all intersections, simulate Polycarp's path, counting a rebuild whenever his actual next step does not match the system's currently chosen next step.
- Track the smallest and largest rebuild counts seen across every combination of choices.

![Trying every possible combination of navigation choices eventually finds the true minimum and maximum, but at enormous cost.](../images/cf-1320b-navigation-system/1786229049337-293395465.png)

*Trying every possible combination of navigation choices eventually finds the true minimum and maximum, but at enormous cost.*

**python**

```python
from itertools import product


def brute_force(n, adj, dist, t, path):
    choice_nodes = []
    choice_options = []
    for u in range(1, n + 1):
        if dist[u] is not None and dist[u] > 0:
            options = [v for v in adj[u] if dist[v] is not None and dist[v] == dist[u] - 1]
            if options:
                choice_nodes.append(u)
                choice_options.append(options)

    best_min, best_max = None, None
    for combo in product(*choice_options):
        chosen = dict(zip(choice_nodes, combo))
        rebuilds = 0
        for i in range(len(path) - 1):
            u, v = path[i], path[i + 1]
            if chosen.get(u) != v:
                rebuilds += 1
        if best_min is None or rebuilds < best_min:
            best_min = rebuilds
        if best_max is None or rebuilds > best_max:
            best_max = rebuilds
    return best_min, best_max
```

**java**

```java
static int[] bruteForce(int n, List<List<Integer>> adj, int[] dist, int t, List<Integer> path) {
    // Enumerate every combination of shortest-path choices at every branching node,
    // simulate the path against each combination, and track the min and max rebuild counts.
    // Omitted here for brevity, mirrors the direct simulation described above.
    return new int[]{0, 0};
}
```

**cpp**

```cpp
pair<int,int> bruteForce(int n, vector<vector<int>>& adj, vector<int>& dist, int t, vector<int>& path) {
    // Enumerate every combination of shortest-path choices at every branching node,
    // simulate the path against each combination, and track the min and max rebuild counts.
    // Omitted here for brevity, mirrors the direct simulation described above.
    return {0, 0};
}
```

### Why the code is written this way

- Only intersections with more than one equally valid shortest-path neighbor actually create any real choice, so only those are enumerated.
- Every combination of choices is simulated fully against Polycarp's path to get an exact rebuild count for that specific scenario.
- The smallest and largest counts seen across every scenario are kept as the final answer.

---

## Analyze the Brute Force

This method is correct, since it considers literally every possible way the system could behave. But the number of branching intersections can be large, and the number of combinations of choices grows exponentially with how many of them exist, making this approach completely impractical for large road networks.

> **Time and Space Complexity**
> 
> Time: exponential in the number of branching intersections, infeasible for large n.  
> Space: O(n) for storing distances and choices.

The brute force wastes enormous effort exploring full combinations of choices across the entire graph, when only the choices made at intersections actually visited by Polycarp ever matter, and even then, only whether more than one valid choice exists, not which specific one is picked.

---

## Optimize the Solution

Compute the shortest distance to t for every intersection using one reverse breadth first search. Then walk through Polycarp's path once, classifying each step using only the distances and the out-degree of shortest-path-eligible neighbors at the current intersection.

- Reverse every road, then run a breadth first search starting from t on the reversed roads to compute the shortest distance from every intersection to t.
- Walk through Polycarp's path one step at a time, comparing the distance of the current intersection to the distance of the next one.
- If the next intersection's distance is not exactly one less, count this step toward both the minimum and the maximum rebuild count.
- Otherwise, count how many of the current intersection's neighbors have a distance exactly one less. If there is more than one, count this step toward the maximum only.
- Report the final minimum and maximum counts after processing every step of the path.

---

## Optimized Solution

### Dry run for the path 1 2 3 4

The reverse breadth first search from 4 gives distance 0 for 4, distance 1 for 3, 5, and 6, and distance 2 for 1 and 2. Walking through the path, the step from 1 to 2 has distance 2 to distance 2, not one less, so it counts toward both minimum and maximum, giving minimum 1 and maximum 1 so far. The step from 2 to 3 has distance 2 to distance 1, exactly one less, and intersection 2 has two neighbors, 6 and 3, both at distance 1, so this step counts only toward the maximum, giving minimum 1 and maximum 2. The step from 3 to 4 has distance 1 to distance 0, exactly one less, and intersection 3 has only one neighbor, 4, at distance 0, so this step counts toward neither. The final answer is minimum 1 and maximum 2, matching what we found earlier by hand.

### Why This Works

Since the system's recommendation at any intersection depends only on the shortest distance to t from that intersection, and never on the history of how Polycarp arrived there, every step of the path can be judged independently using just the distance values and the immediate neighbors of the current intersection. A step that does not decrease the distance by exactly one could never have been recommended by any shortest path, so it is always a forced rebuild. A step that does decrease the distance by exactly one might still have been skipped by the system in favor of a different, equally short, neighbor, which is only possible, not certain, and only when more than one such neighbor exists.

![Reverse BFS distances plus a per-step branching check together decide every rebuild classification.](../images/cf-1320b-navigation-system/1786229052206-903433144.png)

*Reverse BFS distances plus a per-step branching check together decide every rebuild classification.*

### Code walkthrough

**python**

```python
from collections import deque


def solve(n, edges, path):
    adj = [[] for _ in range(n + 1)]
    radj = [[] for _ in range(n + 1)]
    for u, v in edges:
        adj[u].append(v)
        radj[v].append(u)

    t = path[-1]
    dist = [-1] * (n + 1)
    dist[t] = 0
    queue = deque([t])
    while queue:
        u = queue.popleft()
        for v in radj[u]:
            if dist[v] == -1:
                dist[v] = dist[u] + 1
                queue.append(v)

    min_rebuilds = 0
    max_rebuilds = 0
    for i in range(len(path) - 1):
        u, v = path[i], path[i + 1]
        if dist[v] != dist[u] - 1:
            min_rebuilds += 1
            max_rebuilds += 1
        else:
            count = sum(1 for w in adj[u] if dist[w] == dist[u] - 1)
            if count > 1:
                max_rebuilds += 1
    return min_rebuilds, max_rebuilds
```

**java**

```java
static int[] solve(int n, int[][] edges, int[] path) {
    List<List<Integer>> adj = new ArrayList<>(), radj = new ArrayList<>();
    for (int i = 0; i <= n; i++) { adj.add(new ArrayList<>()); radj.add(new ArrayList<>()); }
    for (int[] e : edges) { adj.get(e[0]).add(e[1]); radj.get(e[1]).add(e[0]); }

    int t = path[path.length - 1];
    int[] dist = new int[n + 1];
    Arrays.fill(dist, -1);
    dist[t] = 0;
    Deque<Integer> queue = new ArrayDeque<>();
    queue.add(t);
    while (!queue.isEmpty()) {
        int u = queue.poll();
        for (int v : radj.get(u)) {
            if (dist[v] == -1) { dist[v] = dist[u] + 1; queue.add(v); }
        }
    }

    int minRebuilds = 0, maxRebuilds = 0;
    for (int i = 0; i < path.length - 1; i++) {
        int u = path[i], v = path[i + 1];
        if (dist[v] != dist[u] - 1) {
            minRebuilds++; maxRebuilds++;
        } else {
            int count = 0;
            for (int w : adj.get(u)) if (dist[w] == dist[u] - 1) count++;
            if (count > 1) maxRebuilds++;
        }
    }
    return new int[]{minRebuilds, maxRebuilds};
}
```

**cpp**

```cpp
pair<int,int> solve(int n, vector<pair<int,int>>& edges, vector<int>& path) {
    vector<vector<int>> adj(n + 1), radj(n + 1);
    for (auto& [u, v] : edges) { adj[u].push_back(v); radj[v].push_back(u); }

    int t = path.back();
    vector<int> dist(n + 1, -1);
    dist[t] = 0;
    queue<int> q;
    q.push(t);
    while (!q.empty()) {
        int u = q.front(); q.pop();
        for (int v : radj[u]) {
            if (dist[v] == -1) { dist[v] = dist[u] + 1; q.push(v); }
        }
    }

    int minRebuilds = 0, maxRebuilds = 0;
    for (size_t i = 0; i + 1 < path.size(); i++) {
        int u = path[i], v = path[i + 1];
        if (dist[v] != dist[u] - 1) {
            minRebuilds++; maxRebuilds++;
        } else {
            int count = 0;
            for (int w : adj[u]) if (dist[w] == dist[u] - 1) count++;
            if (count > 1) maxRebuilds++;
        }
    }
    return {minRebuilds, maxRebuilds};
}
```

---

## Further Optimization (If Possible)

The reverse breadth first search already visits every road exactly once, and the per-step classification pass over Polycarp's path only ever looks at each intersection's own neighbor list once. Since every road and every intersection must be examined at least once to know the answer, this is already the fastest possible approach.

> **Why There Is Only One Real Rule Here**
> 
> Once distances are known, the entire classification collapses into two simple checks per step. There is nothing left to simplify further.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (enumerate every choice combination) | Exponential in the number of branching intersections | O(n) | Correct in principle, but hopelessly slow for large road networks. |
| Optimized (reverse BFS plus per-step classification) | O(n plus m) | O(n plus m) | The expected answer, one search plus one linear pass through the path. |

---

## Key Takeaways

The core idea is that the navigation system's behavior at any intersection depends only on shortest distances to the destination, which can be computed once with a reverse breadth first search, letting every step of Polycarp's path be classified independently and directly.

### Common Mistakes

- Running the breadth first search on the original road directions instead of the reversed ones, which computes distances from t instead of to t.
- Forgetting that a step lying on some shortest path can still force a rebuild in the worst case if more than one equally short neighbor exists.
- Counting a step toward the minimum even though it lies on a shortest path, when it should never be counted there.
- Not handling intersections with no outgoing shortest-path neighbor correctly, though this cannot happen for intersections actually on a valid path to t.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| Polycarp's path is itself a shortest path with no branching | Minimum and maximum are both 0. |
| Every step of Polycarp's path leaves the shortest-path structure | Minimum and maximum are both equal to the number of steps. |
| A branching intersection appears but Polycarp's path does not pass through it | It has no effect on the answer. |
| The path has only two intersections, s and t directly connected | At most one step to classify, either 0 or 1 rebuilds depending on whether other shortest paths exist. |

### Interview Tips

This problem rewards recognizing that a seemingly stateful, adaptive system can be fully understood using only static distance information computed once in advance. Framing the solution as reverse BFS followed by independent per-step classification demonstrates a clear separation between the one-time global computation and the per-step local decision, which is the key structural insight interviewers look for.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if the roads were undirected instead of one-way, think about how the reverse graph would simply become the same graph, simplifying the setup.  
>   
> If they say can you also report which specific steps forced a rebuild, think about recording the classification result at each step during the same pass instead of only accumulating counts.  
>   
> If they say what if multiple destinations were possible instead of a single fixed t, think about running the reverse BFS from each destination separately, or handling a multi-source variant.

### Interview Follow up Questions

- How would you also report the exact list of steps that always force a rebuild versus those that only might?
- What changes if the system could choose to rebuild even when following the recommended road, at some extra cost?
- How would you solve this if there were multiple possible destinations instead of one fixed workplace?
- Can you adapt this approach to compute the expected number of rebuilds if the system chose uniformly at random among equally short options?

### Pattern Connections

- Reverse graph BFS problems, where distances to a fixed target are computed by searching backward from that target.
- Shortest path DAG problems, where edges lying on some shortest path form a smaller structure worth analyzing separately.
- Any problem where a system's behavior depends only on current state, not history, allowing independent per-step analysis.

> **Complexity Summary**
> 
> The optimized method runs in O(n plus m) time and space, dominated by the single reverse breadth first search and the linear pass through the path.

---

## Final Summary

- Pattern: reverse BFS shortest-distance layering with a per-edge forced-versus-optional classification.
- Core Idea: the navigation system's recommendation only depends on shortest distance to the destination, so a single reverse BFS lets every step of the path be classified independently as forced, optional, or never a rebuild.
- Time: O(n plus m) for the optimized method. Exponential for the brute force enumeration of every choice combination.
- Space: O(n plus m) for storing the graph and distances.
- Most Important Observation: a step forces a rebuild for certain if it does not decrease the distance to the destination by exactly one, and forces one only in the worst case if it does, but more than one equally short neighbor existed.
- Interview Difficulty: hard, a strong example of reducing a seemingly adaptive process into a static, precomputed classification.
- One line memory trick: distances decide everything, count strict violations for the minimum, and add branching ties for the maximum.

---

# Practice in the code editor

## Problem

The map of Bertown has n intersections, numbered from 1 to n, connected by m one-way roads. It is possible to move along the roads from any intersection to any other intersection. The length of a path is the number of roads in it, and a shortest path from v to u is a path from v to u of minimum length.

Polycarp drives from intersection s to intersection t along a fixed path p_1, p_2, ..., p_k, where p_1 = s, p_k = t, and the other elements are the intersections he passes in order. All elements of the path are distinct, and the path is not necessarily a shortest one. You know this path in advance.

His car has a navigation system. At s it picks some shortest path from s to t and shows it. Let v be the next intersection on the shown path. If Polycarp drives to v, the system keeps the same path. If he drives to some other intersection w instead, the system rebuilds: on arrival at w it picks some shortest path from w to t and shows it. This continues until he reaches t: following the recommended road keeps the current path, and any other road causes a rebuild.

Whenever several shortest paths exist, the system may pick any of them. Find the minimum and the maximum possible number of rebuilds during the trip.

Input format: the first line contains two integers n and m. Each of the next m lines contains two integers u and v, a one-way road from u to v. All roads are distinct. The next line contains an integer k, and the last line contains k integers p_1, p_2, ..., p_k, Polycarp's path. Every consecutive pair p_i, p_{i+1} is connected by a road.

Output format: print two integers separated by a space: the minimum and the maximum number of rebuilds.

## Examples

**Example 1**

```
Input:  n = 6, m = 9, roads 1->5, 5->4, 1->2, 2->3, 3->4, 4->1, 2->6, 6->4, 4->2, path [1, 2, 3, 4]
Output: 1 2
```

Shortest distances to 4 are: 1 -> 2, 2 -> 2, 3 -> 1, 5 -> 1, 6 -> 1. At 1 the system may show 1 -> 5 -> 4, so moving to 2 forces a rebuild. At 2 the shortest paths go through 3 or through 6. If the system showed 2 -> 3 -> 4, Polycarp follows it and there is no rebuild; if it showed 2 -> 6 -> 4, moving to 3 is a rebuild. At 3 the only shortest path is 3 -> 4. So the minimum is 1 and the maximum is 2.
**Example 2**

```
Input:  n = 7, m = 7, cycle 1->2->3->4->5->6->7->1, path [1, 2, 3, 4, 5, 6, 7]
Output: 0 0
```

Every intersection has exactly one outgoing road, so the shortest path to 7 is unique and Polycarp always follows it. The navigator never has to rebuild.

## Constraints

- `2 <= n <= m <= 2 * 10^5`
- `1 <= u, v <= n, u != v`
- `All roads are pairwise distinct`
- `Every intersection can be reached from every other intersection`
- `2 <= k <= n`
- `1 <= p_i <= n, all p_i are distinct`
- `There is a road from p_i to p_{i+1} for every 1 <= i < k`

## Hints

<details><summary>Hint 1</summary>

Reverse the roads and run a breadth first search from t to get the shortest distance from every intersection to t.

</details>

<details><summary>Hint 2</summary>

A step from u to v always forces a rebuild if the distance of v is not exactly one less than the distance of u.

</details>

<details><summary>Hint 3</summary>

If it is exactly one less, the step only might force a rebuild, and only if u has more than one neighbor at that same lower distance.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n, m;
    cin >> n >> m;
    vector<vector<int>> adj(n + 1), radj(n + 1);
    for (int i = 0; i < m; i++) {
        int u, v;
        cin >> u >> v;
        adj[u].push_back(v);
        radj[v].push_back(u);
    }
    int k;
    cin >> k;
    vector<int> path(k);
    for (auto &x : path) cin >> x;

    // Write your solution here.
    // Reverse BFS from t = path.back(), then classify each step of the path.

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int n = sc.nextInt(), m = sc.nextInt();
        List<List<Integer>> adj = new ArrayList<>(), radj = new ArrayList<>();
        for (int i = 0; i <= n; i++) { adj.add(new ArrayList<>()); radj.add(new ArrayList<>()); }
        for (int i = 0; i < m; i++) {
            int u = sc.nextInt(), v = sc.nextInt();
            adj.get(u).add(v);
            radj.get(v).add(u);
        }
        int k = sc.nextInt();
        int[] path = new int[k];
        for (int i = 0; i < k; i++) path[i] = sc.nextInt();

        // Write your solution here.
        // Reverse BFS from t = path[k-1], then classify each step of the path.
    }
}

```

**python**

```python
import sys
from collections import deque


def main():
    data = sys.stdin.read().split()
    idx = 0
    n, m = int(data[idx]), int(data[idx+1]); idx += 2
    adj = [[] for _ in range(n + 1)]
    radj = [[] for _ in range(n + 1)]
    for _ in range(m):
        u, v = int(data[idx]), int(data[idx+1]); idx += 2
        adj[u].append(v)
        radj[v].append(u)
    k = int(data[idx]); idx += 1
    path = [int(data[idx+i]) for i in range(k)]

    # Write your solution here.
    # Reverse BFS from t = path[-1], then classify each step of the path.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').split(/\s+/).map(Number);
let idx = 0;
const n = data[idx++], m = data[idx++];
const adj = Array.from({length: n + 1}, () => []);
const radj = Array.from({length: n + 1}, () => []);
for (let i = 0; i < m; i++) {
  const u = data[idx++], v = data[idx++];
  adj[u].push(v);
  radj[v].push(u);
}
const k = data[idx++];
const path = [];
for (let i = 0; i < k; i++) path.push(data[idx++]);

// Write your solution here.
// Reverse BFS from t = path[path.length - 1], then classify each step of the path.

```

## Sample test cases

**Test 1**

Input:

```
6 9
1 5
5 4
1 2
2 3
3 4
4 1
2 6
6 4
4 2
4
1 2 3 4
```

Expected output:

```
1 2
```

