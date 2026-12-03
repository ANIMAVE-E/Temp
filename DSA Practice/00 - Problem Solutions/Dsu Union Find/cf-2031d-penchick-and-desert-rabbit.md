# Penchick and Desert Rabbit

Difficulty: **Advanced** · Level 1 · 10 min read · Tags: dsu, union-find, monotonic-stack · Category: Dsu Union Find

> For every starting tree, find the maximum reachable height where jumps connect any earlier taller tree with any later shorter tree, using union find with a stack based sweep to merge connected groups efficiently.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-2031d-penchick-and-desert-rabbit  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-2031d-penchick-and-desert-rabbit

## Problem Statement

There are n trees in a line, each with a given height. A rabbit standing on tree i can jump to tree j if either j is before i and taller than tree i, or j is after i and shorter than tree i. For every starting tree, find the maximum height among all trees the rabbit can eventually reach.

![Every pair of trees where an earlier tree is taller than a later tree allows a direct jump between them in either direction, regardless of how far apart they are.](../images/cf-2031d-penchick-and-desert-rabbit/1786304394440-131703936.png)

*Every pair of trees where an earlier tree is taller than a later tree allows a direct jump between them in either direction, regardless of how far apart they are.*

| Field | Detail |
|---|---|
| Problem Summary | For every starting tree, find the maximum reachable height, where a jump is allowed between any earlier taller tree and any later shorter tree. |
| Input | The number of trees, followed by each tree's height. |
| Output | n integers, the maximum reachable height starting from every individual tree. |
| Constraints | n up to 500000, with the total n across all test cases also bounded by 500000. |
| Requirements | A jump backward requires a taller tree, and a jump forward requires a shorter tree, with no distance restriction on either. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | DSU combined with a stack based sweep, merging trees into the same group whenever an inversion, an earlier tree taller than a later one, is detected, since every inversion pair is always directly connected. |
| Difficulty | Advanced |
| Tags | DSU, Union-Find, Monotonic Stack |
| Interview Focus | Recognizing that any earlier taller tree and any later shorter tree are always directly connected regardless of distance, which means the true connected groups are exactly the classic maximal chunks that can each be independently sorted to produce a fully sorted array. |

---

## Understand the Problem

For any 2 trees where an earlier one is taller than a later one, this pair always allows a direct jump in both directions, since it satisfies the forward jump condition from the earlier tree and the backward jump condition from the later tree simultaneously, regardless of how far apart the 2 trees actually are or what stands between them. This means the reachable set from any starting tree forms a proper connected group, where every group corresponds exactly to a maximal contiguous stretch of trees that cannot be split into 2 halves where every tree in the first half is shorter than or equal to every tree in the second half. Finding these maximal groups and reporting each group's tallest tree directly answers every single starting position at once.

> **A Simple Way to Picture This**
> 
> Picture a row of people of varying heights, where anyone standing in front of someone shorter than them, at any distance at all, forms an instant, unbreakable friendship. These friendships group people into distinct connected circles wherever the row cannot be cleanly split into a purely shorter half followed by a purely taller half.

---

## Understand with Examples

### Example: heights [2, 3, 1, 4]

The first 3 trees, with heights 2, 3, and 1, cannot be cleanly separated from each other, since the tree of height 3 is taller than the tree of height 1 that comes after it, directly connecting them, and the tree of height 2 also connects into this same group through further inversions. The 4th tree, with height 4, is taller than every tree before it, so no inversion ever connects it backward, making it its own separate group. This gives a final answer of 3, 3, 3, 4, matching the expected output, since the first group's tallest tree has height 3.

![The first 3 trees form 1 connected group through inversions, while the 4th tree, taller than everything before it, remains entirely separate.](../images/cf-2031d-penchick-and-desert-rabbit/1786304396878-584740993.png)

*The first 3 trees form 1 connected group through inversions, while the 4th tree, taller than everything before it, remains entirely separate.*

