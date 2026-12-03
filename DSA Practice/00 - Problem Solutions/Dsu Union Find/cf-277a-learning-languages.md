# Learning Languages

Difficulty: **Beginner** · Level 1 · 9 min read · Tags: dsu, union-find, bipartite-grouping · Category: Dsu Union Find

> Find the minimum cost of language lessons so every employee can communicate with every other employee, using union find over combined employee and language nodes to count separate communication groups.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-277a-learning-languages  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-277a-learning-languages

## Problem Statement

A company has n employees and m official languages. Each employee knows some subset of these languages, possibly none at all. Learning any 1 language costs exactly 1 berdollar per employee. Find the minimum total cost so that every employee can correspond with every other employee, directly or indirectly through other employees translating.

![Employees who share a common known language, even indirectly through a chain of shared languages, can already correspond with each other.](../images/cf-277a-learning-languages/1786302601238-354082405.png)

*Employees who share a common known language, even indirectly through a chain of shared languages, can already correspond with each other.*

| Field | Detail |
|---|---|
| Problem Summary | Find the minimum cost of language lessons so every employee becomes able to communicate with every other employee, directly or through translation. |
| Input | The number of employees and languages, followed by each employee's known language list. |
| Output | A single integer, the minimum total cost in berdollars. |
| Constraints | n and m each between 2 and 100, with an employee's language list possibly empty. |
| Requirements | Communication can happen indirectly through any chain of employees who share common languages. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | DSU or union find over a combined set of employee nodes and language nodes, grouping employees who share any language, directly or through a chain, into connected components. |
| Difficulty | Beginner |
| Tags | DSU, Union-Find, Bipartite Grouping |
| Interview Focus | Recognizing that both employees and languages can be treated as nodes in the same union find structure, and that the minimum cost to fully connect everything is simply 1 less than the total number of separate groups containing at least 1 employee. |

---

## Understand the Problem

Treating every employee and every language as its own node, and unioning an employee with every language they know, naturally groups together every employee who can already communicate with each other, whether directly through a shared language or indirectly through a chain of employees connected by different shared languages. Employees who know no languages at all remain entirely isolated in their own separate group. Since teaching just 1 employee from 1 group a language already known somewhere in another group always merges those 2 groups into 1 for the cost of exactly 1 lesson, the minimum total cost is exactly 1 less than the total number of separate groups containing at least 1 employee.

> **A Simple Way to Picture This**
> 
> Picture several separate friend circles where people only understand each other if they speak a common language somewhere along a chain of mutual friends. Merging every circle into 1 giant circle only ever costs exactly 1 lesson per additional circle beyond the very first one.

---

## Understand with Examples

### Example: employee 1 knows nothing, and employee 2 knows only language 2

Employee 1 knows 0 languages, so they form their own isolated group with no connections at all. Employee 2 knows language 2, so they form a separate group together with that language node. There are 2 total groups containing at least 1 employee, so the minimum cost is 1 less than 2, which is exactly 1, matching the expected answer.

![An employee who knows no languages always forms their own completely isolated group, requiring exactly 1 lesson to connect them to anyone else.](../images/cf-277a-learning-languages/1786302603192-494386889.png)

*An employee who knows no languages always forms their own completely isolated group, requiring exactly 1 lesson to connect them to anyone else.*

### Example: 8 employees with varied overlapping language knowledge

Employees 2, 3, 6, and 8 all end up merged into 1 group through chains of shared languages 1, 2, and 3. Employees 4, 5, and 7 all end up merged into a separate group through chains of shared languages 4, 5, 6, and 7. Employee 1 knows no languages at all, forming a third completely isolated group. With exactly 3 total groups containing at least 1 employee, the minimum cost is 1 less than 3, which is exactly 2, matching the expected answer.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: 2 employees can already communicate, directly or indirectly, exactly when they end up in the same connected group after unioning every employee with every language they personally know.  
>   
> Observation 2: an employee who knows absolutely no languages always remains their own completely isolated group, since nothing connects them to anyone else.  
>   
> Observation 3: teaching exactly 1 employee from 1 group any language already known somewhere in a different group always merges those 2 groups together for a cost of exactly 1 lesson.  
>   
> Observation 4: since merging every extra group beyond the first this way always costs exactly 1 lesson each, the total minimum cost is simply the total number of employee containing groups minus 1.

![Unioning every employee with every language they know, then counting the resulting groups, directly gives the minimum total teaching cost.](../images/cf-277a-learning-languages/1786302604742-137506286.png)

