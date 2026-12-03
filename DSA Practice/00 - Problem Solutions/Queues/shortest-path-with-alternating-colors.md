# Shortest Path with Alternating Colors

Difficulty: **Intermediate** · Level 2 · 9 min read · Tags: Queue, BFS, Graph · Category: Queues

> Find shortest paths from node 0 whose edges must alternate red and blue, using BFS over a (node, next required color) state space.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/shortest-path-with-alternating-colors  
Code editor: https://algorithmxlr8.io/solve-dsa/shortest-path-with-alternating-colors

## 1. Problem Statement

An undirected graph on n nodes (0 to n-1) has two directed edge lists, redEdges and blueEdges. Starting from node 0, an alternating path is a path whose edge colors alternate between red and blue (the first edge can be either color). Return an array answer of length n where answer[i] is the length of the shortest alternating path from node 0 to node i, or -1 if no such path exists.

![](../images/shortest-path-with-alternating-colors/1785058148024-579439049.png)

*BFS alternates the required edge color at every hop from node 0.*

| Field | Details |
|---|---|
| Nodes | 0 to n - 1, node 0 is the source |
| Edges | redEdges[i] = [u, v] and blueEdges[i] = [u, v], both directed |
| Alternation rule | Consecutive edges on the path must differ in color; the first edge may be either color |
| Output | answer[i] = shortest alternating path length from 0 to i, or -1 if none exists |

---

## 2. Pattern Detection

Shortest path in an unweighted graph is BFS, but a plain BFS over nodes cannot enforce the alternation rule, since whether a node is reachable next depends on the color of the edge used to arrive there. This is another case where the BFS state must be expanded beyond just the node, this time to (node, color of edge required next).

> 💡 **Connection**
> 
> The same state-expansion idea as Shortest Path in a Grid with Obstacles Elimination, just with a color constraint instead of a budget constraint.

---

## 3. Understand the Problem

Picture a rider at bus stop 0 who must alternate bus lines: red line, then blue line, then red line, and so on (starting with either color). At each stop, the rider can only board a bus of the color required next. The question asks for the fewest stops needed to reach every other stop under this alternation rule.

![](../images/shortest-path-with-alternating-colors/1785058149809-299835270.png)

*Only the correct color line can be boarded at each hop.*

- A node can be reached via a red edge and, separately, via a blue edge, and these count as two different arrival situations since they require different next moves.
- Track (node, color to use next) as the BFS state, seeding the start with BOTH possible first colors from node 0.
- The first time a node is reached (regardless of which color arrived it), record that BFS layer as its answer, since BFS explores layer by layer in increasing distance order.

---

## 4. Understand with Examples

n = 3, redEdges = [[0,1]], blueEdges = [[1,2]]. Seed BFS with (0, needs-red) and (0, needs-blue).

| BFS layer | States processed | Newly reached | answer so far |
|---|---|---|---|
| 1 | (0, needs-red), (0, needs-blue) | node 1 via the red edge 0 to 1 (using the needs-red state) | [0, 1, -1] |
| 2 | (1, needs-blue) | node 2 via the blue edge 1 to 2 | [0, 1, 2] |
| 3 | (2, needs-red) | no outgoing red edge from node 2, nothing new | [0, 1, 2] |

> **Answer**
> 
> answer = [0, 1, 2]. Node 0 needs 0 edges, node 1 is reached in 1 (red) edge, and node 2 is reached in 2 edges (red then blue), matching the expected output.

---

## 5. How Should We Think?

A naive approach might try to enumerate paths or run BFS separately per starting color and merge results carefully, tracking visited nodes globally. This gets error-prone because the SAME node can legitimately be revisited with the OTHER required next color, and a global single-color visited set would incorrectly block that.

The clean fix is to track visited per (node, color) pair, not per node alone. Two separate graphs (adjacency lists), one built from red edges and one from blue edges, let each BFS step simply look up the graph matching the required next color.

---

## 6. Brute Force Solution

