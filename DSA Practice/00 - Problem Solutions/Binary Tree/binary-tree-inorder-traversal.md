# Binary Tree Inorder Traversal

Difficulty: **Beginner** · Level 1 · 6 min read · Tags: binary tree, depth first search, stack · Category: Binary Tree

> Brute force to optimized: the recursive inorder traversal versus an iterative version that manages its own stack.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/binary-tree-inorder-traversal  
Code editor: https://algorithmxlr8.io/solve-dsa/binary-tree-inorder-traversal

## 1. Problem Statement

**Problem Summary:** Return the values of a binary tree in inorder: everything in the left subtree, then the node, then everything in the right subtree.

| Aspect | Detail |
|---|---|
| Input | The root of a binary tree with 0 to 100 nodes |
| Output | The list of node values in inorder |
| Key Insight | Go left as far as possible, visit, then move to the right child; a stack remembers the way back up |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Inorder traversal" | Depth first search in the order left, node, right |
| Follow up asks for an iterative solution | Replace the call stack with an explicit stack |
| Binary search tree variants | Inorder of a BST lists the values in sorted order |

---

## 3. Understand the Problem

Inorder means a node is reported after its whole left subtree and before its whole right subtree. For the root this splits the answer into three parts: inorder(left), root, inorder(right). The same rule applies inside every subtree, so the very first value reported is the leftmost node of the tree, the node you reach by going left from the root until there is no left child.

> **Analogy: Shadows on the Floor**
> 
> Draw the tree so that every node stands to the right of its whole left subtree and to the left of its whole right subtree. Now shine a light from above and read the shadows on the floor from left to right, ignoring height. That reading is exactly the inorder traversal.

---

## 4. Understand with Examples

### Example: root = [1,null,2,3]

1 has no left subtree, so 1 comes first. Its right subtree is 2 with left child 3, and the inorder of that subtree is 3 then 2. Result: [1,3,2].

### Example: root = [1,2,3,4,5,null,8,null,null,6,7,9]

The left subtree of 1 gives [4,2,6,5,7]. Then 1. The right subtree of 1 is 3 with right child 8, and 8 has left child 9, which gives [3,9,8]. Result: [4,2,6,5,7,1,3,9,8].

---

## 5. How Should We Think?

> 💡 **Building the Intuition**
> 
> Observation 1: The first node reported is the leftmost node: keep going left from the root until there is no left child.  
>   
> Observation 2: After a node is reported, the next work is its right subtree, again starting from that subtree's leftmost node.  
>   
> Observation 3: When a right subtree is finished, the traversal returns to the closest ancestor whose left subtree we were in. Those ancestors are exactly the nodes we passed while going left that have not been reported yet.

The last observation tells us what a stack must hold: the nodes on the path we walked down to the left that are still waiting to be reported.

---

## 6. Brute Force Solution

Write the definition as a recursive function. visit(node) does nothing for null; otherwise it calls visit(node.left), appends node.val and then calls visit(node.right). The language's call stack remembers where to continue after each subtree.

**python**

```python
def inorder_traversal(root):
    res = []

    def visit(node):
        if node is None:
            return
        visit(node.left)
        res.append(node.val)
        visit(node.right)

    visit(root)
    return res
```

**java**

```java
import java.util.*;

class Solution {
    public List<Integer> inorderTraversal(TreeNode root) {
        List<Integer> res = new ArrayList<>();
        visit(root, res);
        return res;
    }

    private void visit(TreeNode node, List<Integer> res) {
        if (node == null) return;
        visit(node.left, res);
        res.add(node.val);
        visit(node.right, res);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Solution {
public:
    vector<int> inorderTraversal(TreeNode* root) {
        vector<int> res;
        visit(root, res);
        return res;
    }

private:
    void visit(TreeNode* node, vector<int>& res) {
        if (!node) return;
        visit(node->left, res);
        res.push_back(node->val);
        visit(node->right, res);
    }
};
```

### Why the code is written this way

