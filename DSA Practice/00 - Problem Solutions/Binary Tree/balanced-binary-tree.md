# Balanced Binary Tree

Difficulty: **Beginner** · Level 1 · 6 min read · Tags: trees, dfs · Category: Binary Tree

> Recomputing subtree height separately versus a single bottom up pass computing height and balance together.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/balanced-binary-tree  
Code editor: https://algorithmxlr8.io/solve-dsa/balanced-binary-tree

## 1. Problem Statement

**Problem Summary:** Given the root of a binary tree, determine if it is height balanced. A binary tree is height balanced if, for every node in the tree, the heights of its left and right subtrees differ by no more than one.

![](../images/balanced-binary-tree/1786176724107-572464721.png)

*What goes in, what comes out*

| Field | Detail |
|---|---|
| Input | root, the root node of a binary tree. |
| Output | A boolean, true if every node in the tree satisfies the balance condition, false otherwise. |
| Constraint | The balance condition must hold at every single node, not just the root. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Bottom up recursion, computing subtree height and checking balance together in a single pass. |
| Difficulty | Beginner |
| Tags | Trees, Depth First Search |
| Interview Focus | Avoiding the common mistake of recomputing height separately for every node, which turns an otherwise linear check into a much slower one. |

---

## 3. Understand the Problem

Balance is a property that must hold everywhere in the tree, not only at the top. Every single node's two subtrees must be close enough in height, differing by at most one.

> **Imagine a tall bookcase built as a tree of branching shelves, where at every single junction, the two branches going outward should hold roughly the same number of books stacked in height, differing by at most one book. Checking the whole bookcase for balance means checking this condition at every junction, not just glancing at the very top.**
> 
> Analogy: Checking Every Shelf Of A Bookcase Is Evenly Loaded

![](../images/balanced-binary-tree/1786176724758-550548800.png)

*Every node's two subtree heights differ by at most one, so this tree is balanced*

---

## 4. Understand with Examples

### Example: root 3, children 9 and 20, and 20 has children 15 and 7

| Step | Result |
|---|---|
| Every node's subtree heights differ by at most one | balanced |
| Answer | true |

### Example: a deeply skewed tree where every node only has a left child, going four levels deep

| Step | Result |
|---|---|
| At the root, left subtree height is 3, right subtree height is 0, a difference of 3 | not balanced |
| Answer | false |

### Edge case: an empty tree

An empty tree has no nodes to violate the balance condition, so it is trivially considered balanced, the answer is true.

---

## 5. How Should We Think?

Computing height correctly is simple with recursion, but checking balance at every node separately, recomputing height from scratch each time, wastes a lot of repeated work.

> 💡 **How Should We Think?**
> 
> Observation 1: The height of a node's subtree is one plus the taller of its two children's subtree heights, a value naturally computed by recursion from the bottom of the tree upward.  
>   
> Observation 2: While computing this height recursively, the heights of both children are already available at each node, so checking whether they differ by more than one costs nothing extra beyond a simple comparison.  
>   
> Observation 3: If an imbalance is found anywhere in the tree, it can be signalled immediately and propagated upward, stopping any further unnecessary height computation.  
>   
> Observation 4: This means height computation and balance checking can be done together in a single bottom up traversal, rather than as two separate passes.

![](../images/balanced-binary-tree/1786176725389-175781512.png)

*Balance depends on every single node satisfying the height difference rule, not just the root*

Combining height computation and balance checking into one traversal is what avoids the repeated work of computing the same subtree's height many times over.

---

## 6. Brute Force Solution

For every single node in the tree, separately compute the height of its left and right subtrees from scratch, and check whether they differ by more than one.

### Step by step algorithm

- For every node, compute the height of its left subtree using a full recursive height calculation.
- Separately compute the height of its right subtree the same way.
- Check that these two heights differ by at most one, and that both subtrees are themselves balanced, recursively.

![](../images/balanced-binary-tree/1786176726041-581074382.png)

*Brute force, a separate height calculation from scratch at every single node*

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

struct TreeNode {
    int val;
    TreeNode *left, *right;
    TreeNode(int v) : val(v), left(nullptr), right(nullptr) {}
};

int height(TreeNode* node) {
    if (!node) return 0;
    return 1 + max(height(node->left), height(node->right));   // recomputes height from scratch each call
}

bool isBalanced(TreeNode* node) {
    if (!node) return true;
    int leftHeight = height(node->left);
    int rightHeight = height(node->right);
    if (abs(leftHeight - rightHeight) > 1) return false;
    return isBalanced(node->left) && isBalanced(node->right);
}
```

**java**

```java
public class Main {
    static class TreeNode {
        int val;
        TreeNode left, right;
        TreeNode(int v) { val = v; }
    }

    int height(TreeNode node) {
        if (node == null) return 0;
        return 1 + Math.max(height(node.left), height(node.right));   // recomputes height from scratch each call
    }

