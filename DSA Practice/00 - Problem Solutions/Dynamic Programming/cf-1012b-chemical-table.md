# Chemical Table

Difficulty: **Advanced** · Level 1 · 10 min read · Tags: dsu, union-find, graph-theory · Category: Dynamic Programming

> Find the minimum number of elements to purchase so every cell in a table becomes obtainable through rectangle fusion, using union find over combined row and column nodes to count connected groups.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1012b-chemical-table  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1012b-chemical-table

## Problem Statement

There is a table of n rows and m columns of chemical elements. Given samples of 3 corners of any rectangle whose sides run parallel to the table, the 4th corner can always be produced through nuclear fusion, and this newly produced element can be used in further fusions too. Given a starting set of q elements already available, find the minimum number of additional elements that must be purchased so that every single element in the table can eventually be obtained.

![Rows and columns can be treated as their own connected nodes, where every known element links its row and column together, revealing exactly which parts of the table are already fully reachable through fusion.](../images/cf-1012b-chemical-table/1786305769202-967064360.png)

*Rows and columns can be treated as their own connected nodes, where every known element links its row and column together, revealing exactly which parts of the table are already fully reachable through fusion.*

| Field | Detail |
|---|---|
| Problem Summary | Find the minimum number of elements to purchase so every cell in an n by m table becomes obtainable through repeated 3 corners to 4th corner fusion. |
| Input | The table dimensions and the coordinates of every initially available element. |
| Output | A single integer, the minimum number of elements that must be purchased. |
| Constraints | n and m each up to 200000, with up to 200000 initially available elements. |
| Requirements | A fusion can only be performed using 3 corners of a rectangle with sides parallel to the table's edges. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | DSU or union find, treating every row and every column as its own separate node, and linking a row to a column whenever an element is known at their intersection, since connected groups directly reveal which parts of the table are already fully reachable. |
| Difficulty | Advanced |
| Tags | DSU, Union-Find, Graph Theory |
| Interview Focus | Recognizing that the rectangle fusion rule is exactly equivalent to row and column connectivity, since knowing an element at the intersection of a row and column effectively merges that row and column into a single reachable group, and that the final answer reduces to a simple connected component count. |

---

## Understand the Problem

Knowing an element at some row r and column c can be thought of as directly linking row r and column c together. If a row and a column are linked, directly or indirectly through a chain of other rows and columns, then the element at their intersection can always eventually be produced through some sequence of fusions, since any 2 linked rows and columns, together with a 3rd known corner, always allow completing the rectangle. This means the entire table decomposes into groups of mutually connected rows and columns, and within any single group, every cell can eventually be produced once just 1 element somewhere in that group is known, meaning the minimum number of purchases needed is exactly the total number of separate groups minus 1, since connecting every extra group to the rest only ever requires exactly 1 additional purchased element.

> **A Simple Way to Picture This**
> 
> Picture rows and columns of a grid as separate people who become acquainted whenever a shared meeting point between them is already known. Everyone within a single acquainted circle can eventually introduce every other member to each other through enough mutual meetings, so connecting every separate circle into 1 giant circle only ever requires exactly 1 well chosen new introduction per additional circle.

---

## Understand with Examples

### Example: n equals 2, m equals 2, with elements at (1,2), (2,2), (2,1)

The element at row 1 column 2 links row 1 and column 2. The element at row 2 column 2 links row 2 and column 2, merging row 2 into the same group as row 1 through their shared column. The element at row 2 column 1 links row 2 and column 1, merging column 1 into this same group as well. Since every row and every column ends up in 1 single connected group, the remaining unknown element at row 1 column 1 can already be produced through fusion, requiring 0 additional purchases, matching the expected output.

![Every known element links a row and a column together, and once every row and column belong to a single connected group, every cell in the table becomes obtainable.](../images/cf-1012b-chemical-table/1786305771410-271852642.png)

*Every known element links a row and a column together, and once every row and column belong to a single connected group, every cell in the table becomes obtainable.*

### Example: n equals 1, m equals 5, with elements at (1,3), (1,1), (1,5)

Since there is only 1 single row, every known element links that same row to a different column, but no rectangle can ever be formed using only 1 row, since a valid rectangle requires 2 distinct rows and 2 distinct columns. The columns 1, 3, and 5 end up connected to the single row, but columns 2 and 4 remain entirely isolated, each requiring its own separate purchase, giving a total of 2 additional purchases needed, matching the expected output.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: knowing an element at the intersection of a row and a column is exactly equivalent to linking that specific row and column together.  
>   
> Observation 2: if a row and column are connected, directly or through a chain of other rows and columns, every cell formed by any row and column pair within that same connected group can eventually be obtained through repeated fusion.  
>   
> Observation 3: grouping every row and column using a union find structure, unioning a row with a column whenever an element is known at their intersection, correctly reveals every such connected group.  
>   
> Observation 4: since connecting any 2 separate groups together always requires exactly 1 well chosen purchased element, the minimum total purchases needed is exactly the total number of separate groups minus 1.

