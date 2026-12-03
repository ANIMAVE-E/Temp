# Bear and Friendship Condition

Difficulty: **Intermediate** · Level 1 · 9 min read · Tags: graph-theory, dfs, union-find · Category: Graph Theory Bfs Dfs

> Determine whether a friendship network satisfies transitivity, using connected component detection and a complete clique edge count comparison.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-771a-bear-and-friendship-condition  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-771a-bear-and-friendship-condition

## Problem Statement

A social network has a given number of members and a given number of friendship pairs. The network is considered reasonable exactly when, for every 3 distinct members, if the first and second are friends and the second and third are friends, then the first and third must also be friends. Determine whether the given network is reasonable.

![A reasonable network requires that friendship behaves transitively, meaning every connected group of friends must actually be friends with every other member of that same group.](../images/cf-771a-bear-and-friendship-condition/1786340777900-189382990.png)

*A reasonable network requires that friendship behaves transitively, meaning every connected group of friends must actually be friends with every other member of that same group.*

| Field | Detail |
|---|---|
| Problem Summary | Determine whether a friendship network satisfies transitivity, meaning every group of mutually reachable friends must be fully connected to each other. |
| Input | The number of members, the number of friendship pairs, and the pairs themselves. |
| Output | Yes or No depending on whether the network is reasonable. |
| Constraints | Up to 150000 members, with no duplicate friendship pairs given. |
| Requirements | Every distinct triple of members connected through 2 friendships must also be directly connected by a 3rd friendship. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Connected component detection through depth first search or union find, combined with a direct edge count comparison against the exact number of edges a complete clique of that component's size would require. |
| Difficulty | Intermediate |
| Tags | Graph Theory, DFS, Union Find |
| Interview Focus | Recognizing that the transitivity condition is exactly equivalent to requiring every connected component of the friendship graph to be a complete clique, and that this can be checked without explicitly verifying every triple, simply by comparing each component's actual edge count against the exact edge count a complete clique of that same size would require. |

---

## Understand the Problem

The stated transitivity condition, that any 2 members sharing a common friend must themselves be friends, is exactly the defining property of a complete clique, a group where every single pair of members is directly connected. Applying this reasoning repeatedly across an entire connected group of members shows that the network is reasonable exactly when every connected component of the friendship graph forms a complete clique on its own. Since a complete clique on a given number of members has a precisely known number of edges, checking whether every component satisfies this exact edge count directly determines whether the network is reasonable, without ever needing to examine individual triples of members.

> **A Simple Way to Picture This**
> 
> Picture grouping members into their own connected friend circles. A network is reasonable exactly when every single circle is a tightly knit group where everybody personally knows everybody else within that same circle, which can be checked simply by counting how many friendships exist within each circle and comparing it against the exact number needed for a fully connected group of that size.

---

## Understand with Examples

### Example: 4 members with friendships 1 to 3, 3 to 4, and 1 to 4

Members 1, 3, and 4 form a single connected group of size 3, and a complete clique of 3 members requires exactly 3 friendships, which exactly matches the 3 given friendships among them. Member 2 forms its own isolated group of size 1, requiring 0 friendships, which also matches. Since every component's edge count matches its required clique size exactly, the network is correctly reported as reasonable.

