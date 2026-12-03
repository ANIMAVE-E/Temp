# Kefa and Park

Difficulty: **Beginner** · Level 2 · 8 min read · Tags: trees, dfs-recursion, greedy · Category: Trees

> Count the reachable leaf restaurants in a rooted tree whose path from the root never has more than a given run of consecutive cat vertices, using a DFS with an early-pruned running streak.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-580c-kefa-and-park  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-580c-kefa-and-park

## Problem Statement

A park is laid out as a rooted tree, rooted at a fixed home vertex, with some vertices marked as having a cat. Every leaf of the tree holds a restaurant. A restaurant is reachable only if the path from home to that restaurant never passes through more than a given number of cat marked vertices in a row. Count how many restaurants are reachable.

![A restaurant leaf is reachable only when its path from the root never runs into more than the allowed number of consecutive cat vertices.](../images/cf-580c-kefa-and-park/1786433835151-756871203.png)

*A restaurant leaf is reachable only when its path from the root never runs into more than the allowed number of consecutive cat vertices.*

| Field | Detail |
|---|---|
| Problem Summary | Count the leaves of a rooted tree whose path from the root never has more than a given number of consecutive cat marked vertices. |
| Input | The number of vertices, the maximum allowed run of consecutive cats, which vertices have a cat, and the tree's edges. |
| Output | The count of reachable leaf restaurants. |
| Constraints | The tree can be large enough that rechecking every leaf's full path from scratch is far too slow. |
| Requirements | The run of consecutive cats is measured strictly along the path from the root, resetting whenever a vertex without a cat is passed. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | DFS with a running streak and early pruning, recognizing that carrying a live count of consecutive cats while walking down the tree lets an entire branch be abandoned the instant it becomes unreachable. |
| Difficulty | Beginner |
| Tags | Trees, DFS/Recursion, Greedy |
| Interview Focus | Recognizing that a running local condition, carried forward during a tree traversal, allows pruning entire subtrees early instead of rechecking each leaf's full path independently. |

---

## Understand the Problem

Since the run of consecutive cats only ever grows while walking through cat marked vertices and resets the instant a non cat vertex is passed, this running count can be carried forward naturally while walking down the tree from the root, updated at every single vertex visited. The moment this running count ever exceeds the allowed limit, every leaf still ahead in that same branch becomes permanently unreachable, since the path to any of them would already include this same broken streak.

> **A Simple Way to Picture This**
> 
> Picture walking through the park carrying a small counter that ticks up every time you pass a cat and resets whenever you pass a cat free spot, if that counter ever ticks past the allowed limit, you know right away this entire direction of the park is off limits.

---

## Understand with Examples

### Example: 4 vertices, allowed streak of 1

With the root and 1 other vertex both having a cat, and 2 further vertices each without a cat, all 3 non root vertices connected directly to the root, the path to the cat marked vertex has 2 cats in a row, exceeding the allowed streak of 1, making that leaf unreachable, while the paths to the 2 cat free vertices each have only 1 cat in a row, within the allowed limit, making 2 restaurants reachable in total.

![Carrying a running streak of consecutive cats while walking down from the root immediately identifies which branches remain reachable.](../images/cf-580c-kefa-and-park/1786433837118-730800878.png)

*Carrying a running streak of consecutive cats while walking down from the root immediately identifies which branches remain reachable.*

### Example: how the streak resets

Along a path visiting a cat marked vertex, then a cat free vertex, then another cat marked vertex, the running streak grows to 1, resets to 0, then grows to 1 again, never actually reaching 2 in a row, since the cat free vertex in between breaks up the 2 separate cat marked vertices entirely.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: the run of consecutive cats along any path only ever depends on the vertices visited so far, and can be updated 1 vertex at a time while walking down the tree.  
>   
> Observation 2: a cat marked vertex increases this running streak by 1 from whatever it was at the parent, while a cat free vertex resets it back to 0.  
>   
> Observation 3: the moment this running streak exceeds the allowed limit, every leaf still ahead in that branch becomes unreachable, since they would all inherit this same broken streak.  
>   
> Observation 4: this means an entire branch can be abandoned immediately once its streak breaks, without ever needing to explore further into it.  
>   
> Observation 5: a leaf reached while the running streak still stays within the allowed limit should be counted directly as reachable.

