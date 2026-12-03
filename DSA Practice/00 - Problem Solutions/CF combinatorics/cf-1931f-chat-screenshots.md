# Chat Screenshots

Difficulty: **Advanced** · Level 3 · 9 min read · Tags: graph-theory, topological-sort, combinatorics · Category: CF combinatorics

> Deciding if a single true chat order is consistent with several self-first screenshots, using a directed graph and cycle detection.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1931f-chat-screenshots  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1931f-chat-screenshots

## 1. Problem Statement

There are n people in a chat, ordered by some true activity order. Each person, when they take a screenshot, sees themselves listed first, followed by everyone else in the same relative order as the true order. We are given k screenshots, each from a different author, and we need to determine whether some single true order could have produced every one of these screenshots at the same time.

![Each screenshot moves its own author to the front, but keeps everyone else in the true relative order.](../images/cf-1931f-chat-screenshots/1786228708238-522281379.png)

*Each screenshot moves its own author to the front, but keeps everyone else in the true relative order.*

| Field | Detail |
|---|---|
| Problem Summary | Decide whether a single true ordering of n people is consistent with every given screenshot, where each screenshot moves its author to the front. |
| Input | An integer t for the number of test cases, then for each test case two integers n and k, followed by k lines each listing n distinct integers, one screenshot per line. |
| Output | For each test case, print YES if a consistent true order exists, otherwise print NO. |
| Constraints | n and k are each up to 200000, with n times k also bounded by 200000, and all screenshot authors are distinct. |
| Requirements | Every screenshot's first entry is guaranteed to be its own author. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Graph construction from ordering clues, checked for cycles. |
| Difficulty | Advanced |
| Tags | Graph Theory, Topological Sort, Combinatorics |
| Interview Focus | Recognizing that each screenshot's non-author entries reveal genuine ordering clues, which can be modeled as directed edges and checked for consistency using cycle detection. |

---

## 3. Understand the Problem

Every screenshot, once we ignore its very first entry, which is only there because the author sees themselves first, tells us the true relative order of everyone else. In particular, every consecutive pair of entries after the first position tells us that, in the true order, the earlier of the two comes directly before the later one, skipping over at most the author's own true position. Collecting these clues from every screenshot as directed relationships, a valid true order can exist only if these relationships never contradict each other in a way that would require someone to come before themselves through a chain of clues, which is exactly what a cycle in a graph of these relationships would mean.

> **A Simple Way to Picture This**
> 
> Picture each screenshot whispering a series of small secrets, this person comes right before that person, ignoring its own author's fake front row seat. Collecting every whispered secret from every screenshot into one big set of arrows, a genuine true order can only exist if you can follow all the arrows in one consistent direction without ever looping back to where you started.

---

## 4. Understand with Examples

### Example: screenshot 1, 3, 2

Ignoring the first entry, which is the author, the remaining entries 3 and 2 tell us that in the true order, person 3 comes directly before person 2, skipping only the author's own true position if it happens to sit between them. This gives us the directed clue that 3 points to 2.

