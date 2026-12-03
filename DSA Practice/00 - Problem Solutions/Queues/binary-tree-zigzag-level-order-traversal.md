# Binary Tree Zigzag Level Order Traversal

Difficulty: **Intermediate** · Level 2 · 8 min read · Tags: trees, bfs, queues · Category: Queues

> Normal level order traversal with a reversal pass afterward, versus building each level in the correct direction directly.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/binary-tree-zigzag-level-order-traversal  
Code editor: https://algorithmxlr8.io/solve-dsa/binary-tree-zigzag-level-order-traversal

## 1. Problem Statement

**Problem Summary:** Given the root of a binary tree, return the values of its nodes as a level order traversal, but alternate the direction of each level, starting left to right for the root level, then right to left for the next level, and so on.

![](../images/binary-tree-zigzag-level-order-traversal/1786174405008-369845303.png)

*What goes in, what comes out*

| Field | Detail |
|---|---|
| Input | root, the root node of a binary tree. |
| Output | A list of levels, where each level is a list of node values, alternating between left to right and right to left order. |
| Constraint | The tree can be empty, in which case the result is simply an empty list. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Breadth first search, level by level, with the direction of each level's output alternated. |
| Difficulty | Intermediate |
| Tags | Trees, Breadth First Search, Queues |
| Interview Focus | Recognising this as ordinary level order traversal with one small twist, reversing every other level, rather than a completely different traversal technique. |

---

## 3. Understand the Problem

This problem is level order traversal at its core, using a queue to visit the tree one level at a time. The only real difference is that every second level needs to be output in the opposite order from how it was collected.

> **Ancient boustrophedon writing reads left to right on one line, then right to left on the next line, back and forth like an ox ploughing a field. Reading each level of the tree in alternating directions follows exactly this same back and forth pattern, one level per line.**
> 
> Analogy: Reading A Book Written In Boustrophedon Style

![](../images/binary-tree-zigzag-level-order-traversal/1786174406156-769712021.png)

*Level 0 goes left to right as 3, level 1 goes left to right as 9, 20, level 2 goes right to left as 7, 15*

---

## 4. Understand with Examples

### Example: tree with root 3, children 9 and 20, and 20 has children 15 and 7

| Step | Result |
|---|---|
| Level 0, left to right | 3 |
| Level 1, left to right | 9, 20 |
| Level 2, right to left | 7, 15 |
| Answer | 3 then 9, 20 then 7, 15 |

### Example: a single node tree with value 1

| Step | Result |
|---|---|
| Only level 0 exists | 1 |
| Answer | a single level containing 1 |

### Edge case: an empty tree

With no root node at all, there are no levels to visit, so the answer is simply an empty list.

---

## 5. How Should We Think?

The zigzag requirement can feel like it needs a new traversal technique, but it is really just an output detail layered on top of ordinary level order traversal.

> 💡 **How Should We Think?**
> 
> Observation 1: A normal level order traversal already visits the tree one full level at a time using a queue, processing every node currently in the queue before moving to their children.  
>   
> Observation 2: The order nodes are discovered within a level, left child before right child, always matches a natural left to right reading of that level.  
>   
> Observation 3: Since every level's natural order is already known, alternating the output direction just means reversing the collected values for every second level, using the level's index to decide.  
>   
> Observation 4: This reversal can be done either while collecting the level, or as a final step after the level is fully collected, both give the same result.

![](../images/binary-tree-zigzag-level-order-traversal/1786174407036-131796566.png)

*Same queue based level order, just reverse alternate levels before saving them*

Separating the traversal, which never changes, from the output direction, which alternates, is what makes this problem simple once seen clearly.

---

## 6. Brute Force Solution

Perform a completely normal level order traversal first, collecting every level left to right, then go back and reverse every alternate level afterward.

### Step by step algorithm

- Use a queue to perform a standard level order traversal, collecting each level as a list of values.
- Once every level has been collected, go through the list of levels.
- Reverse every level whose index is odd.

![](../images/binary-tree-zigzag-level-order-traversal/1786174407957-434402054.png)

*Brute force, collect normal levels then reverse the odd ones as a separate step*

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

struct TreeNode {
    int val;
    TreeNode *left, *right;
    TreeNode(int v) : val(v), left(nullptr), right(nullptr) {}
};

vector<vector<int>> zigzagLevelOrder(TreeNode* root) {
    vector<vector<int>> result;
    if (!root) return result;
    queue<TreeNode*> q;
    q.push(root);
    while (!q.empty()) {
        int size = (int)q.size();
        vector<int> level;
        for (int i = 0; i < size; i++) {
            TreeNode* node = q.front(); q.pop();
            level.push_back(node->val);
            if (node->left) q.push(node->left);
            if (node->right) q.push(node->right);
        }
        result.push_back(level);
    }
    for (int i = 1; i < (int)result.size(); i += 2) {
        reverse(result[i].begin(), result[i].end());   // fix up every odd indexed level afterward
    }
    return result;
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

    List<List<Integer>> zigzagLevelOrder(TreeNode root) {
        List<List<Integer>> result = new ArrayList<>();
        if (root == null) return result;
        Queue<TreeNode> queue = new LinkedList<>();
        queue.offer(root);
        while (!queue.isEmpty()) {
            int size = queue.size();
            List<Integer> level = new ArrayList<>();
            for (int i = 0; i < size; i++) {
                TreeNode node = queue.poll();
                level.add(node.val);
                if (node.left != null) queue.offer(node.left);
                if (node.right != null) queue.offer(node.right);
            }
            result.add(level);
        }
        for (int i = 1; i < result.size(); i += 2) {
            Collections.reverse(result.get(i));         // fix up every odd indexed level afterward
        }
        return result;
    }
}
```

**python**

```python
from collections import deque


