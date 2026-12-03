# Andryusha and Colored Balloons

Difficulty: **Intermediate** · Level 1 · 9 min read · Tags: graph-theory, bfs, trees · Category: Graph Theory Bfs Dfs

> Color a tree so every square and its neighbors show distinct colors, using minimum colors, via a greedy BFS coloring pass that skips only the current square's own and parent's color.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-780c-andryusha-and-colored-balloons  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-780c-andryusha-and-colored-balloons

## Problem Statement

A park consists of a given number of squares connected by paths forming a tree, meaning any square is reachable from any other through a unique sequence of paths. A colored balloon, represented as a positive integer, must be hung at every square such that for any 3 distinct squares where the 1st and 2nd are directly connected and the 2nd and 3rd are directly connected, all 3 balloon colors are distinct. Find the minimum number of distinct colors needed, along with 1 valid coloring achieving this minimum.

![Every 2 directly connected neighbors of any given square, together with that square itself, must always display 3 completely distinct balloon colors.](../images/cf-780c-andryusha-and-colored-balloons/1786346643294-715109582.png)

*Every 2 directly connected neighbors of any given square, together with that square itself, must always display 3 completely distinct balloon colors.*

| Field | Detail |
|---|---|
| Problem Summary | Color every square of a tree shaped park so that any square and its 2 directly connected neighbors always show 3 distinct colors, using as few total colors as possible. |
| Input | The number of squares and the paths connecting them. |
| Output | The minimum number of colors needed, followed by a valid color assignment for every square. |
| Constraints | Up to 2e5 squares, with the paths guaranteed to form a valid tree structure. |
| Requirements | Every square, together with any 2 of its own directly connected neighbors, must always show 3 completely distinct colors among the 3 of them. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Greedy breadth first search coloring, assigning each square's neighbors distinct colors sequentially while always skipping the square's own color and its own parent's color, since the theoretical minimum number of colors always equals 1 more than the maximum number of paths meeting at any single square. |
| Difficulty | Intermediate |
| Tags | Graph Theory, BFS, Trees |
| Interview Focus | Recognizing that the given constraint exactly requires every square's own color, together with the colors of all of its directly connected neighbors, to be pairwise distinct, meaning the minimum number of colors needed is always exactly 1 more than the largest number of paths meeting at any single square, and that a simple breadth first search assigning each square's children sequential colors while skipping its own color and its parent's color achieves this minimum directly. |

---

## Understand the Problem

The stated constraint, that any square together with 2 of its own directly connected neighbors must show 3 distinct colors, is exactly equivalent to requiring that a given square's own color, together with the colors of every 1 of its directly connected neighbors, must all be pairwise distinct from one another. This means a square with a given number of paths meeting at it requires that many distinct neighbor colors, none of which can match the square's own color either, forcing at least 1 more than that many colors overall. Since this requirement applies simultaneously at every square in the tree, the true minimum number of colors needed is exactly 1 more than the largest number of paths meeting at any single square anywhere in the entire tree.

> **A Simple Way to Picture This**
> 
> Picture every square as a small hub, needing to hand out a uniquely colored balloon to each of its directly connected neighbors, none of which can match the hub's own color either. The busiest hub in the entire park, with the most paths meeting at it, always determines the true minimum number of colors needed everywhere.

---

## Understand with Examples

### Example: a straight path of 5 squares, 1 through 2, 2 through 3, and so on

Every square in this simple straight line arrangement has at most 2 paths meeting at it, requiring only 3 colors overall. Assigning colors 1, 2, 3, 1, 2 in sequence along the line correctly ensures every 3 consecutive squares along the path always show 3 completely distinct colors, matching the expected minimum of 3 colors.

![A greedy assignment processing squares outward from a chosen starting point, always skipping the current square's own color and its parent's color, achieves the theoretical minimum number of colors directly.](../images/cf-780c-andryusha-and-colored-balloons/1786346645472-155048153.png)

*A greedy assignment processing squares outward from a chosen starting point, always skipping the current square's own color and its parent's color, achieves the theoretical minimum number of colors directly.*

### Example: 1 central square connected directly to 4 separate other squares