![Every consecutive pair after the author's own position becomes a directed clue about the true order.](../images/cf-1931f-chat-screenshots/1786228716021-808773394.png)

*Every consecutive pair after the author's own position becomes a directed clue about the true order.*

### Example: three screenshots forming a contradictory cycle

If one screenshot's clues suggest person 1 comes before person 3, another suggests person 3 comes before person 2, and a third suggests person 2 comes before person 1, these three clues together form a cycle, meaning no consistent true order could ever satisfy all three simultaneously, since it would require each of the three people to come before themselves through this chain.

---

## 5. How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: A screenshot's very first entry is meaningless for ordering purposes, since it only reflects that the author sees themselves first, not their true position.  
>   
> Observation 2: Every other consecutive pair of entries in a screenshot reveals a genuine directed clue about the true order, since these entries keep their true relative order.  
>   
> Observation 3: Collecting every such clue from every screenshot as a directed edge between two people builds a graph representing every constraint that must hold simultaneously.  
>   
> Observation 4: A valid true order exists exactly when this graph has no cycles, since a cycle would represent a set of clues that can never all be satisfied at once, while an acyclic graph can always be extended into at least one valid full ordering.

![Collecting directed clues from every screenshot and checking for cycles decides whether a consistent true order can exist.](../images/cf-1931f-chat-screenshots/1786228724818-916132467.png)

*Collecting directed clues from every screenshot and checking for cycles decides whether a consistent true order can exist.*

This means the whole problem reduces to building one graph from all the screenshots and checking whether it contains a cycle.

---

## 6. Brute Force Solution

A much slower way to think about this is to try every possible ordering of the n people directly, and check whether each screenshot could actually have been produced by that specific ordering.

### Step by step algorithm

- Generate every possible permutation of the n people.
- For each permutation, and for every given screenshot, rebuild what that screenshot should look like by moving its author to the front while keeping everyone else in the permutation's order.
- Compare this rebuilt screenshot against the actual given screenshot.
- If every screenshot matches for some permutation, report YES, otherwise report NO after exhausting every permutation.

![Trying every possible ordering of participants directly grows factorially and is far too slow.](../images/cf-1931f-chat-screenshots/1786228731223-284290817.png)

*Trying every possible ordering of participants directly grows factorially and is far too slow.*

**python**

```python
import itertools


def screenshot_matches(order, author, screenshot):
    # given the true order and who took the screenshot, build what the
    # screenshot should look like and compare
    rest = [p for p in order if p != author]
    expected = [author] + rest
    return expected == screenshot


def solve_small(n, screenshots):
    people = list(range(1, n + 1))
    for perm in itertools.permutations(people):
        if all(screenshot_matches(perm, s[0], s) for s in screenshots):
            return "YES"
    return "NO"


def main():
    t = int(input())
    out = []
    for _ in range(t):
        n, k = map(int, input().split())
        screenshots = [list(map(int, input().split())) for _ in range(k)]
        out.append(solve_small(n, screenshots))
    print("\n".join(out))


if __name__ == "__main__":
    main()
```

**java**

```java
// Trying every possible ordering of participants directly is only
// shown conceptually here, since it does not scale beyond tiny n.
public class Main {
    public static void main(String[] args) {
        // A real brute force would try every permutation of participants
        // and check whether it explains every screenshot. See the
        // optimized solution for the actual working approach.
    }
}
```

**cpp**

```cpp
// Trying every possible ordering of participants directly is only
// shown conceptually here, since it does not scale beyond tiny n.
int main() {
    // A real brute force would try every permutation of participants
    // and check whether it explains every screenshot. See the
    // optimized solution for the actual working approach.
    return 0;
}
```

### Why the code is written this way

- Trying every permutation directly matches the problem's definition exactly, making correctness easy to verify on tiny inputs.
- The number of permutations grows factorially with n, making this approach infeasible almost immediately as n grows.
- This cannot handle n anywhere close to 200000, since the number of permutations would be unimaginably large.

---

## 7. Analyze the Brute Force

This method is correct, since it genuinely checks every possible ordering against every screenshot directly.

> **Time and Space Complexity**
> 
> Time: O(n factorial times n times k), since every permutation requires rebuilding and comparing against every screenshot.  
> Space: O(n), for storing the current permutation being tested.

With n up to 200000, this factorial approach is completely impractical, since the number of permutations vastly exceeds any feasible computation.

---

## 8. Optimize the Solution

Instead of testing orderings directly, we build a directed graph from the genuine ordering clues found in every screenshot, ignoring each screenshot's own author position, and then check whether this graph contains a cycle using a standard topological sorting technique.

- For every screenshot, skip its very first entry, the author, and add a directed edge between every remaining consecutive pair of entries.
- Track how many incoming edges point to each person across the entire graph.
- Repeatedly remove people with no remaining incoming edges, updating the counts for everyone they point to.
- If every person can eventually be removed this way, the graph has no cycle and a valid true order exists, otherwise a cycle remains and no valid order can satisfy every screenshot.

---

## 9. Optimized Solution

### Dry run for the acyclic case with screenshots forming a valid chain of clues

Collecting every directed clue from every screenshot, ignoring each author's own position, builds a graph where following the edges never leads back to a starting point. Repeatedly removing people with no remaining incoming edges successfully processes every single person, confirming no cycle exists, and the answer is YES.

### Why This Works

Since every consecutive pair after a screenshot's author position reflects a genuine directed relationship that must hold in any valid true order, collecting all of these relationships into one graph captures every constraint at once. A cycle in this graph represents a set of relationships that can never simultaneously be satisfied by any single linear order, while the absence of a cycle guarantees that a valid topological ordering, and therefore a valid true order, exists.

![Building the graph from every screenshot's genuine clues and checking for cycles directly answers the feasibility question.](../images/cf-1931f-chat-screenshots/1786228736954-719699251.png)

*Building the graph from every screenshot's genuine clues and checking for cycles directly answers the feasibility question.*

### Code walkthrough

**python**

```python
from collections import deque


def main():
    import sys
    data = sys.stdin.read().split()
    idx = 0
    t = int(data[idx]); idx += 1
    out = []

    for _ in range(t):
        n = int(data[idx]); k = int(data[idx + 1]); idx += 2
        screenshots = []
        for _ in range(k):
            row = list(map(int, data[idx:idx + n])); idx += n
            screenshots.append(row)

        adj = [[] for _ in range(n + 1)]
        indeg = [0] * (n + 1)

        for row in screenshots:
            # skip position 0, the author's own fake position, and link
            # every consecutive pair among the remaining n - 1 entries
            for i in range(1, n - 1):
                u, v = row[i], row[i + 1]
                adj[u].append(v)
                indeg[v] += 1

        q = deque(person for person in range(1, n + 1) if indeg[person] == 0)
        visited_count = 0
        while q:
            u = q.popleft()
            visited_count += 1
            for v in adj[u]:
                indeg[v] -= 1
                if indeg[v] == 0:
                    q.append(v)

        out.append("YES" if visited_count == n else "NO")

    print("\n".join(out))


if __name__ == "__main__":
    main()
```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int t = sc.nextInt();
        StringBuilder sb = new StringBuilder();

        while (t-- > 0) {
            int n = sc.nextInt();
            int k = sc.nextInt();
            int[][] screenshots = new int[k][n];
            for (int i = 0; i < k; i++) {
                for (int j = 0; j < n; j++) screenshots[i][j] = sc.nextInt();
            }

            List<List<Integer>> adj = new ArrayList<>();
            for (int i = 0; i <= n; i++) adj.add(new ArrayList<>());
            int[] indeg = new int[n + 1];

            for (int[] row : screenshots) {
                for (int i = 1; i < n - 1; i++) {
                    int u = row[i], v = row[i + 1];
                    adj.get(u).add(v);
                    indeg[v]++;
                }
            }

            ArrayDeque<Integer> queue = new ArrayDeque<>();
            for (int person = 1; person <= n; person++) {
                if (indeg[person] == 0) queue.add(person);
            }

            int visitedCount = 0;
            while (!queue.isEmpty()) {
                int u = queue.poll();
                visitedCount++;
                for (int v : adj.get(u)) {
                    indeg[v]--;
                    if (indeg[v] == 0) queue.add(v);
                }
            }

            sb.append(visitedCount == n ? "YES" : "NO").append('\n');
        }
        System.out.print(sb);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int t;
    cin >> t;
    string out;

    while (t--) {
        int n, k;
        cin >> n >> k;
        vector<vector<int>> screenshots(k, vector<int>(n));
        for (auto& row : screenshots)
            for (auto& v : row) cin >> v;

        vector<vector<int>> adj(n + 1);
        vector<int> indeg(n + 1, 0);

        for (auto& row : screenshots) {
            for (int i = 1; i < n - 1; i++) {
                int u = row[i], v = row[i + 1];
                adj[u].push_back(v);
                indeg[v]++;
            }
        }

        queue<int> q;
        for (int person = 1; person <= n; person++) {
            if (indeg[person] == 0) q.push(person);
        }

        int visitedCount = 0;
        while (!q.empty()) {
            int u = q.front();
            q.pop();
            visitedCount++;
            for (int v : adj[u]) {
                if (--indeg[v] == 0) q.push(v);
            }
        }

        out += (visitedCount == n ? "YES" : "NO");
        out += "\n";
    }
    cout << out;
    return 0;
}
```

---

## 10. Further Optimization (If Possible)

The optimized method already processes every screenshot entry a constant number of times while building the graph, and the cycle check itself runs in time proportional to the number of people and edges, which is already close to the minimum work needed, since every clue from every screenshot must be examined at least once. There is no meaningful algorithmic work left to remove.

> **Why There Is Nothing Left to Improve**
> 
> Every entry in every screenshot must contribute its clue to the graph at least once, and the topological sort based cycle check already processes every person and edge exactly once, leaving no smaller unit of necessary work.

---

## 11. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (try every ordering directly) | O(n factorial times n times k) | O(n) | Completely infeasible beyond the tiniest values of n. |
| Optimized (graph construction with cycle detection) | O(n times k) | O(n times k) | The expected answer, collecting genuine ordering clues and checking for cycles. |

---

## 12. Key Takeaways

The core idea is recognizing that each screenshot, once its meaningless author position is ignored, contributes genuine directed ordering clues, and that collecting all these clues into a graph reduces the problem to a standard cycle detection question.

### Common Mistakes

- Forgetting to skip the very first entry of each screenshot, since it reflects the author's own fake front row position, not a genuine ordering clue.
- Using a recursive depth first search for cycle detection without considering the recursion depth limit, which can be a problem for very long chains when n is large.
- Adding edges between the wrong pairs of positions, off by one errors that shift which entries are actually being connected.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| Only one screenshot exists | That screenshot alone never creates a cycle by itself, since it represents a single, non-contradictory chain of clues. |
| Every person submits a screenshot | The graph receives clues from every possible perspective, and consistency depends entirely on whether they agree. |
| n equals 1 | There are no other people to compare against, so any single screenshot trivially works, giving a YES answer. |
| Two screenshots directly contradict each other's ordering | This creates a two node cycle in the graph, correctly leading to a NO answer. |

### Interview Tips

This problem rewards recognizing that a seemingly complex consistency question can be modeled as a graph cycle detection problem once the meaningless self position in each screenshot is correctly excluded. Explaining why a cycle exactly represents an unsatisfiable set of ordering constraints shows strong graph theory intuition.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says can you avoid checking every possible ordering, think about what genuine, reusable information a single screenshot actually reveals about the true order.  
> If they say why does checking for cycles answer the whole question, think about what a cycle would actually mean for the constraints these clues represent.  
> If they say how would you handle very deep chains of clues safely, think about why an iterative approach avoids the recursion depth concerns a purely recursive one might have.

### Interview Follow up Questions

- How would you reconstruct one actual valid true order, not just determine whether one exists?
- How would the solution change if screenshots could also omit some participants entirely, not just reorder them?
- Can you adapt this graph based approach to identify exactly which screenshots are responsible for a detected contradiction?

### Pattern Connections

- Any problem where partial, possibly overlapping pieces of ordering information need to be checked for overall consistency, a classic signal for graph based cycle detection.
- Topological sorting problems in general, where a valid linear order exists exactly when the underlying directed graph has no cycles.
- Constraint satisfaction problems where individual pieces of evidence, like each screenshot here, contribute partial clues that must be reconciled into one coherent whole.

> **Complexity Summary**
> 
> The optimized method runs in O(n times k) time and space, dominated by building the graph from every screenshot and performing one topological sort style cycle check.

---

## 13. Final Summary

- Pattern: graph construction from ordering clues, checked for cycles using topological sorting.
- Core Idea: every screenshot, ignoring its own author's position, contributes genuine directed ordering clues, and a valid true order exists exactly when these clues never form a cycle.
- Time: O(n times k) for the optimized method. O(n factorial times n times k) for the brute force method.
- Space: O(n times k) for the optimized method, O(n) for the brute force method.
- Most Important Observation: a screenshot's first entry is meaningless for ordering, but every other consecutive pair reveals a genuine, reusable directed clue.
- Interview Difficulty: advanced, a strong example of translating a real world consistency question into graph cycle detection.
- One line memory trick: ignore the author's own seat, link every other consecutive pair, and check the whole graph for cycles.

---

# Practice in the code editor

## Problem

There are n people in a programming contest chat, numbered from 1 to n. The participants are ordered by activity, but each person sees himself at the top of the list.

For example, if there are 4 participants and their real order is [2, 3, 1, 4], then:
- participant 1 sees [1, 2, 3, 4];
- participant 2 sees [2, 3, 1, 4];
- participant 3 sees [3, 2, 1, 4];
- participant 4 sees [4, 2, 3, 1].
In general, a participant sees himself first, followed by all other participants in the same relative order as in the real list.

k people posted screenshots of the list they see. All screenshots were taken within a short period of time, so the real order did not change in between. All screenshots were posted by different people. Determine whether there exists a single real order of the n participants that is consistent with all k screenshots.

Input format: The first line contains an integer t, the number of test cases. The first line of each test case contains two integers n and k, the number of participants and the number of screenshots. Each of the next k lines contains n integers a_(i,1), a_(i,2), ..., a_(i,n), the order shown on the i-th screenshot; a_(i,1) is the author of the screenshot. Each line is a permutation of 1 to n, and all authors a_(i,1) are distinct.

Output format: For each test case print one line containing YES if some real order matches all screenshots and NO otherwise.

## Examples

**Example 1**

```
Input:  t = 10
n = 5, k = 1, screenshots = [[1, 2, 3, 4, 5]]
n = 4, k = 4, screenshots = [[1, 2, 3, 4], [2, 3, 1, 4], [3, 2, 1, 4], [4, 2, 3, 1]]
n = 6, k = 2, screenshots = [[1, 3, 5, 2, 4, 6], [6, 3, 5, 2, 1, 4]]
n = 3, k = 3, screenshots = [[1, 2, 3], [2, 3, 1], [3, 2, 1]]
n = 10, k = 2, screenshots = [[1, 2, 3, 4, 5, 6, 7, 8, 9, 10], [10, 9, 8, 7, 6, 5, 4, 3, 2, 1]]
n = 1, k = 1, screenshots = [[1]]
n = 5, k = 2, screenshots = [[1, 2, 3, 5, 4], [2, 1, 3, 5, 4]]
n = 3, k = 3, screenshots = [[3, 1, 2], [2, 3, 1], [1, 3, 2]]
n = 5, k = 4, screenshots = [[3, 5, 1, 4, 2], [2, 5, 1, 4, 3], [1, 5, 4, 3, 2], [5, 1, 4, 3, 2]]
n = 3, k = 3, screenshots = [[1, 3, 2], [2, 1, 3], [3, 2, 1]]
Output: YES
YES
YES
YES
NO
YES
YES
YES
YES
NO
```

Test 1: with one screenshot [1, 2, 3, 4, 5], the real order [1, 2, 3, 4, 5] matches, so the answer is YES.
Test 5: the screenshot of participant 1 shows 2 before 3, while the screenshot of participant 10 shows 3 before 2 (it lists 9, 8, ..., 1 after itself). Neither 2 nor 3 is an author of these screenshots, so the real order would need both 2 before 3 and 3 before 2, which is impossible: NO.
Test 10: participant 1 shows 3 before 2, participant 2 shows 1 before 3 and participant 3 shows 2 before 1. Together these require 3 before 2 and 2 before 1 and 1 before 3, a cycle, so the answer is NO.

## Constraints

- `1 <= t <= 10^4`
- `1 <= k <= n <= 2 * 10^5`
- `n * k <= 2 * 10^5`
- `1 <= a_(i,j) <= n, and each screenshot is a permutation of 1 to n`
- `All authors a_(i,1) are distinct`
- `The sum of n * k over all test cases does not exceed 2 * 10^5`

## Hints

<details><summary>Hint 1</summary>

A screenshot's first entry (the author) gives no ordering information; every other consecutive pair does.

</details>

<details><summary>Hint 2</summary>

Build a directed graph: for each screenshot, add an edge between every consecutive pair among positions 2 through n.

</details>

<details><summary>Hint 3</summary>

A valid true order exists exactly when this graph has no cycle, checkable with a topological sort (e.g. Kahn's algorithm).

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int t;
    cin >> t;

    // Write your solution here.
    // Build edges from consecutive non-author pairs, check for a cycle via topological sort.

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int t = sc.nextInt();

        // Write your solution here.
        // Build edges from consecutive non-author pairs, check for a cycle via topological sort.
    }
}

```

**python**

```python
def main():
    import sys
    data = sys.stdin.read().split()
    idx = 0
    t = int(data[idx]); idx += 1

    # Write your solution here.
    # Build edges from consecutive non-author pairs, check for a cycle via topological sort.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').split(/\s+/).filter(Boolean).map(Number);
let idx = 0;
const t = data[idx++];

// Write your solution here.
// Build edges from consecutive non-author pairs, check for a cycle via topological sort.

```

## Sample test cases

**Test 1**

Input:

```
10
5 1
1 2 3 4 5
4 4
1 2 3 4
2 3 1 4
3 2 1 4
4 2 3 1
6 2
1 3 5 2 4 6
6 3 5 2 1 4
3 3
1 2 3
2 3 1
3 2 1
10 2
1 2 3 4 5 6 7 8 9 10
10 9 8 7 6 5 4 3 2 1
1 1
1
5 2
1 2 3 5 4
2 1 3 5 4
3 3
3 1 2
2 3 1
1 3 2
5 4
3 5 1 4 2
2 5 1 4 3
1 5 4 3 2
5 1 4 3 2
3 3
1 3 2
2 1 3
3 2 1
```

Expected output:

```
YES
YES
YES
YES
NO
YES
YES
YES
YES
NO
```

