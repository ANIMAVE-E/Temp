# Insert into a Binary Search Tree

Difficulty: **Intermediate** · Level 2 · 7 min read · Tags: trees, bst · Category: Bst Ordered Set

> Rebuilding the whole tree from scratch versus a single direct downward walk that attaches one new node.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/insert-into-bst  
Code editor: https://algorithmxlr8.io/solve-dsa/insert-into-bst

## 1. Problem Statement

**Problem Summary:** Given the root of a binary search tree and a value to insert, insert the value into the tree such that the resulting tree is still a valid binary search tree, and return the root of the tree after insertion.

![](../images/insert-into-bst/1786174789019-219656720.png)

*What goes in, what comes out*

| Field | Detail |
|---|---|
| Input | root, the root of a binary search tree, and val, the new value to insert. |
| Output | The root of the tree after val has been inserted somewhere valid. |
| Constraint | The value being inserted is guaranteed not to already exist in the tree, so there is always exactly one correct position for it. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Direct downward walk using BST ordering, following the same comparison logic used to search for a value, stopping at the first empty spot. |
| Difficulty | Intermediate |
| Tags | Trees, Binary Search Tree |
| Interview Focus | Realising that inserting into a BST is almost identical to searching for a value, the new node simply gets attached where the search would otherwise fail. |

---

## 3. Understand the Problem

A binary search tree always has exactly one valid position for a new value that keeps its ordering intact. Finding that position is really the same process as searching for the value, except the search ends by creating a new node instead of returning failure.

> **Imagine a filing cabinet where every drawer and folder is already perfectly sorted. To file a new document, comparisons are made at each level, smaller items to the left, larger to the right, moving deeper each time, until reaching a spot with nothing there yet, which is exactly where the new document belongs.**
> 
> Analogy: Filing A New Document Into An Already Sorted Cabinet

![](../images/insert-into-bst/1786174789719-671228902.png)

*The new value 5 lands as the left child of 7, the correct spot to keep ordering valid*

---

## 4. Understand with Examples

### Example: BST with root 4, left child 2, right child 7, 2 has children 1 and 3, inserting 5

| Step | Result |
|---|---|
| At 4, 5 is larger, move right to 7 | continue |
| At 7, 5 is smaller, no left child exists | attach 5 as the new left child of 7 |

### Example: inserting into an empty tree

| Step | Result |
|---|---|
| No root exists yet | the new value simply becomes the root |

### Edge case: inserting a value smaller than every existing value

The walk keeps moving left at every step until it runs out of left children, and the new value is attached there as a new leftmost leaf.

---

## 5. How Should We Think?

Since inserting a value that is guaranteed not to already exist always has exactly one correct position, the same downward comparison used for searching leads directly to that position.

> 💡 **How Should We Think?**
> 
> Observation 1: Searching for a value in a BST means comparing it against the current node and moving left or right based on whether it is smaller or larger, repeating until either the value is found or there is no child left to move into.  
>   
> Observation 2: Since the value being inserted is guaranteed to not already exist, this same search will always end by reaching a missing child, never by finding an equal value.  
>   
> Observation 3: The exact spot where the search runs out of tree, meaning it tries to move into a child that does not exist, is precisely where the new value must be attached to preserve the ordering.  
>   
> Observation 4: Everything else about the existing tree can stay completely unchanged, since only one single new node needs to be added, at exactly one place.

![](../images/insert-into-bst/1786174790352-62482430.png)

*Walk down following BST ordering until an empty spot is found for the new value*

Treating insertion as a search that ends by attaching a node instead of failing is what makes the solution both simple and efficient.

---

## 6. Brute Force Solution

Collect every value currently in the tree, add the new value to that collection, then rebuild an entirely new binary search tree from scratch using all of them.

### Step by step algorithm

- Traverse the existing tree, collecting every value into a list.
- Add the new value to that list.
- Insert every value from the list, one at a time, into a brand new, initially empty tree.

![](../images/insert-into-bst/1786174790981-956420340.png)

*Brute force, collect all values, then rebuild the whole tree from scratch*

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

struct TreeNode {
    int val;
    TreeNode *left, *right;
    TreeNode(int v) : val(v), left(nullptr), right(nullptr) {}
};

void collectValues(TreeNode* node, vector<int>& values) {
    if (!node) return;
    collectValues(node->left, values);
    values.push_back(node->val);
    collectValues(node->right, values);
}

TreeNode* insertOneValue(TreeNode* node, int val) {
    if (!node) return new TreeNode(val);
    if (val < node->val) node->left = insertOneValue(node->left, val);
    else node->right = insertOneValue(node->right, val);
    return node;
}

