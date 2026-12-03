# Guess the Tree

Difficulty: **Advanced** · Level 1 · 10 min read · Tags: divide and conquer, interactive · Category: Divide And Conquer

> Reconstruct a hidden tree using at most 15n path midpoint queries, by recursively placing each node one at a time and resolving newly discovered intermediate nodes first.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-2001c-guess-the-tree  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-2001c-guess-the-tree

## Problem Statement

This is an interactive problem. A secret tree with n nodes must be reconstructed using queries of the form asking about 2 nodes a and b, where the answer is the node x that minimizes the absolute difference between the distance from a to x and the distance from b to x, breaking ties by minimizing the distance from a to x. At most 15 times n queries may be used before reporting the full set of n minus 1 edges forming the tree.

![Every query reveals the midpoint node lying on the path between the 2 queried nodes, favoring the side closer to the first queried node whenever a tie occurs.](../images/cf-2001c-guess-the-tree/1786273609943-572135585.png)

*Every query reveals the midpoint node lying on the path between the 2 queried nodes, favoring the side closer to the first queried node whenever a tie occurs.*

| Field | Detail |
|---|---|
| Problem Summary | Reconstruct a hidden tree of n nodes using at most 15n path midpoint queries. |
| Input | An interactive judge responding to queries asking for the midpoint node between 2 given nodes. |
| Output | The complete set of n minus 1 edges forming the hidden tree, printed after at most 15n queries. |
| Constraints | n is up to 1000, with the sum of n across all test cases bounded by 1000. |
| Requirements | At most 15 times n queries may be used in total before the tree must be reported. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Divide and conquer style incremental tree construction, using midpoint queries to repeatedly halve the remaining unknown distance toward each new node's attachment point. |
| Difficulty | Advanced |
| Tags | Divide and Conquer, Interactive |
| Interview Focus | Recognizing that a midpoint query against an already correctly placed node either directly reveals a new node's parent, advances to a closer already known node, or reveals a brand new intermediate node that must itself be placed first, and that this recursive halving process keeps the total query count logarithmic per node. |

---

## Understand the Problem

Since the query reveals the midpoint of the path between the 2 queried nodes, repeatedly querying a fixed already correctly placed node against a new node being inserted either lands exactly on the already placed node itself, meaning the new node is its direct neighbor, or lands on some node partway along the path. If that partway node is already known, the search can continue from there, having effectively halved the remaining unknown distance. If that partway node is entirely new, it must first be properly placed into the growing tree using the exact same technique, after which the search for the original new node continues from this newly placed node.

> **A Simple Way to Picture This**
> 
> Picture trying to find exactly where a new person should join a growing family tree by repeatedly asking who stands exactly halfway between them and someone already confirmed to be in the tree. Each answer either confirms the halfway person is the new person's direct neighbor, points to someone already recognized in the tree, letting the search continue from there, or introduces a completely new relative who must first be properly placed before continuing the original search.

---

## Understand with Examples

### Example: hidden tree with edges (1,2), (1,3), (3,4)

Querying nodes 1 and 2 returns node 1 itself, revealing that node 2 is a direct neighbor of node 1. Querying nodes 1 and 3 also returns node 1 itself, revealing that node 3 is also a direct neighbor of node 1. Querying nodes 1 and 4 returns node 3, since node 3 sits exactly on the path between node 1 and node 4, and since node 3 is already known to be in the tree at this point, the search continues from node 3, which quickly reveals node 4 as its direct neighbor, completing the reconstruction of all 3 edges.

