# Introduction to B+ Tree

*Advanced Topics › B+ Tree*

> The B-tree variant that keeps all data in linked leaves, ideal for range queries

Source: https://algorithmxlr8.io/dsa-topic/advanced-topics-b-plus-tree

🎬 Video lesson: [watch the animation](https://media.algorithmxlr8.io/dsa/advanced-topics-b-plus-tree-cc2aa57b0f5e88cf0a99.mp4)

[![Video lesson](images/advanced-topics-b-plus-tree/video-poster.webp)](https://media.algorithmxlr8.io/dsa/advanced-topics-b-plus-tree-cc2aa57b0f5e88cf0a99.mp4)

## Introduction

A **B+ tree** is a balanced search tree that keeps all its data in the bottom row of nodes, called the **leaves**. The leaves are linked to each other in sorted order. The nodes above them hold only keys that act as signposts for a search.

Think of a thick dictionary. The guide words at the top of each page help you jump to the right page quickly. Once you are on that page you just keep reading and turning pages forward. In a B+ tree the upper nodes are the guide words and the linked leaves are the pages.

Almost every relational database stores its indexes as B+ trees. MySQL's InnoDB engine is one well known example, and file systems such as NTFS and XFS use them too. The question of why a database index uses a B+ tree is a favourite in database and system design interviews.

By the end of this doc you will be able to build a B+ tree by hand and explain why databases pick it.

![A B+ tree with root 40, index nodes 15 | 25 and 50, and five blue leaves 5 · 10, 15 · 20, 25 · 30, 40 · 45 and 50 · 55 linked left to right](images/advanced-topics-b-plus-tree/01-overview-d76a6b12.png)

*The tree we use in this doc. Grey nodes are the index and blue leaves hold the data.*

## 1. The Problem It Solves

Say a table has 10 keys: 5, 10, 15, 20, 25, 30, 40, 45, 50 and 55. A real table has millions of them and they sit on disk. We want to answer two kinds of question quickly.

- **Point lookup**: is 25 present, and where is its record?
- **Range query**: give me every key from 15 to 45 in sorted order. Here the answer is 15, 20, 25, 30, 40, 45.

A disk is read in fixed size blocks called **pages**, usually 4 KB to 16 KB. Reading one page is thousands of times slower than reading memory. So the true cost of a query is the number of pages it reads.

### The Naive Ways

| Approach | Point lookup | Range 15 to 45 | Problem |
|---|---|---|---|
| Sorted array | O(log n) binary search | Easy, read in order | An insert shifts up to n items |
| Balanced BST | O(log n) | In order walk | One key per node, so about 20 levels for 1 million keys |
| Hash table | O(1) on average | Not possible | Keys are not kept in order |
| B-tree | O(log n), few pages | Climbs up and down | Records sit in every level |

A balanced BST is too tall for disk. With 1 million keys it has about 20 levels, and each level can be a separate page read.

A **B-tree** fixes the height. Each node holds many sorted keys and fills one page. The tree becomes wide and short, so a lookup reads only 3 or 4 pages.

### Why a B-Tree Still Struggles With Ranges

In a B-tree every node holds records, the root included. So the keys in sorted order are spread over different levels.

To list 15 to 45 you go down to a leaf for 15. Then you climb back to the root for 20 and go down again for 25 and 30. Then you climb up for 40 and go down once more for 45.

![A B-tree with root 20 · 40 and leaves 5 · 10 · 15, 25 · 30 and 45 · 50 · 55. The range 15 to 45 moves up and down between the root and the leaves](images/advanced-topics-b-plus-tree/02-btree-range-c778aac3.png)

*In a B-tree the range 15 to 45 keeps jumping between the root and the leaves.*

Each climb and drop can touch another page. On a big tree that means many scattered page reads for a single range. The B+ tree removes exactly this cost.

## 2. The Core Idea

The B+ tree makes two changes to the B-tree.

- **All records live in the leaves.** The nodes above keep only copies of keys for routing. Together those upper nodes are called the **index**.
- **The leaves are linked.** Each leaf has a `next` pointer to the leaf on its right. So the whole leaf row is one long sorted list.

Now a range query is simple. Go down once to the leaf where the range starts. Then walk right along the leaves until a key passes the end of the range.

![Go down the index once from root 40 to leaf 15 · 20, walk the leaves 15 20, 25 30 and 40 45, and stop when 50 is bigger than 45](images/advanced-topics-b-plus-tree/03-core-idea-d237dd74.png)

*One trip down the index, then a walk along the leaves.*

> 💡 **Go down the index once, then walk the linked leaves.** The index finds where to start and the leaf chain gives the rest in sorted order.

Why is this always correct? Every key is in exactly one leaf. Read from left to right, the leaves hold all keys in sorted order. So the keys of any range sit side by side along the chain, and once you find the first one the rest follow with no gaps.

There is a second gain. Index nodes carry no records, so a page fits more keys. More keys per node means more children per node. The tree gets even shorter than a B-tree with the same data.

## 3. Structure of a B+ Tree

Let us name the parts. A **node** is one box in the tree and in a database it usually fills one page. The keys inside a node are always kept in sorted order.

- **Leaf**: a node in the bottom row. It holds the real keys with their records and a `next` pointer.
- **Internal node**: any node above the leaves. It holds **separator keys** and child pointers but no records.
- **Root**: the top node. Every search starts here.
- **Order m**: the most children a node may have. A node of order m holds at most m − 1 keys.

In the pictures an internal node is drawn like 15 | 25 and a leaf like 5 · 10.

### The Rules for Order 4

This doc uses order 4. Every node has at most 4 children and at most 3 keys. Small numbers keep the pictures readable. A real database node holds hundreds of keys.

| Rule | Leaf | Internal node |
|---|---|---|
| Most keys | 3 | 3, with 4 children |
| Fewest keys if not the root | 2 | 1, with 2 children |
| Holds | Keys and records | Separator keys only |
| Points to | The next leaf | Its children |

All leaves are at the same depth. That is what **balanced** means here. It is also why every search costs the same number of steps.

The fewest keys rule stops the tree from filling up with nearly empty nodes. Books differ a little on the exact minimum. The idea is always the same: every node except the root stays at least about half full.

### How Separator Keys Route a Search

The internal node 15 | 25 has three children. Child 0 holds keys below 15. Child 1 holds keys from 15 up to but not including 25. Child 2 holds keys of 25 and above.

![Node 15 | 25 sends keys below 15 to child 0 with 5 · 10, keys from 15 to below 25 to child 1 with 15 · 20, and keys of 25 or more to child 2 with 25 · 30](images/advanced-topics-b-plus-tree/04-routing-998f5868.png)

*Each separator splits the keys into a left part and a right part.*

A key equal to a separator goes to the **right** of it. This is because each separator was copied up from the first key of the leaf on its right.

> **Note:** At a node, count the separators that are ≤ your key. If the count is i, follow child i. For key 20 at node 15 | 25 the count is 1, so you follow child 1.

### The Linked Leaf Row

Each leaf stores a `next` pointer to the leaf on its right. The last leaf has `next` set to null. Some databases also keep a `prev` pointer so they can scan backwards.

![Five blue leaves 5 · 10, 15 · 20, 25 · 30, 40 · 45 and 50 · 55 in a row. The first leaf starts the chain and the last leaf has next set to null](images/advanced-topics-b-plus-tree/05-leaf-chain-4f5934b2.png)

*Following next from the first leaf visits every key in sorted order.*

Reading the leaves from left to right gives every key in sorted order: 5, 10, 15, 20, 25, 30, 40, 45, 50, 55.

## 4. Searching

A search always starts at the root and always ends at a leaf. Records live only in leaves. So even if the key shows up as a separator on the way, you keep going down.

### Find the Leaf

- At an internal node, move past every separator that is ≤ the key.
- Follow the child pointer where you stopped.
- Repeat until you reach a leaf.
- Look for the key inside that leaf. If it is there the search succeeds. If not, the key is not in the tree.

### Search for 25

Start at the root 40. 25 is smaller than 40, so go to child 0. That is the node 15 | 25.

At 15 | 25 the key 25 is ≥ 15 and also ≥ 25. It passes both separators, so go to child 2. That is the leaf 25 · 30.

The leaf holds 25, so the search succeeds.

![Search path for 25: root 40 to node 15 | 25 because 25 is less than 40, then to leaf 25 · 30 because 25 is at least 25. The leaf 25 · 30 is red](images/advanced-topics-b-plus-tree/06-search-74fb9f87.png)

*Search for 25 reads three nodes and finds the key in leaf 25 · 30.*

Notice that 25 was also a separator in the node above. A B-tree could stop there. A B+ tree cannot, because that separator is only a copy with no record.

### Search for 35

35 is smaller than 40, so go to 15 | 25. 35 passes both 15 and 25, so go to leaf 25 · 30. 35 is not in that leaf, so it is not in the tree.

| Search | Root 40 | Node 15 \| 25 | Leaf | Found |
|---|---|---|---|---|
| 25 | 25 < 40 → child 0 | passes 15 and 25 → child 2 | 25 · 30 | yes |
| 35 | 35 < 40 → child 0 | passes 15 and 25 → child 2 | 25 · 30 | no |

Both searches read exactly 3 nodes, one per level. Every search in this tree costs the same.

## 5. Range Queries

A **range query** asks for every key between a low bound `lo` and a high bound `hi`, both included. Our example asks for 15 to 45.

### The Two Phases

- **Go down once.** Search for `lo` exactly like a normal search. This finds the leaf where the range starts.
- **Walk right.** Read the keys of the leaf from left to right. Skip keys below `lo` and collect keys up to `hi`. Stop at the first key above `hi`. At the end of a leaf follow `next`.

### Range 15 to 45

Going down for 15: 15 is smaller than 40, so take child 0. At 15 | 25 the key passes 15 but not 25, so take child 1. That is the leaf 15 · 20.

| Leaf | Keys read | Collected | Action |
|---|---|---|---|
| 15 · 20 | 15, 20 | 15, 20 | follow next |
| 25 · 30 | 25, 30 | 25, 30 | follow next |
| 40 · 45 | 40, 45 | 40, 45 | follow next |
| 50 · 55 | 50 | none | 50 > 45, stop |

![Range 15 to 45: the path goes from root 40 to node 15 | 25 to leaf 15 · 20. Leaves 15 · 20, 25 · 30 and 40 · 45 are blue and leaf 50 · 55 is red where the walk stops](images/advanced-topics-b-plus-tree/07-range-729e68c8.png)

*The walk collects three leaves and stops at 50 because 50 is bigger than 45.*

The result is **15, 20, 25, 30, 40, 45**.

Look at the step from 25 · 30 to 40 · 45. Those leaves have different parents, yet the walk went straight across with `next`. It never climbed back to the root.

The cost is one trip down plus the leaves that hold the answer. If the answer has k keys, that is O(log n + k).

> **Note:** The low bound does not have to be in the tree. For the range 12 to 45 the search for 12 lands on leaf 5 · 10. The walk skips 5 and 10 and then gives the same result.

## 6. Insertion

To insert a key, find its leaf with the normal search. Put the key into that leaf in sorted order. If the leaf still has at most 3 keys, you are done.

A node with more keys than allowed is said to **overflow**. A node that overflows must **split** into two nodes.

### Leaf Split Copies a Key Up

A leaf with 4 keys splits in the middle. The old leaf keeps the first 2 keys and a new right leaf takes the last 2. The new leaf is linked into the chain right after the old one.

Then the first key of the new right leaf is **copied up** into the parent as a separator. The key also stays in the leaf, because every record must remain in the leaf row.

For example, the leaf 5 · 10 · 15 is full and we insert 20. It becomes 5 · 10 · 15 · 20 and splits into 5 · 10 and 15 · 20. 15 is copied up. This leaf had no parent, so a new root with the key 15 is made.

![Inserting 20 into the full leaf 5 · 10 · 15 gives 4 keys. It splits into 5 · 10 and 15 · 20 under a new root 15](images/advanced-topics-b-plus-tree/08-leaf-split-c95e9533.png)

*15 goes up as a copy and also stays in the leaf 15 · 20.*

### Index Split Moves a Key Up

Copying a key up adds one separator to the parent. If the parent now has 4 keys, it overflows too and must split.

An internal node with 4 keys splits differently. The left node keeps the first 2 keys. The third key **moves up** to the parent and is not kept below. The right node keeps the last key.

Why not keep a copy below? An internal key is only a signpost. Once it sits in the parent it already separates the two halves. A copy below would route nothing and would break the rule of one more child than keys.

For example, the index node 15 | 25 | 40 receives the separator 50 and becomes 15 | 25 | 40 | 50. It splits into 15 | 25 and 50. The key 40 moves up into a new root.

![The index node 15 | 25 | 40 | 50 has 4 keys. It splits into 15 | 25 and 50 and the key 40 moves up into a new root 40](images/advanced-topics-b-plus-tree/09-internal-split-394861ac.png)

*40 moves up into the new root and is not kept in either half.*

When the root splits, a new root is made above it. This is the only way a B+ tree grows taller. It grows at the top, so all leaves stay at the same depth.

> 💡 **A leaf split copies the first key of the new leaf up. An index split moves its middle key up.** Leaves must keep every key but the index does not.

## 7. Step by Step Example

Now let us build the tree from the Introduction. We insert 5, 10, 15, 20, 25, 30, 40, 45, 50, 55 in this order into an empty tree of order 4.

An empty tree is a single empty leaf. That leaf is also the root.

### Fill the First Leaf

5, 10 and 15 go into the root leaf. It now holds 3 keys, which is the limit.

### First Split at 20

20 makes 4 keys. The leaf splits into 5 · 10 and 15 · 20. Then 15 is copied up into a new root. This is the split shown in 6.1.

### Two More Leaf Splits

25 is ≥ 15, so it goes right and the leaf becomes 15 · 20 · 25. 30 also goes right and makes 15 · 20 · 25 · 30. That leaf splits into 15 · 20 and 25 · 30. 25 is copied up and the root becomes 15 | 25.

40 passes both separators and joins 25 · 30 to make 25 · 30 · 40. 45 goes to the same leaf and makes 4 keys. The leaf splits into 25 · 30 and 40 · 45. 40 is copied up and the root becomes 15 | 25 | 40.

![After inserting 45 the root 15 | 25 | 40 has four leaves 5 · 10, 15 · 20, 25 · 30 and the new leaf 40 · 45](images/advanced-topics-b-plus-tree/10-after-45-e3019ffe.png)

*After 45 the root holds 3 keys and is full.*

50 goes to the last leaf and makes 40 · 45 · 50. That leaf has room, so nothing splits.

### The Root Splits at 55

55 joins the last leaf and makes 40 · 45 · 50 · 55. The leaf splits into 40 · 45 and 50 · 55. Then 50 is copied up into the root.

The root now holds 15 | 25 | 40 | 50 and overflows. It splits into 15 | 25 and 50. The middle key 40 moves up into a brand new root. This is the split shown in 6.2.

The tree has grown from 2 levels to 3. Its final shape is the tree in the Introduction.

| Insert | Leaf after insert | Split | Index after |
|---|---|---|---|
| 5 | 5 | no | none |
| 10 | 5 · 10 | no | none |
| 15 | 5 · 10 · 15 | no | none |
| 20 | 5 · 10 · 15 · 20 | leaf → 5 · 10 and 15 · 20 | root 15 |
| 25 | 15 · 20 · 25 | no | root 15 |
| 30 | 15 · 20 · 25 · 30 | leaf → 15 · 20 and 25 · 30 | root 15 \| 25 |
| 40 | 25 · 30 · 40 | no | root 15 \| 25 |
| 45 | 25 · 30 · 40 · 45 | leaf → 25 · 30 and 40 · 45 | root 15 \| 25 \| 40 |
| 50 | 40 · 45 · 50 | no | root 15 \| 25 \| 40 |
| 55 | 40 · 45 · 50 · 55 | leaf → 40 · 45 and 50 · 55   then the root splits | root 40 over 15 \| 25 and 50 |

Ten inserts made four leaf splits and one root split. The final leaves are 5 · 10, 15 · 20, 25 · 30, 40 · 45 and 50 · 55. The code in section 10 prints these same leaves.

## 8. Deletion

To delete a key, find its leaf and remove the key. If the leaf still has at least 2 keys, you are done.

A leaf with fewer keys than the minimum is said to **underflow**. A **sibling** is a node next to it with the same parent. There are two fixes, and you try them in this order.

- **Borrow**: if a sibling has more than 2 keys, move one key across. Then update the separator between the two leaves in the parent.
- **Merge**: if no sibling can spare a key, join the leaf with a sibling. Remove the separator between them from the parent and fix the `next` pointer.

A deleted key may still appear as a separator higher up. That is fine. It still routes correctly, because everything on its left is smaller and nothing on its right is smaller.

### Delete 30 and Merge

We start from the final tree. Delete 30 from the leaf 25 · 30. Only 25 is left, which is below the minimum of 2.

Its only sibling is 15 · 20 on the left. That sibling has exactly 2 keys and cannot spare one. So the two leaves merge into 15 · 20 · 25.

The separator 25 in the parent no longer separates anything, so it is removed. The parent becomes 15 with two children. One key is enough for an index node, so the fix stops here. The chain now runs 5 · 10 → 15 · 20 · 25 → 40 · 45 → 50 · 55.

![After deleting 30 the leaves 15 · 20 and 25 merge into 15 · 20 · 25 under the parent 15, next to the leaf 5 · 10](images/advanced-topics-b-plus-tree/11-delete-merge-ac9f3a86.png)

*Delete 30: the leaves merge and the separator 25 is removed.*

### Delete 10 and Borrow

Now delete 10 from the leaf 5 · 10. Only 5 is left, so the leaf underflows.

Its right sibling 15 · 20 · 25 has 3 keys and can spare one. Its first key 15 moves into the left leaf. The leaves become 5 · 15 and 20 · 25.

The separator in the parent must again be the first key of the right leaf. So it changes from 15 to 20.

![After deleting 10 the leaf borrows 15 from its right sibling. The leaves are 5 · 15 and 20 · 25 and the parent separator is 20](images/advanced-topics-b-plus-tree/12-delete-borrow-fb33c43d.png)

*Delete 10: 15 is borrowed from the right and the separator becomes 20.*

Check it with a search for 15. 15 is smaller than 40, so go left. 15 is smaller than 20, so go to child 0. That is the leaf 5 · 15 and the key is found.

> **Note:** A merge removes a key from the parent, so the parent can underflow too. It is fixed the same way by borrowing from or merging with its own sibling. If the root is left with no keys and one child, that child becomes the new root and the tree gets one level shorter.

## 9. B+ Tree vs B-Tree

Both trees are wide, short and balanced. They differ in where the records sit and in what that does to queries.

| Feature | B-tree | B+ tree |
|---|---|---|
| Records stored in | Every node | Leaves only |
| Internal nodes hold | Keys and records | Separator keys only |
| Point lookup | Can stop early at an upper node | Always goes down to a leaf |
| Range query | Climbs up and down between levels | One trip down, then a leaf walk |
| Keys per internal node | Fewer, records take space | More, so the tree is shorter |
| Each key stored | Once | Once in a leaf, plus copies as separators |
| Split | Middle key moves up | Leaf split copies a key up |

The early stop of a B-tree saves little in practice. Most keys sit in the bottom row anyway, because that row holds most of the nodes.

A database cares more about steady cost. Every B+ tree lookup reads the same number of pages, and a long range scan reads whole leaves in order.

That is why MySQL's InnoDB and many other database engines build their indexes as B+ trees. PostgreSQL calls its index type B-tree, but it also keeps every entry in linked leaf pages like a B+ tree.

## 10. Code Implementation

The `BPlusTree` class below supports `insert`, `search` and `rangeQuery` on whole number keys. It uses order 4, so `MAX_KEYS` is 3. The `main` function inserts the 10 keys from the dry run. It then prints the root key, the leaf chain, two searches and the range 15 to 45.

Records are left out to keep the code short. A real tree would store a value next to each key in the leaves. Deletion is not in the code because its borrow and merge cases would double its length. Section 8 walks through it by hand.

C# uses PascalCase names such as `RangeQuery` and the constant `MaxKeys`. Python uses names such as `range_query` and Go uses the constant `maxKeys`.

**cpp**

```cpp
#include <iostream>
#include <vector>
#include <string>
#include <algorithm>
using namespace std;

const int MAX_KEYS = 3;

struct Node {
    bool isLeaf;
    vector<int> keys;
    vector<Node*> children;
    Node* next = nullptr;
    Node(bool leaf) : isLeaf(leaf) {}
};

struct Split {
    int key;
    Node* right;
};

class BPlusTree {
public:
    Node* root = new Node(true);

    void insert(int key) {
        Split s = insertInto(root, key);
        if (s.right != nullptr) {
            Node* newRoot = new Node(false);
            newRoot->keys.push_back(s.key);
            newRoot->children.push_back(root);
            newRoot->children.push_back(s.right);
            root = newRoot;
        }
    }

    Node* findLeaf(int key) {
        Node* node = root;
        while (!node->isLeaf) {
            int i = 0;
            while (i < (int)node->keys.size() && key >= node->keys[i]) i++;
            node = node->children[i];
        }
        return node;
    }

    bool search(int key) {
        Node* leaf = findLeaf(key);
        return find(leaf->keys.begin(), leaf->keys.end(), key) != leaf->keys.end();
    }

    vector<int> rangeQuery(int lo, int hi) {
        vector<int> result;
        Node* leaf = findLeaf(lo);
        while (leaf != nullptr) {
            for (int k : leaf->keys) {
                if (k > hi) return result;
                if (k >= lo) result.push_back(k);
            }
            leaf = leaf->next;
        }
        return result;
    }

    string leavesText() {
        Node* node = root;
        while (!node->isLeaf) node = node->children[0];
        string out;
        while (node != nullptr) {
            out += "[";
            for (int i = 0; i < (int)node->keys.size(); i++) {
                if (i > 0) out += " ";
                out += to_string(node->keys[i]);
            }
            out += "] ";
            node = node->next;
        }
        return out;
    }

private:
    Split insertInto(Node* node, int key) {
        if (node->isLeaf) {
            int pos = lower_bound(node->keys.begin(), node->keys.end(), key) - node->keys.begin();
            if (pos < (int)node->keys.size() && node->keys[pos] == key) return {0, nullptr};
            node->keys.insert(node->keys.begin() + pos, key);
            if ((int)node->keys.size() <= MAX_KEYS) return {0, nullptr};
            int mid = node->keys.size() / 2;
            Node* right = new Node(true);
            right->keys.assign(node->keys.begin() + mid, node->keys.end());
            node->keys.resize(mid);
            right->next = node->next;
            node->next = right;
            return {right->keys[0], right};
        }
        int i = 0;
        while (i < (int)node->keys.size() && key >= node->keys[i]) i++;
        Split s = insertInto(node->children[i], key);
        if (s.right == nullptr) return s;
        node->keys.insert(node->keys.begin() + i, s.key);
        node->children.insert(node->children.begin() + i + 1, s.right);
        if ((int)node->keys.size() <= MAX_KEYS) return {0, nullptr};
        int mid = node->keys.size() / 2;
        int upKey = node->keys[mid];
        Node* right = new Node(false);
        right->keys.assign(node->keys.begin() + mid + 1, node->keys.end());
        right->children.assign(node->children.begin() + mid + 1, node->children.end());
        node->keys.resize(mid);
        node->children.resize(mid + 1);
        return {upKey, right};
    }
};

int main() {
    BPlusTree tree;
    vector<int> keys = {5, 10, 15, 20, 25, 30, 40, 45, 50, 55};
    for (int k : keys) tree.insert(k);
    cout << "root: " << tree.root->keys[0] << endl;
    cout << "leaves: " << tree.leavesText() << endl;
    cout << "search 25: " << (tree.search(25) ? "true" : "false") << endl;
    cout << "search 35: " << (tree.search(35) ? "true" : "false") << endl;
    cout << "range 15 to 45:";
    for (int k : tree.rangeQuery(15, 45)) cout << " " << k;
    cout << endl;
    return 0;
}
```

**java**

```java
import java.util.ArrayList;
import java.util.List;

public class Main {
    static final int MAX_KEYS = 3;

    static class Node {
        boolean isLeaf;
        List<Integer> keys = new ArrayList<>();
        List<Node> children = new ArrayList<>();
        Node next = null;

        Node(boolean leaf) {
            isLeaf = leaf;
        }
    }

    static class Split {
        int key;
        Node right;

        Split(int key, Node right) {
            this.key = key;
            this.right = right;
        }
    }

    static class BPlusTree {
        Node root = new Node(true);

        void insert(int key) {
            Split s = insertInto(root, key);
            if (s != null) {
                Node newRoot = new Node(false);
                newRoot.keys.add(s.key);
                newRoot.children.add(root);
                newRoot.children.add(s.right);
                root = newRoot;
            }
        }

        Node findLeaf(int key) {
            Node node = root;
            while (!node.isLeaf) {
                int i = 0;
                while (i < node.keys.size() && key >= node.keys.get(i)) i++;
                node = node.children.get(i);
            }
            return node;
        }

        boolean search(int key) {
            return findLeaf(key).keys.contains(key);
        }

        List<Integer> rangeQuery(int lo, int hi) {
            List<Integer> result = new ArrayList<>();
            Node leaf = findLeaf(lo);
            while (leaf != null) {
                for (int k : leaf.keys) {
                    if (k > hi) return result;
                    if (k >= lo) result.add(k);
                }
                leaf = leaf.next;
            }
            return result;
        }

        String leavesText() {
            Node node = root;
            while (!node.isLeaf) node = node.children.get(0);
            StringBuilder out = new StringBuilder();
            while (node != null) {
                out.append("[");
                for (int i = 0; i < node.keys.size(); i++) {
                    if (i > 0) out.append(" ");
                    out.append(node.keys.get(i));
                }
                out.append("] ");
                node = node.next;
            }
            return out.toString();
        }

        private Split insertInto(Node node, int key) {
            if (node.isLeaf) {
                int pos = 0;
                while (pos < node.keys.size() && node.keys.get(pos) < key) pos++;
                if (pos < node.keys.size() && node.keys.get(pos) == key) return null;
                node.keys.add(pos, key);
                if (node.keys.size() <= MAX_KEYS) return null;
                int mid = node.keys.size() / 2;
                Node right = new Node(true);
                right.keys.addAll(node.keys.subList(mid, node.keys.size()));
                node.keys.subList(mid, node.keys.size()).clear();
                right.next = node.next;
                node.next = right;
                return new Split(right.keys.get(0), right);
            }
            int i = 0;
            while (i < node.keys.size() && key >= node.keys.get(i)) i++;
            Split s = insertInto(node.children.get(i), key);
            if (s == null) return null;
            node.keys.add(i, s.key);
            node.children.add(i + 1, s.right);
            if (node.keys.size() <= MAX_KEYS) return null;
            int mid = node.keys.size() / 2;
            int upKey = node.keys.get(mid);
            Node right = new Node(false);
            right.keys.addAll(node.keys.subList(mid + 1, node.keys.size()));
            right.children.addAll(node.children.subList(mid + 1, node.children.size()));
            node.keys.subList(mid, node.keys.size()).clear();
            node.children.subList(mid + 1, node.children.size()).clear();
            return new Split(upKey, right);
        }
    }

    public static void main(String[] args) {
        BPlusTree tree = new BPlusTree();
        int[] keys = {5, 10, 15, 20, 25, 30, 40, 45, 50, 55};
        for (int k : keys) tree.insert(k);
        System.out.println("root: " + tree.root.keys.get(0));
        System.out.println("leaves: " + tree.leavesText());
        System.out.println("search 25: " + tree.search(25));
        System.out.println("search 35: " + tree.search(35));
        StringBuilder line = new StringBuilder("range 15 to 45:");
        for (int k : tree.rangeQuery(15, 45)) line.append(" ").append(k);
        System.out.println(line);
    }
}
```

**python**

```python
MAX_KEYS = 3


class Node:
    def __init__(self, is_leaf):
        self.is_leaf = is_leaf
        self.keys = []
        self.children = []
        self.next = None


class BPlusTree:
    def __init__(self):
        self.root = Node(True)

    def insert(self, key):
        split = self._insert_into(self.root, key)
        if split is not None:
            up_key, right = split
            new_root = Node(False)
            new_root.keys = [up_key]
            new_root.children = [self.root, right]
            self.root = new_root

    def find_leaf(self, key):
        node = self.root
        while not node.is_leaf:
            i = 0
            while i < len(node.keys) and key >= node.keys[i]:
                i += 1
            node = node.children[i]
        return node

    def search(self, key):
        return key in self.find_leaf(key).keys

    def range_query(self, lo, hi):
        result = []
        leaf = self.find_leaf(lo)
        while leaf is not None:
            for k in leaf.keys:
                if k > hi:
                    return result
                if k >= lo:
                    result.append(k)
            leaf = leaf.next
        return result

    def leaves_text(self):
        node = self.root
        while not node.is_leaf:
            node = node.children[0]
        out = ""
        while node is not None:
            out += "[" + " ".join(str(k) for k in node.keys) + "] "
            node = node.next
        return out

    def _insert_into(self, node, key):
        if node.is_leaf:
            pos = 0
            while pos < len(node.keys) and node.keys[pos] < key:
                pos += 1
            if pos < len(node.keys) and node.keys[pos] == key:
                return None
            node.keys.insert(pos, key)
            if len(node.keys) <= MAX_KEYS:
                return None
            mid = len(node.keys) // 2
            right = Node(True)
            right.keys = node.keys[mid:]
            node.keys = node.keys[:mid]
            right.next = node.next
            node.next = right
            return right.keys[0], right
        i = 0
        while i < len(node.keys) and key >= node.keys[i]:
            i += 1
        split = self._insert_into(node.children[i], key)
        if split is None:
            return None
        up_key, right_child = split
        node.keys.insert(i, up_key)
        node.children.insert(i + 1, right_child)
        if len(node.keys) <= MAX_KEYS:
            return None
        mid = len(node.keys) // 2
        push_key = node.keys[mid]
        right = Node(False)
        right.keys = node.keys[mid + 1:]
        right.children = node.children[mid + 1:]
        node.keys = node.keys[:mid]
        node.children = node.children[:mid + 1]
        return push_key, right


if __name__ == "__main__":
    tree = BPlusTree()
    for k in [5, 10, 15, 20, 25, 30, 40, 45, 50, 55]:
        tree.insert(k)
    print("root:", tree.root.keys[0])
    print("leaves:", tree.leaves_text())
    print("search 25:", "true" if tree.search(25) else "false")
    print("search 35:", "true" if tree.search(35) else "false")
    print("range 15 to 45: " + " ".join(str(k) for k in tree.range_query(15, 45)))
```

**csharp**

```csharp
using System;
using System.Collections.Generic;
using System.Text;

class Node
{
    public bool IsLeaf;
    public List<int> Keys = new List<int>();
    public List<Node> Children = new List<Node>();
    public Node Next = null;

    public Node(bool leaf)
    {
        IsLeaf = leaf;
    }
}

class Split
{
    public int Key;
    public Node Right;

    public Split(int key, Node right)
    {
        Key = key;
        Right = right;
    }
}

class BPlusTree
{
    const int MaxKeys = 3;
    public Node Root = new Node(true);

    public void Insert(int key)
    {
        Split s = InsertInto(Root, key);
        if (s != null)
        {
            Node newRoot = new Node(false);
            newRoot.Keys.Add(s.Key);
            newRoot.Children.Add(Root);
            newRoot.Children.Add(s.Right);
            Root = newRoot;
        }
    }

    public Node FindLeaf(int key)
    {
        Node node = Root;
        while (!node.IsLeaf)
        {
            int i = 0;
            while (i < node.Keys.Count && key >= node.Keys[i]) i++;
            node = node.Children[i];
        }
        return node;
    }

    public bool Search(int key)
    {
        return FindLeaf(key).Keys.Contains(key);
    }

    public List<int> RangeQuery(int lo, int hi)
    {
        List<int> result = new List<int>();
        Node leaf = FindLeaf(lo);
        while (leaf != null)
        {
            foreach (int k in leaf.Keys)
            {
                if (k > hi) return result;
                if (k >= lo) result.Add(k);
            }
            leaf = leaf.Next;
        }
        return result;
    }

    public string LeavesText()
    {
        Node node = Root;
        while (!node.IsLeaf) node = node.Children[0];
        StringBuilder output = new StringBuilder();
        while (node != null)
        {
            output.Append("[" + string.Join(" ", node.Keys) + "] ");
            node = node.Next;
        }
        return output.ToString();
    }

    Split InsertInto(Node node, int key)
    {
        if (node.IsLeaf)
        {
            int pos = 0;
            while (pos < node.Keys.Count && node.Keys[pos] < key) pos++;
            if (pos < node.Keys.Count && node.Keys[pos] == key) return null;
            node.Keys.Insert(pos, key);
            if (node.Keys.Count <= MaxKeys) return null;
            int mid = node.Keys.Count / 2;
            Node right = new Node(true);
            right.Keys.AddRange(node.Keys.GetRange(mid, node.Keys.Count - mid));
            node.Keys.RemoveRange(mid, node.Keys.Count - mid);
            right.Next = node.Next;
            node.Next = right;
            return new Split(right.Keys[0], right);
        }
        int i = 0;
        while (i < node.Keys.Count && key >= node.Keys[i]) i++;
        Split s = InsertInto(node.Children[i], key);
        if (s == null) return null;
        node.Keys.Insert(i, s.Key);
        node.Children.Insert(i + 1, s.Right);
        if (node.Keys.Count <= MaxKeys) return null;
        int half = node.Keys.Count / 2;
        int upKey = node.Keys[half];
        Node rightNode = new Node(false);
        rightNode.Keys.AddRange(node.Keys.GetRange(half + 1, node.Keys.Count - half - 1));
        rightNode.Children.AddRange(node.Children.GetRange(half + 1, node.Children.Count - half - 1));
        node.Keys.RemoveRange(half, node.Keys.Count - half);
        node.Children.RemoveRange(half + 1, node.Children.Count - half - 1);
        return new Split(upKey, rightNode);
    }
}

class Program
{
    static void Main()
    {
        BPlusTree tree = new BPlusTree();
        int[] keys = { 5, 10, 15, 20, 25, 30, 40, 45, 50, 55 };
        foreach (int k in keys) tree.Insert(k);
        Console.WriteLine("root: " + tree.Root.Keys[0]);
        Console.WriteLine("leaves: " + tree.LeavesText());
        Console.WriteLine("search 25: " + (tree.Search(25) ? "true" : "false"));
        Console.WriteLine("search 35: " + (tree.Search(35) ? "true" : "false"));
        Console.WriteLine("range 15 to 45: " + string.Join(" ", tree.RangeQuery(15, 45)));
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

const maxKeys = 3

type Node struct {
	isLeaf   bool
	keys     []int
	children []*Node
	next     *Node
}

type BPlusTree struct {
	root *Node
}

func newBPlusTree() *BPlusTree {
	return &BPlusTree{root: &Node{isLeaf: true}}
}

func (t *BPlusTree) insert(key int) {
	upKey, right := t.insertInto(t.root, key)
	if right != nil {
		t.root = &Node{isLeaf: false, keys: []int{upKey}, children: []*Node{t.root, right}}
	}
}

func (t *BPlusTree) findLeaf(key int) *Node {
	node := t.root
	for !node.isLeaf {
		i := 0
		for i < len(node.keys) && key >= node.keys[i] {
			i++
		}
		node = node.children[i]
	}
	return node
}

func (t *BPlusTree) search(key int) bool {
	for _, k := range t.findLeaf(key).keys {
		if k == key {
			return true
		}
	}
	return false
}

func (t *BPlusTree) rangeQuery(lo, hi int) []int {
	result := []int{}
	leaf := t.findLeaf(lo)
	for leaf != nil {
		for _, k := range leaf.keys {
			if k > hi {
				return result
			}
			if k >= lo {
				result = append(result, k)
			}
		}
		leaf = leaf.next
	}
	return result
}

func (t *BPlusTree) leavesText() string {
	node := t.root
	for !node.isLeaf {
		node = node.children[0]
	}
	var sb strings.Builder
	for node != nil {
		parts := []string{}
		for _, k := range node.keys {
			parts = append(parts, strconv.Itoa(k))
		}
		sb.WriteString("[" + strings.Join(parts, " ") + "] ")
		node = node.next
	}
	return sb.String()
}

func (t *BPlusTree) insertInto(node *Node, key int) (int, *Node) {
	if node.isLeaf {
		pos := 0
		for pos < len(node.keys) && node.keys[pos] < key {
			pos++
		}
		if pos < len(node.keys) && node.keys[pos] == key {
			return 0, nil
		}
		node.keys = append(node.keys, 0)
		copy(node.keys[pos+1:], node.keys[pos:])
		node.keys[pos] = key
		if len(node.keys) <= maxKeys {
			return 0, nil
		}
		mid := len(node.keys) / 2
		right := &Node{isLeaf: true}
		right.keys = append([]int{}, node.keys[mid:]...)
		node.keys = node.keys[:mid]
		right.next = node.next
		node.next = right
		return right.keys[0], right
	}
	i := 0
	for i < len(node.keys) && key >= node.keys[i] {
		i++
	}
	upKey, rightChild := t.insertInto(node.children[i], key)
	if rightChild == nil {
		return 0, nil
	}
	node.keys = append(node.keys, 0)
	copy(node.keys[i+1:], node.keys[i:])
	node.keys[i] = upKey
	node.children = append(node.children, nil)
	copy(node.children[i+2:], node.children[i+1:])
	node.children[i+1] = rightChild
	if len(node.keys) <= maxKeys {
		return 0, nil
	}
	mid := len(node.keys) / 2
	pushKey := node.keys[mid]
	right := &Node{isLeaf: false}
	right.keys = append([]int{}, node.keys[mid+1:]...)
	right.children = append([]*Node{}, node.children[mid+1:]...)
	node.keys = node.keys[:mid]
	node.children = node.children[:mid+1]
	return pushKey, right
}

func main() {
	tree := newBPlusTree()
	for _, k := range []int{5, 10, 15, 20, 25, 30, 40, 45, 50, 55} {
		tree.insert(k)
	}
	fmt.Println("root:", tree.root.keys[0])
	fmt.Println("leaves:", tree.leavesText())
	fmt.Println("search 25:", tree.search(25))
	fmt.Println("search 35:", tree.search(35))
	line := "range 15 to 45:"
	for _, k := range tree.rangeQuery(15, 45) {
		line += " " + strconv.Itoa(k)
	}
	fmt.Println(line)
}
```

- `findLeaf` walks down from the root. At each internal node it moves past every separator that is ≤ the key and then follows that child.
- `search` finds the leaf and checks whether the key is inside it. It never stops at an internal node.
- `rangeQuery` finds the leaf for `lo`. It reads keys and follows `next`. It returns as soon as it meets a key bigger than `hi`.
- `insertInto` is recursive. When a child splits it returns the key for the parent and the new right node. Otherwise it returns an empty result.
- In a leaf split `mid` is 2. The right leaf takes the keys from index 2 on and is linked in with `next`. Its first key is returned and also stays in the leaf. That is the copy up.
- In an index split `keys[mid]` is returned but kept in neither half. That is the move up.
- `insert` makes a new root when the old root splits. It is the only place where the tree grows taller.
- The program prints the root key 40 and the leaves [5 10] [15 20] [25 30] [40 45] [50 55]. Then it prints true for 25 and false for 35. The range 15 to 45 prints 15 20 25 30 40 45. All of these match the dry run.

## 11. Time and Space Complexity

Let n be the number of keys and m the order. Every node except the root has at least about m / 2 children. So the height is about log n / log(m / 2), which is O(log n).

| Operation | Time | Space | Why |
|---|---|---|---|
| Search | O(log n) | O(1) | One node per level and all leaves at the same depth |
| Range query | O(log n + k) | O(k) for the output | One trip down, then k keys along the chain |
| Insert | O(log n) | O(log n) for the recursion | At most one split per level |
| Delete | O(log n) | O(log n) for the path | At most one borrow or merge per level |
| Build with n inserts | O(n log n) | O(n) | n inserts of O(log n) each |

Inside one node a search compares against up to m − 1 keys. With binary search that is O(log m) per node. There are about log n / log m levels, so the total is still O(log n) comparisons. Our code scans the keys one by one, which is fine because m is only 4.

On disk the number that matters is pages read, and that equals the height. Say each node has 500 children and each leaf holds 500 keys. A root and one more index level reach 500 × 500 = 250,000 leaves. Those leaves hold 250,000 × 500 = 125 million keys.

So a lookup among 125 million keys reads only 3 pages. The top levels are small and usually stay cached in memory.

Space is O(n). Every key sits in exactly one leaf. The index holds about one separator per child node, which is small next to the leaves.

## 12. Common Mistakes

These are the bugs beginners hit most often with B+ trees.

- **Moving the key up on a leaf split.** If 15 leaves the leaf when 5 · 10 · 15 · 20 splits, its record is lost from the leaf row. Fix: copy the first key of the new leaf up and keep it in the leaf.
- **Copying the key on an index split.** Keeping 40 in the new root and also in a node below leaves that node with as many keys as children. Fix: in an internal split the middle key moves up and is removed from below.
- **Going left on a key equal to a separator.** With a strict test, a search for 25 at 15 | 25 goes to 15 · 20 and misses 25. Fix: move past every separator that is ≤ the key, so equal keys go right.
- **Forgetting the next pointer.** Single key searches still work, so the bug hides. Range queries then skip or repeat leaves. Fix: on a split set the new leaf's `next` to the old leaf's `next` and then point the old leaf at the new one. On a merge copy the removed leaf's `next`.
- **Not updating the separator after a borrow.** After 15 moves left the separator must become 20. If it stays 15, a search for 15 goes right to 20 · 25 and misses. Fix: set the separator to the new first key of the right leaf.
- **Stopping a search at an index node.** Seeing 25 in 15 | 25 does not prove 25 is in the tree. The key may have been deleted from its leaf, and the index has no record anyway. Fix: always go down to a leaf and check there.

## 13. When To Use It

Look for these signals in a problem or a design question.

- The data is large and lives on disk or SSD. You want few page reads per query.
- You need point lookups and also **range queries**, such as all orders between two dates.
- You need keys in **sorted order** for sorting, pagination or finding the next key after a given one.
- Inserts and deletes happen often and the structure must stay balanced without a rebuild.
- The question asks how a database index or a file system finds data fast.

![Decision: if there are no range queries a hash index may be enough. With range queries, use a B+ tree when data is on disk and a balanced BST or sorted array when it fits in memory](images/advanced-topics-b-plus-tree/13-when-to-use-5eb7ac08.png)

*First ask about range queries, then ask where the data lives.*

### Classic Problems

- Primary key and secondary indexes in databases such as MySQL InnoDB
- Range scans such as all orders between two dates
- Sorted pages of results with ORDER BY and LIMIT
- Directory and metadata indexes in file systems such as NTFS and XFS
- System design: build a key value store that supports range scans

## 14. Key Takeaways

- A B+ tree is a balanced tree where every record sits in the leaves. The nodes above form an index of separator keys.
- The leaves are linked from left to right, so together they hold all keys in sorted order.
- A search moves past every separator that is ≤ the key and always ends at a leaf. It costs O(log n).
- A range query goes down once to the leaf of `lo` and then walks the leaf chain. It costs O(log n + k).
- A leaf split copies the new leaf's first key up. An index split moves the middle key up. Only a root split makes the tree taller.
- Deletion borrows from a sibling first and merges only when no sibling can spare a key.
- A short height and fast range scans are why databases and file systems use B+ trees for their indexes.
