# Path Sum II

Difficulty: **Beginner** · Level 2 · 8 min read · Tags: tree, dfs, backtracking · Category: Binary Tree

> Brute force to optimized: collecting every path then filtering afterward versus DFS with backtracking and incremental sum tracking.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/path-sum-ii  
Code editor: https://algorithmxlr8.io/solve-dsa/path-sum-ii

## 1. Problem Statement

**Problem Summary:** Given the root of a binary tree and an integer targetSum, return all root-to-leaf paths where the sum of the node values along the path equals targetSum exactly.

![](../images/path-sum-ii/1785430802902-201170225.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | root, targetSum |
| Output | All root-to-leaf paths (as value lists) summing exactly to targetSum |
| Goal | DFS with backtracking, tracking the running path and remaining sum needed |
| Constraints | Up to 5000 nodes |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "All root-to-leaf paths matching a condition" | DFS with backtracking: build a path incrementally, check the condition at each leaf, and undo (backtrack) the choice before trying the next branch |

---

## 3. Understand the Problem

Every valid answer must be a complete root-to-leaf path (ending exactly at a node with no children), whose values sum to targetSum. Since a path can only be confirmed valid once a leaf is reached, this naturally calls for a depth-first search that maintains the CURRENT path so far and the remaining sum still needed, checking the condition only at leaves.

> **Analogy: Finding Delivery Routes That Add Up to an Exact Total Distance**
> 
> Picture exploring every possible delivery route from a depot down to each final stop, keeping a running tally of remaining distance needed; only when a route reaches its actual final stop (a leaf) does it make sense to check whether the tally hit exactly zero.

![](../images/path-sum-ii/1785430804759-787567436.png)

*DFS tracking the current path and remaining sum; at a leaf, remaining sum reaching zero means a valid path*

---

## 4. Understand with Examples

### Example: tree = [5, 4, 8, 11, null, 13, 4, 7, 2, null, null, 5, 1], targetSum = 22

Result: [[5,4,11,2],[5,8,4,5]]. Path 5-4-11-2 sums to 22, and path 5-8-4-5 also sums to 22.

---

## 5. How Should We Think?

> 💡 **Building the Intuition**
> 
> Observation 1: A valid answer must be a COMPLETE root-to-leaf path, so the check for "does this sum to targetSum" can only be made once a leaf is actually reached.  
>   
> Observation 2: Maintaining a running "remaining sum needed" (starting at targetSum, subtracting each node's value as it is visited) means a leaf with exactly zero remaining sum is precisely a valid path.  
>   
> Observation 3: Building the current path incrementally as a shared list (pushing the current node's value before recursing into children, popping it off after returning) lets the SAME list be reused across the whole search, avoiding constructing a fresh list for every branch.  
>   
> Observation 4: Only when a valid path is found at a leaf does a COPY of the current path need to be saved into the results, since the shared list continues to change as the search backtracks and explores other branches.

This leads to a DFS with backtracking, maintaining a shared path list and a running remaining sum, saving a copy of the path whenever a leaf is reached with exactly zero remaining.

---

## 6. Brute Force Solution

Enumerate every complete root-to-leaf path first (regardless of its sum), then filter afterward to keep only the ones summing to targetSum.

**python**

```python
def path_sum_brute(root, target_sum):
    all_paths = []
    def collect(node, path):
        if node is None:
            return
        path.append(node.val)
        if node.left is None and node.right is None:
            all_paths.append(list(path))                 # collect EVERY path, regardless of sum
        else:
            collect(node.left, path)
            collect(node.right, path)
        path.pop()
    collect(root, [])
    return [p for p in all_paths if sum(p) == target_sum]     # filter AFTERWARD
```

**java**

```java
// Conceptually: collect every root-to-leaf path into a list first,
// regardless of its sum, then filter the full list afterward to keep
// only paths summing to targetSum. Correct, but computes the sum of
// every path in a SEPARATE pass after collecting everything.
```

### Why the code is written this way

- Collecting every path first, then filtering afterward, implements the two ideas (find paths, check sum) as separate clear steps.
- This computes each path's sum in a separate pass after the fact, when the sum can just as easily be tracked incrementally during the same DFS that builds the path.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(n squared) worst case, storing every path then summing each afterward.  
> **Space:** O(n squared) worst case for storing every complete path.

**Limitation:** tracking the remaining sum incrementally during the SAME DFS that builds the path avoids a separate summing pass, and only actually valid paths get copied into the results.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Maintain a shared path list and a "remaining sum needed" value, starting at targetSum. During DFS: push the current node's value onto the path, subtract it from the remaining sum. If this is a leaf AND the remaining sum is now exactly zero, save a COPY of the current path into the results. Otherwise, recurse into the left and right children with the updated remaining sum. After returning from both children, pop the current node's value off the shared path (backtracking), so sibling branches see the correct path state.

Use DFS with backtracking, tracking remaining sum incrementally and checking the condition directly at each leaf.

---

## 9. Optimized Solution

### Dry run for path 5-4-11-2, targetSum = 22

| Node visited | Remaining sum after subtracting |
|---|---|
| 5 | 17 |
| 4 | 13 |
| 11 | 2 |
| 2 (leaf) | 0, MATCH: path [5,4,11,2] saved |

**python**

```python
def path_sum(root, target_sum):
    result = []
    path = []
    def dfs(node, remaining):
        if node is None:
            return
        path.append(node.val)
        remaining -= node.val                                   # track remaining sum incrementally
        if node.left is None and node.right is None and remaining == 0:
            result.append(list(path))                            # save a COPY, only for valid paths
        else:
            dfs(node.left, remaining)
            dfs(node.right, remaining)
        path.pop()                                                # backtrack
    dfs(root, target_sum)
    return result
```

**java**

```java
import java.util.*;

public class Main {
    static List<List<Integer>> result = new ArrayList<>();
    static List<Integer> path = new ArrayList<>();

    static List<List<Integer>> pathSum(TreeNode root, int targetSum) {
        dfs(root, targetSum);
        return result;
    }

    static void dfs(TreeNode node, int remaining) {
        if (node == null) return;
        path.add(node.val);
        remaining -= node.val;                                       // track remaining sum incrementally
        if (node.left == null && node.right == null && remaining == 0) {
            result.add(new ArrayList<>(path));                          // save a COPY, only for valid paths
        } else {
            dfs(node.left, remaining);
            dfs(node.right, remaining);
        }
        path.remove(path.size() - 1);                                  // backtrack
    }
}
```

**cpp**

```cpp
vector<vector<int>> result;
vector<int> path;

void dfs(TreeNode* node, int remaining) {
    if (!node) return;
    path.push_back(node->val);
    remaining -= node->val;                                          // track remaining sum incrementally
    if (!node->left && !node->right && remaining == 0) {
        result.push_back(path);                                         // save a COPY, only for valid paths
    } else {
        dfs(node->left, remaining);
        dfs(node->right, remaining);
    }
    path.pop_back();                                                   // backtrack
}

vector<vector<int>> pathSum(TreeNode* root, int targetSum) {
    dfs(root, targetSum);
    return result;
}
```

### Why This Works

Tracking the remaining sum incrementally (subtracting each node's value as it is visited) is equivalent to computing the path's total sum, but spreads that computation across the DFS itself rather than requiring a separate pass; checking the condition exactly at leaves, combined with backtracking (popping the path after exploring both children), correctly and efficiently finds every valid root-to-leaf path without ever re-summing a path from scratch.

> **Time and Space Complexity**
> 
> **Time:** O(n squared) worst case for copying valid paths (each up to O(n) long), but avoids the extra summing pass.  
> **Space:** O(h) for the shared path plus recursion depth, plus O(n squared) worst case for the stored results.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Collect all paths, filter by sum afterward | O(n squared) worst case | O(n squared) worst case | Correct, but a separate summing pass is unnecessary. |
| DFS with backtracking, incremental remaining sum | O(n squared) worst case (path copies) | O(h) plus O(n squared) worst case for results | The expected, more direct solution. |

---

## 11. Key Takeaways

Path Sum II is the canonical DFS-with-backtracking-on-trees problem: build a shared path incrementally, check the condition at leaves, and undo choices to explore siblings correctly.

### Common Mistakes

- Forgetting to pop the current node off the shared path list after recursing (forgetting to backtrack), corrupting the path seen by sibling branches.
- Saving a reference to the shared path list directly into the results instead of a COPY, which would later show the wrong (backtracked) values.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| No path sums to targetSum | Returns an empty list. |
| A path that reaches the target sum at a non-leaf node | Not counted, since the path must end exactly at a leaf. |

### Interview Tips

Explicitly stating "check the sum condition only at leaves, and always save a copy, never a reference, of the current path" heads off the two most common bugs in this pattern.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"find all root-to-leaf paths matching a condition"**, think: DFS with backtracking, using a shared path list and undoing choices after each branch.

### Interview Follow-up Questions

- How would you solve the simpler variant, Path Sum I, which only needs to check if ANY such path exists (a boolean), not enumerate all of them?

### Pattern Connections

- Path Sum and Binary Tree Paths, both closely related DFS-with-backtracking tree problems.

> **Complexity Summary**
> 
> Both approaches cost similarly in the worst case due to path storage; the incremental-sum approach avoids a separate summing pass, integrating the check directly into the DFS.

---

## 12. Final Summary

- **Pattern:** DFS with backtracking, using a shared path list and an incrementally tracked remaining sum.
- **Core Idea:** check the sum condition only at leaves; save a copy of the path when it matches; always backtrack (pop) after exploring a branch.
- **Time:** O(n squared) worst case for both approaches, due to path copying.
- **Space:** O(n squared) worst case for the brute force's full path collection, O(h) plus result storage for the optimized approach.
- **Most Important Observation:** tracking remaining sum incrementally avoids a separate summing pass over each collected path.
- **Interview Difficulty:** a classic, foundational DFS-with-backtracking tree problem.
- **One line memory trick:** track remaining sum as you go, save a copy only at a matching leaf.

---

# Practice in the code editor

## Problem

Given the root of a binary tree and an integer targetSum, return all root-to-leaf paths where the sum of the node values in the path equals targetSum. Each path should be returned as a list of the node values, not node references.

A root-to-leaf path is a path starting from the root and ending at any leaf node. A leaf is a node with no children. A path that ends at a node which still has a child is not counted, and since values may be negative, a path cannot be cut short just because its running sum has already reached targetSum.

Order of the answer: list the paths in the order a depth-first search finds them when it visits the left child before the right child, which is the left-to-right order of their leaves in the tree.

Input format: The first line contains the tree in level order as on LeetCode: node values separated by spaces, with null for a missing child. The second line contains targetSum.

Output format: Print each matching path on its own line, with its node values from root to leaf separated by single spaces, in the order described above. If no path matches, print nothing.

## Examples

**Example 1**

```
Input:  root = [5,4,8,11,null,13,4,7,2,null,null,5,1], targetSum = 22
Output: [[5,4,11,2],[5,8,4,5]]
```

There are two paths whose sum equals targetSum: 5 + 4 + 11 + 2 = 22 and 5 + 8 + 4 + 5 = 22. The first path ends at a leaf in the left subtree of the root, so it is printed first.

## Constraints

- `The number of nodes in the tree is in the range [0, 5000]`
- `-1000 <= Node.val <= 1000`
- `-1000 <= targetSum <= 1000`

## Hints

<details><summary>Hint 1</summary>

Use DFS with backtracking, maintaining a shared path list.

</details>

<details><summary>Hint 2</summary>

Track the remaining sum needed incrementally as you descend.

</details>

<details><summary>Hint 3</summary>

Check the condition only at leaf nodes, and save a copy (not a reference) of the path when it matches.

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
5 4 8 11 null 13 4 7 2 null null 5 1
22
```

Expected output:

```
5 4 11 2
5 8 4 5
```