![Grouping rows and columns using union find, based on every known element, directly reveals which parts of the table already fully connect together.](../images/cf-1012b-chemical-table/1786305773045-212052780.png)

*Grouping rows and columns using union find, based on every known element, directly reveals which parts of the table already fully connect together.*

This turns the whole problem into a union find construction over a combined set of row and column nodes, followed by simply counting the resulting groups and subtracting 1.

---

## Brute Force Solution

A more roundabout way to solve this is to directly simulate the fusion process, repeatedly scanning the entire table for any rectangle where exactly 3 corners are already known, producing the 4th corner, and continuing until no further fusion is possible, then counting how many cells remain unproduced.

### Step by step algorithm

- Mark every initially known element in the table.
- Repeatedly scan every possible rectangle formed by 2 rows and 2 columns, checking whether exactly 3 of its 4 corners are already known.
- Whenever such a rectangle is found, mark its 4th corner as newly known as well.
- Continue this scanning and marking process until a full pass produces no further new elements, then count the total number of cells still unmarked.

![Repeatedly scanning every possible rectangle for a completable fusion works correctly but examines an enormous number of rectangle combinations unnecessarily.](../images/cf-1012b-chemical-table/1786305774655-257812651.png)

*Repeatedly scanning every possible rectangle for a completable fusion works correctly but examines an enormous number of rectangle combinations unnecessarily.*

**python**

```python
def brute_force(n, m, elements):
    known = set(elements)
    changed = True
    while changed:
        changed = False
        for r1 in range(1, n + 1):
            for r2 in range(r1 + 1, n + 1):
                for c1 in range(1, m + 1):
                    for c2 in range(c1 + 1, m + 1):
                        corners = [(r1, c1), (r1, c2), (r2, c1), (r2, c2)]
                        present = sum(1 for x in corners if x in known)
                        if present == 3:
                            for x in corners:
                                if x not in known:
                                    known.add(x)
                                    changed = True
    return n * m - len(known)
```

**java**

```java
static long bruteForce(int n, int m, int[][] elements) {
    // Repeatedly scan every possible rectangle for a completable
    // fusion, marking new elements until no further progress is
    // made, then count the remaining unmarked cells.
    // Omitted here for brevity, mirrors the direct simulation above.
    return 0;
}
```

**cpp**

```cpp
long long bruteForce(int n, int m, vector<pair<int,int>>& elements) {
    // Repeatedly scan every possible rectangle for a completable
    // fusion, marking new elements until no further progress is
    // made, then count the remaining unmarked cells.
    // Omitted here for brevity, mirrors the direct simulation above.
    return 0;
}
```

### Why the code is written this way

- Every possible rectangle, defined by any 2 rows and any 2 columns, is directly checked for exactly 3 known corners.
- Whenever such a rectangle is found, its missing 4th corner is newly marked as known.
- This entire scanning process repeats until a full pass produces no further changes, confirming that fusion has been fully exhausted.

---

## Analyze the Brute Force

This method is correct but extremely slow, since checking every possible rectangle directly requires examining every combination of 2 rows and 2 columns, giving a cost that grows with the 4th power of the table dimensions, completely infeasible for a table with up to 200000 rows and columns.

> **Time and Space Complexity**
> 
> Time: O(n squared times m squared) in the worst case, entirely impractical at this problem's scale.  
> Space: O(n times m) for tracking every known cell.

The repeated exhaustive rectangle scanning is the clear bottleneck, and recognizing that the entire fusion process reduces exactly to row and column connectivity allows the whole problem to be solved with a single efficient union find pass instead.

---

## Optimize the Solution

Use a union find structure over a combined set of row and column nodes, unioning a row with a column whenever an initially known element exists at their intersection, then counting the resulting number of separate connected groups.

- Initialize a union find structure with n row nodes and m column nodes combined together.
- For every initially known element at row r and column c, union the corresponding row node with the corresponding column node.
- After processing every known element, count the total number of distinct connected groups among all row and column nodes combined.
- Subtract 1 from this total group count to get the final minimum number of purchases needed.

---

## Optimized Solution

### Dry run for n equals 4, m equals 3, with 6 known elements

