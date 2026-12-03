# Lowest Common Ancestor of a Binary Search Tree

Difficulty: **Intermediate** · Level 2 · 7 min read · Tags: trees, bst · Category: Bst Ordered Set

> Comparing two full root to node paths versus a single direct walk down guided by BST ordering.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/lowest-common-ancestor-of-bst  
Code editor: https://algorithmxlr8.io/solve-dsa/lowest-common-ancestor-of-bst

## Lowest Common Ancestor of a BST

## 1. Problem Statement

**Problem Summary:** Given the root of a binary search tree and two of its nodes p and q, return their lowest common ancestor, the deepest node in the tree that has both p and q as descendants, where a node is allowed to be a descendant of itself.

![](../images/lowest-common-ancestor-of-bst/1786174783767-914338685.png)

*What goes in, what comes out*

| Field | Detail |
|---|---|
| Input | root, the root of a binary search tree, and p, q, two nodes known to exist in that tree. |
| Output | The node that is the lowest common ancestor of p and q. |
| Constraint | This is specifically a binary search tree, meaning every node's left subtree holds smaller values and its right subtree holds larger values. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Direct downward walk using BST ordering, comparing both target values against the current node to decide which direction to move. |
| Difficulty | Intermediate |
| Tags | Trees, Binary Search Tree |
| Interview Focus | Recognising that the BST property alone tells us exactly which subtree the answer must live in, without needing a general tree lowest common ancestor algorithm. |

---

## 3. Understand the Problem

In a general binary tree, finding the lowest common ancestor usually needs exploring both subtrees. In a binary search tree, the ordering of values gives a much more direct way to know which single direction to move in.

> **Imagine every node's value placed on a number line, with a tree structure layered on top that respects this order. Starting from the root, if both target values are less than the current node, the split point must be further to the left. If both are greater, it must be further to the right. The very first point where they stop agreeing on a direction is exactly where their paths split apart.**
> 
> Analogy: Finding Where Two Paths Split On A Sorted Number Line

![](../images/lowest-common-ancestor-of-bst/1786174784871-537675281.png)

*The lowest common ancestor of 2 and 4 is 2 itself, since 4 sits inside 2's own subtree*

---

## 4. Understand with Examples

### Example: BST with root 6, left child 2, right child 8, and 2 has children 0 and 4, p equal to 2, q equal to 8

| Step | Result |
|---|---|
| At root 6, p is smaller, q is larger, values split | 6 is the answer |

### Example: same tree, p equal to 2, q equal to 4

| Step | Result |
|---|---|
| At root 6, both 2 and 4 are smaller, move left to node 2 | continue searching |
| At node 2, p equals this node itself | 2 is the answer |

### Edge case: p is an ancestor of q, or the other way around

Since a node is considered a descendant of itself, whenever one of the two targets is found while walking down, that node itself is immediately the lowest common ancestor.

---

## 5. How Should We Think?

The brute force idea of tracing full paths from the root to each target works on any tree, but the binary search tree structure allows something far more direct.

> 💡 **How Should We Think?**
> 
> Observation 1: At any node during the walk down, if both target values are smaller than the current node's value, the lowest common ancestor must be somewhere in the left subtree, since both targets live there.  
>   
> Observation 2: Symmetrically, if both target values are larger, the lowest common ancestor must be in the right subtree.  
>   
> Observation 3: The moment the two target values are no longer both smaller or both larger, meaning one is smaller and the other larger, or one of them equals the current node exactly, the paths to p and q have just split, or one has reached the other, so the current node is the lowest common ancestor.  
>   
> Observation 4: This means the search only ever needs to move in a single direction at each step, down the tree, never needing to explore both subtrees or backtrack.

![](../images/lowest-common-ancestor-of-bst/1786174785699-232657950.png)

*The BST ordering directly points toward which side the ancestor must be on*

Using the BST ordering to choose a single direction at every step is what avoids ever needing to explore both subtrees.

---

## 6. Brute Force Solution

