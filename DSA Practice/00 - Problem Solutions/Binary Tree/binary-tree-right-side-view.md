# Binary Tree Right Side View

Difficulty: **Beginner** · Level 2 · 7 min read · Tags: tree, bfs · Category: Binary Tree

> Brute force to optimized: full level order traversal versus recording only the last node of each BFS round.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/binary-tree-right-side-view  
Code editor: https://algorithmxlr8.io/solve-dsa/binary-tree-right-side-view

## 1. Problem Statement

**Problem Summary:** Given the root of a binary tree, imagine standing on the right side of it; return the values of the nodes visible from that side, ordered from top to bottom.

![](../images/binary-tree-right-side-view/1785430487104-286488385.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | root of a binary tree |
| Output | One value per level, the rightmost visible node at that level |
| Key Insight | The rightmost node of every level is exactly the node visible from the right side at that level |
| Constraints | Up to 100 nodes |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Visible from the right side, level by level" | A level-order BFS where only the LAST node processed per level needs to be recorded |

---

## 3. Understand the Problem

Standing to the right of the tree, at every level the FIRST node your eye reaches (blocked by nothing to its right) is the rightmost node of that level; everything to its left at the same level is hidden behind it. So the answer is simply the rightmost node's value from each level, collected top to bottom.

> **Analogy: Looking at a Row of Buildings From the Side**
> 
> Picture looking at a skyline from the right side, one row (floor) at a time; from that vantage point, only the building furthest to the right on each floor is visible, since it blocks the view of anything behind it on that same floor.

![](../images/binary-tree-right-side-view/1785430489001-863781080.png)

*The rightmost node at every level is exactly the one visible from the right side*

---

## 4. Understand with Examples

### Example: tree = [1, 2, 3, null, 5, null, 4]

Result: [1,3,4]. Level 0 has just 1. Level 1's rightmost is 3. Level 2's rightmost is 4 (even though 5 is also on level 2, on the left side).

---

## 5. How Should We Think?

> 💡 **Building the Intuition**
> 
> Observation 1: A standard level-order BFS visits every level's nodes, in left-to-right order within each level.  
>   
> Observation 2: The LAST node processed within a level's round (in a left-to-right BFS) is exactly that level's rightmost node.  
>   
> Observation 3: Instead of collecting an entire level's values and taking the last one afterward, the algorithm can directly record only the last node's value seen in each round, avoiding storing the full level unnecessarily.

This leads to a level-order BFS, per level directly recording only the LAST node processed in that round.

---

## 6. Brute Force Solution

Perform a full level order traversal, collecting every level's complete list of values, then take the last element of each completed level.

**python**

```python
def right_side_view_brute(root):
    if root is None:
        return []
    levels = []
    queue = [root]
    while queue:
        level = []
        next_queue = []
        for node in queue:
            level.append(node.val)                       # collect the WHOLE level
            if node.left:
                next_queue.append(node.left)
            if node.right:
                next_queue.append(node.right)
        levels.append(level)
        queue = next_queue
    return [level[-1] for level in levels]               # then take the last of each, afterward
```

**java**

```java
// Conceptually: run a full level order traversal, storing every level's
// complete list of values, then take the last element of each completed
// level afterward. Correct, but stores far more data than needed, since
// only the last value per level is ever actually used.
```

### Why the code is written this way

- Collecting full levels and extracting the last value afterward implements the definition in two clear steps.
- This stores every node's value even though only the rightmost one per level is ever used, wasting space that a direct approach avoids.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(n).  
> **Space:** O(n) for storing every level's full contents.

**Limitation:** recording only the last node of each round directly, during the BFS itself, avoids storing every level's full contents.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Run a standard level-order BFS. At the start of each round, note the current queue size (this round's level size). Process exactly that many nodes; for the VERY LAST one processed in this round, record its value directly into the result (instead of building a full level list and extracting the last element afterward).

Use a level-order BFS, directly recording only the last node processed in each round.

---

## 9. Optimized Solution

### Dry run for [1,2,3,null,5,null,4]

| Round (level) | Nodes processed left to right | Recorded value |
|---|---|---|
| 0 | 1 | 1 |
| 1 | 2, 3 | 3 (the last one) |
| 2 | 5, 4 | 4 (the last one) |

**python**

```python
def right_side_view(root):
    if root is None:
        return []
    result = []
    queue = [root]
    while queue:
        level_size = len(queue)
        next_queue = []
        for i in range(level_size):
            node = queue[i]
            if i == level_size - 1:
                result.append(node.val)                      # record only the LAST node of this round
            if node.left:
                next_queue.append(node.left)
            if node.right:
                next_queue.append(node.right)
        queue = next_queue
    return result
```

**java**

