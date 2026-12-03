# Binary Tree Postorder Traversal

Difficulty: **Beginner** · Level 1 · 7 min read · Tags: binary tree, depth first search, stack · Category: Binary Tree

> Brute force to optimized: the recursive postorder traversal versus an iterative version with one stack and a last visited pointer.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/binary-tree-postorder-traversal  
Code editor: https://algorithmxlr8.io/solve-dsa/binary-tree-postorder-traversal

## 1. Problem Statement

**Problem Summary:** Return the values of a binary tree in postorder: everything in the left subtree, then everything in the right subtree, then the node.

| Aspect | Detail |
|---|---|
| Input | The root of a binary tree with 0 to 100 nodes |
| Output | The list of node values in postorder |
| Key Insight | A node is recorded only when both subtrees are done; the last recorded node tells us whether the right subtree is finished |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Postorder traversal" | Depth first search in the order left, right, node |
| Follow up asks for an iterative solution | An explicit stack plus a way to know when a right subtree is done |
| A node's answer depends on its children | Postorder is the order of bottom up tree computations such as height, subtree sizes or deleting a tree |

---

## 3. Understand the Problem

Postorder reports a node only after everything below it: postorder(left), postorder(right), then the node. The root is therefore always last. This is the order in which you would delete a tree safely, or compute a value that depends on the children's values, such as the height of every node.

> **Analogy: Clearing Out a House**
> 
> Before you can carry a cupboard out you have to empty both of its drawers, and before a drawer is empty every box inside it must be cleared. Each container is handled only after everything inside it, which is exactly postorder.

---

## 4. Understand with Examples

### Example: root = [1,null,2,3]

1 has no left subtree. The right subtree of 1 is 2 with left child 3: first 3, then 2. Finally 1. Result: [3,2,1].

### Example: root = [1,2,3,4,5,null,8,null,null,6,7,9]

The left subtree of 1 gives [4,6,7,5,2]: 4, then 5's children 6 and 7, then 5, then 2. The right subtree gives [9,8,3]. Then 1. Result: [4,6,7,5,2,9,8,3,1].

---

## 5. How Should We Think?

> 💡 **Building the Intuition**
> 
> Observation 1: The root is always the last value of the answer.  
>   
> Observation 2: When we come back to a node on the stack, we could be coming from its left subtree (the right one has not started) or from its right subtree (both are done). We must tell these two cases apart.  
>   
> Observation 3: If the node's right child is the node we recorded last, the right subtree is finished, because a right child is always the last node recorded in its own subtree.

So one stack plus a pointer to the last recorded node is enough to decide, every time we look at the top of the stack, whether to go right or to record the node.

---

## 6. Brute Force Solution

Write the definition as a recursive function. visit(node) does nothing for null; otherwise it calls visit(node.left), then visit(node.right), and only then appends node.val.

**python**

```python
def postorder_traversal(root):
    res = []

    def visit(node):
        if node is None:
            return
        visit(node.left)
        visit(node.right)
        res.append(node.val)

    visit(root)
    return res
```

**java**

```java
import java.util.*;

class Solution {
    public List<Integer> postorderTraversal(TreeNode root) {
        List<Integer> res = new ArrayList<>();
        visit(root, res);
        return res;
    }

    private void visit(TreeNode node, List<Integer> res) {
        if (node == null) return;
        visit(node.left, res);
        visit(node.right, res);
        res.add(node.val);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Solution {
public:
    vector<int> postorderTraversal(TreeNode* root) {
        vector<int> res;
        visit(root, res);
        return res;
    }

private:
    void visit(TreeNode* node, vector<int>& res) {
        if (!node) return;
        visit(node->left, res);
        visit(node->right, res);
        res.push_back(node->val);
    }
};
```

### Why the code is written this way

- The null check is the base case and also handles the empty tree.
- Both recursive calls come before the append, which is what makes this postorder.
- The call stack silently remembers, for every node, whether we are returning from its left or its right subtree.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(n), every node is visited once.  
> **Space:** O(h) for the recursion, where h is the height of the tree, up to n for a chain.

