# Binary Tree Paths

Difficulty: **Beginner** · Level 1 · 8 min read · Tags: Recursion, Backtracking, Tree · Category: Recursion And Backtracking

> Return every root-to-leaf path in a binary tree as arrow-joined strings, using backtracking over a shared path buffer.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/binary-tree-paths  
Code editor: https://algorithmxlr8.io/solve-dsa/binary-tree-paths

## 1. Problem Statement

Given the root of a binary tree, return all root-to-leaf paths, each formatted as a string with node values joined by "->", such as "1->2->5". Order of the returned paths does not matter.

![](../images/binary-tree-paths/1785180961155-211047015.png)

*A shared path buffer records the current descent; a leaf completes one path, and popping before returning keeps sibling paths independent.*

| Field | Details |
|---|---|
| Input | root (binary tree, at least one node) |
| Path format | Node values joined by "->", e.g. "1->2->5" |
| Output | All root-to-leaf paths, any order |

---

## 2. Pattern Detection

Enumerating every root-to-leaf path is a classic backtracking-over-a-tree problem: maintain a single shared path buffer, append the current node before descending, record a complete path at each leaf, and remove the current node from the buffer before returning to the parent, so sibling subtrees never see it.

> 💡 **Connection**
> 
> The append-before-descend, remove-after-return pattern is the general backtracking template applied to tree traversal instead of array/string generation.

---

## 3. Understand the Problem

Picture a hiker keeping a running trail log as they descend a tree of trails. Each stop is written into the log. At a dead end (leaf), the entire log so far is recorded as one completed route. Before backtracking up to try a different branch, the current stop is erased from the log, since it should not appear in trails explored from a sibling branch.

![](../images/binary-tree-paths/1785180963253-756985821.png)

*A stop is erased from the log before backtracking to try a different branch.*

- Append the current node's value to a shared path buffer before recursing into its children.
- At a leaf (no children), join the buffer into one arrow-separated string and record it as a complete path.
- After exploring both children (or immediately at a leaf), remove the current node from the buffer before returning, so it does not leak into other paths.

---

## 4. Understand with Examples

root = [1,2,3,null,5] (node 2 has a right child 5, no left child; node 3 is a leaf).

| Step | Path buffer | Action |
|---|---|---|
| Visit 1 | [1] | not a leaf, descend left |
| Visit 2 | [1, 2] | not a leaf (has right child 5), descend right |
| Visit 5 | [1, 2, 5] | leaf, record "1->2->5" |
| Backtrack to 2, then to 1 | [1] | pop 2 and 5, now descend right from 1 |
| Visit 3 | [1, 3] | leaf, record "1->3" |

> **Answer**
> 
> The recorded paths are ["1->2->5", "1->3"], matching the expected output exactly.

---

## 5. How Should We Think?

A direct approach recursively computes the list of paths for the left subtree and the right subtree separately, then prepends the current node's value to each returned path. This is correct and avoids any shared mutable state, but creates many small intermediate string lists during the recursion.

Using one shared path buffer, appended to and popped from as the recursion descends and returns, avoids allocating new lists at every level, only building a full path string once, at each leaf.

---

## 6. Brute Force Solution

Recursively compute the paths of the left and right subtrees independently, then prepend the current node's value to each returned path string.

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


def binary_tree_paths(root):
    if root is None:
        return []
    if root.left is None and root.right is None:
        return [str(root.val)]

    paths = []
    for child_paths in (binary_tree_paths(root.left), binary_tree_paths(root.right)):
        for p in child_paths:
            paths.append(str(root.val) + "->" + p)
    return paths


if __name__ == "__main__":
    tree1 = build_tree([1, 2, 3, None, 5])
    print(binary_tree_paths(tree1))
    tree2 = build_tree([1])
    print(binary_tree_paths(tree2))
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
                if (values[i] != null) { node.left = new TreeNode(values[i]); queue.add(node.left); }
                i++;
            }
            if (i < values.length) {
                if (values[i] != null) { node.right = new TreeNode(values[i]); queue.add(node.right); }
                i++;
            }
        }
        return root;
    }

    static List<String> binaryTreePaths(TreeNode root) {
        List<String> paths = new ArrayList<>();
        if (root == null) return paths;
        if (root.left == null && root.right == null) {
            paths.add(String.valueOf(root.val));
            return paths;
        }
        for (String p : binaryTreePaths(root.left)) paths.add(root.val + "->" + p);
        for (String p : binaryTreePaths(root.right)) paths.add(root.val + "->" + p);
        return paths;
    }

    public static void main(String[] args) {
        TreeNode tree1 = buildTree(new Integer[]{1, 2, 3, null, 5});
        System.out.println(binaryTreePaths(tree1));
        TreeNode tree2 = buildTree(new Integer[]{1});
        System.out.println(binaryTreePaths(tree2));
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
        if (i < (int)values.size()) { if (!isNull[i]) { node->left = new TreeNode(values[i]); q.push(node->left); } i++; }
        if (i < (int)values.size()) { if (!isNull[i]) { node->right = new TreeNode(values[i]); q.push(node->right); } i++; }
    }
    return root;
}

