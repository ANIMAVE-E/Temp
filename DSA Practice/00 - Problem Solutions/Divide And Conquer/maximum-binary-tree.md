# Maximum Binary Tree

Difficulty: **Intermediate** · Level 3 · 10 min read · Tags: divide-and-conquer, monotonic-stack, binary-tree, recursion · Category: Divide And Conquer

> Brute force to optimized: recursive max-scanning per range versus a single-pass monotonic decreasing stack construction.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/maximum-binary-tree  
Code editor: https://algorithmxlr8.io/solve-dsa/maximum-binary-tree

## 1. Problem Statement

**Problem Summary:** Given an integer array nums with no duplicate elements, build a "maximum binary tree" recursively: the root is the maximum element in the array, its left subtree is built the same way from the subarray to the left of the maximum, and its right subtree is built the same way from the subarray to the right of the maximum. Return the root of the resulting tree.

![](../images/maximum-binary-tree/1785416845649-2271425.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | nums, an array of distinct integers |
| Output | The root of the maximum binary tree built from nums |
| Goal | Construct the tree, ideally in O(n) rather than the naive O(n squared) |
| Constraints | 1 <= nums.length <= 1000, all values distinct |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "The maximum in a range becomes the root, recurse on both sides" | Classic divide-and-conquer tree construction |
| Repeatedly finding the maximum of shrinking ranges | A monotonic decreasing stack can build the same tree in a single O(n) pass, avoiding repeated max-scanning |

---

## 3. Understand the Problem

The tree is defined entirely by recursively finding the maximum in the current range: it becomes the current root, and everything before it (in the original array order) forms the left subtree, everything after it forms the right subtree, recursively.

> **Analogy: A Tournament Bracket Built from Strongest to Weakest**
> 
> Picture ranking a lineup by strength, where the strongest competitor overall becomes the "champion" (root), and everyone originally standing to their left forms one bracket, everyone to their right forms another, recursively crowning champions within each bracket.

![](../images/maximum-binary-tree/1785416847481-884829600.png)

*The maximum in the current range becomes root; values before and after it recursively form the two subtrees*

---

## 4. Understand with Examples

### Example: nums = [3, 2, 1, 6, 0, 5]

Result (preorder: root, left, right, "null" for empty children): 6 3 null 2 null 1 null null 5 0 null null null. Root is 6 (the overall max); left subtree from [3,2,1], right subtree from [0,5].

---

## 5. How Should We Think?

Before scanning for the maximum from scratch in every recursive call, notice that as the array is processed left to right, a MONOTONIC DECREASING STACK can track exactly which elements should become ancestors of the current element, allowing the whole tree to be built in a single O(n) pass instead of O(n squared).

> 💡 **Building the Intuition**
> 
> Observation 1: The direct recursive definition (find the max, split into left/right subarrays, recurse) naturally translates into a recursive function, but re-scanning for the max in every call costs O(range size) each time, O(n squared) total in the worst case (e.g., an already-sorted array).  
>   
> Observation 2: Processing the array left to right and maintaining a stack of nodes in DECREASING value order mirrors exactly how "next greater element" problems are solved with a monotonic stack.  
>   
> Observation 3: For each new value, pop every smaller node off the stack, making the LAST popped node become the new value's LEFT child (since it was smaller and to the value's left, everything before the current max in its range); the new value then becomes the RIGHT child of whatever remains on top of the stack (a larger, still-active ancestor to its left).  
>   
> Observation 4: After all popping and attaching, push the new value onto the stack; at the end, the bottom of the stack is the overall root.

This leads to a monotonic decreasing stack, processed left to right: pop smaller values as left children of the new value, attach the new value as the right child of the remaining top (if any), then push it, building the entire tree in one O(n) pass.

---

## 6. Brute Force Solution

Directly implement the recursive definition: find the maximum in the current range, make it the root, and recurse on the left and right subarrays.

### Step by step algorithm

- For the current range, scan to find the index of the maximum value.
- Create a node with that value as the current root.
- Recursively build the left subtree from the range before that index, and the right subtree from the range after it.

**python**

