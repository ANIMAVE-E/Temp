# Kth Smallest Element in a BST

Difficulty: **Intermediate** · Level 3 · 9 min read · Tags: tree, bst, binary-search · Category: Binary Tree

> Brute force to optimized: collecting every value via a full inorder traversal versus an iterative inorder traversal that stops the moment the kth value is found.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/kth-smallest-element-in-a-bst  
Code editor: https://algorithmxlr8.io/solve-dsa/kth-smallest-element-in-a-bst

## 1. Problem Statement

**Problem Summary:** Given the root of a binary search tree, and an integer k, return the kth smallest value among all the values in the tree (1-indexed).

![](../images/kth-smallest-element-in-a-bst/1785404516160-755169280.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | root of a BST, k |
| Output | The kth smallest value in the tree |
| Goal | Find it without collecting and sorting every value first |
| Constraints | The number of nodes is between 1 and 10000; 1 <= k <= number of nodes |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| The tree is a BST, and values are needed in sorted order | Inorder traversal, which visits a BST's values in strictly increasing order |
| Only the kth value is needed, not the full sorted list | An iterative, stack-based inorder traversal that can stop early, the moment the kth value is reached |

---

## 3. Understand the Problem

Given a BST, find the value that would appear at position k if every value in the tree were listed out in increasing order.

> **Analogy: Reading Name Tags Off a Sorted Family Tree**
> 
> Picture a binary search tree as a family tree drawn so that visiting left child, node, then right child always reads names off in alphabetical order. The kth smallest value is simply the kth name encountered while reading it that way.

![](../images/kth-smallest-element-in-a-bst/1785404518032-194912806.png)

*An inorder traversal (left, node, right) visits a BST's values in sorted order*

---

## 4. Understand with Examples

### Example: root = [3,1,4,null,2], k = 1

The sorted order of values is 1, 2, 3, 4; the 1st smallest is 1.

### Example: root = [3,1,4,null,2], k = 3

The 3rd smallest, in sorted order 1, 2, 3, 4, is 3.

---

## 5. How Should We Think?

Before collecting and sorting every value in the tree, notice that a BST's inorder traversal already visits values in sorted order for free, no sorting needed.

> 💡 **Building the Intuition**
> 
> Observation 1: In a binary search tree, every node's left subtree holds smaller values and its right subtree holds larger values, so visiting left, then the node, then right, always produces values in increasing order.  
>   
> Observation 2: Since the traversal is already sorted, the kth value visited during an inorder traversal IS the kth smallest value, no separate sort needed.  
>   
> Observation 3: An iterative inorder traversal using an explicit stack can be paused at any point, letting the traversal stop the very moment the kth node is reached.  
>   
> Observation 4: This avoids visiting or storing any values beyond the kth one.

This leads to an iterative, stack-based inorder traversal that returns as soon as it has visited exactly k nodes.

---

## 6. Brute Force Solution

Perform a full inorder traversal, collecting every value into a list, then return the element at position k minus 1.

### Step by step algorithm

- Traverse the tree inorder (left, node, right), appending every visited value to a list.
- Return the value at index k minus 1 in that list.

![](../images/kth-smallest-element-in-a-bst/1785404519652-633032360.png)

*Brute force flow: collect every value via inorder traversal, then index into the list*

**python**

```python
def kth_smallest(root, k):
    values = []
    def inorder(node):
        if not node:
            return
        inorder(node.left)
        values.append(node.val)               # collect every value
        inorder(node.right)
    inorder(root)
    return values[k - 1]
```

**java**

```java
import java.util.*;

public class Main {
    static void inorder(TreeNode node, List<Integer> values) {
        if (node == null) return;
        inorder(node.left, values);
        values.add(node.val);                       // collect every value
        inorder(node.right, values);
    }

    static int kthSmallest(TreeNode root, int k) {
        List<Integer> values = new ArrayList<>();
        inorder(root, values);
        return values.get(k - 1);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

struct TreeNode { int val; TreeNode *left, *right; };

void inorder(TreeNode* node, vector<int>& values) {
    if (!node) return;
    inorder(node->left, values);
    values.push_back(node->val);               // collect every value
    inorder(node->right, values);
}

int kthSmallest(TreeNode* root, int k) {
    vector<int> values;
    inorder(root, values);
    return values[k - 1];
}
```

### Why the code is written this way

- The full inorder traversal always runs to completion, even when k is small and the answer would be found early.
- Every value is stored, using O(n) space regardless of how small k is.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(n), visiting every node regardless of k.  
> **Space:** O(n), storing every value.

**Limitation:** when k is much smaller than the total number of nodes, the traversal still visits and stores every remaining value after the answer has already been found.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why collecting every value is unnecessary: the inorder traversal visits values in increasing order one at a time, so the kth one can be recognized the moment it is visited, without needing the rest.  
>   
> How to pause a traversal mid-way: an iterative inorder traversal using an explicit stack, rather than recursion, can be stopped and its result returned as soon as the kth node is popped.  
>   
> The core idea: push left children onto a stack, pop and count each visited node, and return as soon as the count reaches k.

Use an explicit stack to simulate inorder traversal: repeatedly push left children until reaching a leaf, then pop a node, count it, and move to its right child, pushing its left children, and so on. Return the value the moment the count reaches k.

---

## 9. Optimized Solution

### Dry run for root = [3,1,4,null,2], k = 3

| Step | Stack pushes | Popped (visit order) | Count |
|---|---|---|---|
| Push left spine from 3 | 3, 1 | - | 0 |
| Pop 1, no right child | - | 1 | 1 |
| Pop 3, push left spine of right child (4, no left) | 4 | 3 | 2 |
| Pop 4 | - | 4 | 3 (matches k, return 4) |

![](../images/kth-smallest-element-in-a-bst/1785404521130-511673101.png)

*Optimized flow: iterative inorder with an explicit stack, stopping early at the kth node*

**python**

```python
def kth_smallest(root, k):
    stack = []
    node = root
    while True:
        while node:
            stack.append(node)
            node = node.left
        node = stack.pop()
        k -= 1
        if k == 0:
            return node.val                # stop the moment the kth node is reached
        node = node.right
```

**java**

```java
import java.util.*;

public class Main {
    static int kthSmallest(TreeNode root, int k) {
        Deque<TreeNode> stack = new ArrayDeque<>();
        TreeNode node = root;
        while (true) {
            while (node != null) {
                stack.push(node);
                node = node.left;
            }
            node = stack.pop();
            k--;
            if (k == 0) return node.val;         // stop the moment the kth node is reached
            node = node.right;
        }
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

struct TreeNode { int val; TreeNode *left, *right; };

int kthSmallest(TreeNode* root, int k) {
    stack<TreeNode*> st;
    TreeNode* node = root;
    while (true) {
        while (node) {
            st.push(node);
            node = node->left;
        }
        node = st.top(); st.pop();
        k--;
        if (k == 0) return node->val;             // stop the moment the kth node is reached
        node = node->right;
    }
}
```

### Why This Works

An iterative inorder traversal visits nodes in exactly the same sorted order as the recursive version, but does so one step at a time using an explicit stack, allowing the traversal to be paused and its result returned immediately once the kth node has been popped, without ever visiting or storing the remaining nodes.

> **Time and Space Complexity**
> 
> **Time:** O(h plus k), where h is the tree's height, in the worst case O(n) if k is close to n, but often much faster for small k.  
> **Space:** O(h), the stack only ever holds one root-to-leaf path's worth of nodes.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (collect all values, then index) | O(n) | O(n) | Correct, but always does full work regardless of k. |
| Optimized (iterative inorder, stop early) | O(h + k) | O(h) | The expected answer, can stop far earlier when k is small. |

---

## 11. Key Takeaways

The key insight is that a BST's inorder traversal already produces sorted order for free; the only additional idea needed is making that traversal iterative so it can stop early the moment the kth value is found.

### Common Mistakes

- Using a recursive inorder traversal that cannot easily stop early without extra bookkeeping (like a counter passed by reference).
- Off-by-one errors between a 1-indexed k and a 0-indexed count of nodes visited.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| k equals the total number of nodes | Returns the maximum value in the tree, the last one visited. |
| A tree with a single node | k must be 1, and the answer is that node's value. |

### Interview Tips

Stating clearly why inorder traversal produces sorted order in a BST specifically (not in a general binary tree) is the foundational fact this solution rests on.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"can you avoid visiting the whole tree"**, think: an iterative inorder traversal with an explicit stack can stop the instant the kth node is popped.

### Interview Follow-up Questions

- How would you handle the BST being modified (insertions or deletions) frequently, with many kth-smallest queries in between?
- How would this change for finding the kth LARGEST value instead?

### Pattern Connections

- Any "kth smallest/largest via sorted traversal" problem on a BST.
- The general iterative inorder traversal technique, reusable across many tree problems needing early termination.

> **Complexity Summary**
> 
> The brute force runs in O(n) time and O(n) space. The optimized iterative inorder traversal runs in O(h plus k) time and O(h) space.

---

## 12. Final Summary

- **Pattern:** iterative inorder traversal with early termination.
- **Core Idea:** a BST's inorder traversal visits values in sorted order for free; stop as soon as the kth value is popped from an explicit stack.
- **Time:** O(n) for the brute force, O(h plus k) for the optimized approach.
- **Space:** O(n) for the brute force, O(h) for the optimized approach.
- **Most Important Observation:** no sorting is ever needed, a BST's structure already guarantees sorted order via inorder traversal.
- **Interview Difficulty:** straightforward once the BST-inorder-sorted-order fact is recognized.
- **One line memory trick:** inorder traversal is already sorted; stop at the kth pop.

---

# Practice in the code editor

## Problem

Given the root of a binary search tree, and an integer k, return the kth smallest value (1-indexed) of all the values of the nodes in the tree.

In a binary search tree, for every node, all values in its left subtree are smaller than the node's value and all values in its right subtree are larger. An in-order traversal (left subtree, node, right subtree) therefore visits the values in increasing order, and the kth smallest value is the kth value visited.

Follow up: If the BST is modified often (you need to do insert and delete operations) and you need to find the kth smallest frequently, how would you optimize?

Input format: The first line describes the tree in level order, the same order LeetCode uses to display trees, with values separated by spaces and -1 standing for a missing (null) child. After the root, the children of each non-null node are listed in order, left child first and then right child. The list may stop early, and any children that are not listed are null. Node values are never negative, so -1 never clashes with a real value. The second line contains the integer k.

Output format: Print a single integer, the kth smallest value in the tree.

## Examples

**Example 1**

```
Input:  root = [3,1,4,null,2], k = 1
Output: 1
```

The tree has root 3 with left child 1 and right child 4, and 1 has right child 2. The in-order traversal gives 1, 2, 3, 4, so the 1st smallest value is 1.
**Example 2**

```
Input:  root = [3,1,4,null,2], k = 3
Output: 3
```

The values in increasing order are 1, 2, 3, 4, so the 3rd smallest value is 3.

## Constraints

- `The number of nodes in the tree is n`
- `1 <= k <= n <= 10^4`
- `0 <= Node.val <= 10^4`

## Hints

<details><summary>Hint 1</summary>

A BST's inorder traversal (left, node, right) visits values in sorted order.

</details>

<details><summary>Hint 2</summary>

Use an iterative traversal with an explicit stack so it can stop early.

</details>

<details><summary>Hint 3</summary>

Return the value the moment the count of visited nodes reaches k.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

struct TreeNode { int val; TreeNode *left, *right; TreeNode(int v): val(v), left(nullptr), right(nullptr) {} };

TreeNode* buildTree(vector<int>& vals) {
    if (vals.empty() || vals[0] == -1) return nullptr;
    TreeNode* root = new TreeNode(vals[0]);
    queue<TreeNode*> q; q.push(root);
    size_t i = 1;
    while (i < vals.size() && !q.empty()) {
        TreeNode* cur = q.front(); q.pop();
        if (i < vals.size()) { if (vals[i] != -1) { cur->left = new TreeNode(vals[i]); q.push(cur->left); } i++; }
        if (i < vals.size()) { if (vals[i] != -1) { cur->right = new TreeNode(vals[i]); q.push(cur->right); } i++; }
    }
    return root;
}

int main() {
    string line;
    getline(cin, line);
    stringstream ss(line);
    vector<int> vals; int x;
    while (ss >> x) vals.push_back(x);
    int k; cin >> k;
    TreeNode* root = buildTree(vals);

    // Write your solution here.
    // Print the kth smallest value in the BST.

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    static class TreeNode { int val; TreeNode left, right; TreeNode(int v) { val = v; } }

    static TreeNode buildTree(int[] vals) {
        if (vals.length == 0 || vals[0] == -1) return null;
        TreeNode root = new TreeNode(vals[0]);
        Queue<TreeNode> q = new LinkedList<>();
        q.add(root);
        int i = 1;
        while (i < vals.length && !q.isEmpty()) {
            TreeNode cur = q.poll();
            if (i < vals.length) { if (vals[i] != -1) { cur.left = new TreeNode(vals[i]); q.add(cur.left); } i++; }
            if (i < vals.length) { if (vals[i] != -1) { cur.right = new TreeNode(vals[i]); q.add(cur.right); } i++; }
        }
        return root;
    }

    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        String line = sc.nextLine();
        StringTokenizer st = new StringTokenizer(line);
        List<Integer> valsList = new ArrayList<>();
        while (st.hasMoreTokens()) valsList.add(Integer.parseInt(st.nextToken()));
        int[] vals = valsList.stream().mapToInt(Integer::intValue).toArray();
        int k = Integer.parseInt(sc.nextLine().trim());
        TreeNode root = buildTree(vals);

        // Write your solution here.
        // Print the kth smallest value in the BST.
    }
}

