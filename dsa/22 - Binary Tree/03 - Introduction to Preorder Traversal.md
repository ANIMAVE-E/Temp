# Introduction to Preorder Traversal

*Binary Tree › Preorder Traversal*

Source: https://algorithmxlr8.io/dsa-topic/binary-tree-preorder

🎬 Video lesson: [watch the animation](https://media.algorithmxlr8.io/dsa/binary-tree-preorder-45b61f51b83a6c1ac003.mp4)

[![Video lesson](images/binary-tree-preorder/video-poster.webp)](https://media.algorithmxlr8.io/dsa/binary-tree-preorder-45b61f51b83a6c1ac003.mp4)

## Introduction

**Preorder traversal** is a way to visit every node of a binary tree in a fixed order. You visit a node first. Then you visit everything in its left subtree and after that everything in its right subtree. The short form is **Root → Left → Right**.

Think of reading the contents page of a book. You read a chapter title first and then the sections inside that chapter. Only when that chapter is over do you move to the next one.

Preorder is one of the three depth first traversals of a tree. Many interview problems use it directly. Copying a tree and saving it as a string both follow this order.

By the end you will be able to write preorder with recursion and with a stack, and trace it by hand on any tree.

![Binary tree with root 1, children 2 and 3, and leaves 4, 5, 6, 7. Preorder gives 1, 2, 4, 5, 3, 6, 7](images/binary-tree-preorder/01-overview-7e87aba5.png)

*Preorder of this tree is 1 → 2 → 4 → 5 → 3 → 6 → 7.*

## 1. The Problem It Solves

A **binary tree** is made of **nodes**. Each node holds a value and has at most two children called the **left child** and the **right child**.

The top node is the **root**. A node with no children is a **leaf**. A child that does not exist is **null**.

We will use one tree through the whole doc. The root is 1 and its children are 2 and 3. Node 2 has children 4 and 5. Node 3 has children 6 and 7.

The task sounds simple. Print every value exactly once in a fixed order. Visiting every node in some order is called a **traversal**.

### The Naive Way

With an array we write one loop and move to the next index. A tree has no next index. Each node has two ways to go.

A first try is to follow one link like a linked list. Start at 1 and keep taking the left child. We print 1, 2 and 4. Then the left child of 4 is null and the walk stops.

![Following only left links visits 1, 2 and 4 while 5, 3, 6 and 7 are never reached](images/binary-tree-preorder/02-left-only-3336f9da.png)

*Following one link reaches only 3 of the 7 nodes.*

### Why the Naive Way Fails

At node 2 we went left and forgot that 5 was waiting on the right. At node 1 we also forgot 3. So 4 of the 7 nodes are missed.

A single pointer cannot remember these unfinished branches. We need a way to come back to a node after its left side is done. We also need a fixed rule for which side goes first. Preorder gives us both.

## 2. The Core Idea

Look at the tree from the root. It is the root node plus two smaller trees hanging below it. The tree under the left child is the **left subtree**. The tree under the right child is the **right subtree**.

![The tree split into the root 1, the left subtree 2, 4, 5 and the right subtree 3, 6, 7](images/binary-tree-preorder/03-subtrees-9d4a3832.png)

*The whole tree is the root plus a left subtree and a right subtree.*

So the preorder of the whole tree is easy to describe. Write the root first. Then write the preorder of the left subtree and then the preorder of the right subtree. For our tree that is 1, then 2, 4, 5, then 3, 6, 7.

Each subtree is again a root with two smaller subtrees. So the same rule works at every level. It stops at a null child, which is an empty tree and adds nothing.

![Decision chart. If the node is null, return. Otherwise visit the node, then do preorder of the left subtree, then of the right subtree](images/binary-tree-preorder/04-core-idea-a44b4ae6.png)

*The whole algorithm is one check and three actions.*

> 💡 **Visit the node first. Then finish the whole left subtree. Then finish the whole right subtree.**

Why does this visit every node exactly once? Every node except the root lives in exactly one subtree of its parent. The rule visits the root once and hands every other node to exactly one of the two smaller calls.

The word **pre** means before. The node is handled before its children. Inorder handles it in the middle and postorder handles it last.

## 3. How It Works

A function that calls itself on a smaller input is called **recursive**. Preorder fits recursion well because its rule is written in terms of smaller subtrees.

### The Base Case

Every recursive function needs a **base case**. This is the input where it stops without calling itself again. For preorder it is a null node. If `root` is null we simply return.

### The Three Lines

- **Visit**: add `root.val` to `result`.
- **Go left**: call `preorder(root.left, result)`.
- **Go right**: call `preorder(root.right, result)`.

The right call only starts after the left call has fully returned. That is why the whole left subtree comes out before anything on the right.

### The Call Stack

How does the program remember to come back to node 2 and go right? The computer keeps a **call stack**. It is a pile of calls that have started but not finished yet. The newest call sits on top.

![Call stack with preorder(4) running on top and preorder(2) and preorder(1) waiting below it](images/binary-tree-preorder/05-call-stack-55f7ce10.png)

*While 4 is being visited, the calls for 2 and 1 wait to go right.*

When `preorder(4)` finishes it is removed from the top. Now `preorder(2)` is on top again and continues with its right child 5. This pile is exactly the memory the naive walk was missing.

> **Note:** Preorder is a **depth first search** (DFS). It goes as deep as it can down one branch before it backs up. Level order is different. It visits the tree one level at a time with a queue.

## 4. Step by Step Example

Let us run `preorder(root, result)` on our tree. `result` starts empty. In the pictures a visited node is grey and the current node is blue.

### Go Down the Left Side

The call for 1 visits 1 and goes left. The call for 2 visits 2 and goes left. The call for 4 visits 4. Both children of 4 are null, so this call returns at once.

Back in the call for 2 the left side is done. It goes right and visits 5. Node 5 is a leaf, so that call returns too. The left subtree of the root is now finished.

![Nodes 1, 2 and 4 are visited and 5 is current. Nodes 3, 6 and 7 are not reached yet. Result is 1, 2, 4, 5](images/binary-tree-preorder/06-dry-left-a558463f.png)

*The whole left subtree is done before the right side starts.*

### Come Back and Go Right

The call for 2 is over and returns to the call for 1. That call now goes right and visits 3.

![Nodes 1, 2, 4 and 5 are visited and 3 is current. Result is 1, 2, 4, 5, 3](images/binary-tree-preorder/07-dry-right-14cdad91.png)

*Only after the left subtree is done does the root go right to 3.*

### Finish the Right Subtree

The call for 3 goes left and visits 6. Then it goes right and visits 7. Both are leaves, so every call returns and the run ends.

![All seven nodes are visited with 7 as the last one. Result is 1, 2, 4, 5, 3, 6, 7](images/binary-tree-preorder/08-dry-final-88b7db1a.png)

*The last node visited is 7 and the traversal is complete.*

| Step | Call | What happens | result |
|---|---|---|---|
| 1 | preorder(1) | visit 1, go left | 1 |
| 2 | preorder(2) | visit 2, go left | 1, 2 |
| 3 | preorder(4) | visit 4, both children null | 1, 2, 4 |
| 4 | preorder(5) | visit 5, return to 2 then 1 | 1, 2, 4, 5 |
| 5 | preorder(3) | visit 3, go left | 1, 2, 4, 5, 3 |
| 6 | preorder(6) | visit 6, return to 3 | 1, 2, 4, 5, 3, 6 |
| 7 | preorder(7) | visit 7, all calls end | 1, 2, 4, 5, 3, 6, 7 |

The final order is **1, 2, 4, 5, 3, 6, 7**. There were 7 visits for 7 nodes. There were also 8 quick calls on null children. Each of the 4 leaves has 2 of them and they return at once.

## 5. Iterative Preorder With a Stack

Recursion uses the call stack for us. We can also keep our own **stack** and use a loop. A stack is a pile where the last item pushed is the first item popped. This rule is called **LIFO**, last in first out.

Why do this? A very deep tree can overflow the call stack. An explicit stack lives in normal memory and avoids that. Interviewers also often ask for this version.

### The Loop

- Push the root onto the stack.
- While the stack is not empty, pop the top node and visit it.
- Push its right child and then its left child. Skip a child that is null.

### Why Right Goes In First

We want the left child to come out next. The stack gives back the last thing pushed. So we push the right child first and the left child second. The left child then sits on top.

![After popping 1, node 3 is pushed first and node 2 second, so 2 is on top of the stack](images/binary-tree-preorder/09-stack-push-7fabae5e.png)

*Pushing 3 before 2 puts 2 on top, so 2 is popped next.*

After 1 the stack holds 3 with 2 on top. Node 2 comes out next, which matches preorder. Node 3 waits under it until the whole left subtree is done.

### The Second Pop

Pop 2 and visit it. Push 5 and then 4. Now 4 is on top with 5 under it and 3 at the bottom.

![Stack after popping 2: 4 on top, then 5, then 3 at the bottom. Result is 1, 2](images/binary-tree-preorder/10-stack-second-52a545a8.png)

*Node 4 is popped next and node 3 still waits at the bottom.*

| Step | Pop and visit | Push | Stack (bottom to top) | result |
|---|---|---|---|---|
| Start | none | 1 | 1 | empty |
| 1 | 1 | 3, then 2 | 3, 2 | 1 |
| 2 | 2 | 5, then 4 | 3, 5, 4 | 1, 2 |
| 3 | 4 | nothing | 3, 5 | 1, 2, 4 |
| 4 | 5 | nothing | 3 | 1, 2, 4, 5 |
| 5 | 3 | 7, then 6 | 7, 6 | 1, 2, 4, 5, 3 |
| 6 | 6 | nothing | 7 | 1, 2, 4, 5, 3, 6 |
| 7 | 7 | nothing | empty | 1, 2, 4, 5, 3, 6, 7 |

The stack is now empty and the order is again **1, 2, 4, 5, 3, 6, 7**. The stack never held more than 3 nodes on this tree.

> 💡 **Push right before left.** The stack is LIFO, so the left child is popped first.

## 6. Preorder vs Inorder vs Postorder

There are three depth first orders. All of them go to the left subtree before the right subtree. The only difference is when the node itself is visited.

![Visit first gives preorder 1 2 4 5 3 6 7. Visit in the middle gives inorder 4 2 5 1 6 3 7. Visit last gives postorder 4 5 2 6 7 3 1](images/binary-tree-preorder/11-three-orders-510bada8.png)

*Moving the visit line changes the order of the output.*

A **BST** is a binary search tree. In it every value on the left of a node is smaller and every value on the right is bigger, so inorder reads it in sorted order.

| Traversal | Order | Our tree | Typical use |
|---|---|---|---|
| Preorder | Root → Left → Right | 1 2 4 5 3 6 7 | Copy or save a tree |
| Inorder | Left → Root → Right | 4 2 5 1 6 3 7 | Sorted order of a BST |
| Postorder | Left → Right → Root | 4 5 2 6 7 3 1 | Delete a tree, subtree sizes |

The program below has all three functions side by side. Look at the line that adds `root.val`. It is the only line that moves.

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

void preorder(TreeNode* root, vector<int>& result) {
    if (!root) return;
    result.push_back(root->val);
    preorder(root->left, result);
    preorder(root->right, result);
}

void inorder(TreeNode* root, vector<int>& result) {
    if (!root) return;
    inorder(root->left, result);
    result.push_back(root->val);
    inorder(root->right, result);
}

void postorder(TreeNode* root, vector<int>& result) {
    if (!root) return;
    postorder(root->left, result);
    postorder(root->right, result);
    result.push_back(root->val);
}

void printList(const vector<int>& values) {
    for (size_t i = 0; i < values.size(); i++) {
        if (i > 0) cout << " ";
        cout << values[i];
    }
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

    vector<int> preList, inList, postList;
    preorder(root, preList);
    inorder(root, inList);
    postorder(root, postList);
    printList(preList);
    printList(inList);
    printList(postList);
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

    static void preorder(TreeNode root, List<Integer> result) {
        if (root == null) return;
        result.add(root.val);
        preorder(root.left, result);
        preorder(root.right, result);
    }

    static void inorder(TreeNode root, List<Integer> result) {
        if (root == null) return;
        inorder(root.left, result);
        result.add(root.val);
        inorder(root.right, result);
    }

    static void postorder(TreeNode root, List<Integer> result) {
        if (root == null) return;
        postorder(root.left, result);
        postorder(root.right, result);
        result.add(root.val);
    }

    static void printList(List<Integer> values) {
        StringBuilder sb = new StringBuilder();
        for (int i = 0; i < values.size(); i++) {
            if (i > 0) sb.append(" ");
            sb.append(values.get(i));
        }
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

        List<Integer> preList = new ArrayList<>();
        List<Integer> inList = new ArrayList<>();
        List<Integer> postList = new ArrayList<>();
        preorder(root, preList);
        inorder(root, inList);
        postorder(root, postList);
        printList(preList);
        printList(inList);
        printList(postList);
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


def preorder(root, result):
    if root is None:
        return
    result.append(root.val)
    preorder(root.left, result)
    preorder(root.right, result)


def inorder(root, result):
    if root is None:
        return
    inorder(root.left, result)
    result.append(root.val)
    inorder(root.right, result)


def postorder(root, result):
    if root is None:
        return
    postorder(root.left, result)
    postorder(root.right, result)
    result.append(root.val)


if __name__ == "__main__":
    root = TreeNode(1)
    root.left = TreeNode(2)
    root.right = TreeNode(3)
    root.left.left = TreeNode(4)
    root.left.right = TreeNode(5)
    root.right.left = TreeNode(6)
    root.right.right = TreeNode(7)

    pre_list, in_list, post_list = [], [], []
    preorder(root, pre_list)
    inorder(root, in_list)
    postorder(root, post_list)
    print(*pre_list)
    print(*in_list)
    print(*post_list)

```

**csharp**

```csharp
using System;
using System.Collections.Generic;

public class TreeNode
{
    public int val;
    public TreeNode left;
    public TreeNode right;

    public TreeNode(int v)
    {
        val = v;
    }
}

public class Program
{
    static void Preorder(TreeNode root, List<int> result)
    {
        if (root == null) return;
        result.Add(root.val);
        Preorder(root.left, result);
        Preorder(root.right, result);
    }

    static void Inorder(TreeNode root, List<int> result)
    {
        if (root == null) return;
        Inorder(root.left, result);
        result.Add(root.val);
        Inorder(root.right, result);
    }

    static void Postorder(TreeNode root, List<int> result)
    {
        if (root == null) return;
        Postorder(root.left, result);
        Postorder(root.right, result);
        result.Add(root.val);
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

        List<int> preList = new List<int>();
        List<int> inList = new List<int>();
        List<int> postList = new List<int>();
        Preorder(root, preList);
        Inorder(root, inList);
        Postorder(root, postList);
        Console.WriteLine(string.Join(" ", preList));
        Console.WriteLine(string.Join(" ", inList));
        Console.WriteLine(string.Join(" ", postList));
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

type TreeNode struct {
	Val   int
	Left  *TreeNode
	Right *TreeNode
}

func preorder(root *TreeNode, result *[]int) {
	if root == nil {
		return
	}
	*result = append(*result, root.Val)
	preorder(root.Left, result)
	preorder(root.Right, result)
}

func inorder(root *TreeNode, result *[]int) {
	if root == nil {
		return
	}
	inorder(root.Left, result)
	*result = append(*result, root.Val)
	inorder(root.Right, result)
}

func postorder(root *TreeNode, result *[]int) {
	if root == nil {
		return
	}
	postorder(root.Left, result)
	postorder(root.Right, result)
	*result = append(*result, root.Val)
}

func printList(values []int) {
	parts := make([]string, len(values))
	for i, v := range values {
		parts[i] = strconv.Itoa(v)
	}
	fmt.Println(strings.Join(parts, " "))
}

func main() {
	root := &TreeNode{Val: 1}
	root.Left = &TreeNode{Val: 2}
	root.Right = &TreeNode{Val: 3}
	root.Left.Left = &TreeNode{Val: 4}
	root.Left.Right = &TreeNode{Val: 5}
	root.Right.Left = &TreeNode{Val: 6}
	root.Right.Right = &TreeNode{Val: 7}

	preList, inList, postList := []int{}, []int{}, []int{}
	preorder(root, &preList)
	inorder(root, &inList)
	postorder(root, &postList)
	printList(preList)
	printList(inList)
	printList(postList)
}

```

It prints the three lines from the table above. Preorder is the first line.

## 7. Code Implementation

`preorder` is the recursive version. It adds the values of the tree under `root` to `result` in preorder. `preorderIterative` does the same job with a loop and an explicit stack and returns the list.

The `main` function builds our 7 node tree and prints both results. C# uses PascalCase method names and Python uses `preorder_iterative`. The stack is called `st` in every language.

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
    TreeNode(int v) : val(v), left(nullptr), right(nullptr) {}
};

void preorder(TreeNode* root, vector<int>& result) {
    if (!root) return;
    result.push_back(root->val);
    preorder(root->left, result);
    preorder(root->right, result);
}

vector<int> preorderIterative(TreeNode* root) {
    vector<int> result;
    if (!root) return result;
    stack<TreeNode*> st;
    st.push(root);
    while (!st.empty()) {
        TreeNode* node = st.top();
        st.pop();
        result.push_back(node->val);
        if (node->right) st.push(node->right);
        if (node->left) st.push(node->left);
    }
    return result;
}

void printList(const vector<int>& values) {
    for (size_t i = 0; i < values.size(); i++) {
        if (i > 0) cout << " ";
        cout << values[i];
    }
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

    vector<int> result;
    preorder(root, result);
    printList(result);
    printList(preorderIterative(root));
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
    static class TreeNode {
        int val;
        TreeNode left;
        TreeNode right;

        TreeNode(int v) {
            val = v;
        }
    }

    static void preorder(TreeNode root, List<Integer> result) {
        if (root == null) return;
        result.add(root.val);
        preorder(root.left, result);
        preorder(root.right, result);
    }

    static List<Integer> preorderIterative(TreeNode root) {
        List<Integer> result = new ArrayList<>();
        if (root == null) return result;
        Deque<TreeNode> st = new ArrayDeque<>();
        st.push(root);
        while (!st.isEmpty()) {
            TreeNode node = st.pop();
            result.add(node.val);
            if (node.right != null) st.push(node.right);
            if (node.left != null) st.push(node.left);
        }
        return result;
    }

    static void printList(List<Integer> values) {
        StringBuilder sb = new StringBuilder();
        for (int i = 0; i < values.size(); i++) {
            if (i > 0) sb.append(" ");
            sb.append(values.get(i));
        }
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

        List<Integer> result = new ArrayList<>();
        preorder(root, result);
        printList(result);
        printList(preorderIterative(root));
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


def preorder(root, result):
    if root is None:
        return
    result.append(root.val)
    preorder(root.left, result)
    preorder(root.right, result)


def preorder_iterative(root):
    result = []
    if root is None:
        return result
    st = [root]
    while st:
        node = st.pop()
        result.append(node.val)
        if node.right:
            st.append(node.right)
        if node.left:
            st.append(node.left)
    return result


if __name__ == "__main__":
    root = TreeNode(1)
    root.left = TreeNode(2)
    root.right = TreeNode(3)
    root.left.left = TreeNode(4)
    root.left.right = TreeNode(5)
    root.right.left = TreeNode(6)
    root.right.right = TreeNode(7)

    result = []
    preorder(root, result)
    print(*result)
    print(*preorder_iterative(root))

```

**csharp**

```csharp
using System;
using System.Collections.Generic;

public class TreeNode
{
    public int val;
    public TreeNode left;
    public TreeNode right;

    public TreeNode(int v)
    {
        val = v;
    }
}

public class Program
{
    static void Preorder(TreeNode root, List<int> result)
    {
        if (root == null) return;
        result.Add(root.val);
        Preorder(root.left, result);
        Preorder(root.right, result);
    }

    static List<int> PreorderIterative(TreeNode root)
    {
        List<int> result = new List<int>();
        if (root == null) return result;
        Stack<TreeNode> st = new Stack<TreeNode>();
        st.Push(root);
        while (st.Count > 0)
        {
            TreeNode node = st.Pop();
            result.Add(node.val);
            if (node.right != null) st.Push(node.right);
            if (node.left != null) st.Push(node.left);
        }
        return result;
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

        List<int> result = new List<int>();
        Preorder(root, result);
        Console.WriteLine(string.Join(" ", result));
        Console.WriteLine(string.Join(" ", PreorderIterative(root)));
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

type TreeNode struct {
	Val   int
	Left  *TreeNode
	Right *TreeNode
}

func preorder(root *TreeNode, result *[]int) {
	if root == nil {
		return
	}
	*result = append(*result, root.Val)
	preorder(root.Left, result)
	preorder(root.Right, result)
}

func preorderIterative(root *TreeNode) []int {
	result := []int{}
	if root == nil {
		return result
	}
	st := []*TreeNode{root}
	for len(st) > 0 {
		node := st[len(st)-1]
		st = st[:len(st)-1]
		result = append(result, node.Val)
		if node.Right != nil {
			st = append(st, node.Right)
		}
		if node.Left != nil {
			st = append(st, node.Left)
		}
	}
	return result
}

func printList(values []int) {
	parts := make([]string, len(values))
	for i, v := range values {
		parts[i] = strconv.Itoa(v)
	}
	fmt.Println(strings.Join(parts, " "))
}

func main() {
	root := &TreeNode{Val: 1}
	root.Left = &TreeNode{Val: 2}
	root.Right = &TreeNode{Val: 3}
	root.Left.Left = &TreeNode{Val: 4}
	root.Left.Right = &TreeNode{Val: 5}
	root.Right.Left = &TreeNode{Val: 6}
	root.Right.Right = &TreeNode{Val: 7}

	result := []int{}
	preorder(root, &result)
	printList(result)
	printList(preorderIterative(root))
}

```

- `TreeNode` holds a value and two links. A missing child is null. It is `nullptr` in C++, `None` in Python and `nil` in Go.
- In `preorder` the first line is the base case. The next line visits the node before either recursive call. That position is what makes it preorder.
- `result` is passed by reference, so every call adds to the same list. Go passes a pointer to the slice for the same reason.
- `preorderIterative` returns an empty list for an empty tree before it creates the stack.
- Each loop pops one node and visits it. Then it pushes the right child before the left child so the left one is popped first.
- Both lines of output are `1 2 4 5 3 6 7`. This matches both dry runs.

## 8. Time and Space Complexity

Let n be the number of nodes. Let h be the **height** of the tree, the number of nodes on the longest path from the root down to a leaf. Our tree has n = 7 and h = 3.

| Approach | Time | Space | Why |
|---|---|---|---|
| Recursive | O(n) | O(h) | Each node visited once, call stack as deep as the tree |
| Iterative with a stack | O(n) | O(h) | Each node pushed once and popped once |
| Balanced tree | O(n) | O(log n) | h is about log n |
| Skewed tree (a chain) | O(n) | O(n) | h equals n |

Time is O(n) because each node is visited exactly once and each visit does O(1) work. The n + 1 checks on null children add only O(n) more.

The recursive call stack holds one call for each node on the current path, so it is at most h deep. The iterative stack holds the waiting right children of the nodes above, at most one per level, plus the two children just pushed. That is also O(h).

The `result` list takes O(n) space. It is the output itself, so it is usually not counted as extra space.

## 9. Common Mistakes

These are the bugs beginners hit most often with preorder.

- **Pushing left before right in the loop.** The right child then comes out first and the order becomes Root → Right → Left. Fix: push the right child first and the left child second.
- **Forgetting the base case.** The code then reads `root.val` on a null node and crashes. Fix: return at once when `root` is null.
- **Pushing a null root in the loop version.** The loop then pops null and reads its value. Fix: return an empty list when `root` is null.
- **Mixing up preorder and level order.** On our tree level order gives 1, 2, 3, 4, 5, 6, 7 but preorder gives 1, 2, 4, 5, 3, 6, 7. Fix: preorder goes deep with recursion or a stack. Level order goes wide with a queue.
- **Not undoing the path in path problems.** If you add a node to a path list on the way down, the next branch sees a wrong path. Fix: remove the node after both of its children are done.
- **Thinking a preorder list alone rebuilds the tree.** A root 1 with left child 2 and a root 1 with right child 2 both give 1, 2. Fix: store null markers too or use the inorder list as well.

## 10. When To Use It

Look for these signals in the problem statement.

- Every node must be visited and a parent must be handled **before** its children.
- Information flows from the top down. A path or a running sum is passed from a parent to its children.
- You must copy a tree or save it as a string. The parent has to exist before its children can be attached.
- The question gives a preorder list as input or talks about **prefix** notation, where an operator comes before its operands.

![Decision chart. If a parent must be handled before its children use preorder. If a parent needs its children's answers use postorder. Otherwise use inorder or level order](images/binary-tree-preorder/12-when-to-use-a2e394ef.png)

*Ask when the parent should be handled compared with its children.*

### Classic Problems

- Binary Tree Preorder Traversal, LeetCode 144 (the code above)
- Path Sum, LeetCode 112 (carry the remaining sum down)
- Construct Binary Tree from Preorder and Inorder Traversal, LeetCode 105
- Flatten Binary Tree to Linked List, LeetCode 114 (the list follows preorder)
- Serialize and Deserialize Binary Tree, LeetCode 297 (preorder with null markers)

> **Note:** Binary Tree Maximum Path Sum, LeetCode 124, is not a preorder problem. Each node needs the best answers of its children first, so it is solved with postorder.

## 11. Key Takeaways

- Preorder visits a node first, then its whole left subtree and then its whole right subtree. The order is Root → Left → Right.
- The recursive version is a base case for null plus three lines. Visit, go left, go right.
- The loop version uses a stack and pushes the right child before the left child.
- On the example tree preorder gives 1, 2, 4, 5, 3, 6, 7.
- Time is O(n) and extra space is O(h). That is O(log n) for a balanced tree and O(n) for a chain.
- Use preorder when a parent must be handled before its children. Copying a tree and passing values down a path are common cases.
- Inorder and postorder use the same code with the visit line moved.

## Related Problems

| # | Problem | Difficulty | Solution |
|---|---|---|---|
| 1 | [Binary Tree Preorder Traversal](https://leetcode.com/problems/binary-tree-preorder-traversal/) | Easy | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Binary%20Tree/binary-tree-preorder-traversal.md) |
| 2 | [Same Tree](https://leetcode.com/problems/same-tree/) | Easy | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Binary%20Tree/same-tree.md) |
| 3 | [Symmetric Tree](https://leetcode.com/problems/symmetric-tree/) | Easy | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Binary%20Tree/symmetric-tree.md) |
| 4 | [Binary Tree Paths](https://leetcode.com/problems/binary-tree-paths/) | Easy | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Recursion%20And%20Backtracking/binary-tree-paths.md) |
| 5 | [Convert Sorted Array to Binary Search Tree](https://leetcode.com/problems/convert-sorted-array-to-binary-search-tree/) | Easy | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Bst%20Ordered%20Set/convert-sorted-array-to-binary-search-tree.md) |
