# House Robber III

Difficulty: **Intermediate** · Level 2 · 9 min read · Tags: dynamic programming, tree, depth first search · Category: Dynamic Programming

> Brute force to optimized: recursion that tries robbing a node plus its grandchildren versus a post-order DFS that returns a rob and a skip value for every node.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/house-robber-iii  
Code editor: https://algorithmxlr8.io/solve-dsa/house-robber-iii

## 1. Problem Statement

**Problem Summary:** Houses form a binary tree and each node holds some money. The thief cannot rob two houses that are directly linked, meaning a node and its child. Return the largest total the thief can rob.

| Aspect | Detail |
|---|---|
| Input | The root of a binary tree with 1 to 10^4 nodes, values 0 to 10^4 |
| Output | The maximum sum of values with no chosen node being the parent of another chosen node |
| Key Insight | Each node needs two answers: best with the node robbed and best with it skipped |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Cannot take two adjacent items" on a tree | House Robber recurrence moved onto a tree |
| Choices at a node depend on choices at its children | Tree DP with a post-order DFS |
| Robbing a node changes what its children may do | Return a pair of values (take, skip) from each subtree |

---

## 3. Understand the Problem

Look at one node. Either the thief robs it or not. If he robs it, its two children are off limits, but the grandchildren are free again. If he skips it, each child is free to be robbed or not, and we take whatever is better for each child's subtree. So the best amount for a subtree depends only on its children's subtrees, which is a perfect fit for solving the children first and combining at the parent.

> **Analogy: Inviting People from a Company Chart**
> 
> You plan a party and want to invite employees from an org chart to maximise total fun, but no one wants to be at the party with their direct boss. For each manager you ask two questions about their team: how much fun if the manager comes, and how much if they stay home. If the manager comes, their direct reports stay home. If the manager stays home, each report's team picks its own better option. Combining these answers from the bottom of the chart to the top gives the best party.

---

## 4. Understand with Examples

### Example: root = [3,2,3,null,3,null,1]

Rob the root 3 and the two grandchildren 3 and 1 for 7. Robbing the two children 2 and 3 only gives 5.

### Example: root = [3,4,5,1,3,null,1]

Robbing the root gives 3 + 1 + 3 + 1 = 8, but skipping it and robbing 4 and 5 gives 9, which is better.

---

## 5. How Should We Think?

> 💡 **Building the Intuition**
> 
> Observation 1: Picking the root plus all grandchildren, or picking every other level, is not always optimal. In the chain 4, 1, 2, 3 the best choice is 4 and 3, which skips two levels in a row.  
>   
> Observation 2: The best for a subtree depends only on whether its root is robbed, so two values per node describe everything the parent needs.  
>   
> Observation 3: If a node is robbed, its children must be skipped; if it is skipped, each child independently takes the larger of its two values.

So a single post-order DFS that returns (take, skip) for every node solves the problem, and the answer is the larger of the two values at the root.

---

## 6. Brute Force Solution

Write rob(node) as the best amount for the subtree of node. Either rob node, adding node.val and rob() of its up to four grandchildren, or skip node and add rob(left) + rob(right). Return the larger. Nothing is cached, so a node's subtree is solved again from its parent and from its grandparent.

**python**

```python
def rob(root):
    if root is None:
        return 0
    take = root.val
    if root.left:
        take += rob(root.left.left) + rob(root.left.right)
    if root.right:
        take += rob(root.right.left) + rob(root.right.right)
    skip = rob(root.left) + rob(root.right)
    return max(take, skip)
```

**java**

```java
class Solution {
    public int rob(TreeNode root) {
        if (root == null) return 0;
        int take = root.val;
        if (root.left != null) take += rob(root.left.left) + rob(root.left.right);
        if (root.right != null) take += rob(root.right.left) + rob(root.right.right);
        int skip = rob(root.left) + rob(root.right);
        return Math.max(take, skip);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Solution {
public:
    int rob(TreeNode* root) {
        if (!root) return 0;
        int take = root->val;
        if (root->left) take += rob(root->left->left) + rob(root->left->right);
        if (root->right) take += rob(root->right->left) + rob(root->right->right);
        int skip = rob(root->left) + rob(root->right);
        return max(take, skip);
    }
};
```

