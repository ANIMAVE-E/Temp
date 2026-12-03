# Convert Binary Search Tree to Sorted Doubly Linked List

Difficulty: **Advanced** · Level 3 · 9 min read · Tags: linked-list · Category: Linked List

> Brute force to optimized: collecting sorted values into an array versus re-linking BST nodes directly during a single in-order traversal.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/convert-binary-search-tree-to-sorted-doubly-linked-list  
Code editor: https://algorithmxlr8.io/solve-dsa/convert-binary-search-tree-to-sorted-doubly-linked-list

## 1. Problem Statement

Given the root of a Binary Search Tree, convert it to a sorted CIRCULAR doubly linked list in place, reusing the tree's existing nodes: each node's "left" pointer becomes the "previous" pointer, and its "right" pointer becomes the "next" pointer. Return a pointer to the smallest element.

![](../images/convert-binary-search-tree-to-sorted-doubly-linked-list/1785022032390-486907499.png)

*An in-order traversal of a BST visits nodes in sorted order; linking each node to the previously-visited one builds the sorted doubly linked list directly*

| Aspect | Detail |
|---|---|
| Input | The root of a Binary Search Tree |
| Output | A pointer to the smallest node, now part of a sorted CIRCULAR doubly linked list (using the same left/right pointers as previous/next) |
| Goal | Convert the tree in place, reusing existing nodes, without creating any new nodes |
| Constraints | The number of nodes is in the range [0, 2000]; -1000 <= Node.val <= 1000; all values are unique |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| A BST needs to become SORTED linear order | An in-order traversal, since it visits a BST's nodes in exactly ascending sorted order by definition |
| The result must be a CIRCULAR doubly linked list, reusing the same node pointers (left=prev, right=next) | Track the "previously visited" node during the in-order traversal, linking it forward/backward to each newly visited node as the traversal proceeds |

---

## 3. Understand the Problem

A Binary Search Tree's in-order traversal visits values in ascending sorted order; this problem asks to physically RE-LINK the tree's own nodes (reinterpreting left/right as prev/next) into that same sorted order, forming a doubly linked list that is also CIRCULAR (the last node connects back to the first).

> **Analogy: Turning a Family Tree Into a Single-File Line, Sorted by Age, in a Loop**
> 
> Imagine a family tree structure where visiting it in a specific "in-order" way naturally lists everyone from youngest to oldest. This problem asks to physically rearrange everyone's "points to" relationships (previously representing family connections) into a single-file line ordered by age, where each person points forward to the next-oldest and backward to the next-youngest, and cleverly, the oldest person also loops back around to point forward to the youngest, forming a closed loop.

![](../images/convert-binary-search-tree-to-sorted-doubly-linked-list/1785022034117-698210703.png)

*Tracking the most recently visited node during an in-order traversal lets each new node be linked directly to it, one connection at a time*

---

## 4. Understand with Examples

### Example: BST with root 4, left subtree rooted at 2 (children 1 and 3), right child 5

| Step | Result | Why |
|---|---|---|
| In-order traversal visits: 1, 2, 3, 4, 5 | Sorted order confirmed | Standard BST in-order property |
| Link each node to the previously visited one as it is reached: 12345 | A sorted doubly linked list (not yet circular) | Each new node is linked forward from, and backward to, the previously visited node |
| Close the circle: 5 (the last/largest) connects forward to 1 (the first/smallest), and 1 connects backward to 5 | A sorted CIRCULAR doubly linked list | The defining "circular" requirement of this specific problem |
| Answer | Circular DLL: 12345(back to 1) | The smallest node (1) is returned as the result |

### Example: A single-node tree (just the root)

| Step | Result | Why |
|---|---|---|
| The single node is its own predecessor and successor | A circular list of size 1 (the node points to itself in both directions) | Closing the circle with only one node means it wraps back to itself |

---

## 5. How Should We Think?

Before extracting values into a sorted array and rebuilding an entirely new doubly linked list, notice that the BST's OWN in-order traversal already visits nodes in sorted order, so the existing nodes can simply be re-linked as they are visited.

