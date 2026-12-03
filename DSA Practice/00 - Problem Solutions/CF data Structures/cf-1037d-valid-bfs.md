# Valid BFS?

Difficulty: **Intermediate** · Level 3 · 9 min read · Tags: dfs-and-similar, graphs, shortest-paths, trees · Category: CF data Structures

> Checking whether a proposed sequence of tree nodes could be produced by breadth first search from node 1, by sorting each node's children by their proposed position and simulating.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1037d-valid-bfs  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1037d-valid-bfs

## 1. Problem Statement

We are given a tree with n nodes, along with a proposed sequence listing all n nodes exactly once. Breadth first search starting from node 1 always visits node 1 first, then works through the remaining nodes level by level, but whenever a node has several unvisited neighbors at once, the order those neighbors get visited in is not fixed, so different tie breaking choices can produce different valid printed sequences. We need to determine whether the given proposed sequence could actually be produced by breadth first search starting from node 1, for some valid choice of tie breaking at every step.

![Breadth first search from node 1 can produce several different valid orders depending on how ties are broken.](../images/cf-1037d-valid-bfs/1786229026410-757671367.png)

*Breadth first search from node 1 can produce several different valid orders depending on how ties are broken.*

| Field | Detail |
|---|---|
| Problem Summary | Determine whether a given sequence of all n tree nodes could be produced by breadth first search starting from node 1. |
| Input | First line has n. Next n minus 1 lines describe the tree's edges. Last line has the proposed sequence of n distinct node indices. |
| Output | Yes if the sequence is a valid breadth first search order, otherwise No. |
| Constraints | 1 <= n <= 200000, and the given edges always form a valid tree. |
| Requirements | The sequence must start at node 1, and every node must appear in a position consistent with some valid breadth first search tie breaking order. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Root the tree, sort each node's children by their proposed position, then simulate and verify. |
| Difficulty | Intermediate |
| Tags | DFS and Similar, Graphs, Shortest Paths, Trees |
| Interview Focus | Recognizing that once each node's true children are known, sorting them by their position in the proposed sequence turns the many possible tie breaking orders into one single, checkable canonical order. |

---

## 3. Understand the Problem

Rooting the tree at node 1 gives every other node exactly one true parent, fixed by the tree's actual structure regardless of any particular breadth first search run. Breadth first search always fully finishes discovering one node's children before moving on to discover the next node's children, and it never reorders which nodes belong to which level. This means that in any valid order, a node's children must appear as one unbroken block of positions, sitting immediately after all the positions already used up by earlier nodes, with the exact order within that block being flexible, but the block itself being forced together.

> **A Simple Way to Picture This**
> 
> Picture a growing waiting line where people are served strictly in the order they joined, and whenever someone is served, all of their own guests join the very back of the line together, though the guests can be lined up among themselves in any order they like. Checking whether a specific final serving order is possible is really about checking that everyone's guests always show up together as one unbroken cluster, right where the back of the line was at that exact moment.

---

## 4. Understand with Examples

### Example: a valid order

With node 1 connected to nodes 2 and 3, and node 2 connected to node 4, the sequence 1, 2, 3, 4 is valid, since node 1's children 2 and 3 occupy the very next two positions right after node 1, and node 2's only child, 4, occupies the position right after that, which is exactly where breadth first search would place it.

