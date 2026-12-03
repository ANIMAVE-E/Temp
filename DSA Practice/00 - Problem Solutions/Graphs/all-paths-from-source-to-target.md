# All Paths From Source to Target

Difficulty: **Intermediate** · Level 2 · 8 min read · Tags: graphs, backtracking, dfs · Category: Graphs

> Generating arbitrary sequences and validating them versus backtracking directly over the graph's real edges.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/all-paths-from-source-to-target  
Code editor: https://algorithmxlr8.io/solve-dsa/all-paths-from-source-to-target

## 1. Problem Statement

**Problem Summary:** Given a directed acyclic graph of n nodes labelled from 0 to n minus 1, return every possible path from node 0 to node n minus 1, in any order.

![](../images/all-paths-from-source-to-target/1786176710194-868914217.png)

*What goes in, what comes out*

| Field | Detail |
|---|---|
| Input | graph, an adjacency list where graph[i] lists every node reachable directly from node i. |
| Output | A list of paths, each path a sequence of nodes from 0 to n minus 1. |
| Constraint | The graph is guaranteed acyclic, so no path can loop back on itself. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Backtracking, building up a path one edge at a time, recording it whenever the target node is reached, then undoing the last step to try other branches. |
| Difficulty | Intermediate |
| Tags | Graphs, Backtracking, Depth First Search |
| Interview Focus | Recognising that since the graph is acyclic, a straightforward depth first search naturally enumerates every path without any risk of infinite loops. |

---

## 3. Understand the Problem

Since the graph has no cycles, every path from node 0 must eventually either reach node n minus 1 or run out of further nodes to visit, making a direct depth first exploration both safe and complete.

> **Imagine a city map made entirely of one way streets with no possible way to loop back to an earlier intersection. Listing every possible route from the start intersection to the destination means trying every street leading out of the current intersection, following it, and backtracking to try the next option once a route is fully explored.**
> 
> Analogy: Listing Every Route Through A One Way Street Map With No Loops

![](../images/all-paths-from-source-to-target/1786176711073-706853412.png)

*Two separate paths exist from node 0 to node 3, through node 1 and through node 2*

---

## 4. Understand with Examples

### Example: graph where 0 connects to 1 and 2, and both 1 and 2 connect to 3

| Step | Result |
|---|---|
| Path through 1 | 0, 1, 3 |
| Path through 2 | 0, 2, 3 |
| Answer | both paths |

### Example: graph with a single direct edge from 0 to 1, where n equals 2

| Step | Result |
|---|---|
| Only one path exists | 0, 1 |

### Edge case: node 0 has no outgoing edges at all, but n is greater than 1

Since node 0 cannot reach anywhere, no path exists at all, so the answer is an empty list.

---

## 5. How Should We Think?

Since the graph is guaranteed acyclic, there is no need to track visited nodes to avoid infinite loops, which makes the backtracking approach especially clean here.

> 💡 **How Should We Think?**
> 
> Observation 1: Every path starts at node 0, so the search naturally begins there with a path containing just that single node.  
>   
> Observation 2: At each node, trying every outgoing edge and recursively continuing the search from the node it leads to explores every possible continuation of the current path.  
>   
> Observation 3: The moment the current node being visited is the target, node n minus 1, the current path is complete and should be recorded as one valid answer.  
>   
> Observation 4: After exploring one branch fully, removing the last node added to the path, backtracking, allows the search to try the next available edge from the previous node, eventually covering every possible path.

![](../images/all-paths-from-source-to-target/1786176711741-883838121.png)

*Backtracking builds up a path by trying every outgoing edge, undoing the choice after exploring it*

Because the graph has no cycles, this straightforward backtracking search is guaranteed to terminate and naturally enumerates every path without extra bookkeeping.

---

## 6. Brute Force Solution

Generate arbitrary sequences of nodes starting at 0, and check afterward whether each sequence is a valid path using the real edges of the graph, ending at the target.

### Step by step algorithm

- Generate every possible sequence of distinct nodes starting with node 0.
- For each sequence, check whether every consecutive pair in it is actually connected by a real edge in the graph.
- Keep the sequence only if it is a valid path and ends exactly at node n minus 1.

![](../images/all-paths-from-source-to-target/1786176712377-659557699.png)

*Brute force, generate arbitrary node sequences and validate them against the real edges afterward*

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

