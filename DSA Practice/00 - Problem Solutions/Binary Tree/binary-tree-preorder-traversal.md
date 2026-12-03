# Binary Tree Preorder Traversal

Difficulty: **Beginner** · Level 1 · 6 min read · Tags: binary tree, depth first search, stack · Category: Binary Tree

> Brute force to optimized: the recursive preorder traversal versus an iterative version with an explicit stack.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/binary-tree-preorder-traversal  
Code editor: https://algorithmxlr8.io/solve-dsa/binary-tree-preorder-traversal

## 1. Problem Statement

**Problem Summary:** Return the values of a binary tree in preorder: the node first, then everything in its left subtree, then everything in its right subtree.

| Aspect | Detail |
|---|---|
| Input | The root of a binary tree with 0 to 100 nodes |
| Output | The list of node values in preorder |
| Key Insight | Record a node as soon as it is reached; a stack keeps the right children that still have to be explored |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Preorder traversal" | Depth first search in the order node, left, right |
| Follow up asks for an iterative solution | An explicit stack instead of recursion |
| Copying or serializing a tree | Preorder lists a parent before its children, which is what a copy or a serialization needs |

---

## 3. Understand the Problem

Preorder reports a node the moment the traversal reaches it, and only then goes into its children, the left subtree completely before the right subtree. So the answer for the whole tree is: root, preorder(left), preorder(right). The first value is always the root, and all values of the left subtree come before any value of the right subtree.

> **Analogy: Listing a Folder Tree**
> 
> When you list a folder and all of its subfolders, you print the folder name first and then dive into each subfolder in order, finishing one completely before opening the next. That listing is a preorder traversal of the folder tree.

---

## 4. Understand with Examples

### Example: root = [1,null,2,3]

1 is recorded first. It has no left child, so we go to its right child 2, record it, and then record 2's left child 3. Result: [1,2,3].

### Example: root = [1,2,3,4,5,null,8,null,null,6,7,9]

1 first. The left subtree of 1 gives [2,4,5,6,7] (2, then 4, then 5 with its children 6 and 7). The right subtree gives [3,8,9]. Result: [1,2,4,5,6,7,3,8,9].

---

## 5. How Should We Think?

> 💡 **Building the Intuition**
> 
> Observation 1: The root is always the first value of the answer.  
>   
> Observation 2: When a node is recorded, both of its children still need to be explored, but the left one must be finished completely before the right one starts.  
>   
> Observation 3: A stack is last in, first out, so pushing the right child before the left child makes the left child come out first.

So we can record a node when we pop it and push its children in reverse order, and the stack produces exactly the preorder sequence.

---

## 6. Brute Force Solution

Write the definition as a recursive function. visit(node) does nothing for null; otherwise it appends node.val, then calls visit(node.left) and finally visit(node.right).

**python**

```python
def preorder_traversal(root):
    res = []

    def visit(node):
        if node is None:
            return
        res.append(node.val)
        visit(node.left)
        visit(node.right)

    visit(root)
    return res
```

**java**

```java
import java.util.*;

class Solution {
    public List<Integer> preorderTraversal(TreeNode root) {
        List<Integer> res = new ArrayList<>();
        visit(root, res);
        return res;
    }

    private void visit(TreeNode node, List<Integer> res) {
        if (node == null) return;
        res.add(node.val);
        visit(node.left, res);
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
    vector<int> preorderTraversal(TreeNode* root) {
        vector<int> res;
        visit(root, res);
        return res;
    }

private:
    void visit(TreeNode* node, vector<int>& res) {
        if (!node) return;
        res.push_back(node->val);
        visit(node->left, res);
        visit(node->right, res);
    }
};
```

### Why the code is written this way

- The null check is the base case and also handles the empty tree.
- The value is appended before the two calls, which is what makes this preorder.
- The left call runs to completion before the right call starts, so the left subtree comes first.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(n), every node is visited once.  
> **Space:** O(h) for the recursion, where h is the height of the tree, up to n for a chain.

**Limitation:** the work is already linear, but it relies on the call stack, which the follow up asks us to avoid and which can overflow on a very deep tree.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> The recursion records a node and then calls itself on the left child while the call on the right child waits. The only thing that ever waits is a right subtree, so our own stack only needs to hold those. Start with the root on the stack. Pop a node, record its value, push its right child and then its left child, skipping nulls. The left child is on top, so its entire subtree is explored before the right child is popped, exactly as in the recursion. Morris traversal also works for preorder if O(1) extra space is required: it records a node the first time it reaches it, before threading its predecessor.

A stack with the right child pushed before the left child gives the preorder in one pass without recursion.

---

## 9. Optimized Solution

### Dry run for root = [1,2,3,4,5]

| Step | Pop | Push (right, then left) | Stack (bottom to top) | Output |
|---|---|---|---|---|
| 0 | none | 1 | [1] | [] |
| 1 | 1 | 3, 2 | [3, 2] | [1] |
| 2 | 2 | 5, 4 | [3, 5, 4] | [1, 2] |
| 3 | 4 | nothing | [3, 5] | [1, 2, 4] |
| 4 | 5 | nothing | [3] | [1, 2, 4, 5] |
| 5 | 3 | nothing | [] | [1, 2, 4, 5, 3] |

**python**

