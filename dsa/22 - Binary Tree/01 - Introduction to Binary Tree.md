# Introduction to Binary Tree

> Understand what a binary tree is, how nodes are connected, and common tree terminology

Source: https://algorithmxlr8.io/dsa-topic/binary-tree-introduction

🎬 Video lesson: [watch the animation](https://media.algorithmxlr8.io/dsa/binary-tree-introduction-f467f16334143dfe6670.mp4)

[![Video lesson](images/binary-tree-introduction/video-poster.webp)](https://media.algorithmxlr8.io/dsa/binary-tree-introduction-f467f16334143dfe6670.mp4)

## Introduction

A **binary tree** is a way to store data where each item, called a **node**, can point to at most two other nodes. These two are called its **left child** and its **right child**.

Think of a cricket knockout tournament drawn on paper. The final sits at the top. Each match is fed by at most two matches from the round below it. The first round matches sit at the very bottom.

Arrays and linked lists are **linear**. Each item has only one next item. A binary tree is **non linear** because one node branches into two. Binary search trees, heaps and segment trees are all built on this shape, and tree questions are some of the most common in coding interviews.

By the end of this doc you will be able to build a binary tree in code and walk through it by hand in all four standard orders.

![Binary tree with root 1. Its children are 2 and 3. Node 2 has children 4 and 5 and node 3 has children 6 and 7](images/binary-tree-introduction/01-overview-e6bd13fc.png)

*A binary tree with 7 nodes. Node 1 at the top is the root.*

## 1. The Problem It Solves

Some data is not a straight line. A tournament draw and an arithmetic expression like (2 + 3) × 4 both have one item at the top that splits into parts below it.

Such data is called **hierarchical**. It has parents and children instead of a first and a last.

### The Naive Way

The first idea is to keep everything in a linked list. Put the 7 values 1 to 7 in a chain where each one points to the next.

Two things go wrong. First, a chain cannot say what belongs under what. In (2 + 3) × 4 the × sign must know that its left part is 2 + 3 and its right part is 4. A chain has only one next link, so this information is lost.

Second, the chain gets long. To reach the 7th value you follow 6 links. For n values the farthest one is n − 1 steps away, which is O(n).

![Seven values in a linked list need 6 steps to reach the last one. The same values in a binary tree of 3 levels need only 2 steps](images/binary-tree-introduction/02-linear-vs-tree-213c1785.png)

*The same 7 values: 6 steps in a chain and only 2 steps in a tree.*

### Why a Tree Helps

Now let every node point to two nodes instead of one. The number of nodes doubles on each level. Level 0 has 1 node, level 1 has 2 and level 2 has 4. Three levels already hold 1 + 2 + 4 = 7 nodes.

So the farthest node is only 2 steps from the top. A well shaped tree with n nodes is only about log₂ n levels deep. For a million nodes that is about 20 levels instead of a million links.

## 2. The Core Idea

Give every node two links instead of one. We call them `left` and `right`. A link that points to nothing holds `null`.

Now look at node 1 in our tree. Its left link leads to 2, 4 and 5. These three nodes form a smaller binary tree of their own. Its right link leads to 3, 6 and 7, which is another small binary tree.

Such a smaller tree is called a **subtree**. The one hanging from the left child is the **left subtree**. The one hanging from the right child is the **right subtree**.

![Root 1 in blue. The left subtree 2, 4, 5 is shaded grey and the right subtree 3, 6, 7 is white](images/binary-tree-introduction/03-core-idea-b189cf82.png)

*Node 1 plus its left subtree plus its right subtree make the whole tree.*

> 💡 **A binary tree is either empty, or a root node with a left subtree and a right subtree that are binary trees too.**

Why does this matter? Every subtree has the same shape as the whole tree. So a question about the tree can be answered by asking the same question about the left subtree and the right subtree. Then you join the two answers at the root.

For example, the number of nodes is 1 for the root plus the count on the left plus the count on the right. That gives 1 + 3 + 3 = 7. This is why almost every tree solution is a short recursive function.

The empty tree is where this recursion stops. It has 0 nodes and needs no more work.

## 3. Tree Terminology

Tree questions use a small set of words again and again. Here they are on our 7 node tree.

![Tree with root 1 in blue, internal nodes 2 and 3 in grey and leaves 4, 5, 6 and 7 in white](images/binary-tree-introduction/04-terms-85121c96.png)

*1 is the root. 2 and 3 are internal nodes and 4 to 7 are leaves.*

### Family Words

- **Root**: the top node. It has no parent. Here it is 1, and a tree has exactly one root.
- **Edge**: the link from a parent to a child. Our 7 nodes have 6 edges because every node except the root has one edge coming down into it.
- **Parent** and **child**: 2 is the parent of 4 and 5. In turn 4 and 5 are the children of 2.
- **Siblings**: nodes with the same parent. 4 and 5 are siblings. 5 and 6 are not, because their parents are different.
- **Leaf**: a node with no children. Here 4, 5, 6 and 7 are leaves.
- **Internal node**: a node with at least one child. 2 and 3 are internal nodes. The root 1 also has children, but we usually just call it the root.
- **Ancestor** and **descendant**: the ancestors of 5 are the nodes on its path up to the root. They are 2 and 1. So 5 is a descendant of both 2 and 1.
- **Subtree**: a node together with all its descendants. The subtree of 3 holds 3, 6 and 7.

### Depth Height and Level

These words measure position, and students often mix them up. So we use a tree with an uneven shape. A has children B and C. B has children D and E. C has only one child, F.

- **Depth** of a node: the number of edges on the path from the root down to it. The root has depth 0. D has depth 2 because the path A → B → D has 2 edges.
- **Height** of a node: the number of edges on the longest path from it down to a leaf. A leaf has height 0. B has height 1 and A has height 2.
- **Level**: all nodes with the same depth. Level 0 is A. Level 1 is B and C. Level 2 is D, E and F.
- **Height of the tree**: the height of its root. This tree has height 2.

![Tree A with children B and C. B has children D and E and C has one child F. Each node shows its depth and its height](images/binary-tree-introduction/05-depth-height-cef7e44d.png)

*Depth grows as you go down. Height grows as you go up.*

| Node | Kind | Depth | Height |
|---|---|---|---|
| A | root | 0 | 2 |
| B | internal | 1 | 1 |
| C | internal | 1 | 1 |
| D | leaf | 2 | 0 |
| E | leaf | 2 | 0 |
| F | leaf | 2 | 0 |

> **Note:** Some books and LeetCode count height in nodes instead of edges. Then a single leaf has height 1 and this tree has height 3. Always check which one the question uses.

## 4. Node Structure

In code a node is a small object with three fields. `val` holds the data. `left` and `right` hold links to the two children.

A missing child is stored as `null` (`nullptr` in C++, `None` in Python and `nil` in Go). A leaf has both of its links set to null.

![Node 2 has a left link to node 4 and a right link to node 5. Node 4 has both links set to null](images/binary-tree-introduction/06-node-links-85854fda.png)

*Each node stores a value and two links. A leaf has both links null.*

We only keep a pointer to the root. Every other node is reached by following `left` and `right` links from there.

The program below builds our 7 node tree by hand. Then it reads a few nodes by following links.

**cpp**

```cpp
#include <iostream>
using namespace std;

struct TreeNode {
    int val;
    TreeNode* left;
    TreeNode* right;

    TreeNode(int x) : val(x), left(nullptr), right(nullptr) {}
};

int main() {
    TreeNode* root = new TreeNode(1);
    root->left = new TreeNode(2);
    root->right = new TreeNode(3);
    root->left->left = new TreeNode(4);
    root->left->right = new TreeNode(5);
    root->right->left = new TreeNode(6);
    root->right->right = new TreeNode(7);

    cout << root->val << endl;
    cout << root->left->val << endl;
    cout << root->right->right->val << endl;
    cout << (root->left->left->left == nullptr ? "null" : "not null") << endl;
    return 0;
}

```

**java**

```java
public class Main {
    public static void main(String[] args) {
        TreeNode root = new TreeNode(1);
        root.left = new TreeNode(2);
        root.right = new TreeNode(3);
        root.left.left = new TreeNode(4);
        root.left.right = new TreeNode(5);
        root.right.left = new TreeNode(6);
        root.right.right = new TreeNode(7);

        System.out.println(root.val);
        System.out.println(root.left.val);
        System.out.println(root.right.right.val);
        System.out.println(root.left.left.left == null ? "null" : "not null");
    }
}

class TreeNode {
    int val;
    TreeNode left;
    TreeNode right;

    TreeNode(int x) {
        val = x;
        left = null;
        right = null;
    }
}

```

**python**

```python
class TreeNode:
    def __init__(self, x):
        self.val = x
        self.left = None
        self.right = None


if __name__ == "__main__":
    root = TreeNode(1)
    root.left = TreeNode(2)
    root.right = TreeNode(3)
    root.left.left = TreeNode(4)
    root.left.right = TreeNode(5)
    root.right.left = TreeNode(6)
    root.right.right = TreeNode(7)

    print(root.val)
    print(root.left.val)
    print(root.right.right.val)
    print("null" if root.left.left.left is None else "not null")

```

**csharp**

```csharp
using System;

class TreeNode
{
    public int val;
    public TreeNode left;
    public TreeNode right;

    public TreeNode(int x)
    {
        val = x;
        left = null;
        right = null;
    }
}

class Program
{
    static void Main()
    {
        TreeNode root = new TreeNode(1);
        root.left = new TreeNode(2);
        root.right = new TreeNode(3);
        root.left.left = new TreeNode(4);
        root.left.right = new TreeNode(5);
        root.right.left = new TreeNode(6);
        root.right.right = new TreeNode(7);

        Console.WriteLine(root.val);
        Console.WriteLine(root.left.val);
        Console.WriteLine(root.right.right.val);
        Console.WriteLine(root.left.left.left == null ? "null" : "not null");
    }
}

```

**go**

```go
package main

import "fmt"

type TreeNode struct {
	Val   int
	Left  *TreeNode
	Right *TreeNode
}

func newNode(x int) *TreeNode {
	return &TreeNode{Val: x}
}

func main() {
	root := newNode(1)
	root.Left = newNode(2)
	root.Right = newNode(3)
	root.Left.Left = newNode(4)
	root.Left.Right = newNode(5)
	root.Right.Left = newNode(6)
	root.Right.Right = newNode(7)

	fmt.Println(root.Val)
	fmt.Println(root.Left.Val)
	fmt.Println(root.Right.Right.Val)
	if root.Left.Left.Left == nil {
		fmt.Println("null")
	} else {
		fmt.Println("not null")
	}
}

```

- The constructor sets `val` and makes both links null. So every new node starts life as a leaf.
- Setting `root.left.left` goes left from 1 to reach 2. Then it hangs a new node 4 as the left child of 2.
- `root.right.right.val` follows two right links and prints 7.
- The last line looks at the left link of leaf 4 and prints `null`.
- Go names the fields `Val`, `Left` and `Right`. Its `newNode` function does the job of a constructor.

## 5. Types of Binary Trees

Many problems promise a certain shape of tree. Each shape has a name. Knowing the names helps you read the question and pick the right approach.

### Full Binary Tree

Every node has either 0 or 2 children. No node has exactly one child.

### Complete Binary Tree

Every level is completely filled except maybe the last one. The last level is filled from the left with no gaps. Heaps are always complete trees.

![Left tree: 1 with children 2 and 3 where 3 has children 6 and 7. Right tree: 1 with children 2 and 3 where 2 has only a left child 4](images/binary-tree-introduction/07-full-vs-complete-d2c35692.png)

*Full is about how many children a node has. Complete is about filling levels from the left.*

In the left tree every node has 0 or 2 children, so it is full. It is not complete. Its last level has a gap on the left under node 2.

In the right tree node 2 has only one child, so it is not full. It is complete because the only node on the last level sits at the far left.

### Perfect Binary Tree

Every internal node has 2 children and all leaves are on the same level. Our 7 node tree from the Introduction is perfect. A perfect tree is always both full and complete.

### Balanced Binary Tree

At every node the heights of the left and right subtrees differ by at most 1. A balanced tree with n nodes has height O(log n). That keeps every path from the root to a leaf short.

### Skewed Tree

A **skewed** or **degenerate** tree is one where every internal node has exactly one child. The tree turns into a chain and behaves like a linked list. Its height is n − 1, which is the worst case.

![Skewed tree where 1, 2 and 3 each have only a right child and a null left link. Node 4 at the bottom is the only leaf](images/binary-tree-introduction/08-skewed-47438a07.png)

*4 nodes in a skewed tree give height 3, just like a chain.*

### Binary Search Tree

A **binary search tree** (BST) adds an order rule. Every value in the left subtree is smaller than the node. Every value in the right subtree is larger.

A plain binary tree has no such rule. To find a value in it you may have to check every node.

| Type | Rule | Our 7 node tree |
|---|---|---|
| Full | every node has 0 or 2 children | yes |
| Complete | levels filled, last one from the left | yes |
| Perfect | full and all leaves on one level | yes |
| Balanced | subtree heights differ by ≤ 1 at every node | yes |
| Skewed | every internal node has one child | no |
| BST | left smaller, right larger | no, 2 is left of 1 |

> 💡 **A plain binary tree has no order rule.** Only a binary search tree keeps smaller values on the left and larger values on the right. Never assume it unless the question says so.

## 6. Tree Traversals

A **traversal** visits every node exactly once in a fixed order. An array has one natural order from left to right. A tree has several orders, and each one suits different problems.

### Depth First Search

**Depth first search** (DFS) goes as deep as it can down one branch before it comes back and tries the next. On a tree it is written with recursion.

At each node there are three jobs. Visit the node, walk its left subtree and walk its right subtree. The order of these three jobs gives the three DFS traversals.

- **Preorder** (root, left, right): visit the node first. Order: 1 2 4 5 3 6 7.
- **Inorder** (left, root, right): visit the node between its two subtrees. Order: 4 2 5 1 6 3 7.
- **Postorder** (left, right, root): visit the node last, after both subtrees. Order: 4 5 2 6 7 3 1.

![The 7 node tree with its preorder 1 2 4 5 3 6 7, inorder 4 2 5 1 6 3 7 and postorder 4 5 2 6 7 3 1](images/binary-tree-introduction/09-dfs-orders-a1a994fb.png)

*One tree and three DFS orders.*

The name tells you where the root goes. *Pre* means before its subtrees, *in* means between them and *post* means after them.

Preorder is handy for copying a tree because a parent is made before its children. Postorder suits deleting a tree or finding heights because the children must be done first. Inorder of a BST gives the values in sorted order.

### Breadth First Search

**Breadth first search** (BFS) visits the tree level by level. It goes from top to bottom and from left to right inside each level. On a tree this is called **level order** traversal. For our tree it gives 1 2 3 4 5 6 7.

BFS uses a **queue**. A queue is first in first out (FIFO). Items leave from the front in the same order they joined at the back.

Take a node from the front, visit it and add its children to the back. All children of one level join the queue before any child of the next level. So the levels come out in order.

> **Note:** Level order needs a queue. If you use a stack by mistake, the newest node comes out first and you get a depth first order instead.

## 7. Step by Step Example

Let us trace two traversals by hand on our 7 node tree. First inorder with recursion, then level order with a queue.

### Inorder Dry Run

The rule at every node is the same. Finish the whole left subtree. Then visit the node. Then do the right subtree. A call on null returns at once.

| Step | Call on | What happens | Output so far |
|---|---|---|---|
| 1 | 1 | go left to 2 | none yet |
| 2 | 2 | go left to 4 | none yet |
| 3 | 4 | left is null, visit 4, right is null | 4 |
| 4 | 2 | left done, visit 2, go right to 5 | 4 2 |
| 5 | 5 | left is null, visit 5, right is null | 4 2 5 |
| 6 | 1 | left done, visit 1, go right to 3 | 4 2 5 1 |
| 7 | 3 | go left to 6 | 4 2 5 1 |
| 8 | 6 | left is null, visit 6, right is null | 4 2 5 1 6 |
| 9 | 3 | left done, visit 3, go right to 7 | 4 2 5 1 6 3 |
| 10 | 7 | left is null, visit 7, right is null | 4 2 5 1 6 3 7 |

After step 5 the whole left subtree of 1 is done and the output is 4 2 5. Only now does the call on 1 visit 1 itself.

![Nodes 2, 4 and 5 are grey because they are done. Root 1 is blue because it is visited next. Nodes 3, 6 and 7 are white because they are not reached yet](images/binary-tree-introduction/10-inorder-midway-335de85f.png)

*The left subtree gives 4 2 5. Next the root 1 is visited.*

The right subtree follows the same pattern and adds 6 3 7. The final inorder is **4 2 5 1 6 3 7**.

### Level Order Dry Run

Start with only the root in the queue. In each step take the front node out and print it. Then add its children that exist to the back, left child first.

| Step | Queue before | Take out | Add to back | Output so far |
|---|---|---|---|---|
| 1 | 1 | 1 | 2, 3 | 1 |
| 2 | 2, 3 | 2 | 4, 5 | 1 2 |
| 3 | 3, 4, 5 | 3 | 6, 7 | 1 2 3 |
| 4 | 4, 5, 6, 7 | 4 | none | 1 2 3 4 |
| 5 | 5, 6, 7 | 5 | none | 1 2 3 4 5 |
| 6 | 6, 7 | 6 | none | 1 2 3 4 5 6 |
| 7 | 7 | 7 | none | 1 2 3 4 5 6 7 |

![Nodes 1 and 2 are grey because they are printed. Nodes 3, 4 and 5 are blue because they wait in the queue. Nodes 6 and 7 are white because they are not reached yet](images/binary-tree-introduction/11-bfs-queue-68af037b.png)

*After step 2 the output is 1 2 and the queue holds 3, 4 and 5.*

After step 7 the queue is empty, so we stop. The level order is **1 2 3 4 5 6 7**. Each node joined the queue once and left it once.

## 8. Important Properties and Formulas

These formulas come up in interviews and in complexity proofs. Here h is the height in edges and n is the number of nodes. The last column checks each one on our 7 node tree, where n = 7 and h = 2.

| Property | Formula | Our tree |
|---|---|---|
| Most nodes on level l | 2ˡ | level 2 holds 4 |
| Most nodes for height h | 2ʰ⁺¹ − 1 | 2³ − 1 = 7 |
| Least height for n nodes | ⌊log₂ n⌋ | ⌊log₂ 7⌋ = 2 |
| Most height for n nodes | n − 1 | 6, as a skewed chain |
| Number of edges | n − 1 | 6 |
| Leaves in a full tree | internal nodes + 1 | 4 = 3 + 1 |
| Height of a perfect tree | log₂(n + 1) − 1 | log₂ 8 − 1 = 2 |

Why is the most 2ʰ⁺¹ − 1? Each level can hold twice as many nodes as the one above it. So the levels hold 1, 2, 4 and so on up to 2ʰ. Adding them up gives 2ʰ⁺¹ − 1.

The least height comes from the same idea turned around. To fit n nodes into as few levels as possible you fill every level, which gives about log₂ n levels.

### Storing a Complete Tree in an Array

A complete tree has no gaps, so it fits in an array with no links at all. Write the nodes in level order. Then for the node at index i:

- its left child is at index 2i + 1
- its right child is at index 2i + 2
- its parent is at index ⌊(i − 1) / 2⌋

![Array holding 1 to 7 at indices 0 to 6. Node 2 at index 1 has its children 4 and 5 at indices 3 and 4](images/binary-tree-introduction/12-array-index-b80b05ad.png)

*Node 2 sits at index 1. Its children sit at 2 × 1 + 1 = 3 and 2 × 1 + 2 = 4.*

Check the parent rule too. Node 5 is at index 4. Then ⌊(4 − 1) / 2⌋ = 1, which is node 2. Heaps store their trees in exactly this way.

## 9. Code Implementation

The program builds our 7 node tree and runs everything from this doc on it. `preorder`, `inorder` and `postorder` fill a list in the three DFS orders. `levelOrder` returns the BFS order. `height` returns the height in edges and `countNodes` returns the number of nodes.

C# uses PascalCase method names. Python uses snake_case names and calls the inorder list `ino` because `in` is a keyword there.

**cpp**

```cpp
#include <iostream>
#include <queue>
#include <string>
#include <vector>
using namespace std;

struct TreeNode {
    int val;
    TreeNode* left;
    TreeNode* right;

    TreeNode(int x) : val(x), left(nullptr), right(nullptr) {}
};

void preorder(TreeNode* root, vector<int>& out) {
    if (root == nullptr) return;
    out.push_back(root->val);
    preorder(root->left, out);
    preorder(root->right, out);
}

void inorder(TreeNode* root, vector<int>& out) {
    if (root == nullptr) return;
    inorder(root->left, out);
    out.push_back(root->val);
    inorder(root->right, out);
}

void postorder(TreeNode* root, vector<int>& out) {
    if (root == nullptr) return;
    postorder(root->left, out);
    postorder(root->right, out);
    out.push_back(root->val);
}

vector<int> levelOrder(TreeNode* root) {
    vector<int> out;
    if (root == nullptr) return out;
    queue<TreeNode*> q;
    q.push(root);
    while (!q.empty()) {
        TreeNode* node = q.front();
        q.pop();
        out.push_back(node->val);
        if (node->left != nullptr) q.push(node->left);
        if (node->right != nullptr) q.push(node->right);
    }
    return out;
}

int height(TreeNode* root) {
    if (root == nullptr) return -1;
    return 1 + max(height(root->left), height(root->right));
}

int countNodes(TreeNode* root) {
    if (root == nullptr) return 0;
    return 1 + countNodes(root->left) + countNodes(root->right);
}

void printList(const string& name, const vector<int>& values) {
    cout << name << ":";
    for (int v : values) cout << " " << v;
    cout << endl;
}

int main() {
    TreeNode* root = new TreeNode(1);
    root->left = new TreeNode(2);
    root->right = new TreeNode(3);
    root->left->left = new TreeNode(4);
    root->left->right = new TreeNode(5);
    root->right->left = new TreeNode(6);
    root->right->right = new TreeNode(7);

    vector<int> pre, in, post;
    preorder(root, pre);
    inorder(root, in);
    postorder(root, post);

    printList("Preorder", pre);
    printList("Inorder", in);
    printList("Postorder", post);
    printList("Level order", levelOrder(root));
    cout << "Height: " << height(root) << endl;
    cout << "Nodes: " << countNodes(root) << endl;
    return 0;
}

```

**java**

```java
import java.util.ArrayDeque;
import java.util.ArrayList;
import java.util.List;
import java.util.Queue;

public class Main {
    static void preorder(TreeNode root, List<Integer> out) {
        if (root == null) return;
        out.add(root.val);
        preorder(root.left, out);
        preorder(root.right, out);
    }

    static void inorder(TreeNode root, List<Integer> out) {
        if (root == null) return;
        inorder(root.left, out);
        out.add(root.val);
        inorder(root.right, out);
    }

    static void postorder(TreeNode root, List<Integer> out) {
        if (root == null) return;
        postorder(root.left, out);
        postorder(root.right, out);
        out.add(root.val);
    }

    static List<Integer> levelOrder(TreeNode root) {
        List<Integer> out = new ArrayList<>();
        if (root == null) return out;
        Queue<TreeNode> q = new ArrayDeque<>();
        q.add(root);
        while (!q.isEmpty()) {
            TreeNode node = q.poll();
            out.add(node.val);
            if (node.left != null) q.add(node.left);
            if (node.right != null) q.add(node.right);
        }
        return out;
    }

    static int height(TreeNode root) {
        if (root == null) return -1;
        return 1 + Math.max(height(root.left), height(root.right));
    }

    static int countNodes(TreeNode root) {
        if (root == null) return 0;
        return 1 + countNodes(root.left) + countNodes(root.right);
    }

    static void printList(String name, List<Integer> values) {
        StringBuilder sb = new StringBuilder(name + ":");
        for (int v : values) sb.append(" ").append(v);
        System.out.println(sb);
    }

    public static void main(String[] args) {
        TreeNode root = new TreeNode(1);
        root.left = new TreeNode(2);
        root.right = new TreeNode(3);
        root.left.left = new TreeNode(4);
        root.left.right = new TreeNode(5);
        root.right.left = new TreeNode(6);
        root.right.right = new TreeNode(7);

        List<Integer> pre = new ArrayList<>();
        List<Integer> in = new ArrayList<>();
        List<Integer> post = new ArrayList<>();
        preorder(root, pre);
        inorder(root, in);
        postorder(root, post);

        printList("Preorder", pre);
        printList("Inorder", in);
        printList("Postorder", post);
        printList("Level order", levelOrder(root));
        System.out.println("Height: " + height(root));
        System.out.println("Nodes: " + countNodes(root));
    }
}

class TreeNode {
    int val;
    TreeNode left;
    TreeNode right;

    TreeNode(int x) {
        val = x;
        left = null;
        right = null;
    }
}

```

**python**

```python
from collections import deque


class TreeNode:
    def __init__(self, x):
        self.val = x
        self.left = None
        self.right = None


def preorder(root, out):
    if root is None:
        return
    out.append(root.val)
    preorder(root.left, out)
    preorder(root.right, out)


def inorder(root, out):
    if root is None:
        return
    inorder(root.left, out)
    out.append(root.val)
    inorder(root.right, out)


def postorder(root, out):
    if root is None:
        return
    postorder(root.left, out)
    postorder(root.right, out)
    out.append(root.val)


def level_order(root):
    out = []
    if root is None:
        return out
    q = deque([root])
    while q:
        node = q.popleft()
        out.append(node.val)
        if node.left is not None:
            q.append(node.left)
        if node.right is not None:
            q.append(node.right)
    return out


def height(root):
    if root is None:
        return -1
    return 1 + max(height(root.left), height(root.right))


def count_nodes(root):
    if root is None:
        return 0
    return 1 + count_nodes(root.left) + count_nodes(root.right)


if __name__ == "__main__":
    root = TreeNode(1)
    root.left = TreeNode(2)
    root.right = TreeNode(3)
    root.left.left = TreeNode(4)
    root.left.right = TreeNode(5)
    root.right.left = TreeNode(6)
    root.right.right = TreeNode(7)

    pre, ino, post = [], [], []
    preorder(root, pre)
    inorder(root, ino)
    postorder(root, post)

    print("Preorder:", *pre)
    print("Inorder:", *ino)
    print("Postorder:", *post)
    print("Level order:", *level_order(root))
    print("Height:", height(root))
    print("Nodes:", count_nodes(root))

```

**csharp**

```csharp
using System;
using System.Collections.Generic;

class TreeNode
{
    public int val;
    public TreeNode left;
    public TreeNode right;

    public TreeNode(int x)
    {
        val = x;
        left = null;
        right = null;
    }
}

class Program
{
    static void Preorder(TreeNode root, List<int> output)
    {
        if (root == null) return;
        output.Add(root.val);
        Preorder(root.left, output);
        Preorder(root.right, output);
    }

    static void Inorder(TreeNode root, List<int> output)
    {
        if (root == null) return;
        Inorder(root.left, output);
        output.Add(root.val);
        Inorder(root.right, output);
    }

    static void Postorder(TreeNode root, List<int> output)
    {
        if (root == null) return;
        Postorder(root.left, output);
        Postorder(root.right, output);
        output.Add(root.val);
    }

    static List<int> LevelOrder(TreeNode root)
    {
        List<int> output = new List<int>();
        if (root == null) return output;
        Queue<TreeNode> q = new Queue<TreeNode>();
        q.Enqueue(root);
        while (q.Count > 0)
        {
            TreeNode node = q.Dequeue();
            output.Add(node.val);
            if (node.left != null) q.Enqueue(node.left);
            if (node.right != null) q.Enqueue(node.right);
        }
        return output;
    }

    static int Height(TreeNode root)
    {
        if (root == null) return -1;
        return 1 + Math.Max(Height(root.left), Height(root.right));
    }

    static int CountNodes(TreeNode root)
    {
        if (root == null) return 0;
        return 1 + CountNodes(root.left) + CountNodes(root.right);
    }

    static void PrintList(string name, List<int> values)
    {
        Console.WriteLine(name + ": " + string.Join(" ", values));
    }

    static void Main()
    {
        TreeNode root = new TreeNode(1);
        root.left = new TreeNode(2);
        root.right = new TreeNode(3);
        root.left.left = new TreeNode(4);
        root.left.right = new TreeNode(5);
        root.right.left = new TreeNode(6);
        root.right.right = new TreeNode(7);

        List<int> pre = new List<int>();
        List<int> ino = new List<int>();
        List<int> post = new List<int>();
        Preorder(root, pre);
        Inorder(root, ino);
        Postorder(root, post);

        PrintList("Preorder", pre);
        PrintList("Inorder", ino);
        PrintList("Postorder", post);
        PrintList("Level order", LevelOrder(root));
        Console.WriteLine("Height: " + Height(root));
        Console.WriteLine("Nodes: " + CountNodes(root));
    }
}

```

**go**

```go
package main

import (
	"fmt"
	"strings"
)

type TreeNode struct {
	Val   int
	Left  *TreeNode
	Right *TreeNode
}

func newNode(x int) *TreeNode {
	return &TreeNode{Val: x}
}

func preorder(root *TreeNode, out *[]int) {
	if root == nil {
		return
	}
	*out = append(*out, root.Val)
	preorder(root.Left, out)
	preorder(root.Right, out)
}

func inorder(root *TreeNode, out *[]int) {
	if root == nil {
		return
	}
	inorder(root.Left, out)
	*out = append(*out, root.Val)
	inorder(root.Right, out)
}

func postorder(root *TreeNode, out *[]int) {
	if root == nil {
		return
	}
	postorder(root.Left, out)
	postorder(root.Right, out)
	*out = append(*out, root.Val)
}

func levelOrder(root *TreeNode) []int {
	out := []int{}
	if root == nil {
		return out
	}
	q := []*TreeNode{root}
	for len(q) > 0 {
		node := q[0]
		q = q[1:]
		out = append(out, node.Val)
		if node.Left != nil {
			q = append(q, node.Left)
		}
		if node.Right != nil {
			q = append(q, node.Right)
		}
	}
	return out
}

func height(root *TreeNode) int {
	if root == nil {
		return -1
	}
	left := height(root.Left)
	right := height(root.Right)
	if left > right {
		return 1 + left
	}
	return 1 + right
}

func countNodes(root *TreeNode) int {
	if root == nil {
		return 0
	}
	return 1 + countNodes(root.Left) + countNodes(root.Right)
}

func printList(name string, values []int) {
	parts := make([]string, len(values))
	for i, v := range values {
		parts[i] = fmt.Sprint(v)
	}
	fmt.Println(name + ": " + strings.Join(parts, " "))
}

func main() {
	root := newNode(1)
	root.Left = newNode(2)
	root.Right = newNode(3)
	root.Left.Left = newNode(4)
	root.Left.Right = newNode(5)
	root.Right.Left = newNode(6)
	root.Right.Right = newNode(7)

	var pre, in, post []int
	preorder(root, &pre)
	inorder(root, &in)
	postorder(root, &post)

	printList("Preorder", pre)
	printList("Inorder", in)
	printList("Postorder", post)
	printList("Level order", levelOrder(root))
	fmt.Println("Height:", height(root))
	fmt.Println("Nodes:", countNodes(root))
}

```

- Every recursive function starts with the null check. An empty subtree adds nothing, so the recursion stops there.
- The three DFS functions have the same three lines. Only the place of the line that adds `root.val` changes.
- `levelOrder` puts the root in a queue. Each loop takes one node from the front, records it and adds its children to the back.
- `height` returns −1 for an empty tree. So a leaf gets 1 + max(−1, −1) = 0, which matches the edge count used in this doc.
- `countNodes` is the core idea in code. It returns 1 for the root plus the count of each subtree.
- The program prints the four orders exactly as in the dry runs. Then it prints height 2 and 7 nodes.

## 10. Time and Space Complexity

Here n is the number of nodes, h is the height and w is the number of nodes on the widest level.

| Operation | Time | Space | Why |
|---|---|---|---|
| Preorder, inorder or postorder | O(n) | O(h) | each node is visited once and the call stack is as deep as the tree |
| Level order | O(n) | O(w) | each node joins and leaves the queue once |
| Height or count of nodes | O(n) | O(h) | one visit per node |
| Search for a value | O(n) | O(h) | no order rule, so any node may hold it |
| Go from a parent to a child | O(1) | O(1) | follow one link |

Every traversal does a fixed amount of work per node. So the time is O(n) for all of them.

Recursion space depends on the shape. A balanced tree has h = O(log n), so the stack stays small. A skewed tree has h = n − 1, so the stack grows to O(n).

Level order space depends on the widest level. In a perfect tree about half of the nodes sit on the last level. So the queue can hold O(n) nodes.

## 11. Common Mistakes

These are the bugs beginners hit most often with binary trees.

- **Forgetting the null check.** Reading `root.left` when `root` is null crashes the program. Fix: make the null check the first line of every recursive function.
- **Mixing up the two height rules.** This doc counts edges, so our tree has height 2. LeetCode 104 counts nodes, so the same tree has depth 3. Fix: read the question. For a node count return 0 for null instead of −1.
- **Treating any binary tree as a BST.** Searching by going only left or only right skips nodes in a plain tree. Fix: search both subtrees unless the question promises a BST.
- **Mixing up the traversal orders.** Writing preorder when the question wants inorder gives a wrong answer. Fix: the name says where the root goes. Pre means first, in means middle and post means last.
- **Using a stack for level order.** A stack takes out the newest node first, so the levels come out mixed up. Fix: use a queue and add the left child before the right child.
- **Confusing full and complete.** They are two different rules. Fix: full is about the number of children. Complete is about filling each level from the left.

## 12. When To Use It

Look for these signals in the problem statement.

- The input is the `root` of a tree whose nodes have `left` and `right` links.
- The data is hierarchical. Each item has one parent and at most two children.
- The question asks about levels or paths from the root. Words like depth and height are a strong hint.
- The answer for a node can be built from the answers of its left and right subtrees.

![Decision: if the data has parent and child links with at most two children, use BFS when the answer depends on levels and DFS otherwise](images/binary-tree-introduction/13-when-to-use-776d6b1d.png)

*First check for parent and child links. Then pick BFS for levels and DFS for the rest.*

### Where Binary Trees Appear

- Compilers store an expression like (2 + 3) × 4 as an **expression tree**. Operators are internal nodes and numbers are leaves.
- **Heaps** are complete binary trees stored in arrays. They power priority queues and Dijkstra's shortest path algorithm.
- **Huffman coding** builds a binary tree that gives short codes to common characters. ZIP files and JPEG images use it.
- Many machine learning **decision trees** split each node in two with a yes or no test.

### Classic Problems

- Binary Tree Inorder Traversal, LeetCode 94 (DFS, the dry run above)
- Maximum Depth of Binary Tree, LeetCode 104 (height counted in nodes)
- Same Tree, LeetCode 100 (compare left and right subtrees)
- Invert Binary Tree, LeetCode 226 (swap the two children at every node)
- Binary Tree Level Order Traversal, LeetCode 102 (BFS with a queue)

## 13. Key Takeaways

- A binary tree is a set of nodes where each node has at most two children called left and right. The top node is the root and nodes with no children are leaves.
- Every subtree is a binary tree too. So most tree problems are solved by recursing on the left and right subtrees and joining the answers at the root.
- Depth counts edges up from a node to the root. Height counts edges down to its deepest leaf. Some questions count nodes instead.
- Preorder is root then left then right. Inorder is left then root then right. Postorder is left then right then root. Level order goes level by level with a queue.
- Every traversal takes O(n) time. Extra space is O(h) for DFS and O(w) for BFS.
- The height decides the speed. A balanced tree has height O(log n) and a skewed tree has height O(n).
- A plain binary tree has no order rule. Only a BST keeps smaller values on the left and larger values on the right.