Find the complete path from the root down to p, and separately the complete path from the root down to q, then compare the two paths to find the last node they share.

### Step by step algorithm

- Walk from the root to p, recording every node visited along the way.
- Walk from the root to q, recording every node visited along the way.
- Compare the two recorded paths from the start, the last node where they still agree is the lowest common ancestor.

![](../images/lowest-common-ancestor-of-bst/1786174786515-94748576.png)

*Brute force, find both root to node paths, then compare them directly*

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

struct TreeNode {
    int val;
    TreeNode *left, *right;
    TreeNode(int v) : val(v), left(nullptr), right(nullptr) {}
};

bool findPath(TreeNode* node, int target, vector<TreeNode*>& path) {
    if (!node) return false;
    path.push_back(node);
    if (node->val == target) return true;
    bool found = (target < node->val) ? findPath(node->left, target, path)
                                       : findPath(node->right, target, path);
    if (!found) path.pop_back();
    return found;
}

TreeNode* lowestCommonAncestor(TreeNode* root, TreeNode* p, TreeNode* q) {
    vector<TreeNode*> pathP, pathQ;
    findPath(root, p->val, pathP);
    findPath(root, q->val, pathQ);
    TreeNode* answer = root;
    for (int i = 0; i < (int)min(pathP.size(), pathQ.size()); i++) {
        if (pathP[i] == pathQ[i]) answer = pathP[i];
        else break;
    }
    return answer;
}
```

**java**

```java
import java.util.*;

public class Main {
    static class TreeNode {
        int val;
        TreeNode left, right;
        TreeNode(int v) { val = v; }
    }

    boolean findPath(TreeNode node, int target, List<TreeNode> path) {
        if (node == null) return false;
        path.add(node);
        if (node.val == target) return true;
        boolean found = (target < node.val) ? findPath(node.left, target, path)
                                             : findPath(node.right, target, path);
        if (!found) path.remove(path.size() - 1);
        return found;
    }

