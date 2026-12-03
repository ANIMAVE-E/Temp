# Trim a Binary Search Tree

Difficulty: **Intermediate** · Level 3 · 8 min read · Tags: binary-search-tree, binary-tree · Category: Bst Ordered Set

> Brute force to optimized: rebuilding a new BST from scratch versus in-place recursive trimming that reuses existing nodes.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/trim-a-binary-search-tree  
Code editor: https://algorithmxlr8.io/solve-dsa/trim-a-binary-search-tree

## 1. Problem Statement

**Problem Summary:** Given the root of a binary search tree and the bounds low and high, trim the tree so that all its values are within [low, high]. Trimming may require changing the root, and the result must still be a valid BST. Return the trimmed tree's root.

![](../images/trim-a-binary-search-tree/1785427593666-645807134.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | root (a BST), low, high |
| Output | The root of the trimmed BST, containing only values in [low,high] |
| Goal | Trim in place, reusing existing nodes, exploiting the BST property to skip entire subtrees |
| Constraints | Up to 10^4 nodes |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "BST" plus "keep only values in a range" | Use BST ordering: if a node is out of range on one side, its entire corresponding subtree can be discarded, and the OTHER side's trimmed result replaces it |
| Result must remain a valid BST | Reattaching a trimmed subtree directly (not rebuilding from scratch) preserves the BST structure automatically |

---

## 3. Understand the Problem

If a node's value is below low, that node and its ENTIRE left subtree are too small and can be discarded; the trimmed result of its right subtree should take this node's place. Symmetrically for a node above high. If a node is within range, both its subtrees are recursively trimmed and reattached.

> **Analogy: Pruning a Family Tree to Only Include a Range of Birth Years**
> 
> Picture pruning a family tree to keep only people born within a certain year range. If an ancestor is too early, everyone descended in that particular branch through them who is EVEN EARLIER can also be discarded, but their later descendants might still qualify and should be reattached in their place.

![](../images/trim-a-binary-search-tree/1785427595455-386181376.png)

*An out-of-range node is replaced by the trimmed result of its relevant single subtree*

---

## 4. Understand with Examples

### Example: root = [1,0,2], low=1, high=2

Result (preorder): 1 null 2 null null. Node 0 is below low=1 and is removed, replaced by nothing (it had no valid right subtree).

---

## 5. How Should We Think?

Before rebuilding a new tree from scratch out of the in-range values, notice that trimming can be done recursively in place: an out-of-range node is simply replaced by the (recursively trimmed) subtree on the side that could still contain valid values.

> 💡 **Building the Intuition**
> 
> Observation 1: If root.val  high, discard the right subtree, using the trimmed LEFT subtree instead.  
>   
> Observation 3: If root.val is within range, recursively trim both children and reattach them directly to this node.  
>   
> Observation 4: This reuses existing nodes throughout, requiring no new node creation, and correctly produces a valid BST since BST ordering is preserved by construction.

This leads to a recursive trim: if out of range on one side, recurse into and return the other side's trimmed result; otherwise, trim both children and reattach them to the current node.

---

## 6. Brute Force Solution

Collect all in-range values via a traversal, then rebuild a brand new BST from scratch by inserting them one at a time.

**python**

```python
def trim_bst_brute(root, low, high):
    values = []
    def collect(node):
        if node:
            collect(node.left)
            if low <= node.val <= high:
                values.append(node.val)
            collect(node.right)
    collect(root)
    new_root = None
    for v in values:
        new_root = insert(new_root, v)          # rebuild from scratch
    return new_root
```

**java**

```java
// Conceptually: collect all in-range values via traversal, then rebuild
// a brand new BST from scratch via repeated insertion. Correct, but
// discards the existing structure entirely instead of reusing it.
```

### Why the code is written this way

- Rebuilding from scratch directly produces a valid BST containing only in-range values.
- It discards the existing tree structure entirely and creates all new nodes, wasting the reusable parts of the original tree.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(n squared) worst case if rebuilding via naive insertion.  
> **Space:** O(n) for new nodes.

**Limitation:** in-place recursive trimming reuses existing nodes and structure, avoiding any new node creation.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Instead of discarding the whole tree, recursively trim in place: an out-of-range node is directly replaced by the trimmed result of its one potentially-valid subtree, while in-range nodes simply get their children replaced by their own trimmed versions.

Recursively: if val  high, return trim(left); otherwise, set left = trim(left), right = trim(right), return this node.

---

## 9. Optimized Solution

### Dry run for root = [1,0,2], low=1, high=2

| Node | Action |
|---|---|
| 1 | in range, trim both children |
| 0 | 0<1, discard, return trim(right)=null |
| 2 | in range, keep |

**python**

```python
def trim_bst(root, low, high):
    if not root:
        return None
    if root.val < low:
        return trim_bst(root.right, low, high)        # discard entire left subtree
    if root.val > high:
        return trim_bst(root.left, low, high)          # discard entire right subtree
    root.left = trim_bst(root.left, low, high)          # trim and reattach in place
    root.right = trim_bst(root.right, low, high)
    return root
```

**java**

```java
public class Main {
    static TreeNode trimBST(TreeNode root, int low, int high) {
        if (root == null) return null;
        if (root.val < low) return trimBST(root.right, low, high);      // discard entire left subtree
        if (root.val > high) return trimBST(root.left, low, high);        // discard entire right subtree
        root.left = trimBST(root.left, low, high);                          // trim and reattach in place
        root.right = trimBST(root.right, low, high);
        return root;
    }
}
```

**cpp**

```cpp
TreeNode* trimBST(TreeNode* root, int low, int high) {
    if (!root) return nullptr;
    if (root->val < low) return trimBST(root->right, low, high);          // discard entire left subtree
    if (root->val > high) return trimBST(root->left, low, high);            // discard entire right subtree
    root->left = trimBST(root->left, low, high);                              // trim and reattach in place
    root->right = trimBST(root->right, low, high);
    return root;
}
```

### Why This Works

The BST property guarantees an out-of-range node's corresponding subtree contains only values even further out of range, so discarding it and using the OTHER side's trimmed result directly correctly reattaches any still-valid values, all while reusing existing nodes and preserving BST ordering.

> **Time and Space Complexity**
> 
> **Time:** O(n).  
> **Space:** O(height) recursion depth, no new nodes.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Rebuild from scratch | O(n squared) worst case | O(n) new nodes |
| In-place recursive trim | O(n) | O(height) extra | The expected, efficient solution. |

---

## 11. Key Takeaways

Trim a Binary Search Tree demonstrates in-place subtree replacement using the BST property, avoiding any need to rebuild the tree from scratch.

### Common Mistakes

- Forgetting to reattach the trimmed subtree back to the parent (root.left = ..., root.right = ...).
- Not returning the correct replacement subtree when the current node itself is out of range.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| The entire tree is outside [low,high] | Returns null. |
| The entire tree is already within [low,high] | Returns the tree unchanged. |

### Interview Tips

Stating "an out-of-range node is simply replaced by its relevant trimmed subtree" clarifies the elegant in-place recursive structure.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"trim a BST to a value range"**, think: an out-of-range node is replaced by the trimmed result of its one relevant subtree.

### Interview Follow-up Questions

- How would you also count how many nodes were removed?

### Pattern Connections

- Range Sum of BST, using the identical subtree-pruning technique for a different goal.

> **Complexity Summary**
> 
> Rebuilding from scratch costs O(n squared) worst case and O(n) new nodes; in-place recursive trimming costs O(n) time and O(height) extra space.

---

## 12. Final Summary

- **Pattern:** in-place recursive subtree replacement using BST ordering.
- **Core Idea:** an out-of-range node is replaced by the trimmed result of its relevant single subtree; in-range nodes get both children trimmed and reattached.
- **Time:** O(n squared) for rebuilding, O(n) for in-place trimming.
- **Space:** O(n) new nodes versus O(height) extra.
- **Most Important Observation:** an out-of-range node's irrelevant subtree can be discarded entirely, reusing the relevant one directly.
- **Interview Difficulty:** an accessible, elegant BST manipulation problem.
- **One line memory trick:** out-of-range node is replaced by its relevant trimmed subtree.

---

# Practice in the code editor

## Problem

Given the root of a binary search tree and the lowest and highest boundaries as low and high, trim the tree so that all its elements lie in [low, high]. Trimming the tree should not change the relative structure of the elements that will remain in the tree (i.e., any node's descendant should remain a descendant). It can be proven that there is a unique answer.

Return the root of the trimmed binary search tree. Note that the root may change depending on the given bounds.

A node is removed when its value is smaller than low or larger than high. If node.val  high, every value in its right subtree is also too large, so the node is replaced by its trimmed left subtree.

Input format: the first line contains n, the number of tokens in the level order list. The second line contains the tree in level order as n tokens separated by single spaces, where null marks a missing child. The third line contains two integers low and high separated by a space.

Output format: print the trimmed tree in preorder (node, then its left subtree, then its right subtree) as tokens separated by single spaces, writing null for every missing child, including both missing children of a leaf.

## Examples

**Example 1**

```
Input:  root = [1,0,2], low = 1, high = 2
Output: [1,null,2,null,null]
```

Node 0 is smaller than low = 1, so it is removed. Node 1 is left with no left child and keeps 2 as its right child (LeetCode shows this tree as [1,null,2]). In preorder with null markers this is 1, null (the missing left child of 1), 2, null, null (the two missing children of 2).

## Constraints

- `The number of nodes in the tree is in the range [1, 10^4]`
- `0 <= Node.val <= 10^4`
- `The value of each node in the tree is unique`
- `root is guaranteed to be a valid binary search tree`
- `0 <= low <= high <= 10^4`

## Hints

<details><summary>Hint 1</summary>

If val < low, recurse into and return the trimmed right subtree.

</details>

<details><summary>Hint 2</summary>

If val > high, recurse into and return the trimmed left subtree.

</details>

<details><summary>Hint 3</summary>

Otherwise, trim both children and reattach them.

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
3
1 0 2
1 2
```

Expected output:

```
1 null 2 null null
```