BFS over (node, color) states using a hash map to only fill in each node's answer the first time it is seen, without processing the queue strictly layer by layer.

**python**

```python
from collections import deque


def shortest_alternating_paths(n, red_edges, blue_edges):
    graph = [[[] for _ in range(n)], [[] for _ in range(n)]]
    for u, v in red_edges:
        graph[0][u].append(v)
    for u, v in blue_edges:
        graph[1][u].append(v)

    dist = {}
    queue = deque([(0, 0, 0), (0, 1, 0)])
    visited = {(0, 0), (0, 1)}

    while queue:
        node, color, d = queue.popleft()
        if node not in dist:
            dist[node] = d
        next_color = 1 - color
        for nb in graph[next_color][node]:
            if (nb, next_color) not in visited:
                visited.add((nb, next_color))
                queue.append((nb, next_color, d + 1))

    return [dist.get(i, -1) for i in range(n)]


if __name__ == "__main__":
    print(shortest_alternating_paths(3, [[0, 1]], [[1, 2]]))
    print(shortest_alternating_paths(3, [[0, 1]], [[2, 1]]))
```

**java**

```java
import java.util.*;

public class Main {
    static int[] shortestAlternatingPaths(int n, int[][] redEdges, int[][] blueEdges) {
        List<List<Integer>>[] graph = new List[2];
        graph[0] = new ArrayList<>();
        graph[1] = new ArrayList<>();
        for (int i = 0; i < n; i++) {
            graph[0].add(new ArrayList<>());
            graph[1].add(new ArrayList<>());
        }
        for (int[] e : redEdges) graph[0].get(e[0]).add(e[1]);
        for (int[] e : blueEdges) graph[1].get(e[0]).add(e[1]);

        int[] dist = new int[n];
        Arrays.fill(dist, -1);
        dist[0] = 0;
        boolean[][] visited = new boolean[n][2];
        visited[0][0] = true;
        visited[0][1] = true;
        Queue<int[]> queue = new LinkedList<>();
        queue.add(new int[]{0, 0, 0});
        queue.add(new int[]{0, 1, 0});

        while (!queue.isEmpty()) {
            int[] cur = queue.poll();
            int node = cur[0], color = cur[1], d = cur[2];
            int nextColor = 1 - color;
            for (int nb : graph[nextColor].get(node)) {
                if (!visited[nb][nextColor]) {
                    visited[nb][nextColor] = true;
                    if (dist[nb] == -1) dist[nb] = d + 1;
                    queue.add(new int[]{nb, nextColor, d + 1});
                }
            }
        }
        return dist;
    }

    public static void main(String[] args) {
        System.out.println(Arrays.toString(shortestAlternatingPaths(3, new int[][]{{0, 1}}, new int[][]{{1, 2}})));
        System.out.println(Arrays.toString(shortestAlternatingPaths(3, new int[][]{{0, 1}}, new int[][]{{2, 1}})));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<int> shortestAlternatingPaths(int n, vector<vector<int>>& redEdges, vector<vector<int>>& blueEdges) {
    vector<vector<int>> graph[2];
    graph[0].assign(n, {});
    graph[1].assign(n, {});
    for (auto& e : redEdges) graph[0][e[0]].push_back(e[1]);
    for (auto& e : blueEdges) graph[1][e[0]].push_back(e[1]);

    vector<int> dist(n, -1);
    dist[0] = 0;
    vector<vector<bool>> visited(n, vector<bool>(2, false));
    visited[0][0] = true;
    visited[0][1] = true;
    queue<tuple<int,int,int>> q;
    q.push({0, 0, 0});
    q.push({0, 1, 0});

    while (!q.empty()) {
        auto [node, color, d] = q.front(); q.pop();
        int nextColor = 1 - color;
        for (int nb : graph[nextColor][node]) {
            if (!visited[nb][nextColor]) {
                visited[nb][nextColor] = true;
                if (dist[nb] == -1) dist[nb] = d + 1;
                q.push({nb, nextColor, d + 1});
            }
        }
    }
    return dist;
}

int main() {
    vector<vector<int>> red1 = {{0, 1}};
    vector<vector<int>> blue1 = {{1, 2}};
    for (int x : shortestAlternatingPaths(3, red1, blue1)) cout << x << " ";
    cout << endl;
    vector<vector<int>> red2 = {{0, 1}};
    vector<vector<int>> blue2 = {{2, 1}};
    for (int x : shortestAlternatingPaths(3, red2, blue2)) cout << x << " ";
    cout << endl;
    return 0;
}
```

