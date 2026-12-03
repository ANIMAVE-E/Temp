# Sergey's Problem

Difficulty: **Advanced** · Level 3 · 10 min read · Tags: constructive-algorithms, graphs · Category: CF data Structures

> Constructing an independent set that dominates every other vertex within two directed moves, using a forward greedy build pass followed by a reverse conflict cleanup pass.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1019c-sergeys-problem  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1019c-sergeys-problem

## 1. Problem Statement

We are given a directed graph with n vertices and m edges, without self loops. We need to find a set Q of vertices such that no two vertices in Q are connected by an edge in either direction, and every vertex not in Q can be reached from some vertex of Q using at most two directed edges. A vertex y is reachable from x within two moves if there is a direct edge from x to y, or there is some vertex z with an edge from x to z and an edge from z to y. It is guaranteed that at least one valid set Q always exists, and we do not need to find the smallest possible one.

![Q must be independent, and every vertex outside Q must be reachable from Q within two directed moves.](../images/cf-1019c-sergeys-problem/1786228789525-378023411.png)

*Q must be independent, and every vertex outside Q must be reachable from Q within two directed moves.*

| Field | Detail |
|---|---|
| Problem Summary | Find any set Q of vertices in a directed graph that is independent (no edge between any two members) and dominates every other vertex within two directed moves. |
| Input | First line has n and m. Each of the next m lines has an edge from a_i to b_i. |
| Output | The size of Q, followed by the vertices in Q. |
| Constraints | 1 <= n, m <= 1000000, and the graph has no self loops, though multiple edges between the same pair are allowed. |
| Requirements | Any valid set Q is accepted, and there is no need to minimize its size. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Two pass greedy construction with a forward selection sweep and a reverse conflict resolution sweep. |
| Difficulty | Advanced |
| Tags | Constructive Algorithms, Graphs |
| Interview Focus | Recognizing that a single greedy pass can leave leftover conflicts, and that a carefully ordered second pass can remove those conflicts without breaking the coverage guarantee already established. |

---

## 3. Understand the Problem

A single greedy sweep through the vertices, choosing a vertex whenever it has not yet been reached by an earlier choice, and marking its direct targets as reached, is a natural first idea. This guarantees that every vertex is either chosen or reached within one move of some chosen vertex, which is already very close to what is needed. The catch is that this simple sweep only prevents a chosen vertex from having its own direct targets also be chosen, but it does not prevent an unrelated vertex from also being chosen and happening to have an edge into an earlier chosen vertex. This means the first pass alone can leave behind exactly the kind of forbidden edge between two chosen vertices that the problem does not allow.

> **A Simple Way to Picture This**
> 
> Picture walking down a numbered line of light switches, turning on any switch that has not already been lit up by an earlier switch you turned on. By the end, every switch is either on or lit up by something earlier. The one thing this simple walk does not check is whether a later switch you turned on happens to be wired directly to an earlier one you also turned on, which is exactly the kind of conflict a second, careful pass needs to clean up.

---

## 4. Understand with Examples

### Example: the first sample

With edges 1 to 2, 2 to 3, 2 to 4, and 2 to 5, a forward sweep chooses vertex 1 first, since nothing has reached it yet, and marks vertex 2 as reached. Vertex 2 is then skipped, but vertices 3, 4, and 5 are still unreached, so each of them gets chosen in turn. The chosen set becomes 1, 3, 4, and 5, with vertex 2 reachable from vertex 1 in a single move, matching the known correct answer for this case.

![The forward pass chooses a vertex whenever it has not yet been reached, marking its direct targets as reached for everyone else.](../images/cf-1019c-sergeys-problem/1786228796522-63218953.png)

*The forward pass chooses a vertex whenever it has not yet been reached, marking its direct targets as reached for everyone else.*

### Example: a case needing the cleanup pass