```

**python**

```python
class TreeNode:
    def __init__(self, val):
        self.val = val
        self.left = None
        self.right = None


def build_tree(vals):
    if not vals or vals[0] == -1:
        return None
    from collections import deque
    root = TreeNode(vals[0])
    q = deque([root])
    i = 1
    while i < len(vals) and q:
        cur = q.popleft()
        if i < len(vals):
            if vals[i] != -1:
                cur.left = TreeNode(vals[i])
                q.append(cur.left)
            i += 1
        if i < len(vals):
            if vals[i] != -1:
                cur.right = TreeNode(vals[i])
                q.append(cur.right)
            i += 1
    return root


def main():
    vals = list(map(int, input().split()))
    k = int(input())
    root = build_tree(vals)

    # Write your solution here.
    # Print the kth smallest value in the BST.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
class TreeNode {
  constructor(val) { this.val = val; this.left = null; this.right = null; }
}

function buildTree(vals) {
  if (!vals.length || vals[0] === -1) return null;
  const root = new TreeNode(vals[0]);
  const queue = [root];
  let i = 1;
  while (i < vals.length && queue.length) {
    const cur = queue.shift();
    if (i < vals.length) { if (vals[i] !== -1) { cur.left = new TreeNode(vals[i]); queue.push(cur.left); } i++; }
    if (i < vals.length) { if (vals[i] !== -1) { cur.right = new TreeNode(vals[i]); queue.push(cur.right); } i++; }
  }
  return root;
}

const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const vals = data[0].split(/\s+/).map(Number);
const k = parseInt(data[1]);
const root = buildTree(vals);

// Write your solution here.
// Print the kth smallest value in the BST.

```

## Sample test cases

**Test 1**

Input:

```
3 1 4 -1 2 -1 -1
1
```

Expected output:

```
1
```
**Test 2**

Input:

```
3 1 4 -1 2 -1 -1
3
```

Expected output:

```
3
```