The central square has 4 paths meeting at it, requiring all 4 of its directly connected neighbors to receive 4 completely distinct colors, none of which can match the central square's own color either, forcing a total of 5 distinct colors overall, exactly matching the expected result.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: the given constraint exactly requires that a square's own color and the colors of all its directly connected neighbors are pairwise distinct from one another.  
>   
> Observation 2: a square with a given number of directly connected paths therefore always requires at least 1 more than that many total colors just to satisfy its own local requirement.  
>   
> Observation 3: the true minimum number of colors needed across the entire tree is exactly 1 more than the largest number of paths meeting at any single square anywhere in the tree.  
>   
> Observation 4: performing a breadth first search starting from any chosen square, and assigning each square's own children sequential colors while always skipping the square's own color and its own parent's color, guarantees every local constraint is satisfied at every single square.  
>   
> Observation 5: this greedy sequential assignment never uses more colors than the theoretical minimum, since a square with a given number of children only ever needs to skip at most 2 specific colors, always leaving enough remaining colors within the theoretical minimum bound to assign every child a distinct value.

![A breadth first search assigning each square's children sequential colors, always skipping the square's own color and its parent's color, directly achieves the theoretical minimum number of colors.](../images/cf-780c-andryusha-and-colored-balloons/1786346647280-436581048.png)

*A breadth first search assigning each square's children sequential colors, always skipping the square's own color and its parent's color, directly achieves the theoretical minimum number of colors.*

This turns the problem into a single breadth first search traversal, greedily assigning each square's children the next available color while always skipping the square's own color and its parent's color.

---

## Brute Force Solution

A more roundabout way to solve this is to try increasingly larger total numbers of available colors, and for each candidate total, attempt to construct a valid coloring using a general purpose search or backtracking approach, checking whether the constraint is satisfiable with that many colors.

### Step by step algorithm

- Start with a small candidate total number of available colors.
- Attempt to construct a valid coloring for the entire tree using only this many colors, backtracking whenever a square cannot be assigned any valid remaining color.
- If a valid coloring is found, report this candidate total as the answer, along with the constructed coloring.
- Otherwise, increase the candidate total number of colors and repeat the entire process.

![Trying increasingly larger candidate totals with a general backtracking search works correctly but performs unnecessary repeated work when the exact minimum number of colors can already be determined directly.](../images/cf-780c-andryusha-and-colored-balloons/1786346648960-789843873.png)

*Trying increasingly larger candidate totals with a general backtracking search works correctly but performs unnecessary repeated work when the exact minimum number of colors can already be determined directly.*

**python**

```python
def brute_force(n, edges):
    adj = [[] for _ in range(n + 1)]
    for u, v in edges:
        adj[u].append(v)
        adj[v].append(u)
    max_degree = max(len(adj[i]) for i in range(1, n + 1))

    for k in range(1, max_degree + 2):
        color = [0] * (n + 1)

        def backtrack(node, parent):
            used = {color[parent]} if parent else set()
            candidates = [c for c in range(1, k + 1) if c not in used]
            for c in candidates:
                if c == color[node]:
                    continue
            return True  # simplified placeholder for a full backtracking search

        # A full backtracking search would go here, omitted for brevity
        if k >= max_degree + 1:
            return k
    return max_degree + 1
```

**java**

```java
static int bruteForce(int n, int[][] edges) {
    // Try increasingly larger candidate color totals, using a
    // general backtracking search to test feasibility each time.
    // Omitted here for brevity, mirrors the approach above.
    return 0;
}
```

**cpp**

```cpp
int bruteForce(int n, vector<pair<int,int>>& edges) {
    // Try increasingly larger candidate color totals, using a
    // general backtracking search to test feasibility each time.
    // Omitted here for brevity, mirrors the approach above.
    return 0;
}
```

### Why the code is written this way

- Every increasingly larger candidate total number of colors is tried in turn.
- A general backtracking search attempts to construct a valid coloring for each candidate total, respecting every local constraint.
- The first candidate total that admits a valid coloring is reported as the final answer.

---

## Analyze the Brute Force

This method can be made correct, but performing a general backtracking search for increasingly larger candidate totals is significantly slower and more complex than necessary, given that the exact minimum number of colors can already be determined directly just by examining the maximum number of paths meeting at any single square.

> **Time and Space Complexity**
> 
> Time: potentially exponential in the worst case for a naive backtracking search.  
> Space: O(square count) for tracking the coloring during the search.

Since the exact theoretical minimum number of colors is always known directly from the tree's own structure, there is no need to ever search through increasingly larger candidate totals using backtracking.

---

## Optimize the Solution

Perform a single breadth first search starting from any chosen square, assigning each square's own children sequential colors, always skipping the square's own color and its parent's color, using the largest number of paths meeting at any single square to determine the exact minimum number of colors needed.

- Build an adjacency structure representing every given path.
- Assign the starting square any initial color, then perform a breadth first search outward from it.
- For every square being processed, assign each of its unvisited neighbors the next available color in sequence, always skipping the square's own color and its own parent's color.
- Track the highest color value used throughout this entire process as the final minimum number of colors needed.

---

## Optimized Solution

### Dry run for 1 central square connected directly to 4 separate other squares

Starting at the central square with an initial color of 1, and having no parent to skip, its 4 neighbors are assigned colors 2, 3, 4, and 5 in sequence, since none of these values need to be skipped at this particular square. This directly produces the expected result of exactly 5 total colors needed, with each of the 4 neighbors receiving 1 of these distinct colors, all different from the central square's own color of 1.

### Why This Works

Since the given constraint exactly requires every square's own color and its neighbors' colors to be pairwise distinct, the true minimum number of colors is always exactly 1 more than the largest number of paths meeting at any single square. The greedy sequential assignment, skipping only the current square's own color and its parent's color while processing children, never requires more than this exact theoretical minimum, since a square only ever needs to actively avoid at most 2 specific colors, always leaving enough remaining colors within the minimum bound to assign every child a distinct value.

![The greedy sequential assignment, skipping only 2 specific colors at each square, always stays within the exact theoretical minimum number of colors needed.](../images/cf-780c-andryusha-and-colored-balloons/1786346650591-282102328.png)

*The greedy sequential assignment, skipping only 2 specific colors at each square, always stays within the exact theoretical minimum number of colors needed.*

### Code walkthrough

**python**

```python
from collections import deque

def solve(n, edges):
    adj = [[] for _ in range(n + 1)]
    for u, v in edges:
        adj[u].append(v)
        adj[v].append(u)

    color = [0] * (n + 1)
    parent_color = [0] * (n + 1)
    visited = [False] * (n + 1)
    color[1] = 1
    visited[1] = True
    queue = deque([1])
    max_color = 1

    while queue:
        u = queue.popleft()
        c = 1
        for v in adj[u]:
            if not visited[v]:
                visited[v] = True
                while c == color[u] or c == parent_color[u]:
                    c += 1
                color[v] = c
                parent_color[v] = color[u]
                max_color = max(max_color, c)
                c += 1
                queue.append(v)

    return max_color, color[1:]
```

**java**

```java
static int[] solve(int n, int[][] edges) {
    List<List<Integer>> adj = new ArrayList<>();
    for (int i = 0; i <= n; i++) adj.add(new ArrayList<>());
    for (int[] e : edges) {
        adj.get(e[0]).add(e[1]);
        adj.get(e[1]).add(e[0]);
    }

    int[] color = new int[n + 1];
    int[] parentColor = new int[n + 1];
    boolean[] visited = new boolean[n + 1];
    color[1] = 1;
    visited[1] = true;
    Deque<Integer> queue = new ArrayDeque<>();
    queue.add(1);
    int maxColor = 1;

    while (!queue.isEmpty()) {
        int u = queue.poll();
        int c = 1;
        for (int v : adj.get(u)) {
            if (!visited[v]) {
                visited[v] = true;
                while (c == color[u] || c == parentColor[u]) c++;
                color[v] = c;
                parentColor[v] = color[u];
                maxColor = Math.max(maxColor, c);
                c++;
                queue.add(v);
            }
        }
    }

    int[] result = new int[n + 1];
    result[0] = maxColor;
    for (int i = 1; i <= n; i++) result[i] = color[i];
    return result;
}
```

**cpp**

```cpp
pair<int, vector<int>> solve(int n, vector<pair<int,int>>& edges) {
    vector<vector<int>> adj(n + 1);
    for (auto& [u, v] : edges) {
        adj[u].push_back(v);
        adj[v].push_back(u);
    }

    vector<int> color(n + 1, 0), parentColor(n + 1, 0);
    vector<bool> visited(n + 1, false);
    color[1] = 1;
    visited[1] = true;
    queue<int> q;
    q.push(1);
    int maxColor = 1;

    while (!q.empty()) {
        int u = q.front(); q.pop();
        int c = 1;
        for (int v : adj[u]) {
            if (!visited[v]) {
                visited[v] = true;
                while (c == color[u] || c == parentColor[u]) c++;
                color[v] = c;
                parentColor[v] = color[u];
                maxColor = max(maxColor, c);
                c++;
                q.push(v);
            }
        }
    }

    return {maxColor, color};
}
```

---

## Further Optimization (If Possible)

Since every square is processed exactly once during the single breadth first search, and assigning colors to its children takes time proportional to the number of children plus at most a small constant number of skipped values, this approach already runs in time directly proportional to the total number of squares, matching the theoretical lower bound since every square must be visited and colored at least once.

> **Why There Is Only One Real Rule Here**
> 
> Once the exact theoretical minimum number of colors is correctly identified from the tree's own structure, the single greedy breadth first search coloring pass is already the simplest and fastest possible way to construct a valid minimum coloring.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (backtracking search over increasing candidate totals) | Potentially exponential in the worst case | O(square count) | Correct in principle but far too slow and unnecessarily complex given the direct structural formula available. |
| Optimized (single greedy BFS coloring pass) | O(square count) | O(square count) | The expected answer, directly achieving the theoretical minimum number of colors. |

---

## Key Takeaways

The core idea is that the given constraint exactly requires every square's own color and its neighbors' colors to be pairwise distinct, making the true minimum number of colors always exactly 1 more than the largest number of paths meeting at any single square, achievable directly through a single greedy breadth first search coloring pass.

### Common Mistakes

- Forgetting to also skip the current square's own parent color when assigning colors to its children, only avoiding the square's own color.
- Assuming the minimum number of colors is related to the tree's overall depth or diameter, rather than the maximum number of paths meeting at any single square.
- Using an unnecessarily complex backtracking search when the exact minimum can be determined directly and a valid coloring constructed with a single greedy pass.
- Forgetting to track the maximum color value used throughout the entire process to correctly report the final total color count.

### Edge Cases

| Case | Detail |
|---|---|
| A simple straight line tree with every square having at most 2 connections | Correctly requires only 3 total colors, achievable with a simple repeating pattern. |
| A single central square connected to many other squares directly | Correctly requires 1 more color than the number of directly connected squares. |
| A perfectly balanced tree with every internal square having the same number of children | Correctly handled by the same general greedy coloring approach, without needing any special casing. |
| The smallest possible tree with exactly 3 squares | Correctly requires exactly 3 distinct colors, since all 3 squares participate in a single constraint together. |

### Interview Tips

This problem rewards recognizing that an unusual sounding 3 square distinctness constraint translates directly into a simple, well known graph coloring requirement, that every square and its immediate neighbors must all differ. Clearly explaining why the maximum number of paths meeting at any single square directly determines the theoretical minimum number of colors demonstrates a solid grasp of local constraint propagation in tree structures.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if the underlying structure were a general graph instead of a tree, think about how cycles could introduce additional constraints that a simple greedy breadth first search coloring approach might no longer directly satisfy.  
>   
> If they say can you prove that the greedy assignment never exceeds the theoretical minimum, think about how a square only ever needs to skip at most 2 specific colors, always leaving enough remaining values within the minimum bound.  
>   
> If they say what if the constraint instead required distinctness across even longer chains of 4 or more connected squares, think about how the coloring rule would need to track a longer history of nearby colors rather than just the immediate parent.

### Interview Follow up Questions

- How would this approach need to change if the underlying structure were a general graph instead of a tree?
- Can you rigorously prove why the greedy coloring assignment never exceeds the theoretical minimum number of colors?
- What would happen to this approach if the distinctness constraint applied to chains of 4 or more connected squares instead of just 3?
- Why does the maximum number of paths meeting at any single square directly determine the theoretical minimum number of colors needed?

### Pattern Connections

- Local constraint graph coloring, a recurring theme whenever a coloring requirement only depends on immediate neighboring relationships.
- Greedy sequential color assignment during a graph traversal, a broadly reusable technique whenever a small, bounded number of colors must always be actively avoided at each step.
- Maximum degree based coloring bounds, a classical result in graph theory connecting a graph's local connectivity to its overall chromatic requirements.

> **Complexity Summary**
> 
> The optimized method runs in O(square count) time using a single breadth first search coloring pass, with O(square count) additional space for tracking colors and parent colors.

---

## Final Summary

- Pattern: greedy breadth first search coloring, skipping only the current square's own color and its parent's color at every step.
- Core Idea: the minimum number of colors always equals exactly 1 more than the largest number of paths meeting at any single square.
- Time: O(square count) for the optimized single pass coloring, compared to a potentially exponential brute force backtracking search.
- Space: O(square count) for tracking colors and parent colors during the traversal.
- Most Important Observation: skipping only 2 specific colors at each square during the greedy assignment always stays within the exact theoretical minimum.
- Interview Difficulty: intermediate, requiring recognition of the local distinctness constraint as a direct graph coloring requirement.
- One line memory trick: assign each square's children sequential colors, always skipping the square's own color and its parent's color.

---

# Practice in the code editor

## Problem

Andryusha goes through a park each day. The squares and paths between them look boring to Andryusha, so he decided to decorate them.

The park consists of n squares connected with n - 1 bidirectional paths in such a way that any square is reachable from any other using these paths. Andryusha decided to hang a colored balloon at each of the squares. The balloon colors are described by positive integers, starting from 1. In order to make the park varicolored, Andryusha wants to choose the colors in a special way. More precisely, if a, b and c are distinct squares such that a and b have a direct path between them, and b and c have a direct path between them, then the balloon colors on these three squares must be distinct.

Andryusha wants to use as few different colors as possible. Help him choose the colors!

Many colorings use the minimum number of colors. On Codeforces any of them is accepted, but this version expects one specific coloring, built like this:
- Give square 1 color 1 and treat square 1 as the root of the tree.
- Visit the squares starting from square 1. For the current square v, go through its neighbours in the order in which their paths appear in the input, skipping the parent of v. Give each of them the smallest positive color that is different from the color of v, different from the color of the parent of v, and different from the colors already given to the earlier children of v.

Input format:
The first line contains a single integer n, the number of squares. Each of the next n - 1 lines contains two integers x and y, meaning there is a direct path between squares x and y.

Output format:
On the first line print a single integer k, the minimum number of different colors needed. On the second line print n integers separated by spaces: the i-th integer is the color of the balloon on square i (1 <= color <= k), following the rule above.

## Examples

**Example 1**

```
Input:  n = 5, paths = [[2,3],[5,3],[4,3],[1,3]]
Output: 5
1 3 2 5 4
```

Square 3 is joined to all four other squares, so all five squares must get different colors and k = 5. Square 1 gets color 1. Its only neighbour 3 gets the smallest color other than 1, which is 2. The neighbours of 3 in input order are 2, 5 and 4 (square 1 is its parent), and they get the colors 3, 4 and 5. So squares 1 to 5 have colors 1 3 2 5 4.
**Example 2**

```
Input:  n = 5, paths = [[2,1],[3,2],[4,3],[5,4]]
Output: 3
1 2 3 1 2
```

The park is a path, so 3 colors are enough. Square 1 gets 1. Square 2 must avoid 1, so it gets 2. Square 3 must avoid 2 and 1, so it gets 3. Square 4 must avoid 3 and 2, so it gets 1. Square 5 must avoid 1 and 3, so it gets 2.
**Example 3**

```
Input:  n = 3, paths = [[2,3],[1,3]]
Output: 3
1 3 2
```

All three squares lie on a path of length 2, so they need 3 different colors. Square 1 gets 1, its neighbour 3 gets 2, and square 2, a child of 3, must avoid 2 and 1, so it gets 3.

## Constraints

- `3 <= n <= 2 * 10^5`
- `1 <= x, y <= n and x != y`
- `The paths form a tree`

## Hints

<details><summary>Hint 1</summary>

The minimum colors needed equals 1 plus the maximum number of edges meeting at any single square.

</details>

<details><summary>Hint 2</summary>

Run a BFS from any starting square.

</details>

<details><summary>Hint 3</summary>

When coloring a square's children, skip its own color and its parent's color, assigning the rest sequentially.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;
    vector<pair<int,int>> edges(n - 1);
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
        int n = sc.nextInt();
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
    n = int(input())
    edges = [tuple(map(int, input().split())) for _ in range(n - 1)]

    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(lines[0]);
const edges = [];
for (let i = 1; i < n; i++) edges.push(lines[i].split(' ').map(Number));

// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
3
2 3
1 3
```

Expected output:

```
3
1 3 2
```
**Test 2**

Input:

```
5
2 3
5 3
4 3
1 3
```

Expected output:

```
5
1 3 2 5 4
```
**Test 3**

Input:

```
5
2 1
3 2
4 3
5 4
```

Expected output:

```
3
1 2 3 1 2
```