bool isValidPath(vector<int>& seq, vector<vector<int>>& graph) {
    for (int i = 0; i + 1 < (int)seq.size(); i++) {
        bool found = false;
        for (int next : graph[seq[i]]) if (next == seq[i + 1]) found = true;
        if (!found) return false;                 // this consecutive pair is not a real edge
    }
    return true;
}

void generateSequences(vector<int>& current, int n, vector<vector<int>>& all) {
    if ((int)current.size() > n) return;
    all.push_back(current);
    for (int next = 0; next < n; next++) {
        bool used = false;
        for (int v : current) if (v == next) used = true;
        if (!used) {
            current.push_back(next);
            generateSequences(current, n, all);   // tries arbitrary next nodes, real edges or not
            current.pop_back();
        }
    }
}

vector<vector<int>> allPathsSourceTarget(vector<vector<int>>& graph) {
    int n = (int)graph.size();
    vector<vector<int>> allSeq;
    vector<int> current = {0};
    generateSequences(current, n, allSeq);
    vector<vector<int>> results;
    for (auto& seq : allSeq) {
        if (!seq.empty() && seq.back() == n - 1 && isValidPath(seq, graph)) results.push_back(seq);
    }
    return results;
}
```

**java**

```java
import java.util.*;

public class Main {
    boolean isValidPath(List<Integer> seq, int[][] graph) {
        for (int i = 0; i + 1 < seq.size(); i++) {
            boolean found = false;
            for (int next : graph[seq.get(i)]) if (next == seq.get(i + 1)) found = true;
            if (!found) return false;                  // this consecutive pair is not a real edge
        }
        return true;
    }

    void generateSequences(List<Integer> current, int n, List<List<Integer>> all) {
        if (current.size() > n) return;
        all.add(new ArrayList<>(current));
        for (int next = 0; next < n; next++) {
            if (!current.contains(next)) {
                current.add(next);
                generateSequences(current, n, all);    // tries arbitrary next nodes, real edges or not
                current.remove(current.size() - 1);
            }
        }
    }

    List<List<Integer>> allPathsSourceTarget(int[][] graph) {
        int n = graph.length;
        List<List<Integer>> allSeq = new ArrayList<>();
        generateSequences(new ArrayList<>(List.of(0)), n, allSeq);
        List<List<Integer>> results = new ArrayList<>();
        for (List<Integer> seq : allSeq) {
            if (!seq.isEmpty() && seq.get(seq.size() - 1) == n - 1 && isValidPath(seq, graph)) results.add(seq);
        }
        return results;
    }
}
```

**python**

```python
def is_valid_path(seq, graph):
    for i in range(len(seq) - 1):
        if seq[i + 1] not in graph[seq[i]]:
            return False               # this consecutive pair is not a real edge
    return True


def generate_sequences(current, n, all_seq):
    if len(current) > n:
        return
    all_seq.append(current[:])
    for nxt in range(n):
        if nxt not in current:
            current.append(nxt)
            generate_sequences(current, n, all_seq)   # tries arbitrary next nodes, real edges or not
            current.pop()


def all_paths_source_target(graph):
    n = len(graph)
    all_seq = []
    generate_sequences([0], n, all_seq)
    return [seq for seq in all_seq if seq and seq[-1] == n - 1 and is_valid_path(seq, graph)]
