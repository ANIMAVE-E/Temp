# Redundant Connection

Difficulty: **Intermediate** · Level 2 · 8 min read · Tags: graphs, union-find · Category: Graphs

> Trying every edge removal and rechecking the tree property versus a single ordered Union-Find pass.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/redundant-connection  
Code editor: https://algorithmxlr8.io/solve-dsa/redundant-connection

## 1. Problem Statement

**Problem Summary:** In a graph that started as a tree with n nodes, one additional edge was added, creating exactly one cycle. Given the list of edges, where the graph is described by n edges connecting n nodes, return the one edge that can be removed so that the remaining edges form a valid tree again. If more than one such edge exists, return the one that appears last in the input.

![](../images/redundant-connection/1786176335176-7754685.png)

*What goes in, what comes out*

| Field | Detail |
|---|---|
| Input | edges, a list of n pairs, describing exactly n edges among n nodes. |
| Output | The single redundant edge, given as a pair of node values. |
| Constraint | The input always has exactly one cycle, and it is guaranteed a valid answer exists. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Union-Find, processing edges in order and returning the first edge that connects two nodes already in the same group. |
| Difficulty | Intermediate |
| Tags | Graphs, Union Find |
| Interview Focus | Recognising that the redundant edge is exactly the first one, in input order, that creates a cycle, since everything before it must have formed a valid tree so far. |

---

## 3. Understand the Problem

Since the graph started as a valid tree and exactly one edge was added, there is exactly one cycle in the whole graph, and the extra edge that closes that cycle is the one being asked for.

> **Imagine a road network that was originally built as a tree, with no loops at all, and then one single extra road was added connecting two towns that were already reachable from each other, creating exactly one traffic loop. Walking through the roads in the order they were built, the very first road that connects two towns already reachable from one another is exactly the extra, redundant road.**
> 
> Analogy: Finding The One Extra Road That Creates A Traffic Loop

![](../images/redundant-connection/1786176335888-18726766.png)

*Nodes 1, 2, 3 already form a valid tree, the edge closing the loop back to 1 is the redundant one*

---

## 4. Understand with Examples

### Example: edges 1-2, 1-3, 2-3

| Step | Result |
|---|---|
| 1-2 and 1-3 form a valid tree connecting 1, 2, 3 | no cycle yet |
| 2-3 connects two nodes already in the same group | this is the redundant edge |
| Answer | 2-3 |

### Example: edges 1-2, 2-3, 3-4, 1-4, 1-5

| Step | Result |
|---|---|
| 1-4 connects two nodes already reachable through 1-2, 2-3, 3-4 | this is the redundant edge |
| Answer | 1-4 |

### Edge case: the redundant edge appears very early in the list

Even if the graph technically has other edges that could also be removed to break the same cycle, the problem specifically asks for the one appearing last among the edges that actually close a cycle, which the input order naturally identifies.

---

## 5. How Should We Think?

Trying to remove each edge and re-verify the tree property from scratch works, but processing edges once, in their given order, directly reveals the answer through Union-Find.

> 💡 **How Should We Think?**
> 
> Observation 1: Since the original structure was a valid tree before the extra edge was added, processing the edges in their given order using Union-Find should never find two already connected nodes, until the redundant edge itself is reached.  
>   
> Observation 2: The moment an edge connects two nodes that are already in the same Union-Find group, that specific edge is exactly the one creating the cycle, since a valid tree never needs to connect two already reachable nodes.  
>   
> Observation 3: Since the problem guarantees there is exactly one such redundant edge, and it appears somewhere among the edges being processed in order, the first edge Union-Find flags this way is precisely the answer.  
>   
> Observation 4: Processing edges in their original order, rather than any other order, is essential, since the problem specifically wants the redundant edge that appears last in the input among all edges that could be removed.

![](../images/redundant-connection/1786176336710-478836596.png)

*The first edge found connecting two already merged nodes is exactly the redundant one*

Processing the edges in order and stopping the moment Union-Find detects an already connected pair is what directly identifies the exact redundant edge the problem is asking for.

