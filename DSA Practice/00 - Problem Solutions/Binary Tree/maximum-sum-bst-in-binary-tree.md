# Maximum Sum BST in Binary Tree

Difficulty: **Advanced** · Level 3 · 9 min read · Tags: tree, bst, dfs · Category: Binary Tree

> Brute force to optimized: separately validating and summing each subtree versus a single combined post-order bundle per node.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/maximum-sum-bst-in-binary-tree  
Code editor: https://algorithmxlr8.io/solve-dsa/maximum-sum-bst-in-binary-tree

## 1. Problem Statement

**Problem Summary:** Given a binary tree (not necessarily itself a valid BST), find the maximum sum of node values among all subtrees that ARE valid binary search trees. If no subtree is a valid BST, return 0.

![](../images/maximum-sum-bst-in-binary-tree/1785432600888-532759663.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | root of a binary tree |
| Output | The maximum sum among all subtrees that are valid BSTs (0 if none) |
| Key Insight | A single post-order pass can report, for every node, whether its subtree is a valid BST, its min and max values, and its sum, all simultaneously |
| Constraints | Up to 4*10^4 nodes |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Find the best VALID subtree matching a structural property, summed" | A post-order recursion returning a compact bundle of information per node (validity, min, max, sum), letting each node combine its children's bundles into its own in O(1) |

---

## 3. Understand the Problem

A subtree rooted at a node is a valid BST exactly when both its children's subtrees are ALSO valid BSTs, AND the current node's value is strictly greater than the maximum value in its left subtree, AND strictly less than the minimum value in its right subtree. If all of this holds, the current subtree's own sum, min, and max can be computed directly from its children's already-known sum, min, and max, letting a running best answer be updated as this recursion proceeds.

> **Analogy: Certifying Valid Organizational Sub-Units, Then Totaling Their Budgets**
> 
> Picture certifying whether an organizational sub-unit forms a valid, properly ordered hierarchy, which is only possible if BOTH of its child sub-units are themselves already validly ordered AND the sub-unit's own leader fits correctly between them; a validly certified sub-unit's total budget can then be compared against the best certified budget seen so far.

![](../images/maximum-sum-bst-in-binary-tree/1785432603005-864876415.png)

*Each node reports (is this a valid BST, its min, its max, its sum) simultaneously, combining its children's reports*

---

## 4. Understand with Examples

### Example: tree = [1, 4, 3, 2, 4, 2, 5, null, null, null, null, null, null, 4, 6]

Maximum BST subtree sum = 20.

---

## 5. How Should We Think?

> 💡 **Building the Intuition**
> 
> Observation 1: Validating whether a subtree is a BST, and separately computing its sum, are both properties that can be determined RECURSIVELY from the SAME children's information, so they should be combined into a single pass rather than computed separately.  
>   
> Observation 2: Define dfs(node) to return a bundle: (is this subtree a valid BST, the minimum value in it, the maximum value in it, its sum of values). An empty (null) node is trivially a valid BST with sum 0, and needs carefully chosen sentinel min/max values (positive/negative infinity) so it never incorrectly restricts a parent's validity check.  
>   
> Observation 3: A node's subtree is a valid BST exactly when both children report valid BSTs, AND the node's own value exceeds the left subtree's max, AND is less than the right subtree's min.  
>   
> Observation 4: When a node is confirmed a valid BST, its own sum (left sum plus right sum plus its own value) can immediately be compared against a running global best; if NOT valid, that subtree, and every subtree containing it, can no longer be considered a candidate (though ancestors might still find OTHER valid BST subtrees elsewhere).

This leads to a single post-order recursion, where each node combines its children's (validity, min, max, sum) bundle into its own, updating a running best sum whenever a valid BST subtree is found.

---

## 6. Brute Force Solution

For every node in the tree, separately and independently validate its ENTIRE subtree as a BST from scratch (a fresh recursive check), and separately compute its sum if valid.

**python**

```python
def is_valid_bst(node, lo, hi):
    if node is None:
        return True
    if node.val <= lo or node.val >= hi:
        return False
    return is_valid_bst(node.left, lo, node.val) and is_valid_bst(node.right, node.val, hi)

def subtree_sum(node):
    if node is None:
        return 0
    return node.val + subtree_sum(node.left) + subtree_sum(node.right)

def max_sum_bst_brute(root):
    best = 0
    def visit(node):
        nonlocal best
        if node is None:
            return
        if is_valid_bst(node, float('-inf'), float('inf')):        # re-validates from scratch every node
            best = max(best, subtree_sum(node))                        # re-sums from scratch every node
        visit(node.left)
        visit(node.right)
    visit(root)
    return best
```

**java**

```java
// Conceptually: for every node, separately call a full BST validation
// function AND a separate full subtree-sum function, both starting fresh
// from that node. Correct, but this recomputes validation and summation
// repeatedly across overlapping subtrees, an O(n^2) worst case cost.
```

### Why the code is written this way

- Separately validating and summing each subtree from scratch directly implements the definition.
- This recomputes the SAME work repeatedly across nested, overlapping subtrees, costing O(n squared) worst case; combining validity, bounds, AND sum into one post-order pass avoids all this repetition.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(n squared) worst case (a skewed tree), due to repeated full re-validation and re-summation.  
> **Space:** O(h) recursion depth per call.

**Limitation:** a single post-order pass, returning a compact bundle per node, computes validity, bounds, and sum simultaneously, with no repeated work.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Define dfs(node) returning a tuple (isBst, subtreeMin, subtreeMax, subtreeSum). For a null node, return (true, positive infinity, negative infinity, 0) as sentinels that never incorrectly constrain a parent. Otherwise, recursively get the left and right bundles. If both children report isBst true, AND node.val is strictly greater than the left bundle's max, AND strictly less than the right bundle's min, this subtree is a valid BST: compute its sum (left sum plus right sum plus node.val), update the running global best with this sum, and return (true, min(left min, node.val), max(right max, node.val), sum). Otherwise, return (false, irrelevant placeholder values...) to signal this subtree (and anything containing it) is not a valid BST.

Use a single post-order recursion returning a compact (validity, min, max, sum) bundle per node, updating a running global best whenever a valid BST subtree is found.

---

## 9. Optimized Solution

### Dry run intuition (partial, for the given example tree)

| Node region | Bundle reported |
|---|---|
| Leaf nodes with no children | (true, val, val, val), trivially a valid single-node BST |
| A node whose value fits strictly between its valid children's bounds | (true, combined min, combined max, combined sum), updates the running best |
| A node violating the BST ordering, or with an invalid child | (false, ...), disqualifies this subtree and everything containing it from being counted |

**python**

```python
def max_sum_bst(root):
    best = 0
    def dfs(node):
        nonlocal best
        if node is None:
            return True, float('inf'), float('-inf'), 0            # sentinel: never restricts a parent
        l_is_bst, l_min, l_max, l_sum = dfs(node.left)
        r_is_bst, r_min, r_max, r_sum = dfs(node.right)
        if l_is_bst and r_is_bst and l_max < node.val < r_min:
            total = l_sum + r_sum + node.val
            best = max(best, total)                                  # update running global best
            return True, min(l_min, node.val), max(r_max, node.val), total
        return False, 0, 0, 0                                        # disqualified
    dfs(root)
    return best
```

**java**

```java
public class Main {
    static int best;

    static int maxSumBST(TreeNode root) {
        best = 0;
        dfs(root);
        return best;
    }

    // returns {isBst (0/1), min, max, sum}
    static long[] dfs(TreeNode node) {
        if (node == null) return new long[]{1, Long.MAX_VALUE, Long.MIN_VALUE, 0};   // sentinel
        long[] left = dfs(node.left);
        long[] right = dfs(node.right);
        if (left[0] == 1 && right[0] == 1 && left[2] < node.val && node.val < right[1]) {
            long total = left[3] + right[3] + node.val;
            best = (int) Math.max(best, total);                          // update running global best
            return new long[]{1, Math.min(left[1], node.val), Math.max(right[2], node.val), total};
        }
        return new long[]{0, 0, 0, 0};                                     // disqualified
    }
}
```

**cpp**

```cpp
int best;

// returns {isBst, min, max, sum}
tuple<bool,long long,long long,long long> dfs(TreeNode* node) {
    if (!node) return {true, LLONG_MAX, LLONG_MIN, 0};                    // sentinel
    auto [lIsBst, lMin, lMax, lSum] = dfs(node->left);
    auto [rIsBst, rMin, rMax, rSum] = dfs(node->right);
    if (lIsBst && rIsBst && lMax < node->val && node->val < rMin) {
        long long total = lSum + rSum + node->val;
        best = max((long long)best, total);                                 // update running global best
        return {true, min(lMin, (long long)node->val), max(rMax, (long long)node->val), total};
    }
    return {false, 0LL, 0LL, 0LL};                                        // disqualified
}

int maxSumBST(TreeNode* root) {
    best = 0;
    dfs(root);
    return best;
}
```

### Why This Works

Bundling validity, bounds, and sum together into a single post-order return value means every node combines its children's ALREADY-COMPUTED information in O(1), rather than re-deriving it from scratch; the sentinel values for null nodes (infinite min, negative infinite max) correctly ensure an empty subtree never accidentally restricts its parent's BST validity check, and updating the running global best exactly when a subtree is confirmed valid correctly captures every candidate exactly once.

> **Time and Space Complexity**
> 
> **Time:** O(n), each node processed exactly once.  
> **Space:** O(h) recursion depth.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Separately validate and sum each subtree from scratch | O(n squared) worst case | O(h) per call | Correct, but redundant repeated work. |
| Single post-order pass, combined bundle per node | O(n) | O(h) recursion depth | The expected, efficient solution. |

---

## 11. Key Takeaways

Maximum Sum BST in Binary Tree is a strong example of combining MULTIPLE pieces of information (validity, bounds, sum) into a single recursive bundle, avoiding redundant separate passes.

### Common Mistakes

- Validating BST-ness and computing the sum as two entirely SEPARATE recursive passes per node, causing the redundant O(n squared) cost.
- Using incorrect sentinel values for null nodes (for example, using 0 instead of positive/negative infinity for min/max), which can incorrectly disqualify or validate a parent subtree.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| No subtree (other than possibly single nodes) is a valid BST | Every single node alone is trivially a valid BST, so the answer is at least the maximum single node value. |
| The entire tree is already a valid BST | The answer is simply the sum of all node values. |

### Interview Tips

Explicitly stating "combine validity, min, max, and sum into ONE recursive return value, computed once per node" demonstrates the key efficiency insight clearly.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"find the best VALID subtree matching a structural property"**, think: a post-order recursion returning a compact combined bundle per node, avoiding redundant separate passes.

### Interview Follow-up Questions

- How would you also report WHICH subtree (its root node) achieves the maximum sum, not just the sum itself?

### Pattern Connections

- Validate Binary Search Tree, whose recursive bounds-checking idea is directly incorporated here as part of the combined bundle.

> **Complexity Summary**
> 
> The separate-validation-and-summing approach costs O(n squared) worst case; the single combined post-order pass costs O(n), the standard efficient solution.

---

## 12. Final Summary

- **Pattern:** a single post-order recursion returning a combined bundle (validity, min, max, sum) per node.
- **Core Idea:** a subtree is a valid BST exactly when both children are valid BSTs and the node's value strictly fits between their bounds; valid subtrees' sums are compared against a running global best.
- **Time:** O(n squared) worst case for the brute force, O(n) for the combined single-pass approach.
- **Space:** O(h) recursion depth for both.
- **Most Important Observation:** combining multiple related properties into one recursive bundle avoids redundant separate computations.
- **Interview Difficulty:** a hard problem combining BST validation with an optimization objective.
- **One line memory trick:** one bundle per node: valid, min, max, sum, all at once.

---

# Practice in the code editor

## Problem

Given the root of a binary tree, return the maximum sum of all keys of any sub-tree which is also a Binary Search Tree (BST).

Assume a BST is defined as follows:
- The left subtree of a node contains only nodes with keys less than the node's key.
- The right subtree of a node contains only nodes with keys greater than the node's key.
- Both the left and right subtrees must also be binary search trees.

A sub-tree here means a node together with all of its descendants. A single node is always a BST. The empty tree also counts as a BST with sum 0, so if every BST sub-tree has a negative sum the answer is 0.

Input format: a single line containing the tree in level order (the same serialization LeetCode uses), with values separated by spaces and the word null for a missing child. Trailing nulls may be omitted.

Output format: print a single integer, the maximum key sum of any sub-tree that is a BST.

## Examples

**Example 1**

```
Input:  root = [1,4,3,2,4,2,5,null,null,null,null,null,null,4,6]
Output: 20
```

The root 1 has children 4 and 3. Node 4 has children 2 and 4, and node 3 has children 2 and 5, where 5 has children 4 and 6. The whole tree is not a BST (the left child 4 is greater than the root 1), and the sub-tree rooted at the left 4 is not a BST either because its right child is also 4. The sub-tree rooted at 3 is a valid BST: 2 < 3, and 4 < 5 < 6 are all greater than 3. Its sum is 3 + 2 + 5 + 4 + 6 = 20, which is the maximum.

## Constraints

- `The number of nodes in the tree is in the range [1, 4 * 10^4]`
- `-4 * 10^4 <= Node.val <= 4 * 10^4`

## Hints

<details><summary>Hint 1</summary>

Return a combined (validity, min, max, sum) bundle per node via post-order recursion.

</details>

<details><summary>Hint 2</summary>

Use infinite sentinel min/max for null nodes so they never restrict a parent.

</details>

<details><summary>Hint 3</summary>

A subtree is a valid BST when both children are valid and the node strictly fits between their bounds.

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
1 4 3 2 4 2 5 null null null null null null 4 6
```

Expected output:

```
20
```

