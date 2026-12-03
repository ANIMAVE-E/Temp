# White-Black Balanced Subtrees

Difficulty: **Beginner** · Level 2 · 8 min read · Tags: trees, dfs-recursion, dynamic-programming · Category: Trees

> Count the vertices whose subtree has an equal number of white and black vertices, using a single bottom up traversal combining each child's counts into its parent.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1676g-white-black-balanced-subtrees  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1676g-white-black-balanced-subtrees

## Problem Statement

Given a rooted tree of n vertices, each colored either white or black, a subtree rooted at some vertex is called balanced if the number of white vertices within it exactly equals the number of black vertices within it. Count how many vertices in the tree have a balanced subtree rooted at them.

![A subtree is balanced exactly when its own white vertex count matches its black vertex count, and the goal is to count how many vertices achieve this.](../images/cf-1676g-white-black-balanced-subtrees/1786435039033-408865382.png)

*A subtree is balanced exactly when its own white vertex count matches its black vertex count, and the goal is to count how many vertices achieve this.*

| Field | Detail |
|---|---|
| Problem Summary | Count the vertices of a rooted tree whose subtree has an equal number of white and black vertices. |
| Input | The number of vertices, each vertex's parent, and each vertex's color. |
| Output | The count of vertices with a balanced subtree. |
| Constraints | The tree can be large enough that recounting each subtree from scratch for every vertex is far too slow. |
| Requirements | A subtree includes the vertex itself along with every descendant beneath it. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Bottom up subtree aggregation, recognizing that a vertex's white and black counts are simply its own color combined with the already computed counts of each of its children. |
| Difficulty | Beginner |
| Tags | Trees, DFS/Recursion, Dynamic Programming |
| Interview Focus | Recognizing that a property depending on an entire subtree can almost always be computed with a single post order traversal, combining each child's result into its parent rather than recomputing from scratch. |

---

## Understand the Problem

Since a subtree rooted at any vertex is made up of that vertex itself along with every one of its children's own subtrees combined together, the white and black counts for a vertex's subtree can always be built directly from its own color plus the already known white and black counts of each of its children's subtrees. This means every vertex's subtree counts only ever need to be computed once, after all of its children's counts are already known.

> **A Simple Way to Picture This**
> 
> Picture tallying votes up a company hierarchy, each manager's own tally is simply their personal vote plus the already collected tallies handed up from each of their direct reports.

---

## Understand with Examples

### Example: a small 7 vertex tree

With vertex 2 colored black having a single white child, vertex 2's own subtree contains 1 white vertex and 1 black vertex, an equal balance. Similarly, vertex 3, also colored black, has children whose combined subtrees contribute 2 white vertices and 1 black vertex, which together with vertex 3's own black color gives 2 white and 2 black, another balanced subtree, while the root's own subtree ends up with 4 white and 3 black vertices, not balanced.

![Combining a vertex's own color with the already computed counts from each of its children directly gives that vertex's own subtree counts.](../images/cf-1676g-white-black-balanced-subtrees/1786435041829-444310030.png)

*Combining a vertex's own color with the already computed counts from each of its children directly gives that vertex's own subtree counts.*

### Example: why processing order matters

A vertex's own balance can only be checked correctly once every 1 of its children's subtree counts has already been fully computed, since an incomplete count from even a single child would leave the parent's own totals wrong.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: a subtree rooted at any vertex consists of that vertex itself plus every one of its children's own subtrees combined together.  
>   
> Observation 2: a vertex's white and black counts are therefore simply its own color contribution plus the sum of white and black counts already computed for each of its children.  
>   
> Observation 3: this means every child's counts must be fully known before its parent's own counts can be computed.  
>   
> Observation 4: processing vertices from the leaves upward, only ever visiting a parent after all of its children, guarantees this ordering naturally.  
>   
> Observation 5: checking whether the white and black counts match the moment a vertex's own totals are complete correctly identifies every balanced subtree.