class TreeNode:
    def __init__(self, val, left=None, right=None):
        self.val = val
        self.left = left
        self.right = right


def zigzag_level_order(root):
    result = []
    if not root:
        return result
    queue = deque([root])
    while queue:
        level = []
        for _ in range(len(queue)):
            node = queue.popleft()
            level.append(node.val)
            if node.left:
                queue.append(node.left)
            if node.right:
                queue.append(node.right)
        result.append(level)
    for i in range(1, len(result), 2):
        result[i].reverse()               # fix up every odd indexed level afterward
    return result
```

### Why the code is written this way

- The traversal itself is completely standard level order, keeping the core logic simple and familiar.
- Fixing the direction afterward, as a clearly separate step, makes it easy to see exactly what the zigzag requirement changes.

---

## 7. Analyze the Brute Force

This produces the correct zigzag order, since a normal level order traversal is always correct, and reversing the right levels afterward fixes the direction exactly where needed.

> **Note**
> 
> **Time:** O(n), visiting every node once during the traversal, plus a reversal pass over roughly half the levels.  
> **Space:** O(n), for the queue and the result list.

**Limitation:** this is not really inefficient, but it does an extra full pass over the collected levels that can be avoided by reversing during collection instead.

---

## 8. Optimize the Solution

> 💡 **Why We Can Skip The Separate Reversal Pass**
> 
> Why a separate reversal pass is not strictly needed: the direction of the current level, left to right or right to left, is already known the moment that level's traversal begins, since it only depends on the level's index.  
>   
> What changes: while collecting a level's values from the queue, insert them directly into the correct position immediately, using a small check on the level's index, instead of collecting normally and reversing afterward.

Perform the same queue based level order traversal. While collecting each level, check whether the current level's index is even or odd. If it is odd, insert each node's value at the front of that level's list instead of the back, building the reversed order directly as the level is collected.

---

## 9. Optimized Solution

The traversal itself does not change at all, only where each value is placed within its level's list changes, based on the level's direction.

### Dry run for root 3, children 9 and 20, and 20 has children 15 and 7

| Level | Direction | Collected As |
|---|---|---|
| 0 | left to right | 3 |
| 1 | left to right | 9, 20 |
| 2 | right to left | 7, 15 |

![](../images/binary-tree-zigzag-level-order-traversal/1786174408603-825413539.png)

*Each level is collected in normal order, then reversed only when its level index is odd*

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

struct TreeNode {
    int val;
    TreeNode *left, *right;
    TreeNode(int v) : val(v), left(nullptr), right(nullptr) {}
};

vector<vector<int>> zigzagLevelOrder(TreeNode* root) {
    vector<vector<int>> result;
    if (!root) return result;
    queue<TreeNode*> q;
    q.push(root);
    bool leftToRight = true;
    while (!q.empty()) {
        int size = (int)q.size();
        deque<int> level;
        for (int i = 0; i < size; i++) {
            TreeNode* node = q.front(); q.pop();
            if (leftToRight) level.push_back(node->val);
            else level.push_front(node->val);        // build the reversed order directly
            if (node->left) q.push(node->left);
            if (node->right) q.push(node->right);
        }
        result.push_back(vector<int>(level.begin(), level.end()));
        leftToRight = !leftToRight;
    }
    return result;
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

    List<List<Integer>> zigzagLevelOrder(TreeNode root) {
        List<List<Integer>> result = new ArrayList<>();
        if (root == null) return result;
        Queue<TreeNode> queue = new LinkedList<>();
        queue.offer(root);
        boolean leftToRight = true;
        while (!queue.isEmpty()) {
            int size = queue.size();
            LinkedList<Integer> level = new LinkedList<>();
            for (int i = 0; i < size; i++) {
                TreeNode node = queue.poll();
                if (leftToRight) level.addLast(node.val);
                else level.addFirst(node.val);        // build the reversed order directly
                if (node.left != null) queue.offer(node.left);
                if (node.right != null) queue.offer(node.right);
            }
            result.add(level);
            leftToRight = !leftToRight;
        }
        return result;
    }
}
```

**python**

```python
from collections import deque


class TreeNode:
    def __init__(self, val, left=None, right=None):
        self.val = val
        self.left = left
        self.right = right


def zigzag_level_order(root):
    result = []
    if not root:
        return result
    queue = deque([root])
    left_to_right = True
    while queue:
        level = deque()
        for _ in range(len(queue)):
            node = queue.popleft()
            if left_to_right:
                level.append(node.val)
            else:
                level.appendleft(node.val)      # build the reversed order directly
            if node.left:
                queue.append(node.left)
            if node.right:
                queue.append(node.right)
        result.append(list(level))
        left_to_right = not left_to_right
    return result
```