```

### Why the code is written this way

- Generating sequences of distinct nodes independently of the actual edges guarantees no valid path is missed, at the cost of also generating many invalid sequences.
- The separate validity check afterward filters out sequences that do not correspond to real edges in the graph.

---

## 7. Analyze the Brute Force

This eventually finds every valid path, since every possible sequence ending at the target is checked against the real edges.

> **Note**
> 
> **Time:** extremely large, generating every possible ordering of a subset of nodes before filtering is combinatorially explosive.  
> **Space:** also extremely large, for storing every generated sequence before filtering.

**Limitation:** the vast majority of generated sequences are not real paths at all, since they ignore the actual edges of the graph entirely until the validity check, wasting enormous effort.

---

## 8. Optimize the Solution

> 💡 **Why Following Real Edges Directly Is Far More Efficient**
> 
> Why generating arbitrary sequences is wasteful: the graph itself already tells us exactly which nodes can follow any given node, so there is no reason to consider a next node that is not actually connected by a real edge.  
>   
> What changes: build the path directly by following only real edges from the graph, using backtracking to explore every outgoing edge at each step, recording the path when the target is reached, and undoing the last step to try alternatives.

Start a path with just node 0. At the current last node in the path, if it is the target, record a copy of the path. Otherwise, for every real outgoing edge from this node, add that neighbour to the path, recurse, then remove it again before trying the next real outgoing edge.

---

## 9. Optimized Solution

Only real edges from the graph are ever followed, so no effort is spent considering or validating sequences that could never be actual paths.

### Dry run for graph where 0 connects to 1 and 2, both connect to 3

| Step | Path So Far | Action |
|---|---|---|
| start | 0 | try edge to 1 |
| at 1 | 0, 1 | try edge to 3 |
| at 3, the target | 0, 1, 3 | record this path, backtrack to 0, 1, then to just 0, try edge to 2 |

![](../images/all-paths-from-source-to-target/1786176713008-720403665.png)

*After recording a path, backtracking undoes the last step and explores the next available edge*

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

void backtrack(int node, int target, vector<vector<int>>& graph,
               vector<int>& path, vector<vector<int>>& results) {
    path.push_back(node);
    if (node == target) {
        results.push_back(path);
    } else {
        for (int next : graph[node]) {
            backtrack(next, target, graph, path, results);   // only ever follows real edges
        }
    }
    path.pop_back();
}

vector<vector<int>> allPathsSourceTarget(vector<vector<int>>& graph) {
    int n = (int)graph.size();
    vector<vector<int>> results;
    vector<int> path;
    backtrack(0, n - 1, graph, path, results);
    return results;
}
```

**java**

```java
import java.util.*;

public class Main {
    void backtrack(int node, int target, int[][] graph, List<Integer> path, List<List<Integer>> results) {
        path.add(node);
        if (node == target) {
            results.add(new ArrayList<>(path));
        } else {
            for (int next : graph[node]) {
                backtrack(next, target, graph, path, results);   // only ever follows real edges
            }
        }
        path.remove(path.size() - 1);
    }

    List<List<Integer>> allPathsSourceTarget(int[][] graph) {
        int n = graph.length;
        List<List<Integer>> results = new ArrayList<>();
        backtrack(0, n - 1, graph, new ArrayList<>(), results);
        return results;
    }
}
```

**python**

```python
def backtrack(node, target, graph, path, results):
    path.append(node)
    if node == target:
        results.append(path[:])
    else:
        for nxt in graph[node]:
            backtrack(nxt, target, graph, path, results)   # only ever follows real edges
    path.pop()


def all_paths_source_target(graph):
    n = len(graph)
    results = []
    backtrack(0, n - 1, graph, [], results)
    return results
```

### Why This Works

Since the search only ever moves to a node through a genuine edge from the graph's own adjacency list, every path built during the search is automatically valid, with no separate checking needed. Because the graph is acyclic, every branch of this search is guaranteed to terminate, either by reaching the target or by running out of further outgoing edges, ensuring every real path from source to target is discovered exactly once.

> **Note**
> 
> **Time:** proportional to the total number of paths found, times their average length, which is efficient since only real paths are ever built.  
> **Space:** O(n), for the recursion depth and the current path, not counting the space needed for the output.

---

## 10. Complexity Comparison

![](../images/all-paths-from-source-to-target/1786176713639-669007031.png)

*Backtracking never wastes time building sequences that are not real paths in the graph*

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Generate arbitrary sequences, then validate | combinatorially explosive | combinatorially explosive | Impractical beyond very small graphs. |
| Backtracking following real edges only | proportional to the actual paths found | O(n) | This is the expected solution for this problem. |

---

## 11. Key Takeaways

This problem is a clean introduction to backtracking directly on a graph's real structure, made especially simple by the guarantee that the graph has no cycles.

### Common Mistakes

- Adding a visited check that is not actually needed here, since the acyclic guarantee already prevents infinite loops.
- Forgetting to record a copy of the current path, rather than a reference to it, since the same list object continues being mutated during backtracking.
- Not removing the last node from the path after recursing, which would corrupt the path for sibling branches.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| n equal to 1, meaning source equals target | The single path containing just node 0 is the answer. |
| No path exists from source to target at all | The answer is an empty list. |
| Many different paths exist through a densely connected graph | Every one of them is discovered through backtracking. |

### Interview Tips

Mention early that the acyclic guarantee is what makes a visited set unnecessary here, since interviewers appreciate seeing that this specific problem constraint is being used deliberately, not just added out of habit.

