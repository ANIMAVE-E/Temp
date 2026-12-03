# Maximum Width of Binary Tree

Difficulty: **Intermediate** · Level 2 · 7 min read · Tags: binary tree, breadth first search, indexing · Category: Binary Tree

> Brute force to optimized: simulating the null slots of a complete tree versus numbering positions like an array heap.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/maximum-width-of-binary-tree  
Code editor: https://algorithmxlr8.io/solve-dsa/maximum-width-of-binary-tree

## 1. Problem Statement

**Problem Summary:** For every level of the tree, measure the distance from its leftmost to its rightmost node, counting the empty slots a complete binary tree would have in between. Return the largest such width.

| Aspect | Detail |
|---|---|
| Input | The root of a binary tree with 1 to 3000 nodes |
| Output | The maximum width over all levels |
| Key Insight | Give each node its heap index (left child 2i, right child 2i + 1); a level's width is last index - first index + 1 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Width of each level" | Breadth first search, one level at a time |
| "Null nodes between the end nodes are counted" | Positions in a complete binary tree, numbered like an array heap |
| "The answer fits in a 32-bit integer" while the tree can be 3000 levels deep | Indices must be normalised on every level to avoid overflow |

---

## 3. Understand the Problem

Imagine the tree drawn inside a complete binary tree of the same depth, where every missing node is an empty slot. On each level, find the leftmost real node and the rightmost real node and count all slots from one to the other, empty ones included. That count is the width of the level. Nodes in between do not matter at all; only the positions of the two end nodes do.

> **Analogy: Seats in a Theatre Row**
> 
> Every row of a theatre has numbered seats, even when many of them are empty. To know how wide the occupied part of a row is, you only need the seat numbers of the leftmost and the rightmost person: right seat minus left seat plus one. The heap index is the seat number of a node on its level.

---

## 4. Understand with Examples

### Example: root = [1,3,2,5,3,null,9]

The third level has 5 at position 0, 3 at position 1, an empty slot at position 2 and 9 at position 3. Its width is 3 - 0 + 1 = 4, the largest of all levels.

### Example: root = [1,3,2,5,null,null,9,6,null,7]

On the fourth level, 6 is the left child of 5 (position 0) and 7 is the left child of 9 (position 6). The width is 6 - 0 + 1 = 7, which counts the five empty slots between them.

---

## 5. How Should We Think?

> 💡 **Building the Intuition**
> 
> Observation 1: Only the leftmost and the rightmost node of a level matter; nodes between them never change the width.  
>   
> Observation 2: In a complete binary tree stored as an array, the children of position i are 2i and 2i + 1. Positions on one level are consecutive, so the width of a level is the difference of two positions plus one.  
>   
> Observation 3: Positions double on every level, so after about 60 levels they no longer fit in 64 bits, even though the widths themselves stay small.

So we only need a level order traversal that carries a position with every node, plus a way to keep those positions small.

---

## 6. Brute Force Solution

Simulate the complete tree directly. Process the tree level by level with a list that also contains null placeholders. Trim the nulls at both ends of the list, record its length as the width of the level, and build the next level by replacing every real node with its two children and every null with two nulls.

**python**

```python
def width_of_binary_tree(root):
    best = 0
    level = [root]
    while True:
        lo, hi = 0, len(level) - 1
        while lo <= hi and level[lo] is None:
            lo += 1
        while hi >= lo and level[hi] is None:
            hi -= 1
        if lo > hi:
            break
        best = max(best, hi - lo + 1)
        nxt = []
        for node in level[lo:hi + 1]:
            if node is None:
                nxt += [None, None]
            else:
                nxt += [node.left, node.right]
        level = nxt
    return best
```

**java**

```java
import java.util.*;

class Solution {
    public int widthOfBinaryTree(TreeNode root) {
        int best = 0;
        List<TreeNode> level = new ArrayList<>();
        level.add(root);
        while (true) {
            int lo = 0, hi = level.size() - 1;
            while (lo <= hi && level.get(lo) == null) lo++;
            while (hi >= lo && level.get(hi) == null) hi--;
            if (lo > hi) break;
            best = Math.max(best, hi - lo + 1);
            List<TreeNode> next = new ArrayList<>();
            for (int i = lo; i <= hi; i++) {
                TreeNode node = level.get(i);
                next.add(node == null ? null : node.left);
                next.add(node == null ? null : node.right);
            }
            level = next;
        }
        return best;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Solution {
public:
    int widthOfBinaryTree(TreeNode* root) {
        int best = 0;
        vector<TreeNode*> level = {root};
        while (true) {
            int lo = 0, hi = (int)level.size() - 1;
            while (lo <= hi && level[lo] == nullptr) lo++;
            while (hi >= lo && level[hi] == nullptr) hi--;
            if (lo > hi) break;
            best = max(best, hi - lo + 1);
            vector<TreeNode*> next;
            for (int i = lo; i <= hi; i++) {
                TreeNode* node = level[i];
                next.push_back(node ? node->left : nullptr);
                next.push_back(node ? node->right : nullptr);
            }
            level = next;
        }
        return best;
    }
};
```