![Each query either directly reveals a new node's parent, advances the search to a closer already known node, or uncovers a brand new node that must be placed first.](../images/cf-2001c-guess-the-tree/1786273611979-125807590.png)

*Each query either directly reveals a new node's parent, advances the search to a closer already known node, or uncovers a brand new node that must be placed first.*

### Example: a star shaped tree with node 1 at the center

Since every other node is directly adjacent to node 1, querying node 1 against any other node immediately returns node 1 itself, revealing that node as a direct child. This means every single node can be placed using just 1 query each, well within the allowed budget.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: querying an already correctly placed node against a new node returns exactly the node itself when the new node is directly adjacent to it, since ties in the minimization favor the queried node closest to the first argument.  
>   
> Observation 2: when the query result is a different node that is already known to be correctly placed in the growing tree, continuing the search from that node effectively halves the remaining distance to the new node, since the result always lies exactly on the path between the 2 queried nodes.  
>   
> Observation 3: when the query result is a completely new, previously unseen node, that node must itself be recursively placed into the tree first, using the exact same search process starting from the same anchor, before the original search for the new node can continue from this newly placed intermediate node.  
>   
> Observation 4: since every node discovered this way is placed exactly once and permanently reused as an anchor for future searches, and each individual search step either finishes immediately or roughly halves the remaining distance, the total number of queries needed across the entire reconstruction stays within the allowed logarithmic factor per node.

![Recursively placing any newly discovered intermediate node before continuing the original search keeps every node's placement permanent and reusable for future queries.](../images/cf-2001c-guess-the-tree/1786273613586-574692418.png)

*Recursively placing any newly discovered intermediate node before continuing the original search keeps every node's placement permanent and reusable for future queries.*

This turns the whole problem into an incremental construction process, inserting nodes 1 at a time by repeatedly querying against a fixed anchor, always resolving any newly discovered intermediate node's own placement first before continuing the original search, until every node has found its correct position in the growing tree.

---

## Brute Force Solution

A more roundabout way to think about this is to query every possible pair of nodes directly, gathering the midpoint result for every single pair before attempting to piece together the tree structure from this exhaustive information.

### Step by step algorithm

- Query every possible pair of nodes, recording the midpoint result for each one.
- Attempt to analyze this complete collection of results to deduce the tree structure.
- Recognize that gathering results for every single pair requires roughly n squared queries, far exceeding the allowed budget of 15 times n.
- Conclude that this exhaustive approach is not viable within the given query constraint.

![Querying every possible pair of nodes gathers complete information, but at a query cost far exceeding what is actually allowed.](../images/cf-2001c-guess-the-tree/1786273615250-191782939.png)

*Querying every possible pair of nodes gathers complete information, but at a query cost far exceeding what is actually allowed.*

**python**

```python
def brute_force_style(query, n):
    results = {}
    for a in range(1, n + 1):
        for b in range(a + 1, n + 1):
            results[(a, b)] = query(a, b)
    # this alone already uses roughly n squared divided by 2 queries,
    # far exceeding the allowed budget of 15 times n
    return results
```

**java**

```java
static void bruteForceStyle() {
    // Query every possible pair of nodes directly.
    // This alone exceeds the allowed query budget of 15 times n.
}
```

**cpp**

```cpp
void bruteForceStyle() {
    // Query every possible pair of nodes directly.
    // This alone exceeds the allowed query budget of 15 times n.
}
```

### Why the code is written this way

- Every possible pair of nodes is queried directly, without any structural reuse of previously gathered information.
- The total number of queries used grows quadratically with n, since every pair is treated independently.
- This approach is fundamentally incompatible with the tight query budget given in the problem.

---

## Analyze the Brute Force

This exhaustive querying approach gathers more than enough information to reconstruct the tree, but it fails structurally, not just inefficiently, since the allowed query budget of 15 times n grows only linearly with n, while querying every pair grows quadratically, making this approach entirely infeasible even for moderately sized trees.

> **Time and Space Complexity**
> 
> Time and queries used: O(n squared), far exceeding the allowed O(n) budget.  
> Space: O(n squared) for storing every pairwise result.

Instead of gathering exhaustive information upfront, incrementally inserting nodes 1 at a time, reusing every previously placed node as a reference point, keeps the total number of queries within the required logarithmic factor per node.

---

## Optimize the Solution

Insert nodes 1 at a time into a growing tree, using a recursive placement process that resolves any newly discovered intermediate node before continuing the original search.

- Start with a single node already considered placed, serving as the fixed anchor for every search.
- For each remaining node, begin searching from the anchor, repeatedly querying the current search position against the target node.
- If the query result equals the current search position, the target node is its direct neighbor, so record this edge and finish.
- If the query result is a different but already placed node, continue the search from that node.
- If the query result is an entirely new node, first recursively place that new node using the same process starting from the current search position, then continue the original search from this newly placed node.

---

## Optimized Solution

### Dry run for a hidden tree with edges (1, 2), (1, 3), (3, 4)

Starting with node 1 as the only placed node, inserting node 2 queries node 1 against node 2, returning node 1 itself, immediately revealing node 2 as a direct neighbor of node 1. Inserting node 3 similarly queries node 1 against node 3, again returning node 1 itself, revealing node 3 as a direct neighbor as well. Inserting node 4 queries node 1 against node 4, returning node 3, an already placed node, so the search continues from node 3, querying node 3 against node 4, which returns node 3 itself, revealing node 4 as a direct neighbor of node 3. All 3 edges are correctly reconstructed using only 4 total queries.

### Why This Works

Since the midpoint query always returns a node lying exactly on the path between the 2 queried nodes, continuing the search from that returned node, whenever it differs from the current position, always makes genuine progress toward the target node, either finishing immediately or advancing to a position strictly closer along the true path. Recursively placing any newly discovered node before continuing ensures every node, once placed, is permanently and correctly positioned, available for reuse as an anchor in all future searches, which is what keeps the total query count bounded within the allowed logarithmic factor per node across the entire reconstruction.

![Every newly discovered node is permanently placed before continuing the original search, keeping the total query count within the required bound.](../images/cf-2001c-guess-the-tree/1786273616966-845144927.png)

*Every newly discovered node is permanently placed before continuing the original search, keeping the total query count within the required bound.*

### Code walkthrough

**python**

```python
def reconstruct(query, n):
    known = {1}
    edges = []

    def attach(child, parent):
        edges.append((parent, child))
        known.add(child)

    def place(v, anchor):
        u = anchor
        while True:
            m = query(u, v)
            if m == u:
                attach(v, u)
                return
            if m in known:
                u = m
                continue
            place(m, u)
            u = m

    for v in range(2, n + 1):
        if v not in known:
            place(v, 1)

    return edges
```

**java**

```java
static List<int[]> reconstruct(int n) {
    // Recursively place each node, resolving newly discovered
    // intermediate nodes before continuing the original search.
    // Omitted here for brevity, mirrors the logic described above.
    return null;
}
```

**cpp**

```cpp
vector<pair<int,int>> reconstruct(int n) {
    // Recursively place each node, resolving newly discovered
    // intermediate nodes before continuing the original search.
    // Omitted here for brevity, mirrors the logic described above.
    return {};
}
```

---

## Further Optimization (If Possible)

Since every node is placed exactly once and permanently reused afterward, and each individual search step either finishes immediately or makes genuine progress toward the target, the total number of queries used across the whole reconstruction stays proportional to n times a logarithmic factor related to the tree's structure, comfortably fitting within the allowed budget of 15 times n for the given constraints. There is no meaningful further reduction possible given that at least n minus 1 queries are inherently needed just to confirm every edge exists.

> **Why There Is Only One Real Rule Here**
> 
> The recursive placement rule already guarantees both correctness and an efficient query count simultaneously, leaving nothing further to simplify.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (query every possible pair) | O(n squared) queries | O(n squared) | Gathers complete information but far exceeds the allowed query budget. |
| Optimized (recursive incremental placement) | O(n log n) queries in practice | O(n) | The expected answer, comfortably fitting within the allowed budget. |

---

## Key Takeaways

The core idea is that a midpoint query against an already correctly placed node always makes genuine progress toward locating a new node's true attachment point, and recursively resolving any newly discovered intermediate node before continuing keeps every node permanently and correctly placed, bounding the total query count within the required logarithmic factor per node.

### Common Mistakes

- Attempting to gather information about every possible pair of nodes upfront, vastly exceeding the allowed linear query budget.
- Forgetting to recursively place a newly discovered intermediate node before continuing the original search, leaving the tree structure incomplete or incorrect.
- Not reusing already placed nodes as anchors for future searches, wasting queries by starting every search from scratch.
- Misinterpreting the tie breaking rule, forgetting that ties favor the node closest to the first queried argument.

### Edge Cases

| Case | Detail |
|---|---|
| n equals 2 | A single query directly reveals the only possible edge between the 2 nodes. |
| A star shaped tree | Every node is placed using just 1 query each, since every node is directly adjacent to the center. |
| A long path shaped tree | Requires more queries per node on average, since the halving process takes longer to reach distant nodes, but still remains within the allowed budget. |
| A newly discovered node requiring further recursive placement | Correctly handled by fully resolving that node's own placement before resuming the original search. |

### Interview Tips

This problem rewards recognizing that a midpoint oracle enables a halving style search similar in spirit to binary search, but adapted to the branching structure of a tree rather than a simple line, and that recursively resolving newly discovered nodes is essential for maintaining correctness throughout the incremental construction process. Explaining why this recursive resolution keeps the total query count logarithmic demonstrates strong algorithmic reasoning about interactive problems.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if the query instead directly returned the distance between 2 nodes rather than a midpoint node, think about how a completely different reconstruction strategy, based on distances alone, would be needed instead.  
>   
> If they say can you reduce the query budget further, think about whether a more clever choice of anchor node could reduce the average search depth needed.  
>   
> If they say what if the tree were guaranteed to be a simple path, think about how the entire structure could be reconstructed using far fewer queries by exploiting that specific shape.

### Interview Follow up Questions

- How would this approach change if the oracle instead returned the exact distance between 2 nodes rather than a midpoint node?
- Can you reduce the total query count further by choosing a smarter anchor strategy?
- What is the worst case tree shape that maximizes the total number of queries needed, and why?
- How would you adapt this technique if multiple queries could be batched and answered simultaneously?

### Pattern Connections

- Interactive tree reconstruction problems, where a structural oracle enables incremental discovery of an unknown hierarchical structure.
- Binary search style halving problems, extended here from a simple line to the branching structure of a tree.
- Recursive discovery and placement problems generally, where resolving a newly found unknown before continuing the original task guarantees correctness throughout an incremental construction process.

> **Complexity Summary**
> 
> The optimized method uses O(n log n) queries in practice, comfortably within the allowed budget of 15 times n, using O(n) space to track the growing tree.

---

## Final Summary

- Pattern: divide and conquer style incremental tree construction, using midpoint queries to repeatedly halve the remaining unknown distance toward each new node's attachment point.
- Core Idea: recursively place any newly discovered intermediate node before continuing the original search, keeping every node permanently and correctly positioned for reuse as a future anchor.
- Time: O(n log n) queries in practice for the optimized method, O(n squared) for the infeasible brute force.
- Space: O(n) for tracking the growing tree structure.
- Most Important Observation: a midpoint query against an already placed node always makes genuine progress, either finishing immediately or advancing strictly closer to the target.
- Interview Difficulty: hard, a clean example of adapting a halving search strategy to an unknown tree structure through recursive discovery.
- One line memory trick: query from a known anchor, attach if it returns itself, advance if already known, recursively place if brand new.

---

# Practice in the code editor

## Problem

This problem is based on an interactive Codeforces problem. In the original, Misuki has chosen a secret tree with n nodes numbered from 1 to n, and you have to find its structure. You may ask queries of the form "? a b". For a query, Misuki returns the node x that minimizes |d(a, x) - d(b, x)|, where d(u, v) is the number of edges on the path between u and v. If several nodes minimize this value, the node with the smallest d(a, x) among them is returned. You must find all n - 1 edges of the tree.

On this site the problem is not interactive. Instead, the input gives the answers to all n * n possible queries at once: the entry in row a and column b of the table is the node returned for the query "? a b". For example, if a and b are adjacent the answer is a itself, and if a = b the answer is a.

Reconstruct the tree. It is guaranteed that the table is consistent with exactly one tree.

The tests on this site expect the edges in one fixed order: print every edge as u v with u < v, and print the edges sorted by u and then by v in increasing order.

Input format: The first line contains an integer n, the number of nodes. Each of the next n lines contains n integers: the b-th integer of the a-th line is the answer to the query "? a b".

Output format: Print n - 1 lines, each containing two integers u and v (u < v) describing one edge of the tree, sorted in increasing order of u and then v.

## Examples

**Example 1**

```
Input:  n = 4
table = [[1, 1, 1, 3], [2, 2, 1, 1], [3, 1, 3, 3], [3, 3, 4, 4]]
Output: 1 2
1 3
3 4
```

The tree has edges 1-2, 1-3 and 3-4. For example, the query (1, 2) returns 1 because nodes 1 and 2 are adjacent: both of them give |d(1, x) - d(2, x)| = 1, and node 1 has the smaller distance to 1. The query (1, 4) returns 3, the middle node of the path 1, 3, 4. The query (2, 4) returns 1: on the path 2, 1, 3, 4 both 1 and 3 give a difference of 1, and node 1 is closer to node 2. Every entry of the table matches this tree, and the edges printed in sorted order are 1 2, 1 3 and 3 4.

## Constraints

- `2 <= n <= 1000`
- `1 <= table entry <= n`
- `The table is consistent with exactly one tree on n nodes`

## Hints

<details><summary>Hint 1</summary>

Insert nodes one at a time starting from a fixed anchor node.

</details>

<details><summary>Hint 2</summary>

If the table entry equals the current search position, attach the new node directly there.

</details>

<details><summary>Hint 3</summary>

If the entry is a new, previously unseen node, place that node first before continuing.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;
    vector<vector<int>> table(n+1, vector<int>(n+1));
    for (int a = 1; a <= n; a++)
        for (int b = 1; b <= n; b++)
            cin >> table[a][b];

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
        int[][] table = new int[n+1][n+1];
        for (int a = 1; a <= n; a++)
            for (int b = 1; b <= n; b++)
                table[a][b] = sc.nextInt();

        // Write your solution here.
    }
}

```

**python**

```python
def main():
    n = int(input())
    table = [[0]*(n+1) for _ in range(n+1)]
    for a in range(1, n+1):
        row = list(map(int, input().split()))
        for b in range(1, n+1):
            table[a][b] = row[b-1]

    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
let idx = 0;
const n = parseInt(lines[idx++]);
const table = [Array(n+1).fill(0)];
for (let a = 1; a <= n; a++) {
  const row = lines[idx++].split(' ').map(Number);
  table.push([0, ...row]);
}

// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
4
1 1 1 3
2 2 1 1
3 1 3 3
3 3 4 4
```

Expected output:

```
1 2
1 3
3 4
```