> 💡 **Building the Intuition**
> 
> Observation 1: An in-order traversal (left subtree, current node, right subtree) of a BST is GUARANTEED to visit nodes in ascending sorted order, by the BST property itself.  
>   
> Observation 2: Tracking a "last visited node" variable throughout the traversal means that, at each newly visited node, its predecessor (the previous sorted value) is already known and can be linked immediately: last.right = current, current.left = last.  
>   
> Observation 3: The very FIRST node visited has no predecessor yet, so it must be specially remembered as the eventual head of the result (rather than linked to anything at that point).  
>   
> Observation 4: After the traversal completes, "last" holds the LARGEST value's node (the traversal's final visit), which needs one final pair of links to the remembered first node, closing the circle.  
>   
> Recognizing that re-linking can happen DURING the same in-order traversal (rather than as a separate pass after collecting values) avoids any extra O(n) array entirely.

This is an in-order traversal that re-links nodes AS they are visited, tracking the previously-visited node throughout, then closing the circle with one final pair of links after the traversal completes.

---

## 6. Brute Force Solution

Perform a standard in-order traversal, collecting values into a sorted array (this is simply the BST property applied directly), representing the "flattened" sorted sequence.

### Step by step algorithm

- Perform a standard in-order traversal (left, current, right), appending each node's value to a result array as it is visited.
- The resulting array is already in ascending sorted order, by the BST's in-order property.

**python**

```python
def tree_to_doubly_list(values):                                            # values already given in BST in-order (sorted) order
    if not values:
        return []
    return values                                                           # a sorted array IS the "flattened" representation directly


if __name__ == "__main__":
    print(tree_to_doubly_list([1, 2, 3, 4, 5]))
```

**java**

```java
import java.util.*;

public class Main {
    List<Integer> treeToDoublyList(List<Integer> values) {                          // values already given in BST in-order (sorted) order
        return new ArrayList<>(values);                                              // a sorted array IS the "flattened" representation directly
    }

    public static void main(String[] args) {
        Main solution = new Main();
        List<Integer> values = Arrays.asList(1, 2, 3, 4, 5);
        System.out.println(solution.treeToDoublyList(values));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<int> treeToDoublyList(vector<int>& values) {                              // values already given in BST in-order (sorted) order
    return values;                                                                  // a sorted array IS the "flattened" representation directly
}

int main() {
    vector<int> values = {1, 2, 3, 4, 5};
    vector<int> result = treeToDoublyList(values);
    for (int v : result) cout << v << " ";
    cout << endl;
    return 0;
}
```

### Why the code is written this way

- Collecting values via an in-order traversal (or equivalently, being handed the already-sorted values) directly reflects the BST's inherent sorted structure.
- This representation captures the CORRECT final order, but does not actually produce the required re-linked circular doubly linked list structure using the tree's own nodes.

---

## 7. Analyze the Brute Force

Correctly identifies the sorted order of values, since in-order traversal is guaranteed to visit a BST in ascending order.

> **Time and Space Complexity**
> 
> **Time:** O(n), a single traversal.  
> **Space:** O(n) for the array, plus O(h) recursion stack (h = tree height).

**Limitation:** collecting into a separate array does not perform the required IN-PLACE re-linking of the tree's own nodes; re-linking during the SAME in-order traversal achieves the actual required result directly.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> The brute force only collects sorted VALUES, not an actual re-linked structure. Instead, perform the SAME in-order traversal, but at each node visited, immediately link it to the previously-visited node (tracked in a "last" variable): last.right = current, current.left = last. The very first node visited is remembered separately (no predecessor exists yet). After the traversal, one final pair of links between the remembered first node and the final "last" node closes the circle.

Maintain first and last as shared state across the traversal (both initially null/None). In the in-order traversal: recurse left, then if last exists link last.right = node and node.left = last, else set first = node; update last = node; then recurse right. After the full traversal: link last.right = first and first.left = last, and return first.

---

## 9. Optimized Solution

Perform an in-order traversal, re-linking each node to the previously-visited one as it is reached, then close the circle after the traversal completes.

### Dry run for BST with root 4, left subtree rooted at 2 (children 1, 3), right child 5

| Visit order | Node | Action |
|---|---|---|
| 1st | 1 | last is null: first = node(1); last = node(1) |
| 2nd | 2 | last(1).right = node(2); node(2).left = last(1); last = node(2) |
| 3rd | 3 | last(2).right = node(3); node(3).left = last(2); last = node(3) |
| 4th | 4 | last(3).right = node(4); node(4).left = last(3); last = node(4) |
| 5th | 5 | last(4).right = node(5); node(5).left = last(4); last = node(5) |
| After traversal | - | last(5).right = first(1); first(1).left = last(5): circle closed |

> **Final answer**
> 
> The result is a circular doubly linked list 12345(back to 1), with first (value 1) returned as the head, matching the expected result.

**python**

