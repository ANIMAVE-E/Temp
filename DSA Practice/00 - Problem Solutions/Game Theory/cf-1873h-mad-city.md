# Mad City

Difficulty: **Intermediate** · Level 3 · 16 min read · Tags: Graphs, Game Theory, BFS, Trees, Codeforces · Category: Game Theory

> A pursuit and evasion game on a unicyclic graph, solved by racing distances to the one cycle instead of searching a huge state space.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1873h-mad-city  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1873h-mad-city

## Problem Statement

## Problem Statement

Marcel and Valeriu live in a city with n buildings and n two way roads. Marcel starts at building a, Valeriu starts at building b. Every round, both of them pick a move at the same time. A move is either staying put or walking to a directly connected building.

Valeriu is clever. Before he commits to his own move, he already knows exactly where Marcel is about to go. He uses that knowledge to pick his own destination.

Marcel catches Valeriu if, after the move, they land on the same building, or if they cross paths on the same road while walking in opposite directions. Decide whether Valeriu can dodge Marcel forever, assuming both play as well as possible.

| Constraint | Value |
|---|---|
| Number of buildings n | 3 to 2 times 10^5 |
| Number of roads | exactly n |
| Sum of n over all test cases | up to 2 times 10^5 |
| Starting positions a, b | 1 to n |

> **Key structural fact**
> 
> n buildings connected by exactly n roads means the city is not a tree. It has exactly one extra road, which creates exactly one cycle. Every other building sits on a tree branch hanging off that cycle.

## Pattern Detection

## Pattern Detection

The phrase to notice is n buildings and n roads, with the graph guaranteed connected. A connected graph with the same number of edges as vertices always has exactly one cycle. Everything else is a tree glued onto that cycle at one point each. This shape is called a unicyclic graph.

The second thing to notice is the move order. Marcel commits first, Valeriu reacts with full knowledge, and they arrive at the same time. This is a pursuit and evasion game, but with the evader given a strong information edge, since he always gets the last word before the round resolves.

![Cycle versus branch structure of a unicyclic graph](../images/cf-1873h-mad-city/1786259904625-670694525.png)

*A unicyclic graph splits cleanly into the cycle and the branches hanging off it.*

- n vertices and n edges plus connectivity signals a unicyclic graph, find the one cycle first.
- Simultaneous moves where one side reacts with full knowledge is a pursuit and evasion pattern.
- A cycle of any length gives the evader room to keep rotating, a dead end tree branch does not.

> 💡 **Think about it**
> 
> On an open loop you can always turn either way. On a dead end branch, once someone blocks the only way out, you are stuck. Which of Marcel and Valeriu benefits more from being near the cycle instead of deep in a branch?

## Understand the Problem

## Understand the Problem

Picture the city as one cycle with trees hanging off some of its vertices. Marcel wants to end a round standing on Valeriu, or crossing him on a road. Valeriu wants to avoid that forever.

![Marcel and Valeriu on a small unicyclic graph](../images/cf-1873h-mad-city/1786259907282-427224347.png)

*Marcel starts on the cycle, Valeriu starts a couple of steps down a branch.*

Every vertex not on the cycle belongs to exactly one branch, and that branch touches the cycle at exactly one vertex, call it the entry point of that branch. The distance from a vertex to its own entry point tells you how deep in the branch it sits. A vertex on the cycle itself is its own entry point, at depth zero.

- If Valeriu is stuck deep in a branch and Marcel can reach the mouth of that branch quickly, Marcel can seal the exit and hunt him down inside the dead end tree.
- If Valeriu can always reach the open cycle before Marcel seals him in, he can rotate around the loop forever and never get cornered.

> **Note**
> 
> The output is just YES or NO per test case. YES means Valeriu escapes forever, NO means Marcel eventually catches him.

## Understand with Examples

## Understand with Examples

### Example 1: a pure triangle

Three buildings, three roads, forming a triangle. Marcel starts at building 2, Valeriu starts at building 1. There is no branch here, only the cycle.

![Valeriu mirroring Marcel around a triangle](../images/cf-1873h-mad-city/1786259909232-141759154.png)

*Valeriu always steps in the same rotational direction Marcel just took, keeping a constant gap of one building forever.*

Marcel moves from 2 to 1. Valeriu cannot stay at 1, that is the same building. He cannot move to 2, that road is the one Marcel is currently crossing in the opposite direction. His only safe move is to 3. On the next round the same shape repeats with the labels rotated. The gap of one building never closes. Answer is YES.

