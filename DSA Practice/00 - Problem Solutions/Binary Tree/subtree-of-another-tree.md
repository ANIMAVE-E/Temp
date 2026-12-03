# Subtree of Another Tree

Difficulty: **Beginner** · Level 1 · 8 min read · Tags: tree, recursion, dfs · Category: Binary Tree

> Brute force to optimized: serialization plus substring search versus a direct recursive same-tree check at every node.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/subtree-of-another-tree  
Code editor: https://algorithmxlr8.io/solve-dsa/subtree-of-another-tree

## 1. Problem Statement

**Problem Summary:** Given the roots of two binary trees, root and subRoot, return true if there exists a subtree of root that has the SAME structure and node values as subRoot.

![](../images/subtree-of-another-tree/1785430323687-536690245.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | root, subRoot (two binary tree roots) |
| Output | true if some node's entire subtree within root exactly matches subRoot |
| Goal | Visit every node of root, checking if its subtree structurally equals subRoot at each |
| Constraints | Up to 2000 nodes in root, up to 1000 in subRoot |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Does one tree appear as an exact subtree of another?" | A recursive descent over root, checking at every visited node whether its full subtree structurally equals subRoot (a helper "same tree" comparison) |

---

## 3. Understand the Problem

root contains subRoot as a subtree exactly when SOME node in root, together with everything beneath it, is structurally and value-wise IDENTICAL to subRoot. Checking this requires two nested ideas: a helper function that checks if two trees are exactly identical, and an outer traversal trying that helper at every node of root.

> **Analogy: Finding an Exact Matching Branch Within a Larger Tree**
> 
> Picture searching a large tree for a branch that, taken as its own standalone tree, is an exact match (same shape, same labels) to a given smaller sample tree. Every branching point of the large tree needs to be checked as a possible starting point for this exact match.

![](../images/subtree-of-another-tree/1785430325455-107519391.png)

*Visit every node of root, checking if that node's entire subtree exactly equals subRoot*

---

## 4. Understand with Examples

### Example: root = [3, 4, 5, 1, 2], subRoot = [4, 1, 2]

Result: true. The subtree rooted at node 4 (with children 1 and 2) matches subRoot exactly.

### Example: root = [3, 4, 5, 1, 2, null, null, null, null, 0], subRoot = [4, 1, 2]

Result: false. Node 4's subtree now has an extra node (0 under 2), so it no longer exactly matches subRoot.

---

## 5. How Should We Think?

> 💡 **Building the Intuition**
> 
> Observation 1: Checking if two ENTIRE trees are identical is a straightforward recursive comparison: both null (match), or both non-null with equal values and recursively identical left and right subtrees.  
>   
> Observation 2: root contains subRoot as a subtree exactly when this "identical trees" check succeeds for SOME node of root paired with subRoot.  
>   
> Observation 3: Trying this check at EVERY node of root (via a normal tree traversal) and returning true the moment any one succeeds directly answers the question.

This leads to two functions working together: isSameTree(a, b) for exact structural equality, and isSubtree(root, subRoot) which tries isSameTree at every node of root.

---

## 6. Brute Force Solution

Serialize both trees into strings (including markers for null children to disambiguate structure), then check if subRoot's serialized string appears as a substring of root's serialized string.

**python**

```python
def serialize(node):
    if node is None:
        return '#'
    return f',{node.val},' + serialize(node.left) + serialize(node.right)   # markers disambiguate structure

def is_subtree_brute(root, sub_root):
    return serialize(sub_root) in serialize(root)              # substring check on serialized forms
```

**java**

```java
// Conceptually: serialize both trees into strings with markers for
// structure (commas and a symbol for null), then check if subRoot's
// string is a substring of root's string. Correct, but relies on a
// substring search (itself a nontrivial algorithm) and extra string
// construction, when a direct recursive comparison is simpler.
```

### Why the code is written this way

- Serializing and using substring search implements the definition cleverly, but indirectly.
- This needs careful marker placement to avoid false positive substring matches, and relies on a separate substring-search algorithm; a direct recursive tree comparison avoids both concerns.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(size of root plus size of subRoot) for serialization, plus O(combined string lengths) for the substring search.  
> **Space:** O(size of root plus size of subRoot) for the serialized strings.

**Limitation:** a direct recursive comparison at every node of root avoids the string construction and substring-search machinery entirely.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Define isSameTree(a, b): both null is a match; exactly one null is not; otherwise, values must match AND both subtrees must recursively match. Define isSubtree(root, subRoot): if root is null, no match is possible, return false; otherwise, return true if isSameTree(root, subRoot) succeeds directly at this node, OR if subRoot is found within root's left subtree, OR within root's right subtree (tried recursively).

Use a direct recursive descent over root, trying an exact "same tree" comparison against subRoot at every visited node.

---

## 9. Optimized Solution

### Dry run for root = [3,4,5,1,2], subRoot = [4,1,2]

| Node visited in root | isSameTree(node, subRoot)? |
|---|---|
| 3 | no (root values 3 vs 4 differ) |
| 4 | YES, structure and values match exactly, return true |

**python**

```python
def is_same_tree(a, b):
    if a is None and b is None:
        return True
    if a is None or b is None:
        return False
    return a.val == b.val and is_same_tree(a.left, b.left) and is_same_tree(a.right, b.right)

def is_subtree(root, sub_root):
    if root is None:
        return False
    if is_same_tree(root, sub_root):                    # try an exact match rooted HERE
        return True
    return is_subtree(root.left, sub_root) or is_subtree(root.right, sub_root)   # or search deeper
```

**java**

```java
public class Main {
    static boolean isSameTree(TreeNode a, TreeNode b) {
        if (a == null && b == null) return true;
        if (a == null || b == null) return false;
        return a.val == b.val && isSameTree(a.left, b.left) && isSameTree(a.right, b.right);
    }

    static boolean isSubtree(TreeNode root, TreeNode subRoot) {
        if (root == null) return false;
        if (isSameTree(root, subRoot)) return true;               // try an exact match rooted HERE
        return isSubtree(root.left, subRoot) || isSubtree(root.right, subRoot);   // or search deeper
    }
}
```

**cpp**

```cpp
bool isSameTree(TreeNode* a, TreeNode* b) {
    if (!a && !b) return true;
    if (!a || !b) return false;
    return a->val == b->val && isSameTree(a->left, b->left) && isSameTree(a->right, b->right);
}

bool isSubtree(TreeNode* root, TreeNode* subRoot) {
    if (!root) return false;
    if (isSameTree(root, subRoot)) return true;                    // try an exact match rooted HERE
    return isSubtree(root->left, subRoot) || isSubtree(root->right, subRoot);    // or search deeper
}
```

### Why This Works

Trying isSameTree at every single node of root (via the outer recursive traversal) guarantees that if ANY node's subtree exactly matches subRoot, it will be found, since every node is eventually visited; the recursive isSameTree helper correctly verifies both structure (matching null patterns) and values at every corresponding position.

> **Time and Space Complexity**
> 
> **Time:** O(size of root times size of subRoot) worst case, since isSameTree can be attempted at every node of root, each costing up to O(size of subRoot).  
> **Space:** O(height of root) recursion depth.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Serialize plus substring search | O(combined sizes) roughly | O(combined sizes) | Clever, but relies on extra substring-search machinery. |
| Direct recursive descent plus same-tree check | O(size of root times size of subRoot) worst case | O(height of root) | The expected, straightforward solution. |

---

## 11. Key Takeaways

Subtree of Another Tree combines two nested recursive ideas cleanly: an exact "same tree" comparison, tried at every node during an outer traversal.

### Common Mistakes

- Checking only value equality at the current node without recursively verifying the FULL subtree structure and values match subRoot exactly.
- Forgetting to also search root's left and right subtrees when the current node itself is not a match.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| subRoot equals root itself entirely | Matches trivially at the very first isSameTree check. |
| subRoot is larger than any subtree of root | Correctly returns false, since isSameTree can never succeed. |

### Interview Tips

Explicitly stating "this needs both an exact-match helper AND an outer traversal trying that helper everywhere" clarifies the two-layer recursive structure needed.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"check if one tree appears as an exact subtree within another"**, think: a same-tree helper, tried at every node of the larger tree.

### Interview Follow-up Questions

- How would you speed this up using tree serialization with proper escaping, or hashing subtree structures (like a Merkle-tree style hash) to compare in O(1) per node instead of O(size of subRoot)?

### Pattern Connections

- Symmetric Tree and Same Tree, both build on the identical "same tree" recursive comparison used here as a helper.

> **Complexity Summary**
> 
> Both approaches are efficient for the given constraints; the direct recursive descent with a same-tree helper is the simpler, more commonly expected interview solution.

---

## 12. Final Summary

- **Pattern:** a same-tree helper, tried at every node during an outer recursive traversal.
- **Core Idea:** root contains subRoot exactly when some node's full subtree structurally and value-wise matches subRoot.
- **Time:** O(size of root times size of subRoot) worst case for the direct approach.
- **Space:** O(height of root) recursion depth.
- **Most Important Observation:** two nested recursive ideas (exact match, and search everywhere) combine cleanly here.
- **Interview Difficulty:** a classic, easy to medium recursive tree problem.
- **One line memory trick:** exact match tried at every node.

---

# Practice in the code editor

## Problem

Given the roots of two binary trees root and subRoot, return true if there is a subtree of root with the same structure and node values of subRoot and false otherwise.

A subtree of a binary tree tree is a tree that consists of a node in tree and all of this node's descendants. The tree tree could also be considered as a subtree of itself.

The match must be complete: the chosen node in root and all of its descendants must line up exactly with subRoot, node for node, with no extra children anywhere. Matching only the top part of a subtree is not enough.

Input format: The first line contains root and the second line contains subRoot. A tree is written as its level-order traversal: node values separated by single spaces, with the word null for a missing child, and trailing nulls left out.

Output format: Print true if subRoot appears as a subtree of root, otherwise print false.

## Examples

**Example 1**

```
Input:  root = [3,4,5,1,2], subRoot = [4,1,2]
Output: true
```

The node with value 4 in root has left child 1 and right child 2 and nothing below them, exactly like subRoot.
**Example 2**

```
Input:  root = [3,4,5,1,2,null,null,null,null,0], subRoot = [4,1,2]
Output: false
```

The node 4 in root has children 1 and 2, but node 2 now has a left child 0. subRoot has no node below 2, so the subtree rooted at 4 is not identical, and no other node of root matches either.

## Constraints

- `The number of nodes in the root tree is in the range [1, 2000]`
- `The number of nodes in the subRoot tree is in the range [1, 1000]`
- `-10^4 <= root.val <= 10^4`
- `-10^4 <= subRoot.val <= 10^4`

## Hints

<details><summary>Hint 1</summary>

Write a helper checking if two trees are exactly identical.

</details>

<details><summary>Hint 2</summary>

Try this helper at every node of root.

</details>

<details><summary>Hint 3</summary>

Return true the moment any node's subtree matches subRoot exactly.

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
3 4 5 1 2
4 1 2
```

Expected output:

```
true
```

