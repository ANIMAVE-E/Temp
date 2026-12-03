# Gourmet choice

Difficulty: **Advanced** · Level 1 · 11 min read · Tags: graph-theory, dfs, union-find · Category: Graph Theory Bfs Dfs

> Assign minimum possible scores to two sets of dishes honoring every pairwise comparison, using union find grouping for equal dishes and a topological longest path layering for strict comparisons.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1131d-gourmet-choice  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1131d-gourmet-choice

## Problem Statement

A gourmet tasted a set of dishes on 1 day and another set of dishes on a 2nd day, and recorded a table comparing every pair of dishes from the 2 different days, marking whether the 1st was better, worse, or equal to the 2nd. Assign a positive integer score to every dish from both days so that every recorded comparison is honored exactly, using the smallest possible maximum score, or determine that no such consistent assignment exists.

![Every recorded comparison between a dish from the first day and a dish from the second day directly constrains their relative scores to be less than, greater than, or exactly equal to each other.](../images/cf-1131d-gourmet-choice/1786347437449-612691600.png)

*Every recorded comparison between a dish from the first day and a dish from the second day directly constrains their relative scores to be less than, greater than, or exactly equal to each other.*

| Field | Detail |
|---|---|
| Problem Summary | Assign scores to dishes from 2 separate days so every recorded pairwise comparison is honored, using the smallest possible maximum score, or report impossibility. |
| Input | The number of dishes from each day and the full comparison table between them. |
| Output | Yes with the assigned scores if a valid assignment exists, or No otherwise. |
| Constraints | Up to 1000 dishes from each day, with every table entry being less than, greater than, or equal. |
| Requirements | Every single recorded comparison in the table must be honored exactly by the final assigned scores, using the smallest possible maximum score achievable. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Union find grouping for equal valued dishes combined with a directed acyclic graph topological layering, since dishes required to be exactly equal must always share the same score, and the remaining strict less than and greater than comparisons form a directed graph among these merged groups whose longest path layering directly minimizes the maximum score needed. |
| Difficulty | Advanced |
| Tags | Graph Theory, DFS, Union Find |
| Interview Focus | Recognizing that every dish marked as equal to another must belong to the exact same merged group sharing an identical score, that any comparison contradicting an already established equal grouping immediately proves the assignment impossible, and that treating every remaining strict comparison as a directed edge between merged groups, then computing each group's longest path length from any starting point in this resulting directed graph, both detects cycles proving impossibility and directly produces the minimum possible maximum score whenever a valid assignment does exist. |

---

## Understand the Problem

Every dish marked as exactly equal to another dish must always receive the exact same final score, meaning these equal relationships naturally group dishes together into merged clusters that must all share 1 common value. Any recorded comparison connecting 2 dishes that have already been forced into the same merged group through some chain of equal relationships, yet demands a strict less than or greater than relationship between them, immediately proves the whole assignment impossible, since a dish cannot simultaneously equal and strictly differ from itself. Every remaining strict comparison then becomes a directed requirement between 2 merged groups, and treating these requirements as directed edges reveals a graph whose longest path length ending at each group directly determines that group's minimum possible score, while the presence of any cycle within this graph proves the assignment impossible.

> **A Simple Way to Picture This**
> 
> Picture first gluing together every dish required to be exactly equal into 1 single combined dish sharing 1 score. Then picture every remaining strict comparison as a one way arrow demanding a strictly higher score on 1 side, and simply follow the longest possible chain of arrows leading into each combined dish to find its smallest honest score.

---

## Understand with Examples

### Example: 2 dishes from each day, where every dish from the first day is recorded as better than every dish from the second day

Since no equal relationships exist at all here, every dish remains its own separate group. Every dish from the first day requires a strictly higher score than every dish from the second day, forming a directed requirement pointing from every second day dish's group toward every first day dish's group. The longest path calculation assigns the smallest possible score of 1 to every second day dish, and the next available score of 2 to every first day dish, giving a maximum score of exactly 2, matching the natural minimal solution.