### Example 2: a triangle with an extra building

Buildings 1, 2, 3 form a triangle, and building 4 is a dead end attached directly to building 1. Marcel starts at building 1, Valeriu starts at building 4.

![Marcel sealing off a one step dead end](../images/cf-1873h-mad-city/1786259910998-296236554.png)

*Valeriu is on a dead end one step from Marcel, and every reply lands on Marcel or crosses his road.*

Marcel moves straight to building 4. Valeriu's only neighbor is building 1. Staying at 4 means sharing a building with Marcel. Moving to 1 means crossing the exact road Marcel is using, in the other direction. Both options end the game for Valeriu. Answer is NO.

> **Note**
> 
> Compare the two examples. In the first, Valeriu starts on the open cycle. In the second, he starts one step off it, and Marcel is already standing right at the mouth of that branch. The distance between Marcel and the branch mouth, versus how deep Valeriu is in that branch, decides everything.

## How Should We Think?

## How Should We Think?

Start from the two clean extremes we just saw. On a bare cycle, Valeriu always wins, no matter the length or the starting gap, since he can rotate to keep pace with Marcel in either direction. On a bare dead end branch where Marcel already stands at the mouth, Valeriu loses quickly, since a tree has no loop to rotate around.

A general unicyclic graph mixes both shapes. Valeriu's safety depends on whether he can reach the open cycle before Marcel can plug the branch he is standing in.

- For Valeriu's current position b, find its entry point onto the cycle, and how deep b sits below that entry point. Call that depth db.
- If Marcel can reach that same entry point in at most db moves, he arrives at or before Valeriu no matter which way Valeriu tries to climb out, and can hunt him down inside the branch.
- If Marcel needs strictly more than db moves to reach that entry point, Valeriu climbs out first and reaches the safety of the open cycle, where he escapes forever.

> 💡 **Think about it**
> 
> This turns a game with many rounds of back and forth into a single race: the distance from Marcel to Valeriu's branch mouth, against Valeriu's own depth in that branch. Try it on the two examples above. Does the race match the YES and NO answers we already worked out by hand?

![The distance race that decides the winner](../images/cf-1873h-mad-city/1786259912713-834189914.png)

*Marcel races to Valeriu's branch mouth, Valeriu races to the same spot from inside the branch.*

## Brute Force Solution

## Brute Force Solution

Forget the shortcut for a moment and solve the game directly. A state is a pair of positions, Marcel's spot and Valeriu's spot. A state where both share the same spot is already a capture, mark it as a Marcel win.

![Backward propagation over the state graph](../images/cf-1873h-mad-city/1786259915145-677230881.png)

*Win status is propagated backward from captured states through every possible pair of moves.*

- For every other state, Marcel wins that state if there exists some move of his such that, for every reply Valeriu could make without being caught immediately, the resulting new state is also a Marcel win.
- Otherwise Valeriu wins that state, since he has at least one reply that keeps the game alive forever, or loops back into a state that is still a Valeriu win.
- Compute this by repeatedly scanning all states and updating their status until nothing changes anymore, a fixed point.

**python**

```python
def marcel_wins_state(m, v, adj, win):
    for mp in [m] + adj[m]:
        beats_every_reply = True
        for vp in [v] + adj[v]:
            if vp == mp:
                continue
            if vp == m and mp == v:
                continue  # crossing on the same road
            if not win.get((mp, vp), False):
                beats_every_reply = False
                break
        if beats_every_reply:
            return True
    return False
```

Run this update rule over every state again and again until the win table stops changing. Whatever it settles on for state (a, b) is the true answer for that test case.

## Analyze the Brute Force

## Analyze the Brute Force

There are up to n times n states, one for every pair of positions. Updating one state costs work proportional to the degrees of both m and v, since we check every move of Marcel against every reply of Valeriu.

Worse, a single scan is not enough. A state can only be marked a Marcel win once its successor states are already known to be Marcel wins, so information has to ripple backward through the state graph. In the worst case that takes on the order of n rounds of scanning before the table stabilizes.

| Piece of the cost | Size |
|---|---|
| Number of states | up to n squared |
| Work per state per scan | up to the sum of both degrees |
| Scans until the table stabilizes | up to n |
| Total work | up to roughly n to the fourth power |

