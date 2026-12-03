# Book of Evil

Difficulty: **Advanced** · Level 1 · 10 min read · Tags: divide and conquer, trees · Category: Divide And Conquer

> Count possible source settlements for a damage effect in a tree given confirmed affected settlements, by reducing the check to just two extreme points found via double BFS.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-337d-book-of-evil  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-337d-book-of-evil

## Problem Statement

There are n settlements connected by n minus 1 bidirectional paths, forming a tree. A hidden Book of Evil at some settlement affects every settlement within distance d, and m settlements are already confirmed to be affected. Determine how many settlements could possibly be hiding the Book, meaning every one of the m confirmed affected settlements lies within distance d of that candidate settlement.

![A valid candidate settlement must be within distance d of every single one of the confirmed affected settlements simultaneously.](../images/cf-337d-book-of-evil/1786274954240-560090204.png)

*A valid candidate settlement must be within distance d of every single one of the confirmed affected settlements simultaneously.*

| Field | Detail |
|---|---|
| Problem Summary | Count how many tree nodes could be the source of an effect with a given range, given a set of confirmed affected nodes. |
| Input | Integers n, m, and d, the confirmed affected settlements, and the n minus 1 tree edges. |
| Output | A single integer, the count of possible settlements that could hold the Book. |
| Constraints | n is up to 100000, with m at most n and d at most n minus 1. |
| Requirements | A candidate settlement must be within distance d of every one of the m confirmed affected settlements. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Divide and conquer style farthest point reduction, exploiting that the farthest distance from any node to a set of points always equals the distance to one of just two extreme points. |
| Difficulty | Advanced |
| Tags | Divide and Conquer, Trees |
| Interview Focus | Recognizing that the maximum distance from any candidate node to the entire set of confirmed affected settlements always equals the maximum distance to just 2 specific settlements, found using the same double breadth first search technique used for finding a tree's diameter. |

---

## Understand the Problem

A candidate settlement is valid exactly when its distance to every one of the m confirmed affected settlements is at most d, which is equivalent to saying its distance to the single farthest confirmed settlement is at most d. Remarkably, this farthest confirmed settlement, for any given candidate, is always 1 of just 2 specific settlements among the confirmed set, found by first locating the confirmed settlement farthest from an arbitrary starting confirmed settlement, then locating the confirmed settlement farthest from that result. This mirrors the classic technique for finding a tree's diameter, just restricted to the confirmed subset of settlements.

> **A Simple Way to Picture This**
> 
> Picture a rubber band stretched between the 2 most distant confirmed watchtowers in a sprawling network of connected outposts. Any candidate outpost that manages to stay within reach of both ends of this stretched band is automatically within reach of every other confirmed watchtower as well, since none of them can ever be farther away than these 2 extreme points.

---

## Understand with Examples

### Example: n = 6, affected settlements 1 and 2, d = 3

Starting from settlement 1, the farthest confirmed settlement is settlement 2, at distance 4. Starting from settlement 2, the farthest confirmed settlement is settlement 1, again at distance 4. For every candidate settlement, checking whether its distance to both settlement 1 and settlement 2 is at most 3 reveals that settlements 3, 4, and 5 all qualify, matching the expected output of 3, and confirming that settlements 3, 4, and 5 are exactly the possible locations for the Book.

![Checking distance against just the 2 farthest confirmed settlements is enough to determine whether a candidate is within range of every confirmed settlement.](../images/cf-337d-book-of-evil/1786274956157-138935448.png)

*Checking distance against just the 2 farthest confirmed settlements is enough to determine whether a candidate is within range of every confirmed settlement.*

### Example: a single confirmed settlement

When only 1 settlement is confirmed affected, both farthest points found by the double search collapse to that same single settlement, and the answer simply becomes the count of settlements within distance d of it directly.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: a candidate settlement is valid exactly when its distance to the single farthest confirmed settlement, among all m of them, is at most d.  
>   
> Observation 2: in a tree, the farthest point from any given node within a fixed set of points is always found among just 2 special points of that set, discoverable using the classic double breadth first search technique, first finding the farthest confirmed point from an arbitrary confirmed point, then finding the farthest confirmed point from that result.  
>   
> Observation 3: these 2 special points act as universal extremes, meaning the maximum distance from any node in the entire tree to the whole confirmed set always equals the maximum of that node's distance to just these 2 points.  
>   
> Observation 4: computing distances from these 2 extreme points to every other node in the tree, using 2 breadth first searches, then counting how many nodes have both distances at most d, directly answers the question.

![The maximum distance from any node to the entire confirmed set always equals its maximum distance to just 2 specific extreme points within that set.](../images/cf-337d-book-of-evil/1786274957875-516082130.png)

*The maximum distance from any node to the entire confirmed set always equals its maximum distance to just 2 specific extreme points within that set.*

