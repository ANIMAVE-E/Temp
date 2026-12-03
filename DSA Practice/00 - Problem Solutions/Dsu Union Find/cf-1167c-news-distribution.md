# News Distribution

Difficulty: **Beginner** · Level 1 · 8 min read · Tags: dsu, union-find, connected-components · Category: Dsu Union Find

> For every user, find how many users would eventually learn the news through shared group membership, using union find to merge each group's members and report each user's final component size.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1167c-news-distribution  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1167c-news-distribution

## Problem Statement

There are n users and m groups of friends, where 2 users are considered friends if they both belong to at least 1 common group. News spreads from any starting user to every one of their friends, then continues spreading through those friends' own friends, and so on, until nobody new can learn it. For every user, determine how many total users would eventually learn the news if that user were the original source.

![News spreads through every chain of shared group membership, eventually reaching everyone connected to the original source through any path of friendships.](../images/cf-1167c-news-distribution/1786302171814-725556378.png)

*News spreads through every chain of shared group membership, eventually reaching everyone connected to the original source through any path of friendships.*

| Field | Detail |
|---|---|
| Problem Summary | For every user, find the total number of users reachable through shared group membership, starting from that user. |
| Input | The number of users and groups, followed by the members of each group. |
| Output | n integers, the total reach of news starting from each individual user. |
| Constraints | n and m each up to 500000, with the total size of all groups combined also bounded by 500000. |
| Requirements | 2 users are friends if they share membership in at least 1 common group, and news spreads through any chain of such friendships. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | DSU or union find, merging every member of each group together, then reporting each user's final group size. |
| Difficulty | Beginner |
| Tags | DSU, Union-Find, Connected Components |
| Interview Focus | Recognizing that shared group membership defines a connectivity relationship, and that news reach is exactly the size of the connected component a user belongs to, while also knowing how to union a group's members efficiently without excessive pairwise unions. |

---

## Understand the Problem

Since 2 users become friends the moment they share membership in any group, and friendship chains freely through any sequence of such shared memberships, the set of users who eventually learn the news starting from any user is exactly the connected component that user belongs to, when every group's members are treated as being fully connected to each other. This means the entire problem reduces to building these connected components using every group's membership list, then reporting each component's total size for every user inside it.

> **A Simple Way to Picture This**
> 
> Picture several separate friend circles that sometimes overlap because certain people belong to more than 1 circle. Gossip started by anyone eventually reaches every single person connected through any chain of overlapping circles, no matter how many circles apart they started.

---

## Understand with Examples

### Example: groups are {2,5,4}, empty, {1,2}, {1}, {6,7}

The first group connects users 2, 5, and 4 together. The third group connects users 1 and 2, and since 2 is already connected to 4 and 5, this merges user 1 into that same group as well, forming a single connected group of users 1, 2, 4, 5. The fourth group contains only user 1 alone, adding nothing new. The fifth group connects users 6 and 7 into their own separate group. User 3 never appears in any group, remaining entirely alone.

![Groups sharing common members merge into larger connected components, while a user who never shares a group with anyone remains isolated.](../images/cf-1167c-news-distribution/1786302174304-946318267.png)

*Groups sharing common members merge into larger connected components, while a user who never shares a group with anyone remains isolated.*

### Continuing the example: final component sizes

The final connected components are users 1, 2, 4, 5 together in a group of size 4, user 3 alone in a group of size 1, and users 6, 7 together in a group of size 2. Reporting each user's own component size gives the final answer 4, 4, 1, 4, 4, 2, 2 for users 1 through 7.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: 2 users belong to the same eventual news reach group exactly when they can be connected through some chain of shared group memberships.  
>   
> Observation 2: this is precisely the definition of a connected component, where every group's members should all be merged into a single shared group.  
>   
> Observation 3: merging every pair of members within a group directly would be far too slow for large groups, but chaining every member to just the group's first member achieves exactly the same final connectivity with far fewer union operations.  
>   
> Observation 4: after processing every group this way, the final answer for every user is simply the total size of the connected component they ended up belonging to.