> **Why this fails at scale**
> 
> With n up to 2 times 10^5, even n squared states is already far too many to store, let alone scan repeatedly. This approach is only useful for checking correctness on tiny graphs, exactly what we used it for while deriving the real rule.

## Optimize the Solution

## Optimize the Solution

Drop the state graph entirely and use the race idea from earlier. Every vertex has exactly one entry point onto the cycle, since the graph is unicyclic. Once we know, for Valeriu's starting vertex b, its entry point and its depth db below that entry point, the whole game collapses into one distance comparison.

- Find the cycle. A vertex with degree one can never be part of the cycle, since the cycle only touches degree two or higher there. Repeatedly strip away degree one vertices, updating the degree of their neighbor, and whatever survives is exactly the cycle.
- Run one multi source breadth first search that starts from every cycle vertex at once, at distance zero. This labels every vertex with two things: the distance down to its entry point, and which cycle vertex that entry point is.
- Run one ordinary breadth first search from Marcel's starting vertex a, over the whole graph.
- Look up the entry point of b, call it eb, and Valeriu's depth db. Marcel wins if his distance to eb is at most db, otherwise Valeriu escapes forever.

![The four step optimized algorithm](../images/cf-1873h-mad-city/1786259917036-75323546.png)

*Strip leaves to expose the cycle, label every vertex with its entry point, then run one race.*

> **Note**
> 
> When a equals b, Valeriu is already caught before the game even starts, since they share a building. The same distance formula handles this automatically: the distance from a vertex to its own entry point equals its own depth, so the race is always a tie in Marcel's favor.

## Optimized Solution

## Optimized Solution

Three breadth first passes, each linear in the size of the graph, plus the leaf stripping pass which is also linear. No repeated scanning, no state graph.

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int t;
    scanf("%d", &t);
    while (t--) {
        int n, a, b;
        scanf("%d %d %d", &n, &a, &b);
        vector<vector<int>> adj(n + 1);
        vector<int> deg(n + 1, 0);
        for (int i = 0; i < n; i++) {
            int u, v;
            scanf("%d %d", &u, &v);
            adj[u].push_back(v);
            adj[v].push_back(u);
            deg[u]++;
            deg[v]++;
        }

        vector<int> curDeg = deg;
        vector<bool> removed(n + 1, false);
        queue<int> q;
        for (int v = 1; v <= n; v++)
            if (curDeg[v] == 1) q.push(v);
        while (!q.empty()) {
            int u = q.front(); q.pop();
            removed[u] = true;
            for (int w : adj[u]) {
                if (!removed[w]) {
                    curDeg[w]--;
                    if (curDeg[w] == 1) q.push(w);
                }
            }
        }

        vector<int> distCyc(n + 1, -1), entry(n + 1, 0);
        queue<int> q2;
        for (int v = 1; v <= n; v++) {
            if (!removed[v]) {
                distCyc[v] = 0;
                entry[v] = v;
                q2.push(v);
            }
        }
        while (!q2.empty()) {
            int u = q2.front(); q2.pop();
            for (int w : adj[u]) {
                if (distCyc[w] == -1) {
                    distCyc[w] = distCyc[u] + 1;
                    entry[w] = entry[u];
                    q2.push(w);
                }
            }
        }

        vector<int> distA(n + 1, -1);
        distA[a] = 0;
        queue<int> q3;
        q3.push(a);
        while (!q3.empty()) {
            int u = q3.front(); q3.pop();
            for (int w : adj[u]) {
                if (distA[w] == -1) {
                    distA[w] = distA[u] + 1;
                    q3.push(w);
                }
            }
        }

        int eb = entry[b], db = distCyc[b];
        bool marcelWins = distA[eb] <= db;
        printf(marcelWins ? "NO\n" : "YES\n");
    }
    return 0;
}
```

**java**

```java
import java.util.*;
import java.io.*;

