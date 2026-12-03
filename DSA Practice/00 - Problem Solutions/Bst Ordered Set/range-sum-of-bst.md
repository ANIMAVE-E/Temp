# Range Sum of BST

Difficulty: **Beginner** · Level 4 · 7 min read · Tags: binary-search-tree, binary-tree · Category: Bst Ordered Set

> Brute force to optimized: visiting every node versus pruning entire subtrees using BST ordering.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/range-sum-of-bst  
Code editor: https://algorithmxlr8.io/solve-dsa/range-sum-of-bst

## 1. Problem Statement

**Problem Summary:** Given the root of a binary search tree and two integers low and high, return the sum of values of all nodes with a value in the inclusive range [low, high].

![](../images/range-sum-of-bst/1785427221962-206790157.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | root (a BST), low, high |
| Output | The sum of all node values in [low, high] |
| Goal | Prune entire subtrees using the BST property, avoiding visiting every node |
| Constraints | Up to 2*10^4 nodes |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Sum values within a range, in a BST" | Use the BST ordering to prune entire subtrees that cannot possibly contain a value in range |
| A value outside the range on one side | The corresponding subtree can be skipped entirely, not just that one node |

---

## 3. Understand the Problem

If a node's value is less than low, every value in its LEFT subtree is even smaller (by the BST property), so the entire left subtree can be skipped; only the right subtree might still contain valid values. Symmetrically, if a node's value exceeds high, its entire right subtree can be skipped.

> **Analogy: Summing Filed Documents Within a Number Range, Skipping Irrelevant Drawers**
> 
> Picture a filing cabinet sorted by number, and wanting to sum all documents within a range. If a drawer's entire contents are known to be below your range, you can skip that whole drawer (and everything filed even lower) without checking each document individually.

![](../images/range-sum-of-bst/1785427223719-756805348.png)

*A node outside [low,high] lets you skip an entire subtree, not just that node*

---

## 4. Understand with Examples

### Example: root = [10,5,15,3,7,null,18], low=7, high=15

Result: 32. Nodes 10, 7, 15 fall within [7,15], summing to 32.

---

## 5. How Should We Think?

Before visiting every node and checking each individually, notice that the BST property lets an out-of-range node prune an ENTIRE subtree, not just itself, since everything in that subtree is guaranteed to also be out of range.

> 💡 **Building the Intuition**
> 
> Observation 1: If node.val  high, everything in its right subtree is even larger (still > high), so only the left subtree needs checking.  
>   
> Observation 3: If node.val falls within [low, high], include it in the sum, and recurse into BOTH subtrees, since either could still contain valid values.  
>   
> Observation 4: This recursive pruning avoids descending into subtrees that provably cannot contribute to the answer.

This leads to a recursive traversal that prunes: skip the left subtree if the current value is below low, skip the right if above high, otherwise include the value and recurse both ways.

---

## 6. Brute Force Solution

Traverse every node in the tree (any standard traversal), adding its value to the sum if it falls within [low, high].

**python**

```python
def range_sum_bst_brute(root, low, high):
    if not root:
        return 0
    total = root.val if low <= root.val <= high else 0
    return total + range_sum_bst_brute(root.left, low, high) + range_sum_bst_brute(root.right, low, high)  # visit EVERY node
```

**java**

```java
// Conceptually: visit every node in the tree via a standard traversal,
// adding its value if within [low, high]. Correct, but never prunes any
// subtree, costing O(n) regardless of how restrictive the range is.
```

### Why the code is written this way

- Visiting every node directly and checking each is correct regardless of tree structure.
- It never prunes based on the BST property, costing O(n) even when the range is very restrictive.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(n).  
> **Space:** O(height) recursion depth.

**Limitation:** pruning entire subtrees using the BST property can skip large portions of the tree, especially for narrow ranges.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Instead of visiting every node, check at each node whether its value already disqualifies an entire subtree (too small skips the left, too large skips the right), only recursing into subtrees that could still contain valid values.

At each node: if val  high, recurse only left; otherwise, add val and recurse both directions.

---

## 9. Optimized Solution

### Dry run for root = [10,5,15,3,7,null,18], low=7, high=15

| Node | Action |
|---|---|
| 10 | in range, add 10, recurse both |
| 5 | 5<7, skip left (3), recurse right (7) |
| 7 | in range, add 7 |
| 15 | in range, add 15, recurse both |
| 18 | 18>15, skip right, recurse left (none) |

**python**

```python
def range_sum_bst(root, low, high):
    if not root:
        return 0
    if root.val < low:
        return range_sum_bst(root.right, low, high)          # entire left subtree pruned
    if root.val > high:
        return range_sum_bst(root.left, low, high)            # entire right subtree pruned
    return root.val + range_sum_bst(root.left, low, high) + range_sum_bst(root.right, low, high)
```

**java**

```java
public class Main {
    static int rangeSumBST(TreeNode root, int low, int high) {
        if (root == null) return 0;
        if (root.val < low) return rangeSumBST(root.right, low, high);      // prune entire left subtree
        if (root.val > high) return rangeSumBST(root.left, low, high);        // prune entire right subtree
        return root.val + rangeSumBST(root.left, low, high) + rangeSumBST(root.right, low, high);
    }
}
```

**cpp**

```cpp
int rangeSumBST(TreeNode* root, int low, int high) {
    if (!root) return 0;
    if (root->val < low) return rangeSumBST(root->right, low, high);        // prune entire left subtree
    if (root->val > high) return rangeSumBST(root->left, low, high);          // prune entire right subtree
    return root->val + rangeSumBST(root->left, low, high) + rangeSumBST(root->right, low, high);
}
```

### Why This Works

The BST property guarantees that if a node's value is already too small, everything in its left subtree is even smaller, so it can never contribute to the sum; the symmetric argument holds for values too large and the right subtree. Pruning these subtrees entirely, rather than visiting and rejecting each node individually, can save significant work for narrow ranges.

> **Time and Space Complexity**
> 
> **Time:** O(n) worst case, but often much less due to pruning; O(height + matches) is a tighter bound in practice.  
> **Space:** O(height) recursion depth.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Visit every node | O(n) always | O(height) | Correct, but never exploits the BST property. |
| Prune subtrees using BST ordering | O(n) worst case, often much less | O(height) | The expected, efficient solution. |

---

## 11. Key Takeaways

Range Sum of BST demonstrates pruning entire subtrees (not just individual nodes) using the BST property, a technique broadly applicable to range queries on BSTs.

### Common Mistakes

- Still recursing into both subtrees even when the BST property proves one is entirely out of range, wasting the pruning opportunity.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| low equals high | Sums just that single value if present, 0 otherwise. |
| The range covers the entire tree's value span | Sums every node, equivalent to the brute force. |

### Interview Tips

Explicitly stating "an out-of-range node prunes an entire subtree, not just itself" is the key insight to state clearly.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"sum/count values in a range, in a BST"**, think: prune entire subtrees using the BST ordering.

### Interview Follow-up Questions

- How would you adapt this to COUNT nodes in range instead of summing?

### Pattern Connections

- Trim a Binary Search Tree, using the identical subtree-pruning technique for a different goal.

> **Complexity Summary**
> 
> Both approaches share the same worst-case bound, but pruning can save substantial work for narrow ranges in practice.

---

## 12. Final Summary

- **Pattern:** prune entire subtrees using BST ordering, rather than visiting every node.
- **Core Idea:** skip the left subtree if too small, the right if too large, otherwise include the value and recurse both ways.
- **Time:** O(n) always for the brute force, O(n) worst case but often less for the pruned approach.
- **Space:** O(height) for both.
- **Most Important Observation:** an out-of-range value prunes its entire corresponding subtree, not just itself.
- **Interview Difficulty:** an accessible BST range-query problem.
- **One line memory trick:** too small skips left, too large skips right, otherwise include and recurse both.

---

# Practice in the code editor

## Problem

Given the root node of a binary search tree and two integers low and high, return the sum of values of all nodes with a value in the inclusive range [low, high].

A binary search tree (BST) is a binary tree where, for every node, all values in its left subtree are smaller than the node's value and all values in its right subtree are larger. All values in this tree are unique.

A node counts toward the sum when low <= node.val <= high, so both ends of the range are included. A node outside the range adds nothing, but one of its subtrees may still contain values inside the range. The BST property lets you skip only the subtrees that cannot contain such values: the left subtree of a node whose value is less than low, and the right subtree of a node whose value is greater than high.

Input format: the first line contains n, the number of entries in the level-order representation of the tree. The second line contains those n entries separated by spaces: node values in level order (the children of each non-null node listed left then right), with null marking a missing child. The third line contains the two integers low and high.

Output format: print a single integer, the sum of all node values that lie in [low, high].

## Examples

**Example 1**

```
Input:  root = [10,5,15,3,7,null,18], low = 7, high = 15
Output: 32
```

The nodes 7, 10 and 15 are in the range [7, 15]. 3 is below 7 and 18 is above 15, and 5 is below 7. 7 + 10 + 15 = 32.

## Constraints

- `The number of nodes in the tree is in the range [1, 2 * 10^4]`
- `1 <= Node.val <= 10^5`
- `1 <= low <= high <= 10^5`
- `All Node.val are unique`

## Hints

<details><summary>Hint 1</summary>

Skip the left subtree if the current value is below low.

</details>

<details><summary>Hint 2</summary>

Skip the right subtree if the current value is above high.

</details>

<details><summary>Hint 3</summary>

Otherwise, include the value and recurse both ways.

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
10 5 15 3 7 null 18
7 15
```

Expected output:

```
32
```