---

## 7. Analyze the Brute Force

| Metric | Value | Why |
|---|---|---|
| Time | O(n + E) | Each (node, color) state is visited once, E is total edges |
| Space | O(n + E) | Two adjacency lists plus the visited/queue structures |

> **Note**
> 
> This version is already asymptotically optimal; the "optimization" below is a cleaner, layer-by-layer BFS that makes the distance tracking implicit rather than storing it in each queue entry.

---

## 8. Optimize the Solution

Process the BFS queue one full layer at a time. The layer index directly gives the distance, so no per-state distance value needs to be stored or carried around. This keeps the same O(n + E) complexity but with a slightly leaner queue representation, matching the style used across the other BFS problems in this category.

- Build two adjacency lists, graph[0] from red edges and graph[1] from blue edges.
- Seed the queue with (0, 0) and (0, 1), both marked visited, representing that node 0 can start with either color.
- Each BFS layer, expand every current state through the graph matching its required color, marking newly visited (node, color) pairs and recording the first-seen answer for each node.

---

## 9. Optimized Solution

**python**

```python
from collections import deque


def shortest_alternating_paths(n, red_edges, blue_edges):
    graph = [[[] for _ in range(n)], [[] for _ in range(n)]]
    for u, v in red_edges:
        graph[0][u].append(v)
    for u, v in blue_edges:
        graph[1][u].append(v)

    dist = [-1] * n
    dist[0] = 0
    visited = [[False, False] for _ in range(n)]
    visited[0][0] = True
    visited[0][1] = True
    queue = deque([(0, 0), (0, 1)])
    steps = 0

    while queue:
        steps += 1
        for _ in range(len(queue)):
            node, color = queue.popleft()
            for nb in graph[color][node]:
                if not visited[nb][color]:
                    visited[nb][color] = True
                    if dist[nb] == -1:
                        dist[nb] = steps
                    queue.append((nb, 1 - color))

    return dist


if __name__ == "__main__":
    print(shortest_alternating_paths(3, [[0, 1]], [[1, 2]]))
    print(shortest_alternating_paths(3, [[0, 1]], [[2, 1]]))
```

**java**

