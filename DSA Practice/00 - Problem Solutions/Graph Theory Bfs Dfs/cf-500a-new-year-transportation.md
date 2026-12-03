# New Year Transportation

Difficulty: **Beginner** · Level 1 · 8 min read · Tags: graph-theory, dfs, simulation · Category: Graph Theory Bfs Dfs

> Determine whether a target cell is reachable from cell 1 through a sequence of forward-only, deterministic portals, using a direct single-path simulation.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-500a-new-year-transportation  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-500a-new-year-transportation

## Problem Statement

A line of cells numbered from 1 to n has a portal built at every cell except the last, where the portal at a given cell always moves forward to exactly 1 other specific cell further along the line, and portals can only be used in this single forward direction. Starting at cell 1, determine whether a target cell can be reached by following these portals.

![Every portal moves forward to exactly 1 specific destination cell, tracing out a single deterministic forward path starting from cell 1.](../images/cf-500a-new-year-transportation/1786343245898-756479136.png)

*Every portal moves forward to exactly 1 specific destination cell, tracing out a single deterministic forward path starting from cell 1.*

| Field | Detail |
|---|---|
| Problem Summary | Determine whether a target cell can be reached from cell 1 by following a sequence of forward only portals, each with a single fixed destination. |
| Input | The number of cells, the target cell, and the forward jump distance for every portal. |
| Output | Yes if the target cell can be reached, No otherwise. |
| Constraints | Up to 3e4 cells, with every portal's jump distance guaranteed to stay within the line's bounds. |
| Requirements | Every portal has exactly 1 possible destination, and portals can never be used in the reverse direction. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Deterministic forward graph traversal, since every cell has exactly 1 outgoing portal, reducing the entire reachability question to following a single forced path starting from the initial cell. |
| Difficulty | Beginner |
| Tags | Graph Theory, DFS, Simulation |
| Interview Focus | Recognizing that since every cell offers only 1 possible forward move, there is no actual branching or choice involved at all, meaning the full set of reachable cells is exactly the single deterministic sequence of cells visited by repeatedly following each cell's own forced portal destination. |

---

## Understand the Problem

Since every portal has exactly 1 fixed destination and can only be used moving forward, starting from cell 1 there is never more than 1 possible next cell to visit. This means the complete set of reachable cells from cell 1 is not some branching tree of possibilities but rather a single, entirely determined sequence of cells, obtained by repeatedly jumping from the current cell to its own fixed forward destination until either the target cell is reached or the very last cell of the line is passed without ever landing exactly on the target.

> **A Simple Way to Picture This**
> 
> Picture standing on a single fixed forward moving walkway with no branches or choices at any point. Simply following the walkway forward from the start and checking whether the desired stop is ever landed on exactly answers the entire question.

---

## Understand with Examples

### Example: 8 cells, target cell 4, portal jumps 1, 2, 1, 2, 1, 2, 1

Starting at cell 1, the portal there jumps forward by 1, landing on cell 2. From cell 2, the portal jumps forward by 2, landing exactly on cell 4, the target, correctly confirming the target is reachable.