TreeNode* insertIntoBST(TreeNode* root, int val) {
    vector<int> values;
    collectValues(root, values);
    values.push_back(val);
    TreeNode* newRoot = nullptr;
    for (int v : values) {
        newRoot = insertOneValue(newRoot, v);    // rebuild an entire new tree from scratch
    }
    return newRoot;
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

    void collectValues(TreeNode node, List<Integer> values) {
        if (node == null) return;
        collectValues(node.left, values);
        values.add(node.val);
        collectValues(node.right, values);
    }

    TreeNode insertOneValue(TreeNode node, int val) {
        if (node == null) return new TreeNode(val);
        if (val < node.val) node.left = insertOneValue(node.left, val);
        else node.right = insertOneValue(node.right, val);
        return node;
    }

    TreeNode insertIntoBST(TreeNode root, int val) {
        List<Integer> values = new ArrayList<>();
        collectValues(root, values);
        values.add(val);
        TreeNode newRoot = null;
        for (int v : values) {
            newRoot = insertOneValue(newRoot, v);       // rebuild an entire new tree from scratch
        }
        return newRoot;
    }
}
```

**python**

```python
class TreeNode:
    def __init__(self, val, left=None, right=None):
        self.val = val
        self.left = left
        self.right = right


def collect_values(node, values):
    if not node:
        return
    collect_values(node.left, values)
    values.append(node.val)
    collect_values(node.right, values)


def insert_one_value(node, val):
    if not node:
        return TreeNode(val)
    if val < node.val:
        node.left = insert_one_value(node.left, val)
    else:
        node.right = insert_one_value(node.right, val)
    return node


def insert_into_bst(root, val):
    values = []
    collect_values(root, values)
    values.append(val)
    new_root = None
    for v in values:
        new_root = insert_one_value(new_root, v)   # rebuild an entire new tree from scratch
    return new_root
```

### Why the code is written this way

- Collecting values with an inorder traversal naturally produces them in sorted order, though the order used for rebuilding does not actually need to be sorted for correctness.
- Rebuilding through repeated single value insertions reuses simple insertion logic, even though almost all of it is unnecessary repeated work.

---

## 7. Analyze the Brute Force

This produces a valid BST containing every original value plus the new one, since every value is inserted correctly one at a time.

> **Note**
> 
> **Time:** O(n) to collect the existing values, plus O(n) more insertions, each up to O(h) in the worst case, giving O(n times h) overall.  
> **Space:** O(n), for the collected list of values, and for the entirely new tree being built.

**Limitation:** almost the entire existing tree structure is thrown away and rebuilt, even though only one single new node actually needs to be added.

---

## 8. Optimize the Solution

> 💡 **Why A Direct Walk Down Is Enough**
> 
> Why rebuilding the whole tree is unnecessary: the existing tree is already a valid BST, and adding one guaranteed new value changes nothing about the rest of its structure, only one new position needs to be found and filled.  
>   
> What changes: walk down from the root exactly like a search for val, moving left or right based on comparisons, and the moment a needed child does not exist, create the new node there directly.

Starting at the root, compare val against the current node. If val is smaller and there is no left child, attach the new node there. If val is larger and there is no right child, attach the new node there. Otherwise, move into the existing left or right child and repeat the same comparison.

---

## 9. Optimized Solution

Only the single path from the root down to the new node's final position is touched, every other part of the tree remains exactly as it was.

### Dry run for root 4, left child 2, right child 7, inserting 5

| Current Node | Comparison | Action |
|---|---|---|
| 4 | 5 is larger | move right to 7 |
| 7 | 5 is smaller, no left child exists | attach 5 as the new left child of 7 |

![](../images/insert-into-bst/1786174792132-170019247.png)

*The walk stops the moment an empty spot matching the comparisons is found*

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

struct TreeNode {
    int val;
    TreeNode *left, *right;
    TreeNode(int v) : val(v), left(nullptr), right(nullptr) {}
};

TreeNode* insertIntoBST(TreeNode* root, int val) {
    if (!root) return new TreeNode(val);          // empty tree, or an empty spot found
    if (val < root->val) root->left = insertIntoBST(root->left, val);
    else root->right = insertIntoBST(root->right, val);
    return root;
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

    TreeNode insertIntoBST(TreeNode root, int val) {
        if (root == null) return new TreeNode(val);      // empty tree, or an empty spot found
        if (val < root.val) root.left = insertIntoBST(root.left, val);
        else root.right = insertIntoBST(root.right, val);
        return root;
    }
}
```

**python**

```python
class TreeNode:
    def __init__(self, val, left=None, right=None):
        self.val = val
        self.left = left
        self.right = right


def insert_into_bst(root, val):
    if not root:
        return TreeNode(val)         # empty tree, or an empty spot found
    if val < root.val:
        root.left = insert_into_bst(root.left, val)
    else:
        root.right = insert_into_bst(root.right, val)
    return root
```

### Why This Works

The recursive calls always return either the same node, unchanged, or the newly created node, which gets reattached to exactly the right parent through the assignment to left or right on the way back up. Since the walk only ever moves toward the single correct position dictated by the BST ordering, the new node always ends up exactly where a search for val would have stopped, keeping the whole tree valid.