```java
import java.util.*;

public class Main {
    static int[] shortestAlternatingPaths(int n, int[][] redEdges, int[][] blueEdges) {
        List<List<Integer>>[] graph = new List[2];
        graph[0] = new ArrayList<>();
        graph[1] = new ArrayList<>();
        for (int i = 0; i < n; i++) {
            graph[0].add(new ArrayList<>());
            graph[1].add(new ArrayList<>());
        }
        for (int[] e : redEdges) graph[0].get(e[0]).add(e[1]);
        for (int[] e : blueEdges) graph[1].get(e[0]).add(e[1]);

        int[] dist = new int[n];
        Arrays.fill(dist, -1);
        dist[0] = 0;
        boolean[][] visited = new boolean[n][2];
        visited[0][0] = true;
        visited[0][1] = true;
        Queue<int[]> queue = new LinkedList<>();
        queue.add(new int[]{0, 0});
        queue.add(new int[]{0, 1});
        int steps = 0;

        while (!queue.isEmpty()) {
            steps++;
            int size = queue.size();
            for (int i = 0; i < size; i++) {
                int[] cur = queue.poll();
                int node = cur[0], color = cur[1];
                for (int nb : graph[color].get(node)) {
                    if (!visited[nb][color]) {
                        visited[nb][color] = true;
                        if (dist[nb] == -1) dist[nb] = steps;
                        queue.add(new int[]{nb, 1 - color});
                    }
                }
            }
        }
        return dist;
    }

    public static void main(String[] args) {
        System.out.println(Arrays.toString(shortestAlternatingPaths(3, new int[][]{{0, 1}}, new int[][]{{1, 2}})));
        System.out.println(Arrays.toString(shortestAlternatingPaths(3, new int[][]{{0, 1}}, new int[][]{{2, 1}})));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<int> shortestAlternatingPaths(int n, vector<vector<int>>& redEdges, vector<vector<int>>& blueEdges) {
    vector<vector<int>> graph[2];
    graph[0].assign(n, {});
    graph[1].assign(n, {});
    for (auto& e : redEdges) graph[0][e[0]].push_back(e[1]);
    for (auto& e : blueEdges) graph[1][e[0]].push_back(e[1]);

    vector<int> dist(n, -1);
    dist[0] = 0;
    vector<vector<bool>> visited(n, vector<bool>(2, false));
    visited[0][0] = true;
    visited[0][1] = true;
    queue<pair<int,int>> q;
    q.push({0, 0});
    q.push({0, 1});
    int steps = 0;

    while (!q.empty()) {
        steps++;
        int size = q.size();
        for (int i = 0; i < size; i++) {
            auto [node, color] = q.front(); q.pop();
            for (int nb : graph[color][node]) {
                if (!visited[nb][color]) {
                    visited[nb][color] = true;
                    if (dist[nb] == -1) dist[nb] = steps;
                    q.push({nb, 1 - color});
                }
            }
        }
    }
    return dist;
}

int main() {
    vector<vector<int>> red1 = {{0, 1}};
    vector<vector<int>> blue1 = {{1, 2}};
    for (int x : shortestAlternatingPaths(3, red1, blue1)) cout << x << " ";
    cout << endl;
    vector<vector<int>> red2 = {{0, 1}};
    vector<vector<int>> blue2 = {{2, 1}};
    for (int x : shortestAlternatingPaths(3, red2, blue2)) cout << x << " ";
    cout << endl;
    return 0;
}
```

---

## 10. Complexity Comparison

| Approach | Time | Space |
|---|---|---|
| Brute Force, hash-map distance tracking | O(n + E) | O(n + E) |
| Optimized, layer-by-layer BFS | O(n + E) | O(n + E) |

---

## 11. Key Takeaways

- A "must alternate" constraint on edge properties is handled by folding that property into the BFS state, not by post-filtering paths.
- A single node can have multiple valid BFS states (one per required next color), and each needs its own visited tracking.
- Seeding BFS with all valid starting states (here, both possible first colors) handles the "first edge is free" rule cleanly.

---

## 12. Final Summary

Shortest Path with Alternating Colors is solved with BFS over (node, required next color) states, seeded from node 0 with both possible starting colors. Each node's answer is recorded the first time it is reached in any color state, since BFS explores strictly in order of increasing distance, giving an O(n + E) solution.

---

# Practice in the code editor

## Problem

You are given an integer n, the number of nodes in a directed graph where the nodes are labeled from 0 to n - 1. Each edge is red or blue in this graph, and there could be self-edges and parallel edges.

You are given two arrays redEdges and blueEdges where:
- redEdges[i] = [ai, bi] indicates that there is a directed red edge from node ai to node bi in the graph, and
- blueEdges[j] = [uj, vj] indicates that there is a directed blue edge from node uj to node vj in the graph.

Return an array answer of length n, where each answer[x] is the length of the shortest path from node 0 to node x such that the edge colors alternate along the path, or -1 if such a path does not exist.

The length of a path is its number of edges. The first edge of a path may be either red or blue, and after that every edge must have a different color from the edge before it. answer[0] is always 0, because the empty path already reaches node 0.