Unioning row 1 with column 2, then row 1 with column 3, merges rows 1 together with columns 2 and 3 into a single group. Unioning row 2 with column 2 and row 2 with column 3 merges row 2 into this same group as well, since columns 2 and 3 are already present. Unioning row 3 with column 1, then row 3 with column 3, merges row 3 and column 1 into this same large group too, since column 3 is already shared. This leaves row 4 as its own entirely separate, isolated group. With exactly 2 total groups, the large merged group and the isolated row 4, the minimum purchases needed is 2 minus 1, which is exactly 1, matching the expected output.

### Why This Works

Since union find correctly and efficiently merges rows and columns into their true connected groups regardless of the order elements are processed in, and any 2 rows and columns within the same connected group can always eventually produce their intersecting cell through some valid sequence of fusions, counting the final number of separate groups and subtracting 1 exactly gives the minimum number of purchases needed, since connecting any 2 separate groups together always requires exactly 1 strategically placed purchased element.

![Union find over combined row and column nodes correctly reveals every group of the table that is already fully reachable through fusion.](../images/cf-1012b-chemical-table/1786305776267-95126722.png)

*Union find over combined row and column nodes correctly reveals every group of the table that is already fully reachable through fusion.*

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


def solve(n, m, elements):
    dsu = DSU(n + m)
    for r, c in elements:
        dsu.union(r - 1, n + c - 1)

    groups = set(dsu.find(i) for i in range(n + m))
    return len(groups) - 1