```python
def construct_maximum_binary_tree_brute(nums):
    def build(l, r):
        if l > r:
            return None
        max_idx = l
        for i in range(l, r + 1):                # scan for the max, every call
            if nums[i] > nums[max_idx]:
                max_idx = i
        node = TreeNode(nums[max_idx])
        node.left = build(l, max_idx - 1)
        node.right = build(max_idx + 1, r)
        return node
    return build(0, len(nums) - 1)
```

**java**

```java
public class Main {
    static int[] nums;
    static TreeNode constructMaximumBinaryTreeBrute(int[] numsIn) {
        nums = numsIn;
        return build(0, nums.length - 1);
    }
    static TreeNode build(int l, int r) {
        if (l > r) return null;
        int maxIdx = l;
        for (int i = l; i <= r; i++)                    // scan for the max, every call
            if (nums[i] > nums[maxIdx]) maxIdx = i;
        TreeNode node = new TreeNode(nums[maxIdx]);
        node.left = build(l, maxIdx - 1);
        node.right = build(maxIdx + 1, r);
        return node;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

struct TreeNode { int val; TreeNode* left; TreeNode* right; TreeNode(int v): val(v), left(nullptr), right(nullptr) {} };
vector<int> nums;

TreeNode* build(int l, int r) {
    if (l > r) return nullptr;
    int maxIdx = l;
    for (int i = l; i <= r; i++)                        // scan for the max, every call
        if (nums[i] > nums[maxIdx]) maxIdx = i;
    TreeNode* node = new TreeNode(nums[maxIdx]);
    node->left = build(l, maxIdx - 1);
    node->right = build(maxIdx + 1, r);
    return node;
}

TreeNode* constructMaximumBinaryTreeBrute(vector<int>& numsIn) {
    nums = numsIn;
    return build(0, (int)nums.size() - 1);
}
```

### Why the code is written this way

- This is the most direct translation of the problem's recursive definition, and is fully correct.
- However, scanning for the maximum from scratch in every recursive call can degrade to O(n squared) for adversarial inputs (like a sorted array).

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(n squared) worst case (e.g., sorted input), O(n log n) average for random inputs.  
> **Space:** O(n) for the tree, plus O(n) recursion depth worst case.

**Limitation:** repeatedly re-scanning for the maximum wastes work that a monotonic stack, processed in a single left-to-right pass, can avoid entirely, achieving O(n) overall.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why repeated max-scanning is wasteful: each element only needs to be "compared away" (popped) once across the entire algorithm, not re-scanned within every recursive call's range.  
>   
> The monotonic stack construction: maintaining a stack in strictly decreasing order as values are processed left to right mirrors the tree structure directly, since each element popped off the stack for a new, larger value is exactly the case where that new value should become its ancestor.  
>   
> Attaching children correctly: the LAST element popped (the smallest among those popped, since the stack is decreasing) becomes the new value's LEFT child (it was the most recent, smallest element still active before the new value); the new value then becomes the RIGHT child of whatever is left on top of the stack (a larger, unpopped ancestor), if any.  
>   
> The core idea: build the tree in a single pass using a monotonic decreasing stack, avoiding any repeated scanning for maxima.

Process nums left to right with a stack of tree nodes kept in decreasing order. For each new value, pop and attach smaller nodes as its left child (the last one popped becomes the left child); then attach the new node as the right child of whatever remains on top (if any); push the new node. The stack's bottom element at the end is the root.

---

## 9. Optimized Solution

### Dry run for nums = [3, 2, 1, 6, 0, 5]

| Value processed | Stack after processing | Attachment |
|---|---|---|
| 3 | [3] | pushed, no pops |
| 2 | [3,2] | 2 < 3, pushed as right child of 3 |
| 1 | [3,2,1] | 1 < 2, pushed as right child of 2 |
| 6 | [6] | pops 1,2,3 (all smaller); last popped (3) becomes left child of 6 |
| 0 | [6,0] | 0 pushed as right child of 6 |
| 5 | [6,5] | pops 0 (smaller); 0 becomes left child of 5; 5 becomes right child of 6 |

![](../images/maximum-binary-tree/1785416850515-942853402.png)