Input format: The first line contains two integers n and r, where r is the number of red edges. Each of the next r lines contains a red edge as two integers a b (an edge from a to b). The next line contains an integer b, the number of blue edges, followed by b lines each containing a blue edge as two integers u v.

Output format: Print n integers answer[0], answer[1], ..., answer[n - 1] on one line, separated by single spaces.

## Examples

**Example 1**

```
Input:  n = 3, redEdges = [[0,1]], blueEdges = [[1,2]]
Output: [0,1,2]
```

Node 0 is reached with no edges. Node 1 is reached by the red edge 0 -> 1. Node 2 is reached by following that with the blue edge 1 -> 2, and the colors alternate, so its distance is 2.
**Example 2**

```
Input:  n = 3, redEdges = [[0,1]], blueEdges = [[2,1]]
Output: [0,1,-1]
```

Node 1 is reached by the red edge 0 -> 1. No edge leads into node 2, so it cannot be reached and its answer is -1.

## Constraints

- `1 <= n <= 100`
- `0 <= redEdges.length, blueEdges.length <= 400`
- `redEdges[i].length == blueEdges[j].length == 2`
- `0 <= ai, bi, uj, vj < n`

## Hints

<details><summary>Hint 1</summary>

Build two separate adjacency lists, one for red edges and one for blue edges.

</details>

<details><summary>Hint 2</summary>

Track BFS state as (node, color required next), not just node, since the same node can be reached differently by each color.

</details>

<details><summary>Hint 3</summary>

Seed BFS with both (0, red) and (0, blue), since the very first edge on a path can be either color.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n, r, b;
    cin >> n >> r;
    vector<pair<int,int>> redEdges(r);
    for (int i = 0; i < r; i++) cin >> redEdges[i].first >> redEdges[i].second;
    cin >> b;
    vector<pair<int,int>> blueEdges(b);
    for (int i = 0; i < b; i++) cin >> blueEdges[i].first >> blueEdges[i].second;

    // Write your solution here.
    // BFS with state (node, color required next), seeded from (0, red)
    // and (0, blue). Print the n shortest alternating distances from
    // node 0, space separated (-1 if a node is unreachable).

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
        int r = sc.nextInt();
        int[][] redEdges = new int[r][2];
        for (int i = 0; i < r; i++) { redEdges[i][0] = sc.nextInt(); redEdges[i][1] = sc.nextInt(); }
        int b = sc.nextInt();
        int[][] blueEdges = new int[b][2];
        for (int i = 0; i < b; i++) { blueEdges[i][0] = sc.nextInt(); blueEdges[i][1] = sc.nextInt(); }

        // Write your solution here.
        // BFS with state (node, color required next), seeded from (0, red)
        // and (0, blue). Print the n shortest alternating distances from
        // node 0, space separated (-1 if a node is unreachable).
    }
}

```

**python**

```python
def main():
    n, r = map(int, input().split())
    red_edges = [list(map(int, input().split())) for _ in range(r)]
    b = int(input())
    blue_edges = [list(map(int, input().split())) for _ in range(b)]

    # Write your solution here.
    # BFS with state (node, color required next), seeded from (0, red)
    # and (0, blue). Print the n shortest alternating distances from
    # node 0, space separated (-1 if a node is unreachable).


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
let idx = 0;
const [n, r] = data[idx++].split(' ').map(Number);
const redEdges = [];
for (let i = 0; i < r; i++) redEdges.push(data[idx++].split(' ').map(Number));
const b = parseInt(data[idx++]);
const blueEdges = [];
for (let i = 0; i < b; i++) blueEdges.push(data[idx++].split(' ').map(Number));

// Write your solution here.
// BFS with state (node, color required next), seeded from (0, red)
// and (0, blue). Print the n shortest alternating distances from
// node 0, space separated (-1 if a node is unreachable).

```

## Sample test cases

**Test 1**

Input:

```
3 1
0 1
1
1 2
```

Expected output:

```
0 1 2
```
**Test 2**

Input:

```
3 1
0 1
1
2 1
```

Expected output:

```
0 1 -1
```