```

**java**

```java
static long solve(int n, int m, int[][] elements) {
    // Union every row with every column sharing a known element,
    // over a combined node set, then count distinct groups minus 1.
    // Omitted here for brevity, mirrors the logic described above.
    return 0;
}
```

**cpp**

```cpp
long long solve(int n, int m, vector<pair<int,int>>& elements) {
    // Union every row with every column sharing a known element,
    // over a combined node set, then count distinct groups minus 1.
    // Omitted here for brevity, mirrors the logic described above.
    return 0;
}
```

---

## Further Optimization (If Possible)

Since union find with path compression and union by rank runs in nearly constant time per operation, and the total number of union operations is bounded exactly by the number of initially known elements, this approach already runs in essentially linear time relative to n plus m plus q, matching the theoretical lower bound since every known element and every row and column must be examined at least once.

> **Why There Is Only One Real Rule Here**
> 
> Once every row and column is correctly grouped by the known elements, counting the final number of groups and subtracting 1 is already the simplest possible way to compute the minimum purchases needed.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (repeated exhaustive rectangle scanning) | O(n squared times m squared) | O(n times m) | Correct but entirely infeasible at this problem's scale. |
| Optimized (union find over combined row and column nodes) | O(n plus m plus q) with nearly constant time per union | O(n plus m) | The expected answer, cleanly reducing rectangle fusion to simple row and column connectivity. |

---

## Key Takeaways

The core idea is that knowing an element at a row and column intersection is exactly equivalent to linking that row and column together, and grouping every row and column using union find directly reveals which parts of the table are already fully reachable, with the final answer being the total group count minus 1.

### Common Mistakes

- Attempting to directly simulate the fusion process by scanning every possible rectangle, which becomes far too slow at this problem's scale.
- Forgetting that a valid rectangle always requires 2 distinct rows and 2 distinct columns, meaning a table with only 1 row or 1 column can never perform any fusion at all.
- Not correctly treating rows and columns as 2 distinct sets of nodes within the same combined union find structure.
- Off by one errors when converting the total group count into the final answer, forgetting to subtract exactly 1.

### Edge Cases

| Case | Detail |
|---|---|
| A table with only 1 row or only 1 column | No fusion can ever be performed at all, so every missing element in that single row or column must be purchased individually. |
| No elements are known at all, with q equal to 0 | Every row and column starts as its own isolated group, requiring purchases equal to the total row and column count minus 1. |
| Every row and column already connects into 1 single giant group | No additional purchases are needed at all, since the entire table becomes reachable through fusion. |
| A table where known elements form several completely separate clusters | Each cluster requires exactly 1 purchase to connect it to the rest, following the group count minus 1 formula. |

### Interview Tips

This problem rewards recognizing that a seemingly geometric rectangle completion rule reduces exactly to a simple graph connectivity problem over rows and columns treated as separate node sets, a valuable and somewhat surprising transformation. Clearly explaining why connecting any 2 separate groups always requires exactly 1 purchase, a standard spanning tree argument, demonstrates solid command of both the transformation insight and the underlying union find technique.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if the fusion rule required all 4 corners empty except exactly 2 known instead of 3, think about how the underlying connectivity argument would need to be completely reworked, since 2 known corners are generally not enough to guarantee producing a 3rd.  
>   
> If they say can you also report exactly which elements should be purchased, think about picking any 1 representative row or column from each separate group to connect to the rest.  
>   
> If they say what if elements could later be removed, think about how union find structures generally do not support efficient removal, likely requiring a completely different incremental or offline approach.

### Interview Follow up Questions

- How would you also report exactly which specific elements should be purchased to achieve the minimum count?
- What if the fusion rule instead required only 2 known corners to produce the other 2, how would the underlying connectivity argument change?
- Can you explain precisely why connecting any 2 separate groups of rows and columns always requires exactly 1 purchased element?
- How would this problem change if elements could later be removed from the known set?

### Pattern Connections

- Union find over 2 distinct combined node sets, here rows and columns, a recurring technique whenever a relationship links 2 different kinds of entities together.
- Rectangle completion and grid connectivity problems generally, where a geometric rule often hides a simpler underlying graph structure.
- Minimum connections to fully connect a graph, a common theme related to spanning trees and component counting.

> **Complexity Summary**
> 
> The optimized method runs in O(n plus m plus q) time with nearly constant time per union operation, using O(n plus m) space for the union find structure.

---

## Final Summary

- Pattern: DSU or union find over combined row and column nodes, grouping them by every known element's intersection.
- Core Idea: knowing an element at a row and column intersection is exactly equivalent to linking that row and column together.
- Time: O(n plus m plus q) for the optimized method, compared to a far larger cost for the brute force.
- Space: O(n plus m) for the optimized method.
- Most Important Observation: connecting any 2 separate groups of rows and columns together always requires exactly 1 purchased element.
- Interview Difficulty: advanced, requiring the key transformation from rectangle fusion to row and column connectivity.
- One line memory trick: union each known element's row with its column, count the groups, subtract 1.

---

# Practice in the code editor

## Problem

Scientists are investigating the periodic table. There are n * m known elements, and they form a table with n rows and m columns. Each element is described by its coordinates (r, c) with 1 <= r <= n and 1 <= c <= m.

For every four different elements that form a rectangle with sides parallel to the sides of the table, if the scientists have samples of three of them, they can produce a sample of the fourth by nuclear fusion. So if they have elements (r1, c1), (r1, c2) and (r2, c1), where r1 != r2 and c1 != c2, they can produce element (r2, c2).

Samples used in fusion are not wasted and can be reused. Newly produced elements can also be used in later fusions.

The scientists already have samples of q elements. They want samples of all n * m elements. To achieve that, they will purchase some samples from other laboratories and then produce all remaining elements with any number of fusions in some order. Find the minimal number of elements they need to purchase.

Input format: The first line contains three integers n, m and q. Each of the next q lines contains two integers r_i and c_i, the position of an element they already have. All given elements are different. When q = 0 there are no further lines.

Output format: Print a single integer, the minimal number of elements to purchase.

## Examples

**Example 1**

```
Input:  n = 2, m = 2, owned = [[1,2],[2,2],[2,1]]
Output: 0
```

Elements (1,2), (2,2) and (2,1) are three corners of the only rectangle, so (1,1) can be produced. Nothing needs to be bought.
**Example 2**

```
Input:  n = 1, m = 5, owned = [[1,3],[1,1],[1,5]]
Output: 2
```

With a single row no rectangle exists, so no fusion is possible. The missing elements (1,2) and (1,4) must both be bought.

## Constraints

- `1 <= n, m <= 2 * 10^5`
- `0 <= q <= min(n * m, 2 * 10^5)`
- `1 <= r_i <= n, 1 <= c_i <= m`
- `All given elements are different`

## Hints

<details><summary>Hint 1</summary>

Treat rows and columns as separate nodes in a union find structure.

</details>

<details><summary>Hint 2</summary>

Union a row with a column whenever a known element sits at their intersection.

</details>

<details><summary>Hint 3</summary>

The answer is the total number of connected groups minus 1.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n, m, q;
    cin >> n >> m >> q;
    vector<pair<int,int>> elements(q);
    for (auto &e : elements) cin >> e.first >> e.second;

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
        int n = sc.nextInt(), m = sc.nextInt(), q = sc.nextInt();
        int[][] elements = new int[q][2];
        for (int i = 0; i < q; i++) { elements[i][0] = sc.nextInt(); elements[i][1] = sc.nextInt(); }

        // Write your solution here.
    }
}

```

**python**

```python
def main():
    n, m, q = map(int, input().split())
    elements = [tuple(map(int, input().split())) for _ in range(q)]

    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
let idx = 0;
const [n, m, q] = lines[idx++].split(' ').map(Number);
const elements = [];
for (let i = 0; i < q; i++) elements.push(lines[idx++].split(' ').map(Number));

// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
2 2 3
1 2
2 2
2 1
```

Expected output:

```
0
```
**Test 2**

Input:

```
1 5 3
1 3
1 1
1 5
```

Expected output:

```
2
```

