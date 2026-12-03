# Inorder Successor in BST

Difficulty: **Intermediate** · Level 2 · 8 min read · Tags: trees, bst · Category: Bst Ordered Set

> A full inorder traversal with a lookup versus following BST ordering directly through two clear cases.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/inorder-successor-in-bst  
Code editor: https://algorithmxlr8.io/solve-dsa/inorder-successor-in-bst

## 1. Problem Statement

**Problem Summary:** Given the root of a binary search tree and a node p in it, return the inorder successor of p, meaning the node with the smallest value that is still strictly greater than p's value. If p has no successor, return nothing.

![](../images/inorder-successor-in-bst/1786174793949-163477769.png)

*What goes in, what comes out*

| Field | Detail |
|---|---|
| Input | root, the root of a binary search tree, and p, a node known to exist in that tree. |
| Output | The node that comes immediately after p in the tree's sorted, inorder order, or nothing if p is the largest value in the tree. |
| Constraint | The tree is a valid binary search tree, so its inorder traversal is always in strictly increasing order. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | BST ordering split into two cases, one for when the node has a right subtree, one for when it does not. |
| Difficulty | Intermediate |
| Tags | Trees, Binary Search Tree |
| Interview Focus | Handling both cases correctly, especially the case where the successor is not below the node at all, but somewhere above it among its ancestors. |

---

## 3. Understand the Problem

Because a BST's inorder traversal is always sorted, the successor of a node is simply the next value in that sorted order. Finding it directly, without a full traversal, depends on whether the node has a right subtree or not.

> **Imagine people standing in a queue sorted by height, but arranged as a tree shaped seating chart rather than a straight line. Finding who stands right after a given person in height order can be done by looking at specific nearby seats, rather than walking past everyone in the entire chart.**
> 
> Analogy: Finding The Next Person In A Sorted Queue Without Counting Everyone

![](../images/inorder-successor-in-bst/1786174794567-655876920.png)

*The successor of 3 is 4, the next larger value in sorted order*

---

## 4. Understand with Examples

### Example: BST with root 2, right child 3, 3 has right child 4, p equal to 3

| Step | Result |
|---|---|
| p has a right child, 4 | move right, then as far left as possible inside that subtree |
| 4 has no left child | 4 is the successor |

### Example: same tree, p equal to 4

| Step | Result |
|---|---|
| p has no right child | walk down from the root, remembering the last left turn |
| No left turn ever leads toward or past 4 | there is no successor |

### Edge case: p is the largest value in the entire tree

Since there is no value greater than p anywhere in the tree, the correct answer is that no successor exists.

---

## 5. How Should We Think?

A full inorder traversal followed by a lookup works, but it visits the entire tree just to answer a question about one specific neighbouring value. The BST structure allows a much more direct answer.

> 💡 **How Should We Think?**
> 
> Observation 1: If p has a right subtree, its successor must be the smallest value in that subtree, since every value there is greater than p, and the smallest of those is the very next one in sorted order. The smallest value in any subtree is always found by going as far left as possible.  
>   
> Observation 2: If p has no right subtree, its successor cannot be below it at all, since nothing below p that is not in a right subtree could be greater than p. The successor must instead be found among p's ancestors.  
>   
> Observation 3: Walking down from the root toward p, every time the walk turns left, meaning p's value is smaller than the current node, that current node is a candidate successor, since it is the smallest ancestor seen so far that is still greater than p.  
>   
> Observation 4: By the time the walk reaches p, the last remembered left turn candidate, if any, is exactly the correct successor.

![](../images/inorder-successor-in-bst/1786174795349-671397227.png)

*Two different cases, depending on whether the node has a right child at all*

Splitting the problem into these two clear cases, using the right subtree when it exists, and tracking the last left turn otherwise, avoids ever needing to look at the whole tree.

---

## 6. Brute Force Solution

Perform a full inorder traversal of the entire tree, collecting every value in sorted order, then find p in that list and return the value right after it.

### Step by step algorithm

- Traverse the tree using inorder traversal, collecting nodes in sorted order.
- Find the position of p within that sorted list.
- Return the node immediately after it, or nothing if p was the last node.

![](../images/inorder-successor-in-bst/1786174796016-444437682.png)

*Brute force, a full inorder traversal, then a simple lookup for the next value*

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

struct TreeNode {
    int val;
    TreeNode *left, *right;
    TreeNode(int v) : val(v), left(nullptr), right(nullptr) {}
};

void inorder(TreeNode* node, vector<TreeNode*>& out) {
    if (!node) return;
    inorder(node->left, out);
    out.push_back(node);
    inorder(node->right, out);
}

