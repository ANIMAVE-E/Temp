# Validate Binary Search Tree

Difficulty: **Beginner** · Level 2 · 8 min read · Tags: tree, bst, recursion · Category: Binary Tree

> A common trap solved correctly: why checking only the direct parent fails, and the fix via recursive inherited bounds.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/validate-binary-search-tree  
Code editor: https://algorithmxlr8.io/solve-dsa/validate-binary-search-tree

## 1. Problem Statement

**Problem Summary:** Given the root of a binary tree, determine if it is a valid binary search tree (BST): for every node, all values in its left subtree are strictly less than the node's value, and all values in its right subtree are strictly greater.

![](../images/validate-binary-search-tree/1785430561360-245147431.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | root of a binary tree |
| Output | true if it satisfies the BST property everywhere, false otherwise |
| Key Insight | Each node must respect bounds inherited from ALL ancestors, not just its direct parent |
| Constraints | Up to 10^4 nodes |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Every node in the left subtree less than the root, every node in the right subtree greater" | A recursive bounds-passing technique: each recursive call carries a valid (low, high) range that the current node must fall strictly within |

---

## 3. Understand the Problem

A common mistake is checking only whether a node's value is greater than its immediate left child and less than its immediate right child; this misses violations from further up the tree. The BST property is GLOBAL: a node deep in a left subtree must still be less than some ancestor several levels up, not just its direct parent.

> **Analogy: A Nested Set of Fences, Each Narrower Than the Last**
> 
> Picture walking down a tree where every step down narrows an allowed range like nested fences: going left narrows the allowed range's upper bound to the current value, going right narrows the lower bound, and every node must stay strictly within the CURRENT nested fence, not just avoid its direct neighbors.

![](../images/validate-binary-search-tree/1785430563325-438312985.png)

*A node must respect bounds inherited from every ancestor, not just its direct parent*

---

## 4. Understand with Examples

### Example: tree = [2, 1, 3]

Valid = true.

### Example: tree = [5, 1, 4, null, null, 3, 6]

Valid = false. Node 3 (under 4, under 5) is less than its parent 4, but violates the inherited bound from ancestor 5 (must be greater than 5, since it is in 5's right subtree, but 3 is less than 5).

---

## 5. How Should We Think?

> 💡 **Building the Intuition**
> 
> Observation 1: Checking a node only against its direct parent is insufficient, since a node several levels down must still respect bounds set by ancestors much higher up.  
>   
> Observation 2: As the recursion descends, going into a LEFT child narrows the upper bound to the current node's value (everything in a left subtree must be less than that value); going into a RIGHT child narrows the lower bound similarly.  
>   
> Observation 3: Passing an accumulated (low, high) range down through the recursion, and checking each node strictly falls within it, correctly enforces the GLOBAL constraint from every ancestor, not just the direct parent.

This leads to a recursive function carrying a valid (low, high) range downward, narrowing it appropriately at each left or right step.

---

## 6. Brute Force Solution

Check each node only against its direct parent (comparing the parent-child relationship locally), missing constraints inherited from further up the tree.

**python**

```python
def is_valid_bst_wrong(root, parent=None, is_left=None):
    # INCORRECT: only checks the direct parent-child relationship,
    # missing constraints from higher ancestors
    if root is None:
        return True
    if parent is not None:
        if is_left and root.val >= parent.val:
            return False
        if not is_left and root.val <= parent.val:
            return False
    return (is_valid_bst_wrong(root.left, root, True)
            and is_valid_bst_wrong(root.right, root, False))
```

**java**

```java
// Conceptually: check each node only against its DIRECT parent's value,
// ignoring constraints set by ancestors further up the tree. This is
// INCORRECT (a common bug), since a node's grandparent (or higher) may
// impose a bound the direct parent check alone cannot detect.
```

### Why the code is written this way

- Comparing only against the direct parent seems intuitive but is actually INCORRECT, not just inefficient, since it misses constraints from higher ancestors.
- This is included specifically as a common trap: the real fix requires tracking an inherited range, not a single parent comparison.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(n), but INCORRECT results on trees where a deeper node violates a higher ancestor's bound.  
> **Space:** O(h) recursion depth.

**Limitation:** this approach is not just slower, it is WRONG; passing an accumulated (low, high) range down through the recursion is required for correctness, not merely for efficiency.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Define valid(node, lo, hi) recursively: an empty node is trivially valid. Otherwise, the current node's value must be STRICTLY between lo and hi; if not, return false immediately. Recursively check valid(node.left, lo, node.val) (narrowing the upper bound to the current value) AND valid(node.right, node.val, hi) (narrowing the lower bound to the current value). Start the top-level call with lo as negative infinity and hi as positive infinity.

Use a recursive bounds-passing check: each node must strictly fall within its inherited (low, high) range, narrowed appropriately going left or right.

---

## 9. Optimized Solution

### Dry run for [5,1,4,null,null,3,6]

| Node | Bounds (lo, hi) | Valid? |
|---|---|---|
| 5 (root) | (-inf, inf) | yes |
| 1 (left of 5) | (-inf, 5) | yes |
| 4 (right of 5) | (5, inf) | FAILS, 4 is not greater than 5 |

**python**

```python
def is_valid_bst(root):
    def valid(node, lo, hi):
        if node is None:
            return True
        if node.val <= lo or node.val >= hi:                # strictly within (lo, hi)
            return False
        return (valid(node.left, lo, node.val)                 # narrow upper bound going left
                and valid(node.right, node.val, hi))            # narrow lower bound going right
    return valid(root, float('-inf'), float('inf'))
```

**java**

```java
public class Main {
    static boolean isValidBST(TreeNode root) {
        return valid(root, Long.MIN_VALUE, Long.MAX_VALUE);
    }

    static boolean valid(TreeNode node, long lo, long hi) {
        if (node == null) return true;
        if (node.val <= lo || node.val >= hi) return false;         // strictly within (lo, hi)
        return valid(node.left, lo, node.val)                          // narrow upper bound going left
            && valid(node.right, node.val, hi);                          // narrow lower bound going right
    }
}
```

**cpp**

```cpp
bool valid(TreeNode* node, long long lo, long long hi) {
    if (!node) return true;
    if (node->val <= lo || node->val >= hi) return false;             // strictly within (lo, hi)
    return valid(node->left, lo, node->val)                              // narrow upper bound going left
        && valid(node->right, node->val, hi);                              // narrow lower bound going right
}

bool isValidBST(TreeNode* root) {
    return valid(root, LLONG_MIN, LLONG_MAX);
}
```

### Why This Works

Passing an accumulated (low, high) range down through the recursion correctly encodes EVERY ancestor's constraint simultaneously: going left narrows the allowed upper bound to the current value (since everything further left must stay below it), and going right narrows the allowed lower bound similarly, so by the time any node is checked, its (low, high) range already reflects every relevant ancestor, not just its direct parent.

> **Time and Space Complexity**
> 
> **Time:** O(n).  
> **Space:** O(h) recursion depth.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Check only against the direct parent | O(n), but INCORRECT | O(h) recursion depth | A common bug, not a valid solution. |
| Recursive bounds-passing (lo, hi) | O(n) | O(h) recursion depth | The expected, correct solution. |

---

## 11. Key Takeaways

Validate Binary Search Tree is a classic trap problem: the naive "check against the direct parent" approach is not just suboptimal, it is incorrect, and recognizing the need for GLOBAL inherited bounds is the key insight.

### Common Mistakes

- Checking only the direct parent-child relationship, missing violations from higher ancestors, a genuinely incorrect (not just inefficient) approach.
- Using non-strict inequalities (allowing equal values) when the BST property requires strict less-than and greater-than relationships.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| A tree with duplicate values | Invalid, since the BST property requires strict inequality, not allowing equal values. |
| A single node tree | Always valid trivially. |

### Interview Tips

Explicitly stating "checking only the direct parent is not enough, bounds must be inherited from every ancestor" heads off the most common mistake on this problem before writing any code.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"validate that a tree satisfies the BST property"**, think: recursive bounds-passing with an inherited (low, high) range, not a local parent comparison.

### Interview Follow-up Questions

- How would you validate this using an inorder traversal instead, checking that values are strictly increasing?

### Pattern Connections

- Recover Binary Search Tree, which also relies on the inorder-traversal-is-sorted property of valid BSTs.

> **Complexity Summary**
> 
> The naive direct-parent check is INCORRECT regardless of its O(n) time; the bounds-passing approach costs the same O(n) time but is actually correct, the standard solution.

---

## 12. Final Summary

- **Pattern:** recursive bounds-passing, carrying an inherited (low, high) range down through the tree.
- **Core Idea:** going left narrows the upper bound to the current value; going right narrows the lower bound; every node must strictly fall within its inherited range.
- **Time:** O(n).
- **Space:** O(h) recursion depth.
- **Most Important Observation:** checking only the direct parent is a genuine bug, not merely an inefficiency.
- **Interview Difficulty:** a classic medium problem with a well-known trap.
- **One line memory trick:** bounds narrow as you descend, inherited from every ancestor.

---

# Practice in the code editor

## Problem

Given the root of a binary tree, determine if it is a valid binary search tree (BST).

A valid BST is defined as follows:
- The left subtree of a node contains only nodes with keys strictly less than the node's key.
- The right subtree of a node contains only nodes with keys strictly greater than the node's key.
- Both the left and right subtrees must also be binary search trees.

The rule applies to whole subtrees, not just to direct children: every node anywhere in the left subtree must be smaller than the node, and every node anywhere in the right subtree must be larger. Because the comparisons are strict, a tree with two equal values is never a valid BST.

Input format: a single line containing the tree in level order, values separated by single spaces, with null marking a missing child (the usual LeetCode serialization, where trailing nulls may be left out).

Output format: print true if the tree is a valid BST, otherwise print false.

## Examples

**Example 1**

```
Input:  root = [2,1,3]
Output: true
```

The left child 1 is smaller than 2 and the right child 3 is larger than 2, and both children are leaves.
**Example 2**

```
Input:  root = [5,1,4,null,null,3,6]
Output: false
```

The root node's value is 5 but its right child's value is 4.

## Constraints

- `The number of nodes in the tree is in the range [1, 10^4]`
- `-2^31 <= Node.val <= 2^31 - 1`

## Hints

<details><summary>Hint 1</summary>

Checking only against the direct parent is not sufficient.

</details>

<details><summary>Hint 2</summary>

Pass an accumulated (low, high) range down through the recursion.

</details>

<details><summary>Hint 3</summary>

Going left narrows the upper bound; going right narrows the lower bound.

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
2 1 3
```

Expected output:

```
true
```