![Processing vertices from the leaves upward, combining each child's counts into its parent, correctly builds every subtree's totals in a single pass.](../images/cf-1676g-white-black-balanced-subtrees/1786435043881-949191147.png)

*Processing vertices from the leaves upward, combining each child's counts into its parent, correctly builds every subtree's totals in a single pass.*

This turns the problem into 1 bottom up traversal, combining child counts into parent counts as it goes.

---

## Brute Force Solution

A brute force approach might, for every vertex separately, walk through its entire subtree from scratch, counting how many white and how many black vertices it contains, and checking whether these 2 counts match.

### Step by step algorithm

- For each vertex in the tree, start a fresh count of white and black vertices at 0.
- Walk through every descendant of this vertex, including itself, adding to the running white or black count based on each one's color.
- Once every descendant has been visited, compare the final white and black counts.
- Count this vertex if the 2 counts are equal.
- Report the total count of vertices found to have a balanced subtree.

![Recounting every descendant from scratch for each vertex separately repeats work that a single bottom up pass would avoid entirely.](../images/cf-1676g-white-black-balanced-subtrees/1786435045995-101627610.png)

*Recounting every descendant from scratch for each vertex separately repeats work that a single bottom up pass would avoid entirely.*

**python**

```python
def brute_force(n, parent, colors):
    children = {i: [] for i in range(1, n + 1)}
    for i in range(2, n + 1):
        children[parent[i]].append(i)

    def count_colors(start):
        white = black = 0
        stack = [start]
        while stack:
            u = stack.pop()
            if colors[u - 1] == 'W':
                white += 1
            else:
                black += 1
            stack.extend(children[u])
        return white, black

    balanced = 0
    for v in range(1, n + 1):
        w, b = count_colors(v)
        if w == b:
            balanced += 1
    return balanced
```

**java**

```java
static int bruteForce(int n, int[] parent, String colors) {
    // Recount the entire subtree from scratch for every vertex,
    // far too slow once the tree grows large.
    // Omitted here for brevity, mirrors the direct search shown in Python.
    return 0;
}
```

**cpp**

```cpp
int bruteForce(int n, vector<int>& parent, string colors) {
    // Recount the entire subtree from scratch for every vertex,
    // far too slow once the tree grows large.
    // Omitted here for brevity, mirrors the direct search shown in Python.
    return 0;
}
```

### Why the code is written this way

- Every vertex's subtree is recounted directly, guaranteeing correctness by exhaustive counting.
- Comparing white against black counts matches the problem's own balance definition exactly.
- This approach works correctly, but recounting overlapping subtrees for many nearby vertices repeats a great deal of shared work unnecessarily.

---

## Analyze the Brute Force

Recounting each vertex's entire subtree from scratch means the total work grows with the number of vertices multiplied by the average subtree size, which becomes wasteful once the tree is large, especially since a parent's subtree already fully contains every one of its children's own subtrees, work that only ever needs to be counted once.

> **Time and Space Complexity**
> 
> Time: O(number of vertices squared) in the worst case, from recounting overlapping subtrees.  
> Space: O(number of vertices), for the traversal stack.

This motivates combining each child's already computed counts into its parent instead of recounting from scratch.

---

## Optimize the Solution

Process the tree from the leaves upward, computing for each vertex the total white and black counts of its subtree by combining its own color with the already computed counts of each of its children. Check whether these 2 totals are equal the moment a vertex's own counts are complete, and tally how many vertices satisfy this.

