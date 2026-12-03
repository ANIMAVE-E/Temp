# Binary Search Tree Iterator

Difficulty: **Intermediate** · Level 3 · 9 min read · Tags: binary-search-tree, design, stack · Category: Bst Ordered Set

> Brute force to optimized: a full in-order traversal upfront versus a lazy stack of the pending left spine, expanded on demand.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/binary-search-tree-iterator  
Code editor: https://algorithmxlr8.io/solve-dsa/binary-search-tree-iterator

## 1. Problem Statement

**Problem Summary:** Design an iterator over a binary search tree that returns node values in in-order (ascending) order. Implement next() (returns the next smallest value) and hasNext() (returns whether more values remain), each averaging O(1) time and using O(height) memory.

![](../images/binary-search-tree-iterator/1785427841139-63405576.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | A BST root, then a sequence of next()/hasNext() calls |
| Output | Values in ascending order, and boolean availability checks |
| Goal | O(height) space and average O(1) time per next() call, not a full upfront traversal |
| Constraints | Up to 10^5 next()/hasNext() calls |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "In-order iteration, O(height) space, not O(n)" | A stack holding only the current "pending left spine," not the entire traversal upfront |
| Repeated next() calls | Lazily expand the right subtree's left spine only when actually needed |

---

## 3. Understand the Problem

A full in-order traversal upfront would work but uses O(n) space to store all values, even if only a few are ever requested. Instead, maintaining a stack of the "leftmost path not yet visited" lets each next() call pop the smallest remaining value and lazily push the left spine of its right subtree, using only O(height) space at any time.

> **Analogy: Reading a Sorted Filing System One Folder at a Time, Without Sorting Everything First**
> 
> Picture wanting to read files from a filing system in sorted order, one at a time, without first sorting and listing every file upfront. Keeping just a small stack representing "the next folder to check, and its ancestors still owed a visit" lets you produce the next file on demand, expanding only what is needed as you go.

![](../images/binary-search-tree-iterator/1785427842846-398946342.png)

*A stack of pending left-spine nodes, expanded lazily on each next() call*

---

## 4. Understand with Examples

### Example: tree = [7,3,15,null,null,9,20]

Calls next,next,hasNext,next,hasNext,next,hasNext,next,hasNext give: 3, 7, true, 9, true, 15, true, 20, false.

---

## 5. How Should We Think?

Before doing a full in-order traversal upfront (using O(n) space regardless of how many values are actually requested), notice that maintaining just the "leftmost path still pending" as a stack lets each next() call be answered lazily, expanding only the portion of the tree actually needed.

> 💡 **Building the Intuition**
> 
> Observation 1: In-order traversal always visits the leftmost unvisited node next; a stack of nodes along the current left spine (pushed by repeatedly going left from the root) directly represents this.  
>   
> Observation 2: next() pops the top of the stack (the smallest remaining value) and, before returning it, pushes the ENTIRE left spine of that node's right child, since those become the new "next smallest" candidates.  
>   
> Observation 3: hasNext() is simply a check of whether the stack is non-empty.  
>   
> Observation 4: Since each node is pushed and popped from the stack exactly once across the iterator's entire lifetime, the AMORTIZED cost per next() call is O(1), even though a single call might push many nodes if it has a large right subtree with a long left spine.

This leads to maintaining a stack initialized with the root's left spine; next() pops the top and pushes the left spine of its right child; hasNext() checks if the stack is non-empty.

---

## 6. Brute Force Solution

Perform a full in-order traversal upfront, storing all values in a list, then simply iterate through this list with an index.

**python**

```python
class BSTIteratorBrute:
    def __init__(self, root):
        self.values = []
        def inorder(node):
            if node:
                inorder(node.left); self.values.append(node.val); inorder(node.right)
        inorder(root)                              # full traversal upfront, O(n) space
        self.index = 0

    def next(self):
        val = self.values[self.index]
        self.index += 1
        return val

    def has_next(self):
        return self.index < len(self.values)
```

**java**

```java
// Conceptually: perform a full in-order traversal upfront, storing every
// value in a list, then iterate through this list with a simple index.
// Correct, but uses O(n) space regardless of how many values are
// actually requested via next().
```

### Why the code is written this way

- A full upfront traversal directly produces the values in the correct order, simple and correct.
- It uses O(n) space immediately, even if the iterator is only ever asked for a few values.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(n) upfront, O(1) per next()/hasNext() after that.  
> **Space:** O(n).

**Limitation:** a lazy stack-based approach achieves the required O(height) space instead of O(n), while keeping next() amortized O(1).

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Maintain a stack representing the current left spine (nodes reachable by repeatedly going left, not yet visited). next() pops the top (the current smallest), then pushes the left spine of its right child (the next set of candidates). Since every node is pushed and popped exactly once over the iterator's lifetime, the total work across all next() calls is O(n), giving amortized O(1) per call, while the stack itself never holds more than O(height) nodes at once.

Initialize the stack with the left spine of the root. next() pops the top, pushes the left spine of its right child, and returns the popped value. hasNext() checks if the stack is non-empty.

---

## 9. Optimized Solution

### Dry run for tree = [7,3,15,null,null,9,20]

| Call | Stack before | Action | Result |
|---|---|---|---|
| next() | [7,3] | pop 3, push left spine of 3.right (none) | 3 |
| next() | [7] | pop 7, push left spine of 7.right=15 -> [9]... plus 15 itself | 7 |
| next() | [15,9] | pop 9 | 9 |

![](../images/binary-search-tree-iterator/1785427845748-809749964.png)

*A stack of the current left spine, expanded lazily on each next() call, gives amortized O(1) per call*

**python**

```python
class BSTIterator:
    def __init__(self, root):
        self.stack = []
        self._push_left(root)

    def _push_left(self, node):
        while node:
            self.stack.append(node)                  # push the entire left spine
            node = node.left

    def next(self):
        node = self.stack.pop()
        self._push_left(node.right)                    # lazily expand the right child's left spine
        return node.val

    def has_next(self):
        return len(self.stack) > 0
```

**java**

```java
import java.util.*;

class BSTIterator {
    Deque<TreeNode> stack = new ArrayDeque<>();

    BSTIterator(TreeNode root) {
        pushLeft(root);
    }

    void pushLeft(TreeNode node) {
        while (node != null) {
            stack.push(node);                             // push the entire left spine
            node = node.left;
        }
    }

    int next() {
        TreeNode node = stack.pop();
        pushLeft(node.right);                                // lazily expand the right child's left spine
        return node.val;
    }

    boolean hasNext() {
        return !stack.isEmpty();
    }
}
```

**cpp**

```cpp
class BSTIterator {
public:
    stack<TreeNode*> st;

    BSTIterator(TreeNode* root) {
        pushLeft(root);
    }

    void pushLeft(TreeNode* node) {
        while (node) {
            st.push(node);                                    // push the entire left spine
            node = node->left;
        }
    }

    int next() {
        TreeNode* node = st.top(); st.pop();
        pushLeft(node->right);                                  // lazily expand the right child's left spine
        return node->val;
    }

    bool hasNext() {
        return !st.empty();
    }
};
```

### Why This Works

The stack always holds exactly the nodes along the current left spine that have not yet been visited, which correctly represents "the next smallest values in order." Each node is pushed exactly once (either at initialization or when its parent is popped and its right child's left spine is expanded) and popped exactly once, so across the ENTIRE lifetime of the iterator, total work is O(n), giving amortized O(1) per next() call, while the stack size at any moment is bounded by the tree's height.

> **Time and Space Complexity**
> 
> **Time:** O(1) amortized per next(), O(1) for hasNext().  
> **Space:** O(height), not O(n).

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Full traversal upfront | O(n) upfront, O(1) per call after | O(n) | Correct, but does not meet the O(height) space requirement. |
| Lazy left-spine stack | O(1) amortized per next() | O(height) | The expected, memory-efficient solution. |

---

## 11. Key Takeaways

Binary Search Tree Iterator is the canonical example of lazy, on-demand in-order traversal using a stack of the pending left spine, achieving O(height) space instead of O(n).

### Common Mistakes

- Forgetting to expand the right child's left spine after popping a node in next(), which would break subsequent calls.
- Doing the full traversal upfront when the O(height) space requirement is explicitly asked for.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| A single-node tree | next() returns that value once; hasNext() is false afterward. |
| A completely right-skewed tree | The stack never holds more than 1 node at a time, still O(height) space. |

### Interview Tips

Explicitly stating "amortized O(1), since every node is pushed and popped exactly once across the whole iterator's lifetime" demonstrates a precise understanding of amortized analysis.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"iterate in-order lazily, O(height) space"**, think: a stack of the pending left spine, expanded on demand in next().

### Interview Follow-up Questions

- How would you also support a peek() operation without consuming the next value?
- How would you support a hasPrevious() / previous() pair as well?

### Pattern Connections

- Peeking Iterator, sharing the general "wrap an iterator with lazy on-demand behavior" theme.

> **Complexity Summary**
> 
> The full-traversal approach costs O(n) space; the lazy left-spine stack approach costs O(height) space with amortized O(1) time per next() call, the standard efficient solution.

---

## 12. Final Summary

- **Pattern:** lazy, on-demand in-order traversal using a stack of the pending left spine.
- **Core Idea:** next() pops the top of the stack and pushes the left spine of its right child; hasNext() checks if the stack is non-empty.
- **Time:** O(n) upfront for the brute force, amortized O(1) per next() for the optimized approach.
- **Space:** O(n) versus O(height).
- **Most Important Observation:** each node is pushed and popped exactly once over the iterator's lifetime, giving amortized O(1) despite occasional larger single-call costs.
- **Interview Difficulty:** a well-known, elegant lazy-traversal design problem.
- **One line memory trick:** stack of the pending left spine; pop and expand the right child's left spine on each next().

---

# Practice in the code editor

## Problem

Implement the BSTIterator class that represents an iterator over the in-order traversal of a binary search tree (BST):

- BSTIterator(TreeNode root) Initializes an object of the BSTIterator class. The root of the BST is given as part of the constructor. The pointer should be initialized to a non-existent number smaller than any element in the BST.
- boolean hasNext() Returns true if there exists a number in the traversal to the right of the pointer, otherwise returns false.
- int next() Moves the pointer to the right, then returns the number at the pointer.

Notice that by initializing the pointer to a non-existent smallest number, the first call to next() will return the smallest element in the BST.

You may assume that next() calls will always be valid. That is, there will be at least a next number in the in-order traversal when next() is called.

Follow up: could you implement next() and hasNext() to run in average O(1) time and use O(h) memory, where h is the height of the tree?

Input format: the first line contains n, the number of level order tokens. The second line contains the n tokens of the BST in level order (the same format LeetCode uses), separated by spaces, with null for a missing child. The third line contains q, the number of operations, and each of the next q lines contains one operation, next or hasNext.

Output format: print the result of every operation on its own line, in order: the returned number for next, and true or false for hasNext.

## Examples

**Example 1**

```
Input:  root = [7,3,15,null,null,9,20], operations = ["next","next","hasNext","next","hasNext","next","hasNext","next","hasNext"]
Output: [3,7,true,9,true,15,true,20,false]
```

The in-order traversal of the tree is 3, 7, 9, 15, 20. next() returns 3, next() returns 7, hasNext() returns true, next() returns 9, hasNext() returns true, next() returns 15, hasNext() returns true, next() returns 20, and hasNext() returns false because no number is left.

## Constraints

- `The number of nodes in the tree is in the range [1, 10^5]`
- `0 <= Node.val <= 10^6`
- `At most 10^5 calls will be made to hasNext, and next`

## Hints

<details><summary>Hint 1</summary>

Maintain a stack of the current left spine.

</details>

<details><summary>Hint 2</summary>

next() pops the top, then pushes the left spine of its right child.

</details>

<details><summary>Hint 3</summary>

hasNext() checks if the stack is non-empty.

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
7
7 3 15 null null 9 20
9
next
next
hasNext
next
hasNext
next
hasNext
next
hasNext
```

Expected output:

```
3
7
true
9
true
15
true
20
false
```

