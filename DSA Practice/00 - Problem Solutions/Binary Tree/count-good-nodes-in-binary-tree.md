# Count Good Nodes in Binary Tree

Difficulty: **Intermediate** · Level 1 · 7 min read · Tags: trees, dfs · Category: Binary Tree

> Checking every ancestor separately versus carrying a single running maximum down the tree.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/count-good-nodes-in-binary-tree  
Code editor: https://algorithmxlr8.io/solve-dsa/count-good-nodes-in-binary-tree

## 1. Problem Statement

**Problem Summary:** Given the root of a binary tree, a node X is called good if, along the path from the root to X, no node has a value greater than X. Return the count of good nodes in the tree.

![](../images/count-good-nodes-in-binary-tree/1786176728524-14270369.png)

*What goes in, what comes out*

| Field | Detail |
|---|---|
| Input | root, the root node of a binary tree. |
| Output | An integer, the count of good nodes. |
| Constraint | The root itself is always considered good, since it has no ancestors that could be larger. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Top down recursion, carrying the maximum value seen so far along the current root to node path. |
| Difficulty | Intermediate |
| Tags | Trees, Depth First Search |
| Interview Focus | Recognising that only a single running maximum needs to be passed down the recursion, rather than checking every ancestor separately for each node. |

---

## 3. Understand the Problem

A node is good exactly when it is at least as large as every value that appeared before it on the path down from the root. This is naturally a top down property, best checked while descending the tree.

> **Imagine a group of climbers moving upward along a single winding path, each recording the highest altitude reached so far. A climber's current position is marked as a personal best moment only if it is at least as high as the highest point reached earlier on the same climb, which is exactly the running maximum carried forward along the path.**
> 
> Analogy: Marking Runners Who Set A New Personal Best Height As They Climb

![](../images/count-good-nodes-in-binary-tree/1786176729492-859116784.png)

*A node is good if it is at least as large as every value seen from the root down to it*

---

## 4. Understand with Examples

### Example: root 3, left child 1 with its own child 3, right child 4 with its own child 5

| Step | Result |
|---|---|
| 3 at the root, always good | counted |
| 1, smaller than the running maximum 3 | not counted |
| 3 under 1, equal to the running maximum 3 | counted |
| 4, larger than the running maximum 3 | counted, running maximum becomes 4 |
| 5 under 4, larger than the running maximum 4 | counted |
| Answer | 4 |

### Example: a single node tree

| Step | Result |
|---|---|
| The root alone | always counted as good |
| Answer | 1 |

### Edge case: a tree with strictly decreasing values going down one branch

Only the root is good in this case, since every node after it is smaller than the running maximum established at the root.

---

## 5. How Should We Think?

Checking every ancestor separately for each node works, but carrying forward just the running maximum value while descending the tree makes each node's check instantaneous.

> 💡 **How Should We Think?**
> 
> Observation 1: A node is good exactly when its value is greater than or equal to the largest value seen anywhere from the root down to it, not including the node itself.  
>   
> Observation 2: This largest value only ever needs to be tracked as a single running number, updated as the traversal moves down to each child.  
>   
> Observation 3: At the root, the running maximum starts as the root's own value, since it has no ancestors and is always good by definition.  
>   
> Observation 4: When moving to a child, the value passed down for that child's own check is the larger of the current running maximum and the current node's value, correctly reflecting everything seen so far along that specific path.

![](../images/count-good-nodes-in-binary-tree/1786176730142-177773471.png)

*One value, the running maximum along the path, is all that needs to be carried down the tree*

Carrying a single running maximum down the recursion removes any need to walk back up to the root separately for every node.

---

## 6. Brute Force Solution

For every node in the tree, separately walk back up to the root, checking whether any ancestor along the way has a larger value, and count the node as good if none do.

### Step by step algorithm

- Visit every node in the tree.
- For each node, trace the path back up to the root, comparing its value against every ancestor.
- Count it as good if no ancestor has a strictly larger value.

![](../images/count-good-nodes-in-binary-tree/1786176730824-343072132.png)

*Brute force, for every node, separately check every one of its ancestors*

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

struct TreeNode {
    int val;
    TreeNode *left, *right;
    TreeNode(int v) : val(v), left(nullptr), right(nullptr) {}
};

void collectPathsAndCheck(TreeNode* node, vector<int>& pathSoFar, int& count) {
    if (!node) return;
    bool isGood = true;
    for (int ancestorVal : pathSoFar) {
        if (ancestorVal > node->val) { isGood = false; break; }   // checks every ancestor separately
    }
    if (isGood) count++;
    pathSoFar.push_back(node->val);
    collectPathsAndCheck(node->left, pathSoFar, count);
    collectPathsAndCheck(node->right, pathSoFar, count);
    pathSoFar.pop_back();
}