    TreeNode lowestCommonAncestor(TreeNode root, TreeNode p, TreeNode q) {
        List<TreeNode> pathP = new ArrayList<>(), pathQ = new ArrayList<>();
        findPath(root, p.val, pathP);
        findPath(root, q.val, pathQ);
        TreeNode answer = root;
        for (int i = 0; i < Math.min(pathP.size(), pathQ.size()); i++) {
            if (pathP.get(i) == pathQ.get(i)) answer = pathP.get(i);
            else break;
        }
        return answer;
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


def find_path(node, target, path):
    if not node:
        return False
    path.append(node)
    if node.val == target:
        return True
    found = find_path(node.left, target, path) if target < node.val else find_path(node.right, target, path)
    if not found:
        path.pop()
    return found


def lowest_common_ancestor(root, p, q):
    path_p, path_q = [], []
    find_path(root, p.val, path_p)
    find_path(root, q.val, path_q)
    answer = root
    for a, b in zip(path_p, path_q):
        if a is b:
            answer = a
        else:
            break
    return answer
```

### Why the code is written this way

- Building each path top down naturally follows how a tree is normally traversed from the root.
- Comparing the two paths from the start, stopping at the first difference, correctly finds the deepest shared node.

---

## 7. Analyze the Brute Force

This correctly finds the lowest common ancestor, since the last matching node in both root to target paths is, by definition, the deepest shared ancestor.

> **Note**
> 
> **Time:** O(h), where h is the height of the tree, to build each path.  
> **Space:** O(h), for storing both paths.

**Limitation:** storing two full paths is extra bookkeeping that is not actually necessary, since the binary search tree property alone can guide a single direct walk to the answer.

---

## 8. Optimize the Solution

> 💡 **Why A Single Direct Walk Is Enough**
> 
> Why storing full paths is unnecessary: in a binary search tree, comparing the two target values against the current node's value already reveals whether both lie to the left, both lie to the right, or the paths have just split, without needing to remember anything about earlier nodes.  
>   
> What changes: walk down from the root a single time, moving left if both targets are smaller, moving right if both targets are larger, and stopping the moment they are not both on the same side, since that node is the answer.

Starting at the root, compare both p and q against the current node. If both are smaller, move to the left child. If both are larger, move to the right child. Otherwise, meaning the values are split across this node, or one of them equals this node exactly, this node is the lowest common ancestor.

---

## 9. Optimized Solution

The walk always moves in exactly one direction at each step, following whichever side both targets currently agree on, until they no longer agree.

### Dry run for root 6, left child 2, right child 8, 2 has children 0 and 4, p equal to 2, q equal to 4

| Current Node | Comparison | Action |
|---|---|---|
| 6 | both 2 and 4 are smaller | move left to node 2 |
| 2 | 2 equals this node | stop, this node is the answer |

![](../images/lowest-common-ancestor-of-bst/1786174787119-588008369.png)

*The moment the two targets fall on opposite sides, the current node is the answer*

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

struct TreeNode {
    int val;
    TreeNode *left, *right;
    TreeNode(int v) : val(v), left(nullptr), right(nullptr) {}
};

TreeNode* lowestCommonAncestor(TreeNode* root, TreeNode* p, TreeNode* q) {
    TreeNode* current = root;
    while (current) {
        if (p->val < current->val && q->val < current->val) {
            current = current->left;               // both targets are smaller
        } else if (p->val > current->val && q->val > current->val) {
            current = current->right;               // both targets are larger
        } else {
            return current;                          // split point, or one target equals this node
        }
    }
    return nullptr;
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

    TreeNode lowestCommonAncestor(TreeNode root, TreeNode p, TreeNode q) {
        TreeNode current = root;
        while (current != null) {
            if (p.val < current.val && q.val < current.val) {
                current = current.left;                // both targets are smaller
            } else if (p.val > current.val && q.val > current.val) {
                current = current.right;                // both targets are larger
            } else {
                return current;                          // split point, or one target equals this node
            }
        }
        return null;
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


def lowest_common_ancestor(root, p, q):
    current = root
    while current:
        if p.val < current.val and q.val < current.val:
            current = current.left            # both targets are smaller
        elif p.val > current.val and q.val > current.val:
            current = current.right           # both targets are larger
        else:
            return current                    # split point, or one target equals this node
    return None
```

### Why This Works

The binary search tree property guarantees that if both targets are smaller than the current node, they must both be reachable only through the left subtree, and symmetrically for the right subtree. The walk keeps moving in the one direction both targets agree on, and the very first node where they no longer agree, or where one of them is the node itself, must be the deepest node that still has both of them as descendants, which is exactly the definition of the lowest common ancestor.

> **Note**
> 
> **Time:** O(h), where h is the height of the tree, a single walk down from the root.  
> **Space:** O(1), only a couple of pointers are used, no path is stored.

---

## 10. Complexity Comparison

![](../images/lowest-common-ancestor-of-bst/1786174787849-693363219.png)

*The BST property alone is enough to walk directly to the answer*

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Find both paths, compare them | O(h) | O(h) | Correct, and also works on a general tree, not just a BST. |
| Single direct walk using BST ordering | O(h) | O(1) | This is the expected solution, taking full advantage of the BST property. |

---

## 11. Key Takeaways

This problem shows how a specific data structure property, here the BST ordering, can turn a general algorithm into a much simpler and more memory efficient one.

### Common Mistakes

- Using a general tree lowest common ancestor algorithm here, which works correctly but misses the simpler, more efficient solution the BST property allows.
- Comparing node references instead of values when checking whether a target has been reached, which can cause subtle bugs if node objects are recreated.
- Forgetting that a node can be its own ancestor, which matters when one target sits directly on the path to the other.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| p is an ancestor of q | p itself is returned as the answer, since a node is considered its own descendant. |
| p and q are the same node | That node itself is the answer. |
| p and q are on directly opposite sides of the root | The root itself is the lowest common ancestor. |

### Interview Tips

Explicitly mention that this solution relies on the tree being a binary search tree, and that a general binary tree would need a different, typically recursive, approach exploring both subtrees.

> **Note**
> 
> If the interviewer asks **"how would this change for a general binary tree, not a BST"**, think: without ordering to rely on, both subtrees must be searched, and the node where p and q are found in different subtrees, or where one of them is found directly, becomes the answer.

### Interview Follow-up Questions

- How would you solve this same problem for a general binary tree, without the BST property?
- How would you solve this iteratively instead of recursively, and does the BST version need recursion at all?
- What changes if the tree could contain duplicate values?

### Pattern Connections

- Lowest Common Ancestor of a Binary Tree, the general version of this problem without the BST ordering shortcut.
- Search in a Binary Search Tree, which uses the exact same single direction walk based on comparing values against the current node.

> **Note**
> 
> Brute force: O(h) time, O(h) space. Optimized: O(h) time, O(1) space.

---

## 12. Final Summary

- **Pattern:** single direct downward walk, using BST ordering to choose the one correct direction at each step.
- **Core Idea:** move toward whichever side both targets currently agree on, stopping the moment they split apart or one of them is reached directly.
- **Time:** O(h) for both solutions, where h is the height of the tree.
- **Space:** O(h) for the path based brute force, O(1) for the optimized direct walk.
- **Most Important Observation:** the BST property alone is enough to know which single subtree the answer must be in, no exploration of both sides is ever needed.
- **Interview Difficulty:** easy to medium, this is a common introduction to using a data structure's specific properties to simplify a general algorithm.
- **One line memory trick:** follow the side both targets agree on, stop the instant they split.

---

# Practice in the code editor

## Problem

Given a binary search tree (BST), find the lowest common ancestor (LCA) node of two given nodes in the BST.

According to the definition of LCA on Wikipedia: "The lowest common ancestor is defined between two nodes p and q as the lowest node in T that has both p and q as descendants (where we allow a node to be a descendant of itself)."

In a BST every value in the left subtree of a node is smaller than the node's value, and every value in the right subtree is larger. This means the LCA is the first node on the path from the root whose value lies between p and q (inclusive): while both p and q are smaller than the current node, the LCA is in the left subtree, and while both are larger, it is in the right subtree. If one of the nodes is an ancestor of the other, that ancestor is the answer.

Input format: The first line contains the tree in level order, with values separated by single spaces and the word null standing for a missing child. The second line contains two integers, the values of p and q.

Output format: Print a single integer, the value of the lowest common ancestor node.

## Examples

**Example 1**

```
Input:  root = [6,2,8,0,4,7,9,null,null,3,5], p = 2, q = 8
Output: 6
```

The LCA of nodes 2 and 8 is 6: 2 is smaller than 6 and 8 is larger, so the paths to them split at the root.
**Example 2**

```
Input:  root = [6,2,8,0,4,7,9,null,null,3,5], p = 2, q = 4
Output: 2
```

The LCA of nodes 2 and 4 is 2, since 4 is in the subtree of 2 and a node can be a descendant of itself according to the LCA definition.
**Example 3**

```
Input:  root = [6,2,8,0,4,7,9,null,null,3,5], p = 3, q = 5
Output: 4
```

Both 3 and 5 are smaller than 6, so go left to 2. Both are larger than 2, so go right to 4. Now 3 < 4 < 5, so the paths split here and the LCA is 4.

## Constraints

- `The number of nodes in the tree is in the range [2, 10^5]`
- `-10^9 <= Node.val <= 10^9`
- `All Node.val are unique`
- `p != q`
- `p and q will exist in the BST`

## Hints

<details><summary>Hint 1</summary>

Use the BST ordering instead of searching both subtrees.

</details>

<details><summary>Hint 2</summary>

If both values are smaller than the node, go left; if both are larger, go right.

</details>

<details><summary>Hint 3</summary>

Otherwise the paths split here, so this node is the answer.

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
6 2 8 0 4 7 9 null null 3 5
2 8
```

Expected output:

```
6
```

