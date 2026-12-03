# Search in a Binary Search Tree

Difficulty: **Beginner** · Level 4 · 7 min read · Tags: binary-search-tree, binary-tree · Category: Bst Ordered Set

> Brute force to optimized: generic both-subtree traversal versus exploiting BST ordering to discard one subtree per comparison.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/search-in-a-binary-search-tree  
Code editor: https://algorithmxlr8.io/solve-dsa/search-in-a-binary-search-tree

## 1. Problem Statement

**Problem Summary:** Given the root of a binary search tree (BST) and an integer val, find the node in the BST whose value equals val, and return the subtree rooted at that node. If no such node exists, return null.

![](../images/search-in-a-binary-search-tree/1785427072617-916946649.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | root (a BST), val (target value) |
| Output | The subtree rooted at the node with value val, or null |
| Goal | Exploit the BST ordering property to search in O(height) instead of O(n) |
| Constraints | Up to 5000 nodes, all values distinct |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Binary SEARCH tree" explicitly named | The left subtree holds smaller values, the right subtree holds larger values, enabling a binary-search-like traversal |
| A single target value to locate | Compare val to the current node and go left or right accordingly, discarding the other half of the tree |

---

## 3. Understand the Problem

In a BST, every node's left subtree contains only smaller values, and its right subtree only larger values. This means at any node, comparing val to that node's value immediately tells you which subtree (if any) could possibly contain val, letting you discard the other subtree entirely.

> **Analogy: Searching a Filing Cabinet Sorted by Number**
> 
> Picture a filing cabinet where folders are arranged so anything to the left of a divider is numbered lower, and anything to the right is numbered higher, at every level of organization. Looking for a specific number, you only ever need to check one side at each level, never both.

![](../images/search-in-a-binary-search-tree/1785427074350-125289903.png)

*At each node, compare val to decide whether to search left, right, or stop*

---

## 4. Understand with Examples

### Example: root = [4,2,7,1,3], val = 2

Result subtree (preorder): 2 1 null null 3 null null, the subtree rooted at the node with value 2.

---

## 5. How Should We Think?

Before checking every node with a generic traversal, notice the BST property means each comparison at a node eliminates an entire subtree from consideration, exactly like binary search on a sorted array.

> 💡 **Building the Intuition**
> 
> Observation 1: If val equals the current node's value, that node (and its subtree) is the answer.  
>   
> Observation 2: If val is less than the current node's value, the BST property guarantees it can only exist (if at all) in the LEFT subtree.  
>   
> Observation 3: Symmetrically, if val is greater, only the RIGHT subtree needs checking.  
>   
> Observation 4: Repeating this at each level discards half the remaining tree (on average, for a balanced tree) every step, giving O(height) time instead of O(n).

This leads to a loop (or simple recursion): compare val to the current node, move left or right accordingly, stopping when found or when reaching null.

---

## 6. Brute Force Solution

Traverse every node of the tree (e.g., via any standard traversal), checking each for a match, ignoring the BST ordering entirely.

**python**

```python
def search_bst_brute(root, val):
    if root is None:
        return None
    if root.val == val:
        return root
    left = search_bst_brute(root.left, val)                # check EVERY node, both subtrees
    if left:
        return left
    return search_bst_brute(root.right, val)
```

**java**

```java
public class Main {
    static TreeNode searchBSTBrute(TreeNode root, int val) {
        if (root == null) return null;
        if (root.val == val) return root;
        TreeNode left = searchBSTBrute(root.left, val);          // check EVERY node, both subtrees
        if (left != null) return left;
        return searchBSTBrute(root.right, val);
    }
}
```

**cpp**

```cpp
TreeNode* searchBSTBrute(TreeNode* root, int val) {
    if (!root) return nullptr;
    if (root->val == val) return root;
    TreeNode* left = searchBSTBrute(root->left, val);            // check EVERY node, both subtrees
    if (left) return left;
    return searchBSTBrute(root->right, val);
}
```

### Why the code is written this way

- Checking both subtrees at every node correctly finds the target regardless of tree structure.
- It completely ignores the BST ordering property, costing O(n) instead of O(height).

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(n).  
> **Space:** O(height) recursion depth.

**Limitation:** the BST property lets each comparison discard an entire subtree, achieving O(height) instead of O(n).

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Since the left subtree only ever holds smaller values and the right only larger, comparing val to the current node directly determines which single subtree to descend into, never both.  
>   
> This can be implemented iteratively (a simple loop) or recursively, following left or right based on the comparison until val is found or a null is reached.

Compare val to the current node; move left if smaller, right if larger, return the node if equal, or null if a leaf's child is reached without a match.

---

## 9. Optimized Solution

### Dry run for root = [4,2,7,1,3], val = 2

| Node | Comparison | Action |
|---|---|---|
| 4 | 2<4 | go left |
| 2 | 2==2 | found, return subtree |

**python**

```python
def search_bst(root, val):
    while root and root.val != val:
        root = root.left if val < root.val else root.right       # discard the other subtree
    return root
```

**java**

```java
public class Main {
    static TreeNode searchBST(TreeNode root, int val) {
        while (root != null && root.val != val) {
            root = val < root.val ? root.left : root.right;        // discard the other subtree
        }
        return root;
    }
}
```

**cpp**

```cpp
TreeNode* searchBST(TreeNode* root, int val) {
    while (root && root->val != val) {
        root = val < root->val ? root->left : root->right;         // discard the other subtree
    }
    return root;
}
```

### Why This Works

The BST invariant guarantees val can only exist in the direction the comparison points, so discarding the other subtree at every step never loses the target if it exists, while halving (on average) the remaining search space.

> **Time and Space Complexity**
> 
> **Time:** O(height), O(log n) for a balanced tree, O(n) worst case for a skewed one.  
> **Space:** O(1) for the iterative version.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Traverse both subtrees always | O(n) | O(height) | Correct, but ignores the BST property. |
| Follow BST ordering, one direction | O(height) | O(1) iterative | The expected, efficient solution. |

---

## 11. Key Takeaways

Search in a Binary Search Tree is the foundational BST operation: exploit sorted-subtree structure to search in O(height) instead of O(n).

### Common Mistakes

- Checking both subtrees like a generic binary tree, ignoring the BST ordering entirely.
- Forgetting the return-null case when val does not exist anywhere in the tree.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| val equals the root's value | Returns the whole tree immediately. |
| val does not exist in the tree | Returns null. |

### Interview Tips

Stating "BST property lets us discard a whole subtree per comparison" up front shows the core insight clearly.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"binary SEARCH tree, find a value"**, think: compare and discard one subtree at each step, just like binary search.

### Interview Follow-up Questions

- How would you insert a new value into the BST using the same traversal logic?
- How would you adapt this for a self-balancing BST?

### Pattern Connections

- Insert into a Binary Search Tree, Delete Node in a BST, all using this same directional traversal.

> **Complexity Summary**
> 
> The generic traversal costs O(n); the BST-aware search costs O(height), both O(1) to O(height) space.

---

## 12. Final Summary

- **Pattern:** exploit BST ordering to discard one subtree per comparison.
- **Core Idea:** go left if val is smaller, right if larger, stop when found or null.
- **Time:** O(n) for generic traversal, O(height) for BST-aware search.
- **Space:** O(height) versus O(1).
- **Most Important Observation:** BST structure guarantees the target can only be in one direction at each node.
- **Interview Difficulty:** a foundational, accessible BST operation.
- **One line memory trick:** smaller goes left, larger goes right, repeat.

---

# Practice in the code editor

## Problem

You are given the root of a binary search tree (BST) and an integer val.

Find the node in the BST that the node's value equals val and return the subtree rooted with that node. If such a node does not exist, return null.

In a BST every value in a node's left subtree is smaller than the node's value and every value in its right subtree is larger, so you can walk down from the root: go left when val is smaller than the current value, right when it is larger, and stop when they are equal or you reach a missing child. The returned subtree is the found node together with all of its descendants.

Output differs from LeetCode: instead of printing the subtree in level order, this judge prints it in preorder with null markers. Preorder means: print the node's value, then the preorder of its left subtree, then the preorder of its right subtree, and every missing child is printed as null. For example a leaf with value 5 is printed as 5 null null.

Input format: the first line contains an integer n, the number of tokens in the level order list. The second line contains the n tokens of the tree in level order, separated by spaces, with null for a missing child. The third line contains val.

Output format: print the preorder serialization of the found subtree on one line, tokens separated by single spaces. If no node has value val, print null.

## Examples

**Example 1**

```
Input:  root = [4,2,7,1,3], val = 2
Output: 2 1 null null 3 null null
```

Starting at 4, val = 2 is smaller so go left to 2, which matches. The subtree is 2 with left child 1 and right child 3. In preorder with null markers: 2, then 1 with its two missing children (null null), then 3 with its two missing children (null null).

## Constraints

- `The number of nodes in the tree is in the range [1, 5000]`
- `1 <= Node.val <= 10^7`
- `root is a binary search tree`
- `1 <= val <= 10^7`

## Hints

<details><summary>Hint 1</summary>

Compare val to the current node.

</details>

<details><summary>Hint 2</summary>

Go left if val is smaller, right if larger.

</details>

<details><summary>Hint 3</summary>

Stop when found or when reaching null.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    // Write your solution here.
    // Read the level-order tree and val; print the result subtree in preorder.

    return 0;
}

```

**java**

```java
public class Main {
    public static void main(String[] args) {
        // Write your solution here.
        // Read the level-order tree and val; print the result subtree in preorder.
    }
}

```

**python**

```python
def main():
    pass
    # Write your solution here.
    # Read the level-order tree and val; print the result subtree in preorder.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
// Write your solution here.
// Read the level-order tree and val; print the result subtree in preorder.

```

## Sample test cases

**Test 1**

Input:

```
5
4 2 7 1 3
2
```

Expected output:

```
2 1 null null 3 null null
```