int goodNodes(TreeNode* root) {
    vector<int> pathSoFar;
    int count = 0;
    collectPathsAndCheck(root, pathSoFar, count);
    return count;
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

    void collectPathsAndCheck(TreeNode node, List<Integer> pathSoFar, int[] count) {
        if (node == null) return;
        boolean isGood = true;
        for (int ancestorVal : pathSoFar) {
            if (ancestorVal > node.val) { isGood = false; break; }   // checks every ancestor separately
        }
        if (isGood) count[0]++;
        pathSoFar.add(node.val);
        collectPathsAndCheck(node.left, pathSoFar, count);
        collectPathsAndCheck(node.right, pathSoFar, count);
        pathSoFar.remove(pathSoFar.size() - 1);
    }

    int goodNodes(TreeNode root) {
        int[] count = {0};
        collectPathsAndCheck(root, new ArrayList<>(), count);
        return count[0];
    }
}
```

**python**

```python
def collect_paths_and_check(node, path_so_far, count):
    if not node:
        return count
    is_good = all(ancestor_val <= node.val for ancestor_val in path_so_far)   # checks every ancestor separately
    if is_good:
        count += 1
    path_so_far.append(node.val)
    count = collect_paths_and_check(node.left, path_so_far, count)
    count = collect_paths_and_check(node.right, path_so_far, count)
    path_so_far.pop()
    return count


def good_nodes(root):
    return collect_paths_and_check(root, [], 0)
```

### Why the code is written this way

- Maintaining the full path as a list allows checking every ancestor directly, matching the problem statement closely.
- Removing the current node from the path list after recursing into both children keeps the path accurate for sibling branches.

---

## 7. Analyze the Brute Force

This correctly counts good nodes, since every ancestor is genuinely checked for each node.

> **Note**
> 
> **Time:** O of n squared in the worst case, for a skewed tree, since checking a deep node's ancestors takes time proportional to its depth.  
> **Space:** O(n), for storing the path so far.

**Limitation:** the maximum among the ancestors could simply be remembered as the traversal proceeds, rather than re-scanning the entire ancestor list for every single node.

---

## 8. Optimize the Solution

> 💡 **Why Carrying A Single Running Maximum Is Enough**
> 
> Why re-scanning ancestors is unnecessary: only the single largest ancestor value actually matters for deciding whether the current node is good, so remembering just that one number as the traversal descends removes the need to look at every ancestor individually.  
>   
> What changes: pass a single running maximum value down the recursion. At each node, compare it against this running maximum to decide if it is good, then pass down the larger of the two values to its children.

Start the recursion at the root with the running maximum equal to the root's own value, since the root is always good. At each node, if its value is greater than or equal to the running maximum passed in, count it as good. Recurse into both children, passing down the larger of the running maximum and the current node's value.

---

## 9. Optimized Solution

Each node performs exactly one comparison against the running maximum, with no need to look back at any ancestor individually.

### Dry run for root 3, left child 1 with child 3, right child 4 with child 5

| Node | Running Maximum Passed In | Good |
|---|---|---|
| 3, the root | 3, since it starts here | yes |
| 1 | 3 | no, since 1 is less than 3 |
| 3, under 1 | 3 | yes, equal counts as good |
| 4 | 3 | yes, updates running maximum to 4 |
| 5, under 4 | 4 | yes |

![](../images/count-good-nodes-in-binary-tree/1786176731457-544338935.png)

*The running maximum is passed down and updated as the traversal descends the tree*

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

struct TreeNode {
    int val;
    TreeNode *left, *right;
    TreeNode(int v) : val(v), left(nullptr), right(nullptr) {}
};

void dfs(TreeNode* node, int maxSoFar, int& count) {
    if (!node) return;
    if (node->val >= maxSoFar) count++;
    int newMax = max(maxSoFar, node->val);
    dfs(node->left, newMax, count);
    dfs(node->right, newMax, count);
}

int goodNodes(TreeNode* root) {
    int count = 0;
    dfs(root, root->val, count);
    return count;
}
```

**java**

```java
public class Main {
    static class TreeNode {
        int val;
        TreeNode left, right;
        TreeNode(int v) { val = v; }
    }

    void dfs(TreeNode node, int maxSoFar, int[] count) {
        if (node == null) return;
        if (node.val >= maxSoFar) count[0]++;
        int newMax = Math.max(maxSoFar, node.val);
        dfs(node.left, newMax, count);
        dfs(node.right, newMax, count);
    }

    int goodNodes(TreeNode root) {
        int[] count = {0};
        dfs(root, root.val, count);
        return count[0];
    }
}
```

**python**

```python
def dfs(node, max_so_far, count):
    if not node:
        return count
    if node.val >= max_so_far:
        count += 1
    new_max = max(max_so_far, node.val)
    count = dfs(node.left, new_max, count)
    count = dfs(node.right, new_max, count)
    return count


def good_nodes(root):
    return dfs(root, root.val, 0)
```

### Why This Works

The running maximum passed into a node always equals the largest value among all of its ancestors, since it is carried forward and updated correctly at every step of the descent. Comparing the current node directly against this single number is exactly equivalent to comparing it against every ancestor individually, since the running maximum already represents the largest of them all.

