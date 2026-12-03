# Clone Graph

Difficulty: **Beginner** · Level 2 · 8 min read · Tags: graph, dfs, bfs · Category: Graphs

> Brute force to optimized: cloning fresh every time (broken on cycles) versus a hash map tracking original-to-clone mappings.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/clone-graph  
Code editor: https://algorithmxlr8.io/solve-dsa/clone-graph

## 1. Problem Statement

**Problem Summary:** Given a reference to a node in a connected undirected graph, return a deep copy (clone) of the entire graph: new node objects, with the exact same values and connection structure as the original.

![](../images/clone-graph/1785434912191-9517930.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | a reference node in the original graph |
| Output | A reference node in a completely new, deep-copied graph |
| Key Insight | A hash map from original node to its clone avoids creating duplicate clones and correctly handles cycles |
| Constraints | Up to 100 nodes |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Deep copy a graph, which may contain cycles" | A DFS or BFS traversal combined with a hash map tracking already-cloned nodes, essential for correctly handling cycles without infinite recursion |

---

## 3. Understand the Problem

Since the graph is undirected (and may contain cycles, since it is "connected", not necessarily acyclic), naively cloning a node every single time it is encountered would create duplicate clones for the same original node, and could recurse infinitely around a cycle. Maintaining a hash map from EACH original node to its (single) corresponding clone ensures a node is cloned exactly once, and subsequent encounters simply reuse the already-created clone.

> **Analogy: Photocopying a Circular Organizational Chart Without Duplicating Anyone**
> 
> Picture photocopying an organizational chart where some reporting relationships loop back around. Keeping a running list of "who has already been photocopied" ensures each person appears exactly once in the copy, even when the chart is traversed in a way that would otherwise revisit the same person multiple times.

![](../images/clone-graph/1785434914004-187374304.png)

*Map original nodes to their clones; create a clone the first time a node is seen, reuse it on repeat visits*

---

## 4. Understand with Examples

### Example: adjacency list = [[2,4],[1,3],[2,4],[1,3]]

Cloned adjacency list: [[2,4],[1,3],[2,4],[1,3]], an exact structural match, but every node is a genuinely NEW object.

---

## 5. How Should We Think?

> 💡 **Building the Intuition**
> 
> Observation 1: A hash map keyed by ORIGINAL node (or its value, since values are unique here) tracks which nodes have already been cloned, and what their clone is.  
>   
> Observation 2: A DFS (or BFS) starting from the given node checks this map FIRST: if the current node is already mapped, its existing clone is simply reused, avoiding both duplicate work and infinite loops around cycles.  
>   
> Observation 3: If the current node has NOT yet been cloned, create a new clone node immediately, and store it in the map BEFORE recursing into its neighbors (this is essential, since a neighbor might point back to this very node, and the map entry must already exist to correctly break that cycle).  
>   
> Observation 4: For each neighbor of the current node, recursively clone it (or reuse its existing clone) and attach it to the current clone's neighbor list.

This leads to a DFS (or BFS) combined with a hash map from original nodes to their clones, checked before creating any new clone.

---

## 6. Brute Force Solution

Conceptually, clone a node fresh every single time it is encountered during traversal, without tracking already-created clones.

**python**

```python
def clone_graph_brute(node):
    if node is None:
        return None
    clone = Node(node.val)
    for neighbor in node.neighbors:
        clone.neighbors.append(clone_graph_brute(neighbor))     # clones EVERY TIME, no reuse
    return clone                                                # infinite recursion on any cycle
```

**java**

```java
// Conceptually: clone a node fresh every time it is encountered during
// traversal, without any tracking of already-cloned nodes. This creates
// duplicate clone objects for the same original node, and causes
// INFINITE recursion whenever the graph contains a cycle (which is
// common, since the graph is undirected and connected, not necessarily
// a tree).
```

### Why the code is written this way

- Cloning directly during traversal seems like the natural, direct approach.
- Without tracking already-created clones, this creates duplicate clone objects for the same node and causes INFINITE recursion on any cycle, an actual correctness bug, not just an inefficiency.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** potentially infinite (never terminates) on a graph containing a cycle.  
> **Space:** unbounded recursion depth on a cycle.

**Limitation:** a hash map from original nodes to their clones, checked BEFORE creating a new clone, correctly handles cycles and avoids duplicate cloning entirely.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Maintain a hash map from original node references to their clone. Define clone(node): if node is already in the map, return its existing clone immediately. Otherwise, create a new clone with the same value, IMMEDIATELY store it in the map (before recursing further), then for every neighbor of the original node, recursively clone (or reuse) it and append it to the new clone's neighbor list. Return the clone.

Use a hash map from original nodes to their clones, checked before creating any new clone, to correctly handle cycles.

---

## 9. Optimized Solution

### Dry run for adjacency list [[2,4],[1,3],[2,4],[1,3]]

| Step | Action |
|---|---|
| Visit node 1 | Not in map, create clone1, store in map, recurse into neighbors 2 and 4 |
| Visit node 2 | Not in map, create clone2, store in map, recurse into neighbors 1 and 3 |
| Node 2 recursing into 1 | Already in map, REUSE clone1 directly, no infinite loop |

**python**

```python
def clone_graph(node):
    if node is None:
        return None
    old_to_new = {}
    def dfs(n):
        if n in old_to_new:
            return old_to_new[n]                              # REUSE the existing clone
        clone = Node(n.val)
        old_to_new[n] = clone                                    # store BEFORE recursing (breaks cycles)
        for neighbor in n.neighbors:
            clone.neighbors.append(dfs(neighbor))
        return clone
    return dfs(node)
```

**java**

```java
import java.util.*;

public class Main {
    static Map<Node, Node> oldToNew = new HashMap<>();

    static Node cloneGraph(Node node) {
        if (node == null) return null;
        oldToNew.clear();
        return dfs(node);
    }

    static Node dfs(Node n) {
        if (oldToNew.containsKey(n)) return oldToNew.get(n);           // REUSE the existing clone
        Node clone = new Node(n.val);
        oldToNew.put(n, clone);                                          // store BEFORE recursing (breaks cycles)
        for (Node neighbor : n.neighbors) {
            clone.neighbors.add(dfs(neighbor));
        }
        return clone;
    }
}
```

**cpp**

```cpp
unordered_map<Node*, Node*> oldToNew;

Node* dfs(Node* n) {
    if (oldToNew.count(n)) return oldToNew[n];                          // REUSE the existing clone
    Node* clone = new Node(n->val);
    oldToNew[n] = clone;                                                   // store BEFORE recursing (breaks cycles)
    for (Node* neighbor : n->neighbors) {
        clone->neighbors.push_back(dfs(neighbor));
    }
    return clone;
}

Node* cloneGraph(Node* node) {
    if (!node) return nullptr;
    oldToNew.clear();
    return dfs(node);
}
```

### Why This Works

Storing the newly created clone in the map IMMEDIATELY, before recursing into its neighbors, is the critical detail that correctly handles cycles: if a neighbor eventually points back to the current node (directly or through further neighbors), that recursive call finds the ALREADY-CREATED (though not yet fully populated) clone in the map and simply returns it, breaking the cycle instead of recursing infinitely; every distinct original node is cloned exactly once, guaranteed by checking the map first.

> **Time and Space Complexity**
> 
> **Time:** O(nodes plus edges).  
> **Space:** O(nodes) for the map, plus recursion depth.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Clone fresh every time, no tracking | Infinite on any cycle | Unbounded recursion depth | Broken on cyclic graphs, not just inefficient. |
| Hash map from original to clone | O(nodes plus edges) | O(nodes) for the map | The expected, correct solution. |

---

## 11. Key Takeaways

Clone Graph is the foundational "deep copy with cycles" problem: a hash map tracking already-cloned nodes is not an optimization here, it is a correctness requirement.

### Common Mistakes

- Storing the new clone in the map AFTER recursing into its neighbors instead of BEFORE, which fails to break cycles correctly.
- Using node VALUES as the map key when values might not be unique in a more general version of this problem (though the standard version guarantees unique values).

### Edge Cases

| Case | Expected Behavior |
|---|---|
| A single node with no neighbors | Clone just that one node, with an empty neighbor list. |
| An empty graph (node is null) | Return null directly. |

### Interview Tips

Explicitly stating "store the clone in the map before recursing into neighbors, this is what correctly handles cycles" demonstrates understanding of the critical correctness detail, not just the general DFS/BFS idea.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"deep copy a graph that may contain cycles"**, think: DFS/BFS with a hash map from original nodes to their clones, checked before creating a new clone.

### Interview Follow-up Questions

- How would you implement this iteratively using an explicit stack or queue instead of recursion, to avoid potential stack overflow on very large graphs?

### Pattern Connections

- Copy List with Random Pointer, a very closely related "deep copy with a hash map to break cycles/shared references" problem.

> **Complexity Summary**
> 
> The naive clone-every-time approach is actually broken (infinite recursion) on cyclic graphs; the hash-map approach costs O(nodes plus edges), the standard correct and efficient solution.

---

## 12. Final Summary

- **Pattern:** DFS or BFS combined with a hash map tracking original-to-clone mappings.
- **Core Idea:** create and store a clone in the map BEFORE recursing into its neighbors, correctly breaking cycles.
- **Time:** infinite on any cycle for the naive approach, O(nodes plus edges) for the hash-map approach.
- **Space:** unbounded for the naive approach, O(nodes) for the hash-map approach.
- **Most Important Observation:** the hash map is a correctness requirement here (handling cycles), not merely a performance optimization.
- **Interview Difficulty:** a classic, foundational medium-level graph traversal problem.
- **One line memory trick:** map original to clone, check before creating.

---

# Practice in the code editor

## Problem

Given a reference of a node in a connected undirected graph, return a deep (clone) copy of the graph.

Each node in the graph contains a value (int) and a list (List[Node]) of its neighbors. A deep copy means every node of the copy is a brand new node, and the neighbor lists of the new nodes point only to new nodes, never to nodes of the original graph. The copy must have exactly the same structure as the original.

For simplicity, each node's value is the same as the node's index (1-indexed). For example, the first node has val == 1, the second node has val == 2, and so on. The graph is represented in the input and output by its adjacency list, where the i-th list describes the neighbors of the node with val == i. The given node is always the first node, with val = 1.

Notes:
- The graph is undirected, so if node a lists b as a neighbor then b also lists a.
- There are no repeated edges and no self loops, and every node is reachable from node 1.

Input format: the first line contains n, the number of nodes. Each of the next n lines describes one node, in order from node 1 to node n: the first number on the line is the count c of its neighbors, followed by the c neighbor values.

Output format: print the adjacency list of the cloned graph, one line per node from node 1 to node n. Each line contains that node's neighbor values sorted in ascending order and separated by spaces. A node without neighbors gives an empty line, and an empty graph (n = 0) prints nothing.

## Examples

**Example 1**

```
Input:  adjList = [[2,4],[1,3],[2,4],[1,3]]
Output: [[2,4],[1,3],[2,4],[1,3]]
```

There are 4 nodes in the graph. The 1st node (val = 1)'s neighbors are the 2nd node (val = 2) and the 4th node (val = 4). The 2nd node's neighbors are the 1st and 3rd nodes. The 3rd node's neighbors are the 2nd and 4th nodes. The 4th node's neighbors are the 1st and 3rd nodes. The clone has the same structure, so its adjacency list is printed unchanged.

## Constraints

- `The number of nodes in the graph is in the range [0, 100].`
- `1 <= Node.val <= 100`
- `Node.val is unique for each node.`
- `There are no repeated edges and no self-loops in the graph.`
- `The graph is connected and all nodes can be visited starting from the given node.`

## Hints

<details><summary>Hint 1</summary>

Use a hash map from original nodes to their clones.

</details>

<details><summary>Hint 2</summary>

Store a newly created clone in the map BEFORE recursing into its neighbors, to correctly handle cycles.

</details>

<details><summary>Hint 3</summary>

Check the map first on every visit; reuse an existing clone if found.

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
4
2 2 4
2 1 3
2 2 4
2 1 3
```

Expected output:

```
2 4
1 3
2 4
1 3
```

