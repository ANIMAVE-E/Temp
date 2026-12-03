# Introduction to AVL Tree

*BST / Ordered Set › AVL Tree*

> Learn how AVL trees maintain a strict balance factor invariant using four rotation cases to guarantee logarithmic height at all times

Source: https://algorithmxlr8.io/dsa-topic/bst-ordered-set-avl-tree

🎬 Video lesson: [watch the animation](https://media.algorithmxlr8.io/dsa/bst-ordered-set-avl-tree-f865bd361d2e0d9b0543.mp4)

[![Video lesson](images/bst-ordered-set-avl-tree/video-poster.webp)](https://media.algorithmxlr8.io/dsa/bst-ordered-set-avl-tree-f865bd361d2e0d9b0543.mp4)

## Introduction

An **AVL tree** is a binary search tree that keeps itself balanced after every insert and delete. It is named after Adelson-Velsky and Landis, who described it in 1962.

Think of a waiter carrying a tray of glasses. The moment one side gets heavier, the waiter shifts a glass or two so the tray stays level. A small fix made early is much easier than catching a tray that has already tipped.

A plain BST can turn into a long chain when keys arrive in sorted order. Then a search costs O(n) instead of O(log n). An AVL tree never lets that happen. In an AVL tree every search, insert and delete stays **O(log n)**.

By the end of this doc you will be able to insert keys into an AVL tree by hand and in code, and fix any imbalance with the right rotation.

![The keys 1, 2, 3, 4 inserted into a plain BST form a chain of height 4. The same keys in an AVL tree have 2 at the root and height 3](images/bst-ordered-set-avl-tree/01-overview-30df04d6.png)

*The same four keys: a chain in a plain BST and a short tree in an AVL tree.*

> **Note:** This doc assumes you know plain BST insert and search. If not, read the BST introduction first.

## 1. The Problem It Solves

Insert the keys 1, 2, 3, 4 into a plain BST in this order. Each new key is bigger than all the keys before it. So it always goes to the right.

The tree becomes a chain with height 4. To find 4 you compare with 1, 2, 3 and then 4. That is 4 steps for 4 keys.

### The Naive Way

With n keys in sorted order the chain has height n. Search, insert and delete all walk the whole chain. Each one costs **O(n)**, the same as a linked list.

One fix is to rebuild the tree after every insert. You list the keys in sorted order and keep picking the middle key as the root. That gives a perfect shape. But it touches all n keys every time.

![Inserting into a chain walks every node, and rebuilding the whole tree also costs O(n) work for one insert](images/bst-ordered-set-avl-tree/02-naive-b6a8f5be.png)

*Both naive options cost O(n) for a single insert.*

### Why the Naive Way Is Slow

Walking a chain costs O(n) per operation. Rebuilding costs O(n) per insert, so n inserts cost O(n²). Neither is good enough when you have a million keys.

| Keys n | Chain height | Balanced height |
|---|---|---|
| 4 | 4 | 3 |
| 1,000 | 1,000 | 10 |
| 1,000,000 | 1,000,000 | 20 |

We want something in between. Keep the tree close to balanced all the time and pay only O(log n) to repair it after each change.

## 2. The Core Idea

For every node compare the heights of its left and right subtrees. The **height** of a subtree is the number of nodes on its longest downward path. Left height minus right height is called the **balance factor**.

An AVL tree has one rule. At every node the two heights differ by at most 1. So every balance factor must be −1, 0 or +1.

An insert changes heights only on the path from the new node up to the root. So we walk back up that path. If some node now has a balance factor of +2 or −2, we fix it on the spot with a **rotation**. A rotation is a small rearrangement of two or three nodes.

![Before: the chain 1, 2, 3 where node 1 has balance factor −2. After a left rotation at 1: node 2 is the root with 1 and 3 as children](images/bst-ordered-set-avl-tree/03-core-idea-20a36244.png)

*One left rotation turns the chain 1, 2, 3 into a balanced tree.*

Here we insert 1, 2, 3. Node 1 has nothing on its left and two nodes on its right. Its balance factor is 0 − 2 = −2. One left rotation lifts 2 to the top. The tree still holds 1, 2, 3 in order and its height drops from 3 to 2.

> 💡 **At every node the left and right heights differ by at most 1.** When an insert breaks this, a rotation on the way back up restores it.

Why is this enough? A rotation keeps the BST order because it only changes which node is the parent. It also makes the tall side one level shorter. One insert can push a balance factor only one step past the limit, to +2 or −2. So one rotation, or two for a bent path, always brings it back.

Since every node stays balanced, the whole tree stays short. The next section shows that its height is O(log n).

## 3. Height and Balance Factor

Each node stores its own `height`. A leaf has height 1 and an empty child (null) has height 0. A node's height is 1 plus the bigger height of its two children.

The **balance factor** of a node is `height(left) − height(right)`. A positive value means the left side is taller. A negative value means the right side is taller.

![Tree with root 20, left child 10 and right child 40 with children 30 and 50. Node 20 has height 3 and balance factor −1. Every other node has balance factor 0](images/bst-ordered-set-avl-tree/04-balance-factor-61f636ab.png)

*Each node keeps its height. The balance factor is left height minus right height.*

Node 40 has two leaves below it. Both have height 1, so 40 has height 2 and balance factor 0. Node 20 has 10 on the left with height 1 and 40 on the right with height 2. Its balance factor is 1 − 2 = −1, which is allowed.

Keeping the height inside the node makes the balance factor an O(1) lookup. Without it we would have to walk the whole subtree to measure it every time.

### Why the Height Stays Small

Ask the opposite question. What is the fewest number of nodes an AVL tree of height h can have? Call it N(h).

The thinnest such tree has a root, a subtree of height h − 1 on one side and a subtree of height h − 2 on the other. Both subtrees are as thin as possible too. So N(h) = N(h − 1) + N(h − 2) + 1.

| Height h | Fewest nodes N(h) |
|---|---|
| 1 | 1 |
| 2 | 2 |
| 3 | 4 |
| 4 | 7 |
| 5 | 12 |
| 6 | 20 |
| 7 | 33 |
| 8 | 54 |

These numbers grow like the Fibonacci numbers, which grow exponentially. So a tall AVL tree needs a huge number of nodes. Turned around, an AVL tree with n nodes has height at most about 1.44 × log₂ n. That is **O(log n)**.

For one million keys a perfect tree has height 20. An AVL tree has height at most 28, because N(29) is already more than one million. A plain BST can reach a height of 1,000,000.

> **Note:** Some books count height in edges, so a leaf has height 0 and null has −1. The balance factor comes out the same because both sides shift by 1. This doc counts nodes, like the code.

## 4. Rotations

A **rotation** lifts a child into its parent's place and moves the parent down one level. It changes only three links. Every key stays on the correct side of every other key.

### Right Rotation

Take an unbalanced node `z` whose left child is `y`. Let `x` be the left child of `y`. Let `T` be the right subtree of `y`, which may be empty. A **right rotation** at `z` makes `y` the new root of this part of the tree.

![Before: z has left child y and y has children x and T. After a right rotation: y is on top with x on the left and z on the right. T is now the left child of z](images/bst-ordered-set-avl-tree/05-right-rotation-fcc99e32.png)

*A right rotation lifts y. T moves from y to z.*

- `y` moves up and becomes the new root of the subtree.
- `z` becomes the right child of `y`. That is correct because z is bigger than y.
- `T` moves from `y.right` to `z.left`. Every key in T is bigger than y and smaller than z, so it fits exactly there.
- `x` and `z.right` do not move.
- The height of `z` is recomputed first and then the height of `y`. z is now a child of y, so y needs the new height of z.

Read the keys from left to right in both pictures. Both times x comes first and y comes second. Then come the keys in T, then z and last the right subtree of z. The order has not changed. That is why a rotation never breaks the BST rule.

### Left Rotation

A **left rotation** is the mirror image. Now `y` is the right child of `z` and `T` is the left subtree of `y`. `y` moves up and `z` becomes its left child. `T` moves from `y.left` to `z.right`.

Section 2 used a left rotation at 1 to turn the chain 1, 2, 3 into a tree with 2 at the top.

> 💡 **A rotation changes three links and keeps the sorted order.** Update the height of the old root first and the new root second.

## 5. The Four Rotation Cases

Let `z` be the first node on the way up whose balance factor is +2 or −2. Two questions decide the fix. Which side of z is too tall? And inside that side, which way did the new key go?

| Case | Balance of z | New key went | Fix |
|---|---|---|---|
| Left Left | +2 | left of z.left | rotate right at z |
| Right Right | −2 | right of z.right | rotate left at z |
| Left Right | +2 | right of z.left | rotate left at z.left, then right at z |
| Right Left | −2 | left of z.right | rotate right at z.right, then left at z |

The first word names the child of z that is too tall. The second word names the side of that child that got the new key.

### Straight Line Cases

In Left Left and Right Right the nodes z, y and x lie in a straight line. One rotation at z fixes it. Insert 3, 2, 1 and node 3 gets balance factor +2. A right rotation at 3 gives 2 at the top with 1 and 3 below it. Inserting 1, 2, 3 gives the mirror case from section 2.

### Zigzag Cases

In Left Right and Right Left the path bends. Insert 3, 1, 2. Node 3 has balance factor +2, but 2 went to the right of 1. A single right rotation at 3 would only bend the path the other way.

So we straighten it first. A left rotation at 1 turns the bend into the straight line 3, 2, 1. Now it is a plain Left Left case and a right rotation at 3 finishes the job.

![Three stages. Start: 3 with left child 1 and 1 with right child 2. After a left rotation at 1: 3 with left child 2 and 2 with left child 1. After a right rotation at 3: 2 with children 1 and 3](images/bst-ordered-set-avl-tree/06-left-right-3985b75d.png)

*Left Right: straighten the bend at the child, then rotate at the node.*

Right Left is the mirror. Insert 1, 3, 2. First rotate right at 3. Then rotate left at 1 and 2 ends up at the top.

### Picking the Case in Code

After an insert the code compares the new `key` with the child's key. If `bf > 1` and `key  node.left.key` it is Left Right. The right side works the same way with `node.right.key`.

> **Note:** Delete uses the same four rotations. There is no new key to compare, so pick the case from the balance factor of the taller child instead. A delete may also need rotations at several nodes on the way up.

## 6. Step by Step Example

Let us insert `10, 20, 30, 40, 50, 25` into an empty AVL tree. After each insert we walk back up and check the balance factor of every node on the path.

### Insert 10 and 20

10 becomes the root. 20 is bigger, so it goes to the right of 10. Node 10 now has balance factor 0 − 1 = −1. That is allowed.

### Insert 30

30 goes right of 10 and then right of 20. Walking up, node 20 has balance factor −1. Node 10 has height 0 on the left and height 2 on the right. Its balance factor is −2.

The new key went right of the right child. That is Right Right, so we rotate left at 10. Now 20 is the root with 10 and 30 below it.

![Before: chain 10, 20, 30 where node 10 has balance factor −2. After a left rotation at 10: 20 is the root with children 10 and 30](images/bst-ordered-set-avl-tree/07-insert-30-14fc8ee8.png)

*Insert 30: a Right Right case fixed by one left rotation at 10.*

### Insert 40

40 goes right of 20 and then right of 30. Node 30 gets balance factor −1. Node 20 gets 1 − 2 = −1. Both are allowed, so nothing rotates.

### Insert 50

50 passes 20, 30 and 40 and lands right of 40. Walking up, node 40 has balance factor −1. Node 30 has height 0 on the left and height 2 on the right. Its balance factor is −2 and it is the first node out of range.

![Tree 20 with left child 10 and right child 30. 30 has right child 40 and 40 has right child 50. Node 30 has balance factor −2](images/bst-ordered-set-avl-tree/08-insert-50-3ca55fcb.png)

*Insert 50: node 30 is out of range in a Right Right shape.*

50 went right of 40, which is the right child of 30. That is Right Right again. A left rotation at 30 lifts 40 up with 30 and 50 below it.

![After the rotation at 30: root 20 with left child 10 and right child 40, and 40 has children 30 and 50. Node 20 has balance factor −1](images/bst-ordered-set-avl-tree/04-balance-factor-61f636ab.png)

*After rotating at 30 every node is balanced again.*

Back at the root, 20 has 10 on the left with height 1 and 40 on the right with height 2. Its balance factor is −1, so the tree is fine.

### Insert 25

25 is bigger than 20 and smaller than 40. It is also smaller than 30. So it becomes the left child of 30.

Walking up, 30 gets balance factor +1 and 40 gets 2 − 1 = +1. Both are fine. At the root, 20 has height 1 on the left and height 3 on the right. Its balance factor is 1 − 3 = −2.

![Tree with root 20 at balance factor −2. 40 has balance factor +1 and its left child 30 has the new key 25 as its left child](images/bst-ordered-set-avl-tree/09-insert-25-d2756b30.png)

*Insert 25: node 20 is out of range and the path bends.*

The right side of 20 is too tall, but 25 went to the left of 40. The path bends. This is the Right Left case and it needs two rotations.

### Fix the Right Left Case

First rotate right at 40. Node 30 moves up and 40 becomes its right child. Node 30 had no right child, so `T` is null and 40 gets an empty left side.

![After a right rotation at 40: 20 has right child 30, 30 has children 25 and 40, and 40 has right child 50](images/bst-ordered-set-avl-tree/10-rl-step-1-6c0679c1.png)

*The first rotation turns the bend into a straight Right Right line.*

Now the path from 20 to 30 to 40 is a straight line to the right. Rotate left at 20. Node 30 becomes the root and 20 becomes its left child. Node 25 moves across to become the right child of 20.

![Final tree: root 30 with children 20 and 40. 20 has children 10 and 25. 40 has right child 50. Root height 3 and every balance factor between −1 and 1](images/bst-ordered-set-avl-tree/11-rl-step-2-1ba8ba8f.png)

*The final AVL tree has height 3 and every node is balanced.*

| Step | Insert | Out of range | Case | Rotation | Root after |
|---|---|---|---|---|---|
| 1 | 10 | none | none | none | 10 |
| 2 | 20 | none | none | none | 10 |
| 3 | 30 | 10 (bf −2) | Right Right | left at 10 | 20 |
| 4 | 40 | none | none | none | 20 |
| 5 | 50 | 30 (bf −2) | Right Right | left at 30 | 20 |
| 6 | 25 | 20 (bf −2) | Right Left | right at 40, then left at 20 | 30 |

The final tree holds six keys with height 3. Its preorder is 30 20 10 25 40 50 and its inorder is 10 20 25 30 40 50. The inorder is sorted. That shows the BST order survived every rotation.

A plain BST with the same inserts would have height 5. The keys 10, 20, 30, 40, 50 would form a chain.

## 7. Code Implementation

`insert` adds a key to the subtree rooted at `node` and returns the new root of that subtree. `rotateRight` and `rotateLeft` do the two rotations. `height` treats null as 0 and `balanceFactor` returns left height minus right height.

The `main` function inserts 10, 20, 30, 40, 50, 25 and prints the preorder, the inorder and the height of the tree.

C# uses PascalCase names. Python uses snake_case names. Python and C# call the inorder list `ino` because `in` is a keyword there. The Go version adds a small `maxInt` helper because older Go versions have no built in max for integers.

**cpp**

```cpp
#include <iostream>
#include <algorithm>
#include <vector>
using namespace std;

struct Node {
    int key, height;
    Node *left, *right;
    Node(int k) : key(k), height(1), left(nullptr), right(nullptr) {}
};

int height(Node* n) { return n ? n->height : 0; }

int balanceFactor(Node* n) { return n ? height(n->left) - height(n->right) : 0; }

Node* rotateRight(Node* z) {
    Node* y = z->left;
    Node* T = y->right;

    y->right = z;
    z->left = T;

    z->height = 1 + max(height(z->left), height(z->right));
    y->height = 1 + max(height(y->left), height(y->right));

    return y;
}

Node* rotateLeft(Node* z) {
    Node* y = z->right;
    Node* T = y->left;

    y->left = z;
    z->right = T;

    z->height = 1 + max(height(z->left), height(z->right));
    y->height = 1 + max(height(y->left), height(y->right));

    return y;
}

Node* insert(Node* node, int key) {
    if (!node) return new Node(key);
    if (key < node->key) node->left = insert(node->left, key);
    else if (key > node->key) node->right = insert(node->right, key);
    else return node;

    node->height = 1 + max(height(node->left), height(node->right));
    int bf = balanceFactor(node);

    if (bf > 1 && key < node->left->key) return rotateRight(node);
    if (bf < -1 && key > node->right->key) return rotateLeft(node);
    if (bf > 1 && key > node->left->key) {
        node->left = rotateLeft(node->left);
        return rotateRight(node);
    }
    if (bf < -1 && key < node->right->key) {
        node->right = rotateRight(node->right);
        return rotateLeft(node);
    }
    return node;
}

void preorder(Node* node, vector<int>& out) {
    if (!node) return;
    out.push_back(node->key);
    preorder(node->left, out);
    preorder(node->right, out);
}

void inorder(Node* node, vector<int>& out) {
    if (!node) return;
    inorder(node->left, out);
    out.push_back(node->key);
    inorder(node->right, out);
}

void printList(const string& label, const vector<int>& keys) {
    cout << label;
    for (size_t i = 0; i < keys.size(); i++) {
        if (i > 0) cout << " ";
        cout << keys[i];
    }
    cout << endl;
}

int main() {
    Node* root = nullptr;
    int keys[] = {10, 20, 30, 40, 50, 25};
    for (int key : keys) root = insert(root, key);

    vector<int> pre, in;
    preorder(root, pre);
    inorder(root, in);
    printList("Preorder: ", pre);
    printList("Inorder: ", in);
    cout << "Height: " << height(root) << endl;
    return 0;
}

```

**java**

```java
import java.util.ArrayList;
import java.util.List;

public class Main {
    static class Node {
        int key, height;
        Node left, right;

        Node(int k) {
            key = k;
            height = 1;
            left = null;
            right = null;
        }
    }

    static int height(Node n) {
        return n != null ? n.height : 0;
    }

    static int balanceFactor(Node n) {
        return n != null ? height(n.left) - height(n.right) : 0;
    }

    static Node rotateRight(Node z) {
        Node y = z.left;
        Node T = y.right;

        y.right = z;
        z.left = T;

        z.height = 1 + Math.max(height(z.left), height(z.right));
        y.height = 1 + Math.max(height(y.left), height(y.right));

        return y;
    }

    static Node rotateLeft(Node z) {
        Node y = z.right;
        Node T = y.left;

        y.left = z;
        z.right = T;

        z.height = 1 + Math.max(height(z.left), height(z.right));
        y.height = 1 + Math.max(height(y.left), height(y.right));

        return y;
    }

    static Node insert(Node node, int key) {
        if (node == null) return new Node(key);
        if (key < node.key) node.left = insert(node.left, key);
        else if (key > node.key) node.right = insert(node.right, key);
        else return node;

        node.height = 1 + Math.max(height(node.left), height(node.right));
        int bf = balanceFactor(node);

        if (bf > 1 && key < node.left.key) return rotateRight(node);
        if (bf < -1 && key > node.right.key) return rotateLeft(node);
        if (bf > 1 && key > node.left.key) {
            node.left = rotateLeft(node.left);
            return rotateRight(node);
        }
        if (bf < -1 && key < node.right.key) {
            node.right = rotateRight(node.right);
            return rotateLeft(node);
        }
        return node;
    }

    static void preorder(Node node, List<Integer> out) {
        if (node == null) return;
        out.add(node.key);
        preorder(node.left, out);
        preorder(node.right, out);
    }

    static void inorder(Node node, List<Integer> out) {
        if (node == null) return;
        inorder(node.left, out);
        out.add(node.key);
        inorder(node.right, out);
    }

    static void printList(String label, List<Integer> keys) {
        StringBuilder sb = new StringBuilder(label);
        for (int i = 0; i < keys.size(); i++) {
            if (i > 0) sb.append(" ");
            sb.append(keys.get(i));
        }
        System.out.println(sb);
    }

    public static void main(String[] args) {
        Node root = null;
        int[] keys = {10, 20, 30, 40, 50, 25};
        for (int key : keys) root = insert(root, key);

        List<Integer> pre = new ArrayList<>();
        List<Integer> in = new ArrayList<>();
        preorder(root, pre);
        inorder(root, in);
        printList("Preorder: ", pre);
        printList("Inorder: ", in);
        System.out.println("Height: " + height(root));
    }
}

```

**python**

```python
class Node:
    def __init__(self, k):
        self.key = k
        self.height = 1
        self.left = None
        self.right = None


def height(n):
    return n.height if n else 0


def balance_factor(n):
    return height(n.left) - height(n.right) if n else 0


def rotate_right(z):
    y = z.left
    t = y.right

    y.right = z
    z.left = t

    z.height = 1 + max(height(z.left), height(z.right))
    y.height = 1 + max(height(y.left), height(y.right))

    return y


def rotate_left(z):
    y = z.right
    t = y.left

    y.left = z
    z.right = t

    z.height = 1 + max(height(z.left), height(z.right))
    y.height = 1 + max(height(y.left), height(y.right))

    return y


def insert(node, key):
    if node is None:
        return Node(key)
    if key < node.key:
        node.left = insert(node.left, key)
    elif key > node.key:
        node.right = insert(node.right, key)
    else:
        return node

    node.height = 1 + max(height(node.left), height(node.right))
    bf = balance_factor(node)

    if bf > 1 and key < node.left.key:
        return rotate_right(node)
    if bf < -1 and key > node.right.key:
        return rotate_left(node)
    if bf > 1 and key > node.left.key:
        node.left = rotate_left(node.left)
        return rotate_right(node)
    if bf < -1 and key < node.right.key:
        node.right = rotate_right(node.right)
        return rotate_left(node)
    return node


def preorder(node, out):
    if node is None:
        return
    out.append(node.key)
    preorder(node.left, out)
    preorder(node.right, out)


def inorder(node, out):
    if node is None:
        return
    inorder(node.left, out)
    out.append(node.key)
    inorder(node.right, out)


if __name__ == "__main__":
    root = None
    for key in [10, 20, 30, 40, 50, 25]:
        root = insert(root, key)

    pre = []
    ino = []
    preorder(root, pre)
    inorder(root, ino)
    print("Preorder: " + " ".join(str(k) for k in pre))
    print("Inorder: " + " ".join(str(k) for k in ino))
    print("Height: " + str(height(root)))

```

**csharp**

```csharp
using System;
using System.Collections.Generic;

class Node
{
    public int Key, Height;
    public Node Left, Right;

    public Node(int k)
    {
        Key = k;
        Height = 1;
        Left = null;
        Right = null;
    }
}

class Program
{
    static int Height(Node n)
    {
        return n != null ? n.Height : 0;
    }

    static int BalanceFactor(Node n)
    {
        return n != null ? Height(n.Left) - Height(n.Right) : 0;
    }

    static Node RotateRight(Node z)
    {
        Node y = z.Left;
        Node T = y.Right;

        y.Right = z;
        z.Left = T;

        z.Height = 1 + Math.Max(Height(z.Left), Height(z.Right));
        y.Height = 1 + Math.Max(Height(y.Left), Height(y.Right));

        return y;
    }

    static Node RotateLeft(Node z)
    {
        Node y = z.Right;
        Node T = y.Left;

        y.Left = z;
        z.Right = T;

        z.Height = 1 + Math.Max(Height(z.Left), Height(z.Right));
        y.Height = 1 + Math.Max(Height(y.Left), Height(y.Right));

        return y;
    }

    static Node Insert(Node node, int key)
    {
        if (node == null) return new Node(key);
        if (key < node.Key) node.Left = Insert(node.Left, key);
        else if (key > node.Key) node.Right = Insert(node.Right, key);
        else return node;

        node.Height = 1 + Math.Max(Height(node.Left), Height(node.Right));
        int bf = BalanceFactor(node);

        if (bf > 1 && key < node.Left.Key) return RotateRight(node);
        if (bf < -1 && key > node.Right.Key) return RotateLeft(node);
        if (bf > 1 && key > node.Left.Key)
        {
            node.Left = RotateLeft(node.Left);
            return RotateRight(node);
        }
        if (bf < -1 && key < node.Right.Key)
        {
            node.Right = RotateRight(node.Right);
            return RotateLeft(node);
        }
        return node;
    }

    static void Preorder(Node node, List<int> output)
    {
        if (node == null) return;
        output.Add(node.Key);
        Preorder(node.Left, output);
        Preorder(node.Right, output);
    }

    static void Inorder(Node node, List<int> output)
    {
        if (node == null) return;
        Inorder(node.Left, output);
        output.Add(node.Key);
        Inorder(node.Right, output);
    }

    static void Main()
    {
        Node root = null;
        int[] keys = { 10, 20, 30, 40, 50, 25 };
        foreach (int key in keys) root = Insert(root, key);

        List<int> pre = new List<int>();
        List<int> ino = new List<int>();
        Preorder(root, pre);
        Inorder(root, ino);
        Console.WriteLine("Preorder: " + string.Join(" ", pre));
        Console.WriteLine("Inorder: " + string.Join(" ", ino));
        Console.WriteLine("Height: " + Height(root));
    }
}

```

**go**

```go
package main

import (
	"fmt"
	"strconv"
	"strings"
)

type Node struct {
	key, height int
	left, right *Node
}

func newNode(k int) *Node {
	return &Node{key: k, height: 1}
}

func maxInt(a, b int) int {
	if a > b {
		return a
	}
	return b
}

func height(n *Node) int {
	if n == nil {
		return 0
	}
	return n.height
}

func balanceFactor(n *Node) int {
	if n == nil {
		return 0
	}
	return height(n.left) - height(n.right)
}

func rotateRight(z *Node) *Node {
	y := z.left
	T := y.right

	y.right = z
	z.left = T

	z.height = 1 + maxInt(height(z.left), height(z.right))
	y.height = 1 + maxInt(height(y.left), height(y.right))

	return y
}

func rotateLeft(z *Node) *Node {
	y := z.right
	T := y.left

	y.left = z
	z.right = T

	z.height = 1 + maxInt(height(z.left), height(z.right))
	y.height = 1 + maxInt(height(y.left), height(y.right))

	return y
}

func insert(node *Node, key int) *Node {
	if node == nil {
		return newNode(key)
	}
	if key < node.key {
		node.left = insert(node.left, key)
	} else if key > node.key {
		node.right = insert(node.right, key)
	} else {
		return node
	}

	node.height = 1 + maxInt(height(node.left), height(node.right))
	bf := balanceFactor(node)

	if bf > 1 && key < node.left.key {
		return rotateRight(node)
	}
	if bf < -1 && key > node.right.key {
		return rotateLeft(node)
	}
	if bf > 1 && key > node.left.key {
		node.left = rotateLeft(node.left)
		return rotateRight(node)
	}
	if bf < -1 && key < node.right.key {
		node.right = rotateRight(node.right)
		return rotateLeft(node)
	}
	return node
}

func preorder(node *Node, out *[]int) {
	if node == nil {
		return
	}
	*out = append(*out, node.key)
	preorder(node.left, out)
	preorder(node.right, out)
}

func inorder(node *Node, out *[]int) {
	if node == nil {
		return
	}
	inorder(node.left, out)
	*out = append(*out, node.key)
	inorder(node.right, out)
}

func joinKeys(keys []int) string {
	parts := make([]string, len(keys))
	for i, k := range keys {
		parts[i] = strconv.Itoa(k)
	}
	return strings.Join(parts, " ")
}

func main() {
	var root *Node
	for _, key := range []int{10, 20, 30, 40, 50, 25} {
		root = insert(root, key)
	}

	pre := []int{}
	in := []int{}
	preorder(root, &pre)
	inorder(root, &in)
	fmt.Println("Preorder: " + joinKeys(pre))
	fmt.Println("Inorder: " + joinKeys(in))
	fmt.Println("Height: " + strconv.Itoa(height(root)))
}

```

- `insert` first does a normal BST insert by recursion. An equal key returns at once, so the tree never stores duplicates.
- On the way back up each call sets `node.height` to 1 plus the bigger child height. Only after that does it read the balance factor.
- `bf > 1` means the left side is two levels taller. Comparing `key` with `node.left.key` tells Left Left apart from Left Right.
- `bf < -1` means the right side is two levels taller. Comparing `key` with `node.right.key` tells Right Right apart from Right Left.
- Every call returns the new root of its subtree. The parent stores it with `node.left = insert(node.left, key)`. That is how a rotation lower down gets linked in.
- In `rotateRight` and `rotateLeft` the height of `z` is updated before `y`, because z is now below y.
- The program prints `Preorder: 30 20 10 25 40 50` and `Inorder: 10 20 25 30 40 50`. Then it prints `Height: 3`. This matches the dry run.

## 8. AVL Trees vs Red Black Trees

A **red black tree** is another self balancing BST. It colours each node red or black and allows a looser balance. The C++ `std::map` and `std::set` and the Java `TreeMap` and `TreeSet` are usually built on it.

| Point | AVL Tree | Red Black Tree |
|---|---|---|
| Balance rule | Heights differ by at most 1 | Red and black colour rules |
| Worst height | About 1.44 × log₂ n | About 2 × log₂ n |
| Lookups | A little faster | A little slower |
| Rotations per insert | At most 2 | At most 2 |
| Rotations per delete | Up to O(log n) | At most 3 |
| Typical use | Lookup heavy work | General library maps and sets |

Both give O(log n) for every operation. An AVL tree is shorter, so it wins when reads far outnumber writes. A red black tree does less repair work on delete. That is why most libraries choose it for general use.

## 9. Time and Space Complexity

The height is O(log n). Every operation walks one path from the root down and back up.

| Operation | Time | Space | Why |
|---|---|---|---|
| Search | O(log n) | O(1) | One root to leaf path with a loop |
| Insert | O(log n) | O(log n) | One path plus one fix, recursion stack |
| Delete | O(log n) | O(log n) | One path, up to O(log n) rotations |
| One rotation | O(1) | O(1) | Three links and two heights |
| Build from n keys | O(n log n) | O(n) | n inserts, one node per key |
| Plain BST worst case | O(n) | O(n) | Sorted keys make a chain |

An insert needs at most one fix, either a single rotation or one double rotation. After that fix the subtree is back to the height it had before the insert. So no node higher up can be out of range.

A delete can shorten a subtree after its fix. So the next ancestor may need a rotation too, up to O(log n) of them. Each one is O(1), so a delete is still O(log n).

The tree itself takes O(n) space: one node per key with a key, two links and a height. The recursive insert also uses O(log n) stack space.

## 10. Common Mistakes

These are the bugs beginners hit most often with AVL trees.

- **Not updating heights after a rotation.** The old root and the new root both change height. Fix: update the old root first because it is now a child of the new root.
- **Reading the balance factor before updating the height.** The stored height is stale, so you may miss an imbalance or rotate for nothing. Fix: set `node.height` first and then compute `bf`.
- **Using one rotation for a zigzag case.** In Left Right or Right Left a single rotation only bends the path the other way. Fix: rotate at the child first and then at the node. Test with 3, 1, 2 and with 1, 3, 2.
- **Forgetting to use the returned root.** After a rotation the subtree has a new top node. If the parent keeps its old pointer, part of the tree is lost. Fix: always write `node.left = insert(node.left, key)` and `root = insert(root, key)`.
- **Mixing up the sign of the balance factor.** This doc uses left minus right, so +2 means the left side is too tall. Fix: pick one convention and use it in every check.
- **Reading the height of a null child directly.** `node.left.height` crashes when the child is null. Fix: always go through a `height` helper that returns 0 for null.

## 11. When To Use It

Look for these signals in the problem statement.

- Keys must stay in **sorted order** while you keep inserting and deleting them.
- You need the **smallest** or **largest** key, or the nearest key above or below a value, with frequent updates.
- The keys may arrive in sorted or nearly sorted order. That would turn a plain BST into a chain.
- You must guarantee O(log n) per operation in the worst case and not just on average.
- Each node needs extra data, like the size of its subtree for finding the kth smallest key. A library set cannot store that, so you write your own balanced tree.

![Decision chart. If keys need not be sorted use a hash set or hash map. If they must be sorted use the library TreeMap or std::set when it is enough, otherwise write your own AVL tree](images/bst-ordered-set-avl-tree/12-when-to-use-6a723d64.png)

*Reach for the library first and write an AVL tree only when you need custom data.*

> **Note:** In most interviews you use the library ordered set instead of writing one. C++ has `std::set`, Java has `TreeSet` and C# has `SortedSet`. Python and Go have none in their standard library.

### Classic Problems

- Balance a Binary Search Tree, LeetCode 1382 (rebuild from the sorted inorder list)
- Convert Sorted Array to Binary Search Tree, LeetCode 108 (pick the middle key as the root)
- Count of Smaller Numbers After Self, LeetCode 315 (balanced BST with subtree sizes)
- Contains Duplicate III, LeetCode 220 (ordered set with nearest key lookups)
- Design an ordered set that supports insert, delete and search in O(log n)

## 12. Key Takeaways

- An AVL tree is a BST where the left and right subtree heights of every node differ by at most 1.
- Each node stores its height. The balance factor is height(left) − height(right) and must stay −1, 0 or +1.
- After an insert, walk back up and fix the first node with balance factor +2 or −2 using a rotation.
- Left Left and Right Right need one rotation. Left Right and Right Left need two: first at the child and then at the node.
- A rotation changes three links in O(1) and keeps the sorted inorder order.
- Because the height stays below about 1.44 × log₂ n, every search, insert and delete is O(log n).
- Use it when keys must stay sorted under many updates. In practice the library ordered set often does the job.

## Related Problems

| # | Problem | Difficulty | Solution |
|---|---|---|---|
| 1 | [Balance a Binary Search Tree](https://leetcode.com/problems/balance-a-binary-search-tree/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Bst%20Ordered%20Set/balance-a-binary-search-tree.md) |
| 2 | [Convert Sorted Array to Binary Search Tree](https://leetcode.com/problems/convert-sorted-array-to-binary-search-tree/) | Easy | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Bst%20Ordered%20Set/convert-sorted-array-to-binary-search-tree.md) |