![Following each cell's single fixed forward portal destination traces out exactly 1 deterministic path from the starting cell.](../images/cf-500a-new-year-transportation/1786343248220-889261197.png)

*Following each cell's single fixed forward portal destination traces out exactly 1 deterministic path from the starting cell.*

### Example: 8 cells, target cell 5, portal jumps 1, 2, 1, 2, 1, 1, 1

Starting at cell 1 and following the fixed forward portals in sequence visits cells 1, 2, 4, 6, 7, and 8, never landing exactly on cell 5 at any point along this single determined path, correctly confirming the target cannot be reached.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: every cell along the line has exactly 1 possible forward portal destination, meaning there is never any branching decision to make at any point.  
>   
> Observation 2: since there is no branching, the complete set of cells reachable from the starting cell is simply the single sequence obtained by repeatedly following each cell's own fixed portal.  
>   
> Observation 3: this sequence is always strictly increasing, since every portal only ever moves forward, guaranteeing the traversal terminates after at most the total number of cells.  
>   
> Observation 4: the target cell is reachable exactly when it appears somewhere within this single determined sequence of visited cells.  
>   
> Observation 5: simulating this sequence directly, checking at every step whether the current cell matches the target, correctly and efficiently answers the entire question.

![Since every cell offers only a single forced forward move, checking the target against each cell visited in this 1 determined sequence fully answers the reachability question.](../images/cf-500a-new-year-transportation/1786343250007-474280378.png)

*Since every cell offers only a single forced forward move, checking the target against each cell visited in this 1 determined sequence fully answers the reachability question.*

This turns the problem into a simple direct simulation, repeatedly following each cell's own fixed forward portal and checking for a match against the target cell along the way.

---

## Brute Force Solution

A more roundabout way to solve this is to build a full directed graph representation of every portal connection and run a standard graph traversal algorithm such as breadth first search or depth first search from the starting cell.

### Step by step algorithm

- Build an adjacency list representing every portal's single forward connection.
- Run a standard graph traversal, such as breadth first search, starting from cell 1.
- Mark every cell visited during this traversal as reachable.
- Check whether the target cell was marked reachable during the traversal.

![Building a full graph representation and running a standard traversal algorithm works correctly but performs unnecessary extra bookkeeping given that every cell only ever has a single possible next destination.](../images/cf-500a-new-year-transportation/1786343252056-282274890.png)

*Building a full graph representation and running a standard traversal algorithm works correctly but performs unnecessary extra bookkeeping given that every cell only ever has a single possible next destination.*

**python**

```python
from collections import deque

def brute_force(n, t, a):
    adj = [[] for _ in range(n + 1)]
    for i in range(1, n):
        adj[i].append(i + a[i - 1])

    visited = [False] * (n + 1)
    visited[1] = True
    queue = deque([1])
    while queue:
        u = queue.popleft()
        for v in adj[u]:
            if not visited[v]:
                visited[v] = True
                queue.append(v)

    return "YES" if visited[t] else "NO"
```

**java**

```java
static String bruteForce(int n, int t, int[] a) {
    // Build a full adjacency list of every portal connection
    // and run a standard breadth first search from cell 1.
    // Omitted here for brevity, mirrors the approach above.
    return "NO";
}
```

**cpp**

```cpp
string bruteForce(int n, int t, vector<int>& a) {
    // Build a full adjacency list of every portal connection
    // and run a standard breadth first search from cell 1.
    // Omitted here for brevity, mirrors the approach above.
    return "NO";
}
```

### Why the code is written this way

- A full adjacency list is constructed to represent every portal's single forward connection.
- A standard breadth first search explores every reachable cell starting from cell 1.
- The target cell's reachability is checked directly against the visited marking produced by the traversal.

---

## Analyze the Brute Force

This method is correct and actually runs efficiently enough given this problem's small constraints, but it performs unnecessary extra bookkeeping, building a full graph structure and running a general purpose traversal algorithm, when the complete absence of any branching makes a much simpler direct simulation just as effective.

> **Time and Space Complexity**
> 
> Time: O(cell count), from the traversal itself.  
> Space: O(cell count) for the adjacency list and visited tracking.

Since every cell has exactly 1 possible next destination, there is no need to build a full graph structure or use a general purpose traversal algorithm designed for branching graphs.

---

## Optimize the Solution

Directly simulate the single deterministic path starting from cell 1, repeatedly jumping to each cell's own fixed forward destination, checking at every step whether the current cell matches the target.

- Start at cell 1.
- At every step, check whether the current cell exactly matches the target cell.
- If not, and the current cell still has an outgoing portal, jump forward to that portal's fixed destination.
- Report the target as reachable if it is ever matched during this process, or unreachable once the path runs out of further portals.

---

## Optimized Solution

### Dry run for 8 cells, target cell 4, portal jumps 1, 2, 1, 2, 1, 2, 1

Starting at cell 1, which does not match the target 4, the portal there jumps forward by 1, landing on cell 2. Cell 2 also does not match the target, and its portal jumps forward by 2, landing exactly on cell 4, which matches the target, immediately confirming reachability without needing to simulate any further steps.

### Why This Works

Since every cell along the line has exactly 1 possible forward destination, there is never any alternative path to consider, making the single simulated sequence starting from cell 1 the complete and only set of cells that can ever be reached. Directly following this sequence and checking for a match against the target at every step is therefore guaranteed to correctly determine reachability, without needing any general graph traversal machinery.

![Directly simulating the single forced sequence of forward jumps, checking for a match at every step, fully and correctly determines reachability.](../images/cf-500a-new-year-transportation/1786343254281-137108980.png)

*Directly simulating the single forced sequence of forward jumps, checking for a match at every step, fully and correctly determines reachability.*

### Code walkthrough

**python**

```python
def solve(n, t, a):
    current = 1
    while current < n:
        if current == t:
            return "YES"
        current += a[current - 1]
    return "YES" if current == t else "NO"
```

**java**

```java
static String solve(int n, int t, int[] a) {
    int current = 1;
    while (current < n) {
        if (current == t) return "YES";
        current += a[current - 1];
    }
    return current == t ? "YES" : "NO";
}
```

**cpp**

```cpp
string solve(int n, int t, vector<int>& a) {
    int current = 1;
    while (current < n) {
        if (current == t) return "YES";
        current += a[current - 1];
    }
    return current == t ? "YES" : "NO";
}
```

---

## Further Optimization (If Possible)

Since the simulated sequence strictly increases at every single step and can never exceed the total number of cells, this approach already runs in time directly proportional to the cell count, matching the theoretical lower bound since the path may genuinely need to pass through every cell before determining the final answer.

> **Why There Is Only One Real Rule Here**
> 
> Once it is recognized that every cell offers only a single forced forward move, directly simulating this single sequence is already the simplest and fastest possible way to determine reachability.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (build a full graph and run standard traversal) | O(cell count) | O(cell count) | Correct but performs unnecessary extra bookkeeping given the lack of any branching. |
| Optimized (direct single sequence simulation) | O(cell count) | O(1) beyond reading input | The expected answer, directly exploiting the complete absence of branching. |

---

## Key Takeaways

The core idea is that since every cell has exactly 1 possible forward portal destination, the entire reachable set from the starting cell is simply a single determined sequence, letting a direct simulation replace any general purpose graph traversal entirely.

### Common Mistakes

- Building an unnecessary full graph structure and running a general traversal algorithm when a direct simulation suffices given the lack of branching.
- Forgetting to check the current cell against the target before making the next jump, potentially overshooting the correct match.
- Incorrectly indexing into the portal jump array, since the portal for a given cell corresponds to a specific offset within the given array.
- Assuming the target might be reachable through some alternative path, when in fact only 1 single deterministic path ever exists from the start.

### Edge Cases

| Case | Detail |
|---|---|
| The target cell is the very next cell reachable from the start | Correctly identified as reachable after just a single simulated jump. |
| The target cell is never visited by the single deterministic path | Correctly identified as unreachable once the simulation reaches the final cell without a match. |
| The smallest possible line with just 3 cells | Still correctly handled by the exact same simulation approach. |
| A target cell requiring the maximum possible number of simulated jumps | Still correctly handled, since the simulation naturally terminates once the last cell is reached. |

### Interview Tips

This problem rewards recognizing that a scenario initially described using graph terminology, portals and cells, actually contains no real branching at all, letting a much simpler direct simulation replace any general graph traversal. Clearly explaining why every cell's single fixed destination eliminates the need for any visited tracking or queue based exploration demonstrates efficient problem simplification.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if some cells could have multiple possible portal destinations instead of just 1, think about how genuine branching would then require a proper graph traversal algorithm instead of a simple direct simulation.  
>   
> If they say can you determine reachability for multiple different target cells efficiently, think about precomputing and storing the entire single deterministic sequence once, then answering each query with a direct lookup.  
>   
> If they say what if portals could also move backward under certain conditions, think about how the guaranteed absence of cycles would then need to be reconsidered entirely.

### Interview Follow up Questions

- How would this approach need to change if some cells could have multiple possible portal destinations instead of just 1?
- How would you efficiently answer reachability queries for many different target cells using the same portal configuration?
- What would happen to this approach if portals could also move backward under certain conditions?
- Why does the complete absence of branching make a general graph traversal algorithm unnecessary here?

### Pattern Connections

- Deterministic forward graph traversal, a recurring simplification whenever every node has exactly 1 possible outgoing connection.
- Direct simulation replacing general graph traversal, a common technique whenever a graph's structure removes the need for branching exploration.
- Functional graph reasoning, a broader theme in problems where every node points to exactly 1 other node, forming a predictable structure.

> **Complexity Summary**
> 
> The optimized method runs in O(cell count) time using a single direct simulation, with O(1) additional space beyond reading the input.

---

## Final Summary

- Pattern: deterministic forward graph traversal through direct simulation of a single forced path.
- Core Idea: since every cell has exactly 1 possible forward portal destination, the reachable set is a single determined sequence, checkable through direct simulation.
- Time: O(cell count) for both the optimized simulation and the equivalent brute force traversal, though the optimized version avoids unnecessary graph construction.
- Space: O(1) additional space for the optimized method, compared to O(cell count) for building a full graph structure.
- Most Important Observation: the complete absence of branching means no visited tracking or queue based exploration is ever needed.
- Interview Difficulty: beginner, a clean introduction to recognizing when a graph problem simplifies into direct simulation.
- One line memory trick: follow each cell's single fixed forward portal and check for a match against the target at every step.

---

# Practice in the code editor

## Problem

In Line World there are n cells numbered from 1 to n, arranged as a 1 x n board. To help people visit each other, n - 1 portals were built using n - 1 positive integers a_1, a_2, ..., a_(n-1), where 1 <= a_i <= n - i for every i.

The i-th portal connects cell i with cell i + a_i, and it can be used to travel from cell i to cell i + a_i. A portal cannot be used backwards, so you cannot move from cell i + a_i to cell i with it. Because a_i <= n - i, no portal leads outside the board.

You are standing in cell 1 and want to reach cell t. Determine whether this is possible using only the portals.

Since there is exactly one portal leaving each cell, the route from cell 1 is fixed: keep jumping from the current cell i to i + a_i. Cell t is reachable exactly when this walk lands on t; once the walk passes t it can never come back.

Input format: the first line contains two integers n and t, the number of cells and the target cell. The second line contains n - 1 integers a_1, a_2, ..., a_(n-1).

Output format: print "YES" if cell t can be reached from cell 1, otherwise print "NO".

## Examples

**Example 1**

```
Input:  n = 8, t = 4, a = [1,2,1,2,1,2,1]
Output: YES
```

From cell 1 the portal leads to cell 2, and from cell 2 to cell 4, which is the target.
**Example 2**

```
Input:  n = 8, t = 5, a = [1,2,1,2,1,1,1]
Output: NO
```

The walk visits cells 1, 2, 4, 6, 7 and 8. Cell 5 is jumped over, so it cannot be reached.

## Constraints

- `3 <= n <= 3 * 10^4`
- `2 <= t <= n`
- `1 <= a_i <= n - i`

## Hints

<details><summary>Hint 1</summary>

Each cell has exactly one forward destination, so there is no branching.

</details>

<details><summary>Hint 2</summary>

Simulate the single forced path starting from cell 1.

</details>

<details><summary>Hint 3</summary>

Check the current cell against the target at every step.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n, t;
    cin >> n >> t;
    vector<int> a(n - 1);
    for (auto &v : a) cin >> v;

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
        int n = sc.nextInt(), t = sc.nextInt();
        int[] a = new int[n - 1];
        for (int i = 0; i < n - 1; i++) a[i] = sc.nextInt();

        // Write your solution here.
    }
}

```

**python**

```python
def main():
    n, t = map(int, input().split())
    a = list(map(int, input().split()))

    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const [n, t] = lines[0].split(' ').map(Number);
const a = lines[1].split(' ').map(Number);

// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
8 4
1 2 1 2 1 2 1
```

Expected output:

```
YES
```
**Test 2**

Input:

```
8 5
1 2 1 2 1 1 1
```

Expected output:

```
NO
```