```python
def preorder_traversal(root):
    if root is None:
        return []
    res, stack = [], [root]
    while stack:
        node = stack.pop()
        res.append(node.val)
        if node.right:
            stack.append(node.right)
        if node.left:
            stack.append(node.left)
    return res
```

**java**

```java
import java.util.*;

class Solution {
    public List<Integer> preorderTraversal(TreeNode root) {
        List<Integer> res = new ArrayList<>();
        if (root == null) return res;
        Deque<TreeNode> stack = new ArrayDeque<>();
        stack.push(root);
        while (!stack.isEmpty()) {
            TreeNode node = stack.pop();
            res.add(node.val);
            if (node.right != null) stack.push(node.right);
            if (node.left != null) stack.push(node.left);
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
    vector<int> preorderTraversal(TreeNode* root) {
        vector<int> res;
        if (!root) return res;
        stack<TreeNode*> st;
        st.push(root);
        while (!st.empty()) {
            TreeNode* node = st.top();
            st.pop();
            res.push_back(node->val);
            if (node->right) st.push(node->right);
            if (node->left) st.push(node->left);
        }
        return res;
    }
};
```

### Why This Works

Each popped node is recorded before anything below it, which is the node first rule. Its left child is pushed last, so it is on top and is popped next, and everything pushed while handling the left subtree also sits above the right child. So the right child is popped only after the whole left subtree is done, which is the left before right rule. Every node is pushed and popped exactly once.

> **Time and Space Complexity**
> 
> **Time:** O(n), each node is pushed and popped once.  
> **Space:** O(h), where h is the height of the tree: the stack holds at most one waiting right child per level plus the two children just pushed.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Recursive | O(n) | O(h) | Write it first, it is the definition. |
| Iterative with a stack | O(n) | O(h) | Recommended, it answers the follow up. |
| Morris traversal | O(n) | O(1) | Bonus when constant extra space is asked for. |

---

## 11. Key Takeaways

Preorder is the easiest traversal to make iterative: pop, record, push right, push left. The reversed push order is the only detail to remember, because a stack hands items back in the opposite order.

### Common Mistakes

- Pushing the left child before the right child, which produces node, right, left.
- Pushing null children and then reading .val on them.
- Putting the root on the stack without checking for an empty tree first.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| Empty tree | Return an empty list. |
| Single node | Return [root.val]. |
| Only left children (a chain) | The stack holds one node at a time and the output is the chain from top to bottom. |
| Only right children | Same as the left chain: one node on the stack at a time, output from top to bottom. |

### Interview Tips

Mention that preorder is the order used to serialize or clone a tree: a parent always appears before its children, so it can be created before them.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"now produce node, right, left"**, think: swap the push order. Reversing that sequence gives the postorder traversal, a common trick for iterative postorder.

### Interview Follow-up Questions

- Can you do it in O(1) extra space with Morris traversal?
- How would you serialize a binary tree with preorder and null markers, and rebuild it?
- How would you produce the preorder of an N-ary tree?

### Pattern Connections

- Binary Tree Inorder Traversal and Binary Tree Postorder Traversal (same family, different moment of the visit).
- Serialize and Deserialize Binary Tree (preorder with null markers).
- Construct Binary Tree from Preorder and Inorder Traversal.
- N-ary Tree Preorder Traversal.

> **Complexity Summary**
> 
> The recursive and the iterative preorder both run in O(n) time with O(h) space; Morris preorder keeps O(n) time with O(1) extra space.

---

## 12. Final Summary

- **Pattern:** depth first search in the order node, left, right.
- **Iterative:** pop and record, push right, push left.
- **Empty tree:** return an empty list before using the stack.
- **Time:** O(n); **Space:** O(h).

---

# Practice in the code editor

## Problem

Given the root of a binary tree, return the preorder traversal of its nodes' values.

In a preorder traversal every node is visited before its subtrees: first the node itself is visited, then the whole left subtree is traversed in preorder, and then the whole right subtree is traversed in preorder.

The tree may be empty, in which case the traversal is empty.

Input format: one line with the tree in level order (the same format LeetCode uses): values separated by spaces, level by level from left to right, with null for a missing child and trailing nulls left out. An empty tree is the single word null.

Output format: one line with the visited values separated by single spaces. For an empty tree print an empty line.

Follow up: Recursive solution is trivial, could you do it iteratively?

## Examples

**Example 1**

```
Input:  root = [1,null,2,3]
Output: [1,2,3]
```

1 is visited first. It has no left child, so the traversal continues in its right subtree: 2 is visited, then its left child 3.
**Example 2**

```
Input:  root = [1,2,3,4,5,null,8,null,null,6,7,9]
Output: [1,2,4,5,6,7,3,8,9]
```

1 is visited first. The left subtree of 1 in preorder gives 2, 4, 5, 6, 7, and then the right subtree gives 3, 8, 9.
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

The recursive definition is direct: record the node, then traverse the left subtree, then the right subtree.

</details>

<details><summary>Hint 2</summary>

Iteratively, use a stack that starts with the root. Pop a node and record it right away.

</details>

<details><summary>Hint 3</summary>

Push the right child before the left child, so the left child is popped next and its whole subtree is finished before the right child comes out.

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
1 2 3
```
**Test 2**

Input:

```
1 2 3 4 5 null 8 null null 6 7 9
```

Expected output:

```
1 2 4 5 6 7 3 8 9
```
**Test 3**

Input:

```
null
```

Expected output:

```

```