![A node's children can appear in any order among themselves, but they must all sit together right after everything already discovered.](../images/cf-1037d-valid-bfs/1786229028797-172715755.png)

*A node's children can appear in any order among themselves, but they must all sit together right after everything already discovered.*

### Example: an invalid order

With the same tree, the sequence 1, 2, 4, 3 is not valid, since node 4 is a child of node 2, but it appears before node 3, which is also a direct child of node 1 and should have been fully accounted for at the same level as node 2 before any of node 2's own children could appear.

---

## 5. How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: rooting the tree at node 1 gives every node a single, fixed true parent, completely independent of any particular breadth first search run.  
>   
> Observation 2: in any valid order, a node's children must occupy one unbroken block of positions, and this block must start exactly where the previous node's children block ended.  
>   
> Observation 3: sorting each node's children by their position in the proposed sequence gives one specific, canonical order, and if the sequence is valid at all, this canonical order must be consistent with it.  
>   
> Observation 4: simulating breadth first search using this canonical child order, and checking that every child lands exactly where expected, is enough to confirm or reject the whole sequence in one pass.

![Sorting each node's children by their proposed position turns many possible tie breaking choices into one single order worth checking.](../images/cf-1037d-valid-bfs/1786229031275-409436206.png)

*Sorting each node's children by their proposed position turns many possible tie breaking choices into one single order worth checking.*

This turns a problem that looks like it needs considering every possible tie breaking choice into simulating just one specific, canonical version of breadth first search.

---

## 6. Brute Force Solution

A more direct but hopelessly slow way to think about this is to generate every possible valid breadth first search order by trying every possible tie breaking choice at each step, and then check whether the given sequence appears anywhere among them.

### Step by step algorithm

- Start breadth first search from node 1 with an empty collection of resulting orders.
- Whenever a node has multiple unvisited neighbors, recursively try every possible ordering of those neighbors.
- Continue this recursive process until every node has been visited, recording each complete order produced this way.
- Check whether the given proposed sequence matches any of these generated orders.

![Generating every possible tie breaking order eventually covers every valid sequence, but the number of possibilities can grow factorially.](../images/cf-1037d-valid-bfs/1786229033766-828270938.png)

*Generating every possible tie breaking order eventually covers every valid sequence, but the number of possibilities can grow factorially.*

**python**

```python
from itertools import permutations


def all_valid_orders(n, adj):
    results = set()

    def rec(queue, order, visited):
        if not queue:
            results.add(tuple(order))
            return
        v = queue[0]
        rest = queue[1:]
        neighbors = [u for u in adj[v] if not visited[u]]
        # trying every possible tie breaking order among the neighbors
        # is correct but explodes far too quickly to ever finish
        for perm in set(permutations(neighbors)):
            new_visited = dict(visited)
            for u in perm:
                new_visited[u] = True
            rec(rest + list(perm), order + [v], new_visited)

    visited = {i: False for i in range(n + 1)}
    visited[1] = True
    rec([1], [], visited)
    return results


def main():
    n = int(input())
    adj = [[] for _ in range(n + 1)]
    for _ in range(n - 1):
        x, y = map(int, input().split())
        adj[x].append(y)
        adj[y].append(x)
    a = list(map(int, input().split()))

    valid_orders = all_valid_orders(n, adj)
    print("Yes" if tuple(a) in valid_orders else "No")


if __name__ == "__main__":
    main()
```

**java**

```java
// Generating every possible valid BFS order by trying every tie
// breaking choice at each step is only shown conceptually here, since
// the number of possible orders can grow factorially with n.
public class Main {
    public static void main(String[] args) {
        // A real brute force would recursively try every ordering of
        // each node's unvisited neighbors, collect every resulting
        // valid order, and check whether the given order is among them.
        // See the optimized solution for the actual efficient approach.
    }
}
```

**cpp**

```cpp
// Generating every possible valid BFS order by trying every tie
// breaking choice at each step is only shown conceptually here, since
// the number of possible orders can grow factorially with n.
int main() {
    // A real brute force would recursively try every ordering of
    // each node's unvisited neighbors, collect every resulting
    // valid order, and check whether the given order is among them.
    // See the optimized solution for the actual efficient approach.
    return 0;
}
```

### Why the code is written this way

- Trying every possible tie breaking choice directly matches the flexibility allowed by the breadth first search definition, making correctness obvious.
- A node with many unvisited neighbors at once contributes a factorial number of possible orderings just by itself.
- Across the whole tree, the total number of possible valid orders can explode far beyond anything practical to generate.

---

## 7. Analyze the Brute Force

This method is correct, since it genuinely generates every possible valid breadth first search order before checking whether the given sequence is among them.

> **Time and Space Complexity**
> 
> Time: up to O(n factorial) in the worst case, since ties can compound across many nodes at once.  
> Space: O(n factorial), to store every generated order.

With n allowed up to 200000, generating every possible order is completely infeasible, so this only helps confirm correctness on the tiniest of trees.

---

## 8. Optimize the Solution

Instead of generating every possible tie breaking order, we fix one specific canonical order for each node's children, based directly on the proposed sequence itself, and simulate breadth first search using only that one order.

- Root the tree at node 1 using a standard traversal, recording each node's true parent.
- Record the position of every node within the proposed sequence.
- For every node, sort its children according to their recorded positions in the proposed sequence.
- Simulate breadth first search using this fixed child order, checking at every step that each child lands exactly at the next expected position, and reject the sequence immediately if any mismatch is found.

---

## 9. Optimized Solution

### Dry run on the invalid example

With node 1's children being 2 and 3, and node 2's only child being 4, sorting node 1's children by their position in the sequence 1, 2, 4, 3 keeps them in the order 2 then 3, since 2 appears before 3. Simulating breadth first search expects position 1 to be 2, which matches, and position 2 to be 3, but the actual sequence has 4 at position 2 instead, immediately revealing the mismatch and confirming the sequence is invalid.

### Why This Works

Since a node's children must always appear together as one unbroken block immediately following everything already discovered before them, checking against the specific order obtained by sorting children according to the proposed sequence itself is both necessary and sufficient. If the proposed sequence is valid at all, this sorted order must already match it exactly, since any true valid tie breaking choice consistent with the given sequence has to place the children in precisely that relative order. Simulating breadth first search with this one fixed canonical order and checking every position is enough to confirm the entire sequence in a single pass.

![Sorting each node's children by their proposed position gives one canonical order, and simulating breadth first search with it checks the entire sequence in one pass.](../images/cf-1037d-valid-bfs/1786229036300-248362106.png)

*Sorting each node's children by their proposed position gives one canonical order, and simulating breadth first search with it checks the entire sequence in one pass.*

### Code walkthrough

**python**

```python
from collections import deque


def main():
    n = int(input())
    adj = [[] for _ in range(n + 1)]
    for _ in range(n - 1):
        x, y = map(int, input().split())
        adj[x].append(y)
        adj[y].append(x)
    a = list(map(int, input().split()))

    if a[0] != 1:
        print("No")
        return

    parent = [0] * (n + 1)
    visited = [False] * (n + 1)
    visited[1] = True
    dq = deque([1])
    while dq:
        v = dq.popleft()
        for u in adj[v]:
            if not visited[u]:
                visited[u] = True
                parent[u] = v
                dq.append(u)

    pos = [0] * (n + 1)
    for i, v in enumerate(a):
        pos[v] = i

    children = [[] for _ in range(n + 1)]
    for v in range(2, n + 1):
        children[parent[v]].append(v)
    for v in range(1, n + 1):
        children[v].sort(key=lambda c: pos[c])

    timer = 1
    q = deque([1])
    ok = True
    while q and ok:
        v = q.popleft()
        for c in children[v]:
            if pos[c] != timer:
                ok = False
                break
            timer += 1
            q.append(c)

    print("Yes" if ok else "No")


if __name__ == "__main__":
    main()
```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int n = sc.nextInt();
        List<List<Integer>> adj = new ArrayList<>();
        for (int i = 0; i <= n; i++) adj.add(new ArrayList<>());
        for (int i = 0; i < n - 1; i++) {
            int x = sc.nextInt(), y = sc.nextInt();
            adj.get(x).add(y);
            adj.get(y).add(x);
        }
        int[] a = new int[n];
        for (int i = 0; i < n; i++) a[i] = sc.nextInt();

        if (a[0] != 1) { System.out.println("No"); return; }

        int[] parent = new int[n + 1];
        boolean[] visited = new boolean[n + 1];
        visited[1] = true;
        Deque<Integer> bfsQueue = new ArrayDeque<>();
        bfsQueue.add(1);
        while (!bfsQueue.isEmpty()) {
            int v = bfsQueue.poll();
            for (int u : adj.get(v)) {
                if (!visited[u]) {
                    visited[u] = true;
                    parent[u] = v;
                    bfsQueue.add(u);
                }
            }
        }

        int[] pos = new int[n + 1];
        for (int i = 0; i < n; i++) pos[a[i]] = i;

        List<List<Integer>> children = new ArrayList<>();
        for (int i = 0; i <= n; i++) children.add(new ArrayList<>());
        for (int v = 2; v <= n; v++) children.get(parent[v]).add(v);
        for (int v = 1; v <= n; v++) children.get(v).sort((x, y) -> pos[x] - pos[y]);

        int timer = 1;
        boolean ok = true;
        Deque<Integer> simQueue = new ArrayDeque<>();
        simQueue.add(1);
        while (!simQueue.isEmpty() && ok) {
            int v = simQueue.poll();
            for (int c : children.get(v)) {
                if (pos[c] != timer) { ok = false; break; }
                timer++;
                simQueue.add(c);
            }
        }

        System.out.println(ok ? "Yes" : "No");
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;
    vector<vector<int>> adj(n + 1);
    for (int i = 0; i < n - 1; i++) {
        int x, y;
        cin >> x >> y;
        adj[x].push_back(y);
        adj[y].push_back(x);
    }
    vector<int> a(n);
    for (auto& x : a) cin >> x;

    if (a[0] != 1) { cout << "No\n"; return 0; }

    vector<int> parent(n + 1, 0);
    vector<bool> visited(n + 1, false);
    visited[1] = true;
    queue<int> bfsQueue;
    bfsQueue.push(1);
    while (!bfsQueue.empty()) {
        int v = bfsQueue.front(); bfsQueue.pop();
        for (int u : adj[v]) {
            if (!visited[u]) {
                visited[u] = true;
                parent[u] = v;
                bfsQueue.push(u);
            }
        }
    }

    vector<int> pos(n + 1);
    for (int i = 0; i < n; i++) pos[a[i]] = i;

    vector<vector<int>> children(n + 1);
    for (int v = 2; v <= n; v++) children[parent[v]].push_back(v);
    for (int v = 1; v <= n; v++)
        sort(children[v].begin(), children[v].end(), [&](int x, int y) { return pos[x] < pos[y]; });

    int timer = 1;
    bool ok = true;
    queue<int> simQueue;
    simQueue.push(1);
    while (!simQueue.empty() && ok) {
        int v = simQueue.front(); simQueue.pop();
        for (int c : children[v]) {
            if (pos[c] != timer) { ok = false; break; }
            timer++;
            simQueue.push(c);
        }
    }

    cout << (ok ? "Yes" : "No") << "\n";
    return 0;
}
```

---

## 10. Further Optimization (If Possible)

Since every node and every edge is only ever processed a small, constant number of times across rooting the tree, sorting children, and simulating the final check, this approach already runs in the minimum possible time relative to the size of the tree.

> **Why There Is Nothing Left to Improve**
> 
> Every node and edge is visited a small, fixed number of times across the whole process, which already matches the minimum possible work relative to the size of the input tree.

---

## 11. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (generate every tie breaking order) | O(n factorial) | O(n factorial) | Only useful for confirming correctness on tiny trees, utterly infeasible otherwise. |
| Optimized (canonical child order plus simulation) | O(n log n) | O(n) | The expected answer, dominated by sorting each node's children. |

---

## 12. Key Takeaways

The core idea is that even though breadth first search allows many different tie breaking choices, checking one specific candidate sequence only ever requires testing against the single canonical order that the sequence itself implies.

### Common Mistakes

- Forgetting to check that the sequence actually starts at node 1 before doing any further work.
- Confusing the tree's true parent and child relationships with the order nodes happen to appear in the proposed sequence.
- Not sorting each node's children by their proposed position before simulating, which breaks the entire correctness of the check.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| A single node tree | The sequence containing just that one node is automatically valid. |
| A tree that is just a straight line | There are no real ties to break, so exactly one valid order exists. |
| A node with many children | Any relative ordering of those children among themselves is acceptable, as long as they stay together as one block. |
| A sequence that does not start at node 1 | Immediately rejected, since breadth first search always begins at node 1 by definition. |

### Interview Tips

This problem is a strong test of recognizing that verifying one specific candidate against a flexible process is often much simpler than generating every possible outcome of that process. Explaining why sorting children by their proposed position gives the one order that must be checked, rather than trying every tie breaking possibility, shows strong structural insight.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says do you need to check every possible tie breaking order, think about whether the proposed sequence itself already tells you exactly which order to check against.  
> If they say why must a node's children form one unbroken block, think about how breadth first search processes one node's discoveries completely before moving to the next.  
> If they say what if the graph were not guaranteed to be a tree, think about how cycles could create multiple different parents for the same node.

### Interview Follow up Questions

- How would you count the total number of valid breadth first search orders for a given tree instead of just checking one candidate?
- How would the approach change if the traversal were depth first search instead of breadth first search?
- What would need to change if the graph were not guaranteed to be a tree, but any general connected graph?

### Pattern Connections

- Any problem where checking one specific candidate solution is far easier than generating every possible outcome of a flexible process.
- Tree traversal problems where fixing a canonical child order removes ambiguity from an otherwise flexible visiting order.
- Simulation based verification problems where a single pass against a precomputed canonical structure confirms or rejects an entire candidate.

> **Complexity Summary**
> 
> The optimized method runs in O(n log n) time, dominated by sorting each node's children by their proposed position, with O(n) space for the tree structure and position tracking.

---

## 13. Final Summary

- Pattern: root the tree, sort each node's children by their proposed position, then simulate and verify.
- Core Idea: a node's children must always appear together as one unbroken block in any valid order, so sorting them by their proposed position gives the one canonical order that must be checked against the entire sequence.
- Time: O(n log n) for the optimized method, O(n factorial) for the brute force method.
- Space: O(n) for the optimized method, O(n factorial) for the brute force method.
- Most Important Observation: checking one specific candidate sequence only ever requires testing against the single canonical order that sequence itself implies, not every possible tie breaking choice.
- Interview Difficulty: intermediate, a clean example of turning verification of a flexible process into checking one fixed canonical version of it.
- One line memory trick: sort children by where they appear, then simulate and see if every position lines up.

---

# Practice in the code editor

## Problem

The BFS algorithm is defined as follows.
1. Consider an undirected graph with vertices numbered from 1 to n. Initialize q as a new queue containing only vertex 1, and mark vertex 1 as used.
2. Extract a vertex v from the head of the queue q.
3. Print the index of vertex v.
4. Iterate in arbitrary order through all vertices u that are neighbours of v and are not marked as used yet. Mark u as used and insert it into the tail of the queue q.
5. If the queue is not empty, continue from step 2.
6. Otherwise finish.

Since the order of choosing neighbours of each vertex can vary, there may be several sequences that BFS can print.

You are given a tree (an undirected graph with exactly one simple path between any two vertices) and a sequence of n distinct vertex indices. Check whether the sequence corresponds to some valid BFS traversal of the tree starting from vertex 1.

Input format: The first line contains n, the number of vertices. Each of the next n - 1 lines contains two integers x and y, an edge of the tree. The last line contains n distinct integers a_1, a_2, ..., a_n, the sequence to check.

Output format: Print Yes if the sequence is a valid BFS order, otherwise print No.

## Examples

**Example 1**

```
Input:  n = 4, edges = [[1,2],[1,3],[2,4]], sequence = [1,2,3,4]
Output: Yes
```

BFS from 1 can add 2 and then 3 to the queue. Vertex 2 then adds 4, so the printed order is 1, 2, 3, 4.
**Example 2**

```
Input:  n = 4, edges = [[1,2],[1,3],[2,4]], sequence = [1,2,4,3]
Output: No
```

Both neighbours 2 and 3 of vertex 1 enter the queue before 4 does, so 3 must be printed before 4.
**Example 3**

```
Input:  n = 4, edges = [[1,2],[1,3],[2,4]], sequence = [1,3,2,4]
Output: Yes
```

Vertex 1 can add 3 before 2. Then 3 adds nothing and 2 adds 4, giving 1, 3, 2, 4.

## Constraints

- `1 <= n <= 2 * 10^5`
- `1 <= x, y <= n`
- `The edges form a tree`
- `1 <= a_i <= n and all a_i are distinct`

## Hints

<details><summary>Hint 1</summary>

Root the tree at node 1 to get each node's true parent, independent of the proposed sequence.

</details>

<details><summary>Hint 2</summary>

Record each node's position in the proposed sequence, then sort every node's children by that position -- this gives one canonical child order.

</details>

<details><summary>Hint 3</summary>

Simulate BFS using this canonical order; if every child lands exactly at the next expected position, the sequence is valid.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;
    vector<vector<int>> adj(n + 1);
    for (int i = 0; i < n - 1; i++) {
        int x, y;
        cin >> x >> y;
        adj[x].push_back(y);
        adj[y].push_back(x);
    }
    vector<int> a(n);
    for (auto& x : a) cin >> x;

    // Write your solution here.
    // Root at 1, sort each node's children by proposed position, simulate BFS and verify.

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
        List<List<Integer>> adj = new ArrayList<>();
        for (int i = 0; i <= n; i++) adj.add(new ArrayList<>());
        for (int i = 0; i < n - 1; i++) {
            int x = sc.nextInt(), y = sc.nextInt();
            adj.get(x).add(y);
            adj.get(y).add(x);
        }
        int[] a = new int[n];
        for (int i = 0; i < n; i++) a[i] = sc.nextInt();

        // Write your solution here.
        // Root at 1, sort each node's children by proposed position, simulate BFS and verify.
    }
}

```

**python**

```python
def main():
    n = int(input())
    adj = [[] for _ in range(n + 1)]
    for _ in range(n - 1):
        x, y = map(int, input().split())
        adj[x].append(y)
        adj[y].append(x)
    a = list(map(int, input().split()))

    # Write your solution here.
    # Root at 1, sort each node's children by proposed position, simulate BFS and verify.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(lines[0]);
const adj = Array.from({ length: n + 1 }, () => []);
for (let i = 1; i < n; i++) {
  const [x, y] = lines[i].split(' ').map(Number);
  adj[x].push(y);
  adj[y].push(x);
}
const a = lines[n].split(' ').map(Number);

// Write your solution here.
// Root at 1, sort each node's children by proposed position, simulate BFS and verify.

```

## Sample test cases

**Test 1**

Input:

```
4
1 2
1 3
2 4
1 2 3 4
```

Expected output:

```
Yes
```
**Test 2**

Input:

```
4
1 2
1 3
2 4
1 2 4 3
```

Expected output:

```
No
```