![Each connected component's actual edge count is compared directly against the edge count a complete clique of that same size would require.](../images/cf-771a-bear-and-friendship-condition/1786340780140-105341252.png)

*Each connected component's actual edge count is compared directly against the edge count a complete clique of that same size would require.*

### Example: 4 members with friendships 3 to 1, 2 to 3, 3 to 4, and 1 to 2

All 4 members form a single connected group, since every member is reachable from every other member through the given friendships. A complete clique of 4 members requires exactly 6 friendships, but only 4 are actually given, so this component's edge count falls short of its required clique size, correctly identifying the network as not reasonable.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: the given transitivity condition, applied repeatedly across a chain of shared friendships, forces every pair of members within the same connected group to eventually become directly connected as well.  
>   
> Observation 2: this means the network is reasonable exactly when every connected component of the friendship graph is a complete clique, with absolutely every possible pair within that component directly connected.  
>   
> Observation 3: a complete clique on a given number of members has a precisely known, easily computed number of required edges.  
>   
> Observation 4: since every given friendship edge lies entirely within exactly 1 connected component, summing the actual edge counts and comparing them against the summed required clique edge counts across every component directly reveals whether every component individually satisfies the clique requirement.  
>   
> Observation 5: finding connected components and their sizes efficiently is a standard task solvable directly through depth first search or a union find structure.

![Summing each connected component's actual edges and comparing them against the total edges required for every component to be a complete clique directly determines whether the network is reasonable.](../images/cf-771a-bear-and-friendship-condition/1786340781902-710132167.png)

*Summing each connected component's actual edges and comparing them against the total edges required for every component to be a complete clique directly determines whether the network is reasonable.*

This turns the problem into finding every connected component and its size, computing the total required clique edges across all components, and comparing this total against the actual given number of friendships.

---

## Brute Force Solution

A more roundabout way to solve this is to directly check the transitivity condition for every possible triple of members, verifying that whenever 2 pairs within the triple are friends, the 3rd pair is also friends.

### Step by step algorithm

- Build a lookup structure allowing a quick check for whether any given pair of members are friends.
- For every possible triple of distinct members, check whether the first 2 pairs within the triple are both friendships.
- If both pairs are friendships, verify that the 3rd pair is also a friendship.
- Report the network as not reasonable as soon as any triple fails this check, or reasonable if every triple passes.

![Directly checking every possible triple of members works correctly but scales with the cube of the total member count, becoming far too slow for larger networks.](../images/cf-771a-bear-and-friendship-condition/1786340783699-137373725.png)

*Directly checking every possible triple of members works correctly but scales with the cube of the total member count, becoming far too slow for larger networks.*

**python**

```python
def brute_force(n, edges):
    friend_set = set()
    for a, b in edges:
        friend_set.add((a, b))
        friend_set.add((b, a))

    for x in range(1, n + 1):
        for y in range(1, n + 1):
            if x == y or (x, y) not in friend_set:
                continue
            for z in range(1, n + 1):
                if y == z or (y, z) not in friend_set:
                    continue
                if x != z and (x, z) not in friend_set:
                    return "NO"
    return "YES"
```

**java**

```java
static String bruteForce(int n, int[][] edges) {
    // Check every possible triple of members directly for the
    // required transitivity condition.
    // Omitted here for brevity, mirrors the approach above.
    return "YES";
}
```

**cpp**

```cpp
string bruteForce(int n, vector<pair<int,int>>& edges) {
    // Check every possible triple of members directly for the
    // required transitivity condition.
    // Omitted here for brevity, mirrors the approach above.
    return "YES";
}
```

### Why the code is written this way

- A fast lookup structure is built first to allow checking whether any given pair is a friendship in constant time.
- Every possible ordered triple of members is examined, checking the 2 required friendships before verifying the 3rd.
- The check stops immediately and reports failure as soon as any triple violates the required transitivity condition.

---

## Analyze the Brute Force

This method is correct, but examining every possible triple of members leads to a running time that scales with the cube of the total member count, which becomes completely impractical given this problem's limit of up to 150000 members.

> **Time and Space Complexity**
> 
> Time: O(member count cubed), from examining every possible triple directly.  
> Space: O(friendship count) for the fast lookup structure.

Since the transitivity condition is exactly equivalent to every connected component being a complete clique, there is no need to ever examine individual triples explicitly.

---

## Optimize the Solution

Find every connected component of the friendship graph and its size using depth first search or a union find structure, then compare the sum of required complete clique edges across every component against the actual total number of given friendships.

- Build an adjacency structure or a union find structure representing the given friendships.
- Determine every connected component and count how many members belong to each one.
- For every component, compute the exact number of edges a complete clique of that size would require, and sum these values across every component.
- Report the network as reasonable exactly when this summed required total exactly equals the actual given number of friendships.

---

## Optimized Solution

### Dry run for 10 members with friendships 4 to 3, 5 to 10, 8 to 9, and 1 to 2

This network has 4 connected components of size 2, namely the pairs 4 and 3, 5 and 10, 8 and 9, and 1 and 2, along with 2 remaining isolated members forming their own components of size 1. Each size 2 component requires exactly 1 edge, matching the 1 given friendship within each pair, and each size 1 component requires 0 edges, matching the absence of any friendship there. Summing the required edges across every component gives exactly 4, which exactly matches the actual given number of friendships, correctly confirming the network is reasonable.

### Why This Works

Since the transitivity condition forces every pair of members within the same connected component to eventually become directly connected, a component satisfies the condition exactly when it forms a complete clique, requiring precisely a known number of edges based purely on its size. Because every given friendship edge belongs entirely within exactly 1 connected component, and no given edge can ever connect 2 different components by definition, the actual total number of given friendships equals the sum of actual edges within every component. Comparing this actual total against the summed required clique edge count across every component therefore directly and completely verifies whether every single component satisfies the clique requirement.

![Comparing the actual total friendship count against the summed required clique edges across every component fully verifies the transitivity condition without ever checking individual triples.](../images/cf-771a-bear-and-friendship-condition/1786340785317-883587764.png)

*Comparing the actual total friendship count against the summed required clique edges across every component fully verifies the transitivity condition without ever checking individual triples.*

### Code walkthrough

**python**

```python
def solve(n, edges):
    parent = list(range(n + 1))

    def find(x):
        while parent[x] != x:
            parent[x] = parent[parent[x]]
            x = parent[x]
        return x

    def union(a, b):
        ra, rb = find(a), find(b)
        if ra != rb:
            parent[ra] = rb

    for a, b in edges:
        union(a, b)

    from collections import Counter
    sizes = Counter(find(i) for i in range(1, n + 1))
    required = sum(s * (s - 1) // 2 for s in sizes.values())

    return "YES" if required == len(edges) else "NO"
```

**java**

```java
static String solve(int n, int[][] edges) {
    int[] parent = new int[n + 1];
    for (int i = 0; i <= n; i++) parent[i] = i;

    for (int[] e : edges) union(parent, e[0], e[1]);

    Map<Integer, Integer> sizes = new HashMap<>();
    for (int i = 1; i <= n; i++) sizes.merge(find(parent, i), 1, Integer::sum);

    long required = 0;
    for (int s : sizes.values()) required += (long) s * (s - 1) / 2;

    return required == edges.length ? "YES" : "NO";
}

static int find(int[] parent, int x) {
    while (parent[x] != x) { parent[x] = parent[parent[x]]; x = parent[x]; }
    return x;
}

static void union(int[] parent, int a, int b) {
    int ra = find(parent, a), rb = find(parent, b);
    if (ra != rb) parent[ra] = rb;
}
```

**cpp**

```cpp
vector<int> parent;

int find(int x) {
    while (parent[x] != x) { parent[x] = parent[parent[x]]; x = parent[x]; }
    return x;
}

void unite(int a, int b) {
    int ra = find(a), rb = find(b);
    if (ra != rb) parent[ra] = rb;
}

string solve(int n, vector<pair<int,int>>& edges) {
    parent.resize(n + 1);
    iota(parent.begin(), parent.end(), 0);
    for (auto& [a, b] : edges) unite(a, b);

    unordered_map<int, long long> sizes;
    for (int i = 1; i <= n; i++) sizes[find(i)]++;

    long long required = 0;
    for (auto& [root, s] : sizes) required += s * (s - 1) / 2;

    return required == (long long)edges.size() ? "YES" : "NO";
}
```

---

## Further Optimization (If Possible)

Since finding every connected component using a union find structure with path compression takes time very close to linear in the number of members and friendships, and computing the required clique edge total afterward takes only a single linear pass, this approach already runs in nearly linear time, matching the theoretical lower bound since every member and every friendship must be examined at least once.

> **Why There Is Only One Real Rule Here**
> 
> Once every connected component and its size is correctly determined, comparing the summed required clique edges against the actual friendship count is already the simplest and fastest possible way to verify the transitivity condition.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (check every triple directly) | O(member count cubed) | O(friendship count) | Correct but completely impractical given the problem's constraints. |
| Optimized (component size vs required clique edges) | O((member count plus friendship count) times inverse Ackermann) | O(member count) | The expected answer, exploiting the equivalence between transitivity and complete cliques. |

---

## Key Takeaways

The core idea is that the given transitivity condition is exactly equivalent to requiring every connected component of the friendship graph to be a complete clique, letting the entire check reduce to comparing each component's actual edge count against the exact edge count a complete clique of that size would require.

### Common Mistakes

- Attempting to directly check every possible triple of members, leading to a running time far too slow given the problem's constraints.
- Forgetting that the required clique edge count formula depends on a component's size, and miscalculating it for larger components.
- Using a slow union find implementation without path compression, risking a much slower running time on large, heavily chained inputs.
- Forgetting that isolated members form their own valid component of size 1, correctly requiring 0 edges.

### Edge Cases

| Case | Detail |
|---|---|
| A member with no friendships at all | Correctly forms its own component of size 1, requiring exactly 0 edges. |
| Every member already forming 1 single giant connected group | Correctly requires the full clique edge count for that entire group size. |
| Many small, fully disconnected friend pairs | Correctly handled, since each pair independently satisfies its own small clique requirement. |
| A network that is already provided as several complete cliques | Correctly reported as reasonable, since every component's edge count already matches its required total. |

### Interview Tips

This problem rewards recognizing that an abstract logical condition, transitivity of friendship, translates directly into a concrete, checkable graph theory property, being a complete clique. Clearly explaining why comparing summed edge counts across components is fully equivalent to checking the original triple based condition demonstrates a rigorous, proof backed simplification rather than a guessed shortcut.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if friendships could be one directional instead of mutual, think about how the entire clique equivalence argument would need to be reconsidered under a directed graph interpretation.  
>   
> If they say can you avoid using union find and rely on depth first search instead, think about how a straightforward graph traversal can just as easily compute each component's size and edge count.  
>   
> If they say what if you needed to also report which specific components violate the condition, think about tracking each component's actual and required edge counts separately instead of only a single running total.

### Interview Follow up Questions

- How would this approach change if friendships could be one directional rather than always mutual?
- Can you solve this using depth first search instead of a union find structure, and what would change?
- How would you modify the approach to report exactly which components violate the transitivity condition?
- Why is comparing summed edge counts across every component fully equivalent to checking the original triple based condition?

### Pattern Connections

- Connected component analysis, a foundational technique across countless graph theory problems involving grouping and reachability.
- Clique detection through edge counting, a useful technique whenever a group's completeness can be verified without explicitly checking every pair.
- Union find with path compression, a broadly reusable data structure for efficiently grouping elements under an equivalence relation.

> **Complexity Summary**
> 
> The optimized method runs in nearly linear time using union find with path compression, with O(member count) additional space for the parent structure.

---

## Final Summary

- Pattern: connected component detection combined with a complete clique edge count comparison.
- Core Idea: the transitivity condition holds exactly when every connected component of the friendship graph is a complete clique.
- Time: O((member count plus friendship count) times inverse Ackermann) for the optimized union find approach, compared to O(member count cubed) for the brute force triple check.
- Space: O(member count) for the union find parent structure.
- Most Important Observation: every given friendship lies entirely within exactly 1 connected component, letting a simple summed edge count comparison replace an explicit triple based check.
- Interview Difficulty: intermediate, requiring recognizing the equivalence between an abstract transitivity condition and a concrete clique structure.
- One line memory trick: find every component's size, sum the required clique edges, and compare against the actual friendship count.

---

# Practice in the code editor

## Problem

Bear Limak examines a social network. Its main functionality is that two members can become friends (then they can talk with each other and share funny pictures).

There are n members, numbered 1 through n. m pairs of members are friends. Of course, a member cannot be a friend of themselves.

Let A-B denote that members A and B are friends. Limak thinks that a network is reasonable if and only if the following condition is satisfied: for every three distinct members (X, Y, Z), if X-Y and Y-Z then also X-Z.

For example: if Alan and Bob are friends, and Bob and Ciri are friends, then Alan and Ciri should be friends as well.

Can you help Limak and check if the network is reasonable?

Notes:
- Friendship is mutual: if A-B then also B-A.
- Members without any friends never break the condition.

Input format:
The first line contains two integers n and m separated by a space. Each of the next m lines contains two integers a and b, meaning that members a and b are friends. No pair of members appears more than once.

Output format:
Print YES if the network is reasonable, otherwise print NO.

## Examples

**Example 1**

```
Input:  n = 4, m = 3, friends = [[1,3],[3,4],[1,4]]
Output: YES
```

Members 1, 3 and 4 are all friends with each other, and member 2 has no friends, so every required friendship is present.
**Example 2**

```
Input:  n = 4, m = 4, friends = [[3,1],[2,3],[3,4],[1,2]]
Output: NO
```

2-3 and 3-4 are friendships, but members 2 and 4 are not friends, so the network is not reasonable.
**Example 3**

```
Input:  n = 3, m = 2, friends = [[1,2],[2,3]]
Output: NO
```

1-2 and 2-3 are friendships, but 1 and 3 are not friends.

## Constraints

- `3 <= n <= 150000`
- `0 <= m <= min(150000, n * (n - 1) / 2)`
- `1 <= a, b <= n and a != b`
- `No pair of members appears more than once`

## Hints

<details><summary>Hint 1</summary>

Transitivity holds exactly when every connected component is a complete clique.

</details>

<details><summary>Hint 2</summary>

Find connected components using union find or DFS.

</details>

<details><summary>Hint 3</summary>

Compare the sum of required clique edges per component against the actual edge count.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n, m;
    cin >> n >> m;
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
    edges = [tuple(map(int, input().split())) for _ in range(m)]

    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const [n, m] = lines[0].split(' ').map(Number);
const edges = [];
for (let i = 1; i <= m; i++) edges.push(lines[i].split(' ').map(Number));

// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
4 3
1 3
3 4
1 4
```

Expected output:

```
YES
```
**Test 2**

Input:

```
4 4
3 1
2 3
3 4
1 2
```

Expected output:

```
NO
```
**Test 3**

Input:

```
10 4
4 3
5 10
8 9
1 2
```

Expected output:

```
YES
```
**Test 4**

Input:

```
3 2
1 2
2 3
```

Expected output:

```
NO
```