public class Main {
    public static void main(String[] args) throws IOException {
        BufferedReader br = new BufferedReader(new InputStreamReader(System.in));
        int t = Integer.parseInt(br.readLine().trim());
        StringBuilder sb = new StringBuilder();
        while (t-- > 0) {
            StringTokenizer st = new StringTokenizer(br.readLine());
            int n = Integer.parseInt(st.nextToken());
            int a = Integer.parseInt(st.nextToken());
            int b = Integer.parseInt(st.nextToken());
            List<List<Integer>> adj = new ArrayList<>();
            for (int i = 0; i <= n; i++) adj.add(new ArrayList<>());
            int[] deg = new int[n + 1];
            for (int i = 0; i < n; i++) {
                st = new StringTokenizer(br.readLine());
                int u = Integer.parseInt(st.nextToken());
                int v = Integer.parseInt(st.nextToken());
                adj.get(u).add(v);
                adj.get(v).add(u);
                deg[u]++;
                deg[v]++;
            }

            int[] curDeg = deg.clone();
            boolean[] removed = new boolean[n + 1];
            ArrayDeque<Integer> q = new ArrayDeque<>();
            for (int v = 1; v <= n; v++) if (curDeg[v] == 1) q.add(v);
            while (!q.isEmpty()) {
                int u = q.poll();
                removed[u] = true;
                for (int w : adj.get(u)) {
                    if (!removed[w]) {
                        curDeg[w]--;
                        if (curDeg[w] == 1) q.add(w);
                    }
                }
            }

            int[] distCyc = new int[n + 1];
            int[] entry = new int[n + 1];
            Arrays.fill(distCyc, -1);
            ArrayDeque<Integer> q2 = new ArrayDeque<>();
            for (int v = 1; v <= n; v++) {
                if (!removed[v]) {
                    distCyc[v] = 0;
                    entry[v] = v;
                    q2.add(v);
                }
            }
            while (!q2.isEmpty()) {
                int u = q2.poll();
                for (int w : adj.get(u)) {
                    if (distCyc[w] == -1) {
                        distCyc[w] = distCyc[u] + 1;
                        entry[w] = entry[u];
                        q2.add(w);
                    }
                }
            }

            int[] distA = new int[n + 1];
            Arrays.fill(distA, -1);
            distA[a] = 0;
            ArrayDeque<Integer> q3 = new ArrayDeque<>();
            q3.add(a);
            while (!q3.isEmpty()) {
                int u = q3.poll();
                for (int w : adj.get(u)) {
                    if (distA[w] == -1) {
                        distA[w] = distA[u] + 1;
                        q3.add(w);
                    }
                }
            }

            int eb = entry[b], db = distCyc[b];
            boolean marcelWins = distA[eb] <= db;
            sb.append(marcelWins ? "NO" : "YES").append("\n");
        }
        System.out.print(sb);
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
    t = int(data[idx]); idx += 1
    out = []
    for _ in range(t):
        n, a, b = int(data[idx]), int(data[idx+1]), int(data[idx+2])
        idx += 3
        adj = [[] for _ in range(n + 1)]
        deg = [0] * (n + 1)
        for _ in range(n):
            u, v = int(data[idx]), int(data[idx+1])
            idx += 2
            adj[u].append(v)
            adj[v].append(u)
            deg[u] += 1
            deg[v] += 1

        cur_deg = deg[:]
        removed = [False] * (n + 1)
        q = deque(v for v in range(1, n + 1) if cur_deg[v] == 1)
        while q:
            u = q.popleft()
            removed[u] = True
            for w in adj[u]:
                if not removed[w]:
                    cur_deg[w] -= 1
                    if cur_deg[w] == 1:
                        q.append(w)

        dist_cyc = [-1] * (n + 1)
        entry = [0] * (n + 1)
        q2 = deque()
        for v in range(1, n + 1):
            if not removed[v]:
                dist_cyc[v] = 0
                entry[v] = v
                q2.append(v)
        while q2:
            u = q2.popleft()
            for w in adj[u]:
                if dist_cyc[w] == -1:
                    dist_cyc[w] = dist_cyc[u] + 1
                    entry[w] = entry[u]
                    q2.append(w)

        dist_a = [-1] * (n + 1)
        dist_a[a] = 0
        q3 = deque([a])
        while q3:
            u = q3.popleft()
            for w in adj[u]:
                if dist_a[w] == -1:
                    dist_a[w] = dist_a[u] + 1
                    q3.append(w)

        eb, db = entry[b], dist_cyc[b]
        marcel_wins = dist_a[eb] <= db
        out.append("NO" if marcel_wins else "YES")

    print("\n".join(out))

main()
```

Every step is a plain breadth first search or a leaf stripping pass, each touching every vertex and edge once. The final answer is a single comparison between two integers.

## Further Optimization (If Possible)

## Further Optimization (If Possible)

The optimized solution already touches every vertex and edge a constant number of times, so it cannot get better than linear in the graph size, and the input itself has to be read in linear time regardless.

One real simplification is available though. Since each test case only ever asks about a single pair a and b, we do not need entry points and depths for every vertex in the graph. We only need them for b specifically.

- The leaf stripping pass naturally tells you, for each stripped vertex, which neighbor removed it last, which acts as a parent pointer toward the cycle.
- Walk from b upward through those parent pointers until landing on a surviving cycle vertex. That walk directly gives db and eb, using only work proportional to Valeriu's depth, not the whole graph.
- The pass from Marcel's side still needs one full breadth first search, since Marcel could be anywhere in the graph relative to eb.

> **Note**
> 
> This trims constant factors and a bit of memory, but the overall time complexity stays linear in n. For n up to 2 times 10^5 total, the straightforward three pass version is already comfortably fast, so this refinement is a nice to have rather than a necessity.

## Complexity Comparison

## Complexity Comparison

| Approach | Time | Space | Works for n up to 2 times 10^5? |
|---|---|---|---|
| Brute force state game | roughly n to the fourth power | n squared | No, far too slow and too much memory |
| Optimized cycle plus breadth first search | linear in n, so O(n) per test case | linear in n, so O(n) | Yes, comfortably |

The jump comes entirely from replacing a game played out move by move over a huge state space with a single structural fact about unicyclic graphs: every vertex has one entry point onto the one cycle, and the whole outcome depends on a single race to that point.

## Key Takeaways

## Key Takeaways

- n vertices and n edges in a connected graph always means exactly one cycle, with trees hanging off it. Recognize this shape immediately.
- A pure cycle is always safe for a reactive evader, since he can rotate to match either direction the pursuer picks.
- A tree branch is a dead end. Once the pursuer can seal its mouth before the evader escapes, the evader is doomed inside it.
- Multi source breadth first search is the natural tool whenever you need, for every vertex, the closest member of some special set, here the cycle, plus which member that was.
- A game that looks like it needs full game tree search sometimes collapses into a single distance comparison once you find the right structural invariant. Always look for that shortcut before committing to a heavy state search.

## Final Summary

## Final Summary

The city is a unicyclic graph, one cycle with trees attached. Valeriu survives forever exactly when he can reach the open cycle before Marcel can plug the branch he is standing in. That reduces to comparing Marcel's distance to Valeriu's branch mouth against Valeriu's own depth inside that branch.

Find the cycle by stripping leaves, label every vertex with its entry point and depth using one multi source breadth first search, then run one more breadth first search from Marcel. Compare two numbers and print the answer. The whole solution runs in time linear in the size of the graph.

---

The lesson worth carrying forward is that games with many rounds do not always need a full game tree. Look for the geometry of the board first, here the split between a safe loop and dead end branches, since it can turn a search over an enormous state space into a handful of breadth first searches.

---

# Practice in the code editor

## Problem

Marcel and Valeriu are in the mad city, which is represented by n buildings with n two way roads between them. The buildings are numbered from 1 to n. It is guaranteed that any pair of buildings is connected by some path and that there is at most one road between any pair of buildings, so the city graph is connected and contains exactly one cycle.

Marcel and Valeriu start at buildings a and b respectively. Marcel wants to catch Valeriu, in other words, to be in the same building as him or to meet him on the same road.

During each move, each of them chooses either to go to a building adjacent to their current one or to stay in the same building. Because Valeriu knows Marcel so well, Valeriu can predict where Marcel will go in the next move, and he can use this information to choose his own move. They start and end each move at the same time.

Assuming both players play optimally, answer whether Valeriu has a strategy to escape Marcel indefinitely. If a = b, Marcel has already caught Valeriu.

Input format: The first line contains an integer t, the number of test cases. Each test case starts with a line containing three integers n, a and b: the number of buildings, Marcel's starting building and Valeriu's starting building. Each of the next n lines contains two integers u_i and v_i, meaning there is a road between buildings u_i and v_i.

Output format: For each test case print one line: YES if Valeriu can escape Marcel forever, or NO otherwise.

## Examples

**Example 1**

```
Input:  n = 3, a = 2, b = 2, roads = [[1, 2], [2, 3], [3, 1]]
Output: NO
```

Marcel and Valeriu start in the same building, so Valeriu is caught immediately. The answer is NO.
**Example 2**

```
Input:  n = 5, a = 1, b = 3, roads = [[1, 2], [2, 3], [3, 4], [4, 5], [5, 1]]
Output: YES
```

The whole city is the cycle 1 - 2 - 3 - 4 - 5 - 1 and Valeriu already stands on it. Whatever Marcel does, Valeriu sees his move and steps along the cycle away from him, so the distance between them never shrinks to 0. The answer is YES.
**Example 3**

```
Input:  n = 6, a = 5, b = 6, roads = [[1, 2], [2, 3], [3, 4], [4, 1], [1, 5], [1, 6]]
Output: NO
```

The cycle is 1 - 2 - 3 - 4 - 1, and buildings 5 and 6 hang off building 1. Valeriu at 6 can only reach the cycle through building 1, and Marcel at 5 is just as close to building 1. Marcel goes to 1 and waits there, so Valeriu is trapped and eventually caught. The answer is NO.

## Constraints

- `1 <= t <= 1000`
- `3 <= n <= 2 * 10^5`
- `1 <= a, b <= n`
- `1 <= u_i, v_i <= n, u_i != v_i`
- `There is at most one road between any pair of buildings, and the city is connected.`
- `The sum of n over all test cases does not exceed 2 * 10^5.`

## Hints

<details><summary>Hint 1</summary>

A connected graph with as many edges as vertices has exactly one cycle. Everything else hangs off it as a tree.

</details>

<details><summary>Hint 2</summary>

On a bare cycle, Valeriu can always keep pace with Marcel by rotating the same direction Marcel just moved.

</details>

<details><summary>Hint 3</summary>

For Valeriu's vertex, find the closest cycle vertex, call it his entry point, and his distance to it.

</details>

<details><summary>Hint 4</summary>

Compare Marcel's distance to that same entry point against Valeriu's distance to it. Whoever gets there first, or ties, controls whether the branch stays open.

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
        int n, a, b;
        cin >> n >> a >> b;
        vector<pair<int,int>> roads(n);
        for (int i = 0; i < n; i++) {
            cin >> roads[i].first >> roads[i].second;
        }
        // TODO: build the graph, find the one cycle, then decide
        // whether Valeriu can escape Marcel forever.
        cout << "YES" << "\n";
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
        StringBuilder sb = new StringBuilder();
        while (t-- > 0) {
            int n = sc.nextInt(), a = sc.nextInt(), b = sc.nextInt();
            int[][] roads = new int[n][2];
            for (int i = 0; i < n; i++) {
                roads[i][0] = sc.nextInt();
                roads[i][1] = sc.nextInt();
            }
            // TODO: build the graph, find the one cycle, then decide
            // whether Valeriu can escape Marcel forever.
            sb.append("YES").append("\n");
        }
        System.out.print(sb);
    }
}

```

**python**

```python
import sys

def main():
    data = sys.stdin.read().split()
    idx = 0
    t = int(data[idx]); idx += 1
    out = []
    for _ in range(t):
        n, a, b = int(data[idx]), int(data[idx+1]), int(data[idx+2])
        idx += 3
        roads = []
        for _ in range(n):
            u, v = int(data[idx]), int(data[idx+1])
            idx += 2
            roads.append((u, v))
        # TODO: build the graph, find the one cycle, then decide
        # whether Valeriu can escape Marcel forever.
        out.append("YES")
    print("\n".join(out))

main()

```

**javascript**

```javascript
const lines = require("fs").readFileSync("/dev/stdin", "utf8").split(/\s+/).map(Number);
let idx = 0;
const t = lines[idx++];
const out = [];
for (let tc = 0; tc < t; tc++) {
  const n = lines[idx++], a = lines[idx++], b = lines[idx++];
  const roads = [];
  for (let i = 0; i < n; i++) {
    roads.push([lines[idx++], lines[idx++]]);
  }
  // TODO: build the graph, find the one cycle, then decide
  // whether Valeriu can escape Marcel forever.
  out.push("YES");
}
console.log(out.join("\n"));

```

## Sample test cases

**Test 1**

Input:

```
6
3 2 1
2 1
3 2
1 3
4 1 4
1 4
1 2
1 3
2 3
4 1 2
1 2
2 3
2 4
3 4
7 1 1
4 1
2 1
5 3
4 6
4 2
7 5
3 4
8 5 3
8 3
5 1
2 6
6 8
1 2
4 8
5 7
6 7
10 6 1
1 2
4 3
5 8
7 8
10 4
1 9
2 4
8 1
6 2
3 1
```

Expected output:

```
YES
NO
YES
NO
NO
YES
```