**Limitation:** it is linear already, but the follow up asks for an iterative version, and postorder is the hardest one to make iterative because the call stack was secretly tracking which child we came back from.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> The recursion comes back to every node twice: once after the left subtree and once after the right subtree, and it records the node only the second time. With an explicit stack, walk left pushing nodes as in inorder. Then peek at the top node. If it has a right child that we have not just finished, move into that right child and repeat. Otherwise both subtrees are done, so pop the node, record it and remember it as last. A shorter alternative runs a preorder that pushes the left child before the right one, which yields node, right, left, and then reverses the list. That returns the right answer, but it does not process nodes in true postorder while traversing, which matters when the visit itself must happen bottom up, for example when freeing nodes.

One stack and a last recorded pointer give a true postorder in O(n) time without recursion.

---

## 9. Optimized Solution

### Dry run for root = [1,2,3,4,5]

| Step | Action | Stack (bottom to top) | last | Output |
|---|---|---|---|---|
| 1 | go left from 1: push 1, 2, 4 | [1, 2, 4] | none | [] |
| 2 | top 4 has no right child: pop and record 4 | [1, 2] | 4 | [4] |
| 3 | top 2 has right child 5, which is not last: go left from 5, push 5 | [1, 2, 5] | 4 | [4] |
| 4 | top 5 has no right child: pop and record 5 | [1, 2] | 5 | [4, 5] |
| 5 | top 2: its right child 5 is last: pop and record 2 | [1] | 2 | [4, 5, 2] |
| 6 | top 1 has right child 3, which is not last: go left from 3, push 3 | [1, 3] | 2 | [4, 5, 2] |
| 7 | top 3 has no right child: pop and record 3 | [1] | 3 | [4, 5, 2, 3] |
| 8 | top 1: its right child 3 is last: pop and record 1 | [] | 1 | [4, 5, 2, 3, 1] |

**python**

```python
def postorder_traversal(root):
    res, stack = [], []
    cur, last = root, None
    while cur or stack:
        while cur:
            stack.append(cur)
            cur = cur.left
        node = stack[-1]
        if node.right and node.right is not last:
            cur = node.right
        else:
            res.append(node.val)
            last = stack.pop()
    return res
```

**java**

```java
import java.util.*;

class Solution {
    public List<Integer> postorderTraversal(TreeNode root) {
        List<Integer> res = new ArrayList<>();
        Deque<TreeNode> stack = new ArrayDeque<>();
        TreeNode cur = root, last = null;
        while (cur != null || !stack.isEmpty()) {
            while (cur != null) {
                stack.push(cur);
                cur = cur.left;
            }
            TreeNode node = stack.peek();
            if (node.right != null && node.right != last) {
                cur = node.right;
            } else {
                res.add(node.val);
                last = stack.pop();
            }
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
    vector<int> postorderTraversal(TreeNode* root) {
        vector<int> res;
        stack<TreeNode*> st;
        TreeNode* cur = root;
        TreeNode* last = nullptr;
        while (cur || !st.empty()) {
            while (cur) {
                st.push(cur);
                cur = cur->left;
            }
            TreeNode* node = st.top();
            if (node->right && node->right != last) {
                cur = node->right;
            } else {
                res.push_back(node->val);
                last = node;
                st.pop();
            }
        }
        return res;
    }
};
```

### Why This Works

A node reaches the top of the stack only after its left subtree has been fully handled. At that moment there are two cases. If it has a right child that was not just recorded, the right subtree has not started, so we go into it. Otherwise the right subtree is empty or complete (its root, the right child, is always the last node recorded inside it), so both subtrees are done and the node can be recorded. This is exactly the left, right, node order, and every node is pushed and popped once.

> **Time and Space Complexity**
> 
> **Time:** O(n), each node is pushed and popped once and inspected at most twice on top of the stack.  
> **Space:** O(h) for the stack, O(n) in the worst case of a chain.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Recursive | O(n) | O(h) | Write it first, it is the definition. |
| Reversed node, right, left preorder | O(n) | O(n) | Quick to write, but nodes are not processed in true postorder. |
| One stack with a last pointer | O(n) | O(h) | Recommended, a true iterative postorder. |
| Morris traversal | O(n) | O(1) | Bonus, the trickiest of the Morris variants. |

