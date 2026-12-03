# Find Mode in Binary Search Tree

Difficulty: **Beginner** · Level 4 · 7 min read · Tags: binary-search-tree, binary-tree · Category: Bst Ordered Set

> Brute force to optimized: hash map counting versus in-order traversal with a running streak, exploiting sorted adjacency of duplicates.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/find-mode-in-binary-search-tree  
Code editor: https://algorithmxlr8.io/solve-dsa/find-mode-in-binary-search-tree

## 1. Problem Statement

**Problem Summary:** Given the root of a BST that may contain duplicate values, return all the mode(s) (the value(s) that appear with the highest frequency) in the tree, in any order.

![](../images/find-mode-in-binary-search-tree/1785427457314-758353495.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | root, a BST that may have duplicate values |
| Output | All values with the highest frequency |
| Goal | Find the mode(s) using O(1) extra space, exploiting in-order traversal being sorted |
| Constraints | Up to 10^4 nodes |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Find the most frequent value(s)" plus "BST" | In-order traversal is sorted, so equal values are always adjacent, letting a running streak count replace a hash map |
| "O(1) extra space" follow-up commonly expected | Tracking a running streak during in-order traversal avoids any auxiliary counting structure |

---

## 3. Understand the Problem

Since in-order traversal of a BST visits values in sorted order, all occurrences of the SAME value are always adjacent in this traversal. This means a running "current streak length" (reset whenever the value changes) captures every value's frequency without needing a hash map.

> **Analogy: Counting the Longest Run of Identical Cards in a Sorted Deck**
> 
> Picture a deck of cards already sorted by rank, possibly with duplicates, and wanting to know which rank(s) appear most often. Since duplicates are always adjacent in sorted order, simply tracking how long the CURRENT run of identical cards is, and comparing it to the longest run seen so far, finds the answer without any separate counting per rank.

![](../images/find-mode-in-binary-search-tree/1785427459140-595349021.png)

*In-order traversal is sorted, so equal values form adjacent runs, tracked with a simple running streak*

---

## 4. Understand with Examples

### Example: root = [1,null,2,2]

Result: [2]. In-order gives 1,2,2; value 2 appears twice, the highest frequency.

---

## 5. How Should We Think?

Before counting every value's frequency in a hash map, notice that in-order traversal already groups equal values adjacently, so a simple running streak counter (reset when the value changes) tracks frequency without any auxiliary structure.

> 💡 **Building the Intuition**
> 
> Observation 1: In-order traversal visits BST values in sorted order, so all occurrences of a given value appear consecutively.  
>   
> Observation 2: Tracking a running "current streak" (incremented when the current value equals the previous, reset to 1 otherwise) directly gives that value's frequency as it is being traversed.  
>   
> Observation 3: Comparing the current streak to a running "max streak so far" identifies the mode(s): if the current streak EXCEEDS the max, it becomes the new sole mode; if it EQUALS the max, it is added to the mode list.  
>   
> Observation 4: A single in-order pass, with no hash map, correctly identifies all modes using only O(1) extra space (beyond the output and recursion stack).

This leads to an in-order traversal tracking a running streak count and a running max streak, updating the mode list whenever the current streak matches or exceeds the max.

---

## 6. Brute Force Solution

Traverse the tree, counting occurrences of every value in a hash map, then find the maximum count and collect all values matching it.

**python**

```python
def find_mode_brute(root):
    from collections import defaultdict
    counts = defaultdict(int)
    def collect(node):
        if node:
            counts[node.val] += 1                 # hash map counting
            collect(node.left); collect(node.right)
    collect(root)
    max_count = max(counts.values())
    return [v for v, c in counts.items() if c == max_count]
```

**java**

```java
// Conceptually: traverse the tree, counting occurrences of every value in
// a hash map, then find the max count and collect matching values.
// Correct, but uses O(n) extra space for the hash map, more than needed
// given the BST's sorted in-order property.
```

### Why the code is written this way

- A hash map directly counts occurrences of every value, correct regardless of tree structure.
- This uses O(n) extra space, more than necessary given the BST's sorted in-order traversal property.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(n).  
> **Space:** O(n) for the hash map.

**Limitation:** since equal values are always adjacent in in-order traversal, a running streak counter achieves O(1) extra space instead of O(n) for a hash map.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Since in-order traversal groups equal values adjacently, a running "current streak" (reset when the value changes from the previous one) tracks each value's frequency directly. Comparing this to a running "max streak" identifies whether the current value becomes the new sole mode or joins the existing set of modes, all without a hash map.

In-order traversal, tracking prev value, current streak, and max streak; update the mode list based on comparing the current streak to the max streak at each node.

---

## 9. Optimized Solution

### Dry run for root = [1,null,2,2] (in-order: 1,2,2)

| Visit | streak | maxStreak | modes |
|---|---|---|---|
| 1 | 1 | 1 | [1] |
| 2 | 1 | 1 | [1,2] |
| 2 | 2 | 2 | [2] |

**python**

```python
def find_mode(root):
    prev = None
    count = max_count = 0
    modes = []
    def inorder(node):
        nonlocal prev, count, max_count, modes
        if not node:
            return
        inorder(node.left)
        if prev is not None and node.val == prev:
            count += 1                             # extend the current streak
        else:
            count = 1                                # reset the streak
        if count > max_count:
            max_count = count
            modes = [node.val]                        # new sole mode
        elif count == max_count:
            modes.append(node.val)                     # tie, add to modes
        prev = node.val
        inorder(node.right)
    inorder(root)
    return modes
```

**java**

```java
public class Main {
    static Integer prev = null;
    static int count = 0, maxCount = 0;
    static List<Integer> modes = new ArrayList<>();
    static void inorder(TreeNode node) {
        if (node == null) return;
        inorder(node.left);
        if (prev != null && node.val == prev) count++;         // extend the current streak
        else count = 1;                                          // reset the streak
        if (count > maxCount) { maxCount = count; modes = new ArrayList<>(List.of(node.val)); }  // new sole mode
        else if (count == maxCount) modes.add(node.val);           // tie, add to modes
        prev = node.val;
        inorder(node.right);
    }
}
```

**cpp**

```cpp
int prevVal = INT_MIN, count = 0, maxCount = 0;
bool hasPrev = false;
vector<int> modes;
void inorder(TreeNode* node) {
    if (!node) return;
    inorder(node->left);
    if (hasPrev && node->val == prevVal) count++;               // extend the current streak
    else count = 1;                                                // reset the streak
    if (count > maxCount) { maxCount = count; modes = {node->val}; }  // new sole mode
    else if (count == maxCount) modes.push_back(node->val);           // tie, add to modes
    prevVal = node->val; hasPrev = true;
    inorder(node->right);
}
```

### Why This Works

Since in-order traversal groups all occurrences of a value adjacently, the running streak counter correctly measures each value's total frequency as it is traversed, without needing a hash map. Comparing this streak to the running maximum correctly identifies the current mode set: a new higher streak resets the mode list to just this value, while a tied streak adds this value alongside the existing modes.

> **Time and Space Complexity**
> 
> **Time:** O(n).  
> **Space:** O(height) recursion depth, O(1) extra beyond the output.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Hash map counting | O(n) | O(n) | Correct, but more space than needed. |
| In-order traversal, running streak | O(n) | O(height) extra | The expected, space-efficient solution. |

---

## 11. Key Takeaways

Find Mode in Binary Search Tree is a strong example of using the BST's sorted in-order property to replace a hash map with a simple running streak counter.

### Common Mistakes

- Forgetting to reset the streak to 1 (not 0) when the value changes.
- Using a hash map by default without considering the O(1)-space BST-specific alternative.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| All values distinct | Every value is a mode with frequency 1, so all values are returned. |
| Single-node tree | Returns that one value. |

### Interview Tips

Explicitly mentioning "since duplicates are adjacent in in-order traversal, we can avoid a hash map entirely" demonstrates awareness of the O(1)-space follow-up this problem is known for.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"find the most frequent value(s) in a BST"**, think: in-order traversal groups duplicates adjacently, track a running streak instead of a hash map.

### Interview Follow-up Questions

- How would this differ for a general (non-BST) binary tree?

### Pattern Connections

- Minimum Absolute Difference in BST, using the identical in-order-traversal-tracks-previous technique.

> **Complexity Summary**
> 
> Hash map counting costs O(n) time and space; the running streak approach costs O(n) time and only O(height) extra space, the more efficient solution for this BST-specific problem.

---

## 12. Final Summary

- **Pattern:** exploit BST in-order traversal being sorted to replace a hash map with a running streak counter.
- **Core Idea:** track a running streak (reset on value change) and a max streak; update the mode list when the streak matches or exceeds the max.
- **Time:** O(n) for both approaches.
- **Space:** O(n) for the hash map versus O(height) extra for the running streak.
- **Most Important Observation:** BST in-order traversal groups all duplicate values adjacently, eliminating the need for a hash map.
- **Interview Difficulty:** a well-known problem with a notable O(1)-space follow-up.
- **One line memory trick:** in-order traversal, track a running streak and max streak, no hash map needed.

---

# Practice in the code editor

## Problem

Given the root of a binary search tree (BST) with duplicates, return all the mode(s) (i.e., the most frequently occurred element) in it.

Assume a BST is defined as follows:
- The left subtree of a node contains only nodes with keys less than or equal to the node's key.
- The right subtree of a node contains only nodes with keys greater than or equal to the node's key.
- Both the left and right subtrees must also be binary search trees.

If the tree has more than one mode, return all of them. Note: the original LeetCode problem accepts them in any order; here they must be printed in ascending order, which is the order an in-order traversal meets them.

Follow up: could you do that without using any extra space? (Assume that the implicit stack space incurred due to recursion does not count.)

Input format: the first line is n, the number of entries in the level order list, counting null entries. The second line has the n entries separated by spaces, with null for a missing child.

Output format: print the modes in ascending order on one line, separated by spaces.

## Examples

**Example 1**

```
Input:  root = [1,null,2,2]
Output: [2]
```

The root 1 has no left child and a right child 2, which has a left child 2. The value 2 appears twice and 1 appears once, so the only mode is 2.

## Constraints

- `The number of nodes in the tree is in the range [1, 10^4]`
- `-10^5 <= Node.val <= 10^5`

## Hints

<details><summary>Hint 1</summary>

In-order traversal of a BST groups duplicate values adjacently.

</details>

<details><summary>Hint 2</summary>

Track a running streak (reset when the value changes) and a max streak.

</details>

<details><summary>Hint 3</summary>

Update the mode list when the streak matches or exceeds the max.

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
4
1 null 2 2
```

Expected output:

```
2
```

