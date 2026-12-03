# Path Sum

Difficulty: **Beginner** · Level 1 · 8 min read · Tags: Recursion, Tree, DFS · Category: Recursion And Backtracking

> Check if a binary tree has a root-to-leaf path summing to a target, using a shrinking-target recursion with early exit.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/path-sum  
Code editor: https://algorithmxlr8.io/solve-dsa/path-sum

## 1. Problem Statement

Given the root of a binary tree and an integer targetSum, return true if the tree has a root-to-leaf path such that the sum of the values along the path equals targetSum, otherwise return false. A leaf is a node with no children.

![](../images/path-sum/1785180496571-563951892.png)

*Subtracting each node's value from a running target as recursion descends turns the check into a simple leaf comparison.*

| Field | Details |
|---|---|
| Input | root (binary tree, may be empty), targetSum |
| Path definition | Root to a leaf (a node with no children) |
| Output | True if any such path sums to targetSum, else false |

---

## 2. Pattern Detection

Checking every root-to-leaf path against a target is a classic tree recursion (or backtracking) problem: at each node, "carry" the remaining budget (target minus values seen so far) down into the recursive calls, and the check collapses to a simple equality test once a leaf is reached.

> 💡 **Connection**
> 
> Passing a shrinking "remaining target" value down through recursive calls (rather than accumulating a running sum and comparing only at the end) avoids ever needing to track the full path explicitly.

---

## 3. Understand the Problem

Picture a hiker with a fixed travel budget, descending a tree of trails. At each stop, the cost of that stop is subtracted from the remaining budget. At a dead end (leaf, no further trails), the hike only "succeeds" if the remaining budget is EXACTLY zero relative to that leaf's own cost, meaning the leaf's value exactly matches whatever budget is left before subtracting it.

![](../images/path-sum/1785180498977-355728128.png)

*A dead end succeeds only if the remaining budget exactly matches that stop's cost.*

- At each node, subtract its value from the remaining target before recursing.
- At a leaf, the path succeeds if and only if the leaf's own value equals the remaining target passed into it.
- The overall answer is true if EITHER the left or right subtree finds a successful path.

---

## 4. Understand with Examples

root = [5,4,8,11,null,13,4,7,2,null,null,null,1], targetSum = 22. One path: 5 -> 4 -> 11 -> 2.

| Node visited | Remaining target entering this node | Remaining target after subtracting |
|---|---|---|
| 5 (root) | 22 | 17 |
| 4 (left child) | 17 | 13 |
| 11 (left child) | 13 | 2 |
| 2 (leaf, left child) | 2 | leaf value 2 equals remaining target 2, SUCCESS |

> **Answer**
> 
> The path 5 -> 4 -> 11 -> 2 sums to exactly 22, matching the expected output of true.

---

## 5. How Should We Think?

A direct approach collects the sum of every root-to-leaf path into a list first, then checks whether the target appears anywhere in that list. This is correct but computes and stores ALL path sums even when an early path already matches.

Passing the shrinking remaining target directly through the recursion, and checking it against each leaf as soon as it is reached, lets the recursion short-circuit the moment ANY matching path is found (via the OR of left and right subtree results), without ever needing to finish exploring the whole tree.

---

## 6. Brute Force Solution

Collect the sum of every root-to-leaf path into a list, then check if the target sum appears in that list.

**python**

```python
class TreeNode:
    def __init__(self, val=0, left=None, right=None):
        self.val = val
        self.left = left
        self.right = right


def build_tree(values):
    if not values or values[0] is None:
        return None
    root = TreeNode(values[0])
    queue = [root]
    i = 1
    while i < len(values) and queue:
        node = queue.pop(0)
        if i < len(values):
            if values[i] is not None:
                node.left = TreeNode(values[i])
                queue.append(node.left)
            i += 1
        if i < len(values):
            if values[i] is not None:
                node.right = TreeNode(values[i])
                queue.append(node.right)
            i += 1
    return root


def get_all_leaf_sums(root, current, sums):
    if root is None:
        return
    current += root.val
    if root.left is None and root.right is None:
        sums.append(current)
        return
    get_all_leaf_sums(root.left, current, sums)
    get_all_leaf_sums(root.right, current, sums)


def has_path_sum(root, target_sum):
    if root is None:
        return False
    sums = []
    get_all_leaf_sums(root, 0, sums)
    return target_sum in sums


if __name__ == "__main__":
    tree1 = build_tree([5, 4, 8, 11, None, 13, 4, 7, 2, None, None, None, 1])
    print(has_path_sum(tree1, 22))
    tree2 = build_tree([1, 2, 3])
    print(has_path_sum(tree2, 5))
```

**java**