```python
def tree_to_doubly_list(root):
    if not root:
        return None

    first = [None]                                                          # boxed in a list so the nested function can mutate it
    last = [None]

    def inorder(node):
        if not node:
            return
        inorder(node.left)                                                  # visit the left subtree FIRST (smaller values)
        if last[0]:
            last[0].right = node                                           # link the PREVIOUSLY visited node forward to this one
            node.left = last[0]                                            # and this one backward to it
        else:
            first[0] = node                                                # the very first node visited becomes the list's head
        last[0] = node
        inorder(node.right)                                                 # visit the right subtree LAST (larger values)

    inorder(root)
    last[0].right = first[0]                                                # close the circle: tail connects forward to head
    first[0].left = last[0]                                                 # and head connects backward to tail
    return first[0]


if __name__ == "__main__":
    n1, n3, n5 = TreeNode(1), TreeNode(3), TreeNode(5)
    n2 = TreeNode(2, n1, n3)
    root = TreeNode(4, n2, n5)
    head = tree_to_doubly_list(root)
    values = []
    node = head
    for _ in range(5):
        values.append(node.val)
        node = node.right
    print(values)
```

**java**

```java
import java.util.*;

public class Main {
    Node first = null, last = null;

    Node treeToDoublyList(Node root) {
        if (root == null) return null;
        inorder(root);
        last.right = first;                                                             // close the circle: tail connects forward to head
        first.left = last;                                                              // and head connects backward to tail
        return first;
    }

    void inorder(Node node) {
        if (node == null) return;
        inorder(node.left);                                                                // visit the left subtree FIRST (smaller values)
        if (last != null) {
            last.right = node;                                                              // link the PREVIOUSLY visited node forward to this one
            node.left = last;                                                               // and this one backward to it
        } else {
            first = node;                                                                   // the very first node visited becomes the list's head
        }
        last = node;
        inorder(node.right);                                                                // visit the right subtree LAST (larger values)
    }

    public static void main(String[] args) {
        Main solution = new Main();
        Node n1 = new Node(1), n3 = new Node(3), n5 = new Node(5);
        Node n2 = new Node(2, n1, n3);
        Node root = new Node(4, n2, n5);
        Node head = solution.treeToDoublyList(root);
        StringBuilder sb = new StringBuilder();
        Node node = head;
        for (int i = 0; i < 5; i++) { sb.append(node.val).append(" "); node = node.right; }
        System.out.println(sb.toString().trim());
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

Node* first = nullptr;
Node* last = nullptr;

void inorder(Node* node) {
    if (!node) return;
    inorder(node->left);                                                                // visit the left subtree FIRST (smaller values)
    if (last) {
        last->right = node;                                                               // link the PREVIOUSLY visited node forward to this one
        node->left = last;                                                                // and this one backward to it
    } else {
        first = node;                                                                     // the very first node visited becomes the list's head
    }
    last = node;
    inorder(node->right);                                                                 // visit the right subtree LAST (larger values)
}

Node* treeToDoublyList(Node* root) {
    if (!root) return nullptr;
    first = last = nullptr;
    inorder(root);
    last->right = first;                                                                    // close the circle: tail connects forward to head
    first->left = last;                                                                      // and head connects backward to tail
    return first;
}

int main() {
    Node* n1 = new Node(1); Node* n3 = new Node(3); Node* n5 = new Node(5);
    Node* n2 = new Node(2, n1, n3);
    Node* root = new Node(4, n2, n5);
    Node* head = treeToDoublyList(root);
    Node* node = head;
    for (int i = 0; i < 5; i++) { cout << node->val << " "; node = node->right; }
    cout << endl;
    return 0;
}
```

> **Time and Space Complexity**
> 
> **Time:** O(n), a single in-order traversal.  
> **Space:** O(h) recursion stack (h = tree height); O(1) additional beyond that, since existing nodes are reused.

### Why This Works

Since in-order traversal is guaranteed to visit BST nodes in ascending sorted order, linking each newly visited node to whatever was visited immediately before it (tracked via "last") directly builds the correctly sorted doubly linked list, one connection at a time, with zero extra nodes created. The very first node visited (the overall smallest value) has no predecessor during the traversal itself, so it is remembered separately and only linked at the very END, when closing the circle with the last (largest) node.

| Case | What happens |
|---|---|
| The first node visited (smallest value) | No "last" exists yet, so it is remembered as "first" instead of being linked |
| Every subsequent node visited | Immediately linked to "last" (the previously visited node) in both directions |
| After the full traversal completes | A final pair of links between "first" and "last" closes the circle |