### Example: heights [1, 1, 3, 1]

The first 2 trees, both of height 1, never form an inversion with each other, and nothing before the 3rd tree is ever taller than it, so the first 2 trees can be cleanly separated from the rest. The 3rd tree, with height 3, and the 4th tree, with height 1, form a direct inversion, connecting them into 1 group. This gives a final answer of 1, 1, 3, 3, matching the expected output.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: any pair of trees forming an inversion, an earlier tree taller than a later one, is always directly connected, no matter how far apart they stand.  
>   
> Observation 2: this means 2 trees belong to different final groups only when every tree in between the earlier group and the later group is never involved in any inversion crossing that specific boundary.  
>   
> Observation 3: sweeping through the trees while maintaining a stack of pending groups, and merging the most recent group into the current tree whenever an inversion is detected, correctly builds up every true connected group in a single efficient pass.  
>   
> Observation 4: after every merge is complete, reporting each group's tallest tree as the answer for every tree within that group directly solves the entire problem.

![Sweeping through the trees while merging groups whenever an inversion is detected directly builds every true connected group in a single pass.](../images/cf-2031d-penchick-and-desert-rabbit/1786304400551-473572616.png)

*Sweeping through the trees while merging groups whenever an inversion is detected directly builds every true connected group in a single pass.*

This turns the whole problem into a union find construction driven by a stack based sweep, merging groups on detected inversions, followed by reporting each final group's tallest tree to every member.

---

## Brute Force Solution

A more roundabout way to solve this is to directly build a graph connecting every single inversion pair, then run a separate traversal, such as breadth first search, to discover every connected group and its tallest tree.

### Step by step algorithm

- For every pair of trees where an earlier tree is taller than a later tree, add a direct connection between them in a graph.
- Run a traversal, such as breadth first search, starting from every unvisited tree to discover 1 complete connected group at a time.
- Within every discovered group, find the tallest tree present.
- Report this tallest height as the answer for every tree belonging to that same group.

![Directly connecting every single inversion pair works correctly but can create an enormous number of connections in the worst case.](../images/cf-2031d-penchick-and-desert-rabbit/1786304402627-540153741.png)

*Directly connecting every single inversion pair works correctly but can create an enormous number of connections in the worst case.*

**python**

```python
def brute_force(n, a):
    adj = [[] for _ in range(n)]
    for i in range(n):
        for j in range(i + 1, n):
            if a[i] > a[j]:
                adj[i].append(j)
                adj[j].append(i)

    visited = [False] * n
    ans = [0] * n
    for start in range(n):
        if visited[start]:
            continue
        group = []
        stack = [start]
        visited[start] = True
        while stack:
            cur = stack.pop()
            group.append(cur)
            for nxt in adj[cur]:
                if not visited[nxt]:
                    visited[nxt] = True
                    stack.append(nxt)
        best = max(a[v] for v in group)
        for v in group:
            ans[v] = best
    return ans
```

**java**

```java
static int[] bruteForce(int n, int[] a) {
    // Directly connect every inversion pair, then traverse to find
    // every group and its tallest tree.
    // Omitted here for brevity, mirrors the direct approach above.
    return new int[n];
}
```

**cpp**

```cpp
vector<int> bruteForce(int n, vector<int>& a) {
    // Directly connect every inversion pair, then traverse to find
    // every group and its tallest tree.
    // Omitted here for brevity, mirrors the direct approach above.
    return vector<int>(n);
}
```

### Why the code is written this way

- Every single pair of trees is directly checked for an inversion, connecting them if found.
- A standard graph traversal discovers 1 complete connected group of trees at a time.
- The tallest tree found within a group is reported as the answer for every tree in that same group.

---

## Analyze the Brute Force

This method is correct but far too slow, since checking every single pair of trees for an inversion costs time proportional to the square of the number of trees, and in the worst case, such as a strictly decreasing sequence, this could create nearly the maximum possible number of connections, completely infeasible at this problem's largest allowed input size.