*A monotonic decreasing stack builds the entire tree in one left-to-right pass*

**python**

```python
def construct_maximum_binary_tree(nums):
    stack = []                                    # holds nodes in decreasing value order
    for num in nums:
        node = TreeNode(num)
        last_popped = None
        while stack and stack[-1].val < num:
            last_popped = stack.pop()               # pop everyone smaller
        node.left = last_popped                      # last popped becomes left child
        if stack:
            stack[-1].right = node                    # new node is right child of remaining top
        stack.append(node)
    return stack[0] if stack else None                # bottom of stack is the root
```

**java**

```java
import java.util.*;

public class Main {
    static TreeNode constructMaximumBinaryTree(int[] nums) {
        Deque<TreeNode> stack = new ArrayDeque<>();            // holds nodes in decreasing value order
        for (int num : nums) {
            TreeNode node = new TreeNode(num);
            TreeNode lastPopped = null;
            while (!stack.isEmpty() && stack.peek().val < num) {
                lastPopped = stack.pop();                        // pop everyone smaller
            }
            node.left = lastPopped;                                // last popped becomes left child
            if (!stack.isEmpty()) stack.peek().right = node;       // new node is right child of remaining top
            stack.push(node);
        }
        TreeNode root = null;
        for (TreeNode n : stack) root = n;                          // bottom of stack is the root
        return root;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

struct TreeNode { int val; TreeNode* left; TreeNode* right; TreeNode(int v): val(v), left(nullptr), right(nullptr) {} };

TreeNode* constructMaximumBinaryTree(vector<int>& nums) {
    vector<TreeNode*> stack;                                    // holds nodes in decreasing value order
    for (int num : nums) {
        TreeNode* node = new TreeNode(num);
        TreeNode* lastPopped = nullptr;
        while (!stack.empty() && stack.back()->val < num) {
            lastPopped = stack.back();
            stack.pop_back();                                        // pop everyone smaller
        }
        node->left = lastPopped;                                     // last popped becomes left child
        if (!stack.empty()) stack.back()->right = node;              // new node is right child of remaining top
        stack.push_back(node);
    }
    return stack.empty() ? nullptr : stack.front();                 // bottom of stack is the root
}
```

### Why This Works

The monotonic decreasing stack maintains exactly the chain of "currently active ancestors" as the array is processed left to right. When a new, larger value arrives, everything smaller than it that is still on the stack must become part of its left subtree, since they appeared before it and are smaller (the LAST one popped is the deepest and most recent, correctly becoming the immediate left child). Whatever larger value remains on the stack afterward is a genuine ancestor to the left that has not yet found its right child, so the new value correctly becomes its right child. This exactly reproduces the recursive "max of range becomes root" definition, but in a single O(n) pass.

> **Time and Space Complexity**
> 
> **Time:** O(n), each element is pushed and popped from the stack at most once.  
> **Space:** O(n) for the stack and the resulting tree.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Recursive max-scan per range | O(n squared) worst case | O(n) | Correct and simpler to state, but slow on adversarial inputs. |
| Monotonic decreasing stack, single pass | O(n) | O(n) | The expected, efficient solution. |

---

## 11. Key Takeaways

Maximum Binary Tree is a strong example of recognizing that a recursive divide-and-conquer definition can sometimes be replaced by an equivalent single-pass monotonic stack construction, avoiding repeated re-scanning.

### Common Mistakes

- Attaching the FIRST popped element (rather than the LAST popped) as the left child, which would misplace the subtree structure.
- Forgetting to attach the new node as the right child of the remaining stack top, losing part of the tree.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| nums has a single element | Returns a single-node tree with no children. |
| nums is strictly increasing | Every new value pops the entire stack; the tree becomes a right-skewed chain with left children forming smaller subtrees. |

### Interview Tips

Explicitly connecting this problem to the "monotonic stack for next-greater-element" family of techniques, rather than treating it as a brand-new idea, demonstrates strong pattern transfer.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"can you avoid re-scanning for the maximum every time"**, think: monotonic decreasing stack, built in a single left-to-right pass.

### Interview Follow-up Questions

