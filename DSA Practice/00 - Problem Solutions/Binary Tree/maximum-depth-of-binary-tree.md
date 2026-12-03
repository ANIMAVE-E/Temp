# Maximum Depth of Binary Tree

Difficulty: **Beginner** · Level 1 · 7 min read · Tags: tree, recursion, dfs · Category: Binary Tree

> Brute force to optimized: enumerating every root-to-leaf path explicitly versus a direct recursive depth formula.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/maximum-depth-of-binary-tree  
Code editor: https://algorithmxlr8.io/solve-dsa/maximum-depth-of-binary-tree

## 1. Problem Statement

**Problem Summary:** Given the root of a binary tree, return its maximum depth, the number of nodes along the longest path from the root down to the farthest leaf node.

![](../images/maximum-depth-of-binary-tree/1785430021492-58527315.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | root of a binary tree |
| Output | The maximum depth (longest root-to-leaf node count) |
| Goal | Compute depth recursively, combining each node's children's depths |
| Constraints | Up to 10^4 nodes |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Longest path from root to a leaf" | A recursive post-order computation: a node's depth depends on its children's depths, computed first |

---

## 3. Understand the Problem

The depth of a node is 1 plus the larger of its left and right subtree depths; an empty tree has depth 0. This recursive definition bottoms out at leaf nodes (depth 1, since both children are empty with depth 0).

> **Analogy: Measuring the Tallest Branch of a Tree**
> 
> Picture measuring a tree's height by asking each branch how tall it is, then reporting one more than the tallest branch found, all the way down to individual twigs.

![](../images/maximum-depth-of-binary-tree/1785430023189-427340365.png)

*depth(node) = 1 + max(depth(left), depth(right))*

---

## 4. Understand with Examples

### Example: tree = [3, 9, 20, , , 15, 7]

Maximum depth = 3 (root, then 9 or 20, then 15/7 under 20).

### Example: tree = [1, , 2]

Maximum depth = 2.

---

## 5. How Should We Think?

> 💡 **Building the Intuition**
> 
> Observation 1: An empty tree has depth 0.  
>   
> Observation 2: A node's depth is 1 (itself) plus the LARGER of its two children's depths, since the longest path through this node follows whichever subtree is deeper.  
>   
> Observation 3: Computing each child's depth recursively, bottom-up, naturally combines into the answer at the root.

This leads to a simple recursive function: depth(node) = 0 if node is null, else 1 + max(depth(left), depth(right)).

---

## 6. Brute Force Solution

Conceptually, enumerate every root-to-leaf path explicitly and track the longest one found.

**python**

```python
def max_depth_brute(root):
    if root is None:
        return 0
    paths = []
    def dfs(node, length):
        if node is None:
            return
        if node.left is None and node.right is None:
            paths.append(length)                       # record every complete path length
            return
        dfs(node.left, length + 1)
        dfs(node.right, length + 1)
    dfs(root, 1)
    return max(paths) if paths else 0
```

**java**

```java
// Conceptually: enumerate every root-to-leaf path explicitly into a
// list of lengths, then take the maximum. Correct, but does unnecessary
// bookkeeping compared to a direct recursive depth computation.
```

### Why the code is written this way

- Recording every path length directly implements the definition.
- This does unnecessary bookkeeping (storing every path length) when a direct recursive formula computes the same answer without an auxiliary list.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(n) nodes visited.  
> **Space:** O(n) for storing path lengths, plus recursion depth.

**Limitation:** the direct recursive formula avoids storing every path length, computing the answer with O(1) extra state per call.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Define depth(node) recursively: base case, an empty node has depth 0. Otherwise, recursively compute the left and right subtree depths, and return 1 plus the larger of the two. This directly computes the answer at the root without ever materializing individual paths.

Use a direct recursive post-order depth computation, combining each node's two children's depths.

---

## 9. Optimized Solution

### Dry run for [3,9,20,null,null,15,7]

| Node | Depth |
|---|---|
| 9 (leaf) | 1 |
| 15 (leaf) | 1 |
| 7 (leaf) | 1 |
| 20 | 1 + max(1,1) = 2 |
| 3 (root) | 1 + max(1,2) = 3 |

**python**

```python
def max_depth(root):
    if root is None:
        return 0
    return 1 + max(max_depth(root.left), max_depth(root.right))    # combine children's depths
```

**java**

```java
public class Main {
    static int maxDepth(TreeNode root) {
        if (root == null) return 0;
        return 1 + Math.max(maxDepth(root.left), maxDepth(root.right));   // combine children's depths
    }
}
```

**cpp**

```cpp
int maxDepth(TreeNode* root) {
    if (!root) return 0;
    return 1 + max(maxDepth(root->left), maxDepth(root->right));      // combine children's depths
}
```

### Why This Works

Every node's depth is fully determined by its two children's depths, computed first (post-order), so the recursion correctly bubbles up the deepest path's length all the way to the root, without ever needing to track individual paths explicitly.

> **Time and Space Complexity**
> 
> **Time:** O(n).  
> **Space:** O(h) recursion depth, where h is the tree's height (up to O(n) for a skewed tree).

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Enumerate every path explicitly | O(n) | O(n) for path storage | Correct, but unnecessary bookkeeping. |
| Direct recursive depth formula | O(n) | O(h) recursion depth | The expected, clean solution. |

---

## 11. Key Takeaways

Maximum Depth of Binary Tree is the foundational recursive tree problem: combine children's results into the parent's answer.

### Common Mistakes

- Forgetting the base case for an empty tree (depth 0).
- Off-by-one errors, forgetting the "plus 1" for the current node itself.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| Empty tree (root is null) | Depth is 0. |
| A single node tree | Depth is 1. |

### Interview Tips

Explicitly stating "depth of a node is 1 plus the max of its children's depths" shows the recursive structure clearly, and generalizes to many other tree problems.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"find the longest root-to-leaf path"**, think: a direct post-order recursive depth combination.

### Interview Follow-up Questions

- How would you compute this iteratively using a level-order (BFS) traversal instead of recursion?

### Pattern Connections

- Diameter of Binary Tree and Balanced Binary Tree, both build on this same depth recursion.

> **Complexity Summary**
> 
> Both approaches visit every node once, O(n); the direct recursive formula avoids the extra O(n) space for storing individual paths.

---

## 12. Final Summary

- **Pattern:** post-order recursion, combining children's results into the parent's answer.
- **Core Idea:** depth(node) = 1 + max(depth(left), depth(right)), with depth(null) = 0.
- **Time:** O(n) for both approaches.
- **Space:** O(n) for the brute force's path storage, O(h) recursion depth for the direct formula.
- **Most Important Observation:** a tree's depth is fully determined by combining its children's already-computed depths.
- **Interview Difficulty:** a foundational, easy recursive tree problem.
- **One line memory trick:** 1 plus the deeper child.

---

# Practice in the code editor

## Problem

Given the root of a binary tree, return its maximum depth.

A binary tree's maximum depth is the number of nodes along the longest path from the root node down to the farthest leaf node.

A leaf is a node with no children. The depth counts nodes, not edges, so a tree that has only a root has depth 1, and an empty tree has depth 0. The longest path may go through left children, right children or any mix of them.

Input format: A single line containing the tree in level order, with values separated by single spaces and the word null standing for a missing child.

Output format: Print a single integer, the maximum depth of the tree.

## Examples

**Example 1**

```
Input:  root = [3,9,20,null,null,15,7]
Output: 3
```

The longest root to leaf paths are 3 -> 20 -> 15 and 3 -> 20 -> 7, each with 3 nodes.
**Example 2**

```
Input:  root = [1,null,2]
Output: 2
```

The root 1 has only a right child 2, so the longest path 1 -> 2 has 2 nodes.

## Constraints

- `The number of nodes in the tree is in the range [0, 10^4]`
- `-100 <= Node.val <= 100`

## Hints

<details><summary>Hint 1</summary>

An empty tree has depth 0.

</details>

<details><summary>Hint 2</summary>

A node's depth is 1 plus the larger of its two children's depths.

</details>

<details><summary>Hint 3</summary>

Compute recursively, post-order.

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
3
```