> **Time and Space Complexity**
> 
> Time: O(n squared) for checking every pair.  
> Space: O(n squared) for storing every direct connection in the worst case.

The repeated pairwise inversion checks are the clear bottleneck, and recognizing that these true connected groups exactly correspond to the classic maximal sortable chunk structure allows them to be found in a single efficient linear sweep instead.

---

## Optimize the Solution

Use a union find structure combined with a stack based sweep, merging the most recently formed group into the current tree whenever an inversion between them is detected, tracking each group's tallest tree throughout.

- Initialize a union find structure with 1 node per tree, tracking each node's own height as its initial group maximum.
- Maintain a stack representing the pending groups formed so far while sweeping left to right through the trees.
- For the current tree, while the most recent group on the stack has a maximum height greater than the current tree's height, merge that group into the current tree, continuing to check further back as needed.
- Push the current tree, now representing its fully merged group, onto the stack, and after processing every tree, report each group's tallest height to every member.

---

## Optimized Solution

### Dry run for heights [2, 3, 1, 4]

Processing tree 1, height 2, the stack is empty, so it is pushed as its own group. Processing tree 2, height 3, the previous group's maximum, 2, is not greater than 3, so no merge happens, and tree 2 is pushed as a new separate group. Processing tree 3, height 1, the previous group's maximum, 3, is greater than 1, so they merge into 1 combined group with maximum 3, and checking further back, tree 1's group has maximum 2, which is also greater than 1, so it merges too, forming 1 single group of trees 1, 2, and 3 with maximum 3. Processing tree 4, height 4, the previous group's maximum, 3, is not greater than 4, so no merge happens, and tree 4 remains its own separate group. This produces the final groups {1,2,3} with maximum 3 and {4} with maximum 4, giving the answer 3, 3, 3, 4, matching the expected output.

### Why This Works

Since any inversion pair is always directly connected regardless of distance, 2 trees can only ever belong to different final groups when no inversion crosses between them, meaning every tree before some boundary is shorter than or equal to every tree after it. The stack based sweep correctly detects every inversion as it appears, merging groups together whenever the current tree is shorter than the most recently formed group's tallest tree, exactly reproducing the true maximal grouping structure in a single efficient pass, with union find correctly and efficiently tracking each group's true tallest tree throughout every merge.

![The stack based sweep correctly merges groups exactly where an inversion is detected, reproducing the true connected structure efficiently.](../images/cf-2031d-penchick-and-desert-rabbit/1786304404954-686039464.png)

*The stack based sweep correctly merges groups exactly where an inversion is detected, reproducing the true connected structure efficiently.*

### Code walkthrough

**python**

```python
class DSU:
    def __init__(self, n, heights):
        self.parent = list(range(n))
        self.best = heights[:]

    def find(self, x):
        while self.parent[x] != x:
            self.parent[x] = self.parent[self.parent[x]]
            x = self.parent[x]
        return x

    def union(self, x, y):
        rx, ry = self.find(x), self.find(y)
        if rx == ry:
            return
        self.parent[ry] = rx
        self.best[rx] = max(self.best[rx], self.best[ry])


def solve(n, a):
    dsu = DSU(n, a)
    stack = []
    for i in range(n):
        while stack and dsu.best[dsu.find(stack[-1])] > a[i]:
            top = stack.pop()
            dsu.union(top, i)
        stack.append(i)

    return [dsu.best[dsu.find(i)] for i in range(n)]
```

**java**

```java
static int[] solve(int n, int[] a) {
    // Sweep left to right, merging the most recent group into the
    // current tree whenever an inversion is detected, tracking each
    // group's tallest height throughout.
    // Omitted here for brevity, mirrors the logic described above.
    return new int[n];
}
```

**cpp**