```java
import java.util.*;

public class Main {
    static class TreeNode {
        int val;
        TreeNode left, right;
        TreeNode(int val) { this.val = val; }
    }

    static TreeNode buildTree(Integer[] values) {
        if (values.length == 0 || values[0] == null) return null;
        TreeNode root = new TreeNode(values[0]);
        Queue<TreeNode> queue = new LinkedList<>();
        queue.add(root);
        int i = 1;
        while (i < values.length && !queue.isEmpty()) {
            TreeNode node = queue.poll();
            if (i < values.length) {
                if (values[i] != null) {
                    node.left = new TreeNode(values[i]);
                    queue.add(node.left);
                }
                i++;
            }
            if (i < values.length) {
                if (values[i] != null) {
                    node.right = new TreeNode(values[i]);
                    queue.add(node.right);
                }
                i++;
            }
        }
        return root;
    }

    static void getAllLeafSums(TreeNode root, int current, List<Integer> sums) {
        if (root == null) return;
        current += root.val;
        if (root.left == null && root.right == null) {
            sums.add(current);
            return;
        }
        getAllLeafSums(root.left, current, sums);
        getAllLeafSums(root.right, current, sums);
    }

    static boolean hasPathSum(TreeNode root, int targetSum) {
        if (root == null) return false;
        List<Integer> sums = new ArrayList<>();
        getAllLeafSums(root, 0, sums);
        return sums.contains(targetSum);
    }

    public static void main(String[] args) {
        TreeNode tree1 = buildTree(new Integer[]{5, 4, 8, 11, null, 13, 4, 7, 2, null, null, null, 1});
        System.out.println(hasPathSum(tree1, 22));
        TreeNode tree2 = buildTree(new Integer[]{1, 2, 3});
        System.out.println(hasPathSum(tree2, 5));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

struct TreeNode {
    int val;
    TreeNode *left, *right;
    TreeNode(int v) : val(v), left(nullptr), right(nullptr) {}
};

TreeNode* buildTree(vector<int>& values, vector<bool>& isNull) {
    if (values.empty() || isNull[0]) return nullptr;
    TreeNode* root = new TreeNode(values[0]);
    queue<TreeNode*> q;
    q.push(root);
    int i = 1;
    while (i < (int)values.size() && !q.empty()) {
        TreeNode* node = q.front(); q.pop();
        if (i < (int)values.size()) {
            if (!isNull[i]) { node->left = new TreeNode(values[i]); q.push(node->left); }
            i++;
        }
        if (i < (int)values.size()) {
            if (!isNull[i]) { node->right = new TreeNode(values[i]); q.push(node->right); }
            i++;
        }
    }
    return root;
}

void getAllLeafSums(TreeNode* root, int current, vector<int>& sums) {
    if (!root) return;
    current += root->val;
    if (!root->left && !root->right) {
        sums.push_back(current);
        return;
    }
    getAllLeafSums(root->left, current, sums);
    getAllLeafSums(root->right, current, sums);
}

bool hasPathSum(TreeNode* root, int targetSum) {
    if (!root) return false;
    vector<int> sums;
    getAllLeafSums(root, 0, sums);
    return find(sums.begin(), sums.end(), targetSum) != sums.end();
}

int main() {
    vector<int> vals1 = {5, 4, 8, 11, 0, 13, 4, 7, 2, 0, 0, 0, 1};
    vector<bool> null1 = {false, false, false, false, true, false, false, false, false, true, true, true, false};
    TreeNode* tree1 = buildTree(vals1, null1);
    cout << boolalpha << hasPathSum(tree1, 22) << endl;
    vector<int> vals2 = {1, 2, 3};
    vector<bool> null2 = {false, false, false};
    TreeNode* tree2 = buildTree(vals2, null2);
    cout << boolalpha << hasPathSum(tree2, 5) << endl;
    return 0;
}
```

---

## 7. Analyze the Brute Force

| Metric | Value | Why |
|---|---|---|
| Time | O(n) | Every node is visited once to build the sums list |
| Space | O(n) | The list of every leaf's path sum, plus recursion stack |

> **Bottleneck**
> 
> Computing and storing every single path sum is unnecessary once the recursion can short-circuit the moment any matching path is found.

---

## 8. Optimize the Solution

Pass a shrinking "remaining target" down through the recursion, subtracting each node's value as it descends. At a leaf, check directly whether the leaf's value equals the remaining target. The overall result is the OR of the left and right subtree results, letting the recursion return true as soon as any path succeeds, without exploring the rest of the tree.

