# Invert Binary Tree

Difficulty: **Beginner** · Level 1 · 7 min read · Tags: tree, recursion, dfs · Category: Binary Tree

> Brute force to optimized: collecting nodes then swapping separately versus a single recursive invert-and-swap pass.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/invert-binary-tree  
Code editor: https://algorithmxlr8.io/solve-dsa/invert-binary-tree

## 1. Problem Statement

**Problem Summary:** Given the root of a binary tree, invert the tree (swap every node's left and right children, recursively throughout) and return its root.

![](../images/invert-binary-tree/1785430097169-361881929.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | root of a binary tree |
| Output | The same tree, mirrored: every node's children swapped |
| Goal | Recursively invert each subtree, then swap the two inverted subtrees onto the current node |
| Constraints | Up to 100 nodes |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Swap every node's children throughout the tree" | A recursive post-order (or any order) traversal that inverts children first, then swaps them onto the parent |

---

## 3. Understand the Problem

Inverting a tree means recursively inverting the left and right subtrees, then swapping which side they attach to on the current node. A leaf node (or empty node) is unaffected, since it has no children to swap.

> **Analogy: Flipping a Family Tree Left to Right**
> 
> Picture a family tree chart, flipped left-to-right like a mirror image: every branching point has its left and right branches swapped, all the way down.

![](../images/invert-binary-tree/1785430098904-366659393.png)

*Invert both subtrees first, then swap them onto the current node*

---

## 4. Understand with Examples

### Example: tree = [4, 2, 7, 1, 3, 6, 9]

Inverted preorder: 4 7 9 null null 6 null null 2 3 null null 1 null null.

### Example: tree = [2, 1, 3]

Inverted preorder: 2 3 null null 1 null null.

---

## 5. How Should We Think?

> 💡 **Building the Intuition**
> 
> Observation 1: An empty tree inverts to itself (still empty).  
>   
> Observation 2: Inverting a node means the left subtree and right subtree must each be inverted individually, THEN attached to the OPPOSITE side of the current node.  
>   
> Observation 3: This recursive definition applies uniformly at every level, so a single recursive function handles the entire tree.

This leads to a direct recursive function: invert both children first, then swap them onto the current node.

---

## 6. Brute Force Solution

Conceptually, collect all nodes via any traversal first, then make a separate pass swapping each node's children.

**python**

```python
def invert_tree_brute(root):
    if root is None:
        return None
    nodes = []
    def collect(node):
        if node:
            nodes.append(node)
            collect(node.left)
            collect(node.right)
    collect(root)
    for node in nodes:
        node.left, node.right = node.right, node.left      # swap in a SEPARATE pass
    return root
```

**java**

```java
// Conceptually: collect all nodes into a list via any traversal, then
// make a separate pass swapping each node's left and right children.
// Correct, but the extra list is unnecessary bookkeeping.
```

### Why the code is written this way

- Collecting nodes first, then swapping in a second pass, implements the definition in two clearly separated steps.
- This uses unnecessary O(n) extra space for the node list, when a single recursive pass achieves the same result directly.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(n).** ****Space:** O(n) for the node list.

**Limitation:** a single recursive function inverting and swapping in one pass avoids the extra node list entirely.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Define invert(node) recursively: if node is null, return null. Otherwise, recursively invert the left subtree and the right subtree, then assign the ORIGINAL left child slot to hold the inverted RIGHT subtree, and the original right child slot to hold the inverted LEFT subtree. Return the node itself.

Use a single recursive pass: invert both children, then swap them directly onto the current node.

---

## 9. Optimized Solution

### Dry run for root = 4, left = 2, right = 7

| Step | Action |
|---|---|
| Recursively invert subtree rooted at 2 | Swaps 2's children (1 and 3) |
| Recursively invert subtree rooted at 7 | Swaps 7's children (6 and 9) |
| Swap onto root 4 | Left becomes the inverted 7-subtree, right becomes the inverted 2-subtree |

**python**

```python
def invert_tree(root):
    if root is None:
        return None
    left = invert_tree(root.left)                       # invert left subtree first
    right = invert_tree(root.right)                      # invert right subtree first
    root.left, root.right = right, left                  # swap them onto this node
    return root
```

**java**

```java
public class Main {
    static TreeNode invertTree(TreeNode root) {
        if (root == null) return null;
        TreeNode left = invertTree(root.left);              // invert left subtree first
        TreeNode right = invertTree(root.right);             // invert right subtree first
        root.left = right;                                       // swap them onto this node
        root.right = left;
        return root;
    }
}
```

**cpp**

```cpp
TreeNode* invertTree(TreeNode* root) {
    if (!root) return nullptr;
    TreeNode* left = invertTree(root->left);               // invert left subtree first
    TreeNode* right = invertTree(root->right);              // invert right subtree first
    root->left = right;                                        // swap them onto this node
    root->right = left;
    return root;
}
```

### Why This Works

Since inverting a subtree is fully self-contained (it only rearranges nodes within that subtree), recursively inverting both children first and then swapping their positions on the parent correctly produces the mirror image at every level, all the way up to the root, in one single pass.

> **Time and Space Complexity**
> 
> **Time:** O(n).  
> **Space:** O(h) recursion depth.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Collect nodes, then swap separately | O(n) | O(n) for the node list | Correct, but unnecessary extra space. |
| Single recursive invert-and-swap pass | O(n) | O(h) recursion depth | The expected, clean solution. |

---

## 11. Key Takeaways

Invert Binary Tree is a canonical, minimal recursive tree problem: recurse on children, then combine (swap) their results onto the parent.

### Common Mistakes

- Swapping the children BEFORE recursing into them (using the wrong, already-swapped children in the recursive calls).
- Forgetting the base case for a null node.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| Empty tree | Returns null unchanged. |
| Single node tree | Returns the same single node unchanged (no children to swap). |

### Interview Tips

Explicitly stating "invert each subtree first, then swap their positions on the parent" clarifies the exact order of operations needed.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"mirror a binary tree"**, think: recursively invert children, then swap them onto the current node.

### Interview Follow-up Questions

- How would you invert the tree iteratively using a queue or stack instead of recursion?

### Pattern Connections

- Symmetric Tree, which compares a tree against its own mirror image using a very similar recursive structure.

> **Complexity Summary**
> 
> Both approaches visit every node once, O(n); the direct recursive swap avoids the brute force's extra O(n) space for a node list.

---

## 12. Final Summary

- **Pattern:** recurse on children, then combine (swap) their results onto the parent.
- **Core Idea:** invert both subtrees first, then swap their positions on the current node.
- **Time:** O(n) for both approaches.
- **Space:** O(n) for the brute force's node list, O(h) recursion depth for the direct approach.
- **Most Important Observation:** recursing before swapping (not after) uses the correctly inverted subtrees.
- **Interview Difficulty:** a classic, easy recursive tree problem.
- **One line memory trick:** invert both sides, then swap them.

---

# Practice in the code editor

## Problem

Given the root of a binary tree, invert the tree, and return its root.

Inverting a binary tree means producing its mirror image: for every node, its left subtree and its right subtree are swapped. The swap is applied to every node in the tree, not only the root, so the whole tree is mirrored. Node values do not change.

Input format: one line containing the tree in level order, values separated by spaces, with null for a missing child.

Output format: print the inverted tree in preorder (node, then its left subtree, then its right subtree) on one line, values separated by single spaces, writing null for every missing child, including the missing children of leaves.

## Examples

**Example 1**

```
Input:  root = [4,2,7,1,3,6,9]
Output: 4 7 9 null null 6 null null 2 3 null null 1 null null
```

After inverting, the root 4 has left child 7 (with children 9 and 6) and right child 2 (with children 3 and 1), which is [4,7,2,9,6,3,1] in level order. In preorder with null for missing children this prints 4 7 9 null null 6 null null 2 3 null null 1 null null.
**Example 2**

```
Input:  root = [2,1,3]
Output: 2 3 null null 1 null null
```

The children of 2 are swapped, so the left child is 3 and the right child is 1.

## Constraints

- `The number of nodes in the tree is in the range [0, 100]`
- `-100 <= Node.val <= 100`

## Hints

<details><summary>Hint 1</summary>

An empty tree inverts to itself.

</details>

<details><summary>Hint 2</summary>

Recursively invert both children first.

</details>

<details><summary>Hint 3</summary>

Then swap the two inverted subtrees onto the current node.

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
4 2 7 1 3 6 9
```

Expected output:

```
4 7 9 null null 6 null null 2 3 null null 1 null null
```

