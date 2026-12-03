# Same Tree

Difficulty: **Beginner** · Level 1 · 6 min read · Tags: trees, dfs · Category: Binary Tree

> Serializing both trees to strings versus comparing them directly with a simultaneous recursive traversal.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/same-tree  
Code editor: https://algorithmxlr8.io/solve-dsa/same-tree

## 1. Problem Statement

**Problem Summary:** Given the roots of two binary trees p and q, return true if they are structurally identical and every corresponding pair of nodes holds the same value, and false otherwise.

![](../images/same-tree/1786174779332-612995456.png)

*What goes in, what comes out*

| Field | Detail |
|---|---|
| Input | p and q, the root nodes of two binary trees. |
| Output | A boolean, true if the trees are exactly the same shape with exactly the same values, false otherwise. |
| Constraint | Either tree, or both, may be empty. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Simultaneous recursive traversal, walking both trees together and comparing them node by node. |
| Difficulty | Beginner |
| Tags | Trees, Depth First Search |
| Interview Focus | Handling every combination of a node existing or being null correctly, not just comparing values when both nodes happen to exist. |

---

## 3. Understand the Problem

Two trees are the same only if their overall shape matches exactly, and every node in the same position holds the same value. Checking this means comparing both trees together, position by position, rather than looking at either tree alone.

> **Imagine laying two family trees side by side and checking, at every single position, whether both trees have a person there or both have nobody there, and if both have a person, whether they are the same person. Any mismatch anywhere, in either presence or identity, means the two family trees are not the same.**
> 
> Analogy: Comparing Two Family Trees Branch By Branch

![](../images/same-tree/1786174779964-92792346.png)

*Same shape and same values at every matching position means the trees are identical*

---

## 4. Understand with Examples

### Example: p and q both equal a tree with root 1, left child 2, right child 3

| Step | Result |
|---|---|
| Roots match, left children match, right children match | every position agrees |
| Answer | true |

### Example: p has root 1 with only a left child 2, q has root 1 with only a right child 2

| Step | Result |
|---|---|
| Roots match, but the shapes differ, one has a left child, the other a right child | mismatch found |
| Answer | false |

### Edge case: both trees are empty

Two empty trees are considered the same by definition, since there is nothing in either of them that could differ, so the answer is true.

---

## 5. How Should We Think?

The natural way to compare two trees is to walk through them together, checking one pair of corresponding nodes at a time.

> 💡 **How Should We Think?**
> 
> Observation 1: If both current nodes being compared are null, that part of both trees matches perfectly, since neither tree has anything there.  
>   
> Observation 2: If exactly one of the two current nodes is null and the other is not, the shapes have already diverged, and the trees cannot be the same.  
>   
> Observation 3: If both current nodes exist, their values must match, and then the same comparison must be repeated for their left children together, and separately for their right children together.  
>   
> Observation 4: The trees are the same only if every single one of these comparisons succeeds, all the way down to every leaf and every null child.

![](../images/same-tree/1786174780632-995359237.png)

*Recursively compare node by node, checking both existence and value at every step*

Walking both trees together, checking existence before checking value, covers every possible way the two trees could differ.

---

## 6. Brute Force Solution

Convert each tree into a single string representation using some fixed traversal, then compare the two resulting strings directly.

### Step by step algorithm

- Traverse the first tree, building a string that represents both its shape and its values, using a marker for missing children.
- Do the same for the second tree.
- Compare the two strings, they are equal exactly when the trees are the same.

![](../images/same-tree/1786174781282-345752918.png)

*Brute force, serialize both trees to a string and compare the strings*

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

struct TreeNode {
    int val;
    TreeNode *left, *right;
    TreeNode(int v) : val(v), left(nullptr), right(nullptr) {}
};

void serialize(TreeNode* node, string& out) {
    if (!node) { out += "null,"; return; }
    out += to_string(node->val) + ",";
    serialize(node->left, out);
    serialize(node->right, out);
}