*Unioning every employee with every language they know, then counting the resulting groups, directly gives the minimum total teaching cost.*

This turns the whole problem into a union find construction over a combined set of employee and language nodes, followed by simply counting the resulting groups and subtracting 1.

---

## Brute Force Solution

A more roundabout way to solve this is to build a direct graph connecting every pair of employees who share at least 1 common language, then run a separate traversal, such as depth first search, to discover and count every connected group of employees.

### Step by step algorithm

- For every pair of employees, check whether they share at least 1 common known language.
- If they do, add a direct connection between them in a graph.
- Run a traversal, such as depth first search, starting from every unvisited employee to discover 1 complete connected group at a time.
- Count the total number of separate groups discovered, and subtract 1 to get the final minimum cost.

![Directly comparing every pair of employees for shared languages, then traversing the resulting graph, correctly finds every group, just less efficiently.](../images/cf-277a-learning-languages/1786302606441-643545558.png)

*Directly comparing every pair of employees for shared languages, then traversing the resulting graph, correctly finds every group, just less efficiently.*

**python**

```python
def brute_force(n, lang_lists):
    adj = [[] for _ in range(n)]
    for i in range(n):
        for j in range(i + 1, n):
            if set(lang_lists[i]) & set(lang_lists[j]):
                adj[i].append(j)
                adj[j].append(i)

    visited = [False] * n
    groups = 0
    for start in range(n):
        if visited[start]:
            continue
        groups += 1
        stack = [start]
        visited[start] = True
        while stack:
            cur = stack.pop()
            for nxt in adj[cur]:
                if not visited[nxt]:
                    visited[nxt] = True
                    stack.append(nxt)
    return groups - 1
```

**java**

```java
static int bruteForce(int n, List<List<Integer>> langLists) {
    // Directly connect every pair of employees sharing a common
    // language, then traverse to count the separate groups.
    // Omitted here for brevity, mirrors the direct approach above.
    return 0;
}
```

**cpp**

```cpp
int bruteForce(int n, vector<vector<int>>& langLists) {
    // Directly connect every pair of employees sharing a common
    // language, then traverse to count the separate groups.
    // Omitted here for brevity, mirrors the direct approach above.
    return 0;
}
```

### Why the code is written this way

- Every pair of employees is directly compared to check for any shared common language.
- A standard graph traversal discovers 1 complete connected group of employees at a time.
- The final answer subtracts 1 from the total group count, since connecting every extra group only ever costs exactly 1 lesson.

---

## Analyze the Brute Force

This method is correct, and since n and m are both small here, at most 100, comparing every pair of employees directly is already fast enough in practice, giving a cost that grows quadratically with the number of employees, further multiplied by the cost of comparing their language lists.

> **Time and Space Complexity**
> 
> Time: O(n squared times m) in the worst case, for comparing every pair's full language lists.  
> Space: O(n squared) for storing every direct connection in the worst case.

Since this problem's constraints are small, the brute force approach runs quickly enough, but a union find based approach over combined employee and language nodes remains far cleaner and would scale much better at larger constraints.

---

## Optimize the Solution

Use a union find structure over a combined set of n employee nodes and m language nodes, unioning every employee with every language they personally know, then counting the resulting number of separate groups that contain at least 1 employee.

- Initialize a union find structure with n plus m total nodes, the first n representing employees and the remaining m representing languages.
- For every employee, union their own node with the node of every language they know.
- After processing every employee, count the number of distinct groups among just the n employee nodes.
- Subtract 1 from this group count to get the final minimum cost.

---

## Optimized Solution

### Dry run for the 8 employee example

Unioning employee 2 with languages 1, 2, and 3 forms 1 group. Employee 3 unions with language 1, merging into that same group. Employee 6 unions with language 3, also merging into that same group. Employee 8 unions with language 1, merging in as well, giving 1 group containing employees 2, 3, 6, and 8. Separately, employee 4 unions with languages 5 and 4, employee 7 unions with languages 7 and 4, merging with employee 4's group through the shared language 4, and employee 5 unions with languages 6 and 7, merging in through the shared language 7, giving a second group containing employees 4, 5, and 7. Employee 1 knows no languages and remains entirely alone as a third group. With 3 total employee containing groups, the minimum cost is 3 minus 1, which is exactly 2, matching the expected answer.

### Why This Works

Since union find correctly and efficiently merges every employee and language into their true connected groups regardless of processing order, and teaching any 1 employee from 1 group a language already present in a different group always merges those 2 groups for the cost of exactly 1 lesson, counting the final number of employee containing groups and subtracting 1 exactly gives the true minimum total cost needed for every employee to communicate with every other employee.