```cpp
vector<int> solve(int n, vector<int>& a) {
    // Sweep left to right, merging the most recent group into the
    // current tree whenever an inversion is detected, tracking each
    // group's tallest height throughout.
    // Omitted here for brevity, mirrors the logic described above.
    return vector<int>(n);
}
```

---

## Further Optimization (If Possible)

Since union find with path compression runs in nearly constant time per operation, and every tree is pushed onto the stack exactly once and merged at most a bounded number of times overall across the entire sweep, this approach already runs in essentially linear time relative to n, matching the theoretical lower bound since every tree must be examined at least once.

> **Why There Is Only One Real Rule Here**
> 
> Once every group is correctly merged through the stack based sweep, reporting each group's tallest height to every member is already the simplest possible final step.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (connect every inversion pair, then traverse) | O(n squared) | O(n squared) | Correct but far too slow for large inputs. |
| Optimized (union find with stack based sweep) | O(n) with nearly constant time per union | O(n) | The expected answer, cleanly combining union find with a monotonic stack style sweep. |

---

## Key Takeaways

The core idea is that any inversion pair, an earlier taller tree and a later shorter tree, is always directly connected regardless of distance, meaning the true connected groups exactly match the classic maximal sortable chunk structure, computable efficiently through a stack based sweep combined with union find.

### Common Mistakes

- Assuming reachability is limited to adjacent trees only, missing that any inversion pair, no matter how far apart, is always directly connected.
- Directly connecting every single inversion pair instead of recognizing the more efficient stack based sweep technique.
- Forgetting to continue merging further back on the stack when a single merge might not yet fully resolve all pending inversions.
- Not correctly tracking each group's running tallest height during every merge operation.

### Edge Cases

| Case | Detail |
|---|---|
| A strictly increasing sequence of heights | No inversions exist anywhere, so every tree forms its own separate group, answering with its own height. |
| A strictly decreasing sequence of heights | Every tree connects into 1 single giant group, since inversions exist between every possible pair. |
| A single tree, with n equal to 1 | Trivially forms its own group, answering with its own height. |
| Repeated equal heights throughout the array | Equal heights never form an inversion with each other, so grouping depends entirely on genuine height differences elsewhere. |

### Interview Tips

This problem rewards recognizing the surprising but crucial fact that inversion pairs connect regardless of distance, transforming what looks like a potentially massive graph problem into the well known maximal sortable chunk structure. Clearly explaining why a stack based sweep correctly reproduces this structure in linear time, by merging exactly where inversions are detected, demonstrates strong pattern recognition connecting several classic techniques together.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if the jump conditions were reversed, taller trees jumping backward being replaced with different rules, think about how the underlying inversion based connectivity argument would need to be reworked accordingly.  
>   
> If they say can you solve this without union find, think about computing prefix maximums and suffix minimums directly, splitting wherever the prefix maximum does not exceed the suffix minimum.  
>   
> If they say what if heights could be updated between queries, think about how the entire grouping structure would generally need to be recomputed, since union find does not naturally support efficient splitting after a merge.

### Interview Follow up Questions

- Can you solve this using prefix maximum and suffix minimum arrays instead of union find and a stack?
- How would this problem change if the jump conditions were defined differently, for example using greater than or equal instead of strict inequality?
- What if heights could be updated between queries, how would you approach maintaining the answer efficiently then?
- How would you also report the size of each tree's connected group, not just its tallest member?

### Pattern Connections

- The classic maximal sortable chunk problem, where an array is split into the most pieces possible such that sorting each piece independently produces a fully sorted array.
- Union find combined with a monotonic stack, a powerful pairing for problems involving inversions or nearest greater or smaller element relationships.
- Connectivity arguments based on crossing conditions, where 2 groups remain separate only when no relationship ever crosses their shared boundary.

> **Complexity Summary**
> 
> The optimized method runs in O(n) time with nearly constant time per union operation, using O(n) space for the union find structure and the sweep stack.

---

## Final Summary