With edges 1 to 2, 2 to 3, and 3 to 1 forming a cycle, a forward sweep chooses vertex 1 first, marking vertex 2 as reached, then chooses vertex 3, since it has not been reached by anything yet. This leaves both 1 and 3 chosen, but there is a direct edge from 3 to 1, which is forbidden. The reverse cleanup pass detects this conflict and removes vertex 1 from the chosen set, since vertex 3 was chosen later. Vertex 1 stays reachable, now within two moves through vertex 3 and then vertex 1's own former target, keeping the coverage guarantee intact.

---

## 5. How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: a forward sweep that chooses any vertex not yet reached, and marks its direct targets as reached, guarantees every vertex ends up either chosen or reached within one move.  
>   
> Observation 2: this forward sweep alone can still leave a forbidden edge between two chosen vertices, specifically when one chosen vertex has a direct edge into another chosen vertex that was not its own target.  
>   
> Observation 3: running a second sweep in the exact reverse order, and removing the target of any remaining edge between two chosen vertices, resolves every such conflict, since the vertex being removed is always the one visited later in the forward pass.  
>   
> Observation 4: removing a vertex during the cleanup pass does not break coverage, because everything that vertex used to directly reach can now be reached in one extra move through the vertex that stayed chosen, keeping every uncovered vertex within the allowed two moves.

![A forward pass builds coverage, and a reverse pass removes leftover conflicts while preserving that coverage through one extra hop.](../images/cf-1019c-sergeys-problem/1786228809229-295294440.png)

*A forward pass builds coverage, and a reverse pass removes leftover conflicts while preserving that coverage through one extra hop.*

This combination of a forward build pass and a reverse cleanup pass turns a problem that looks like it needs a global search into two simple linear sweeps.

---

## 6. Brute Force Solution

A more direct but hopelessly slow way to think about this is to try every possible subset of vertices, check whether it satisfies both the independence and the two move reachability requirements, and stop at the very first subset that works.

### Step by step algorithm

- Generate every possible subset of the n vertices, starting from the smallest subsets.
- For each subset, check that no edge connects two vertices that are both inside it.
- For the same subset, check that every vertex outside it is reachable from some vertex inside it using at most two directed edges.
- Stop and output the first subset found that satisfies both checks.

![Trying every possible subset and validating each one eventually finds a correct answer, but the number of subsets grows far too quickly.](../images/cf-1019c-sergeys-problem/1786228822197-884571683.png)

*Trying every possible subset and validating each one eventually finds a correct answer, but the number of subsets grows far too quickly.*

**python**

```python
from itertools import combinations


def is_valid(n, out_adj, edge_set, subset):
    subset_set = set(subset)
    for a, b in edge_set:
        if a in subset_set and b in subset_set:
            return False
    reach1 = set()
    reach2 = set()
    for v in subset:
        for u in out_adj[v]:
            reach1.add(u)
            for w in out_adj[u]:
                reach2.add(w)
    dominated = reach1 | reach2 | subset_set
    return len(dominated) == n


def main():
    n, m = map(int, input().split())
    out_adj = [[] for _ in range(n + 1)]
    edge_set = []
    for _ in range(m):
        a, b = map(int, input().split())
        out_adj[a].append(b)
        edge_set.append((a, b))

    vertices = list(range(1, n + 1))
    # trying every possible subset of vertices, from smallest to
    # largest, is correct but explodes far too quickly to ever finish
    for size in range(n + 1):
        for subset in combinations(vertices, size):
            if is_valid(n, out_adj, edge_set, subset):
                print(len(subset))
                print(*subset)
                return


if __name__ == "__main__":
    main()
```

**java**

```java
// Trying every possible subset of vertices, checking independence and
// full 2 hop reachability for each one, is only shown conceptually here,
// since the number of subsets doubles with every extra vertex.
public class Main {
    public static void main(String[] args) {
        // A real brute force would enumerate every subset of vertices,
        // validate it, and stop at the first one that satisfies both
        // the independence and the 2 hop reachability requirements.
        // See the optimized solution for the actual efficient approach.
    }
}
```

**cpp**