- The null check is the base case and also handles the empty tree.
- The order of the three lines inside visit is the whole definition: left, node, right.
- One shared result list avoids building and joining many small lists.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(n), every node is visited once.  
> **Space:** O(h) for the recursion, where h is the height of the tree. h can be n when the tree is a chain.

**Limitation:** the amount of work is already optimal, but it depends on the hidden call stack. The follow up asks for an iterative solution, and on a very deep tree the call stack can overflow. Making the stack explicit gives us full control over it.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Look at what the recursion really does. From any node it keeps going left, leaving every node it passes on the call stack as a pending call. When it reaches null it returns to the most recent pending node, reports it and starts the same process on that node's right child. We can copy this exactly with our own stack: push nodes while moving left, pop one when we cannot go further, record it and move to its right child. If the interviewer also wants O(1) extra space, Morris traversal temporarily links each node's inorder predecessor back to the node, so the way back up is stored inside the tree instead of on a stack.

An explicit stack reproduces the recursion step by step, with the same O(n) time and O(h) space and no recursive calls.

---

## 9. Optimized Solution

### Dry run for root = [1,2,3,4,5]

| Step | Action | Stack (bottom to top) | Output |
|---|---|---|---|
| 1 | go left from 1: push 1, 2, 4 | [1, 2, 4] | [] |
| 2 | pop 4, record it, its right child is null | [1, 2] | [4] |
| 3 | pop 2, record it, move to its right child 5 | [1] | [4, 2] |
| 4 | go left from 5: push 5 | [1, 5] | [4, 2] |
| 5 | pop 5, record it, its right child is null | [1] | [4, 2, 5] |
| 6 | pop 1, record it, move to its right child 3 | [] | [4, 2, 5, 1] |
| 7 | go left from 3: push 3 | [3] | [4, 2, 5, 1] |
| 8 | pop 3, record it; current node is null and the stack is empty, stop | [] | [4, 2, 5, 1, 3] |

**python**

```python
def inorder_traversal(root):
    res, stack = [], []
    cur = root
    while cur or stack:
        while cur:
            stack.append(cur)
            cur = cur.left
        cur = stack.pop()
        res.append(cur.val)
        cur = cur.right
    return res
```

**java**

```java
import java.util.*;

class Solution {
    public List<Integer> inorderTraversal(TreeNode root) {
        List<Integer> res = new ArrayList<>();
        Deque<TreeNode> stack = new ArrayDeque<>();
        TreeNode cur = root;
        while (cur != null || !stack.isEmpty()) {
            while (cur != null) {
                stack.push(cur);
                cur = cur.left;
            }
            cur = stack.pop();
            res.add(cur.val);
            cur = cur.right;
        }
        return res;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Solution {
public:
    vector<int> inorderTraversal(TreeNode* root) {
        vector<int> res;
        stack<TreeNode*> st;
        TreeNode* cur = root;
        while (cur || !st.empty()) {
            while (cur) {
                st.push(cur);
                cur = cur->left;
            }
            cur = st.top();
            st.pop();
            res.push_back(cur->val);
            cur = cur->right;
        }
        return res;
    }
};
```

### Why This Works

The stack always holds the nodes on the current path whose left subtree is being explored and that have not been reported yet, in the order the recursion would return to them. Popping gives the deepest such node, which is exactly the node the recursion would report next. After reporting it, moving to its right child starts the right subtree, just like the third line of the recursive function. Every node is pushed once and popped once.

> **Time and Space Complexity**
> 
> **Time:** O(n), each node is pushed and popped exactly once.  
> **Space:** O(h) for the stack, which is O(n) in the worst case of a chain.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Recursive | O(n) | O(h) | Write it first, it is the definition. |
| Iterative with a stack | O(n) | O(h) | Recommended, it answers the follow up. |
| Morris traversal | O(n) | O(1) | Bonus when constant extra space is asked for. |

---

## 11. Key Takeaways

Every recursive tree traversal can be turned into a loop by keeping the pending nodes on an explicit stack. For inorder the pattern is: go left pushing nodes, pop and visit, then go right.

### Common Mistakes