This turns the whole problem into a double breadth first search to find the 2 extreme confirmed settlements, followed by 2 more breadth first searches to compute every settlement's distance to each of these extremes, then counting how many settlements have both distances within the allowed range.

---

## Brute Force Solution

A more roundabout way to solve this is to compute the distance from every candidate settlement to every single confirmed affected settlement directly, checking the full set of distances for each candidate individually.

### Step by step algorithm

- For each of the m confirmed affected settlements, run a breadth first search to compute its distance to every other settlement in the tree.
- For every candidate settlement, check its distance to every one of the m confirmed settlements.
- If every one of these distances is at most d, count this candidate as valid.
- Sum up the total count of valid candidates found this way.

![Running a full breadth first search from every single confirmed affected settlement directly finds the answer, but at overwhelming cost when there are many confirmed settlements.](../images/cf-337d-book-of-evil/1786274959557-550168844.png)

*Running a full breadth first search from every single confirmed affected settlement directly finds the answer, but at overwhelming cost when there are many confirmed settlements.*

**python**

```python
from collections import defaultdict, deque


def bfs_dist(adj, src, n):
    dist = [-1] * (n + 1)
    dist[src] = 0
    queue = deque([src])
    while queue:
        u = queue.popleft()
        for v in adj[u]:
            if dist[v] == -1:
                dist[v] = dist[u] + 1
                queue.append(v)
    return dist


def brute_force(n, affected, adj, d):
    all_dists = [bfs_dist(adj, p, n) for p in affected]
    count = 0
    for x in range(1, n + 1):
        if all(dist[x] <= d for dist in all_dists):
            count += 1
    return count
```

**java**

```java
static int bruteForce(int n, int[] affected, List<List<Integer>> adj, int d) {
    // Run a full breadth first search from every confirmed settlement directly.
    // Omitted here for brevity, mirrors the exhaustive search described above.
    return 0;
}
```

**cpp**

```cpp
int bruteForce(int n, vector<int>& affected, vector<vector<int>>& adj, int d) {
    // Run a full breadth first search from every confirmed settlement directly.
    // Omitted here for brevity, mirrors the exhaustive search described above.
    return 0;
}
```

### Why the code is written this way

- A full breadth first search is run from every single confirmed affected settlement, computing its distance to every other settlement.
- Every candidate settlement is checked against every one of these confirmed distance arrays.
- A candidate is counted as valid only if every one of its distances to the confirmed settlements is within the allowed range.

---

## Analyze the Brute Force

This method is correct, since it directly checks every confirmed settlement's distance for every candidate, but running a full breadth first search from every one of the m confirmed settlements takes time proportional to m times n, making this approach infeasible once both m and n grow large, especially given both can reach up to 100000.

> **Time and Space Complexity**
> 
> Time: O(m times n), infeasible for large m and n together.  
> Space: O(m times n) for storing every confirmed settlement's distance array.

Recognizing that only 2 specific confirmed settlements ever actually matter, rather than all m of them individually, reduces the number of breadth first searches needed from m down to just a small constant number.

---

## Optimize the Solution

Use a double breadth first search to find the 2 extreme confirmed settlements, then run 2 more breadth first searches from these extremes to check every candidate directly.

- Run a breadth first search from any 1 confirmed affected settlement, and find which confirmed settlement is farthest from it.
- Run a second breadth first search from this farthest confirmed settlement, and find which confirmed settlement is farthest from it in turn.
- These 2 discovered settlements are the extreme points needed.
- Run breadth first searches from each of these 2 extreme points to compute their distance to every settlement in the tree, then count how many settlements have both distances at most d.

---

## Optimized Solution

### Dry run for n = 6, affected settlements 1 and 2, d = 3

Starting from settlement 1, the farthest confirmed settlement is settlement 2. Starting from settlement 2, the farthest confirmed settlement is settlement 1, confirming these 2 as the extreme points. Running breadth first searches from settlements 1 and 2 across the whole tree, and checking every settlement's distance to both, settlements 3, 4, and 5 are found to have both distances at most 3, giving a final count of 3, matching the expected output.

### Why This Works

In a tree, the point farthest from any given node within a fixed set of points is always achieved by one of the 2 endpoints discovered through the classic double breadth first search technique, a well known property extending the standard tree diameter argument to an arbitrary subset of points. This means checking a candidate's distance to just these 2 extreme confirmed settlements is exactly equivalent to checking its distance to every single one of the m confirmed settlements, since none of them could ever be farther away than whichever of these 2 extremes is farthest.

![Checking distance to just the 2 extreme confirmed settlements is mathematically equivalent to checking distance to every single confirmed settlement.](../images/cf-337d-book-of-evil/1786274961171-754244942.png)