---

## 6. Brute Force Solution

Try removing each edge one at a time, and check whether the remaining edges form a valid tree, preferring the later edge among any that work.

### Step by step algorithm

- For each edge in the list, temporarily remove it from the full edge list.
- Check whether the remaining n minus 1 edges form a valid tree, using a connectivity and cycle check.
- Among all edges whose removal results in a valid tree, keep the one that appears last in the original list.

![](../images/redundant-connection/1786176337444-493128658.png)

*Brute force, try removing each edge and re-check the tree property from scratch*

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

bool isValidTree(int n, vector<vector<int>>& edges) {
    vector<int> parent(n + 1);
    iota(parent.begin(), parent.end(), 0);
    function<int(int)> find = [&](int x) {
        while (parent[x] != x) x = parent[x];
        return x;
    };
    for (auto& e : edges) {
        int ra = find(e[0]), rb = find(e[1]);
        if (ra == rb) return false;
        parent[ra] = rb;
    }
    return true;
}

vector<int> findRedundantConnection(vector<vector<int>>& edges) {
    int n = (int)edges.size();
    for (int skip = n - 1; skip >= 0; skip--) {
        vector<vector<int>> remaining;
        for (int i = 0; i < n; i++) if (i != skip) remaining.push_back(edges[i]);
        if (isValidTree(n, remaining)) return edges[skip];   // rechecks the whole tree for every candidate
    }
    return {};
}
```

**java**

```java
import java.util.*;

public class Main {
    boolean isValidTree(int n, List<int[]> edges) {
        int[] parent = new int[n + 1];
        for (int i = 0; i <= n; i++) parent[i] = i;
        for (int[] e : edges) {
            int ra = find(parent, e[0]), rb = find(parent, e[1]);
            if (ra == rb) return false;
            parent[ra] = rb;
        }
        return true;
    }

    int find(int[] parent, int x) {
        while (parent[x] != x) x = parent[x];
        return x;
    }

    int[] findRedundantConnection(int[][] edges) {
        int n = edges.length;
        for (int skip = n - 1; skip >= 0; skip--) {
            List<int[]> remaining = new ArrayList<>();
            for (int i = 0; i < n; i++) if (i != skip) remaining.add(edges[i]);
            if (isValidTree(n, remaining)) return edges[skip];   // rechecks the whole tree for every candidate
        }
        return new int[0];
    }
}
```

**python**

```python
def find(parent, x):
    while parent[x] != x:
        x = parent[x]
    return x


def is_valid_tree(n, edges):
    parent = list(range(n + 1))
    for a, b in edges:
        ra, rb = find(parent, a), find(parent, b)
        if ra == rb:
            return False
        parent[ra] = rb
    return True


def find_redundant_connection(edges):
    n = len(edges)
    for skip in range(n - 1, -1, -1):
        remaining = edges[:skip] + edges[skip + 1:]
        if is_valid_tree(n, remaining):
            return edges[skip]     # rechecks the whole tree for every candidate
    return []
