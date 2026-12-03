# Binary Tree Maximum Path Sum

Difficulty: **Advanced** · Level 3 · 9 min read · Tags: tree, dfs, recursion · Category: Binary Tree

> Brute force to optimized: trying every pair of nodes with LCA reconstruction versus a single post-order clamp-and-combine pass.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/binary-tree-maximum-path-sum  
Code editor: https://algorithmxlr8.io/solve-dsa/binary-tree-maximum-path-sum

## 1. Problem Statement

**Problem Summary:** A path in a binary tree is any non-empty sequence of nodes connected by parent-child edges, where each node appears at most once, and does not need to pass through the root. Given the root of a binary tree, return the maximum possible sum of any such path.

![](../images/binary-tree-maximum-path-sum/1785430905597-134346175.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | root of a binary tree, values can be negative |
| Output | The maximum path sum over all possible paths |
| Key Insight | The best path THROUGH a node uses its value plus its best (non-negative) contribution from each child independently |
| Constraints | Up to 3*10^4 nodes, values from -1000 to 1000 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Any path, not necessarily through the root" | Every node is a potential "peak" of some path; a post-order recursion tracking each node's best downward contribution, combined with a running global maximum, finds the answer |
| "Values can be negative" | A negative subtree contribution should be clamped to 0 (simply not used) rather than dragging the sum down |

---

## 3. Understand the Problem

The best path passing THROUGH a specific node as its highest point equals that node's own value, plus the best (but never negative, since a negative addition would only hurt) contribution extending down into its left child, plus the best contribution extending down into its right child. But a node can only PASS UP one side's contribution to its own parent (a path cannot branch twice), so what a node returns upward to its own parent is its value plus the better single side (again, clamped at 0 if both are negative).

> **Analogy: Finding the Most Profitable Trade Route Through Any Single Hub, Not Necessarily the Capital**
> 
> Picture a trade network where profit flows from any hub down into either of two connected sub-networks. The most profitable route through a given hub as its central point equals that hub's own profit, plus the better contribution from each connected sub-network (skipping a sub-network entirely if it would only add losses), while what that hub reports UP to its own parent hub is its own profit plus only the SINGLE better connected sub-network, since a valid route cannot branch twice.

![](../images/binary-tree-maximum-path-sum/1785430907251-525719984.png)

*The best path through a node uses its value plus its best (non-negative) contribution from each child*

---

## 4. Understand with Examples

### Example: tree = [1, 2, 3]

Maximum path sum = 6 (path 2-1-3).

### Example: tree = [-10, 9, 20, null, null, 15, 7]

Maximum path sum = 42 (path 15-20-7, entirely skipping the negative root -10).

---

## 5. How Should We Think?

> 💡 **Building the Intuition**
> 
> Observation 1: A path's highest point (the node closest to being a "root" for just that path) can be ANY node in the tree, not necessarily the actual root.  
>   
> Observation 2: The best path through a specific node as its peak uses that node's value plus its best contribution from the left child AND its best contribution from the right child, each independently clamped to 0 if negative (since including a negative contribution would only reduce the sum).  
>   
> Observation 3: However, what a node can legitimately report UPWARD to help its OWN parent form a longer path is its value plus only the BETTER SINGLE side (not both), since a path passing further up through the parent cannot also branch down both of this node's children (that would require the path to fork twice).  
>   
> Observation 4: A single post-order recursive function can compute BOTH of these simultaneously: return the "upward contribution" value to the caller, while updating a shared global maximum using the "full path through this node" value as a side effect.

This leads to a single post-order recursive function returning each node's best single-side upward contribution, while updating a shared running maximum using both sides combined at every node.

---

## 6. Brute Force Solution

Conceptually, try every possible pair of nodes as path endpoints, computing each candidate path's sum directly by finding the path between them.

**python**

```python
# Conceptually: for every pair of nodes, find the actual tree path
# connecting them (via their lowest common ancestor) and sum its values
# directly, tracking the best sum found. Correct, but extremely wasteful:
# O(n^2) pairs, each needing path reconstruction and lowest common
# ancestor computation, when a single post-order pass finds the answer
# directly using the recursive structure of best-single-side contributions.
```

**java**

```java
// Conceptually: for every pair of nodes, find the actual tree path
// connecting them (via their lowest common ancestor) and sum its values
// directly, tracking the best sum found. Correct, but extremely wasteful,
// O(n^2) pairs each needing path reconstruction and LCA computation.
```

### Why the code is written this way

- Trying every pair of nodes directly implements the definition of "any path between any two nodes" literally.
- This is extremely wasteful, needing lowest common ancestor computation and path reconstruction for every pair; a single post-order pass finds the answer using only each node's best single-side contribution, computed once.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(n squared) or worse, considering all pairs and their path reconstructions.  
> **Space:** O(n) for path storage per pair.

**Limitation:** a single post-order recursion, tracking best single-side contributions and a running global maximum, finds the answer without ever considering pairs explicitly.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Maintain a shared "best full path sum found so far" variable, initialized to negative infinity. Define gain(node) recursively: an empty node contributes 0. Otherwise, recursively compute the LEFT gain and RIGHT gain, each clamped to 0 if negative (max(gain, 0)). Update the shared best using node.val plus left gain plus right gain (the full path THROUGH this node, using both sides). Return node.val plus the LARGER of the two single-side gains (what this node can legitimately offer its own parent).

Use a single post-order recursion, returning each node's best single-side contribution while updating a shared running maximum with both sides combined.

---

## 9. Optimized Solution

### Dry run for [-10,9,20,null,null,15,7]

| Node | Left gain (clamped) | Right gain (clamped) | Updates best with | Returns upward |
|---|---|---|---|---|
| 15 (leaf) | 0 | 0 | 15 | 15 |
| 7 (leaf) | 0 | 0 | 7 | 7 |
| 20 | 15 | 7 | 20+15+7=42, new best | 20+max(15,7)=35 |
| 9 (leaf) | 0 | 0 | 9 | 9 |
| -10 (root) | 9 | 35 | -10+9+35=34 (not better than 42) | irrelevant, final answer is 42 |

**python**

```python
def max_path_sum(root):
    best = float('-inf')
    def gain(node):
        nonlocal best
        if node is None:
            return 0
        left = max(gain(node.left), 0)                      # clamp negative contributions to 0
        right = max(gain(node.right), 0)
        best = max(best, node.val + left + right)              # full path THROUGH this node, both sides
        return node.val + max(left, right)                       # single best side, offered to the parent
    gain(root)
    return best
```

**java**

```java
public class Main {
    static int best;

    static int maxPathSum(TreeNode root) {
        best = Integer.MIN_VALUE;
        gain(root);
        return best;
    }

    static int gain(TreeNode node) {
        if (node == null) return 0;
        int left = Math.max(gain(node.left), 0);                  // clamp negative contributions to 0
        int right = Math.max(gain(node.right), 0);
        best = Math.max(best, node.val + left + right);              // full path THROUGH this node, both sides
        return node.val + Math.max(left, right);                       // single best side, offered to the parent
    }
}
```

**cpp**

```cpp
int best;

int gain(TreeNode* node) {
    if (!node) return 0;
    int left = max(gain(node->left), 0);                          // clamp negative contributions to 0
    int right = max(gain(node->right), 0);
    best = max(best, node->val + left + right);                     // full path THROUGH this node, both sides
    return node->val + max(left, right);                              // single best side, offered to the parent
}

int maxPathSum(TreeNode* root) {
    best = INT_MIN;
    gain(root);
    return best;
}
```

### Why This Works

Clamping each side's contribution to at least 0 correctly reflects that a negative contribution should simply be excluded, never dragging the sum down; updating the shared maximum using BOTH sides combined correctly considers every node as a potential path peak, while returning only the SINGLE better side upward correctly respects that a path continuing further up through this node's parent cannot branch through both of this node's children simultaneously.

> **Time and Space Complexity**
> 
> **Time:** O(n), each node visited once.  
> **Space:** O(h) recursion depth.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Try every pair of nodes with LCA and path reconstruction | O(n squared) or worse | O(n) per pair | Correct, but extremely wasteful. |
| Single post-order pass, clamp-and-combine | O(n) | O(h) recursion depth | The expected, efficient solution. |

---

## 11. Key Takeaways

Binary Tree Maximum Path Sum is a hallmark "combine both sides for the answer, but return only one side upward" recursive pattern, essential for correctly handling paths that do not pass through the root.

### Common Mistakes

- Returning the sum of BOTH sides upward to the parent (instead of just the better single side), which would incorrectly represent an impossible doubly-branching path to the caller.
- Forgetting to clamp negative contributions to 0, incorrectly including a harmful negative subtree in the sum.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| A single node tree (possibly negative) | The answer is just that single node's value. |
| All values are negative | The answer is the single LEAST negative node (the best "path" is just that one node alone). |

### Interview Tips

Explicitly stating "combine both sides for the global answer, but return only the better single side to the parent" is the single most important detail that distinguishes a correct solution from a common bug here.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"maximum path sum, path need not pass through the root"**, think: post-order recursion combining both sides for a running maximum, returning only the single best side upward.

### Interview Follow-up Questions

- How would you also reconstruct the actual sequence of nodes forming the maximum path, not just its sum?

### Pattern Connections

- Diameter of Binary Tree, which uses the exact same "combine both sides, return one side upward" recursive structure.

> **Complexity Summary**
> 
> The pairwise brute force costs O(n squared) or worse; the single post-order pass costs O(n), the standard efficient solution.

---

## 12. Final Summary

- **Pattern:** post-order recursion combining both children's contributions for a running global maximum, while returning only the single better side upward.
- **Core Idea:** clamp each side's contribution to at least 0; combine both sides for the full-path answer at every node; return only the better single side to the parent.
- **Time:** O(n squared) or worse for the brute force, O(n) for the optimized approach.
- **Space:** O(n) per pair for the brute force, O(h) recursion depth for the optimized approach.
- **Most Important Observation:** a node can only pass ONE side upward, but both sides matter for the global answer at that node.
- **Interview Difficulty:** a classic, hard recursive tree problem.
- **One line memory trick:** combine both sides for the answer, return only one side up.

---

# Practice in the code editor

## Problem

A path in a binary tree is a sequence of nodes where each pair of adjacent nodes in the sequence has an edge connecting them. A node can only appear in the sequence at most once. Note that the path does not need to pass through the root.

The path sum of a path is the sum of the node's values in the path.

Given the root of a binary tree, return the maximum path sum of any non-empty path.

A path can go up from one node to a common ancestor and then down to another node, or it can be a single node. Node values can be negative, so the best path may skip parts of the tree, and when every value is negative the answer is the largest single value.

Input format: a single line with the tree in level order (the same order LeetCode uses), values separated by spaces, with null for a missing child. Trailing null values may be left out.

Output format: print a single integer, the maximum path sum.

## Examples

**Example 1**

```
Input:  root = [1,2,3]
Output: 6
```

The optimal path is 2 -> 1 -> 3 with a path sum of 2 + 1 + 3 = 6.
**Example 2**

```
Input:  root = [-10,9,20,null,null,15,7]
Output: 42
```

The optimal path is 15 -> 20 -> 7 with a path sum of 15 + 20 + 7 = 42. Including the root would add -10, so it is skipped.

## Constraints

- `The number of nodes in the tree is in the range [1, 3 * 10^4]`
- `-1000 <= Node.val <= 1000`

## Hints

<details><summary>Hint 1</summary>

Clamp each child's contribution to at least 0 before using it.

</details>

<details><summary>Hint 2</summary>

Combine both sides for the running global maximum at every node.

</details>

<details><summary>Hint 3</summary>

Return only the better single side upward to the parent.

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
1 2 3
```

Expected output:

```
6
```

