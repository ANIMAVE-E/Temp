# Ping-Pong (Easy Version)

Difficulty: **Beginner** · Level 1 · 8 min read · Tags: graph-theory, bfs, dfs · Category: Graph Theory Bfs Dfs

> Handle interval addition and path-existence queries where a move requires an endpoint to land strictly inside the destination interval, using an incrementally maintained directed graph and BFS.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-320b-ping-pong  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-320b-ping-pong

## Problem Statement

A growing collection of intervals starts out empty, and 2 kinds of queries arrive over time. The first kind adds a brand new interval, always strictly longer than every interval added so far. The second kind asks whether a path exists from 1 previously added interval to another, where a single move from one interval to a second interval is allowed exactly when 1 of the first interval's own 2 endpoints lies strictly inside the second interval. Answer every query of the second kind.

![A move between 2 intervals is only allowed when one of the source interval's own endpoints lands strictly inside the destination interval.](../images/cf-320b-ping-pong/1786348004852-34157756.png)

*A move between 2 intervals is only allowed when one of the source interval's own endpoints lands strictly inside the destination interval.*

| Field | Detail |
|---|---|
| Problem Summary | Handle interval addition queries and path existence queries between previously added intervals, where a move requires an endpoint to land strictly inside the destination. |
| Input | A sequence of queries, either adding a new interval or asking about path existence between 2 previously added intervals. |
| Output | For every path existence query, Yes or No depending on whether a valid sequence of moves connects the 2 given intervals. |
| Constraints | Up to 100 total queries, with every newly added interval guaranteed strictly longer than every previously added interval. |
| Requirements | A move from 1 interval to another requires 1 of the source interval's own 2 endpoints to lie strictly inside the destination interval, and the move direction matters. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Directed graph reachability using breadth first search, since the total number of intervals is guaranteed small enough to directly build a full directed graph of every valid move and answer each path query with a straightforward traversal. |
| Difficulty | Beginner |
| Tags | Graph Theory, BFS, DFS |
| Interview Focus | Recognizing that the described move rule defines a directed edge between every pair of intervals where it applies, that this graph can be fully and directly constructed since the total number of intervals never exceeds the small overall query limit, and that a standard breadth first search or depth first search from the starting interval directly answers every path existence query. |

---

## Understand the Problem

Every pair of intervals either does or does not satisfy the described move rule, checking whether 1 of the source interval's own 2 endpoints lies strictly inside the destination interval, and this rule can be evaluated directly and independently for any given ordered pair of intervals using simple numeric comparisons. Since the total number of queries, and therefore the total number of intervals ever added, is guaranteed to stay small, building a complete directed graph capturing every single valid move between every pair of currently added intervals is entirely feasible, letting every path existence query be answered directly through a standard graph traversal starting from the queried source interval.

> **A Simple Way to Picture This**
> 
> Picture drawing an arrow from 1 interval to another every single time 1 of the first interval's own endpoints happens to land strictly inside the second. Answering whether a path exists between any 2 intervals then simply means checking whether a chain of these arrows connects them.

---

## Understand with Examples

### Example: adding interval (1,5), then interval (5,11), then querying a path between them

Checking the move rule in both directions between these 2 specific intervals, neither of interval (1,5)'s own endpoints, 1 and 5, lands strictly inside interval (5,11), and neither of interval (5,11)'s own endpoints, 5 and 11, lands strictly inside interval (1,5) either, since the shared boundary value 5 never counts as strictly inside. This correctly gives a negative result for the path query between them.

![Building a complete directed graph of every valid move, given the guaranteed small total interval count, allows every path query to be answered directly through a standard traversal.](../images/cf-320b-ping-pong/1786348007314-484959124.png)

*Building a complete directed graph of every valid move, given the guaranteed small total interval count, allows every path query to be answered directly through a standard traversal.*

### Example: adding a 3rd interval (2,9) that bridges the previous 2 intervals, then repeating the same path query

This newly added interval's own endpoints happen to interact favorably with both previously added intervals, creating valid moves connecting everything together into 1 single reachable group. Repeating the earlier path query between the original 2 intervals now correctly finds a valid connecting path through this newly added bridging interval, giving a positive result.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: the described move rule can be checked directly and independently for any given ordered pair of intervals using simple numeric comparisons against their endpoints.  
>   
> Observation 2: since the total number of queries is guaranteed small, the total number of intervals ever added is also guaranteed small, making it entirely feasible to maintain a complete directed graph of every valid move.  
>   
> Observation 3: whenever a new interval is added, checking the move rule against every previously added interval, in both directions, correctly updates this graph with every newly introduced valid move.  
>   
> Observation 4: a standard graph traversal, such as breadth first search or depth first search, starting from the queried source interval, directly determines whether the queried destination interval is reachable.  
>   
> Observation 5: repeating this direct traversal independently for every single path existence query correctly and completely answers the entire problem.

![Maintaining a complete directed graph and running a direct traversal for every path query correctly and completely answers the entire problem given the guaranteed small interval count.](../images/cf-320b-ping-pong/1786348008998-533525554.png)

*Maintaining a complete directed graph and running a direct traversal for every path query correctly and completely answers the entire problem given the guaranteed small interval count.*

This turns the problem into directly maintaining a small directed graph of every valid move as intervals are added, then running a standard graph traversal for every path existence query.

---

## Brute Force Solution

Given how small this problem's constraints already are, the most direct approach essentially matches what would otherwise be called a brute force solution elsewhere, since building the full graph and running a direct traversal per query is already efficient enough without needing any further algorithmic refinement.

### Step by step algorithm

- Maintain a growing list of every interval added so far, along with a directed adjacency structure connecting them.
- Whenever a new interval is added, check the move rule against every previously added interval in both directions, adding any newly valid moves to the adjacency structure.
- For every path existence query, run a standard graph traversal starting from the queried source interval.
- Report a positive result if the queried destination interval is ever reached during this traversal, or a negative result otherwise.

![Directly building the full graph and running a traversal per query is already efficient enough given this problem's very small guaranteed constraints.](../images/cf-320b-ping-pong/1786348010649-408716088.png)

*Directly building the full graph and running a traversal per query is already efficient enough given this problem's very small guaranteed constraints.*

**python**

```python
from collections import deque

def solve(queries):
    intervals = []
    adj = []
    results = []

    def can_move(i, j):
        a, b = intervals[i]
        c, d = intervals[j]
        return (c < a < d) or (c < b < d)

    for q in queries:
        if q[0] == 1:
            x, y = q[1], q[2]
            idx = len(intervals)
            intervals.append((x, y))
            adj.append([])
            for k in range(idx):
                if can_move(idx, k):
                    adj[idx].append(k)
                if can_move(k, idx):
                    adj[k].append(idx)
        else:
            a, b = q[1] - 1, q[2] - 1
            visited = [False] * len(intervals)
            visited[a] = True
            queue = deque([a])
            found = False
            while queue:
                u = queue.popleft()
                if u == b:
                    found = True
                    break
                for v in adj[u]:
                    if not visited[v]:
                        visited[v] = True
                        queue.append(v)
            results.append("YES" if found else "NO")

    return results
```

**java**

```java
static List<String> solve(int[][] queries) {
    // Maintain a growing directed graph of every valid move,
    // running a fresh traversal for every path query.
    // Omitted here for brevity, mirrors the approach above.
    return new ArrayList<>();
}
```

**cpp**

```cpp
vector<string> solve(vector<vector<int>>& queries) {
    // Maintain a growing directed graph of every valid move,
    // running a fresh traversal for every path query.
    // Omitted here for brevity, mirrors the approach above.
    return {};
}
```

### Why the code is written this way

- Every newly added interval is checked against every previously added interval in both directions to correctly capture the directed nature of the move rule.
- A standard breadth first search directly answers each path existence query using the currently maintained graph.
- Since the total interval count stays small throughout, this direct approach remains efficient without requiring further optimization.

---

## Analyze the Brute Force

Given this problem's very small guaranteed limit of at most 100 total queries, this direct approach already runs comfortably within acceptable time limits, since even a fully quadratic amount of work per query remains extremely fast at this scale.

> **Time and Space Complexity**
> 
> Time: O(query count squared) in the worst case, from rebuilding graph connections and running traversals repeatedly.  
> Space: O(query count squared) for storing the full adjacency structure.

Since the problem's own constraints are already small enough, this direct approach serves as both the simplest and the practically fastest solution without needing any further algorithmic refinement.

---

## Optimize the Solution

Maintain the growing list of intervals and their directed adjacency connections incrementally as they are added, and answer every path existence query with a direct graph traversal from the queried source interval.

- Store every added interval in the order it was added, assigning each one a fixed index.
- When a new interval is added, check the move rule against every existing interval in both directions, recording every newly valid directed connection.
- For every path existence query, perform a standard breadth first search starting from the queried source interval's index.
- Report whether the queried destination interval's index was ever reached during this traversal.

---

## Optimized Solution

### Dry run for intervals (1,5), (5,11), and later (2,9), followed by 2 path queries between the first 2

After adding the 1st 2 intervals, no valid connection exists between them in either direction, correctly giving a negative result for the first path query. After the 3rd interval (2,9) is added, checking it against both previous intervals reveals valid connections in both directions with each of them, since its own endpoints and their endpoints interact favorably. Running the traversal again for the identical path query now finds a valid connecting route through this 3rd interval, correctly giving a positive result.

### Why This Works

Since the move rule can be checked directly and independently for any ordered pair of intervals, and the total number of intervals ever added is guaranteed to remain small throughout, incrementally maintaining the full directed graph of every valid move and running a standard traversal for each path query correctly and completely captures every possible sequence of moves connecting any 2 given intervals.

![Incrementally maintaining the full directed graph and running a standard traversal for each query correctly captures every possible connecting sequence of moves.](../images/cf-320b-ping-pong/1786348012304-111347198.png)

*Incrementally maintaining the full directed graph and running a standard traversal for each query correctly captures every possible connecting sequence of moves.*

### Code walkthrough

**python**

```python
from collections import deque

class IntervalGraph:
    def __init__(self):
        self.intervals = []
        self.adj = []

    def can_move(self, i, j):
        a, b = self.intervals[i]
        c, d = self.intervals[j]
        return (c < a < d) or (c < b < d)

    def add_interval(self, x, y):
        idx = len(self.intervals)
        self.intervals.append((x, y))
        self.adj.append([])
        for k in range(idx):
            if self.can_move(idx, k):
                self.adj[idx].append(k)
            if self.can_move(k, idx):
                self.adj[k].append(idx)

    def has_path(self, a, b):
        visited = [False] * len(self.intervals)
        visited[a] = True
        queue = deque([a])
        while queue:
            u = queue.popleft()
            if u == b:
                return True
            for v in self.adj[u]:
                if not visited[v]:
                    visited[v] = True
                    queue.append(v)
        return False
```

**java**

```java
static class IntervalGraph {
    List<int[]> intervals = new ArrayList<>();
    List<List<Integer>> adj = new ArrayList<>();

    boolean canMove(int i, int j) {
        int a = intervals.get(i)[0], b = intervals.get(i)[1];
        int c = intervals.get(j)[0], d = intervals.get(j)[1];
        return (c < a && a < d) || (c < b && b < d);
    }

    void addInterval(int x, int y) {
        int idx = intervals.size();
        intervals.add(new int[]{x, y});
        adj.add(new ArrayList<>());
        for (int k = 0; k < idx; k++) {
            if (canMove(idx, k)) adj.get(idx).add(k);
            if (canMove(k, idx)) adj.get(k).add(idx);
        }
    }

    boolean hasPath(int a, int b) {
        boolean[] visited = new boolean[intervals.size()];
        visited[a] = true;
        Deque<Integer> queue = new ArrayDeque<>();
        queue.add(a);
        while (!queue.isEmpty()) {
            int u = queue.poll();
            if (u == b) return true;
            for (int v : adj.get(u)) {
                if (!visited[v]) { visited[v] = true; queue.add(v); }
            }
        }
        return false;
    }
}
```

**cpp**

```cpp
struct IntervalGraph {
    vector<pair<int,int>> intervals;
    vector<vector<int>> adj;

    bool canMove(int i, int j) {
        auto [a, b] = intervals[i];
        auto [c, d] = intervals[j];
        return (c < a && a < d) || (c < b && b < d);
    }

    void addInterval(int x, int y) {
        int idx = intervals.size();
        intervals.push_back({x, y});
        adj.push_back({});
        for (int k = 0; k < idx; k++) {
            if (canMove(idx, k)) adj[idx].push_back(k);
            if (canMove(k, idx)) adj[k].push_back(idx);
        }
    }

    bool hasPath(int a, int b) {
        vector<bool> visited(intervals.size(), false);
        visited[a] = true;
        queue<int> q;
        q.push(a);
        while (!q.empty()) {
            int u = q.front(); q.pop();
            if (u == b) return true;
            for (int v : adj[u]) {
                if (!visited[v]) { visited[v] = true; q.push(v); }
            }
        }
        return false;
    }
};
```

---

## Further Optimization (If Possible)

Since the total number of intervals is guaranteed to never exceed the small overall query limit, and each new interval only requires checking against every previously added interval once, this approach already runs comfortably within the available time limit, with each path query taking time proportional to the current interval count and connection count.

> **Why There Is Only One Real Rule Here**
> 
> Given this problem's very small guaranteed constraints, directly maintaining the full graph and running a standard traversal per query is already the simplest and most practical way to solve it correctly.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Direct approach (incremental graph maintenance with per query traversal) | O(query count squared) in the worst case | O(query count squared) | The expected and entirely sufficient answer given this problem's small guaranteed constraints. |

---

## Key Takeaways

The core idea is that the described move rule directly defines a small directed graph, entirely feasible to maintain incrementally given this problem's small guaranteed constraints, letting every path existence query be answered directly through a standard graph traversal.

### Common Mistakes

- Forgetting that the move rule is directional, requiring separate checks in both directions between every pair of intervals.
- Using non strict inequality when checking whether an endpoint lies inside another interval, incorrectly treating a shared boundary value as valid.
- Forgetting to check the newly added interval against every previously added interval in both directions when updating the graph.
- Confusing 1 based query indices with 0 based internal storage indices when looking up specific intervals.

### Edge Cases

| Case | Detail |
|---|---|
| A path query issued immediately after only a single interval has been added | Correctly handled, since the queried indices always refer to previously added intervals guaranteed to exist. |
| 2 intervals that never satisfy the move rule in either direction | Correctly results in a negative path query result between them. |
| A later added interval bridging 2 previously disconnected intervals | Correctly updates the graph, potentially turning a previously negative path query result into a positive 1 for later queries. |
| The maximum possible number of queries and intervals allowed | Still correctly and efficiently handled, given the very small overall constraint limit. |

### Interview Tips

This problem rewards recognizing that a seemingly abstract move rule between intervals reduces directly to a small, fully constructible directed graph once the guaranteed small constraints are properly noticed. Clearly explaining why a direct approach, without further algorithmic refinement, is entirely appropriate given these specific constraints demonstrates good judgment about matching solution complexity to actual problem requirements.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if the number of queries were significantly larger instead of guaranteed small, think about how maintaining a full explicit graph would become impractical, requiring a more clever incremental or offline approach instead.  
>   
> If they say can you avoid rechecking every previous interval each time a new one is added, think about whether some sorted structure over interval endpoints could narrow down which specific pairs actually need checking.  
>   
> If they say what if intervals could also be removed, not just added, think about how the incrementally maintained graph would then need to support efficient removal as well, complicating the simple incremental construction.

### Interview Follow up Questions

- How would this approach need to change if the number of queries were significantly larger instead of guaranteed small?
- Can you avoid rechecking every previously added interval each time a new one arrives, using some smarter structure?
- What would happen to this approach if intervals could also be removed, not just added?
- Why is a direct graph construction and traversal approach entirely appropriate given this problem's specific constraints?

### Pattern Connections

- Directed graph reachability using breadth first search, a foundational technique across countless graph theory problems involving path existence queries.
- Incremental graph construction as new elements arrive, a common pattern whenever a problem's small scale allows a full graph to be maintained directly rather than approximated.
- Matching solution complexity to actual problem constraints, a broadly important interview skill whenever a problem's small guaranteed limits make a simpler direct approach entirely sufficient.

> **Complexity Summary**
> 
> The direct approach runs in O(query count squared) time in the worst case, with O(query count squared) additional space, both entirely acceptable given this problem's small guaranteed constraints.

---

## Final Summary

- Pattern: directed graph reachability using breadth first search over an incrementally maintained small graph.
- Core Idea: the move rule directly defines directed edges between intervals, fully constructible given the guaranteed small total interval count.
- Time: O(query count squared) in the worst case, entirely acceptable given this problem's small constraints.
- Space: O(query count squared) for storing the full adjacency structure.
- Most Important Observation: the move rule is directional, always requiring separate checks in both directions between every pair of intervals.
- Interview Difficulty: beginner, a clean introduction to direct graph construction and traversal under small guaranteed constraints.
- One line memory trick: check the move rule in both directions whenever a new interval arrives, then run a standard BFS for every path query.

---

# Practice in the code editor

## Problem

In this problem you keep a set of intervals that grows over time. You can move from interval (a, b) of the set to interval (c, d) of the set if and only if c < a < d or c < b < d. In other words, a move is allowed when one of the endpoints of the current interval lies strictly inside the target interval.

There is a path from interval I1 to interval I2 if there is a sequence of successive moves that starts at I1 and reaches I2. Note that moves are directed: being able to move from I1 to I2 does not mean you can move back.

Process queries of two types:
- "1 x y" (x < y): add the new interval (x, y) to the set. The length of the new interval is guaranteed to be strictly greater than the length of every interval added before.
- "2 a b" (a != b): answer whether there is a path from the a-th added interval to the b-th added interval. Intervals are numbered from 1 in the order they were added.

Initially the set is empty. All queries are valid: a and b always refer to intervals that were already added.

Input format: the first line contains an integer n, the number of queries. Each of the next n lines contains one query in one of the two forms above.

Output format: for each query of the second type print "YES" on its own line if such a path exists, otherwise print "NO".

## Examples

**Example 1**

```
Input:  queries = [[1,1,5],[1,5,11],[2,1,2],[1,2,9],[2,1,2]]
Output: NO
YES
```

After the first two queries the set is (1,5) and (5,11). From (1,5) we would need 5 < 1 < 11 or 5 < 5 < 11, both false, so the answer is NO. Then (2,9) is added. Now (1,5) can move to (2,9) because 2 < 5 < 9, and (2,9) can move to (5,11) because 5 < 9 < 11, so the answer is YES.

## Constraints

- `1 <= n <= 100`
- `|x|, |y| <= 10^9 and x < y`
- `each new interval is strictly longer than all previous ones`
- `a != b and both refer to intervals already added`

## Hints

<details><summary>Hint 1</summary>

The total number of intervals is guaranteed small; build the graph directly.

</details>

<details><summary>Hint 2</summary>

A move requires the source's own endpoint to land strictly inside the destination.

</details>

<details><summary>Hint 3</summary>

Answer each path query with a standard BFS/DFS from the source interval.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;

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

        // Write your solution here.
    }
}

```

**python**

```python
def main():
    n = int(input())

    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(lines[0]);

// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
5
1 1 5
1 5 11
2 1 2
1 2 9
2 1 2
```

Expected output:

```
NO
YES
```