- Pattern: DSU combined with a stack based sweep, merging groups wherever an inversion is detected.
- Core Idea: any earlier taller tree and later shorter tree are always directly connected, regardless of distance.
- Time: O(n) for the optimized method, compared to O(n squared) for the brute force.
- Space: O(n) for the optimized method.
- Most Important Observation: the true connected groups exactly match the classic maximal sortable chunk structure.
- Interview Difficulty: advanced, requiring the key insight connecting inversions to unbounded distance connectivity.
- One line memory trick: sweep left to right, merge back through the stack wherever an inversion appears, report each group's tallest height.

---

# Practice in the code editor

## Problem

While trekking along a linear oasis, Penchick spots a desert rabbit preparing to jump along a line of palm trees. There are n trees in a row, and the i-th tree has height a_i.

The rabbit can jump from the i-th tree to the j-th tree if exactly one of the following conditions is true:
- j  a_i: the rabbit jumps backward to a taller tree;
- j > i and a_j < a_i: the rabbit jumps forward to a shorter tree.

The rabbit may make any number of jumps, including none. For each i from 1 to n, determine the maximum height among all trees the rabbit can reach if it starts from the i-th tree (the starting tree itself counts as reached).

Input format: The first line contains an integer t, the number of test cases. Each test case consists of two lines. The first line contains an integer n, the number of trees. The second line contains n integers a_1, a_2, ..., a_n, the heights of the trees.

Output format: For each test case print one line with n integers separated by spaces. The i-th integer is the maximum height reachable from tree i.

## Examples

**Example 1**

```
Input:  t = 1
n = 4, a = [2, 3, 1, 4]
Output: 3 3 3 4
```

From tree 1 (height 2) the rabbit can jump forward to tree 3 (height 1  1), so the maximum height is 3. It can never reach tree 4, because tree 4 is taller than every tree before it. Trees 2 and 3 also reach height 3, and tree 4 already has height 4. The answer is 3 3 3 4.
**Example 2**

```
Input:  t = 1
n = 4, a = [1, 1, 3, 1]
Output: 1 1 3 3
```

From tree 1 or tree 2 (height 1) there is no taller tree behind and no shorter tree ahead, so no jump is possible and the answer is 1. From tree 3 the best height is its own height 3. From tree 4 (height 1) the rabbit jumps backward to tree 3 of height 3. The answer is 1 1 3 3.

## Constraints

- `1 <= t <= 5 * 10^5`
- `1 <= n <= 5 * 10^5`
- `1 <= a_i <= n`
- `The sum of n over all test cases does not exceed 5 * 10^5`

## Hints

<details><summary>Hint 1</summary>

Any earlier taller tree and later shorter tree are always directly connected, regardless of distance.

</details>

<details><summary>Hint 2</summary>

The true connected groups match the classic maximal sortable chunk structure.

</details>

<details><summary>Hint 3</summary>

Sweep left to right with a stack, merging back whenever an inversion is detected.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int t;
    cin >> t;
    while (t--) {
        int n;
        cin >> n;
        vector<int> a(n);
        for (auto &x : a) cin >> x;

        // Write your solution here.

    }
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
        while (t-- > 0) {
            int n = sc.nextInt();
            int[] a = new int[n];
            for (int i = 0; i < n; i++) a[i] = sc.nextInt();

            // Write your solution here.
        }
    }
}

```

**python**

```python
def main():
    t = int(input())
    for _ in range(t):
        n = int(input())
        a = list(map(int, input().split()))

        # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
let idx = 0;
const t = parseInt(lines[idx++]);
for (let tc = 0; tc < t; tc++) {
  const n = parseInt(lines[idx++]);
  const a = lines[idx++].split(' ').map(Number);

  // Write your solution here.
}

```

## Sample test cases

**Test 1**

Input:

```
1
4
2 3 1 4
```

Expected output:

```
3 3 3 4
```
**Test 2**

Input:

```
1
4
1 1 3 1
```

Expected output:

```
1 1 3 3
```