bool isSameTree(TreeNode* p, TreeNode* q) {
    string sp, sq;
    serialize(p, sp);
    serialize(q, sq);
    return sp == sq;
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

    void serialize(TreeNode node, StringBuilder out) {
        if (node == null) { out.append("null,"); return; }
        out.append(node.val).append(",");
        serialize(node.left, out);
        serialize(node.right, out);
    }

    boolean isSameTree(TreeNode p, TreeNode q) {
        StringBuilder sp = new StringBuilder();
        StringBuilder sq = new StringBuilder();
        serialize(p, sp);
        serialize(q, sq);
        return sp.toString().equals(sq.toString());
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


def serialize(node, out):
    if not node:
        out.append("null")
        return
    out.append(str(node.val))
    serialize(node.left, out)
    serialize(node.right, out)


def is_same_tree(p, q):
    sp, sq = [], []
    serialize(p, sp)
    serialize(q, sq)
    return sp == sq
```

### Why the code is written this way

- Including a marker for missing children in the serialized string ensures that shape differences, not just value differences, are captured correctly.
- Comparing the two finished strings directly is simple and reuses ordinary string equality checking.

---

## 7. Analyze the Brute Force

This correctly detects both shape and value differences, since a missing child is explicitly marked, not just skipped silently.

> **Note**
> 
> **Time:** O(n), visiting every node in both trees once to build the serialized strings.  
> **Space:** O(n), for the two serialized strings.

**Limitation:** building two full string representations before comparing them uses noticeably more memory than is really needed, since the trees could instead be compared directly, node by node, stopping the moment any difference is found.

---

## 8. Optimize the Solution

> 💡 **Why Direct Recursive Comparison Is Simpler And Leaner**
> 
> Why building full serialized strings is unnecessary: comparing the trees directly, one pair of nodes at a time, can stop the instant any mismatch is found, without ever needing a complete string representation of either tree.  
>   
> What changes: recursively compare the two trees together directly. At each step, check whether both current nodes are null, whether exactly one is null, or whether both exist with matching values, and only continue into the children if everything so far still matches.

Compare p and q directly. If both are null, they match. If exactly one is null, they do not match. If both exist, check that their values are equal, and that their left children match each other, and that their right children match each other, using the same comparison recursively.

---

## 9. Optimized Solution

The recursion stops immediately at the very first mismatch found anywhere in either tree, without ever needing to look at the rest of either structure.

### Dry run for two identical trees with root 1, left child 2, right child 3

| Comparison | Result |
|---|---|
| Roots, 1 and 1 | match, continue into children |
| Left children, 2 and 2 | match |
| Right children, 3 and 3 | match |
| Overall | true |

![](../images/same-tree/1786174781964-430869911.png)

*Every matching pair of nodes is compared once, following the same shape in both trees*

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

struct TreeNode {
    int val;
    TreeNode *left, *right;
    TreeNode(int v) : val(v), left(nullptr), right(nullptr) {}
};

bool isSameTree(TreeNode* p, TreeNode* q) {
    if (!p && !q) return true;             // both empty at this position
    if (!p || !q) return false;             // exactly one is empty, shapes differ
    if (p->val != q->val) return false;     // values differ
    return isSameTree(p->left, q->left) && isSameTree(p->right, q->right);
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

    boolean isSameTree(TreeNode p, TreeNode q) {
        if (p == null && q == null) return true;    // both empty at this position
        if (p == null || q == null) return false;    // exactly one is empty, shapes differ
        if (p.val != q.val) return false;             // values differ
        return isSameTree(p.left, q.left) && isSameTree(p.right, q.right);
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


def is_same_tree(p, q):
    if not p and not q:
        return True                    # both empty at this position
    if not p or not q:
        return False                   # exactly one is empty, shapes differ
    if p.val != q.val:
        return False                   # values differ
    return is_same_tree(p.left, q.left) and is_same_tree(p.right, q.right)
```

### Why This Works

Every possible way two trees could differ is covered by the three checks, one tree having a node where the other has none, both having nodes with different values, or a difference appearing somewhere deeper in the left or right subtree. Since the recursion only continues when the current pair of nodes matches exactly, reaching the end of the recursion with no false result guarantees the whole trees are identical.

> **Note**
> 
> **Time:** O(n), visiting each node in both trees at most once, and stopping early on the first mismatch.  
> **Space:** O(h), for the recursion stack, where h is the height of the tree.

---

## 10. Complexity Comparison

![](../images/same-tree/1786174782736-291520057.png)

*Direct recursive comparison avoids building any intermediate representation*

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Serialize both trees, compare strings | O(n) | O(n) | Correct but uses more memory than necessary. |
| Direct recursive comparison | O(n) | O(h) | This is the expected solution for this problem. |

---

## 11. Key Takeaways

This problem is a clean introduction to comparing two trees together with a single recursive traversal, a technique reused in many tree equality and symmetry problems.

### Common Mistakes

- Checking only node values without also checking whether a node exists at all, which misses shape differences.
- Comparing children in the wrong order, such as the left child of one tree against the right child of the other.
- Forgetting the immediate true result when both current nodes are null, which is a valid and common base case.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| Both trees empty | Considered the same, the answer is true. |
| One tree empty, the other not | Always false, regardless of the non empty tree's contents. |
| Same values but different shapes | Correctly detected as false, since existence is checked before value. |

### Interview Tips

State the three comparison cases clearly and in order, both null, exactly one null, and both existing, since interviewers want to see that every possible mismatch scenario has been considered explicitly.

> **Note**
> 
> If the interviewer asks **"how would you check if two trees are mirror images instead of identical"**, think: compare the left child of one tree against the right child of the other, and vice versa, instead of comparing matching sides directly.

### Interview Follow-up Questions

- How would you check if one tree is a subtree of another, rather than checking full equality?
- How would you adapt this to check if a tree is symmetric around its own centre?
- Can you solve this iteratively using a stack instead of recursion?

### Pattern Connections

- Symmetric Tree, which compares a tree against a mirrored version of itself using this exact same simultaneous traversal idea.
- Subtree of Another Tree, which reuses this same tree comparison as a helper function inside a larger search.

> **Note**
> 
> Brute force: O(n) time, O(n) space. Optimized: O(n) time, O(h) space.

---

## 12. Final Summary

- **Pattern:** simultaneous recursive traversal, walking both trees together and comparing node by node.
- **Core Idea:** at every position, check that both nodes exist or both are null, and that their values match, before recursing into their children.
- **Time:** O(n) for both solutions.
- **Space:** O(n) for the serialization based brute force, O(h) for the optimized direct comparison.
- **Most Important Observation:** shape differences must be checked separately from value differences, checking only values silently misses missing nodes.
- **Interview Difficulty:** easy, this is often used as a warm up question before harder tree comparison problems.
- **One line memory trick:** both null matches, one null does not, otherwise compare values then recurse into both children.

---

# Practice in the code editor

## Problem

Given the roots of two binary trees p and q, write a function to check if they are the same or not.

Two binary trees are considered the same if they are structurally identical, and the nodes have the same value.

Structurally identical means that for every position in the trees, either both trees have a node there or both have no node there. Having the same values in a different shape is not enough: a node with a left child 2 is different from a node with a right child 2. Two empty trees are the same. A simple recursion compares the two roots, then the two left subtrees, then the two right subtrees.

Input format: the first line is tree p and the second line is tree q. Each tree is given in level order on one line, values separated by spaces, with null for a missing child (the same order LeetCode uses for [1,null,2]).

Output format: print true if the trees are the same, otherwise print false.

## Examples

**Example 1**

```
Input:  p = [1,2,3], q = [1,2,3]
Output: true
```

Both trees have root 1 with left child 2 and right child 3, so they are the same.
**Example 2**

```
Input:  p = [1,2], q = [1,null,2]
Output: false
```

In p the node 2 is the left child of 1, while in q it is the right child. The structures differ.
**Example 3**

```
Input:  p = [1,2,1], q = [1,1,2]
Output: false
```

The shapes match, but the left child is 2 in p and 1 in q, so the values differ.

## Constraints

- `The number of nodes in both trees is in the range [0, 100]`
- `-10^4 <= Node.val <= 10^4`

## Hints

<details><summary>Hint 1</summary>

Two empty trees are the same.

</details>

<details><summary>Hint 2</summary>

If only one is empty, or the values differ, they are not.

</details>

<details><summary>Hint 3</summary>

Otherwise compare the left subtrees and the right subtrees recursively.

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
1 2 3
1 2 3
```

Expected output:

```
true
```

