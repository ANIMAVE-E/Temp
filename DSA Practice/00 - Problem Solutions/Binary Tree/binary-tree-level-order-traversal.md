# Binary Tree Level Order Traversal

Difficulty: **Beginner** · Level 2 · 8 min read · Tags: tree, bfs · Category: Binary Tree

> Brute force to optimized: DFS with a depth map versus a queue-based BFS with a per-round size snapshot.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/binary-tree-level-order-traversal  
Code editor: https://algorithmxlr8.io/solve-dsa/binary-tree-level-order-traversal

## 1. Problem Statement

**Problem Summary:** Given the root of a binary tree, return the level order traversal of its node values (from left to right, level by level, top to bottom).

![](../images/binary-tree-level-order-traversal/1785430414129-229968824.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | root of a binary tree |
| Output | A list of lists, each inner list holding one level's node values left to right |
| Goal | Use breadth-first search (BFS) with a queue, processing one full level at a time |
| Constraints | Up to 2000 nodes |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Level by level, top to bottom" | Breadth-first search (BFS) using a queue is the natural fit, since BFS visits nodes in exactly this level-by-level order |

---

## 3. Understand the Problem

BFS naturally processes nodes in level order if the queue is drained in discrete "rounds", one round per level: capture the current queue's size at the start of a round, process exactly that many nodes (collecting their values and enqueuing their children), and that round's collected values form one complete level.

> **Analogy: Announcing Names Floor by Floor in a Building Evacuation**
> 
> Picture evacuating a building floor by floor, announcing everyone's name on the current floor completely before moving on to announce the next floor down, never mixing names from different floors together.

![](../images/binary-tree-level-order-traversal/1785430415909-879948823.png)

*BFS with a queue, processing one full level at a time before moving to the next*

---

## 4. Understand with Examples

### Example: tree = [3, 9, 20, null, null, 15, 7]

Result: [[3],[9,20],[15,7]].

---

## 5. How Should We Think?

> 💡 **Building the Intuition**
> 
> Observation 1: A queue-based BFS visits nodes in level order overall, but by default does not separate them into distinct levels automatically.  
>   
> Observation 2: Capturing the queue's CURRENT size at the start of each round, and processing exactly that many nodes before enqueuing any of their children, ensures the round corresponds to exactly one tree level.  
>   
> Observation 3: Repeating this "process a fixed-size batch, then move to the next" pattern until the queue is empty naturally produces one list of values per level, in order.

This leads to a queue-based BFS where each iteration processes exactly the current queue length worth of nodes, forming one level's output list.

---

## 6. Brute Force Solution

Use DFS instead, tracking each node's depth as it is visited, and group all node values by depth only AFTER the traversal completes.

**python**

```python
def level_order_brute(root):
    if root is None:
        return []
    levels = {}
    def dfs(node, depth):
        if node is None:
            return
        levels.setdefault(depth, []).append(node.val)     # grouped by depth, filled in DFS order
        dfs(node.left, depth + 1)
        dfs(node.right, depth + 1)
    dfs(root, 0)
    return [levels[d] for d in sorted(levels)]
```

**java**

```java
// Conceptually: run a DFS tracking each node's depth, appending its
// value into a map keyed by depth, then convert the map to an ordered
// list of lists afterward. Correct, but DFS does not naturally guarantee
// left-to-right order within a level unless carefully managed, and needs
// a post-processing step to assemble the final structure.
```

### Why the code is written this way

- Grouping node values by depth via DFS implements level order indirectly.
- This needs a separate map data structure and a post-processing step, while BFS naturally produces the levels directly during traversal, with no extra bookkeeping.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(n).  
> **Space:** O(n) for the depth map plus recursion depth.

**Limitation:** BFS with a queue produces the levels directly and in order, without needing a separate grouping map.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Start a queue containing just the root (if not null). While the queue is non-empty: record its current size as the number of nodes in THIS level. Process exactly that many nodes: dequeue each, record its value into the current level's list, and enqueue its non-null children. After processing that many nodes, the current level's list is complete; append it to the result and move to the next round.

Use a queue-based BFS, processing exactly the current queue size worth of nodes per round to isolate each level.

---

## 9. Optimized Solution

### Dry run for [3,9,20,null,null,15,7]

| Round | Queue size at start | Level collected |
|---|---|---|
| 1 | 1 (just 3) | [3] |
| 2 | 2 (9, 20) | [9, 20] |
| 3 | 2 (15, 7) | [15, 7] |

**python**

```python
from collections import deque

def level_order(root):
    if root is None:
        return []
    result = []
    queue = deque([root])
    while queue:
        level_size = len(queue)                          # snapshot THIS level's size
        level = []
        for _ in range(level_size):
            node = queue.popleft()
            level.append(node.val)
            if node.left:
                queue.append(node.left)
            if node.right:
                queue.append(node.right)
        result.append(level)
    return result
```

**java**

```java
import java.util.*;

public class Main {
    static List<List<Integer>> levelOrder(TreeNode root) {
        List<List<Integer>> result = new ArrayList<>();
        if (root == null) return result;
        Queue<TreeNode> queue = new LinkedList<>();
        queue.add(root);
        while (!queue.isEmpty()) {
            int levelSize = queue.size();                    // snapshot THIS level's size
            List<Integer> level = new ArrayList<>();
            for (int i = 0; i < levelSize; i++) {
                TreeNode node = queue.poll();
                level.add(node.val);
                if (node.left != null) queue.add(node.left);
                if (node.right != null) queue.add(node.right);
            }
            result.add(level);
        }
        return result;
    }
}
```

**cpp**

```cpp
vector<vector<int>> levelOrder(TreeNode* root) {
    vector<vector<int>> result;
    if (!root) return result;
    queue<TreeNode*> q;
    q.push(root);
    while (!q.empty()) {
        int levelSize = q.size();                            // snapshot THIS level's size
        vector<int> level;
        for (int i = 0; i < levelSize; i++) {
            TreeNode* node = q.front(); q.pop();
            level.push_back(node->val);
            if (node->left) q.push(node->left);
            if (node->right) q.push(node->right);
        }
        result.push_back(level);
    }
    return result;
}
```

### Why This Works

Snapshotting the queue's size at the very start of each round, before any children are enqueued in that same round, guarantees that processing exactly that many dequeues consumes exactly one level's worth of nodes, correctly separating levels without any extra bookkeeping, while a plain queue-based BFS already guarantees left-to-right order within each level.

> **Time and Space Complexity**
> 
> **Time:** O(n).  
> **Space:** O(n) for the queue and result, in the worst case (a wide, shallow tree).

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| DFS with a depth map, grouped afterward | O(n) | O(n) | Correct, but indirect and needs post-processing. |
| BFS with a queue, snapshot per round | O(n) | O(n) | The expected, natural solution. |

---

## 11. Key Takeaways

Binary Tree Level Order Traversal is the foundational BFS-on-trees problem: the "snapshot queue size per round" trick is the key technique for separating BFS output into discrete levels.

### Common Mistakes

- Forgetting to snapshot the queue size BEFORE enqueuing any children in the current round, which would incorrectly mix levels together.
- Not handling the empty tree (null root) case, which should simply return an empty list.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| Empty tree | Returns an empty list. |
| A completely skewed tree (every node has only one child) | Each level has exactly one node. |

### Interview Tips

Explicitly stating "snapshot the queue size at the start of each round to separate levels" is the single most important detail to communicate for this pattern.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"level by level, top to bottom"**, think: BFS with a queue, snapshotting the queue size per round.

### Interview Follow-up Questions

- How would you modify this to alternate direction per level (a zigzag level order traversal)?

### Pattern Connections

- Binary Tree Right Side View and Zigzag Level Order Traversal, both build directly on this same round-based BFS technique.

> **Complexity Summary**
> 
> Both approaches cost O(n) time and space; BFS with the snapshot-size trick is the direct, standard solution requiring no post-processing.

---

## 12. Final Summary

- **Pattern:** BFS with a queue, using the "snapshot queue size per round" trick to separate levels.
- **Core Idea:** process exactly the current queue size worth of nodes per round, before any of that round's children get enqueued.
- **Time:** O(n) for both approaches.
- **Space:** O(n) for both approaches.
- **Most Important Observation:** snapshotting the queue size before enqueuing children is what correctly isolates each level.
- **Interview Difficulty:** a foundational, easy to medium BFS-on-trees problem.
- **One line memory trick:** snapshot the queue size, then drain exactly that many.

---

# Practice in the code editor

## Problem

Given the root of a binary tree, return the level order traversal of its nodes' values. (i.e., from left to right, level by level).

The root forms the first level, its children form the second level, their children the third level, and so on. Within each level the nodes are listed from left to right, and the levels are listed from top to bottom. A breadth first search with a queue, processing one level at a time, produces exactly this order. The traversal of an empty tree is empty.

Input format: a single line with the tree in level order (the same order LeetCode uses), values separated by spaces, with null for a missing child. Trailing null values may be left out.

Output format: print each level on its own line, starting with the root's level, with the values of the level separated by spaces. Print nothing for an empty tree.

## Examples

**Example 1**

```
Input:  root = [3,9,20,null,null,15,7]
Output: [[3],[9,20],[15,7]]
```

The root 3 is the first level. Its children 9 and 20 form the second level. 9 has no children and 20 has children 15 and 7, which form the third level.

## Constraints

- `The number of nodes in the tree is in the range [0, 2000]`
- `-1000 <= Node.val <= 1000`

## Hints

<details><summary>Hint 1</summary>

Use BFS with a queue.

</details>

<details><summary>Hint 2</summary>

Snapshot the queue size at the start of each round.

</details>

<details><summary>Hint 3</summary>

Process exactly that many nodes before enqueuing any children from this round.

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
3 9 20 null null 15 7
```

Expected output:

```
3
9 20
15 7
```

