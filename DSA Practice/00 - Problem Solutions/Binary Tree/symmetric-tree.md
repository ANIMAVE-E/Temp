# Symmetric Tree

Difficulty: **Beginner** · Level 1 · 7 min read · Tags: tree, recursion, dfs · Category: Binary Tree

> Brute force to optimized: inverting a copy then comparing versus a direct mirrored recursive comparison.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/symmetric-tree  
Code editor: https://algorithmxlr8.io/solve-dsa/symmetric-tree

## 1. Problem Statement

**Problem Summary:** Given the root of a binary tree, check whether it is a mirror of itself (symmetric around its center).

![](../images/symmetric-tree/1785430168220-798837791.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | root of a binary tree |
| Output | true if the tree is symmetric around its center, false otherwise |
| Goal | Recursively compare the left and right subtrees in MIRRORED order |
| Constraints | Up to 1000 nodes |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Mirror image of itself" | A recursive comparison of two subtrees where the recursive calls swap which sides are compared (outer with outer, inner with inner) |

---

## 3. Understand the Problem

A tree is symmetric exactly when its left subtree is the MIRROR IMAGE of its right subtree: the two roots' values must match, the LEFT subtree's left child must mirror the RIGHT subtree's right child, and the LEFT subtree's right child must mirror the RIGHT subtree's left child, recursively.

> **Analogy: Checking If a Face Is Symmetric Using a Mirror Line**
> 
> Picture checking if a face is symmetric by comparing its left half against its right half, feature by feature, but reading the right half backward (mirrored) so that corresponding features (like both eyes) are compared to each other correctly.

![](../images/symmetric-tree/1785430169970-264492147.png)

*Compare left and right subtrees in mirrored order: outer with outer, inner with inner*

---

## 4. Understand with Examples

### Example: tree = [1, 2, 2, 3, 4, 4, 3]

Symmetric = true. The two 2s match, then (3,4) under the left 2 mirrors (4,3) under the right 2.

### Example: tree = [1, 2, 2, null, 3, null, 3]

Symmetric = false. The 3s are both on the inside (right of left 2, right of right 2), breaking the mirror.

---

## 5. How Should We Think?

> 💡 **Building the Intuition**
> 
> Observation 1: A tree is symmetric exactly when its left subtree mirrors its right subtree.  
>   
> Observation 2: "A mirrors B" means: both are empty (trivially true), or both are non-empty with equal values, AND A's left mirrors B's right, AND A's right mirrors B's left, recursively.  
>   
> Observation 3: This recursive mirror-check, applied to the root's two children, directly answers the overall symmetry question, without ever constructing an explicit inverted copy of either subtree.

This leads to a direct recursive mirror-comparison function, comparing outer children with outer children and inner children with inner children at every level.

---

## 6. Brute Force Solution

Conceptually, invert one subtree entirely (as a separate copy), then compare it against the other subtree directly for structural and value equality.

**python**

```python
def invert(node):
    if node is None:
        return None
    return TreeNode(node.val, invert(node.right), invert(node.left))

def is_same_tree(a, b):
    if a is None and b is None:
        return True
    if a is None or b is None:
        return False
    return a.val == b.val and is_same_tree(a.left, b.left) and is_same_tree(a.right, b.right)

def is_symmetric_brute(root):
    if root is None:
        return True
    inverted_right = invert(root.right)                    # build a full inverted COPY
    return is_same_tree(root.left, inverted_right)
```

**java**

```java
// Conceptually: build a fully inverted COPY of the right subtree, then
// compare it against the left subtree directly for structural equality.
// Correct, but constructs an entire extra copy of the subtree just to
// discard it after one comparison.
```

### Why the code is written this way

- Building an explicit inverted copy before comparing implements the mirror concept literally.
- This wastes O(n) extra space constructing a whole copy that is immediately discarded; a direct mirrored comparison needs no such copy.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(n) to invert plus O(n) to compare.  
> **Space:** O(n) for the inverted copy.

**Limitation:** comparing left and right subtrees directly in mirrored order, without constructing any copy, achieves the same result using only recursion stack space.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Define isMirror(a, b): if both are null, return true. If exactly one is null, return false. Otherwise, return true only if a.val equals b.val, AND isMirror(a.left, b.right) is true, AND isMirror(a.right, b.left) is true (note the swapped sides). The overall answer is true for an empty tree, or isMirror(root.left, root.right) otherwise.

Compare the left and right subtrees directly, recursively, always pairing OUTER children together and INNER children together, with no separate inversion step.

---

## 9. Optimized Solution

### Dry run for [1,2,2,3,4,4,3]

| Call | Result |
|---|---|
| isMirror(2(left), 2(right)) | values match, continue |
| isMirror(3, 3) (left.left vs right.right) | true |
| isMirror(4, 4) (left.right vs right.left) | true |
| Overall | true, symmetric |

**python**

```python
def is_mirror(a, b):
    if a is None and b is None:
        return True
    if a is None or b is None:
        return False
    return (a.val == b.val
            and is_mirror(a.left, b.right)                    # outer with outer
            and is_mirror(a.right, b.left))                     # inner with inner

def is_symmetric(root):
    return root is None or is_mirror(root.left, root.right)
```

**java**

```java
public class Main {
    static boolean isMirror(TreeNode a, TreeNode b) {
        if (a == null && b == null) return true;
        if (a == null || b == null) return false;
        return a.val == b.val
            && isMirror(a.left, b.right)                          // outer with outer
            && isMirror(a.right, b.left);                          // inner with inner
    }

    static boolean isSymmetric(TreeNode root) {
        return root == null || isMirror(root.left, root.right);
    }
}
```

**cpp**

```cpp
bool isMirror(TreeNode* a, TreeNode* b) {
    if (!a && !b) return true;
    if (!a || !b) return false;
    return a->val == b->val
        && isMirror(a->left, b->right)                            // outer with outer
        && isMirror(a->right, b->left);                            // inner with inner
}

bool isSymmetric(TreeNode* root) {
    return !root || isMirror(root->left, root->right);
}
```

### Why This Works

Deliberately swapping which children get compared against each other (a's left against b's right, a's right against b's left) exactly captures the mirror relationship at every level of recursion, without ever needing to physically construct an inverted copy of either subtree; the recursion naturally handles arbitrarily deep mirrored structures.

> **Time and Space Complexity**
> 
> **Time:** O(n).  
> **Space:** O(h) recursion depth.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Invert a copy, then compare | O(n) | O(n) for the copy | Correct, but wastes space on a discarded copy. |
| Direct mirrored recursive comparison | O(n) | O(h) recursion depth | The expected, clean solution. |

---

## 11. Key Takeaways

Symmetric Tree is a clean example of comparing two structures with a deliberately swapped recursive pairing, avoiding any need to build an explicit mirrored copy.

### Common Mistakes

- Comparing a.left with b.left and a.right with b.right (same-side pairing) instead of the mirrored (opposite-side) pairing this problem actually requires.
- Forgetting the base cases for one or both sides being null.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| Empty tree | Considered symmetric (trivially true). |
| Single node tree | Considered symmetric (no children to compare). |

### Interview Tips

Explicitly stating "compare outer children together and inner children together" clarifies the mirrored pairing precisely, avoiding a same-side comparison mistake.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"check if a tree is a mirror image of itself"**, think: recursively compare subtrees with swapped (mirrored) child pairing.

### Interview Follow-up Questions

- How would you solve this iteratively using a queue, pushing pairs of nodes to compare?

### Pattern Connections

- Invert Binary Tree, which uses the same mirroring concept but transforms the tree instead of comparing it.

> **Complexity Summary**
> 
> Both approaches cost O(n) time; the direct mirrored comparison avoids the brute force's O(n) extra space for an inverted copy.

---

## 12. Final Summary

- **Pattern:** recursive comparison of two structures using a deliberately swapped (mirrored) pairing.
- **Core Idea:** a.left mirrors b.right and a.right mirrors b.left, recursively, starting from root.left and root.right.
- **Time:** O(n) for both approaches.
- **Space:** O(n) for the brute force's copy, O(h) recursion depth for the direct approach.
- **Most Important Observation:** mirrored pairing (outer with outer, inner with inner) avoids needing an explicit inverted copy.
- **Interview Difficulty:** a classic, easy recursive tree comparison problem.
- **One line memory trick:** compare crossed, not straight.

---

# Practice in the code editor

## Problem

Given the root of a binary tree, check whether it is a mirror of itself (i.e., symmetric around its center).

A tree is symmetric when its left subtree is a mirror reflection of its right subtree. Two trees are mirrors of each other when their roots have the same value, the left subtree of the first is a mirror of the right subtree of the second, and the right subtree of the first is a mirror of the left subtree of the second. Both the values and the shape must match: a missing child on one side must be matched by a missing child on the other side.

Follow up: Could you solve it both recursively and iteratively?

Input format: A single line containing the tree. A tree is written as its level-order traversal: node values separated by single spaces, with the word null for a missing child, and trailing nulls left out.

Output format: Print true if the tree is symmetric, otherwise print false.

## Examples

**Example 1**

```
Input:  root = [1,2,2,3,4,4,3]
Output: true
```

The two children of the root are both 2. The left 2 has children 3 and 4 and the right 2 has children 4 and 3, which is the mirror image, so the tree is symmetric.
**Example 2**

```
Input:  root = [1,2,2,null,3,null,3]
Output: false
```

Both 2 nodes have only a right child 3. In a mirror image the left 2 would need its 3 on the left side, so the tree is not symmetric.

## Constraints

- `The number of nodes in the tree is in the range [1, 1000]`
- `-100 <= Node.val <= 100`

## Hints

<details><summary>Hint 1</summary>

A tree is symmetric when its left subtree mirrors its right subtree.

</details>

<details><summary>Hint 2</summary>

Compare a.left with b.right, and a.right with b.left, recursively.

</details>

<details><summary>Hint 3</summary>

Both null is a match; exactly one null is not.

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
1 2 2 3 4 4 3
```

Expected output:

```
true
```