```cpp
// Trying every possible subset of vertices, checking independence and
// full 2 hop reachability for each one, is only shown conceptually here,
// since the number of subsets doubles with every extra vertex.
int main() {
    // A real brute force would enumerate every subset of vertices,
    // validate it, and stop at the first one that satisfies both
    // the independence and the 2 hop reachability requirements.
    // See the optimized solution for the actual efficient approach.
    return 0;
}
```

### Why the code is written this way

- Trying every subset directly matches the problem's requirements, making correctness obvious.
- There are 2 to the power n possible subsets, a number that becomes unmanageable almost immediately.
- Validating even a single subset also takes extra time proportional to the number of edges.

---

## 7. Analyze the Brute Force

This method is correct, since it genuinely checks every possible subset against both required conditions before accepting one.

> **Time and Space Complexity**
> 
> Time: O(2 raised to n times m), since every one of the 2 raised to n subsets needs a validation pass over the edges.  
> Space: O(n), to store the current subset being tested.

With n allowed up to a million, this exponential search is unimaginably far from feasible, so it only helps confirm correctness on the tiniest of cases.

---

## 8. Optimize the Solution

Instead of searching through subsets, we build the answer directly using two linear sweeps, a forward pass that greedily chooses vertices and marks their direct targets as reached, followed by a reverse pass that removes any leftover conflicts between chosen vertices.

- Read the graph and build the list of direct targets for every vertex.
- Sweep through the vertices in order from 1 to n, choosing any vertex that has not yet been marked reached, and marking all of its direct targets as reached.
- Sweep through the vertices again in the opposite order, from n down to 1, and whenever a chosen vertex has a direct edge to another chosen vertex, remove that target from the chosen set.
- Output every vertex that remains chosen after both sweeps.

---

## 9. Optimized Solution

### Dry run on the cycle example

With the cycle 1 to 2, 2 to 3, 3 to 1, the forward pass chooses vertex 1, marking vertex 2 as reached, then skips vertex 2, then chooses vertex 3, since nothing has reached it. The chosen set after the forward pass is 1 and 3, but the edge from 3 to 1 connects two chosen vertices. The reverse pass, starting from vertex 3 downward, finds this edge and removes vertex 1 from the chosen set, leaving only vertex 3, matching the known correct answer.

### Why This Works

The forward pass alone already guarantees that every vertex is either chosen or reached within one move, since a vertex is only skipped when an earlier chosen vertex already points to it directly. The only remaining problem is a leftover edge between two chosen vertices, and since the reverse pass always removes the target of such an edge, and that target was necessarily chosen later in the forward pass, removing it cannot uncover any vertex that depended on an even later choice. Anything that the removed vertex used to reach directly can now be reached in one additional move through the vertex that stayed chosen, which keeps every vertex within the required two move limit.

![A forward pass builds full one move coverage, and a reverse pass safely removes conflicts while keeping coverage within two moves.](../images/cf-1019c-sergeys-problem/1786228837273-66447615.png)

*A forward pass builds full one move coverage, and a reverse pass safely removes conflicts while keeping coverage within two moves.*

### Code walkthrough

**python**

```python
import sys


def main():
    data = sys.stdin.buffer.read().split()
    idx = 0
    n = int(data[idx]); idx += 1
    m = int(data[idx]); idx += 1

    out_adj = [[] for _ in range(n + 1)]
    for _ in range(m):
        a = int(data[idx]); idx += 1
        b = int(data[idx]); idx += 1
        out_adj[a].append(b)

    controlled = [False] * (n + 1)
    chosen = [False] * (n + 1)

    # forward pass: greedily choose vertices, marking their direct
    # targets as already reachable in one move
    for v in range(1, n + 1):
        if not controlled[v]:
            chosen[v] = True
            for u in out_adj[v]:
                controlled[u] = True

    # reverse pass: whenever a chosen edge still connects two chosen
    # vertices, drop the target, since its own targets stay reachable
    # through the source in two moves instead of one
    for v in range(n, 0, -1):
        if chosen[v]:
            for u in out_adj[v]:
                if chosen[u]:
                    chosen[u] = False

    result = [v for v in range(1, n + 1) if chosen[v]]
    print(len(result))
    print(*result)


if __name__ == "__main__":
    main()
```