### Why the code is written this way

- The placeholders keep every real node in its exact slot of the complete tree, so the gaps are counted.
- Trimming both ends is safe: the descendants of nulls outside the end nodes are nulls that stay outside the end nodes of every deeper level.
- The loop stops when a level contains no real node.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(sum of the widths of all levels). A level can be about 2^30 slots wide while holding only two real nodes, so this can be enormous.  
> **Space:** O(maximum width), with the same blow up.

**Limitation:** the null placeholders are pure bookkeeping. All we really need from them is the position of each real node, and a position can be computed with a little arithmetic instead of being stored as a long run of nulls.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Number the slots like an array heap: the root is 0, and a node at position i has children at 2i and 2i + 1. Run a normal breadth first search that stores (node, position) pairs, so only real nodes are ever in the queue. For each level the width is the position of the last pair minus the position of the first pair plus one. Positions double on every level and the tree can be 3000 levels deep, so they overflow even 64-bit integers. The fix is to subtract the first position of the level from every position on that level before creating the children. Widths are differences, and shifting a whole level by the same amount shifts the whole next level by the same amount too, so no width changes. After the shift every position on a level is smaller than that level's width, which fits in 32 bits.

Breadth first search with heap indices, normalised per level, finds every level's width in O(n) time.

---

## 9. Optimized Solution

### Dry run for root = [1,3,2,5,null,null,9,6,null,7]

| Level | Nodes (position) | First | Last | Width | Best |
|---|---|---|---|---|---|
| 0 | 1 (0) | 0 | 0 | 1 | 1 |
| 1 | 3 (0), 2 (1) | 0 | 1 | 2 | 2 |
| 2 | 5 (0), 9 (3) | 0 | 3 | 4 | 4 |
| 3 | 6 (0), 7 (6) | 0 | 6 | 7 | 7 |

**python**

```python
from collections import deque


def width_of_binary_tree(root):
    best = 0
    queue = deque([(root, 0)])
    while queue:
        first = queue[0][1]
        last = queue[-1][1]
        best = max(best, last - first + 1)
        for _ in range(len(queue)):
            node, pos = queue.popleft()
            pos -= first
            if node.left:
                queue.append((node.left, 2 * pos))
            if node.right:
                queue.append((node.right, 2 * pos + 1))
    return best
```

**java**

```java
import java.util.*;

class Solution {
    public int widthOfBinaryTree(TreeNode root) {
        int best = 0;
        Deque<TreeNode> nodes = new ArrayDeque<>();
        Deque<Long> positions = new ArrayDeque<>();
        nodes.offer(root);
        positions.offer(0L);
        while (!nodes.isEmpty()) {
            int size = nodes.size();
            long first = positions.peekFirst(), last = positions.peekLast();
            best = (int) Math.max(best, last - first + 1);
            for (int i = 0; i < size; i++) {
                TreeNode node = nodes.poll();
                long pos = positions.poll() - first;
                if (node.left != null) {
                    nodes.offer(node.left);
                    positions.offer(2 * pos);
                }
                if (node.right != null) {
                    nodes.offer(node.right);
                    positions.offer(2 * pos + 1);
                }
            }
        }
        return best;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Solution {
public:
    int widthOfBinaryTree(TreeNode* root) {
        long long best = 0;
        queue<pair<TreeNode*, long long>> q;
        q.push({root, 0});
        while (!q.empty()) {
            int size = q.size();
            long long first = q.front().second, last = q.back().second;
            best = max(best, last - first + 1);
            for (int i = 0; i < size; i++) {
                auto [node, pos] = q.front();
                q.pop();
                pos -= first;
                if (node->left) q.push({node->left, 2 * pos});
                if (node->right) q.push({node->right, 2 * pos + 1});
            }
        }
        return (int)best;
    }
};
```

### Why This Works

Positions follow the numbering of a complete binary tree, so between the first and the last node of a level there are exactly last - first - 1 slots, empty or not, and the width is last - first + 1. Subtracting first from every position on a level shifts the positions of the next level by the same amount, which leaves every difference, and so every width, unchanged. After the shift the largest position on a level is below its width (less than 2^31), so the children's positions stay below 2^32 and fit easily in 64-bit integers.

