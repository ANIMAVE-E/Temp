# Lowest Common Ancestor of a Binary Tree

Difficulty: **Beginner** · Level 2 · 8 min read · Tags: tree, recursion, dfs · Category: Binary Tree

> Brute force to optimized: explicit path finding and comparison versus a single combined post-order recursive search.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/lowest-common-ancestor-of-a-binary-tree  
Code editor: https://algorithmxlr8.io/solve-dsa/lowest-common-ancestor-of-a-binary-tree

## 1. Problem Statement

**Problem Summary:** Given the root of a binary tree and two of its nodes p and q, find their lowest common ancestor (LCA), the deepest node that has both p and q as descendants (a node is considered a descendant of itself).

![](../images/lowest-common-ancestor-of-a-binary-tree/1785430640699-656768296.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | root, and target values p, q |
| Output | The deepest node that is an ancestor of both p and q |
| Key Insight | A node where p is found in one subtree and q in the other (or the node itself is p or q) is exactly the LCA |
| Constraints | Up to 10^5 nodes, p and q guaranteed to exist in the tree |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Deepest node that is an ancestor of BOTH targets" | A single post-order recursive search, where a node reports itself as the answer the moment both targets are found on opposite branches beneath it |

---

## 3. Understand the Problem

Searching recursively from the root, a node can determine, from its own subtree search results, whether it is the LCA: if p is found somewhere in its left subtree AND q is found somewhere in its right subtree (or vice versa), this node IS the split point where the two paths diverge, exactly the LCA. If a node equals p or q directly, it can immediately report itself, since it could itself be the LCA (a node is its own ancestor).

> **Analogy: Finding Where Two People's Family Lines Last Overlapped**
> 
> Picture tracing two people's ancestry up a family tree; the lowest common ancestor is the most RECENT shared relative, found by searching down from the top and noticing the exact point where one person's line goes one direction and the other person's line goes the other direction.

![](../images/lowest-common-ancestor-of-a-binary-tree/1785430642448-906395896.png)

*A node where p is found in one subtree and q in the other IS the lowest common ancestor*

---

## 4. Understand with Examples

### Example: tree = [3, 5, 1, 6, 2, 0, 8, null, null, 7, 4]

LCA(5, 1) = 3. LCA(5, 4) = 5 (since 4 is in 5's own subtree, 5 is its own ancestor here).

---

## 5. How Should We Think?

> 💡 **Building the Intuition**
> 
> Observation 1: If the current node is null, or equals p, or equals q, it can be returned directly, since finding p or q itself means this node is a candidate for being (or being on the path to) the LCA.  
>   
> Observation 2: Recursively searching the left and right subtrees for p and q returns whichever of p, q, or a deeper LCA was found in EACH respective side.  
>   
> Observation 3: If BOTH the left search and the right search return a non-null result, it means p and q were found on OPPOSITE sides of the current node, making the current node exactly the LCA.  
>   
> Observation 4: If only ONE side returns a non-null result, that result (whatever it is, whether p, q, or a deeper LCA) should simply be passed further up unchanged, since the LCA must lie somewhere along that side.

This leads to a single post-order recursive search, where each node combines its two subtrees' search results to determine whether it is the LCA, or to pass along whichever single result was found.

---

## 6. Brute Force Solution

Find the explicit root-to-p path and root-to-q path as two separate lists, then compare them to find the last node they have in common.

**python**

```python
def find_path(root, target, path):
    if root is None:
        return False
    path.append(root)
    if root.val == target:
        return True
    if find_path(root.left, target, path) or find_path(root.right, target, path):
        return True
    path.pop()                                            # backtrack if target not found this way
    return False

def lca_brute(root, p, q):
    path_p, path_q = [], []
    find_path(root, p, path_p)
    find_path(root, q, path_q)
    lca = None
    for a, b in zip(path_p, path_q):
        if a is b:
            lca = a                                          # track the last matching node
        else:
            break
    return lca
```

**java**

```java
// Conceptually: find the full root-to-p path and root-to-q path as two
// separate lists (via DFS with backtracking), then compare them
// position by position to find the last matching node. Correct, but
// requires two full path-finding traversals plus extra list storage.
```

### Why the code is written this way

- Explicitly finding both paths and comparing them directly implements the definition of "common ancestor" clearly.
- This requires storing two full paths and a separate comparison step, when a single combined recursive search finds the same answer directly.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(n) for finding both paths.  
> **Space:** O(h) for each path list, O(h) recursion depth.

**Limitation:** a single post-order search finds the LCA directly, without ever constructing explicit path lists.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Define lca(node, p, q) recursively: if node is null, or node's value equals p, or node's value equals q, return node directly. Otherwise, recursively search the left subtree and the right subtree. If BOTH searches return non-null, this node is the LCA, return it. Otherwise, return whichever ONE search returned non-null (or null if neither did).

Use a single post-order recursive search, combining subtree results to detect the LCA directly.

---

## 9. Optimized Solution

### Dry run for LCA(5, 1) in the example tree

| Node | Left search result | Right search result | Action |
|---|---|---|---|
| 3 (root) | finds 5 (p) | finds 1 (q) | BOTH sides non-null: 3 IS the LCA |

**python**

```python
def lowest_common_ancestor(root, p, q):
    if root is None or root.val == p or root.val == q:
        return root
    left = lowest_common_ancestor(root.left, p, q)
    right = lowest_common_ancestor(root.right, p, q)
    if left and right:
        return root                                          # found on OPPOSITE sides: this IS the LCA
    return left if left else right                             # otherwise pass along whichever side found something
```

**java**

```java
public class Main {
    static TreeNode lowestCommonAncestor(TreeNode root, int p, int q) {
        if (root == null || root.val == p || root.val == q) return root;
        TreeNode left = lowestCommonAncestor(root.left, p, q);
        TreeNode right = lowestCommonAncestor(root.right, p, q);
        if (left != null && right != null) return root;              // found on OPPOSITE sides: this IS the LCA
        return left != null ? left : right;                             // otherwise pass along whichever side found something
    }
}
```

**cpp**

```cpp
TreeNode* lowestCommonAncestor(TreeNode* root, int p, int q) {
    if (!root || root->val == p || root->val == q) return root;
    TreeNode* left = lowestCommonAncestor(root->left, p, q);
    TreeNode* right = lowestCommonAncestor(root->right, p, q);
    if (left && right) return root;                                 // found on OPPOSITE sides: this IS the LCA
    return left ? left : right;                                        // otherwise pass along whichever side found something
}
```

### Why This Works

A node is the LCA precisely when p and q are found on DIFFERENT branches beneath it (including the case where the node itself IS one of p or q, and the other target is found somewhere beneath it); the recursive search correctly detects this by checking whether both the left and right subtree searches succeed simultaneously, and otherwise simply forwards whichever single result was found further up the call stack, since the LCA must reside along that same branch.

> **Time and Space Complexity**
> 
> **Time:** O(n), visiting each node once.  
> **Space:** O(h) recursion depth.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Find both paths explicitly, then compare | O(n) | O(h) for two path lists | Correct, but needs extra path storage. |
| Single combined post-order search | O(n) | O(h) recursion depth | The expected, elegant solution. |

---

## 11. Key Takeaways

Lowest Common Ancestor of a Binary Tree is a beautiful example of a single recursive pass doing double duty: searching for targets AND detecting the split point simultaneously.

### Common Mistakes

- Forgetting that a node can be its own ancestor (returning early when the current node equals p or q, without further checking beneath it, is actually correct behavior here, not a bug, since the recursion structure handles it properly).
- Incorrectly returning null when only one side finds a result, instead of correctly forwarding that one non-null result upward.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| One of p or q is an ancestor of the other | The higher one (the ancestor) is correctly returned as the LCA. |
| p and q are on completely different subtrees of the root | The root itself is correctly returned as the LCA. |

### Interview Tips

Explicitly stating "if both subtree searches succeed, this node is the split point, hence the LCA" demonstrates the elegant core insight clearly and quickly.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"find the lowest common ancestor of two nodes in a general binary tree"**, think: a single post-order recursive search combining both subtrees' results.

### Interview Follow-up Questions

- How would this problem change (and simplify) if the tree were specifically a BINARY SEARCH TREE, letting value comparisons guide the search direction directly?

### Pattern Connections

- Lowest Common Ancestor of a Binary Search Tree, a simpler variant exploiting the BST ordering property.

> **Complexity Summary**
> 
> Both approaches cost O(n) time; the combined single-pass search avoids the brute force's extra space for two explicit path lists.

---

## 12. Final Summary

- **Pattern:** a single post-order recursive search combining subtree results to detect a split point.
- **Core Idea:** a node is the LCA when p and q are found on opposite sides beneath it, or when the node itself is one of the targets.
- **Time:** O(n) for both approaches.
- **Space:** O(h) for two explicit paths in the brute force, O(h) recursion depth in the optimized approach.
- **Most Important Observation:** a single combined search can both find targets AND detect the LCA simultaneously.
- **Interview Difficulty:** a classic, elegant medium-level recursive tree problem.
- **One line memory trick:** both sides found something means this node is the split point.

---

# Practice in the code editor

## Problem

Given a binary tree, find the lowest common ancestor (LCA) of two given nodes in the tree.

According to the definition of LCA on Wikipedia: "The lowest common ancestor is defined between two nodes p and q as the lowest node in T that has both p and q as descendants (where we allow a node to be a descendant of itself)."

In other words, the LCA is the deepest node whose subtree contains both p and q. If one of the two nodes is an ancestor of the other, that ancestor itself is the answer. The tree is a general binary tree, not a binary search tree, so the node values give no ordering hints. All node values are unique, so each of p and q identifies exactly one node, and both are guaranteed to be in the tree.

Input format: The first line contains the tree in level order, with values separated by single spaces and the word null standing for a missing child. The second line contains two integers, the values of p and q.

Output format: Print a single integer, the value of the lowest common ancestor node.

## Examples

**Example 1**

```
Input:  root = [3,5,1,6,2,0,8,null,null,7,4], p = 5, q = 1
Output: 3
```

Node 5 is in the left subtree of the root and node 1 is in the right subtree, so the deepest node containing both is the root, 3.
**Example 2**

```
Input:  root = [3,5,1,6,2,0,8,null,null,7,4], p = 5, q = 4
Output: 5
```

Node 4 is a child of node 2, which is a child of node 5. Since a node can be a descendant of itself, node 5 is an ancestor of both and is the LCA.

## Constraints

- `The number of nodes in the tree is in the range [2, 10^5]`
- `-10^9 <= Node.val <= 10^9`
- `All Node.val are unique`
- `p != q`
- `p and q will exist in the tree`

## Hints

<details><summary>Hint 1</summary>

If the current node equals p or q, return it directly.

</details>

<details><summary>Hint 2</summary>

Recursively search left and right subtrees.

</details>

<details><summary>Hint 3</summary>

If both sides find something, the current node is the LCA; otherwise forward whichever side found something.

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
3 5 1 6 2 0 8 null null 7 4
5 1
```

Expected output:

```
3
```