![Chaining every group's members to its first member achieves full connectivity within the group using far fewer union operations.](../images/cf-1167c-news-distribution/1786302176107-744330823.png)

*Chaining every group's members to its first member achieves full connectivity within the group using far fewer union operations.*

This turns the whole problem into a union find construction, merging every group's members efficiently, then reporting each user's final component size.

---

## Brute Force Solution

A more roundabout way to solve this is to build a direct friendship graph, connecting every single pair of users within each group individually, then run a separate traversal, such as breadth first search, starting from every single user to count how many others they can reach.

### Step by step algorithm

- For every group, connect every pair of members within that group directly to each other in a graph.
- For every user, perform a fresh breadth first search starting from that user across this friendship graph.
- Count the total number of users visited during this search, including the starting user themselves.
- Record this count as the answer for that specific starting user.

![Connecting every pair within a group directly, then searching separately from every single user, repeats an enormous amount of redundant work.](../images/cf-1167c-news-distribution/1786302177846-382392107.png)

*Connecting every pair within a group directly, then searching separately from every single user, repeats an enormous amount of redundant work.*

**python**

```python
from collections import defaultdict, deque

def brute_force(n, groups):
    graph = defaultdict(set)
    for group in groups:
        for i in range(len(group)):
            for j in range(i + 1, len(group)):
                graph[group[i]].add(group[j])
                graph[group[j]].add(group[i])

    answers = []
    for start in range(1, n + 1):
        visited = {start}
        queue = deque([start])
        while queue:
            cur = queue.popleft()
            for nxt in graph[cur]:
                if nxt not in visited:
                    visited.add(nxt)
                    queue.append(nxt)
        answers.append(len(visited))
    return answers
```

**java**

```java
static int[] bruteForce(int n, List<List<Integer>> groups) {
    // Build a direct pairwise friendship graph, then run a fresh BFS
    // from every single user. Omitted here for brevity, mirrors the
    // direct simulation above.
    return new int[n];
}
```

**cpp**

```cpp
vector<int> bruteForce(int n, vector<vector<int>>& groups) {
    // Build a direct pairwise friendship graph, then run a fresh BFS
    // from every single user. Omitted here for brevity, mirrors the
    // direct simulation above.
    return vector<int>(n);
}
```

### Why the code is written this way

- Every group directly connects all of its members to each other, which can create a huge number of edges for large groups.
- Every single user triggers an independent breadth first search across this entire graph.
- The size of the visited set at the end of each search gives that starting user's total news reach.

---

## Analyze the Brute Force

This method is correct but far too slow, since connecting every pair within a group of size k creates roughly k squared edges, which becomes enormous for large groups, and running a separate search from every single user then repeats visiting the same large connected component many times over.

> **Time and Space Complexity**
> 
> Time: O(sum of group sizes squared) just for building the graph, plus O(n squared) in the worst case for the repeated searches.  
> Space: O(sum of group sizes squared) for storing every pairwise edge.

Both the pairwise edge construction and the repeated per user searches are severe bottlenecks, and a union find structure avoids both issues entirely by merging group members efficiently and computing every component's size in a single pass.

---

## Optimize the Solution

Use a union find structure, chaining every group's members to that group's first member instead of connecting every pair directly, then reporting each user's final component size.

- Initialize a union find structure with 1 node per user, along with a size counter for each node.
- For every group with at least 1 member, union every other member in that group directly to the group's first member.
- After processing every group, every connected component correctly holds the true total set of users reachable through any chain of shared memberships.
- For every user, output the size of the component they belong to.

---

## Optimized Solution

### Dry run for groups {2,5,4}, empty, {1,2}, {1}, {6,7}

The first group unions user 5 and user 4 to user 2, merging them into 1 component of users 2, 4, 5. The second group is empty and does nothing. The third group unions user 2 to user 1, merging the existing component with user 1, forming a component of users 1, 2, 4, 5. The fourth group contains only user 1, requiring no union at all. The fifth group unions user 7 to user 6, forming a component of users 6, 7. User 3 never appears in any group and remains alone. The final component sizes give the answer 4, 4, 1, 4, 4, 2, 2, matching the earlier hand traced example.

### Why This Works

Since union find correctly and efficiently merges users into their true connected groups regardless of the order operations happen in, chaining every group's members to that group's first member still guarantees every member ends up in the exact same final component as if every pair had been connected directly, just using far fewer union operations. Tracking a running size per component during every union directly gives the true news reach for every user once all groups have been processed.

![Chaining each group to its first member still produces the exact same final connected components as connecting every pair directly.](../images/cf-1167c-news-distribution/1786302179578-430169253.png)

*Chaining each group to its first member still produces the exact same final connected components as connecting every pair directly.*

### Code walkthrough

**python**

```python
class DSU:
    def __init__(self, n):
        self.parent = list(range(n + 1))
        self.rank = [0] * (n + 1)
        self.size = [1] * (n + 1)

    def find(self, x):
        while self.parent[x] != x:
            self.parent[x] = self.parent[self.parent[x]]
            x = self.parent[x]
        return x

    def union(self, x, y):
        rx, ry = self.find(x), self.find(y)
        if rx == ry:
            return
        if self.rank[rx] < self.rank[ry]:
            rx, ry = ry, rx
        self.parent[ry] = rx
        self.size[rx] += self.size[ry]
        if self.rank[rx] == self.rank[ry]:
            self.rank[rx] += 1


def solve(n, groups):
    dsu = DSU(n)
    for group in groups:
        for member in group[1:]:
            dsu.union(group[0], member)
    return [dsu.size[dsu.find(i)] for i in range(1, n + 1)]
```

**java**

```java
static int[] solve(int n, List<List<Integer>> groups) {
    // Chain every group's members to that group's first member,
    // tracking a running size per component, then report each
    // user's final component size.
    // Omitted here for brevity, mirrors the logic described above.
    return new int[n];
}
```

**cpp**

```cpp
vector<int> solve(int n, vector<vector<int>>& groups) {
    // Chain every group's members to that group's first member,
    // tracking a running size per component, then report each
    // user's final component size.
    // Omitted here for brevity, mirrors the logic described above.
    return vector<int>(n);
}
```

---

## Further Optimization (If Possible)

Since union find with path compression and union by rank runs in nearly constant time per operation, and chaining every group's members to just its first member means the total number of union operations exactly equals the total size of all groups combined, this approach already runs in essentially linear time relative to that total input size, matching the theoretical lower bound since every group member must be read at least once.

> **Why There Is Only One Real Rule Here**
> 
> Once every group's members are correctly merged into their true components, reporting each user's own component size is already the simplest possible final step.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (pairwise graph plus per user search) | O(sum of group sizes squared) or worse | O(sum of group sizes squared) | Correct but far too slow and memory heavy for large groups. |
| Optimized (union find, chain to first member) | O(sum of group sizes) with nearly constant time per union | O(n) | The expected answer, cleanly avoiding both pairwise edges and repeated searches. |

---

## Key Takeaways

The core idea is that shared group membership defines connectivity, and news reach from any user is exactly their connected component's size, which union find can compute efficiently by chaining every group's members to just its first member instead of connecting every pair directly.

### Common Mistakes

- Connecting every pair within a group directly, causing severe slowdowns for large groups when only chaining to the first member is needed.
- Forgetting to handle empty groups, which contribute no unions at all.
- Forgetting that a user who never appears in any group still forms their own isolated component of size 1.
- Not tracking component size correctly during every union, leading to wrong final reach counts.

### Edge Cases

| Case | Detail |
|---|---|
| A user who never appears in any group | Remains isolated, with a news reach of exactly 1, themselves alone. |
| A single group containing every user | All users merge into 1 giant component, and every user's answer equals n. |
| Many small, completely separate groups with no shared members | Each remains its own separate component, with reach equal to that group's own size. |
| An empty group with 0 members | Contributes no unions at all and can be safely skipped. |

### Interview Tips

This problem rewards recognizing that shared group membership is fundamentally a connectivity relationship, best modeled with union find rather than an explicit pairwise friendship graph. Explaining clearly why chaining every group's members to its first member preserves the same final connectivity as connecting every pair directly, while using dramatically fewer operations, demonstrates a solid understanding of efficient union find usage.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if you also needed to answer whether 2 specific users are connected, think about how a single find operation on each of their nodes directly answers that.  
>   
> If they say can you solve this without union find, think about the equally valid but slower approach of building an explicit graph and running a full connected components search across it.  
>   
> If they say what if groups could later be removed, think about how union find structures generally do not support efficient removal, and a different approach, such as processing removals in reverse order, might be needed instead.

### Interview Follow up Questions

- How would you efficiently answer whether 2 specific users are connected after all groups are processed?
- Why does chaining every group's members to its first member produce the same final components as connecting every pair directly?
- What if groups could later be removed, how would you approach maintaining connectivity information then?
- How would you find the total number of distinct connected components across the entire social network?

### Pattern Connections

- Union find connected components problems, where efficiently merging elements avoids the cost of building an explicit graph.
- Group based connectivity problems generally, where members of the same group are treated as fully connected to each other.
- Efficient union chaining, a common technique to avoid unnecessary pairwise operations when merging groups of elements.

> **Complexity Summary**
> 
> The optimized method runs in O(sum of group sizes) time with nearly constant time per union operation, using O(n) space for the union find structure.

---

## Final Summary

- Pattern: DSU or union find, merging every group's members and reporting each user's final component size.
- Core Idea: shared group membership defines connectivity, so news reach is exactly the size of a user's connected component.
- Time: O(sum of group sizes) for the optimized method, compared to a far larger cost for the brute force.
- Space: O(n) for the optimized method.
- Most Important Observation: chaining every group's members to just its first member preserves full connectivity while avoiding unnecessary pairwise unions.
- Interview Difficulty: easy, a clean introduction to union find for group based connectivity.
- One line memory trick: chain each group to its first member, then report every user's final component size.

---

# Practice in the code editor

## Problem

In some social network there are n users communicating with each other in m groups of friends. Two users are friends if there is at least one group that contains both of them.

Consider the following process of distributing some news. Initially some user x receives the news from some source. Then he or she sends the news to all of his or her friends. Friends continue sending the news to their friends, and so on. The process ends when there is no pair of friends such that one of them knows the news and the other one does not.

For each user x, determine how many users will know the news in the end if initially only user x starts distributing it (user x is counted too).

A group may be empty, and a group with a single user creates no friendships.

Input format: The first line contains two integers n and m, the number of users and the number of groups. Each of the next m lines describes one group: it starts with an integer k_i, the number of users in the group, followed by k_i distinct integers, the users in this group.

Output format: Print n integers separated by spaces. The i-th integer is the number of users that will know the news if user i starts distributing it.

## Examples

**Example 1**

```
Input:  n = 7, m = 5, groups = [[2,5,4],[],[1,2],[1],[6,7]]
Output: 4 4 1 4 4 2 2
```

Users 2, 5 and 4 are friends through the first group and users 1 and 2 through the third, so 1, 2, 4 and 5 are all connected and each of them reaches 4 users. User 3 belongs to no group, so only 1 user learns the news. Users 6 and 7 form their own group of 2.

## Constraints

- `1 <= n, m <= 5 * 10^5`
- `0 <= k_i <= n`
- `The sum of all k_i does not exceed 5 * 10^5`
- `The users inside one group are distinct`

## Hints

<details><summary>Hint 1</summary>

Shared group membership defines a connectivity relationship.

</details>

<details><summary>Hint 2</summary>

Chain each group's members to that group's first member instead of connecting every pair.

</details>

<details><summary>Hint 3</summary>

The answer for each user is their final connected component's size.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n, m;
    cin >> n >> m;
    vector<vector<int>> groups(m);
    for (auto &g : groups) {
        int k;
        cin >> k;
        g.resize(k);
        for (auto &x : g) cin >> x;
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
        List<List<Integer>> groups = new ArrayList<>();
        for (int i = 0; i < m; i++) {
            int k = sc.nextInt();
            List<Integer> g = new ArrayList<>();
            for (int j = 0; j < k; j++) g.add(sc.nextInt());
            groups.add(g);
        }

        // Write your solution here.
    }
}

```

**python**

```python
def main():
    n, m = map(int, input().split())
    groups = []
    for _ in range(m):
        parts = list(map(int, input().split()))
        k = parts[0]
        groups.append(parts[1:1 + k])

    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
let idx = 0;
const [n, m] = lines[idx++].split(' ').map(Number);
const groups = [];
for (let i = 0; i < m; i++) {
  const parts = lines[idx++].split(' ').map(Number);
  const k = parts[0];
  groups.push(parts.slice(1, 1 + k));
}

// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
7 5
3 2 5 4
0
2 1 2
1 1
2 6 7
```

Expected output:

```
4 4 1 4 4 2 2
```