**java**

```java
import java.util.*;
import java.io.*;

public class Main {
    public static void main(String[] args) throws IOException {
        BufferedReader br = new BufferedReader(new InputStreamReader(System.in));
        StreamTokenizer st = new StreamTokenizer(br);
        st.nextToken(); int n = (int) st.nval;
        st.nextToken(); int m = (int) st.nval;

        List<List<Integer>> outAdj = new ArrayList<>();
        for (int i = 0; i <= n; i++) outAdj.add(new ArrayList<>());
        for (int i = 0; i < m; i++) {
            st.nextToken(); int a = (int) st.nval;
            st.nextToken(); int b = (int) st.nval;
            outAdj.get(a).add(b);
        }

        boolean[] controlled = new boolean[n + 1];
        boolean[] chosen = new boolean[n + 1];

        for (int v = 1; v <= n; v++) {
            if (!controlled[v]) {
                chosen[v] = true;
                for (int u : outAdj.get(v)) controlled[u] = true;
            }
        }

        for (int v = n; v >= 1; v--) {
            if (chosen[v]) {
                for (int u : outAdj.get(v)) {
                    if (chosen[u]) chosen[u] = false;
                }
            }
        }

        StringBuilder sb = new StringBuilder();
        int count = 0;
        for (int v = 1; v <= n; v++) if (chosen[v]) { sb.append(v).append(' '); count++; }
        System.out.println(count);
        System.out.println(sb.toString().trim());
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    ios_base::sync_with_stdio(false);
    cin.tie(nullptr);

    int n, m;
    cin >> n >> m;
    vector<vector<int>> outAdj(n + 1);
    for (int i = 0; i < m; i++) {
        int a, b;
        cin >> a >> b;
        outAdj[a].push_back(b);
    }

    vector<bool> controlled(n + 1, false), chosen(n + 1, false);

    for (int v = 1; v <= n; v++) {
        if (!controlled[v]) {
            chosen[v] = true;
            for (int u : outAdj[v]) controlled[u] = true;
        }
    }

    for (int v = n; v >= 1; v--) {
        if (chosen[v]) {
            for (int u : outAdj[v]) {
                if (chosen[u]) chosen[u] = false;
            }
        }
    }

    vector<int> result;
    for (int v = 1; v <= n; v++) if (chosen[v]) result.push_back(v);

    cout << result.size() << "\n";
    for (size_t i = 0; i < result.size(); i++) cout << result[i] << " \n"[i + 1 == result.size()];
    return 0;
}
```

---

## 10. Further Optimization (If Possible)

Since both sweeps together only ever look at each vertex once and each edge at most once, this approach already runs in the minimum possible time relative to reading the entire graph.

> **Why There Is Nothing Left to Improve**
> 
> Every vertex and every edge must be read at least once, and both sweeps together only ever process each of them a small, constant number of times, which already matches the minimum possible work relative to the input size.

---

## 11. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (try every subset) | O(2^n times m) | O(n) | Only useful for confirming correctness on tiny cases, utterly infeasible otherwise. |
| Optimized (forward build pass plus reverse cleanup pass) | O(n + m) | O(n + m) | The expected answer, using two simple linear sweeps. |

---

## 12. Key Takeaways

The core idea is that a simple greedy forward sweep almost solves the problem on its own, and a carefully ordered reverse sweep can clean up its one remaining flaw without ever undoing the coverage guarantee already built.

### Common Mistakes

