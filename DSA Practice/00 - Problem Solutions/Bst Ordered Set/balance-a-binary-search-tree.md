# Balance a Binary Search Tree

Difficulty: **Intermediate** · Level 3 · 8 min read · Tags: binary-search-tree, divide-and-conquer · Category: Bst Ordered Set

> Brute force to optimized: AVL-style rotation rebalancing versus flattening via in-order traversal and rebuilding using the middle-as-root technique.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/balance-a-binary-search-tree  
Code editor: https://algorithmxlr8.io/solve-dsa/balance-a-binary-search-tree

## 1. Problem Statement

**Problem Summary:** Given the root of a (possibly unbalanced) binary search tree, return a height-balanced BST containing the same values. Any valid balanced BST is acceptable.

![](../images/balance-a-binary-search-tree/1785427755841-403239721.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | root, a BST that may be skewed/unbalanced |
| Output | An equivalent height-balanced BST |
| Goal | Flatten to sorted order, then rebuild balanced, reusing the well-known middle-as-root technique |
| Constraints | Up to 10^4 nodes |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Rebalance an arbitrary BST" | In-order traversal gives sorted values regardless of the original tree's shape; rebuild balanced from that sorted list |
| This reduces directly to Convert Sorted Array to Binary Search Tree | The same middle-as-root divide-and-conquer construction applies once the values are flattened |

---

## 3. Understand the Problem

Regardless of how skewed the input BST is, its in-order traversal always produces the same sorted sequence of values. This means the entire problem reduces to: flatten the tree via in-order traversal to get a sorted array, then apply the well-known middle-as-root technique to build a balanced BST from it.

> **Analogy: Reorganizing a Messy Bookshelf Sorted by Title into a Balanced Display**
> 
> Picture a bookshelf where books are technically in alphabetical order but oddly and unevenly stacked. Simply reading off all the titles in order (flattening), then rebuilding a neat, evenly-tiered display by always placing the middle title on each new tier, produces a balanced arrangement regardless of how messy the original stacking was.

![](../images/balance-a-binary-search-tree/1785427757624-308352130.png)

*In-order traversal flattens the tree to a sorted list; rebuild balanced using the middle-as-root technique*

---

## 4. Understand with Examples

### Example: root = [1,null,2,null,3,null,4,null,null] (a fully right-skewed chain 1->2->3->4)

Result (preorder): 2 1 null null 3 null 4 null null, a balanced tree containing 1,2,3,4.

---

## 5. How Should We Think?

Before attempting complex tree rotations to rebalance in place, notice that flattening the tree to its sorted values (via in-order traversal) and rebuilding it using the SAME middle-as-root technique as Convert Sorted Array to Binary Search Tree directly and simply solves this problem.

> 💡 **Building the Intuition**
> 
> Observation 1: In-order traversal of ANY BST (balanced or not) always produces the same sorted sequence of its values.  
>   
> Observation 2: Once this sorted sequence is obtained, building a balanced BST from it is EXACTLY the well-known Convert Sorted Array to Binary Search Tree problem: pick the middle element as root, recurse on both halves.  
>   
> Observation 3: This completely bypasses any need for in-place tree rotation algorithms (like AVL or red-black tree rebalancing), which are considerably more complex.  
>   
> Observation 4: The result is guaranteed height-balanced, since the middle-as-root construction always splits remaining elements as evenly as possible.

This leads to flattening the tree via in-order traversal to get a sorted array, then rebuilding a balanced BST from it using the middle-as-root recursive construction.

---

## 6. Brute Force Solution

Attempt to rebalance the tree in place using tree rotation operations (as in AVL tree rebalancing), repeatedly rotating until height balance is achieved everywhere.

**python**

```python
# Conceptually: apply AVL-style tree rotations (left rotation, right
# rotation, or combinations) repeatedly at unbalanced nodes, checking
# height balance after each operation, until the whole tree is balanced.
# Correct in principle, but significantly more complex to implement
# correctly than the flatten-and-rebuild approach.
```

**java**

```java
// Conceptually: apply AVL-style tree rotations repeatedly at unbalanced
// nodes until height balance is achieved everywhere. Correct, but far
// more complex to implement correctly than flatten-and-rebuild.
```

### Why the code is written this way

- Tree rotations directly rebalance in place without ever flattening the tree.
- Correctly implementing rotation-based rebalancing (as in AVL trees) is considerably more complex and error-prone than the flatten-and-rebuild approach.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(n log n) for AVL-style rebalancing in the general case.  
> **Space:** O(height) for rotation operations.

**Limitation:** while asymptotically similar, rotation-based rebalancing is significantly more complex to implement correctly than simply flattening and rebuilding.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Since in-order traversal always produces the same sorted values regardless of the tree's shape, and the middle-as-root construction is a well-understood, simple technique for building a balanced BST from sorted data, combining these two ideas solves the problem directly without any need for rotation logic.

Flatten the tree via in-order traversal into a sorted array. Recursively build a new tree: pick the middle index as root, recurse on the left and right sub-ranges.

---

## 9. Optimized Solution

### Dry run for a skewed chain 1->2->3->4

| Step | Result |
|---|---|
| In-order traversal | [1,2,3,4] |
| Build balanced (mid-as-root) | root=2, left=1, right=3(right child 4) |

**python**

```python
def balance_bst(root):
    vals = []
    def inorder(node):
        if node:
            inorder(node.left); vals.append(node.val); inorder(node.right)
    inorder(root)                                        # flatten to sorted values

    def build(l, r):
        if l > r:
            return None
        mid = (l + r) // 2                                # middle as root
        return TreeNode(vals[mid], build(l, mid - 1), build(mid + 1, r))

    return build(0, len(vals) - 1)
```

**java**

```java
public class Main {
    static List<Integer> vals = new ArrayList<>();
    static TreeNode balanceBST(TreeNode root) {
        inorder(root);                                        // flatten to sorted values
        return build(0, vals.size() - 1);
    }
    static void inorder(TreeNode node) {
        if (node == null) return;
        inorder(node.left); vals.add(node.val); inorder(node.right);
    }
    static TreeNode build(int l, int r) {
        if (l > r) return null;
        int mid = (l + r) / 2;                                  // middle as root
        TreeNode root = new TreeNode(vals.get(mid));
        root.left = build(l, mid - 1);
        root.right = build(mid + 1, r);
        return root;
    }
}
```

**cpp**

```cpp
vector<int> vals;
void inorder(TreeNode* node) {
    if (!node) return;
    inorder(node->left); vals.push_back(node->val); inorder(node->right);
}
TreeNode* build(int l, int r) {
    if (l > r) return nullptr;
    int mid = (l + r) / 2;                                      // middle as root
    TreeNode* root = new TreeNode(vals[mid]);
    root->left = build(l, mid - 1);
    root->right = build(mid + 1, r);
    return root;
}
TreeNode* balanceBST(TreeNode* root) {
    vals.clear();
    inorder(root);                                                // flatten to sorted values
    return build(0, (int)vals.size() - 1);
}
```

### Why This Works

In-order traversal correctly recovers the sorted sequence of values regardless of the original tree's shape, and the middle-as-root recursive construction is a proven technique guaranteeing O(log n) height, since it always divides remaining elements as evenly as possible. Combining these two well-understood techniques solves the rebalancing problem simply and correctly.

> **Time and Space Complexity**
> 
> **Time:** O(n).  
> **Space:** O(n) for the values array, O(log n) recursion depth for the rebuild.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| AVL-style rotation rebalancing | O(n log n) | O(height) | Correct, but significantly more complex to implement. |
| Flatten via in-order, rebuild via middle-as-root | O(n) | O(n) | The expected, simple, efficient solution. |

---

## 11. Key Takeaways

Balance a Binary Search Tree is a great example of recognizing that a seemingly hard "rebalancing" problem reduces directly to two simpler, well-known techniques: in-order flattening and Sorted-Array-to-BST reconstruction.

### Common Mistakes

- Attempting complex rotation-based rebalancing when the simpler flatten-and-rebuild approach solves the problem directly.
- Forgetting that any valid balanced BST is acceptable, not just one specific "canonical" answer.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| The tree is already balanced | The flatten-and-rebuild process still works correctly, just possibly producing a different (still valid) balanced tree. |
| A single-node tree | Returns that same single node. |

### Interview Tips

Explicitly stating "this reduces to Convert Sorted Array to Binary Search Tree once flattened via in-order traversal" demonstrates strong problem-reduction skills.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"rebalance an arbitrary BST"**, think: flatten via in-order traversal, rebuild using the middle-as-root technique.

### Interview Follow-up Questions

- How would you rebalance in place using AVL-style rotations instead, and what would the tradeoffs be?

### Pattern Connections

- Convert Sorted Array to Binary Search Tree, the exact reconstruction technique reused here.

> **Complexity Summary**
> 
> AVL-style rotation rebalancing costs O(n log n) time; the flatten-and-rebuild approach costs O(n) time and O(n) space, the simpler and equally efficient solution.

---

## 12. Final Summary

- **Pattern:** reduce rebalancing to two known techniques: in-order flattening, then Sorted-Array-to-BST reconstruction.
- **Core Idea:** flatten the tree via in-order traversal into a sorted array, then rebuild using the middle-as-root recursive technique.
- **Time:** O(n log n) for rotation-based rebalancing, O(n) for the flatten-and-rebuild approach.
- **Space:** O(height) versus O(n).
- **Most Important Observation:** in-order traversal always recovers the same sorted values, regardless of the tree's original shape.
- **Interview Difficulty:** a satisfying reduction problem connecting two previously-seen techniques.
- **One line memory trick:** flatten via in-order, rebuild via middle-as-root.

---

# Practice in the code editor

## Problem

Given the root of a binary search tree, return a balanced binary search tree with the same node values. If there is more than one answer, return any of them.

A binary search tree is balanced if the depth of the two subtrees of every node never differs by more than 1.

LeetCode accepts any balanced answer. This judge expects one specific tree, built as follows. List the node values in sorted order (an in-order traversal of the BST gives them). Then build the tree recursively: for the sorted values from index lo to index hi, the root is the value at index mid = (lo + hi) / 2 rounded down, so for an even count the lower of the two middle values is chosen. The left subtree is built from lo to mid - 1 and the right subtree from mid + 1 to hi, and an empty range gives an empty subtree. This tree is always balanced.

Input format: the first line contains an integer n, the number of tokens that follow. The second line contains the n tokens of the tree in level order (the same format LeetCode uses), separated by spaces, with null for a missing child.

Output format: print the balanced tree in preorder on one line, separated by spaces: the root value, then the whole left subtree, then the whole right subtree. Print null for every empty subtree, including both missing children of a leaf.

## Examples

**Example 1**

```
Input:  root = [1,null,2,null,3,null,4,null,null]
Output: [2,1,null,null,3,null,4,null,null]
```

The sorted values are [1,2,3,4]. mid = (0 + 3) / 2 = 1, so 2 is the root. The left part [1] is the leaf 1, printed as 1 null null. The right part [3,4] has mid = (2 + 3) / 2 = 2, so 3 is its root with an empty left subtree (null) and the leaf 4 on its right (4 null null). The preorder is 2 1 null null 3 null 4 null null.

## Constraints

- `The number of nodes in the tree is in the range [1, 10^4]`
- `1 <= Node.val <= 10^5`

## Hints

<details><summary>Hint 1</summary>

In-order traversal always gives the sorted values, regardless of the tree's shape.

</details>

<details><summary>Hint 2</summary>

Rebuild using the middle-as-root technique (same as Convert Sorted Array to BST).

</details>

<details><summary>Hint 3</summary>

This guarantees O(log n) height.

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
9
1 null 2 null 3 null 4 null null
```

Expected output:

```
2 1 null null 3 null 4 null null
```

