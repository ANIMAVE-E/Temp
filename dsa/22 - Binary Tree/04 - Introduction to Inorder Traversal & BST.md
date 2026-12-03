# Introduction to Inorder Traversal & BST

*Binary Tree › Inorder Traversal (BST Focus)*

Source: https://algorithmxlr8.io/dsa-topic/binary-tree-inorder-bst

🎬 Video lesson: [watch the animation](https://media.algorithmxlr8.io/dsa/binary-tree-inorder-bst-88df9a7d8f6698d491ab.mp4)

[![Video lesson](images/binary-tree-inorder-bst/video-poster.webp)](https://media.algorithmxlr8.io/dsa/binary-tree-inorder-bst-88df9a7d8f6698d491ab.mp4)

## Introduction

A **binary tree** is a set of **nodes** where each node holds a value and has at most two children, a left one and a right one. **Inorder traversal** visits every node of a binary tree in the order Left → Root → Right.

Picture each node of the tree as a house standing along a road. Some houses sit higher up the hill and some lower. If you walk the road from left to right, you pass every house once in its left to right position. Inorder visits the nodes in exactly that order.

On a **binary search tree** (BST) this left to right walk gives the values in sorted order. That single fact solves a big family of interview questions. Checking whether a tree is a valid BST and finding the kth smallest value are two of them.

By the end of this doc you will be able to write inorder with recursion or with a stack and use it to solve BST problems in O(n).

![BST with root 4, children 2 and 6, and leaves 1, 3, 5 and 7. Inorder Left, Root, Right gives 1 to 7 in order](images/binary-tree-inorder-bst/01-overview-5cd8b25b.png)

*Inorder on this BST reads the values as 1, 2, 3, 4, 5, 6, 7.*

## 1. The Problem It Solves

A **binary search tree** is a binary tree with one rule at every node. Every value on the node's left side (its left child and everything below it) is smaller than the node. Every value on its right side is bigger.

Take the BST from the Introduction. The root is 4 with children 2 and 6. Node 2 has children 1 and 3 and node 6 has children 5 and 7. The question is simple: print its values in **sorted order**.

### The Naive Way

The naive way ignores the shape of the tree. Visit the nodes in any order and put the values in an array. Then sort the array.

A top down visit gives 4, 2, 1, 3, 6, 5, 7. Sorting it gives 1, 2, 3, 4, 5, 6, 7. The answer is right, but look at the cost.

![Values collected in the order 4, 2, 1, 3, 6, 5, 7 go through an extra O(n log n) sort to become 1 to 7](images/binary-tree-inorder-bst/02-naive-1950b237.png)

*The naive way collects the values and then pays for a full sort.*

### Why the Naive Way Is Wasteful

Collecting n values costs O(n). Sorting them costs O(n log n) more and needs an extra array of n values.

The BST already keeps its values in order through its shape. Sorting them again throws that order away and rebuilds it. Other BST questions have the same issue. Checking a tree or finding the 3rd smallest value both become easy once you can read the values in order without sorting.

## 2. The Core Idea

Look at the root 4. The BST rule says every value on its left side is smaller than 4. Every value on its right side is bigger than 4.

So in sorted order all the left values must come first. Then comes 4. Then come all the right values. That is exactly the order Left → Root → Right.

![Root 4 with its left subtree 1, 2, 3 all smaller and its right subtree 5, 6, 7 all bigger. Left, then 4, then right gives sorted order](images/binary-tree-inorder-bst/03-core-idea-892c5812.png)

*Everything smaller sits on the left and everything bigger on the right.*

> 💡 **Inorder = Left → Root → Right. On a BST it always gives the values in ascending sorted order.**

Why is this always true? The same rule holds inside every smaller part of the tree. The left side of 4 is itself a BST with root 2. Inorder prints 1 before 2 and 3 after it, so that part also comes out sorted.

Each part comes out sorted on its own. Each root then sits between its smaller left part and its bigger right part. Putting these sorted pieces together in that order gives one fully sorted list.

On a binary tree with no BST rule, inorder still visits every node once. The order is simply not sorted. Section 4 shows this on a plain tree.

## 3. How Inorder Works

First a few words we will use all the time. The top node is the **root**. A node with no children is a **leaf**.

The **left subtree** of a node is its left child together with everything below that child. The **right subtree** is the same on the right side. A missing child is written as `null` and counts as an empty subtree.

A **traversal** visits every node exactly once. To **visit** a node means to do the work for it, such as adding its value to a result list.

### The Three Steps

Inorder does these three steps at every node, in this order.

- **Go left**: run inorder on the whole left subtree.
- **Visit**: add the current node's value to the result.
- **Go right**: run inorder on the whole right subtree.

For an empty subtree there is nothing to do, so the function just returns. This is the **base case** that stops the recursion.

![Tiny tree with root 2, left child 1 and right child 3. Visit order is 1 first, 2 second and 3 third](images/binary-tree-inorder-bst/04-three-steps-68d6ba76.png)

*On a three node tree inorder visits left, then root, then right.*

On the tiny tree above the root is 2. Inorder first finishes the left subtree and visits 1. Then it visits 2 and then 3. The result is 1, 2, 3.

The name comes from where the root is visited. **Preorder** visits the root before its subtrees and **postorder** visits it after them. **Inorder** visits it in between.

> **Note:** Inorder needs a clear left and right side. That is why it is defined for binary trees and not for trees whose nodes have many children.

## 4. Step by Step on a Plain Tree

Let us run inorder on a tree with no BST rule. The root is 1. Its children are 2 and 3. Node 2 has children 4 and 5 and node 3 has children 6 and 7.

![Plain tree with root 1, children 2 and 3 and leaves 4, 5, 6, 7. Visit order is 4, 2, 5, 1, 6, 3, 7](images/binary-tree-inorder-bst/05-plain-order-22495f9d.png)

*Each node shows when inorder visits it. Node 4 comes first.*

Follow the three steps at every node. We never visit a node until its whole left subtree is done.

| Step | At node | What happens | Result |
|---|---|---|---|
| 1 | 1 | Has a left child, so go left to 2 | empty |
| 2 | 2 | Has a left child, so go left to 4 | empty |
| 3 | 4 | No left child. Visit 4. No right child, go back to 2 | 4 |
| 4 | 2 | Left side done. Visit 2, then go right to 5 | 4, 2 |
| 5 | 5 | Leaf. Visit 5. Subtree of 2 is done, go back to 1 | 4, 2, 5 |
| 6 | 1 | Left subtree done. Visit 1, then go right to 3 | 4, 2, 5, 1 |
| 7 | 3 | Has a left child, so go left to 6 | 4, 2, 5, 1 |
| 8 | 6 | Leaf. Visit 6, go back to 3 | 4, 2, 5, 1, 6 |
| 9 | 3 | Left side done. Visit 3, then go right to 7 | 4, 2, 5, 1, 6, 3 |
| 10 | 7 | Leaf. Visit 7. Traversal ends | 4, 2, 5, 1, 6, 3, 7 |

Look at step 6. The root 1 is visited only after its whole left subtree is finished. That subtree gave 4, 2 and 5.

![At step 6 nodes 4, 2 and 5 are already in the result, node 1 is visited now and 3, 6, 7 are not reached yet](images/binary-tree-inorder-bst/06-plain-midway-5480bcbb.png)

*Step 6: the left subtree is finished, so the root 1 is visited.*

The final order is **4, 2, 5, 1, 6, 3, 7**. It is not sorted because this tree does not follow the BST rule. Inorder only promises sorted output on a BST.

## 5. Step by Step on a BST

Now run the very same steps on the BST from the Introduction. The root is 4 with children 2 and 6. Node 2 has children 1 and 3 and node 6 has children 5 and 7.

Remember that the BST rule covers whole subtrees. Every value anywhere in the left subtree of 4 is smaller than 4, not only its direct child 2.

![BST with root 4. Visit order is 1 first and 7 last. It matches sorted order](images/binary-tree-inorder-bst/07-bst-order-8ed62375.png)

*Each node shows when inorder visits it. The visit order matches the sorted order.*

| Step | At node | What happens | Result |
|---|---|---|---|
| 1 | 4 | Has a left child, so go left to 2 | empty |
| 2 | 2 | Has a left child, so go left to 1 | empty |
| 3 | 1 | Leaf. Visit 1, go back to 2 | 1 |
| 4 | 2 | Left side done. Visit 2, then go right to 3 | 1, 2 |
| 5 | 3 | Leaf. Visit 3. Subtree of 2 is done, go back to 4 | 1, 2, 3 |
| 6 | 4 | Left subtree done. Visit 4, then go right to 6 | 1, 2, 3, 4 |
| 7 | 6 | Has a left child, so go left to 5 | 1, 2, 3, 4 |
| 8 | 5 | Leaf. Visit 5, go back to 6 | 1, 2, 3, 4, 5 |
| 9 | 6 | Left side done. Visit 6, then go right to 7 | 1, 2, 3, 4, 5, 6 |
| 10 | 7 | Leaf. Visit 7. Traversal ends | 1, 2, 3, 4, 5, 6, 7 |

The output is **1, 2, 3, 4, 5, 6, 7**. It came out sorted with no sorting step at all.

The steps were exactly the same as on the plain tree. Only the values changed. The sorted result comes from the BST rule and not from anything special in the traversal.

> 💡 If the inorder output of a tree is not strictly increasing, the tree is **not a valid BST**. Section 8 turns this into a check.

> **Note:** Some BSTs allow equal values on one side. Then inorder gives a non decreasing order such as 1, 2, 2, 3. Most interview BSTs have distinct values and give a strictly increasing order.

## 6. Iterative Inorder With a Stack

Recursion remembers which node to come back to by using the call stack. We can do the same job with our own **stack**. A stack is a list where you add (push) and remove (pop) only at the top.

The stack version is useful when the tree is very deep and deep recursion could crash the program. We keep a pointer `curr` to the node we are exploring and a stack `st` of nodes waiting to be visited.

### The Loop

- Go left as far as possible from `curr`. Push every node on the way.
- When `curr` becomes null, pop the top node and visit it.
- Set `curr` to the right child of the popped node and repeat.
- Stop when `curr` is null and the stack is empty.

Why is a popped node always ready to visit? It was pushed before we went into its left subtree. Every node of that subtree was pushed later, so it was popped and visited earlier.

### Go Left From the Root

On the BST `curr` starts at 4. It pushes 4, then 2, then 1. Node 1 has no left child, so `curr` becomes null.

![Nodes 4, 2 and 1 on the left edge are in the stack. Nodes 3, 6, 5 and 7 are untouched](images/binary-tree-inorder-bst/08-stack-go-left-c945d82f.png)

*The first inner loop pushes the whole left edge: 4, 2, 1.*

### The Full Run

| Step | Action | Stack (bottom to top) | Result |
|---|---|---|---|
| 1 | Push 4, 2, 1 going left. curr = null | 4, 2, 1 | empty |
| 2 | Pop 1 and visit. curr = right of 1 = null | 4, 2 | 1 |
| 3 | Pop 2 and visit. curr = 3 | 4 | 1, 2 |
| 4 | Push 3. curr = left of 3 = null | 4, 3 | 1, 2 |
| 5 | Pop 3 and visit. curr = null | 4 | 1, 2, 3 |
| 6 | Pop 4 and visit. curr = 6 | empty | 1, 2, 3, 4 |
| 7 | Push 6, 5 going left. curr = null | 6, 5 | 1, 2, 3, 4 |
| 8 | Pop 5 and visit. curr = null | 6 | 1, 2, 3, 4, 5 |
| 9 | Pop 6 and visit. curr = 7 | empty | 1, 2, 3, 4, 5, 6 |
| 10 | Push 7. curr = null | 7 | 1, 2, 3, 4, 5, 6 |
| 11 | Pop 7 and visit. curr = null | empty | 1, 2, 3, 4, 5, 6, 7 |

![After step 7 nodes 1, 2, 3 and 4 are in the result and 6 and 5 are in the stack. Node 7 is not reached](images/binary-tree-inorder-bst/09-stack-right-593930f9.png)

*After step 7 the loop has moved into the right subtree of 4.*

After step 11 `curr` is null and the stack is empty, so the loop stops. The result is 1, 2, 3, 4, 5, 6, 7, the same as the recursive run.

The stack never held more than 3 nodes. That is the number of levels in this tree.

> **Note:** The loop condition `curr != null || stack not empty` needs both parts. After step 2 `curr` is null but nodes still wait in the stack. After step 6 the stack is empty but `curr` still points to 6.

## 7. Code Implementation

The program has three functions. `inorder` is the recursive version and adds values to `result`. `inorderIterative` does the same job with a stack and returns the list.

`reverseInorder` visits Right → Root → Left. Section 9 explains where it helps. The `main` function builds both trees from the dry runs and prints the three orders.

C# uses PascalCase names. Python uses snake_case names such as `inorder_iterative`.

**cpp**

```cpp
#include <iostream>
#include <stack>
#include <vector>
using namespace std;

struct TreeNode {
    int val;
    TreeNode* left;
    TreeNode* right;
    TreeNode(int v, TreeNode* l = nullptr, TreeNode* r = nullptr) : val(v), left(l), right(r) {}
};

void inorder(TreeNode* root, vector<int>& result) {
    if (!root) return;
    inorder(root->left, result);
    result.push_back(root->val);
    inorder(root->right, result);
}

vector<int> inorderIterative(TreeNode* root) {
    vector<int> result;
    stack<TreeNode*> st;
    TreeNode* curr = root;
    while (curr || !st.empty()) {
        while (curr) {
            st.push(curr);
            curr = curr->left;
        }
        curr = st.top();
        st.pop();
        result.push_back(curr->val);
        curr = curr->right;
    }
    return result;
}

void reverseInorder(TreeNode* root, vector<int>& result) {
    if (!root) return;
    reverseInorder(root->right, result);
    result.push_back(root->val);
    reverseInorder(root->left, result);
}

void printList(const string& label, const vector<int>& values) {
    cout << label << ":";
    for (int v : values) cout << " " << v;
    cout << "\n";
}

int main() {
    TreeNode* plain = new TreeNode(1,
        new TreeNode(2, new TreeNode(4), new TreeNode(5)),
        new TreeNode(3, new TreeNode(6), new TreeNode(7)));
    TreeNode* bst = new TreeNode(4,
        new TreeNode(2, new TreeNode(1), new TreeNode(3)),
        new TreeNode(6, new TreeNode(5), new TreeNode(7)));

    vector<int> a;
    inorder(plain, a);
    printList("plain tree inorder", a);

    printList("bst inorder", inorderIterative(bst));

    vector<int> b;
    reverseInorder(bst, b);
    printList("bst reverse inorder", b);
    return 0;
}
```

**java**

```java
import java.util.ArrayDeque;
import java.util.ArrayList;
import java.util.Deque;
import java.util.List;

public class Main {
    static void inorder(TreeNode root, List<Integer> result) {
        if (root == null) return;
        inorder(root.left, result);
        result.add(root.val);
        inorder(root.right, result);
    }

    static List<Integer> inorderIterative(TreeNode root) {
        List<Integer> result = new ArrayList<>();
        Deque<TreeNode> st = new ArrayDeque<>();
        TreeNode curr = root;
        while (curr != null || !st.isEmpty()) {
            while (curr != null) {
                st.push(curr);
                curr = curr.left;
            }
            curr = st.pop();
            result.add(curr.val);
            curr = curr.right;
        }
        return result;
    }

    static void reverseInorder(TreeNode root, List<Integer> result) {
        if (root == null) return;
        reverseInorder(root.right, result);
        result.add(root.val);
        reverseInorder(root.left, result);
    }

    static void printList(String label, List<Integer> values) {
        StringBuilder sb = new StringBuilder(label + ":");
        for (int v : values) sb.append(" ").append(v);
        System.out.println(sb);
    }

    public static void main(String[] args) {
        TreeNode plain = new TreeNode(1,
            new TreeNode(2, new TreeNode(4), new TreeNode(5)),
            new TreeNode(3, new TreeNode(6), new TreeNode(7)));
        TreeNode bst = new TreeNode(4,
            new TreeNode(2, new TreeNode(1), new TreeNode(3)),
            new TreeNode(6, new TreeNode(5), new TreeNode(7)));

        List<Integer> a = new ArrayList<>();
        inorder(plain, a);
        printList("plain tree inorder", a);

        printList("bst inorder", inorderIterative(bst));

        List<Integer> b = new ArrayList<>();
        reverseInorder(bst, b);
        printList("bst reverse inorder", b);
    }
}

class TreeNode {
    int val;
    TreeNode left;
    TreeNode right;

    TreeNode(int val) {
        this.val = val;
    }

    TreeNode(int val, TreeNode left, TreeNode right) {
        this.val = val;
        this.left = left;
        this.right = right;
    }
}

```

**python**

```python
class TreeNode:
    def __init__(self, val, left=None, right=None):
        self.val = val
        self.left = left
        self.right = right


def inorder(root, result):
    if root is None:
        return
    inorder(root.left, result)
    result.append(root.val)
    inorder(root.right, result)


def inorder_iterative(root):
    result = []
    st = []
    curr = root
    while curr is not None or st:
        while curr is not None:
            st.append(curr)
            curr = curr.left
        curr = st.pop()
        result.append(curr.val)
        curr = curr.right
    return result


def reverse_inorder(root, result):
    if root is None:
        return
    reverse_inorder(root.right, result)
    result.append(root.val)
    reverse_inorder(root.left, result)


def print_list(label, values):
    print(label + ":", " ".join(str(v) for v in values))


if __name__ == "__main__":
    plain = TreeNode(1,
                     TreeNode(2, TreeNode(4), TreeNode(5)),
                     TreeNode(3, TreeNode(6), TreeNode(7)))
    bst = TreeNode(4,
                   TreeNode(2, TreeNode(1), TreeNode(3)),
                   TreeNode(6, TreeNode(5), TreeNode(7)))

    a = []
    inorder(plain, a)
    print_list("plain tree inorder", a)

    print_list("bst inorder", inorder_iterative(bst))

    b = []
    reverse_inorder(bst, b)
    print_list("bst reverse inorder", b)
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

    public TreeNode(int val, TreeNode left = null, TreeNode right = null)
    {
        Val = val;
        Left = left;
        Right = right;
    }
}

class Program
{
    static void Inorder(TreeNode root, List<int> result)
    {
        if (root == null) return;
        Inorder(root.Left, result);
        result.Add(root.Val);
        Inorder(root.Right, result);
    }

    static List<int> InorderIterative(TreeNode root)
    {
        List<int> result = new List<int>();
        Stack<TreeNode> st = new Stack<TreeNode>();
        TreeNode curr = root;
        while (curr != null || st.Count > 0)
        {
            while (curr != null)
            {
                st.Push(curr);
                curr = curr.Left;
            }
            curr = st.Pop();
            result.Add(curr.Val);
            curr = curr.Right;
        }
        return result;
    }

    static void ReverseInorder(TreeNode root, List<int> result)
    {
        if (root == null) return;
        ReverseInorder(root.Right, result);
        result.Add(root.Val);
        ReverseInorder(root.Left, result);
    }

    static void PrintList(string label, List<int> values)
    {
        Console.WriteLine(label + ": " + string.Join(" ", values));
    }

    static void Main()
    {
        TreeNode plain = new TreeNode(1,
            new TreeNode(2, new TreeNode(4), new TreeNode(5)),
            new TreeNode(3, new TreeNode(6), new TreeNode(7)));
        TreeNode bst = new TreeNode(4,
            new TreeNode(2, new TreeNode(1), new TreeNode(3)),
            new TreeNode(6, new TreeNode(5), new TreeNode(7)));

        List<int> a = new List<int>();
        Inorder(plain, a);
        PrintList("plain tree inorder", a);

        PrintList("bst inorder", InorderIterative(bst));

        List<int> b = new List<int>();
        ReverseInorder(bst, b);
        PrintList("bst reverse inorder", b);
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

func inorder(root *TreeNode, result *[]int) {
	if root == nil {
		return
	}
	inorder(root.Left, result)
	*result = append(*result, root.Val)
	inorder(root.Right, result)
}

func inorderIterative(root *TreeNode) []int {
	result := []int{}
	st := []*TreeNode{}
	curr := root
	for curr != nil || len(st) > 0 {
		for curr != nil {
			st = append(st, curr)
			curr = curr.Left
		}
		curr = st[len(st)-1]
		st = st[:len(st)-1]
		result = append(result, curr.Val)
		curr = curr.Right
	}
	return result
}

func reverseInorder(root *TreeNode, result *[]int) {
	if root == nil {
		return
	}
	reverseInorder(root.Right, result)
	*result = append(*result, root.Val)
	reverseInorder(root.Left, result)
}

func printList(label string, values []int) {
	fmt.Print(label + ":")
	for _, v := range values {
		fmt.Print(" ", v)
	}
	fmt.Println()
}

func main() {
	plain := &TreeNode{1,
		&TreeNode{2, &TreeNode{4, nil, nil}, &TreeNode{5, nil, nil}},
		&TreeNode{3, &TreeNode{6, nil, nil}, &TreeNode{7, nil, nil}}}
	bst := &TreeNode{4,
		&TreeNode{2, &TreeNode{1, nil, nil}, &TreeNode{3, nil, nil}},
		&TreeNode{6, &TreeNode{5, nil, nil}, &TreeNode{7, nil, nil}}}

	a := []int{}
	inorder(plain, &a)
	printList("plain tree inorder", a)

	printList("bst inorder", inorderIterative(bst))

	b := []int{}
	reverseInorder(bst, &b)
	printList("bst reverse inorder", b)
}
```

- `if (!root) return;` is the base case. An empty subtree adds nothing.
- The three lines after it are the whole idea. Go left, add `root.val`, then go right. Move the middle line to the top and you get preorder. Move it to the bottom and you get postorder.
- In `inorderIterative` the inner loop pushes nodes while going left. The pop after it always gives the leftmost node that is not yet visited.
- `curr = curr.right` sends the loop into the right subtree of the node just visited. If there is no right child, the next pop goes back up to a waiting node.
- `reverseInorder` is the recursive version with the two calls swapped.
- The program prints 4 2 5 1 6 3 7 for the plain tree. For the BST it prints 1 2 3 4 5 6 7 and then 7 6 5 4 3 2 1. These match the dry runs.

## 8. The Previous Node Trick

Many BST questions only need to compare each value with the value visited just before it. Storing the full sorted list for that wastes O(n) space.

Instead keep one variable `prev` that holds the last visited value. Update it every time a node is visited.

### Validate a BST

A tree with distinct values is a valid BST only if its inorder output is strictly increasing. So during inorder check that each value is bigger than `prev`. If a value is ≤ `prev`, stop and return false.

### Why Parent and Child Checks Fail

A common wrong idea is to check only that each left child is smaller than its parent and each right child is bigger. Look at this tree. Its root is 5 with children 3 and 8, and node 3 has children 1 and 6.

![Tree with root 5, children 3 and 8, and 3 having children 1 and 6. Every parent child check passes but 6 sits left of 5](images/binary-tree-inorder-bst/10-trap-tree-ce6ccad1.png)

*Each parent and child pair looks fine. But 6 is in the left subtree of 5.*

Every parent and child pair passes. But 6 is inside the left subtree of 5 and 6 is bigger than 5. So this is not a BST. Inorder catches it because 6 is printed before 5.

`prev` starts as the smallest possible value. We write it as −∞. Here is the run.

| Step | Node visited | prev before | Check | prev after |
|---|---|---|---|---|
| 1 | 1 | −∞ | 1 > −∞, ok | 1 |
| 2 | 3 | 1 | 3 > 1, ok | 3 |
| 3 | 6 | 3 | 6 > 3, ok | 6 |
| 4 | 5 | 6 | 5 ≤ 6, fail | stop |

The function returns false at step 4. Node 8 is never visited. On the BST 1 to 7 every check passes, so it returns true.

In C++, Java, C# and Go `prev` is a 64 bit number that starts at the smallest 64 bit value. Node values fit in 32 bits, so the first node always passes the check. Python uses `float("-inf")`.

**cpp**

```cpp
#include <climits>
#include <iostream>
using namespace std;

struct TreeNode {
    int val;
    TreeNode* left;
    TreeNode* right;
    TreeNode(int v, TreeNode* l = nullptr, TreeNode* r = nullptr) : val(v), left(l), right(r) {}
};

class Solution {
public:
    long long prev = LLONG_MIN;

    bool inorder(TreeNode* node) {
        if (!node) return true;
        if (!inorder(node->left)) return false;
        if (node->val <= prev) return false;
        prev = node->val;
        return inorder(node->right);
    }

    bool isValidBST(TreeNode* root) {
        return inorder(root);
    }
};

int main() {
    TreeNode* bst = new TreeNode(4,
        new TreeNode(2, new TreeNode(1), new TreeNode(3)),
        new TreeNode(6, new TreeNode(5), new TreeNode(7)));
    TreeNode* trap = new TreeNode(5,
        new TreeNode(3, new TreeNode(1), new TreeNode(6)),
        new TreeNode(8));

    Solution first;
    Solution second;
    cout << boolalpha;
    cout << "bst is valid: " << first.isValidBST(bst) << "\n";
    cout << "trap is valid: " << second.isValidBST(trap) << "\n";
    return 0;
}
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        TreeNode bst = new TreeNode(4,
            new TreeNode(2, new TreeNode(1), new TreeNode(3)),
            new TreeNode(6, new TreeNode(5), new TreeNode(7)));
        TreeNode trap = new TreeNode(5,
            new TreeNode(3, new TreeNode(1), new TreeNode(6)),
            new TreeNode(8));

        System.out.println("bst is valid: " + new Solution().isValidBST(bst));
        System.out.println("trap is valid: " + new Solution().isValidBST(trap));
    }
}

class TreeNode {
    int val;
    TreeNode left;
    TreeNode right;

    TreeNode(int val) {
        this.val = val;
    }

    TreeNode(int val, TreeNode left, TreeNode right) {
        this.val = val;
        this.left = left;
        this.right = right;
    }
}

class Solution {
    long prev = Long.MIN_VALUE;

    boolean inorder(TreeNode node) {
        if (node == null) return true;
        if (!inorder(node.left)) return false;
        if (node.val <= prev) return false;
        prev = node.val;
        return inorder(node.right);
    }

    boolean isValidBST(TreeNode root) {
        return inorder(root);
    }
}

```

**python**

```python
class TreeNode:
    def __init__(self, val, left=None, right=None):
        self.val = val
        self.left = left
        self.right = right


class Solution:
    def __init__(self):
        self.prev = float("-inf")

    def inorder(self, node):
        if node is None:
            return True
        if not self.inorder(node.left):
            return False
        if node.val <= self.prev:
            return False
        self.prev = node.val
        return self.inorder(node.right)

    def is_valid_bst(self, root):
        return self.inorder(root)


if __name__ == "__main__":
    bst = TreeNode(4,
                   TreeNode(2, TreeNode(1), TreeNode(3)),
                   TreeNode(6, TreeNode(5), TreeNode(7)))
    trap = TreeNode(5,
                    TreeNode(3, TreeNode(1), TreeNode(6)),
                    TreeNode(8))

    print("bst is valid:", "true" if Solution().is_valid_bst(bst) else "false")
    print("trap is valid:", "true" if Solution().is_valid_bst(trap) else "false")
```

**csharp**

```csharp
using System;

class TreeNode
{
    public int Val;
    public TreeNode Left;
    public TreeNode Right;

    public TreeNode(int val, TreeNode left = null, TreeNode right = null)
    {
        Val = val;
        Left = left;
        Right = right;
    }
}

class Solution
{
    long prev = long.MinValue;

    bool Inorder(TreeNode node)
    {
        if (node == null) return true;
        if (!Inorder(node.Left)) return false;
        if (node.Val <= prev) return false;
        prev = node.Val;
        return Inorder(node.Right);
    }

    public bool IsValidBST(TreeNode root)
    {
        return Inorder(root);
    }
}

class Program
{
    static void Main()
    {
        TreeNode bst = new TreeNode(4,
            new TreeNode(2, new TreeNode(1), new TreeNode(3)),
            new TreeNode(6, new TreeNode(5), new TreeNode(7)));
        TreeNode trap = new TreeNode(5,
            new TreeNode(3, new TreeNode(1), new TreeNode(6)),
            new TreeNode(8));

        Console.WriteLine("bst is valid: " + (new Solution().IsValidBST(bst) ? "true" : "false"));
        Console.WriteLine("trap is valid: " + (new Solution().IsValidBST(trap) ? "true" : "false"));
    }
}
```

**go**

```go
package main

import (
	"fmt"
	"math"
)

type TreeNode struct {
	Val   int
	Left  *TreeNode
	Right *TreeNode
}

type Solution struct {
	prev int
}

func (s *Solution) inorder(node *TreeNode) bool {
	if node == nil {
		return true
	}
	if !s.inorder(node.Left) {
		return false
	}
	if node.Val <= s.prev {
		return false
	}
	s.prev = node.Val
	return s.inorder(node.Right)
}

func (s *Solution) isValidBST(root *TreeNode) bool {
	return s.inorder(root)
}

func main() {
	bst := &TreeNode{4,
		&TreeNode{2, &TreeNode{1, nil, nil}, &TreeNode{3, nil, nil}},
		&TreeNode{6, &TreeNode{5, nil, nil}, &TreeNode{7, nil, nil}}}
	trap := &TreeNode{5,
		&TreeNode{3, &TreeNode{1, nil, nil}, &TreeNode{6, nil, nil}},
		&TreeNode{8, nil, nil}}

	first := &Solution{prev: math.MinInt64}
	second := &Solution{prev: math.MinInt64}
	fmt.Println("bst is valid:", first.isValidBST(bst))
	fmt.Println("trap is valid:", second.isValidBST(trap))
}
```

- `prev` is a field of the `Solution` object. So every recursive call reads and updates the same value. Use a fresh object for each tree.
- `if (!inorder(node.left)) return false;` stops the whole search as soon as the left side fails.
- `node.val <= prev` uses ≤ and not <. Two equal values break a strict BST.
- The program prints `bst is valid: true` and `trap is valid: false`. These match the table.

> 💡 Keeping only `prev` saves the O(n) list. The recursion still uses **O(h)** stack space, where h is the height of the tree.

## 9. More BST Problems Solved by Inorder

Once you see inorder as the sorted order of a BST, many problems become short loops over that order.

### Kth Smallest Value

Count nodes as you visit them. The kth visited node holds the kth smallest value. Stop the traversal right there.

![With k = 3 inorder visits 1 with count 1, 2 with count 2 and 3 with count 3, then stops. Nodes 4 to 7 are not visited](images/binary-tree-inorder-bst/11-kth-smallest-0a51ebc6.png)

*For k = 3 the third visit is node 3, so the answer is 3.*

For k = 3 the visits are 1, then 2, then 3. The answer is 3. Nodes 4, 5, 6 and 7 are never visited.

### Reverse Inorder

Swap the two calls and visit Right → Root → Left. On a BST this gives descending order: 7, 6, 5, 4, 3, 2, 1.

Use it when the question wants the largest values first. The 2nd value visited is the 2nd largest, which is 6 in our BST.

### Other Uses

- **Minimum absolute difference**. The closest pair of values always sit next to each other in sorted order. Compare each value with `prev`. In our BST every gap is 1.
- **Inorder successor**. This is the next node in inorder. If the node has a right subtree, the successor is the leftmost node there. The successor of 4 is 5.
- **Successor with no right subtree**. Go up to the nearest ancestor whose left subtree holds the node. The successor of 3 is 4.
- **Two Sum in a BST**. Read the values in sorted order. Then use two pointers from both ends.
- **Recover a BST**. If two nodes were swapped by mistake, the inorder output drops in one or two places. Those drops point to the two nodes to swap back.

## 10. Time and Space Complexity

Every version visits each node exactly once and does O(1) work per visit. So the time is O(n) for n nodes.

| Approach | Time | Space | Why |
|---|---|---|---|
| Collect and sort | O(n log n) | O(n) | Sorting n values in an extra array |
| Recursive inorder | O(n) | O(h) | Each node once, call stack as deep as the tree |
| Iterative inorder | O(n) | O(h) | Each node pushed once and popped once |
| Validate with prev | O(n) | O(h) | No list, only the recursion stack |
| Kth smallest with early stop | O(h + k) | O(h) | Walk down the left edge, then k visits |

Here h is the **height** of the tree, the number of levels from the root to the deepest leaf. For a balanced tree h is about log n. For a tree that leans fully to one side h equals n, so the space becomes O(n).

The list of n values that the traversal returns also takes O(n) space. That is the output, not extra working space.

## 11. Common Mistakes

These are the bugs beginners hit most often with inorder and BSTs.

- **Expecting sorted output from any binary tree.** The plain tree gave 4, 2, 5, 1, 6, 3, 7. Fix: only a BST gives sorted inorder output.
- **Checking only parent and child to validate a BST.** The tree in section 8 passes every pair check but is not a BST. Fix: compare each value with `prev` during inorder.
- **Allowing equal values.** Writing `node.val < prev` lets 2, 2 pass. Fix: fail when `node.val <= prev`.
- **Breaking the stack loop condition.** Keeping only `curr != null` stops the loop after popping 1. Fix: loop while `curr` is not null or the stack is not empty.
- **Starting prev at the smallest 32 bit int.** A tree whose first value is exactly that number would fail wrongly. Fix: use a 64 bit start value, or a flag that says no node is visited yet.
- **Thinking the successor is always the right child or the parent.** Fix: if a right subtree exists, take its leftmost node. Otherwise climb to the nearest ancestor that holds the node in its left subtree.

## 12. When To Use It

Look for these signals in the problem statement.

- The input is a **binary search tree** and the answer depends on sorted order.
- It asks for the **kth smallest** or **kth largest** value in a BST.
- It asks whether a tree is a **valid BST**.
- It compares **neighbouring values** in sorted order, such as the smallest gap or a broken pair.
- It asks for the plain Left → Root → Right order of any binary tree.

![Decision: if the tree is not a BST, inorder gives no special order. If it is a BST, use inorder for smallest first and reverse inorder for largest first](images/binary-tree-inorder-bst/12-when-to-use-5e7bd41a.png)

*First check for a BST, then pick the direction you need.*

### Classic Problems

- Binary Tree Inorder Traversal, LeetCode 94
- Validate Binary Search Tree, LeetCode 98
- Kth Smallest Element in a BST, LeetCode 230
- Minimum Absolute Difference in BST, LeetCode 530
- Recover Binary Search Tree, LeetCode 99

## 13. Key Takeaways

- Inorder visits every node in the order Left → Root → Right. A node is visited only after its whole left subtree.
- On a BST inorder gives the values in ascending sorted order. On other trees the order has no special meaning.
- The recursive version is three lines plus a base case. The stack version pushes the left edge, pops, visits and moves right.
- A tree is a valid BST only if its inorder output is strictly increasing. Keep a `prev` value to check this without a list.
- Reverse inorder gives descending order and finds the largest values first.
- Time is O(n) and extra space is O(h), which is O(log n) for a balanced tree and O(n) for a skewed one.

## Related Problems

| # | Problem | Difficulty | Solution |
|---|---|---|---|
| 1 | [Binary Tree Inorder Traversal](https://leetcode.com/problems/binary-tree-inorder-traversal/) | Easy | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Binary%20Tree/binary-tree-inorder-traversal.md) |
| 2 | [Validate Binary Search Tree](https://leetcode.com/problems/validate-binary-search-tree/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Binary%20Tree/validate-binary-search-tree.md) |
| 3 | [Kth Smallest Element in a BST](https://leetcode.com/problems/kth-smallest-element-in-a-bst/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Binary%20Tree/kth-smallest-element-in-a-bst.md) |
| 4 | [Binary Search Tree Iterator](https://leetcode.com/problems/binary-search-tree-iterator/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Bst%20Ordered%20Set/binary-search-tree-iterator.md) |