vector<string> binaryTreePaths(TreeNode* root) {
    vector<string> paths;
    if (!root) return paths;
    if (!root->left && !root->right) {
        paths.push_back(to_string(root->val));
        return paths;
    }
    for (auto& p : binaryTreePaths(root->left)) paths.push_back(to_string(root->val) + "->" + p);
    for (auto& p : binaryTreePaths(root->right)) paths.push_back(to_string(root->val) + "->" + p);
    return paths;
}

int main() {
    vector<int> vals1 = {1, 2, 3, 0, 5};
    vector<bool> null1 = {false, false, false, true, false};
    TreeNode* tree1 = buildTree(vals1, null1);
    for (auto& p : binaryTreePaths(tree1)) cout << p << " ";
    cout << endl;
    return 0;
}
```

---

## 7. Analyze the Brute Force

| Metric | Value | Why |
|---|---|---|
| Time | O(n^2) worst case | Prepending to every returned path string at every level can repeatedly copy substrings |
| Space | O(n^2) worst case | Many intermediate path lists and string copies across the recursion |

> **Bottleneck**
> 
> Rebuilding and prepending to path strings at every level of the recursion is less efficient than maintaining one shared buffer.

---

## 8. Optimize the Solution

Maintain one shared path buffer (a list, appended to and popped from). Descend the tree, appending each node's value; at a leaf, join the buffer into a string and record it; after visiting both children (or immediately at a leaf), pop the current node off before returning to the caller.

- Append the current node to the shared path buffer.
- At a leaf, join the buffer with "->" and record the result.
- Otherwise recurse into both children; either way, pop the current node from the buffer before returning.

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


def binary_tree_paths(root):
    result = []
    path = []

    def dfs(node):
        if node is None:
            return
        path.append(str(node.val))
        if node.left is None and node.right is None:
            result.append("->".join(path))
        else:
            dfs(node.left)
            dfs(node.right)
        path.pop()

    dfs(root)
    return result


if __name__ == "__main__":
    tree1 = build_tree([1, 2, 3, None, 5])
    print(binary_tree_paths(tree1))
    tree2 = build_tree([1])
    print(binary_tree_paths(tree2))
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
                if (values[i] != null) { node.left = new TreeNode(values[i]); queue.add(node.left); }
                i++;
            }
            if (i < values.length) {
                if (values[i] != null) { node.right = new TreeNode(values[i]); queue.add(node.right); }
                i++;
            }
        }
        return root;
    }

    static List<String> result;
    static Deque<String> path;

    static void dfs(TreeNode node) {
        if (node == null) return;
        path.addLast(String.valueOf(node.val));
        if (node.left == null && node.right == null) {
            result.add(String.join("->", path));
        } else {
            dfs(node.left);
            dfs(node.right);
        }
        path.removeLast();
    }

    static List<String> binaryTreePaths(TreeNode root) {
        result = new ArrayList<>();
        path = new ArrayDeque<>();
        dfs(root);
        return result;
    }

    public static void main(String[] args) {
        TreeNode tree1 = buildTree(new Integer[]{1, 2, 3, null, 5});
        System.out.println(binaryTreePaths(tree1));
        TreeNode tree2 = buildTree(new Integer[]{1});
        System.out.println(binaryTreePaths(tree2));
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
        if (i < (int)values.size()) { if (!isNull[i]) { node->left = new TreeNode(values[i]); q.push(node->left); } i++; }
        if (i < (int)values.size()) { if (!isNull[i]) { node->right = new TreeNode(values[i]); q.push(node->right); } i++; }
    }
    return root;
}

vector<string> result;
vector<string> path;

void dfs(TreeNode* node) {
    if (!node) return;
    path.push_back(to_string(node->val));
    if (!node->left && !node->right) {
        string joined;
        for (int i = 0; i < (int)path.size(); i++) {
            if (i > 0) joined += "->";
            joined += path[i];
        }
        result.push_back(joined);
    } else {
        dfs(node->left);
        dfs(node->right);
    }
    path.pop_back();
}

vector<string> binaryTreePaths(TreeNode* root) {
    result.clear();
    path.clear();
    dfs(root);
    return result;
}

int main() {
    vector<int> vals1 = {1, 2, 3, 0, 5};
    vector<bool> null1 = {false, false, false, true, false};
    TreeNode* tree1 = buildTree(vals1, null1);
    for (auto& p : binaryTreePaths(tree1)) cout << p << " ";
    cout << endl;
    return 0;
}
```