- How would you build the tree incrementally as new values are appended to nums (Maximum Binary Tree II)?
- How would duplicate values change the tie-breaking rule for choosing the root?

### Pattern Connections

- Next Greater Element, using the same monotonic stack mechanics.
- Any "recursive max/min defines the structure" tree-construction problem, potentially reducible to a single-pass monotonic stack.

> **Complexity Summary**
> 
> The recursive max-scan approach runs in O(n squared) worst-case time; the monotonic stack approach runs in O(n) time, both using O(n) space.

---

## 12. Final Summary

- **Pattern:** monotonic decreasing stack, replacing repeated recursive max-scanning with a single left-to-right pass.
- **Core Idea:** pop smaller nodes as the new value's left child (last popped becomes the left child); attach the new node as the right child of the remaining stack top; push it.
- **Time:** O(n squared) worst case for the recursive approach, O(n) for the monotonic stack approach.
- **Space:** O(n) for both.
- **Most Important Observation:** a recursive "max of range" definition can sometimes be replaced by an equivalent single-pass monotonic stack construction.
- **Interview Difficulty:** a great example connecting tree construction to the monotonic stack pattern family.
- **One line memory trick:** pop smaller as left child, attach to remaining top as its right child, push.

---

# Practice in the code editor

## Problem

You are given an integer array nums with no duplicates. A maximum binary tree can be built recursively from nums using the following algorithm:
- Create a root node whose value is the maximum value in nums.
- Recursively build the left subtree on the subarray prefix to the left of the maximum value.
- Recursively build the right subtree on the subarray suffix to the right of the maximum value.

Return the maximum binary tree built from nums. An empty subarray produces an empty subtree, so the maximum of nums becomes the root, the maximum of the part to its left becomes the root's left child, and so on.

Output differs from LeetCode: instead of the level order array that LeetCode shows, this problem prints the tree as a preorder traversal (root, then left subtree, then right subtree) that writes the word null for every empty child, including both children of every leaf.

Input format: The first line contains the integer n. The second line contains the n integers of nums separated by spaces.

Output format: Print the preorder traversal of the tree on one line, with tokens separated by single spaces and null for every missing child.

## Examples

**Example 1**

```
Input:  nums = [3,2,1,6,0,5]
Output: 6 3 null 2 null 1 null null 5 0 null null null
```

The largest value in [3,2,1,6,0,5] is 6, so 6 is the root. The left part [3,2,1] gives node 3 with an empty left side and right part [2,1], which gives node 2 with an empty left side and the leaf 1 on its right. The right part [0,5] gives node 5 with left part [0] (the leaf 0) and an empty right side. Walking in preorder: 6, 3, null, 2, null, 1, null, null, 5, 0, null, null, null.

## Constraints

- `1 <= nums.length <= 1000`
- `0 <= nums[i] <= 1000`
- `All integers in nums are unique`

## Hints

<details><summary>Hint 1</summary>

Use a stack kept in strictly decreasing order as you process nums left to right.

</details>

<details><summary>Hint 2</summary>

For a new value, pop smaller nodes; the LAST one popped becomes its left child.

</details>

<details><summary>Hint 3</summary>

The new node becomes the right child of whatever remains on top of the stack.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;
    vector<int> nums(n);
    for (int i = 0; i < n; i++) cin >> nums[i];

    // Write your solution here.
    // Print the tree in preorder, space-separated, "null" for empty children.

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int n = sc.nextInt();
        int[] nums = new int[n];
        for (int i = 0; i < n; i++) nums[i] = sc.nextInt();

        // Write your solution here.
        // Print the tree in preorder, space-separated, "null" for empty children.
    }
}

```

**python**

```python
def main():
    n = int(input())
    nums = list(map(int, input().split()))

    # Write your solution here.
    # Print the tree in preorder, space-separated, "null" for empty children.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(data[0]);
const nums = data[1].split(/\s+/).map(Number);

// Write your solution here.
// Print the tree in preorder, space-separated, "null" for empty children.

```

## Sample test cases

**Test 1**

Input:

```
6
3 2 1 6 0 5
```

Expected output:

```
6 3 null 2 null 1 null null 5 0 null null null
```