- Base case: an empty tree has no path, so return false.
- Leaf case: return whether the leaf's value equals the remaining target.
- Otherwise, recurse into both children with (target - current node's value), returning true if either finds a match.

---

## 9. Optimized Solution

**python**

```python
class TreeNode:
    def __init__(self, val=0, left=None, right=None):
        self.val = val
        self.left = left
        self.right = right


def build_tree(values):
    if not values or values[0] is None:
        return None
    root = TreeNode(values[0])
    queue = [root]
    i = 1
    while i < len(values) and queue:
        node = queue.pop(0)
        if i < len(values):
            if values[i] is not None:
                node.left = TreeNode(values[i])
                queue.append(node.left)
            i += 1
        if i < len(values):
            if values[i] is not None:
                node.right = TreeNode(values[i])
                queue.append(node.right)
            i += 1
    return root


def has_path_sum(root, target_sum):
    if root is None:
        return False
    if root.left is None and root.right is None:
        return root.val == target_sum
    remaining = target_sum - root.val
    return has_path_sum(root.left, remaining) or has_path_sum(root.right, remaining)


if __name__ == "__main__":
    tree1 = build_tree([5, 4, 8, 11, None, 13, 4, 7, 2, None, None, None, 1])
    print(has_path_sum(tree1, 22))
    tree2 = build_tree([1, 2, 3])
    print(has_path_sum(tree2, 5))
```

**java**

```java
import java.util.*;

public class Main {
    static class TreeNode {
        int val;
        TreeNode left, right;
        TreeNode(int val) { this.val = val; }
    }

    static TreeNode buildTree(Integer[] values) {
        if (values.length == 0 || values[0] == null) return null;
        TreeNode root = new TreeNode(values[0]);
        Queue<TreeNode> queue = new LinkedList<>();
        queue.add(root);
        int i = 1;
        while (i < values.length && !queue.isEmpty()) {
            TreeNode node = queue.poll();
            if (i < values.length) {
                if (values[i] != null) {
                    node.left = new TreeNode(values[i]);
                    queue.add(node.left);
                }
                i++;
            }
            if (i < values.length) {
                if (values[i] != null) {
                    node.right = new TreeNode(values[i]);
                    queue.add(node.right);
                }
                i++;
            }
        }
        return root;
    }

    static boolean hasPathSum(TreeNode root, int targetSum) {
        if (root == null) return false;
        if (root.left == null && root.right == null) return root.val == targetSum;
        int remaining = targetSum - root.val;
        return hasPathSum(root.left, remaining) || hasPathSum(root.right, remaining);
    }

    public static void main(String[] args) {
        TreeNode tree1 = buildTree(new Integer[]{5, 4, 8, 11, null, 13, 4, 7, 2, null, null, null, 1});
        System.out.println(hasPathSum(tree1, 22));
        TreeNode tree2 = buildTree(new Integer[]{1, 2, 3});
        System.out.println(hasPathSum(tree2, 5));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

struct TreeNode {
    int val;
    TreeNode *left, *right;
    TreeNode(int v) : val(v), left(nullptr), right(nullptr) {}
};

TreeNode* buildTree(vector<int>& values, vector<bool>& isNull) {
    if (values.empty() || isNull[0]) return nullptr;
    TreeNode* root = new TreeNode(values[0]);
    queue<TreeNode*> q;
    q.push(root);
    int i = 1;
    while (i < (int)values.size() && !q.empty()) {
        TreeNode* node = q.front(); q.pop();
        if (i < (int)values.size()) {
            if (!isNull[i]) { node->left = new TreeNode(values[i]); q.push(node->left); }
            i++;
        }
        if (i < (int)values.size()) {
            if (!isNull[i]) { node->right = new TreeNode(values[i]); q.push(node->right); }
            i++;
        }
    }
    return root;
}

bool hasPathSum(TreeNode* root, int targetSum) {
    if (!root) return false;
    if (!root->left && !root->right) return root->val == targetSum;
    int remaining = targetSum - root->val;
    return hasPathSum(root->left, remaining) || hasPathSum(root->right, remaining);
}

int main() {
    vector<int> vals1 = {5, 4, 8, 11, 0, 13, 4, 7, 2, 0, 0, 0, 1};
    vector<bool> null1 = {false, false, false, false, true, false, false, false, false, true, true, true, false};
    TreeNode* tree1 = buildTree(vals1, null1);
    cout << boolalpha << hasPathSum(tree1, 22) << endl;
    vector<int> vals2 = {1, 2, 3};
    vector<bool> null2 = {false, false, false};
    TreeNode* tree2 = buildTree(vals2, null2);
    cout << boolalpha << hasPathSum(tree2, 5) << endl;
    return 0;
}
```

---

## 10. Complexity Comparison

| Approach | Time | Space |
|---|---|---|
| Brute Force, collect all path sums | O(n) | O(n) |
| Optimized, shrinking-target recursion with early exit | O(n) worst case, often less | O(h), h is tree height |

---

## 11. Key Takeaways

- Passing a shrinking "remaining target" through a recursion, rather than accumulating a running sum for comparison only at the end, is a memory-efficient technique for path-sum-style tree problems.
- Returning the OR of left and right subtree results lets the recursion short-circuit the moment any valid path is found.
- This shrinking-budget pattern reapplies to any "does a root-to-leaf path satisfy some additive condition" tree problem.

---

## 12. Final Summary

Path Sum is solved by passing a shrinking remaining target through the tree recursion, subtracting each node's value as it descends, and checking the exact match only at leaves. Returning the OR of both subtrees' results lets the search stop the moment any valid root-to-leaf path is found, using only O(h) extra space for the recursion stack.

---

# Practice in the code editor

## Problem

Given the root of a binary tree and an integer targetSum, return true if the tree has a root-to-leaf path such that adding up all the values along the path equals targetSum.

A leaf is a node with no children. A root-to-leaf path starts at the root and follows child links down until it reaches a leaf. A path that stops at a node which still has a child does not count, even if its sum equals targetSum. If the tree is empty, there are no root-to-leaf paths and the answer is false.

Input format: The first line contains an integer n, the number of tokens in the level-order description of the tree. The second line contains those n tokens separated by spaces: the tree in level order as on LeetCode, where each token is a node value or null for a missing child. The third line contains targetSum.

Output format: Print true if such a path exists, otherwise print false.

## Examples

**Example 1**

```
Input:  root = [5,4,8,11,null,13,4,7,2,null,null,null,1], targetSum = 22
Output: true
```

The root-to-leaf path 5 -> 4 -> 11 -> 2 sums to 5 + 4 + 11 + 2 = 22.
**Example 2**

```
Input:  root = [1,2,3], targetSum = 5
Output: false
```

There are two root-to-leaf paths in the tree: (1 -> 2) with sum 3 and (1 -> 3) with sum 4. There is no root-to-leaf path with sum = 5.

## Constraints

- `The number of nodes in the tree is in the range [0, 5000]`
- `-1000 <= Node.val <= 1000`
- `-1000 <= targetSum <= 1000`

## Hints

<details><summary>Hint 1</summary>

Pass a shrinking remaining target down through the recursion, subtracting each node's value as it descends.

</details>

<details><summary>Hint 2</summary>

At a leaf, check whether the leaf's own value equals the remaining target passed into it.

</details>

<details><summary>Hint 3</summary>

Return true if EITHER the left or right subtree finds a matching path.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

struct TreeNode {
    int val;
    TreeNode *left, *right;
    TreeNode(int v) : val(v), left(nullptr), right(nullptr) {}
};

int main() {
    int n;
    cin >> n;
    vector<string> tokens(n);
    for (int i = 0; i < n; i++) cin >> tokens[i];
    int targetSum;
    cin >> targetSum;

    // Write your solution here.
    // Build the tree from the level-order tokens ("null" marks a
    // missing child) using a queue. Recurse, subtracting each node's
    // value from targetSum; at a leaf, check if the remaining target
    // equals the leaf's value. Print "true" or "false".

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    static class TreeNode {
        int val;
        TreeNode left, right;
        TreeNode(int val) { this.val = val; }
    }

    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int n = sc.nextInt();
        String[] tokens = new String[n];
        for (int i = 0; i < n; i++) tokens[i] = sc.next();
        int targetSum = sc.nextInt();

        // Write your solution here.
        // Build the tree from the level-order tokens ("null" marks a
        // missing child) using a queue. Recurse, subtracting each node's
        // value from targetSum; at a leaf, check if the remaining target
        // equals the leaf's value. Print "true" or "false".
    }
}

```

**python**

```python
def main():
    n = int(input())
    tokens = input().split()
    target_sum = int(input())

    # Write your solution here.
    # Build the tree from the level-order tokens ("null" marks a
    # missing child) using a queue. Recurse, subtracting each node's
    # value from target_sum; at a leaf, check if the remaining target
    # equals the leaf's value. Print "true" or "false".


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(data[0]);
const tokens = data[1].split(' ');
const targetSum = parseInt(data[2]);

// Write your solution here.
// Build the tree from the level-order tokens ("null" marks a
// missing child) using a queue. Recurse, subtracting each node's
// value from targetSum; at a leaf, check if the remaining target
// equals the leaf's value. Print "true" or "false".

```

## Sample test cases

**Test 1**

Input:

```
13
5 4 8 11 null 13 4 7 2 null null null 1
22
```

Expected output:

```
true
```
**Test 2**

Input:

```
3
1 2 3
5
```

Expected output:

```
false
```