![Combining each child's already computed counts into its parent in a single bottom up pass replaces recounting every subtree from scratch.](../images/cf-1676g-white-black-balanced-subtrees/1786435047883-553672719.png)

*Combining each child's already computed counts into its parent in a single bottom up pass replaces recounting every subtree from scratch.*

- Determine a processing order for the tree's vertices where every child comes before its own parent.
- Start every vertex's white and black counts based on its own color alone.
- Process vertices in this order, and for each 1, add its own white and black counts into its parent's running totals.
- The moment a vertex's own totals are fully known, compare its white and black counts.
- Count this vertex if the 2 counts are equal, and report the total count found across every vertex.

---

## Optimized Solution

### Dry run for the earlier 7 vertex example

Processing the leaves first, vertex 4 contributes 1 white and 0 black, and vertex 7 contributes 1 white and 0 black, feeding into vertex 5, which combines its own white color with vertex 7's counts to get 2 white and 0 black, not balanced. Vertex 6 alone contributes 0 white and 1 black. Vertex 3 then combines its own black color with vertex 5's and vertex 6's totals to get 2 white and 2 black, balanced. Vertex 2 combines its own black color with vertex 4's totals to get 1 white and 1 black, also balanced, giving a final count of 2, matching the earlier walkthrough exactly.

### Why This Works

Since a subtree rooted at any vertex is exactly that vertex's own color combined with every 1 of its children's own subtrees, and every child's subtree counts are guaranteed complete before its parent is processed in a bottom up order, accumulating these counts upward correctly builds the true white and black totals for every single vertex exactly once, letting each vertex's balance be checked immediately and correctly the moment its own totals are finished.

### Code walkthrough

**python**

```python
def solve(n, parent, colors):
    children = {i: [] for i in range(1, n + 1)}
    for i in range(2, n + 1):
        children[parent[i]].append(i)

    white = [0] * (n + 1)
    black = [0] * (n + 1)
    order = []
    stack = [1]
    while stack:
        u = stack.pop()
        order.append(u)
        stack.extend(children[u])

    for u in range(1, n + 1):
        if colors[u - 1] == 'W':
            white[u] = 1
        else:
            black[u] = 1

    balanced = 0
    for u in reversed(order):
        p = parent[u] if u != 1 else None
        if white[u] == black[u]:
            balanced += 1
        if p is not None:
            white[p] += white[u]
            black[p] += black[u]

    return balanced
```

**java**

```java
static int solve(int n, int[] parent, String colors) {
    List<List<Integer>> children = new ArrayList<>();
    for (int i = 0; i <= n; i++) children.add(new ArrayList<>());
    for (int i = 2; i <= n; i++) children.get(parent[i]).add(i);

    int[] white = new int[n + 1], black = new int[n + 1];
    for (int u = 1; u <= n; u++) {
        if (colors.charAt(u - 1) == 'W') white[u] = 1;
        else black[u] = 1;
    }

    List<Integer> order = new ArrayList<>();
    Deque<Integer> stack = new ArrayDeque<>();
    stack.push(1);
    while (!stack.isEmpty()) {
        int u = stack.pop();
        order.add(u);
        for (int c : children.get(u)) stack.push(c);
    }

    int balanced = 0;
    for (int i = order.size() - 1; i >= 0; i--) {
        int u = order.get(i);
        if (white[u] == black[u]) balanced++;
        if (u != 1) {
            white[parent[u]] += white[u];
            black[parent[u]] += black[u];
        }
    }
    return balanced;
}
```

**cpp**

```cpp
int solve(int n, vector<int>& parent, string colors) {
    vector<vector<int>> children(n + 1);
    for (int i = 2; i <= n; i++) children[parent[i]].push_back(i);

    vector<int> white(n + 1, 0), black(n + 1, 0);
    for (int u = 1; u <= n; u++) {
        if (colors[u - 1] == 'W') white[u] = 1;
        else black[u] = 1;
    }

    vector<int> order;
    vector<int> stack = {1};
    while (!stack.empty()) {
        int u = stack.back(); stack.pop_back();
        order.push_back(u);
        for (int c : children[u]) stack.push_back(c);
    }

    int balanced = 0;
    for (int i = (int)order.size() - 1; i >= 0; i--) {
        int u = order[i];
        if (white[u] == black[u]) balanced++;
        if (u != 1) {
            white[parent[u]] += white[u];
            black[parent[u]] += black[u];
        }
    }
    return balanced;
}
```

---

## Further Optimization (If Possible)

Since every vertex is visited exactly once to establish its own base color count, and again exactly once to push its totals up into its parent, this approach already runs in linear time, leaving no meaningful further optimization available.

> **Why There Is Only One Real Rule Here**
> 
> Every vertex must be examined at least once to determine its own color's contribution, so no approach can do better than 1 full pass over the tree.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (recount every subtree) | O(number of vertices squared) worst case | O(number of vertices) | Correct but repeats a large amount of shared counting unnecessarily. |
| Bottom up aggregation | O(number of vertices) | O(number of vertices), for the counts and processing order | The expected and correct approach, combining each child's counts exactly once. |

---

## Key Takeaways

The core idea is that any property depending on an entire subtree can almost always be computed with a single bottom up traversal, combining each child's already known result into its parent rather than recomputing everything from scratch at every vertex.

### Common Mistakes

- Checking a vertex's balance before all of its children's counts have actually been folded into it, using incomplete totals.
- Forgetting to include the vertex's own color when initializing its counts, only counting its descendants.
- Processing vertices in an order that visits a parent before 1 of its own children, breaking the bottom up guarantee.
- Recomputing subtree counts from scratch for every vertex instead of reusing already computed child totals.

### Edge Cases

| Case | Detail |
|---|---|
| The smallest possible tree with just 2 vertices | Correctly results in a balanced count of 1 whenever the root and its single child differ in color, and 0 whenever they share the same color. |
| Every vertex sharing the same color | Correctly results in no balanced subtrees, except possibly ones with an even split by coincidence, which cannot happen if every vertex shares 1 color. |
| A tree that is just a single long chain | Correctly handled, since the bottom up accumulation naturally follows the chain from its deepest leaf upward. |
| A perfectly alternating coloring pattern | Correctly handled, since the accumulation process works identically regardless of the specific coloring pattern used. |

### Interview Tips

This problem rewards recognizing that subtree dependent properties are a textbook case for bottom up dynamic programming on trees, where each node's answer is built directly from its children's already solved subproblems. Clearly explaining why processing order matters, specifically that every child must be finished before its parent, demonstrates a solid grasp of dependency ordering in tree based computation.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if there were 3 or more colors instead of just 2, think about how the balance condition itself would need to be redefined, though the same bottom up accumulation structure would still apply directly.  
>   
> If they say what if the tree could be updated with new vertices over time, think about which parts of the accumulated counts would need to be recomputed versus which could be reused.  
>   
> If they say can you also report the specific vertices with balanced subtrees, not just the count, think about how the same traversal already identifies them directly as it goes.

### Interview Follow up Questions

- How would this approach change if there were 3 or more possible colors instead of just 2?
- How would you also report the specific list of vertices with balanced subtrees, not just their count?
- What would change if colors could be updated dynamically after the tree is built?
- How would you convert this traversal into an iterative 1 using an explicit stack if recursion depth were a concern?

### Pattern Connections

- Bottom up subtree aggregation, a foundational pattern whenever a property of an entire subtree needs to be computed efficiently for every vertex.
- Post order traversal, a common technique whenever children must be fully processed before their parent.
- Tree based dynamic programming, a broad family of problems building each node's answer directly from its children's already solved answers.

> **Complexity Summary**
> 
> The bottom up aggregation approach runs in O(number of vertices) time, using O(number of vertices) space for the counts and processing order.

---

## Final Summary

- Pattern: bottom up subtree aggregation combining each child's counts into its parent.
- Core Idea: a vertex's subtree white and black counts are its own color plus the sum of its children's already computed counts.
- Time: O(number of vertices), from 1 bottom up pass.
- Space: O(number of vertices), for the counts and processing order.
- Most Important Observation: every child's counts must be complete before its parent's own counts can be checked.
- Interview Difficulty: beginner, a clean introduction to bottom up dynamic programming on trees.
- One line memory trick: fold each child's white and black counts up into its parent, then compare.

---

# Practice in the code editor

## Problem

You are given a rooted tree consisting of n vertices numbered from 1 to n. The root is vertex 1. There is also a string s denoting the color of each vertex: if s_i = B, then vertex i is black, and if s_i = W, then vertex i is white.

The subtree of a vertex v consists of v itself and every vertex whose path to the root passes through v (all descendants of v). A subtree is called balanced if the number of white vertices in it equals the number of black vertices in it.

Count the number of vertices v whose subtree is balanced.

The tree is given by its parent array: for every vertex i from 2 to n you are given its parent a_i, where 1 <= a_i < i. A subtree with a single vertex is never balanced, because it contains one vertex of one color and zero of the other.

Input format: The first line contains an integer t, the number of test cases. Each test case consists of three lines. The first line contains an integer n, the number of vertices. The second line contains n - 1 integers a_2, a_3, ..., a_n, where a_i is the parent of vertex i. The third line contains a string s of length n made of the characters B and W, where s_i is the color of vertex i.

Output format: For each test case print one line with a single integer: the number of balanced subtrees.

## Examples

**Example 1**

```
Input:  n = 7, parents = [1, 1, 2, 3, 3, 5], s = "WBBWWBW"
Output: 2
```

The children are 1 -> {2, 3}, 2 -> {4}, 3 -> {5, 6}, 5 -> {7}. The subtree of vertex 2 is {2, 4} with one black (2) and one white (4) vertex, so it is balanced. The subtree of vertex 3 is {3, 5, 6, 7} with black vertices 3 and 6 and white vertices 5 and 7, so it is balanced. The subtree of vertex 1 has 4 white and 3 black vertices, the subtree of vertex 5 is {5, 7} with two whites, and the leaves are never balanced. The answer is 2.
**Example 2**

```
Input:  n = 2, parents = [1], s = "WB"
Output: 1
```

The subtree of vertex 1 is {1, 2} with one white and one black vertex, so it is balanced. The subtree of vertex 2 is just one vertex. The answer is 1.
**Example 3**

```
Input:  n = 3, parents = [1, 1], s = "WWW"
Output: 0
```

Every vertex is white, so no subtree can contain equal numbers of both colors.

## Constraints

- `1 <= t <= 10^4`
- `2 <= n <= 4000`
- `1 <= a_i < i`
- `s consists only of the characters B and W`
- `The sum of n over all test cases does not exceed 2 * 10^5.`

## Hints

<details><summary>Hint 1</summary>

A subtree's white and black counts are its own color plus its children's already known counts.

</details>

<details><summary>Hint 2</summary>

Process the tree from the leaves upward so every child finishes before its parent.

</details>

<details><summary>Hint 3</summary>

Check balance the moment a vertex's own totals are complete.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;
    vector<int> parent(n + 1);
    for (int i = 2; i <= n; i++) cin >> parent[i];
    string colors;
    cin >> colors;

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
        int[] parent = new int[n + 1];
        for (int i = 2; i <= n; i++) parent[i] = sc.nextInt();
        String colors = sc.next();

        // Write your solution here.
    }
}

```

**python**

```python
def main():
    n = int(input())
    values = list(map(int, input().split()))
    parent = [0] * (n + 1)
    for i in range(2, n + 1):
        parent[i] = values[i - 2]
    colors = input().strip()

    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(lines[0]);
const values = lines[1].split(' ').map(Number);
const parent = new Array(n + 1).fill(0);
for (let i = 2; i <= n; i++) parent[i] = values[i - 2];
const colors = lines[2];

// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
1
7
1 1 2 3 3 5
WBBWWBW
```

Expected output:

```
2
```

