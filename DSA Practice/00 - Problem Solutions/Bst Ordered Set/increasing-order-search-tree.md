# Increasing Order Search Tree

Difficulty: **Beginner** · Level 4 · 7 min read · Tags: binary-search-tree, binary-tree · Category: Bst Ordered Set

> Brute force to optimized: collecting values and building a new chain versus rewiring existing nodes in place during in-order traversal.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/increasing-order-search-tree  
Code editor: https://algorithmxlr8.io/solve-dsa/increasing-order-search-tree

## 1. Problem Statement

**Problem Summary:** Given the root of a binary search tree, rearrange the tree in in-order so that the resulting tree has no left children, every node has only a right child, forming a single increasing chain.

![](../images/increasing-order-search-tree/1785427374828-179700553.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | root, a BST |
| Output | The same nodes rearranged into a right-leaning chain in sorted order |
| Goal | Rewire nodes in place during an in-order traversal, without creating new nodes |
| Constraints | Up to 100 nodes |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Rearrange into sorted order using tree structure" | In-order traversal visits BST nodes in sorted order already; rewire pointers during this traversal |
| "No new nodes, reuse the existing structure" | Track the previous node visited and set its right pointer directly to the current node |

---

## 3. Understand the Problem

Since in-order traversal already visits BST nodes in sorted order, rewiring each node's left pointer to null and its right pointer to the NEXT node visited (during the same traversal) directly produces the required right-leaning chain, without needing to build any new nodes.

> **Analogy: Restringing Beads Already in Sorted Order onto a Single Thread**
> 
> Picture beads already organized in a tree-like display, but sorted correctly if read in a particular traversal order. Restringing them onto a single straight thread, in that same traversal order, produces the desired single chain, reusing the same beads rather than making new ones.

![](../images/increasing-order-search-tree/1785427376737-872683173.png)

*During in-order traversal, rewire each node's left to null and right to the next node visited*

---

## 4. Understand with Examples

### Example: root = [5,3,6,2,4,null,8,1,null,null,null,7,9]

Result (preorder, now a straight chain): 1 null 2 null 3 null 4 null 5 null 6 null 7 null 8 null 9 null null.

---

## 5. How Should We Think?

Before building a fresh chain of new nodes from collected sorted values, notice that in-order traversal already visits nodes in the correct final order, so REUSING each node and just rewiring its pointers during the traversal directly produces the answer in place.

> 💡 **Building the Intuition**
> 
> Observation 1: In-order traversal (left, node, right) of a BST visits nodes in strictly increasing order, exactly the order needed for the final chain.  
>   
> Observation 2: Maintaining a "current tail" pointer to the last node placed into the chain, each newly visited node can be attached as that tail's right child, then become the new tail.  
>   
> Observation 3: Each visited node's own left pointer must be cleared (set to null), since the final structure has no left children anywhere.  
>   
> Observation 4: Using a dummy placeholder node before starting simplifies attaching the very first visited node, avoiding a special case.

This leads to an in-order traversal that, for each visited node, clears its left pointer and attaches it as the right child of a running "tail" pointer, updating the tail to this node.

---

## 6. Brute Force Solution

Collect all node values via in-order traversal, then build a brand new chain of fresh nodes from this sorted list.

**python**

```python
def increasing_bst_brute(root):
    values = []
    def collect(node):
        if node:
            collect(node.left); values.append(node.val); collect(node.right)
    collect(root)
    dummy = TreeNode(0)
    cur = dummy
    for v in values:
        cur.right = TreeNode(v)              # create a BRAND NEW node
        cur = cur.right
    return dummy.right
```

**java**

```java
// Conceptually: collect all values via in-order traversal, then build a
// brand new chain of freshly allocated nodes from the sorted values.
// Correct, but allocates n new nodes instead of reusing the existing ones.
```

### Why the code is written this way

- Collecting values then building fresh nodes directly produces the correct sorted chain.
- It allocates n new nodes unnecessarily, when the existing nodes could simply be rewired.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(n).  
> **Space:** O(n) for the values list, plus n new node allocations.

**Limitation:** rewiring existing nodes DURING the in-order traversal avoids ever needing a separate values list or new node allocations.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Since in-order traversal visits nodes in the exact order needed, rewiring each visited node's pointers in place (left to null, right to the next visited node) during the SAME traversal directly builds the final structure, with no separate collection step and no new node allocations.

In-order traversal with a running tail pointer (starting at a dummy node): for each visited node, clear its left pointer, attach it as the tail's right child, and update the tail to this node.

---

## 9. Optimized Solution

### Dry run (partial) showing the rewiring

| Node visited | Action |
|---|---|
| 1 | dummy.right=1, tail=1 |
| 2 | 1.right=2, tail=2, 2.left=null |
| 3 | 2.right=3, tail=3 |

**python**

```python
def increasing_bst(root):
    dummy = TreeNode(0)
    cur = [dummy]
    def inorder(node):
        if not node:
            return
        inorder(node.left)
        node.left = None                      # clear left pointer
        cur[0].right = node                     # attach as tail's right child
        cur[0] = node                            # update tail
        inorder(node.right)
    inorder(root)
    return dummy.right
```

**java**

```java
public class Main {
    static TreeNode cur;
    static TreeNode increasingBST(TreeNode root) {
        TreeNode dummy = new TreeNode(0);
        cur = dummy;
        inorder(root);
        return dummy.right;
    }
    static void inorder(TreeNode node) {
        if (node == null) return;
        inorder(node.left);
        node.left = null;                          // clear left pointer
        cur.right = node;                            // attach as tail's right child
        cur = node;                                    // update tail
        inorder(node.right);
    }
}
```

**cpp**

```cpp
TreeNode* cur;
void inorder(TreeNode* node) {
    if (!node) return;
    inorder(node->left);
    node->left = nullptr;                            // clear left pointer
    cur->right = node;                                 // attach as tail's right child
    cur = node;                                          // update tail
    inorder(node->right);
}
TreeNode* increasingBST(TreeNode* root) {
    TreeNode* dummy = new TreeNode(0);
    cur = dummy;
    inorder(root);
    return dummy->right;
}
```

### Why This Works

Since in-order traversal visits BST nodes in exactly the order the final chain needs, rewiring each node's pointers as it is visited (rather than afterward) builds the correct structure directly, reusing all original nodes without any extra allocation.

> **Time and Space Complexity**
> 
> **Time:** O(n).  
> **Space:** O(height) recursion depth, O(1) extra beyond that (no new nodes).

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Collect values, build new chain | O(n) | O(n) new nodes |
| In-place rewiring during in-order traversal | O(n) | O(height) extra | The expected, memory-efficient solution. |

---

## 11. Key Takeaways

Increasing Order Search Tree shows how in-order traversal can rewire an existing structure in place, avoiding unnecessary new node allocation.

### Common Mistakes

- Forgetting to clear the left pointer of each visited node, leaving stale left-subtree links.
- Building fresh nodes instead of reusing the given ones, wasting memory unnecessarily.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| A single-node tree | Returns that same node unchanged (already a valid chain). |

### Interview Tips

Stating "reuse and rewire nodes during in-order traversal, no new allocation needed" shows an in-place, memory-conscious approach.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"rearrange in sorted order, in place"**, think: rewire pointers during in-order traversal, reusing existing nodes.

### Interview Follow-up Questions

- How would you do this iteratively instead of recursively, to avoid recursion stack overhead?

### Pattern Connections

- Flatten Binary Tree to Linked List, a related "rewire into a chain" tree problem.

> **Complexity Summary**
> 
> Both approaches run in O(n) time; the in-place rewiring approach avoids O(n) new node allocations, using only O(height) extra space.

---

## 12. Final Summary

- **Pattern:** rewire existing nodes in place during in-order traversal, avoiding new allocations.
- **Core Idea:** for each visited node, clear its left pointer, attach it as the running tail's right child, update the tail.
- **Time:** O(n) for both approaches.
- **Space:** O(n) new nodes versus O(height) extra.
- **Most Important Observation:** in-order traversal already visits nodes in the exact order needed, so rewiring in place suffices.
- **Interview Difficulty:** an accessible, elegant in-place tree restructuring problem.
- **One line memory trick:** in-order traversal, rewire left=null, right=next node, reusing existing nodes.

---

# Practice in the code editor

## Problem

Given the root of a binary search tree, rearrange the tree in in-order so that the leftmost node in the tree is now the root of the tree, and every node has no left child and only one right child.

In other words, the result is a chain that goes only to the right and visits the values in increasing order: the smallest value is the new root, its right child is the second smallest value, and so on, and the largest value is the last node of the chain with no children at all. Every node keeps its value; only the links change.

Input format: the first line contains an integer n, the number of tokens on the second line. The second line contains the tree in level order: n space separated tokens, each either a node value or null for a missing child.

Output format: print the rearranged tree in preorder (node, then its left subtree, then its right subtree), writing null for every missing child, all on one line separated by single spaces. Because every node has no left child, the output is each value followed by null in increasing order, and the last value is followed by null null.

## Examples

**Example 1**

```
Input:  root = [5,3,6,2,4,null,8,1,null,null,null,7,9]
Output: 1 null 2 null 3 null 4 null 5 null 6 null 7 null 8 null 9 null null
```

The in-order traversal of the tree is 1, 2, 3, 4, 5, 6, 7, 8, 9. Linking these nodes as a right-only chain gives 1 -> 2 -> ... -> 9. In preorder every node is printed with null for its missing left child, and node 9 also has a missing right child, so it ends with null null.

## Constraints

- `The number of nodes in the given tree will be in the range [1, 100]`
- `0 <= Node.val <= 1000`
- `The given tree is a binary search tree`

## Hints

<details><summary>Hint 1</summary>

In-order traversal visits BST nodes in sorted order.

</details>

<details><summary>Hint 2</summary>

Maintain a running "tail" pointer for the chain being built.

</details>

<details><summary>Hint 3</summary>

For each visited node, clear its left pointer and attach it as the tail's right child.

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
13
5 3 6 2 4 null 8 1 null null null 7 9
```

Expected output:

```
1 null 2 null 3 null 4 null 5 null 6 null 7 null 8 null 9 null null
```

