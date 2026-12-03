# Vertical Order Traversal of a Binary Tree

Difficulty: **Advanced** · Level 3 · 9 min read · Tags: tree, dfs, sorting · Category: Binary Tree

> Brute force to optimized: BFS grouping without a tie-break sort versus DFS coordinate collection sorted by column, row, and value.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/vertical-order-traversal-of-a-binary-tree  
Code editor: https://algorithmxlr8.io/solve-dsa/vertical-order-traversal-of-a-binary-tree

## 1. Problem Statement

**Problem Summary:** Given the root of a binary tree, compute its vertical order traversal: nodes are grouped by column (assigning the root column 0, left child column minus one, right child column plus one), ordered left to right by column; within the same column, ordered top to bottom by row, and for nodes at the SAME row and column, ordered by their value ascending.

![](../images/vertical-order-traversal-of-a-binary-tree/1785431160932-454847120.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | root of a binary tree |
| Output | A list of lists, one per column left to right, each ordered by row then value |
| Key Insight | Every node has a well-defined (row, column) coordinate; going left decreases the column, going right increases it, and going down always increases the row |
| Constraints | Up to 1000 nodes |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Group nodes by vertical column" | Assigning a (row, column) coordinate to every node via DFS or BFS, then sorting by (column, row, value) to get the exact required order |
| "Ties at the same row and column broken by value" | A stable, explicit multi-key sort (column first, then row, then value) is needed, since simple BFS grouping alone does not guarantee this tie-breaking order |

---

## 3. Understand the Problem

Every node can be assigned a coordinate: the root starts at (row 0, column 0); moving to a left child increases the row by 1 and decreases the column by 1; moving to a right child increases the row by 1 and increases the column by 1. Collecting every node's (column, row, value), then sorting first by column, then by row, then by value (to break ties at the same row and column), produces exactly the grouping and ordering required.

> **Analogy: Organizing Photos on a Wall by Vertical Strip, Then Height, Then Timestamp**
> 
> Picture photos pinned to a wall, each with a horizontal strip position and a vertical height. Organizing them strip by strip (left to right), and within a strip from top to bottom, and for photos at the exact same spot breaking ties by their timestamp, produces a precise, unambiguous arrangement.

![](../images/vertical-order-traversal-of-a-binary-tree/1785431163212-303334168.png)

*Assign every node a (row, column) coordinate: left child row+1 col-1, right child row+1 col+1*

---

## 4. Understand with Examples

### Example: tree = [3, 9, 20, null, null, 15, 7]

Result: [[9],[3,15],[20],[7]].

### Example: tree = [1, 2, 3, 4, 5, 6, 7]

Result: [[4],[2],[1,5,6],[3],[7]]. Nodes 5 and 6 share row 2, column 0, so they are ordered by value ascending: 5 before 6.

---

## 5. How Should We Think?

> 💡 **Building the Intuition**
> 
> Observation 1: Every node has a well-defined column and row, computable via a simple DFS or BFS that tracks (row, column) as it descends, starting from (0, 0) at the root.  
>   
> Observation 2: Collecting every node's (column, row, value) triple during this traversal captures everything needed to answer the query.  
>   
> Observation 3: Sorting ALL collected triples by column first (to group nodes into their vertical strips, left to right), then by row (top to bottom within a strip), then by value (to deterministically break ties at the exact same row and column), produces precisely the required output order.  
>   
> Observation 4: Grouping the sorted triples by their column value (consecutive triples sharing the same column) then extracts the final list of lists directly.

This leads to a DFS (or BFS) collecting every node's (column, row, value), followed by an explicit sort on (column, row, value), then grouping by column.

---

## 6. Brute Force Solution

Use BFS, grouping nodes by column as levels are processed, but WITHOUT a final explicit sort to correctly break ties between nodes sharing the exact same row and column.

**python**

```python
def vertical_traversal_incomplete(root):
    from collections import defaultdict, deque
    col_map = defaultdict(list)
    queue = deque([(root, 0)])
    while queue:
        node, col = queue.popleft()
        if node is None:
            continue
        col_map[col].append(node.val)                      # appended in BFS order, NOT value-sorted for ties
        queue.append((node.left, col - 1))
        queue.append((node.right, col + 1))
    return [col_map[c] for c in sorted(col_map)]
```

**java**

```java
// Conceptually: use BFS, grouping node values by column as levels are
// processed, appending in the order nodes are dequeued. This does NOT
// correctly break ties between nodes sharing the exact same row and
// column by their VALUE, since BFS order alone does not guarantee that.
```

### Why the code is written this way

- Grouping by column during BFS directly captures the column dimension simply.
- This does not correctly order nodes that share the exact same row AND column by their value, a requirement this approach misses without an explicit final sort.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(n).  
> **Space:** O(n).

**Limitation:** collecting (column, row, value) triples explicitly and sorting by all three keys correctly handles the value-based tie-breaking requirement that plain BFS grouping misses.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Run a DFS (or BFS) from the root at (row 0, column 0), recording every node's (column, row, value) triple into a shared list; moving to a left child uses (row+1, column-1), moving to a right child uses (row+1, column+1). After the traversal, sort the ENTIRE list of triples by column ascending, then row ascending, then value ascending (this correctly breaks ties for nodes sharing the same row and column). Finally, group consecutive triples sharing the same column into the final list of lists.

Collect every node's (column, row, value), sort by all three keys, then group by column.

---

## 9. Optimized Solution

### Dry run for [1,2,3,4,5,6,7] (1 with children 2,3; 2 with 4,5; 3 with 6,7)

| Node | (column, row) |
|---|---|
| 1 | (0, 0) |
| 2 | (-1, 1) |
| 3 | (1, 1) |
| 4 | (-2, 2) |
| 5 | (0, 2) |
| 6 | (0, 2) |
| 7 | (2, 2) |

5 and 6 share (column 0, row 2), so sorting by value breaks the tie: 5 comes before 6.

**python**

```python
def vertical_traversal(root):
    items = []
    def dfs(node, row, col):
        if node is None:
            return
        items.append((col, row, node.val))
        dfs(node.left, row + 1, col - 1)
        dfs(node.right, row + 1, col + 1)
    dfs(root, 0, 0)
    items.sort()                                              # sorts by (col, row, val) automatically via tuple ordering
    result = []
    cur_col = None
    for col, row, val in items:
        if col != cur_col:
            result.append([])
            cur_col = col
        result[-1].append(val)
    return result
```

**java**

```java
import java.util.*;

public class Main {
    static List<List<Integer>> verticalTraversal(TreeNode root) {
        List<int[]> items = new ArrayList<>();                     // each: {col, row, val}
        dfs(root, 0, 0, items);
        items.sort((a, b) -> a[0] != b[0] ? a[0] - b[0] : a[1] != b[1] ? a[1] - b[1] : a[2] - b[2]);
        List<List<Integer>> result = new ArrayList<>();
        int curCol = Integer.MIN_VALUE;
        for (int[] item : items) {
            if (item[0] != curCol) { result.add(new ArrayList<>()); curCol = item[0]; }
            result.get(result.size() - 1).add(item[2]);
        }
        return result;
    }

    static void dfs(TreeNode node, int row, int col, List<int[]> items) {
        if (node == null) return;
        items.add(new int[]{col, row, node.val});
        dfs(node.left, row + 1, col - 1, items);
        dfs(node.right, row + 1, col + 1, items);
    }
}
```

**cpp**

```cpp
vector<vector<int>> verticalTraversal(TreeNode* root) {
    vector<array<int,3>> items;                                    // each: {col, row, val}
    function<void(TreeNode*,int,int)> dfs = [&](TreeNode* node, int row, int col) {
        if (!node) return;
        items.push_back({col, row, node->val});
        dfs(node->left, row + 1, col - 1);
        dfs(node->right, row + 1, col + 1);
    };
    dfs(root, 0, 0);
    sort(items.begin(), items.end());                                  // sorts by (col,row,val) via array ordering
    vector<vector<int>> result;
    int curCol = INT_MIN;
    for (auto& item : items) {
        if (item[0] != curCol) { result.push_back({}); curCol = item[0]; }
        result.back().push_back(item[2]);
    }
    return result;
}
```

### Why This Works

Assigning every node its exact (column, row) coordinate via DFS correctly captures its horizontal grouping and vertical order relative to every other node; sorting the complete list of (column, row, value) triples using ALL THREE keys, in that priority order, guarantees columns are grouped left to right, rows within a column are ordered top to bottom, and any remaining ties (same row and column) are deterministically broken by value ascending, exactly matching the problem's required ordering.

> **Time and Space Complexity**
> 
> **Time:** O(n log n) for the sort, dominating the O(n) DFS.  
> **Space:** O(n) for the collected triples.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| BFS grouping by column, no explicit tie-break sort | O(n) | O(n) | Faster, but incorrect for same-row-and-column ties. |
| DFS collecting triples, sorted by all three keys | O(n log n) | O(n) | The expected, fully correct solution. |

---

## 11. Key Takeaways

Vertical Order Traversal of a Binary Tree tests careful handling of a subtle tie-breaking rule: an explicit multi-key sort is required to correctly order nodes sharing the exact same position.

### Common Mistakes

- Grouping by column via BFS alone without a final explicit sort, which fails to correctly order nodes sharing the exact same row and column by value.
- Forgetting that "row" must strictly increase going DOWN the tree, not being confused with the column dimension.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| Multiple nodes sharing the exact same row and column | Ordered by their value ascending, as the final tie-breaker. |
| A single node tree | A single column containing just that one value. |

### Interview Tips

Explicitly stating "sort by column, then row, then value, in that exact priority order" heads off the most common subtle bug in this problem before writing any code.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"group tree nodes by vertical column, breaking ties carefully"**, think: assign (row, column) coordinates via DFS, then sort by (column, row, value).

### Interview Follow-up Questions

- How would this differ from "Binary Tree Vertical Order Traversal" (an easier variant that breaks ties by BFS order instead of value)?

### Pattern Connections

- Binary Tree Level Order Traversal, which shares the underlying idea of assigning coordinates during a traversal.

> **Complexity Summary**
> 
> The BFS-only grouping approach costs O(n) but is INCORRECT for the value-based tie-break requirement; the DFS-plus-multi-key-sort approach costs O(n log n), the standard fully correct solution.

---

## 12. Final Summary

- **Pattern:** assign (row, column) coordinates via DFS, then sort by an explicit multi-key priority (column, row, value).
- **Core Idea:** left decreases column, right increases column, down always increases row; ties at the same coordinate break by value.
- **Time:** O(n) for the incomplete BFS grouping, O(n log n) for the fully correct sorted approach.
- **Space:** O(n) for both.
- **Most Important Observation:** an explicit multi-key sort is required, since BFS order alone does not guarantee the value-based tie-break.
- **Interview Difficulty:** a hard problem due to its subtle tie-breaking requirement.
- **One line memory trick:** sort by column, then row, then value.

---

# Practice in the code editor

## Problem

Given the root of a binary tree, calculate the vertical order traversal of the binary tree.

For each node at position (row, col), its left and right children will be at positions (row + 1, col - 1) and (row + 1, col + 1) respectively. The root of the tree is at (0, 0).

The vertical order traversal of a binary tree is a list of top-to-bottom orderings for each column index starting from the leftmost column and ending on the rightmost column. There may be multiple nodes in the same row and same column. In such a case, sort these nodes by their values.

Return the vertical order traversal of the binary tree.

Inside one column, nodes are ordered by row (smaller row first), and only nodes that share both the row and the column are ordered by value.

Input format: a single line containing the tree in level order, values separated by single spaces, with null marking a missing child (the usual LeetCode serialization).

Output format: print one line per column, from the leftmost column to the rightmost, containing the values of that column in the order described above, separated by single spaces.

## Examples

**Example 1**

```
Input:  root = [3,9,20,null,null,15,7]
Output: [[9],[3,15],[20],[7]]
```

Column -1: Only node 9 is in this column. Column 0: Nodes 3 and 15 are in this column in that order from top to bottom. Column 1: Only node 20 is in this column. Column 2: Only node 7 is in this column.
**Example 2**

```
Input:  root = [1,2,3,4,5,6,7]
Output: [[4],[2],[1,5,6],[3],[7]]
```

Column -2: Only node 4 is in this column. Column -1: Only node 2 is in this column. Column 0: Nodes 1, 5, and 6 are in this column. 1 is at the top, so it comes first. 5 and 6 are at the same position (2, 0), so we order them by their value, 5 before 6. Column 1: Only node 3 is in this column. Column 2: Only node 7 is in this column.

## Constraints

- `The number of nodes in the tree is in the range [1, 1000]`
- `0 <= Node.val <= 1000`

## Hints

<details><summary>Hint 1</summary>

Assign every node a (row, column) coordinate via DFS.

</details>

<details><summary>Hint 2</summary>

Left child: row+1, column-1. Right child: row+1, column+1.

</details>

<details><summary>Hint 3</summary>

Sort ALL collected (column, row, value) triples by all three keys, then group by column.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    // Write your solution here.

    return 0;
}

```

**java**

```java
public class Main {
    public static void main(String[] args) {
        // Write your solution here.
    }
}

```

**python**

```python
def main():
    pass
    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
3 9 20 null null 15 7
```

Expected output:

```
9
3 15
20
7
```