![Unioning employees with the languages they know, over a combined node set, correctly reveals every true communication group at once.](../images/cf-277a-learning-languages/1786302608066-669594399.png)

*Unioning employees with the languages they know, over a combined node set, correctly reveals every true communication group at once.*

### Code walkthrough

**python**

```python
class DSU:
    def __init__(self, n):
        self.parent = list(range(n))
        self.rank = [0] * n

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
        if self.rank[rx] == self.rank[ry]:
            self.rank[rx] += 1


def solve(n, m, lang_lists):
    dsu = DSU(n + m)
    for i, langs in enumerate(lang_lists):
        for lang in langs:
            dsu.union(i, n + lang - 1)

    groups = set(dsu.find(i) for i in range(n))
    return len(groups) - 1
```

**java**

```java
static int solve(int n, int m, List<List<Integer>> langLists) {
    // Union every employee with every language they know over a
    // combined node set, then count distinct groups among just
    // the employee nodes and subtract 1.
    // Omitted here for brevity, mirrors the logic described above.
    return 0;
}
```

**cpp**

```cpp
int solve(int n, int m, vector<vector<int>>& langLists) {
    // Union every employee with every language they know over a
    // combined node set, then count distinct groups among just
    // the employee nodes and subtract 1.
    // Omitted here for brevity, mirrors the logic described above.
    return 0;
}
```

---

## Further Optimization (If Possible)

Since union find with path compression and union by rank runs in nearly constant time per operation, and the total number of union operations is bounded by the total number of language entries across every employee's list, this approach already runs in essentially linear time relative to the total input size, matching the theoretical lower bound since every language entry must be read at least once.

> **Why There Is Only One Real Rule Here**
> 
> Once every employee and language is correctly grouped together, counting the final number of employee containing groups and subtracting 1 is already the simplest possible way to compute the minimum cost.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (compare every pair, then traverse) | O(n squared times m) | O(n squared) | Correct and fast enough at this problem's small scale. |
| Optimized (union find over combined employee and language nodes) | O(n plus m plus total language entries) with nearly constant time per union | O(n plus m) | The expected answer, cleanly demonstrating union find over a bipartite style node set. |

---

## Key Takeaways

The core idea is that treating both employees and languages as nodes in a shared union find structure directly reveals every communication group, and since connecting any 2 separate groups always costs exactly 1 lesson, the final answer is simply the total number of employee containing groups minus 1.

### Common Mistakes

- Forgetting that an employee who knows 0 languages still forms their own separate isolated group.
- Comparing every pair of employees' language lists directly instead of using a shared union find structure over combined nodes.
- Counting groups among language nodes as well as employee nodes, when only employee containing groups should be counted for the final answer.
- Off by one errors when converting the total group count into the final minimum cost, forgetting to subtract exactly 1.

### Edge Cases

| Case | Detail |
|---|---|
| Every employee already shares a language with someone else, directly or indirectly | All employees merge into 1 single group, giving a minimum cost of 0. |
| An employee who knows absolutely no languages | Always forms their own isolated group, requiring exactly 1 lesson to connect them to anyone. |
| Every employee knows a completely different, non overlapping language | Every employee remains entirely isolated, requiring exactly 1 fewer lesson than the total employee count. |
| Multiple employees who each individually know 0 languages | Each forms its own separate isolated group, all needing to be connected. |

### Interview Tips

This problem rewards recognizing that union find can operate over a combined set of 2 different kinds of nodes, here employees and languages together, rather than being limited to just 1 kind of entity. Clearly explaining why the final answer reduces to simply the group count minus 1, since connecting any 2 groups always costs exactly 1 lesson regardless of group size, demonstrates a solid grasp of the underlying technique.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if teaching different languages had different costs, think about how this would turn the problem into a full minimum spanning tree problem over the groups instead of a simple count minus 1.  
>   
> If they say can you solve this without union find, think about the equally valid graph traversal approach that directly compares every pair of employees for shared languages.  
>   
> If they say what if you also needed to report which specific language each employee should learn, think about picking any 1 known language from an already connected group as the target for whichever employee bridges a new group in.

### Interview Follow up Questions

- How would this change if teaching different languages had different costs per lesson?
- Can you also report which specific language each newly taught employee should learn?
- What if you needed to check whether 2 specific employees can already communicate, without computing the full answer?
- How would you solve this using a direct graph traversal instead of union find over combined nodes?

