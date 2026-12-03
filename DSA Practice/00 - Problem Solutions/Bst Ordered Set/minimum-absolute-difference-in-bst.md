# Minimum Absolute Difference in BST

Difficulty: **Beginner** · Level 4 · 7 min read · Tags: binary-search-tree, binary-tree · Category: Bst Ordered Set

> Brute force to optimized: checking every pair versus a single in-order traversal tracking the previous value.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/minimum-absolute-difference-in-bst  
Code editor: https://algorithmxlr8.io/solve-dsa/minimum-absolute-difference-in-bst

## 1. Problem Statement

**Problem Summary:** Given the root of a binary search tree, return the minimum absolute difference between the values of any two DIFFERENT nodes in the tree.

![](../images/minimum-absolute-difference-in-bst/1785427147576-399003760.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | root, a BST |
| Output | The minimum absolute difference between any two node values |
| Goal | Exploit that in-order traversal of a BST is sorted, so only adjacent values need checking |
| Constraints | At least 2 nodes, up to 10^4 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "BST" plus "minimum difference between any two values" | In-order traversal of a BST produces sorted order; minimum difference in a sorted sequence is always between adjacent elements |
| No need to check every pair | A single in-order pass, tracking the previous value, suffices |

---

## 3. Understand the Problem

Since in-order traversal of a BST visits node values in strictly increasing sorted order, the minimum difference between ANY two values in the tree must occur between two values that are ADJACENT in this sorted sequence, since any non-adjacent pair has a smaller-difference adjacent pair between them.

> **Analogy: Finding the Closest Two Heights in a Lineup Sorted by Height**
> 
> Picture people already lined up sorted by height, and wanting the two closest heights anywhere in the group. The closest pair must be standing right next to each other in this sorted line, never two people separated by others (since someone in between would be even closer to one of them).

![](../images/minimum-absolute-difference-in-bst/1785427149435-296167536.png)

*In-order traversal of a BST visits values in sorted order, so adjacent values in that order are the only candidates for the minimum difference*

---

## 4. Understand with Examples

### Example: root = [4,2,6,1,3]

Result: 1. In-order gives 1,2,3,4,6; the closest adjacent pair (2,3) or (3,4) differs by 1.

---

## 5. How Should We Think?

Before comparing every pair of node values, notice that in-order traversal directly visits BST values in sorted order, so tracking just the PREVIOUS value visited and comparing it to the current one at each step captures every adjacent pair, which is all that is needed.

> 💡 **Building the Intuition**
> 
> Observation 1: In-order traversal (left, node, right) of a BST visits nodes in strictly increasing value order.  
>   
> Observation 2: The minimum difference in ANY sorted sequence is always between two adjacent elements, never a non-adjacent pair.  
>   
> Observation 3: Performing in-order traversal while tracking the previously visited value lets each adjacent pair's difference be computed and compared to a running minimum in O(1) per node.  
>   
> Observation 4: A single traversal therefore finds the true minimum difference across the whole tree.

This leads to a single in-order traversal, tracking the previous value and updating a running minimum difference at each step.

---

## 6. Brute Force Solution

Collect all node values into a list, then check every pair for the minimum absolute difference.

**python**

```python
def get_minimum_difference_brute(root):
    values = []
    def collect(node):
        if node:
            collect(node.left); values.append(node.val); collect(node.right)
    collect(root)
    best = float('inf')
    for i in range(len(values)):
        for j in range(i + 1, len(values)):                 # check every pair directly
            best = min(best, abs(values[i] - values[j]))
    return best
```

**java**

```java
// Conceptually: collect all values into a list, then check every pair
// directly for the minimum absolute difference. Correct, but O(n^2)
// instead of exploiting the sorted in-order property.
```

### Why the code is written this way

- Checking every pair directly finds the minimum difference, guaranteed correct.
- This costs O(n squared), unnecessary once the sorted in-order property is exploited.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(n squared).  
> **Space:** O(n) for the values list.

**Limitation:** in-order traversal already visits values in sorted order, so tracking just the previous value achieves O(n) instead.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Since in-order traversal of a BST is already sorted, only adjacent pairs in this order can ever produce the minimum difference. Tracking the previous value during a single in-order pass, and updating a running minimum with each new comparison, replaces the need to check every pair explicitly.

Perform in-order traversal, tracking the previous visited value; at each node, update the minimum difference using (current value - previous value).

---

## 9. Optimized Solution

### Dry run for root = [4,2,6,1,3] (in-order: 1,2,3,4,6)

| Visit | prev | Diff | min so far |
|---|---|---|---|
| 1 | none | - | inf |
| 2 | 1 | 1 | 1 |
| 3 | 2 | 1 | 1 |
| 4 | 3 | 1 | 1 |
| 6 | 4 | 2 | 1 |

**python**

```python
def get_minimum_difference(root):
    prev = None
    min_diff = float('inf')
    def inorder(node):
        nonlocal prev, min_diff
        if not node:
            return
        inorder(node.left)
        if prev is not None:
            min_diff = min(min_diff, node.val - prev)          # only adjacent pairs matter
        prev = node.val
        inorder(node.right)
    inorder(root)
    return min_diff
```

**java**

```java
public class Main {
    static Integer prev = null;
    static int minDiff = Integer.MAX_VALUE;
    static int getMinimumDifference(TreeNode root) {
        inorder(root);
        return minDiff;
    }
    static void inorder(TreeNode node) {
        if (node == null) return;
        inorder(node.left);
        if (prev != null) minDiff = Math.min(minDiff, node.val - prev);   // only adjacent pairs
        prev = node.val;
        inorder(node.right);
    }
}
```

**cpp**

```cpp
int prevVal = INT_MIN, minDiff = INT_MAX;
bool hasPrev = false;
void inorder(TreeNode* node) {
    if (!node) return;
    inorder(node->left);
    if (hasPrev) minDiff = min(minDiff, node->val - prevVal);            // only adjacent pairs
    prevVal = node->val; hasPrev = true;
    inorder(node->right);
}
int getMinimumDifference(TreeNode* root) {
    inorder(root);
    return minDiff;
}
```

### Why This Works

In-order traversal produces values in strictly increasing order, so the previous value at each step is always the immediately preceding value in sorted order. Comparing each new value only to this previous one covers every adjacent pair, and since the minimum difference must occur between adjacent values in a sorted sequence, this single pass finds the true minimum.

> **Time and Space Complexity**
> 
> **Time:** O(n).  
> **Space:** O(height) recursion depth.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Check every pair | O(n squared) | O(n) | Correct, but slower than necessary. |
| In-order traversal, track previous | O(n) | O(height) | The expected, efficient solution. |

---

## 11. Key Takeaways

Minimum Absolute Difference in BST is a clean example of exploiting the sorted in-order property of BSTs to reduce an all-pairs comparison to an adjacent-pairs comparison.

### Common Mistakes

- Forgetting to initialize prev correctly, causing an incorrect comparison on the very first visited node.
- Comparing non-adjacent values directly instead of relying on the sorted in-order sequence.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| A tree with exactly 2 nodes | Returns the absolute difference between those two values directly. |

### Interview Tips

Stating "in-order traversal of a BST is sorted, so only adjacent pairs matter" is the key insight to lead with.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"minimum difference in a BST"**, think: in-order traversal is sorted, track the previous value.

### Interview Follow-up Questions

- How would you find the K closest values to a target instead?

### Pattern Connections

- Find Mode in Binary Search Tree, using the identical in-order-traversal-tracks-previous technique.

> **Complexity Summary**
> 
> Checking every pair costs O(n squared); in-order traversal with a running previous value costs O(n), both using O(n) to O(height) space.

---

## 12. Final Summary

- **Pattern:** in-order traversal of a BST is sorted, so only adjacent pairs matter for a minimum-difference query.
- **Core Idea:** track the previous visited value during in-order traversal, updating a running minimum difference.
- **Time:** O(n squared) for all-pairs, O(n) for in-order tracking.
- **Space:** O(n) versus O(height).
- **Most Important Observation:** BST in-order traversal is sorted, so the minimum difference is always between adjacent values.
- **Interview Difficulty:** an accessible, foundational BST traversal problem.
- **One line memory trick:** in-order traversal, compare to the previous value only.

---

# Practice in the code editor

## Problem

Given the root of a Binary Search Tree (BST), return the minimum absolute difference between the values of any two different nodes in the tree.

In a BST every node's left subtree holds smaller values and its right subtree holds larger values, so an in-order traversal visits the values in sorted order. The minimum difference is always between two values that are adjacent in that sorted order.

The tree has at least two nodes, so the answer always exists.

Input format: the first line contains an integer n, the number of entries on the second line. The second line contains the tree in level order, n entries separated by spaces, using the word null for a missing child.

Output format: print a single integer, the minimum absolute difference between the values of any two different nodes.

## Examples

**Example 1**

```
Input:  root = [4,2,6,1,3]
Output: 1
```

The tree has root 4 with left child 2 and right child 6, and node 2 has children 1 and 3. The values in sorted order are 1, 2, 3, 4, 6. The smallest gap between neighbours is 1 (for example 2 - 1), so the answer is 1.

## Constraints

- `The number of nodes in the tree is in the range [2, 10^4]`
- `0 <= Node.val <= 10^5`

## Hints

<details><summary>Hint 1</summary>

In-order traversal of a BST is sorted.

</details>

<details><summary>Hint 2</summary>

Track the previous visited value.

</details>

<details><summary>Hint 3</summary>

Update a running minimum using (current - previous).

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
5
4 2 6 1 3
```

Expected output:

```
1
```