### Code walkthrough

- first and last are maintained as shared state across the recursive traversal (module/class-level variables, or boxed values, depending on the language), since a single traversal function alone cannot easily return two separate pieces of running state.
- The in-order recursion order (left, process current, right) is exactly what guarantees nodes are visited, and thus linked, in ascending sorted order.
- The final circle-closing step (last.right = first, first.left = last) must happen strictly AFTER the traversal completes, since "last" only holds its final (largest-value) value once every node has been visited.

---

## 10. Complexity Comparison

| Approach | Time | Space | Notes |
|---|---|---|---|
| Brute force (in-order collect into a sorted array) | O(n) | O(n) + O(h) recursion | Correctly identifies sorted order, but does not produce the required re-linked structure |
| Optimized (re-link during the same in-order traversal) | O(n) | O(h) recursion, O(1) additional | Directly builds the required circular doubly linked list using the tree's own nodes |

---

## 11. Key Takeaways

Converting a BST into a sorted (doubly) linked list is a direct application of in-order traversal, since that traversal order IS the sorted order; re-linking nodes AS they are visited (tracking the previously-visited node) avoids any need for a separate collect-then-rebuild pass.

### Common mistakes

- Forgetting to specially remember the very FIRST node visited, since it has no predecessor to link to at the time it is visited.
- Closing the circle (linking last to first) too early, before the traversal has actually reached the final (largest-value) node.
- Confusing in-order traversal's recursion structure (left, current, right) with pre-order or post-order, which would NOT visit nodes in sorted order.

### Edge cases

| Edge case | Expected behavior |
|---|---|
| Empty tree (root is null) | Return null directly, nothing to convert |
| A single-node tree | That single node becomes a circular list of size 1, pointing to itself in both directions |
| A completely skewed tree (e.g., every node has only a right child) | Still correctly handled, since in-order traversal order depends only on BST structure, not balance |

### Interview tips

- Explicitly stating "in-order traversal visits a BST in sorted order, so this is really about re-linking DURING that traversal, not after" demonstrates the key insight clearly and concisely.

> **If The Interviewer Says This, Think This**
> 
> "Convert a BST to a SORTED (doubly) linked list" points directly toward in-order traversal, since that traversal order inherently matches the required sorted order.

### Interview Follow-up Questions

- Why must the result be CIRCULAR here specifically, and how does that change the algorithm? An extra final step (after the traversal) links the last node back to the first, which a simple (non-circular) conversion would omit entirely.
- How would you convert to a NON-circular sorted doubly linked list instead? Skip the final circle-closing step; the rest of the in-order re-linking logic stays identical.
- Could this be done iteratively instead of recursively? Yes, using an explicit stack to simulate the in-order traversal, tracking the "last visited node" exactly the same way, avoiding recursion stack space for very deep trees.

### Pattern Connections

- A direct application of BST in-order traversal (a fundamental tree technique) combined with the "track the previously visited node" linked-list re-linking style used throughout this category.

> **Complexity Summary**
> 
> Brute force: O(n) time, O(n) + O(h) space.  
> Optimized (re-link during the same in-order traversal): O(n) time, O(h) space.

---

## 12. Final Summary

- **Pattern:** In-order traversal with re-linking during the traversal
- **Core Idea:** Track the previously-visited node throughout an in-order traversal, linking each new node to it immediately; remember the first node specially, and close the circle with one final pair of links after the traversal completes
- **Time:** O(n)
- **Space:** O(h) recursion stack
- **Most Important Observation:** In-order traversal already visits BST nodes in exactly the required sorted order, so re-linking DURING that same traversal avoids any separate collect-then-rebuild pass
- **Interview Difficulty:** Hard
- **One-line memory trick:** In-order traversal; link last.right/node.left as you go; close the circle (lastfirst) at the very end

---

# Practice in the code editor

## Problem

Convert a Binary Search Tree to a sorted Circular Doubly-Linked List in place.

You can think of the left and right pointers as synonymous to the predecessor and successor pointers in a doubly-linked list. For a circular doubly linked list, the predecessor of the first element is the last element, and the successor of the last element is the first element.

We want to do the transformation in place. After the transformation, the left pointer of the tree node should point to its predecessor, and the right pointer should point to its successor. You should return the pointer to the smallest element of the linked list.

Since the tree is a BST, walking the list from the smallest element along the successor pointers visits the values in ascending order.