> **Note**
> 
> **Time:** O(h), where h is the height of the tree, a single walk down from the root.  
> **Space:** O(h), for the recursion stack, matching the depth of the walk.

---

## 10. Complexity Comparison

![](../images/insert-into-bst/1786174792848-931171083.png)

*Inserting directly reuses the entire existing tree, only one new node is added*

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Collect values, rebuild from scratch | O(n times h) | O(n) | Correct but throws away and rebuilds the entire existing structure unnecessarily. |
| Direct downward walk | O(h) | O(h) | This is the expected solution for this problem. |

---

## 11. Key Takeaways

This problem reinforces that BST insertion is really the same operation as BST search, just ending in node creation instead of a not found result.

### Common Mistakes

- Rebuilding or restructuring parts of the tree that do not need to change at all.
- Comparing val with the wrong node during the recursive calls, using the original root instead of the current node being visited.
- Forgetting to reattach the result of the recursive call back to left or right, which would silently lose the new node.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| Inserting into an empty tree | The new value simply becomes the root. |
| Inserting the smallest value so far | The walk moves left at every step until it attaches as the new leftmost node. |
| Inserting the largest value so far | The walk moves right at every step until it attaches as the new rightmost node. |

### Interview Tips

Point out clearly that this reuses the exact same comparison logic as a BST search, since interviewers often want to hear that connection made explicitly, showing the two operations are not treated as unrelated.

> **Note**
> 
> If the interviewer asks **"does the tree need to be rebalanced after insertion"**, think: a plain BST does not automatically rebalance, which is why repeated insertions in sorted order can make it grow tall and skewed, self balancing trees like AVL or red black trees solve that separately.

### Interview Follow-up Questions

- How would you implement deletion from a BST, which is more involved than insertion?
- How would you insert iteratively instead of recursively?
- What happens to the tree's height if many values are inserted in already sorted order?

### Pattern Connections

- Search in a Binary Search Tree, whose comparison logic this insertion solution directly reuses.
- Delete Node in a BST, a related but more involved operation on the same structure.

> **Note**
> 
> Brute force: O(n times h) time, O(n) space. Optimized: O(h) time, O(h) space.

---

## 12. Final Summary

- **Pattern:** direct downward walk using BST ordering, the same logic used for searching.
- **Core Idea:** follow the comparisons down from the root, and attach the new node exactly where an empty child is first encountered.
- **Time:** O(n times h) for the brute force, O(h) for the optimized version.
- **Space:** O(n) for the brute force, O(h) for the optimized version.
- **Most Important Observation:** insertion and search follow the exact same downward path, insertion simply creates a node where search would otherwise fail.
- **Interview Difficulty:** easy to medium, a natural follow up once BST search is understood.
- **One line memory trick:** walk down like a search, attach the new node the moment the needed child is missing.

---

# Practice in the code editor

## Problem

You are given the root node of a binary search tree (BST) and a value to insert into the tree. Return the root node of the BST after the insertion. It is guaranteed that the new value does not exist in the original BST.

Notice that there may exist multiple valid ways for the insertion, as long as the tree remains a BST after insertion. This version expects one exact tree: start at the root, go to the left child when val is smaller than the current node and to the right child when it is larger, and attach val as a new leaf at the first missing child you reach. The rest of the tree does not change.

If the tree is empty, the new node becomes the root.

Input format: the first line contains the tree in level order, values separated by spaces, with null for a missing child (an empty tree is given as null). The second line contains val.

Output format: print the tree after the insertion in level order on one line, values separated by spaces, with null for missing children and with no trailing nulls.

## Examples

**Example 1**

```
Input:  root = [4,2,7,1,3], val = 5
Output: [4,2,7,1,3,5]
```

5 is bigger than 4, so go right to 7. 5 is smaller than 7 and 7 has no left child, so 5 becomes the left child of 7.
**Example 2**

```
Input:  root = [40,20,60,10,30,50,70], val = 25
Output: [40,20,60,10,30,50,70,null,null,25]
```

25  20 goes right to 30, and 25 < 30 with no left child, so 25 becomes the left child of 30. In level order the two missing children of 10 come before it as null null.
**Example 3**

```
Input:  root = [], val = 5
Output: [5]
```

Inserting into an empty tree gives a single node.

## Constraints

- `The number of nodes in the tree will be in the range [0, 10^4]`
- `-10^8 <= Node.val <= 10^8`
- `All the values Node.val are unique`
- `-10^8 <= val <= 10^8`
- `It's guaranteed that val does not exist in the original BST`

## Hints

<details><summary>Hint 1</summary>

Walk down from the root like a search.

</details>

<details><summary>Hint 2</summary>

Go left when val is smaller, right when it is larger.

</details>

<details><summary>Hint 3</summary>

Attach a new node at the first empty spot you reach.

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
4 2 7 1 3
5
```

Expected output:

```
4 2 7 1 3 5
```