- Recording a node when it is pushed instead of when it is popped, which produces preorder instead of inorder.
- Looping only while the stack is not empty; after popping the root the stack is empty but its right subtree is still pending, so the condition must be cur or stack.
- Forgetting the empty tree, where the answer is an empty list.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| Empty tree | Return an empty list. |
| Single node | Return [root.val]. |
| Only left children (a chain) | All nodes are pushed first, the output is the chain from bottom to top and the stack grows to n. |
| Only right children | The stack never holds more than one node and the output is the chain from top to bottom. |

### Interview Tips

Write the recursive version first, then say you will simulate its call stack. Interviewers like seeing the iterative version derived from the recursion instead of recited from memory.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"do it with O(1) extra space"**, think: Morris traversal. For each node with a left child, find its inorder predecessor (the rightmost node of the left subtree), point the predecessor's right pointer back to the node, and remove that link the second time you reach the node.

### Interview Follow-up Questions

- Can you do it in O(1) extra space with Morris traversal?
- How would you return the k-th smallest value of a binary search tree with this traversal?
- How would you build a BST iterator whose next() runs in amortised O(1) time?

### Pattern Connections

- Binary Tree Preorder Traversal and Binary Tree Postorder Traversal (same stack idea, different moment of the visit).
- Validate Binary Search Tree (the inorder of a BST must be strictly increasing).
- Kth Smallest Element in a BST and Binary Search Tree Iterator (an inorder traversal stopped early).

> **Complexity Summary**
> 
> Both the recursive and the iterative traversal take O(n) time and O(h) space; Morris traversal keeps O(n) time and lowers the extra space to O(1).

---

## 12. Final Summary

- **Pattern:** depth first search in the order left, node, right.
- **Iterative:** push while going left, pop and visit, then go right.
- **Loop condition:** continue while cur is not null or the stack is not empty.
- **Time:** O(n); **Space:** O(h).

---

# Practice in the code editor

## Problem

Given the root of a binary tree, return the inorder traversal of its nodes' values.

In an inorder traversal every node is visited between its two subtrees: first the whole left subtree is traversed in inorder, then the node itself is visited, and then the whole right subtree is traversed in inorder.

The tree may be empty, in which case the traversal is empty.

Input format: one line with the tree in level order (the same format LeetCode uses): values separated by spaces, level by level from left to right, with null for a missing child and trailing nulls left out. An empty tree is the single word null.

Output format: one line with the visited values separated by single spaces. For an empty tree print an empty line.

Follow up: Recursive solution is trivial, could you do it iteratively?

## Examples

**Example 1**

```
Input:  root = [1,null,2,3]
Output: [1,3,2]
```

Node 1 has no left child, so 1 is visited first. Its right subtree is node 2 with left child 3, and the inorder traversal of that subtree is 3 then 2.
**Example 2**

```
Input:  root = [1,2,3,4,5,null,8,null,null,6,7,9]
Output: [4,2,6,5,7,1,3,9,8]
```

The left subtree of 1 gives 4, 2, 6, 5, 7. Then comes 1. The right subtree is 3 with right child 8, and 8 has left child 9, which gives 3, 9, 8.
**Example 3**

```
Input:  root = []
Output: []
```

The tree is empty, so the traversal is empty.

## Constraints

- `The number of nodes in the tree is in the range [0, 100].`
- `-100 <= Node.val <= 100`

## Hints

<details><summary>Hint 1</summary>

The recursive definition is direct: traverse the left subtree, record the node, then traverse the right subtree.

</details>

<details><summary>Hint 2</summary>

To do it iteratively, keep an explicit stack that plays the role of the call stack. From the current node walk left and push every node you pass.

</details>

<details><summary>Hint 3</summary>

When you cannot go further left, pop a node, record it and continue from its right child. Stop when the current node is null and the stack is empty.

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
1 null 2 3
```

Expected output:

```
1 3 2
```
**Test 2**

Input:

```
1 2 3 4 5 null 8 null null 6 7 9
```

Expected output:

```
4 2 6 5 7 1 3 9 8
```
**Test 3**

Input:

```
null
```

Expected output:

```

```