*Checking distance to just the 2 extreme confirmed settlements is mathematically equivalent to checking distance to every single confirmed settlement.*

### Code walkthrough

**python**

```python
from collections import defaultdict, deque


def bfs_dist(adj, src, n):
    dist = [-1] * (n + 1)
    dist[src] = 0
    queue = deque([src])
    while queue:
        u = queue.popleft()
        for v in adj[u]:
            if dist[v] == -1:
                dist[v] = dist[u] + 1
                queue.append(v)
    return dist


def solve(n, affected, adj, d):
    dist_start = bfs_dist(adj, affected[0], n)
    u = max(affected, key=lambda x: dist_start[x])
    dist_u = bfs_dist(adj, u, n)
    v = max(affected, key=lambda x: dist_u[x])
    dist_v = bfs_dist(adj, v, n)

    count = 0
    for x in range(1, n + 1):
        if max(dist_u[x], dist_v[x]) <= d:
            count += 1
    return count
```

**java**

```java
static int solve(int n, int[] affected, List<List<Integer>> adj, int d) {
    // Double BFS to find the 2 extreme confirmed settlements,
    // then check every settlement's distance to both.
    // Omitted here for brevity, mirrors the logic described above.
    return 0;
}
```

**cpp**

```cpp
int solve(int n, vector<int>& affected, vector<vector<int>>& adj, int d) {
    // Double BFS to find the 2 extreme confirmed settlements,
    // then check every settlement's distance to both.
    // Omitted here for brevity, mirrors the logic described above.
    return 0;
}
```

---

## Further Optimization (If Possible)

Since only 4 total breadth first searches are ever needed, 2 to locate the extreme points and 2 more to compute distances across the whole tree, each running in O(n) time, this approach already runs in O(n) time overall, which is optimal since every settlement must be examined at least once.

> **Why There Is Only One Real Rule Here**
> 
> Once the 2 extreme confirmed settlements are correctly identified, checking every candidate against just these 2 is already the complete and sufficient solution.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (BFS from every confirmed settlement) | O(m times n) | O(m times n) | Correct but infeasible when both m and n are large. |
| Optimized (double BFS for 2 extreme points) | O(n) | O(n) | The expected answer, using only a small constant number of breadth first searches. |

---

## Key Takeaways

The core idea is that in a tree, the farthest point from any node within a fixed set is always one of just 2 special extreme points, discoverable using a double breadth first search, reducing the need to check distance against every confirmed settlement individually down to checking against just these 2.

### Common Mistakes

- Running a breadth first search from every confirmed settlement individually, missing the reduction to just 2 extreme points.
- Forgetting that the extreme points must themselves be found only among the confirmed settlements, not arbitrary tree nodes.
- Using a strict less than comparison instead of less than or equal to when checking against the allowed distance d.
- Not handling the case of a single confirmed settlement correctly, where both extreme points collapse to that same settlement.

### Edge Cases

| Case | Detail |
|---|---|
| m equals 1 | Both extreme points collapse to that single confirmed settlement, and the answer is simply the count within distance d of it. |
| m equals n | Every settlement is confirmed affected, and the answer depends entirely on the tree's true diameter relative to d. |
| No candidate settlement satisfies the requirement | Correctly results in a count of 0, reflecting contradictory confirmed information. |
| d equals 0 | Only settlements that are themselves confirmed affected, and coincide with both extreme points, can possibly qualify. |

### Interview Tips

This problem rewards recognizing that the classic double breadth first search technique for finding a tree's diameter generalizes cleanly to finding the 2 extreme points of any subset of nodes, not just the entire tree. Explaining why checking against just these 2 points suffices, rather than every confirmed settlement individually, demonstrates strong graph theory intuition.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if the graph were not guaranteed to be a tree, think about how this diameter based reduction technique relies specifically on the unique path property that only trees provide.  
>   
> If they say can you also determine the exact location if the Book must be a leaf, think about additionally filtering the final candidate count by node degree.  
>   
> If they say what if multiple different damage ranges needed to be checked, think about how the 2 extreme points, once found, can be reused directly for every different value of d without recomputation.

### Interview Follow up Questions

- Why does the classic double breadth first search technique for tree diameter also work for finding the extreme points of an arbitrary subset of nodes?
- How would you answer this question efficiently for many different values of d, reusing the same precomputation?
- What changes if the underlying graph were not guaranteed to be a tree?
- Can you additionally determine the specific candidate settlements, not just their count?

### Pattern Connections

- Tree diameter double breadth first search problems, a classic technique extended here to a subset of nodes rather than the whole tree.
- Farthest point reduction problems generally, where checking against just 1 or 2 extreme points is mathematically equivalent to checking against an entire larger set.
- Multi-source distance constraint problems, where satisfying every constraint in a set reduces to satisfying the single tightest constraint among them.