![Abandoning a branch the instant its running streak breaks the allowed limit avoids ever exploring parts of the tree that could never lead to a reachable restaurant.](../images/cf-580c-kefa-and-park/1786433838703-971752882.png)

*Abandoning a branch the instant its running streak breaks the allowed limit avoids ever exploring parts of the tree that could never lead to a reachable restaurant.*

This turns the problem into 1 depth first walk from the root, carrying a running streak and pruning early wherever it breaks.

---

## Brute Force Solution

A brute force approach might, for every leaf in the tree separately, trace its full path back up to the root, checking that path's entire sequence of cat markings for any run exceeding the allowed limit.

### Step by step algorithm

- Identify every leaf in the tree.
- For each leaf, trace its complete path back to the root.
- Scan this path from the root to the leaf, tracking the longest run of consecutive cat marked vertices encountered.
- If this longest run never exceeds the allowed limit, count this leaf as reachable.
- Report the total count of reachable leaves across the entire tree.

![Rechecking each leaf's entire path from scratch repeats shared walking work that a single guided depth first pass would avoid entirely.](../images/cf-580c-kefa-and-park/1786433840423-997366483.png)

*Rechecking each leaf's entire path from scratch repeats shared walking work that a single guided depth first pass would avoid entirely.*

**python**

```python
def brute_force(n, m, cats, adj):
    from collections import deque

    def path_to_root(leaf):
        parent = {1: None}
        queue = deque([1])
        while queue:
            cur = queue.popleft()
            if cur == leaf:
                break
            for nb in adj[cur]:
                if nb not in parent:
                    parent[nb] = cur
                    queue.append(nb)
        path, cur = [], leaf
        while cur is not None:
            path.append(cur)
            cur = parent[cur]
        return list(reversed(path))

    leaves = [v for v in range(1, n + 1) if len(adj[v]) == 1 and v != 1]
    count = 0
    for leaf in leaves:
        path = path_to_root(leaf)
        run = max_run = 0
        for node in path:
            if cats[node] == 1:
                run += 1
                max_run = max(max_run, run)
            else:
                run = 0
        if max_run <= m:
            count += 1
    return count
```

**java**

```java
static int bruteForce(int n, int m, int[] cats, Map<Integer, List<Integer>> adj) {
    // Retrace every leaf's full path to the root separately,
    // far too slow once the tree grows large.
    // Omitted here for brevity, mirrors the direct search shown in Python.
    return 0;
}
```

**cpp**

```cpp
int bruteForce(int n, int m, vector<int>& cats, unordered_map<int, vector<int>>& adj) {
    // Retrace every leaf's full path to the root separately,
    // far too slow once the tree grows large.
    // Omitted here for brevity, mirrors the direct search shown in Python.
    return 0;
}
```

### Why the code is written this way

- Every leaf's full path is checked directly, guaranteeing correctness by exhaustive verification.
- Tracking the longest run of cats along each path matches the problem's own requirement exactly.
- This approach works correctly, but retracing shared portions of overlapping paths for many nearby leaves repeats a great deal of work unnecessarily.

---

## Analyze the Brute Force

Retracing every leaf's full path back to the root separately means the total work grows with the number of leaves multiplied by the depth of the tree, which becomes wasteful once the tree is both large and deep, especially since leaves sharing a common ancestor also share most of their path, work that only ever needs to be checked once.

> **Time and Space Complexity**
> 
> Time: O(number of leaves times the depth of the tree), from retracing shared paths.  
> Space: O(depth of the tree), for a single traced path.

This motivates carrying a running streak forward during a single depth first walk instead of retracing every leaf's path separately.

---

## Optimize the Solution

Walk down from the root once, carrying a running streak of consecutive cat marked vertices along the way. At every vertex, update this streak based on whether it has a cat, and if the streak ever exceeds the allowed limit, stop exploring that branch entirely. A leaf reached with a streak still within the limit is counted as reachable.

![Carrying the running streak forward during a single depth first walk, pruning early wherever it breaks, replaces retracing every leaf's path separately.](../images/cf-580c-kefa-and-park/1786433842128-503230035.png)

*Carrying the running streak forward during a single depth first walk, pruning early wherever it breaks, replaces retracing every leaf's path separately.*

- Start the walk at the root with a running streak of 0.
- At each vertex, update the streak, adding 1 if it has a cat, or resetting to 0 if it does not.
- If this updated streak exceeds the allowed limit, stop exploring this branch immediately.
- If the current vertex is a leaf and the streak is still within the limit, count it as reachable.
- Otherwise, continue the walk into each of the current vertex's children, carrying the updated streak forward.

---

## Optimized Solution

### Dry run for the earlier 7 vertex example

Starting at the root with a cat, the streak becomes 1. Moving to a cat free child, the streak resets to 0, and continuing to its 2 cat free leaves keeps the streak at 0, counting both as reachable. Moving instead to the root's other child, which also has a cat, the streak becomes 2, exceeding the allowed limit of 1, so that entire branch is abandoned immediately, matching the earlier walkthrough's result of 2 reachable restaurants.

### Why This Works

Since the running streak carried during the walk always exactly reflects the longest run of consecutive cats encountered so far along the current path, and this streak can only grow or reset based on the vertex currently being visited, checking it at every step correctly identifies the exact moment a branch becomes permanently unreachable, letting that branch be abandoned immediately without ever needing to separately retrace any leaf's path afterward.

### Code walkthrough

**python**

```python
def solve(n, m, cats, adj):
    count = 0

    def dfs(node, parent, streak):
        nonlocal count
        streak = streak + 1 if cats[node] == 1 else 0
        if streak > m:
            return

        children = [v for v in adj[node] if v != parent]
        if not children:
            count += 1
            return

        for child in children:
            dfs(child, node, streak)

    dfs(1, -1, 0)
    return count
```

**java**

```java
static int count;
static Map<Integer, List<Integer>> adj;
static int[] cats;
static int m;

static void dfs(int node, int parent, int streak) {
    streak = cats[node] == 1 ? streak + 1 : 0;
    if (streak > m) return;

    List<Integer> children = new ArrayList<>();
    for (int v : adj.get(node)) if (v != parent) children.add(v);

    if (children.isEmpty()) {
        count++;
        return;
    }
    for (int child : children) dfs(child, node, streak);
}

static int solve(int n, int mVal, int[] catsArr, Map<Integer, List<Integer>> adjacency) {
    count = 0;
    adj = adjacency;
    cats = catsArr;
    m = mVal;
    dfs(1, -1, 0);
    return count;
}
```

**cpp**

```cpp
int count_;
unordered_map<int, vector<int>> adj_;
vector<int> cats_;
int m_;

void dfs(int node, int parent, int streak) {
    streak = cats_[node] == 1 ? streak + 1 : 0;
    if (streak > m_) return;

    vector<int> children;
    for (int v : adj_[node]) if (v != parent) children.push_back(v);

    if (children.empty()) {
        count_++;
        return;
    }
    for (int child : children) dfs(child, node, streak);
}

int solve(int n, int m, vector<int>& cats, unordered_map<int, vector<int>>& adj) {
    count_ = 0;
    adj_ = adj;
    cats_ = cats;
    m_ = m;
    dfs(1, -1, 0);
    return count_;
}
```

---

## Further Optimization (If Possible)

Since every vertex in the tree is visited at most once during this single depth first walk, and each visit does only a small constant amount of work, this approach already runs in linear time, leaving no meaningful further optimization available.

> **Why There Is Only One Real Rule Here**
> 
> Every vertex that remains reachable must be visited at least once to determine whether it is a reachable leaf, so no approach can skip fewer than that many visits.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (retrace every leaf's path) | O(number of leaves times tree depth) | O(tree depth) | Correct but repeats shared walking work unnecessarily. |
| Guided DFS with a running streak | O(number of vertices) | O(tree depth), for the recursion | The expected and correct approach, pruning unreachable branches immediately. |

---

## Key Takeaways

The core idea is that a running local condition, here the streak of consecutive cats, can be carried forward naturally during a tree traversal, allowing an entire branch to be abandoned the instant it becomes unreachable rather than rechecking every leaf's path from scratch afterward.

### Common Mistakes

- Forgetting to reset the streak back to 0 upon reaching a cat free vertex, incorrectly carrying an old streak forward.
- Continuing to explore a branch after its streak has already exceeded the allowed limit, wasting unnecessary work.
- Miscounting the root itself, forgetting that its own cat status also contributes to the very first step of the streak.
- Treating the root as a leaf by mistake in trees where the root happens to have only 1 connection.

### Edge Cases

| Case | Detail |
|---|---|
| The root itself having a cat | Correctly contributes to the running streak starting from the very first step of every path. |
| An allowed streak large enough that no branch is ever pruned | Correctly results in every leaf being counted as reachable. |
| An allowed streak of 0 | Correctly requires that no cat vertices appear anywhere along a reachable path at all. |
| A tree that is just a single long chain | Correctly handled, since the streak simply tracks the 1 continuous path down to the single leaf. |

### Interview Tips

This problem rewards recognizing that a condition depending only on the current path so far can be tracked incrementally during a traversal, enabling early pruning instead of separate rechecking. Clearly explaining why abandoning a branch immediately once its streak breaks never misses a valid leaf demonstrates a solid grasp of correctness under pruning.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if the condition depended on cats anywhere along the path, not just consecutive ones, think about how a simple running total, rather than a resettable streak, would need to replace this approach.  
>   
> If they say what if you also needed to report which specific restaurants are reachable, think about how recording each successful leaf during the same walk already answers that directly.  
>   
> If they say can you solve this iteratively to avoid deep recursion on a very tall tree, think about how an explicit stack could replace the recursive depth first walk safely.

### Interview Follow up Questions

- How would this approach change if the condition depended on the total number of cats anywhere along the path, not just consecutive ones?
- How would you also report the specific list of reachable restaurant vertices, not just their count?
- What would change if multiple different allowed streak limits needed to be checked against the same tree?
- How would you convert this recursive depth first walk into an iterative 1 using an explicit stack?

### Pattern Connections

- DFS with early pruning, a widely applicable technique whenever a local running condition can rule out an entire branch before fully exploring it.
- Streak tracking during traversal, a common building block across many problems involving consecutive runs of a property.
- Reachability counting on trees, a foundational pattern across problems asking how many leaves or nodes satisfy a path dependent condition.

> **Complexity Summary**
> 
> The guided DFS with a running streak approach runs in O(number of vertices) time, using O(tree depth) space for the recursion.

---

## Final Summary

- Pattern: DFS with a running streak and early pruning.
- Core Idea: carrying the running streak of consecutive cats forward during the walk lets unreachable branches be abandoned immediately.
- Time: O(number of vertices), from 1 depth first walk.
- Space: O(tree depth), for the recursion.
- Most Important Observation: the moment the streak exceeds the allowed limit, every leaf still ahead in that branch becomes permanently unreachable.
- Interview Difficulty: beginner, a clean introduction to pruning a tree traversal using a running local condition.
- One line memory trick: carry the cat streak downward, resetting on cat free vertices, and prune the moment it breaks.

---

# Practice in the code editor

## Problem

Kefa decided to celebrate his first big salary by going to the restaurant.

He lives by an unusual park. The park is a rooted tree consisting of n vertices with the root at vertex 1. Vertex 1 also contains Kefa's house. Unfortunately for our hero, the park also contains cats. Kefa has already found out which vertices have cats in them.

The leaf vertices of the park contain restaurants. Kefa wants to choose a restaurant where he will go, but unfortunately he is very afraid of cats, so there is no way he will go to the restaurant if the path from the restaurant to his house contains more than m consecutive vertices with cats.

Your task is to help Kefa count the number of restaurants where he can go.

Notes:
- A leaf is a vertex, other than the root, that has no children when the tree is rooted at vertex 1.
- The path includes both of its ends, the house at vertex 1 and the restaurant vertex.
- Consecutive cat vertices are counted along the path. A vertex without a cat breaks the run, so only runs of cat vertices that follow one another directly matter.

Input format:
The first line contains two integers n and m separated by a space. The second line contains n integers a_1, a_2, ..., a_n, where a_i is 1 if vertex i has a cat and 0 otherwise. Each of the next n - 1 lines contains two integers x and y, meaning there is an edge between vertices x and y. The edges form a tree.

Output format:
Print a single integer, the number of leaf restaurants whose path to vertex 1 contains at most m consecutive vertices with cats.

## Examples

**Example 1**

```
Input:  n = 4, m = 1, a = [1,1,0,0], edges = [[1,2],[1,3],[1,4]]
Output: 2
```

The leaves are vertices 2, 3 and 4. The path 1 -> 2 has cats at both vertices, which is 2 consecutive cat vertices, more than m = 1. The paths 1 -> 3 and 1 -> 4 only have a cat at vertex 1. So Kefa can go to 2 restaurants.
**Example 2**

```
Input:  n = 7, m = 1, a = [1,0,1,1,0,0,0], edges = [[1,2],[1,3],[2,4],[2,5],[3,6],[3,7]]
Output: 2
```

The leaves are 4, 5, 6 and 7. The paths 1 -> 2 -> 4 and 1 -> 2 -> 5 only have a cat at vertex 1, so they are fine. The paths 1 -> 3 -> 6 and 1 -> 3 -> 7 pass through cats at vertices 1 and 3 in a row, which is 2 consecutive cat vertices. The answer is 2.

## Constraints

- `2 <= n <= 10^5`
- `1 <= m <= n`
- `a_i is 0 or 1`
- `1 <= x, y <= n and x != y`
- `The edges form a tree`

## Hints

<details><summary>Hint 1</summary>

Carry a running streak of consecutive cat vertices while walking down from the root.

</details>

<details><summary>Hint 2</summary>

A cat free vertex always resets this streak back to 0.

</details>

<details><summary>Hint 3</summary>

The moment the streak exceeds m, abandon that branch immediately.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n, m;
    cin >> n >> m;
    vector<int> cats(n + 1);
    for (int i = 1; i <= n; i++) cin >> cats[i];
    vector<vector<int>> adj(n + 1);
    for (int i = 0; i < n - 1; i++) {
        int u, v;
        cin >> u >> v;
        adj[u].push_back(v);
        adj[v].push_back(u);
    }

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
        int[] cats = new int[n + 1];
        for (int i = 1; i <= n; i++) cats[i] = sc.nextInt();
        List<List<Integer>> adj = new ArrayList<>();
        for (int i = 0; i <= n; i++) adj.add(new ArrayList<>());
        for (int i = 0; i < n - 1; i++) {
            int u = sc.nextInt(), v = sc.nextInt();
            adj.get(u).add(v);
            adj.get(v).add(u);
        }

        // Write your solution here.
    }
}

```

**python**

```python
def main():
    n, m = map(int, input().split())
    cats = [0] + list(map(int, input().split()))
    adj = {i: [] for i in range(1, n + 1)}
    for _ in range(n - 1):
        u, v = map(int, input().split())
        adj[u].append(v)
        adj[v].append(u)

    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const [n, m] = lines[0].split(' ').map(Number);
const cats = [0, ...lines[1].split(' ').map(Number)];
const adj = {};
for (let i = 1; i <= n; i++) adj[i] = [];
for (let i = 0; i < n - 1; i++) {
  const [u, v] = lines[2 + i].split(' ').map(Number);
  adj[u].push(v);
  adj[v].push(u);
}

// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
4 1
1 1 0 0
1 2
1 3
1 4
```

Expected output:

```
2
```