---

## 10. Complexity Comparison

| Approach | Time | Space |
|---|---|---|
| Brute Force, prepend at every level | O(n^2) worst case | O(n^2) worst case |
| Optimized, shared path buffer | O(n^2) worst case (joining strings at leaves) | O(n) for the buffer, plus recursion stack |

> **Note**
> 
> Both share the same worst-case string-building cost (a skewed tree's single path has length n, joined once per leaf); the optimized version avoids REPEATED prepending at every intermediate level.

---

## 11. Key Takeaways

- A shared, mutable path buffer avoids repeated string/list copying compared to returning and merging separate child results.
- The append-before-descend, pop-after-return pattern is the general backtracking template, here applied to tree paths instead of combinatorial generation.
- A leaf is the natural "record a complete result" point in any root-to-leaf enumeration problem.

---

## 12. Final Summary

Binary Tree Paths is solved with backtracking over a shared path buffer: each node is appended before descending, a leaf records the buffer as a complete arrow-joined path, and the node is popped before returning to the parent, ensuring sibling subtrees never see it. This visits every node exactly once while cleanly enumerating all root-to-leaf paths.

---

# Practice in the code editor

## Problem

Given the root of a binary tree, return all root-to-leaf paths in any order.

A leaf is a node with no children.

Each path is written as the values of its nodes from the root down to the leaf, joined by "->", for example "1->2->5". A tree with a single node has exactly one path, the root value by itself. Negative values are written with their minus sign, for example "1->-2".

LeetCode accepts the paths in any order. This judge expects them in depth first order: all paths through a node's left child come before all paths through its right child, which is the order in which a preorder traversal reaches the leaves.

Input format: the first line contains n, the number of level order tokens. The second line contains the n tokens of the tree in level order (the same format LeetCode uses), separated by spaces, with null for a missing child.

Output format: print each root-to-leaf path on its own line, in depth first order (left before right).

## Examples

**Example 1**

```
Input:  root = [1,2,3,null,5]
Output: ["1->2->5","1->3"]
```

Node 2 has only a right child, the leaf 5, which gives the path 1->2->5. Node 3 is a leaf, which gives 1->3. The path through the left child 2 is printed first.
**Example 2**

```
Input:  root = [1]
Output: ["1"]
```

A single node tree has exactly one path, the root itself.

## Constraints

- `The number of nodes in the tree is in the range [1, 100]`
- `-100 <= Node.val <= 100`

## Hints

<details><summary>Hint 1</summary>

Maintain one shared path buffer, appended to as the recursion descends.

</details>

<details><summary>Hint 2</summary>

At a leaf (no children), join the buffer with "->" and record it as a complete path.

</details>

<details><summary>Hint 3</summary>

Pop the current node from the buffer before returning to the parent, so sibling subtrees never see it.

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

    // Write your solution here.
    // Build the tree from the level-order tokens ("null" marks a
    // missing child) using a queue. Recurse with a shared path buffer:
    // append each node, record the joined path at a leaf, pop before
    // returning. Print each path on its own line.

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

        // Write your solution here.
        // Build the tree from the level-order tokens ("null" marks a
        // missing child) using a queue. Recurse with a shared path buffer:
        // append each node, record the joined path at a leaf, pop before
        // returning. Print each path on its own line.
    }
}

```

**python**

```python
def main():
    n = int(input())
    tokens = input().split()

    # Write your solution here.
    # Build the tree from the level-order tokens ("null" marks a
    # missing child) using a queue. Recurse with a shared path buffer:
    # append each node, record the joined path at a leaf, pop before
    # returning. Print each path on its own line.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(data[0]);
const tokens = data[1].split(' ');

// Write your solution here.
// Build the tree from the level-order tokens ("null" marks a
// missing child) using a queue. Recurse with a shared path buffer:
// append each node, record the joined path at a leaf, pop before
// returning. Print each path on its own line.

```

## Sample test cases

**Test 1**

Input:

```
5
1 2 3 null 5
```

Expected output:

```
1->2->5
1->3
```
**Test 2**

Input:

```
1
1
```

Expected output:

```
1
```

