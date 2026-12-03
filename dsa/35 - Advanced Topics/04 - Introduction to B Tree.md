# Introduction to B Tree

*Advanced Topics › B Tree*

> The wide, shallow, self balancing tree that powers databases and file systems

Source: https://algorithmxlr8.io/dsa-topic/advanced-topics-b-tree

🎬 Video lesson: [watch the animation](https://media.algorithmxlr8.io/dsa/advanced-topics-b-tree-2b45070420e9dd5e56e9.mp4)

[![Video lesson](images/advanced-topics-b-tree/video-poster.webp)](https://media.algorithmxlr8.io/dsa/advanced-topics-b-tree-2b45070420e9dd5e56e9.mp4)

## Introduction

A **B-tree** is a search tree where each node holds many sorted keys and has many children. Because every node is wide, the tree stays short even when it stores millions of keys.

Think of the card cabinet in an old library. The label on each drawer tells you which range of books it covers. One look at the labels sends you to the right drawer. Inside it the cards send you to the right shelf.

B-trees were built for data on disk, where reading one block is very slow compared to memory. Almost every database index and many file systems use a B-tree or its cousin the B+ tree. Interviewers bring it up whenever the talk turns to how a database index works.

After this doc you will be able to search, insert into and delete from a B-tree by hand and write the code for it.

![A root node holding 20 and 40 with three children: 10, then 30, then 50, 60 and 70](images/advanced-topics-b-tree/01-overview-c961d178.png)

*A node with 2 keys has 3 children. Each child covers one range of keys.*

## 1. The Problem It Solves

Say a table has 1,000,000 rows stored on disk. We want to find one row by its key quickly. We also want range questions such as all keys between 300 and 400.

### The Naive Way

A sorted array on disk allows binary search. But inserting a new key means shifting about half of the array, which costs O(n) for every insert.

A balanced **binary search tree** (BST) fixes the insert cost. Each node holds one key and has at most two children. Search, insert and delete all take O(log n) steps.

### Why a Binary Tree Is Slow on Disk

A balanced BST with 1,000,000 keys is about 20 levels deep, because 2²⁰ is about one million. Each level is a different node. On disk each node usually sits in a different block, so one search can cost about 20 disk reads.

A random read from a hard disk takes around 10 milliseconds. A read from memory takes around 100 nanoseconds, so the disk is about 100,000 times slower. Even a fast SSD is roughly a thousand times slower than memory.

![One million keys on disk: a balanced BST needs about 20 levels and 20 disk reads, a B-tree with 201 children per node needs 3 levels and 3 disk reads](images/advanced-topics-b-tree/02-bst-vs-btree-2ebd48e2.png)

*With 1,000,000 keys a BST needs about 20 disk reads per search. A B-tree with 201 children per node needs 3.*

So the real cost of a search on disk is the number of nodes we read. The number of comparisons hardly matters.

## 2. The Core Idea

Make each node big. If one node fills a whole disk block, it can hold hundreds of keys. Reading it costs one disk read, and comparing keys inside it happens in fast memory.

A node with k sorted keys has k + 1 children. The keys cut the number line into k + 1 ranges and each child holds exactly one range.

![Node 10, 20 with three children for keys below 10, keys between 10 and 20 and keys above 20. The middle child 12, 15, 18 is highlighted](images/advanced-topics-b-tree/03-core-idea-7c4f5290.png)

*15 lies between 10 and 20, so the search goes to the middle child.*

Take the node 10 | 20. A key less than 10 lives in the left child. A key between 10 and 20 lives in the middle child. A key greater than 20 lives in the right child.

To find 15 we compare it with 10 and 20 and go to the middle child. The other two children are never read.

> 💡 **More children per node means fewer levels.** Each node we read narrows the search to one of k + 1 ranges instead of one of 2.

Why does this keep the tree short? Take nodes with 200 keys and 201 children. Level 1 has 1 node, level 2 has 201 nodes and level 3 has 40,401 nodes. Those three levels store 200 × 40,603 = 8,120,600 keys, so one million keys fit easily.

The tree also stays **balanced**, which means every leaf is at the same depth. No search is ever slower than another. The next section gives the rules that make this true.

## 3. The Rules of a B-Tree

A B-tree is described by its **minimum degree** `t`, a whole number of at least 2. The value of t sets how empty or how full a node may be.

- Every node except the root holds at least **t − 1** keys. The root may hold just 1 key.
- Every node holds at most **2t − 1** keys. A node with 2t − 1 keys is called **full**.
- Keys inside a node are sorted from left to right.
- An internal node with k keys has exactly k + 1 children. A **leaf** is a node with no children.
- All leaves are at the same depth.

### Limits for a Few Values of t

| t | Keys per node (not root) | Children per internal node (not root) |
|---|---|---|
| 2 | 1 to 3 | 2 to 4 |
| 3 | 2 to 5 | 3 to 6 |
| 100 | 99 to 199 | 100 to 200 |

Every example in this doc uses `t = 2`. So a node holds 1 to 3 keys, and a node with 3 keys is full.

Some books describe a B-tree by its **order** m instead. The order is the largest number of children a node may have. A tree with t = 2 has order 2t = 4.

> 💡 **A B-tree grows and shrinks only at the root.** Insert splits nodes that are too full and delete borrows or merges when a node is too empty. So all leaves always stay at the same depth.

> **Note:** Nodes are usually only part full, and that is normal. The minimum of t − 1 keys only stops nodes from getting too empty, which keeps the height small.

## 4. Searching in a B-Tree

Search works like BST search. The only change is that at each node we compare the key with several keys instead of one.

### The Search Rule

- Scan the keys of the node from left to right. Stop at the first index `i` where `key ≤ keys[i]`, or at the end.
- If `keys[i] == key`, the key is in this node.
- If the node is a leaf, the key is not in the tree.
- Otherwise go to `children[i]` and repeat.

Why `children[i]`? Every key before position i is smaller than our key and `keys[i]` is bigger. So our key sits in the range between them, and that range belongs to child i.

### Search for 70

We use the tree that section 6 builds by inserting 10, 20, 30, 40, 50, 60, 70, 80 and 90 with t = 2.

![Search path from root 40 to node 60 and then to the leaf 70, 80, 90 where 70 is found](images/advanced-topics-b-tree/04-search-70-4f9bc051.png)

*Searching for 70 reads only 3 nodes: 40, then 60, then the leaf.*

| Step | Node | Compare | Result |
|---|---|---|---|
| 1 | 40 | 70 > 40, end of keys so i = 1 | go to child 1, node 60 |
| 2 | 60 | 70 > 60, end of keys so i = 1 | go to child 1, leaf 70 80 90 |
| 3 | 70 80 90 | 70 ≤ 70 at i = 0 | **found** |

### Search for 35

At the root 40 we have 35  20, so i = 1 and we go to the leaf 30.

At the leaf 30 we have 35 > 30 and we run out of keys. The node is a leaf, so 35 is **not found**.

Both searches read 3 nodes, one per level. A search never reads more nodes than the tree has levels.

## 5. Insertion and Splitting

A new key always goes into a leaf in its sorted place. The only trouble is a leaf that is already full.

### Splitting a Full Node

To **split** a full node with 2t − 1 keys, take its middle key. This key is called the **median** and it moves up into the parent. The t − 1 keys on its left stay in the old node. The t − 1 keys on its right go to a new node.

![Full node 10, 20, 30 splits. 20 moves up with 10 as its left child and 30 as its right child](images/advanced-topics-b-tree/05-split-fb0ab35b.png)

*With t = 2 a full node has 3 keys. The middle key 20 moves up.*

With t = 2 the full node 10 | 20 | 30 has median 20. After the split 10 and 30 sit in two separate nodes with 1 key each. The parent gains the key 20 and one more child pointer.

If the full node is internal, its children are shared out too. The first t children stay with the left half and the last t go with the right half.

### Split on the Way Down

The median needs room in the parent. But what if the parent is full too? To avoid climbing back up, we split every full node we meet **on the way down**, before we enter it. Then the parent of a node we split always has space.

- If the root is full, make a new empty root and put the old root under it. Then split the old root. This is the only step that makes the tree taller.
- At an internal node find the child `i` where the key belongs.
- If that child is full, split it first. The median lands at `keys[i]` of the current node. If the new key is greater than this median, move to child i + 1.
- Go down into the child and repeat. At the leaf insert the key in sorted order.

> 💡 **Split a full node before you enter it.** Then a split never has to travel back up the tree.

Height grows only when the root splits. The new root sits above every old node. So all leaves move one level deeper together and stay at the same depth.

## 6. Step by Step Example

Let us insert 10, 20, 30, 40, 50, 60, 70, 80 and 90 one by one into an empty B-tree with `t = 2`. A node is full when it has 3 keys.

### Fill the First Node

The tree is empty, so 10 becomes the root. Then 20 and 30 go into the same node in sorted order. The root is now 10 | 20 | 30. It is a leaf and it is full.

### Insert 40 With a Root Split

The root is full, so we split it before going down. The median 20 moves up into a new root. 10 becomes its left child and 30 its right child.

Now 40 > 20, so we go right and put 40 next to 30.

![Root 20 with two leaves: 10 on the left and 30, 40 on the right](images/advanced-topics-b-tree/06-insert-40-746d1745.png)

*The full root split and 20 became the new root. Then 40 joined 30.*

### Insert 50 and 60

50 > 20, so it goes into the leaf 30 | 40. That leaf becomes 30 | 40 | 50 and is now full.

For 60 we stand at the root 20 and look at child 1. It is the full leaf 30 | 40 | 50, so we split it first. 40 moves up and the root becomes 20 | 40. Now 60 > 40, so we go to the new right leaf and it becomes 50 | 60.

![Root 20, 40 with three leaves: 10, then 30, then 50, 60](images/advanced-topics-b-tree/07-insert-60-36fd102a.png)

*The leaf 30 | 40 | 50 split and 40 went up. Then 60 joined 50.*

### Insert 70 and 80

70 > 40, so it goes into the leaf 50 | 60. That leaf becomes 50 | 60 | 70 and is full.

For 80 the root 20 | 40 is not full. The child for 80 is the full leaf 50 | 60 | 70, so we split it. 60 moves up and the root becomes 20 | 40 | 60. Then 80 > 60, so it joins 70 in the leaf 70 | 80.

![Root 20, 40, 60 with four leaves: 10, then 30, then 50, then 70, 80](images/advanced-topics-b-tree/08-insert-80-ac508074.png)

*60 went up and 80 joined 70. The root now holds 3 keys and is full.*

### Insert 90 With a Second Root Split

The root 20 | 40 | 60 is full, so we split it before going down. Its median 40 moves up into a brand new root. Node 20 keeps the children 10 and 30. Node 60 keeps the children 50 and 70 | 80.

Then 90 > 40 takes us to node 60, and 90 > 60 takes us to the leaf 70 | 80. It has space, so it becomes 70 | 80 | 90.

![New root 40 with children 20 and 60. Under 20 are leaves 10 and 30. Under 60 are leaves 50 and 70, 80, 90](images/advanced-topics-b-tree/09-insert-90-00336618.png)

*The root split again. The tree grew to 3 levels with every leaf at the same depth.*

| Insert | Split before going down | Tree after (levels from top) |
|---|---|---|
| 10 | none | [10] |
| 20 | none | [10 20] |
| 30 | none | [10 20 30] |
| 40 | root 10 20 30 → 20 up | [20]   [10] [30 40] |
| 50 | none | [20]   [10] [30 40 50] |
| 60 | leaf 30 40 50 → 40 up | [20 40]   [10] [30] [50 60] |
| 70 | none | [20 40]   [10] [30] [50 60 70] |
| 80 | leaf 50 60 70 → 60 up | [20 40 60]   [10] [30] [50] [70 80] |
| 90 | root 20 40 60 → 40 up | [40]   [20] [60]   [10] [30] [50] [70 80 90] |

The final tree is the one we searched in section 4. The code in section 8 prints exactly these three levels.

> **Note:** Keys in increasing order are the worst case for a plain BST. It would turn into a chain 9 levels deep. The B-tree stayed at 3 levels with every leaf at the same depth.

## 7. Deletion and Merging

Deletion has to protect the minimum rule. With t = 2 every node except the root needs at least 1 key. A node that drops below the minimum is called **underfull**.

We start from the tree built in section 6 and delete 90, then 50, then 10.

### Delete From a Leaf With Spare Keys

If the leaf has more than t − 1 keys, just remove the key. Deleting 90 from the leaf 70 | 80 | 90 leaves 70 | 80. Nothing else changes.

### Delete From an Internal Node

A key in an internal node separates two children, so we cannot simply drop it. Replace it with its **predecessor**, which is the largest key in its left subtree. Then delete the predecessor from its leaf.

For example, deleting 40 from the root would copy 30 up into the root and then remove 30 from its leaf. The **successor** works too. It is the smallest key in the right subtree. Either way the real removal happens in a leaf.

### Borrow From a Sibling

Now delete 50. Its leaf holds only 1 key, which is the minimum. After removing 50 the leaf is empty and underfull.

![Tree after deleting 90. The leaf 50 is marked for deletion and its sibling 70, 80 is marked as having a spare key](images/advanced-topics-b-tree/10-delete-start-f1442624.png)

*The leaf 50 has no spare key, but its sibling 70 | 80 has one.*

Look at a **sibling**, a neighbouring node with the same parent. The right sibling 70 | 80 has 2 keys, which is more than the minimum. So we **borrow**.

The parent key 60 moves down into the empty leaf. The sibling's smallest key 70 moves up into the parent in place of 60.

![Node 70 is now the parent with leaves 60 and 80. 60 came down from the parent and 70 came up from the sibling](images/advanced-topics-b-tree/11-delete-borrow-85b07eb5.png)

*60 came down into the empty leaf and 70 went up to the parent.*

Why go through the parent? Moving 70 straight across would break the order, because 70 is larger than the parent key 60. The rotation keeps every key inside its correct range.

### Merge With a Sibling

Now delete 10. Its leaf becomes empty. The only sibling is 30 and it has just 1 key, so it cannot lend one. So we **merge**. The empty leaf, the parent key 20 and the sibling 30 join into one leaf 20 | 30.

The parent lost its only key and is now underfull too. Its sibling 70 also has just 1 key, so we merge again. The parent, the root key 40 and the sibling 70 join into the node 40 | 70. Its children are 20 | 30, then 60 and then 80.

The root has no keys left. Its only child 40 | 70 becomes the new root, and the tree drops from 3 levels to 2.

![Root 40, 70 with three leaves: 20, 30, then 60, then 80](images/advanced-topics-b-tree/12-delete-merge-411c7bd6.png)

*Two merges pulled 20 and 40 down. The empty root was removed.*

| Delete | Problem | Fix | Result |
|---|---|---|---|
| 90 | none, leaf keeps 2 keys | just remove it | leaf 70 80 |
| 50 | leaf is empty | borrow: 60 down, 70 up | node 70 over leaves 60 and 80 |
| 10 | leaf is empty, sibling has 1 key | merge 20 down, then merge 40 down | root 40 70 over leaves 20 30, 60 and 80 |

> 💡 **Borrow if a sibling has a spare key. Otherwise merge.** A merge pulls one key down from the parent, so the parent may need fixing next.

> **Note:** Here we fix underfull nodes on the way back up, which is easiest to follow by hand. Many textbooks fix nodes on the way down instead, just like the insert code. Both use the same borrow and merge moves and keep the same rules.

## 8. Code Implementation

The program builds the tree from section 6 and searches it. `search` returns the node that holds the key, or null if the key is missing. `insert` adds a key with the split on the way down rule. `printLevels` prints one level of the tree per line.

C# uses PascalCase names and Python uses snake_case names such as `insert_non_full`. Deletion is left out to keep the code short. It follows the borrow and merge cases from section 7.

**cpp**

```cpp
#include <iostream>
#include <queue>
#include <vector>
using namespace std;

struct BTreeNode {
    vector<int> keys;
    vector<BTreeNode*> children;
    bool leaf;
    BTreeNode(bool isLeaf) : leaf(isLeaf) {}
};

BTreeNode* search(BTreeNode* node, int key) {
    if (node == nullptr) return nullptr;
    int i = 0;
    while (i < (int)node->keys.size() && key > node->keys[i]) i++;
    if (i < (int)node->keys.size() && node->keys[i] == key) return node;
    if (node->leaf) return nullptr;
    return search(node->children[i], key);
}

class BTree {
public:
    int t;
    BTreeNode* root;

    BTree(int minDegree) : t(minDegree), root(nullptr) {}

    void splitChild(BTreeNode* parent, int i) {
        BTreeNode* full = parent->children[i];
        BTreeNode* right = new BTreeNode(full->leaf);
        int median = full->keys[t - 1];
        right->keys.assign(full->keys.begin() + t, full->keys.end());
        full->keys.resize(t - 1);
        if (!full->leaf) {
            right->children.assign(full->children.begin() + t, full->children.end());
            full->children.resize(t);
        }
        parent->keys.insert(parent->keys.begin() + i, median);
        parent->children.insert(parent->children.begin() + i + 1, right);
    }

    void insertNonFull(BTreeNode* node, int key) {
        int i = 0;
        while (i < (int)node->keys.size() && key > node->keys[i]) i++;
        if (node->leaf) {
            node->keys.insert(node->keys.begin() + i, key);
            return;
        }
        if ((int)node->children[i]->keys.size() == 2 * t - 1) {
            splitChild(node, i);
            if (key > node->keys[i]) i++;
        }
        insertNonFull(node->children[i], key);
    }

    void insert(int key) {
        if (root == nullptr) {
            root = new BTreeNode(true);
            root->keys.push_back(key);
            return;
        }
        if ((int)root->keys.size() == 2 * t - 1) {
            BTreeNode* newRoot = new BTreeNode(false);
            newRoot->children.push_back(root);
            splitChild(newRoot, 0);
            root = newRoot;
        }
        insertNonFull(root, key);
    }

    void printLevels() {
        queue<BTreeNode*> q;
        q.push(root);
        int level = 0;
        while (!q.empty()) {
            int count = q.size();
            cout << "Level " << level << ":";
            for (int c = 0; c < count; c++) {
                BTreeNode* node = q.front();
                q.pop();
                cout << " [";
                for (int j = 0; j < (int)node->keys.size(); j++) {
                    if (j > 0) cout << " ";
                    cout << node->keys[j];
                }
                cout << "]";
                for (BTreeNode* child : node->children) q.push(child);
            }
            cout << "\n";
            level++;
        }
    }
};

int main() {
    BTree tree(2);
    int keys[] = {10, 20, 30, 40, 50, 60, 70, 80, 90};
    for (int key : keys) tree.insert(key);
    tree.printLevels();
    int queries[] = {70, 35};
    for (int key : queries) {
        if (search(tree.root, key) != nullptr) cout << key << " found\n";
        else cout << key << " not found\n";
    }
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
    static BTreeNode search(BTreeNode node, int key) {
        if (node == null) return null;
        int i = 0;
        while (i < node.keys.size() && key > node.keys.get(i)) i++;
        if (i < node.keys.size() && node.keys.get(i) == key) return node;
        if (node.leaf) return null;
        return search(node.children.get(i), key);
    }

    public static void main(String[] args) {
        BTree tree = new BTree(2);
        int[] keys = {10, 20, 30, 40, 50, 60, 70, 80, 90};
        for (int key : keys) tree.insert(key);
        tree.printLevels();
        int[] queries = {70, 35};
        for (int key : queries) {
            if (search(tree.root, key) != null) System.out.println(key + " found");
            else System.out.println(key + " not found");
        }
    }
}

class BTreeNode {
    List<Integer> keys = new ArrayList<>();
    List<BTreeNode> children = new ArrayList<>();
    boolean leaf;

    BTreeNode(boolean leaf) {
        this.leaf = leaf;
    }
}

class BTree {
    int t;
    BTreeNode root;

    BTree(int minDegree) {
        t = minDegree;
        root = null;
    }

    void splitChild(BTreeNode parent, int i) {
        BTreeNode full = parent.children.get(i);
        BTreeNode right = new BTreeNode(full.leaf);
        int median = full.keys.get(t - 1);
        right.keys.addAll(full.keys.subList(t, full.keys.size()));
        full.keys.subList(t - 1, full.keys.size()).clear();
        if (!full.leaf) {
            right.children.addAll(full.children.subList(t, full.children.size()));
            full.children.subList(t, full.children.size()).clear();
        }
        parent.keys.add(i, median);
        parent.children.add(i + 1, right);
    }

    void insertNonFull(BTreeNode node, int key) {
        int i = 0;
        while (i < node.keys.size() && key > node.keys.get(i)) i++;
        if (node.leaf) {
            node.keys.add(i, key);
            return;
        }
        if (node.children.get(i).keys.size() == 2 * t - 1) {
            splitChild(node, i);
            if (key > node.keys.get(i)) i++;
        }
        insertNonFull(node.children.get(i), key);
    }

    void insert(int key) {
        if (root == null) {
            root = new BTreeNode(true);
            root.keys.add(key);
            return;
        }
        if (root.keys.size() == 2 * t - 1) {
            BTreeNode newRoot = new BTreeNode(false);
            newRoot.children.add(root);
            splitChild(newRoot, 0);
            root = newRoot;
        }
        insertNonFull(root, key);
    }

    void printLevels() {
        Queue<BTreeNode> q = new ArrayDeque<>();
        q.add(root);
        int level = 0;
        while (!q.isEmpty()) {
            int count = q.size();
            StringBuilder line = new StringBuilder("Level " + level + ":");
            for (int c = 0; c < count; c++) {
                BTreeNode node = q.poll();
                line.append(" [");
                for (int j = 0; j < node.keys.size(); j++) {
                    if (j > 0) line.append(" ");
                    line.append(node.keys.get(j));
                }
                line.append("]");
                q.addAll(node.children);
            }
            System.out.println(line);
            level++;
        }
    }
}

```

**python**

```python
from collections import deque


class BTreeNode:
    def __init__(self, leaf):
        self.keys = []
        self.children = []
        self.leaf = leaf


def search(node, key):
    if node is None:
        return None
    i = 0
    while i < len(node.keys) and key > node.keys[i]:
        i += 1
    if i < len(node.keys) and node.keys[i] == key:
        return node
    if node.leaf:
        return None
    return search(node.children[i], key)


class BTree:
    def __init__(self, min_degree):
        self.t = min_degree
        self.root = None

    def split_child(self, parent, i):
        t = self.t
        full = parent.children[i]
        right = BTreeNode(full.leaf)
        median = full.keys[t - 1]
        right.keys = full.keys[t:]
        full.keys = full.keys[:t - 1]
        if not full.leaf:
            right.children = full.children[t:]
            full.children = full.children[:t]
        parent.keys.insert(i, median)
        parent.children.insert(i + 1, right)

    def insert_non_full(self, node, key):
        i = 0
        while i < len(node.keys) and key > node.keys[i]:
            i += 1
        if node.leaf:
            node.keys.insert(i, key)
            return
        if len(node.children[i].keys) == 2 * self.t - 1:
            self.split_child(node, i)
            if key > node.keys[i]:
                i += 1
        self.insert_non_full(node.children[i], key)

    def insert(self, key):
        if self.root is None:
            self.root = BTreeNode(True)
            self.root.keys.append(key)
            return
        if len(self.root.keys) == 2 * self.t - 1:
            new_root = BTreeNode(False)
            new_root.children.append(self.root)
            self.split_child(new_root, 0)
            self.root = new_root
        self.insert_non_full(self.root, key)

    def print_levels(self):
        q = deque([self.root])
        level = 0
        while q:
            line = "Level " + str(level) + ":"
            for _ in range(len(q)):
                node = q.popleft()
                line += " [" + " ".join(str(k) for k in node.keys) + "]"
                q.extend(node.children)
            print(line)
            level += 1


if __name__ == "__main__":
    tree = BTree(2)
    for key in [10, 20, 30, 40, 50, 60, 70, 80, 90]:
        tree.insert(key)
    tree.print_levels()
    for key in [70, 35]:
        if search(tree.root, key) is not None:
            print(key, "found")
        else:
            print(key, "not found")

```

**csharp**

```csharp
using System;
using System.Collections.Generic;

class BTreeNode
{
    public List<int> Keys = new List<int>();
    public List<BTreeNode> Children = new List<BTreeNode>();
    public bool Leaf;

    public BTreeNode(bool leaf)
    {
        Leaf = leaf;
    }
}

class BTree
{
    public int T;
    public BTreeNode Root;

    public BTree(int minDegree)
    {
        T = minDegree;
        Root = null;
    }

    public void SplitChild(BTreeNode parent, int i)
    {
        BTreeNode full = parent.Children[i];
        BTreeNode right = new BTreeNode(full.Leaf);
        int median = full.Keys[T - 1];
        right.Keys.AddRange(full.Keys.GetRange(T, full.Keys.Count - T));
        full.Keys.RemoveRange(T - 1, full.Keys.Count - (T - 1));
        if (!full.Leaf)
        {
            right.Children.AddRange(full.Children.GetRange(T, full.Children.Count - T));
            full.Children.RemoveRange(T, full.Children.Count - T);
        }
        parent.Keys.Insert(i, median);
        parent.Children.Insert(i + 1, right);
    }

    public void InsertNonFull(BTreeNode node, int key)
    {
        int i = 0;
        while (i < node.Keys.Count && key > node.Keys[i]) i++;
        if (node.Leaf)
        {
            node.Keys.Insert(i, key);
            return;
        }
        if (node.Children[i].Keys.Count == 2 * T - 1)
        {
            SplitChild(node, i);
            if (key > node.Keys[i]) i++;
        }
        InsertNonFull(node.Children[i], key);
    }

    public void Insert(int key)
    {
        if (Root == null)
        {
            Root = new BTreeNode(true);
            Root.Keys.Add(key);
            return;
        }
        if (Root.Keys.Count == 2 * T - 1)
        {
            BTreeNode newRoot = new BTreeNode(false);
            newRoot.Children.Add(Root);
            SplitChild(newRoot, 0);
            Root = newRoot;
        }
        InsertNonFull(Root, key);
    }

    public void PrintLevels()
    {
        Queue<BTreeNode> q = new Queue<BTreeNode>();
        q.Enqueue(Root);
        int level = 0;
        while (q.Count > 0)
        {
            int count = q.Count;
            string line = "Level " + level + ":";
            for (int c = 0; c < count; c++)
            {
                BTreeNode node = q.Dequeue();
                line += " [" + string.Join(" ", node.Keys) + "]";
                foreach (BTreeNode child in node.Children) q.Enqueue(child);
            }
            Console.WriteLine(line);
            level++;
        }
    }
}

class Program
{
    static BTreeNode Search(BTreeNode node, int key)
    {
        if (node == null) return null;
        int i = 0;
        while (i < node.Keys.Count && key > node.Keys[i]) i++;
        if (i < node.Keys.Count && node.Keys[i] == key) return node;
        if (node.Leaf) return null;
        return Search(node.Children[i], key);
    }

    static void Main()
    {
        BTree tree = new BTree(2);
        int[] keys = { 10, 20, 30, 40, 50, 60, 70, 80, 90 };
        foreach (int key in keys) tree.Insert(key);
        tree.PrintLevels();
        int[] queries = { 70, 35 };
        foreach (int key in queries)
        {
            if (Search(tree.Root, key) != null) Console.WriteLine(key + " found");
            else Console.WriteLine(key + " not found");
        }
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

type BTreeNode struct {
	keys     []int
	children []*BTreeNode
	leaf     bool
}

func search(node *BTreeNode, key int) *BTreeNode {
	if node == nil {
		return nil
	}
	i := 0
	for i < len(node.keys) && key > node.keys[i] {
		i++
	}
	if i < len(node.keys) && node.keys[i] == key {
		return node
	}
	if node.leaf {
		return nil
	}
	return search(node.children[i], key)
}

type BTree struct {
	t    int
	root *BTreeNode
}

func (b *BTree) splitChild(parent *BTreeNode, i int) {
	t := b.t
	full := parent.children[i]
	right := &BTreeNode{leaf: full.leaf}
	median := full.keys[t-1]
	right.keys = append([]int{}, full.keys[t:]...)
	full.keys = full.keys[:t-1]
	if !full.leaf {
		right.children = append([]*BTreeNode{}, full.children[t:]...)
		full.children = full.children[:t]
	}
	parent.keys = append(parent.keys, 0)
	copy(parent.keys[i+1:], parent.keys[i:])
	parent.keys[i] = median
	parent.children = append(parent.children, nil)
	copy(parent.children[i+2:], parent.children[i+1:])
	parent.children[i+1] = right
}

func (b *BTree) insertNonFull(node *BTreeNode, key int) {
	i := 0
	for i < len(node.keys) && key > node.keys[i] {
		i++
	}
	if node.leaf {
		node.keys = append(node.keys, 0)
		copy(node.keys[i+1:], node.keys[i:])
		node.keys[i] = key
		return
	}
	if len(node.children[i].keys) == 2*b.t-1 {
		b.splitChild(node, i)
		if key > node.keys[i] {
			i++
		}
	}
	b.insertNonFull(node.children[i], key)
}

func (b *BTree) insert(key int) {
	if b.root == nil {
		b.root = &BTreeNode{keys: []int{key}, leaf: true}
		return
	}
	if len(b.root.keys) == 2*b.t-1 {
		newRoot := &BTreeNode{children: []*BTreeNode{b.root}, leaf: false}
		b.splitChild(newRoot, 0)
		b.root = newRoot
	}
	b.insertNonFull(b.root, key)
}

func (b *BTree) printLevels() {
	q := []*BTreeNode{b.root}
	level := 0
	for len(q) > 0 {
		count := len(q)
		line := fmt.Sprintf("Level %d:", level)
		for c := 0; c < count; c++ {
			node := q[0]
			q = q[1:]
			parts := make([]string, len(node.keys))
			for j, k := range node.keys {
				parts[j] = fmt.Sprint(k)
			}
			line += " [" + strings.Join(parts, " ") + "]"
			q = append(q, node.children...)
		}
		fmt.Println(line)
		level++
	}
}

func main() {
	tree := &BTree{t: 2}
	for _, key := range []int{10, 20, 30, 40, 50, 60, 70, 80, 90} {
		tree.insert(key)
	}
	tree.printLevels()
	for _, key := range []int{70, 35} {
		if search(tree.root, key) != nil {
			fmt.Println(key, "found")
		} else {
			fmt.Println(key, "not found")
		}
	}
}

```

- `BTreeNode` stores the sorted `keys`, the `children` pointers and a `leaf` flag.
- `search` moves `i` to the first key that is ≥ the target. It returns the node on a match and returns null at a leaf. Otherwise it goes to `children[i]`.
- `splitChild(parent, i)` splits the full child at index i. The median `keys[t − 1]` goes up into `parent.keys[i]`. The keys after it move to the new node `right`, which becomes child i + 1.
- If the full child is internal, its last t children move to `right` as well. The left half keeps the first t children.
- `insertNonFull` assumes the node has room. At a leaf it inserts the key in its sorted place. At an internal node it splits a full child before entering it and moves to child i + 1 when the key is larger than the new median.
- `insert` handles a full root by making a new root above it and splitting the old one. That is the only place where the height grows.
- The program prints `Level 0: [40]`, then `Level 1: [20] [60]`, then `Level 2: [10] [30] [50] [70 80 90]`. After that it prints `70 found` and `35 not found`. This matches the dry run.

## 9. Time and Space Complexity

Let n be the number of keys and h the height, counted as the number of edges from the root to a leaf. Every operation walks one path from the root to a leaf, so its cost depends on h.

### Why the Height Stays Small

Every internal node except the root has at least t children. So the number of nodes grows at least t times with each level. This gives the bound h ≤ log base t of (n + 1) / 2.

We write this as O(log_t n), which means the logarithm of n to the base t. A bigger base gives a much smaller height.

| Keys n | Balanced BST levels | B-tree levels, t = 100, full nodes | B-tree levels, t = 100, worst case |
|---|---|---|---|
| 1,000,000 | 20 | 3 | 3 |
| 1,000,000,000 | 30 | 4 | 5 |

With t = 100 and one billion keys the bound gives h ≤ 4.35. So h is at most 4 edges, which is 5 levels. When the nodes are full the same keys fit in only 4 levels.

### Cost of Each Operation

| Operation | Time | Space | Why |
|---|---|---|---|
| Search | O(t log_t n) | O(log_t n) | one node per level, up to 2t − 1 keys scanned in each |
| Insert | O(t log_t n) | O(log_t n) | one path down, each split moves O(t) keys |
| Delete | O(t log_t n) | O(log_t n) | one path, each borrow or merge moves O(t) keys |
| Whole tree | none | O(n) | every node except the root is at least about half full |

The space column for the operations is the recursion stack, with one frame per level. A loop version of search needs only O(1) extra space.

On disk the number of node reads is what counts. Each operation reads only h + 1 nodes, which is O(log_t n). If we use binary search inside each node, the comparisons drop to O(log n) in total.

> **Note:** A BST and a B-tree both need O(log n) comparisons. The B-tree wins on disk because the base of its logarithm is large, so it reads far fewer nodes.

## 10. Common Mistakes

These are the slips beginners make most often with B-trees.

- **Mixing up order and minimum degree.** The order m is the largest number of children. The minimum degree t gives at most 2t − 1 keys. Fix: check which one a question uses before you count keys. With t = 2 a node holds at most 3 keys, which is order 4.
- **Applying the minimum to the root.** The root may hold 1 key even when t is large. Fix: apply the t − 1 minimum to every node except the root.
- **Moving the wrong key up in a split.** Fix: the median is `keys[t − 1]`. The left node keeps `keys[0]` to `keys[t − 2]` and the right node gets `keys[t]` onwards. Both halves get t − 1 keys.
- **Forgetting the children in a split.** Leaving them behind breaks the k + 1 children rule. Fix: when the full node is internal, move its last t children to the new right node.
- **Going into the wrong child after a split.** The median now sits at `keys[i]` of the current node. Fix: if the new key is greater than it, go to child i + 1.
- **Taking a key straight from a sibling during delete.** That breaks the sorted order. Fix: borrow through the parent. The parent key comes down and the sibling key goes up.

## 11. When To Use It

Look for these signals in a problem or a design question.

- The data is too large for memory and lives on disk or SSD.
- You need exact lookups and also **range queries**, such as all keys between 300 and 400 or the keys in sorted order.
- Inserts and deletes happen often, so a sorted array would be too slow to keep updated.
- The question asks how a database index or a file system finds data quickly.

![Decision chart: if data is too big for memory and order is needed, use a B-tree or B+ tree. Without order use a hash index on disk. In memory use a balanced BST for order or a hash table otherwise](images/advanced-topics-b-tree/13-when-to-use-2f82b203.png)

*Ask where the data lives and whether you need sorted order.*

### B-Tree vs BST vs Hash Table

| Structure | Lookup | Range queries | Best for |
|---|---|---|---|
| Hash table | O(1) average | no | exact lookups only |
| Balanced BST | O(log n) | yes | sorted data in memory |
| B-tree | O(log n), few disk reads | yes | sorted data on disk |

Most databases use a **B+ tree**. It is a variant that keeps every record in the leaves and links the leaves in a chain. Internal nodes hold only keys, so they fit more children. A range scan just walks along the leaf chain.

### Classic Problems

- Database indexes such as the default index in PostgreSQL and in MySQL InnoDB, both built on B-tree variants
- File systems such as NTFS, HFS+ and Btrfs. They keep directory data in B-tree style structures
- SQLite, which stores every table and index as a B-tree
- Implement B-tree insert and search, a common lab and interview question
- Design a key value store that supports range scans

## 12. Key Takeaways

- A B-tree is a balanced search tree whose nodes hold many sorted keys. A node with k keys has k + 1 children.
- With minimum degree t, every node except the root holds t − 1 to 2t − 1 keys. All leaves sit at the same depth.
- Search compares the key with the keys of a node and goes into the one child whose range contains it.
- Insert puts the key in a leaf. A full node splits and its median moves up. The tree grows taller only when the root splits.
- Delete borrows from a sibling with a spare key or merges with one. The tree gets shorter only when the root becomes empty.
- Every operation reads only O(log_t n) nodes. That is why databases and file systems use B-trees and B+ trees.