```java
import java.util.*;

public class Main {
    static List<Integer> rightSideView(TreeNode root) {
        List<Integer> result = new ArrayList<>();
        if (root == null) return result;
        Queue<TreeNode> queue = new LinkedList<>();
        queue.add(root);
        while (!queue.isEmpty()) {
            int levelSize = queue.size();
            for (int i = 0; i < levelSize; i++) {
                TreeNode node = queue.poll();
                if (i == levelSize - 1) result.add(node.val);          // record only the LAST node of this round
                if (node.left != null) queue.add(node.left);
                if (node.right != null) queue.add(node.right);
            }
        }
        return result;
    }
}
```

**cpp**

```cpp
vector<int> rightSideView(TreeNode* root) {
    vector<int> result;
    if (!root) return result;
    queue<TreeNode*> q;
    q.push(root);
    while (!q.empty()) {
        int levelSize = q.size();
        for (int i = 0; i < levelSize; i++) {
            TreeNode* node = q.front(); q.pop();
            if (i == levelSize - 1) result.push_back(node->val);         // record only the LAST node of this round
            if (node->left) q.push(node->left);
            if (node->right) q.push(node->right);
        }
    }
    return result;
}
```

### Why This Works

Since the BFS processes each level's nodes strictly left to right, the last node dequeued within a given round is guaranteed to be that level's rightmost node, exactly the one visible from the right side; recording it directly during the traversal (rather than after building a full level list) is correct and avoids unnecessary storage.

> **Time and Space Complexity**
> 
> **Time:** O(n).  
> **Space:** O(n) for the queue in the worst case (a wide tree), O(1) extra beyond that for the result.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Full level order, extract last afterward | O(n) | O(n) for every level's full contents | Correct, but stores unnecessary data. |
| BFS, record only the last node per round | O(n) | O(n) for the queue only | The expected, direct solution. |

---

## 11. Key Takeaways

Binary Tree Right Side View is a direct, minimal variant of level-order BFS: recognizing that only the LAST node of each round matters avoids unnecessary storage.

### Common Mistakes

- Using the FIRST node of each round instead of the last, which would give the LEFT side view instead of the right side view.
- Building and storing entire level lists when only the last value of each is ever actually needed.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| Empty tree | Returns an empty list. |
| A tree that is entirely a left-leaning chain | Every level still has exactly one node, so that single node is "visible" from the right at each level. |

### Interview Tips

Explicitly stating "the last node processed in each BFS round is the rightmost node of that level" clarifies the key insight cleanly and quickly.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"what would you see looking at the tree from one side"**, think: level-order BFS, recording the first or last node of each round depending on which side.

### Interview Follow-up Questions

- How would you find the LEFT side view instead, and what single change would that require?

### Pattern Connections

- Binary Tree Level Order Traversal, the direct foundation this problem builds on.

> **Complexity Summary**
> 
> Both approaches cost O(n) time; recording only the last node per round directly avoids the brute force's unnecessary O(n) storage of full level contents.

---

## 12. Final Summary

- **Pattern:** level-order BFS, recording only the last node of each round.
- **Core Idea:** the rightmost node of every level is exactly the node visible from the right side at that level.
- **Time:** O(n) for both approaches.
- **Space:** O(n) for storing full levels in the brute force, O(n) for just the queue in the optimized approach.
- **Most Important Observation:** the last-processed node in a left-to-right BFS round is the rightmost node of that level.
- **Interview Difficulty:** a clean, quick BFS variant problem.
- **One line memory trick:** last node of every round.

---

# Practice in the code editor

## Problem

Given the root of a binary tree, imagine yourself standing on the right side of it, return the values of the nodes you can see ordered from top to bottom.

From the right side you see exactly one node on every level: the rightmost node of that level. This is not always a right child. If the right part of the tree is shorter, a node from the left subtree can be the rightmost node of a deeper level and is visible. An empty tree shows nothing.

Input format: a single line with the tree in level order (the same order LeetCode uses), values separated by spaces, with null for a missing child. Trailing null values may be left out.

Output format: print the visible values from top to bottom on one line, separated by spaces.

## Examples

**Example 1**

```
Input:  root = [1,2,3,null,5,null,4]
Output: [1,3,4]
```

Level 1 is [1], level 2 is [2,3] and level 3 is [5,4]. The rightmost node of each level is 1, 3 and 4.

## Constraints

- `The number of nodes in the tree is in the range [0, 100]`
- `-100 <= Node.val <= 100`

## Hints

<details><summary>Hint 1</summary>

Use BFS with a queue, processing one level per round.

</details>

<details><summary>Hint 2</summary>

The last node processed in each round is that level's rightmost node.

</details>

<details><summary>Hint 3</summary>

Record only that last node's value per round.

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
1 2 3 null 5 null 4
```

Expected output:

```
1 3 4
```

