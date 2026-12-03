# Military Problem

Difficulty: **Intermediate** · Level 1 · 10 min read · Tags: graph-theory, dfs, trees · Category: Graph Theory Bfs Dfs

> Answer queries about specific positions in a subtree's DFS command spreading order, using Euler tour flattening from a single root DFS.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1006e-military-problem  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1006e-military-problem

## Problem Statement

A military tree structure has a given number of officers, with the commander at the root and every other officer having exactly 1 direct superior. When an officer spreads a command, a standard depth first search visits that officer, then recursively visits every 1 of their subordinates, always choosing the smallest indexed subordinate who has not yet received the command first. For a given number of queries, each naming a starting officer and a position, determine which officer receives the command at that specific position in the resulting spreading order, or report that fewer officers received the command at all.

![Every query asks for a specific position within the depth first search order that would result from a chosen officer spreading a command through their own subordinates.](../images/cf-1006e-military-problem/1786346082486-581153449.png)

*Every query asks for a specific position within the depth first search order that would result from a chosen officer spreading a command through their own subordinates.*

| Field | Detail |
|---|---|
| Problem Summary | For every query, find the officer at a given position within the depth first search command spreading order starting from a given officer. |
| Input | The number of officers, the number of queries, every officer's direct superior, and the queries themselves. |
| Output | For every query, the officer at the requested position, or negative 1 if that position does not exist. |
| Constraints | Up to 2e5 officers and up to 2e5 queries, with every officer's superior guaranteed to have a smaller index. |
| Requirements | Every officer always chooses their smallest indexed remaining direct subordinate first when spreading a command, exactly matching a standard depth first search ordering. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Euler tour flattening through a single depth first search from the root, exploiting the fact that any subtree's own command spreading order is always exactly a contiguous slice of the single global depth first search order computed once from the root. |
| Difficulty | Intermediate |
| Tags | Graph Theory, DFS, Trees |
| Interview Focus | Recognizing that since children are always visited in increasing index order during a depth first search, the command spreading order for any starting officer is always exactly the same as their own subtree's contiguous range within a single depth first search order computed once starting from the root, letting every query be answered instantly using just this 1 precomputed order and each officer's own subtree boundaries. |

---

## Understand the Problem

A single depth first search performed once starting from the root, always visiting children in increasing index order, produces 1 fixed global visiting order across every officer in the entire tree. Within this single global order, every officer's own entire subtree always occupies a perfectly contiguous block of consecutive positions, since a depth first search never leaves a subtree before fully finishing every descendant within it. This means the command spreading order that would result from any particular officer starting the process is always exactly identical to that officer's own contiguous block within this single precomputed global order, letting every query be answered directly using just the starting position and size of that officer's own block.

> **A Simple Way to Picture This**
> 
> Picture laying out every single officer once, in the exact order a single depth first search from the very top would visit them. Every officer's own personal command spreading order is then simply a specific, already laid out, unbroken stretch of names within this single master list.

---

## Understand with Examples

### Example: officer 1 spreading a command through the entire tree

Performing a single depth first search from the root, always choosing the smallest indexed remaining child first, produces 1 complete global visiting order covering the entire military tree. Since officer 1 is the root, their own command spreading order is exactly this entire global order from beginning to end.