    boolean isBalanced(TreeNode node) {
        if (node == null) return true;
        int leftHeight = height(node.left);
        int rightHeight = height(node.right);
        if (Math.abs(leftHeight - rightHeight) > 1) return false;
        return isBalanced(node.left) && isBalanced(node.right);
    }
}
```

**python**

```python
class TreeNode:
    def __init__(self, val, left=None, right=None):
        self.val = val
        self.left = left
        self.right = right


def height(node):
    if not node:
        return 0
    return 1 + max(height(node.left), height(node.right))   # recomputes height from scratch each call


def is_balanced(node):
    if not node:
        return True
    left_height = height(node.left)
    right_height = height(node.right)
    if abs(left_height - right_height) > 1:
        return False
    return is_balanced(node.left) and is_balanced(node.right)
```

### Why the code is written this way

- Computing height as a separate helper function keeps the logic simple and easy to follow, matching the natural definition of height directly.
- Checking balance recursively at every node guarantees the whole tree is examined, not just the root.

---

## 7. Analyze the Brute Force

This correctly checks balance at every node, since it explicitly recomputes and compares subtree heights everywhere in the tree.

> **Note**
> 
> **Time:** O of n squared in the worst case, for a skewed tree, since the height function is called repeatedly on overlapping subtrees.  
> **Space:** O(n), for the recursion stack in the worst case.

**Limitation:** the height of the same subtree ends up being recomputed many times as the balance check moves up the tree, since each call to isBalanced triggers a brand new height calculation covering nodes already measured before.

---

## 8. Optimize the Solution

> 💡 **Why A Single Bottom Up Pass Avoids Repeated Work**
> 
> Why recomputing height repeatedly is wasteful: a node's height only ever depends on its own subtree, and once computed correctly during a bottom up traversal, that same value should never need to be recalculated again higher up the tree.  
>   
> What changes: compute height and check balance together in a single bottom up recursive function, having it return both the height of the current subtree and whether it is balanced, so no separate height computation is ever repeated.

Write a recursive function that, for a given node, first recursively processes its left and right children, immediately stopping and signalling imbalance if either child reports being unbalanced. Otherwise, compute the current node's height from the already known child heights, and check whether they differ by more than one, reporting both the height and the balance status upward.

---

## 9. Optimized Solution

Each node's height is computed exactly once, during the same pass that also checks its balance, with no node's subtree ever measured more than one time.

### Dry run for root 3, children 9 and 20, 20 has children 15 and 7

| Node | Height Computed | Balance Checked |
|---|---|---|
| 9, 15, 7 (leaves) | height 1 each | trivially balanced |
| 20 | height 2, from its two height 1 children | balanced, difference 0 |
| 3, the root | height 3, from child heights 1 and 2 | balanced, difference 1 |

![](../images/balanced-binary-tree/1786176726692-747273448.png)

*Height and balance are both determined in the same single bottom up traversal*

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

struct TreeNode {
    int val;
    TreeNode *left, *right;
    TreeNode(int v) : val(v), left(nullptr), right(nullptr) {}
};

int checkHeight(TreeNode* node) {
    if (!node) return 0;
    int leftHeight = checkHeight(node->left);
    if (leftHeight == -1) return -1;                 // left subtree already found unbalanced
    int rightHeight = checkHeight(node->right);
    if (rightHeight == -1) return -1;                 // right subtree already found unbalanced
    if (abs(leftHeight - rightHeight) > 1) return -1;   // imbalance found right here
    return 1 + max(leftHeight, rightHeight);
}

bool isBalanced(TreeNode* root) {
    return checkHeight(root) != -1;
}
```

**java**

```java
public class Main {
    static class TreeNode {
        int val;
        TreeNode left, right;
        TreeNode(int v) { val = v; }
    }

    int checkHeight(TreeNode node) {
        if (node == null) return 0;
        int leftHeight = checkHeight(node.left);
        if (leftHeight == -1) return -1;                  // left subtree already found unbalanced
        int rightHeight = checkHeight(node.right);
        if (rightHeight == -1) return -1;                  // right subtree already found unbalanced
        if (Math.abs(leftHeight - rightHeight) > 1) return -1;   // imbalance found right here
        return 1 + Math.max(leftHeight, rightHeight);
    }

    boolean isBalanced(TreeNode root) {
        return checkHeight(root) != -1;
    }
}
```

**python**

```python
class TreeNode:
    def __init__(self, val, left=None, right=None):
        self.val = val
        self.left = left
        self.right = right


def check_height(node):
    if not node:
        return 0
    left_height = check_height(node.left)
    if left_height == -1:
        return -1                    # left subtree already found unbalanced
    right_height = check_height(node.right)
    if right_height == -1:
        return -1                    # right subtree already found unbalanced
    if abs(left_height - right_height) > 1:
        return -1                    # imbalance found right here
    return 1 + max(left_height, right_height)


def is_balanced(root):
    return check_height(root) != -1
```

### Why This Works