### Why the code is written this way

- Robbing the node forbids its children, so the next allowed houses are the grandchildren.
- Skipping the node leaves both children free, so we ask for their best totals.
- The empty tree returns 0, which also covers missing children and grandchildren.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** Exponential in the worst case. On a long chain the number of calls grows like the Fibonacci numbers, because each node is solved from both its parent and its grandparent.  
> **Space:** O(h) for the recursion stack, where h is the height of the tree.

**Limitation:** the same subtrees are solved over and over. A hash map from node to answer fixes this in O(n), but the cleanest fix is to return two values from each call so that no repetition happens at all.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> The brute force needs rob(grandchild) only because it does not know the best amount of a child's subtree when the child itself is skipped. If every call returns both numbers, take (best with this node robbed) and skip (best with this node not robbed), the parent has everything it needs from its children alone. For a node with children results (leftTake, leftSkip) and (rightTake, rightSkip): take = node.val + leftSkip + rightSkip, and skip = max(leftTake, leftSkip) + max(rightTake, rightSkip). An empty subtree returns (0, 0). One post-order traversal computes the pair for every node exactly once.

Returning a (take, skip) pair from a post-order DFS turns the exponential recursion into a single O(n) pass.

---

## 9. Optimized Solution

### Dry run for root = [3,4,5,1,3,null,1]

| Node (post-order) | take (rob it) | skip (leave it) | Note |
|---|---|---|---|
| 1 (left child of 4) | 1 | 0 | leaf |
| 3 (right child of 4) | 3 | 0 | leaf |
| 4 | 4 + 0 + 0 = 4 | max(1, 0) + max(3, 0) = 4 | both choices tie |
| 1 (right child of 5) | 1 | 0 | leaf |
| 5 | 5 + 0 + 0 = 5 | 0 + max(1, 0) = 1 | left child is empty, (0, 0) |
| 3 (root) | 3 + 4 + 1 = 8 | max(4, 4) + max(5, 1) = 9 | answer = max(8, 9) = 9 |

**python**

```python
def rob(root):
    def dfs(node):
        if node is None:
            return 0, 0
        left_take, left_skip = dfs(node.left)
        right_take, right_skip = dfs(node.right)
        take = node.val + left_skip + right_skip
        skip = max(left_take, left_skip) + max(right_take, right_skip)
        return take, skip

    return max(dfs(root))
```

**java**

```java
class Solution {
    private int[] dfs(TreeNode node) {
        if (node == null) return new int[]{0, 0};
        int[] left = dfs(node.left);
        int[] right = dfs(node.right);
        int take = node.val + left[1] + right[1];
        int skip = Math.max(left[0], left[1]) + Math.max(right[0], right[1]);
        return new int[]{take, skip};
    }

    public int rob(TreeNode root) {
        int[] res = dfs(root);
        return Math.max(res[0], res[1]);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Solution {
    pair<int, int> dfs(TreeNode* node) {
        if (!node) return {0, 0};
        auto [leftTake, leftSkip] = dfs(node->left);
        auto [rightTake, rightSkip] = dfs(node->right);
        int take = node->val + leftSkip + rightSkip;
        int skip = max(leftTake, leftSkip) + max(rightTake, rightSkip);
        return {take, skip};
    }
public:
    int rob(TreeNode* root) {
        auto [take, skip] = dfs(root);
        return max(take, skip);
    }
};
```

### Why This Works

Any valid choice inside a subtree either includes its root or not. If it includes the root, the children are excluded, and the rest splits into independent valid choices in the two child subtrees where the children are skipped, which is at most leftSkip + rightSkip more. If it excludes the root, the two child subtrees are completely independent and each can use its best option, max(take, skip). Both bounds are reached by combining the children's optimal choices, so the pair computed at every node is exactly right, and the answer is the larger value at the root. The total never exceeds 10^4 * 10^4 = 10^8, so int is enough.