![A single depth first search from the root produces 1 global order in which every officer's own subtree forms a perfectly contiguous block.](../images/cf-1006e-military-problem/1786346084456-288692510.png)

*A single depth first search from the root produces 1 global order in which every officer's own subtree forms a perfectly contiguous block.*

### Example: a lower ranked officer spreading a command through only their own subordinates

This particular officer's own subtree occupies a specific contiguous block within the same single global order computed from the root. Their own command spreading order is exactly this contiguous block, read directly from the precomputed global order, without ever needing to run a separate depth first search specifically for this officer.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: a depth first search that always visits children in increasing index order produces exactly the same relative visiting order for any given officer's subtree, regardless of whether that search starts from the root or from that officer directly.  
>   
> Observation 2: within a single depth first search performed once from the root, every officer's entire subtree always forms an unbroken, contiguous block of consecutive positions in the resulting order.  
>   
> Observation 3: this means any officer's own personal command spreading order is always identical to their own contiguous block within this single precomputed global order.  
>   
> Observation 4: recording, for every officer, the starting position of their block within the global order along with the total size of their subtree, is enough information to answer any query directly.  
>   
> Observation 5: a query asking for a specific position within a given officer's spreading order is answered by checking whether that position falls within their subtree's size, and if so, directly reading the corresponding entry from the single precomputed global order.

![Recording each officer's starting position and subtree size within a single precomputed global order allows every query to be answered with a direct lookup.](../images/cf-1006e-military-problem/1786346086018-879248115.png)

*Recording each officer's starting position and subtree size within a single precomputed global order allows every query to be answered with a direct lookup.*

This turns the problem into computing 1 single depth first search order from the root, recording every officer's starting position and subtree size, then answering every query with a direct lookup into this precomputed order.

---

## Brute Force Solution

A more roundabout way to solve this is to perform a completely separate depth first search for every single query, directly simulating the command spreading process starting from that query's specific officer each time.

### Step by step algorithm

- For every query, start a fresh depth first search from the query's specified officer.
- Visit every descendant in the correct increasing index order, building up the complete spreading order for this specific query.
- Check whether the requested position falls within the length of this freshly built spreading order.
- Report the officer found at that position, or negative 1 if the requested position does not exist.

![Running a completely separate depth first search for every individual query works correctly but repeats an enormous amount of overlapping work whenever multiple queries share overlapping subtrees.](../images/cf-1006e-military-problem/1786346087724-75435788.png)

*Running a completely separate depth first search for every individual query works correctly but repeats an enormous amount of overlapping work whenever multiple queries share overlapping subtrees.*

**python**

```python
def brute_force(n, parents, queries):
    children = [[] for _ in range(n + 1)]
    for i in range(2, n + 1):
        children[parents[i]].append(i)
    for c in children:
        c.sort()

    def dfs_order(start):
        order = []
        stack = [start]
        while stack:
            node = stack.pop()
            order.append(node)
            for c in reversed(children[node]):
                stack.append(c)
        return order

    results = []
    for u, k in queries:
        order = dfs_order(u)
        results.append(order[k - 1] if k <= len(order) else -1)
    return results
```

**java**

```java
static int[] bruteForce(int n, int[] parents, int[][] queries) {
    // Run a completely fresh depth first search for every
    // individual query, starting from that query's officer.
    // Omitted here for brevity, mirrors the approach above.
    return new int[queries.length];
}
```

**cpp**

```cpp
vector<int> bruteForce(int n, vector<int>& parents, vector<pair<int,int>>& queries) {
    // Run a completely fresh depth first search for every
    // individual query, starting from that query's officer.
    // Omitted here for brevity, mirrors the approach above.
    return {};
}
```

### Why the code is written this way

- Every query triggers its own completely independent depth first search, starting fresh from that query's specific officer.
- Children are always processed in increasing index order to correctly match the required command spreading rule.
- The requested position is checked directly against the freshly built order's total length for every individual query.

---

## Analyze the Brute Force

This method is correct, but running a completely separate depth first search for every individual query leads to a running time that scales with the product of the query count and the average subtree size explored, which becomes far too slow given this problem's limits of up to 2e5 officers and up to 2e5 queries.

> **Time and Space Complexity**
> 
> Time: O(query count times average subtree size), potentially quadratic in the worst case.  
> Space: O(officer count) for a single query's temporary traversal order.

Since every officer's personal command spreading order is always exactly a contiguous block within 1 single global depth first search order, there is no need to ever repeat a fresh search for every individual query.

---

## Optimize the Solution

Perform a single depth first search from the root, recording the exact position at which every officer is first visited along with the total size of their own subtree, then answer every query with a direct lookup into this single precomputed order.

- Build an adjacency structure listing every officer's direct subordinates, sorted in increasing index order.
- Perform a single depth first search starting from the root, recording every officer's starting position within the resulting global order as they are first visited.
- After the search completes, compute every officer's subtree size directly from the range of positions their entire subtree occupies within the global order.
- For every query, check whether the requested position fits within the queried officer's subtree size, and if so, directly read the corresponding entry from the precomputed global order.

---

## Optimized Solution

### Dry run for a query asking for position 2 within officer 3's own spreading order

Officer 3's own subtree occupies a specific contiguous block within the single global order computed from the root, starting at whatever position officer 3 was first visited. Since the requested position 2 falls within the size of officer 3's own subtree, the answer is directly read as the entry located 1 position past officer 3's own starting position within the precomputed global order, without ever needing to run any separate search specifically for this query.

### Why This Works

Since a depth first search always visits children in increasing index order regardless of where it starts, and it never leaves a subtree before fully completing every descendant within it, every officer's entire subtree always forms an unbroken, contiguous block of consecutive positions within a single global order computed once from the root. This guarantees that reading directly from this precomputed order, starting at any given officer's own recorded position, exactly reproduces what a completely fresh depth first search starting from that specific officer would have produced.

![Every officer's subtree forms a perfectly contiguous block within the single global order, guaranteeing a direct lookup always matches what a fresh search from that officer would produce.](../images/cf-1006e-military-problem/1786346089418-181783141.png)

*Every officer's subtree forms a perfectly contiguous block within the single global order, guaranteeing a direct lookup always matches what a fresh search from that officer would produce.*

### Code walkthrough

**python**

```python
def solve(n, parents, queries):
    children = [[] for _ in range(n + 1)]
    for i in range(2, n + 1):
        children[parents[i]].append(i)
    for c in children:
        c.sort()

    tin = [0] * (n + 1)
    subtree_size = [0] * (n + 1)
    order = []
    stack = [1]
    it_stack = [iter(children[1])]
    tin[1] = 0
    order.append(1)

    while it_stack:
        advanced = False
        for nxt in it_stack[-1]:
            tin[nxt] = len(order)
            order.append(nxt)
            stack.append(nxt)
            it_stack.append(iter(children[nxt]))
            advanced = True
            break
        if not advanced:
            node = stack.pop()
            it_stack.pop()
            subtree_size[node] = len(order) - tin[node]

    results = []
    for u, k in queries:
        if k > subtree_size[u]:
            results.append(-1)
        else:
            results.append(order[tin[u] + k - 1])
    return results
```

**java**

```java
static int[] solve(int n, int[] parents, int[][] queries) {
    List<List<Integer>> children = new ArrayList<>();
    for (int i = 0; i <= n; i++) children.add(new ArrayList<>());
    for (int i = 2; i <= n; i++) children.get(parents[i]).add(i);

    int[] tin = new int[n + 1];
    int[] subtreeSize = new int[n + 1];
    int[] order = new int[n];
    int[] childIdx = new int[n + 1];
    int[] stack = new int[n + 1];
    int sp = 0, idx = 0;
    stack[sp++] = 1;
    tin[1] = idx;
    order[idx++] = 1;

    while (sp > 0) {
        int node = stack[sp - 1];
        List<Integer> ch = children.get(node);
        if (childIdx[node] < ch.size()) {
            int nxt = ch.get(childIdx[node]++);
            tin[nxt] = idx;
            order[idx++] = nxt;
            stack[sp++] = nxt;
        } else {
            subtreeSize[node] = idx - tin[node];
            sp--;
        }
    }

    int[] results = new int[queries.length];
    for (int i = 0; i < queries.length; i++) {
        int u = queries[i][0], k = queries[i][1];
        results[i] = k > subtreeSize[u] ? -1 : order[tin[u] + k - 1];
    }
    return results;
}
```

**cpp**

```cpp
vector<int> solve(int n, vector<int>& parents, vector<pair<int,int>>& queries) {
    vector<vector<int>> children(n + 1);
    for (int i = 2; i <= n; i++) children[parents[i]].push_back(i);

    vector<int> tin(n + 1), subtreeSize(n + 1), order;
    order.reserve(n);
    vector<int> stack_, childIdx(n + 1, 0);
    stack_.push_back(1);
    tin[1] = order.size();
    order.push_back(1);

    while (!stack_.empty()) {
        int node = stack_.back();
        auto& ch = children[node];
        if (childIdx[node] < (int)ch.size()) {
            int nxt = ch[childIdx[node]++];
            tin[nxt] = order.size();
            order.push_back(nxt);
            stack_.push_back(nxt);
        } else {
            subtreeSize[node] = order.size() - tin[node];
            stack_.pop_back();
        }
    }

    vector<int> results;
    for (auto& [u, k] : queries) {
        results.push_back(k > subtreeSize[u] ? -1 : order[tin[u] + k - 1]);
    }
    return results;
}
```

---

## Further Optimization (If Possible)

Since the single depth first search visits every officer exactly once, and every query is then answered using only constant time array lookups afterward, this approach already runs in time directly proportional to the officer count plus the query count, matching the theoretical lower bound since every officer and every query must be examined at least once.

> **Why There Is Only One Real Rule Here**
> 
> Once the single global depth first search order and every officer's subtree boundaries are correctly precomputed, answering every query with a direct lookup is already the simplest and fastest possible way to reach the exact correct answer.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (fresh depth first search per query) | O(query count times average subtree size) | O(officer count) | Correct but far too slow given the problem's constraints. |
| Optimized (single precomputed Euler tour with direct lookups) | O(officer count plus query count) | O(officer count) | The expected answer, exploiting the contiguous subtree property of a single global depth first search order. |

---

## Key Takeaways

The core idea is that a single depth first search performed once from the root produces a global order in which every officer's own subtree always forms a contiguous block, letting every query be answered instantly through a direct lookup rather than ever needing a fresh search for each one.

### Common Mistakes

- Running a completely fresh depth first search for every individual query, leading to unnecessary repeated work given the shared structure across overlapping subtrees.
- Forgetting to sort each officer's direct subordinates by increasing index before performing the depth first search, breaking the required visiting order.
- Miscomputing a subtree's size, forgetting it equals the difference between the position immediately after finishing that subtree and the position where it started.
- Forgetting to check the requested position against the subtree size before indexing into the precomputed order, risking an out of range access.

### Edge Cases

| Case | Detail |
|---|---|
| A query for the root officer's own entire spreading order | Correctly handled, since the root's subtree is the entire precomputed global order from beginning to end. |
| A query for a leaf officer with no subordinates at all | Correctly handled, since a leaf's own subtree size is exactly 1, only matching a request for position 1. |
| A requested position exceeding the size of the queried officer's own subtree | Correctly identified and reported as negative 1. |
| Multiple queries targeting the exact same officer with different requested positions | Correctly and independently handled, since each query only performs a direct lookup without affecting any other query. |

### Interview Tips

This problem rewards recognizing that a seemingly per query simulation task reduces to a single precomputed traversal once the contiguous subtree property of a depth first search order is properly understood. Clearly explaining why every officer's subtree always forms an unbroken block within a single global order, computed just once from the root, demonstrates a solid grasp of the Euler tour flattening technique.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if children needed to be visited in a different order instead of always increasing index, think about how the same underlying contiguous subtree property would still hold, as long as that alternative order is applied consistently everywhere.  
>   
> If they say can you also support updates that change the tree structure between queries, think about how the precomputed order and subtree boundaries would then need to be recomputed or maintained dynamically.  
>   
> If they say what if queries needed to find not just a specific position but also, say, the count of officers within a certain depth range inside the spreading order, think about combining the same contiguous block property with additional precomputed depth information.

### Interview Follow up Questions

- How would this approach change if children needed to be visited in some order other than always increasing index?
- Can you support updates that change the tree structure between different queries?
- How would you extend this approach to answer queries about additional properties within a given officer's spreading order, not just a specific position?
- Why does every officer's subtree always form a perfectly contiguous block within a single global depth first search order?

### Pattern Connections

- Euler tour flattening, a foundational technique whenever a tree's subtree structure needs to be reduced to simple contiguous array ranges for fast querying.
- Depth first search entry position and subtree size tracking, a broadly reusable precomputation technique across many tree based competitive programming problems.
- Offline query answering through a single shared precomputation, a common strategy whenever many queries share significant overlapping structure that would otherwise be recomputed repeatedly.

> **Complexity Summary**
> 
> The optimized method runs in O(officer count plus query count) time using a single depth first search and direct lookups, with O(officer count) additional space for the precomputed order and subtree boundaries.

---

## Final Summary

- Pattern: Euler tour flattening through a single depth first search, exploiting the contiguous subtree property.
- Core Idea: every officer's own command spreading order is always exactly their own contiguous block within 1 single global depth first search order computed from the root.
- Time: O(officer count plus query count) for the optimized single precomputation approach, compared to a far slower repeated fresh search per query.
- Space: O(officer count) for storing the precomputed global order and every officer's subtree boundaries.
- Most Important Observation: a depth first search never leaves a subtree before fully completing every descendant, guaranteeing every subtree forms an unbroken contiguous block.
- Interview Difficulty: intermediate, requiring recognition of the Euler tour flattening technique to avoid redundant per query searches.
- One line memory trick: precompute 1 global DFS order with entry positions and subtree sizes, then answer every query with a direct array lookup.

---

# Practice in the code editor

## Problem

There are n officers in the Berland army. Officer 1 is the commander and has no superior. Every other officer i has exactly one direct superior p_i, with p_i < i. Officer x is a subordinate of officer y if y is the direct superior of x, or the direct superior of x is a subordinate of y. Every officer except the commander is a subordinate of the commander, so the army forms a tree rooted at officer 1.

When officer u starts spreading a command, it spreads like a depth first search. Officer u receives the command first. Then u gives the command to his direct subordinate with the smallest index who has not received it yet, and that subordinate spreads it through his whole subtree in the same way. When that is finished, u picks the next direct subordinate with the smallest index, and so on, until every subordinate of u has received the command. Officers outside the subtree of u never receive it.

You have to answer q independent queries. Query (u_i, k_i) asks: if officer u_i starts spreading a command, which officer is the k_i-th to receive it (u_i himself is the 1st)? If fewer than k_i officers receive the command, the answer is -1.

Input format: The first line contains two integers n and q. The second line contains n - 1 integers p_2, p_3, ..., p_n, where p_i is the direct superior of officer i. Each of the next q lines contains two integers u_i and k_i.

Output format: Print the q answers on a single line, separated by spaces, in the order of the queries.

## Examples

**Example 1**

```
Input:  n = 9, p = [1,1,1,3,3,3,6,7], queries = (1,1), (1,2), ..., (1,9), (3,1), ..., (3,6), (7,1), (7,2), (7,3), (9,1), (9,2)
Output: 1 2 3 5 6 8 7 9 4 3 5 6 8 7 9 7 9 -1 9 -1
```

Officer 1 has subordinates 2, 3, 4; officer 3 has 5, 6, 7; officer 6 has 8; officer 7 has 9. Spreading from 1 gives the order 1, 2, 3, 5, 6, 8, 7, 9, 4. Spreading from 3 gives 3, 5, 6, 8, 7, 9. Spreading from 7 gives 7, 9, so its 3rd officer does not exist and the answer is -1. Spreading from 9 reaches only 9.

## Constraints

- `2 <= n <= 2 * 10^5`
- `1 <= q <= 2 * 10^5`
- `1 <= p_i < i`
- `1 <= u_i, k_i <= n`

## Hints

<details><summary>Hint 1</summary>

A single DFS from the root, visiting children in increasing index order, gives one global order.

</details>

<details><summary>Hint 2</summary>

Every officer's own subtree forms a contiguous block within that global order.

</details>

<details><summary>Hint 3</summary>

Track each officer's entry position and subtree size to answer queries with a direct lookup.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n, q;
    cin >> n >> q;
    vector<int> p(n + 1);
    for (int i = 2; i <= n; i++) cin >> p[i];
    vector<pair<int,int>> queries(q);
    for (auto &qu : queries) cin >> qu.first >> qu.second;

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
        int n = sc.nextInt(), q = sc.nextInt();
        int[] p = new int[n + 1];
        for (int i = 2; i <= n; i++) p[i] = sc.nextInt();
        int[][] queries = new int[q][2];
        for (int i = 0; i < q; i++) {
            queries[i][0] = sc.nextInt();
            queries[i][1] = sc.nextInt();
        }

        // Write your solution here.
    }
}

```

**python**

```python
def main():
    n, q = map(int, input().split())
    p = [0, 0] + list(map(int, input().split()))
    queries = [tuple(map(int, input().split())) for _ in range(q)]

    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
let idx = 0;
const [n, q] = lines[idx++].split(' ').map(Number);
const p = [0, 0, ...lines[idx++].split(' ').map(Number)];
const queries = [];
for (let i = 0; i < q; i++) queries.push(lines[idx++].split(' ').map(Number));

// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
9 20
1 1 1 3 3 3 6 7
1 1
1 2
1 3
1 4
1 5
1 6
1 7
1 8
1 9
3 1
3 2
3 3
3 4
3 5
3 6
7 1
7 2
7 3
9 1
9 2
```

Expected output:

```
1 2 3 5 6 8 7 9 4 3 5 6 8 7 9 7 9 -1 9 -1
```

