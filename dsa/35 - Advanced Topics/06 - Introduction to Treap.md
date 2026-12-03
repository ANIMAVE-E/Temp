# Introduction to Treap

*Advanced Topics › Treap*

> A randomized balanced search tree that is both a tree and a heap, and easy to code

Source: https://algorithmxlr8.io/dsa-topic/advanced-topics-treap

🎬 Video lesson: [watch the animation](https://media.algorithmxlr8.io/dsa/advanced-topics-treap-16d5d8c8ece10e695a25.mp4)

[![Video lesson](images/advanced-topics-treap/video-poster.webp)](https://media.algorithmxlr8.io/dsa/advanced-topics-treap-16d5d8c8ece10e695a25.mp4)

## Introduction

A **treap** is a binary search tree that keeps itself balanced with the help of random numbers. Its name joins two words: **tree** and **heap**.

Every node stores two numbers. The **key** is the value you search for. The **priority** is a random number the node gets when it is created.

Picture students lined up for a group photo on a staircase. Left to right they stand in roll number order. How high each one stands is decided by a lucky draw. Nobody can force a lopsided photo because the draw is random.

A plain search tree can collapse into a long chain and lose its speed. A treap avoids that with far less code than AVL or red black trees. It also gives you split and merge for free. That is why it is a favourite in contests and a common follow up question in interviews.

By the end of this doc you will be able to build a treap by hand and code one from scratch.

![Treap with root 40 priority 91, children 30 and 50, leaves 20 and 70](images/advanced-topics-treap/01-overview-d310c3f6.png)

*The treap used in this doc. Keys are sorted left to right and priorities drop as you go down.*

## 1. The Problem It Solves

A **binary search tree** (BST) is a tree where every key in the left subtree of a node is smaller than the node and every key in the right subtree is bigger. To search you start at the root and go left or right at each node.

The work of a search is the **height** of the tree. Height is the number of levels from the root down to the deepest leaf.

### The Naive Way

Insert the keys 1, 2, 3, 4, 5 in this order into a plain BST. Each new key is bigger than every key before it. So it always goes to the right of the last node.

![Plain BST after inserting 1 to 5 in order forms a chain leaning right](images/advanced-topics-treap/02-degenerate-609f6d65.png)

*Sorted input turns a plain BST into a chain of 5 levels.*

The result is a chain with 5 levels. To find 5 you visit all 5 nodes. With n sorted keys the height becomes n. Then search, insert and delete all cost O(n).

A balanced tree with 5 keys needs only 3 levels. With 1,000,000 keys a balanced tree has about 20 levels. The chain has 1,000,000.

### Why Fixing It Is Hard

We need the tree to stay balanced whatever order the keys arrive in. AVL trees and red black trees do this with strict rules. Their insert and delete code has many cases and is easy to get wrong in a contest or an interview.

> **Note:** The input order decides the shape of a plain BST. Sorted or nearly sorted data is very common in real life. That is exactly the case that breaks it.

## 2. The Core Idea

Give every node a random priority. Then arrange the tree so that two rules hold at the same time.

- **BST rule on keys:** keys in the left subtree are smaller and keys in the right subtree are bigger.
- **Heap rule on priorities:** a parent has a bigger priority than each of its children. This is called **max heap** order. So the biggest priority sits at the root.

![A treap node follows the BST rule on keys and the heap rule on priorities](images/advanced-topics-treap/04-two-rules-b640057e.png)

*Keys decide the left to right order. Priorities decide the top to bottom order.*

Why does this give balance? The root must be the node with the highest priority. Priorities are random. So the root is a random key from the set, just like a random pivot in quicksort.

Every key smaller than the root goes into its left subtree. Every bigger key goes into its right subtree. A random pivot usually lands somewhere near the middle. So both sides get a fair share of the keys, and the same thing happens again inside each subtree.

![Sorted keys 20 to 70 with priorities, key 40 with priority 91 marked as root](images/advanced-topics-treap/03-core-idea-e2abc9a7.png)

*Key 40 has the highest priority 91. It becomes the root and splits the keys into a left and a right group.*

Now the input order does not matter. Even if the keys arrive sorted, the shape depends only on the random priorities. The expected height is O(log n).

> 💡 Sort left to right by key and stack top to bottom by priority. Random priorities make the root a random pivot, and that keeps the tree balanced.

## 3. How It Works

We will use one example in the whole doc. Here are five keys with their priorities.

| Key | Priority |
|---|---|
| 20 | 12 |
| 30 | 63 |
| 40 | 91 |
| 50 | 78 |
| 70 | 35 |

In real code the priorities come from a random number generator. Here we fix them so you can check every step by hand.

### Only One Valid Shape

When all priorities are different there is exactly one treap for a given set of keys and priorities. You can build it from the top. The highest priority 91 belongs to key 40, so 40 must be the root.

Keys 20 and 30 are smaller than 40. They form the left subtree. Between them 30 has the higher priority 63, so 30 heads that side and 20 hangs on its left.

Keys 50 and 70 form the right subtree. 50 has priority 78 and 70 has priority 35. So 50 heads that side and 70 goes to its right. This is the tree you saw in the Introduction.

Check both rules on it. Read the keys left to right and you get 20, 30, 40, 50, 70. They are sorted, so the BST rule holds. Walk down any path, for example 91 → 63 → 12. The priorities only go down, so the heap rule holds.

### Why the Height Stays Small

Look at it from one key's point of view. A key x sits above a key y on the same path only if x has the highest priority among all keys from x to y. Keys far away from y rarely win that draw. So each key has only a few nodes above it on average.

Adding up these chances gives an expected depth of at most about 2 ln n, which is roughly 1.39 log₂ n. For 1,000,000 keys an average search visits about 28 nodes.

> **Note:** This is an expected bound and not a promise. A very unlucky draw can still make a tall tree. The chance of that is tiny, and no input order can force it.

## 4. Rotations

When a rule breaks the treap repairs it with a **rotation**. A rotation moves a child up one level and its parent down one level. It changes who sits higher. It never changes the left to right order of the keys.

### Right Rotation

Take a parent `y` with a left child `x`. Name the subtrees `A`, `B` and `C`. `A` holds keys smaller than `x`. `B` holds keys between `x` and `y`. `C` holds keys bigger than `y`.

A right rotation puts `x` on top and makes `y` its right child. `B` moves across and becomes the left child of `y`. `A` stays under `x` and `C` stays under `y`.

![Right rotation: y with left child x becomes x with right child y, subtree B moves under y](images/advanced-topics-treap/05-rotation-428eb622.png)

*A right rotation lifts x above y. The in order sequence A x B y C does not change.*

Read each tree in order: left subtree, then the node, then the right subtree. Both give `A`, `x`, `B`, `y`, `C`. That is why a rotation can never break the BST rule.

### Left Rotation

A left rotation is the mirror image. A parent `x` with a right child `y` moves down and becomes the left child of `y`. The old left subtree of `y` becomes the right subtree of `x`.

A simple way to remember it: the child that goes up decides the name. A left child going up is a right rotation. A right child going up is a left rotation.

> 💡 A rotation changes only who is the parent. The sorted order of keys stays exactly the same.

## 5. Insertion

Insertion with rotations has two parts. First place the key the way a plain BST would. Then repair the heap rule.

- Walk down from the root. Go left if the new key is smaller than the node and right if it is bigger.
- Attach the new node as a leaf at the empty spot you reach. Give it a random priority.
- If its priority is bigger than its parent's priority, rotate it up. Use a right rotation if it is a left child and a left rotation if it is a right child.
- Repeat until its parent has a bigger priority or the node becomes the root.

![Insertion flow: add as leaf, rotate up while priority is bigger than the parent](images/advanced-topics-treap/06-insert-flow-6909c030.png)

*Insert as a leaf, then rotate up while the new node beats its parent.*

Why does this work? After placing the leaf only one pair can break the heap rule. That pair is the new node and its parent. Each rotation moves this problem one level up, and it disappears when the parent wins or the node reaches the top.

A node with a high priority climbs high. A node with a low priority stays near the bottom. Each node ends up at the level its random number earned.

## 6. Step by Step Example

Insert the keys in sorted order: 20, 30, 40, 50, 70. This is the worst order for a plain BST. The priorities come from the table in section 3: 12, 63, 91, 78, 35.

### Insert 20

The tree is empty. So 20 with priority 12 becomes the root.

### Insert 30

30 is bigger than 20, so it becomes the right child of 20. Its priority 63 is bigger than 12 and the heap rule breaks. 30 is a right child, so we do a left rotation.

![Left: 30 is the right child of 20. Right: after a left rotation 30 is the root with left child 20](images/advanced-topics-treap/07-insert-30-37854409.png)

*30 lands to the right of 20. A left rotation lifts it to the root.*

Now 30 is the root and 20 is its left child. 12 is smaller than 63, so the heap rule holds.

### Insert 40

40 is bigger than 30, so it becomes the right child of 30. Its priority 91 beats 63. One left rotation lifts 40 to the root. 30 becomes its left child and takes 20 along.

![Left: 40 is the right child of 30. Right: after a left rotation 40 is the root, 30 its left child, 20 under 30](images/advanced-topics-treap/08-insert-40-1b8493e8.png)

*40 has the highest priority so far. One left rotation makes it the root.*

### Insert 50 and 70

50 is bigger than 40, so it becomes the right child of 40. Its priority 78 is smaller than 91. It stays where it is.

70 goes right of 40 and then right of 50. Its priority 35 is smaller than 78. It stays too.

![Final treap: 40 root, 30 left with child 20, 50 right with child 70; 50 and 70 highlighted](images/advanced-topics-treap/09-insert-50-70-2cdef1b6.png)

*50 and 70 stay where they land because their parents have bigger priorities.*

| Step | Insert | Lands at | Rotation | Root after |
|---|---|---|---|---|
| 1 | 20 with p 12 | root | none | 20 |
| 2 | 30 with p 63 | right of 20 | left at 20, 63 > 12 | 30 |
| 3 | 40 with p 91 | right of 30 | left at 30, 91 > 63 | 40 |
| 4 | 50 with p 78 | right of 40 | none, 78 < 91 | 40 |
| 5 | 70 with p 35 | right of 50 | none, 35 < 78 | 40 |

The final tree has height **3**. A plain BST fed the same sorted keys would have height 5. Only 2 rotations were needed in total.

> 💡 Sorted input could not hurt the treap. The shape came from the priorities and not from the order of the keys.

## 7. Deletion

To delete a node we push it down until it becomes a leaf. A leaf can be cut off without breaking anything.

- Find the node by its key, like a normal BST search.
- If it has two children, rotate it down toward the child with the bigger priority. That child moves up into its place.
- If it has one child, rotate that child up.
- Repeat until the node is a leaf. Then remove it.

Why the child with the bigger priority? That child becomes the parent of the other child. Its priority must be the bigger one or the heap rule breaks at once.

### Delete 40

Start from the final tree of the last section. 40 is the root with children 30 (priority 63) and 50 (priority 78). 50 has the bigger priority. So we do a left rotation at 40 and 50 moves up.

![After a left rotation at 40: root 50, left child 40 with child 30 and 20, right child 70](images/advanced-topics-treap/10-delete-rotate-left-8e8c2eca.png)

*After a left rotation at 40 the root is 50. Node 40 now has only one child, 30.*

Now 40 has a single child 30. We do a right rotation at 40. 30 moves up into the place of 40 and 40 becomes the right child of 30.

![After a right rotation at 40: 30 is under 50 with children 20 and 40, 40 is a leaf](images/advanced-topics-treap/11-delete-rotate-right-08e2409f.png)

*After a right rotation at 40 it is a leaf and can be cut off.*

40 is a leaf now, so we cut it off.

![Treap after deleting 40: root 50, left child 30 with child 20, right child 70](images/advanced-topics-treap/12-delete-final-73b43eac.png)

*The treap after deleting 40. Root 50 with children 30 and 70.*

Check the rules. The keys in order are 20, 30, 50, 70. The priorities on each path only go down: 78 → 63 → 12 and 78 → 35. The height is still 3.

> **Note:** Deletion never changes any priority. It only moves nodes around with rotations.

## 8. Split and Merge

Many treap programs skip rotations completely. They build every operation from two helper functions called **split** and **merge**. The code in this doc uses this style.

### Split

`split(t, key)` cuts treap `t` into two treaps. The left one `l` has all keys smaller than `key`. The right one `r` has all keys greater than or equal to `key`.

It looks at the root. If the root key is smaller than `key`, the root and its whole left subtree belong to `l`. Only the right subtree still needs cutting, so split calls itself there. The other case is the mirror image.

### Merge

`merge(a, b)` joins two treaps into one. It needs every key in `a` to be smaller than every key in `b`.

Compare the two roots. The one with the bigger priority must be the new root. If that is the root of `a`, its right subtree is merged with `b`. Otherwise the root of `b` stays on top and `a` is merged into its left subtree.

Both functions walk down one path of the tree. So each one costs as much as the height, which is O(log n) expected.

### Insert With Split and Merge

To insert a key, split the tree at that key. Then put the new node between the two parts with two merges. Here is the insert of 40 from the dry run, when the tree held only 30 and 20.

![split at 40 gives L with 30 and 20 and an empty R; merge puts 40 on top](images/advanced-topics-treap/13-split-merge-6f43a6c5.png)

*Split cuts the tree at 40. Merge puts 40 on top because 91 > 63.*

`split(T, 40)` puts 30 and 20 into `l` because both are smaller than 40. `r` is empty. Then `merge(l, node 40)` compares 63 with 91. The new node wins, so 40 becomes the root and `l` becomes its left subtree.

The result is the same tree that the left rotation gave in section 6.

### Erase With Merge

To erase a key, walk down to its node. Replace the node with `merge(node.left, node.right)`. Every key on the left is smaller than every key on the right, so merge is allowed here.

For 40 this means merging the subtree of 30 with the subtree of 50. 50 has the bigger priority 78, so it becomes the root and 30 goes to its left. That is the same tree the rotations gave in section 7.

> 💡 A set of keys with distinct priorities has exactly one treap. So rotations and split with merge always end with the same tree.

## 9. Code Implementation

The program below builds the treap with split and merge. `insert` adds a key with a given priority. `erase` removes a key. `contains` checks if a key is present. `main` inserts the five keys from the dry run, prints the tree, deletes 40 and prints it again.

`main` passes the fixed priorities 12, 63, 91, 78, 35 so the output matches the dry run. In real use you pass a random number for each new key. C# uses PascalCase names such as `Split` and `Merge`. Python and C# call the in order text `sorted_keys` and `sortedKeys` because `in` is a keyword in both.

**cpp**

```cpp
#include <iostream>
#include <string>
#include <utility>
#include <algorithm>
using namespace std;

struct Node {
    int key, priority;
    Node *left = nullptr, *right = nullptr;
    Node(int k, int p) : key(k), priority(p) {}
};

pair<Node*, Node*> split(Node* t, int key) {
    if (!t) return {nullptr, nullptr};
    if (t->key < key) {
        auto [l, r] = split(t->right, key);
        t->right = l;
        return {t, r};
    }
    auto [l, r] = split(t->left, key);
    t->left = r;
    return {l, t};
}

Node* merge(Node* a, Node* b) {
    if (!a || !b) return a ? a : b;
    if (a->priority > b->priority) {
        a->right = merge(a->right, b);
        return a;
    }
    b->left = merge(a, b->left);
    return b;
}

Node* insert(Node* t, int key, int priority) {
    auto [l, r] = split(t, key);
    return merge(merge(l, new Node(key, priority)), r);
}

Node* erase(Node* t, int key) {
    if (!t) return t;
    if (key < t->key) {
        t->left = erase(t->left, key);
        return t;
    }
    if (key > t->key) {
        t->right = erase(t->right, key);
        return t;
    }
    Node* joined = merge(t->left, t->right);
    delete t;
    return joined;
}

bool contains(Node* t, int key) {
    while (t) {
        if (key == t->key) return true;
        t = key < t->key ? t->left : t->right;
    }
    return false;
}

int height(Node* t) {
    if (!t) return 0;
    return 1 + max(height(t->left), height(t->right));
}

void preorder(Node* t, string& out) {
    if (!t) return;
    out += to_string(t->key) + "(" + to_string(t->priority) + ") ";
    preorder(t->left, out);
    preorder(t->right, out);
}

void inorder(Node* t, string& out) {
    if (!t) return;
    inorder(t->left, out);
    out += to_string(t->key) + " ";
    inorder(t->right, out);
}

void show(Node* t) {
    string pre, in;
    preorder(t, pre);
    inorder(t, in);
    cout << "preorder: " << pre << "\n";
    cout << "sorted:   " << in << "\n";
    cout << "height:   " << height(t) << "\n";
}

int main() {
    int keys[] = {20, 30, 40, 50, 70};
    int priorities[] = {12, 63, 91, 78, 35};
    Node* root = nullptr;
    for (int i = 0; i < 5; i++) root = insert(root, keys[i], priorities[i]);
    show(root);
    cout << "contains 30: " << (contains(root, 30) ? "true" : "false") << "\n";
    root = erase(root, 40);
    cout << "after erasing 40" << "\n";
    show(root);
    cout << "contains 40: " << (contains(root, 40) ? "true" : "false") << "\n";
    return 0;
}

```

**java**

```java
public class Main {
    static class Node {
        int key, priority;
        Node left, right;
        Node(int k, int p) {
            key = k;
            priority = p;
        }
    }

    static Node[] split(Node t, int key) {
        if (t == null) return new Node[]{null, null};
        if (t.key < key) {
            Node[] p = split(t.right, key);
            t.right = p[0];
            return new Node[]{t, p[1]};
        }
        Node[] p = split(t.left, key);
        t.left = p[1];
        return new Node[]{p[0], t};
    }

    static Node merge(Node a, Node b) {
        if (a == null || b == null) return a != null ? a : b;
        if (a.priority > b.priority) {
            a.right = merge(a.right, b);
            return a;
        }
        b.left = merge(a, b.left);
        return b;
    }

    static Node insert(Node t, int key, int priority) {
        Node[] p = split(t, key);
        return merge(merge(p[0], new Node(key, priority)), p[1]);
    }

    static Node erase(Node t, int key) {
        if (t == null) return t;
        if (key < t.key) {
            t.left = erase(t.left, key);
            return t;
        }
        if (key > t.key) {
            t.right = erase(t.right, key);
            return t;
        }
        return merge(t.left, t.right);
    }

    static boolean contains(Node t, int key) {
        while (t != null) {
            if (key == t.key) return true;
            t = key < t.key ? t.left : t.right;
        }
        return false;
    }

    static int height(Node t) {
        if (t == null) return 0;
        return 1 + Math.max(height(t.left), height(t.right));
    }

    static void preorder(Node t, StringBuilder out) {
        if (t == null) return;
        out.append(t.key).append("(").append(t.priority).append(") ");
        preorder(t.left, out);
        preorder(t.right, out);
    }

    static void inorder(Node t, StringBuilder out) {
        if (t == null) return;
        inorder(t.left, out);
        out.append(t.key).append(" ");
        inorder(t.right, out);
    }

    static void show(Node t) {
        StringBuilder pre = new StringBuilder();
        StringBuilder in = new StringBuilder();
        preorder(t, pre);
        inorder(t, in);
        System.out.println("preorder: " + pre);
        System.out.println("sorted:   " + in);
        System.out.println("height:   " + height(t));
    }

    public static void main(String[] args) {
        int[] keys = {20, 30, 40, 50, 70};
        int[] priorities = {12, 63, 91, 78, 35};
        Node root = null;
        for (int i = 0; i < 5; i++) root = insert(root, keys[i], priorities[i]);
        show(root);
        System.out.println("contains 30: " + contains(root, 30));
        root = erase(root, 40);
        System.out.println("after erasing 40");
        show(root);
        System.out.println("contains 40: " + contains(root, 40));
    }
}

```

**python**

```python
class Node:
    def __init__(self, key, priority):
        self.key = key
        self.priority = priority
        self.left = None
        self.right = None


def split(t, key):
    if t is None:
        return None, None
    if t.key < key:
        l, r = split(t.right, key)
        t.right = l
        return t, r
    l, r = split(t.left, key)
    t.left = r
    return l, t


def merge(a, b):
    if a is None or b is None:
        return a if a is not None else b
    if a.priority > b.priority:
        a.right = merge(a.right, b)
        return a
    b.left = merge(a, b.left)
    return b


def insert(t, key, priority):
    l, r = split(t, key)
    return merge(merge(l, Node(key, priority)), r)


def erase(t, key):
    if t is None:
        return t
    if key < t.key:
        t.left = erase(t.left, key)
        return t
    if key > t.key:
        t.right = erase(t.right, key)
        return t
    return merge(t.left, t.right)


def contains(t, key):
    while t is not None:
        if key == t.key:
            return True
        t = t.left if key < t.key else t.right
    return False


def height(t):
    if t is None:
        return 0
    return 1 + max(height(t.left), height(t.right))


def preorder(t, out):
    if t is None:
        return
    out.append(f"{t.key}({t.priority}) ")
    preorder(t.left, out)
    preorder(t.right, out)


def inorder(t, out):
    if t is None:
        return
    inorder(t.left, out)
    out.append(f"{t.key} ")
    inorder(t.right, out)


def show(t):
    pre = []
    sorted_keys = []
    preorder(t, pre)
    inorder(t, sorted_keys)
    print("preorder: " + "".join(pre))
    print("sorted:   " + "".join(sorted_keys))
    print("height:   " + str(height(t)))


if __name__ == "__main__":
    keys = [20, 30, 40, 50, 70]
    priorities = [12, 63, 91, 78, 35]
    root = None
    for i in range(5):
        root = insert(root, keys[i], priorities[i])
    show(root)
    print("contains 30: " + str(contains(root, 30)).lower())
    root = erase(root, 40)
    print("after erasing 40")
    show(root)
    print("contains 40: " + str(contains(root, 40)).lower())

```

**csharp**

```csharp
using System;
using System.Text;

public class Node
{
    public int Key, Priority;
    public Node Left, Right;

    public Node(int key, int priority)
    {
        Key = key;
        Priority = priority;
    }
}

public class Program
{
    static (Node, Node) Split(Node t, int key)
    {
        if (t == null) return (null, null);
        if (t.Key < key)
        {
            var (l, r) = Split(t.Right, key);
            t.Right = l;
            return (t, r);
        }
        var (left, right) = Split(t.Left, key);
        t.Left = right;
        return (left, t);
    }

    static Node Merge(Node a, Node b)
    {
        if (a == null || b == null) return a ?? b;
        if (a.Priority > b.Priority)
        {
            a.Right = Merge(a.Right, b);
            return a;
        }
        b.Left = Merge(a, b.Left);
        return b;
    }

    static Node Insert(Node t, int key, int priority)
    {
        var (l, r) = Split(t, key);
        return Merge(Merge(l, new Node(key, priority)), r);
    }

    static Node Erase(Node t, int key)
    {
        if (t == null) return t;
        if (key < t.Key)
        {
            t.Left = Erase(t.Left, key);
            return t;
        }
        if (key > t.Key)
        {
            t.Right = Erase(t.Right, key);
            return t;
        }
        return Merge(t.Left, t.Right);
    }

    static bool Contains(Node t, int key)
    {
        while (t != null)
        {
            if (key == t.Key) return true;
            t = key < t.Key ? t.Left : t.Right;
        }
        return false;
    }

    static int Height(Node t)
    {
        if (t == null) return 0;
        return 1 + Math.Max(Height(t.Left), Height(t.Right));
    }

    static void Preorder(Node t, StringBuilder output)
    {
        if (t == null) return;
        output.Append(t.Key).Append("(").Append(t.Priority).Append(") ");
        Preorder(t.Left, output);
        Preorder(t.Right, output);
    }

    static void Inorder(Node t, StringBuilder output)
    {
        if (t == null) return;
        Inorder(t.Left, output);
        output.Append(t.Key).Append(" ");
        Inorder(t.Right, output);
    }

    static void Show(Node t)
    {
        var pre = new StringBuilder();
        var sortedKeys = new StringBuilder();
        Preorder(t, pre);
        Inorder(t, sortedKeys);
        Console.WriteLine("preorder: " + pre);
        Console.WriteLine("sorted:   " + sortedKeys);
        Console.WriteLine("height:   " + Height(t));
    }

    static void Main()
    {
        int[] keys = { 20, 30, 40, 50, 70 };
        int[] priorities = { 12, 63, 91, 78, 35 };
        Node root = null;
        for (int i = 0; i < 5; i++) root = Insert(root, keys[i], priorities[i]);
        Show(root);
        Console.WriteLine("contains 30: " + (Contains(root, 30) ? "true" : "false"));
        root = Erase(root, 40);
        Console.WriteLine("after erasing 40");
        Show(root);
        Console.WriteLine("contains 40: " + (Contains(root, 40) ? "true" : "false"));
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
	key, priority int
	left, right   *Node
}

func split(t *Node, key int) (*Node, *Node) {
	if t == nil {
		return nil, nil
	}
	if t.key < key {
		l, r := split(t.right, key)
		t.right = l
		return t, r
	}
	l, r := split(t.left, key)
	t.left = r
	return l, t
}

func merge(a, b *Node) *Node {
	if a == nil {
		return b
	}
	if b == nil {
		return a
	}
	if a.priority > b.priority {
		a.right = merge(a.right, b)
		return a
	}
	b.left = merge(a, b.left)
	return b
}

func insert(t *Node, key, priority int) *Node {
	l, r := split(t, key)
	return merge(merge(l, &Node{key: key, priority: priority}), r)
}

func erase(t *Node, key int) *Node {
	if t == nil {
		return t
	}
	if key < t.key {
		t.left = erase(t.left, key)
		return t
	}
	if key > t.key {
		t.right = erase(t.right, key)
		return t
	}
	return merge(t.left, t.right)
}

func contains(t *Node, key int) bool {
	for t != nil {
		if key == t.key {
			return true
		}
		if key < t.key {
			t = t.left
		} else {
			t = t.right
		}
	}
	return false
}

func height(t *Node) int {
	if t == nil {
		return 0
	}
	lh, rh := height(t.left), height(t.right)
	if lh > rh {
		return 1 + lh
	}
	return 1 + rh
}

func preorder(t *Node, out *strings.Builder) {
	if t == nil {
		return
	}
	out.WriteString(strconv.Itoa(t.key) + "(" + strconv.Itoa(t.priority) + ") ")
	preorder(t.left, out)
	preorder(t.right, out)
}

func inorder(t *Node, out *strings.Builder) {
	if t == nil {
		return
	}
	inorder(t.left, out)
	out.WriteString(strconv.Itoa(t.key) + " ")
	inorder(t.right, out)
}

func show(t *Node) {
	var pre, in strings.Builder
	preorder(t, &pre)
	inorder(t, &in)
	fmt.Println("preorder: " + pre.String())
	fmt.Println("sorted:   " + in.String())
	fmt.Println("height:   " + strconv.Itoa(height(t)))
}

func main() {
	keys := []int{20, 30, 40, 50, 70}
	priorities := []int{12, 63, 91, 78, 35}
	var root *Node
	for i := 0; i < 5; i++ {
		root = insert(root, keys[i], priorities[i])
	}
	show(root)
	fmt.Println("contains 30:", contains(root, 30))
	root = erase(root, 40)
	fmt.Println("after erasing 40")
	show(root)
	fmt.Println("contains 40:", contains(root, 40))
}

```

- `split` returns two roots. When `t.key` is smaller than `key` the root goes to the left part and only its right subtree is split. The smaller half of that cut becomes the new right child of the root.
- `merge` keeps the root with the bigger priority on top. This is the only place where the heap rule is enforced.
- `insert` is one split and two merges. The new node goes between the smaller keys and the bigger keys.
- `erase` walks down by key like a BST search. At the matching node it returns `merge(left, right)`, which removes the node and joins its two subtrees.
- `contains` is a plain BST search. Priorities play no part in searching.
- `preorder` prints each key with its priority, root first. With it you can redraw the tree. `height` counts the levels.

The program prints these lines. They match the dry run.

| Moment | Preorder key(priority) | Sorted keys | Height |
|---|---|---|---|
| After 5 inserts | 40(91) 30(63) 20(12) 50(78) 70(35) | 20 30 40 50 70 | 3 |
| After erasing 40 | 50(78) 30(63) 20(12) 70(35) | 20 30 50 70 | 3 |

It also prints `contains 30: true` before the delete and `contains 40: false` after it.

## 10. Time and Space Complexity

Every operation walks one path from the root. So its cost is the height of the tree. With random priorities the expected height is O(log n).

| Operation | Time | Space | Why |
|---|---|---|---|
| Search | O(log n) expected | O(1) | One path from root to a leaf |
| Insert | O(log n) expected | O(log n) | One split and two merges along one path |
| Erase | O(log n) expected | O(log n) | Walk down, then one merge |
| Split or merge | O(log n) expected | O(log n) | Recursion depth equals the height |
| Build from n keys | O(n log n) expected | O(n) | n inserts and one node per key |
| Worst case | O(n) | O(n) | Very unlucky priorities make a chain |

The Space column for insert, erase, split and merge is the recursion stack. It is as deep as the tree is tall.

The tree itself needs O(n) memory. Each node holds a key, a priority and two child links.

With rotations an insert or a delete needs fewer than 2 rotations on average. Most of the work is the walk down the tree.

The worst case needs a long run of very bad random numbers. For a tree of any real size that almost never happens.

## 11. Common Mistakes

These are the bugs beginners hit most often with treaps.

- **Using predictable priorities.** If priorities grow with the keys, like 1, 2, 3 for sorted input, every new node climbs to the root and the tree becomes a chain. Fix: draw each priority from a good random generator.
- **Mixing up max heap and min heap.** Some code keeps the bigger priority on top and some keeps the smaller one. Fix: pick one rule and use the same comparison everywhere.
- **Merging in the wrong order.** `merge(a, b)` needs every key of `a` to be smaller than every key of `b`. Fix: always pass the part with smaller keys first.
- **Treating equal keys differently in two places.** Split must always send a key equal to `key` to the same side. Fix: in this doc `l` always gets the keys smaller than `key` and `r` gets the rest.
- **Lifting the wrong child in delete.** Rotating up the child with the smaller priority breaks the heap rule. Fix: always lift the child with the bigger priority.
- **Ignoring the returned root.** Insert and erase can change the root of the tree. Fix: write `root = insert(root, key, priority)` and not only `insert(root, key, priority)`.

## 12. When To Use It

Look for these signals in the problem statement.

- You need a **sorted set or map** with many inserts and deletes. The keys may arrive in sorted or hostile order.
- Your language has no balanced tree in its library. Go is one example. A treap is the shortest balanced BST you can write from memory.
- The problem asks you to **cut a sequence into pieces** or join pieces back, for example to reverse or move a range.
- You need the **kth smallest** key or the rank of a key. Store the subtree size in each node and update it in split and merge.

An **implicit treap** is a variant for sequences. It uses the position of an element instead of a stored key. Subtree sizes tell split where to cut, so you can cut a sequence at any index in O(log n) expected time.

![Decision chart: need a sorted set with inserts and deletes, then need to cut or join ranges](images/advanced-topics-treap/14-when-to-use-193fefd5.png)

*A quick way to decide when a treap is the right tool.*

Classic problems a treap solves:

- Ordered set with insert, delete and kth smallest queries.
- Count of Smaller Numbers After Self.
- Sliding Window Median with a treap that holds the window.
- Reverse a range of an array many times with an implicit treap.
- Cut a block out of a string and paste it somewhere else with an implicit treap.

## 13. Key Takeaways

- A treap is a BST by key and a max heap by random priority at the same time.
- The highest priority becomes the root. Random priorities make the root a random pivot, so the expected height is O(log n) for any input order.
- A rotation moves a node up or down and never breaks the sorted order of keys.
- Insert as a leaf and rotate up. Delete by rotating down toward the child with the bigger priority until the node is a leaf.
- Split and merge build every operation in a few lines. They also cut and join whole treaps.
- Every operation costs O(log n) expected time. The tree takes O(n) space.

## Related Problems

| # | Problem | Difficulty | Solution |
|---|---|---|---|
| 1 | [Count of Smaller Numbers After Self](https://leetcode.com/problems/count-of-smaller-numbers-after-self/) | Hard | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Sorting/count-of-smaller-numbers-after-self.md) |
| 2 | [Range Module](https://leetcode.com/problems/range-module/) | Hard | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Bst%20Ordered%20Set/range-module.md) |
| 3 | [Count of Range Sum](https://leetcode.com/problems/count-of-range-sum/) | Hard | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Prefix%20Sum/count-of-range-sum.md) |