```

### Why the code is written this way

- Checking candidates from the last edge backward directly matches the requirement to prefer the edge appearing last among valid choices.
- Rebuilding and rechecking Union-Find for each candidate keeps the logic simple, at the cost of repeating almost the same work many times.

---

## 7. Analyze the Brute Force

This correctly finds the redundant edge, since it directly verifies the tree property after each candidate removal.

> **Note**
> 
> **Time:** O of n squared, since up to n candidates are tried, each requiring a full O(n) Union-Find pass.  
> **Space:** O(n), for the parent array rebuilt on each attempt.

**Limitation:** almost the exact same Union-Find work is repeated from scratch for every candidate, when a single well ordered pass could find the answer directly.

---

## 8. Optimize the Solution

> 💡 **Why A Single Ordered Pass Finds The Answer Directly**
> 
> Why repeatedly rechecking the tree property is unnecessary: the edges before the redundant one, in their original order, must already form a valid, cycle free structure, so processing them once with Union-Find naturally reveals the exact point where a cycle first appears.  
>   
> What changes: process the edges once, in their given order, using Union-Find. The moment an edge connects two nodes already in the same group, that edge is immediately the answer, no further processing is needed.

Initialize Union-Find with every node as its own group. Process each edge in the given order, and the first time an edge's two endpoints are already in the same group, return that edge immediately as the redundant connection.

---

## 9. Optimized Solution

The answer emerges naturally from processing edges once, in order, since the redundant edge is by definition the first one that closes a cycle.

### Dry run for edges 1-2, 2-3, 3-1

| Edge Processed | Action |
|---|---|
| 1-2 | different groups, merge |
| 2-3 | different groups, merge |
| 3-1 | already in the same group, this is the answer |

![](../images/redundant-connection/1786176338246-883729565.png)

*The redundant edge is caught the instant it tries to reconnect an already merged pair*

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<int> findRedundantConnection(vector<vector<int>>& edges) {
    int n = (int)edges.size();
    vector<int> parent(n + 1);
    iota(parent.begin(), parent.end(), 0);
    function<int(int)> find = [&](int x) {
        while (parent[x] != x) x = parent[x];
        return x;
    };
    for (auto& e : edges) {
        int ra = find(e[0]), rb = find(e[1]);
        if (ra == rb) return e;               // this edge connects two already merged nodes
        parent[ra] = rb;
    }
    return {};
}
```

**java**

```java
public class Main {
    int find(int[] parent, int x) {
        while (parent[x] != x) x = parent[x];
        return x;
    }

    int[] findRedundantConnection(int[][] edges) {
        int n = edges.length;
        int[] parent = new int[n + 1];
        for (int i = 0; i <= n; i++) parent[i] = i;
        for (int[] e : edges) {
            int ra = find(parent, e[0]), rb = find(parent, e[1]);
            if (ra == rb) return e;               // this edge connects two already merged nodes
            parent[ra] = rb;
        }
        return new int[0];
    }
}
```

**python**

```python
def find(parent, x):
    while parent[x] != x:
        x = parent[x]
    return x


def find_redundant_connection(edges):
    n = len(edges)
    parent = list(range(n + 1))
    for a, b in edges:
        ra, rb = find(parent, a), find(parent, b)
        if ra == rb:
            return [a, b]        # this edge connects two already merged nodes
        parent[ra] = rb
    return []
```

### Why This Works

Since the original structure was a valid tree before the extra edge was added, every edge processed before the redundant one must successfully merge two different groups, exactly matching how a tree is built up with Union-Find. The very first edge that instead connects two nodes already in the same group is, by the problem's own guarantee, the single edge that closes the one existing cycle, which is exactly the redundant edge being asked for.

> **Note**
> 
> **Time:** O(n), nearly linear thanks to path compression, processing each edge once.  
> **Space:** O(n), for the parent array.

---

## 10. Complexity Comparison

![](../images/redundant-connection/1786176339009-428846710.png)

*A single Union-Find pass finds the redundant edge without ever rechecking the whole tree repeatedly*

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Try removing each edge and recheck | O of n squared | O(n) | Correct but repeats almost identical work for every candidate. |
| Single ordered pass with Union-Find | O(n) | O(n) | This is the expected solution for this problem. |

---

## 11. Key Takeaways

This problem is a direct, elegant application of Union-Find's cycle detecting property, using the natural order of the edges to pinpoint exactly the one that was added last.

### Common Mistakes

- Processing edges out of their given order, which can find a technically valid but incorrect answer, since the problem specifically wants the one appearing last.
- Forgetting path compression, which is not strictly required for correctness here but helps performance on larger inputs.
- Confusing this with a general cycle detection problem, when the specific single redundant edge guarantee makes the single pass approach directly applicable.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| The redundant edge is the very first edge in the list | Impossible under the problem's guarantee, since one edge alone cannot form a cycle. |
| The redundant edge is the very last edge in the list | Correctly detected exactly when it is processed. |
| Multiple edges could technically be removed to fix the cycle | The problem's phrasing and the processing order together guarantee a single well defined answer. |