> **Time and Space Complexity**
> 
> **Time:** O(n), each node is visited once and does constant work.  
> **Space:** O(h) for the recursion stack, which is O(n) for a completely skewed tree.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Plain recursion with grandchildren | Exponential | O(h) | Good for explaining the choice at each node. |
| Same recursion with a memo map | O(n) | O(n) | Correct, but needs a hash map from node to answer. |
| Post-order DFS returning (take, skip) | O(n) | O(h) | Recommended: no extra map and very short. |

---

## 11. Key Takeaways

When a choice at a node restricts its neighbours, return several values from each subtree, one per state of the subtree root. Tree DP is just the array version of the recurrence applied bottom up along the tree.

### Common Mistakes

- Assuming the answer is either the sum of the even levels or the sum of the odd levels; skipping two levels in a row can be better.
- Writing skip = leftTake + rightTake, which forces the children to be robbed even when skipping them is better.
- Caching answers in a map keyed by node value instead of by node identity, which mixes up different nodes with equal values.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| Single node | Its value. |
| All values 0 | 0. |
| Long chain such as [4,1,null,2,null,3] | 7 from 4 + 3, skipping two levels in a row. |
| Very deep tree with 10^4 nodes | Recursion depth can reach 10^4; an iterative post-order avoids stack issues if needed. |

### Interview Tips

Name the two states before writing code and say the two formulas out loud. Then mention that returning a pair is the tree version of keeping two variables in House Robber, which links the problem to something the interviewer already knows.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"the houses form a tree, not a line"**, think: tree DP with a post-order DFS that returns two numbers per node, best when the node is taken and best when it is skipped.

### Interview Follow-up Questions

- How would you also return which houses are robbed?
- What if the tree is a general tree with any number of children per node?
- How would you avoid deep recursion for a tree shaped like a long chain?

### Pattern Connections

- House Robber (the same rule on a line).
- House Robber II (the same rule on a circle).
- Binary Tree Cameras (tree DP with several states per node).

> **Complexity Summary**
> 
> The plain recursion is exponential. Returning a (take, skip) pair from a post-order DFS gives O(n) time and O(h) space.

---

## 12. Final Summary

- **Pattern:** tree DP with a post-order DFS.
- **States:** take and skip for every node.
- **Transition:** take = val + leftSkip + rightSkip; skip = max(left pair) + max(right pair).
- **Time:** O(n); **Space:** O(h).

---

# Practice in the code editor

## Problem

The thief has found himself a new place for his thievery again. There is only one entrance to this area, called root.

Besides the root, each house has one and only one parent house. After a tour, the smart thief realized that all houses in this place form a binary tree. It will automatically contact the police if two directly-linked houses were broken into on the same night.

Given the root of the binary tree, return the maximum amount of money the thief can rob without alerting the police.

In other words, choose any set of nodes such that no chosen node is the parent of another chosen node, and return the largest possible sum of the chosen values. Two nodes on the same level, or a node and its grandparent, may both be chosen.

Input format: one line with the tree in level order, values separated by spaces, using null for a missing child (the same layout LeetCode uses for root).

Output format: a single integer, the maximum amount of money the thief can rob.

## Examples

**Example 1**

```
Input:  root = [3,2,3,null,3,null,1]
Output: 7
```

Maximum amount of money the thief can rob = 3 + 3 + 1 = 7.
**Example 2**

```
Input:  root = [3,4,5,1,3,null,1]
Output: 9
```

Maximum amount of money the thief can rob = 4 + 5 = 9.

## Constraints

- `The number of nodes in the tree is in the range [1, 10^4].`
- `0 <= Node.val <= 10^4`

## Hints

<details><summary>Hint 1</summary>

For every house, think about two values: the best amount in its subtree if you rob it, and the best amount if you do not.

</details>

<details><summary>Hint 2</summary>

If you rob a node, you cannot rob its children. If you skip it, each child can be robbed or skipped, whichever is better.

</details>

<details><summary>Hint 3</summary>

A post-order DFS that returns the pair (rob, skip) for every node computes everything in one pass.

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
3 2 3 null 3 null 1
```

Expected output:

```
7
```
**Test 2**

Input:

```
3 4 5 1 3 null 1
```

Expected output:

```
9
```

