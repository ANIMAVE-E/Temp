# Convert Sorted Array to Binary Search Tree

Difficulty: **Beginner** · Level 4 · 8 min read · Tags: binary-search-tree, divide-and-conquer, array · Category: Bst Ordered Set

> Brute force to optimized: sequential BST insertion (unbalanced) versus divide-and-conquer construction using the middle element as root.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/convert-sorted-array-to-binary-search-tree  
Code editor: https://algorithmxlr8.io/solve-dsa/convert-sorted-array-to-binary-search-tree

## 1. Problem Statement

**Problem Summary:** Given an integer array nums sorted in ascending order (with unique values), convert it to a height-balanced binary search tree.

![](../images/convert-sorted-array-to-binary-search-tree/1785427293325-289068608.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | nums, sorted ascending, unique values |
| Output | A height-balanced BST containing the same values |
| Goal | Build the tree by always picking the middle element as root, guaranteeing balance |
| Constraints | 1 <= nums.length <= 10^4 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Sorted array" plus "build a height-balanced BST" | Divide and conquer: pick the middle element as root, recurse on both halves |
| Balance guarantee needed | The middle element always splits the remaining range into two nearly equal halves |

---

## 3. Understand the Problem

Choosing the middle element of the sorted array as the root automatically satisfies the BST property (everything before is smaller, everything after is larger) and, applied recursively, guarantees the tree stays balanced, since each split divides the remaining elements as evenly as possible.

> **Analogy: Building a Balanced Organization Chart from a Sorted Seniority List**
> 
> Picture building a balanced hierarchy from a sorted list of employees by seniority, picking the middle-seniority employee as the top of each branch, then recursively doing the same for those above and below them. This naturally keeps the hierarchy shallow and balanced.

![](../images/convert-sorted-array-to-binary-search-tree/1785427295048-991335948.png)

*Picking the middle element as root and recursing on both halves keeps the tree height-balanced*

---

## 4. Understand with Examples

### Example: nums = [-10, -3, 0, 5, 9]

Result (preorder): 0 -10 null -3 null null 5 null 9 null null. Root 0, left subtree from [-10,-3], right subtree from [5,9].

---

## 5. How Should We Think?

Before inserting values one by one (which would create a skewed tree for sorted input), notice picking the middle element as root at every level guarantees balance directly, since the same divide-and-conquer idea as binary search applies to tree construction.

> 💡 **Building the Intuition**
> 
> Observation 1: Inserting sorted values sequentially into a plain BST produces a completely skewed, linked-list-shaped tree.  
>   
> Observation 2: Instead, picking the MIDDLE element of the current range as root guarantees roughly equal halves remain for the left and right subtrees.  
>   
> Observation 3: Applying this same rule recursively to each half builds a tree where every subtree is balanced by construction.  
>   
> Observation 4: This mirrors the classic binary search "pick the middle" idea, but building a tree instead of searching one.

This leads to recursively building the tree: pick the middle index of the current range as root, recurse on the left sub-range for the left child, recurse on the right sub-range for the right child.

---

## 6. Brute Force Solution

Insert each value from the sorted array into a BST one at a time, using standard BST insertion, without any balancing.

**python**

```python
def insert(root, val):
    if root is None:
        return Node(val)
    if val < root.val:
        root.left = insert(root.left, val)
    else:
        root.right = insert(root.right, val)
    return root

def sorted_array_to_bst_brute(nums):
    root = None
    for v in nums:
        root = insert(root, v)          # inserting sorted values one by one
    return root
```

**java**

```java
// Conceptually: insert each sorted value one at a time using standard
// BST insertion. Correct, but produces a completely skewed (unbalanced)
// tree since the input is already sorted.
```

### Why the code is written this way

- Standard BST insertion is simple and produces a valid BST.
- Inserting sorted values in order always appends to the same side, giving O(n) height instead of the required O(log n).

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(n squared) worst case, inserting into a growing skewed tree.  
> **Space:** O(n), but tree height O(n) (not balanced).

**Limitation:** this fails the height-balanced requirement; explicitly picking the middle element as root guarantees O(log n) height.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Since the array is already sorted, choosing the MIDDLE index as root at every recursive level guarantees the two halves differ in size by at most one, bounding the resulting tree's height at O(log n), directly satisfying the height-balanced requirement.

Recursively build: for a range [l, r], pick mid = (l+r)/2 as root, recurse on [l, mid-1] for the left child and [mid+1, r] for the right child.

---

## 9. Optimized Solution

### Dry run for nums = [-10, -3, 0, 5, 9]

| Range | Mid index | Root value |
|---|---|---|
| [0,4] | 2 | 0 |
| [0,1] | 0 | -10 |
| [3,4] | 3 | 5 |

**python**

```python
def sorted_array_to_bst(nums):
    def build(l, r):
        if l > r:
            return None
        mid = (l + r) // 2                  # pick the middle as root
        root = TreeNode(nums[mid])
        root.left = build(l, mid - 1)         # left half becomes left subtree
        root.right = build(mid + 1, r)         # right half becomes right subtree
        return root
    return build(0, len(nums) - 1)
```

**java**

```java
public class Main {
    static int[] nums;
    static TreeNode sortedArrayToBST(int[] n) {
        nums = n;
        return build(0, nums.length - 1);
    }
    static TreeNode build(int l, int r) {
        if (l > r) return null;
        int mid = (l + r) / 2;                    // pick the middle as root
        TreeNode root = new TreeNode(nums[mid]);
        root.left = build(l, mid - 1);              // left half becomes left subtree
        root.right = build(mid + 1, r);              // right half becomes right subtree
        return root;
    }
}
```

**cpp**

```cpp
vector<int> nums;
TreeNode* build(int l, int r) {
    if (l > r) return nullptr;
    int mid = (l + r) / 2;                        // pick the middle as root
    TreeNode* root = new TreeNode(nums[mid]);
    root->left = build(l, mid - 1);                 // left half becomes left subtree
    root->right = build(mid + 1, r);                 // right half becomes right subtree
    return root;
}
TreeNode* sortedArrayToBST(vector<int>& n) {
    nums = n;
    return build(0, (int)nums.size() - 1);
}
```

### Why This Works

Since the data is sorted, choosing the middle index as root at every level automatically satisfies the BST property and guarantees the two halves differ in size by at most one, bounding the resulting tree's height at O(log n), the height-balanced requirement.

> **Time and Space Complexity**
> 
> **Time:** O(n), visiting each element once.  
> **Space:** O(n) for the tree, O(log n) recursion depth.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Sequential BST insertion | O(n squared) worst case | O(n), unbalanced |
| Middle-as-root divide and conquer | O(n) | O(n), height O(log n) | The expected, balanced, efficient solution. |

---

## 11. Key Takeaways

Convert Sorted Array to Binary Search Tree directly applies the binary search "pick the middle" idea to tree construction, guaranteeing balance.

### Common Mistakes

- Inserting sorted values sequentially into a plain BST, producing an unbalanced tree.
- Inconsistent middle-index selection (floor vs ceiling) between recursive calls.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| Single-element array | Returns a single-node tree. |
| Empty array | Returns an empty (null) tree. |

### Interview Tips

Connecting this to "the same middle-picking idea as binary search, just building a tree instead" ties it to a familiar pattern.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"build a balanced structure from sorted data"**, think: divide and conquer, middle becomes root, recurse on both halves.

### Interview Follow-up Questions

- How would you solve this directly from a sorted LINKED LIST instead of an array?

### Pattern Connections

- Convert Sorted List to Binary Search Tree, the linked-list variant of this exact technique.

> **Complexity Summary**
> 
> Sequential insertion costs O(n squared) and produces an unbalanced tree; the middle-as-root approach costs O(n) and guarantees O(log n) height.

---

## 12. Final Summary

- **Pattern:** divide and conquer, picking the middle element as root at every recursive level.
- **Core Idea:** middle index becomes root; left half becomes left subtree, right half becomes right subtree, recursively.
- **Time:** O(n squared) for sequential insertion, O(n) for the divide-and-conquer approach.
- **Space:** O(n) for both, but only the divide-and-conquer approach guarantees O(log n) height.
- **Most Important Observation:** the middle element split keeps the tree height-balanced at every level.
- **Interview Difficulty:** a direct, accessible application of the binary-search "pick the middle" idea.
- **One line memory trick:** middle becomes root; recurse left half and right half.

---

# Practice in the code editor

## Problem

Given an integer array nums where the elements are sorted in strictly increasing order, convert it to a height-balanced binary search tree.

A height-balanced binary tree is a binary tree in which the depth of the two subtrees of every node never differs by more than one.

LeetCode accepts any height-balanced BST. This judge expects one specific tree: always pick the middle element of the current range as the root, and when the range has even length pick the lower middle, that is index (lo + hi) / 2 rounded down. Then build the left subtree from the elements before it and the right subtree from the elements after it in the same way.

Input format: the first line contains n. The second line contains the n sorted integers of nums separated by spaces.

Output format: print the tree as a preorder traversal on one line, values separated by spaces, where every missing child is printed as null. Each node is followed by the serialization of its left subtree and then its right subtree.

## Examples

**Example 1**

```
Input:  nums = [-10,-3,0,5,9]
Output: [0,-10,null,-3,null,null,5,null,9,null,null]
```

The middle of the whole range is 0, so it is the root. The left part [-10, -3] has even length, so its lower middle -10 becomes the left child and -3 becomes the right child of -10. The right part [5, 9] gives 5 with 9 as its right child. The tree in level order is [0,-10,5,null,-3,null,9], and the preorder serialization with null markers is printed.

## Constraints

- `1 <= nums.length <= 10^4`
- `-10^4 <= nums[i] <= 10^4`
- `nums is sorted in a strictly increasing order.`

## Hints

<details><summary>Hint 1</summary>

Convert to array indices for O(1) middle access.

</details>

<details><summary>Hint 2</summary>

Recursively pick the lower middle index as root.

</details>

<details><summary>Hint 3</summary>

Recurse on the left sub-range for the left child, right sub-range for the right child.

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
-10 -3 0 5 9
```

Expected output:

```
0 -10 null -3 null null 5 null 9 null null
```