### Interview Tips

Point out early that the problem guarantees exactly one cycle and exactly one correct answer, since this guarantee is what makes the simple single pass Union-Find approach both correct and sufficient.

> **Note**
> 
> If the interviewer asks **"how would this change for a directed graph"**, think: a more careful approach is needed, since Union-Find alone does not naturally capture edge direction, and the redundant edge could either create a cycle or give some node two parents, two separate cases to handle.

### Interview Follow-up Questions

- How would you solve Redundant Connection II, the directed graph version of this problem?
- How would you find all edges that are part of the one existing cycle, not just the redundant one?
- Can you solve this using depth first search cycle detection instead of Union-Find?

### Pattern Connections

- Graph Valid Tree, which uses the same Union-Find cycle detection idea as a validity check rather than to find a specific edge.
- Number of Connected Components in an Undirected Graph, which uses the same underlying Union-Find merging technique.

> **Note**
> 
> Brute force: O of n squared time, O(n) space. Optimized: O(n) time, O(n) space.

---

## 12. Final Summary

- **Pattern:** Union-Find, processing edges in order and returning the first one that connects two already merged nodes.
- **Core Idea:** since the original structure was a tree, the first edge that fails to merge two different groups is exactly the one edge that was added, creating the cycle.
- **Time:** O of n squared for the brute force, O(n) for the optimized version.
- **Space:** O(n) for both solutions.
- **Most Important Observation:** processing edges in their original given order is essential, since it directly identifies the edge that appears last among all valid removal choices.
- **Interview Difficulty:** medium, a clean and direct application of Union-Find once the core insight is seen.
- **One line memory trick:** the first edge Union-Find refuses to merge is the redundant one.

---

# Practice in the code editor

## Problem

In this problem, a tree is an undirected graph that is connected and has no cycles.

You are given a graph that started as a tree with n nodes labeled from 1 to n, with one additional edge added. The added edge has two different vertices chosen from 1 to n, and was not an edge that already existed. The graph is represented as an array edges of length n where edges[i] = [a_i, b_i] indicates that there is an edge between nodes a_i and b_i in the graph.

Return an edge that can be removed so that the resulting graph is a tree of n nodes. If there are multiple answers, return the answer that occurs last in the input.

Because one edge was added to a tree, the graph contains exactly one cycle, and removing any edge on that cycle gives a tree. Among the cycle edges, the one that appears last in edges is the answer. Processing the edges in order with a union-find structure finds it directly: it is the first edge whose two endpoints are already connected.

Input format: the first line contains n, the number of nodes and edges. Each of the next n lines contains one edge as two integers a and b.

Output format: print the redundant edge as the two integers a and b separated by a space, in the same order as they appear in the input.

## Examples

**Example 1**

```
Input:  edges = [[1,2],[1,3],[2,3]]
Output: [2,3]
```

The cycle is 1 - 2 - 3 - 1 and uses all three edges. Removing any of them leaves a tree, and [2,3] is the one that occurs last in the input.
**Example 2**

```
Input:  edges = [[1,2],[2,3],[3,4],[1,4],[1,5]]
Output: [1,4]
```

The cycle is 1 - 2 - 3 - 4 - 1, formed by [1,2], [2,3], [3,4] and [1,4]. [1,5] is not on the cycle, so removing it would disconnect node 5. The cycle edge that occurs last is [1,4].

## Constraints

- `n == edges.length`
- `3 <= n <= 1000`
- `edges[i].length == 2`
- `1 <= a_i < b_i <= edges.length`
- `a_i != b_i`
- `There are no repeated edges`
- `The given graph is connected`

## Hints

<details><summary>Hint 1</summary>

Add edges one by one with Union-Find.

</details>

<details><summary>Hint 2</summary>

The first edge whose two ends are already connected closes the cycle.

</details>

<details><summary>Hint 3</summary>

Processing in input order gives the last valid answer automatically.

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
3
1 2
1 3
2 3
```

Expected output:

```
2 3
```