### Why This Works

Every node still gets discovered in exactly the same order as a normal level order traversal, left child before right child, level by level. Choosing to insert at the front instead of the back for odd levels simply changes where each value lands within its own level's list, producing the reversed order directly without needing a second pass over already collected data.

> **Note**
> 
> **Time:** O(n), the same single traversal as the brute force, without an extra reversal pass.  
> **Space:** O(n), for the queue and the result list.

---

## 10. Complexity Comparison

![](../images/binary-tree-zigzag-level-order-traversal/1786174409251-663870464.png)

*Both approaches use the same queue based traversal underneath*

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Normal traversal, reverse afterward | O(n) | O(n) | Perfectly fine, simple to explain and implement. |
| Insert in correct direction directly | O(n) | O(n) | Slightly more elegant, avoids a separate reversal pass. |

---

## 11. Key Takeaways

This problem is a gentle introduction to layering a small output transformation on top of a standard traversal, a pattern that appears in many tree and graph interview variations.

### Common Mistakes

- Reversing the wrong levels, mixing up even and odd level indices for the starting direction.
- Forgetting that the children are still always added to the queue in left then right order, regardless of the current level's output direction.
- Using a plain list instead of something that supports fast insertion at the front, which can make the front insertion approach slow if implemented carelessly.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| Empty tree | The answer is an empty list, there are no levels to process. |
| Tree that is a single straight line, only left or only right children | Each level has exactly one node, so reversing it has no visible effect. |
| A tree with many levels | The direction keeps alternating correctly across every level, not just the first two. |

### Interview Tips

Point out early that this is standard level order traversal with a small twist, since interviewers often want to see that the core breadth first search technique is still clearly understood underneath the added complexity.

> **Note**
> 
> If the interviewer asks **"can you avoid using a deque for the front insertion"**, think: collecting normally and reversing every alternate level afterward works exactly as well, and can be simpler to reason about.

### Interview Follow-up Questions

- How would you print the tree in a normal, non zigzag level order instead?
- How would you adapt this to zigzag only every third level instead of every second one?
- Can you do this using depth first search, tracking the level as a parameter, instead of a queue?

### Pattern Connections

- Binary Tree Level Order Traversal, the direct non zigzag ancestor of this problem.
- Binary Tree Right Side View and Average of Levels in Binary Tree, which all reuse the same queue based level by level scanning idea.

> **Note**
> 
> Both solutions: O(n) time, O(n) space. The optimized version simply avoids one extra pass over the collected levels.

---

## 12. Final Summary

- **Pattern:** breadth first search, level by level, with alternating output direction.
- **Core Idea:** the traversal itself never changes, only whether each level's values are appended normally or built in reverse changes.
- **Time:** O(n) for both solutions.
- **Space:** O(n) for both solutions.
- **Most Important Observation:** the zigzag requirement is purely about output order, the underlying breadth first traversal stays exactly the same.
- **Interview Difficulty:** easy to medium, the core traversal is standard, only the direction bookkeeping needs care.
- **One line memory trick:** same level order traversal, alternate the direction of every level as it is collected.

---

# Practice in the code editor

## Problem

Given the root of a binary tree, return the zigzag level order traversal of its nodes' values. (i.e., from left to right, then right to left for the next level and alternate between).

The root forms the first level, its children the second level, and so on. The first level is read from left to right, the second from right to left, the third from left to right again, and the direction keeps alternating. Only the reading direction changes; each level still contains exactly the nodes at that depth. The traversal of an empty tree is empty.

Input format: a single line with the tree in level order (the same order LeetCode uses), values separated by spaces, with null for a missing child. Trailing null values may be left out.

Output format: print each level on its own line, in zigzag order, with its values separated by spaces. Print nothing for an empty tree.

## Examples

**Example 1**

```
Input:  root = [3,9,20,null,null,15,7]
Output: [[3],[20,9],[15,7]]
```

Level 1 is read left to right: 3. Level 2 is read right to left: 20 9. Level 3 is read left to right again: 15 7.
**Example 2**

```
Input:  root = [1,2,3,4,5,6,7]
Output: [[1],[3,2],[4,5,6,7]]
```

The second level [2,3] is reversed to 3 2, and the third level is read normally.
**Example 3**

```
Input:  root = [1,2,null,3,null,4]
Output: [[1],[2],[3],[4]]
```

Every level has a single node, so the direction makes no difference.

## Constraints

- `The number of nodes in the tree is in the range [0, 2000]`
- `-100 <= Node.val <= 100`

## Hints

<details><summary>Hint 1</summary>

Do a normal BFS level by level.

</details>

<details><summary>Hint 2</summary>

Collect each level's values into a list.

</details>

<details><summary>Hint 3</summary>

Reverse every second level before printing it.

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
20 9
15 7
```