> **Note**
> 
> If the interviewer asks **"what would you need to change if the graph could contain cycles"**, think: a visited set tracking the current path would be needed to avoid infinite loops, removing a node from that set on backtracking, exactly like standard cycle safe path enumeration.

### Interview Follow-up Questions

- How would this change if the graph could contain cycles?
- How would you find only the shortest path instead of every possible path?
- Can you solve this iteratively using an explicit stack instead of recursion?

### Pattern Connections

- Word Search and other backtracking problems, which use the same build, record, and undo structure over a different kind of search space.
- Reconstruct Itinerary, which also explores graph paths through backtracking, with an added ordering requirement on which edges to try first.

> **Note**
> 
> Brute force: combinatorially explosive time and space. Optimized: time proportional to the actual number of paths, O(n) extra space.

---

## 12. Final Summary

- **Pattern:** backtracking directly over the graph's real edges, recording a path whenever the target is reached.
- **Core Idea:** since the graph is acyclic, following every real outgoing edge and undoing the last step after exploring it safely enumerates every path.
- **Time:** combinatorially explosive for the brute force, proportional to the actual paths found for the optimized version.
- **Space:** combinatorially explosive for the brute force, O(n) for the optimized version, excluding output.
- **Most Important Observation:** the acyclic guarantee removes the need for any visited tracking, since no branch of the search can loop forever.
- **Interview Difficulty:** easy to medium, a clean first exposure to backtracking directly on a graph structure.
- **One line memory trick:** follow only real edges, record on reaching the target, undo the last step to try the next edge.

---

# Practice in the code editor

## Problem

Given a directed acyclic graph (DAG) of n nodes labeled from 0 to n - 1, find all possible paths from node 0 to node n - 1 and return them in any order.

The graph is given as follows: graph[i] is a list of all nodes you can visit from node i (i.e., there is a directed edge from node i to node graph[i][j]).

A path starts at node 0, follows directed edges and ends at node n - 1. Because the graph has no cycles, every path is finite and never visits a node twice. Different paths may share nodes and edges; each distinct sequence of nodes counts once.

On LeetCode the paths may be returned in any order. This judge expects them in lexicographic order: compare two paths node by node as integers, and the path with the smaller node at the first position where they differ comes first. Note that the lists graph[i] are not necessarily sorted.

Input format: the first line contains n. Each of the next n lines describes one node, in order from node 0 to node n - 1, as k v1 v2 ... vk: the number k of outgoing edges followed by the nodes they point to. A node with no outgoing edges is the line 0.

Output format: print every path on its own line, with its nodes separated by spaces, in lexicographic order.

## Examples

**Example 1**

```
Input:  graph = [[1,2],[3],[3],[]]
Output: [[0,1,3],[0,2,3]]
```

There are two paths: 0 -> 1 -> 3 and 0 -> 2 -> 3.
**Example 2**

```
Input:  graph = [[4,3,1],[3,2,4],[3],[4],[]]
Output: [[0,1,2,3,4],[0,1,3,4],[0,1,4],[0,3,4],[0,4]]
```

Five paths reach node 4: 0 -> 4, 0 -> 3 -> 4, 0 -> 1 -> 3 -> 4, 0 -> 1 -> 2 -> 3 -> 4 and 0 -> 1 -> 4. Sorted node by node they are printed starting with 0 1 2 3 4 and ending with 0 4.
**Example 3**

```
Input:  graph = [[1,2,3],[2],[3],[]]
Output: [[0,1,2,3],[0,2,3],[0,3]]
```

From node 0 you can go through 1 and 2, through 2 only, or straight to 3.

## Constraints

- `n == graph.length`
- `2 <= n <= 15`
- `0 <= graph[i][j] < n`
- `graph[i][j] != i (i.e., there will be no self-loops)`
- `All the elements of graph[i] are unique`
- `The input graph is guaranteed to be a DAG`

## Hints

<details><summary>Hint 1</summary>

Since there are no cycles, plain DFS is enough.

</details>

<details><summary>Hint 2</summary>

Keep the current path and add it to the answer at node n - 1.

</details>

<details><summary>Hint 3</summary>

Backtrack by removing the last node after each recursive call.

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
2 1 2
1 3
1 3
0
```

Expected output:

```
0 1 3
0 2 3
```

