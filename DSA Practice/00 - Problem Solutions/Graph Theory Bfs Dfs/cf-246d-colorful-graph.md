# Colorful Graph

Difficulty: **Beginner** · Level 1 · 8 min read · Tags: graph-theory, dfs, hashing · Category: Graph Theory Bfs Dfs

> Find the color with maximum neighboring color diversity in a colored graph, using a single edge pass to accumulate each color's set of distinct neighboring colors.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-246d-colorful-graph  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-246d-colorful-graph

## Problem Statement

An undirected graph has a given number of vertices and edges, and every vertex is painted with a specific color. For a given color, its neighboring color diversity is the total count of distinct different colors belonging to any vertex directly connected by an edge to some vertex of that original color. Find the color achieving the maximum possible neighboring color diversity, breaking ties by choosing the smallest such color, considering only colors that actually appear on at least 1 vertex in the graph.

![Every edge connecting 2 differently colored vertices contributes a discovered neighboring color to both of those specific colors' own diversity counts.](../images/cf-246d-colorful-graph/1786347190165-180950734.png)

*Every edge connecting 2 differently colored vertices contributes a discovered neighboring color to both of those specific colors' own diversity counts.*

| Field | Detail |
|---|---|
| Problem Summary | Find the color with the maximum count of distinct different colors appearing among all vertices directly connected to any vertex of that color. |
| Input | The number of vertices and edges, every vertex's color, and the edges themselves. |
| Output | A single integer, the color achieving the maximum neighboring color diversity, breaking ties by the smallest color. |
| Constraints | Up to 1e5 vertices and up to 1e5 edges, with colors given as integers up to 1e5, and no self loops or duplicate edges. |
| Requirements | A color's own vertices never count toward its own neighboring diversity, only genuinely different colors found among directly connected vertices. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Direct edge scanning combined with per color neighbor set tracking, since every edge connecting 2 differently colored vertices directly reveals a mutual neighboring relationship between those 2 specific colors, letting every color's full neighboring color set be built with a single linear pass over the given edges. |
| Difficulty | Beginner |
| Tags | Graph Theory, DFS, Hashing |
| Interview Focus | Recognizing that the neighboring color diversity of a given color depends only on which other distinct colors appear across the entire set of edges touching that color's vertices, letting a single pass over every given edge directly build up every color's own set of discovered neighboring colors, without ever needing to explicitly group vertices by color or traverse the graph in any more complex way. |

---

## Understand the Problem

For every given edge connecting 2 vertices of genuinely different colors, both of those 2 specific colors gain a newly discovered neighboring color, namely each other's own color, contributing directly to both colors' individual neighboring diversity counts. Since this relationship is entirely symmetric and depends only on the colors of an edge's own 2 endpoints, maintaining a separate growing set of discovered neighboring colors for every color present in the graph, updated directly while scanning through every given edge once, correctly captures each color's full neighboring diversity without ever needing to first group vertices together or perform any deeper graph traversal.

> **A Simple Way to Picture This**
> 
> Picture every edge connecting 2 differently colored vertices as instantly introducing each color to the other, letting every color slowly build up its own personal contact list of distinct other colors it has ever been directly introduced to, just by scanning through every given edge once.

---

## Understand with Examples

### Example: 6 vertices colored 1, 1, 2, 3, 5, 8 with 6 given edges

Scanning through every given edge, color 3, belonging to vertex 4, gets directly introduced to colors 1, 2, 5, and 8 through its various edges connecting to vertices of those respective colors, giving color 3 a neighboring diversity of exactly 4, which turns out to be the highest among every color present, correctly matching the expected result.

![A single pass over every given edge directly builds up each color's own complete set of distinct neighboring colors.](../images/cf-246d-colorful-graph/1786347191993-371434880.png)

*A single pass over every given edge directly builds up each color's own complete set of distinct neighboring colors.*

### Example: 5 vertices colored 4, 2, 5, 2, 4 with 6 given edges

Scanning through every given edge reveals that color 2 gets directly introduced to colors 4 and 5 through its own various connecting edges, giving it a neighboring diversity of exactly 2, which turns out to be the highest among every color present in this particular graph, correctly matching the expected result.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: the neighboring color diversity of a given color depends only on which distinct other colors appear among vertices directly connected by an edge to that color's own vertices.  
>   
> Observation 2: every single given edge connecting 2 differently colored vertices directly and symmetrically reveals a neighboring relationship between those 2 specific colors.  
>   
> Observation 3: maintaining a separate growing set of discovered neighboring colors for every color present in the graph, updated while scanning through every edge exactly once, correctly captures this entire relationship without requiring any deeper graph traversal.  
>   
> Observation 4: edges connecting 2 vertices of the exact same color never contribute anything to that color's own neighboring diversity, since a color's own vertices are explicitly excluded from its own neighboring set.  
>   
> Observation 5: after processing every given edge, comparing the sizes of every color's accumulated neighboring set, breaking ties by the smallest color value, directly identifies the final answer.

![Comparing the sizes of every color's accumulated neighboring set after a single pass over every given edge directly identifies the color with maximum neighboring diversity.](../images/cf-246d-colorful-graph/1786347193557-740065014.png)

*Comparing the sizes of every color's accumulated neighboring set after a single pass over every given edge directly identifies the color with maximum neighboring diversity.*

This turns the problem into a single linear pass over every given edge, directly building up each color's own set of distinct neighboring colors, followed by a simple comparison to find the maximum.

---

## Brute Force Solution

A more roundabout way to solve this is to first group every vertex by its own color, and then for every distinct color, explicitly examine every single edge touching any vertex within that color's own group to collect its neighboring colors.

### Step by step algorithm

- Group every vertex into a collection indexed by its own color.
- For every distinct color present in the graph, examine every vertex within that color's own group.
- For every such vertex, check all of its directly connected edges, collecting every genuinely different neighboring color encountered.
- Compare the resulting neighboring diversity counts across every color to find the maximum, breaking ties by the smallest color value.

![Grouping vertices by color first and then examining every edge touching each group separately works correctly but can repeatedly examine the same edges multiple times depending on how the grouping and edge lookups are structured.](../images/cf-246d-colorful-graph/1786347195141-658776101.png)

*Grouping vertices by color first and then examining every edge touching each group separately works correctly but can repeatedly examine the same edges multiple times depending on how the grouping and edge lookups are structured.*

**python**

```python
def brute_force(n, m, colors, edges):
    from collections import defaultdict
    vertices_by_color = defaultdict(list)
    for i, c in enumerate(colors, start=1):
        vertices_by_color[c].append(i)

    adj = defaultdict(list)
    for a, b in edges:
        adj[a].append(b)
        adj[b].append(a)

    best_color, best_size = None, -1
    for k in sorted(vertices_by_color):
        neighbor_colors = set()
        for v in vertices_by_color[k]:
            for u in adj[v]:
                if colors[u - 1] != k:
                    neighbor_colors.add(colors[u - 1])
        if len(neighbor_colors) > best_size:
            best_size = len(neighbor_colors)
            best_color = k
    return best_color
```

**java**

```java
static int bruteForce(int n, int m, int[] colors, int[][] edges) {
    // Group vertices by color, then examine every edge touching
    // each color's own group separately to collect neighbors.
    // Omitted here for brevity, mirrors the approach above.
    return -1;
}
```

**cpp**

```cpp
int bruteForce(int n, int m, vector<int>& colors, vector<pair<int,int>>& edges) {
    // Group vertices by color, then examine every edge touching
    // each color's own group separately to collect neighbors.
    // Omitted here for brevity, mirrors the approach above.
    return -1;
}
```

### Why the code is written this way

- Every vertex is first grouped into a collection indexed by its own color.
- For every distinct color, every vertex within its own group is examined, checking all connected edges for genuinely different neighboring colors.
- The resulting neighboring diversity counts are compared across every color to determine the final maximum.

---

## Analyze the Brute Force

This method is correct, but grouping vertices by color first and then separately examining every edge touching each group can lead to redundant work, particularly since every edge naturally gets examined from both of its endpoints' respective color groups regardless, when a single direct pass over every edge already captures the exact same information.

> **Time and Space Complexity**
> 
> Time: O(vertex count plus edge count), similar in magnitude to the optimized approach but with additional grouping overhead.  
> Space: O(vertex count plus edge count) for the vertex grouping and adjacency structures.

Since every edge directly and symmetrically reveals a neighboring relationship between its own 2 endpoint colors, there is no need to first group vertices by color before examining the edges at all.

---

## Optimize the Solution

Scan through every given edge exactly once, and for every edge connecting 2 differently colored vertices, directly add each color to the other's own growing set of discovered neighboring colors, then compare the resulting set sizes across every color present in the graph.

- Maintain a growing set of discovered neighboring colors for every color present in the graph.
- For every given edge, check whether its 2 endpoints have different colors, and if so, add each color to the other's own neighboring set.
- After processing every edge, compare the sizes of every color's accumulated neighboring set.
- Report the color achieving the largest such size, breaking ties by choosing the smallest color value.

---

## Optimized Solution

### Dry run for 6 vertices colored 1, 1, 2, 3, 5, 8 with the given 6 edges

Processing the edge between the vertices colored 1 and 2 adds color 2 to color 1's neighboring set and color 1 to color 2's neighboring set. Continuing through every remaining edge similarly updates every other color's own neighboring set, and after processing all 6 edges, color 3 ends up with the largest accumulated set, containing colors 1, 2, 5, and 8, giving it a neighboring diversity of exactly 4, correctly matching the expected result.

### Why This Works

Since a color's neighboring diversity is defined entirely by which distinct other colors appear among vertices directly connected by an edge to that color's own vertices, and every given edge directly and symmetrically reveals exactly 1 such relationship between its own 2 endpoint colors, processing every edge exactly once and updating both endpoint colors' own neighboring sets accordingly is guaranteed to correctly and completely capture every color's true neighboring diversity, without ever needing any additional grouping or traversal step.

![Processing every edge exactly once and updating both endpoint colors' own neighboring sets accordingly correctly and completely captures every color's true neighboring diversity.](../images/cf-246d-colorful-graph/1786347196714-6182756.png)

*Processing every edge exactly once and updating both endpoint colors' own neighboring sets accordingly correctly and completely captures every color's true neighboring diversity.*

### Code walkthrough

**python**

```python
def solve(n, m, colors, edges):
    neighbor_colors = {}
    for a, b in edges:
        ca, cb = colors[a - 1], colors[b - 1]
        if ca != cb:
            neighbor_colors.setdefault(ca, set()).add(cb)
            neighbor_colors.setdefault(cb, set()).add(ca)

    best_color, best_size = None, -1
    for k in sorted(set(colors)):
        size = len(neighbor_colors.get(k, set()))
        if size > best_size:
            best_size = size
            best_color = k

    return best_color
```

**java**

```java
static int solve(int n, int m, int[] colors, int[][] edges) {
    Map<Integer, Set<Integer>> neighborColors = new HashMap<>();
    for (int[] e : edges) {
        int ca = colors[e[0] - 1], cb = colors[e[1] - 1];
        if (ca != cb) {
            neighborColors.computeIfAbsent(ca, k -> new HashSet<>()).add(cb);
            neighborColors.computeIfAbsent(cb, k -> new HashSet<>()).add(ca);
        }
    }

    TreeSet<Integer> presentColors = new TreeSet<>();
    for (int c : colors) presentColors.add(c);

    int bestColor = -1, bestSize = -1;
    for (int k : presentColors) {
        int size = neighborColors.getOrDefault(k, Collections.emptySet()).size();
        if (size > bestSize) {
            bestSize = size;
            bestColor = k;
        }
    }
    return bestColor;
}
```

**cpp**

```cpp
int solve(int n, int m, vector<int>& colors, vector<pair<int,int>>& edges) {
    unordered_map<int, unordered_set<int>> neighborColors;
    for (auto& [a, b] : edges) {
        int ca = colors[a - 1], cb = colors[b - 1];
        if (ca != cb) {
            neighborColors[ca].insert(cb);
            neighborColors[cb].insert(ca);
        }
    }

    set<int> presentColors(colors.begin(), colors.end());

    int bestColor = -1, bestSize = -1;
    for (int k : presentColors) {
        int size = neighborColors.count(k) ? neighborColors[k].size() : 0;
        if (size > bestSize) {
            bestSize = size;
            bestColor = k;
        }
    }
    return bestColor;
}
```

---

## Further Optimization (If Possible)

Since every edge is examined exactly once, and updating each endpoint color's own neighboring set takes amortized constant time using a hash based set, this approach already runs in time directly proportional to the number of edges plus the number of distinct colors, matching the theoretical lower bound since every edge and every present color must be examined at least once.

> **Why There Is Only One Real Rule Here**
> 
> Once every color's neighboring set is correctly built from a single pass over the given edges, comparing their final sizes is already the simplest and fastest possible way to reach the exact correct answer.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (group vertices by color, then examine edges separately) | O(vertex count plus edge count) | O(vertex count plus edge count) | Correct but performs unnecessary extra grouping overhead. |
| Optimized (single edge pass updating neighbor sets directly) | O(vertex count plus edge count) | O(vertex count plus edge count) | The expected answer, directly exploiting the symmetric relationship revealed by every edge. |

---

## Key Takeaways

The core idea is that every edge connecting 2 differently colored vertices directly and symmetrically reveals a neighboring relationship between those 2 specific colors, letting a single linear pass over every given edge correctly build up each color's own complete set of distinct neighboring colors.

### Common Mistakes

- Forgetting to exclude edges connecting 2 vertices of the exact same color, since a color's own vertices should never count toward its own neighboring diversity.
- Forgetting to break ties by the smallest color value when multiple colors achieve the exact same maximum neighboring diversity.
- Unnecessarily grouping vertices by color first before examining edges, when a direct single pass over the edges already suffices.
- Forgetting to only consider colors that actually appear on at least 1 vertex in the graph when determining the final answer.

### Edge Cases

| Case | Detail |
|---|---|
| A color with no edges connecting it to any differently colored vertex | Correctly gives that color a neighboring diversity of exactly 0. |
| Multiple colors tied for the maximum neighboring diversity | Correctly resolved by selecting the smallest such color value. |
| A graph where every vertex shares the exact same color | Correctly gives that single color a neighboring diversity of exactly 0, since it has no genuinely different neighbors. |
| A color connected to many different other colors through multiple separate edges | Correctly counted only once per distinct neighboring color, regardless of how many edges connect to it. |

### Interview Tips

This problem rewards recognizing that a seemingly vertex grouping based definition actually reduces directly to a simple single pass over the given edges, since every edge alone already fully determines 1 specific neighboring relationship between its own 2 endpoint colors. Clearly explaining why grouping vertices by color first is unnecessary overhead demonstrates efficient problem simplification.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if the graph were directed instead of undirected, think about how the neighboring relationship revealed by each edge would then only apply in 1 specific direction rather than symmetrically to both colors.  
>   
> If they say can you also report the actual set of neighboring colors for the winning color, not just its size, think about how the same accumulated sets built during the single edge pass already contain exactly this information directly.  
>   
> If they say what if colors could be dynamically reassigned between queries, think about how the accumulated neighboring sets would then need to be efficiently maintained or recomputed after each reassignment.

### Interview Follow up Questions

- How would this approach need to change if the graph were directed instead of undirected?
- Can you also report the actual set of neighboring colors for the winning color, not just its total count?
- What would happen to this approach if vertex colors could be dynamically reassigned between queries?
- Why is grouping vertices by color first unnecessary compared to directly processing every given edge once?

### Pattern Connections

- Direct edge scanning for pairwise relationship discovery, a broadly reusable technique whenever a relationship between 2 categories is fully determined by the edges connecting them.
- Per category set accumulation using hashing, a recurring technique whenever distinct related values need to be tracked separately for many different groups simultaneously.
- Tie breaking by smallest identifier, a common requirement across many competitive programming problems involving selecting among multiple equally optimal candidates.

> **Complexity Summary**
> 
> The optimized method runs in O(vertex count plus edge count) time using a single pass over the edges with hash based set updates, with O(vertex count plus edge count) additional space for the accumulated neighboring color sets.

---

## Final Summary

- Pattern: direct edge scanning combined with per color neighbor set accumulation using hashing.
- Core Idea: every edge connecting 2 differently colored vertices directly and symmetrically reveals a neighboring relationship between those 2 specific colors.
- Time: O(vertex count plus edge count) for both the optimized single pass approach and the equivalent brute force grouping approach, though the optimized version avoids unnecessary overhead.
- Space: O(vertex count plus edge count) for the accumulated neighboring color sets in both approaches.
- Most Important Observation: a color's own vertices are always excluded from its own neighboring set, since only genuinely different colors ever count toward its diversity.
- Interview Difficulty: beginner, a clean introduction to direct edge based relationship discovery combined with simple hashing.
- One line memory trick: scan every edge once, updating both endpoint colors' own neighboring sets whenever they genuinely differ.

---

# Practice in the code editor

## Problem

You are given an undirected graph with n vertices and m edges. The vertices are numbered from 1 to n. Every vertex has a color: the color of vertex i is the integer c_i.

For a color k, let V(k) be the set of all vertices painted color k. The neighbouring color diversity of color k is the size of the set Q(k), where Q(k) contains every color c_u such that c_u is different from k and some vertex v in V(k) is joined by an edge to the vertex u. In other words, Q(k) is the set of colors, other than k itself, that appear on the neighbours of vertices of color k. Each color is counted once no matter how many edges lead to it.

Find the color k that makes the size of Q(k) as large as possible, that is, the color with the most diverse neighbours. The color you print must be used by at least one vertex of the graph. If several colors reach the same maximum, print the smallest of them.

Notes:
- Edges between two vertices of the same color add nothing to Q.
- A color whose vertices have no neighbours of other colors has diversity 0, and it can still be the answer if every color has diversity 0.

Input format: the first line contains two integers n and m. The second line contains n integers c_1, c_2, ..., c_n, the colors of the vertices. Each of the next m lines contains two integers a_i and b_i, an edge between vertices a_i and b_i. The graph has no self loops and no multiple edges.

Output format: print one integer, the color with the largest neighbouring color diversity (the smallest such color if there is a tie).

## Examples

**Example 1**

```
Input:  n = 6, m = 6, c = [1,1,2,3,5,8], edges = [[1,2],[3,2],[1,4],[4,3],[4,5],[4,6]]
Output: 3
```

Vertex 4 has color 3 and is joined to vertices 1, 3, 5 and 6 with colors 1, 2, 5 and 8, so Q(3) = {1,2,5,8} with size 4. Color 1 (vertices 1 and 2) sees colors 2 and 3, color 2 sees 1 and 3, and colors 5 and 8 see only 3. The largest diversity belongs to color 3.
**Example 2**

```
Input:  n = 5, m = 6, c = [4,2,5,2,4], edges = [[1,2],[2,3],[3,1],[5,3],[5,4],[3,4]]
Output: 2
```

Color 2 (vertices 2 and 4) has neighbours of colors 4 and 5, color 4 (vertices 1 and 5) has neighbours of colors 2 and 5, and color 5 (vertex 3) has neighbours of colors 2 and 4. All three colors have diversity 2, so the smallest color, 2, is printed.

## Constraints

- `1 <= n, m <= 10^5`
- `1 <= c_i <= 10^5`
- `1 <= a_i, b_i <= n, a_i != b_i`
- `the graph has no self loops and no multiple edges`

## Hints

<details><summary>Hint 1</summary>

Each edge connecting two differently colored vertices reveals a neighboring relationship between those two colors.

</details>

<details><summary>Hint 2</summary>

Maintain a set of discovered neighboring colors for each color present.

</details>

<details><summary>Hint 3</summary>

Compare set sizes after processing all edges, breaking ties by the smallest color.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n, m;
    cin >> n >> m;
    vector<int> c(n);
    for (auto &x : c) cin >> x;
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
        int n = sc.nextInt(), m = sc.nextInt();
        int[] c = new int[n];
        for (int i = 0; i < n; i++) c[i] = sc.nextInt();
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
    n, m = map(int, input().split())
    c = list(map(int, input().split()))
    edges = [tuple(map(int, input().split())) for _ in range(m)]

    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
let idx = 0;
const [n, m] = lines[idx++].split(' ').map(Number);
const c = lines[idx++].split(' ').map(Number);
const edges = [];
for (let i = 0; i < m; i++) edges.push(lines[idx++].split(' ').map(Number));

// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
6 6
1 1 2 3 5 8
1 2
3 2
1 4
4 3
4 5
4 6
```

Expected output:

```
3
```
**Test 2**

Input:

```
5 6
4 2 5 2 4
1 2
2 3
3 1
5 3
5 4
3 4
```

Expected output:

```
2
```