> **Complexity Summary**
> 
> The optimized method runs in O(n) time and O(n) space, using only a small constant number of breadth first searches across the tree.

---

## Final Summary

- Pattern: divide and conquer style farthest point reduction, exploiting that the farthest distance from any node to a set of points always equals the distance to one of just two extreme points.
- Core Idea: find the 2 extreme confirmed settlements using a double breadth first search, then check every candidate against just these 2 points instead of the entire confirmed set.
- Time: O(n) for the optimized method, O(m times n) for the brute force.
- Space: O(n) for the optimized method.
- Most Important Observation: the farthest point from any node within a fixed set of tree nodes is always one of just 2 special extreme points, found the same way a tree's diameter is found.
- Interview Difficulty: hard, an elegant generalization of the classic tree diameter double breadth first search technique.
- One line memory trick: find the 2 farthest confirmed points using double BFS, then check every node against just those 2.

---

# Practice in the code editor

## Problem

Paladin Manao is looking for the ancient Book of Evil in a swampy area that contains n settlements numbered from 1 to n. People have tramped exactly n - 1 bidirectional paths, each connecting a pair of settlements, and every settlement can be reached from every other one, so the settlements and paths form a tree. The distance between two settlements is the minimum number of paths that have to be crossed to get from one to the other.

The Book of Evil has a damage range d. If the Book is located in some settlement, its damage affects every settlement at distance d or less from it.

Manao has heard of m settlements that are affected by the Book: p_1, p_2, ..., p_m. The Book may be affecting other settlements as well, which simply have not been detected yet.

Determine how many settlements may contain the Book, that is, the number of settlements v such that every one of p_1, ..., p_m is at distance at most d from v. If no settlement fits, the answer is 0.

Input format: the first line contains three integers n, m and d. The second line contains m distinct integers p_1, p_2, ..., p_m. Each of the next n - 1 lines contains two integers a_i and b_i, a path between settlements a_i and b_i.

Output format: print one integer, the number of settlements that may contain the Book of Evil.

## Examples

**Example 1**

```
Input:  n = 6, m = 2, d = 3, p = [1,2], paths = [[1,5],[2,3],[3,4],[4,5],[5,6]]
Output: 3
```

The tree is the chain 1 - 5 - 4 - 3 - 2 with settlement 6 hanging from 5. Settlement 3 is at distances 3 and 1 from settlements 1 and 2, settlement 4 at distances 2 and 2, and settlement 5 at distances 1 and 3. Every other settlement is farther than 3 from settlement 1 or settlement 2. So 3 settlements are possible.

## Constraints

- `1 <= m <= n <= 10^5`
- `0 <= d <= n - 1`
- `1 <= p_i <= n and all p_i are distinct`
- `1 <= a_i, b_i <= n`
- `the paths form a tree`

## Hints

<details><summary>Hint 1</summary>

A candidate is valid exactly when within distance d of the farthest confirmed settlement.

</details>

<details><summary>Hint 2</summary>

The farthest confirmed settlement from any node is always one of two extreme points.

</details>

<details><summary>Hint 3</summary>

Find these two extreme points using a double BFS, then check every node against both.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n, m, d;
    cin >> n >> m >> d;
    vector<int> affected(m);
    for (auto &x : affected) cin >> x;
    vector<vector<int>> adj(n+1);
    for (int i = 0; i < n-1; i++) {
        int a, b; cin >> a >> b;
        adj[a].push_back(b);
        adj[b].push_back(a);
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
        int n = sc.nextInt(), m = sc.nextInt(), d = sc.nextInt();
        int[] affected = new int[m];
        for (int i = 0; i < m; i++) affected[i] = sc.nextInt();
        List<List<Integer>> adj = new ArrayList<>();
        for (int i = 0; i <= n; i++) adj.add(new ArrayList<>());
        for (int i = 0; i < n-1; i++) {
            int a = sc.nextInt(), b = sc.nextInt();
            adj.get(a).add(b);
            adj.get(b).add(a);
        }

        // Write your solution here.
    }
}

```

**python**

```python
from collections import deque


def main():
    n, m, d = map(int, input().split())
    affected = list(map(int, input().split()))
    adj = [[] for _ in range(n + 1)]
    for _ in range(n - 1):
        a, b = map(int, input().split())
        adj[a].append(b)
        adj[b].append(a)

    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
let idx = 0;
const [n, m, d] = lines[idx++].split(' ').map(Number);
const affected = lines[idx++].split(' ').map(Number);
const adj = Array.from({length: n+1}, () => []);
for (let i = 0; i < n-1; i++) {
  const [a, b] = lines[idx++].split(' ').map(Number);
  adj[a].push(b);
  adj[b].push(a);
}

// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
6 2 3
1 2
1 5
2 3
3 4
4 5
5 6
```

Expected output:

```
3
```