- Running the cleanup pass in the same order as the build pass instead of the reverse order, which would not correctly resolve every conflict.
- Forgetting that the cleanup pass only needs to remove the target of a conflicting edge, not the source, since the source was chosen no later than the target.
- Assuming the cleanup pass could uncover some vertex, when in fact the removed vertex's former targets remain reachable through one extra hop.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| A graph with no edges at all | Every vertex ends up chosen, since nothing ever marks anything else as reached. |
| A long directed cycle | The forward and reverse passes together still resolve every conflict correctly, leaving a valid independent set. |
| Multiple edges between the same pair of vertices | The algorithm still behaves correctly, since repeated edges only repeat the same marking effect. |
| A vertex with a very large number of outgoing edges | The forward pass marks all of its targets as reached in one sweep, without needing any special handling. |

### Interview Tips

This problem is an excellent test of recognizing when a single greedy pass almost works, and designing a second, carefully ordered pass to fix its one remaining flaw. Explaining precisely why removing the target rather than the source during cleanup preserves the coverage guarantee shows strong constructive reasoning.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says does one greedy pass fully solve this, think about what specific requirement it satisfies completely and what specific requirement it might still violate.  
> If they say why does the cleanup pass need to run in reverse order, think about which of the two vertices in a conflicting edge was chosen earlier in the original sweep.  
> If they say how do you know coverage survives the cleanup pass, think about how a removed vertex's former targets can still be reached through the vertex that stayed chosen.

### Interview Follow up Questions

- How would you prove formally that the reverse cleanup pass always terminates with zero remaining conflicts?
- How would the approach change if reachability needed to allow three moves instead of two?
- What would happen if the graph were guaranteed to be a directed acyclic graph, and could that simplify anything?

### Pattern Connections

- Any problem where a simple greedy pass almost satisfies every requirement, leaving only a small, well understood category of leftover conflicts.
- Two pass constructive algorithms where a second sweep in reverse order cleans up issues left by a first forward sweep.
- Graph domination and independent set style problems where marking reached vertices during a single sweep avoids checking every possible subset.

> **Complexity Summary**
> 
> The optimized method runs in O(n plus m) time, using one forward sweep to build coverage and one reverse sweep to remove conflicts, with O(n plus m) space for the adjacency lists and marking arrays.

---

## 13. Final Summary

- Pattern: two pass greedy construction with a forward selection sweep and a reverse conflict resolution sweep.
- Core Idea: a forward sweep greedily chooses vertices and marks their direct targets as reached, and a reverse sweep safely removes any leftover conflicting vertex, since its former targets remain reachable through one extra hop.
- Time: O(n + m) for the optimized method, O(2^n times m) for the brute force method.
- Space: O(n + m) for the optimized method, O(n) for the brute force method.
- Most Important Observation: removing a vertex during the cleanup pass never breaks coverage, since everything it used to reach directly becomes reachable in one more move through the vertex that stayed chosen.
- Interview Difficulty: advanced, a strong example of a greedy build pass paired with a matching cleanup pass.
- One line memory trick: build coverage forward, then clean up conflicts backward, and coverage survives through one extra hop.

---

# Practice in the code editor

## Problem

Sergey received a directed graph without self loops as a birthday present. He wants to find a set Q of vertices in this graph such that:
- no two vertices x, y of Q are connected by an edge in either direction, and
- every vertex z that is not in Q can be reached from some vertex of Q in at most two moves.

Vertex z can be reached from vertex x in at most two moves if there is a directed edge (x, z), or there are two directed edges (x, y) and (y, z) for some vertex y. The graph may contain several edges between the same pair of vertices.

Such a set always exists, and it does not have to be of minimum size. In the original problem any valid set is accepted. This version expects the set produced by the following procedure:
- First pass: go through the vertices in increasing order 1, 2, ..., n. If the current vertex is not marked, make it a candidate, and mark it together with every vertex it has an edge to.
- Second pass: go through the candidates in decreasing order of index. If the current candidate is not blocked, put it into Q and block every vertex it has an edge to. A candidate that is already blocked when it is reached is skipped.

Input format: The first line contains two integers n and m, the number of vertices and edges. Each of the next m lines contains two integers a_i and b_i, a directed edge from a_i to b_i.

Output format: On the first line print k, the size of Q. On the second line print the k vertices of Q in increasing order, separated by spaces.

