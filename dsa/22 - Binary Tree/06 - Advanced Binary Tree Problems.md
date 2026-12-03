# Advanced Binary Tree Problems

*Binary Tree › Advanced Tree Problems*

Source: https://algorithmxlr8.io/dsa-topic/binary-tree-advanced

🎬 Video lesson: [watch the animation](https://media.algorithmxlr8.io/dsa/binary-tree-advanced-46713214e3456e3fc62f.mp4)

[![Video lesson](images/binary-tree-advanced/video-poster.webp)](https://media.algorithmxlr8.io/dsa/binary-tree-advanced-46713214e3456e3fc62f.mp4)

## Introduction

**Advanced binary tree problems** are the tree questions where one simple traversal is not enough. Each node has to collect answers from both children, or you must rebuild a tree, or you must walk it without any extra memory.

Think of a company where every manager asks the two team leads below them for a report. Each lead sends up one short summary. The manager also writes a note for the CEO about their own team. Most hard tree problems work exactly like this.

These problems are interview favourites at product companies. Lowest common ancestor, diameter and maximum path sum come up again and again. They all follow the same two or three patterns, so once you see the pattern the code is short.

By the end of this doc you will be able to solve the seven classic hard tree problems by hand and in code.

![Seven advanced tree problems in three groups. Answer from both children holds lowest common ancestor, diameter and maximum path sum. Build and rebuild holds construct from two traversals and serialize. Rewire pointers holds flatten and Morris traversal](images/binary-tree-advanced/01-overview-f04eb7d6.png)

*The seven problems in this doc fall into three families.*

## 1. The Problem It Solves

One question shows the problem well. Take the tree with root 1. Node 1 has children 2 and 3, and node 2 has children 4 and 5. Find the **diameter**: the number of edges on the longest path between any two nodes.

A **path** is a chain of nodes joined by edges where no node repeats. It may or may not pass through the root. The **height** of a node is the number of nodes on the longest downward path that starts at it. A leaf has height 1 and an empty child has height 0.

### The Naive Way

The longest path that bends at a node goes down the left side as far as it can and down the right side as far as it can. So the first idea is simple. At every node, measure the height of the left child and the right child from scratch and add them.

Measuring a height walks the whole subtree below. So the work at a node is one visit for the node itself plus one visit for every node under it.

![Tree 1 with children 2 and 3, and 2 with children 4 and 5. Node 1 costs 5 visits, node 2 costs 3 and each leaf costs 1. The naive total is 11 visits against 5 for one pass](images/binary-tree-advanced/02-naive-c14c20cd.png)

*The naive way visits the lower nodes again and again.*

| Node | Nodes walked | Visits |
|---|---|---|
| 1 | itself and 2, 3, 4, 5 | 5 |
| 2 | itself and 4, 5 | 3 |
| 3 | itself | 1 |
| 4 | itself | 1 |
| 5 | itself | 1 |

That is **11 visits** for a tree of 5 nodes. Node 4 alone is visited three times: once for node 1, once for node 2 and once for itself.

### Why the Naive Way Is Slow

In a tree shaped like a chain of n nodes the visits are n + (n − 1) + ... + 1. That is about n² / 2, written **O(n²)**. For 100,000 nodes it is about 5 billion visits.

The same waste shows up in the other problems too. Maximum path sum recomputes the best downward sums. Building a tree from two arrays searches the same array again for every node. We need a way to collect everything in **one pass**.

## 2. The Core Idea

The fix is to let every node ask its children only once. A call on a node first gets the answers from its left and right child. Only after that does it work on the node itself. This order of left, right and then the node is called **postorder**.

Each call then does two separate jobs. It **returns** one small value to its parent, such as its height. It also **records** the best answer seen so far in a variable shared by all calls, called a **global** answer.

![Node 1 gets height 2 from its left child and height 1 from its right child. It records 2 + 1 = 3 in the global answer and returns 1 + max(2, 1) = 3 to its parent](images/binary-tree-advanced/03-core-idea-c0c27604.png)

*One call: record the path that bends here and return a single height.*

> 💡 **Return what the parent needs. Record what the question asks.** They are often two different values in the same function.

Why is this correct? Every path in a tree has exactly one highest node. From there it goes down on the left side, the right side or both. When the call on that highest node runs, it already holds the best left and right heights. So the best path with that top node is checked at that moment. Every node is checked once, so no path is missed.

Why can the parent only get one value? A path cannot split in two. If a parent took the left and the right part of its child, the path would fork like a Y. So the parent gets only the better of the two sides.

### Two Templates

- **Global answer plus return value.** The function returns a value for the parent and updates a global answer on the way. Diameter and maximum path sum use it.
- **Return two values.** The function returns a pair, for example a height and a yes or no for balanced. House Robber III returns the best money with and without robbing the node.

Lowest common ancestor uses the same postorder idea with a node as the returned value. The other four problems in this doc use different tricks, and each section explains its own.

> **Note:** Two of the tricks share one tool: the **rightmost node of the left subtree**. Flatten uses it to hang the right subtree. Morris traversal uses it to find its way back up. Learn to find it once and you can use it in both places.

## 3. Lowest Common Ancestor

An **ancestor** of a node is any node on the path from the root down to it. A node also counts as its own ancestor. The **lowest common ancestor** or LCA of two nodes `p` and `q` is the deepest node that is an ancestor of both.

We use the tree from section 1 again. The LCA of 4 and 5 is 2. The LCA of 4 and 3 is the root 1.

### How It Works

The function searches for `p` and `q` and returns what it found. Each call follows three rules.

- If the node is empty, or it is `p` or `q`, return the node itself.
- Otherwise search the left subtree and the right subtree.
- If both sides returned a node, then `p` is on one side and `q` on the other. This node is the LCA, so return it. If only one side found something, pass that up.

### Find the LCA of 4 and 5

Node 2 gets 4 from its left and 5 from its right. Both sides found a target, so node 2 is the answer. Node 1 then gets 2 from its left and null from its right, so it just passes 2 up.

![Tree 1, 2, 3, 4, 5 with each edge labelled by what the lower call returns. 4 and 5 return themselves, 2 returns 2, 3 returns null and 1 passes up 2](images/binary-tree-advanced/04-lca-4-5-f77346db.png)

*Node 2 is the first node that hears from both sides.*

| Node | Left returns | Right returns | Node returns |
|---|---|---|---|
| 4 | not searched | not searched | 4, it is p |
| 5 | not searched | not searched | 5, it is q |
| 2 | 4 | 5 | **2**, both found |
| 3 | null | null | null |
| 1 | 2 | null | 2, passed up |

The answer is **LCA(4, 5) = 2**.

### Find the LCA of 4 and 3

This time node 2 gets 4 from the left and null from the right, because 5 is not a target. So node 2 passes 4 up. Node 3 is `q` itself, so it returns 3. Node 1 gets 4 and 3 from its two sides.

![Node 2 passes up 4 and node 3 returns itself. Node 1 hears from both sides and is the answer](images/binary-tree-advanced/05-lca-4-3-e37dd0f7.png)

*Node 1 gets 4 from the left and 3 from the right, so node 1 is the LCA.*

| Node | Left returns | Right returns | Node returns |
|---|---|---|---|
| 4 | not searched | not searched | 4, it is p |
| 5 | null | null | null |
| 2 | 4 | null | 4, passed up |
| 3 | not searched | not searched | 3, it is q |
| 1 | 4 | 3 | **1**, both found |

The answer is **LCA(4, 3) = 1**.

> 💡 **The first node that gets a non null answer from both sides is the LCA.** If one target is an ancestor of the other, the search stops at the upper one and that node is returned.

> **Note:** This code assumes both `p` and `q` are in the tree. In a binary search tree it is even simpler. If both values are smaller than the root, go left. If both are bigger, go right. Otherwise the root is the LCA.

## 4. Diameter of a Binary Tree

The **diameter** is the number of edges on the longest path between any two nodes. We use the core idea directly. The call on each node returns its height and records `leftHeight + rightHeight` in `maxDiameter`.

Why does `leftHeight + rightHeight` count edges? A left height of 2 means the deepest node on the left is 2 edges below this node. The same holds on the right. So the path that bends here has exactly `leftHeight + rightHeight` edges.

### Dry Run on the Same Tree

Postorder visits 4, 5, 2, 3 and then 1. An empty child has height 0, so every leaf records 0 and returns 1.

![Tree 1, 2, 3, 4, 5. Leaves have height 1. Node 2 records 1 + 1 = 2 and node 1 records 2 + 1 = 3. The path 4, 2, 1, 3 is marked red](images/binary-tree-advanced/06-diameter-3b9ae607.png)

*The path 4 → 2 → 1 → 3 bends at node 1 and has 3 edges.*

| Node | leftHeight | rightHeight | Path through node | maxDiameter | Returns |
|---|---|---|---|---|---|
| 4 | 0 | 0 | 0 | 0 | 1 |
| 5 | 0 | 0 | 0 | 0 | 1 |
| 2 | 1 | 1 | 2 | 2 | 2 |
| 3 | 0 | 0 | 0 | 2 | 1 |
| 1 | 2 | 1 | 3 | **3** | 3 |

At node 2 the path 4 → 2 → 5 gives 2. At node 1 the path 4 → 2 → 1 → 3 gives 3, which is bigger. So the **diameter is 3 edges**. Each node was visited once, so it took 5 visits instead of 11.

> 💡 **Record `leftHeight + rightHeight`. Return `1 + max(leftHeight, rightHeight)`.** Mixing up these two lines is the most common bug here.

## 5. Maximum Path Sum

Now every node holds a number that may be negative. A path can start and end at any node. We want the **largest sum of the values on any path**.

This is the diameter idea with sums in place of heights. The value returned is called the **gain**: the best sum of a downward path that starts at this node. The global `maxSum` keeps the best path found so far.

### The Rules at One Node

- Get `leftGain` and `rightGain` from the children. If a gain is negative, use 0 instead. Adding a negative part can only make the path worse.
- The best path that bends here is `node.val + leftGain + rightGain`. Compare it with `maxSum`.
- Return `node.val + max(leftGain, rightGain)`. Only one side goes up, because a path cannot fork.

For example, if a node with value 3 has a left gain of −5, we treat it as 0. The node simply leaves the left side out of its path.

### Dry Run

The tree has root 10 with left child 2 and right child 10. That lower 10 has children 20 and 1. Postorder visits 2, 20, 1, the lower 10 and then the root.

![Root 10 with children 2 and 10. The lower 10 has children 20 and 1. Gains are 2, 20, 1, 30 and 40. The best path 2, 10, 10, 20 is red with sum 42](images/binary-tree-advanced/07-max-path-0822384c.png)

*The best path bends at the root: 2 + 10 + 10 + 20 = 42.*

| Node | leftGain | rightGain | Path through node | maxSum | Returns |
|---|---|---|---|---|---|
| 2 | 0 | 0 | 2 | 2 | 2 |
| 20 | 0 | 0 | 20 | 20 | 20 |
| 1 | 0 | 0 | 1 | 20 | 1 |
| lower 10 | 20 | 1 | 10 + 20 + 1 = 31 | 31 | 10 + 20 = 30 |
| root 10 | 2 | 30 | 10 + 2 + 30 = 42 | **42** | 10 + 30 = 40 |

The lower 10 found the path 20 → 10 → 1 with sum 31. It returned only 30 to the root, the side with 20. The root then joined 2 on its left with that 30 on its right. The answer is **42** for the path 2 → 10 → 10 → 20.

> 💡 **Update `maxSum` with both sides. Return only one side.** Returning both would let the parent build a forked path, which is not a path at all.

> **Note:** Start `maxSum` at the smallest integer, not at 0. In a tree where every value is negative, such as a single node −3, the answer is −3. Starting at 0 would wrongly print 0.

## 6. Build a Tree From Two Traversals

Given the **preorder** and the **inorder** lists of a tree, rebuild the tree. Preorder lists a node, then its left subtree, then its right subtree. Inorder lists the left subtree, then the node, then the right subtree.

We use `preorder = [3, 9, 20, 15, 7]` and `inorder = [9, 3, 15, 20, 7]`. All values must be different, otherwise more than one tree could fit.

### Why Two Lists Are Needed

Preorder tells us which node is the root, because the root comes first. But it does not say where the left subtree ends. Inorder tells us exactly that. Everything before the root in inorder is the left subtree and everything after it is the right subtree.

![Inorder 9, 3, 15, 20, 7 with indices 0 to 4. The root 3 from preorder sits at index 1. Index 0 is the left subtree and indices 2 to 4 are the right subtree](images/binary-tree-advanced/08-construct-split-5e82346f.png)

*The root 3 splits inorder into a left part of 1 value and a right part of 3 values.*

### Fast Lookup and a Moving Pointer

Searching inorder for every root costs O(n) each time. So we first store each value and its index in a hash map called `inorderIndex`. Here it holds 9 → 0, 3 → 1, 15 → 2, 20 → 3 and 7 → 4.

We also keep `preIndex`, the position of the next unused value in preorder. We always finish the whole left subtree before the right one. That is the same order preorder uses, so the next unused value is always the root of the subtree we are building now.

The helper `build(lo, hi)` builds the subtree whose values sit in `inorder[lo..hi]`. If `lo > hi` the range is empty and it returns null.

### Dry Run

| Call range | preIndex | Root value | mid | Left range | Right range |
|---|---|---|---|---|---|
| 0 to 4 | 0 | 3 | 1 | 0 to 0 | 2 to 4 |
| 0 to 0 | 1 | 9 | 0 | empty | empty |
| 2 to 4 | 2 | 20 | 3 | 2 to 2 | 4 to 4 |
| 2 to 2 | 3 | 15 | 2 | empty | empty |
| 4 to 4 | 4 | 7 | 4 | empty | empty |

`mid` is the index of the root inside inorder. The left part is `lo` to `mid − 1` and the right part is `mid + 1` to `hi`. All five preorder values are used, and the tree is complete.

![Rebuilt tree: root 3 with left child 9 and right child 20. Node 20 has children 15 and 7](images/binary-tree-advanced/09-construct-result-63ec0d89.png)

*The rebuilt tree. Its preorder is 3, 9, 20, 15, 7 again.*

> 💡 **Preorder gives the root. Inorder gives the split.** A hash map from value to index makes each split O(1).

## 7. Serialize and Deserialize

To **serialize** a tree means to turn it into a string so you can save it or send it. To **deserialize** means to rebuild the same tree from that string.

Section 6 needed two lists. Here one list is enough, because we also write down every empty child. We write `N` for an empty child. These markers show exactly where each subtree ends.

Without markers, the string `1,2` could mean 2 is the left child of 1 or the right child. With markers it is clear. `1,2,N,N,N` puts 2 on the left and `1,N,2,N,N` puts 2 on the right.

### Serialize in Preorder

The tree has root 1 with children 2 and 3. Node 3 has children 4 and 5. We walk it in preorder and write each value, or `N` for an empty child.

![Tree 1 with children 2 and 3, and 3 with children 4 and 5. Every empty child is drawn as a dashed N node, six in total](images/binary-tree-advanced/10-serialize-0882edc2.png)

*A tree with 5 nodes has 6 empty children, and each one becomes an N.*

| Step | Visit | String so far |
|---|---|---|
| 1 | 1 | 1 |
| 2 | 2 | 1,2 |
| 3 | both empty children of 2 | 1,2,N,N |
| 4 | 3 | 1,2,N,N,3 |
| 5 | 4 | 1,2,N,N,3,4 |
| 6 | both empty children of 4 | 1,2,N,N,3,4,N,N |
| 7 | 5 | 1,2,N,N,3,4,N,N,5 |
| 8 | both empty children of 5 | 1,2,N,N,3,4,N,N,5,N,N |

The final string is `1,2,N,N,3,4,N,N,5,N,N`.

### Deserialize by Reading in the Same Order

Split the string at the commas and read the pieces one by one. Each read follows the same preorder steps.

- Read a piece. If it is `N`, return null.
- Otherwise make a node with that value.
- Build its left child with the next pieces, then its right child.

So 1 becomes the root and 2 becomes its left child. The two `N` pieces end node 2. Then 3 becomes the right child of 1, and 4 and 5 hang under it the same way.

> **Note:** Always split on the comma and turn each piece into a number. Reading one character at a time breaks for values like 20 or −3.

## 8. Flatten a Tree to a Linked List

Change the tree **in place** so that it becomes a chain. Every node's left pointer must be null and its right pointer must point to the next node in preorder. In place means we only change pointers and create no new nodes.

The tree has root 1 with children 2 and 5. Node 2 has children 3 and 4, and node 5 has only a right child 6. Its preorder is 1, 2, 3, 4, 5, 6, so that must be the final chain.

### The Rewiring at One Node

Walk down the tree with a pointer `curr`, always moving right. When `curr` has a left child, do three things.

- Find the **rightmost** node of the left subtree. Start at the left child and keep moving right.
- Point that rightmost node's right pointer at `curr`'s old right child. The right subtree is now safe.
- Move the left child to `curr.right` and set `curr.left` to null.

Why the rightmost node? In preorder the right subtree comes straight after the last node of the left subtree. That last node is the rightmost one.

![Tree 1 with children 2 and 5. Node 2 has children 3 and 4 and node 5 has a right child 6. curr is 1 and the rightmost node of its left subtree is 4](images/binary-tree-advanced/11-flatten-before-58b5fbe5.png)

*At node 1 the rightmost node of the left subtree is 4.*

### Dry Run

| curr | Left child | Rightmost | Rewiring | Chain from 1 |
|---|---|---|---|---|
| 1 | 2 | 4 | 4.right = 5, 1.right = 2, 1.left = null | 1 → 2 → 4 → 5 → 6, with 3 still left of 2 |
| 2 | 3 | 3 | 3.right = 4, 2.right = 3, 2.left = null | 1 → 2 → 3 → 4 → 5 → 6 |
| 3 | none | none | move right | no change |
| 4 | none | none | move right | no change |
| 5 | none | none | move right | no change |
| 6 | none | none | move right to null | done |

![Six boxes 1, 2, 3, 4, 5, 6 joined by right pointers in a single row](images/binary-tree-advanced/12-flatten-result-4b2f6e78.png)

*The final chain follows preorder. Every left pointer is null.*

> 💡 **Hang the right subtree on the rightmost node of the left subtree, then move the left subtree to the right.** Repeat while walking right.

## 9. Morris Traversal

A normal inorder traversal needs a stack or recursion to climb back up, which costs O(h) memory. Here h is the height of the tree. **Morris traversal** does an inorder walk with only O(1) extra memory.

The trick is a temporary link called a **thread**. Before going into a left subtree, we link its last node back to the current node. That last node is the **inorder predecessor**, the node printed just before the current one. It is the rightmost node of the left subtree.

### The Rules

- If `curr` has no left child, visit it and move right.
- Otherwise find the predecessor `pred`. Walk right from `curr.left` and stop at null or at `curr`.
- If `pred.right` is null, this is the first time here. Set `pred.right = curr` and move left.
- If `pred.right` is `curr`, the left side is finished. Remove the thread, visit `curr` and move right.

The tree has root 4 with children 2 and 6. Node 2 has children 1 and 3. Its inorder is 1, 2, 3, 4, 6.

![Tree 4 with children 2 and 6, and 2 with children 1 and 3. curr is 4 and pred is 3. A dotted link marks the thread from 3 back to 4](images/binary-tree-advanced/13-morris-thread-4c1baaad.png)

*The first step makes a thread from 3 back to 4.*

### Dry Run

| Step | curr | pred | Action | Output |
|---|---|---|---|---|
| 1 | 4 | 3 | 3.right is null, so make thread 3 → 4 and go left | empty |
| 2 | 2 | 1 | 1.right is null, so make thread 1 → 2 and go left | empty |
| 3 | 1 | none | no left child, visit 1 and follow the thread to 2 | 1 |
| 4 | 2 | 1 | 1.right is 2, so remove the thread, visit 2 and go right | 1 2 |
| 5 | 3 | none | no left child, visit 3 and follow the thread to 4 | 1 2 3 |
| 6 | 4 | 3 | 3.right is 4, so remove the thread, visit 4 and go right | 1 2 3 4 |
| 7 | 6 | none | no left child, visit 6 and move right to null | 1 2 3 4 6 |

The output is **1 2 3 4 6**, the correct inorder. Both threads were removed, so the tree is back to its original shape.

> 💡 **A thread is made on the first visit and removed on the second.** Seeing `pred.right == curr` is how the walk knows the left side is done.

> **Note:** Interviewers rarely ask you to code Morris from scratch. They do expect you to explain the thread idea and say it runs in O(n) time and O(1) space.

## 10. Code Implementation

The program below has one function for each problem in this doc. `main` builds each example tree with `deserialize`, runs every function and prints the results from the dry runs.

C# uses PascalCase method names. In Python, `max_diameter`, `max_sum` and `pre_index` live inside the outer function. The inner function changes them with `nonlocal`.

**cpp**

```cpp
#include <iostream>
#include <sstream>
#include <string>
#include <vector>
#include <unordered_map>
#include <algorithm>
#include <climits>
using namespace std;

struct TreeNode {
    int val;
    TreeNode* left;
    TreeNode* right;
    TreeNode(int v) : val(v), left(nullptr), right(nullptr) {}
};

TreeNode* lowestCommonAncestor(TreeNode* root, TreeNode* p, TreeNode* q) {
    if (!root || root == p || root == q) {
        return root;
    }
    TreeNode* left = lowestCommonAncestor(root->left, p, q);
    TreeNode* right = lowestCommonAncestor(root->right, p, q);
    if (left && right) {
        return root;
    }
    return left ? left : right;
}

int maxDiameter = 0;

int height(TreeNode* node) {
    if (!node) {
        return 0;
    }
    int leftHeight = height(node->left);
    int rightHeight = height(node->right);
    maxDiameter = max(maxDiameter, leftHeight + rightHeight);
    return 1 + max(leftHeight, rightHeight);
}

int diameterOfBinaryTree(TreeNode* root) {
    maxDiameter = 0;
    height(root);
    return maxDiameter;
}

int maxSum = INT_MIN;

int gain(TreeNode* node) {
    if (!node) {
        return 0;
    }
    int leftGain = max(0, gain(node->left));
    int rightGain = max(0, gain(node->right));
    maxSum = max(maxSum, node->val + leftGain + rightGain);
    return node->val + max(leftGain, rightGain);
}

int maxPathSum(TreeNode* root) {
    maxSum = INT_MIN;
    gain(root);
    return maxSum;
}

int preIndex = 0;
unordered_map<int, int> inorderIndex;

TreeNode* build(vector<int>& preorder, int lo, int hi) {
    if (lo > hi) {
        return nullptr;
    }
    int rootVal = preorder[preIndex++];
    TreeNode* root = new TreeNode(rootVal);
    int mid = inorderIndex[rootVal];
    root->left = build(preorder, lo, mid - 1);
    root->right = build(preorder, mid + 1, hi);
    return root;
}

TreeNode* buildTree(vector<int>& preorder, vector<int>& inorder) {
    preIndex = 0;
    inorderIndex.clear();
    for (int i = 0; i < (int)inorder.size(); i++) {
        inorderIndex[inorder[i]] = i;
    }
    return build(preorder, 0, (int)inorder.size() - 1);
}

void writeNode(TreeNode* node, vector<string>& out) {
    if (!node) {
        out.push_back("N");
        return;
    }
    out.push_back(to_string(node->val));
    writeNode(node->left, out);
    writeNode(node->right, out);
}

string serialize(TreeNode* root) {
    vector<string> out;
    writeNode(root, out);
    string result;
    for (int i = 0; i < (int)out.size(); i++) {
        if (i > 0) {
            result += ",";
        }
        result += out[i];
    }
    return result;
}

TreeNode* readNode(vector<string>& vals, int& pos) {
    string val = vals[pos++];
    if (val == "N") {
        return nullptr;
    }
    TreeNode* node = new TreeNode(stoi(val));
    node->left = readNode(vals, pos);
    node->right = readNode(vals, pos);
    return node;
}

TreeNode* deserialize(string data) {
    vector<string> vals;
    stringstream ss(data);
    string token;
    while (getline(ss, token, ',')) {
        vals.push_back(token);
    }
    int pos = 0;
    return readNode(vals, pos);
}

void flatten(TreeNode* root) {
    TreeNode* curr = root;
    while (curr) {
        if (curr->left) {
            TreeNode* rightmost = curr->left;
            while (rightmost->right) {
                rightmost = rightmost->right;
            }
            rightmost->right = curr->right;
            curr->right = curr->left;
            curr->left = nullptr;
        }
        curr = curr->right;
    }
}

vector<int> inorderTraversal(TreeNode* root) {
    vector<int> result;
    TreeNode* curr = root;
    while (curr) {
        if (!curr->left) {
            result.push_back(curr->val);
            curr = curr->right;
        } else {
            TreeNode* pred = curr->left;
            while (pred->right && pred->right != curr) {
                pred = pred->right;
            }
            if (!pred->right) {
                pred->right = curr;
                curr = curr->left;
            } else {
                pred->right = nullptr;
                result.push_back(curr->val);
                curr = curr->right;
            }
        }
    }
    return result;
}

int main() {
    TreeNode* root = deserialize("1,2,4,N,N,5,N,N,3,N,N");
    TreeNode* four = root->left->left;
    TreeNode* five = root->left->right;
    TreeNode* three = root->right;
    cout << "LCA(4, 5) = " << lowestCommonAncestor(root, four, five)->val << endl;
    cout << "LCA(4, 3) = " << lowestCommonAncestor(root, four, three)->val << endl;
    cout << "Diameter = " << diameterOfBinaryTree(root) << endl;

    TreeNode* pathTree = deserialize("10,2,N,N,10,20,N,N,1,N,N");
    cout << "Max path sum = " << maxPathSum(pathTree) << endl;

    vector<int> preorder = {3, 9, 20, 15, 7};
    vector<int> inorder = {9, 3, 15, 20, 7};
    cout << "Built tree = " << serialize(buildTree(preorder, inorder)) << endl;

    string data = serialize(deserialize("1,2,N,N,3,4,N,N,5,N,N"));
    cout << "Serialized = " << data << endl;

    TreeNode* flatTree = deserialize("1,2,3,N,N,4,N,N,5,N,6,N,N");
    flatten(flatTree);
    cout << "Flattened =";
    for (TreeNode* node = flatTree; node; node = node->right) {
        cout << " " << node->val;
    }
    cout << endl;

    TreeNode* morrisTree = deserialize("4,2,1,N,N,3,N,N,6,N,N");
    cout << "Morris inorder =";
    for (int v : inorderTraversal(morrisTree)) {
        cout << " " << v;
    }
    cout << endl;
    cout << "Tree after Morris = " << serialize(morrisTree) << endl;
    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    static TreeNode lowestCommonAncestor(TreeNode root, TreeNode p, TreeNode q) {
        if (root == null || root == p || root == q) {
            return root;
        }
        TreeNode left = lowestCommonAncestor(root.left, p, q);
        TreeNode right = lowestCommonAncestor(root.right, p, q);
        if (left != null && right != null) {
            return root;
        }
        return left != null ? left : right;
    }

    static int maxDiameter = 0;

    static int height(TreeNode node) {
        if (node == null) {
            return 0;
        }
        int leftHeight = height(node.left);
        int rightHeight = height(node.right);
        maxDiameter = Math.max(maxDiameter, leftHeight + rightHeight);
        return 1 + Math.max(leftHeight, rightHeight);
    }

    static int diameterOfBinaryTree(TreeNode root) {
        maxDiameter = 0;
        height(root);
        return maxDiameter;
    }

    static int maxSum = Integer.MIN_VALUE;

    static int gain(TreeNode node) {
        if (node == null) {
            return 0;
        }
        int leftGain = Math.max(0, gain(node.left));
        int rightGain = Math.max(0, gain(node.right));
        maxSum = Math.max(maxSum, node.val + leftGain + rightGain);
        return node.val + Math.max(leftGain, rightGain);
    }

    static int maxPathSum(TreeNode root) {
        maxSum = Integer.MIN_VALUE;
        gain(root);
        return maxSum;
    }

    static int preIndex = 0;
    static Map<Integer, Integer> inorderIndex = new HashMap<>();

    static TreeNode build(int[] preorder, int lo, int hi) {
        if (lo > hi) {
            return null;
        }
        int rootVal = preorder[preIndex++];
        TreeNode root = new TreeNode(rootVal);
        int mid = inorderIndex.get(rootVal);
        root.left = build(preorder, lo, mid - 1);
        root.right = build(preorder, mid + 1, hi);
        return root;
    }

    static TreeNode buildTree(int[] preorder, int[] inorder) {
        preIndex = 0;
        inorderIndex.clear();
        for (int i = 0; i < inorder.length; i++) {
            inorderIndex.put(inorder[i], i);
        }
        return build(preorder, 0, inorder.length - 1);
    }

    static void writeNode(TreeNode node, List<String> out) {
        if (node == null) {
            out.add("N");
            return;
        }
        out.add(String.valueOf(node.val));
        writeNode(node.left, out);
        writeNode(node.right, out);
    }

    static String serialize(TreeNode root) {
        List<String> out = new ArrayList<>();
        writeNode(root, out);
        return String.join(",", out);
    }

    static int pos = 0;

    static TreeNode readNode(String[] vals) {
        String val = vals[pos++];
        if (val.equals("N")) {
            return null;
        }
        TreeNode node = new TreeNode(Integer.parseInt(val));
        node.left = readNode(vals);
        node.right = readNode(vals);
        return node;
    }

    static TreeNode deserialize(String data) {
        pos = 0;
        return readNode(data.split(","));
    }

    static void flatten(TreeNode root) {
        TreeNode curr = root;
        while (curr != null) {
            if (curr.left != null) {
                TreeNode rightmost = curr.left;
                while (rightmost.right != null) {
                    rightmost = rightmost.right;
                }
                rightmost.right = curr.right;
                curr.right = curr.left;
                curr.left = null;
            }
            curr = curr.right;
        }
    }

    static List<Integer> inorderTraversal(TreeNode root) {
        List<Integer> result = new ArrayList<>();
        TreeNode curr = root;
        while (curr != null) {
            if (curr.left == null) {
                result.add(curr.val);
                curr = curr.right;
            } else {
                TreeNode pred = curr.left;
                while (pred.right != null && pred.right != curr) {
                    pred = pred.right;
                }
                if (pred.right == null) {
                    pred.right = curr;
                    curr = curr.left;
                } else {
                    pred.right = null;
                    result.add(curr.val);
                    curr = curr.right;
                }
            }
        }
        return result;
    }

    public static void main(String[] args) {
        TreeNode root = deserialize("1,2,4,N,N,5,N,N,3,N,N");
        TreeNode four = root.left.left;
        TreeNode five = root.left.right;
        TreeNode three = root.right;
        System.out.println("LCA(4, 5) = " + lowestCommonAncestor(root, four, five).val);
        System.out.println("LCA(4, 3) = " + lowestCommonAncestor(root, four, three).val);
        System.out.println("Diameter = " + diameterOfBinaryTree(root));

        TreeNode pathTree = deserialize("10,2,N,N,10,20,N,N,1,N,N");
        System.out.println("Max path sum = " + maxPathSum(pathTree));

        int[] preorder = {3, 9, 20, 15, 7};
        int[] inorder = {9, 3, 15, 20, 7};
        System.out.println("Built tree = " + serialize(buildTree(preorder, inorder)));

        String data = serialize(deserialize("1,2,N,N,3,4,N,N,5,N,N"));
        System.out.println("Serialized = " + data);

        TreeNode flatTree = deserialize("1,2,3,N,N,4,N,N,5,N,6,N,N");
        flatten(flatTree);
        StringBuilder flat = new StringBuilder("Flattened =");
        for (TreeNode node = flatTree; node != null; node = node.right) {
            flat.append(" ").append(node.val);
        }
        System.out.println(flat);

        TreeNode morrisTree = deserialize("4,2,1,N,N,3,N,N,6,N,N");
        StringBuilder morris = new StringBuilder("Morris inorder =");
        for (int v : inorderTraversal(morrisTree)) {
            morris.append(" ").append(v);
        }
        System.out.println(morris);
        System.out.println("Tree after Morris = " + serialize(morrisTree));
    }
}

class TreeNode {
    int val;
    TreeNode left;
    TreeNode right;

    TreeNode(int val) {
        this.val = val;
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


def lowest_common_ancestor(root, p, q):
    if root is None or root is p or root is q:
        return root
    left = lowest_common_ancestor(root.left, p, q)
    right = lowest_common_ancestor(root.right, p, q)
    if left and right:
        return root
    return left if left else right


def diameter_of_binary_tree(root):
    max_diameter = 0

    def height(node):
        nonlocal max_diameter
        if node is None:
            return 0
        left_height = height(node.left)
        right_height = height(node.right)
        max_diameter = max(max_diameter, left_height + right_height)
        return 1 + max(left_height, right_height)

    height(root)
    return max_diameter


def max_path_sum(root):
    max_sum = float("-inf")

    def gain(node):
        nonlocal max_sum
        if node is None:
            return 0
        left_gain = max(0, gain(node.left))
        right_gain = max(0, gain(node.right))
        max_sum = max(max_sum, node.val + left_gain + right_gain)
        return node.val + max(left_gain, right_gain)

    gain(root)
    return max_sum


def build_tree(preorder, inorder):
    inorder_index = {val: i for i, val in enumerate(inorder)}
    pre_index = 0

    def build(lo, hi):
        nonlocal pre_index
        if lo > hi:
            return None
        root_val = preorder[pre_index]
        pre_index += 1
        root = TreeNode(root_val)
        mid = inorder_index[root_val]
        root.left = build(lo, mid - 1)
        root.right = build(mid + 1, hi)
        return root

    return build(0, len(inorder) - 1)


def serialize(root):
    out = []

    def write_node(node):
        if node is None:
            out.append("N")
            return
        out.append(str(node.val))
        write_node(node.left)
        write_node(node.right)

    write_node(root)
    return ",".join(out)


def deserialize(data):
    vals = iter(data.split(","))

    def read_node():
        val = next(vals)
        if val == "N":
            return None
        node = TreeNode(int(val))
        node.left = read_node()
        node.right = read_node()
        return node

    return read_node()


def flatten(root):
    curr = root
    while curr is not None:
        if curr.left is not None:
            rightmost = curr.left
            while rightmost.right is not None:
                rightmost = rightmost.right
            rightmost.right = curr.right
            curr.right = curr.left
            curr.left = None
        curr = curr.right


def inorder_traversal(root):
    result = []
    curr = root
    while curr is not None:
        if curr.left is None:
            result.append(curr.val)
            curr = curr.right
        else:
            pred = curr.left
            while pred.right is not None and pred.right is not curr:
                pred = pred.right
            if pred.right is None:
                pred.right = curr
                curr = curr.left
            else:
                pred.right = None
                result.append(curr.val)
                curr = curr.right
    return result


if __name__ == "__main__":
    root = deserialize("1,2,4,N,N,5,N,N,3,N,N")
    four = root.left.left
    five = root.left.right
    three = root.right
    print("LCA(4, 5) =", lowest_common_ancestor(root, four, five).val)
    print("LCA(4, 3) =", lowest_common_ancestor(root, four, three).val)
    print("Diameter =", diameter_of_binary_tree(root))

    path_tree = deserialize("10,2,N,N,10,20,N,N,1,N,N")
    print("Max path sum =", max_path_sum(path_tree))

    preorder = [3, 9, 20, 15, 7]
    inorder = [9, 3, 15, 20, 7]
    print("Built tree =", serialize(build_tree(preorder, inorder)))

    data = serialize(deserialize("1,2,N,N,3,4,N,N,5,N,N"))
    print("Serialized =", data)

    flat_tree = deserialize("1,2,3,N,N,4,N,N,5,N,6,N,N")
    flatten(flat_tree)
    flat = []
    node = flat_tree
    while node is not None:
        flat.append(str(node.val))
        node = node.right
    print("Flattened =", " ".join(flat))

    morris_tree = deserialize("4,2,1,N,N,3,N,N,6,N,N")
    print("Morris inorder =", " ".join(str(v) for v in inorder_traversal(morris_tree)))
    print("Tree after Morris =", serialize(morris_tree))

```

**csharp**

```csharp
using System;
using System.Collections.Generic;

class TreeNode
{
    public int Val;
    public TreeNode Left;
    public TreeNode Right;

    public TreeNode(int val)
    {
        Val = val;
    }
}

class Program
{
    static TreeNode LowestCommonAncestor(TreeNode root, TreeNode p, TreeNode q)
    {
        if (root == null || root == p || root == q)
        {
            return root;
        }
        TreeNode left = LowestCommonAncestor(root.Left, p, q);
        TreeNode right = LowestCommonAncestor(root.Right, p, q);
        if (left != null && right != null)
        {
            return root;
        }
        return left != null ? left : right;
    }

    static int maxDiameter = 0;

    static int Height(TreeNode node)
    {
        if (node == null)
        {
            return 0;
        }
        int leftHeight = Height(node.Left);
        int rightHeight = Height(node.Right);
        maxDiameter = Math.Max(maxDiameter, leftHeight + rightHeight);
        return 1 + Math.Max(leftHeight, rightHeight);
    }

    static int DiameterOfBinaryTree(TreeNode root)
    {
        maxDiameter = 0;
        Height(root);
        return maxDiameter;
    }

    static int maxSum = int.MinValue;

    static int Gain(TreeNode node)
    {
        if (node == null)
        {
            return 0;
        }
        int leftGain = Math.Max(0, Gain(node.Left));
        int rightGain = Math.Max(0, Gain(node.Right));
        maxSum = Math.Max(maxSum, node.Val + leftGain + rightGain);
        return node.Val + Math.Max(leftGain, rightGain);
    }

    static int MaxPathSum(TreeNode root)
    {
        maxSum = int.MinValue;
        Gain(root);
        return maxSum;
    }

    static int preIndex = 0;
    static Dictionary<int, int> inorderIndex = new Dictionary<int, int>();

    static TreeNode Build(int[] preorder, int lo, int hi)
    {
        if (lo > hi)
        {
            return null;
        }
        int rootVal = preorder[preIndex++];
        TreeNode root = new TreeNode(rootVal);
        int mid = inorderIndex[rootVal];
        root.Left = Build(preorder, lo, mid - 1);
        root.Right = Build(preorder, mid + 1, hi);
        return root;
    }

    static TreeNode BuildTree(int[] preorder, int[] inorder)
    {
        preIndex = 0;
        inorderIndex.Clear();
        for (int i = 0; i < inorder.Length; i++)
        {
            inorderIndex[inorder[i]] = i;
        }
        return Build(preorder, 0, inorder.Length - 1);
    }

    static void WriteNode(TreeNode node, List<string> output)
    {
        if (node == null)
        {
            output.Add("N");
            return;
        }
        output.Add(node.Val.ToString());
        WriteNode(node.Left, output);
        WriteNode(node.Right, output);
    }

    static string Serialize(TreeNode root)
    {
        List<string> output = new List<string>();
        WriteNode(root, output);
        return string.Join(",", output);
    }

    static int pos = 0;

    static TreeNode ReadNode(string[] vals)
    {
        string val = vals[pos++];
        if (val == "N")
        {
            return null;
        }
        TreeNode node = new TreeNode(int.Parse(val));
        node.Left = ReadNode(vals);
        node.Right = ReadNode(vals);
        return node;
    }

    static TreeNode Deserialize(string data)
    {
        pos = 0;
        return ReadNode(data.Split(','));
    }

    static void Flatten(TreeNode root)
    {
        TreeNode curr = root;
        while (curr != null)
        {
            if (curr.Left != null)
            {
                TreeNode rightmost = curr.Left;
                while (rightmost.Right != null)
                {
                    rightmost = rightmost.Right;
                }
                rightmost.Right = curr.Right;
                curr.Right = curr.Left;
                curr.Left = null;
            }
            curr = curr.Right;
        }
    }

    static List<int> InorderTraversal(TreeNode root)
    {
        List<int> result = new List<int>();
        TreeNode curr = root;
        while (curr != null)
        {
            if (curr.Left == null)
            {
                result.Add(curr.Val);
                curr = curr.Right;
            }
            else
            {
                TreeNode pred = curr.Left;
                while (pred.Right != null && pred.Right != curr)
                {
                    pred = pred.Right;
                }
                if (pred.Right == null)
                {
                    pred.Right = curr;
                    curr = curr.Left;
                }
                else
                {
                    pred.Right = null;
                    result.Add(curr.Val);
                    curr = curr.Right;
                }
            }
        }
        return result;
    }

    static void Main()
    {
        TreeNode root = Deserialize("1,2,4,N,N,5,N,N,3,N,N");
        TreeNode four = root.Left.Left;
        TreeNode five = root.Left.Right;
        TreeNode three = root.Right;
        Console.WriteLine("LCA(4, 5) = " + LowestCommonAncestor(root, four, five).Val);
        Console.WriteLine("LCA(4, 3) = " + LowestCommonAncestor(root, four, three).Val);
        Console.WriteLine("Diameter = " + DiameterOfBinaryTree(root));

        TreeNode pathTree = Deserialize("10,2,N,N,10,20,N,N,1,N,N");
        Console.WriteLine("Max path sum = " + MaxPathSum(pathTree));

        int[] preorder = { 3, 9, 20, 15, 7 };
        int[] inorder = { 9, 3, 15, 20, 7 };
        Console.WriteLine("Built tree = " + Serialize(BuildTree(preorder, inorder)));

        string data = Serialize(Deserialize("1,2,N,N,3,4,N,N,5,N,N"));
        Console.WriteLine("Serialized = " + data);

        TreeNode flatTree = Deserialize("1,2,3,N,N,4,N,N,5,N,6,N,N");
        Flatten(flatTree);
        string flat = "Flattened =";
        for (TreeNode node = flatTree; node != null; node = node.Right)
        {
            flat += " " + node.Val;
        }
        Console.WriteLine(flat);

        TreeNode morrisTree = Deserialize("4,2,1,N,N,3,N,N,6,N,N");
        Console.WriteLine("Morris inorder = " + string.Join(" ", InorderTraversal(morrisTree)));
        Console.WriteLine("Tree after Morris = " + Serialize(morrisTree));
    }
}

```

**go**

```go
package main

import (
	"fmt"
	"math"
	"strconv"
	"strings"
)

type TreeNode struct {
	Val   int
	Left  *TreeNode
	Right *TreeNode
}

func lowestCommonAncestor(root, p, q *TreeNode) *TreeNode {
	if root == nil || root == p || root == q {
		return root
	}
	left := lowestCommonAncestor(root.Left, p, q)
	right := lowestCommonAncestor(root.Right, p, q)
	if left != nil && right != nil {
		return root
	}
	if left != nil {
		return left
	}
	return right
}

var maxDiameter int

func height(node *TreeNode) int {
	if node == nil {
		return 0
	}
	leftHeight := height(node.Left)
	rightHeight := height(node.Right)
	maxDiameter = max(maxDiameter, leftHeight+rightHeight)
	return 1 + max(leftHeight, rightHeight)
}

func diameterOfBinaryTree(root *TreeNode) int {
	maxDiameter = 0
	height(root)
	return maxDiameter
}

var maxSum int

func gain(node *TreeNode) int {
	if node == nil {
		return 0
	}
	leftGain := max(0, gain(node.Left))
	rightGain := max(0, gain(node.Right))
	maxSum = max(maxSum, node.Val+leftGain+rightGain)
	return node.Val + max(leftGain, rightGain)
}

func maxPathSum(root *TreeNode) int {
	maxSum = math.MinInt64
	gain(root)
	return maxSum
}

var preIndex int
var inorderIndex map[int]int

func build(preorder []int, lo, hi int) *TreeNode {
	if lo > hi {
		return nil
	}
	rootVal := preorder[preIndex]
	preIndex++
	root := &TreeNode{Val: rootVal}
	mid := inorderIndex[rootVal]
	root.Left = build(preorder, lo, mid-1)
	root.Right = build(preorder, mid+1, hi)
	return root
}

func buildTree(preorder []int, inorder []int) *TreeNode {
	preIndex = 0
	inorderIndex = make(map[int]int)
	for i, v := range inorder {
		inorderIndex[v] = i
	}
	return build(preorder, 0, len(inorder)-1)
}

func writeNode(node *TreeNode, out *[]string) {
	if node == nil {
		*out = append(*out, "N")
		return
	}
	*out = append(*out, strconv.Itoa(node.Val))
	writeNode(node.Left, out)
	writeNode(node.Right, out)
}

func serialize(root *TreeNode) string {
	out := []string{}
	writeNode(root, &out)
	return strings.Join(out, ",")
}

func readNode(vals []string, pos *int) *TreeNode {
	val := vals[*pos]
	*pos++
	if val == "N" {
		return nil
	}
	num, _ := strconv.Atoi(val)
	node := &TreeNode{Val: num}
	node.Left = readNode(vals, pos)
	node.Right = readNode(vals, pos)
	return node
}

func deserialize(data string) *TreeNode {
	pos := 0
	return readNode(strings.Split(data, ","), &pos)
}

func flatten(root *TreeNode) {
	curr := root
	for curr != nil {
		if curr.Left != nil {
			rightmost := curr.Left
			for rightmost.Right != nil {
				rightmost = rightmost.Right
			}
			rightmost.Right = curr.Right
			curr.Right = curr.Left
			curr.Left = nil
		}
		curr = curr.Right
	}
}

func inorderTraversal(root *TreeNode) []int {
	result := []int{}
	curr := root
	for curr != nil {
		if curr.Left == nil {
			result = append(result, curr.Val)
			curr = curr.Right
		} else {
			pred := curr.Left
			for pred.Right != nil && pred.Right != curr {
				pred = pred.Right
			}
			if pred.Right == nil {
				pred.Right = curr
				curr = curr.Left
			} else {
				pred.Right = nil
				result = append(result, curr.Val)
				curr = curr.Right
			}
		}
	}
	return result
}

func main() {
	root := deserialize("1,2,4,N,N,5,N,N,3,N,N")
	four := root.Left.Left
	five := root.Left.Right
	three := root.Right
	fmt.Println("LCA(4, 5) =", lowestCommonAncestor(root, four, five).Val)
	fmt.Println("LCA(4, 3) =", lowestCommonAncestor(root, four, three).Val)
	fmt.Println("Diameter =", diameterOfBinaryTree(root))

	pathTree := deserialize("10,2,N,N,10,20,N,N,1,N,N")
	fmt.Println("Max path sum =", maxPathSum(pathTree))

	preorder := []int{3, 9, 20, 15, 7}
	inorder := []int{9, 3, 15, 20, 7}
	fmt.Println("Built tree =", serialize(buildTree(preorder, inorder)))

	data := serialize(deserialize("1,2,N,N,3,4,N,N,5,N,N"))
	fmt.Println("Serialized =", data)

	flatTree := deserialize("1,2,3,N,N,4,N,N,5,N,6,N,N")
	flatten(flatTree)
	fmt.Print("Flattened =")
	for node := flatTree; node != nil; node = node.Right {
		fmt.Print(" ", node.Val)
	}
	fmt.Println()

	morrisTree := deserialize("4,2,1,N,N,3,N,N,6,N,N")
	fmt.Print("Morris inorder =")
	for _, v := range inorderTraversal(morrisTree) {
		fmt.Print(" ", v)
	}
	fmt.Println()
	fmt.Println("Tree after Morris =", serialize(morrisTree))
}

func max(a, b int) int {
	if a > b {
		return a
	}
	return b
}

```

- `lowestCommonAncestor` returns the node when it is empty, `p` or `q`. If both recursive calls return a node, the current node is the LCA.
- `height` updates `maxDiameter` with `leftHeight + rightHeight` but returns `1 + max(leftHeight, rightHeight)`.
- `gain` drops negative gains with `max(0, ...)`, records both sides in `maxSum` and returns one side.
- `buildTree` fills `inorderIndex` first. `build` takes the next preorder value as the root and splits at `mid`.
- `serialize` writes values in preorder with `N` for empty children. `deserialize` reads the pieces back in the same order.
- `flatten` links the rightmost node of the left subtree to the old right child, then moves the left subtree to the right.
- `inorderTraversal` is Morris. It makes a thread when `pred.right` is null and removes it when `pred.right` is `curr`.

The program prints LCA values 2 and 1, diameter 3 and maximum path sum 42. It prints the rebuilt tree as `3,9,N,N,20,15,N,N,7,N,N`, the flattened chain 1 to 6 and the Morris output 1 2 3 4 6.

## 11. Time and Space Complexity

Here n is the number of nodes and h is the height of the tree. A balanced tree has h about log n. A tree shaped like a chain has h = n.

| Problem | Time | Space | Why |
|---|---|---|---|
| Lowest common ancestor | O(n) | O(h) | Each node visited once, recursion depth h |
| Diameter, naive | O(n²) | O(h) | Heights measured again at every node |
| Diameter, one pass | O(n) | O(h) | Height and answer found together |
| Maximum path sum | O(n) | O(h) | Each node visited once |
| Build tree with slicing | O(n²) | O(n²) | Linear search and list copies at every level |
| Build tree with hash map | O(n) | O(n) | O(1) lookup, map holds n values |
| Serialize and deserialize | O(n) | O(n) | String has n values and n + 1 markers |
| Flatten | O(n) | O(1) | Each right edge walked a fixed number of times |
| Morris traversal | O(n) | O(1) | Each edge walked at most three times |

The recursive solutions use O(h) space for the call stack. That is O(log n) for a balanced tree but O(n) for a chain.

Flatten and Morris have a loop inside a loop, which looks like O(n²). It is not. The inner loop only walks right edges inside a left subtree. Each such edge is walked a fixed number of times over the whole run, so the total is O(n).

## 12. Common Mistakes

These are the bugs beginners hit most often in these problems.

- **Returning both sides to the parent.** In maximum path sum this builds a forked path and gives too big an answer. Fix: record both sides, return `node.val + max(leftGain, rightGain)`.
- **Recording the height instead of the path.** In diameter, updating `maxDiameter` with the returned height misses paths that bend. Fix: record `leftHeight + rightHeight`.
- **Starting maxSum at 0.** An all negative tree then returns 0. Fix: start at the smallest integer.
- **Slicing lists while building a tree.** Copying parts of preorder and inorder and searching each time costs O(n²). Fix: use a hash map and a moving `preIndex`.
- **Leaving out the empty child markers.** Without `N` the string cannot tell a left child from a right child. Fix: write a marker for every empty child.
- **Forgetting to remove a Morris thread.** The tree is left changed and later code may loop forever. Fix: when `pred.right == curr`, set it back to null.

## 13. When To Use It

Look for these signals in the problem statement.

- The answer is a path that can start and end anywhere, such as the longest path or the largest sum. Use a global answer and return one side.
- A node must combine results from both children before it can decide. Use postorder.
- The question gives two traversal lists, or asks you to save and load a tree. Use the root and split idea, or preorder with null markers.
- The question says in place or O(1) extra space. Think of rewiring pointers or Morris threads.

![Decision chart. If you must rebuild or store a tree use construct or serialize. Else if a node needs answers from both children use postorder with a global answer. Else if O(1) space is asked use Morris or rewiring, otherwise plain DFS or BFS](images/binary-tree-advanced/14-when-to-use-aa1b51ce.png)

*Three questions pick the right pattern.*

### Classic Problems

- Lowest Common Ancestor of a Binary Tree, LeetCode 236
- Diameter of Binary Tree, LeetCode 543
- Binary Tree Maximum Path Sum, LeetCode 124
- Construct Binary Tree from Preorder and Inorder Traversal, LeetCode 105
- Serialize and Deserialize Binary Tree, LeetCode 297

## 14. Key Takeaways

- Hard tree problems mostly need answers from both children, so they use postorder.
- Return what the parent needs and record what the question asks. Diameter returns a height and records `leftHeight + rightHeight`.
- In maximum path sum drop negative gains, record both sides and return one side.
- The LCA is the first node that gets a non null answer from both of its subtrees.
- Preorder gives the root and inorder gives the split. Preorder with null markers alone is enough to store a tree.
- The rightmost node of the left subtree drives both flatten and Morris traversal, which run in O(1) extra space.
- One pass gives O(n) time where the naive way costs O(n²).

## Related Problems

| # | Problem | Difficulty | Solution |
|---|---|---|---|
| 1 | [Serialize and Deserialize Binary Tree](https://leetcode.com/problems/serialize-and-deserialize-binary-tree/) | Hard | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Binary%20Tree/serialize-and-deserialize-binary-tree.md) |
| 2 | [Lowest Common Ancestor of a Binary Tree](https://leetcode.com/problems/lowest-common-ancestor-of-a-binary-tree/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Binary%20Tree/lowest-common-ancestor-of-a-binary-tree.md) |
| 3 | [Binary Tree Maximum Path Sum](https://leetcode.com/problems/binary-tree-maximum-path-sum/) | Hard | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Binary%20Tree/binary-tree-maximum-path-sum.md) |
