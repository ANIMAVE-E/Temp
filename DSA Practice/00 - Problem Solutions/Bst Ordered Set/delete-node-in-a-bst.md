# Delete Node in a BST

Difficulty: **Intermediate** · Level 3 · 9 min read · Tags: binary-search-tree, binary-tree · Category: Bst Ordered Set

> Brute force to optimized: rebuilding a new BST from scratch versus in-place deletion using the in-order successor for the two-children case.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/delete-node-in-a-bst  
Code editor: https://algorithmxlr8.io/solve-dsa/delete-node-in-a-bst

## 1. Problem Statement

**Problem Summary:** Given the root of a BST and a key, delete the node with that value from the tree, and return the root of the resulting BST (which must remain a valid BST). If the key does not exist, return the tree unchanged.

![](../images/delete-node-in-a-bst/1785427675268-194604005.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | root (a BST), key (value to delete) |
| Output | The BST with that node removed, still valid |
| Goal | Handle three deletion cases (no children, one child, two children) in place |
| Constraints | Up to 10^4 nodes |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Delete a node from a BST, keep it valid" | Three distinct cases based on the node's number of children, with the hardest case (two children) resolved via the in-order successor |
| A node with two children needs a replacement that preserves BST ordering | The in-order successor (smallest value in the right subtree) is always a safe, order-preserving replacement |

---

## 3. Understand the Problem

Deleting a node with no children or one child is straightforward: simply replace it with its (possibly null) child. Deleting a node with TWO children is trickier: replacing its value with its in-order successor (the smallest value in its right subtree) preserves BST ordering, and then that successor (which has at most one child, since it is the leftmost node in a subtree) can be removed from its original position using the simpler cases.

> **Analogy: Removing a Manager from an Org Chart Without Breaking Reporting Lines**
> 
> Picture removing a manager from an org chart while keeping the reporting structure valid. If they have no or one direct report, that report (or nobody) simply takes their place. If they have two, the most natural replacement is the person who would come right after them in a specific ordering (their closest subordinate), promoted into their spot, with that subordinate's own original spot then filled in simply.

![](../images/delete-node-in-a-bst/1785427677075-132911575.png)

*Three cases: no children, one child (replace directly), two children (replace with in-order successor, then delete it)*

---

## 4. Understand with Examples

### Example: root = [5,3,6,2,4,,7], key = 3

Result (preorder): 5 4 2 null null null 6 null 7 null null. Node 3 has two children (2 and 4); its in-order successor is 4, which replaces it, and the original 4 is then removed.

---

## 5. How Should We Think?

Before rebuilding the tree from scratch, notice that deletion can be handled entirely in place: search for the node using BST ordering, then handle its removal based on how many children it has, using the in-order successor trick for the two-children case.

> 💡 **Building the Intuition**
> 
> Observation 1: Standard BST search (comparing key to the current node, going left or right) locates the node to delete in O(height).  
>   
> Observation 2: If the found node has no left child, its right child (possibly null) directly replaces it.  
>   
> Observation 3: If it has no right child, its left child directly replaces it.  
>   
> Observation 4: If it has BOTH children, its value is overwritten with its in-order successor's value (found by going right once, then left as far as possible), and that successor is then removed from its original position (which is guaranteed to have at most one child, since it is the leftmost node in its subtree, simplifying that removal to one of the earlier cases).

This leads to a recursive search-and-delete: find the node, then handle removal based on its children count, using the in-order successor for the two-children case.

---

## 6. Brute Force Solution

Collect all values except the key via a traversal, then rebuild a brand new BST from scratch by inserting them one at a time.

**python**

```python
def delete_node_brute(root, key):
    values = []
    def collect(node):
        if node:
            collect(node.left)
            if node.val != key:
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
// Conceptually: collect all values except the key via traversal, then
// rebuild a brand new BST from scratch via repeated insertion. Correct,
// but discards the existing structure entirely instead of reusing it.
```

### Why the code is written this way

- Rebuilding from scratch directly produces a valid BST without the key.
- It discards the existing structure entirely, wasting nodes that could otherwise be reused.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(n squared) worst case via naive insertion.  
> **Space:** O(n) for new nodes.

**Limitation:** in-place deletion, handling the three cases directly, avoids rebuilding the tree and any new node allocation for unaffected parts.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Search for the target node using BST ordering. Once found: no left child means replace with the right child; no right child means replace with the left child; both children present means overwrite the value with the in-order successor and recursively delete that successor from the right subtree (where it is guaranteed to have at most one child).

Recursively search for key; upon finding it, handle 0, 1, or 2 children as described, reattaching results as you unwind the recursion.

---

## 9. Optimized Solution

### Dry run for root = [5,3,6,2,4,,7], key = 3

| Step | Action |
|---|---|
| Find node 3 | has two children (2,4) |
| Find in-order successor | 4 (leftmost of right subtree) |
| Overwrite value | node becomes 4 |
| Delete original 4 from right subtree | it had no children, simply removed |

**python**

```python
def delete_node(root, key):
    if not root:
        return None
    if key < root.val:
        root.left = delete_node(root.left, key)
    elif key > root.val:
        root.right = delete_node(root.right, key)
    else:
        if not root.left:
            return root.right                              # 0 or 1 child (right)
        if not root.right:
            return root.left                                # 1 child (left)
        successor = root.right
        while successor.left:                                 # find in-order successor
            successor = successor.left
        root.val = successor.val                                # overwrite value
        root.right = delete_node(root.right, successor.val)      # remove the successor's original spot
    return root
```

**java**

```java
public class Main {
    static TreeNode deleteNode(TreeNode root, int key) {
        if (root == null) return null;
        if (key < root.val) root.left = deleteNode(root.left, key);
        else if (key > root.val) root.right = deleteNode(root.right, key);
        else {
            if (root.left == null) return root.right;                    // 0 or 1 child (right)
            if (root.right == null) return root.left;                      // 1 child (left)
            TreeNode successor = root.right;
            while (successor.left != null) successor = successor.left;      // find in-order successor
            root.val = successor.val;                                          // overwrite value
            root.right = deleteNode(root.right, successor.val);                 // remove successor's original spot
        }
        return root;
    }
}
```

**cpp**

```cpp
TreeNode* deleteNode(TreeNode* root, int key) {
    if (!root) return nullptr;
    if (key < root->val) root->left = deleteNode(root->left, key);
    else if (key > root->val) root->right = deleteNode(root->right, key);
    else {
        if (!root->left) return root->right;                                   // 0 or 1 child (right)
        if (!root->right) return root->left;                                     // 1 child (left)
        TreeNode* successor = root->right;
        while (successor->left) successor = successor->left;                       // find in-order successor
        root->val = successor->val;                                                  // overwrite value
        root->right = deleteNode(root->right, successor->val);                        // remove successor's original spot
    }
    return root;
}
```

### Why This Works

Replacing a two-children node's value with its in-order successor (the smallest value strictly greater than it) preserves BST ordering exactly, since the successor is guaranteed larger than everything in the left subtree and smaller than everything remaining in the right subtree. Since the successor is the leftmost node of the right subtree, it has no left child, making its own removal simplify to the easy 0-or-1-child case.

> **Time and Space Complexity**
> 
> **Time:** O(height).  
> **Space:** O(height) recursion depth.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Rebuild from scratch | O(n squared) worst case | O(n) new nodes |
| In-place deletion with successor swap | O(height) | O(height) extra | The expected, efficient solution. |

---

## 11. Key Takeaways

Delete Node in a BST is the canonical BST deletion problem, requiring careful handling of the two-children case via the in-order successor.

### Common Mistakes

- Forgetting that the successor could have a right child that needs to be preserved when it is removed from its original spot.
- Using the in-order PREDECESSOR instead of successor without consistent handling (either works, but must be applied correctly).

### Edge Cases

| Case | Expected Behavior |
|---|---|
| Deleting the root itself | Handled the same way as any other node, since the function returns the new subtree root. |
| key does not exist in the tree | Returns the tree unchanged. |

### Interview Tips

Explaining the three cases clearly, especially why the in-order successor is a safe replacement preserving BST ordering, is essential to demonstrate full understanding.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"delete from a BST, keep it valid"**, think: 0/1 child replace directly, 2 children swap with in-order successor then delete it.

### Interview Follow-up Questions

- How would using the in-order PREDECESSOR instead change the implementation?

### Pattern Connections

- Insert into a Binary Search Tree, the complementary insertion operation.

> **Complexity Summary**
> 
> Rebuilding from scratch costs O(n squared) worst case; in-place deletion costs O(height) time and space, the standard efficient solution.

---

## 12. Final Summary

- **Pattern:** in-place BST deletion, handling three cases by children count.
- **Core Idea:** 0/1 child replaces directly; 2 children overwrite value with in-order successor, then delete the successor from its original spot.
- **Time:** O(n squared) for rebuilding, O(height) for in-place deletion.
- **Space:** O(n) new nodes versus O(height) extra.
- **Most Important Observation:** the in-order successor always safely preserves BST ordering when replacing a two-children node.
- **Interview Difficulty:** a classic, moderately hard BST manipulation problem.
- **One line memory trick:** 0/1 child replace directly; 2 children swap with in-order successor, delete it.

---

# Practice in the code editor

## Problem

Given a root node reference of a BST and a key, delete the node with the given key in the BST. Return the root node reference (possibly updated) of the BST.

Basically, the deletion can be divided into two stages:
- Search for a node to remove.
- If the node is found, delete the node.

A binary search tree (BST) keeps every value in the left subtree of a node smaller than the node and every value in the right subtree larger. All values are distinct. After the deletion the tree must still be a valid BST that contains every other value exactly once.

LeetCode accepts any valid result. This judge expects the result of the standard deletion below:
- If the key is not in the tree, the tree is returned unchanged.
- If the node has no children, it is simply removed.
- If the node has exactly one child, that child takes the place of the node.
- If the node has two children, its value is replaced by its in order successor (the smallest value in its right subtree), and that successor node is then deleted from the right subtree using the same rules.

Input format: the first line contains n, the number of entries in the level order description of the tree. The second line contains those n entries separated by spaces, in LeetCode level order: the root first, then the children of each node from left to right, with null written for a missing child. The third line contains the integer key.

Output format: print the resulting tree in preorder on one line, entries separated by single spaces. Visit a node by printing its value, then its left subtree, then its right subtree, and print null for every missing child (so each leaf is followed by null null, and an empty tree is printed as a single null).

## Examples

**Example 1**

```
Input:  root = [5,3,6,2,4,null,7], key = 3
Output: 5 4 2 null null null 6 null 7 null null
```

Node 3 has two children, 2 and 4. Its in order successor is 4, the smallest value in its right subtree, so 4 is copied into that node and the old leaf 4 is removed. The tree becomes [5,4,6,2,null,null,7]. In preorder: 5, then 4 with left child 2 (2 has no children: null null) and no right child (null), then 6 with no left child (null) and right child 7 (no children: null null).

## Constraints

- `The number of nodes in the tree is in the range [0, 10^4].`
- `-10^5 <= Node.val <= 10^5`
- `Each node has a unique value.`
- `root is a valid binary search tree.`
- `-10^5 <= key <= 10^5`

## Hints

<details><summary>Hint 1</summary>

Search for the node using BST ordering.

</details>

<details><summary>Hint 2</summary>

If it has 0 or 1 child, replace it directly with that child.

</details>

<details><summary>Hint 3</summary>

If it has 2 children, overwrite its value with the in-order successor, then delete the successor.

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
7
5 3 6 2 4 null 7
3
```

Expected output:

```
5 4 2 null null null 6 null 7 null null
```