## Examples

**Example 1**

```
Input:  n = 5, edges = [[1,2],[2,3],[2,4],[2,5]]
Output: 4
1 3 4 5
```

The first pass makes 1 a candidate and marks 2, then makes 3, 4 and 5 candidates. In the second pass none of them is blocked, so Q = {1, 3, 4, 5}. There are no edges inside Q, and vertex 2 is reached from 1 in one move.
**Example 2**

```
Input:  n = 3, edges = [[1,2],[2,3],[3,1]]
Output: 1
3
```

The first pass makes 1 a candidate (marking 2) and then 3 a candidate (marking 1). The second pass takes 3 first and blocks 1, so Q = {3}. Vertex 1 is reached by 3 -> 1 and vertex 2 by 3 -> 1 -> 2.
**Example 3**

```
Input:  n = 2, edges = [[1,2]]
Output: 1
1
```

Vertex 1 becomes the only candidate and covers vertex 2 in one move, so Q = {1}.

## Constraints

- `1 <= n, m <= 10^6`
- `1 <= a_i, b_i <= n`
- `a_i != b_i`
- `Multiple edges between the same pair of vertices are allowed`

## Hints

<details><summary>Hint 1</summary>

Forward pass (vertex 1 to n): choose a vertex if it hasn't been marked 'controlled' yet, then mark all of its direct out-neighbors as controlled.

</details>

<details><summary>Hint 2</summary>

This first pass alone can leave an edge between two chosen vertices.

</details>

<details><summary>Hint 3</summary>

Reverse pass (vertex n down to 1): for each chosen vertex, if it has an edge to another chosen vertex, un-choose that target. Its former targets stay covered through the surviving vertex in one extra hop.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n, m;
    cin >> n >> m;
    vector<vector<int>> outAdj(n + 1);
    for (int i = 0; i < m; i++) {
        int a, b;
        cin >> a >> b;
        outAdj[a].push_back(b);
    }

    // Write your solution here.
    // Forward pass: choose uncontrolled vertices, mark their targets controlled.
    // Reverse pass: un-choose targets of any remaining chosen-chosen edge.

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
        int m = sc.nextInt();
        List<List<Integer>> outAdj = new ArrayList<>();
        for (int i = 0; i <= n; i++) outAdj.add(new ArrayList<>());
        for (int i = 0; i < m; i++) {
            int a = sc.nextInt(), b = sc.nextInt();
            outAdj.get(a).add(b);
        }

        // Write your solution here.
        // Forward pass: choose uncontrolled vertices, mark their targets controlled.
        // Reverse pass: un-choose targets of any remaining chosen-chosen edge.
    }
}

```

**python**

```python
def main():
    import sys
    data = sys.stdin.buffer.read().split()
    idx = 0
    n = int(data[idx]); idx += 1
    m = int(data[idx]); idx += 1
    out_adj = [[] for _ in range(n + 1)]
    for _ in range(m):
        a = int(data[idx]); idx += 1
        b = int(data[idx]); idx += 1
        out_adj[a].append(b)

    # Write your solution here.
    # Forward pass: choose uncontrolled vertices, mark their targets controlled.
    # Reverse pass: un-choose targets of any remaining chosen-chosen edge.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').split(/\s+/).map(Number);
let idx = 0;
const n = data[idx++], m = data[idx++];
const outAdj = Array.from({ length: n + 1 }, () => []);
for (let i = 0; i < m; i++) {
  const a = data[idx++], b = data[idx++];
  outAdj[a].push(b);
}

// Write your solution here.
// Forward pass: choose uncontrolled vertices, mark their targets controlled.
// Reverse pass: un-choose targets of any remaining chosen-chosen edge.

```

## Sample test cases

**Test 1**

Input:

```
5 4
1 2
2 3
2 4
2 5
```

Expected output:

```
4
1 3 4 5
```
**Test 2**

Input:

```
3 3
1 2
2 3
3 1
```

Expected output:

```
1
3
```