Input format: the first line contains two integers n (the number of nodes) and root (the index of the root node, or -1 if the tree is empty). Nodes are numbered from 0 to n - 1. Each of the next n lines describes node i in order: its value, the index of its left child (-1 if none) and the index of its right child (-1 if none).

Output format: starting from the returned smallest node, print the values of one full cycle of the list (each node once) separated by spaces on one line. If the tree is empty, print (empty).

## Examples

**Example 1**

```
Input:  root = [4,2,5,1,3]
Output: [1,2,3,4,5]
```

Node 0 (value 4) is the root, with node 1 (value 2) on its left and node 2 (value 5) on its right. Node 1 has node 3 (value 1) on its left and node 4 (value 3) on its right. The sorted circular list is 1  2  3  4  5, with 5 linking back to 1, so the values from the smallest node are 1 2 3 4 5.
**Example 2**

```
Input:  root = [7]
Output: [7]
```

A single node becomes a circular list whose predecessor and successor are itself, so only 7 is printed.

## Constraints

- `The number of nodes in the tree is in the range [0, 2000].`
- `-1000 <= Node.val <= 1000`
- `All the values of the tree are unique.`

## Hints

<details><summary>Hint 1</summary>

An in-order traversal (left, current, right) visits a BST's nodes in exactly ascending sorted order.

</details>

<details><summary>Hint 2</summary>

Track the previously-visited node throughout the traversal; link it forward/backward to each newly visited node as you go.

</details>

<details><summary>Hint 3</summary>

Remember the very first node visited separately (it has no predecessor yet); after the traversal, link it to the final node to close the circle.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n, root;
    cin >> n >> root;
    vector<int> val(n), left(n), right(n);
    for (int i = 0; i < n; i++) cin >> val[i] >> left[i] >> right[i];

    // Write your solution here.
    // Node i has value val[i], left child left[i] (index or -1), and
    // right child right[i] (index or -1). "root" is the root node's
    // index (-1 if the tree is empty). Convert the BST to a sorted
    // circular doubly linked list in place (an in-order traversal,
    // linking each node to the previously visited one, works well),
    // then print the sorted values space-separated, starting from the
    // smallest (or "(empty)" if the tree is empty).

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
        int root = sc.nextInt();
        int[] val = new int[n], left = new int[n], right = new int[n];
        for (int i = 0; i < n; i++) {
            val[i] = sc.nextInt();
            left[i] = sc.nextInt();
            right[i] = sc.nextInt();
        }

        // Write your solution here.
        // Node i has value val[i], left child left[i] (index or -1), and
        // right child right[i] (index or -1). "root" is the root node's
        // index (-1 if the tree is empty). Convert the BST to a sorted
        // circular doubly linked list in place (an in-order traversal,
        // linking each node to the previously visited one, works well),
        // then print the sorted values space-separated, starting from the
        // smallest (or "(empty)" if the tree is empty).
    }
}

```

**python**

```python
def main():
    n, root = map(int, input().split())
    val, left, right = [], [], []
    for _ in range(n):
        v, l, r = map(int, input().split())
        val.append(v)
        left.append(l)
        right.append(r)

    # Write your solution here.
    # Node i has value val[i], left child left[i] (index or -1), and
    # right child right[i] (index or -1). "root" is the root node's
    # index (-1 if the tree is empty). Convert the BST to a sorted
    # circular doubly linked list in place (an in-order traversal,
    # linking each node to the previously visited one, works well),
    # then print the sorted values space-separated, starting from the
    # smallest (or "(empty)" if the tree is empty).


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const [n, root] = data[0].split(' ').map(Number);
const val = [], left = [], right = [];
for (let i = 0; i < n; i++) {
  const [v, l, r] = data[1 + i].split(' ').map(Number);
  val.push(v);
  left.push(l);
  right.push(r);
}

// Write your solution here.
// Node i has value val[i], left child left[i] (index or -1), and
// right child right[i] (index or -1). "root" is the root node's
// index (-1 if the tree is empty). Convert the BST to a sorted
// circular doubly linked list in place (an in-order traversal,
// linking each node to the previously visited one, works well),
// then print the sorted values space-separated, starting from the
// smallest (or "(empty)" if the tree is empty).

```

## Sample test cases

**Test 1**

Input:

```
5 0
4 1 2
2 3 4
5 -1 -1
1 -1 -1
3 -1 -1
```

Expected output:

```
1 2 3 4 5
```
**Test 2**

Input:

```
1 0
7 -1 -1
```

Expected output:

```
7
```

