# Introduction to Red Black Tree

*BST / Ordered Set › Red Black Tree*

> Learn the five red black tree properties, why they guarantee logarithmic height, and how insertion fixup uses recoloring and rotations to restore them

Source: https://algorithmxlr8.io/dsa-topic/bst-ordered-set-red-black-tree

🎬 Video lesson: [watch the animation](https://media.algorithmxlr8.io/dsa/bst-ordered-set-red-black-tree-82133e5af629a6d20203.mp4)

[![Video lesson](images/bst-ordered-set-red-black-tree/video-poster.webp)](https://media.algorithmxlr8.io/dsa/bst-ordered-set-red-black-tree-82133e5af629a6d20203.mp4)

## Introduction

A **red black tree** is a binary search tree where every node also stores a colour, red or black. A few simple colour rules stop the tree from ever growing too tall.

Think of a librarian who keeps books in order. When a new book arrives she does not rearrange the whole library. She shifts a couple of books near the new one and the shelves stay neat. A red black tree works the same way. Each insert is followed by a small repair close to the new key.

This tree is the engine inside `std::set` and `std::map` in C++ and inside `TreeSet` and `TreeMap` in Java. Interviewers like to ask why these containers stay O(log n) and how the colours make that possible.

By the end of this doc you will be able to check whether a tree is a valid red black tree and insert keys into one by hand and in code.

In every picture a dark grey circle is a **black** node and a red circle is a **red** node. A dashed box is an empty spot called NIL.

![Red black tree with black root 20, black children 10 and 30, and red 15 as the right child of 10](images/bst-ordered-set-red-black-tree/01-overview-ee8d7518.png)

*A small red black tree. The root is black and the only red node has no red child.*

## 1. The Problem It Solves

A **binary search tree** (BST) keeps smaller keys on the left and bigger keys on the right. A search walks down one path from the root. So its cost is the **height** of the tree, which is the number of levels.

Now insert 10, 20, 30, 40 and 50 in this order. Each new key is bigger than all keys before it, so each one goes to the right. The tree turns into a straight line.

![Plain BST after inserting 10, 20, 30, 40, 50 in order. Each node is the right child of the previous one](images/bst-ordered-set-red-black-tree/02-chain-93ac6e05.png)

*Sorted inserts turn a plain BST into a line. Finding 50 visits all 5 nodes.*

### Why the Naive Way Is Slow

With n keys in sorted order the height becomes n. Every search and every insert now costs **O(n)**. That is no better than a linked list.

A naive fix is to rebuild a perfectly balanced tree after each insert. A rebuild costs O(n). So n inserts cost O(n²) in total, which is just as slow.

What we want is a tree that repairs itself with only a little work near the new key. The red black tree does exactly this.

## 2. The Core Idea

Give every node a colour, red or black. Then keep two promises. Every path from a node down to a NIL passes the **same number of black nodes**. And a red node **never has a red child**.

See what these promises allow. The shortest possible path uses only black nodes. The longest possible path puts a red node after every black node. It cannot squeeze in more reds, because two reds may never touch.

![Shortest path with three black nodes then NIL, and longest path black red black red black red then NIL](images/bst-ordered-set-red-black-tree/03-core-idea-93779b30.png)

*Both paths meet 3 black nodes. The longest has 6 nodes and the shortest has 3.*

> 💡 **Every path meets the same number of black nodes, and no red node has a red child. So the longest path is at most twice the shortest.**

Why does this keep the tree short? The black nodes alone behave like a perfectly even tree. The red nodes can stretch a path, but only up to double its length. So the height stays O(log n). Section 4 proves it with numbers.

When an insert breaks a promise, the tree repairs it near the new node. It changes some colours and does at most two **rotations**, which are small pointer moves you will meet in section 5.

## 3. The Five Rules

A red black tree is a BST where all five of these rules hold at the same time.

- **Every node is red or black.** The colour is one extra field stored in each node.
- **The root is black.** If a repair turns the root red, we paint it black again at the end.
- **Every NIL is black.** A **NIL** is the empty spot below a node where a child is missing. In code it is a null pointer and we treat it as black.
- **A red node never has a red child.** So no path ever has two reds in a row.
- **Every path from a node down to a NIL meets the same number of black nodes.**

The number in rule 5 has a name. The **black height** of a node is the count of black nodes on a path from it down to a NIL. We do not count the node itself, but we do count the NIL.

![Tree 20, 10, 30, 15 with all NIL children drawn. Every path below 20 meets 2 black nodes](images/bst-ordered-set-red-black-tree/04-rules-tree-0728a96c.png)

*The same tree with every NIL drawn. The black height of 20 is 2.*

Let us check this tree. The path 20, 10, NIL meets 10 and the NIL. That is 2 black nodes. The path 20, 10, 15, NIL also meets only 10 and the NIL, because 15 is red.

The path 20, 30, NIL meets 30 and the NIL, which is 2 again. Every path gives 2, so the black height of 20 is 2. Rule 5 holds.

> **Note:** Rule 4 limits only red nodes. A black node may have children of any colour.

## 4. Why the Height Stays Small

Let `n` be the number of keys, `h` the number of levels and `b` the black height of the root. Two simple facts connect them.

### Enough Nodes for Each Black Level

A subtree whose root has black height b holds at least 2ᵇ − 1 real nodes. Each child of that root has black height at least b − 1. So the subtree holds its root plus two smaller subtrees of the same kind.

Repeat this down the tree and the count is at least 1 + 2 + 4 + ... over b levels. That sum is 2ᵇ − 1. So n ≥ 2ᵇ − 1.

### At Least Half of a Path Is Black

Take the longest path from the root. It has h real nodes. The root is black and every red node has a black parent. So the red nodes on this path are never more than the black ones.

That means at least h ÷ 2 nodes on the path are black. The black height counts these blacks minus the root plus the NIL, which is the same number. So b ≥ h ÷ 2.

![Black height b gives n at least 2 to the power b minus 1, and b at least h over 2 gives h at most 2 log2(n + 1)](images/bst-ordered-set-red-black-tree/05-height-bound-ff85365a.png)

*Two facts combine into the height bound.*

Now combine them. From n ≥ 2ᵇ − 1 we get b ≤ log2(n + 1). Since h ≤ 2b, the height is at most **2 log2(n + 1)**.

For one million keys this gives h ≤ 2 × 19.93, so at most 39 levels. Real trees are even shorter. Inserting 1 to 1,000 in sorted order builds a red black tree with only 17 levels. A plain BST would have 1,000.

> 💡 **Height ≤ 2 log2(n + 1), so every search walks O(log n) nodes.**

## 5. Rotations

Changing colours cannot fix every problem. Sometimes the shape must change too. A **rotation** is a small local change that lifts one node up and moves its parent down. The BST order stays correct.

### Left Rotation

`rotateLeft(x)` works on a node x and its right child y. y takes the place of x and x becomes the left child of y. The old left subtree of y, called b, moves across to become the right child of x.

![Before: x with left subtree a and right child y, y with subtrees b and c. After: y on top with left child x and right subtree c, x with subtrees a and b](images/bst-ordered-set-red-black-tree/06-rotate-left-8f11b60b.png)

*rotateLeft(x) lifts y. Subtree b moves from y to x.*

Why is the order still right? Read both trees from left to right. Before the rotation the order is a → x → b → y → c. After it the order is still a → x → b → y → c. Every key in b is bigger than x and smaller than y, so b fits on either side.

### Right Rotation

`rotateRight(y)` is the mirror image. It lifts the left child of y and moves y down to the right. Each rotation changes only a few pointers, so it costs O(1).

> **Note:** A rotation must also update parent pointers. That means the parent of b, the parents of x and y and the child link from the old parent of x. Miss one and a later repair walks up to the wrong node.

## 6. Insertion and the Fixup Cases

Insertion starts like a normal BST insert. Walk down from the root comparing keys and attach the new node at the NIL where the walk ends. The new node is always **red**.

### Why the New Node Is Red

A red node adds nothing to any black count. So a red leaf can never break rule 5. A black leaf would add one black node to one path only. Every other path would then be one short.

A red node can break only rule 4, and only when its parent is also red. If the parent is black, nothing is broken and the insert is done. The work that repairs a red parent is called the **fixup**.

During the fixup we use four names. `z` is the red node with the red parent and `P` is that parent. `G` is the grandparent. The **uncle** `U` is the other child of G, the sibling of P.

G always exists and is black. P is red, so P cannot be the root. And by rule 4 a red P must sit under a black node. The colour of the uncle decides the repair.

### Red Uncle Means Recolour

Paint P and U black and paint G red. No pointer moves.

![Before: black G with red children P and U, red Z under P. After: red G with black P and U, Z still red](images/bst-ordered-set-red-black-tree/07-case-red-uncle-7ce33954.png)

*Red uncle case. P and U turn black and G turns red.*

Why does rule 5 still hold? Any path through G goes on through either P or U. Before the flip that path met one black node here, which was G. After the flip it still meets one, which is P or U.

But G is now red. If the parent of G is also red, the same problem has moved two levels up. So we set z = G and check again. In the worst case this climbs to the root, and the root is then painted black.

### Black Uncle in a Line

Here z and P lean the same way. In the picture both are left children. A NIL uncle counts as black too.

![Before: black G has red left child P and black U. Red Z is the left child of P. After rotateRight(G): black P is on top with red Z and red G. U sits under G](images/bst-ordered-set-red-black-tree/08-case-line-ffde4cd7.png)

*Black uncle with a straight line. Rotate at G, then swap the colours of P and G.*

Rotate right at G so that P moves up. Then paint P black and G red. P now holds the old place and the old colour of G. So every path through this spot still meets one black node there, and no red touches a red. The fixup ends here.

### Black Uncle in a Triangle

Here z and P lean opposite ways. In the picture P is a left child but z is a right child. Rotate left at P first. That turns the bend into a straight line.

![Before: P is the left child of G and Z is the right child of P. After rotateLeft(P): Z is the left child of G and P is the left child of Z](images/bst-ordered-set-red-black-tree/09-case-triangle-addd9daf.png)

*Black uncle with a bend. One rotation at P turns it into a line.*

After this rotation we rename. The old P becomes the new z and the old z becomes its parent. Now the line case above finishes the job with one more rotation.

| Case | Uncle | Shape | Action | Keep looping |
|---|---|---|---|---|
| Parent black | any | any | nothing | no |
| Red uncle | red | any | P and U black, G red | yes, z = G |
| Line | black or NIL | same side | rotate at G, swap colours of P and G | no |
| Triangle | black or NIL | opposite sides | rotate at P, then the line case | no |

> 💡 **Red uncle: recolour and move up. Black uncle: rotate and stop.** One insert never needs more than two rotations.

> **Note:** When P is the right child of G, every step is the mirror image. Swap left and right in each rotation and in each shape test.

## 7. Step by Step Example

Insert 10, 20, 30, 15 and 12 into an empty tree. These five keys meet every case once.

### Insert 10 and 20

10 goes in as a red root. The last line of the fixup paints the root black, so the tree is just 10 in black.

20 is bigger than 10, so it becomes the right child of 10 and starts red. Its parent 10 is black. Nothing is broken.

### Insert 30

30 is bigger than 10 and bigger than 20. So it becomes the right child of 20 and starts red. Its parent 20 is red, so rule 4 breaks.

G is 10 and the uncle is the left child of 10. That spot is NIL, which counts as black. 30 is a right child of a right child, so this is the line case.

Rotate left at 10 and 20 moves up to the root. Then paint 20 black and 10 red.

![Before: black 10 with red right child 20 and red 30 under it. After rotateLeft(10): black 20 with red children 10 and 30](images/bst-ordered-set-red-black-tree/10-insert-30-90add251.png)

*Insert 30. A NIL uncle means rotate. 20 moves up and turns black.*

### Insert 15

15 is smaller than 20 but bigger than 10. So it becomes the right child of 10 and starts red. Its parent 10 is red.

G is 20 and the uncle is 30, which is red. This is the red uncle case. Paint 10 and 30 black and paint 20 red.

Now z = 20. It has no parent, so the loop stops. The last line paints the root black, so 20 is black again.

![Before: black 20 with red 10 and red 30, red 15 under 10. After: black 20 with black 10 and black 30, red 15 under 10](images/bst-ordered-set-red-black-tree/11-insert-15-7666155a.png)

*Insert 15. A red uncle means recolour. The root goes back to black at the end.*

### Insert 12

12 is smaller than 20 and bigger than 10. Then it is smaller than 15. So it becomes the left child of 15 and starts red. Its parent 15 is red.

G is 10 and the uncle is the left child of 10, which is NIL and so black. P = 15 is a right child but z = 12 is a left child. This is the triangle case.

Rotate right at 15. Now 12 is the right child of 10 and 15 is the right child of 12. The new z is 15 and its parent is 12.

![Before: red 12 is the left child of red 15, which is the right child of black 10. After rotateRight(15): red 12 is the right child of 10 and red 15 is the right child of 12](images/bst-ordered-set-red-black-tree/12-insert-12-straighten-77bf4b06.png)

*Insert 12. The bend 10, 15, 12 is straightened into the line 10, 12, 15.*

Now it is a line. Paint 12 black and 10 red. Then rotate left at 10, and 12 moves up into the old place of 10.

![Final tree: black 20 with black 12 and black 30, 12 has red children 10 and 15](images/bst-ordered-set-red-black-tree/13-insert-12-final-cfaf05df.png)

*After the second rotation 12 is black with two red children.*

| Step | Key | Parent | Uncle | Case | Tree in preorder |
|---|---|---|---|---|---|
| 1 | 10 | none | none | new root, paint black | 10(B) |
| 2 | 20 | 10, black | NIL | nothing to fix | 10(B) 20(R) |
| 3 | 30 | 20, red | NIL, black | line, rotate left at 10 | 20(B) 10(R) 30(R) |
| 4 | 15 | 10, red | 30, red | recolour, z = 20 | 20(B) 10(B) 15(R) 30(B) |
| 5 | 12 | 15, red | NIL, black | triangle, then line | 20(B) 12(B) 10(R) 15(R) 30(B) |

The last column lists the tree in **preorder**, which means the root first. The left subtree comes next and the right subtree last. (B) means black and (R) means red. The code prints exactly these lines.

Check the final tree. Below 20 every path meets 2 black nodes and no red node has a red child. An inorder walk gives **10, 12, 15, 20, 30**, so the keys are in sorted order.

## 8. Code Implementation

`RedBlackTree` keeps the root and offers `insert`. It walks down like a BST and attaches a red node. Then `fixInsert` repairs the colours. If the key is already there it does nothing, so each key is stored once like an **ordered set**.

`main` inserts 10, 20, 30, 15 and 12. After each insert it prints the tree in preorder, and at the end it prints the keys in sorted order. C# uses PascalCase names and Python uses snake_case names. Python stores the colour as the strings R and B.

**cpp**

```cpp
#include <iostream>
using namespace std;

enum Color { RED, BLACK };

struct Node {
    int key;
    Color color;
    Node *left, *right, *parent;
    Node(int k) : key(k), color(RED), left(nullptr), right(nullptr), parent(nullptr) {}
};

class RedBlackTree {
public:
    Node* root = nullptr;

    Color colorOf(Node* n) { return n ? n->color : BLACK; }
    Node* parentOf(Node* n) { return n ? n->parent : nullptr; }
    Node* grandparentOf(Node* n) { return parentOf(parentOf(n)); }

    Node* uncleOf(Node* n) {
        Node* g = grandparentOf(n);
        if (!g) return nullptr;
        return parentOf(n) == g->left ? g->right : g->left;
    }

    void rotateLeft(Node* x) {
        Node* y = x->right;
        x->right = y->left;
        if (y->left) y->left->parent = x;
        y->parent = x->parent;
        if (!x->parent) root = y;
        else if (x == x->parent->left) x->parent->left = y;
        else x->parent->right = y;
        y->left = x;
        x->parent = y;
    }

    void rotateRight(Node* x) {
        Node* y = x->left;
        x->left = y->right;
        if (y->right) y->right->parent = x;
        y->parent = x->parent;
        if (!x->parent) root = y;
        else if (x == x->parent->right) x->parent->right = y;
        else x->parent->left = y;
        y->right = x;
        x->parent = y;
    }

    void fixInsert(Node* z) {
        while (colorOf(parentOf(z)) == RED) {
            Node* p = parentOf(z);
            Node* g = grandparentOf(z);
            Node* u = uncleOf(z);
            if (colorOf(u) == RED) {
                p->color = BLACK;
                u->color = BLACK;
                g->color = RED;
                z = g;
            } else if (p == g->left) {
                if (z == p->right) {
                    z = p;
                    rotateLeft(z);
                    p = parentOf(z);
                }
                p->color = BLACK;
                g->color = RED;
                rotateRight(g);
            } else {
                if (z == p->left) {
                    z = p;
                    rotateRight(z);
                    p = parentOf(z);
                }
                p->color = BLACK;
                g->color = RED;
                rotateLeft(g);
            }
        }
        root->color = BLACK;
    }

    void insert(int key) {
        Node* y = nullptr;
        Node* x = root;
        while (x) {
            if (key == x->key) return;
            y = x;
            x = key < x->key ? x->left : x->right;
        }
        Node* z = new Node(key);
        z->parent = y;
        if (!y) root = z;
        else if (key < y->key) y->left = z;
        else y->right = z;
        fixInsert(z);
    }

    void preorder(Node* n) {
        if (!n) return;
        cout << " " << n->key << (n->color == RED ? "(R)" : "(B)");
        preorder(n->left);
        preorder(n->right);
    }

    void inorder(Node* n) {
        if (!n) return;
        inorder(n->left);
        cout << " " << n->key;
        inorder(n->right);
    }
};

int main() {
    RedBlackTree tree;
    int keys[] = {10, 20, 30, 15, 12};
    for (int key : keys) {
        tree.insert(key);
        cout << "after " << key << ":";
        tree.preorder(tree.root);
        cout << "\n";
    }
    cout << "sorted:";
    tree.inorder(tree.root);
    cout << "\n";
    return 0;
}

```

**java**

```java
public class Main {
    enum Color { RED, BLACK }

    static class Node {
        int key;
        Color color;
        Node left, right, parent;

        Node(int k) {
            key = k;
            color = Color.RED;
        }
    }

    static class RedBlackTree {
        Node root = null;

        Color colorOf(Node n) { return n != null ? n.color : Color.BLACK; }
        Node parentOf(Node n) { return n != null ? n.parent : null; }
        Node grandparentOf(Node n) { return parentOf(parentOf(n)); }

        Node uncleOf(Node n) {
            Node g = grandparentOf(n);
            if (g == null) return null;
            return parentOf(n) == g.left ? g.right : g.left;
        }

        void rotateLeft(Node x) {
            Node y = x.right;
            x.right = y.left;
            if (y.left != null) y.left.parent = x;
            y.parent = x.parent;
            if (x.parent == null) root = y;
            else if (x == x.parent.left) x.parent.left = y;
            else x.parent.right = y;
            y.left = x;
            x.parent = y;
        }

        void rotateRight(Node x) {
            Node y = x.left;
            x.left = y.right;
            if (y.right != null) y.right.parent = x;
            y.parent = x.parent;
            if (x.parent == null) root = y;
            else if (x == x.parent.right) x.parent.right = y;
            else x.parent.left = y;
            y.right = x;
            x.parent = y;
        }

        void fixInsert(Node z) {
            while (colorOf(parentOf(z)) == Color.RED) {
                Node p = parentOf(z);
                Node g = grandparentOf(z);
                Node u = uncleOf(z);
                if (colorOf(u) == Color.RED) {
                    p.color = Color.BLACK;
                    u.color = Color.BLACK;
                    g.color = Color.RED;
                    z = g;
                } else if (p == g.left) {
                    if (z == p.right) {
                        z = p;
                        rotateLeft(z);
                        p = parentOf(z);
                    }
                    p.color = Color.BLACK;
                    g.color = Color.RED;
                    rotateRight(g);
                } else {
                    if (z == p.left) {
                        z = p;
                        rotateRight(z);
                        p = parentOf(z);
                    }
                    p.color = Color.BLACK;
                    g.color = Color.RED;
                    rotateLeft(g);
                }
            }
            root.color = Color.BLACK;
        }

        void insert(int key) {
            Node y = null;
            Node x = root;
            while (x != null) {
                if (key == x.key) return;
                y = x;
                x = key < x.key ? x.left : x.right;
            }
            Node z = new Node(key);
            z.parent = y;
            if (y == null) root = z;
            else if (key < y.key) y.left = z;
            else y.right = z;
            fixInsert(z);
        }

        void preorder(Node n, StringBuilder sb) {
            if (n == null) return;
            sb.append(" ").append(n.key).append(n.color == Color.RED ? "(R)" : "(B)");
            preorder(n.left, sb);
            preorder(n.right, sb);
        }

        void inorder(Node n, StringBuilder sb) {
            if (n == null) return;
            inorder(n.left, sb);
            sb.append(" ").append(n.key);
            inorder(n.right, sb);
        }
    }

    public static void main(String[] args) {
        RedBlackTree tree = new RedBlackTree();
        int[] keys = {10, 20, 30, 15, 12};
        for (int key : keys) {
            tree.insert(key);
            StringBuilder sb = new StringBuilder("after " + key + ":");
            tree.preorder(tree.root, sb);
            System.out.println(sb);
        }
        StringBuilder sorted = new StringBuilder("sorted:");
        tree.inorder(tree.root, sorted);
        System.out.println(sorted);
    }
}

```

**python**

```python
RED = "R"
BLACK = "B"


class Node:
    def __init__(self, k):
        self.key = k
        self.color = RED
        self.left = None
        self.right = None
        self.parent = None


class RedBlackTree:
    def __init__(self):
        self.root = None

    def color_of(self, n):
        return n.color if n else BLACK

    def parent_of(self, n):
        return n.parent if n else None

    def grandparent_of(self, n):
        return self.parent_of(self.parent_of(n))

    def uncle_of(self, n):
        g = self.grandparent_of(n)
        if g is None:
            return None
        return g.right if self.parent_of(n) is g.left else g.left

    def rotate_left(self, x):
        y = x.right
        x.right = y.left
        if y.left:
            y.left.parent = x
        y.parent = x.parent
        if x.parent is None:
            self.root = y
        elif x is x.parent.left:
            x.parent.left = y
        else:
            x.parent.right = y
        y.left = x
        x.parent = y

    def rotate_right(self, x):
        y = x.left
        x.left = y.right
        if y.right:
            y.right.parent = x
        y.parent = x.parent
        if x.parent is None:
            self.root = y
        elif x is x.parent.right:
            x.parent.right = y
        else:
            x.parent.left = y
        y.right = x
        x.parent = y

    def fix_insert(self, z):
        while self.color_of(self.parent_of(z)) == RED:
            p = self.parent_of(z)
            g = self.grandparent_of(z)
            u = self.uncle_of(z)
            if self.color_of(u) == RED:
                p.color = BLACK
                u.color = BLACK
                g.color = RED
                z = g
            elif p is g.left:
                if z is p.right:
                    z = p
                    self.rotate_left(z)
                    p = self.parent_of(z)
                p.color = BLACK
                g.color = RED
                self.rotate_right(g)
            else:
                if z is p.left:
                    z = p
                    self.rotate_right(z)
                    p = self.parent_of(z)
                p.color = BLACK
                g.color = RED
                self.rotate_left(g)
        self.root.color = BLACK

    def insert(self, key):
        y = None
        x = self.root
        while x is not None:
            if key == x.key:
                return
            y = x
            x = x.left if key < x.key else x.right
        z = Node(key)
        z.parent = y
        if y is None:
            self.root = z
        elif key < y.key:
            y.left = z
        else:
            y.right = z
        self.fix_insert(z)

    def preorder(self, n, out):
        if n is None:
            return
        out.append(f"{n.key}({n.color})")
        self.preorder(n.left, out)
        self.preorder(n.right, out)

    def inorder(self, n, out):
        if n is None:
            return
        self.inorder(n.left, out)
        out.append(str(n.key))
        self.inorder(n.right, out)


if __name__ == "__main__":
    tree = RedBlackTree()
    for key in [10, 20, 30, 15, 12]:
        tree.insert(key)
        out = []
        tree.preorder(tree.root, out)
        print(f"after {key}: " + " ".join(out))
    keys = []
    tree.inorder(tree.root, keys)
    print("sorted: " + " ".join(keys))

```

**csharp**

```csharp
using System;
using System.Text;

enum Color { Red, Black }

class Node
{
    public int Key;
    public Color Color;
    public Node Left, Right, Parent;

    public Node(int k)
    {
        Key = k;
        Color = Color.Red;
    }
}

class RedBlackTree
{
    public Node Root = null;

    Color ColorOf(Node n) { return n != null ? n.Color : Color.Black; }
    Node ParentOf(Node n) { return n != null ? n.Parent : null; }
    Node GrandparentOf(Node n) { return ParentOf(ParentOf(n)); }

    Node UncleOf(Node n)
    {
        Node g = GrandparentOf(n);
        if (g == null) return null;
        return ParentOf(n) == g.Left ? g.Right : g.Left;
    }

    void RotateLeft(Node x)
    {
        Node y = x.Right;
        x.Right = y.Left;
        if (y.Left != null) y.Left.Parent = x;
        y.Parent = x.Parent;
        if (x.Parent == null) Root = y;
        else if (x == x.Parent.Left) x.Parent.Left = y;
        else x.Parent.Right = y;
        y.Left = x;
        x.Parent = y;
    }

    void RotateRight(Node x)
    {
        Node y = x.Left;
        x.Left = y.Right;
        if (y.Right != null) y.Right.Parent = x;
        y.Parent = x.Parent;
        if (x.Parent == null) Root = y;
        else if (x == x.Parent.Right) x.Parent.Right = y;
        else x.Parent.Left = y;
        y.Right = x;
        x.Parent = y;
    }

    void FixInsert(Node z)
    {
        while (ColorOf(ParentOf(z)) == Color.Red)
        {
            Node p = ParentOf(z);
            Node g = GrandparentOf(z);
            Node u = UncleOf(z);
            if (ColorOf(u) == Color.Red)
            {
                p.Color = Color.Black;
                u.Color = Color.Black;
                g.Color = Color.Red;
                z = g;
            }
            else if (p == g.Left)
            {
                if (z == p.Right)
                {
                    z = p;
                    RotateLeft(z);
                    p = ParentOf(z);
                }
                p.Color = Color.Black;
                g.Color = Color.Red;
                RotateRight(g);
            }
            else
            {
                if (z == p.Left)
                {
                    z = p;
                    RotateRight(z);
                    p = ParentOf(z);
                }
                p.Color = Color.Black;
                g.Color = Color.Red;
                RotateLeft(g);
            }
        }
        Root.Color = Color.Black;
    }

    public void Insert(int key)
    {
        Node y = null;
        Node x = Root;
        while (x != null)
        {
            if (key == x.Key) return;
            y = x;
            x = key < x.Key ? x.Left : x.Right;
        }
        Node z = new Node(key);
        z.Parent = y;
        if (y == null) Root = z;
        else if (key < y.Key) y.Left = z;
        else y.Right = z;
        FixInsert(z);
    }

    public void Preorder(Node n, StringBuilder sb)
    {
        if (n == null) return;
        sb.Append(" ").Append(n.Key).Append(n.Color == Color.Red ? "(R)" : "(B)");
        Preorder(n.Left, sb);
        Preorder(n.Right, sb);
    }

    public void Inorder(Node n, StringBuilder sb)
    {
        if (n == null) return;
        Inorder(n.Left, sb);
        sb.Append(" ").Append(n.Key);
        Inorder(n.Right, sb);
    }
}

class Program
{
    static void Main()
    {
        RedBlackTree tree = new RedBlackTree();
        int[] keys = { 10, 20, 30, 15, 12 };
        foreach (int key in keys)
        {
            tree.Insert(key);
            StringBuilder sb = new StringBuilder("after " + key + ":");
            tree.Preorder(tree.Root, sb);
            Console.WriteLine(sb);
        }
        StringBuilder sorted = new StringBuilder("sorted:");
        tree.Inorder(tree.Root, sorted);
        Console.WriteLine(sorted);
    }
}

```

**go**

```go
package main

import "fmt"

type Color int

const (
	RED Color = iota
	BLACK
)

type Node struct {
	key                 int
	color               Color
	left, right, parent *Node
}

type RedBlackTree struct {
	root *Node
}

func (t *RedBlackTree) colorOf(n *Node) Color {
	if n == nil {
		return BLACK
	}
	return n.color
}

func (t *RedBlackTree) parentOf(n *Node) *Node {
	if n == nil {
		return nil
	}
	return n.parent
}

func (t *RedBlackTree) grandparentOf(n *Node) *Node {
	return t.parentOf(t.parentOf(n))
}

func (t *RedBlackTree) uncleOf(n *Node) *Node {
	g := t.grandparentOf(n)
	if g == nil {
		return nil
	}
	if t.parentOf(n) == g.left {
		return g.right
	}
	return g.left
}

func (t *RedBlackTree) rotateLeft(x *Node) {
	y := x.right
	x.right = y.left
	if y.left != nil {
		y.left.parent = x
	}
	y.parent = x.parent
	if x.parent == nil {
		t.root = y
	} else if x == x.parent.left {
		x.parent.left = y
	} else {
		x.parent.right = y
	}
	y.left = x
	x.parent = y
}

func (t *RedBlackTree) rotateRight(x *Node) {
	y := x.left
	x.left = y.right
	if y.right != nil {
		y.right.parent = x
	}
	y.parent = x.parent
	if x.parent == nil {
		t.root = y
	} else if x == x.parent.right {
		x.parent.right = y
	} else {
		x.parent.left = y
	}
	y.right = x
	x.parent = y
}

func (t *RedBlackTree) fixInsert(z *Node) {
	for t.colorOf(t.parentOf(z)) == RED {
		p := t.parentOf(z)
		g := t.grandparentOf(z)
		u := t.uncleOf(z)
		if t.colorOf(u) == RED {
			p.color = BLACK
			u.color = BLACK
			g.color = RED
			z = g
		} else if p == g.left {
			if z == p.right {
				z = p
				t.rotateLeft(z)
				p = t.parentOf(z)
			}
			p.color = BLACK
			g.color = RED
			t.rotateRight(g)
		} else {
			if z == p.left {
				z = p
				t.rotateRight(z)
				p = t.parentOf(z)
			}
			p.color = BLACK
			g.color = RED
			t.rotateLeft(g)
		}
	}
	t.root.color = BLACK
}

func (t *RedBlackTree) insert(key int) {
	var y *Node
	x := t.root
	for x != nil {
		if key == x.key {
			return
		}
		y = x
		if key < x.key {
			x = x.left
		} else {
			x = x.right
		}
	}
	z := &Node{key: key, color: RED}
	z.parent = y
	if y == nil {
		t.root = z
	} else if key < y.key {
		y.left = z
	} else {
		y.right = z
	}
	t.fixInsert(z)
}

func (t *RedBlackTree) preorder(n *Node) {
	if n == nil {
		return
	}
	c := "(B)"
	if n.color == RED {
		c = "(R)"
	}
	fmt.Printf(" %d%s", n.key, c)
	t.preorder(n.left)
	t.preorder(n.right)
}

func (t *RedBlackTree) inorder(n *Node) {
	if n == nil {
		return
	}
	t.inorder(n.left)
	fmt.Printf(" %d", n.key)
	t.inorder(n.right)
}

func main() {
	tree := &RedBlackTree{}
	keys := []int{10, 20, 30, 15, 12}
	for _, key := range keys {
		tree.insert(key)
		fmt.Printf("after %d:", key)
		tree.preorder(tree.root)
		fmt.Println()
	}
	fmt.Print("sorted:")
	tree.inorder(tree.root)
	fmt.Println()
}

```

- `colorOf` returns black for a null pointer. That one line is rule 3, so a NIL never needs a real node.
- `uncleOf` returns the other child of the grandparent. It returns null when there is no grandparent.
- `rotateLeft` and `rotateRight` fix the child links and the parent links together. When x was the root, the lifted node becomes the new `root`.
- The `while` loop in `fixInsert` runs as long as the parent of z is red. That is the only rule an insert can break.
- Red uncle: three colour changes, then z jumps to the grandparent and the loop checks again higher up.
- Black uncle: the inner `if` handles the triangle with a rotation at the parent. Then a recolour and a rotation at the grandparent finish the line case. The parent of z is now black, so the loop ends.
- The line after the loop paints the root black. It must always run, because the red uncle case can leave the root red. That happened when 15 was inserted.
- Output: after 12 the program prints `after 12: 20(B) 12(B) 10(R) 15(R) 30(B)` and then `sorted: 10 12 15 20 30`. Both match the dry run.

## 9. Ordered Sets in Standard Libraries

You will rarely write this tree from scratch in an interview. You will use it through a library all the time. Most ordered containers are red black trees inside.

| Language | Ordered set | Ordered map | Smallest key ≥ x |
|---|---|---|---|
| C++ | `std::set` | `std::map` | `lower_bound(x)` |
| Java | `TreeSet` | `TreeMap` | `ceiling(x)` |
| C# | `SortedSet` | `SortedDictionary` | `GetViewBetween(x, Max).Min` |
| Python | none built in | none built in | `bisect` on a sorted list |
| Go | none built in | none built in | write your own tree |

The C++ standard does not demand a red black tree, but GCC, Clang and MSVC all use one. Java documents `TreeMap` as a red black tree. In C#, `SortedSet` is one too.

These containers give O(log n) insert, erase and search. Walking from the smallest key to the largest gives sorted order in O(n). A hash set cannot answer "smallest key ≥ x" quickly, because it keeps no order at all.

For example, in the dry run tree the smallest key ≥ 13 is 15. The search visits 20, then 12, then 15 and stops. That is one path from the root, so it costs O(log n).

## 10. Red Black Tree vs AVL Tree

An **AVL tree** is another self balancing BST. For every node it keeps the heights of the two subtrees within 1 of each other. That rule is stricter, so the tree is shorter but needs more repair work.

| Feature | Red black tree | AVL tree |
|---|---|---|
| Height bound | ≤ 2 log2(n + 1) | about 1.44 log2(n) |
| Rotations per insert | at most 2 | one single or one double |
| Rotations per delete | at most 3 | up to O(log n) |
| Extra data per node | one colour bit | a height or balance factor |
| Good fit | many inserts and deletes | lookups far more than updates |

Both trees give O(log n) for every operation. The difference is in the constant. An AVL search is a little faster because the tree is shorter. A red black insert or delete does less restructuring, and many inserts finish with recolouring only.

General purpose libraries face a lot of inserts and deletes. That is why C++, Java and C# chose the red black tree for their ordered containers.

## 11. Time and Space Complexity

Every operation walks one path from the root and does O(1) work per level. The height is at most 2 log2(n + 1), so each one costs O(log n).

| Operation | Time | Space | Why |
|---|---|---|---|
| Search | O(log n) | O(1) | one path of height ≤ 2 log2(n + 1) |
| Insert | O(log n) | O(1) | walk down, recolour up, at most 2 rotations |
| Delete | O(log n) | O(1) | walk down, fix up, at most 3 rotations |
| Smallest key ≥ x | O(log n) | O(1) | one path, keep the best key seen |
| Inorder walk | O(n) | O(log n) | each node once, recursion depth h |
| Whole tree | none | O(n) | n nodes, one colour field each |

In the insert fixup the red uncle case moves z up two levels each time. So it runs at most about h ÷ 2 times. The rotations happen at most twice per insert, so they add only O(1).

The tree itself takes O(n) space. The colour is one extra field per node. The insert uses O(1) extra space because both the walk down and the fixup are loops, not recursion.

## 12. Common Mistakes

These are the bugs beginners hit most often with red black trees.

- **Forgetting to paint the root black.** The red uncle case can leave a red root. Fix: paint the root black after the loop every time, not only after a rotation.
- **Reading the colour of a null pointer.** Reading the colour of a NIL uncle crashes in most languages. Fix: read every colour through `colorOf`, which returns black for null.
- **Mixing up the two uncle cases.** A red uncle needs a recolour. A black or NIL uncle needs a rotation. Fix: test the uncle colour first and the shape second.
- **Skipping the straighten step.** In the triangle case one rotation at G leaves two reds touching. Fix: rotate at P first, move z to the old P and then do the line case.
- **Missing a parent pointer in a rotation.** The fixup walks up through parent links. Fix: update the parent of the moved subtree, both rotated nodes and the link from above. Set the root when x was the root.
- **Treating delete as a mirror of insert.** Removing a black node makes some paths one black short, which an insert never does. Fix: learn the delete fixup on its own. It has four cases, each with a mirror image.

## 13. When To Use It

Look for these signals in the problem statement.

- You need the keys in **sorted order** while they keep changing.
- You need the **smallest key ≥ x** or the **largest key ≤ x**. These are called ceiling and floor.
- You need the current **minimum or maximum** and must also delete keys from the middle, which a heap cannot do quickly.
- Inserts and deletes are mixed with queries. A sorted array would cost O(n) per insert, which is too slow.

![Decision: no sorted order needed means hash set. Sorted order with no changes means sorted array with binary search. Sorted order with changes means red black tree](images/bst-ordered-set-red-black-tree/14-when-to-use-b1b1d5a6.png)

*Pick a red black tree when you need sorted keys that keep changing.*

### Classic Problems

- Contains Duplicate III, LeetCode 220 (ceiling lookup in an ordered set)
- My Calendar I, LeetCode 729 (floor and ceiling of booked start times)
- Sliding Window Median, LeetCode 480 (two ordered multisets)
- Stock Price Fluctuation, LeetCode 2034 (ordered map from price to count)
- Data Stream as Disjoint Intervals, LeetCode 352 (ordered map of intervals)

## 14. Key Takeaways

- A red black tree is a BST where each node is red or black and five colour rules always hold.
- Two rules do the real work. Every path meets the same number of black nodes and no red node has a red child. So the longest path is at most twice the shortest.
- The height is at most 2 log2(n + 1). So every search and every insert costs O(log n).
- A new node is always red. Only a red parent causes a problem.
- Red uncle: recolour and move up. Black uncle: one rotation for a line or two for a triangle, and then stop.
- Always paint the root black at the end of an insert.
- `std::set`, `std::map`, `TreeSet`, `TreeMap` and `SortedSet` are red black trees. Use them when you need sorted keys with fast updates.

## Related Problems

| # | Problem | Difficulty | Solution |
|---|---|---|---|
| 1 | [Count of Smaller Numbers After Self](https://leetcode.com/problems/count-of-smaller-numbers-after-self/) | Hard | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Sorting/count-of-smaller-numbers-after-self.md) |
| 2 | [Contains Duplicate III](https://leetcode.com/problems/contains-duplicate-iii/) | Hard | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Bst%20Ordered%20Set/contains-duplicate-iii.md) |
| 3 | [My Calendar I](https://leetcode.com/problems/my-calendar-i/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Bst%20Ordered%20Set/my-calendar-i.md) |