### Pattern Connections

- Union find over combined or bipartite style node sets, where 2 different kinds of entities share the same underlying structure.
- Minimum connections to fully connect a graph, a common theme related to spanning trees and component counting.
- Group communication and reachability problems generally, where shared attributes define who can reach whom.

> **Complexity Summary**
> 
> The optimized method runs in O(n plus m plus total language entries) time with nearly constant time per union operation, using O(n plus m) space for the union find structure.

---

## Final Summary

- Pattern: DSU or union find over combined employee and language nodes, counting groups containing at least 1 employee.
- Core Idea: connecting any 2 separate communication groups always costs exactly 1 lesson, so the answer is the group count minus 1.
- Time: O(n plus m plus total language entries) for the optimized method, compared to a much larger cost for the brute force.
- Space: O(n plus m) for the optimized method.
- Most Important Observation: an employee knowing 0 languages simply forms their own isolated group, handled automatically by the same technique.
- Interview Difficulty: easy, a clean introduction to union find over 2 different kinds of combined nodes.
- One line memory trick: union each employee with every language they know, count employee groups, subtract 1.

---

# Practice in the code editor

## Problem

The company BerCorp has n employees. The employees can use m approved official languages for formal correspondence, numbered from 1 to m. For each employee you know the list of languages he knows. This list may be empty, which means the employee knows no official language.

The employees are willing to learn any number of official languages, as long as the company pays for their lessons. A course in one language for one employee costs 1 berdollar.

Find the minimum amount of money the company has to spend so that any employee can correspond with any other one. The correspondence can be indirect: other employees may help by translating. In other words, two employees who share a language can talk directly, and the chain of such links must connect every pair of employees.

Notes:
- Group the employees into connected groups: two employees are in the same group if they share a language, directly or through a chain of employees. To connect g groups, g - 1 lessons are enough and needed.
- If no employee knows any language at all, every employee must learn one common language, which costs n.

Input format: the first line contains two integers n and m. Each of the next n lines describes one employee: it starts with an integer k_i, the number of languages the employee knows, followed by k_i distinct integers, the numbers of those languages.

Output format: print one integer, the minimum number of berdollars the company needs to spend.

## Examples

**Example 1**

```
Input:  n = 5, m = 5, languages = [[2],[2,3],[3,4],[4,5],[5]]
Output: 0
```

Employee 1 and 2 share language 2, employees 2 and 3 share language 3, employees 3 and 4 share language 4 and employees 4 and 5 share language 5. Everyone is already connected, so nothing has to be paid.
**Example 2**

```
Input:  n = 2, m = 2, languages = [[2],[]]
Output: 1
```

The second employee knows no language. Teaching him language 2 costs 1 berdollar and lets the two employees talk.

## Constraints

- `2 <= n, m <= 100`
- `0 <= k_i <= m`
- `1 <= language number <= m`
- `the languages in one list are distinct`

## Hints

<details><summary>Hint 1</summary>

Treat employees and languages as combined nodes in one union find structure.

</details>

<details><summary>Hint 2</summary>

Union each employee with every language they personally know.

</details>

<details><summary>Hint 3</summary>

The answer is the number of employee containing groups minus 1.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n, m;
    cin >> n >> m;
    vector<vector<int>> lists(n);
    for (int i = 0; i < n; i++) {
        int k;
        cin >> k;
        lists[i].resize(k);
        for (auto &x : lists[i]) cin >> x;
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
        List<List<Integer>> lists = new ArrayList<>();
        for (int i = 0; i < n; i++) {
            int k = sc.nextInt();
            List<Integer> l = new ArrayList<>();
            for (int j = 0; j < k; j++) l.add(sc.nextInt());
            lists.add(l);
        }

        // Write your solution here.
    }
}

```

**python**

```python
def main():
    n, m = map(int, input().split())
    lists = []
    for _ in range(n):
        parts = list(map(int, input().split()))
        k = parts[0]
        lists.append(parts[1:1 + k])

    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
let idx = 0;
const [n, m] = lines[idx++].split(' ').map(Number);
const lists = [];
for (let i = 0; i < n; i++) {
  const parts = lines[idx++].split(' ').map(Number);
  const k = parts[0];
  lists.push(parts.slice(1, 1 + k));
}

// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
5 5
1 2
2 2 3
2 3 4
2 4 5
1 5
```

Expected output:

```
0
```
**Test 2**

Input:

```
2 2
1 2
0
```

Expected output:

```
1
```