![Merging equal groups first, then computing the longest path length through the remaining strict comparison requirements, directly produces the minimum possible maximum score.](../images/cf-1131d-gourmet-choice/1786347439425-105933281.png)

*Merging equal groups first, then computing the longest path length through the remaining strict comparison requirements, directly produces the minimum possible maximum score.*

### Example: a table containing a genuine contradiction, such as an equal relationship directly conflicting with a separately recorded strict comparison

If some chain of equal relationships forces 2 particular dishes into the exact same merged group, yet a separately recorded table entry between those same 2 dishes demands a strict less than or greater than relationship instead, this direct conflict is immediately detected, correctly leading to a reported impossibility.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: every dish pair marked as exactly equal must always receive an identical final score, naturally forming merged groups through a union find structure.  
>   
> Observation 2: after merging every equal relationship, any strict comparison connecting 2 dishes that ended up in the exact same merged group immediately reveals a direct contradiction.  
>   
> Observation 3: every remaining strict comparison becomes a directed requirement between 2 distinct merged groups, forming a directed graph over these groups.  
>   
> Observation 4: if this directed graph among merged groups contains any cycle, satisfying every requirement simultaneously becomes impossible, since it would demand an ever increasing chain of strictly larger scores looping back on itself.  
>   
> Observation 5: if no cycle exists, computing each group's longest path length from any source within this directed graph, then converting these path lengths directly into scores starting from 1, produces the exact minimum possible maximum score satisfying every single requirement.