> **Note**
> 
> **Time:** O(n), visiting every node exactly once with a constant time comparison at each.  
> **Space:** O(h), for the recursion stack, where h is the height of the tree.

---

## 10. Complexity Comparison

![](../images/count-good-nodes-in-binary-tree/1786176732156-782827387.png)

*Passing the running maximum down the tree checks each node in constant time per node*

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Check every ancestor separately | O of n squared worst case | O(n) | Correct but slow for deep, skewed trees. |
| Carry a running maximum downward | O(n) | O(h) | This is the expected solution for this problem. |

---

## 11. Key Takeaways

This problem is a clean example of replacing a full ancestor scan with a single carried value, a pattern that shows up whenever a node's answer depends only on the maximum, minimum, or sum along its path from the root.

### Common Mistakes

- Using strictly greater than instead of greater than or equal to, which would incorrectly exclude a node exactly equal to the running maximum.
- Forgetting to initialize the running maximum correctly at the root, which should start as the root's own value, not some default like zero or negative infinity, unless negative values are explicitly handled.
- Recomputing the maximum from scratch at every node instead of simply carrying it forward from the parent.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| Single node tree | Always exactly one good node, the root itself. |
| All values strictly increasing down one path | Every node along that path is good. |
| All values strictly decreasing down one path | Only the root is good. |

### Interview Tips

Point out early that only a single running maximum needs to be tracked, since spotting this simplification is exactly the insight that separates the optimal solution from the more obvious ancestor scanning approach.

> **Note**
> 
> If the interviewer asks **"how would you also return the list of good nodes, not just the count"**, think: pass an accumulating list down the recursion alongside the running maximum, appending the current node whenever it qualifies as good.

### Interview Follow-up Questions

- How would you also return the actual list of good nodes?
- How would this change if good meant strictly greater than every ancestor, not greater than or equal to?
- Can you solve this iteratively using an explicit stack that also tracks the running maximum?

### Pattern Connections

- Path Sum and Path Sum III, which also carry a running value, a sum instead of a maximum, down the recursion from the root.
- Any tree problem where a node's answer depends on an aggregate, maximum, minimum, or sum, of values along its path from the root.

> **Note**
> 
> Brute force: O of n squared time, O(n) space. Optimized: O(n) time, O(h) space.

---

## 12. Final Summary

- **Pattern:** top down recursion, carrying the running maximum value seen so far along the current path.
- **Core Idea:** a node is good exactly when it is at least as large as the single running maximum passed down from its ancestors.
- **Time:** O of n squared for the brute force, O(n) for the optimized version.
- **Space:** O(n) for the brute force, O(h) for the optimized version.
- **Most Important Observation:** the largest ancestor value is all that matters, so it alone needs to be carried down the recursion, not the entire ancestor list.
- **Interview Difficulty:** easy to medium, a clean example of top down state passing in tree recursion.
- **One line memory trick:** carry the running maximum down, a node is good if it meets or beats it.

---

# Practice in the code editor

## Problem

Given a binary tree root, a node X in the tree is named good if in the path from root to X there are no nodes with a value greater than X.

Return the number of good nodes in the binary tree.

Notes:
- The path from the root to X includes both the root and X itself.
- A node whose value equals the maximum seen on its path is still good, only a strictly greater value makes it not good.
- The root is always a good node.

Input format: a single line with the tree in level order, values separated by spaces, using null for a missing child.

Output format: print a single integer, the number of good nodes.

## Examples

**Example 1**

```
Input:  root = [3,1,4,3,null,1,5]
Output: 4
```

The good nodes are the root 3, node 4 (path 3 -> 4), node 5 (path 3 -> 4 -> 5, 5 is the maximum value in the path) and node 3 (path 3 -> 1 -> 3, 3 is the maximum value in the path). The node 1 below 4 is not good because 4 is greater, and the node 1 below the root is not good because 3 is greater.
**Example 2**

```
Input:  root = [3,3,null,4,2]
Output: 3
```

Node 2 is not good, because the path 3 -> 3 -> 2 contains 3, which is higher than 2. The root 3, its child 3 and the node 4 are good.
**Example 3**

```
Input:  root = [2,null,4,10,8,null,null,4]
Output: 4
```

The good nodes are 2, 4, 10 and 8. The last node 4 is on the path 2 -> 4 -> 8 -> 4, where 8 is greater than 4, so it is not good.

## Constraints

- `The number of nodes in the binary tree is in the range [1, 10^5].`
- `Each node's value is between [-10^4, 10^4].`

## Hints

<details><summary>Hint 1</summary>

Pass the maximum value seen so far down the path.

</details>

<details><summary>Hint 2</summary>

A node is good when its value is at least that maximum.

</details>

<details><summary>Hint 3</summary>

Update the maximum before visiting the children.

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
3 1 4 3 null 1 5
```

Expected output:

```
4
```