---

## 11. Key Takeaways

An iterative postorder needs one extra piece of state compared with inorder: which child we just came back from. Remembering the last recorded node is enough, because a right subtree always ends with its own root.

### Common Mistakes

- Recording a node as soon as its left subtree is done, which gives inorder.
- Forgetting the last pointer, so the traversal goes back into the same right subtree forever.
- Using the reversed preorder trick when the task needs each node processed after its children during the traversal.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| Empty tree | Return an empty list. |
| Single node | Return [root.val]. |
| Only left children (a chain) | The output is the chain from bottom to top; the stack grows to n. |
| Only right children | Also bottom to top; every node stays on the stack until its right child is recorded. |

### Interview Tips

Explain the two visits to every node before writing the loop. Once the interviewer sees that the only question is "am I coming back from the left or the right?", the last pointer looks natural instead of magical.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"is there a quicker way to write it?"**, think: run preorder with the push order swapped (node, right, left) and reverse the result, and mention that this does not visit nodes bottom up during the traversal.

### Interview Follow-up Questions

- How would you compute the height of every node iteratively using this traversal?
- How would you write the two stack version and why does it work?
- How would you do postorder for an N-ary tree?

### Pattern Connections

- Binary Tree Inorder Traversal and Binary Tree Preorder Traversal (the same stack family).
- Maximum Depth of Binary Tree and Diameter of Binary Tree (bottom up computations in postorder).
- N-ary Tree Postorder Traversal.
- Delete Nodes And Return Forest (children are processed before their parent).

> **Complexity Summary**
> 
> Recursive and one stack iterative postorder both take O(n) time and O(h) space; the reversed preorder trick uses O(n) for the reversed output, and Morris lowers extra space to O(1).

---

## 12. Final Summary

- **Pattern:** depth first search in the order left, right, node.
- **Iterative:** push while going left, then peek at the top.
- **Decision:** go right if the right child exists and is not last, otherwise pop and record.
- **Time:** O(n); **Space:** O(h).

---

# Practice in the code editor

## Problem

Given the root of a binary tree, return the postorder traversal of its nodes' values.

In a postorder traversal every node is visited after its subtrees: first the whole left subtree is traversed in postorder, then the whole right subtree is traversed in postorder, and finally the node itself is visited.

The tree may be empty, in which case the traversal is empty.

Input format: one line with the tree in level order (the same format LeetCode uses): values separated by spaces, level by level from left to right, with null for a missing child and trailing nulls left out. An empty tree is the single word null.

Output format: one line with the visited values separated by single spaces. For an empty tree print an empty line.

Follow up: Recursive solution is trivial, could you do it iteratively?

## Examples

**Example 1**

```
Input:  root = [1,null,2,3]
Output: [3,2,1]
```

1 has no left subtree. Its right subtree is 2 with left child 3, whose postorder is 3, 2. The root 1 comes last.
**Example 2**

```
Input:  root = [1,2,3,4,5,null,8,null,null,6,7,9]
Output: [4,6,7,5,2,9,8,3,1]
```

The left subtree of 1 in postorder gives 4, 6, 7, 5, 2, the right subtree gives 9, 8, 3, and the root 1 comes last.
**Example 3**

```
Input:  root = []
Output: []
```

The tree is empty, so the traversal is empty.

## Constraints

- `The number of the nodes in the tree is in the range [0, 100].`
- `-100 <= Node.val <= 100`

## Hints

<details><summary>Hint 1</summary>

The recursive definition is direct: traverse the left subtree, then the right subtree, then record the node.

</details>

<details><summary>Hint 2</summary>

Iteratively, a node may only be recorded after its right subtree is finished. Keep a pointer to the last node you recorded.

</details>

<details><summary>Hint 3</summary>

Walk left pushing nodes. Look at the top of the stack: if it has a right child that is not the last recorded node, go into that right child; otherwise pop the node and record it.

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
3 2 1
```
**Test 2**

Input:

```
1 2 3 4 5 null 8 null null 6 7 9
```

Expected output:

```
4 6 7 5 2 9 8 3 1
```
**Test 3**

Input:

```
null
```

Expected output:

```

```

