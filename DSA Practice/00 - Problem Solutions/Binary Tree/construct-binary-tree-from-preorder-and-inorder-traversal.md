# Construct Binary Tree from Preorder and Inorder Traversal

Difficulty: **Beginner** · Level 2 · 9 min read · Tags: tree, recursion, hash map · Category: Binary Tree

> Brute force to optimized: linear search plus array slicing versus a precomputed index map with index-range recursion.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/construct-binary-tree-from-preorder-and-inorder-traversal  
Code editor: https://algorithmxlr8.io/solve-dsa/construct-binary-tree-from-preorder-and-inorder-traversal

## 1. Problem Statement

**Problem Summary:** Given two integer arrays preorder and inorder, representing the preorder and inorder traversal of the same binary tree (with unique values), construct and return the original binary tree.

![](../images/construct-binary-tree-from-preorder-and-inorder-traversal/1785430723249-556084123.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | preorder array, inorder array |
| Output | The root of the reconstructed original binary tree |
| Key Insight | preorder's first remaining value is always the current subtree's root; its position in inorder splits left from right |
| Constraints | Up to 3000 nodes, unique values |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Reconstruct a tree from two traversal orders" | Preorder always visits the root FIRST, so its front value identifies the root; inorder places all left-subtree values before the root and all right-subtree values after it, giving a clean recursive split |

---

## 3. Understand the Problem

In a preorder traversal, the very first value of any subtree's segment is always that subtree's root. Looking up that same root value's position within the corresponding inorder segment tells us exactly how many values belong to the left subtree (everything before it) and how many belong to the right subtree (everything after it), letting the same idea be applied recursively to build both children.

> **Analogy: Reconstructing an Org Chart From Two Different Meeting Sign-In Orders**
> 
> Picture reconstructing a company's reporting hierarchy from two clues: one list always names the boss of a group FIRST before its members (preorder), and another list always lists a group's members with the boss appearing exactly in the middle, sorted by team (inorder). Combining these two clues, level by level, rebuilds the exact hierarchy.

![](../images/construct-binary-tree-from-preorder-and-inorder-traversal/1785430724914-858341991.png)

*preorder's front value is the root; its position in inorder splits left subtree from right subtree*

---

## 4. Understand with Examples

### Example: preorder = [3, 9, 20, 15, 7], inorder = [9, 3, 15, 20, 7]

Reconstructed preorder check: 3 9 null null 20 15 null null 7 null null (matches the input preorder as expected, confirming the tree shape: root 3, left child 9, right subtree rooted at 20 with children 15 and 7).

---

## 5. How Should We Think?

> 💡 **Building the Intuition**
> 
> Observation 1: The very first value remaining in the preorder array (processed left to right, consumed one at a time) is always the CURRENT subtree's root.  
>   
> Observation 2: Finding that root value's position within the CURRENT inorder segment splits it into two parts: everything before the root belongs to the left subtree, everything after belongs to the right subtree.  
>   
> Observation 3: Recursively applying this exact idea to the left inorder segment (consuming the next preorder values for it) builds the left subtree, and then the same for the right inorder segment builds the right subtree.  
>   
> Observation 4: Repeatedly searching the inorder array LINEARLY for each root's position is wasteful; precomputing a hash map from value to its inorder index, ONCE upfront, turns each lookup into O(1).

This leads to a recursive construction using a shared preorder pointer (always consuming the next value as the current root) and a precomputed inorder value-to-index map for O(1) split-point lookups.

---

## 6. Brute Force Solution

Recursively construct the tree the same way, but LINEARLY search the inorder array for the current root's position on every single recursive call, instead of using a precomputed map.

**python**

```python
def build_tree_brute(preorder, inorder):
    if not preorder or not inorder:
        return None
    root_val = preorder[0]
    root = TreeNode(root_val)
    mid = inorder.index(root_val)                      # LINEAR search every single call
    root.left = build_tree_brute(preorder[1:mid + 1], inorder[:mid])
    root.right = build_tree_brute(preorder[mid + 1:], inorder[mid + 1:])
    return root
```

**java**

```java
// Conceptually: recursively construct the tree, but linearly search the
// inorder array for the root's position on EVERY recursive call, and
// slice preorder/inorder into new arrays at each step. Correct, but the
// repeated linear searches and array slicing cost O(n) extra work per
// call, compounding across the recursion.
```

### Why the code is written this way

- Searching inorder directly for each root implements the core idea straightforwardly.
- This costs O(n) per search (and per array slice), compounding to O(n squared) overall; a precomputed hash map turns each lookup into O(1).

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(n squared) worst case, due to repeated linear searches and array slicing.  
> **Space:** O(n squared) worst case for the sliced sub-arrays created at every call.

**Limitation:** a precomputed value-to-index map, combined with index-based ranges instead of actual array slicing, brings this down to O(n) overall.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Precompute a hash map from each inorder value to its index, ONCE upfront (values are guaranteed unique). Maintain a single shared pointer into preorder, always consuming its NEXT value as the current subtree's root. Use the precomputed map to find that root's index within the inorder array in O(1), splitting the CURRENT inorder range (tracked via index bounds, not actual slicing) into a left range and a right range. Recursively build the left subtree using the left range (consuming preorder values as needed), then the right subtree using the right range.

Use a precomputed value-to-index map for O(1) split lookups, and index-range bounds (not array slicing) to avoid unnecessary copying.

---

## 9. Optimized Solution

### Dry run for preorder=[3,9,20,15,7], inorder=[9,3,15,20,7]

| Step | Root consumed from preorder | Inorder split |
|---|---|---|
| 1 | 3 | left range: [9], right range: [15,20,7] |
| 2 (left) | 9 | no further split, leaf |
| 3 (right) | 20 | left range: [15], right range: [7] |

**python**

```python
def build_tree(preorder, inorder):
    idx_map = {val: i for i, val in enumerate(inorder)}      # value to index, built ONCE
    pre_idx = [0]
    def build(in_left, in_right):
        if in_left > in_right:
            return None
        root_val = preorder[pre_idx[0]]
        pre_idx[0] += 1                                          # consume the NEXT preorder value
        node = TreeNode(root_val)
        mid = idx_map[root_val]                                    # O(1) lookup
        node.left = build(in_left, mid - 1)                          # left range
        node.right = build(mid + 1, in_right)                          # right range
        return node
    return build(0, len(inorder) - 1)
```

**java**

```java
import java.util.*;

public class Main {
    static Map<Integer, Integer> idxMap = new HashMap<>();
    static int preIdx = 0;
    static int[] preorder;

    static TreeNode buildTree(int[] preorderArr, int[] inorder) {
        preorder = preorderArr;
        preIdx = 0;
        for (int i = 0; i < inorder.length; i++) idxMap.put(inorder[i], i);   // value to index, built ONCE
        return build(0, inorder.length - 1);
    }

    static TreeNode build(int inLeft, int inRight) {
        if (inLeft > inRight) return null;
        int rootVal = preorder[preIdx++];                            // consume the NEXT preorder value
        TreeNode node = new TreeNode(rootVal);
        int mid = idxMap.get(rootVal);                                 // O(1) lookup
        node.left = build(inLeft, mid - 1);                              // left range
        node.right = build(mid + 1, inRight);                             // right range
        return node;
    }
}
```

**cpp**

```cpp
unordered_map<int, int> idxMap;
int preIdx = 0;
vector<int> preorderArr;

TreeNode* build(int inLeft, int inRight) {
    if (inLeft > inRight) return nullptr;
    int rootVal = preorderArr[preIdx++];                            // consume the NEXT preorder value
    TreeNode* node = new TreeNode(rootVal);
    int mid = idxMap[rootVal];                                        // O(1) lookup
    node->left = build(inLeft, mid - 1);                                // left range
    node->right = build(mid + 1, inRight);                               // right range
    return node;
}

TreeNode* buildTree(vector<int>& preorder, vector<int>& inorder) {
    preorderArr = preorder;
    preIdx = 0;
    for (int i = 0; i < (int)inorder.size(); i++) idxMap[inorder[i]] = i;   // value to index, built ONCE
    return build(0, inorder.size() - 1);
}
```

### Why This Works

Since preorder always visits a subtree's root before any of its descendants, consuming preorder values strictly left to right correctly assigns each value to its proper subtree's root in the right order; the precomputed inorder index map correctly and instantly identifies how many values belong to the left versus right subtree at every step, without ever needing to search or physically copy sub-arrays.

> **Time and Space Complexity**
> 
> **Time:** O(n), each node processed once with O(1) map lookups.  
> **Space:** O(n) for the map, O(h) recursion depth.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Linear search plus array slicing per call | O(n squared) worst case | O(n squared) worst case | Correct, but slow due to repeated searches and copies. |
| Precomputed map, index-range recursion | O(n) | O(n) for the map | The expected, efficient solution. |

---

## 11. Key Takeaways

Construct Binary Tree from Preorder and Inorder Traversal rewards recognizing the roles of the two traversal orders precisely: preorder identifies roots in order, inorder identifies the left/right split for each root.

### Common Mistakes

- Slicing arrays at every recursive call (creating new copies) instead of tracking index ranges into the original arrays, causing unnecessary overhead.
- Forgetting to advance the shared preorder pointer in the correct order (root must be consumed before recursing into children).

### Edge Cases

| Case | Expected Behavior |
|---|---|
| A single node tree | preorder and inorder both contain just that one value. |
| A completely left-skewed or right-skewed tree | Still correctly reconstructed, since the root-then-split logic works uniformly regardless of shape. |

### Interview Tips

Explicitly stating "preorder gives roots in order, inorder gives the left-right split for each root" demonstrates the core algorithmic insight immediately.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"reconstruct a tree from preorder and inorder traversals"**, think: preorder's front value is the root, its inorder position splits left from right.

### Interview Follow-up Questions

- How would this problem change if given postorder and inorder instead of preorder and inorder?

### Pattern Connections

- Construct Binary Tree from Inorder and Postorder Traversal, the closely related sibling problem.

> **Complexity Summary**
> 
> The naive linear-search-plus-slicing approach costs O(n squared) worst case; the precomputed-map, index-range approach costs O(n), the standard efficient solution.

---

## 12. Final Summary

- **Pattern:** a precomputed value-to-index map combined with index-range recursion (avoiding array slicing).
- **Core Idea:** preorder's front value is always the current subtree's root; its position in inorder splits left subtree values from right subtree values.
- **Time:** O(n squared) worst case for the naive approach, O(n) for the optimized approach.
- **Space:** O(n squared) worst case for the naive approach's copies, O(n) for the optimized approach's map.
- **Most Important Observation:** a precomputed map turns repeated linear searches into O(1) lookups.
- **Interview Difficulty:** a classic medium-level tree reconstruction problem.
- **One line memory trick:** preorder gives the root, inorder gives the split.

---

# Practice in the code editor

## Problem

Given two integer arrays preorder and inorder where preorder is the preorder traversal of a binary tree and inorder is the inorder traversal of the same tree, construct and return the binary tree.

Preorder traversal visits the root, then the left subtree, then the right subtree. Inorder traversal visits the left subtree, then the root, then the right subtree. All values in the tree are unique, so the two traversals describe exactly one tree.

Input format: the first line contains n, the number of nodes. The second line contains the n preorder values separated by spaces. The third line contains the n inorder values separated by spaces.

Output format: print the constructed tree as a preorder traversal on one line, values separated by spaces, where every missing child is printed as null. This means each node is followed by the serialization of its left subtree and then its right subtree, and every empty subtree is written as a single null.

## Examples

**Example 1**

```
Input:  preorder = [3,9,20,15,7], inorder = [9,3,15,20,7]
Output: [3,9,null,null,20,15,null,null,7,null,null]
```

The first preorder value 3 is the root. In inorder, 9 is left of 3 and 15, 20, 7 are right of 3. The left subtree is the single node 9. In the right part, preorder gives 20 as its root, with 15 on its left and 7 on its right. The tree is [3,9,20,null,null,15,7] in level order, and its preorder serialization with null markers is printed.
**Example 2**

```
Input:  preorder = [-1], inorder = [-1]
Output: [-1,null,null]
```

The tree has a single node -1 with two empty children.

## Constraints

- `1 <= preorder.length <= 3000`
- `inorder.length == preorder.length`
- `-3000 <= preorder[i], inorder[i] <= 3000`
- `preorder and inorder consist of unique values.`
- `Each value of inorder also appears in preorder.`
- `preorder is guaranteed to be the preorder traversal of the tree.`
- `inorder is guaranteed to be the inorder traversal of the tree.`

## Hints

<details><summary>Hint 1</summary>

preorder's first remaining value is always the current subtree's root.

</details>

<details><summary>Hint 2</summary>

Precompute a value-to-index map for the inorder array.

</details>

<details><summary>Hint 3</summary>

Use index ranges (not array slicing) to avoid unnecessary copying.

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
3 9 20 15 7
9 3 15 20 7
```

Expected output:

```
3 9 null null 20 15 null null 7 null null
```