TreeNode* inorderSuccessor(TreeNode* root, TreeNode* p) {
    vector<TreeNode*> sortedNodes;
    inorder(root, sortedNodes);
    for (int i = 0; i < (int)sortedNodes.size(); i++) {
        if (sortedNodes[i] == p) {
            return (i + 1 < (int)sortedNodes.size()) ? sortedNodes[i + 1] : nullptr;
        }
    }
    return nullptr;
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

    void inorder(TreeNode node, List<TreeNode> out) {
        if (node == null) return;
        inorder(node.left, out);
        out.add(node);
        inorder(node.right, out);
    }

    TreeNode inorderSuccessor(TreeNode root, TreeNode p) {
        List<TreeNode> sortedNodes = new ArrayList<>();
        inorder(root, sortedNodes);
        for (int i = 0; i < sortedNodes.size(); i++) {
            if (sortedNodes.get(i) == p) {
                return (i + 1 < sortedNodes.size()) ? sortedNodes.get(i + 1) : null;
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


def inorder(node, out):
    if not node:
        return
    inorder(node.left, out)
    out.append(node)
    inorder(node.right, out)


def inorder_successor(root, p):
    sorted_nodes = []
    inorder(root, sorted_nodes)
    for i, node in enumerate(sorted_nodes):
        if node is p:
            return sorted_nodes[i + 1] if i + 1 < len(sorted_nodes) else None
    return None
```

### Why the code is written this way

- Inorder traversal is used specifically because it produces BST values in sorted order, matching exactly the ordering the successor is defined by.
- Searching the resulting list for p and returning the next entry directly matches the definition of an inorder successor.

---

## 7. Analyze the Brute Force

This always finds the correct successor, since the inorder traversal is guaranteed to produce every value in exactly sorted order for a valid BST.

> **Note**
> 
> **Time:** O(n), visiting every node in the tree to build the sorted list.  
> **Space:** O(n), for the list of every node in the tree.

**Limitation:** the entire tree is traversed even though the answer only ever depends on a small, specific part of it, either a subtree or a path of ancestors.

---

## 8. Optimize the Solution

> 💡 **Why Following BST Ordering Directly Is Enough**
> 
> Why a full traversal is unnecessary: the successor of p only ever depends on p's right subtree, if it has one, or on a specific path of ancestors, if it does not, never on unrelated parts of the tree.  
>   
> What changes: if p has a right child, go there once, then keep moving left to find that subtree's smallest value. If p has no right child, walk down from the root toward p, remembering the most recent node where the walk turned left, which becomes the answer once p is reached.

Check if p has a right child. If it does, move to that right child, then repeatedly move left as far as possible, and that final node is the successor. If p has no right child, walk down from the root comparing p's value against each node, moving left or right accordingly, and every time the walk moves left, remember that node as the current best candidate. Once p is reached, the last remembered candidate is the successor.

---

## 9. Optimized Solution

Only a single path is ever visited, either downward into a subtree, or downward from the root along the path toward p.

### Dry run for BST with root 2, right child 3, 3 has right child 4, p equal to 4

| Step | Comparison | Action |
|---|---|---|
| p has no right child | must search from the root instead | start walking down |
| at root 2 | 4 is larger | move right, no candidate update |
| at 3 | 4 is larger | move right, no candidate update |
| reach p, which is 4 | no left turn was ever taken | no successor exists |

![](../images/inorder-successor-in-bst/1786174796632-353817642.png)

*The successor of a node with a right subtree is always its right subtree's leftmost node*

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

struct TreeNode {
    int val;
    TreeNode *left, *right;
    TreeNode(int v) : val(v), left(nullptr), right(nullptr) {}
};

TreeNode* inorderSuccessor(TreeNode* root, TreeNode* p) {
    if (p->right) {
        TreeNode* node = p->right;
        while (node->left) node = node->left;    // smallest value in the right subtree
        return node;
    }
    TreeNode* successor = nullptr;
    TreeNode* current = root;
    while (current) {
        if (p->val < current->val) {
            successor = current;                  // remember the most recent left turn
            current = current->left;
        } else {
            current = current->right;
        }
    }
    return successor;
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

    TreeNode inorderSuccessor(TreeNode root, TreeNode p) {
        if (p.right != null) {
            TreeNode node = p.right;
            while (node.left != null) node = node.left;   // smallest value in the right subtree
            return node;
        }
        TreeNode successor = null;
        TreeNode current = root;
        while (current != null) {
            if (p.val < current.val) {
                successor = current;                        // remember the most recent left turn
                current = current.left;
            } else {
                current = current.right;
            }
        }
        return successor;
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


def inorder_successor(root, p):
    if p.right:
        node = p.right
        while node.left:
            node = node.left           # smallest value in the right subtree
        return node
    successor = None
    current = root
    while current:
        if p.val < current.val:
            successor = current        # remember the most recent left turn
            current = current.left
        else:
            current = current.right
    return successor
```

### Why This Works

When p has a right subtree, every value there is greater than p, and the smallest such value, found by always moving left, is exactly the next value after p in sorted order. When p has no right subtree, its successor must be an ancestor, specifically the nearest ancestor for which p sits in its left subtree, which is exactly what the last remembered left turn during the walk down from the root captures.

> **Note**
> 
> **Time:** O(h), where h is the height of the tree, for either case.  
> **Space:** O(1), only a couple of pointers are used.

---

## 10. Complexity Comparison

![](../images/inorder-successor-in-bst/1786174797348-82350760.png)

*Using BST ordering directly avoids visiting the whole tree just to find one neighbouring value*

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Full inorder traversal, then lookup | O(n) | O(n) | Correct but visits far more of the tree than necessary. |
| Direct BST ordering, two cases | O(h) | O(1) | This is the expected solution for this problem. |

---

## 11. Key Takeaways

This problem is a strong example of how BST ordering allows a neighbour relationship, like a successor, to be found directly, without a full traversal of the tree.

### Common Mistakes

- Forgetting the case where p has no right child entirely, and only implementing the right subtree case.
- Updating the successor candidate on a right turn instead of a left turn, which is backward from what actually identifies a valid successor ancestor.
- Assuming the successor is always somewhere below p, when it can also be an ancestor above it.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| p is the largest value in the tree | No successor exists, the answer is nothing. |
| p has a right child with no left children of its own | The successor is that right child itself. |
| p is the root and has no right child | The successor is found only if some node further into the tree structure exists with p in its left subtree, otherwise there is none. |

### Interview Tips

Clearly separate the two cases early in the explanation, since interviewers specifically want to see both handled, not just the simpler right subtree case.

> **Note**
> 
> If the interviewer asks **"how would you find the inorder predecessor instead"**, think: the same two cases apply in mirror image, using the left subtree's largest value if it exists, or the last right turn taken while walking down from the root otherwise.

### Interview Follow-up Questions

- How would you find the inorder predecessor of a node instead of its successor?
- How would this problem change if the tree nodes also stored a pointer to their parent?
- Can you solve this without knowing the root, only having access to the node p itself and a parent pointer?

### Pattern Connections

- Binary Search Tree Iterator, which uses a very similar idea to find the next smallest value repeatedly.
- Kth Smallest Element in a BST, which also relies on the BST's inorder traversal producing sorted order.

> **Note**
> 
> Brute force: O(n) time, O(n) space. Optimized: O(h) time, O(1) space.

---

## 12. Final Summary

- **Pattern:** BST ordering split into two cases, using the right subtree when present, or the last left turn from the root otherwise.
- **Core Idea:** the successor is either the smallest value in p's right subtree, or the nearest ancestor for which p lies in its left subtree.
- **Time:** O(n) for the brute force, O(h) for the optimized version.
- **Space:** O(n) for the brute force, O(1) for the optimized version.
- **Most Important Observation:** the successor can be either below p or above it, depending entirely on whether p has a right child.
- **Interview Difficulty:** medium, correctly handling both cases together is what separates a complete solution from a partial one.
- **One line memory trick:** right child exists, go right then all the way left, otherwise remember the last left turn from the root.

---

# Practice in the code editor

## Problem

Given the root of a binary search tree and a node p in it, return the in-order successor of that node in the BST. If the given node has no in-order successor in the tree, return null.

The successor of a node p is the node with the smallest key greater than p.val.

Notes:
- In-order traversal of a BST visits the values in increasing order, so the successor is the node visited right after p.
- The successor can be in the right subtree of p, or it can be an ancestor of p when p has no right child.
- The node with the largest value in the tree has no successor.

Input format: the first line contains the tree in level order, values separated by spaces, with null for a missing child. The second line contains the value of p, which is a value present in the tree.

Output format: print the value of the successor node, or null if p has no in-order successor.

## Examples

**Example 1**

```
Input:  root = [2,1,3], p = 1
Output: 2
```

1's in-order successor node is 2: the in-order traversal is 1, 2, 3 and 2 comes right after 1.
**Example 2**

```
Input:  root = [5,3,6,2,4,null,null,1], p = 6
Output: null
```

There is no in-order successor of the current node, so the answer is null.
**Example 3**

```
Input:  root = [20,8,22,4,12,null,null,null,null,10,14], p = 14
Output: 20
```

Node 14 has no right child. Walking up, 14 is in the right subtree of 12 and of 8, and 8 is the left child of 20, so the next larger value is 20.

## Constraints

- `The number of nodes in the tree is in the range [1, 10^4]`
- `-10^5 <= Node.val <= 10^5`
- `All Nodes will have unique values`

## Hints

<details><summary>Hint 1</summary>

The successor is the smallest value larger than p.

</details>

<details><summary>Hint 2</summary>

Walk from the root: when a node is larger than p, remember it and go left.

</details>

<details><summary>Hint 3</summary>

Otherwise go right. The last remembered node is the answer.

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
1
```

Expected output:

```
2
```

