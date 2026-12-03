# Convert Sorted List to Binary Search Tree

Difficulty: **Intermediate** · Level 3 · 10 min read · Tags: divide-and-conquer, binary-search-tree, linked-list, recursion · Category: Divide And Conquer

> Brute force to optimized: sequential BST insertion (unbalanced) versus divide-and-conquer construction using the middle element as root at every level.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/convert-sorted-list-to-binary-search-tree  
Code editor: https://algorithmxlr8.io/solve-dsa/convert-sorted-list-to-binary-search-tree

## 1. Problem Statement

**Problem Summary:** Given the head of a singly linked list where elements are sorted in ascending order, convert it to a height-balanced binary search tree (a BST where the depth of the two subtrees of every node never differs by more than one).

![](../images/convert-sorted-list-to-binary-search-tree/1785416736370-850421467.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | A sorted (ascending) singly linked list |
| Output | A height-balanced BST containing the same values |
| Goal | Build the BST so it stays balanced, by always picking a middle element as each subtree's root |
| Constraints | 0 <= number of nodes <= 2 * 10^4 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Sorted sequence" plus "build a balanced structure" | Divide and conquer: pick the middle element as the root, recursively build left and right subtrees from the two halves |
| A linked list (no random access) as input | Either convert to an array first, or use the slow/fast pointer technique to find the middle without full random access |

---

## 3. Understand the Problem

Since the list is already sorted, choosing its middle element as the BST root automatically satisfies the BST property (everything before it is smaller, everything after is larger) while also guaranteeing the two resulting halves are as close to equal in size as possible, which is exactly what keeps the tree height-balanced when applied recursively.

> **Analogy: Building a Balanced Family Tree from a Sorted Guest List**
> 
> Picture a sorted list of ages, and wanting to build a balanced hierarchy where picking the middle age as a "root" person naturally splits the remaining guests evenly younger and older. Repeating this splitting process recursively on each half keeps the whole hierarchy balanced.

![](../images/convert-sorted-list-to-binary-search-tree/1785416738351-961187048.png)

*Choosing the middle value as root, then recursing on the two halves, keeps the tree height-balanced*

---

## 4. Understand with Examples

### Example: list = [-10 -> -3 -> 0 -> 5 -> 9]

One valid height-balanced BST (shown here in preorder as root, left, right, with "null" for empty children): 0 -10 null -3 null null 5 null 9 null null. Root is 0, with left subtree rooted at -10 (right child -3) and right subtree rooted at 5 (right child 9).

---

## 5. How Should We Think?

Before inserting values one at a time (which risks an unbalanced, skewed tree when inserting already-sorted data), notice that since the input is sorted, always choosing the MIDDLE element as the current subtree's root, and recursing on the left and right halves, is the standard divide-and-conquer technique for building a balanced BST directly.

> 💡 **Building the Intuition**
> 
> Observation 1: Inserting sorted values one by one into a plain BST (in ascending order) produces a completely skewed, linked-list-like tree, the opposite of height-balanced.  
>   
> Observation 2: Instead, treating this as a divide-and-conquer problem, pick the MIDDLE value of the current range as the subtree's root, since it guarantees roughly equal numbers of smaller and larger values remain for the two subtrees.  
>   
> Observation 3: Recursively applying this same "pick the middle, split into halves" rule to the left and right portions builds a tree where every subtree is balanced by construction.  
>   
> Observation 4: Since a linked list does not support O(1) random access to its middle, either convert it to an array first (enabling direct index-based middle selection) or use the slow/fast pointer technique to locate the middle node in O(n) per recursive call.

This leads to converting the list to an array first (for simplicity and O(1) middle access), then recursively building the tree by picking the middle index as root and recursing on the left and right sub-ranges.

---

## 6. Brute Force Solution

Insert each value from the sorted list into a BST one at a time, using standard BST insertion, without any special balancing.

### Step by step algorithm

- Start with an empty BST.
- For each value in the sorted list (in order), insert it using standard BST insertion (compare and recurse left/right).
- Return the resulting tree.

**python**

```python
class Node:
    def __init__(self, val):
        self.val = val
        self.left = None
        self.right = None

def insert(root, val):
    if root is None:
        return Node(val)
    if val < root.val:
        root.left = insert(root.left, val)
    else:
        root.right = insert(root.right, val)
    return root

def sorted_list_to_bst_brute(vals):
    root = None
    for v in vals:
        root = insert(root, v)          # inserting sorted values one by one
    return root
```

**java**

```java
class Node {
    int val; Node left, right;
    Node(int val) { this.val = val; }
}

public class Main {
    static Node insert(Node root, int val) {
        if (root == null) return new Node(val);
        if (val < root.val) root.left = insert(root.left, val);
        else root.right = insert(root.right, val);
        return root;
    }
    static Node sortedListToBSTBrute(int[] vals) {
        Node root = null;
        for (int v : vals) root = insert(root, v);   // inserting sorted values one by one
        return root;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

struct Node { int val; Node* left; Node* right; Node(int v): val(v), left(nullptr), right(nullptr) {} };

Node* insert(Node* root, int val) {
    if (!root) return new Node(val);
    if (val < root->val) root->left = insert(root->left, val);
    else root->right = insert(root->right, val);
    return root;
}

Node* sortedListToBSTBrute(vector<int>& vals) {
    Node* root = nullptr;
    for (int v : vals) root = insert(root, v);        // inserting sorted values one by one
    return root;
}
```

### Why the code is written this way

- Standard BST insertion is simple and correct for building SOME valid BST containing the values.
- However, inserting already-sorted values in order produces a completely unbalanced (linked-list-shaped) tree, violating the height-balanced requirement.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(n squared) worst case, each insertion into a growing skewed tree costs O(current size).  
> **Space:** O(n) for the tree (though its height is O(n), not O(log n)).

**Limitation:** this produces a valid BST, but not a height-balanced one; explicitly choosing the middle element as each subtree's root guarantees O(log n) height, which is the actual requirement.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why sequential insertion fails the balance requirement: inserting already-sorted values always appends to the same side (e.g., always the right child), producing a tree with height O(n), not O(log n).  
>   
> The divide-and-conquer fix: since the input is already sorted, convert it to an array (for O(1) index access), then recursively build the tree by choosing the array's MIDDLE index as the current subtree's root, recursing on the left half (indices before the middle) and right half (indices after the middle) as the left and right subtrees respectively.  
>   
> Why this guarantees balance: at every recursive level, the two halves differ in size by at most one element, so the resulting tree's height is bounded by O(log n), satisfying the height-balanced requirement.  
>   
> The core idea: divide and conquer, using the middle element as pivot/root at every recursive level, exactly like binary search but building a tree instead of searching one.

Convert the linked list to an array. Recursively build the tree: for a given sub-range, pick the middle index as the current root, recurse on the left sub-range for the left child, and the right sub-range for the right child.

---

## 9. Optimized Solution

### Dry run for list = [-10, -3, 0, 5, 9]

| Range | Middle index | Root value | Left range | Right range |
|---|---|---|---|---|
| [0,4] | 2 | 0 | [0,1] | [3,4] |
| [0,1] | 0 | -10 | [] (empty) | [1,1] |
| [3,4] | 3 | 5 | [] (empty) | [4,4] |

![](../images/convert-sorted-list-to-binary-search-tree/1785416741621-941554332.png)

*Recursively pick the middle index as root, splitting into two balanced sub-ranges*

**python**

```python
class TreeNode:
    def __init__(self, val=0, left=None, right=None):
        self.val = val
        self.left = left
        self.right = right

def sorted_list_to_bst(head):
    vals = []
    node = head
    while node:
        vals.append(node.val)
        node = node.next

    def build(l, r):
        if l > r:
            return None
        mid = (l + r) // 2                   # pick the middle as root
        root = TreeNode(vals[mid])
        root.left = build(l, mid - 1)          # left half becomes left subtree
        root.right = build(mid + 1, r)         # right half becomes right subtree
        return root

    return build(0, len(vals) - 1)
```

**java**

```java
class TreeNode {
    int val; TreeNode left, right;
    TreeNode(int val) { this.val = val; }
}

public class Main {
    static int[] vals;

    static TreeNode sortedListToBST(ListNode head) {
        List<Integer> list = new ArrayList<>();
        while (head != null) { list.add(head.val); head = head.next; }
        vals = new int[list.size()];
        for (int i = 0; i < vals.length; i++) vals[i] = list.get(i);
        return build(0, vals.length - 1);
    }

    static TreeNode build(int l, int r) {
        if (l > r) return null;
        int mid = (l + r) / 2;                     // pick the middle as root
        TreeNode root = new TreeNode(vals[mid]);
        root.left = build(l, mid - 1);               // left half becomes left subtree
        root.right = build(mid + 1, r);              // right half becomes right subtree
        return root;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

struct TreeNode { int val; TreeNode* left; TreeNode* right; TreeNode(int v): val(v), left(nullptr), right(nullptr) {} };

vector<int> vals;

TreeNode* build(int l, int r) {
    if (l > r) return nullptr;
    int mid = (l + r) / 2;                          // pick the middle as root
    TreeNode* root = new TreeNode(vals[mid]);
    root->left = build(l, mid - 1);                   // left half becomes left subtree
    root->right = build(mid + 1, r);                  // right half becomes right subtree
    return root;
}

TreeNode* sortedListToBST(ListNode* head) {
    vals.clear();
    while (head) { vals.push_back(head->val); head = head->next; }
    return build(0, (int)vals.size() - 1);
}
```

### Why This Works

Because the source data is sorted, picking the middle index as root correctly places every smaller value in the left subtree and every larger value in the right subtree automatically, satisfying the BST property with no comparisons needed. Since the middle index always splits the remaining range into two nearly equal halves, applying this rule recursively guarantees the resulting tree has height O(log n), satisfying the height-balanced requirement at every node.

> **Time and Space Complexity**
> 
> **Time:** O(n), converting the list to an array (O(n)) plus building the tree by visiting each element once (O(n)).  
> **Space:** O(n) for the array and the resulting tree, plus O(log n) recursion depth.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Sequential BST insertion | O(n squared) worst case | O(n), but tree height O(n) | Correct BST, but not height-balanced. |
| Divide and conquer, middle as root | O(n) | O(n), tree height O(log n) | The expected, efficient, height-balanced solution. |

---

## 11. Key Takeaways

Convert Sorted List to Binary Search Tree is a direct application of the same "pick the middle, recurse on both halves" divide-and-conquer idea used in binary search, but constructing a tree structure rather than searching one.

### Common Mistakes

- Inserting sorted values sequentially into a plain BST, producing a valid but severely unbalanced tree.
- Using inconsistent middle-index selection (floor vs ceiling) between the array conversion and any slow/fast-pointer-based approach, leading to a different (though still valid) tree shape than expected.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| Empty list | Returns an empty tree (null root). |
| A single-element list | Returns a tree with just that one node, no children. |

### Interview Tips

Explicitly connecting this to "the same middle-picking idea as binary search, just building a tree instead of searching one" ties the technique to a very familiar pattern for the interviewer.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"build a balanced structure from sorted data"**, think: divide and conquer, middle element becomes the root/pivot, recurse on both halves.

### Interview Follow-up Questions

- How would you solve this in O(n) time and O(log n) extra space (excluding the output tree) directly from the linked list, without converting to an array first, using an inorder-simulation technique?
- How would you adapt this for Convert Sorted Array to Binary Search Tree, the array-input variant of this same problem?

### Pattern Connections

- Convert Sorted Array to Binary Search Tree, the same technique applied directly to an array input.
- Binary search itself, sharing the identical "pick the middle, recurse on halves" divide-and-conquer structure.

> **Complexity Summary**
> 
> Sequential BST insertion runs in O(n squared) worst-case time and produces an unbalanced tree; the divide-and-conquer, middle-as-root approach runs in O(n) time and produces a correctly height-balanced tree.

---

## 12. Final Summary

- **Pattern:** divide and conquer, using the middle element of the sorted sequence as the current subtree's root.
- **Core Idea:** convert the list to an array, then recursively build: middle index becomes root, left half becomes left subtree, right half becomes right subtree.
- **Time:** O(n squared) worst case for sequential insertion, O(n) for the divide-and-conquer approach.
- **Space:** O(n) for both, but the divide-and-conquer approach also guarantees O(log n) tree height.
- **Most Important Observation:** picking the middle element as root at every recursive level is exactly what keeps the tree height-balanced.
- **Interview Difficulty:** an accessible, direct application of the binary-search "pick the middle" idea to tree construction.
- **One line memory trick:** middle becomes root; recurse left half and right half the same way.

---

# Practice in the code editor

## Problem

Given the head of a singly linked list where elements are sorted in ascending order, convert it to a height-balanced binary search tree.

A height-balanced binary tree is a binary tree in which the depth of the two subtrees of every node never differs by more than one.

LeetCode accepts any height-balanced BST. This judge expects one specific tree: at every recursive level pick the middle element of the current range as the root, and when the range has even length pick the lower middle, that is index (lo + hi) / 2 rounded down. Then build the left subtree from the elements before it and the right subtree from the elements after it in the same way.

The list may be empty, in which case the tree is empty.

Input format: the first line contains n, the number of list nodes. The second line contains the n sorted values from head to tail separated by spaces. When n is 0 the second line may be empty or absent.

Output format: print the tree as a preorder traversal on one line, values separated by spaces, where every missing child is printed as null. Each node is followed by the serialization of its left subtree and then its right subtree.

## Examples

**Example 1**

```
Input:  head = [-10,-3,0,5,9]
Output: [0,-10,null,-3,null,null,5,null,9,null,null]
```

The middle value 0 becomes the root. The left part [-10, -3] has even length, so its lower middle -10 becomes the left child, with -3 as its right child. The right part [5, 9] gives 5 with 9 as its right child. Every node's subtrees differ in depth by at most one, and the preorder serialization with null markers is printed.

## Constraints

- `The number of nodes in head is in the range [0, 2 * 10^4].`
- `-10^5 <= Node.val <= 10^5`
- `The values are sorted in strictly ascending order.`

## Hints

<details><summary>Hint 1</summary>

Convert the list to an array first for O(1) middle access.

</details>

<details><summary>Hint 2</summary>

Recursively pick the middle index (lower middle for even ranges) as root.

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
    int n;
    cin >> n;
    vector<int> vals(n);
    for (int i = 0; i < n; i++) cin >> vals[i];

    // Write your solution here.
    // Print the tree in preorder, space-separated, "null" for empty children.

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int n = sc.nextInt();
        int[] vals = new int[n];
        for (int i = 0; i < n; i++) vals[i] = sc.nextInt();

        // Write your solution here.
        // Print the tree in preorder, space-separated, "null" for empty children.
    }
}

```

**python**

```python
def main():
    n = int(input())
    vals = list(map(int, input().split())) if n > 0 else []

    # Write your solution here.
    # Print the tree in preorder, space-separated, "null" for empty children.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(data[0]);
const vals = n > 0 ? data[1].split(/\s+/).map(Number) : [];

// Write your solution here.
// Print the tree in preorder, space-separated, "null" for empty children.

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