> **Time and Space Complexity**
> 
> **Time:** O(n), every node enters and leaves the queue once.  
> **Space:** O(n) for the queue in the worst case, since the widest level of real nodes can hold about half of the nodes.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Null placeholders per level | O(sum of level widths) | O(max width) | Shows the definition, can blow up exponentially. |
| BFS with raw heap indices | O(n) | O(n) | Right idea, but indices overflow on deep trees. |
| BFS with indices normalised per level | O(n) | O(n) | Recommended. |

---

## 11. Key Takeaways

When a tree problem talks about positions in a complete binary tree, number the nodes like an array heap (2i and 2i + 1). Only differences of positions matter, so each level can be shifted to start at 0, which keeps the numbers small.

### Common Mistakes

- Counting only the real nodes of a level; the empty slots between the end nodes are part of the width.
- Using raw heap indices without normalising, which overflows on deep, skinny trees.
- In a DFS version, visiting the right child before the left child, so the first position stored for a depth is not the leftmost one.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| Single node | Width 1. |
| A chain (one node per level) | Every level has width 1, so the answer is 1, even though raw indices would grow huge. |
| Two branches spreading outwards | The width doubles on every level: 1, 2, 4, 8, and so on. |
| Widest level in the middle | Deeper levels can be narrower, so take the maximum over all levels, not just the last one. |

### Interview Tips

Raise the overflow problem before the interviewer does. Explaining why you subtract the first index of each level shows you thought about trees that are 3000 levels deep.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"can you do it with DFS?"**, think: pass (depth, position) down the recursion, visit left before right, store the first position seen at each depth, and measure every node against it. To avoid overflow, compute the children's positions from position - first[depth].

### Interview Follow-up Questions

- How would you solve it with DFS instead of BFS?
- How would you also return which level has the maximum width?
- What changes if the width counted only the real nodes on each level?

### Pattern Connections

- Binary Tree Level Order Traversal (the BFS skeleton).
- Check Completeness of a Binary Tree (the same heap numbering of positions).
- Vertical Order Traversal of a Binary Tree (giving every node a coordinate).

> **Complexity Summary**
> 
> Simulating null placeholders costs the sum of all level widths, which can be exponential in the depth; BFS with normalised heap indices runs in O(n) time and O(n) space.

---

## 12. Final Summary

- **Pattern:** level order BFS with heap positions.
- **Positions:** left child 2i, right child 2i + 1.
- **Width:** last position - first position + 1 on each level.
- **Overflow:** subtract the level's first position before computing children.
- **Time:** O(n); **Space:** O(n).

---

# Practice in the code editor

## Problem

Given the root of a binary tree, return the maximum width of the given tree.

The maximum width of a tree is the maximum width among all levels.

The width of one level is defined as the length between the end-nodes (the leftmost and rightmost non-null nodes), where the null nodes between the end-nodes that would be present in a complete binary tree extending down to that level are also counted into the length calculation.

It is guaranteed that the answer will be in the range of a 32-bit signed integer.

Input format: one line with the tree in level order (the same format LeetCode uses): values separated by spaces, level by level from left to right, with null for a missing child and trailing nulls left out.

Output format: a single integer, the maximum width of the tree.

## Examples

**Example 1**

```
Input:  root = [1,3,2,5,3,null,9]
Output: 4
```

The maximum width exists in the third level with length 4 (5,3,null,9).
**Example 2**

```
Input:  root = [1,3,2,5,null,null,9,6,null,7]
Output: 7
```

The maximum width exists in the fourth level with length 7 (6,null,null,null,null,null,7).
**Example 3**

```
Input:  root = [1,3,2,5]
Output: 2
```

The maximum width exists in the second level with length 2 (3,2).

## Constraints

- `The number of nodes in the tree is in the range [1, 3000].`
- `-100 <= Node.val <= 100`

## Hints

<details><summary>Hint 1</summary>

Number the positions of a complete binary tree like an array heap: if a node has index i, its left child has index 2i and its right child 2i + 1.

</details>

<details><summary>Hint 2</summary>

Traverse the tree level by level and keep each node's index. The width of a level is the last index minus the first index plus one.

</details>

<details><summary>Hint 3</summary>

Indices double on every level, so on a deep tree they overflow. Subtract the first index of the level from every index on that level before computing the children's indices.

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
1 3 2 5 3 null 9
```

Expected output:

```
4
```
**Test 2**

Input:

```
1 3 2 5 null null 9 6 null 7
```

Expected output:

```
7
```
**Test 3**

Input:

```
1 3 2 5
```

Expected output:

```
2
```

