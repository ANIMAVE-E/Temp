# Introduction to BST / Ordered Set

> Understand how Binary Search Trees keep elements sorted and allow fast insert, delete, and search

Source: https://algorithmxlr8.io/dsa-topic/bst-ordered-set-introduction

🎬 Video lesson: [watch the animation](https://media.algorithmxlr8.io/dsa/bst-ordered-set-introduction-e8eae2db321257f852bd.mp4)

[![Video lesson](images/bst-ordered-set-introduction/video-poster.webp)](https://media.algorithmxlr8.io/dsa/bst-ordered-set-introduction-e8eae2db321257f852bd.mp4)

## Introduction

A **binary search tree (BST)** is a tree where every node keeps smaller values on its left and bigger values on its right. Because of this one rule the values always stay in sorted order.

Think of the number guessing game. Your friend picks a number from 1 to 12 and you guess 8. If they say "lower" you never think about 8 to 12 again. Every node of a BST asks you the same question and throws away one side.

An **ordered set** is a set that keeps its values sorted. C++ `std::set`, Java `TreeSet` and C# `SortedSet` are ordered sets, and inside each one is a balanced BST. Interviews need them whenever a question asks for the nearest bigger value or a sorted view of data that keeps changing.

By the end of this doc you will be able to build a BST by hand, search it, delete from it and know when to reach for a library ordered set.

![A BST with root 8. The left child is 3 with children 1 and 6. The right child is 12](images/bst-ordered-set-introduction/01-overview-20a31053.png)

*Everything left of 8 is smaller and everything right of 8 is bigger.*

## 1. The Problem It Solves

Say you keep a collection of numbers that keeps changing. You add numbers and remove numbers. You also often ask questions like "what is the smallest number that is at least 25?"

### Two Simple Choices

A **sorted array** answers that question fast. Binary search finds the spot in O(log n). But to add or remove a number in the middle you must shift every number after it. That costs O(n) each time.

A **hash set** adds, removes and finds a value in O(1) on average. But it stores values in no useful order. To find the smallest value that is at least 25 it must look at every value. That is O(n).

| Task | Sorted array | Hash set | Balanced BST |
|---|---|---|---|
| Find a value | O(log n) | O(1) average | O(log n) |
| Add or remove | O(n) | O(1) average | O(log n) |
| Smallest value ≥ x | O(log n) | O(n) | O(log n) |
| All values in sorted order | O(n) | O(n log n), must sort | O(n) |

![A sorted array has fast search but slow adds. A hash set has fast adds but no order. A balanced BST is fast at both and stays sorted](images/bst-ordered-set-introduction/02-naive-189a0f02.png)

*Each simple choice is slow at something. A balanced BST is never slow.*

Each simple choice is fast at one job and slow at another. We want one structure that stays sorted and still adds and removes quickly.

## 2. The Core Idea

Store the values in a tree. Every node holds a value and two links called the **left child** and the **right child**. A missing child is `null`. The top node is the **root** and a node with no children is a **leaf**.

A **subtree** is a node together with everything below it. The left subtree of 8 in our tree is 3 with 1 and 6 under it.

> 💡 **BST rule: for every node, all values in its left subtree are smaller and all values in its right subtree are bigger.**

Why does this make search fast? Stand at the root 8 and look for 6. Since 6 < 8 the rule says 6 can only be on the left. The whole right side is thrown away with one comparison.

![Search for 6 goes from 8 to the left child 3 and then to its right child 6. Nodes 12 and 1 are skipped](images/bst-ordered-set-introduction/03-core-idea-0f0cfb57.png)

*Each comparison throws away one whole side of the tree.*

At 3 we compare again. 6 > 3, so we go right and find 6. This is binary search, but on a tree instead of an array.

### The Rule Covers the Whole Subtree

The rule is not only about a node and its two children. Look at the tree below. 9 is the right child of 3 and 9 > 3, so that pair looks fine.

But 9 also sits inside the left subtree of 8. Every value there must be smaller than 8. So this tree is not a BST.

![A tree with root 8, left child 3, right child 12. Node 3 has children 1 and 9. The 9 is marked wrong](images/bst-ordered-set-introduction/04-invalid-462f63a0.png)

*Checking only parent and child misses this broken tree.*

> **Note:** In this doc a BST stores each value once, like a set. Insert ignores a value that is already there. When you need repeated values use a **multiset**, shown in section 9.

## 3. Search and Insert

Both operations start at the root and walk down one path. At each node one comparison picks the side to go to.

### Search

- If the node is null, the value is not in the tree.
- If the node holds the target, we found it.
- If the target is smaller than the node, go left. Otherwise go right and repeat.

In the tree 8, 3, 12, 1, 6 a search for 6 visits 8, 3 and 6. A search for 5 visits 8, 3 and 6 and then tries the left child of 6. That child is null, so 5 is not there.

### Insert

Insert walks exactly like search. When it reaches a null, that empty spot is where the new value belongs. Put a new node there.

The new node is always added as a leaf. No other node moves. That is why insert can never break the BST rule.

> 💡 Search and insert both cost **O(h)**. Here h is the **height** of the tree, the number of levels on the longest path from the root down to a leaf.

## 4. Step by Step Example

Let us insert 8, 3, 12, 1, 6, 10, 7 in this order into an empty tree. Then we search for 6 and for 5.

### The First Five Values

8 goes into the empty tree and becomes the root. 3  8, so it becomes the right child of 8.

1 is smaller than 8 and smaller than 3. It becomes the left child of 3. 6 is smaller than 8 but bigger than 3. It becomes the right child of 3.

![After inserting 8, 3, 12, 1 and 6 the root is 8 with left child 3 and right child 12. Node 3 has children 1 and 6](images/bst-ordered-set-introduction/01-overview-20a31053.png)

*The tree after the first five inserts.*

### Insert 10

10 > 8, so go right to 12. 10 < 12, so go left. The left child of 12 is null. 10 becomes the left child of 12.

![Path 8 then 12 is highlighted. 10 is added as the left child of 12 and the right child of 12 is null](images/bst-ordered-set-introduction/05-insert-10-b6ad8d07.png)

*10 goes right at 8 and left at 12.*

### Insert 7

7  3, so go right to 6. 7 > 6, so go right again. That spot is null. 7 becomes the right child of 6.

![Path 8, 3, 6 is highlighted. 7 is added as the right child of 6 and the left child of 6 is null](images/bst-ordered-set-introduction/06-insert-7-cd30c247.png)

*7 needs three comparisons and lands under 6.*

| Step | Insert | Comparisons on the way | Placed as |
|---|---|---|---|
| 1 | 8 | tree is empty | root |
| 2 | 3 | 3 < 8 | left child of 8 |
| 3 | 12 | 12 > 8 | right child of 8 |
| 4 | 1 | 1 < 8, 1 < 3 | left child of 3 |
| 5 | 6 | 6  3 | right child of 3 |
| 6 | 10 | 10 > 8, 10 < 12 | left child of 12 |
| 7 | 7 | 7  3, 7 > 6 | right child of 6 |

### Search 6 and 5

Search 6: 6  3 go right, 6 = 6 found. Only 3 nodes are visited.

Search 5: 5  3 go right, 5 < 6 go left. The left child of 6 is null, so 5 is not in the tree.

The final tree holds 7 values in 4 levels. No search in it ever looks at more than 4 nodes.

## 5. In-Order Traversal

A **traversal** visits every node of a tree once. An **in-order traversal** visits the left subtree first, then the node itself, then the right subtree. It follows this order at every node.

In a BST everything on the left is smaller and everything on the right is bigger. So in-order visits the values from smallest to largest. No sorting step is needed.

![The tree 8, 3, 12, 1, 6, 10, 7 with the visit order written in each node: 1 first, 3 second, 6 third, 7 fourth, 8 fifth, 10 sixth, 12 seventh](images/bst-ordered-set-introduction/07-inorder-f184893e.png)

*In-order visits 1, 3, 6, 7, 8, 10, 12.*

For our tree the walk starts at 8 but first goes all the way left to 1. It prints 1, 3, 6, 7, 8, 10, 12. Each node is visited once, so the walk takes O(n).

> 💡 **In-order traversal of a BST always gives the values in sorted order.** This is also the easiest test of a valid BST. Its in-order list must be strictly increasing.

Looping over a C++ `std::set` or a Java `TreeSet` does exactly this walk. That is why their values come out sorted.

## 6. Deletion

Deleting is the hardest operation. After we remove a node the rest of the tree must still follow the BST rule. First we find the node with a normal search. What we do next depends on how many children it has.

![Decision chart. No left child: return the right child. Left child but no right child: return the left child. Two children: copy the successor value and delete the successor](images/bst-ordered-set-introduction/08-delete-cases-132ab257.png)

*The number of children decides how a node is removed.*

- **No children.** The node is a leaf. Just remove it and its parent now points to null.
- **One child.** Link the parent straight to that child. The child and everything under it move up one level.
- **Two children.** We cannot just remove it because two subtrees would lose their parent. Copy the **in-order successor** into the node and then delete the successor.

The in-order successor of a node is the next bigger value in the tree. For a node with two children it is the smallest value in its right subtree. Go right once, then keep going left until there is no left child.

### Delete the Leaf 1

Start from the tree we built in section 4. 1 has no children. Remove it and set the left child of 3 to null.

![Node 1 under 3 is marked for removal. It has no children](images/bst-ordered-set-introduction/09-delete-leaf-e8958696.png)

*A leaf is removed by setting its parent link to null.*

### Delete 6 With One Child

6 has only one child, 7, on its right. Link 3 straight to 7. 7 was already in the right subtree of 3, so 7 > 3 and it is in a correct place.

![Node 6 under 3 is marked for removal. Its only child 7 moves up to become the right child of 3](images/bst-ordered-set-introduction/10-delete-one-child-701874cb.png)

*The single child 7 takes the place of 6.*

### Delete 8 With Two Children

Now the tree is 8 with 3 and 12 under it. 8 has two children. To find its successor go right to 12 and then left to 10. 10 has no left child, so 10 is the successor.

![Root 8 is marked for removal. The path goes right to 12 and then left to 10, which is the successor](images/bst-ordered-set-introduction/11-delete-two-children-be2aa487.png)

*The successor of 8 is the smallest value on its right side.*

Copy 10 into the root. Now 10 appears twice, so delete the old 10 from the right subtree. That old 10 is a leaf, so it is the easy case.

![The final tree has root 10 with left child 3 and right child 12. Node 3 has only a right child 7](images/bst-ordered-set-introduction/12-delete-result-ada0c3a6.png)

*After all three deletes the tree holds 3, 7, 10, 12.*

| Step | Delete | Case | What changes | In-order after |
|---|---|---|---|---|
| 1 | 1 | leaf | left child of 3 becomes null | 3, 6, 7, 8, 10, 12 |
| 2 | 6 | one child | right child of 3 becomes 7 | 3, 7, 8, 10, 12 |
| 3 | 8 | two children | root value becomes 10, old leaf 10 removed | 3, 7, 10, 12 |

> 💡 Why is the successor a safe replacement? It came from the right subtree, so it is bigger than every value on the left. It is the smallest value on the right, so it is smaller than everything left there. It also has no left child, so removing it is always the leaf case or the one child case.

> **Note:** The **in-order predecessor**, the biggest value in the left subtree, works just as well. Pick one and use it every time.

## 7. Why Balance Matters

Every operation walks one path from the root. So its cost depends on the height h of the tree and not directly on the number of values n.

A plain BST does nothing to keep itself short. Insert 1, 2, 3, 4, 5 in sorted order. Each new value is bigger than all the others, so it goes to the right of the last one.

![Inserting 1, 2, 3, 4, 5 in order makes a chain where each node has only a right child](images/bst-ordered-set-introduction/13-skewed-2aea042d.png)

*Sorted input turns a plain BST into a chain.*

This tree is **skewed**. It has 5 levels for 5 values and is really a linked list. Search, insert and delete all become O(n).

Insert the same values as 3, 2, 4, 1, 5 and the tree has only 3 levels.

![Inserting 3, 2, 4, 1, 5 gives root 3 with children 2 and 4. 1 is the left child of 2 and 5 is the right child of 4](images/bst-ordered-set-introduction/14-balanced-6bf25656.png)

*The same five values in a better order give only 3 levels.*

A tree is **balanced** when its height stays close to log₂ n. Then every operation is O(log n). With a million values that is about 20 levels instead of a million.

### Self-Balancing Trees

A **self-balancing BST** fixes its own shape after every insert and delete. It uses **rotations**. A rotation changes a few child links so that a tall side becomes shorter. The in-order order of the values does not change.

- **AVL tree.** At every node the heights of the left and right subtrees differ by at most 1. It is very tightly balanced, so lookups are slightly faster. A delete may need rotations at many levels on the way up.
- **Red-black tree.** Each node is coloured red or black. A few colour rules keep the longest path at most twice the shortest. An insert needs at most 2 rotations and a delete at most 3.

> 💡 C++ `std::set` and `std::map`, Java `TreeSet` and `TreeMap` and C# `SortedSet` are built on red-black trees. Use them and you get O(log n) without writing a single rotation.

The C++ standard only fixes the costs and not the tree type. Every major compiler still uses a red-black tree. In interviews you rarely code rotations by hand. You should know why they exist and that the library already does them.

## 8. Code Implementation

The program builds the tree from section 4 and runs every operation on it. It has these functions.

- `insert` adds a value and returns the root of the subtree.
- `search` returns the node that holds a value, or null.
- `deleteNode` removes a value and returns the new root of the subtree.
- `inorder` collects the values in sorted order.

C# uses PascalCase names such as `DeleteNode`. Python uses snake_case names such as `delete_node`.

**cpp**

```cpp
#include <iostream>
#include <vector>
using namespace std;

struct TreeNode {
    int val;
    TreeNode* left;
    TreeNode* right;
    TreeNode(int v) : val(v), left(nullptr), right(nullptr) {}
};

TreeNode* insert(TreeNode* root, int val) {
    if (root == nullptr) return new TreeNode(val);
    if (val < root->val) {
        root->left = insert(root->left, val);
    } else if (val > root->val) {
        root->right = insert(root->right, val);
    }
    return root;
}

TreeNode* search(TreeNode* root, int val) {
    if (root == nullptr || root->val == val) return root;
    if (val < root->val) return search(root->left, val);
    return search(root->right, val);
}

TreeNode* findMin(TreeNode* node) {
    while (node->left != nullptr) node = node->left;
    return node;
}

TreeNode* deleteNode(TreeNode* root, int key) {
    if (root == nullptr) return nullptr;
    if (key < root->val) {
        root->left = deleteNode(root->left, key);
    } else if (key > root->val) {
        root->right = deleteNode(root->right, key);
    } else {
        if (root->left == nullptr) {
            TreeNode* temp = root->right;
            delete root;
            return temp;
        }
        if (root->right == nullptr) {
            TreeNode* temp = root->left;
            delete root;
            return temp;
        }
        TreeNode* successor = findMin(root->right);
        root->val = successor->val;
        root->right = deleteNode(root->right, successor->val);
    }
    return root;
}

void inorder(TreeNode* root, vector<int>& result) {
    if (root == nullptr) return;
    inorder(root->left, result);
    result.push_back(root->val);
    inorder(root->right, result);
}

void printTree(const string& label, TreeNode* root) {
    vector<int> result;
    inorder(root, result);
    cout << label << ":";
    for (int x : result) cout << " " << x;
    cout << endl;
}

int main() {
    TreeNode* root = nullptr;
    vector<int> values = {8, 3, 12, 1, 6, 10, 7};
    for (int v : values) root = insert(root, v);
    printTree("inorder", root);
    cout << "search 6: " << (search(root, 6) != nullptr ? "found" : "not found") << endl;
    cout << "search 5: " << (search(root, 5) != nullptr ? "found" : "not found") << endl;
    root = deleteNode(root, 1);
    printTree("after deleting 1", root);
    root = deleteNode(root, 6);
    printTree("after deleting 6", root);
    root = deleteNode(root, 8);
    printTree("after deleting 8", root);
    return 0;
}
```

**java**

```java
import java.util.ArrayList;
import java.util.List;

public class Main {
    static class TreeNode {
        int val;
        TreeNode left;
        TreeNode right;

        TreeNode(int v) {
            val = v;
        }
    }

    static TreeNode insert(TreeNode root, int val) {
        if (root == null) return new TreeNode(val);
        if (val < root.val) {
            root.left = insert(root.left, val);
        } else if (val > root.val) {
            root.right = insert(root.right, val);
        }
        return root;
    }

    static TreeNode search(TreeNode root, int val) {
        if (root == null || root.val == val) return root;
        if (val < root.val) return search(root.left, val);
        return search(root.right, val);
    }

    static TreeNode findMin(TreeNode node) {
        while (node.left != null) node = node.left;
        return node;
    }

    static TreeNode deleteNode(TreeNode root, int key) {
        if (root == null) return null;
        if (key < root.val) {
            root.left = deleteNode(root.left, key);
        } else if (key > root.val) {
            root.right = deleteNode(root.right, key);
        } else {
            if (root.left == null) return root.right;
            if (root.right == null) return root.left;
            TreeNode successor = findMin(root.right);
            root.val = successor.val;
            root.right = deleteNode(root.right, successor.val);
        }
        return root;
    }

    static void inorder(TreeNode root, List<Integer> result) {
        if (root == null) return;
        inorder(root.left, result);
        result.add(root.val);
        inorder(root.right, result);
    }

    static void printTree(String label, TreeNode root) {
        List<Integer> result = new ArrayList<>();
        inorder(root, result);
        StringBuilder sb = new StringBuilder(label + ":");
        for (int x : result) sb.append(" ").append(x);
        System.out.println(sb);
    }

    public static void main(String[] args) {
        TreeNode root = null;
        int[] values = {8, 3, 12, 1, 6, 10, 7};
        for (int v : values) root = insert(root, v);
        printTree("inorder", root);
        System.out.println("search 6: " + (search(root, 6) != null ? "found" : "not found"));
        System.out.println("search 5: " + (search(root, 5) != null ? "found" : "not found"));
        root = deleteNode(root, 1);
        printTree("after deleting 1", root);
        root = deleteNode(root, 6);
        printTree("after deleting 6", root);
        root = deleteNode(root, 8);
        printTree("after deleting 8", root);
    }
}
```

**python**

```python
class TreeNode:
    def __init__(self, v):
        self.val = v
        self.left = None
        self.right = None


def insert(root, val):
    if root is None:
        return TreeNode(val)
    if val < root.val:
        root.left = insert(root.left, val)
    elif val > root.val:
        root.right = insert(root.right, val)
    return root


def search(root, val):
    if root is None or root.val == val:
        return root
    if val < root.val:
        return search(root.left, val)
    return search(root.right, val)


def find_min(node):
    while node.left is not None:
        node = node.left
    return node


def delete_node(root, key):
    if root is None:
        return None
    if key < root.val:
        root.left = delete_node(root.left, key)
    elif key > root.val:
        root.right = delete_node(root.right, key)
    else:
        if root.left is None:
            return root.right
        if root.right is None:
            return root.left
        successor = find_min(root.right)
        root.val = successor.val
        root.right = delete_node(root.right, successor.val)
    return root


def inorder(root, result):
    if root is None:
        return
    inorder(root.left, result)
    result.append(root.val)
    inorder(root.right, result)


def print_tree(label, root):
    result = []
    inorder(root, result)
    print(label + ": " + " ".join(str(x) for x in result))


if __name__ == "__main__":
    root = None
    for v in [8, 3, 12, 1, 6, 10, 7]:
        root = insert(root, v)
    print_tree("inorder", root)
    print("search 6: " + ("found" if search(root, 6) is not None else "not found"))
    print("search 5: " + ("found" if search(root, 5) is not None else "not found"))
    root = delete_node(root, 1)
    print_tree("after deleting 1", root)
    root = delete_node(root, 6)
    print_tree("after deleting 6", root)
    root = delete_node(root, 8)
    print_tree("after deleting 8", root)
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

    public TreeNode(int v)
    {
        val = v;
    }
}

class Program
{
    static TreeNode Insert(TreeNode root, int val)
    {
        if (root == null) return new TreeNode(val);
        if (val < root.val)
        {
            root.left = Insert(root.left, val);
        }
        else if (val > root.val)
        {
            root.right = Insert(root.right, val);
        }
        return root;
    }

    static TreeNode Search(TreeNode root, int val)
    {
        if (root == null || root.val == val) return root;
        if (val < root.val) return Search(root.left, val);
        return Search(root.right, val);
    }

    static TreeNode FindMin(TreeNode node)
    {
        while (node.left != null) node = node.left;
        return node;
    }

    static TreeNode DeleteNode(TreeNode root, int key)
    {
        if (root == null) return null;
        if (key < root.val)
        {
            root.left = DeleteNode(root.left, key);
        }
        else if (key > root.val)
        {
            root.right = DeleteNode(root.right, key);
        }
        else
        {
            if (root.left == null) return root.right;
            if (root.right == null) return root.left;
            TreeNode successor = FindMin(root.right);
            root.val = successor.val;
            root.right = DeleteNode(root.right, successor.val);
        }
        return root;
    }

    static void Inorder(TreeNode root, List<int> result)
    {
        if (root == null) return;
        Inorder(root.left, result);
        result.Add(root.val);
        Inorder(root.right, result);
    }

    static void PrintTree(string label, TreeNode root)
    {
        List<int> result = new List<int>();
        Inorder(root, result);
        Console.WriteLine(label + ": " + string.Join(" ", result));
    }

    static void Main()
    {
        TreeNode root = null;
        int[] values = { 8, 3, 12, 1, 6, 10, 7 };
        foreach (int v in values) root = Insert(root, v);
        PrintTree("inorder", root);
        Console.WriteLine("search 6: " + (Search(root, 6) != null ? "found" : "not found"));
        Console.WriteLine("search 5: " + (Search(root, 5) != null ? "found" : "not found"));
        root = DeleteNode(root, 1);
        PrintTree("after deleting 1", root);
        root = DeleteNode(root, 6);
        PrintTree("after deleting 6", root);
        root = DeleteNode(root, 8);
        PrintTree("after deleting 8", root);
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
	val   int
	left  *TreeNode
	right *TreeNode
}

func insert(root *TreeNode, val int) *TreeNode {
	if root == nil {
		return &TreeNode{val: val}
	}
	if val < root.val {
		root.left = insert(root.left, val)
	} else if val > root.val {
		root.right = insert(root.right, val)
	}
	return root
}

func search(root *TreeNode, val int) *TreeNode {
	if root == nil || root.val == val {
		return root
	}
	if val < root.val {
		return search(root.left, val)
	}
	return search(root.right, val)
}

func findMin(node *TreeNode) *TreeNode {
	for node.left != nil {
		node = node.left
	}
	return node
}

func deleteNode(root *TreeNode, key int) *TreeNode {
	if root == nil {
		return nil
	}
	if key < root.val {
		root.left = deleteNode(root.left, key)
	} else if key > root.val {
		root.right = deleteNode(root.right, key)
	} else {
		if root.left == nil {
			return root.right
		}
		if root.right == nil {
			return root.left
		}
		successor := findMin(root.right)
		root.val = successor.val
		root.right = deleteNode(root.right, successor.val)
	}
	return root
}

func inorder(root *TreeNode, result *[]int) {
	if root == nil {
		return
	}
	inorder(root.left, result)
	*result = append(*result, root.val)
	inorder(root.right, result)
}

func printTree(label string, root *TreeNode) {
	result := []int{}
	inorder(root, &result)
	parts := make([]string, len(result))
	for i, x := range result {
		parts[i] = fmt.Sprint(x)
	}
	fmt.Println(label + ": " + strings.Join(parts, " "))
}

func found(node *TreeNode) string {
	if node != nil {
		return "found"
	}
	return "not found"
}

func main() {
	var root *TreeNode
	for _, v := range []int{8, 3, 12, 1, 6, 10, 7} {
		root = insert(root, v)
	}
	printTree("inorder", root)
	fmt.Println("search 6: " + found(search(root, 6)))
	fmt.Println("search 5: " + found(search(root, 5)))
	root = deleteNode(root, 1)
	printTree("after deleting 1", root)
	root = deleteNode(root, 6)
	printTree("after deleting 6", root)
	root = deleteNode(root, 8)
	printTree("after deleting 8", root)
}
```

- `insert` returns the root of the subtree it worked on. The line `root.left = insert(root.left, val)` links the new node to its parent when the call returns.
- A value equal to `root.val` matches neither check in `insert`. So duplicates are ignored.
- In `deleteNode` the first two checks are the search. They send the call left or right until `key` equals `root.val`.
- If the found node has no left child we return its right child. This one line handles a leaf too, because its right child is null. The next check handles a node with only a left child.
- With two children `findMin(root.right)` walks left from the right child to the successor. Its value is copied up and `deleteNode(root.right, successor.val)` removes the old copy.
- C++ frees the removed node with `delete`. Java, Python, C# and Go free it on their own.
- `main` prints `1 3 6 7 8 10 12`, finds 6 and does not find 5. After deleting 1, 6 and 8 it prints `3 7 10 12`. These match the dry runs.

> **Note:** These functions are recursive, so each call chain uses O(h) stack space. On a skewed tree with a huge n that can overflow the stack. A loop based version avoids it.

## 9. Ordered Sets in Practice

In real code and in most interviews you do not write your own BST. You use the ordered set your language gives you. It is a balanced BST with every operation ready to call.

Two queries matter most. `lower_bound(x)` finds the smallest value that is at least x. `upper_bound(x)` finds the smallest value that is strictly bigger than x. A hash set cannot answer either one without a full scan.

| Language | Ordered set | Smallest value ≥ x | Smallest value > x |
|---|---|---|---|
| C++ | `std::set` | `lower_bound(x)` | `upper_bound(x)` |
| Java | `TreeSet` | `ceiling(x)` | `higher(x)` |
| C# | `SortedSet` | `GetViewBetween(x, max).Min` | `GetViewBetween(x + 1, max).Min` |
| Python | none built in | `bisect_left` on a sorted list | `bisect_right` on a sorted list |
| Go | none built in | `sort.SearchInts(s, x)` | `sort.SearchInts(s, x + 1)` |

### A Worked Example

Put 30, 10, 50, 20, 40 into a set. It stores them as 10, 20, 30, 40, 50.

- `lower_bound(25)` is 30. It is the smallest value that is at least 25.
- `upper_bound(30)` is 40. 30 itself does not count because it is not strictly bigger than 30.
- Looking for 20 finds it.
- After erasing 30 the set holds 4 values.

**cpp**

```cpp
#include <iostream>
#include <set>
using namespace std;

int main() {
    set<int> s = {30, 10, 50, 20, 40};
    cout << "sorted:";
    for (int x : s) cout << " " << x;
    cout << endl;
    cout << "lower_bound(25) = " << *s.lower_bound(25) << endl;
    cout << "upper_bound(30) = " << *s.upper_bound(30) << endl;
    cout << "contains 20: " << (s.find(20) != s.end() ? "yes" : "no") << endl;
    s.erase(30);
    cout << "after erasing 30, size = " << s.size() << endl;
    return 0;
}
```

**java**

```java
import java.util.TreeSet;

public class Main {
    public static void main(String[] args) {
        TreeSet<Integer> s = new TreeSet<>();
        for (int v : new int[]{30, 10, 50, 20, 40}) s.add(v);
        StringBuilder sb = new StringBuilder("sorted:");
        for (int x : s) sb.append(" ").append(x);
        System.out.println(sb);
        System.out.println("lower_bound(25) = " + s.ceiling(25));
        System.out.println("upper_bound(30) = " + s.higher(30));
        System.out.println("contains 20: " + (s.contains(20) ? "yes" : "no"));
        s.remove(30);
        System.out.println("after erasing 30, size = " + s.size());
    }
}
```

**python**

```python
from bisect import bisect_left, bisect_right, insort


def contains(s, x):
    i = bisect_left(s, x)
    return i < len(s) and s[i] == x


if __name__ == "__main__":
    s = []
    for v in [30, 10, 50, 20, 40]:
        insort(s, v)
    print("sorted: " + " ".join(str(x) for x in s))
    print("lower_bound(25) = " + str(s[bisect_left(s, 25)]))
    print("upper_bound(30) = " + str(s[bisect_right(s, 30)]))
    print("contains 20: " + ("yes" if contains(s, 20) else "no"))
    del s[bisect_left(s, 30)]
    print("after erasing 30, size = " + str(len(s)))
```

**csharp**

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static void Main()
    {
        SortedSet<int> s = new SortedSet<int> { 30, 10, 50, 20, 40 };
        Console.WriteLine("sorted: " + string.Join(" ", s));
        Console.WriteLine("lower_bound(25) = " + s.GetViewBetween(25, int.MaxValue).Min);
        Console.WriteLine("upper_bound(30) = " + s.GetViewBetween(31, int.MaxValue).Min);
        Console.WriteLine("contains 20: " + (s.Contains(20) ? "yes" : "no"));
        s.Remove(30);
        Console.WriteLine("after erasing 30, size = " + s.Count);
    }
}
```

**go**

```go
package main

import (
	"fmt"
	"sort"
)

func insertSorted(s []int, x int) []int {
	i := sort.SearchInts(s, x)
	if i < len(s) && s[i] == x {
		return s
	}
	s = append(s, 0)
	copy(s[i+1:], s[i:])
	s[i] = x
	return s
}

func contains(s []int, x int) bool {
	i := sort.SearchInts(s, x)
	return i < len(s) && s[i] == x
}

func main() {
	s := []int{}
	for _, v := range []int{30, 10, 50, 20, 40} {
		s = insertSorted(s, v)
	}
	fmt.Print("sorted:")
	for _, x := range s {
		fmt.Print(" ", x)
	}
	fmt.Println()
	fmt.Println("lower_bound(25) =", s[sort.SearchInts(s, 25)])
	fmt.Println("upper_bound(30) =", s[sort.SearchInts(s, 31)])
	if contains(s, 20) {
		fmt.Println("contains 20: yes")
	} else {
		fmt.Println("contains 20: no")
	}
	i := sort.SearchInts(s, 30)
	s = append(s[:i], s[i+1:]...)
	fmt.Println("after erasing 30, size =", len(s))
}
```

Python and Go have no tree based set in their standard library. So the demo uses a sorted list or slice with binary search. The answers are the same, but every insert or erase shifts elements and costs O(n). In Python the third party `sortedcontainers` package gives a much faster `SortedList`.

### Multiset for Repeated Values

A set keeps one copy of each value. Inserting 20 a second time does nothing. A **multiset** keeps every copy. C++ has `std::multiset`. In Java and C# the usual way is a sorted map from each value to its count.

Below we put 10, 20, 20, 20, 30, 40 in a multiset. 20 appears 3 times. After erasing one copy it appears 2 times.

**cpp**

```cpp
#include <iostream>
#include <set>
using namespace std;

int main() {
    multiset<int> ms = {10, 20, 20, 20, 30, 40};
    cout << "count of 20 = " << ms.count(20) << endl;
    ms.erase(ms.find(20));
    cout << "count of 20 after one erase = " << ms.count(20) << endl;
    cout << "sorted:";
    for (int x : ms) cout << " " << x;
    cout << endl;
    return 0;
}
```

**java**

```java
import java.util.Map;
import java.util.TreeMap;

public class Main {
    public static void main(String[] args) {
        TreeMap<Integer, Integer> ms = new TreeMap<>();
        for (int v : new int[]{10, 20, 20, 20, 30, 40}) ms.merge(v, 1, Integer::sum);
        System.out.println("count of 20 = " + ms.getOrDefault(20, 0));
        if (ms.merge(20, -1, Integer::sum) == 0) ms.remove(20);
        System.out.println("count of 20 after one erase = " + ms.getOrDefault(20, 0));
        StringBuilder sb = new StringBuilder("sorted:");
        for (Map.Entry<Integer, Integer> e : ms.entrySet()) {
            for (int i = 0; i < e.getValue(); i++) sb.append(" ").append(e.getKey());
        }
        System.out.println(sb);
    }
}
```

**python**

```python
from bisect import bisect_left, bisect_right, insort


if __name__ == "__main__":
    ms = []
    for v in [10, 20, 20, 20, 30, 40]:
        insort(ms, v)
    print("count of 20 = " + str(bisect_right(ms, 20) - bisect_left(ms, 20)))
    del ms[bisect_left(ms, 20)]
    print("count of 20 after one erase = " + str(bisect_right(ms, 20) - bisect_left(ms, 20)))
    print("sorted: " + " ".join(str(x) for x in ms))
```

**csharp**

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static void Main()
    {
        SortedDictionary<int, int> ms = new SortedDictionary<int, int>();
        foreach (int v in new int[] { 10, 20, 20, 20, 30, 40 })
        {
            ms[v] = ms.TryGetValue(v, out int c) ? c + 1 : 1;
        }
        Console.WriteLine("count of 20 = " + (ms.TryGetValue(20, out int before) ? before : 0));
        ms[20]--;
        if (ms[20] == 0) ms.Remove(20);
        Console.WriteLine("count of 20 after one erase = " + (ms.TryGetValue(20, out int after) ? after : 0));
        List<int> parts = new List<int>();
        foreach (KeyValuePair<int, int> e in ms)
        {
            for (int i = 0; i < e.Value; i++) parts.Add(e.Key);
        }
        Console.WriteLine("sorted: " + string.Join(" ", parts));
    }
}
```

**go**

```go
package main

import (
	"fmt"
	"sort"
)

func count(ms []int, x int) int {
	return sort.SearchInts(ms, x+1) - sort.SearchInts(ms, x)
}

func main() {
	ms := []int{}
	for _, v := range []int{10, 20, 20, 20, 30, 40} {
		i := sort.SearchInts(ms, v)
		ms = append(ms, 0)
		copy(ms[i+1:], ms[i:])
		ms[i] = v
	}
	fmt.Println("count of 20 =", count(ms, 20))
	i := sort.SearchInts(ms, 20)
	ms = append(ms[:i], ms[i+1:]...)
	fmt.Println("count of 20 after one erase =", count(ms, 20))
	fmt.Print("sorted:")
	for _, x := range ms {
		fmt.Print(" ", x)
	}
	fmt.Println()
}
```

> **Note:** In C++ `ms.erase(20)` removes every copy of 20. To remove just one copy write `ms.erase(ms.find(20))`.

### Kth Smallest With Subtree Sizes

A BST can also find the kth smallest value fast. Each node stores the **size** of its subtree, which is the number of nodes in it. Insert and delete update the sizes on their path.

At a node let `leftSize` be the size of its left subtree. If k ≤ leftSize the answer is on the left. If k = leftSize + 1 the answer is this node. Otherwise go right and look for the (k − leftSize − 1)th value there.

![The tree 8, 3, 12, 1, 6, 10, 7 with subtree sizes. The search for k = 3 goes from 8 to 3 to 6 and the answer is 6](images/bst-ordered-set-introduction/15-kth-smallest-47dfa978.png)

*Subtree sizes tell us which side holds the kth value.*

Take k = 3. At 8 the left size is 4 and 3 ≤ 4, so go left. At 3 the left size is 1 and 3 > 2, so go right with k = 3 − 1 − 1 = 1. At 6 the left size is 0 and k = 1, so the answer is **6**.

The in-order list 1, 3, 6, 7, 8, 10, 12 agrees, since its 3rd value is 6. A BST with sizes is called an **order statistic tree**. `std::set` cannot do this, but GCC has one in its policy based data structures with `find_by_order` and `order_of_key`.

## 10. Time and Space Complexity

Every operation except a full walk follows one path from the root. So it costs O(h). That is O(log n) on a balanced tree and O(n) on a skewed one.

| Operation | Time | Space | Why |
|---|---|---|---|
| Search | O(log n) balanced, O(n) skewed | O(h) recursive, O(1) loop | One comparison per level |
| Insert | O(log n) balanced, O(n) skewed | O(h) recursive, O(1) loop | Walk one path, add a leaf |
| Delete | O(log n) balanced, O(n) skewed | O(h) recursive | Find the node, then its successor |
| In-order traversal | O(n) | O(h) | Each node visited once |
| lower_bound and upper_bound | O(log n) in a library set | O(1) | One path down a balanced tree |
| Kth smallest with sizes | O(h) | O(1) | Sizes pick the side at each level |
| Storing the tree | none | O(n) | One node per value |

Delete walks down to the node and then on to its successor. Both are on one root to leaf path, so the total is still O(h).

The recursive functions keep one stack frame per level. That is O(log n) extra space on a balanced tree and O(n) on a skewed one.

A hash set is O(1) on average for find, add and remove. Pick it when order never matters. Pick an ordered set when you need sorted order or nearest values.

## 11. Common Mistakes

These are the bugs beginners hit most often with BSTs and ordered sets.

- **Checking only the children.** Testing `left.val < node.val < right.val` at each node misses a 9 hiding under 3 on the left of 8. Fix: pass a lower and upper limit down the tree, or check that the in-order list is strictly increasing.
- **Ignoring the returned subtree.** Calling `insert(root.left, val)` without assigning it to `root.left` loses the new node. Fix: always write `root.left = insert(root.left, val)` and the same for delete.
- **Unlinking a node with two children.** One whole subtree is lost. Fix: copy the in-order successor into the node and delete the successor.
- **Assuming a plain BST is O(log n).** Sorted input makes it a chain and every operation O(n). Fix: use a self-balancing tree or the library ordered set.
- **Mixing up lower_bound and upper_bound.** `lower_bound(30)` returns 30 but `upper_bound(30)` returns 40. Fix: lower means at least x and upper means strictly bigger than x.
- **Erasing by value in a C++ multiset.** `ms.erase(20)` removes every copy. Fix: write `ms.erase(ms.find(20))` to remove one copy.

## 12. When To Use It

Look for these signals in the problem statement.

- Values are added and removed while you keep asking questions about them.
- The question asks for the smallest value ≥ x or the biggest value ≤ x. Words like floor, ceiling, closest or next bigger are strong hints.
- You need the values in sorted order at any moment, even as they change.
- You need the kth smallest value or a count of values in a range from a changing collection.
- The input is already a BST. Then the BST rule lets you skip one side at every node.

![Decision chart. No need for order: use a hash set. Order needed but data never changes: use a sorted array with binary search. Order needed and data changes: use a balanced BST](images/bst-ordered-set-introduction/16-when-to-use-42b38bb0.png)

*Order plus changing data points to a balanced BST.*

### Classic Problems

- Search in a Binary Search Tree, LeetCode 700 (Easy)
- Validate Binary Search Tree, LeetCode 98 (Medium)
- Delete Node in a BST, LeetCode 450 (Medium)
- Kth Smallest Element in a BST, LeetCode 230 (Medium)
- Contains Duplicate III, LeetCode 220 (Hard, ordered set with lower_bound)

## 13. Key Takeaways

- A BST keeps every smaller value in the left subtree and every bigger value in the right subtree. The rule holds for the whole subtree, not just the children.
- Search and insert walk one path from the root. A new value is always added as a leaf.
- Delete has three cases. A leaf is removed, a single child moves up and a node with two children takes its in-order successor.
- In-order traversal of a BST gives the values in sorted order in O(n).
- Every operation costs O(h). Sorted input makes a plain BST a chain with O(n) cost, so real code uses a self-balancing tree.
- Library ordered sets such as `std::set` and `TreeSet` are balanced BSTs. Insert, delete and find run in O(log n). So do lower_bound and upper_bound.
- Pick an ordered set over a hash set when you need sorted order, nearest values or ranks.

## Related Problems

| # | Problem | Difficulty | Solution |
|---|---|---|---|
| 1 | [Trim a Binary Search Tree](https://leetcode.com/problems/trim-a-binary-search-tree/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Bst%20Ordered%20Set/trim-a-binary-search-tree.md) |
| 2 | [My Calendar I](https://leetcode.com/problems/my-calendar-i/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Bst%20Ordered%20Set/my-calendar-i.md) |
| 3 | [My Calendar II](https://leetcode.com/problems/my-calendar-ii/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Bst%20Ordered%20Set/my-calendar-ii.md) |
| 4 | [Stock Price Fluctuation](https://leetcode.com/problems/stock-price-fluctuation/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Bst%20Ordered%20Set/stock-price-fluctuation.md) |