Using minus one as a special signal for imbalance means that once any part of the tree is found unbalanced, that information propagates immediately upward without any further unnecessary height computation. Since each node's height is computed exactly once, from its own already computed children, no subtree is ever measured more than a single time across the whole traversal.

> **Note**
> 
> **Time:** O(n), visiting every node exactly once.  
> **Space:** O(h), for the recursion stack, where h is the height of the tree.

---

## 10. Complexity Comparison

![](../images/balanced-binary-tree/1786176727390-205606356.png)

*A single bottom up pass computes height and checks balance together, with no repeated work*

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Separate height and balance checks | O of n squared worst case | O(n) | Correct but slow for skewed trees due to repeated height calculations. |
| Combined bottom up height and balance | O(n) | O(h) | This is the expected solution for this problem. |

---

## 11. Key Takeaways

This problem is a classic example of the difference between a naive recursive solution that looks correct and an optimized one that avoids hidden repeated work by combining two computations into one pass.

### Common Mistakes

- Checking balance only at the root, forgetting that every node in the tree must independently satisfy the balance condition.
- Calling a separate height function inside the balance check, which is exactly what causes the repeated work in the brute force version.
- Using a sentinel value like minus one incorrectly, confusing it with a legitimate height value somewhere in the logic.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| Empty tree | Trivially balanced, the answer is true. |
| Single node tree | Trivially balanced, both subtrees have height 0. |
| A deeply skewed tree, every node with only one child | Correctly detected as unbalanced at the very first node where the imbalance appears. |

### Interview Tips

Point out explicitly that the naive version recomputes height repeatedly, since spotting and fixing this hidden inefficiency is exactly what interviewers are testing for in this classic problem.

> **Note**
> 
> If the interviewer asks **"how would you use a pair or a small struct instead of a sentinel value"**, think: return both the height and a boolean balanced flag together from the helper function, avoiding the need for a special minus one signal, at the cost of slightly more verbose code.

### Interview Follow-up Questions

- How would you find the actual node where the tree first becomes unbalanced?
- How would you convert an unbalanced binary search tree into a balanced one?
- Can you solve this iteratively instead of recursively, using an explicit stack?

### Pattern Connections

- Maximum Depth of Binary Tree, whose height calculation is the core building block reused here.
- Diameter of Binary Tree, which uses this same combined bottom up height computation technique to track an additional property alongside height.

> **Note**
> 
> Brute force: O of n squared time, O(n) space. Optimized: O(n) time, O(h) space.

---

## 12. Final Summary

- **Pattern:** bottom up recursion, computing subtree height and checking balance together in one pass.
- **Core Idea:** since a node's height only depends on its own subtree, computing it once from the bottom up and checking balance alongside it avoids repeated calculation.
- **Time:** O of n squared for the brute force, O(n) for the optimized version.
- **Space:** O(n) for the brute force, O(h) for the optimized version.
- **Most Important Observation:** separating height computation from balance checking into two passes is what silently causes the brute force's repeated work.
- **Interview Difficulty:** easy to medium, a classic lesson in spotting hidden repeated recursive work.
- **One line memory trick:** compute height and check balance together, bottom up, signalling imbalance immediately once found.

---

# Practice in the code editor

## Problem

Given a binary tree, determine if it is height-balanced.

A height-balanced binary tree is a binary tree in which the depth of the two subtrees of every node never differs by more than one.

The height of an empty subtree is 0, and the height of a node is 1 plus the larger of the heights of its two subtrees. The condition must hold at every node, not only at the root: a tree whose root looks balanced can still fail lower down. An empty tree is balanced.

Input format: a single line with the tree in level order (the same order LeetCode uses), values separated by spaces, with null for a missing child. Trailing null values may be left out.

Output format: print true if the tree is height-balanced, otherwise print false.

## Examples

**Example 1**

```
Input:  root = [3,9,20,null,null,15,7]
Output: true
```

At the root, the left subtree (9) has height 1 and the right subtree (20 with children 15 and 7) has height 2. Every other node is also within 1, so the tree is balanced.
**Example 2**

```
Input:  root = [1,2,2,3,3,null,null,4,4]
Output: false
```

At the root, the left subtree has height 3 (1 -> 2 -> 3 -> 4) but the right subtree has height 1. The difference is 2, so the tree is not balanced.
**Example 3**

```
Input:  root = [1,2,null,3]
Output: false
```

Node 1 has a left subtree of height 2 (2 -> 3) and an empty right subtree of height 0, so the tree is not balanced.

## Constraints

- `The number of nodes in the tree is in the range [0, 5000]`
- `-10^4 <= Node.val <= 10^4`

## Hints

<details><summary>Hint 1</summary>

Compute heights bottom-up in one pass.

</details>

<details><summary>Hint 2</summary>

Return a sentinel like -1 as soon as any subtree is unbalanced.

</details>

<details><summary>Hint 3</summary>

Compare left and right heights at every node.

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
true
```