![Computing each merged group's longest path length through the directed strict comparison graph directly produces the minimum possible maximum score whenever no cycle exists.](../images/cf-1131d-gourmet-choice/1786347441159-925227455.png)

*Computing each merged group's longest path length through the directed strict comparison graph directly produces the minimum possible maximum score whenever no cycle exists.*

This turns the problem into a union find based grouping step for equal relationships, followed by a topological longest path computation over the remaining strict comparisons between merged groups.

---

## Brute Force Solution

A more roundabout way to solve this is to try increasingly larger candidate maximum score values, and for each candidate, attempt to find a valid score assignment satisfying every recorded comparison using a general constraint satisfaction search.

### Step by step algorithm

- Start with a small candidate maximum score value.
- Attempt to assign every dish a score between 1 and this candidate maximum, checking every recorded comparison for consistency using a general search or backtracking approach.
- If a fully valid assignment is found, report this candidate maximum as the answer, along with the discovered assignment.
- Otherwise, increase the candidate maximum score and repeat the entire search process.

![Trying increasingly larger candidate maximum scores with a general constraint satisfaction search works correctly but performs enormous repeated work when the exact minimum can already be computed directly through graph based reasoning.](../images/cf-1131d-gourmet-choice/1786347442803-51958015.png)

*Trying increasingly larger candidate maximum scores with a general constraint satisfaction search works correctly but performs enormous repeated work when the exact minimum can already be computed directly through graph based reasoning.*

**python**

```python
def brute_force(n, m, table):
    import itertools
    for max_val in range(1, n + m + 1):
        vals = range(1, max_val + 1)
        for r1 in itertools.product(vals, repeat=n):
            for r2 in itertools.product(vals, repeat=m):
                if all(
                    (table[i][j] == '<' and r1[i] < r2[j]) or
                    (table[i][j] == '>' and r1[i] > r2[j]) or
                    (table[i][j] == '=' and r1[i] == r2[j])
                    for i in range(n) for j in range(m)
                ):
                    return r1, r2
    return None
```

**java**

```java
static int[][] bruteForce(int n, int m, char[][] table) {
    // Try increasingly larger candidate maximum scores, using a
    // general constraint search to test feasibility each time.
    // Omitted here for brevity, mirrors the approach above.
    return null;
}
```

**cpp**

```cpp
pair<vector<int>,vector<int>> bruteForce(int n, int m, vector<string>& table) {
    // Try increasingly larger candidate maximum scores, using a
    // general constraint search to test feasibility each time.
    // Omitted here for brevity, mirrors the approach above.
    return {};
}
```

### Why the code is written this way

- Every increasingly larger candidate maximum score value is tried in turn.
- A general search attempts every possible score combination within the current candidate range, checking every recorded comparison for consistency.
- The first candidate maximum that admits a fully valid assignment is reported as the final answer.

---

## Analyze the Brute Force

This method is correct only for extremely small inputs, since trying every possible score combination within an increasingly larger candidate range grows exponentially with the total number of dishes, which becomes completely impractical given this problem's limits of up to 1000 dishes from each day.

> **Time and Space Complexity**
> 
> Time: exponential in the total number of dishes, from trying every possible score combination directly.  
> Space: O(dish count) for tracking a single candidate assignment.

Since the exact minimum maximum score can be computed directly through union find grouping followed by a longest path computation, there is no need to ever search through candidate score combinations directly.

---

## Optimize the Solution

Use a union find structure to merge every dish pair marked as exactly equal, verify no strict comparison contradicts an already merged group, then build a directed graph of strict requirements between merged groups and compute each group's longest path length to determine its minimum score.

- Merge every pair of dishes marked as exactly equal using a union find structure.
- Check every strict comparison to ensure it never connects 2 dishes that ended up in the exact same merged group, reporting impossibility immediately if it does.
- Build a directed graph where every strict comparison becomes an edge between the corresponding 2 merged groups.
- Perform a topological sort over this directed graph, computing each group's longest path length as its score, and report impossibility if a cycle is detected instead.

---

## Optimized Solution

### Dry run for 2 dishes from each day, every first day dish recorded as better than every second day dish

Since no equal relationships exist, every dish remains its own separate merged group. Building the directed graph, every second day dish's group receives an edge pointing toward every first day dish's group, reflecting the required strict comparison. Processing this graph topologically, every second day dish's group has no incoming edges and receives the minimum possible score of 1, while every first day dish's group, having incoming edges from the second day groups, receives a score of exactly 2, matching the natural minimal solution described earlier.

### Why This Works

Since every equal relationship forces an identical score through the union find merging, and every remaining strict comparison becomes a directed edge demanding a strictly larger score on 1 side, the longest path length ending at any given merged group in this directed graph exactly represents the minimum number of strictly increasing steps required to honestly satisfy every requirement leading into it. Assigning scores according to this longest path length, starting from 1, therefore always produces a fully valid assignment using the smallest possible maximum score, while the presence of a cycle in this same directed graph proves that no finite valid assignment could ever exist.

![The longest path length ending at each merged group in the directed strict comparison graph exactly represents its minimum honest score.](../images/cf-1131d-gourmet-choice/1786347444447-892859117.png)

*The longest path length ending at each merged group in the directed strict comparison graph exactly represents its minimum honest score.*

### Code walkthrough

**python**

```python
from collections import deque

def solve(n, m, table):
    total = n + m
    parent = list(range(total))

    def find(x):
        while parent[x] != x:
            parent[x] = parent[parent[x]]
            x = parent[x]
        return x

    def union(a, b):
        ra, rb = find(a), find(b)
        if ra != rb:
            parent[ra] = rb

    idx1 = lambda i: i
    idx2 = lambda j: n + j

    for i in range(n):
        for j in range(m):
            if table[i][j] == '=':
                union(idx1(i), idx2(j))

    for i in range(n):
        for j in range(m):
            if table[i][j] != '=' and find(idx1(i)) == find(idx2(j)):
                return None

    roots = set(find(x) for x in range(total))
    adj = {r: set() for r in roots}
    indeg = {r: 0 for r in roots}

    for i in range(n):
        for j in range(m):
            a, b = find(idx1(i)), find(idx2(j))
            if table[i][j] == '<':
                u, v = a, b
            elif table[i][j] == '>':
                u, v = b, a
            else:
                continue
            if v not in adj[u]:
                adj[u].add(v)
                indeg[v] += 1

    rank = {r: 1 for r in roots}
    queue = deque(r for r in roots if indeg[r] == 0)
    remaining = dict(indeg)
    processed = 0

    while queue:
        u = queue.popleft()
        processed += 1
        for v in adj[u]:
            rank[v] = max(rank[v], rank[u] + 1)
            remaining[v] -= 1
            if remaining[v] == 0:
                queue.append(v)

    if processed != len(roots):
        return None

    r1 = [rank[find(idx1(i))] for i in range(n)]
    r2 = [rank[find(idx2(j))] for j in range(m)]
    return r1, r2
```

**java**

```java
static int[][] solve(int n, int m, char[][] table) {
    // Union find merges equal-marked dishes, then a topological
    // longest path pass assigns each merged group its minimal score.
    // Omitted here for brevity, mirrors the approach above.
    return null;
}
```

**cpp**

```cpp
pair<vector<int>,vector<int>> solve(int n, int m, vector<string>& table) {
    // Union find merges equal-marked dishes, then a topological
    // longest path pass assigns each merged group its minimal score.
    // Omitted here for brevity, mirrors the approach above.
    return {};
}
```

---

## Further Optimization (If Possible)

Since the union find merging step, the contradiction check, and the topological longest path computation each take time proportional to the total number of table entries, this approach already runs in time directly proportional to the product of the 2 dish counts, matching the theoretical lower bound since every single table entry must be examined at least once.

> **Why There Is Only One Real Rule Here**
> 
> Once every equal relationship is correctly merged and the remaining strict requirements are correctly modeled as a directed graph, computing the longest path layering is already the simplest and fastest possible way to find the exact minimum maximum score.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (try increasing candidate maximum scores with a general search) | Exponential in the total dish count | O(dish count) | Correct only for extremely small inputs, completely impractical given the problem's constraints. |
| Optimized (union find merging with topological longest path) | O(dish count times dish count) | O(dish count squared) for the table itself | The expected answer, directly computing the exact minimum maximum score. |

---

## Key Takeaways

The core idea is that equal relationships force dishes into merged groups sharing 1 score through union find, and the remaining strict comparisons form a directed graph among these groups whose longest path layering directly produces the minimum possible maximum score, with any detected cycle proving the assignment impossible.

### Common Mistakes

- Forgetting to check for a contradiction where a strict comparison connects 2 dishes that were already merged into the exact same group through equal relationships.
- Building the directed graph using individual dish indices instead of their merged group representatives, leading to redundant or inconsistent edges.
- Forgetting that detecting a cycle in the directed group graph directly proves the entire assignment impossible.
- Assigning scores using an arbitrary ordering instead of the correct longest path layering, potentially producing a valid but non minimal maximum score.

### Edge Cases

| Case | Detail |
|---|---|
| A table containing no equal relationships at all | Correctly handled, since every dish simply remains its own separate group throughout the process. |
| A table where every single entry is equal | Correctly merges every dish from both days into 1 single group, all sharing the exact same minimal score of 1. |
| A genuine cycle formed among several merged groups through a chain of strict comparisons | Correctly detected during the topological processing, reporting the assignment as impossible. |
| A direct contradiction between an equal relationship and a strict comparison on the exact same dish pair | Correctly detected immediately during the initial contradiction check. |

### Interview Tips

This problem rewards recognizing that a seemingly complex minimum maximum value assignment problem reduces cleanly to a classic union find plus topological longest path technique once equal relationships are properly separated from strict ones. Clearly explaining why the longest path layering specifically minimizes the maximum score, rather than just producing any valid assignment, demonstrates a rigorous, proof backed approach to this constraint satisfaction problem.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if comparisons could also exist directly among dishes from the same day, think about how the union find and directed graph construction would need to expand to include those additional same day relationships as well.  
>   
> If they say can you prove the longest path layering truly minimizes the maximum score, think about how any valid assignment must respect at least the longest chain of strict requirements leading into each group, making the longest path length an unavoidable lower bound that this construction exactly achieves.  
>   
> If they say what if the number of dishes were significantly larger, think about how the current approach already scales directly with the total number of table entries, remaining efficient as long as that total stays manageable.

### Interview Follow up Questions

- Can you rigorously prove why the longest path layering technique produces the true minimum possible maximum score?
- How would this approach need to change if comparisons could also exist directly among dishes from the same day?
- Why does detecting a cycle among the merged groups immediately prove the entire assignment impossible?
- What would happen to this approach if the comparison table were extremely sparse instead of fully filled in for every pair?

### Pattern Connections

- Union find grouping combined with topological ordering, a broadly reusable technique whenever equality constraints and strict ordering constraints coexist within the same problem.
- Longest path layering in a directed acyclic graph, a classical technique for minimizing the maximum value needed to satisfy a set of strict ordering requirements.
- Cycle detection through topological sorting, a foundational technique whenever a set of ordering constraints must be verified for overall consistency.

> **Complexity Summary**
> 
> The optimized method runs in O(dish count times dish count) time from processing every table entry, with space proportional to the table size itself for storing every recorded comparison.

---

## Final Summary

- Pattern: union find grouping for equal relationships combined with a topological longest path layering over the remaining strict comparisons.
- Core Idea: equal relationships force merged groups sharing 1 score, and the longest path length through the remaining strict requirement graph gives each group's minimum honest score.
- Time: O(dish count times dish count) for the optimized union find plus topological approach, compared to an exponential brute force search over candidate score combinations.
- Space: proportional to the comparison table size for storing every recorded requirement.
- Most Important Observation: a cycle among the merged groups in the directed strict comparison graph proves the assignment impossible, while its absence guarantees the longest path layering gives the true minimum maximum score.
- Interview Difficulty: advanced, combining union find grouping with a nontrivial topological longest path minimality proof.
- One line memory trick: merge equal dishes with union find, then assign each merged group's score as 1 plus the longest incoming strict requirement chain.

---

# Practice in the code editor

## Problem

Mr. Apple, a gourmet, orders two sets of dishes on two different days in every restaurant he reviews. All the dishes are different. For each pair of dishes from different days he remembers exactly which one was better, or that they were of the same quality. After that he evaluates each dish with a positive integer.

He tasted a set of n dishes on the first day and a set of m dishes on the second day, and made a table a of size n x m describing his impressions. If dish i from the first set was better than dish j from the second set, then a_ij is >. In the opposite case a_ij is , it must be greater; and if a_ij is =, the numbers must be equal. Among all consistent evaluations, the largest number used must be as small as possible.

If a consistent evaluation exists, print the one in which every dish receives the smallest number it can possibly have. This evaluation is unique, and it also makes the largest number as small as possible.

Input format: The first line contains two integers n and m. Each of the next n lines contains a string of m characters, each  or =; the j-th character of the i-th line is a_ij.

Output format: If no consistent evaluation exists, print NO. Otherwise print YES on the first line, the n numbers of the first set's dishes on the second line, and the m numbers of the second set's dishes on the third line, separated by spaces.

## Examples

**Example 1**

```
Input:  n = 2, m = 2, table = [">>", ">>"]
Output: YES
2 2
1 1
```

Every dish of the first day is better than every dish of the second day. The second day's dishes get the smallest possible value 1 and the first day's dishes get 2.

## Constraints

- `1 <= n, m <= 1000`
- `Each a_ij is one of <, > or =`

## Hints

<details><summary>Hint 1</summary>

Merge every equal-marked dish pair using a union find structure.

</details>

<details><summary>Hint 2</summary>

A strict comparison within an already-merged group is an immediate contradiction.

</details>

<details><summary>Hint 3</summary>

Build a directed graph of strict requirements between merged groups, then use topological longest-path layering to assign minimal scores.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n, m;
    cin >> n >> m;
    vector<string> table(n);
    for (auto &row : table) cin >> row;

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
        String[] table = new String[n];
        for (int i = 0; i < n; i++) table[i] = sc.next();

        // Write your solution here.
    }
}

```

**python**

```python
def main():
    n, m = map(int, input().split())
    table = [input() for _ in range(n)]

    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const [n, m] = lines[0].split(' ').map(Number);
const table = lines.slice(1, 1 + n);

// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
2 2
>>
>>
```

Expected output:

```
YES
2 2
1 1
```

